import json, sys, zlib, struct
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from runreader import Run, CW
# class by G channel
T = bytearray(b'?'*256)
for v in range(0, 0x18): T[v] = ord('n')
for v in range(0x28, 0x3d): T[v] = ord('t')
for v in range(0x6c, 0x80): T[v] = ord('.')
for v in range(0xa0, 0x100): T[v] = ord('w')
T = bytes(T)
run = sys.argv[1]; t_from = float(sys.argv[2]) if len(sys.argv) > 2 else 0; t_to = float(sys.argv[3]) if len(sys.argv) > 3 else 1e9
r = Run(run)
fo = open(run + '.feats.jsonl', 'w'); mo = open(run + '.maps.bin', 'wb')
X0, X1 = 56, 504
for i in range(r.n):
    t = r.ts(i)
    if t < t_from or t > t_to: continue
    base = i*(CW*252*4+8)+8
    d = r.data
    # class map step 2
    rows = []
    for y in range(0, 252, 2):
        o = base + (y*CW + X0)*4 + 1
        rows.append(d[o:o+(X1-X0)*4:8].translate(T))
    m = b''.join(rows)
    mo.write(struct.pack('<fI', t, 0)); z = zlib.compress(m, 6); mo.write(struct.pack('<I', len(z))); mo.write(z)
    # nib bbox full res, y 17..209, mask HUD
    xs0, xs1, ys0, ys1, cnt = 999, -1, 999, -1, 0
    for y in range(17, 210):
        o = base + (y*CW + X0)*4 + 1
        row = d[o:o+(X1-X0)*4:4].translate(T)
        a = row.find(b'n')
        if a < 0: continue
        b = row.rfind(b'n')
        if y < 32:
            # HUD masks x<118 and x>425 -> local x<62 and x>369
            seg = [k for k in range(a, b+1) if row[k] == 110 and 62 <= k <= 369]
            if not seg: continue
            a, b = seg[0], seg[-1]
        cnt += row.count(b'n')
        xs0 = min(xs0, a); xs1 = max(xs1, b); ys0 = min(ys0, y); ys1 = max(ys1, y)
    def g(x, y): return d[base + (y*CW + x)*4 + 1]
    btn = ''.join(c for c, (x, y) in zip('LRJ', ((105, 228), (185, 228), (452, 233))) if 0xb0 <= g(x, y) <= 0xc0)
    # retry text: yellow pixels in cap x 238-322 y 37-49
    ret = 0
    for y in range(37, 50):
        o = base + (y*CW + 238)*4
        seg = d[o:o+84*4]
        for k in range(0, 84*4, 4):
            if seg[k+1] > 0xd0 and seg[k+2] < 0x90 and seg[k] > 0xd0: ret += 1
    bgc = m.count(b'.') / len(m)
    rec = {'t': round(t, 4), 'i': i, 'bg': round(bgc, 3), 'b': btn, 'ret': ret}
    if xs1 >= 0: rec['nib'] = [xs0+X0, ys0, xs1+X0, ys1, cnt]
    fo.write(json.dumps(rec) + '\n')
