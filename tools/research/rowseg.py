"""Terrain-coloured segments along one screen row, per frame, with Nib's box: for a thing in the colour of the ground that moves over open air
(the walking block of reference L42). colseg.py does the same for a column.
Usage: [RGB=r,g,b] python3 -I tools/research/rowseg.py RUN Y X0 X1 FROM_MS TO_MS [EVERY_MS]   (screen px of 1600 x 720; run in QAPLAY_DIR)
Prints: ms | Nib x0-x1,y0-y1 | L R J when that button is lit | segments x0-x1 of the ground colour on row Y. Unchanged lines are left out."""
import json, os, struct, sys
R = os.path.expanduser(os.environ.get("QAPLAY_DIR", "~/qaplay-runs"))
run, y, x0, x1, a, b = sys.argv[1], *map(float, sys.argv[2:7])
every = float(sys.argv[7]) if len(sys.argv) > 7 else 0
rgb = tuple(map(int, os.environ.get("RGB", "104,33,37").split(",")))
m = json.load(open(os.path.join(R, run, "meta.json")))
cw, ch, t0 = m["cw"], m["ch"], m["t0"]
s = m["screen"][0] / cw
n = cw * ch * 4 + 8
near = lambda p, q, t: all(abs(p[i] - q[i]) <= t for i in range(3))
last, seen = None, -1e9
with open(os.path.join(R, run, "frames.bin"), "rb") as f:
    while True:
        h = f.read(8)
        if len(h) < 8:
            break
        ms = (struct.unpack(">q", h)[0] - t0) / 1e6
        if ms > b:
            break
        if ms < a or ms - seen < every:
            f.seek(n - 8, 1)
            continue
        seen = ms
        px = f.read(n - 8)
        at = lambda X, Y: px[(int(Y / s) * cw + int(X / s)) * 4:(int(Y / s) * cw + int(X / s)) * 4 + 3]
        segs, st = [], None
        for cx in range(int(x0 / s), int(x1 / s) + 1):
            o = (int(y / s) * cw + cx) * 4
            hit = near(px[o:o + 3], rgb, 16)
            if hit and st is None:
                st = cx
            if not hit and st is not None:
                segs.append((round(st * s), round(cx * s)))
                st = None
        if st is not None:
            segs.append((round(st * s), round(x1)))
        xs, ys = [], []
        for yy in range(int(50 / s), int(600 / s)):
            row = px[yy * cw * 4:(yy + 1) * cw * 4]
            for xx in range(int(161 / s), int(1439 / s)):
                if row[xx * 4] < 20 and row[xx * 4 + 1] < 20 and row[xx * 4 + 2] < 20:
                    xs.append(xx)
                    ys.append(yy)
        nib = "%d-%d,%d-%d" % (min(xs) * s, (max(xs) + 1) * s, min(ys) * s, (max(ys) + 1) * s) if xs else "none"
        keys = "".join(k if at(X, Y)[0] > 200 and at(X, Y)[1] > 140 else "-" for k, X, Y in (("L", 310, 658), ("R", 480, 655), ("J", 1297, 664)))
        line = "%s | %s | %s" % (nib, keys, " ".join("%d-%d" % q for q in segs))
        if line != last:
            print("%7.0f | %s" % (ms, line))
        last = line
