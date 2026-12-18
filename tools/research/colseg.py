"""Per-frame terrain segments (y ranges) on one screen column. usage: RUN X Y0 Y1 [--every MS]  env RGB"""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "android"))
import qaplay
name, x, y0, y1 = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
every = float(sys.argv[6]) / 1000 if len(sys.argv) > 6 else 0
d = os.path.join(qaplay.ROOT, name)
meta = json.load(open(os.path.join(d, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]
sx, sy = meta["screen"][0] / cw, meta["screen"][1] / ch
data, frames = qaplay.load_frames(d, cw, ch)
R, G, B = [int(v) for v in os.environ.get("RGB", "64,138,69").split(",")]
def green(p): return abs(data[p]-R) < 14 and abs(data[p+1]-G) < 14 and abs(data[p+2]-B) < 14
last = -1e9; cx = int(x / sx)
for ts, off in frames:
    t = (ts - t0) / 1e6
    if t - last < every: continue
    last = t; segs = []; st = None
    for yy in range(int(y0 / sy), int(y1 / sy)):
        g = green(off + (yy * cw + cx) * 4)
        if g and st is None: st = yy
        if not g and st is not None: segs.append((int(st*sy), int(yy*sy))); st = None
    if st is not None: segs.append((int(st*sy), int(y1)))
    print("%6.2f %s" % (t, " ".join("%d-%d" % s for s in segs)))
