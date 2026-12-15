#!/usr/bin/env python3
"""Batch 1 stage builder (Phase 4.1): writes scenes/stages/lNNN/sNN.tscn and data/levels/lNNN.tres
from the stage specs in tools/levels/batch01/lNNN.py.

R3 (2026-12-14): Level 001–005 specs are the R2.1 redesign (Pencil board 50, Design Gate 2026-12-14),
in reference-room world coordinates (room 1296 × 720, view x 8–1288; Pencil board x = world x + 152).
Before R3 the specs were a 1:1 transcription of the Phase 4.1 Pencil boards (design/level-devil.pen, data nodes
DATA_L001..DATA_L005; Design Gate 2026-12-10): tile coordinates x 24 pt, floor row 12 = y 288.
The generated .tscn / .tres files are the source of truth in the game; this tool only keeps them
reproducible. Re-run after changing a spec:

  python3 -I tools/levels/build_batch01.py 1        # one level
  python3 -I tools/levels/build_batch01.py 1 2 3    # several
  python3 -I tools/levels/build_batch01.py 6        # Phase 4.2: Level 006–010 specs in tools/levels/batch02/
"""
import importlib.util
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SPECS = os.path.join(ROOT, "tools", "levels", "batch01")
U = 24.0

SCRIPTS = {
    "stage": "res://core/stage/stage.gd",
    "terrain": "res://core/stage/rect_terrain.gd",
    "exit": "res://interactables/exit_door.gd",
    "spikes": "res://interactables/spikes.gd",
    "spring": "res://interactables/spring.gd",
    "oneway": "res://core/stage/one_way_platform.gd",
}
SPIKE_DIR = {"u": 0, "d": 1, "l": 2, "r": 3}
REQUIRE = {"any": 0, "grounded": 1, "airborne": 2, "jump": 3, "landed": 4}


class V2(tuple):
    pass


class R2(tuple):
    pass


class Path(str):
    pass


class Sn(str):
    pass


class Raw(str):
    pass


def v(x, y):
    return V2((x, y))


def r(x, y, w, h):
    return R2((x, y, w, h))


def t(x, y=None):
    """Tile units to points (one value or a pair)."""
    return x * U if y is None else v(x * U, y * U)


def tr(x, y, w, h):
    """Tile rect to a point rect."""
    return r(x * U, y * U, w * U, h * U)


# ---- R3 reference-room helpers (world pt; room 1296 × 720, walls 0–48 and 1248–1296) ----------
ROOM_H = 720.0


def ground(x, w, y=576.0):
    """A floor body from top y down to the room bottom (pits open to the bottom)."""
    return r(x, y, w, ROOM_H - y)


def walls():
    return [r(0, 0, 48, ROOM_H), r(1248, 0, 48, ROOM_H)]


def ref_props(floor=576.0):
    """Stage properties of a redesigned World 01 stage: fixed reference view, P-S2, Sunset Mint."""
    return {"view_rect": r(8, 0, 1280, 720), "baseline_physics": True, "art_style": Sn("sunset_mint"),
            "main_floor_y": floor}


def spikes_up(name, x, base, n):
    """A 15 pt (tall) spike row standing on `base`, n teeth of 24 pt."""
    return ("spikes", name, {"position": v(x, base - 15.0), "count": n, "tall": True, "visual_hazard": True})


def spikes_down(name, x, ceiling, n):
    return ("spikes", name, {"position": v(x, ceiling), "count": n, "direction": "d", "visual_hazard": True})


def num(f):
    f = float(f)
    return str(int(f)) if f.is_integer() else repr(round(f, 4))


def gd(val):
    if isinstance(val, bool):
        return "true" if val else "false"
    if isinstance(val, Raw):
        return str(val)
    if isinstance(val, Sn):
        return '&"%s"' % val
    if isinstance(val, Path):
        return 'NodePath("%s")' % val
    if isinstance(val, V2):
        return "Vector2(%s, %s)" % (num(val[0]), num(val[1]))
    if isinstance(val, R2):
        return "Rect2(%s)" % ", ".join(num(c) for c in val)
    if isinstance(val, (int, float)):
        return num(val)
    if isinstance(val, str):
        return '"%s"' % val.replace('"', '\\"')
    if isinstance(val, dict):
        return "{\n" + ",\n".join('"%s": %s' % (k, gd(x)) for k, x in val.items()) + "\n}"
    if isinstance(val, list):
        if val and all(isinstance(x, R2) for x in val):
            return "Array[Rect2]([%s])" % ", ".join(gd(x) for x in val)
        if val and all(isinstance(x, V2) for x in val):
            return "Array[Vector2]([%s])" % ", ".join(gd(x) for x in val)
        if val and all(isinstance(x, dict) for x in val):
            return "Array[Dictionary]([%s])" % ", ".join(gd(x) for x in val)
        if val and all(isinstance(x, Path) for x in val):
            return "Array[NodePath]([%s])" % ", ".join(gd(x) for x in val)
        if val and all(isinstance(x, str) for x in val):
            return "PackedStringArray(%s)" % ", ".join(gd(x) for x in val)
        return "[%s]" % ", ".join(gd(x) for x in val)
    raise TypeError(val)


def build_scene(level, idx, st):
    sid = "l%03d_s%02d" % (level, idx)
    ext = {}

    def res(path):
        if path not in ext:
            ext[path] = str(len(ext) + 1)
        return ext[path]

    res(SCRIPTS["stage"])
    res(SCRIPTS["terrain"])
    body = []
    body.append('[node name="Stage%02d" type="Node2D"]' % idx)
    body.append('script = ExtResource("1")')
    body.append('stage_id = &"%s"' % sid)
    body.append("spawn_point = %s" % gd(st["spawn"]))
    if "kill_y" in st:
        body.append("kill_y = %s" % num(st["kill_y"]))
    # R3: stage-level properties (reference room view, P-S2 baseline, art style, floor for the ridges).
    for k, x in st.get("props", {}).items():
        body.append("%s = %s" % (k, gd(x)))
    body.append("")
    body.append('[node name="Terrain" type="Node2D" parent="."]')
    body.append('script = ExtResource("2")')
    body.append("solids = %s" % gd(st["solids"]))
    for node in st["nodes"]:
        kind, name, props = node[0], node[1], dict(node[2])
        position = props.pop("position", None)
        if kind == "trap":
            script = "res://traps/%s.gd" % props.pop("script")
            props.setdefault("trap_id", Sn("%s_%s" % (sid, name.lower())))
            if "zone_require" in props:
                props["zone_require"] = REQUIRE[props["zone_require"]]
            if "stage2_require" in props:
                props["stage2_require"] = REQUIRE[props["stage2_require"]]
            if "hold_require" in props:
                props["hold_require"] = REQUIRE[props["hold_require"]]
            if "toggle_require" in props:
                props["toggle_require"] = REQUIRE[props["toggle_require"]]
            if "switch_require" in props:
                props["switch_require"] = REQUIRE[props["switch_require"]]
            if "approach_require" in props:
                props["approach_require"] = REQUIRE[props["approach_require"]]
        else:
            script = SCRIPTS[kind]
            if kind == "spikes" and "direction" in props:
                props["direction"] = SPIKE_DIR[props["direction"]]
        body.append("")
        typ = "StaticBody2D" if kind == "oneway" else "Node2D"
        body.append('[node name="%s" type="%s" parent="."]' % (name, typ))
        if position is not None:
            body.append("position = %s" % gd(position))
        body.append('script = ExtResource("%s")' % res(script))
        for k, x in props.items():
            if isinstance(x, (str,)) and not isinstance(x, (Sn, Path, Raw)) and k in ("trap_id",):
                x = Sn(x)
            body.append("%s = %s" % (k, gd(x)))
    head = ["[gd_scene load_steps=%d format=3]" % (len(ext) + 1), ""]
    for path, i in ext.items():
        head.append('[ext_resource type="Script" path="%s" id="%s"]' % (path, i))
    head.append("")
    out = os.path.join(ROOT, "scenes", "stages", "l%03d" % level, "s%02d.tscn" % idx)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w") as f:
        f.write("\n".join(head + body) + "\n")
    return out


def build_level(level, spec):
    subs = []
    ids = []
    for i, st in enumerate(spec.STAGES, start=1):
        rid = "Stage_%d" % i
        ids.append(rid)
        sd = st["def"]
        lines = [
            '[sub_resource type="Resource" id="%s"]' % rid,
            'script = ExtResource("2_stage")',
            'id = &"l%03d_s%02d"' % (level, i),
            "index = %d" % i,
            'name_key = "stage.l%03d.s%02d"' % (level, i),
            'scene = "res://scenes/stages/l%03d/s%02d.tscn"' % (level, i),
            "spawn = %s" % gd(st["spawn"]),
            "difficulty = %d" % sd["difficulty"],
            "teaching_goal = %s" % gd(sd["goal"]),
            'mechanic = &"%s"' % sd["mechanic"],
            "tags = %s" % gd(sd["tags"]),
            "par_time_s = %s" % num(sd["par"]),
            "expected_deaths = Vector2i(%d, %d)" % tuple(sd["deaths"]),
            "solution = %s" % gd(sd["solution"]),
            "naive_dies = %s" % gd(sd["naive_dies"]),
        ]
        subs.append("\n".join(lines))
    lv = spec.LEVEL
    text = [
        '[gd_resource type="Resource" script_class="LevelDef" load_steps=%d format=3]' % (len(subs) + 3),
        "",
        '[ext_resource type="Script" path="res://core/defs/level_def.gd" id="1_level"]',
        '[ext_resource type="Script" path="res://core/defs/stage_def.gd" id="2_stage"]',
        "",
        "\n\n".join(subs),
        "",
        "[resource]",
        'script = ExtResource("1_level")',
        "number = %d" % level,
        "world = 1",
        "has_chest = %s" % gd(lv.get("chest", False)),
        "stages = Array[ExtResource(\"2_stage\")]([%s])" % ", ".join('SubResource("%s")' % x for x in ids),
        "schema_version = 2",
        'title_key = "level.l%03d"' % level,
        "teaching_goal = %s" % gd(lv["goal"]),
        "tags = %s" % gd(lv["tags"]),
    ]
    out = os.path.join(ROOT, "data", "levels", "l%03d.tres" % level)
    with open(out, "w") as f:
        f.write("\n".join(text) + "\n")
    return out


def load_spec(level):
    # Phase 4.2: Level 006–010 specs live in tools/levels/batch02/ (same helpers, same output).
    path = os.path.join(SPECS, "l%03d.py" % level)
    if not os.path.exists(path):
        path = os.path.join(ROOT, "tools", "levels", "batch02", "l%03d.py" % level)
    sp = importlib.util.spec_from_file_location("l%03d" % level, path)
    mod = importlib.util.module_from_spec(sp)
    mod.__dict__.update({k: globals()[k] for k in ("v", "r", "t", "tr", "Sn", "Path", "Raw", "U")})
    mod.__dict__.update({k: globals()[k] for k in ("V2", "R2", "ground", "walls", "ref_props", "spikes_up",
                                                     "spikes_down", "ROOM_H")})
    sp.loader.exec_module(mod)
    return mod


if __name__ == "__main__":
    for a in sys.argv[1:] or ["1"]:
        n = int(a)
        spec = load_spec(n)
        for i, st in enumerate(spec.STAGES, start=1):
            print(os.path.relpath(build_scene(n, i, st), ROOT))
        print(os.path.relpath(build_level(n, spec), ROOT))
