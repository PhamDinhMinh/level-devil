"""Nib's movement in a QaPlay run or recorder chunk: walk speeds and vertical moves, classified.

Batch 05 (2026-12-20, owner's F2 on Level 021). One method for every level (L20, L21, L22–L25):
  * Nib = an 8-connected group of near-black pixels (R, G, B < --dark) of 280–900 screen px², 28–52 screen px
    tall, ≤ 32 wide (14 × 40 screen px standing; 26 wide in the Part 1 run pose), at any capture scale. The HUD band (screen y < 90) and
    the side bands (x < 160, x ≥ 1440) are ignored. A local window follows Nib; a full search every 5th frame.
  * Units: screen px of the 1600 × 720 landscape capture (the frame of reference of every measured note).
    At the 0.35 capture scale one capture px = 2.86 screen px: positions ± 3 px. Times are the capture clock
    (± one capture interval: 17 ms at every frame, 33 ms at --every 2).
  * Vertical = Nib's head (top of the box): the Part 1 run pose moves the feet, not the head.

Vertical moves (head rises ≥ 5 px above a level held for 2 samples, followed until 3 samples agree within 2 px):
  bump       rise ≤ 10 and back to the start level                   (a jump with a cell / ceiling right above)
  cell-hop   ends 40–56 px higher with ≤ 4 px overshoot               (straight rise onto the next cell)
  step-jump  ends ≥ 8 px higher with an overshoot > 4 px              (a ballistic jump landing on a higher floor)
  jump       rise > 10 and back to the start level (± 3)              (a ballistic jump on flat ground)
  jump-down  rise > 5, ends lower                                      (jump, then a fall past the start level)
  fall       head drops ≥ 20 px with no rise first                    (walk off an edge)
An event with a step > 60 px between two samples ≤ 50 ms apart is a death / teleport / respawn: dropped.

  python3 -I tools/research/nib_motion.py RUN [--from MS] [--to MS] [--dark N] [--profile] [--json OUT]
RUN is a folder in QAPLAY_DIR (frames.bin or frames.bin.gz; .gz is streamed, never unpacked)."""
import gzip, json, os, struct, sys

ARGS = sys.argv[1:]


def opt(name, default=None, cast=float):
    return cast(ARGS[ARGS.index(name) + 1]) if name in ARGS else default


ROOT = os.path.expanduser(os.environ.get("QAPLAY_DIR", "~/qaplay-runs"))
run = ARGS[0]
d = run if os.path.isdir(run) else os.path.join(ROOT, run)
t_from, t_to = opt("--from", -1e12), opt("--to", 1e12)
DARK = int(opt("--dark", 60))
PROFILE = "--profile" in ARGS
m = json.load(open(os.path.join(d, "meta.json")))
cw, ch = m["cw"], m["ch"]
sx, sy = m["screen"][0] / cw, m["screen"][1] / ch
N = cw * ch * 4 + 8
X0, X1, Y0 = int(160 / sx), int(1440 / sx), int(90 / sy)
AREA = (280 / (sx * sy), 900 / (sx * sy))   # Nib's dark pixels, screen px² → capture px (14 × 40 ≈ 400–560)


def frames():
    raw = os.path.join(d, "frames.bin")
    f = open(raw, "rb") if os.path.exists(raw) else gzip.open(raw + ".gz", "rb")
    while True:
        blk = f.read(N)
        if len(blk) < N:
            return
        yield struct.unpack(">q", blk[:8])[0], memoryview(blk)[8:]


def groups(buf, xa, xb, ya, yb):
    pts = set()
    for y in range(ya, yb):
        row = y * cw * 4
        for x in range(xa, xb):
            p = row + x * 4
            if buf[p] < DARK and buf[p + 1] < DARK and buf[p + 2] < DARK:
                pts.add((x, y))
    out = []
    while pts:
        st = [pts.pop()]
        g = list(st)
        while st:
            x, y = st.pop()
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    q = (x + dx, y + dy)
                    if q in pts:
                        pts.discard(q)
                        st.append(q)
                        g.append(q)
        out.append(g)
    return out


def pick(gs, last):
    best = None
    for g in gs:
        if not AREA[0] <= len(g) <= AREA[1]:
            continue
        xs = [p[0] for p in g]
        ys = [p[1] for p in g]
        w, h = (max(xs) - min(xs) + 1) * sx, (max(ys) - min(ys) + 1) * sy
        if not 28 <= h <= 52 or w > 32:
            continue
        cx, cy = sum(xs) / len(xs), sum(ys) / len(ys)
        dist = 0 if last is None else (cx - last[0]) ** 2 + (cy - last[1]) ** 2
        if best is None or dist < best[0]:
            best = (dist, g, cx, cy)
    return best


# ---- track -----------------------------------------------------------------------------------------------------
t0 = m["t0"]
track = []          # (ms, x_centre, head_y, feet_y, width)
last = None
for i, (ts, buf) in enumerate(frames()):
    ms = (ts - t0) / 1e6
    if ms < t_from:
        continue
    if ms > t_to:
        break
    b = None
    if last is not None:
        lx, ly = int(last[0]), int(last[1])
        b = pick(groups(buf, max(X0, lx - 25), min(X1, lx + 25), max(Y0, ly - 30), min(ch, ly + 30)), last)
    if b is None and i % 5 == 0:
        b = pick(groups(buf, X0, X1, Y0, ch), None)
    if b is None:
        if i % 5 == 0:
            last = None
        continue
    _, g, cx, cy = b
    last = (cx, cy)
    xs = [p[0] for p in g]
    ys = [p[1] for p in g]
    track.append((ms, (min(xs) + max(xs) + 1) / 2 * sx, min(ys) * sy, (max(ys) + 1) * sy, (max(xs) - min(xs) + 1) * sx))

# ---- segments (tracking gaps > 120 ms split) ---------------------------------------------------------------------
segs, cur = [], []
for r in track:
    if cur and r[0] - cur[-1][0] > 120:
        segs.append(cur)
        cur = []
    cur.append(r)
if cur:
    segs.append(cur)


def jumpy(rows):
    return any(abs(b[1] - a[1]) > 60 or abs(b[2] - a[2]) > 60 for a, b in zip(rows, rows[1:]) if b[0] - a[0] <= 50)


walks, moves = [], []
for s in segs:
    # walks: head level within 4 px, x monotonic, ≥ 400 ms and ≥ 40 px
    i = 0
    while i < len(s) - 1:
        j, dirn = i, 0
        while j + 1 < len(s) and abs(s[j + 1][2] - s[i][2]) <= 4:
            dx = s[j + 1][1] - s[j][1]
            dd = (dx > 1) - (dx < -1)
            if dd and dirn and dd != dirn:
                break
            dirn = dirn or dd
            j += 1
        a, b = i, j
        while a < b and abs(s[a + 1][1] - s[a][1]) < 1:      # standing before the walk
            a += 1
        while b > a and abs(s[b][1] - s[b - 1][1]) < 1:      # standing / blocked after it
            b -= 1
        w = s[a:b + 1]
        dt, dx = w[-1][0] - w[0][0], w[-1][1] - w[0][1]
        if dt >= 400 and abs(dx) >= 40 and not jumpy(w):
            # steady speed = median over 300-ms windows (tap play and capture jitter average out)
            win, k2 = [], 0
            for k in range(len(w)):
                while k2 < len(w) and w[k2][0] - w[k][0] < 300:
                    k2 += 1
                if k2 >= len(w):
                    break
                win.append(abs(w[k2][1] - w[k][1]) / (w[k2][0] - w[k][0]) * 1000)
            win.sort()
            walks.append({"t": round(w[0][0]), "dur_ms": round(dt), "dx": round(dx),
                          "speed": round(win[len(win) // 2], 1) if win else round(abs(dx) / dt * 1000, 1),
                          "mean": round(abs(dx) / dt * 1000, 1),
                          "head": round(w[0][2]), "max_w": round(max(r[4] for r in w))})
        i = j + 1
    # vertical moves
    i = 2
    while i < len(s):
        y0 = s[i - 1][2]
        level = abs(s[i - 2][2] - y0) <= 2
        up, down = s[i][2] < y0 - 4, s[i][2] > y0 + 4
        if not level or not (up or down):
            i += 1
            continue
        j = i
        while j + 2 < len(s) and not (abs(s[j][2] - s[j + 1][2]) <= 2 and abs(s[j + 1][2] - s[j + 2][2]) <= 2):
            j += 1
        ev = s[i - 1:j + 1]
        if jumpy(ev) or s[j][0] - s[i - 1][0] > 2500:
            i = j + 1
            continue
        peak = min(ev, key=lambda r: r[2])
        rise, net = y0 - peak[2], y0 - s[j][2]
        over = rise - net
        if down and rise < 5:
            kind = "fall" if net <= -20 else None
        elif rise <= 10 and abs(net) <= 3:
            kind = "bump"
        elif 40 <= net <= 56 and over <= 4:
            kind = "cell-hop"
        elif net >= 8 and over > 4:
            kind = "step-jump"
        elif net >= 8:
            kind = "rise"
        elif abs(net) <= 3:
            kind = "jump"
        else:
            kind = "jump-down"
        if kind:
            tt = s[i - 1][0]
            e = {"t": round(tt), "kind": kind, "rise": round(rise, 1), "net": round(net, 1), "over": round(over, 1),
                 "apex_ms": round(peak[0] - tt), "settle_ms": round(s[j][0] - tt), "dx": round(s[j][1] - s[i - 1][1], 1)}
            if kind == "fall":
                v = [(b[2] - a[2]) / (b[0] - a[0]) * 1000 for a, b in zip(ev, ev[1:]) if b[0] > a[0]]
                e["max_fall"] = round(max(v)) if v else None
            if PROFILE:
                e["profile"] = [(round(r[0] - tt), round(y0 - r[2]), round(r[1] - s[i - 1][1])) for r in ev]
            moves.append(e)
        i = j + 1

# ---- report ------------------------------------------------------------------------------------------------------
print("run %s  window %s..%s ms  tracked %d samples" % (os.path.basename(d), "start" if t_from < -1e11 else int(t_from),
                                                       "end" if t_to > 1e11 else int(t_to), len(track)))
if walks:
    sp = sorted(w["speed"] for w in walks)
    long_ = sorted(w["speed"] for w in walks if w["dur_ms"] >= 1000)
    print("walks %d: speed px/s min %.0f median %.0f p90 %.0f max %.0f;  ≥ 1 s: %s" % (
        len(sp), sp[0], sp[len(sp) // 2], sp[min(len(sp) - 1, int(len(sp) * .9))], sp[-1],
        ("n %d median %.0f" % (len(long_), long_[len(long_) // 2])) if long_ else "none"))
    lm = sorted(w["mean"] for w in walks if w["dur_ms"] >= 1000)
    if lm:
        print("  ≥ 1 s mean speed (first to last moving sample): median %.0f  max %.0f" % (lm[len(lm) // 2], lm[-1]))
    print("  widest box while walking: %d px (14 = walk pose, ≈ 26 = run pose)" % max(w["max_w"] for w in walks))
kinds = {}
for e in moves:
    kinds.setdefault(e["kind"], []).append(e)
for k, es in sorted(kinds.items()):
    def med(key):
        v = sorted(e[key] for e in es if e.get(key) is not None)
        return v[len(v) // 2] if v else None
    print("%-9s n %3d  rise med %s  net med %s  over med %s  apex med %s ms  settle med %s ms  |dx| med %s" % (
        k, len(es), med("rise"), med("net"), med("over"), med("apex_ms"), med("settle_ms"),
        sorted(abs(e["dx"]) for e in es)[len(es) // 2]) + ("  max fall %s px/s" % med("max_fall") if k == "fall" else ""))
for e in moves:
    print("  %8d %-9s rise %5.1f net %6.1f over %4.1f apex +%4d settle +%4d dx %6.1f%s" % (
        e["t"], e["kind"], e["rise"], e["net"], e["over"], e["apex_ms"], e["settle_ms"], e["dx"],
        ("  " + str(e["profile"])) if PROFILE else ""))
out = opt("--json", None, str)
if out:
    json.dump({"run": os.path.basename(d), "from": t_from, "to": t_to, "walks": walks, "moves": moves}, open(out, "w"), indent=1)
