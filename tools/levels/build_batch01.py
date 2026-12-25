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
  python3 -I tools/levels/build_batch01.py 1-10     # a range
  python3 -I tools/levels/build_batch01.py --check 1-10
                                                    # write nothing: exit 1 if any output differs from the
                                                    # spec or a map / wrong / solution key is broken
"""
import importlib.util
import json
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
REQUIRE = {"any": 0, "grounded": 1, "airborne": 2, "jump": 3, "landed": 4, "floor": 5, "ceiling": 6}
# Phase 4.3 (Batch 03): enum params by name (control_rule fire_flight). An int value passes through.
ENUMS = {
    "fire_flight": {"keep": -1, "off": 0, "on": 1},
}


class V2(tuple):
    pass


class R2(tuple):
    pass


class Poly(tuple):
    """A convex polygon of points (a slope of the terrain, stage key "slopes")."""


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


def ramp(x0, y0, x1, y1, bottom=ROOM_H):
    """Batch 09: a slope from the point (x0, y0) to (x1, y1), left to right, solid down to `bottom` (a stage's "slopes" list)."""
    pts = [(x0, y0), (x1, y1), (x1, bottom), (x0, bottom)]
    return Poly(p for i, p in enumerate(pts) if p not in pts[:i])


MAX_SLOPE = 1.0       # rise per pt, as LevelValidator.MAX_SLOPE


def block_polys(st):
    """The polygons of the stage's moving blocks ("polys"), at rest and as step targets."""
    out = []
    for node in st.get("nodes", []):
        p = node[2]
        for shape in [p.get("polys", [])] + [s["polys"] for s in p.get("steps", []) + p.get("switch_steps", []) if "polys" in s]:
            if [len(q) for q in shape] != [len(q) for q in p.get("polys", [])]:
                raise ValueError("%s: a step's \"polys\" needs as many polygons and points as the block" % node[1])
            out += shape
    return out


def slope_errors(st):
    """What is wrong with the stage's "slopes": points, convexity, steepness of its tops."""
    errs = []
    for poly, walk in [(p, True) for p in st.get("slopes", [])] + [(p, False) for p in block_polys(st)]:
        n = len(poly)
        if n < 3 or any(len(p) != 2 for p in poly):
            errs.append("slope %r: want at least 3 points (x, y)" % (tuple(poly),))
            continue
        turns = []
        for i in range(n):
            (ax, ay), (bx, by), (cx, cy) = poly[i], poly[(i + 1) % n], poly[(i + 2) % n]
            turns.append((bx - ax) * (cy - by) - (by - ay) * (cx - bx))
        if not (all(q > 0 for q in turns) or all(q < 0 for q in turns)):
            errs.append("slope %r: not a convex polygon" % (tuple(poly),))
            continue
        mx, my = sum(p[0] for p in poly) / n, sum(p[1] for p in poly) / n
        for i in range(n):
            (ax, ay), (bx, by) = sorted((poly[i], poly[(i + 1) % n]))
            if walk and bx > ax and my > ay + (by - ay) * (mx - ax) / (bx - ax) and abs(by - ay) > MAX_SLOPE * (bx - ax) + 0.01:
                errs.append("slope %r: top steeper than %.1f (Nib slides off)" % (tuple(poly), MAX_SLOPE))
    return errs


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
    if isinstance(val, Poly):
        return "PackedVector2Array(%s)" % ", ".join(num(c) for p in val for c in p)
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
        if val and all(isinstance(x, Poly) for x in val):
            return "Array[PackedVector2Array]([%s])" % ", ".join(gd(x) for x in val)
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
    if st.get("slopes"):
        body.append("slopes = %s" % gd([Poly(p) for p in st["slopes"]]))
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
            if "polys" in props:                  # Batch 09: plain lists of points are enough in a spec
                props["polys"] = [Poly(q) for q in props["polys"]]
            for k in ("steps", "switch_steps"):
                if any("polys" in s for s in props.get(k, [])):
                    props[k] = [dict(s, polys=[Poly(q) for q in s["polys"]]) if "polys" in s else s for s in props[k]]
            if "slant" in props:
                props["slant"] = Poly(props["slant"])
            for k, names in ENUMS.items():
                if isinstance(props.get(k), str):
                    props[k] = names[props[k]]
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
    return out, "\n".join(head + body) + "\n"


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
        "world = %d" % lv.get("world", 1),
        "has_chest = %s" % gd(lv.get("chest", False)),
        "stages = Array[ExtResource(\"2_stage\")]([%s])" % ", ".join('SubResource("%s")' % x for x in ids),
        "schema_version = 2",
        'title_key = "level.l%03d"' % level,
        "teaching_goal = %s" % gd(lv["goal"]),
        "tags = %s" % gd(lv["tags"]),
    ]
    out = os.path.join(ROOT, "data", "levels", "l%03d.tres" % level)
    return out, "\n".join(text) + "\n"


def spec_path(level):
    """Phase 4.2: Level 006–010 specs live in tools/levels/batch02/, Phase 4.3 Level 011–015 in batch03/,
    and so on (same helpers, same output): the first tools/levels/batchNN/lNNN.py found, batch01 first."""
    base = os.path.join(ROOT, "tools", "levels")
    for d in sorted(x for x in os.listdir(base) if x.startswith("batch") and os.path.isdir(os.path.join(base, x))):
        path = os.path.join(base, d, "l%03d.py" % level)
        if os.path.exists(path):
            return path
    return os.path.join(SPECS, "l%03d.py" % level)


def saw(name, center, radius, **kw):
    """Phase 4.3: a saw blade (traps/saw_blade.gd): base patrol (patrol_a / patrol_b / patrol_dir), regrow,
    start_hidden, and a step sequence run on fire (steps=[{"wait": 0.5}, {"radius": 50, "time": 0.4},
    {"roll": 1, "speed": 410}]); the step keys are listed in the script header."""
    props = {"script": "saw_blade", "center": center, "radius": float(radius)}
    props.update(kw)
    return ("trap", name, props)


def flight_rule(name, **kw):
    """Phase 4.3: the flight movement mode (a ControlRule with flight = true and its flap numbers)."""
    props = {"script": "control_rule", "flight": True}
    props.update(kw)
    return ("trap", name, props)


def bumper(name, rect, **kw):
    """Phase 4.3: a turnaround bumper over a stub / block face (traps/bumper.gd): reverses the flight
    auto-run within `margin`; its turns are triggers (fire_with = it; fire_signal "bumped", fire_count n)."""
    props = {"script": "bumper", "rect": rect}
    props.update(kw)
    return ("trap", name, props)


def load_spec(level):
    path = spec_path(level)
    sp = importlib.util.spec_from_file_location("l%03d" % level, path)
    mod = importlib.util.module_from_spec(sp)
    mod.__dict__.update({k: globals()[k] for k in ("v", "r", "t", "tr", "Sn", "Path", "Raw", "U")})
    mod.__dict__.update({k: globals()[k] for k in ("V2", "R2", "ground", "walls", "ref_props", "spikes_up",
                                                     "spikes_down", "ROOM_H", "ramp", "saw", "flight_rule", "bumper")})
    sp.loader.exec_module(mod)
    for st in mod.STAGES:
        sd = st["def"]
        if "lives" in sd:
            sd["solution"] = [x for i, life in enumerate(sd["lives"]) for x in (["life"] if i else []) + list(life)]
    return mod


# ---- Phase 4.2.1 M1: the spec is the single source ---------------------------------------------
# Optional stage keys, read here and never written into the .tscn / .tres (so the scenes of the
# accepted levels stay byte-identical):
#   "slopes": [ramp(x0, y0, x1, y1, bottom) or [(x, y), ...], ...]   Batch 09: convex ground with a sloping top, beside
#            "solids" (this one is written into the scene: Terrain.slopes, only when the stage has it)
#   "map":   [(id, reference text, [node names], status), ...]   R/A mapping (Reference-first, L006+)
#            id R1.. (RETAINED, or "CHANGED (approved <date>)") / A1.. (ADDED) / O1.. (OWN: Batch 17, a level
#            with no reference at all, LEVEL["own_design"] = True); node names must exist in
#            the stage; "@terrain", "@exit" or "@stage.<prop>" name a non-node piece; every trap node of
#            the stage must be listed by some row
#   "wrong": [(label, [bot lines], [traps that must fire]), ...]  each route must die (suite 19); a 4th value "falls" (Batch 16): it does not die, it ends lower than it got, not cleared;
#            "after" (Batch 20, Level 049): the route is played in the life after a naive death, without a Restart (the ghost of that death is in the room), and must die
#   def "lives": [[bot lines], ...]   Batch 20 (Level 049), instead of "solution": a stage that cannot be cleared without dying. Each list is one
#            life, each but the last ends in a death. They become the stage's solution, joined by the bot line `life`, so whatever plays a
#            solution (suite 19, the soak, the device play, the cards) plays the lives in their order
#   "why":   "why ours is harder" (one or two sentences)
#   "decisions": ["owner decision or finding → change", ...]
#   "views": {...}   Pencil card overrides (tools/levels/pencil_export.py)
# Level keys: LEVEL["name"], LEVEL["reference"] (e.g. "reference L9"), LEVEL["names"] (stage names).
# The generator also writes qa/levels/lNNN.json: solutions, wrong routes and mapping for the QA tools
# (suite 19, the device replay, the batch report). qa/ is debug/QA data: excluded from the release export.
QA_DIR = os.path.join(ROOT, "qa", "levels")
MAP_FROM = 6          # Reference-first (mandatory from Level 006): a stage without "map" is an error
SPECIAL = ("@terrain", "@exit", "@stage.", "@spawn")


def _syntax(lines):
    """The SolutionBot grammar (core/validation/solution_bot.gd check_syntax)."""
    bad = []
    nargs = {"to": 1, "dir": 1, "press": 1, "wait": 1, "jump": 1, "aim": 1, "stay": 2, "alt": 1, "fly": 2, "hover": 3, "flag": 1, "from": 1, "who": 1, "see": 3, "close": 2, "down": 1, "up": 1,
             "glide": 1, "rim": 1, "hang": 3, "turn": 1, "led": 1,
             "sunk": 1, "level": 2,          # Batch 17 (Level 046): sunk N, level NAME Y
             "still": 1,                     # Batch 18 (Level 047): still N = no Left / Right for N frames
             "shown": 1, "gone": 1,          # Batch 19 (Level 048): shown NAME / gone NAME (a Mirage's pieces)
             "fired": 1}                     # Batch 20 (Level 049): fired NAME[,NAME]
    opt = {"hop", "grounded", "clear", "tick", "ghost_gone", "life"}      # Batch 20 (Level 049): ghost_gone takes nothing
    for raw in lines:
        line = raw.split("#")[0].strip()
        if not line:
            continue
        op, *a = line.split()
        if op in nargs:
            if len(a) != nargs[op] or (op in ("dir", "press") and a[0] not in ("r", "l", "0")):
                bad.append(raw)
            elif op == "see":            # Batch 12: see NAME X r|l (a Walker passes X)
                if a[2] not in ("r", "l") or not a[1].replace(".", "", 1).lstrip("-").isdigit():
                    bad.append(raw)
            elif op == "close":          # Batch 15: close NAME D (a SkipPiece is that near)
                if not a[1].replace(".", "", 1).lstrip("-").isdigit():
                    bad.append(raw)
            elif op == "level":          # Batch 17 (Level 046): level NAME Y
                if not a[1].replace(".", "", 1).lstrip("-").isdigit():
                    bad.append(raw)
            elif op not in ("dir", "press", "flag", "from", "who", "fired", "shown", "gone"):
                try:
                    [float(q) for q in a]
                except ValueError:
                    bad.append(raw)
        elif op == "meet":               # Batch 14: meet OFF [X] (044·1)
            if len(a) not in (1, 2) or not all(q.replace(".", "", 1).lstrip("-").isdigit() for q in a):
                bad.append(raw)
        elif op == "ship":                   # Batch 14: ship X Y [slop [speed]] (ShipRide)
            if not 2 <= len(a) <= 4 or not all(q.lstrip("-").replace(".", "", 1).isdigit() for q in a):
                bad.append(raw)
        elif op in opt or op in ("launched", "traded", "through"):      # Batch 17 (Level 046): through
            if len(a) > (0 if op in ("launched", "traded", "through", "life") else 1):
                bad.append(raw)
        else:
            bad.append(raw)
    return bad


def check_meta(level, spec):
    """Errors in the optional keys: R/A mapping, wrong routes, solution grammar."""
    errs = []
    for i, st in enumerate(spec.STAGES, start=1):
        sid = "%03d·%d" % (level, i)
        names = {n[1] for n in st["nodes"]}
        traps = {n[1] for n in st["nodes"] if n[0] == "trap"}
        errs += ["%s %s" % (sid, e) for e in slope_errors(st)]
        for b in _syntax(st["def"]["solution"]):
            errs.append("%s solution: bad line %r" % (sid, b))
        if "lives" in st["def"] and (len(st["def"]["lives"]) < 2 or not all(st["def"]["lives"])):
            errs.append("%s lives: want two or more routes (a stage that is cleared in one life has a \"solution\")" % sid)
        rows = st.get("map")
        if rows is None:
            if level >= MAP_FROM:
                errs.append("%s: no \"map\" (Reference-first R/A mapping is mandatory from Level %03d)" % (sid, MAP_FROM))
        else:
            seen = {"R": [], "A": [], "O": []}
            mapped = set()
            for row in rows:
                if len(row) != 4:
                    errs.append("%s map row %r: want (id, reference, [nodes], status)" % (sid, row))
                    continue
                rid, ref, nodes, status = row
                k = rid[:1]
                if k not in seen or not rid[1:].isdigit():
                    errs.append("%s map: bad id %r" % (sid, rid))
                    continue
                seen[k].append(int(rid[1:]))
                if k == "R" and not (status == "RETAINED" or status.startswith("CHANGED (approved")):
                    errs.append("%s map %s: status %r (R rows are RETAINED or CHANGED (approved …))" % (sid, rid, status))
                if k == "A" and status != "ADDED":
                    errs.append("%s map %s: status %r (A rows are ADDED)" % (sid, rid, status))
                if k == "O" and (status != "OWN" or not spec.LEVEL.get("own_design")):
                    errs.append("%s map %s: status %r (O rows are OWN, only in a level with LEVEL[\"own_design\"])" % (sid, rid, status))
                if k == "O" and not ref.strip():
                    errs.append("%s map %s: empty rule text" % (sid, rid))
                if k == "R" and not ref.strip():
                    errs.append("%s map %s: empty reference text" % (sid, rid))
                if not nodes:
                    errs.append("%s map %s: no node" % (sid, rid))
                for n in nodes:
                    if n.startswith(SPECIAL):
                        continue
                    if n not in names:
                        errs.append("%s map %s: node %r not in the stage" % (sid, rid, n))
                    mapped.add(n)
            for k in ("R", "A", "O"):
                if sorted(seen[k]) != list(range(1, len(seen[k]) + 1)):
                    errs.append("%s map: %s ids not 1..n without gaps or repeats: %s" % (sid, k, sorted(seen[k])))
            if not seen["R"] and not spec.LEVEL.get("own_design"):      # Level 030: our own design has no reference to keep
                errs.append("%s map: no R row (Reference-first keeps every reference trap)" % sid)
            for n in sorted(traps - mapped):
                errs.append("%s map: trap node %r is in no R/A row" % (sid, n))
        if level >= MAP_FROM and not st.get("wrong"):
            errs.append("%s: no \"wrong\" route (every stage from Level %03d keeps its skip checks)" % (sid, MAP_FROM))
        for w in st.get("wrong", []):
            if len(w) not in (2, 3, 4) or not w[1] or (len(w) == 4 and w[3] not in ("falls", "after")):
                errs.append("%s wrong %r: want (label, [bot lines], [fired traps]) and, for a fall, \"falls\" (or \"after\": played after a naive death)" % (sid, w))
                continue
            for b in _syntax(w[1]):
                errs.append("%s wrong %r: bad line %r" % (sid, w[0], b))
            for n in (w[2] if len(w) > 2 else []):
                if n not in traps:
                    errs.append("%s wrong %r: fired trap %r not a trap node" % (sid, w[0], n))
    return errs


def build_qa(level, spec):
    """qa/levels/lNNN.json: what the QA tools need from the spec (generated, never hand-edited)."""
    stages = []
    for i, st in enumerate(spec.STAGES, start=1):
        sd = st["def"]
        stages.append({
            "id": "l%03d_s%02d" % (level, i),
            "solution": list(sd["solution"]),
            "naive_dies": bool(sd["naive_dies"]),
            **({"lives": len(sd["lives"])} if "lives" in sd else {}),
            "wrong": [{"label": w[0], "route": list(w[1]), "fires": list(w[2]) if len(w) > 2 else [], **({"ends": w[3]} if len(w) > 3 else {})}
                      for w in st.get("wrong", [])],
            "map": [{"id": m[0], "reference": m[1], "nodes": list(m[2]), "status": m[3]}
                    for m in st.get("map", [])],
        })
    out = os.path.join(QA_DIR, "l%03d.json" % level)
    return out, json.dumps({"level": level, "generated_by": "tools/levels/build_batch01.py", "stages": stages},
                           indent=1, ensure_ascii=False) + "\n"


def outputs(n, spec):
    res = [build_scene(n, i, st) for i, st in enumerate(spec.STAGES, start=1)]
    res.append(build_level(n, spec))
    res.append(build_qa(n, spec))
    return res


def main(argv):
    check = "--check" in argv
    nums = []
    for a in argv:
        if a.startswith("--"):
            continue
        if "-" in a:
            lo, hi = a.split("-")
            nums += list(range(int(lo), int(hi) + 1))
        else:
            nums.append(int(a))
    nums = nums or [1]
    bad = 0
    for n in nums:
        spec = load_spec(n)
        errs = check_meta(n, spec)
        for e in errs:
            print("ERROR " + e)
        bad += len(errs)
        for path, text in outputs(n, spec):
            rel = os.path.relpath(path, ROOT)
            old = open(path).read() if os.path.exists(path) else None
            if check:
                if old != text:
                    print("DIFFERS " + rel)
                    bad += 1
                continue
            if old != text:
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with open(path, "w") as f:
                    f.write(text)
            print(rel)
    if check:
        print("check: %d level(s), %s" % (len(nums), "all outputs match the specs" if bad == 0 else "%d problem(s)" % bad))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
