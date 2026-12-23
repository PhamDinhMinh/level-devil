#!/usr/bin/env python3
"""Store export without bot, validator, QA or design data (W01-027, W01-028) and its check (W01-029).

  python3 -I tools/android/store_export.py build [--keep]   build/store/level-devil-2-store-unsigned.apk + its record
  python3 -I tools/android/store_export.py check APK|AAB    check any export (file list and strings)

build works on a copy of the project in a temporary folder; this repository is never changed:
1. copies the files git knows, without tests, tools, qa, docs, design;
2. takes out core/validation/ and scenes/debug/, puts a do-nothing autoload in place of autoload/perf_trace.gd and
   strips the design fields from data/levels/*.tres and from their classes;
3. loads every level and adds every stage to the tree once, and lets the game boot; any script error stops the build;
4. exports a release APK, unsigned (signing and the final package id are Phase 6), and runs the check on it.
The check reads scripts too: Godot packs them with zstd and masks their names, so a plain search would find nothing.
Python 3.14+ or the `zstd` command is needed.
"""
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "build" / "store"
APK = OUT / "level-devil-2-store-unsigned.apk"
SKIP = ("tests/", "tools/", "qa/", "docs/", "design/", "art/brand/", ".claude/", "core/validation/", "scenes/debug/")
FIELDS = ("difficulty", "teaching_goal", "mechanic", "tags", "par_time_s", "expected_deaths", "solution", "naive_dies")
LICENCES = ("OFL_PixelifySans.txt", "OFL_Silkscreen.txt", "OFL_NotoSans.txt")
BAD_PATHS = ("core/validation/", "scenes/debug/", "/qa/", "/tests/", "/tools/", "/docs/", "/design/")
BAD_WORDS = ("SolutionBot", "LevelValidator", "DifficultyEstimator", "QaSpec", "StageGeometry", "perf_autoplay",
             "_autoplay_r3", "QA_EVENT", "PERF_R3", "teaching_goal", "par_time_s", "expected_deaths", "naive_dies", "mechanic")
SMOKE = """extends Node
func _ready() -> void:
	var stages := 0
	for n in range(1, 1000):
		if not ResourceLoader.exists("res://data/levels/l%03d.tres" % n):
			break
		var def := load("res://data/levels/l%03d.tres" % n) as LevelDef
		assert(def.has_content())
		for sd in def.stages:
			var s: Node = load(sd.scene).instantiate()
			add_child(s)
			await get_tree().physics_frame
			await get_tree().physics_frame
			s.queue_free()
			await get_tree().process_frame
			stages += 1
	print("STORE_SMOKE_OK %d" % stages)
	get_tree().quit()
"""


def godot(proj: Path, *args: str, timeout: int = 300, home: Path | None = None) -> str:
    env = dict(os.environ, HOME=str(home)) if home else None      # a home of its own: no save on this Mac is touched
    r = subprocess.run(["godot", "--headless", "--path", str(proj), *args], capture_output=True, text=True,
                       timeout=timeout, env=env)
    out = r.stdout + r.stderr
    bad = [l for l in out.splitlines() if re.search(r"SCRIPT ERROR|Parse Error|Assertion failed|Failed to load|Cannot open file", l)]
    if r.returncode != 0 or bad:
        sys.exit("godot %s failed (rc %d):\n%s" % (" ".join(args), r.returncode, "\n".join(bad or out.splitlines()[-25:])))
    return out


def stage_copy(dst: Path) -> None:
    names = subprocess.run(["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=ROOT,
                           capture_output=True, check=True).stdout.decode().split("\0")
    for n in names:
        if n and not n.startswith(SKIP) and (ROOT / n).is_file():
            (dst / n).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / n, dst / n)
    if (ROOT / ".godot" / "imported").is_dir():      # saves importing every picture and sound again
        shutil.copytree(ROOT / ".godot" / "imported", dst / ".godot" / "imported")
    shutil.copy2(ROOT / "tools/android/store/perf_trace.gd.txt", dst / "autoload/perf_trace.gd")
    for p in sorted((dst / "data/levels").glob("*.tres")):
        lines = p.read_text(encoding="utf-8").splitlines()
        p.write_text("\n".join(l for l in lines if l.split(" = ")[0] not in FIELDS) + "\n", encoding="utf-8")
    for name in ("level_def", "stage_def"):
        p = dst / ("core/defs/%s.gd" % name)
        text = re.sub(r"^@export\S*(\([^)]*\))? ?var (%s)\b.*\n" % "|".join(FIELDS), "", p.read_text(encoding="utf-8"), flags=re.M)
        text = re.sub(r"^## Highest stage difficulty.*\nfunc difficulty\(\).*\n(?:\t.*\n?)+", "", text, flags=re.M)
        p.write_text(text, encoding="utf-8")
    preset = (ROOT / "tools/android/export_presets.template.cfg").read_text(encoding="utf-8")
    preset = re.sub(r"^package/signed=.*$", "package/signed=false", preset, flags=re.M)
    (dst / "export_presets.cfg").write_text(preset, encoding="utf-8")


def unzstd(data: bytes, size: int) -> bytes:
    try:
        from compression import zstd
        return zstd.decompress(data)
    except ImportError:
        return subprocess.run(["zstd", "-dc"], input=data, capture_output=True, check=True).stdout


def readable(name: str, data: bytes) -> bytes:
    """A compiled script unpacked, with its masked UTF-32 names as plain text at the end; other files as they are."""
    if not name.endswith(".gdc"):
        return data
    if data[:4] != b"GDSC":
        sys.exit("%s: not a compiled script this tool can read" % name)
    size = int.from_bytes(data[8:12], "little")
    body = unzstd(data[12:], size) if size else data[12:]
    plain = bytes(b ^ 0xB6 for b in body)
    names = b"\n".join(m.group().replace(b"\0", b"") for m in re.finditer(rb"(?:[\x20-\x7e]\0\0\0){3,}", plain))
    return body + b"\n" + names


def check(path: str, record: Path | None = None) -> int:
    found, files, ofl, scripts, levels = [], [], set(), 0, 0
    with zipfile.ZipFile(path) as z:
        for i in z.infolist():
            files.append("%d %s" % (i.file_size, i.filename))
            if any(b in "/" + i.filename for b in BAD_PATHS):
                found.append("file %s" % i.filename)
            base = i.filename.rsplit("/", 1)[-1]
            if base in LICENCES and z.read(i).startswith(b"Copyright"):
                ofl.add(base)
            if "assets/" in i.filename:
                data = readable(i.filename, z.read(i))
                scripts += i.filename.endswith(".gdc")
                found += ["string %s in %s" % (w, i.filename) for w in BAD_WORDS if re.search(rb"(?<![a-z])%s(?![a-z])" % w.encode(), data)]
                if re.search(r"(-|/)l\d{3}\.t?res$", i.filename):          # exported level data: export-<hash>-lNNN.res
                    levels += 1
                    found += ["design field %s in %s" % (w, i.filename) for w in FIELDS if re.search(rb"\b%s\b" % w.encode(), data)]
    found += ["missing licence %s" % n for n in LICENCES if n not in ofl]
    if not scripts or not levels:
        found.append("no compiled scripts or no level data found: wrong file, or a format this check does not know")
    if record:
        digest = hashlib.sha256(Path(path).read_bytes()).hexdigest()
        record.write_text(json.dumps({"file": Path(path).name, "sha256": digest, "findings": found, "files": files}, indent=1))
    for f in found[:40]:
        print("  " + f)
    print("%s: %d files, %d scripts and %d levels read, %d finding(s)" % (path, len(files), scripts, levels, len(found)))
    return 1 if found else 0


def build(keep: bool) -> int:
    tmp = Path(tempfile.mkdtemp(prefix="ld2-store-"))
    try:
        stage_copy(tmp)
        godot(tmp, "--import")
        (tmp / "smoke.gd").write_text(SMOKE)
        (tmp / "smoke.tscn").write_text('[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://smoke.gd" id="1"]\n'
                                        '[node name="Smoke" type="Node"]\nscript = ExtResource("1")\n')
        home = tmp.with_name(tmp.name + "-home")
        home.mkdir()
        out = godot(tmp, "res://smoke.tscn", "--fixed-fps", "60", home=home)
        ok = re.search(r"STORE_SMOKE_OK (\d+)", out)
        if not ok:
            sys.exit("the stripped game did not load every stage:\n" + out[-2000:])
        print("stripped copy: %s stages load" % ok.group(1))
        for f in tmp.glob("smoke.*"):
            f.unlink()
        godot(tmp, "--quit-after", "240", home=home)
        print("stripped copy: the game boots")
        OUT.mkdir(parents=True, exist_ok=True)
        APK.unlink(missing_ok=True)
        godot(tmp, "--export-release", "Android", str(APK), timeout=600)
        if not APK.exists():
            sys.exit("export wrote no APK")
        return check(str(APK), OUT / "store_export_record.json")
    finally:
        shutil.rmtree(tmp.with_name(tmp.name + "-home"), ignore_errors=True)
        if keep:
            print("copy kept: %s" % tmp)
        else:
            shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["build"]:
        sys.exit(build("--keep" in a))
    if a[:1] == ["check"] and len(a) == 2:
        sys.exit(check(a[1]))
    print(__doc__)
    sys.exit(2)
