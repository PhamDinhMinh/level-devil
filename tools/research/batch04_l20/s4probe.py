"""Per-frame Nib bbox (screen px) + terrain probes. Usage: s4probe.py RUN [x,y ...] (screen px probes)"""
import json, os, struct, sys
R = os.path.expanduser(os.environ["QAPLAY_DIR"])
run = sys.argv[1]; probes = [tuple(int(v) for v in p.split(",")) for p in sys.argv[2:]]
m = json.load(open(os.path.join(R, run, "meta.json"))); cw, ch, t0 = m["cw"], m["ch"], m["t0"]
n = cw * ch * 4 + 8; s = 0.35
data = open(os.path.join(R, run, "frames.bin"), "rb").read()
for i in range(len(data) // n):
    o = i * n; ms = (struct.unpack(">q", data[o:o+8])[0] - t0) / 1e6; px = data[o+8:o+n]
    xs = []; ys = []
    for y in range(25, 200):   # skip HUD and controls band
        row = px[y*cw*4:(y+1)*cw*4]
        for x in range(56, 504):
            if row[x*4] < 40 and row[x*4+1] < 40 and row[x*4+2] < 40:
                xs.append(x); ys.append(y)
    nb = "-" if not xs else "x%4d-%4d y%3d-%3d" % (min(xs)/s, max(xs)/s, min(ys)/s, max(ys)/s)
    pr = ""
    for (X, Y) in probes:
        cx, cy = int(X*s), int(Y*s); r, g, b = px[(cy*cw+cx)*4:(cy*cw+cx)*4+3]
        pr += " " + ("T" if (abs(r-58) < 20 and abs(g-105) < 20) else "." if (abs(r-176) < 25 and abs(g-214) < 25) else "?")
    print("%7.0f %-24s %s" % (ms, nb, pr))
