import json, mmap, os, struct, sys
ROOT = os.environ.get("QAPLAY_DIR") or os.path.expanduser("~/qaplay-runs")
CW, CH = 560, 252
N = CW*CH*4+8
class Run:
    def __init__(s, name):
        d = os.path.join(ROOT, name)
        s.meta = json.load(open(os.path.join(d, "meta.json")))
        f = open(os.path.join(d, "frames.bin"), "rb")
        s.data = mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ)
        s.n = len(s.data)//N
        s.t0 = s.meta["t0"]
    def ts(s, i):
        return (struct.unpack(">q", s.data[i*N:i*N+8])[0]-s.t0)/1e9
    def frame(s, i):
        return memoryview(s.data)[i*N+8:(i+1)*N]
    def at(s, t):
        lo, hi = 0, s.n-1
        while lo < hi:
            m = (lo+hi)//2
            if s.ts(m) < t: lo = m+1
            else: hi = m
        return lo
    def px(s, i, x, y):
        o = i*N+8+(y*CW+x)*4
        return tuple(s.data[o:o+3])
