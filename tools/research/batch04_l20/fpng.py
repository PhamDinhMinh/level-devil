"""Dump frames of a run nearest to given ms as full-screen-scaled PNG (capture res). usage: RUN OUTDIR MS [MS...]"""
import json, os, sys
sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "..", "android"))
import qaplay
name, outd = sys.argv[1], sys.argv[2]
d = os.path.join(qaplay.ROOT, name)
meta = json.load(open(os.path.join(d, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]
data, frames = qaplay.load_frames(d, cw, ch)
os.makedirs(outd, exist_ok=True)
for want in [float(v) for v in sys.argv[3:]]:
    ts, off = min(frames, key=lambda f: abs((f[0]-t0)/1e6 - want))
    ms = (ts - t0) / 1e6
    buf = bytearray(cw * ch * 3)
    src = data[off:off + cw * ch * 4]
    buf[0::3], buf[1::3], buf[2::3] = src[0::4], src[1::4], src[2::4]
    p = os.path.join(outd, "f%d.png" % round(ms))
    qaplay.write_png(p, cw, ch, buf); print(p)
