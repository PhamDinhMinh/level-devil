#!/usr/bin/env python3
"""Separate QA app for automated device runs, so bots never touch the player's save.

The QA build is the same game under its own package id (QA_PKG): Android gives it its own
data folder, so its user://save.json is not the main app's save. Use it for every QaPlay
replay, solution-bot route or other automated run on a device (rule set 2026-12-15).

  python3 -I tools/android/qa_app.py build                 export build/level-devil-2-qa.apk
  python3 -I tools/android/qa_app.py wifi                  phone on USB → adb over Wi-Fi (after every reboot)
  python3 -I tools/android/qa_app.py selftest-save         prove copy + restore on this phone with made-up data in a
                                                           probe app of its own; run it before install
  python3 -I tools/android/qa_app.py install               adb install -r the QA APK; saves and settings of the QA
                                                           app are copied to ~/qaplay-runs and checked first,
                                                           compared afterwards and put back if they changed; it
                                                           stops when they cannot be read
  python3 -I tools/android/qa_app.py backup                only the copy
  python3 -I tools/android/qa_app.py restore FOLDER        put such a copy back into the QA app
  python3 -I tools/android/qa_app.py seed LEVEL [STAGE]    QA save: levels < LEVEL done, resume LEVEL·STAGE
  python3 -I tools/android/qa_app.py launch                start the QA app
  python3 -I tools/android/qa_app.py uninstall             remove the QA app and its data
  python3 -I tools/android/qa_app.py play A[-B] [S[-T]]    state-based device replay (Phase 4.2.1 M2): the
                                                           SolutionBot plays Levels A..B (from stage S of A
                                                           to stage T of B) inside the QA app, in step with
                                                           the game; report tests/output/device_play_*.json
  python3 -I tools/android/qa_app.py open L [S]            open Level L at stage S for a hand play (no bot, perf save)
  python3 -I tools/android/qa_app.py check-release APK     fail if an APK carries QA data (qa/, solutions)

- build: temporarily rewrites the git-ignored export_presets.cfg (package id, app name, output),
  exports with --export-debug "Android", then restores the file byte for byte, even on failure.
- seed: writes a synthetic save (0 deaths, no times) through `run-as` of the QA package only.
  The main app (MAIN_PKG) is never read or written.
- play: needs the QA app built and installed (it alone carries res://qa/levels/*.json, the solutions; the
  main and release exports exclude qa/*). Writes the debug autoplay flag "play A-B S-T" into the QA app's
  user:// (perf save: the player's save and the QA save are not touched), launches it and reads the
  QA_EVENT lines from logcat until QA_DONE. No wall-time scripts and no time stretch: the bot waits on
  physics frames and game state. QaPlay (tools/android/qaplay.py) stays for real touch input.
- Device: set ANDROID_SERIAL when several devices are attached.
"""
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import threading
import time
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
PRESETS = ROOT / "export_presets.cfg"
MAIN_PKG = "dev.internal.leveldevil2.debug"
QA_PKG = "dev.internal.leveldevil2.qa"
QA_NAME = "LD2 QA"
PROBE_PKG = "dev.internal.leveldevil2.saveprobe"   # selftest-save only; removed again at its end
QA_APK = "build/level-devil-2-qa.apk"
SCHEMA_VERSION = 3          # autoload/save_service.gd
MAX_STAGES = 5


def adb(*args, data=None, check=True):
    return subprocess.run(["adb", *args], input=data, capture_output=True, check=check)


# ---- saves: copy, install, compare, put back (hardened 2026-12-21) ----

def run_as(pkg, cmd, data=None):
    """Shell command inside pkg's data folder. (ok, stdout); ok is False when run-as itself or cmd fails."""
    r = adb("shell", "run-as %s sh -c '%s' && echo __OK__" % (pkg, cmd), data=data, check=False)
    out = r.stdout.decode(errors="replace").replace("\r", "")
    return r.returncode == 0 and out.rstrip().endswith("__OK__"), out.replace("__OK__", "").strip()


def installed(pkg) -> bool:
    r = adb("shell", "pm path %s" % pkg, check=False)
    out = (r.stdout + r.stderr).decode(errors="replace")
    if "package:" in out:
        return True
    # pm says nothing (exit 1) for an unknown package; anything else means that the phone did not answer the question
    if out.strip() or adb("shell", "echo ready", check=False).stdout.strip() != b"ready":
        sys.exit("STOP: the phone does not answer about %s (%s). Nothing was installed." % (pkg, out.strip()[:200]))
    return False


def data_hashes(pkg) -> dict:
    """{file name: sha256} of the saves and settings of a debuggable app; stops when they cannot be read."""
    ok, out = run_as(pkg, "mkdir -p files && cd files && ls")
    if not ok:
        sys.exit("STOP: %s is installed but its data cannot be read (%s). Nothing was installed." % (pkg, out[:200]))
    res = {}
    for n in [n for n in out.split() if n.endswith((".json", ".bak", ".cfg"))]:
        ok, h = run_as(pkg, "sha256sum files/%s" % n)
        if not ok or len(h.split()[0]) != 64:
            sys.exit("STOP: cannot hash files/%s of %s. Nothing was installed." % (n, pkg))
        res[n] = h.split()[0]
    return res


def backup(pkg, label="qa_save_backup") -> tuple:
    """Copy the saves of pkg to ~/qaplay-runs/<label>_<time>/ and check every copy. (folder or None, hashes)."""
    want = data_hashes(pkg)
    if not want:
        return None, {}
    d = Path(os.environ.get("QAPLAY_DIR") or Path.home() / "qaplay-runs") / (label + time.strftime("_%Y%m%d_%H%M%S"))
    d.mkdir(parents=True)
    for n, h in want.items():
        b = adb("exec-out", "run-as %s cat files/%s" % (pkg, n), check=False).stdout
        if hashlib.sha256(b).hexdigest() != h:
            sys.exit("STOP: the copy of files/%s differs from the phone's file. Nothing was installed." % n)
        (d / n).write_bytes(b)
    (d / "SHA256SUMS").write_text("".join("%s  %s\n" % (h, n) for n, h in want.items()))
    print("copied and checked %d file(s) of %s: %s" % (len(want), pkg, d))
    return d, want


def restore(pkg, folder) -> int:
    """Write a backup folder into pkg and read it back. Files the app wrote since then are replaced."""
    folder = Path(folder)
    want = dict(reversed(ln.split(None, 1)) for ln in (folder / "SHA256SUMS").read_text().splitlines())
    adb("shell", "am", "force-stop", pkg, check=False)          # the app writes its save on focus loss and quit
    for n, h in want.items():
        b = (folder / n).read_bytes()
        if hashlib.sha256(b).hexdigest() != h:
            sys.exit("STOP: %s in %s is damaged" % (n, folder))
        ok, out = run_as(pkg, "mkdir -p files && cat > files/%s" % n, data=b)
        if not ok:
            print("could not write files/%s: %s" % (n, out[:200]), file=sys.stderr)
            return 1
    now = data_hashes(pkg)
    bad = [n for n, h in want.items() if now.get(n) != h]
    print("restored %d file(s) into %s%s" % (len(want), pkg, ", WRONG: " + ", ".join(bad) if bad else ", all equal to the copy"))
    return 1 if bad else 0


def main_app_state() -> str:
    """Install times of the player's app and whether Android can still start it (package manager only: its save is never
    read). The times alone are not enough: on 2026-12-21 they stayed the same while the APK was gone."""
    out = adb("shell", "dumpsys package %s" % MAIN_PKG, check=False).stdout.decode(errors="replace")
    times = " ".join(re.findall(r"(?:firstInstallTime|lastUpdateTime)=[^\n\r]+", out))
    if not times:
        if not re.search("Queries:|Unable to find package", out):                  # no answer is not the same as "not there"
            sys.exit("STOP: the phone does not say whether %s is installed. Nothing was installed." % MAIN_PKG)
        return "not installed"
    return times + (" usable" if installed(MAIN_PKG) else " BROKEN (known to Android, but its APK is gone)")


def install(pkg=QA_PKG, apk=None, label="qa_save_backup") -> int:
    """2026-12-21: an install -r over a copy signed with another key replaced the package and its data, the owner's QA
    save included. So: copy and check first, install, compare every file, put back what is gone or changed. Any doubt
    before the install stops it."""
    apk = str(apk or ROOT / QA_APK)
    if not os.path.exists(apk):
        sys.exit("no APK at %s" % apk)
    player = main_app_state()
    if "BROKEN" in player:
        sys.exit("STOP: main app %s: %s. Its data may still be there: repair it before anything else is installed "
                 "(docs/OPPO_ROUND_GUIDE.md §4)." % (MAIN_PKG, player))
    folder, before = None, {}
    if installed(pkg):
        adb("shell", "am", "force-stop", pkg, check=False)      # nothing may write between the copy and the install
        folder, before = backup(pkg, label)
    # never "incremental" (adb's default on Android 11): such an app lives on a mount that is lost when the phone's system
    # process restarts; on 2026-12-21 that took away the APK of the main app
    r = adb("install", "--no-incremental", "-r", apk, check=False)
    print((r.stdout + r.stderr).decode(errors="replace").strip())
    rc = r.returncode
    if before and installed(pkg):                                # also after a failed install: the data may be gone
        now = data_hashes(pkg)
        lost = [n for n, h in before.items() if now.get(n) != h]
        if lost:
            print("the install changed or wiped: %s" % ", ".join(lost))
            rc = restore(pkg, folder) or rc
        else:
            print("all %d saved file(s) unchanged" % len(before))
    elif before:
        print("%s is no longer installed; its files are safe in %s (qa_app.py restore)" % (pkg, folder), file=sys.stderr)
        rc = rc or 1
    if main_app_state() != player:
        print("WARNING: the main app %s changed: before %s, now %s" % (MAIN_PKG, player, main_app_state()), file=sys.stderr)
        rc = rc or 1
    return rc


def probe_apk(d: Path, key: str) -> Path:
    """An empty debuggable app under PROBE_PKG (no code, no icon), signed with a throw-away key made in d."""
    sdk = Path(os.environ.get("ANDROID_HOME") or Path.home() / "Library/Android/sdk")
    bt = sorted((sdk / "build-tools").iterdir(), key=lambda q: [int(v) if v.isdigit() else 0 for v in q.name.split(".")])[-1]
    jar = sorted((sdk / "platforms").glob("android-3*/android.jar"))[-1]
    man, raw, apk, ks = d / "AndroidManifest.xml", d / "raw.apk", d / ("probe_%s.apk" % key), d / ("%s.p12" % key)
    man.write_text('<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="%s" '
                   'android:versionCode="1"><uses-sdk android:minSdkVersion="24" android:targetSdkVersion="30"/>'
                   '<application android:hasCode="false" android:debuggable="true" android:label="LD2 save probe"/>'
                   '</manifest>' % PROBE_PKG)
    q = dict(check=True, capture_output=True)
    subprocess.run([str(bt / "aapt2"), "link", "-o", str(raw), "--manifest", str(man), "-I", str(jar)], **q)
    subprocess.run(["keytool", "-genkeypair", "-keystore", str(ks), "-storetype", "PKCS12", "-storepass", "probe-only",
                    "-alias", "k", "-keyalg", "RSA", "-keysize", "2048", "-validity", "2", "-dname", "CN=probe " + key], **q)
    subprocess.run([str(bt / "apksigner"), "sign", "--ks", str(ks), "--ks-pass", "pass:probe-only", "--out", str(apk),
                    str(raw)], **q)
    return apk


def selftest_save() -> int:
    """Prove copy and restore on this phone with made-up data in PROBE_PKG, before a real save is at stake. Neither the
    main app nor the QA app is touched; the probe app is removed at the end."""
    data = {"save.json": json.dumps({"version": SCHEMA_VERSION, "probe": "éå 021·1", "n": list(range(400))},
                                    ensure_ascii=False).encode(),
            "save.json.bak": b'{"probe": "older"}\n', "settings.cfg": b'[audio]\nmusic=0.5\n'}
    want = {n: hashlib.sha256(b).hexdigest() for n, b in data.items()}
    res = []
    with tempfile.TemporaryDirectory() as t:
        a, b = probe_apk(Path(t), "a"), probe_apk(Path(t), "b")
        adb("uninstall", PROBE_PKG, check=False)
        try:
            res.append(("first install", install(PROBE_PKG, a, "probe") == 0))
            for n, v in data.items():
                run_as(PROBE_PKG, "mkdir -p files && cat > files/%s" % n, data=v)
            res.append(("made-up data written", data_hashes(PROBE_PKG) == want))
            res.append(("same key: data kept", install(PROBE_PKG, a, "probe") == 0 and data_hashes(PROBE_PKG) == want))
            folder, _ = backup(PROBE_PKG, "probe")
            rc = install(PROBE_PKG, b, "probe")                  # the case of 2026-12-21; most phones refuse it
            print("other key: the phone %s" % ("took the APK" if rc == 0 else "refused the APK"))
            res.append(("other key: data still right", data_hashes(PROBE_PKG) == want))
            run_as(PROBE_PKG, "rm -f files/save.json files/settings.cfg && echo broken > files/save.json.bak")
            res.append(("data really gone before the restore", data_hashes(PROBE_PKG) != want))
            res.append(("wiped data restored", restore(PROBE_PKG, folder) == 0 and data_hashes(PROBE_PKG) == want))
        finally:
            adb("uninstall", PROBE_PKG, check=False)
    for n, ok in res:
        print("  %s  %s" % ("ok  " if ok else "FAIL", n))
    good = len(res) == 6 and all(ok for _, ok in res)
    print("save self-test: %s" % ("PASS" if good else "FAIL: do not install the QA app"))
    return 0 if good else 1


def wifi(port="5555") -> int:
    """USB → adb over Wi-Fi: needed after every reboot of the phone (tcpip mode does not survive one)."""
    out = subprocess.run(["adb", "devices"], capture_output=True, text=True).stdout.splitlines()[1:]
    dev = [ln.split() for ln in out if ln.strip()]
    usb = [d for d in dev if ":" not in d[0] and not d[0].startswith("adb-")]
    if not usb:
        print("no phone on USB. Plug the cable in, unlock the phone, choose 'Transfer files', allow USB debugging.")
        return 1
    if len(usb) > 1 or usb[0][1] != "device":
        print("USB: %s. Exactly one phone, state 'device', is needed (unauthorized = accept the question on the phone)." % usb)
        return 1
    u = ["adb", "-s", usb[0][0]]
    route = subprocess.run(u + ["shell", "ip -f inet addr show wlan0"], capture_output=True, text=True).stdout
    ip = re.search(r"inet (\d+\.\d+\.\d+\.\d+)", route)
    if not ip:
        print("the phone has no Wi-Fi address: join the same network as this Mac")
        return 1
    addr = "%s:%s" % (ip[1], port)
    subprocess.run(u + ["tcpip", port], check=True)
    for _ in range(10):
        time.sleep(1)
        subprocess.run(["adb", "connect", addr], capture_output=True)
        r = subprocess.run(["adb", "-s", addr, "shell", "getprop ro.product.model"], capture_output=True, text=True)
        if r.returncode == 0 and r.stdout.strip():
            print("%s answers on %s. The cable may go now.\nexport ANDROID_SERIAL=%s" % (r.stdout.strip(), addr, addr))
            return 0
    print("no answer on %s: same network? client isolation on the access point?" % addr)
    return 1


def build() -> int:
    original = PRESETS.read_bytes()
    text = original.decode("utf-8")
    if 'package/unique_name="%s"' % MAIN_PKG not in text:
        sys.exit("export_presets.cfg: Android preset with %s not found" % MAIN_PKG)
    qa = text.replace('package/unique_name="%s"' % MAIN_PKG, 'package/unique_name="%s"' % QA_PKG)
    qa = re.sub(r'^package/name=".*"$', 'package/name="%s"' % QA_NAME, qa, count=1, flags=re.M)
    qa = re.sub(r'^export_path=".*"$', 'export_path="%s"' % QA_APK, qa, count=1, flags=re.M)
    # the QA app alone ships the QA data (solutions, wrong routes): drop qa/* from the excludes, include the JSON
    qa = re.sub(r'^(exclude_filter=".*?)(, )?qa/\*(.*)$', r'\1\3', qa, count=1, flags=re.M)
    qa = re.sub(r'^include_filter=".*"$', 'include_filter="qa/levels/*.json, art/fonts/OFL_*.txt"', qa, count=1, flags=re.M)
    try:
        PRESETS.write_text(qa, encoding="utf-8")
        r = subprocess.run(["godot", "--headless", "--path", str(ROOT), "--export-debug", "Android", QA_APK])
    finally:
        PRESETS.write_bytes(original)
    if r.returncode != 0 or not (ROOT / QA_APK).exists():
        print("export failed", file=sys.stderr)
        return 1
    print("built %s (%s)" % (QA_APK, QA_PKG))
    return 0


def seed(level: int, stage: int) -> int:
    if not 1 <= stage <= MAX_STAGES or level < 1:
        sys.exit("bad LEVEL/STAGE")
    levels = {}
    for n in range(1, level):
        levels[str(n)] = {"stages_done": MAX_STAGES, "completed": True, "deaths": 0,
                          "best_time_ms": 0, "run_ms": 0, "run_valid": False}
    if stage > 1:
        levels[str(level)] = {"stages_done": stage - 1, "completed": False, "deaths": 0,
                              "best_time_ms": 0, "run_ms": 0, "run_valid": False}
    save = {"version": SCHEMA_VERSION, "current_level": level, "levels": levels, "chests": [],
            "total_deaths": 0}
    # stop first: the app writes its save on focus loss and quit
    adb("shell", "am", "force-stop", QA_PKG)
    for sfx in (".bak", ".tmp", ".bak.tmp"):
        adb("shell", "run-as", QA_PKG, "rm", "-f", "files/save.json" + sfx, check=False)
    # adb shell re-joins its arguments on the device, so the sh -c body goes in one quoted string
    adb("shell", "run-as %s sh -c 'mkdir -p files && cat > files/save.json'" % QA_PKG,
        data=json.dumps(save).encode())
    back = adb("shell", "run-as", QA_PKG, "cat", "files/save.json").stdout.decode()
    if json.loads(back) != save:
        print("seed read-back mismatch", file=sys.stderr)
        return 1
    print("QA save: levels 1–%d done, resume %03d·%d" % (level - 1, level, stage))
    return 0


QA_MARKERS = ("qa/levels/", "qa_spec_data")


def apk_qa_entries(apk: str) -> list:
    """Entries of an APK that are QA data (res://qa/...). Godot stores project files under assets/."""
    with zipfile.ZipFile(apk) as z:
        names = z.namelist()
    return [n for n in names if "/qa/" in "/" + n and n.endswith((".json", ".json.remap"))]


def check_release(apk: str) -> int:
    bad = apk_qa_entries(apk)
    if bad:
        print("QA data in %s: %s" % (apk, ", ".join(bad[:10])), file=sys.stderr)
        return 1
    print("%s: no QA data (qa/ excluded)" % apk)
    return 0


def play(levels: str, stages: str, timeout_s: float) -> int:
    a, _, b = levels.partition("-")
    b = b or a
    flag = "play %d-%d%s" % (int(a), int(b), (" " + stages) if stages else "")
    adb("shell", "am", "force-stop", QA_PKG)
    adb("shell", "run-as %s sh -c 'mkdir -p files && cat > files/perf_autoplay'" % QA_PKG, data=flag.encode())
    adb("logcat", "-c", check=False)
    adb("shell", "monkey", "-p", QA_PKG, "-c", "android.intent.category.LAUNCHER", "1")
    print("QA app: %s" % flag)
    proc = subprocess.Popen(["adb", "logcat", "-v", "raw", "-s", "godot:I"], stdout=subprocess.PIPE, text=True)
    events, perf, errors, done, t0 = [], [], [], None, time.time()
    guard = threading.Timer(timeout_s, proc.kill)               # a game that prints nothing must not hang this script
    guard.start()
    try:
        while time.time() - t0 < timeout_s:
            line = proc.stdout.readline()
            if not line:
                break
            line = line.strip()
            if line.startswith("QA_EVENT "):
                ev = json.loads(line[9:])
                events.append(ev)
                if ev["ev"] in ("death", "result"):
                    print("  " + line[9:])
            elif line.startswith("QA_DONE"):
                done = line
                break
            elif line.startswith("PERF_R3 {"):
                perf.append(json.loads(line[8:]))
            elif line.startswith("PERF_R3_TIMEOUT"):
                print("  " + line)
            elif "SCRIPT ERROR" in line or line.startswith("ERROR:"):
                errors.append(line)
                print("  " + line)
    finally:
        guard.cancel()
        proc.kill()
        adb("shell", "run-as", QA_PKG, "rm", "-f", "files/perf_autoplay", check=False)
        adb("shell", "am", "force-stop", QA_PKG, check=False)
    results = [e for e in events if e["ev"] == "result"]
    ok = [e for e in results if e.get("cleared") and e.get("deaths", 0) == 0]
    report = {"flag": flag, "date": time.strftime("%Y-%m-%dT%H:%M:%S"), "done": done or "timeout",
              "stages": len(results), "cleared_first_try": len(ok), "time_stretch": "none (frame-synchronised bot)",
              "results": results, "perf": perf, "errors": errors, "events": events}
    out = ROOT / "tests" / "output" / ("device_play_%s%s.json" % (levels, ("_s" + stages) if stages else ""))
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(report, indent=1, ensure_ascii=False))
    print("%d / %d stages cleared with 0 deaths · %s · %s" % (len(ok), len(results), done or "TIMEOUT",
                                                             out.relative_to(ROOT)))
    return 0 if done and len(ok) == len(results) and results else 1


def main() -> int:
    a = sys.argv[1:]
    if not a:
        print(__doc__)
        return 2
    cmd = a[0]
    if cmd == "build":
        return build()
    if cmd == "install":
        return install()
    if cmd == "backup":
        return 0 if backup(QA_PKG)[0] else 1
    if cmd == "restore" and len(a) >= 2:
        return restore(QA_PKG, a[1])
    if cmd == "selftest-save":
        return selftest_save()
    if cmd == "wifi":
        return wifi()
    if cmd == "seed" and len(a) >= 2:
        return seed(int(a[1]), int(a[2]) if len(a) > 2 else 1)
    if cmd == "launch":
        adb("shell", "monkey", "-p", QA_PKG, "-c", "android.intent.category.LAUNCHER", "1")
        return 0
    if cmd == "play" and len(a) >= 2:
        return play(a[1], a[2] if len(a) > 2 else "", float(os.environ.get("QA_PLAY_TIMEOUT", "900")))
    if cmd == "open" and len(a) >= 2:
        # Batch 05: open Level L (stage S) in the QA app for a hand play (no bot; perf save; draft worlds allowed)
        flag = "open %d %d" % (int(a[1]), int(a[2]) if len(a) > 2 else 1)
        adb("shell", "am", "force-stop", QA_PKG)
        adb("shell", "run-as %s sh -c 'mkdir -p files && cat > files/perf_autoplay'" % QA_PKG, data=flag.encode())
        adb("shell", "monkey", "-p", QA_PKG, "-c", "android.intent.category.LAUNCHER", "1")
        print("QA app: %s (hand play)" % flag)
        return 0
    if cmd == "check-release" and len(a) >= 2:
        return check_release(a[1])
    if cmd == "uninstall":
        print(adb("uninstall", QA_PKG, check=False).stdout.decode().strip())
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    os.chdir(ROOT)
    sys.exit(main())
