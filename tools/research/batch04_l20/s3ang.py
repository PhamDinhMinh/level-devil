"""Per frame: square rotation (deg, + = clockwise on screen) from the farthest terrain px within r<=245 of (800,406),
Nib black box, right stub left x (row y392), plank right-end x (rightmost terrain px x<600,y<380)."""
import json, os, sys, math
sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "..", "android"))
import qaplay
name = sys.argv[1]; a = float(sys.argv[2]) if len(sys.argv) > 2 else -1e9; b = float(sys.argv[3]) if len(sys.argv) > 3 else 1e18
off_ms = float(os.environ.get("OFF", "0"))
d = os.path.join(qaplay.ROOT, name)
meta = json.load(open(os.path.join(d, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]; s = 1600 / cw
data, frames = qaplay.load_frames(d, cw, ch)
R, G, B = 58, 105, 85
CX, CY = 800 / s, 406 / s; RR = 245 / s
prev = 0.0
for ts, off in frames:
    t = (ts - t0) / 1e6
    if t < a or t > b: continue
    best = (-1, 0, 0); blk = []
    for y in range(int(30/s), int(610/s)):
        row = off + y * cw * 4
        for x in range(int(160/s), int(1440/s)):
            p = row + x * 4
            r_, g_, b_ = data[p], data[p+1], data[p+2]
            if r_ < 40 and g_ < 40 and b_ < 40 and y > 60 / s:
                blk.append((x, y)); continue
            dx, dy = x - CX, y - CY
            dd = dx*dx + dy*dy
            if dd <= RR*RR and dd > best[0] and abs(r_-R) < 16 and abs(g_-G) < 16 and abs(b_-B) < 16:
                best = (dd, dx, dy)
    phi = math.degrees(math.atan2(best[2], best[1]))
    th = (phi - 45) % 90
    if th > 45: th -= 90
    # unwrap near prev
    cand = [th + k * 90 for k in (-2, -1, 0, 1, 2)]
    th = min(cand, key=lambda c: abs(c - prev)); prev = th
    yy = int(392 / s); x = int(1439 / s)
    while x > 0:
        p = off + (yy * cw + x) * 4
        if not (abs(data[p]-R) < 16 and abs(data[p+1]-G) < 16 and abs(data[p+2]-B) < 16): break
        x -= 1
    stub = (x + 1) * s
    nib = "-"
    if 20 < len(blk) < 400:
        xs = [p[0] for p in blk]; ys = [p[1] for p in blk]
        nib = "%d-%d,%d-%d(%d)" % (min(xs)*s, max(xs)*s, min(ys)*s, max(ys)*s, len(blk))
    elif len(blk) >= 400: nib = "BLK%d" % len(blk)
    elif len(blk) > 0: nib = "dbr%d" % len(blk)
    print("%8.0f rot=%6.1f stub=%4d nib=%s r=%.0f" % (t + off_ms, th, stub, nib, math.sqrt(max(best[0],0)) * s))
