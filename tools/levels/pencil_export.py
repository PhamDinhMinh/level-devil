#!/usr/bin/env python3
"""Pencil cards from the stage spec (Phase 4.2.1 M3). No geometry is typed by hand.

  python3 -I tools/levels/pencil_export.py 9            # all stages of Level 009
  python3 -I tools/levels/pencil_export.py 9 2,3        # some stages
  add --no-run to reuse the last snapshots (tests/output/snap/)

1. tools/levels/stage_snapshot.tscn plays each stage's solution headless (the same SolutionBot as the
   tests) and records what the game shows at rest, after each trap burst and at the clear: terrain,
   disguised pieces, stone blocks, spike rows, springs, domes, tiles, embers, doors, Nib (pose, body
   scale), the trigger zones, every trap fire with its frame, and Nib's route.
2. This tool turns that into the `sp` object that the R2.1 renderer reads (`R21.card(dest, sp)`,
   Pencil text node P179g9): the Player view at rest, two triggered views, a DEV view with the zones,
   R/A labels from the spec `map`, the solution line and the fire timings, and DEV notes from the spec
   (`why`, `map`, `wrong`, `decisions`, par, tier).
3. It writes design/specs/lNNN.json (the cards' data, versioned) and design/specs/lNNN.pencil.js: one
   self-contained `execute` snippet per level. In Pencil: run the snippet with DEST set to the target
   frame id; it rebuilds the cards with R21.card and prints their ids. Re-export after any spec change:
   the cards are regenerated, never patched by hand.

Overrides (spec stage key "views", kept in the spec so a re-export never loses them):
  "views": {"frames": [f2, f3],            # snapshot frames of the two triggered views (default: the
                                           # last burst of the first half of the run, and the last burst)
            "dev_on": 1,                   # which view carries the DEV overlay (0-2, default 1)
            "captions": ["…", "…", "…"],   # replace the generated captions
            "notes": ["…"]}                # extra DEV notes
"""
import hashlib
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import build_batch01 as gen  # noqa: E402

SNAP_DIR = os.path.join(ROOT, "tests", "output", "snap")
OUT_DIR = os.path.join(ROOT, "design", "specs")
R21_NODE = "P179g9"


def snapshot(level, idx, frames):
    os.makedirs(SNAP_DIR, exist_ok=True)
    out = os.path.join(SNAP_DIR, "l%03d_s%02d.json" % (level, idx))
    cmd = ["godot", "--headless", "--path", ROOT, "res://tools/levels/stage_snapshot.tscn", "--fixed-fps", "60",
           "--", "--stage=%d,%d" % (level, idx), "--out=" + out]
    if frames:
        cmd.append("--frames=" + ",".join(str(f) for f in frames))
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
    line = [x for x in r.stdout.split("\n") if x.startswith("SNAPSHOT")]
    if not line:
        sys.exit("snapshot failed for %03d·%d:\n%s" % (level, idx, (r.stdout + r.stderr)[-2000:]))
    print(line[0])
    with open(out) as f:
        return json.load(f)


def ids_of(st):
    """trap / node name → ["R1", "A2"] from the spec map."""
    out = {}
    for rid, _ref, nodes, _status in st.get("map", []):
        for n in nodes:
            out.setdefault(n, []).append(rid)
    return out


def tag(name, ids):
    return "%s %s" % ("/".join(ids[name]), name) if name in ids else name


def secs(f):
    return "%.2f s" % (f / 60.0)


def pick_views(snap, views):
    snaps = snap["snapshots"]
    by_frame = {s["frame"]: s for s in snaps}
    want = views.get("frames")
    if want:
        picked = [by_frame[f] for f in want if f in by_frame]
        if len(picked) == len(want):
            return [snaps[0]] + picked
    bursts = [s for s in snaps if s["why"] == "burst"]
    if not bursts:
        end = [s for s in snaps if s["frame"] > 0]
        return [snaps[0]] + (end[-2:] if len(end) >= 2 else end * 2 or [snaps[0], snaps[0]])
    half = bursts[: max(1, (len(bursts) + 1) // 2)]
    return [snaps[0], half[-1], bursts[-1]]


def room(s):
    """A snapshot → the R21 state lists (world coords; R21 adds its 152 pt margin)."""
    nib = dict(s["nib"])
    nib.pop("alive", None)
    if nib.get("sx") == 1:
        nib.pop("sx")
    if nib.get("sy") == 1:
        nib.pop("sy")
    if not nib.get("fl"):
        nib.pop("fl", None)
    if not nib.get("gf"):
        nib.pop("gf", None)
    return {
        "terrain": [{"x": t["x"], "y": t["y"], "w": t["w"], "h": t["h"], "top": t["top"], "bot": t["bot"],
                     "n": t.get("n", "Terrain"), "k": t["k"]} for t in s["terrain"] if t["y"] < 720],
        "blocks": s["blocks"], "spikes": [dict(x, nm=x["k"]) for x in s["spikes"]],
        "springs": s["springs"], "doors": s["doors"],
        "domes": [{"x": d["x"], "y": d["y"], "w": d["w"], "h": d["h"], "flip": d["flip"], "n": d["n"], "k": d["k"]}
                  for d in s["domes"]],
        "tiles": s["tiles"], "embers": s["embers"], "saws": s.get("saws", []),
        "oneways": s.get("oneways", []), "nib": nib,
    }


def keyed(r):
    """Give every piece a key from its content, so views can be diffed against the Player view."""
    out = dict(r)
    for k in ("terrain", "spikes", "blocks", "embers", "doors", "springs", "tiles", "domes", "saws", "oneways"):
        items = []
        for e in r[k]:
            e = {a: (round(b, 1) if isinstance(b, float) else b) for a, b in e.items()}
            e["n"] = e.get("n") or e.get("k")
            body = json.dumps({a: b for a, b in e.items() if a != "k"}, sort_keys=True)
            e["k"] = k[:2] + hashlib.md5(body.encode()).hexdigest()[:6]
            items.append(e)
        out[k] = items
    return out


def anchor(s, name):
    for kind in ("domes", "blocks", "tiles", "terrain", "springs", "spikes", "saws"):
        for e in s[kind]:
            if e.get("k") == name:
                return e["x"], e["y"]
    for d in s["doors"]:
        if d.get("k") == name:
            return d["x"] - 15, d["y"] - 48
    return None


def route_path(route):
    pts, last = [], None
    for x, y in route:
        if last is None or abs(x - last[0]) + abs(y - last[1]) >= 10:
            pts.append((x, y - 20))
            last = (x, y)
    if len(pts) < 2:
        return None
    # a wrap through a room edge starts a new subpath (no line across the room)
    out = ["M%g %g" % pts[0]]
    for a, b in zip(pts, pts[1:]):
        out.append(("M%g %g" if abs(b[0] - a[0]) > 300 or abs(b[1] - a[1]) > 300 else "L%g %g") % b)
    return " ".join(out)


def build_sp(level, idx, st, snap, spec):
    views = st.get("views", {})
    ids = ids_of(st)
    picked = pick_views(snap, views)
    fires = snap["fires"]
    caps = []
    prev = -1
    for i, s in enumerate(picked):
        if i == 0:
            caps.append("1 · Player view at rest (frame 0): every hidden piece looks like terrain")
            continue
        fired = []
        for f, n in fires:
            if prev < f <= s["frame"] and tag(n, ids) not in fired:
                fired.append(tag(n, ids))
        caps.append("%d · %s (frame %d): %s" % (i + 1, secs(s["frame"]), s["frame"],
                                                 "fired " + ", ".join(fired) if fired else "no new trap"))
        prev = s["frame"]
    for i, c in enumerate(views.get("captions", [])[:3]):
        caps[i] = c
    dev_on = int(views.get("dev_on", 1))
    # the Player view is the base; the other views carry only what differs (R21.merge rm / add by key)
    kinds = ("terrain", "spikes", "blocks", "embers", "doors", "springs", "tiles", "domes", "saws", "oneways")
    rooms = [keyed(room(s)) for s in picked]
    base = {k: rooms[0][k] for k in kinds}
    base_keys = {e["k"] for k in kinds for e in base[k]}
    states = []
    for i, r in enumerate(rooms):
        keys = {e["k"] for k in kinds for e in r[k]}
        states.append({"name": ["Player view", "Triggered view", "Late view"][i], "cap": caps[i],
                       "rm": sorted(base_keys - keys),
                       "add": {k: [e for e in r[k] if e["k"] not in base_keys] for k in kinds if
                               any(e["k"] not in base_keys for e in r[k])}, "nib": r["nib"]})
    zones = []
    for z in snap["zones"]:
        zones.append({"x": z["x"], "y": z["y"], "w": max(z["w"], 4), "h": max(z["h"], 4), "t": tag(z["trap"], ids)})
    labels = []
    seen = set()
    rest = picked[0]
    for rid, _ref, nodes, _st in st.get("map", []):
        for n in nodes:
            if n.startswith("@") or (rid, n) in seen:
                continue
            a = anchor(rest, n)
            if a and n not in [z["trap"] for z in snap["zones"]]:
                labels.append({"x": a[0], "y": max(64, a[1] - 34), "t": "%s %s" % (rid, n)})
                seen.add((rid, n))
            break
    sol = []
    g = route_path(snap["route"])
    if g:
        sol.append({"g": g, "t": "solution (bot, %s)" % secs(snap["end_frame"]), "lx": snap["spawn"][0] - 20,
                    "ly": max(64, snap["spawn"][1] - 110)})
    sd = st["def"]
    # the stage line: the R/A summary (as on the approved boards), else the teaching goal
    line = " · ".join("%s %s" % (m[0], m[1][0].lower() + m[1][1:]) for m in st.get("map", [])) or sd["goal"]
    notes = []
    if st.get("why"):
        notes.append("Why harder: " + st["why"])
    for rid, ref, nodes, status in st.get("map", []):
        notes.append("%s %s · %s → %s" % (rid, status, ref, ", ".join(nodes)))
    order = []
    for f, n in fires:
        order.append("%s %s" % (tag(n, ids), secs(f)))
    if order:
        notes.append("Fires on the solution run: " + " → ".join(order))
    notes.append("Par %g s · bot clear %s · deaths expected %d–%d · tier D%d" % (
        sd["par"], secs(snap["result"]["frames"]), sd["deaths"][0], sd["deaths"][1], sd["difficulty"]))
    for w in st.get("wrong", []):
        notes.append("Wrong (must die, suite 19): " + w[0])
    for d in st.get("decisions", []):
        notes.append("Decision: " + d)
    notes += views.get("notes", [])
    notes.append("Generated by tools/levels/pencil_export.py from tools/levels/batch*/l%03d.py: edit the spec "
                 "(or its \"views\"), never this card." % level)
    sp = {
        "id": "%03d·%d" % (level, idx), "title": st.get("name", "Stage %d" % idx), "tier": "D%d" % sd["difficulty"],
        "line": line, "stage": idx,
        "base": base,
        "states": states, "dev": {"on": min(max(dev_on, 0), 2), "zones": zones, "sol": sol, "labels": labels},
        "notes": notes,
    }
    if st.get("props", {}).get("hud_solid_progress"):
        # Stage.hud_solid_progress: the HUD fills the stage-progress chip opaque (HUD_FILL over SKY, pre-blended), as
        # the game draws it; the renderer (R21.HUD_SOLID) overrides the overlay chip's fill on this card only.
        sp["hud_solid"] = True
    return sp


def snippet(level, sps):
    body = json.dumps(sps, separators=(",", ":"), ensure_ascii=False)
    return ("eval(Get(\"%s\").content);var SPS=%s;var DEST=typeof DEST_ID!==\"undefined\"?DEST_ID:\"__DEST__\";"
            "SPS.forEach(function(sp){Print(sp.id,R21.card(DEST,sp));});\n" % (R21_NODE, body))


def main(argv):
    run = "--no-run" not in argv
    a = [x for x in argv if not x.startswith("--")]
    if not a:
        print(__doc__)
        return 2
    level = int(a[0])
    spec = gen.load_spec(level)
    want = [int(x) for x in a[1].split(",")] if len(a) > 1 else list(range(1, len(spec.STAGES) + 1))
    sps = []
    for idx in want:
        st = spec.STAGES[idx - 1]
        frames = st.get("views", {}).get("frames", [])
        if run:
            snap = snapshot(level, idx, frames)
        else:
            with open(os.path.join(SNAP_DIR, "l%03d_s%02d.json" % (level, idx))) as f:
                snap = json.load(f)
        if not snap["result"]["ok"]:
            print("WARNING %03d·%d: the solution did not clear (%s): the card shows the run as it went"
                  % (level, idx, snap["result"]["reason"]))
        sps.append(build_sp(level, idx, st, snap, spec))
    os.makedirs(OUT_DIR, exist_ok=True)
    suffix = "" if len(want) == len(spec.STAGES) else "_s" + "_".join(map(str, want))
    jpath = os.path.join(OUT_DIR, "l%03d%s.json" % (level, suffix))
    with open(jpath, "w") as f:
        json.dump({"level": level, "generated_by": "tools/levels/pencil_export.py", "cards": sps}, f, indent=1,
                  ensure_ascii=False)
        f.write("\n")
    spath = os.path.join(OUT_DIR, "l%03d%s.pencil.js" % (level, suffix))
    with open(spath, "w") as f:
        f.write(snippet(level, sps))
    print(os.path.relpath(jpath, ROOT))
    print(os.path.relpath(spath, ROOT), "(%d bytes)" % os.path.getsize(spath))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
