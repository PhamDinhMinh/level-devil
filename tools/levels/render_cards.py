#!/usr/bin/env python3
"""Local review cards (PNG) from the generated card data, without Pencil.

  python3 -I tools/levels/render_cards.py 11-15        # every stage of Level 011–015
  python3 -I tools/levels/render_cards.py 14 5         # one stage

Reads design/specs/lNNN.json (written by pencil_export.py from the stage spec and the headless
snapshots: the same data the Pencil R2.1 renderer reads) and draws the approved card layout:
title, the reference/ours line, 1 Player view at rest, 2–3 triggered views, the DEV view (zones,
solution line, R/A labels) and the DEV notes. The room is painted with the G2 Sunset Mint rules
ported from core/stage/sunset_mint.gd (body dots, surface notches, ridges, brick margins) and the
game's own sprites (Nib, door, spike, spring); stone blocks and saws follow block_visual.gd and
saw_blade.gd. Output: design/review/batch03/lNNN/NNN-S_title.png (rsvg-convert or a local headless Chrome; the SVG stays in a temp dir).

Nothing here is typed by hand: re-run pencil_export.py after a spec change, then this tool.
The Pencil cards stay the master once the service is available again (same JSON).
"""
import base64
import concurrent.futures
import html
import json
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SPEC_DIR = os.path.join(ROOT, "design", "specs")
OUT_ROOT = os.path.join(ROOT, "design", "review")

# G2 Sunset Mint (core/stage/sunset_mint.gd) and gameplay colours (ui/theme/ui_theme.gd)
SKY, RIDGE_FAR, RIDGE_MID, RIDGE_NEAR = "#FFC9A0", "#F9BFAC", "#F9AAA5", "#F295A7"
SUN, CLOUD, BODY, SURFACE, EDGE = "#FFF1C4", "#FFDDC2", "#1FB39C", "#C8FFEA", "#13897C"
DOT_LIGHT, DOT_DARK, INK, ACCENT = "#3FC6AF", "#17A08C", "#2B2233", "#FFD45A"
MARGIN, MARGIN_SEAM = "#8FD3C4", "#80C7B7"
BLOCK, BLOCK_EDGE, BLOCK_RIVET, METAL = "#8E97AB", "#2B2233", "#CFEAF2", "#C9C2D1"
DEV_ZONE, DEV_SOL, DEV_TAG, NOTE_BG, NOTE_HEAD = "#E8467C", "#2F6FDB", "#2F6FDB", "#FBE6EE", "#D0336A"

W, H = 1296.0, 720.0          # room
DESIGN_X = 152.0              # board x = world x + 152
BOARD_W = 1600.0
SURFACE_H, EDGE_H, NOTCH, NOTCH_STEP = 9.0, 3.0, 6.0, 32
DOT_CELL_X, DOT_CELL_Y, DOT_ROW0, DOT_KEEP, TOP_CLEAR, DOT_MAX_Y = 44, 64, 24, 7, 24.0, 760.0
RIDGES = [(-120.0, [(20.0, 0.0038, 1.1), (8.0, 0.012, 0.2)], RIDGE_FAR),
          (-76.0, [(22.0, 0.0047, 0.3), (9.0, 0.014, 1.7)], RIDGE_MID),
          (-24.0, [(16.0, 0.0064, 2.1), (8.0, 0.018, 0.4)], RIDGE_NEAR)]
CLOUDS = [(144, 150, 96), (488, 212, 64), (1088, 128, 112)]
FRAMES = ["idle1", "idle2", "run1", "run2", "jump", "fall", "land", "flash", "spawn1", "spawn2", "victory",
          "door", "surprise"]
POSE = {"idle": "idle1", "run": "run1", "jump": "jump", "fall": "fall"}

S = 0.5                        # board pt → card px
PANEL_W, PANEL_H = BOARD_W * S, H * S
PAD, GAP, HEAD_H = 24, 20, 30


def png64(rel):
    with open(os.path.join(ROOT, rel), "rb") as f:
        return "data:image/png;base64," + base64.b64encode(f.read()).decode()


SPRITES = {k: png64("art/sprites/props/%s.png" % k) for k in ("door", "door_open", "spike", "spring",
                                                                "spring_compressed", "one_way")}
SHEET = png64("art/sprites/player_sheet.png")


def hash2(a, b):
    h = ((a * 73856093) ^ (b * 19349663)) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return (h ^ (h >> 16)) & 0x7FFFFFFF


def rect(x, y, w, h, fill, extra=""):
    if w <= 0 or h <= 0:
        return ""
    return '<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"%s/>' % (x, y, w, h, fill, extra)


def clip(r, a):
    x0, y0 = max(r[0], a[0]), max(r[1], a[1])
    x1, y1 = min(r[0] + r[2], a[0] + a[2]), min(r[1] + r[3], a[1] + a[3])
    return (x0, y0, x1 - x0, y1 - y0) if x1 > x0 and y1 > y0 else None


def dots(r, min_y):
    if r[1] >= DOT_MAX_Y:
        return []
    area = (r[0], r[1], r[2], min(r[3], DOT_MAX_Y - r[1]))
    out = []
    for i in range(int(math.floor(area[0] / DOT_CELL_X)) - 1, int(math.ceil((area[0] + area[2]) / DOT_CELL_X)) + 1):
        gx = i * DOT_CELL_X
        for j in range(int(math.floor((area[1] - DOT_ROW0) / DOT_CELL_Y)) - 1,
                       int(math.ceil((area[1] + area[3] - DOT_ROW0) / DOT_CELL_Y)) + 1):
            gy = DOT_ROW0 + j * DOT_CELL_Y
            h = hash2(gx, gy) % 15
            if h >= DOT_KEEP:
                continue
            light = h < 4
            d = (gx + (hash2(gx, gy + 1) % 8) * 3, gy + (hash2(gx + 1, gy) % 8) * 3, 6.0 if light else 12.0,
                 6.0 if light else 3.0)
            if d[1] < min_y:
                continue
            c = clip(d, area)
            if c:
                out.append(rect(*c, DOT_LIGHT if light else DOT_DARK))
    return out


def exposed(rects, i, top):
    r = rects[i]
    y = r[1] if top else r[1] + r[3]
    segs = [(r[0], r[0] + r[2])]
    for j, o in enumerate(rects):
        if j == i:
            continue
        covers = (o[1] < y - 0.5 <= o[1] + o[3]) if top else (o[1] <= y + 0.5 < o[1] + o[3])
        if not covers:
            continue
        nxt = []
        for s in segs:
            if o[0] + o[2] <= s[0] or o[0] >= s[1]:
                nxt.append(s)
                continue
            if o[0] > s[0]:
                nxt.append((s[0], o[0]))
            if o[0] + o[2] < s[1]:
                nxt.append((o[0] + o[2], s[1]))
        segs = nxt
    return segs


def draw_top(x0, x1, top):
    out = [rect(x0, top, x1 - x0, SURFACE_H, SURFACE), rect(x0, top + SURFACE_H, x1 - x0, EDGE_H, EDGE)]
    for i in range(int(math.floor(x0 / NOTCH_STEP)) - 1, int(math.ceil(x1 / NOTCH_STEP)) + 1):
        gx = i * NOTCH_STEP
        if hash2(gx, 7) % 4:
            continue
        c = clip((gx + 9.0, top + SURFACE_H, NOTCH, NOTCH), (x0, top, x1 - x0, SURFACE_H + NOTCH))
        if c:
            out.append(rect(*c, SURFACE))
    return out


def turned(t):
    """A turned piece (RotatingBody): its four corners, the surface and the edge along its own top side (as R21_EXT)."""
    q = t["q"]

    def along(a, b, d):
        n = math.hypot(b[0] - a[0], b[1] - a[1]) or 1.0
        return (a[0] + (b[0] - a[0]) * d / n, a[1] + (b[1] - a[1]) * d / n)

    def poly(ps, fill):
        return '<polygon points="%s" fill="%s"/>' % (" ".join("%.1f,%.1f" % (p[0], p[1]) for p in ps), fill)
    a9, b9 = along(q[0], q[3], SURFACE_H), along(q[1], q[2], SURFACE_H)
    a12, b12 = along(q[0], q[3], SURFACE_H + EDGE_H), along(q[1], q[2], SURFACE_H + EDGE_H)
    return [poly(q, BODY), poly([a9, b9, b12, a12], EDGE), poly([q[0], q[1], b9, a9], SURFACE)]


def terrain(items):
    turned_items = [t for t in items if t.get("q")]
    slopes = [t for t in items if t.get("sl")]
    items = [t for t in items if not t.get("q") and not t.get("sl")]
    rs = [(t["x"], t["y"], t["w"], t["h"]) for t in items]
    out = [x for t in turned_items if t.get("bk") for x in turned(t)]     # behind the terrain
    for r in rs:
        v = (r[0], r[1], r[2], min(r[3], DOT_MAX_Y - r[1]))
        out.append(rect(*v, BODY))
        out += dots(r, r[1] + TOP_CLEAR if r[1] > 0.5 else -1e9)
    for i, r in enumerate(rs):
        if r[1] > 0.5:
            for a, b in (items[i].get("ts") if slopes and "ts" in items[i] else exposed(rs, i, True)):
                out += draw_top(a, b, r[1])
        if r[1] + r[3] < H - 0.5:
            for a, b in (items[i].get("bs") if slopes and "bs" in items[i] else exposed(rs, i, False)):
                out.append(rect(a, r[1] + r[3] - EDGE_H, b - a, EDGE_H, EDGE))
    names = {"body": BODY, "edge": EDGE, "surf": SURFACE}
    for t in slopes:                         # Batch 09: the polygons the game paints
        out += ['<polygon points="%s" fill="%s"/>' % (" ".join("%.1f,%.1f" % tuple(p) for p in pts), names.get(c, c)) for pts, c in t["sl"]]
    for t in turned_items:
        if not t.get("bk"):
            out += turned(t)
    return out


def floor_y(items):
    best = None
    for t in items:
        if not t.get("sl") and 360 <= t["y"] < H and t["w"] >= 144:
            if best is None or t["w"] > best[1]:
                best = (t["y"], t["w"])
    return best[0] if best else 576.0


def background(fy):
    out = [rect(-640, -640, W + 1280, H + 1280, SKY)]
    sx = W * 0.35
    for row in range(-6, 6):
        yc = row * 8.0 + 4.0
        w = round(math.sqrt(max(0.0, 48 * 48 - yc * yc)) / 8.0) * 8.0
        if w > 0:
            out.append(rect(sx - w, 112 + row * 8.0, w * 2, 8, SUN))
    for cx, cy, cw in CLOUDS:
        out += [rect(cx + 15, cy, cw - 30, 9, CLOUD), rect(cx, cy + 9, cw, 9, CLOUD)]
    for off, waves, col in RIDGES:
        x = math.floor(-640 / 15.0) * 15.0
        while x < W + 640:
            y = fy + off
            for a, f, ph in waves:
                y += a * math.sin((x + DESIGN_X) * f + ph)
            y = round(y / 3.0) * 3.0
            out.append(rect(x, y, 15, DOT_MAX_Y + 400 - y, col))
            x += 15
    return out


def margins():
    out = [rect(-640, -640, 640, H + 1280, MARGIN), rect(W, -640, 640, H + 1280, MARGIN)]
    for r in range(int(math.ceil(H / 48.0))):
        y = r * 48.0
        hh = min(45.0, H - y)
        out += [rect(-640, y + 45, 640, 3, MARGIN_SEAM), rect(W, y + 45, 640, 3, MARGIN_SEAM)]
        c = -20.0 if r % 2 else 0.0
        while c < 640:
            if c > 0:
                out += [rect(-c, y, 3, hh, MARGIN_SEAM), rect(W + c, y, 3, hh, MARGIN_SEAM)]
            c += 40
    return out


def image(href, x, y, w, h, extra=""):
    return ('<image href="%s" x="%.1f" y="%.1f" width="%.1f" height="%.1f" preserveAspectRatio="none" '
            'style="image-rendering:pixelated" image-rendering="pixelated"%s/>' % (href, x, y, w, h, extra))


def spikes(items):
    out = []
    for s in items:
        d, n = s["d"], int(s["n"])
        for i in range(n):
            if d in ("u", "d"):
                x, y = s["x"] + 24 * i, s["y"]
                tf = "" if d == "u" else ' transform="matrix(1 0 0 -1 0 %.1f)"' % (2 * y + 12)
                out.append(image(SPRITES["spike"], x, y, 24, 12, tf))
            else:
                x, y = s["x"], s["y"] + 24 * i
                ang = 90 if d == "r" else -90
                cx, cy = x + 6, y + 12
                out.append(image(SPRITES["spike"], cx - 12, cy - 6, 24, 12,
                                 ' transform="rotate(%d %.1f %.1f)"' % (ang, cx, cy)))
    return out


def blocks(items):
    out = []
    for b in items:
        x, y, w, h = b["x"], b["y"], b["w"], b["h"]
        out += [rect(x, y, w, h, BLOCK_EDGE), rect(x + 2, y + 2, w - 4, h - 4, BLOCK)]
        for fx, fy in ((0.18, 0.18), (0.82, 0.18), (0.18, 0.82), (0.82, 0.82)):
            cx, cy = x + w * fx, y + min(h * fy, h - 6)
            out.append(rect(cx - 2, cy - 2, 4, 4, BLOCK_RIVET))
    return out


def saws(items):
    out = []
    for s in items:
        x, y, r = s["x"], s["y"], s["r"]
        if s.get("bl"):                      # Shells: the blast, squares of the terrain material (ShellArt._draw_blast)
            bx, by, bw, bh, seed, k = s["bl"]
            grow = min(1.0, k / 0.18) if k < 0.4 else max(0.0, min(1.0, 1 - (k - 0.4) / 0.6))
            for i in range(20):
                h = hash2(int(seed) * 31 + i, 17)
                c = max(bw / 5, bh / 4) * (0.85 + 0.07 * (h % 5)) * grow
                if c >= 2:
                    out.append(rect(bx + (i % 5 + 0.5) * bw / 5 - c / 2, by + (i // 5 + 0.5) * bh / 4 - c / 2, c, c,
                                    EDGE if h % 3 == 0 else BODY))
            continue
        if s.get("art"):                     # a cannon (BlockVisual.draw_cannon) or a launch pad (LaunchPad.PadArt)
            out += [rect(x + a[0], y + a[1], a[2], a[3], {"body": BODY, "edge": EDGE, "surf": SURFACE}.get(a[4], a[4])) for a in s["art"]]
            continue
        if s.get("pl"):                      # Batch 11: claws (ClawWall, SawDisc.claws), the polygons the game paints
            out += ['<polygon points="%s" fill="%s"/>' % (" ".join("%.1f,%.1f" % (x + p[0], y + p[1]) for p in pts), c) for pts, c in s["pl"]]
            continue
        if s.get("bomb"):                    # Shells: a bomb (nose down at 0°) or a bullet, as ShellArt draws it
            g = shell_shapes(r, s["bomb"], s.get("look", 0))
            out.append('<g transform="translate(%.1f %.1f) rotate(%.1f)">%s</g>' % (x, y, s.get("a", 0), g))
            continue
        if s.get("ball"):
            out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % (x, y, r, EDGE))
            out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % (x, y, r - 3, BODY))
            continue
        cog = s.get("cog")
        n = max(8, int(r * 2 * math.pi / 14))
        pts = []
        for i in range(n * 2):
            a = math.pi * i / n
            rr = r if i % 2 == 0 else r - min(7, r * 0.25)
            pts.append("%.1f,%.1f" % (x + rr * math.cos(a), y + rr * math.sin(a)))
        out.append('<polygon points="%s" fill="%s" stroke="%s" stroke-width="3" stroke-linejoin="round"/>'
                   % (" ".join(pts), BODY if cog else METAL, EDGE if cog else INK))
        out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % (x, y, max(3, r * 0.22), EDGE if cog else INK))
    return out


def shell_shapes(r, length, look):
    """ShellArt._draw_shell in its own space, nose down."""
    h = length / 2.0
    c = h - r
    circ = lambda rr, col: '<circle cx="0" cy="%.1f" r="%.1f" fill="%s"/>' % (c, rr, col)  # noqa: E731
    if look == 1:                            # a bullet: a flat tail and a round nose
        return (rect(-r, -h, 2 * r, length - r, EDGE) + circ(r, EDGE) + rect(-r + 3, -h + 3, 2 * r - 6, length - r - 3, BODY)
                + circ(r - 3, BODY))
    return (rect(-r * 0.62, -h, r * 1.24, 9, EDGE) + rect(-r * 0.4, -h + 6, r * 0.8, 12, EDGE) + circ(r, EDGE)
            + circ(r - 3, BODY) + rect(-r * 0.62 + 3, -h + 3, r * 1.24 - 6, 3, BODY))


def oneways(items):
    """The one-way line as the game draws it (SunsetMint.draw_oneway: 6 pt, dashes of 18 on a 24 pt pitch)."""
    out = []
    for o in items:
        x = 0.0
        while x < o["w"] - 0.5:
            wd = min(x + 21.0, o["w"] - 3.0) - x - 3.0
            if wd > 0.5:
                out.append(rect(o["x"] + x + 3, o["y"], wd, 3, SURFACE) + rect(o["x"] + x + 3, o["y"] + 3, wd, 3, EDGE))
            x += 24.0
    return out


def doors(items):
    return [image(SPRITES["door_open" if d.get("open") else "door"], d["x"] - 15, d["y"] - 48, 30, 48,
                  ' transform="matrix(1 0 0 -1 0 %.1f)"' % (2 * d["y"] - 48) if d.get("hangs") else
                  ' transform="rotate(%.1f %.1f %.1f)"' % (d["tn"], d["x"], d["y"]) if d.get("tn") else "")
            for d in items]


def springs(items):
    return [image(SPRITES["spring_compressed" if s.get("pressed") else "spring"], s["x"], s["y"] - 18, 24, 18)
            for s in items]


def others(st):
    out = []
    for d in st.get("domes", []):
        out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%.1f" fill="%s"/>'
                   % (d["x"], d["y"], d["w"], d["h"], d["h"] / 2, INK))
    for t in st.get("tiles", []):
        if any(q["x"] <= t["x"] and q["y"] <= t["y"] and q["x"] + q["w"] >= t["x"] + t["w"]
               and q["y"] + q["h"] >= t["y"] + t["h"] for q in st.get("terrain", []) if not q.get("sl")):
            continue                 # inside the terrain: the game draws tiles behind it
        if t.get("sq"):              # Teleporter.block_look: concentric squares
            step = min(t["w"], t["h"]) / 8.0
            for g, c in ((0, INK), (step * 0.5, "#4FA3FF"), (step * 1.5, INK), (step * 2.5, "#4FA3FF")):
                out.append(rect(t["x"] + g, t["y"] + g, t["w"] - 2 * g, t["h"] - 2 * g, c))
            continue
        out.append(rect(t["x"], t["y"], t["w"], t["h"], ACCENT, ' stroke="%s" stroke-width="2"' % INK))
    for e in st.get("embers", []):
        out.append('<circle cx="%.1f" cy="%.1f" r="9" fill="#F2A516" stroke="%s" stroke-width="2"/>'
                   % (e["x"], e["y"], INK))
    return out


def nib(n):
    if not n:
        return []
    if n.get("more"):                  # Batch 10: several Nibs
        return [g for m in n["more"] for g in nib(m)] + nib({k: v for k, v in n.items() if k != "more"})
    frame = FRAMES.index(POSE.get(n.get("p"), "idle1"))
    sx = n.get("sx", 1) * 3
    sy = n.get("sy", 1) * 3
    fx = -1 if n.get("fl") else 1
    fy = -1 if n.get("gf") else 1
    # feet point (6, 14) of the 12 × 16 cell at Nib's position; flipped gravity hangs him from the ceiling
    tf = "translate(%.1f %.1f) scale(%.2f %.2f) translate(-6 -14)" % (n["x"], n["y"], sx * fx, sy * fy)
    if n.get("tn"):                    # Batch 14: turned round the middle of his body
        tf = "rotate(%.1f %.1f %.1f) " % (n["tn"], n["x"], n["y"] - 18) + tf
    return ['<g transform="%s"><svg x="0" y="0" width="12" height="16" viewBox="%d 0 12 16">%s</svg></g>'
            % (tf, frame * 12, image(SHEET, 0, 0, 156, 16))]


def merged(card, i):
    base = {k: list(v) for k, v in card["base"].items()}
    st = card["states"][i]
    rm = set(st["rm"])
    room = {k: [e for e in v if e.get("k") not in rm] for k, v in base.items()}
    for k, v in st["add"].items():
        room.setdefault(k, []).extend(v)
    return room, st


def hud():
    out = []
    # pause, pips, restart (REF HUD) and the outline buttons, as on the approved boards
    out.append(rect(20, 16, 40, 40, "rgba(255,255,255,0.35)", ' stroke="%s" stroke-width="3" rx="6"' % INK))
    out.append(rect(32, 27, 5, 18, INK) + rect(43, 27, 5, 18, INK))
    for i in range(5):
        out.append(rect(W / 2 - 90 + i * 37, 24, 31, 9, INK if i == 0 else "rgba(43,34,51,0.2)", ' rx="4"'))
    out.append(rect(W - 60, 16, 40, 40, "rgba(255,255,255,0.35)", ' stroke="%s" stroke-width="3" rx="6"' % INK))
    for x, wd, col in ((24, 174, SURFACE), (258, 174, SURFACE), (W - 198, 174, ACCENT)):
        out.append(rect(x, H - 102, wd, 72, "none", ' stroke="%s" stroke-width="4" rx="6"' % col))
    return out


def esc(t):
    return html.escape(str(t), quote=True)


def room_svg(card, i, dev):
    room, st = merged(card, i)
    g = []
    flipped = card.get("flipped")
    # a tall room: the hills go along with 4/5 of the camera's way (Stage.HILLS_FOLLOW), from the start screen's floor
    g += background(floor_y(room.get("terrain", [])) if not any("view_top" in x for x in card["states"])
                    else floor_y(merged(card, 0)[0].get("terrain", [])) - 0.2 * st.get("view_top", 0.0))
    if flipped:
        g.append('<g transform="matrix(1 0 0 -1 0 %g)">' % H)
    g += saws([s for s in room.get("saws", []) if s.get("b")])     # behind_terrain saws (half discs)
    g += oneways([o for o in room.get("oneways", []) if o.get("b")])
    g += terrain(room.get("terrain", []))
    g += oneways([o for o in room.get("oneways", []) if not o.get("b")])
    g += blocks(room.get("blocks", []))
    g += others(room)
    g += saws([s for s in room.get("saws", []) if not s.get("b")])
    g += spikes(room.get("spikes", []))
    g += springs(room.get("springs", []))
    g += doors(room.get("doors", []))
    g += nib(st.get("nib"))
    if flipped:
        g.append("</g>")
    g += margins()                                                 # ViewMask: nothing is seen beside the room
    g += hud()
    if dev:
        g += dev_overlay(flip_dev(card["dev"]) if flipped else card["dev"])
    return g


def text_box(x, y, t, fill, size=15, fg="#FFFFFF"):
    w = len(t) * size * 0.56 + 12
    return [rect(x, y - size - 2, w, size + 8, fill, ' rx="2"'),
            '<text x="%.1f" y="%.1f" font-family="Noto Sans" font-size="%d" fill="%s">%s</text>'
            % (x + 6, y + 1, size, fg, esc(t))]


def break_wraps(g, jump=300.0):
    """Start a new subpath where Nib wraps through a room edge (no line across the room)."""
    out, last = [], None
    for cmd, x, y in re.findall(r"([ML])\s*(-?[\d.]+)[ ,](-?[\d.]+)", g):
        x, y = float(x), float(y)
        if cmd == "L" and last and (abs(x - last[0]) > jump or abs(y - last[1]) > jump):
            cmd = "M"
        out.append("%s%.1f %.1f" % (cmd, x, y))
        last = (x, y)
    return " ".join(out) or g


def flip_dev(dev):
    """The DEV layer of a room shown upside down: places are mirrored, texts are not."""
    out = dict(dev)
    out["zones"] = [dict(z, y=H - z["y"] - z["h"]) for z in dev.get("zones", [])]
    out["sol"] = [dict(s, ly=H - s["ly"] - 60, g=re.sub(r"([ML])\s*(-?[\d.]+)[ ,](-?[\d.]+)",
                                                       lambda m: "%s%s %g" % (m[1], m[2], H - float(m[3])), s["g"]))
                  for s in dev.get("sol", [])]
    out["labels"] = [dict(lb, y=H - lb["y"]) for lb in dev.get("labels", [])]
    return out


def dev_overlay(dev):
    out = []
    for z in dev.get("zones", []):
        out.append(rect(z["x"], z["y"], z["w"], z["h"], "rgba(232,70,124,0.18)",
                        ' stroke="%s" stroke-width="3"' % DEV_ZONE))
        out += text_box(z["x"], z["y"] - 6, z["t"], DEV_ZONE, 14)
    for s in dev.get("sol", []):
        out.append('<path d="%s" fill="none" stroke="%s" stroke-width="4" stroke-linejoin="round" '
                   'stroke-linecap="round" opacity="0.9"/>' % (break_wraps(s["g"]), DEV_SOL))
        out += text_box(s["lx"], s["ly"], s["t"], DEV_SOL, 15)
    for lb in dev.get("labels", []):
        out += text_box(lb["x"], lb["y"], lb["t"], "#1F2A44", 14)
    out += text_box(W / 2 + 120, 34, "DEV OVERLAY · not player-facing", INK, 16)
    return out


def wrap(t, width):
    words, lines, cur = str(t).split(" "), [], ""
    for w in words:
        if len(cur) + len(w) + 1 > width and cur:
            lines.append(cur)
            cur = w
        else:
            cur = (cur + " " + w).strip()
    if cur:
        lines.append(cur)
    return lines


def card_svg(card):
    out = []
    width = PAD * 2 + PANEL_W * 2 + GAP
    y = PAD
    title = "%s · %s  ·  %s" % (card["id"], card["title"], card["tier"])
    out.append('<text x="%d" y="%d" font-family="Silkscreen" font-size="26" fill="%s">%s</text>'
               % (PAD, y + 26, INK, esc(title)))
    y += 46
    for ln in wrap(card["line"], 205):
        out.append('<text x="%d" y="%d" font-family="Noto Sans" font-size="12.5" fill="#5A5361">%s</text>'
                   % (PAD, y + 12, esc(ln)))
        y += 17
    y += 12
    dev_on = card["dev"].get("on", 1)
    views = [(i, False) for i in range(len(card["states"]))] + [(dev_on, True)]
    for idx, (i, dev) in enumerate(views):
        col, row = idx % 2, idx // 2
        px = PAD + col * (PANEL_W + GAP)
        py = y + row * (PANEL_H + HEAD_H + 16)
        cap = card["states"][i]["cap"]
        if dev:
            cap = "DEV view · " + cap
        cap = cap if len(cap) < 120 else cap[:117] + "…"
        out.append('<text x="%.1f" y="%.1f" font-family="Noto Sans" font-size="13" font-weight="bold" fill="%s">%s'
                   '</text>' % (px, py + 18, NOTE_HEAD if dev else INK, esc(cap)))
        out.append('<svg x="%.1f" y="%.1f" width="%.1f" height="%.1f" viewBox="%.1f 0 %.1f %.1f" overflow="hidden">'
                   % (px, py + HEAD_H, PANEL_W, PANEL_H, -DESIGN_X, BOARD_W, H))
        out += room_svg(card, i, dev)
        out.append("</svg>")
    rows = (len(views) + 1) // 2
    y += rows * (PANEL_H + HEAD_H + 16) + 4
    notes = []
    for n in card.get("notes", []):
        notes += wrap(n, 230)
    nh = 40 + 16 * len(notes)
    out.append(rect(PAD, y, width - 2 * PAD, nh, NOTE_BG, ' rx="8"'))
    out.append('<text x="%d" y="%d" font-family="Noto Sans" font-size="13" font-weight="bold" fill="%s">'
               'DEV NOTES · not player-facing</text>' % (PAD + 14, y + 22, NOTE_HEAD))
    ty = y + 42
    for ln in notes:
        out.append('<text x="%d" y="%d" font-family="Noto Sans" font-size="11.5" fill="%s">%s</text>'
                   % (PAD + 14, ty, INK, esc(ln)))
        ty += 16
    height = y + nh + PAD
    head = ('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">'
            % (width, height, width, height))
    return head + rect(0, 0, width, height, "#FFFFFF") + "".join(out) + "</svg>", width


def font_env():
    """rsvg-convert finds the game's fonts (Silkscreen, Noto Sans) through a private fontconfig file."""
    conf = os.path.join(tempfile.mkdtemp(prefix="cards_fc_"), "fonts.conf")
    with open(conf, "w") as f:
        f.write('<?xml version="1.0"?><!DOCTYPE fontconfig SYSTEM "fonts.dtd"><fontconfig><dir>%s</dir>'
                '<include ignore_missing="yes">/opt/homebrew/etc/fonts/fonts.conf</include></fontconfig>'
                % os.path.join(ROOT, "art", "fonts"))
    env = dict(os.environ)
    env["FONTCONFIG_FILE"] = conf
    env["PANGOCAIRO_BACKEND"] = "fc"     # macOS pango would use CoreText and miss the project fonts
    return env


CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"


def render_png(svg_path, png_path, width, env):
    """rsvg-convert when it is installed, else a local headless Chrome (throw-away profile, file:// only, no network)."""
    if shutil.which("rsvg-convert"):
        subprocess.run(["rsvg-convert", "-w", str(width), "-o", png_path, svg_path], check=True, env=env)
        return
    if not os.path.exists(CHROME):
        sys.exit("render_cards: neither rsvg-convert (brew install librsvg) nor Google Chrome is here")
    with open(svg_path) as f:
        svg = f.read()
    height = int(re.match(r'<svg [^>]*height="(\d+)"', svg).group(1))
    faces = "".join("@font-face{font-family:'%s';src:url('file://%s');}" % (n, os.path.join(ROOT, "art", "fonts", f))
                    for n, f in (("Silkscreen", "Silkscreen-Regular.ttf"), ("Noto Sans", "NotoSans.ttf")))
    page = svg_path[:-4] + ".html"
    with open(page, "w") as f:
        f.write("<!doctype html><meta charset=utf-8><style>%shtml,body{margin:0;overflow:hidden}svg{display:block}</style>%s"
                % (faces, svg))
    prof = tempfile.mkdtemp(prefix="cards_chrome_")
    subprocess.run([CHROME, "--headless=new", "--user-data-dir=" + prof, "--no-first-run", "--disable-background-networking",
                    "--disable-extensions", "--hide-scrollbars", "--allow-file-access-from-files", "--disable-gpu",
                    "--force-device-scale-factor=1", "--window-size=%d,%d" % (width, height), "--screenshot=" + png_path,
                    "file://" + page], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    shutil.rmtree(prof, ignore_errors=True)


def slug(t):
    return re.sub(r"[^a-z0-9]+", "_", t.lower()).strip("_")


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    a = sys.argv[1]
    levels = range(int(a.split("-")[0]), int(a.split("-")[-1]) + 1)
    only = {int(x) for x in sys.argv[2].split(",")} if len(sys.argv) > 2 else None
    env = font_env()
    tmp = tempfile.mkdtemp(prefix="cards_svg_")      # the SVG is an intermediate: only the PNG is kept
    jobs = []
    for lv in levels:
        data = json.load(open(os.path.join(SPEC_DIR, "l%03d.json" % lv)))
        out_dir = os.path.join(OUT_ROOT, "batch%02d" % ((lv - 1) // 5 + 1), "l%03d" % lv)
        os.makedirs(out_dir, exist_ok=True)
        for card in data["cards"]:
            if only and card["stage"] not in only:
                continue
            svg, width = card_svg(card)
            name = "%03d-%d_%s" % (lv, card["stage"], slug(card["title"]))
            sp = os.path.join(tmp, name + ".svg")
            with open(sp, "w") as f:
                f.write(svg)
            pp = os.path.join(out_dir, name + ".png")
            jobs.append((sp, pp, int(width)))
    with concurrent.futures.ThreadPoolExecutor(3) as ex:
        list(ex.map(lambda j: render_png(j[0], j[1], j[2], env), jobs))
    for _, pp, _ in jobs:
        print(os.path.relpath(pp, ROOT))
    for b in sorted({(lv - 1) // 5 + 1 for lv in levels}):
        write_index(b)


def write_index(b):
    """design/review/batchNN/README.md: every card of the batch, in order (open it in a Markdown preview)."""
    root = os.path.join(OUT_ROOT, "batch%02d" % b)
    lines = ["# Batch %02d review cards (generated)" % b, "",
             "Generated by `python3 -I tools/levels/render_cards.py %d-%d` from `design/specs/lNNN.json` "
             "(the Pencil card data). Do not edit; re-export and re-render after a spec change. Views per card: "
             "1 Player view at rest, 2-3 triggered views, DEV view (trigger zones, bot solution line, R/A labels), "
             "DEV notes (R/A mapping, fires, wrong routes, decisions and UNKNOWNs)." % (b * 5 - 4, b * 5), ""]
    for lv_dir in sorted(d for d in os.listdir(root) if d.startswith("l")):
        lines += ["## Level %s" % lv_dir[1:], ""]
        for f in sorted(os.listdir(os.path.join(root, lv_dir))):
            if f.endswith(".png"):
                lines += ["### %s" % f[:-4].replace("_", " ", 1).replace("-", "·", 1), "",
                          "![%s](%s/%s)" % (f[:-4], lv_dir, f), ""]
    with open(os.path.join(root, "README.md"), "w") as fh:
        fh.write("\n".join(lines))


if __name__ == "__main__":
    main()
