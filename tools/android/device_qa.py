#!/usr/bin/env python3
"""One OPPO round of the QA app, unattended: bot replay with frame times, memory and temperature, restarts, Home and
back, pictures at rest. Only dev.internal.leveldevil2.qa is driven; the main app and every save stay untouched.

  export ANDROID_SERIAL=<phone>            (qa_app.py wifi prints it)
  python3 -I tools/android/qa_app.py selftest-save && python3 -I tools/android/qa_app.py install
  python3 -I tools/android/device_qa.py all NAME 21-27 [1-20]   replay both ranges, then restart, pause and shots
  python3 -I tools/android/device_qa.py play NAME A-B           replay only (PSS and temperature every 15 s)
  python3 -I tools/android/device_qa.py restart NAME L.S [N]    N restarts by touch: memory, same picture at the start
  python3 -I tools/android/device_qa.py pause NAME L.S          Home for 4 s and back: must be paused, then go on
  python3 -I tools/android/device_qa.py shots NAME A-B          every stage at rest (hidden traps must not show)
  python3 -I tools/android/device_qa.py film NAME L.S [N]       N screens in a row at rest (Level 027's trembling)
  python3 -I tools/android/device_qa.py report NAME             tables from the files of the run

Files go to ~/qaplay-runs/NAME/ (local only, never in git). Do not run it while the owner is playing.
A bot clear shows that a stage can be cleared, not how hard it is.
"""
import gzip
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import threading
import time
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import qa_app  # noqa: E402
from qa_app import QA_PKG, ROOT, adb  # noqa: E402

FPS_MIN = 56.9                    # the lowest stage of Batch 03 and 04 (011·1)
RESTART, RIGHT = (1393, 45), (540, 654)     # HUD places on the 1600 × 720 screen
RESTART_STAGES, PAUSE_STAGES = ["24.3", "26.5", "27.5"], ["22.3", "24.1", "26.4", "27.4", "27.5"]
FILM_STAGES = ["27.4", "27.5"]


def sh(cmd):
    return adb("shell", cmd, check=False).stdout.decode(errors="replace")


def in_front():
    return QA_PKG in "".join(re.findall(r"mCurrentFocus=.*", sh("dumpsys window")))


def need_front():
    if not in_front():
        sys.exit("STOP: the QA app is not in front; nothing more is tapped")


def sample():
    pss = re.search(r"TOTAL(?: PSS)?:?\s+(\d+)", sh("dumpsys meminfo %s" % QA_PKG))
    temp = re.search(r"temperature: (\d+)", sh("dumpsys battery"))
    return {"t": round(time.time(), 1), "pss_mb": round(int(pss[1]) / 1024, 1) if pss else None,
            "battery_c": int(temp[1]) / 10 if temp else None}


def shot(d, name):
    need_front()
    b = adb("exec-out", "screencap -p").stdout
    (d / (name + ".png")).write_bytes(b)
    return d / (name + ".png")


def same(a, b):
    """SSIM of two screenshots (1.0 = equal)."""
    r = subprocess.run(["ffmpeg", "-i", str(a), "-i", str(b), "-lavfi", "ssim", "-f", "null", "-"], capture_output=True, text=True)
    m = re.search(r"All:([\d.]+)", r.stderr)
    return float(m[1]) if m else None


def save(d, name, obj):
    (d / (name + ".json")).write_text(json.dumps(obj, indent=1, ensure_ascii=False))


def play(d, rng):
    rows, stop = [], threading.Event()

    def watch():
        while not stop.wait(15):
            rows.append(sample())
    th = threading.Thread(target=watch, daemon=True)
    th.start()
    try:
        rc = qa_app.play(rng, "", float(os.environ.get("QA_PLAY_TIMEOUT", "2700")))
    finally:
        stop.set()
        th.join()
    shutil.copy(ROOT / "tests" / "output" / ("device_play_%s.json" % rng), d / ("play_%s.json" % rng))
    save(d, "samples_%s" % rng, rows)
    return rc


def open_stage(ls, wait=7.0):
    lv, st = ls.split(".")
    flag = "open %d %d" % (int(lv), int(st))
    sh("am force-stop %s" % QA_PKG)
    adb("shell", "run-as %s sh -c 'mkdir -p files && cat > files/perf_autoplay'" % QA_PKG, data=flag.encode())
    launch()
    time.sleep(wait)
    need_front()


def launch():
    sh("monkey -p %s -c android.intent.category.LAUNCHER 1" % QA_PKG)


def tap(xy):
    need_front()
    sh("input tap %d %d" % xy)


def restart(d, ls, n=20):
    open_stage(ls)
    tap(RESTART)
    time.sleep(0.8)
    first, mem, sims = shot(d, "restart_%s_00" % ls), [sample()], []
    for i in range(1, n + 1):
        sh("input swipe %d %d %d %d 600" % (RIGHT + RIGHT))    # move, so that something has fired
        tap(RESTART)
        time.sleep(0.8)
        if i % 5 == 0:
            mem.append(sample())
            sims.append(same(first, shot(d, "restart_%s_%02d" % (ls, i))))
    save(d, "restart_%s" % ls, {"stage": ls, "n": n, "ssim_to_first": sims, "samples": mem})
    print("restart %s: SSIM %s, PSS %s" % (ls, sims, [m["pss_mb"] for m in mem]))


def pause(d, ls):
    open_stage(ls)
    sh("input swipe %d %d %d %d 500" % (RIGHT + RIGHT))
    before = shot(d, "pause_%s_1_before" % ls)
    sh("input keyevent KEYCODE_HOME")
    time.sleep(4)
    launch()
    time.sleep(2)
    a = shot(d, "pause_%s_2_back" % ls)
    time.sleep(2)
    b = shot(d, "pause_%s_3_still" % ls)
    sh("input keyevent KEYCODE_ENTER")              # Resume has the focus
    time.sleep(1.5)
    c = shot(d, "pause_%s_4_resumed" % ls)
    res = {"stage": ls, "still_while_paused": same(a, b), "resumed_differs": same(b, c), "back_vs_before": same(before, a)}
    save(d, "pause_%s" % ls, res)
    print("pause %s: %s" % (ls, res))


def shots(d, rng):
    a, _, b = rng.partition("-")
    for lv in range(int(a), int(b or a) + 1):
        for st in range(1, 6):
            open_stage("%d.%d" % (lv, st), 5.0)
            shot(d, "rest_%03d-%d" % (lv, st))


def film(d, ls, n=40):
    """n screens in a row (≈ 3 per second; the phone has no screenrecord), kept as one .raw.gz. Prints how far the room
    stands from its usual place in each, in pixels, and whether the Restart button stood still."""
    open_stage(ls)
    tap(RESTART)
    b = adb("exec-out", "for i in $(seq %d); do screencap; done | gzip -1" % int(n)).stdout
    need_front()
    (d / ("film_%s.raw.gz" % ls)).write_bytes(b)
    raw = gzip.decompress(b)
    w, h = struct.unpack("<2I", raw[:8])
    size = 16 + w * h * 4
    frames = [raw[k + 16:k + size] for k in range(0, len(raw), size)]

    def line(f, pts):
        return tuple(f[(y * w + x) * 4:(y * w + x) * 4 + 3] for x, y in pts)

    def shift(a, b, m=14):
        return max(range(-m, m + 1), key=lambda v: (sum(a[k] == b[k + v] for k in range(m, len(a) - m)), -abs(v)))

    # one row and one column through the ground of 027·4 and 027·5, clear of the HUD and of Nib
    y, x = {"27.4": (235, 1390)}.get(ls, (450, 400))
    rows = [line(f, [(v, y) for v in range(170, w - 170)]) for f in frames]
    cols = [line(f, [(x, v) for v in range(90, h - 120)]) for f in frames]
    huds = [line(f, [(v, RESTART[1]) for v in range(RESTART[0] - 8, RESTART[0] + 9)]) for f in frames]
    usual = [max(set(q), key=q.count) for q in (rows, cols)]
    off = [(shift(usual[0], r), shift(usual[1], c)) for r, c in zip(rows, cols)]
    res = {"stage": ls, "frames": len(frames), "moved": sum(o != (0, 0) for o in off), "offsets_px": [o for o in off if o != (0, 0)],
           "hud_still": len(set(huds)) == 1}
    save(d, "film_%s" % ls, res)
    print("film %s: %s" % (ls, res))


def report(d):
    bad = 0
    for f in sorted(d.glob("play_*.json")):
        r = json.loads(f.read_text())
        s = json.loads((d / f.name.replace("play_", "samples_")).read_text())
        perf = r["perf"]
        low = [p for p in perf if p["avg_fps"] < FPS_MIN]
        bad += len(r["results"]) - r["cleared_first_try"] + len(low) + len(r["errors"]) + (not perf)
        print("\n### %s: %d / %d cleared, 0 deaths · %s · %d script errors\n" % (
            r["flag"], r["cleared_first_try"], len(r["results"]), r["done"], len(r["errors"])))
        print("| Stage | Clear | fps | p50 | p95 | p99 | max |\n|---|---|---|---|---|---|---|")
        for p in perf:
            print("| %s | %s | %.1f%s | %.2f | %.2f | %.2f | %.1f |" % (
                p["stage"], "yes" if p["cleared"] and not p["deaths"] else "**NO**", p["avg_fps"],
                " (low)" if p in low else "", p["p50_ms"], p["p95_ms"], p["p99_ms"], p["max_ms"]))
        for k in ("pss_mb", "battery_c"):
            v = [x[k] for x in s if x[k] is not None]
            if v:
                print("\n%s: first %.1f, last %.1f, min %.1f, max %.1f (%d samples)" % (k, v[0], v[-1], min(v), max(v), len(v)))
    for f in [g for k in ("restart", "pause", "film") for g in sorted(d.glob(k + "_*.json"))]:
        print("\n%s: %s" % (f.stem, json.dumps({k: v for k, v in json.loads(f.read_text()).items() if k != "stage"})))
    return 1 if bad else 0


def main():
    a = sys.argv[1:]
    if len(a) < 2:
        print(__doc__)
        return 2
    cmd, d = a[0], Path(os.environ.get("QAPLAY_DIR") or Path.home() / "qaplay-runs") / a[1]
    if cmd == "report":
        return report(d)
    d.mkdir(parents=True, exist_ok=True)
    player = qa_app.main_app_state()
    qa_before = qa_app.data_hashes(QA_PKG).get("save.json")
    save(d, "device", {"model": sh("getprop ro.product.model").strip(), "android": sh("getprop ro.build.version.release").strip(),
                       "main_app": player, "start": sample(), "date": time.strftime("%Y-%m-%d %H:%M")})
    sh("wm dismiss-keyguard")
    sh("svc power stayon true")
    rc = 0
    try:
        if cmd in ("all", "play"):
            for rng in a[2:]:
                rc |= play(d, rng)
        if cmd == "all":
            lo, _, hi = a[2].partition("-")
            mine = lambda stages: [x for x in stages if int(lo) <= int(x.split(".")[0]) <= int(hi or lo)]  # noqa: E731
            for ls in mine(RESTART_STAGES):
                restart(d, ls)
            for ls in mine(PAUSE_STAGES):
                pause(d, ls)
            shots(d, a[2])
            for ls in mine(FILM_STAGES):
                film(d, ls)
        elif cmd == "restart":
            restart(d, a[2], int(a[3]) if len(a) > 3 else 20)
        elif cmd == "pause":
            pause(d, a[2])
        elif cmd == "shots":
            shots(d, a[2])
        elif cmd == "film":
            film(d, a[2], a[3] if len(a) > 3 else 40)
    finally:
        sh("am force-stop %s" % QA_PKG)
        sh("svc power stayon false")
    if qa_app.main_app_state() != player:
        print("WARNING: the main app's state changed", file=sys.stderr)
        rc = 1
    if qa_app.data_hashes(QA_PKG).get("save.json") != qa_before:
        print("WARNING: the QA app's save.json changed during the run", file=sys.stderr)
        rc = 1
    return report(d) | rc


if __name__ == "__main__":
    os.chdir(ROOT)
    sys.exit(main())
