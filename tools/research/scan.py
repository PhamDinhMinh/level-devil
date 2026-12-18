"""Stream a chunk once; every STEP ms save a thumbnail (downscaled 1/2) into an overview run, and print per-second
summary: count of Nib-black pixels in play area, mean brightness, and dominant colour, to locate stages/deaths/ads.
Usage: python3 -I scan.py SRC_NAME STEP_MS"""
import gzip, json, os, struct, sys
R = os.path.expanduser(os.environ["QAPLAY_DIR"])
src, step = sys.argv[1], float(sys.argv[2])
meta = json.load(open(os.path.join(R, src, "meta.json")))
cw, ch = meta["cw"], meta["ch"]; n = cw * ch * 4 + 8; t0 = meta["t0"]
dst = src + "_ov"; os.makedirs(os.path.join(R, dst), exist_ok=True)
out = open(os.path.join(R, dst, "frames.bin"), "wb")
want = 0; kept = 0
with gzip.open(os.path.join(R, src, "frames.bin.gz"), "rb") as f:
    while True:
        rec = f.read(n)
        if len(rec) < n: break
        ms = (struct.unpack(">q", rec[:8])[0] - t0) / 1e6
        if ms >= want:
            out.write(rec); kept += 1; want = ms + step
            px = rec[8:]
            # sample grid
            from collections import Counter
            c = Counter()
            blk = 0
            for y in range(20, ch, 8):
                row = px[y * cw * 4:(y + 1) * cw * 4]
                for x in range(0, cw, 8):
                    r, g, bb = row[x*4], row[x*4+1], row[x*4+2]
                    c[(r // 16, g // 16, bb // 16)] += 1
                    if r < 40 and g < 40 and bb < 40: blk += 1
            top = c.most_common(2)
            print("%8.0f blk=%3d top=%s" % (ms, blk, " ".join("%02x%02x%02x:%d" % (a*16, b*16, cc*16, v) for (a, b, cc), v in top)))
out.close()
meta["name"] = dst; meta["frames"] = kept
json.dump(meta, open(os.path.join(R, dst, "meta.json"), "w"), indent=1)
