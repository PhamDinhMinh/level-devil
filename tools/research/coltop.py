"""Per-frame bottom y of green objects on given screen x columns. usage: RUN X1,X2,.. Y0 Y1 [--every MS]"""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "android"))
import qaplay
name, xs, y0, y1 = sys.argv[1], [int(v) for v in sys.argv[2].split(",")], int(sys.argv[3]), int(sys.argv[4])
every = float(sys.argv[6]) if len(sys.argv) > 6 and sys.argv[5] == "--every" else 0
d = os.path.join(qaplay.ROOT, name)
meta = json.load(open(os.path.join(d, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]
sx, sy = meta["screen"][0] / cw, meta["screen"][1] / ch
data, frames = qaplay.load_frames(d, cw, ch)
R, G, B = [int(v) for v in os.environ.get("RGB", "87,150,117").split(",")]
def green(p): return abs(data[p]-R) < 14 and abs(data[p+1]-G) < 14 and abs(data[p+2]-B) < 14
last = -1e9
for ts, off in frames:
    t = (ts - t0) / 1e6
    if t - last < every: continue
    last = t
    row = []
    for x in xs:
        cx = int(x / sx); b = -1
        for yy in range(int(y0 / sy), int(y1 / sy)):
            if green(off + (yy * cw + cx) * 4): b = int(yy * sy); break
        row.append(b)
    print("%6d %s" % (t, " ".join("%4d" % v for v in row)))
