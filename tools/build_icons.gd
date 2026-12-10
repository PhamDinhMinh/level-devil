extends SceneTree
## App icon concepts (Phase 3 brand proposals, docs/BRAND_IDENTITY_PROPOSALS.md).
## Every concept is a 64 × 64 pixel master drawn from the real Nib sprite sheet
## (art/sprites/player_sheet.png, 12 × 16 cells) plus a few flat shapes. No text, no shadow,
## no 3D. From each master the export pipeline writes, with nearest-neighbour scaling only:
##   art/brand/concepts/cN_master.png            64 × 64 source of truth (128 × 128 for the
##                                               Concept 1 variants c1a–c1c, so Nib can be ×2.5)
##   design/assets/brand/cN_{48,64,128,512,1024}.png   size tests + Pencil previews
##   build/brand/cN/  play_512.png (Google Play), ios_1024.png (App Store),
##                    adaptive_fg_432.png + adaptive_bg_432.png (Android adaptive, xxxhdpi,
##                    content inside the 66/108 safe zone), godot_icon_256.png
## Concept previews never replace the official icon. The approved concept (1B, approved
## 2026-12-10) is written to art/icon/ only by the "official" mode:
##   godot --headless --path . -s res://tools/build_icons.gd -- official
## Run (concept previews): godot --headless --path . -s res://tools/build_icons.gd [-- c1a c1b …]

var N := 64   ## Master size of the concept being drawn (64, or 128 for c1a–c1c).
const INK := Color("#16121C")
const SCARF := Color("#E8483B")
const CREAM := Color("#FFF6E5")
const TERRAIN := Color("#2B2233")
const EDGE := Color("#3D3247")
const GOLD := Color("#FFC83D")
const OFFICIAL := "c1b"            ## Approved app icon (1B Dynamic leap, 2026-12-10).
const OFFICIAL_GROUND := 104        ## Ground top row of the c1b master (52 × u 2).
const FRAMES := {"idle1": 0, "run1": 2, "jump": 4, "fall": 5, "surprise": 12}

var sheet: Image

const CONCEPTS := [
	["c1", "Jump over spikes", "#FFC83D"],
	["c2", "Face close-up", "#FF9F1C"],
	["c3", "Falling off a platform", "#6E4BD8"],
	["c4", "Running to the exit", "#FFD447"],
	["c5", "Mascot + surprise trap", "#E23B3B"],
	# Variants of Concept 1 (chosen direction, 2026-12-10). 128 masters: one 64-px art pixel
	# = 2 master pixels, so ground and spikes match Concept 1 while Nib can use ×2.5.
	["c1a", "1A Bigger Nib, no dots", "#FFC83D", 128],
	["c1b", "1B Dynamic leap, scarf trailing", "#FFC83D", 128],
	["c1c", "1C Near miss", "#FFC83D", 128],
]


func _init() -> void:
	sheet = Image.load_from_file(ProjectSettings.globalize_path("res://art/sprites/player_sheet.png"))
	sheet.convert(Image.FORMAT_RGBA8)
	for d in ["res://art/brand/concepts", "res://design/assets/brand", "res://build/brand"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	var only := OS.get_cmdline_user_args()   # optional: -- c1a c1b  (default: all)
	if "official" in only:
		_official()
		quit()
		return
	for c in CONCEPTS:
		if not only.is_empty() and not c[0] in only:
			continue
		N = c[3] if c.size() > 3 else 64
		var bg := Color(str(c[2]))
		var fg := Image.create(N, N, false, Image.FORMAT_RGBA8)   # transparent: foreground only
		call("_draw_" + c[0], fg)
		var full := Image.create(N, N, false, Image.FORMAT_RGBA8)
		full.fill(bg)
		full.blend_rect(fg, Rect2i(0, 0, N, N), Vector2i.ZERO)
		_save(full, "res://art/brand/concepts/%s_master.png" % c[0])
		for s in [48, 64, 128, 512, 1024]:
			_save(_scaled(full, s), "res://design/assets/brand/%s_%d.png" % [c[0], s])
		var out: String = "res://build/brand/" + c[0]
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
		_save(_scaled(full, 512), out + "/play_512.png")
		_save(_scaled(full, 1024), out + "/ios_1024.png")
		_save(_scaled(full, 256), out + "/godot_icon_256.png")
		# Adaptive: 108 dp canvas = 432 px; the 66 dp safe zone = 264 px. Content 256 px.
		var afg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
		afg.blend_rect(_scaled(fg, 256), Rect2i(0, 0, 256, 256), Vector2i(88, 88))
		_save(afg, out + "/adaptive_fg_432.png")
		var abg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
		abg.fill(bg)
		_save(abg, out + "/adaptive_bg_432.png")
		print(c[0], " ", c[1], " ok")
	quit()


func _scaled(img: Image, s: int) -> Image:
	var r := img.duplicate() as Image
	# Integer upscales stay crisp; smaller sizes are filtered downscales (launchers do the same).
	r.resize(s, s, Image.INTERPOLATE_NEAREST if s >= N else Image.INTERPOLATE_LANCZOS)
	return r


func _save(img: Image, path: String) -> void:
	var err := img.save_png(ProjectSettings.globalize_path(path))
	if err != OK:
		push_error("cannot write %s (%d)" % [path, err])


## ---- drawing helpers (master pixels) ------------------------------------------------------

func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(0, 0, N, N)), c)


## Nib frame at (x, y), integer scale, optionally cropped to rows [r0, r1).
## skip: sprite cells [col, row] left out (used to re-route the scarf in 1B).
func _nib(img: Image, frame: String, x: int, y: int, k: int, r0 := 0, r1 := 16, flip := false, skip := []) -> void:
	var fx: int = FRAMES[frame] * 12
	for sy in range(r0, r1):
		for sx in 12:
			var c := sheet.get_pixel(fx + sx, sy)
			if c.a < 0.5 or [sx, sy] in skip:
				continue
			var dx := (11 - sx) if flip else sx
			_rect(img, x + dx * k, y + (sy - r0) * k, k, k, c)


## Pixel triangle spike: base at y (bottom row y-1), width w (even), height h, all in units
## of u master pixels (u = 2 on a 128 master keeps the 64-px stair steps of Concept 1).
func _spike(img: Image, x: int, y: int, w: int, h: int, c: Color, u := 1) -> void:
	for i in h:
		var half := int(ceil(float(w) / 2.0 * float(i + 1) / h))
		_rect(img, (x + w / 2 - half) * u, (y - h + i) * u, half * 2 * u, u, c)


func _disc(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	for y in N:
		for x in N:
			if Vector2(x + 0.5, y + 0.5).distance_to(Vector2(cx, cy)) <= r:
				img.set_pixel(x, y, c)


func _ground(img: Image, top: int, u := 1) -> void:
	_rect(img, 0, top * u, N, N - top * u, TERRAIN)
	_rect(img, 0, top * u, N, 2 * u, EDGE)


## ---- the five concepts ---------------------------------------------------------------------

## 1. Nib mid-jump over a row of spikes.
func _draw_c1(img: Image) -> void:
	_ground(img, 50)
	for sx in [14, 26, 38]:
		_spike(img, sx, 50, 12, 10, TERRAIN)
	_nib(img, "jump", 20, 4, 2)
	for p in [Vector2i(10, 30), Vector2i(13, 24), Vector2i(17, 19)]:   # jump arc
		_rect(img, p.x, p.y, 2, 2, INK)


## 2. Face close-up: horns, eyes and scarf fill the icon.
func _draw_c2(img: Image) -> void:
	_nib(img, "idle1", -4, 2, 6, 1, 12)    # head column 6 centred; rows 1–11 (horns to belly)


## 3. Nib tumbling off a crumbling ledge.
func _draw_c3(img: Image) -> void:
	_rect(img, 0, 26, 26, 12, TERRAIN)         # floating ledge
	_rect(img, 0, 26, 26, 2, EDGE)
	img.fill_rect(Rect2i(22, 34, 4, 4), Color(0, 0, 0, 0))   # crumbled corner
	for p in [Vector2i(24, 41), Vector2i(28, 48), Vector2i(21, 54)]:   # falling debris
		_rect(img, p.x, p.y, 3, 3, TERRAIN)
	_nib(img, "fall", 30, 30, 2)


## 4. Nib sprinting towards the glowing exit door.
func _draw_c4(img: Image) -> void:
	_ground(img, 52)
	_rect(img, 42, 20, 18, 32, TERRAIN)        # door frame
	_rect(img, 46, 24, 10, 28, CREAM)          # light
	_rect(img, 48, 26, 6, 26, GOLD)
	_nib(img, "run1", 4, 20, 2)
	for y in [30, 36]:
		_rect(img, 0, y, 4, 2, INK)            # speed lines


## 5. Surprised Nib as the floor springs a trap; cream spotlight keeps the scarf readable on red.
func _draw_c5(img: Image) -> void:
	_disc(img, 26, 30, 22, CREAM)
	_ground(img, 50)
	_spike(img, 42, 50, 12, 16, TERRAIN)       # trap shooting up
	_rect(img, 40, 50, 16, 2, SCARF)           # the opened trap slot
	_nib(img, "surprise", 14, 18, 2)
	_rect(img, 25, 4, 3, 8, INK)               # "!" (shape, not text)
	_rect(img, 25, 13, 3, 3, INK)


## ---- Concept 1 variants (128 masters; ground and spikes in 64-px units, u = 2) --------------

## 1A. Concept 1 layout, Nib ×2.5 (+25 %) and centred over the spikes; jump-arc dots removed.
func _draw_c1a(img: Image) -> void:
	_ground(img, 50, 2)
	for sx in [14, 26, 38]:
		_spike(img, sx, 50, 12, 10, TERRAIN, 2)
	_nib(img, "jump", 36, 3, 5)   # visible 45 × 60 px, x 41–85, y 8–67; spike tips at y 80


## 1B. Dynamic leap: the fall frame's raised arms and spread legs, the scarf re-routed to stream
## back and down (the way it trails an upward-right leap), three spikes below.
func _draw_c1b(img: Image) -> void:
	_ground(img, 52, 2)
	for sx in [14, 26, 38]:
		_spike(img, sx, 52, 12, 10, TERRAIN, 2)
	var x := 46
	var y := 1
	var k := 5
	# Drop the fall frame's upward scarf tail (column 1, rows 5–7; column 2, row 7).
	_nib(img, "fall", x, y, k, 0, 16, false, [[1, 5], [1, 6], [1, 7], [2, 7]])
	for cell in [[-1, 8], [0, 8], [1, 8], [-4, 9], [-3, 9], [-2, 9], [-1, 9], [-6, 10], [-5, 10], [-4, 10]]:
		_rect(img, x + cell[0] * k, y + cell[1] * k, k, k, SCARF)


## 1C. Near miss: one tall spike rises between Nib's tucked feet and stops a hair short.
## Surprise head (frame 12, rows 0–11) on the jump frame's tucked legs (row 12), Nib ×3.
func _draw_c1c(img: Image) -> void:
	_ground(img, 58, 2)
	_spike(img, 0, 58, 12, 8, TERRAIN, 2)      # side spikes, cropped by the edges
	_spike(img, 52, 58, 12, 8, TERRAIN, 2)
	# The tall one: tip (x 62–65, y 80–81) sits between the tucked feet (x 46–57 and 70–81,
	# y 75–80), 5 px below the body (bottom y 74). Close, but clear yellow all round.
	# Horn tips at y 9 stay inside a circle launcher mask.
	_spike(img, 20, 58, 24, 18, TERRAIN, 2)
	var x := 28
	var y := 3
	var k := 6
	_nib(img, "surprise", x, y, k, 0, 12)
	_nib(img, "jump", x, y + 12 * k, k, 12, 13)


## ---- official app icon (approved concept) -------------------------------------------------
## Square, full-bleed, no rounded corners: the OS / store applies the launcher mask.
##   art/icon/icon_1024.png   App Store (iOS) 1024 × 1024
##   art/icon/icon_512.png    Google Play 512 × 512
##   art/icon/icon_256.png    Godot application/config/icon (desktop window, fallback)
##   art/icon/icon_192.png    Android legacy launcher (launcher_icons/main_192x192)
##   art/icon/adaptive_foreground_432.png / adaptive_background_432.png  Android adaptive
##   art/icon/adaptive_monochrome_432.png   Android 13+ themed icon (foreground silhouette)
## Adaptive split: the background is the yellow plus the ground band carried out to every edge,
## so whatever part of the 108 dp canvas a launcher mask shows, the ground never floats. The
## foreground is Nib, scarf and spikes only, at ×2 (256 px) in the centre, inside the 66 dp
## (264 px) safe zone.
func _official() -> void:
	var c: Array = CONCEPTS.filter(func(e: Array) -> bool: return e[0] == OFFICIAL)[0]
	N = c[3]
	var bg := Color(str(c[2]))
	var fg := Image.create(N, N, false, Image.FORMAT_RGBA8)
	call("_draw_" + OFFICIAL, fg)
	var full := Image.create(N, N, false, Image.FORMAT_RGBA8)
	full.fill(bg)
	full.blend_rect(fg, Rect2i(0, 0, N, N), Vector2i.ZERO)
	var dir := "res://art/icon"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var big := _scaled(full, 1024)                 # exact ×8
	_save(big, dir + "/icon_1024.png")
	_save(_scaled(full, 512), dir + "/icon_512.png")   # exact ×4
	_save(_scaled(full, 256), dir + "/icon_256.png")   # exact ×2
	var i192 := big.duplicate() as Image             # ×1.5 is not an integer: filtered
	i192.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	_save(i192, dir + "/icon_192.png")
	# Adaptive foreground: everything above the ground except the background colour.
	var front := Image.create(N, N, false, Image.FORMAT_RGBA8)
	for y in OFFICIAL_GROUND:
		for x in N:
			var px := fg.get_pixel(x, y)
			if px.a > 0.5:
				front.set_pixel(x, y, px)
	var afg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
	afg.blend_rect(_scaled(front, 256), Rect2i(0, 0, 256, 256), Vector2i(88, 88))
	_save(afg, dir + "/adaptive_foreground_432.png")
	var mono := Image.create(432, 432, false, Image.FORMAT_RGBA8)   # alpha only; the OS tints it
	for y in 432:
		for x in 432:
			if afg.get_pixel(x, y).a > 0.5:
				mono.set_pixel(x, y, Color.WHITE)
	_save(mono, dir + "/adaptive_monochrome_432.png")
	var abg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
	abg.fill(bg)
	var gy := 88 + OFFICIAL_GROUND * 2
	abg.fill_rect(Rect2i(0, gy, 432, 432 - gy), TERRAIN)
	abg.fill_rect(Rect2i(0, gy, 432, 4), EDGE)
	_save(abg, dir + "/adaptive_background_432.png")
	print("official ", OFFICIAL, " -> ", dir)
