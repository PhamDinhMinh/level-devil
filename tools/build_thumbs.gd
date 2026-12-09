extends SceneTree
## World Overview thumbnails: art/maps/thumbs/wNN_thumb.jpg (320 × 144, cover-cropped like the
## map's "fill" mode), so the carousel never loads ten full-resolution maps.
## Run: godot --headless --path . -s res://tools/build_thumbs.gd

const W := 320
const H := 144

func _init() -> void:
	var dir := "res://art/maps"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir + "/thumbs"))
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with("_bg.jpg"):
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(dir + "/" + f))
		var k := maxf(float(W) / img.get_width(), float(H) / img.get_height())
		var sw := int(ceil(img.get_width() * k))
		var sh := int(ceil(img.get_height() * k))
		img.resize(sw, sh, Image.INTERPOLATE_LANCZOS)
		var crop := img.get_region(Rect2i((sw - W) / 2, (sh - H) / 2, W, H))
		var out := dir + "/thumbs/" + f.substr(0, 3) + "_thumb.jpg"
		var err := crop.save_jpg(ProjectSettings.globalize_path(out), 0.85)
		print(out, " ", err)
	quit()
