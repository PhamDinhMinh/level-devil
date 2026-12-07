extends TestSuite
## Project integrity: every script compiles, every scene loads, project settings match the spec.

func _walk(dir: String, ext: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ext):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		if d.begins_with(".") or d in ["design", "docs", "tests/output"]:
			continue
		_walk(dir.path_join(d), ext, out)


func test_all_scripts_compile() -> void:
	var files: Array = []
	_walk("res://", ".gd", files)
	var bad: Array = []
	for f in files:
		if f.begins_with("res://tools/"):
			continue
		var s: Script = load(f)
		if s == null or not s.can_instantiate():
			bad.append(f)
	check(files.size() > 40, "found project scripts", files.size())
	eq(bad, [], "all scripts compile")
	metric("script_count", files.size())


func test_all_scenes_load() -> void:
	var files: Array = []
	_walk("res://", ".tscn", files)
	var bad: Array = []
	for f in files:
		var ps: PackedScene = load(f)
		if ps == null or not ps.can_instantiate():
			bad.append(f)
	eq(bad, [], "all scenes load")


func test_project_settings() -> void:
	eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 844, "viewport width 844")
	eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 390, "viewport height 390")
	eq(ProjectSettings.get_setting("physics/common/physics_ticks_per_second"), 60, "physics 60 Hz")
	eq(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter"), 0, "nearest filtering")
	eq(ProjectSettings.get_setting("rendering/renderer/rendering_method"), "gl_compatibility", "compatibility renderer")
	eq(ProjectSettings.get_setting("display/window/stretch/mode"), "canvas_items", "stretch canvas_items")
	eq(ProjectSettings.get_setting("display/window/stretch/aspect"), "expand", "aspect expand")
	var info: AppInfo = load("res://config/app_info.tres")
	eq(info.app_name, Game.app_name(), "app name comes from config/app_info.tres")
	check(info.debug_package_id.begins_with("dev.internal."), "package id is a temporary internal id", info.debug_package_id)


func test_player_tuning_centralized() -> void:
	var t: PlayerTuning = load("res://player/player_tuning.tres")
	var want := {"run_speed": 165.0, "accel_time": 0.06, "decel_time": 0.04, "jump_velocity": -420.0,
		"gravity": 1130.0, "max_fall_speed": 600.0, "coyote_time": 0.08, "jump_buffer": 0.10,
		"jump_cut": 0.45, "spring_velocity": -640.0}
	for k in want:
		near(float(t.get(k)), want[k], 0.0001, "tuning %s" % k)
	eq(t.collider_size, Vector2(18, 33), "collider 18×33")
	eq(t.hurtbox_size, Vector2(12, 27), "hurtbox 12×27")
	# No magic numbers for these in the controller.
	var src := FileAccess.get_file_as_string("res://player/player.gd")
	for n in ["165", "1130", "-420", "0.08", "640"]:
		check(not (" %s" % n) in src and not ("(%s" % n) in src, "player.gd has no hardcoded %s" % n)
