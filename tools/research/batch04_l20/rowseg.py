"""Terrain runs along screen rows at given times. usage: RUN T1,T2.. Y1,Y2..  (env RGB)"""
import json, os, sys
sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "..", "android"))
import qaplay
name = sys.argv[1]; ts = [float(v) for v in sys.argv[2].split(",")]; ys = [int(v) for v in sys.argv[3].split(",")]
d = os.path.join(qaplay.ROOT, name); meta = json.load(open(os.path.join(d, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]; sx, sy = 1600 / cw, 720 / ch
data, frames = qaplay.load_frames(d, cw, ch)
R, G, B = [int(v) for v in os.environ.get("RGB", "58,105,85").split(",")]
for T in ts:
    ts_, off = min(frames, key=lambda f: abs((f[0] - t0) / 1e6 - T))
    for Y in ys:
        yy = int(Y / sy); segs = []; st = None
        for x in range(cw):
            p = off + (yy * cw + x) * 4
            g = abs(data[p] - R) < 14 and abs(data[p + 1] - G) < 14 and abs(data[p + 2] - B) < 14
            if g and st is None: st = x
            if not g and st is not None: segs.append((int(st * sx), int(x * sx))); st = None
        if st is not None: segs.append((int(st * sx), 1600))
        print("%.0f y%d %s" % ((ts_ - t0) / 1e6, Y, " ".join("%d-%d" % s for s in segs)))
