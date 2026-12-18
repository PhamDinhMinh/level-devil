"""Build art/fonts/PixelifySansLD-Bold.ttf: Pixelify Sans at wght 700 (the UI "display" role) with a
flat-topped "5", so it no longer reads as "S" (owner 2026-12-18: "the 5 looks like an S").

Pixelify Sans draws 5 with a rounded top that closes on the right, almost the same outline as its S
(map node "15" read "1S", "PLAY 015" read "PLAY 01S"). This keeps every other glyph, every metric
and the 5's advance width (no layout change) and redraws only "five" on the font's own bold pixel
grid: a square top bar, a straight left stem, a middle bar, the bowl and the bottom terminal of its 3.

Pixelify Sans is SIL OFL 1.1 with no Reserved Font Name; the modified font gets its own family name
("Pixelify Sans LD") and keeps the licence (art/fonts/OFL_PixelifySans.txt).

Needs fontTools (not a game dependency):
    python3 -m venv /tmp/ftv && /tmp/ftv/bin/pip install fonttools
    /tmp/ftv/bin/python tools/fonts/make_pixelify_ld.py
"""
import os
import sys

from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art", "fonts", "PixelifySans.ttf")
DST = os.path.join(ROOT, "art", "fonts", "PixelifySansLD-Bold.ttf")

# Bold grid (from the wght 700 instance's 2, 3, E): stems x 61–188 / 414–542, rounded corners cut at
# 149 / 453, bars y −11–125 (bottom), 246–381 (middle), 501–638 (top). Clockwise outer contour.
FIVE = [(61, 638), (542, 638), (542, 501), (188, 501), (188, 381), (453, 381), (453, 297), (542, 297),
        (542, 74), (453, 74), (453, -11), (149, -11), (149, 74), (61, 74), (61, 211), (188, 211), (188, 125),
        (414, 125), (414, 246), (61, 246)]


def main() -> int:
    f = instancer.instantiateVariableFont(TTFont(SRC), {"wght": 700})
    adv, lsb = f["hmtx"]["five"]
    pen = TTGlyphPen(None)
    pen.moveTo(FIVE[0])
    for p in FIVE[1:]:
        pen.lineTo(p)
    pen.closePath()
    g = pen.glyph()
    f["glyf"]["five"] = g
    g.recalcBounds(f["glyf"])
    f["hmtx"]["five"] = (adv, g.xMin)
    names = f["name"]
    for rec in list(names.names):
        if rec.nameID in (1, 3, 4, 6, 16, 17, 21, 22):
            text = rec.toUnicode()
            if rec.nameID == 6:
                new = "PixelifySansLD-Bold"
            elif rec.nameID in (2, 17, 22):
                new = "Bold"
            elif rec.nameID == 3:
                new = text + ";LD"
            else:
                new = text.replace("Pixelify Sans", "Pixelify Sans LD")
                if rec.nameID == 4 and "Bold" not in new:
                    new = "Pixelify Sans LD Bold"
            rec.string = new
    names.setName("Bold", 2, 3, 1, 0x409)
    f.save(DST)
    print("wrote", os.path.relpath(DST, ROOT), "five advance", adv)
    return 0


if __name__ == "__main__":
    sys.exit(main())
