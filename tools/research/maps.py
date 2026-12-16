import struct, zlib
W, H = 224, 126
def load(run):
    out = []
    f = open(run + '.maps.bin', 'rb')
    while True:
        h = f.read(12)
        if len(h) < 12: break
        t, _, n = struct.unpack('<fII', h)
        out.append((t, f.read(n)))
    return out
def dec(z): return zlib.decompress(z)
def show(m, y0=0, y1=H, x0=0, x1=W):
    for y in range(y0, y1):
        print('%3d ' % (y*2) + m[y*W+x0:y*W+x1].decode())
