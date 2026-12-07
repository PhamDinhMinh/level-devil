"""Build game sprites from Pencil component exports.

Input: PNGs exported from design/level-devil.pen at scale 1 (1 art px = 3x3 px),
named by Pencil component id (see IDS). Each 3x3 block is verified uniform and
downsampled to 1 texel, so the result is a pixel-exact copy of the design.

Usage: python tools/export_sprites.py <export_dir>
"""
import sys, os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PLAYER = [("idle1","X26Xpd"),("idle2","Od0hY"),("run1","Gd7Xo"),("run2","euiOc"),("jump","Q2Z8bx"),
          ("fall","V4xlD"),("land","BUQYh"),("flash","W9G7X"),("spawn1","v4lt8y"),("spawn2","Plsog"),
          ("victory","AlKid"),("door","F44m0"),("surprise","KUCLj")]
PROPS = {"door":"hqiW8","door_open":"U53EE","spike":"PWrM5","spring":"HsEkV","spring_compressed":"m54Jpr",
         "platform":"lICzA","one_way":"Iiynx","tile":"ye2c8","platform_cracked":"pOWHa",
         "checkpoint_off":"FTfD5","checkpoint_on":"G41Ls"}
CELL_W, CELL_H, OFF_X, OFF_Y = 12, 16, 1, 1   # 10x13 art in 12x16 cell, feet on row 14

def down3(path):
    im = Image.open(path).convert("RGBA")
    w, h = im.size
    assert w % 3 == 0 and h % 3 == 0, path
    out = Image.new("RGBA", (w // 3, h // 3))
    for y in range(h // 3):
        for x in range(w // 3):
            block = {im.getpixel((x*3+i, y*3+j)) for i in range(3) for j in range(3)}
            assert len(block) == 1, f"non-uniform block in {path} at {x},{y}"
            out.putpixel((x, y), block.pop())
    return out

def main(src):
    sheet = Image.new("RGBA", (CELL_W * len(PLAYER), CELL_H), (0, 0, 0, 0))
    for i, (name, cid) in enumerate(PLAYER):
        art = down3(os.path.join(src, cid + ".png"))
        assert art.size == (10, 13), (name, art.size)
        sheet.paste(art, (i * CELL_W + OFF_X, OFF_Y), art)
    os.makedirs(os.path.join(ROOT, "art/sprites/props"), exist_ok=True)
    sheet.save(os.path.join(ROOT, "art/sprites/player_sheet.png"))
    for name, cid in PROPS.items():
        down3(os.path.join(src, cid + ".png")).save(os.path.join(ROOT, f"art/sprites/props/{name}.png"))
    print("player_sheet", sheet.size, "props", len(PROPS))

if __name__ == "__main__":
    main(sys.argv[1])
