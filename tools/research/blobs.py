"""Near-black objects per frame of a QaPlay run (player, saws, spikes drawn in black).

  python3 -I tools/research/blobs.py RUN [--from MS] [--to MS] [--every MS] [--dark N] [--min PX]
                                         [--crop X,Y,W,H] [--colors MS] [--rgb R,G,B [--tol N]]

For each kept frame prints the connected groups of pixels whose R, G and B are all below --dark
(default 20: the reference game's background is ≈ (45, 20, 9), the player and saws are ≈ black), as
full-screen boxes  x0-x1,y0-y1 (pixel count). A line is printed only when the boxes change by more
than 2 screen px, so motion reads as a short timeline. --colors MS prints the commonest colours of
one frame instead (to pick --dark or --rgb). --rgb R,G,B matches one colour (±--tol, default 14)
instead of near-black, for objects drawn in a dark tint (L16 saws ≈ (79, 40, 21)). Works on frames.bin or frames.bin.gz in QAPLAY_DIR/RUN.
"""
import collections
import json
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "android"))
import qaplay  # noqa: E402


def opt(args, name, default, conv=float):
    if name in args:
        i = args.index(name)
        v = args[i + 1]
        del args[i:i + 2]
        return conv(v)
    return default


def main():
    args = sys.argv[1:]
    t_from = opt(args, "--from", -1e9)
    t_to = opt(args, "--to", 1e9)
    every = opt(args, "--every", 0)
    dark = opt(args, "--dark", 20, int)
    min_px = opt(args, "--min", 4, int)
    crop = opt(args, "--crop", None, lambda s: [int(v) for v in s.split(",")])
    colors = opt(args, "--colors", None)
    rgb = opt(args, "--rgb", None, lambda s: [int(v) for v in s.split(",")])
    tol = opt(args, "--tol", 14, int)
    name = args[0]
    d = os.path.join(qaplay.ROOT, name)
    meta = json.load(open(os.path.join(d, "meta.json")))
    cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]
    sx, sy = meta["screen"][0] / cw, meta["screen"][1] / ch
    if crop:
        bx, by = int(crop[0] / sx), int(crop[1] / sy)
        bw, bh = int(crop[2] / sx), int(crop[3] / sy)
    else:   # play area without the HUD row and the touch buttons
        bx, by, bw, bh = int(160 / sx), int(90 / sy), int(1280 / sx), int(510 / sy)
    data, frames = qaplay.load_frames(d, cw, ch)
    if colors is not None:
        best = min(frames, key=lambda f: abs((f[0] - t0) / 1e6 - colors))
        c = collections.Counter()
        for y in range(by, by + bh):
            for x in range(bx, bx + bw):
                p = best[1] + (y * cw + x) * 4
                c[tuple(data[p:p + 3])] += 1
        for col, k in c.most_common(12):
            print(col, k)
        return
    keys = [(k["ns"], k["act"], k["key"]) for k in meta["keys"]]
    last_ms, last_boxes = -1e9, None
    for ts, off in frames:
        ms = (ts - t0) / 1e6
        if ms < t_from or ms > t_to or ms - last_ms < every:
            continue
        last_ms = ms
        mask = set()
        for y in range(by, by + bh):
            row = data[off + (y * cw + bx) * 4: off + (y * cw + bx + bw) * 4]
            for x in range(bw):
                r, g, b = row[x * 4], row[x * 4 + 1], row[x * 4 + 2]
                if rgb:
                    if abs(r - rgb[0]) <= tol and abs(g - rgb[1]) <= tol and abs(b - rgb[2]) <= tol:
                        mask.add((bx + x, y))
                elif r < dark and g < dark and b < dark:
                    mask.add((bx + x, y))
        boxes = []
        while mask:
            stack = [mask.pop()]
            xs, ys = [], []
            while stack:
                x, y = stack.pop()
                xs.append(x)
                ys.append(y)
                for nb in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if nb in mask:
                        mask.remove(nb)
                        stack.append(nb)
            if len(xs) >= min_px:
                boxes.append((round(min(xs) * sx), round((max(xs) + 1) * sx), round(min(ys) * sy),
                              round((max(ys) + 1) * sy), len(xs)))
        boxes.sort()
        same = last_boxes is not None and len(boxes) == len(last_boxes) and all(
            max(abs(a[i] - b[i]) for i in range(4)) <= 2 for a, b in zip(boxes, last_boxes))
        if same:
            continue
        last_boxes = boxes
        held = "".join(sorted(qaplay.abbr(k) for k in qaplay.keys_at(keys, ts))) or "-"
        print("%6d %-3s %s" % (round(ms), held,
                               "  ".join("%d-%d,%d-%d(%d)" % b for b in boxes) or "(none)"))


if __name__ == "__main__":
    main()
