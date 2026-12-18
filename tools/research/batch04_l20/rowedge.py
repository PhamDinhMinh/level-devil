"""For chosen times, for rows Y print terrain runs (screen x ranges). usage: RUN T1,T2,.. Y1,Y2,..  env RGB"""
import json, os, sys
sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "..", "android"))
import qaplay
name = sys.argv[1]; ts_want = [float(v) for v in sys.argv[2].split(",")]; ys = [int(v) for v in sys.argv[3].split(",")]
d = os.path.join(qaplay.ROOT, name); meta = json.load(open(os.path.join(d, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]; sx, sy = 1600 / cw, 720 / ch
data, frames = qaplay.load_frames(d, cw, ch)
R, G, B = [int(v) for v in os.environ.get("RGB", "58,105,85").split(",")]
for tw in ts_want:
    ts, off = min(frames, key=lambda f: abs((f[0] - t0) / 1e6 - tw))
    print("t=%.0f" % ((ts - t0) / 1e6))
    for y in ys:
        cy = int(y / sy); runs = []; st = None
        for cx in range(cw):
            p = off + (cy * cw + cx) * 4
            g = abs(data[p]-R) < 14 and abs(data[p+1]-G) < 14 and abs(data[p+2]-B) < 14
            if g and st is None: st = cx
            if not g and st is not None: runs.append((st, cx)); st = None
        if st is not None: runs.append((st, cw))
        print("  y=%d " % y + " ".join("%d-%d" % (round(a * sx), round(b * sx)) for a, b in runs))
