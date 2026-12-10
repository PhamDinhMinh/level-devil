extends Node
## Creates ONE level skeleton from stage templates (docs/LEVEL_PRODUCTION_GUIDE.md §Create).
##   godot --headless --path . res://tools/levels/new_level.tscn -- --level=2 \
##       [--templates=t_corridor,t_gauntlet,t_two_tier,t_corridor,t_gauntlet] [--out-root=res://] [--force]
## Writes <root>/scenes/stages/lNNN/s01..s05.tscn and <root>/data/levels/lNNN.tres (schema v2).
## The skeleton FAILS validation on purpose (no teaching goal, difficulty or bot solution) until
## a designer fills it in. Never overwrites without --force. This is a copy tool, not a generator:
## every stage still has to be designed by hand.

const TEMPLATE_DIR := "res://scenes/stages/_templates"
const DEFAULT := ["t_corridor", "t_gauntlet", "t_two_tier", "t_corridor", "t_gauntlet"]


static func create(level: int, templates: Array, out_root: String, force: bool) -> Dictionary:
	var lid := "l%03d" % level
	var stage_dir := out_root.path_join("scenes/stages").path_join(lid)
	var def_path := out_root.path_join("data/levels").path_join(lid + ".tres")
	if ResourceLoader.exists(def_path) and not force:
		return {"ok": false, "error": "%s exists (use --force)" % def_path}
	DirAccess.make_dir_recursive_absolute(stage_dir)
	DirAccess.make_dir_recursive_absolute(def_path.get_base_dir())
	var def := LevelDef.new()
	def.number = level
	def.world = _world_order(level)
	def.schema_version = LevelDef.SCHEMA_VERSION
	def.title_key = "level.%s.title" % lid
	var written: Array[String] = []
	for i in templates.size():
		var tname: String = templates[i]
		var src := TEMPLATE_DIR.path_join(tname + ".tscn")
		if not FileAccess.file_exists(src):
			return {"ok": false, "error": "template %s not found" % src}
		var sid := "%s_s%02d" % [lid, i + 1]
		var text := FileAccess.get_file_as_string(src).replace("__STAGE__", sid)
		var dst := stage_dir.path_join("s%02d.tscn" % (i + 1))
		var f := FileAccess.open(dst, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "cannot write %s" % dst}
		f.store_string(text)
		f.close()
		written.append(dst)
		var sd := StageDef.new()
		sd.id = StringName(sid)
		sd.index = i + 1
		sd.name_key = "stage.%s.s%02d" % [lid, i + 1]
		sd.scene = dst
		sd.spawn = _spawn_of(text)
		def.stages.append(sd)
	var err := ResourceSaver.save(def, def_path)
	if err != OK:
		return {"ok": false, "error": "save %s failed (%d)" % [def_path, err]}
	written.append(def_path)
	return {"ok": true, "files": written, "def": def_path}


static func _world_order(level: int) -> int:
	for f in DirAccess.get_files_at("res://data/worlds"):
		var w := load("res://data/worlds/" + f.trim_suffix(".remap")) as WorldDef
		if w and w.contains_level(level):
			return w.order
	return 1


static func _spawn_of(tscn: String) -> Vector2:
	var re := RegEx.create_from_string("spawn_point = Vector2\\(([-\\d.]+), ([-\\d.]+)\\)")
	var m := re.search(tscn)
	return Vector2(float(m.get_string(1)), float(m.get_string(2))) if m else Vector2(63, 288)


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "true"
	if not args.has("level"):
		printerr("usage: --level=N [--templates=a,b,c,d,e] [--out-root=res://] [--force]")
		get_tree().quit(2)
		return
	var templates: Array = DEFAULT
	if args.has("templates"):
		templates = Array(String(args["templates"]).split(","))
	var r := create(int(args["level"]), templates, args.get("out-root", "res://"), args.has("force"))
	if r.ok:
		for f in r.files:
			print("wrote ", f)
		print("next: fill teaching_goal, difficulty, tags and solution, then run validate_levels")
	else:
		printerr(r.error)
	get_tree().quit(0 if r.ok else 1)
