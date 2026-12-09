extends SceneTree
## Generates res://data/worlds/*.tres and res://data/levels/l001.tres.
## Run: godot --headless --path . -s res://tools/build_data.gd
## World list comes from data/adventure_map_nodes.json (10 worlds today; more = more entries).

const NAMES := ["green_kingdom", "mystic_forest", "lost_desert", "frozen_kingdom", "pirate_islands",
	"volcano_land", "sky_kingdom", "mechanical_city", "nightmare_realm", "devil_kingdom"]
const PRIMARY := ["#3FA34D", "#2B1D3D", "#E0A85A", "#3A6EA5", "#1E8FB0", "#2A1A12", "#8FC7F0", "#2A2F36", "#1C1A2B", "#4A0E14"]

func _init() -> void:
	var f := FileAccess.open("res://data/adventure_map_nodes.json", FileAccess.READ)
	var map: Dictionary = JSON.parse_string(f.get_as_text())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://data/worlds"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://data/levels"))
	for w in map["worlds"]:
		var n: int = int(w["world"])
		var def := WorldDef.new()
		def.id = StringName(w["id"])
		def.order = n
		def.name_key = "world.w%02d.name" % n
		def.first_level = int(w["first_level"])
		def.level_count = (w["nodes"] as Array).size()
		def.background = "res://art/maps/" + str(w["background"]).get_file().get_basename() + ".jpg"
		def.theme_primary = Color(PRIMARY[(n - 1) % PRIMARY.size()])
		def.released = n == 1     # Only World 01 is released (and only Level 001 has content).
		var err := ResourceSaver.save(def, "res://data/worlds/w%02d.tres" % n)
		assert(err == OK)
	var lvl := LevelDef.new()
	lvl.number = 1
	lvl.world = 1
	for i in 5:
		var s := StageDef.new()
		s.id = StringName("l001_s%02d" % (i + 1))
		s.index = i + 1
		s.name_key = "stage.l001.s%02d" % (i + 1)
		s.scene = "res://scenes/stages/l001/s%02d.tscn" % (i + 1)
		s.spawn = Vector2(63, 288)
		lvl.stages.append(s)
	var err2 := ResourceSaver.save(lvl, "res://data/levels/l001.tres")
	assert(err2 == OK)
	print("build_data: worlds=", (map["worlds"] as Array).size(), " level l001 stages=", lvl.stages.size())
	quit()
