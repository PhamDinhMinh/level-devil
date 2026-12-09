extends SceneTree
## App icon concepts (Phase 3 brand proposals, docs/BRAND_IDENTITY_PROPOSALS.md).
## Every concept is a 64 × 64 pixel master drawn from the real Nib sprite sheet
## (art/sprites/player_sheet.png, 12 × 16 cells) plus a few flat shapes. No text, no shadow,
## no 3D. From each master the export pipeline writes, with nearest-neighbour scaling only:
##   art/brand/concepts/cN_master.png            64 × 64 source of truth
##   design/assets/brand/cN_{48,64,128,512,1024}.png   size tests + Pencil previews
##   build/brand/cN/  play_512.png (Google Play), ios_1024.png (App Store),
##                    adaptive_fg_432.png + adaptive_bg_432.png (Android adaptive, xxxhdpi,
##                    content inside the 66/108 safe zone), godot_icon_256.png
## Nothing here replaces the project's official icon; that needs approval first.
## Run: godot --headless --path . -s res://tools/build_icons.gd

const N := 64
const INK := Color("#16121C")
const SCARF := Color("#E8483B")
const CREAM := Color("#FFF6E5")
const TERRAIN := Color("#2B2233")
const EDGE := Color("#3D3247")
const GOLD := Color("#FFC83D")
const FRAMES := {"idle1": 0, "run1": 2, "jump": 4, "fall": 5, "surprise": 12}

var sheet: Image

const CONCEPTS := [
	["c1", "Jump over spikes", "#FFC83D"],
	["c2", "Face close-up", "#FF9F1C"],
	["c3", "Falling off a platform", "#6E4BD8"],
	["c4", "Running to the exit", "#FFD447"],
	["c5", "Mascot + surprise trap", "#E23B3B"],
]


func _init() -> void:
	sheet = Image.load_from_file(ProjectSettings.globalize_path("res://art/sprites/player_sheet.png"))
	sheet.convert(Image.FORMAT_RGBA8)
	for d in ["res://art/brand/concepts", "res://design/assets/brand", "res://build/brand"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	for c in CONCEPTS:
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
		# Adaptive: 108 dp canvas = 432 px; the 66 dp safe zone = 264 px. Content 64 × 4 = 256 px.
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
	# Integer upscales stay crisp; 48 px is a downscale (launchers filter it the same way).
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
func _nib(img: Image, frame: String, x: int, y: int, k: int, r0 := 0, r1 := 16, flip := false) -> void:
	var fx: int = FRAMES[frame] * 12
	for sy in range(r0, r1):
		for sx in 12:
			var c := sheet.get_pixel(fx + sx, sy)
			if c.a < 0.5:
				continue
			var dx := (11 - sx) if flip else sx
			_rect(img, x + dx * k, y + (sy - r0) * k, k, k, c)


## Pixel triangle spike: base at y (bottom row y-1), width w (even), height h.
func _spike(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for i in h:
		var half := int(ceil(float(w) / 2.0 * float(i + 1) / h))
		_rect(img, x + w / 2 - half, y - h + i, half * 2, 1, c)


func _disc(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	for y in N:
		for x in N:
			if Vector2(x + 0.5, y + 0.5).distance_to(Vector2(cx, cy)) <= r:
				img.set_pixel(x, y, c)


func _ground(img: Image, top: int) -> void:
	_rect(img, 0, top, N, N - top, TERRAIN)
	_rect(img, 0, top, N, 2, EDGE)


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
