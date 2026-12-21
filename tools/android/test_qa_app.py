#!/usr/bin/env python3
"""Checks qa_app.py's copy / install / restore against a made-up phone (no device needed).

  python3 tools/android/test_qa_app.py

The fake adb keeps every app's files in memory and can behave like the phone of 2026-12-21 (an install wipes the data),
refuse an install, lose run-as, or damage a copy on the way. The real phone is checked by `qa_app.py selftest-save`.
"""
import hashlib
import os
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import qa_app  # noqa: E402

SAVE = {"save.json": b'{"version": 3}', "save.json.bak": b"old", "settings.cfg": b"[a]\nx=1\n", "log.txt": b"not a save"}
KEPT = {n: b for n, b in SAVE.items() if n != "log.txt"}


class Phone:
    def __init__(self, mode=""):
        self.mode, self.files, self.log = mode, {qa_app.QA_PKG: dict(SAVE), qa_app.MAIN_PKG: {"save.json": b"PLAYER"}}, []
        self.broken = False
        self.times = "firstInstallTime=1\nlastUpdateTime=2\n"

    def __call__(self, *a, data=None, check=True):
        self.log.append(a)
        out, rc = self.answer(a, data)
        return subprocess.CompletedProcess(a, rc, out if isinstance(out, bytes) else out.encode(), b"")

    def answer(self, a, data):
        line = " ".join(a)
        if a[0] == "install":
            assert "--no-incremental" in a, "an incremental install loses other apps when the phone's system restarts"
            if self.mode == "crash":
                self.broken = True
                return "cmd: Can't find service: package", 1
            if self.mode == "refuse":
                return "Failure [INSTALL_FAILED_UPDATE_INCOMPATIBLE]", 1
            if self.mode == "wipe" or qa_app.QA_PKG not in self.files:
                self.files[qa_app.QA_PKG] = {}
            if self.mode == "change":
                self.files[qa_app.QA_PKG]["save.json"] = b"{}"
            return "Success", 0
        if "pm path" in line:
            pkg = a[1].split()[-1]
            if pkg == qa_app.MAIN_PKG and self.broken:
                return "", 1
            return ("package:/data/x", 0) if pkg in self.files else ("", 1)
        if "dumpsys package" in line:
            return self.times, 0
        if a[1] == "echo ready":
            return "ready\n", 0
        if "force-stop" in line:
            return "", 0
        m = re.search(r"run-as (\S+) (?:sh -c '(.*)' && echo __OK__|cat files/(\S+))", line)
        assert m and m[1] == qa_app.QA_PKG, "touched something else: " + line
        f = self.files[m[1]]
        if m[3]:
            return (b"" if self.mode == "damage" else f[m[3]]), 0
        if self.mode == "no-run-as":
            return "run-as: package not debuggable", 1
        cmd = m[2]
        if cmd.endswith("ls"):
            return "\n".join(f) + "\n__OK__", 0
        if cmd.startswith("sha256sum"):
            n = cmd.split("/")[-1]
            return "%s  files/%s\n__OK__" % (hashlib.sha256(f[n]).hexdigest(), n), 0
        n = re.search(r"cat > files/(\S+)$", cmd)[1]
        f[n] = data
        return "__OK__", 0

    def installs(self):
        return sum(a[0] == "install" for a in self.log)


class SaveSafety(unittest.TestCase):
    def go(self, mode, prepare=None):
        with tempfile.TemporaryDirectory() as t:
            os.environ["QAPLAY_DIR"] = t
            apk = Path(t) / "x.apk"
            apk.write_bytes(b"")
            p = qa_app.adb = Phone(mode)
            if prepare:
                prepare(p)
            try:
                rc = qa_app.install(apk=apk)
            except SystemExit as e:
                rc = str(e)
            copies = [f for f in Path(t).glob("*/*") if f.name != "SHA256SUMS"]
            self.assertEqual(p.files[qa_app.MAIN_PKG], {"save.json": b"PLAYER"})
            return p, rc, {f.name: f.read_bytes() for f in copies}

    def saves(self, p):
        return {n: b for n, b in p.files[qa_app.QA_PKG].items() if n in KEPT}

    def test_normal_install_keeps_and_copies(self):
        p, rc, copies = self.go("")
        self.assertEqual((rc, self.saves(p), copies), (0, KEPT, KEPT))

    def test_wiped_data_comes_back(self):
        p, rc, _ = self.go("wipe")
        self.assertEqual((rc, self.saves(p)), (0, KEPT))

    def test_changed_save_comes_back(self):
        p, rc, _ = self.go("change")
        self.assertEqual((rc, self.saves(p)), (0, KEPT))

    def test_refused_install_is_an_error_and_keeps_the_data(self):
        p, rc, _ = self.go("refuse")
        self.assertEqual((rc, self.saves(p)), (1, KEPT))

    def test_no_install_when_the_data_cannot_be_read(self):
        p, rc, _ = self.go("no-run-as")
        self.assertIn("STOP", rc)
        self.assertEqual(p.installs(), 0)

    def test_no_install_when_the_copy_is_damaged(self):
        p, rc, _ = self.go("damage")
        self.assertIn("STOP", rc)
        self.assertEqual(p.installs(), 0)

    def test_main_app_lost_during_the_install_is_reported(self):
        _, rc, _ = self.go("crash")
        self.assertEqual(rc, 1)

    def test_no_install_while_the_main_app_is_broken(self):
        p, rc, _ = self.go("", lambda p: setattr(p, "broken", True))
        self.assertIn("STOP", rc)
        self.assertEqual(p.installs(), 0)

    def test_first_install_needs_no_copy(self):
        p, rc, copies = self.go("", lambda p: p.files.pop(qa_app.QA_PKG))
        self.assertEqual((rc, p.installs(), copies), (0, 1, {}))


if __name__ == "__main__":
    unittest.main()
