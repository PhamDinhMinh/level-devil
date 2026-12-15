#!/usr/bin/env python3
"""Separate QA app for automated device runs, so bots never touch the player's save.

The QA build is the same game under its own package id (QA_PKG): Android gives it its own
data folder, so its user://save.json is not the main app's save. Use it for every QaPlay
replay, solution-bot route or other automated run on a device (rule set 2026-12-15).

  python3 -I tools/android/qa_app.py build                 export build/level-devil-2-qa.apk
  python3 -I tools/android/qa_app.py install               adb install -r the QA APK
  python3 -I tools/android/qa_app.py seed LEVEL [STAGE]    QA save: levels < LEVEL done, resume LEVEL·STAGE
  python3 -I tools/android/qa_app.py launch                start the QA app
  python3 -I tools/android/qa_app.py uninstall             remove the QA app and its data

- build: temporarily rewrites the git-ignored export_presets.cfg (package id, app name, output),
  exports with --export-debug "Android", then restores the file byte for byte, even on failure.
- seed: writes a synthetic save (0 deaths, no times) through `run-as` of the QA package only.
  The main app (MAIN_PKG) is never read or written.
- Device: set ANDROID_SERIAL when several devices are attached.
"""
import json
import os
import re
import subprocess
import sys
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


def build() -> int:
    original = PRESETS.read_bytes()
    text = original.decode("utf-8")
    if 'package/unique_name="%s"' % MAIN_PKG not in text:
        sys.exit("export_presets.cfg: Android preset with %s not found" % MAIN_PKG)
    qa = text.replace('package/unique_name="%s"' % MAIN_PKG, 'package/unique_name="%s"' % QA_PKG)
    qa = re.sub(r'^package/name=".*"$', 'package/name="%s"' % QA_NAME, qa, count=1, flags=re.M)
    qa = re.sub(r'^export_path=".*"$', 'export_path="%s"' % QA_APK, qa, count=1, flags=re.M)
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


def main() -> int:
    a = sys.argv[1:]
    if not a:
        print(__doc__)
        return 2
    cmd = a[0]
    if cmd == "build":
        return build()
    if cmd == "install":
        print(adb("install", "-r", str(ROOT / QA_APK)).stdout.decode().strip())
        return 0
    if cmd == "seed" and len(a) >= 2:
        return seed(int(a[1]), int(a[2]) if len(a) > 2 else 1)
    if cmd == "launch":
        adb("shell", "monkey", "-p", QA_PKG, "-c", "android.intent.category.LAUNCHER", "1")
        return 0
    if cmd == "uninstall":
        print(adb("uninstall", QA_PKG, check=False).stdout.decode().strip())
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    os.chdir(ROOT)
    sys.exit(main())
