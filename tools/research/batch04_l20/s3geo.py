"""S3 geometry per frame: square extremes (x>=540), plank endpoints (x<540 region excluding left ledge), right stub."""
import json, os, sys
sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "..", "android"))
import qaplay
name, a, b = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])
d = os.path.join(qaplay.ROOT, name)
meta = json.load(open(os.path.join(d, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]; s = 1600 / cw
data, frames = qaplay.load_frames(d, cw, ch)
R, G, B = 58, 105, 85
def g(off, x, y):
    p = off + (y * cw + x) * 4
    return abs(data[p]-R) < 16 and abs(data[p+1]-G) < 16 and abs(data[p+2]-B) < 16
X540, X1300, X294, Y385 = int(540/s), int(1300/s), int(294/s)+1, int(385/s)
for ts, off in frames:
    t = (ts - t0) / 1e6
    if t < a or t > b: continue
    pts = [(x, y) for y in range(20, int(605/s)) for x in range(X540, X1300) if g(off, x, y)]
    pl = [(x, y) for y in range(20, int(605/s)) for x in range(int(160/s), X540) if g(off, x, y) and not (x < X294 and y >= Y385)]
    def fmt(p): return "(%d,%d)" % (p[0]*s, p[1]*s)
    out = "%7.0f" % t
    if pts:
        top = min(pts, key=lambda p: (p[1], p[0])); bot = max(pts, key=lambda p: (p[1], -p[0]))
        lef = min(pts, key=lambda p: (p[0], p[1])); rig = max(pts, key=lambda p: (p[0], p[1]))
        out += " SQ top%s right%s bot%s left%s n=%d" % (fmt(top), fmt(rig), fmt(bot), fmt(lef), len(pts))
    if pl:
        out += " PL minx%s maxx%s miny%s n=%d" % (fmt(min(pl)), fmt(max(pl)), fmt(min(pl, key=lambda p: p[1])), len(pl))
    # right stub: leftmost terrain on row y=392 from right
    yy = int(392/s); x = int(1439/s)
    while x > 0 and g(off, x, yy): x -= 1
    out += " STUB%d" % ((x+1)*s)
    print(out)
