"""Terrain mask summary per frame: for each capture row print terrain runs in screen px. usage: RUN MS [ystep]"""
import json, os, sys
sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "..", "android"))
import qaplay
name, want = sys.argv[1], float(sys.argv[2]); ys = int(sys.argv[3]) if len(sys.argv) > 3 else 4
d = os.path.join(qaplay.ROOT, name)
meta = json.load(open(os.path.join(d, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]; s = 1600 / cw
data, frames = qaplay.load_frames(d, cw, ch)
ts, off = min(frames, key=lambda f: abs((f[0]-t0)/1e6 - want))
R, G, B = [int(v) for v in os.environ.get("RGB", "58,105,85").split(",")]
print("t=%.0f" % ((ts - t0) / 1e6))
for y in range(0, ch, ys):
    runs = []; st = None
    for x in range(cw + 1):
        g = False
        if x < cw:
            p = off + (y * cw + x) * 4
            g = abs(data[p]-R) < 16 and abs(data[p+1]-G) < 16 and abs(data[p+2]-B) < 16
        if g and st is None: st = x
        if not g and st is not None:
            runs.append("%d-%d" % (st * s, x * s)); st = None
    print("y%4d %s" % (y * s, " ".join(runs)))
