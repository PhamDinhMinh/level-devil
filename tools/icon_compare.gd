extends SceneTree
## Side-by-side comparison of Concept 1 and variants 1A–1C at 512 px (rounded-square mask)
## → docs/screenshots/phase-3/icon_concept1_compare_512.png. Reads the masters from build_icons.gd.
## Run: godot --headless --path . -s res://tools/icon_compare.gd
const BG := Color("#15122A")
const INK := Color("#FFF6E5")
const SUB := Color("#B9B0D6")
const S := 512
const GAP := 64
const R := 113            # 22 % corner radius
const GLYPHS := {          # 5 × 7 pixel glyphs
	"1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
	"A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
	"C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
}
func _init() -> void:
	var items := [["c1", "1"], ["c1a", "1A"], ["c1b", "1B"], ["c1c", "1C"]]
	var w := items.size() * S + (items.size() + 1) * GAP
	var h := GAP + S + 48 + 7 * 10 + GAP
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	out.fill(BG)
	for i in items.size():
		var src := Image.load_from_file(ProjectSettings.globalize_path("res://art/brand/concepts/%s_master.png" % items[i][0]))
		src.convert(Image.FORMAT_RGBA8)
		src.resize(S, S, Image.INTERPOLATE_NEAREST)
		var x0 := GAP + i * (S + GAP)
		for y in S:
			for x in S:
				var dx := maxf(0.0, maxf(R - x - 0.5, x + 0.5 - (S - R)))
				var dy := maxf(0.0, maxf(R - y - 0.5, y + 0.5 - (S - R)))
				if dx * dx + dy * dy <= R * R:
					out.set_pixel(x0 + x, GAP + y, src.get_pixel(x, y))
		var label: String = items[i][1]
		var k := 10
		var lw := label.length() * 6 * k - k
		var lx := x0 + (S - lw) / 2
		for ci in label.length():
			var g: Array = GLYPHS[label[ci]]
			for gy in 7:
				for gx in 5:
					if g[gy][gx] == "#":
						out.fill_rect(Rect2i(lx + ci * 6 * k + gx * k, GAP + S + 48 + gy * k, k, k), INK)
	out.save_png(ProjectSettings.globalize_path("res://docs/screenshots/phase-3/icon_concept1_compare_512.png"))
	print("ok ", w, "x", h)
	quit()
