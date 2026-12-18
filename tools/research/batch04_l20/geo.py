"""Terrain runs on rows / columns of one frame (screen px). Usage: geo.py RUN MS rows=Y1,Y2 cols=X1,X2"""
import json, os, struct, sys
R = os.path.expanduser(os.environ["QAPLAY_DIR"])
run, want = sys.argv[1], float(sys.argv[2])
rows = cols = []
for a in sys.argv[3:]:
    k, v = a.split("="); vals = [int(t) for t in v.split(",")]
    if k == "rows": rows = vals
    else: cols = vals
m = json.load(open(os.path.join(R, run, "meta.json"))); cw, ch, t0 = m["cw"], m["ch"], m["t0"]
n = cw * ch * 4 + 8; s = 0.35
data = open(os.path.join(R, run, "frames.bin"), "rb").read()
best = min(range(len(data)//n), key=lambda i: abs((struct.unpack(">q", data[i*n:i*n+8])[0]-t0)/1e6 - want))
o = best*n; px = data[o+8:o+n]; print("frame ms", (struct.unpack(">q", data[o:o+8])[0]-t0)/1e6)
def cls(x, y):
    r, g, b = px[(y*cw+x)*4:(y*cw+x)*4+3]
    if abs(r-58) < 20 and abs(g-105) < 20 and abs(b-85) < 20: return "T"
    if r < 40 and g < 40 and b < 40: return "N"
    if abs(r-176) < 25 and abs(g-214) < 25: return "."
    return "?"
def runs(seq):
    out = []; start = 0
    for i in range(1, len(seq)+1):
        if i == len(seq) or seq[i][1] != seq[start][1]:
            out.append((seq[start][0], seq[i-1][0], seq[start][1])); start = i
    return out
for Y in rows:
    y = int(Y*s); seq = [(int(x/s), cls(x, y)) for x in range(cw)]
    print("row", Y, " ".join("%s:%d-%d" % (c, a, b) for a, b, c in runs(seq) if c != "."))
for X in cols:
    x = int(X*s); seq = [(int(y/s), cls(x, y)) for y in range(ch)]
    print("col", X, " ".join("%s:%d-%d" % (c, a, b) for a, b, c in runs(seq) if c != "."))
