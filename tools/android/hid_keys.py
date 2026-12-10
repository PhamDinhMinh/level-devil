#!/usr/bin/env python3
"""Hold several keys at once on an Android device over adb (no root), for device QA.

`adb shell input keyevent` sends a press and release in one go, so it cannot hold "right"
while pressing "jump". This creates a temporary virtual USB keyboard through /dev/uhid
(the adb `shell` user is in the `uhid` group), plays a timed script of key states, then
destroys the device. Games that read a physical keyboard see real key-down / key-up events.

  python3 -I tools/android/hid_keys.py SCRIPT [--dry-run]

SCRIPT lines (# comments):
  press   <key> [<key> ...]     keys go down (stay down)
  release <key> [<key> ...]     keys go up
  hold    <sec> <key> [...]     press, wait <sec>, release
  wait    <sec>
  clear                         release everything
Keys: right left up down space enter esc a d w s z x  (HID usage ids below)

The device exists only while the script runs: the shell keeps /dev/uhid open on fd 3 and every
event is one `dd` write of the exact struct size (UHID_CREATE2 4380 bytes, UHID_INPUT2 4102).
"""
import os
import struct
import subprocess
import sys
import tempfile

ADB = os.environ.get("ADB") or os.path.expanduser("~/Library/Android/sdk/platform-tools/adb")
UHID_DESTROY, UHID_CREATE2, UHID_INPUT2 = 1, 11, 12
CREATE2_SIZE = 4 + 128 + 64 + 64 + 2 + 2 + 4 + 4 + 4 + 4 + 4096   # 4380
INPUT2_SIZE = 4 + 2 + 4096                                        # 4102
KEYS = {
    "right": 0x4F, "left": 0x50, "down": 0x51, "up": 0x52, "space": 0x2C, "enter": 0x28,
    "esc": 0x29, "a": 0x04, "d": 0x07, "w": 0x1A, "s": 0x16, "z": 0x1D, "x": 0x1B,
}
# Boot keyboard: 1 byte modifiers, 1 reserved, 6 key slots. No LED output report.
REPORT_DESC = bytes.fromhex(
    "05010906a101050719e029e71500250175019508810295017508810195067508"
    "150025650507190029658100c0")


def create_event() -> bytes:
    name = b"QA virtual keyboard".ljust(128, b"\0")
    body = name + b"".ljust(64, b"\0") + b"".ljust(64, b"\0")
    body += struct.pack("<HHIIII", len(REPORT_DESC), 0x03, 0x1234, 0x5678, 1, 0)
    body += REPORT_DESC.ljust(4096, b"\0")
    ev = struct.pack("<I", UHID_CREATE2) + body
    assert len(ev) == CREATE2_SIZE
    return ev


def input_event(keys: set[str]) -> bytes:
    codes = [KEYS[k] for k in sorted(keys)][:6]
    report = bytes([0, 0] + codes + [0] * (6 - len(codes)))
    ev = struct.pack("<IH", UHID_INPUT2, len(report)) + report.ljust(4096, b"\0")
    assert len(ev) == INPUT2_SIZE
    return ev


def compile_script(lines: list[str]) -> list[tuple[str, object]]:
    steps: list[tuple[str, object]] = []
    down: set[str] = set()
    for raw in lines:
        p = raw.split("#", 1)[0].split()
        if not p:
            continue
        cmd, rest = p[0], p[1:]
        for k in (rest[1:] if cmd == "hold" else rest if cmd in ("press", "release") else []):
            if k not in KEYS:
                raise SystemExit("unknown key: " + k)
        if cmd == "press":
            down |= set(rest)
            steps.append(("report", set(down)))
        elif cmd == "release":
            down -= set(rest)
            steps.append(("report", set(down)))
        elif cmd == "hold":
            down |= set(rest[1:])
            steps.append(("report", set(down)))
            steps.append(("wait", float(rest[0])))
            down -= set(rest[1:])
            steps.append(("report", set(down)))
        elif cmd == "clear":
            down = set()
            steps.append(("report", set()))
        elif cmd == "wait":
            steps.append(("wait", float(rest[0])))
        else:
            raise SystemExit("unknown command: " + raw.strip())
    if down:
        steps.append(("report", set()))
    return steps


def main() -> int:
    args = sys.argv[1:]
    if not args:
        print(__doc__)
        return 2
    steps = compile_script(open(args[0], encoding="utf-8").read().splitlines())
    with tempfile.TemporaryDirectory() as d:
        files: dict[frozenset, str] = {}
        with open(os.path.join(d, "create.bin"), "wb") as f:
            f.write(create_event())
        with open(os.path.join(d, "destroy.bin"), "wb") as f:
            f.write(struct.pack("<I", UHID_DESTROY).ljust(CREATE2_SIZE, b"\0"))
        sh = ["exec 3>/dev/uhid", "dd if=/data/local/tmp/hk/create.bin bs=%d count=1 >&3 2>/dev/null" % CREATE2_SIZE, "sleep 1.0"]
        for kind, val in steps:
            if kind == "wait":
                sh.append("sleep %.3f" % val)
                continue
            key = frozenset(val)
            if key not in files:
                files[key] = "r%02d.bin" % len(files)
                with open(os.path.join(d, files[key]), "wb") as f:
                    f.write(input_event(set(val)))
            sh.append("dd if=/data/local/tmp/hk/%s bs=%d count=1 >&3 2>/dev/null" % (files[key], INPUT2_SIZE))
        sh += ["sleep 0.2", "dd if=/data/local/tmp/hk/destroy.bin bs=4 count=1 >&3 2>/dev/null", "exec 3>&-"]
        with open(os.path.join(d, "run.sh"), "w") as f:
            f.write("\n".join(sh) + "\n")
        if "--dry-run" in args:
            print(open(os.path.join(d, "run.sh")).read())
            return 0
        subprocess.run([ADB, "shell", "rm -rf /data/local/tmp/hk && mkdir -p /data/local/tmp/hk"], check=True)
        subprocess.run([ADB, "push", "-q", d + "/.", "/data/local/tmp/hk/"], check=True, stdout=subprocess.DEVNULL)
        return subprocess.run([ADB, "shell", "sh /data/local/tmp/hk/run.sh"]).returncode


if __name__ == "__main__":
    sys.exit(main())
