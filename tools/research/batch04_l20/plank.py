"""Per frame: Nib bbox + for each plank (pivot guess) centroid and angle (deg, + = right end up / CCW on screen).
usage: plank.py SRC A B E"""
import gzip, json, math, os, struct, sys
R = os.path.expanduser(os.environ["QAPLAY_DIR"])
src, a, b, e = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), float(sys.argv[4])
meta = json.load(open(os.path.join(R, src, "meta.json")))
cw, ch, t0 = meta["cw"], meta["ch"], meta["t0"]; n = cw*ch*4+8; S = 1600/cw
PIV = [467, 803, 1140]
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
        acc = [[0, 0, 0, 0, 0, 0, 9999, -1] for _ in PIV]
        nb = [9999, -1, 9999, -1, 0]
        for y in range(int(150/S), int(705/S)):
            for x in range(int(160/S), int(1440/S)):
                o = (y*cw+x)*4; r, g, bb = p[o], p[o+1], p[o+2]
                X, Y = x*S, y*S
                if r < 40 and g < 40 and bb < 40 and Y < 600:
                    nb[0] = min(nb[0], X); nb[1] = max(nb[1], X); nb[2] = min(nb[2], Y); nb[3] = max(nb[3], Y); nb[4] += 1
                elif abs(r-58) < 16 and abs(g-105) < 16 and abs(bb-85) < 16 and 300 < X < 1307:
                    k = min(range(3), key=lambda i: abs(PIV[i]-X))
                    A = acc[k]; A[0] += 1; A[1] += X; A[2] += Y; A[3] += X*X; A[4] += Y*Y; A[5] += X*Y
                    A[6] = min(A[6], Y); A[7] = max(A[7], Y)
        out = []
        for A in acc:
            if A[0] < 5: out.append("--"); continue
            mx, my = A[1]/A[0], A[2]/A[0]
            sxx = A[3]/A[0]-mx*mx; syy = A[4]/A[0]-my*my; sxy = A[5]/A[0]-mx*my
            ang = 0.5*math.degrees(math.atan2(2*sxy, sxx-syy))   # screen y down
            out.append("c%4.0f,%3.0f a%+6.1f y%3.0f-%3.0f" % (mx, my, -ang, A[6], A[7]))
        nibs = "nib %4.0f-%4.0f y%3.0f-%3.0f" % tuple(nb[:4]) if nb[4] else "nib none            "
        print("%7.0f %s | %s" % (ms, nibs, " | ".join(out)))
