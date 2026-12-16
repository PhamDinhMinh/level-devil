import sys, json
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maps import *
def stage_of(m):
    row = m[4*W+98:4*W+128]
    c = row.count(b'n')
    return {8:1,12:2,15:3,18:4,21:5}.get(c)
for run in sys.argv[1:]:
    M = load(run)
    F = [json.loads(l) for l in open(run + '.feats.jsonl')]
    last = None; seg = None; out = []
    for (t, z), f in zip(M, F):
        m = dec(z)
        st = stage_of(m) if f['bg'] > 0.25 else None
        key = ('S%s' % st if st else 'other') + ('/RETRY' if f['ret'] > 15 else '')
        if key != last:
            if last is not None: out.append((seg, t, last))
            last, seg = key, t
    out.append((seg, t, last))
    print('==', run)
    for a, b, k in out:
        if b - a >= 0.15 or 'RETRY' in k: print('%7.2f %7.2f %5.2f %s' % (a, b, b-a, k))
