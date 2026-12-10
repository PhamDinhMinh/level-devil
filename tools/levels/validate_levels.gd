extends Node
## Validates every LevelDef in data/levels (or --dir=...) and every stage scene they reference.
##   godot --headless --path . res://tools/levels/validate_levels.tscn [-- --dir=res://data/levels --json=user://level_validation.json --strict]
## Exit code 1 when any error is found (or any warning with --strict). docs/LEVEL_PRODUCTION_GUIDE.md

func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "true"
	var dir: String = args.get("dir", "res://data/levels")
	var v := LevelValidator.new()
	v.validate_dir(dir)
	v.finish()
	for i in v.issues:
		print("%-7s %-24s l%03d %-9s %s" % [i.severity.to_upper(), i.code, i.level, i.stage, i.message])
	print("levels %d · stages %d · errors %d · warnings %d" % [v.levels_checked, v.stages_checked, v.error_count(), v.warning_count()])
	if args.has("json"):
		var f := FileAccess.open(args["json"], FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(v.report(), "  "))
	var failed := v.error_count() > 0 or (args.has("strict") and v.warning_count() > 0)
	get_tree().quit(1 if failed else 0)
