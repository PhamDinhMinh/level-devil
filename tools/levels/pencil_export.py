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
            "notes": ["…"],                # extra DEV notes
            "parts": [{"left": 0, "name": "…", …}, …]}   # a room wider than the screen (Stage.room_width): one card for each
                                           # part of 1296 pt from `left`; a part can carry its own frames / dev_on / captions;
                                           # "match": only the map rows, wrong routes and "part ..." decisions that begin with this text; "why": its own
"""
import concurrent.futures
import hashlib
import json
import os
import re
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


def nib_of(n):
    nib = dict(n)
    nib.pop("alive", None)
    if nib.get("sx") == 1:
        nib.pop("sx")
    if nib.get("sy") == 1:
        nib.pop("sy")
    if not nib.get("fl"):
        nib.pop("fl", None)
    if not nib.get("gf"):
        nib.pop("gf", None)
    return nib


def room(s):
    """A snapshot → the R21 state lists (world coords; R21 adds its 152 pt margin)."""
    nib = nib_of(s["nib"])
    if s.get("echoes"):                # Batch 10: the other Nibs of the stage (EchoNib)
        nib["more"] = [nib_of(e) for e in s["echoes"]]
    return {
        "terrain": [dict({"x": t["x"], "y": t["y"], "w": t["w"], "h": t["h"], "top": t["top"], "bot": t["bot"],
                          "n": t.get("n", "Terrain"), "k": t["k"]}, **{a: t[a] for a in ("q", "sl", "ts", "bs", "bk") if a in t})
                    for t in s["terrain"] if t["y"] < 720],
        "blocks": s["blocks"], "spikes": [dict(x, nm=x["k"]) for x in s["spikes"]],
        "springs": s["springs"], "doors": s["doors"],
        "domes": [{"x": d["x"], "y": d["y"], "w": d["w"], "h": d["h"], "flip": d["flip"], "n": d["n"], "k": d["k"]}
                  for d in s["domes"]],
        "tiles": s["tiles"], "embers": s["embers"], "saws": s.get("saws", []),
        "oneways": s.get("oneways", []), "nib": nib,
    }


def framed(r, top):
    """A room taller than the screen (Stage.room_top): the part the camera shows, moved into the 720 pt of a panel. Pieces outside are
    dropped, long ones cut a little beyond the edges."""
    if not top:
        return r
    out = dict(r)
    lo, hi = -60.0, 780.0
    for k in ("terrain", "blocks", "domes", "tiles"):
        rows = []
        for e in r[k]:
            y0, y1 = e["y"] - top, e["y"] - top + e["h"]
            if y1 <= lo or y0 >= hi:
                continue
            c0, c1 = (max(y0, lo), min(y1, hi)) if k == "terrain" and not e.get("q") and not e.get("sl") else (y0, y1)
            e = dict(e, y=c0, h=c1 - c0)
            if "q" in e:
                e["q"] = [[a, b - top] for a, b in e["q"]]
            if "sl" in e:
                e["sl"] = [[[[a, b - top] for a, b in pts], c] for pts, c in e["sl"]]
            rows.append(e)
        out[k] = rows
    for k in ("spikes", "springs", "doors", "embers", "saws", "oneways"):
        rows = []
        for e in r[k]:
            y = e["y"] - top
            reach = e.get("r", 0) + (24 * e["n"] if e.get("d") in ("l", "r") else 48)
            if y + reach <= lo or y - reach >= hi:
                continue
            e = dict(e, y=y)
            if "bl" in e:
                e["bl"] = [e["bl"][0], e["bl"][1] - top] + list(e["bl"][2:])
            rows.append(e)
        out[k] = rows
    out["nib"] = dict(r["nib"], y=r["nib"]["y"] - top)
    return out


def framed_zone(z, top):
    y0, y1 = max(z["y"] - top, 0.0), min(z["y"] - top + z["h"], 720.0)
    return dict(z, y=y0, h=y1 - y0) if y1 - y0 > 0 else None


ROOM_W, MARGIN = 1296.0, 160.0     # the panel shows 152 pt beyond the room on both sides


def part_of(snap, left):
    """The snapshot of a wide room (Stage.room_width) as one screen of it, `left` moved to x 0. Pieces outside the panel are dropped, long
    ones cut a little beyond its edges."""
    lo, hi = left - MARGIN, left + ROOM_W + MARGIN

    def boxes(rows, cut):
        out = []
        for e in rows:
            x0, x1 = e["x"], e["x"] + e["w"]
            if x1 <= lo or x0 >= hi:
                continue
            c0, c1 = (max(x0, lo), min(x1, hi)) if cut and not e.get("q") and not e.get("sl") else (x0, x1)
            e = dict(e, x=c0 - left, w=c1 - c0)
            for a in ("ts", "bs"):
                if a in e:
                    e[a] = [[max(p, lo) - left, min(q, hi) - left] for p, q in e[a] if q > lo and p < hi]
            if "q" in e:
                e["q"] = [[a - left, b] for a, b in e["q"]]
            if "sl" in e:
                e["sl"] = [[[[a - left, b] for a, b in pts], c] for pts, c in e["sl"]]
            out.append(e)
        return out

    def points(rows):
        out = []
        for e in rows:
            reach = e.get("r", 0) + (24 * e["n"] if e.get("d") in ("u", "d") else e.get("w", 48))
            if e["x"] + reach <= lo or e["x"] - e.get("r", 24) >= hi:
                continue
            e = dict(e, x=e["x"] - left)
            if "bl" in e:
                e["bl"] = [e["bl"][0] - left] + list(e["bl"][1:])
            out.append(e)
        return out

    snaps = []
    for s in snap["snapshots"]:
        s = dict(s, nib=dict(s["nib"], x=s["nib"]["x"] - left))
        s["terrain"] = boxes(s["terrain"], True)
        for k in ("blocks", "domes", "tiles"):
            s[k] = boxes(s[k], False)
        for k in ("spikes", "springs", "doors", "embers", "saws", "oneways"):
            s[k] = points(s.get(k, []))
        snaps.append(s)
    return dict(snap, snapshots=snaps, spawn=[max(snap["spawn"][0] - left, 80.0), snap["spawn"][1]],
                zones=boxes(snap["zones"], True),
                route=[[x - left, y] for x, y in snap["route"] if -20 <= x - left <= ROOM_W + 20])


def parts_of(idx, st, snap):
    """[(stage, snapshot, card id suffix)]: one card for a stage, one for each part of a wide one."""
    views = st.get("views", {})
    if not views.get("parts"):
        return [(st, snap, "")]
    out, whole = [], st
    for i, p in enumerate(views["parts"]):
        own = dict({k: v for k, v in views.items() if k != "parts"}, **{k: v for k, v in p.items() if k not in ("left", "name", "match", "why")})
        m = p.get("match", "")
        st = dict(whole, map=[r for r in whole["map"] if r[1].startswith(m)], wrong=[w for w in whole.get("wrong", []) if w[0].startswith(m)],
                  why=p.get("why", whole.get("why")), decisions=[t for t in whole.get("decisions", []) if t.startswith(m) or not t.startswith("part ")])
        own_traps = {n for r in st["map"] for n in r[2]}
        cut = dict(snap, fires=[f for f in snap["fires"] if f[1] in own_traps]) if m else snap
        out.append((dict(st, name="%s, %s" % (st.get("name", "Stage %d" % idx), p["name"]), views=own), part_of(cut, float(p["left"])), "abcdefghijklmnop"[i]))
    return out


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


def plain(ref):
    """A map text without its research id ("R16-1-1: "), for the stage line."""
    ref = re.sub(r"^[RA]\d+-\d+-\d+(, -\d+)*( \([^)]*\))?: ", "", ref)
    return ref[0].lower() + ref[1:]


def build_sp(level, idx, st, snap, spec):
    views = st.get("views", {})
    ids = ids_of(st)
    picked = pick_views(snap, views)
    if level <= 15:   # the approved cards keep their own edge rule
        for s in picked:
            for t in s["terrain"]:
                t.pop("ts", None), t.pop("bs", None)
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
    tops = [s.get("view_top", 0.0) for s in picked]
    rooms = [keyed(framed(room(s), y)) for s, y in zip(picked, tops)]
    base = {k: rooms[0][k] for k in kinds}
    base_keys = {e["k"] for k in kinds for e in base[k]}
    states = []
    for i, r in enumerate(rooms):
        keys = {e["k"] for k in kinds for e in r[k]}
        states.append({"name": ["Player view", "Triggered view", "Late view"][i], "cap": caps[i],
                       "rm": sorted(base_keys - keys),
                       "add": {k: [e for e in r[k] if e["k"] not in base_keys] for k in kinds if
                               any(e["k"] not in base_keys for e in r[k])}, "nib": r["nib"]})
        if tops[i]:
            states[-1]["view_top"] = tops[i]
    on = min(max(dev_on, 0), 2)
    dev_top = tops[on]
    zones = []
    for z in snap["zones"]:
        z = framed_zone(z, dev_top) if any(tops) else z
        if z is None:
            continue
        zones.append({"x": z["x"], "y": z["y"], "w": max(z["w"], 4), "h": max(z["h"], 4), "t": tag(z["trap"], ids)})
    labels = []
    seen = set()
    rest = picked[on if any(tops) else 0]
    for rid, _ref, nodes, _st in st.get("map", []):
        for n in nodes:
            if n.startswith("@") or (rid, n) in seen:
                continue
            a = anchor(rest, n)
            if a and any(tops):
                a = (a[0], a[1] - dev_top) if 0 <= a[1] - dev_top <= 720 else None
            if a and n not in [z["trap"] for z in snap["zones"]]:
                labels.append({"x": a[0], "y": max(64, a[1] - 34), "t": "%s %s" % (rid, n)})
                seen.add((rid, n))
            break
    sol = []
    route = snap["route"]
    if any(tops):      # the part of the way that lies in the DEV panel's picture
        route = [[x, y - dev_top] for x, y in route if 0 <= y - dev_top <= 720]
    g = route_path(route)
    if g:
        sol.append({"g": g, "t": "solution (bot, %s)" % secs(snap["end_frame"]), "lx": snap["spawn"][0] - 20,
                    "ly": max(64, min(660, snap["spawn"][1] - dev_top - 110))})
    sd = st["def"]
    # the stage line: the R/A summary (as on the approved boards), else the teaching goal
    line = " · ".join("%s %s" % (m[0], plain(m[1])) for m in st.get("map", [])) or sd["goal"]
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
        notes.append("Wrong (must %s, suite 19): " % ({"falls": "fall back", "after": "die in the life after a death"}.get(w[3], "die") if len(w) > 3 else "die") + w[0])      # Batch 20: "after" routes
    for d in st.get("decisions", []):
        notes.append("Decision: " + d)
    notes += views.get("notes", [])
    notes.append("Generated by tools/levels/pencil_export.py from tools/levels/batch*/l%03d.py: edit the spec "
                 "(or its \"views\"), never this card." % level)
    sp = {
        "id": "%03d·%d" % (level, idx), "title": st.get("name", "Stage %d" % idx), "tier": "D%d" % sd["difficulty"],
        "line": line, "stage": idx,
        "base": base,
        "states": states, "dev": {"on": on, "zones": zones, "sol": sol, "labels": labels},
        "notes": notes,
    }
    if st.get("props", {}).get("hud_solid_progress"):
        # Stage.hud_solid_progress: the HUD fills the stage-progress chip opaque (HUD_FILL over SKY, pre-blended), as
        # the game draws it; the renderer (R21.HUD_SOLID) overrides the overlay chip's fill on this card only.
        sp["hud_solid"] = True
    if st.get("props", {}).get("view_flipped"):
        # Stage.view_flipped: every coordinate of the card is the room's; the picture is shown upside down (not the sky, the
        # hills, the HUD and the texts). render_cards.py does it for the local cards, R21_FLIP on a Pencil board.
        sp["flipped"] = True
    return sp


# Phase 4.4: pieces the R2.1 renderer does not know (turned terrain, balls, cog pegs), drawn with the game's colours
# (RotatingBody / BallBody.BallArt / SawDisc.cog). Runs after the eval of R21, so the shared node stays unchanged.
R21_EXT = (
    "(function(){var T=R21.terr,S=R21.saw,C=R21.C,DX=R21.DX;"
    "R21.terr=function(A,r){if(!r.q){T(A,r);if(!r.ts)return;var f=A[A.length-1],h=f.children.filter(function(c){return !/^(surface|edge|surface notch|bottom edge)$/.test(c.name);});"
    "var R=function(nm,a,b,w,hh,c){h.push(R21.rect(nm,+(a-r.x).toFixed(1),b,+w.toFixed(1),hh,c));};"
    "r.bs.forEach(function(g){R('bottom edge',g[0],r.h-3,g[1]-g[0],3,C.edge);});"
    "r.ts.forEach(function(g){R('surface',g[0],0,g[1]-g[0],9,C.surf);R('edge',g[0],9,g[1]-g[0],3,C.edge);"
    "for(var k=Math.ceil(g[0]/32);32*k+6<=g[1];k++){if(R21.h(k,7)%3)continue;R('surface notch',32*k,9,6,6,C.surf);}});f.children=h;return;}var P=function(q,nm,f){var g='M'+q.map(function(p){return p[0]+' '+p[1];}).join(' L')+' Z',"
    "b=R21.bb(g);A.push({type:'path',name:(r.n||'Terrain')+nm,x:b[0]+DX,y:b[1],width:b[2],height:b[3],viewBox:b,geometry:g,fill:f});};"
    "var q=r.q,k=function(a,b,d){var l=Math.hypot(b[0]-a[0],b[1]-a[1])||1;return [+(a[0]+(b[0]-a[0])*d/l).toFixed(1),+(a[1]+(b[1]-a[1])*d/l).toFixed(1)];};"
    "P(q,' (turned terrain)',C.body);P([k(q[0],q[3],9),k(q[1],q[2],9),k(q[1],q[2],12),k(q[0],q[3],12)],' edge',C.edge);"
    "P([q[0],q[1],k(q[1],q[2],9),k(q[0],q[3],9)],' surface',C.surf);};"
    "R21.saw=function(A,s){if(s.art){s.art.forEach(function(a){A.push(R21.rect(s.k+' (art)',s.x+DX+a[0],s.y+a[1],a[2],a[3],C[a[4]]));});return;}if(s.bl){A.push(R21.rect(s.k+' (blast)',s.bl[0]+DX,s.bl[1],s.bl[2],s.bl[3],C.body));return;}if(s.look===1&&s.bomb){var w=(s.a||0)*Math.PI/180,U=Math.cos(w),V=Math.sin(w),b=function(nm,i,f){var r=s.r-i,t=i-s.bomb/2,c=s.bomb/2-s.r,p=[[-r,t],[r,t]],k;for(k=0;k<=12;k++)p.push([r*Math.cos(k*Math.PI/12),c+r*Math.sin(k*Math.PI/12)]);var g='M'+p.map(function(q){return (s.x+q[0]*U-q[1]*V).toFixed(1)+' '+(s.y+q[0]*V+q[1]*U).toFixed(1);}).join(' L')+' Z',B=R21.bb(g);A.push({type:'path',name:s.k+nm,x:B[0]+DX,y:B[1],width:B[2],height:B[3],viewBox:B,geometry:g,fill:f});};b(' (bullet)',0,C.edge);b(' body',3,C.body);return;}if(s.ball){var e=function(nm,r,f){A.push({type:'ellipse',name:s.k+nm,x:s.x+DX-r,y:s.y-r,width:2*r,height:2*r,fill:f});};"
    "e(' (ball)',s.r,C.edge);e(' body',s.r-3,C.body);return;}"   # no light cap (owner's Manual QA 2026-12-19, as BallArt)
    "var n=A.length;S(A,s);if(s.cog){A[n].fill=C.body;A[n].stroke=C.edge;A[n].name=s.k+' (cog peg r '+s.r+')';A[n+1].fill=C.edge;}};"
    # Pencil mirrors a node about its top left corner: without the shift a Nib facing left stands 30 pt too far left and a
    # flipped one 39 pt too high
    "var N=R21.nib;R21.nib=function(A,p){N(A,p);var n=A[A.length-1];if(n.flipX)n.x+=n.width;if(n.flipY)n.y+=n.height;};"
    # the concentric squares of a Teleporter with block_look
    "var TL=R21.tile;R21.tile=function(A,t){if(!t.sq){TL(A,t);return;}var d=Math.min(t.w,t.h)/8,q=function(g,c){A.push(R21.rect((t.n||'Stamp')+' square',"
    "t.x+DX+g,t.y+g,t.w-2*g,t.h-2*g,c,t.o));};q(0,C.ink);q(d*0.5,'#4FA3FF');q(d*1.5,C.ink);q(d*2.5,'#4FA3FF');};})();")

# Batch 06: a card with "flipped" (Stage.view_flipped). Everything between the sky and the HUD goes into one mirrored
# group; the DEV layer's places are mirrored one by one, so that its texts stay readable (render_cards.flip_dev).
# Only added to levels that need it: the other levels' scripts stay as they are.
R21_FLIP = (
    "(function(){var H=720,M=R21.room;R21.room=function(sp,st,dev){if(!sp.flipped)return M(sp,st,dev);"
    "var D=sp.dev||{},m=function(g){return g.replace(/([ML])\\s*(-?[\\d.]+)[ ,](-?[\\d.]+)/g,function(_,c,x,y){return c+x+' '+(H-y);});};"
    "var d=Object.assign({},D,{zones:(D.zones||[]).map(function(z){return Object.assign({},z,{y:H-z.y-z.h});}),"
    "sol:(D.sol||[]).map(function(s){return Object.assign({},s,{g:m(s.g),ly:H-s.ly-28});}),"
    "labels:(D.labels||[]).map(function(l){return Object.assign({},l,{y:H-l.y-28});})});"
    "var r=M(Object.assign({},sp,{dev:d}),st,dev),c=r.children,o=c.findIndex(function(n){return n.name==='Room overlay';});"
    "r.children=[c[0],{type:'frame',name:'Room (shown upside down)',x:0,y:H,width:1600,height:H,layout:'none',flipY:true,children:c.slice(1,o)}].concat(c.slice(o));"
    "return r;};})();")

# Batch 09: a slope of the terrain (RectTerrain.slopes): the polygons the game paints. Only added to levels that have one.
R21_SLOPE = (
    "(function(){var T=R21.terr,C=R21.C,DX=R21.DX;R21.terr=function(A,r){if(!r.sl){T(A,r);return;}"
    "r.sl.forEach(function(s){var g='M'+s[0].map(function(p){return p[0]+' '+p[1];}).join(' L')+' Z',b=R21.bb(g);"
    "A.push({type:'path',name:'Terrain (slope)',x:b[0]+DX,y:b[1],width:b[2],height:b[3],viewBox:b,geometry:g,fill:C[s[1]]});});};})();")

# Batch 11: claws (saw entries with "pl": the polygons the game paints) and a door that hangs upside down. Only added to levels that have one.
R21_CLAWS = (
    "(function(){var S=R21.saw,O=R21.door,DX=R21.DX;R21.saw=function(A,s){if(!s.pl){S(A,s);return;}"
    "s.pl.forEach(function(q){var g='M'+q[0].map(function(p){return (s.x+p[0]).toFixed(1)+' '+(s.y+p[1]).toFixed(1);}).join(' L')+' Z',b=R21.bb(g);"
    "A.push({type:'path',name:s.k+' (claws)',x:b[0]+DX,y:b[1],width:b[2],height:b[3],viewBox:b,geometry:g,fill:q[1]});});};"
    # Pencil mirrors a node about its top left corner, as for Nib (R21_EXT)
    "R21.door=function(A,d){O(A,d);if(d.hangs){var n=A[A.length-1];n.flipY=true;n.y+=n.height;n.name+=', hanging';}};})();")

# Batch 10: a stage with several Nibs (EchoNib). Only added to levels that have one.
R21_ECHO = "(function(){var N=R21.nib;R21.nib=function(A,p){(p.more||[]).forEach(function(q){N(A,q);});N(A,p);};})();"

# Batch 14: Nib on a ride and a door on it, turned by "tn" degrees clockwise (Pencil turns a node anticlockwise about its top left corner, so
# the picture goes into a frame of 1 x 1 that stands on the turning point). Only added to levels that have one.
R21_TURN = (
    "(function(){var W=function(F,h){return function(A,p){F(A,p);if(!p.tn)return;var n=A.pop(),x=p.x+R21.DX,y=p.y-h;n.x-=x;n.y-=y;"
    "A.push({type:'frame',name:n.name+' (turned)',layout:'none',x:x,y:y,width:1,height:1,rotation:-p.tn,children:[n]});};};"
    "R21.nib=W(R21.nib,18);R21.door=W(R21.door,0);})();")

# Level 001-015 keep the plain R2.1 renderer; only their switches (saw entries with "art", since 2026-12-23) need this much.
R21_ART = (
    "(function(){var S=R21.saw,C=R21.C,DX=R21.DX;R21.saw=function(A,s){if(!s.art){S(A,s);return;}"
    "s.art.forEach(function(a){A.push(R21.rect(s.k+' (art)',s.x+DX+a[0],s.y+a[1],a[2],a[3],C[a[4]]));});};})();")


def snippet(level, sps):
    body = json.dumps(sps, separators=(",", ":"), ensure_ascii=False)
    named = "".join("R21.C['%s']='%s';" % (c, c) for c in sorted(set(re.findall(r'"(#[0-9A-F]{6})"\]', body))))   # the flag of a Checkpoint
    return ("eval(Get(\"%s\").content);%svar SPS=%s;var DEST=typeof DEST_ID!==\"undefined\"?DEST_ID:\"__DEST__\";"
            "SPS.forEach(function(sp){Print(sp.id,R21.card(DEST,sp));});\n" % (R21_NODE, (R21_EXT if level > 15 else R21_ART if '"art":' in body else "")
                                                                   + (R21_SLOPE if '"sl":' in body else "") + (R21_CLAWS if '"pl":' in body or '"hangs":' in body else "") + (R21_TURN if '"tn":' in body else "") + (R21_ECHO if '"more":' in body else "") + (R21_FLIP if any(sp.get("flipped") for sp in sps) else "") + named, body))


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

    def frames_of(i):
        views = spec.STAGES[i - 1].get("views", {})
        return sorted(set(views.get("frames", [])) | {f for p in views.get("parts", []) for f in p.get("frames", [])})

    if run:      # one headless Godot per stage, side by side (they only read the project)
        with concurrent.futures.ThreadPoolExecutor(5) as ex:
            snaps = dict(zip(want, ex.map(lambda i: snapshot(level, i, frames_of(i)), want)))
    for idx in want:
        st = spec.STAGES[idx - 1]
        if run:
            snap = snaps[idx]
        else:
            with open(os.path.join(SNAP_DIR, "l%03d_s%02d.json" % (level, idx))) as f:
                snap = json.load(f)
        if not snap["result"]["ok"]:
            print("WARNING %03d·%d: the solution did not clear (%s): the card shows the run as it went"
                  % (level, idx, snap["result"]["reason"]))
        for pst, psnap, letter in parts_of(idx, st, snap):
            sp = build_sp(level, idx, pst, psnap, spec)
            sp["id"] += letter
            sps.append(sp)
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
