extends Node
## Feasibility probes before the Design Gate (Phase 4.2.1 M4). REPORT ONLY: it never edits a level.
##   godot --headless --path . res://tools/levels/feasibility_probe.tscn --fixed-fps 60 -- \
##     --level=9 [--stages=2,3] [--pause=120] [--run=300] [--out=/abs/path.json]
## For every stage it replays the spec solution (QaSpec, the same SolutionBot the tests use) and,
## after each scripted step that leaves Nib standing (start, `to` on the ground, `hop`, `grounded`):
##   pause  – stop and wait --pause frames, then finish the script:
##            cleared = timing-tolerant · died = waiting is punished · stuck = alive but the scripted rest of
##            the route no longer clears: a moving-piece script desync OR a softlock (a human checks which)
##   run    – hold toward the exit for --run frames instead of the rest of the script:
##            died = the trap catches a run-on · blocked = alive, no clear (a wall or dead end: the
##            player turns back, so it is informational) · cleared = BYPASS
##            candidate when the skipped steps still had a jump / wait / aim in them
## A long stage with flags (Level 030) is probed part by part: each from its flag, and "cleared" there means the next flag is reached.
## --share=K/N takes only every N-th point, from the K-th on, so several processes can share one long stage.
## Wrong routes (spec `wrong`) and jump windows (suite 19 timing windows) are measured by the tests;
## this tool adds the generic probes a designer would otherwise try by hand.

var _stage: Stage
var _sd: StageDef
var _exit_x := 0.0
var _goal := ""          ## The flag that ends the part being probed ("" = the exit).


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1]
	var lv := int(args.get("level", "1"))
	var pause_f := int(args.get("pause", "120"))
	var run_f := int(args.get("run", "300"))
	var only := PackedInt32Array()
	for s in String(args.get("stages", "")).split(",", false):
		only.append(int(s))
	Settings.set_value("gameplay/auto_retry", true, false)
	var def := WorldRegistry.level_def(lv)
	var out := {"level": lv, "pause_frames": pause_f, "run_frames": run_f, "stages": []}
	for sd in def.stages:
		if not only.is_empty() and not sd.index in only:
			continue
		_sd = sd
		var lines := QaSpec.solution(sd)
		var base := await _play(lines)
		var st := {"stage": String(sd.id), "baseline": base, "probes": [], "stuck": [], "blocked": [], "bypass": []}
		var share := String(args.get("share", "0/1")).split("/")
		var nth := -1
		for i in _probe_points(lines):
			nth += 1
			if nth % int(share[1]) != int(share[0]):
				continue
			var part := _part_of(lines, i)
			_goal = lines[part.y].get_slice(" ", 1) if part.y < lines.size() else ""
			var head := lines.slice(part.x, i + 1)
			if part.x > 0:
				head[0] = "from " + head[0].get_slice(" ", 1)
			var tail := lines.slice(i + 1, part.y + 1)
			if _goal != "":
				tail.append("dir 0")
			var after := "start" if i < 0 else lines[i].get_slice("#", 0).strip_edges()
			var p := await _play(head + PackedStringArray(["dir 0", "wait %d" % pause_f]) + tail)
			var dir := "r" if _exit_x >= _stage_x(head) else "l"
			var r := await _play(head + PackedStringArray(["dir " + dir, "wait %d" % run_f]))
			var pr := {"after_step": i, "step": after, "pause": _outcome(p), "run": _outcome(r)}
			st.probes.append(pr)
			if pr.pause == "stuck":
				st.stuck.append("pause %d f after step %d '%s': alive, the scripted rest no longer clears (timed script desync or softlock: human check)" % [pause_f, i, after])
			if pr.run == "stuck":
				pr.run = "blocked"
				st.blocked.append("run-on after step %d '%s'" % [i, after])
			if pr.run == "cleared" and _needs_skill(tail):
				st.bypass.append("run-on after step %d '%s' clears; skipped: %s" % [i, after, ", ".join(_skill_steps(tail))])
		out.stages.append(st)
		print("PROBE %s baseline=%s probes=%d stuck=%d blocked=%d bypass=%d" % [sd.id, _outcome(base), st.probes.size(), st.stuck.size(), st.blocked.size(), st.bypass.size()])
		for s in st.stuck:
			print("    STUCK  " + s)
		for s in st.bypass:
			print("    BYPASS " + s)
	var path := String(args.get("out", "user://feasibility_l%03d.json" % lv))
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " "))
	f.close()
	print("FEASIBILITY l%03d → %s" % [lv, path])
	get_tree().quit()


## The commands of the part of a stage that point i is in: from the flag it starts at to the flag that ends it (lines.size() = the end).
static func _part_of(lines: PackedStringArray, i: int) -> Vector2i:
	var from := 0
	for k in lines.size():
		if lines[k].begins_with("flag "):
			if k > i:
				return Vector2i(from, k)
			from = k
	return Vector2i(from, lines.size())


## Fresh stage, one script, the bot's result (+ deaths).
func _play(lines: PackedStringArray) -> Dictionary:
	if _stage:
		_stage.queue_free()
		await get_tree().physics_frame
	_stage = (load(_sd.scene) as PackedScene).instantiate()
	add_child(_stage)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var g := StageGeometry.from_stage(_stage)
	_exit_x = g.exits[0].x if g.exits.size() > 0 else (g.puppet_exits[0].x if g.puppet_exits.size() > 0 else 1296.0)
	var bot := SolutionBot.new(get_tree(), _stage)
	var r := await bot.run(lines)
	r["deaths"] = bot.deaths
	if _goal != "" and (_stage.get_node(_goal) as Checkpoint).reached:
		r["cleared"] = true
		r["deaths"] = 0          # what happens to him after the flag belongs to the next part
	return r


func _outcome(r: Dictionary) -> String:
	if r.cleared and r.deaths == 0:
		return "cleared"
	return "died" if r.deaths > 0 else "stuck"


## Steps after which Nib normally stands: -1 (the start), hop, grounded, and `to` on the ground
## (not right after a jump / launch / aim, where `to` steers in the air).
static func _probe_points(lines: PackedStringArray) -> Array[int]:
	var pts: Array[int] = [-1]
	var air := false
	for i in lines.size():
		var c := lines[i].get_slice("#", 0).strip_edges()
		if c == "":
			continue
		var op := c.get_slice(" ", 0)
		match op:
			"jump", "launched", "aim":
				air = true
			"hop", "grounded":
				air = false
				pts.append(i)
			"to":
				if not air:
					pts.append(i)
			"clear":
				pass
	# the last point is the door run itself: probing it says nothing
	while pts.size() > 1 and _skill_steps(lines.slice(pts[-1] + 1)).is_empty():
		pts.pop_back()
	return pts


static func _skill_steps(tail: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for l in tail:
		var c := l.get_slice("#", 0).strip_edges()
		if c.get_slice(" ", 0) in ["jump", "hop", "wait", "aim", "launched", "tick", "fly", "alt", "hover"]:
			out.append(c)
	return out


static func _needs_skill(tail: PackedStringArray) -> bool:
	return not _skill_steps(tail).is_empty()


## X where the prefix leaves Nib: the last `to X` in it (the direction of the run-on probe only).
func _stage_x(head: PackedStringArray) -> float:
	for k in range(head.size() - 1, -1, -1):
		var c := head[k].get_slice("#", 0).strip_edges()
		if c.begins_with("to "):
			return float(c.get_slice(" ", 1))
	return _stage.spawn_point.x if _stage else 0.0
