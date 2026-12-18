#!/usr/bin/env python3
"""Device gameplay research / QA runner around the on-device QaPlay tool (tools/android/qaplay/).

One attempt = a timed key script played on the phone while the screen is captured at the display
rate (≈ 60 fps, reduced size), on one shared clock. Every attempt is logged with its input sequence,
timing accuracy, outcome and failure cause, so timing can be tuned from evidence instead of guesswork.

  python3 -I tools/android/qaplay.py run  NAME  "press right|wait 0.4|hold 0.3 space|wait 1|clear" [opts]
  python3 -I tools/android/qaplay.py run  NAME  @script.txt                     [opts]
  python3 -I tools/android/qaplay.py run  NAME  "tdown 0 540 654|wait 0.3|ttap 1292 654|wait 0.3|tup 0"
                                              real multi-touch (pointer ids, screen px); see QaPlay.java
  closed-loop steps (on the phone, from live frames): sync X0 X1 Y RMIN RMAX [TIMEOUT] waits for a pixel with
  RMIN <= red <= RMAX on row Y; free X0 X1 Y1[,Y2..] RMIN RMAX [TIMEOUT] waits until none of the rows has one
  (a lane clear of falling hazards); later steps are timed from the matching frame (see QaPlay.java)
  python3 -I tools/android/qaplay.py sheet NAME [--from MS] [--to MS] [--step MS] [--cols N]
                                              [--crop X,Y,W,H] [--zoom N]
  python3 -I tools/android/qaplay.py track NAME [--crop X,Y,W,H] [--every MS]
                                              player (darkest pixels) position per frame
  python3 -I tools/android/qaplay.py profile NAME Y [--x X0,X1] [--every MS] [--light L] [--diff]
                                              open spans along screen row Y whenever they change
                                              (pits opening/moving, blocks rising, spikes growing);
                                              --diff: spans that changed versus the first frame
  python3 -I tools/android/qaplay.py note NAME --result cleared|died|partial|aborted
                                              [--deaths N] [--cause TEXT]
  python3 -I tools/android/qaplay.py snap NAME          full-resolution screenshot (menus, dialogs)
  python3 -I tools/android/qaplay.py tap  X Y           one tap in screen pixels (menus only)
  python3 -I tools/android/qaplay.py log  [--stage S]   attempts so far

Options for run:
  --stage L2S2   group attempts by stage        --tail SEC   capture after the script (default 1.2)
  --lead SEC     delay before the first input   --scale F    capture scale (default 0.35 = 560x252)
  --every N      capture every Nth frame (default 1; 4–6 for runs over ~6 s on a low-RAM phone)
  --step MS      sheet spacing (default 100)    --note TEXT  why this attempt differs from the last
  --crop X,Y,W,H play area in full-screen pixels, used by sheet / track
  --ready X,Y,W,H wait until the player stands still inside this box (respawn finished) before starting
  --retry-tap X,Y  while waiting, tap here when no player is visible ("tap to retry" screens)
  --restart X,Y  tap the game's restart button first (fresh start while the player is still alive)
  --dark N       --ready / track: a pixel is "player" when R, G and B are all below N (default 60;
                 dark themes such as reference Level 16, background (46, 20, 8), need 20)

Files: QAPLAY_DIR (default: the session scratchpad if set, else ~/qaplay-runs)/<NAME>/
  log.txt (device log: T0, every key with its lateness in µs), meta.json, sheet.png
  attempts.jsonl in QAPLAY_DIR collects one line per attempt (input sequence, timing, outcome, cause).
Frames stay on this Mac; reference-game captures are research evidence and are not committed.
"""
import json
import os
import struct
import subprocess
import sys
import time
import zlib

ADB = os.environ.get("ADB") or os.path.expanduser("~/Library/Android/sdk/platform-tools/adb")
HERE = os.path.dirname(os.path.abspath(__file__))
JAR = os.path.join(HERE, "qaplay", "build", "qaplay.jar")
DEV = "/data/local/tmp"
ROOT = os.environ.get("QAPLAY_DIR") or os.path.expanduser("~/qaplay-runs")


def adb(*args, capture=True, check=True):
    r = subprocess.run([ADB, *args], capture_output=capture, check=False)
    if check and r.returncode != 0:
        raise SystemExit("adb %s failed: %s" % (" ".join(args), (r.stderr or b"").decode()[-400:]))
    return r.stdout if capture else b""


def screen_size():
    raw = adb("exec-out", "screencap")
    w, h = struct.unpack("<II", raw[:8])
    return w, h


def game_in_front():
    """True only when the game's own activity (not an ad SDK activity) is the resumed one."""
    out = adb("shell", "dumpsys activity activities | grep -m1 mResumedActivity", check=False).decode()
    return "DefoldActivity" in out or "GodotApp" in out


def retry_text_visible(raw, w, box=(680, 105, 240, 35)):
    """True when the yellow 'TAP TO RETRY' caption is on screen (reference game, 1600x720), so the
    retry tap can never land on an in-game purchase or skip popup."""
    x0, y0, bw, bh = box
    hits = 0
    for y in range(y0, y0 + bh, 2):
        o = 16 + (y * w + x0) * 4
        row = raw[o:o + bw * 4]
        for x in range(0, bw, 2):
            r, g, b = row[x * 4], row[x * 4 + 1], row[x * 4 + 2]
            if r > 200 and g > 190 and b < 140:
                hits += 1
    return hits > 20


def retry_screen_without_caption(raw, w, hud=(183, 24, 140, 58), offer=(692, 521, 218, 79)):
    """Themes with no 'TAP TO RETRY' caption (reference Part 2, green): after a death the HUD pause /
    restart buttons are gone, so the HUD box is one flat colour. Never true while the in-game
    'AD-FREE!' offer is up: its yellow purchase button (offer box) must never get a tap."""
    cols = set()
    x0, y0, bw, bh = hud
    for y in range(y0, y0 + bh, 3):
        o = 16 + (y * w + x0) * 4
        row = raw[o:o + bw * 4]
        for x in range(0, bw, 3):
            cols.add(bytes(row[x * 4:x * 4 + 3]))
    if len(cols) > 2:
        return False
    x0, y0, bw, bh = offer
    for y in range(y0, y0 + bh, 3):
        o = 16 + (y * w + x0) * 4
        row = raw[o:o + bw * 4]
        for x in range(0, bw, 3):
            r, g, b = row[x * 4], row[x * 4 + 1], row[x * 4 + 2]
            if r > 230 and g > 230 and b < 140:
                return False
    return True


def game_controls_drawn(raw, w, spots=((300, 618), (530, 618), (1290, 684)), rows=6):
    """The game's own on-screen controls (left / right / jump outlines, orange 254,184,84) are drawn
    at these exact spots, 6 px thick. An ad drawn over or inside the game's activity hides them."""
    for x, y in spots:
        for dy in range(rows):
            o = 16 + ((y + dy) * w + x) * 4
            r, g, b = raw[o], raw[o + 1], raw[o + 2]
            if not (r > 240 and 165 < g < 205 and 60 < b < 110):
                return False
    return True


def wait_ready(box, timeout=12.0, dark=60, settle=0.4, retry_tap=None):
    """Polls full screenshots until near-black pixels (the player) show inside box (x,y,w,h) in two
    consecutive shots at the same place: the respawn / transition is over. Returns seconds waited."""
    t = time.time()
    last = None
    tapped = 0.0
    while time.time() - t < timeout:
        raw = adb("exec-out", "screencap")
        w = struct.unpack("<I", raw[:4])[0]
        x0, y0, bw, bh = box
        pts = []
        for y in range(y0, y0 + bh, 2):
            o = 16 + (y * w + x0) * 4
            row = raw[o:o + bw * 4]
            for x in range(0, bw, 2):
                if row[x * 4] < dark and row[x * 4 + 1] < dark and row[x * 4 + 2] < dark:
                    pts.append(x)
        here = (min(pts), max(pts)) if len(pts) > 6 else None
        if here and here == last:
            time.sleep(settle)
            return round(time.time() - t, 2)
        last = here
        if retry_tap and not here and time.time() - tapped > 2.0 and time.time() - t > 1.0:
            # Only ever tap the game itself: an ad activity on top must never receive a tap
            # (2026-12-11: blind taps over a full-screen ad were followed by a stage skip).
            # Caption-less death screens (reference Part 2) sometimes restart by themselves (≈ 2.6 s)
            # and sometimes wait for a tap (L18 S4 a3). A flat HUD box alone is also what an ad drawn
            # inside the game's activity looks like (2026-12-18, L18 S3: such a tap is the suspected
            # cause of the stage being passed without a clear), so the caption-less tap also needs the
            # game's own control outlines at their exact spots, which no ad shows.
            caption_less = (retry_screen_without_caption(raw, w) and game_controls_drawn(raw, w)
                            and time.time() - t > 3.5)
            if game_in_front() and (retry_text_visible(raw, w) or caption_less):
                adb("shell", "input tap %d %d" % tuple(retry_tap))   # "TAP TO RETRY" after a death
            tapped = time.time()
        time.sleep(0.15)
    raise SystemExit("player not ready in %.0f s (box %s)" % (timeout, box))


def ensure_jar():
    if not os.path.exists(JAR):
        subprocess.run([os.path.join(HERE, "qaplay", "build.sh")], check=True, stdout=subprocess.DEVNULL)
    local = os.path.getsize(JAR)
    remote = adb("shell", "stat -c %%s %s/qaplay.jar 2>/dev/null || echo 0" % DEV).decode().strip()
    if str(local) != remote:
        adb("push", "-q", JAR, DEV + "/qaplay.jar")


# ---- tiny bitmap font + PNG writer (no Pillow on this Mac) --------------------------------------
FONT = {  # 3x5 glyphs, rows top to bottom, 3 bits each
    "0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "3": "111001111001111",
    "4": "101101111001001", "5": "111100111001111", "6": "111100111101111", "7": "111001001001001",
    "8": "111101111101111", "9": "111101111001111", ".": "000000000000010", " ": "000000000000000",
    "R": "110101110101101", "L": "100100100100111", "J": "001001001101111", "U": "101101101101111",
    "D": "110101101101110", "+": "000010111010000", "-": "000000111000000", "M": "101111111101101",
    "S": "111100111001111", "E": "111100110100111", "X": "101101010101101", "A": "010101111101101",
}


def draw_text(buf, bw, x, y, text, scale=2, fg=(255, 230, 0), bg=(0, 0, 0)):
    tw = len(text) * 4 * scale + scale
    for yy in range(y, y + 6 * scale):
        for xx in range(x, min(bw, x + tw)):
            o = (yy * bw + xx) * 3
            buf[o:o + 3] = bytes(bg)
    for i, ch in enumerate(text):
        g = FONT.get(ch.upper(), FONT[" "])
        for r in range(5):
            for c in range(3):
                if g[r * 3 + c] == "1":
                    for sy in range(scale):
                        for sx in range(scale):
                            px = x + scale + (i * 4 + c) * scale + sx
                            py = y + scale // 2 + r * scale + sy
                            if px < bw:
                                o = (py * bw + px) * 3
                                buf[o:o + 3] = bytes(fg)


def write_png(path, w, h, rgb):
    raw = b"".join(b"\0" + bytes(rgb[y * w * 3:(y + 1) * w * 3]) for y in range(h))
    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b""))


# ---- frames -------------------------------------------------------------------------------------
def compress_frames(d):
    """Lossless gzip of the raw capture (300+ MB per run otherwise); load_frames reads either form."""
    import gzip, shutil
    raw = os.path.join(d, "frames.bin")
    if os.path.exists(raw):
        with open(raw, "rb") as a, gzip.open(raw + ".gz.tmp", "wb", compresslevel=1) as b:
            shutil.copyfileobj(a, b, 1 << 22)
        os.replace(raw + ".gz.tmp", raw + ".gz")
        os.remove(raw)


def load_frames(d, cw, ch):
    raw = os.path.join(d, "frames.bin")
    if os.path.exists(raw):                 # mapped, not read: a 10-minute capture is ~9 GB raw
        import mmap
        with open(raw, "rb") as f:
            data = mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ)
    else:                                   # compressed after the run (flat colours: ~50x smaller)
        import gzip
        data = gzip.open(raw + ".gz", "rb").read()
    n = cw * ch * 4 + 8
    out = []
    for i in range(len(data) // n):
        ts = struct.unpack(">q", data[i * n:i * n + 8])[0]
        out.append((ts, i * n + 8))
    return data, out


def keys_at(keys, t_ns):
    held = set()
    for ts, act, k in keys:
        if ts <= t_ns:
            (held.add if act == "DOWN" else held.discard)(k)
    return held


def abbr(k):
    """Held-input label: keys as letters, touch pointers as their id digit (t0 -> 0)."""
    return k[1:] if k.startswith("t") and k[1:].isdigit() else ABBR.get(k, "?")


ABBR = {"right": "R", "left": "L", "space": "J", "up": "U", "down": "D", "x": "X", "z": "J", "esc": "E",
        "enter": "E", "a": "L", "d": "R", "w": "U", "s": "D"}


def crop_box(meta, crop):
    """crop = (x, y, w, h) in full-screen pixels -> box in capture pixels."""
    cw, ch = meta["cw"], meta["ch"]
    if not crop:
        return 0, 0, cw, ch
    sx, sy = cw / meta["screen"][0], ch / meta["screen"][1]
    x, y, w, h = crop
    bx, by = max(0, int(x * sx)), max(0, int(y * sy))
    return bx, by, min(cw - bx, int(w * sx)), min(ch - by, int(h * sy))


def make_sheet(name, t_from=None, t_to=None, step=100, cols=6, crop=None, zoom=1):
    d = os.path.join(ROOT, name)
    meta = json.load(open(os.path.join(d, "meta.json")))
    cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]
    crop = crop or meta.get("crop")
    bx, by, bw, bh = crop_box(meta, crop)
    keys = [(k["ns"], k["act"], k["key"]) for k in meta["keys"]]
    data, frames = load_frames(d, cw, ch)
    if not frames:
        raise SystemExit("no frames")
    first = t_from is None and t_to is None and step == 100
    t_from = (frames[0][0] - t0) / 1e6 if t_from is None else t_from
    t_to = (frames[-1][0] - t0) / 1e6 if t_to is None else t_to
    picks, want = [], t_from
    for ts, off in frames:
        ms = (ts - t0) / 1e6
        if want <= ms <= t_to:
            picks.append((ms, ts, off))
            want = ms + step
    rows = (len(picks) + cols - 1) // cols
    pad = 2
    tw, th = bw * zoom, bh * zoom
    W, H = cols * (tw + pad) + pad, rows * (th + pad) + pad
    buf = bytearray(b"\xff" * (W * H * 3))
    for i, (ms, ts, off) in enumerate(picks):
        gx, gy = pad + (i % cols) * (tw + pad), pad + (i // cols) * (th + pad)
        for y in range(bh):
            o0 = off + ((by + y) * cw + bx) * 4
            src = data[o0:o0 + bw * 4]
            rgb = bytearray(bw * 3)
            rgb[0::3], rgb[1::3], rgb[2::3] = src[0::4], src[1::4], src[2::4]
            if zoom > 1:
                z = bytearray(tw * 3)
                for k in range(zoom):
                    z[k * 3 + 0::zoom * 3], z[k * 3 + 1::zoom * 3], z[k * 3 + 2::zoom * 3] = rgb[0::3], rgb[1::3], rgb[2::3]
                rgb = z
            for k in range(zoom):
                o = ((gy + y * zoom + k) * W + gx) * 3
                buf[o:o + tw * 3] = rgb
        held = "".join(sorted(abbr(k) for k in keys_at(keys, ts)))
        draw_text(buf, W, gx, gy, "%d %s" % (round(ms), held or "-"))
    suffix = "" if first else "_%d_%d_%d" % (t_from, t_to, step)
    path = os.path.join(d, "sheet%s.png" % suffix)
    write_png(path, W, H, buf)
    return path, len(picks), len(frames)


def track(name, crop=None, dark=60, every_ms=0):
    """Per frame: bounding box of near-black pixels (the player) inside crop, in full-screen pixels."""
    d = os.path.join(ROOT, name)
    meta = json.load(open(os.path.join(d, "meta.json")))
    cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]
    crop = crop or meta.get("crop")
    bx, by, bw, bh = crop_box(meta, crop)
    sx, sy = meta["screen"][0] / cw, meta["screen"][1] / ch
    keys = [(k["ns"], k["act"], k["key"]) for k in meta["keys"]]
    data, frames = load_frames(d, cw, ch)
    out, last = [], -1e9
    for ts, off in frames:
        ms = (ts - t0) / 1e6
        if ms - last < every_ms:
            continue
        last = ms
        xs, ys = [], []
        for y in range(bh):
            o0 = off + ((by + y) * cw + bx) * 4
            row = data[o0:o0 + bw * 4]
            for x in range(bw):
                if row[x * 4] < dark and row[x * 4 + 1] < dark and row[x * 4 + 2] < dark:
                    xs.append(x)
                    ys.append(y)
        held = "".join(sorted(abbr(k) for k in keys_at(keys, ts))) or "-"
        if xs:
            out.append((round(ms), held, round((bx + (min(xs) + max(xs)) / 2) * sx), round((by + max(ys)) * sy),
                        len(xs)))
        else:
            out.append((round(ms), held, None, None, 0))
    return out


def profile(name, row_y, x0, x1, every_ms=0, light=None, diff=False):
    """Per frame: spans of 'open' pixels along one screen row (pits opening, blocks rising, spikes).

    A pixel counts as open when its brightness is above `light` (default: midway between the darkest
    and brightest non-black pixel of that row in the first frame; the black player is never open). Spans are printed in full-screen pixels, and a
    line is printed only when the spans change, so a trap's motion reads as a short timeline."""
    d = os.path.join(ROOT, name)
    meta = json.load(open(os.path.join(d, "meta.json")))
    cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]
    sx, sy = meta["screen"][0] / cw, meta["screen"][1] / ch
    keys = [(k["ns"], k["act"], k["key"]) for k in meta["keys"]]
    data, frames = load_frames(d, cw, ch)
    cy = min(ch - 1, int(row_y / sy))
    ca, cb = max(0, int(x0 / sx)), min(cw, int(x1 / sx) + 1)

    def lum(off, x):
        o = off + (cy * cw + x) * 4
        return data[o] * 3 + data[o + 1] * 6 + data[o + 2]

    if light is None:
        # Ignore near-black pixels (the player) when choosing the threshold. If the first frame's row
        # holds only one surface colour, anything clearly darker than it counts as solid.
        first = [v for v in (lum(frames[0][1], x) for x in range(ca, cb)) if v >= 300] or [2550]
        lo, hi = min(first), max(first)
        light = (lo + hi) / 2 if hi - lo >= 200 else hi * 0.85
    base = [lum(frames[0][1], x) for x in range(ca, cb)]
    out, prev, last = [], None, -1e9
    for ts, off in frames:
        ms = (ts - t0) / 1e6
        if ms - last < every_ms:
            continue
        spans, start = [], None
        for x in range(ca, cb + 1):
            if x >= cb:
                open_px = False
            elif diff:
                open_px = abs(lum(off, x) - base[x - ca]) > 150
            else:
                open_px = lum(off, x) > light
            if open_px and start is None:
                start = x
            elif not open_px and start is not None:
                spans.append((round(start * sx), round(x * sx)))
                start = None
        if spans != prev:
            held = "".join(sorted(abbr(k) for k in keys_at(keys, ts))) or "-"
            out.append((round(ms), held, spans))
            prev, last = spans, ms
    return out


# ---- attempts log -------------------------------------------------------------------------------
def append_attempt(rec):
    os.makedirs(ROOT, exist_ok=True)
    compress_frames(os.path.join(ROOT, rec["name"]))
    with open(os.path.join(ROOT, "attempts.jsonl"), "a") as f:
        f.write(json.dumps(rec, ensure_ascii=False) + "\n")


def update_attempt(name, **fields):
    p = os.path.join(ROOT, "attempts.jsonl")
    lines = [json.loads(l) for l in open(p)] if os.path.exists(p) else []
    for rec in reversed(lines):
        if rec["name"] == name:
            rec.update({k: v for k, v in fields.items() if v is not None})
            break
    else:
        raise SystemExit("no attempt named " + name)
    with open(p, "w") as f:
        for rec in lines:
            f.write(json.dumps(rec, ensure_ascii=False) + "\n")


def opt(args, flag, default=None, cast=str):
    if flag in args:
        i = args.index(flag)
        v = args[i + 1]
        del args[i:i + 2]
        return cast(v)
    return default


def cmd_run(args):
    stage = opt(args, "--stage", "")
    tail = opt(args, "--tail", 1.2, float)
    lead = opt(args, "--lead", 0.4, float)
    scale = opt(args, "--scale", 0.35, float)
    every = opt(args, "--every", 1, int)    # capture every Nth frame (long runs: the phone has little free RAM)
    step = opt(args, "--step", 100, int)
    note = opt(args, "--note", "")
    crop = opt(args, "--crop", None, lambda v: [int(x) for x in v.split(",")])
    ready = opt(args, "--ready", None, lambda v: [int(x) for x in v.split(",")])
    retry = opt(args, "--retry-tap", None, lambda v: [int(x) for x in v.split(",")])
    restart = opt(args, "--restart", None, lambda v: [int(x) for x in v.split(",")])
    dark = opt(args, "--dark", 60, int)     # player threshold for --ready; dark stage themes need ~20
    name, spec = args[0], args[1]
    script = open(spec[1:]).read() if spec.startswith("@") else "\n".join(s.strip() for s in spec.split("|"))
    d = os.path.join(ROOT, name)
    os.makedirs(d, exist_ok=True)
    open(os.path.join(d, "script.txt"), "w").write(script + "\n")
    ensure_jar()
    w, h = screen_size()
    if restart:  # the game's own restart button: a fresh stage start when the player is still alive
        adb("shell", "input tap %d %d" % (restart[0], restart[1]))
        time.sleep(0.8)
    waited = wait_ready(ready, dark=dark, retry_tap=retry) if ready else None
    qp = "%s/qp_%s" % (DEV, name)   # one folder per run: a new run may start while the last one is still pulled
    adb("shell", "rm -rf %s && mkdir -p %s" % (qp, qp))
    adb("push", "-q", os.path.join(d, "script.txt"), qp + "/script.txt")
    started = time.time()
    adb("shell", "CLASSPATH=%s/qaplay.jar app_process / QaPlay --out %s --script %s/script.txt "
        "--size %d %d --scale %s --lead %s --tail %s --every %d" % (DEV, qp, qp, w, h, scale, lead, tail, every))
    adb("pull", "-q", qp + "/log.txt", d + "/log.txt")
    adb("pull", "-q", qp + "/frames.bin", d + "/frames.bin")
    adb("shell", "rm -rf %s" % qp)
    log = open(os.path.join(d, "log.txt")).read().split("\n")
    t0 = int(next(l for l in log if l.startswith("T0")).split()[1])
    cap = next(l for l in log if l.startswith("START")).split()
    cw, ch = map(int, cap[4].split("x"))
    keys = []
    for l in log:
        p = l.split()
        if p and p[0] == "KEY":
            keys.append({"ns": int(p[1]), "act": p[2], "key": p[3], "plan_ms": int(p[5]), "late_us": int(p[7])})
        elif p and p[0] == "TOUCH" and p[2] in ("DOWN", "UP"):   # touch pointers count as held "keys" t<id>
            keys.append({"ns": int(p[1]), "act": p[2], "key": "t" + p[3], "plan_ms": int(p[7]), "late_us": int(p[9]),
                         "x": int(p[4]), "y": int(p[5])})
    end = next((l for l in log if l.startswith("END")), "END frames 0").split()
    meta = {"name": name, "stage": stage, "t0": t0, "cw": cw, "ch": ch, "screen": [w, h], "keys": keys,
            "frames": int(end[2]), "crop": crop}
    json.dump(meta, open(os.path.join(d, "meta.json"), "w"), indent=1)
    sheet, shown, total = make_sheet(name, step=step)
    late = [abs(k["late_us"]) for k in keys] or [0]
    _, fr = load_frames(d, cw, ch)
    gaps = [(b[0] - a[0]) / 1e6 for a, b in zip(fr, fr[1:])] or [0]
    rec = {"name": name, "stage": stage, "time": time.strftime("%Y-%m-%d %H:%M:%S", time.localtime(started)),
           "script": script.split("\n"), "note": note, "frames": total,
           "fps": round(1000 / (sum(gaps) / len(gaps)), 1) if sum(gaps) else 0,
           "input_late_us_max": max(late), "ready_wait_s": waited, "result": "pending", "deaths": None, "cause": ""}
    append_attempt(rec)
    print("%s  frames=%d fps=%s input_late_max=%dus  sheet=%s" % (name, total, rec["fps"], max(late), sheet))


def main():
    args = sys.argv[1:]
    if not args:
        print(__doc__)
        return 2
    c = args.pop(0)
    if c == "run":
        cmd_run(args)
    elif c == "sheet":
        t_from = opt(args, "--from", None, float)
        t_to = opt(args, "--to", None, float)
        step = opt(args, "--step", 100, int)
        cols = opt(args, "--cols", 6, int)
        zoom = opt(args, "--zoom", 1, int)
        crop = opt(args, "--crop", None, lambda v: [int(x) for x in v.split(",")])
        print(make_sheet(args[0], t_from, t_to, step, cols, crop, zoom)[0])
    elif c == "track":
        every = opt(args, "--every", 0, float)
        crop = opt(args, "--crop", None, lambda v: [int(x) for x in v.split(",")])
        dark = opt(args, "--dark", 60, int)
        for ms, held, x, y, n in track(args[0], crop, dark=dark, every_ms=every):
            print("%6d %-3s %s" % (ms, held, "gone" if x is None else "x=%d y=%d px=%d" % (x, y, n)))
    elif c == "profile":
        every = opt(args, "--every", 0, float)
        light = opt(args, "--light", None, float)
        xr = opt(args, "--x", "0,%d" % 10 ** 5, lambda v: [int(x) for x in v.split(",")])
        diff = "--diff" in args
        for ms, held, spans in profile(args[0], int(args[1]), xr[0], xr[1], every, light, diff):
            print("%6d %-3s %s" % (ms, held, " ".join("%d-%d" % sp for sp in spans) or "(none)"))
    elif c == "note":
        update_attempt(args[0], result=opt(args, "--result"), deaths=opt(args, "--deaths", None, int),
                       cause=opt(args, "--cause"))
        print("noted", args[0])
    elif c == "snap":
        d = os.path.join(ROOT, "snaps")
        os.makedirs(d, exist_ok=True)
        p = os.path.join(d, args[0] + ".png")
        open(p, "wb").write(adb("exec-out", "screencap", "-p"))
        print(p)
    elif c == "tap":
        adb("shell", "input tap %s %s" % (args[0], args[1]))
    elif c == "log":
        stage = opt(args, "--stage")
        p = os.path.join(ROOT, "attempts.jsonl")
        for l in open(p) if os.path.exists(p) else []:
            r = json.loads(l)
            if stage and r["stage"] != stage:
                continue
            print("%-14s %-6s %-8s d=%-4s %s | %s" % (r["name"], r["stage"], r["result"], r["deaths"],
                                                    " ; ".join(r["script"]), r["cause"]))
    else:
        print(__doc__)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
