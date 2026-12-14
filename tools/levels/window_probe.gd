extends Node
## R3 timing-window probe (fixed 60 fps, real input via SolutionBot, fresh stage per run):
##   godot --headless --path . res://tools/levels/window_probe.tscn --fixed-fps 60 -- \
##     --stage=1,2 [--solution="to 438|hop|to 590|hop|to 1176"] [--cmd=2] [--step=2] [--span=80]
## For every `to X` followed by a hop/jump (or only --cmd=i), shifts X by ±step until the route
## stops clearing and prints the clearing span in pt and in frames at the stage's run speed.
## The route's other commands stay as written, so a window is "this take-off alone", like test_19.

var args := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1]
	Settings.set_value("gameplay/auto_retry", true, false)
	var ls := String(args.get("stage", "1,1")).split(",")
	var sd: StageDef = WorldRegistry.level_def(int(ls[0])).stages[int(ls[1]) - 1]
	var lines := PackedStringArray(String(args.solution).split("|")) if args.has("solution") else sd.solution
	var step := float(args.get("step", "2"))
	var span := float(args.get("span", "80"))
	var cmds := SolutionBot.parse(lines)
	var base: Dictionary = await _run(sd, lines, {})
	print("BASE ok=%s reason=%s frames=%d" % [base.ok, base.reason, base.frames])
	for i in cmds.size() - 1:
		if args.has("cmd") and int(args.cmd) != i:
			continue
		var through: bool = i + 2 < cmds.size() and cmds[i + 1].op == "dir" and cmds[i + 2].op in ["hop", "jump"]
		if cmds[i].op != "to" or not (cmds[i + 1].op in ["hop", "jump"] or through):
			continue
		var lo := 0.0
		var hi := 0.0
		for dir in [-1, 1]:
			var d := step
			while d <= span:
				var r: Dictionary = await _run(sd, lines, {i: d * dir})
				if not r.ok:
					break
				if dir < 0:
					lo = d
				else:
					hi = d
				d += step
		var st: Stage = (load(sd.scene) as PackedScene).instantiate()
		var run := (Stage.BASELINE_TUNING if st.baseline_physics else preload("res://player/player_tuning.tres")).run_speed
		st.free()
		var w := lo + hi + step
		print("WINDOW cmd %d '%s %s': -%.0f..+%.0f pt = %.0f pt = %.1f f" % [i, cmds[i].op, cmds[i].args[0], lo, hi, w, w / run * 60.0])
	get_tree().quit()


func _run(sd: StageDef, lines: PackedStringArray, offsets: Dictionary) -> Dictionary:
	var s: Stage = (load(sd.scene) as PackedScene).instantiate()
	add_child(s)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(lines, offsets)
	s.queue_free()
	await get_tree().physics_frame
	return r
