"""Passive back-to-back screen recording (no input) for owner play sessions.

Each chunk: QaPlay "wait N" on the phone (own device folder), then the next chunk starts at once while the
finished one is gzipped on the phone and streamed to the Mac in a background thread, then deleted on the phone.
Usage: python3 -I recorder.py PREFIX CHUNK_S MAX_CHUNKS   (stop: touch STOP file in the run root)
"""
import json, os, subprocess, sys, threading, time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "android"))
import qaplay as q  # noqa: E402

PREFIX, CHUNK, MAXN = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
ROOT = q.ROOT
STOP = os.path.join(ROOT, PREFIX + ".STOP")
STATUS = os.path.join(ROOT, PREFIX + ".status")
SERIAL = ["-s", os.environ["ANDROID_SERIAL"]] if os.environ.get("ANDROID_SERIAL") else []


def log(msg):
    with open(STATUS, "a") as f:
        f.write(time.strftime("%H:%M:%S ") + msg + "\n")


def pull(name, qp):
    d = os.path.join(ROOT, name)
    try:
        subprocess.run(["adb"] + SERIAL + ["pull", "-q", qp + "/log.txt", d + "/log.txt"], check=True)
        lines = open(d + "/log.txt").read().split("\n")
        t0 = int(next(l for l in lines if l.startswith("T0")).split()[1])
        end = next((l for l in lines if l.startswith("END")), "END frames 0").split()
        with open(d + "/frames.bin.gz", "wb") as out:
            subprocess.run(["adb"] + SERIAL + ["exec-out", "gzip -1 -c %s/frames.bin" % qp], stdout=out, check=True)
        subprocess.run(["gzip", "-t", d + "/frames.bin.gz"], check=True)
        subprocess.run(["adb"] + SERIAL + ["shell", "rm -rf " + qp], check=True)
        json.dump({"name": name, "stage": PREFIX, "t0": t0, "cw": 560, "ch": 252, "screen": [1600, 720], "keys": [],
                   "frames": int(end[2]), "crop": [160, 0, 1280, 720]}, open(d + "/meta.json", "w"), indent=1)
        open(d + "/READY", "w").write("ok")
        log("READY %s frames %s" % (name, end[2]))
    except Exception as e:  # keep recording; report
        log("PULL-FAIL %s %r" % (name, e))


q.ensure_jar()
w, h = 1600, 720   # the game is landscape; the phone may report portrait when idle
threads = []
for i in range(1, MAXN + 1):
    if os.path.exists(STOP):
        break
    name = "%s_c%02d" % (PREFIX, i)
    d = os.path.join(ROOT, name)
    os.makedirs(d, exist_ok=True)
    open(d + "/script.txt", "w").write("wait %d\n" % CHUNK)
    qp = "%s/qp_%s" % (q.DEV, name)
    q.adb("shell", "rm -rf %s && mkdir -p %s" % (qp, qp))
    q.adb("push", "-q", d + "/script.txt", qp + "/script.txt")
    log("REC %s start" % name)
    q.adb("shell", "CLASSPATH=%s/qaplay.jar app_process / QaPlay --out %s --script %s/script.txt "
          "--size %d %d --scale 0.35 --lead 0 --tail 0 --every 2" % (q.DEV, qp, qp, w, h))
    log("REC %s end" % name)
    t = threading.Thread(target=pull, args=(name, qp))
    t.start()
    threads.append(t)
for t in threads:
    t.join()
log("DONE")
