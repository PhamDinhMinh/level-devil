#!/usr/bin/env python3
"""Separate QA app for automated device runs, so bots never touch the player's save.

The QA build is the same game under its own package id (QA_PKG): Android gives it its own
data folder, so its user://save.json is not the main app's save. Use it for every QaPlay
replay, solution-bot route or other automated run on a device (rule set 2026-12-15).

  python3 -I tools/android/qa_app.py build                 export build/level-devil-2-qa.apk
  python3 -I tools/android/qa_app.py install               adb install -r the QA APK; the QA saves on the phone are
                                                           copied to ~/qaplay-runs first and put back if the
                                                           install wiped them (another machine's debug key)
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
import json
import os
import re
import subprocess
import sys
import time
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
PRESETS = ROOT / "export_presets.cfg"
MAIN_PKG = "dev.internal.leveldevil2.debug"
QA_PKG = "dev.internal.leveldevil2.qa"
QA_NAME = "LD2 QA"
QA_APK = "build/level-devil-2-qa.apk"
SCHEMA_VERSION = 3          # autoload/save_service.gd
MAX_STAGES = 5


def adb(*args, data=None, check=True):
    return subprocess.run(["adb", *args], input=data, capture_output=True, check=check)


def install() -> int:
    """2026-12-21: an install -r over a copy signed with another key replaced the package and its data, the owner's QA
    save included. So the saves are pulled first, and pushed back when they are gone afterwards."""
    names = [n for n in adb("shell", "run-as %s ls files" % QA_PKG, check=False).stdout.decode().split()
             if n.endswith((".json", ".json.bak"))]
    saved = {n: adb("exec-out", "run-as %s cat files/%s" % (QA_PKG, n)).stdout for n in names}
    if saved:
        d = Path.home() / "qaplay-runs" / ("qa_save_backup_" + time.strftime("%Y%m%d_%H%M%S"))
        d.mkdir(parents=True)
        for n, b in saved.items():
            (d / n).write_bytes(b)
        print("QA saves copied to %s (%s)" % (d, ", ".join(names)))
    r = adb("install", "-r", str(ROOT / QA_APK), check=False)
    print((r.stdout + r.stderr).decode().strip())
    if r.returncode:
        return r.returncode
    left = adb("shell", "run-as %s ls files" % QA_PKG, check=False).stdout.decode().split()
    gone = [n for n in names if n not in left]
    for n in gone:
        adb("shell", "run-as %s sh -c 'mkdir -p files && cat > files/%s'" % (QA_PKG, n), data=saved[n])
    if gone:
        print("the install had wiped the QA app's data: put back %s" % ", ".join(gone))
    return 0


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
    qa = re.sub(r'^include_filter=".*"$', 'include_filter="qa/levels/*.json"', qa, count=1, flags=re.M)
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
    events, done, t0 = [], None, time.time()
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
            elif line.startswith("PERF_R3_TIMEOUT"):
                print("  " + line)
    finally:
        proc.kill()
        adb("shell", "run-as", QA_PKG, "rm", "-f", "files/perf_autoplay", check=False)
        adb("shell", "am", "force-stop", QA_PKG, check=False)
    results = [e for e in events if e["ev"] == "result"]
    ok = [e for e in results if e.get("cleared") and e.get("deaths", 0) == 0]
    report = {"flag": flag, "date": time.strftime("%Y-%m-%dT%H:%M:%S"), "done": done or "timeout",
              "stages": len(results), "cleared_first_try": len(ok), "time_stretch": "none (frame-synchronised bot)",
              "results": results, "events": events}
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
