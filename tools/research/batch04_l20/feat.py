"""Stream chunk; per frame in [A,B] ms (every E ms): Nib bbox (screen px) and terrain top-y per column.
usage: feat.py SRC A B E [XSTEP]"""
import gzip, json, os, struct, sys
R = os.path.expanduser(os.environ["QAPLAY_DIR"])
src, a, b, e = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), float(sys.argv[4])
xs = int(sys.argv[5]) if len(sys.argv) > 5 else 40
meta = json.load(open(os.path.join(R, src, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]; n = cw*ch*4+8
S = 1600/cw
def terr(p, o): return abs(p[o]-58) < 16 and abs(p[o+1]-105) < 16 and abs(p[o+2]-85) < 16
cols = [int(x/S) for x in range(160, 1441, xs)]
last = -1e9
with gzip.open(os.path.join(R, src, "frames.bin.gz"), "rb") as f:
    while True:
        rec = f.read(n)
        if len(rec) < n: break
        ms = (struct.unpack(">q", rec[:8])[0]-t0)/1e6
        if ms < a: continue
        if ms > b: break
        if ms - last < e: continue
        last = ms; p = rec[8:]
        x0 = y0 = 9999; x1 = y1 = -1; cnt = 0
        for y in range(int(80/S), int(560/S)):
            row = y*cw*4
            for x in range(int(160/S), int(1440/S)):
                o = row+x*4
                if p[o] < 40 and p[o+1] < 40 and p[o+2] < 40:
                    cnt += 1; x0 = min(x0, x); x1 = max(x1, x); y0 = min(y0, y); y1 = max(y1, y)
        tops = []
        for cx in cols:
            t = "-"
            for y in range(int(150/S), int(700/S)):
                if terr(p, (y*cw+cx)*4): t = str(int(y*S)); break
            tops.append(t)
        nib = "nib %4d-%4d y%3d-%3d n%3d" % (x0*S, x1*S, y0*S, y1*S, cnt) if cnt else "nib none"
        print("%7.0f %s | %s" % (ms, nib, " ".join(tops)))
