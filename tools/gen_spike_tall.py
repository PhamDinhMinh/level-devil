"""Phase 4.1.1 R1.2 prototype art: a 15 pt (5 art px) spike tooth in the style of spike.png.

spike.png is 8 x 4 art px (rows 2, 4, 6, 8 px wide). The tall tooth keeps the colour, the 8 px base
and the 2 px tip, and adds one tip row: rows 2, 2, 4, 6, 8. Run: python3 tools/gen_spike_tall.py
Not exported from Pencil yet (R2 adds it to the props board if the 15 pt spike is approved).
"""
import os, struct, zlib

ROWS = [2, 2, 4, 6, 8]
INK = (0x2B, 0x22, 0x33, 0xFF)
W, H = 8, len(ROWS)


def write_png(path, rows):
    raw = b"".join(b"\x00" + bytes(px for p in r for px in p) for r in rows)
    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    open(path, "wb").write(png)


def main():
    rows = []
    for w in ROWS:
        x0 = (W - w) // 2
        rows.append([INK if x0 <= x < x0 + w else (0, 0, 0, 0) for x in range(W)])
    out = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "art/sprites/props/spike_tall.png")
    write_png(out, rows)
    print(out)


if __name__ == "__main__":
    main()
