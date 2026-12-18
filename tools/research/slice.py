"""Stream a recorder chunk (frames.bin.gz) and write a small run with only frames in [FROM,TO] ms, every K-th.
Usage: python3 -I slice.py SRC_NAME DST_NAME FROM_MS TO_MS [K]   (names relative to $QAPLAY_DIR)"""
import gzip, json, os, struct, sys
R = os.path.expanduser(os.environ["QAPLAY_DIR"])
src, dst, a, b = sys.argv[1], sys.argv[2], float(sys.argv[3]), float(sys.argv[4])
k = int(sys.argv[5]) if len(sys.argv) > 5 else 1
meta = json.load(open(os.path.join(R, src, "meta.json")))
n = meta["cw"] * meta["ch"] * 4 + 8
t0 = meta["t0"]
os.makedirs(os.path.join(R, dst), exist_ok=True)
out = open(os.path.join(R, dst, "frames.bin"), "wb")
kept = i = 0
with gzip.open(os.path.join(R, src, "frames.bin.gz"), "rb") as f:
    while True:
        rec = f.read(n)
        if len(rec) < n:
            break
        ms = (struct.unpack(">q", rec[:8])[0] - t0) / 1e6
        if ms > b:
            break
        if ms >= a and i % k == 0:
            out.write(rec); kept += 1
        if ms >= a:
            i += 1
out.close()
meta["name"] = dst; meta["frames"] = kept
json.dump(meta, open(os.path.join(R, dst, "meta.json"), "w"), indent=1)
print(dst, "frames", kept)
