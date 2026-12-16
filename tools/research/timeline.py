"""Coarse timeline of a recorded chunk: per ~0.5 s, classify the screen (map / devil transition / ad / game by
background colour + progress dots + retry text). Usage: python3 -I timeline.py RUN [RUN...]  (QAPLAY_DIR set)"""
import gzip, json, os, struct, sys
from collections import Counter

ROOT = os.environ["QAPLAY_DIR"]


def frames(d, cw, ch):
    n = cw * ch * 4 + 8
    raw = os.path.join(d, "frames.bin")
    f = open(raw, "rb") if os.path.exists(raw) else gzip.open(raw + ".gz", "rb")
    while True:
        b = f.read(n)
        if len(b) < n:
            return
        yield struct.unpack(">q", b[:8])[0], b[8:]


def px(buf, cw, x, y):
    o = (y * cw + x) * 4
    return buf[o], buf[o + 1], buf[o + 2]


def classify(buf, cw, ch):
    # play area capture x 56..504 (screen 160..1440); sample a grid
    cols = Counter()
    for y in range(20, 200, 12):
        for x in range(60, 500, 12):
            r, g, b = px(buf, cw, x, y)
            cols[(r // 16, g // 16, b // 16)] += 1
    (top, cnt), = cols.most_common(1)
    total = sum(cols.values())
    r, g, b = top[0] * 16 + 8, top[1] * 16 + 8, top[2] * 16 + 8
    # progress dots: row y≈7 capture, x 230..330: count dark filled squares
    if (r, g, b) and r > 80 and g < 50 and b < 40 and cnt > total * 0.5:
        return "devil/red", (r, g, b)
    if cnt < total * 0.35:
        return "busy(ad/map?)", (r, g, b)
    return "bg", (r, g, b)


for run in sys.argv[1:]:
    d = os.path.join(ROOT, run)
    m = json.load(open(os.path.join(d, "meta.json")))
    cw, ch, t0 = m["cw"], m["ch"], m["t0"]
    last, seg_start, out, next_t = None, None, [], 0.0
    for ts, buf in frames(d, cw, ch):
        t = (ts - t0) / 1e9
        if t < next_t:
            continue
        next_t = t + 0.5
        kind, rgb = classify(buf, cw, ch)
        key = kind if kind != "bg" else "bg%02x%02x%02x" % tuple(c & 0xE0 for c in rgb)
        if key != last:
            if last is not None:
                out.append((seg_start, t, last))
            last, seg_start = key, t
    out.append((seg_start, t, last))
    print("==", run)
    for a, b, k in out:
        if b - a >= 1.0:
            print("%7.1f-%7.1f %5.1fs %s" % (a, b, b - a, k))
