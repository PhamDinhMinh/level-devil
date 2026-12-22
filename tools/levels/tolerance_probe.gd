extends Node
## Input-tolerance probe (Phase 4.3, report only; window_probe's sibling). Plays a stage's spec solution with the
## SolutionBot, fresh stage per run, and perturbs ONE action at a time by rewriting the solution text (bot and stage
## untouched):
##   late k   a `wait k` inserted before the action: the press / turn / stop comes k frames late (2, 5 = a sloppy press;
##            6, 12, 18 = a reaction 100 / 200 / 300 ms late). Whatever Nib was doing (holding a direction, flying,
##            falling) goes on meanwhile.
##   early k  the `wait N` just before the action shortened by k (2, 5): the press comes k frames early. Only where
##            the action follows a wait (tap / flip timing); position take-offs (`to X · jump`) are measured by
##            window_probe / suite 19 instead.
##   shift ±k one press moved k frames late (+) or early (−) while every later press keeps its original time (the
##            `wait` after it absorbs the shift): a single sloppy press inside a rhythm (flaps, flips), the honest
##            measure for open-loop tap routes, where an uncompensated `late` drags every later tap with it.
##            Only where a `wait` follows the action before the next action.
## Actions: jump, hop, dir, press, aim, to, and with the jet pack fly, alt, hover (late = Jump let go for k frames in the air). A run "holds" when it still clears with 0 deaths.
##   godot --headless --path . res://tools/levels/tolerance_probe.tscn --fixed-fps 60 -- --level=11 \
##     [--stages=1-5] [--out=$PWD/tests/output/tolerance/l011.json]
## Output: per stage, per action, the result of every perturbation, plus a summary (share of actions that hold).
## --try=FILE --stages=N: play hand-written route variants for one stage instead (blocks split by a blank line;
## prints `TRY … CLEAR | FAIL@step reason`): a late player who adapts (later cycle, other take-off spot, a stop).

const LATE := [2, 5, 6, 12, 18]
const EARLY := [2, 5]
const SHIFT := [-5, -2, 2, 5, 6, 12, 18]
const ACTIONS := ["jump", "hop", "dir", "press", "aim", "to", "fly", "alt", "hover"]

var args := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1]
	Settings.set_value("gameplay/auto_retry", true, false)
	var lv := int(args.get("level", "11"))
	var ld: LevelDef = WorldRegistry.level_def(lv)
	var rng := String(args.get("stages", "1-%d" % ld.stages.size())).split("-")
	var s0 := int(rng[0])
	var s1 := int(rng[rng.size() - 1])
	if args.has("try"):
		# --try=FILE: route variants for one stage (--stages=N), blocks split by a blank line; prints each result.
		# Used to check that a human who starts late can still adapt (another take-off spot), not to grade.
		var sd0: StageDef = ld.stages[s0 - 1]
		var blocks := FileAccess.get_file_as_string(String(args.try)).strip_edges().split("\n\n")
		for b in blocks:
			var r: Dictionary = await _run(sd0, b.strip_edges().split("\n"))
			print("TRY %03d·%d %s | %s" % [lv, s0, "CLEAR" if r.ok else "FAIL@%d %s" % [r.failed_at, r.reason],
				" ; ".join(b.strip_edges().split("\n"))])
		get_tree().quit()
		return
	var report := {"level": lv, "late": LATE, "early": EARLY, "stages": []}
	for si in range(s0, s1 + 1):
		var sd: StageDef = ld.stages[si - 1]
		report.stages.append(await _probe_stage(lv, si, sd))
	if args.has("out"):
		DirAccess.make_dir_recursive_absolute(String(args.out).get_base_dir())
		var f := FileAccess.open(String(args.out), FileAccess.WRITE)
		f.store_string(JSON.stringify(report, " "))
		f.close()
		print("TOLERANCE l%03d → %s" % [lv, args.out])
	get_tree().quit()


func _probe_stage(lv: int, si: int, sd: StageDef) -> Dictionary:
	var lines := sd.solution
	var cmds := SolutionBot.parse(lines)
	var base: Dictionary = await _run(sd, lines)
	var out := {"stage": "%03d·%d" % [lv, si], "baseline": base.ok, "actions": []}
	if not base.ok:
		print("TOL %03d·%d baseline FAILED (%s)" % [lv, si, base.reason])
		return out
	var held := {}
	var total := {}
	for i in cmds.size():
		var c: Dictionary = cmds[i]
		if not c.op in ACTIONS:
			continue
		var a := {"i": i, "cmd": "%s %s" % [c.op, " ".join(c.args)], "res": {}}
		for k in LATE:
			var key := "late%d" % k
			var r: Dictionary = await _run(sd, _with(cmds, i, k, 0))
			a.res[key] = r.ok
			total[key] = int(total.get(key, 0)) + 1
			held[key] = int(held.get(key, 0)) + (1 if r.ok else 0)
		if i > 0 and cmds[i - 1].op == "wait":
			var n := int(cmds[i - 1].args[0])
			for k in EARLY:
				if n <= k:
					continue
				var key := "early%d" % k
				var r: Dictionary = await _run(sd, _with(cmds, i, 0, k))
				a.res[key] = r.ok
				total[key] = int(total.get(key, 0)) + 1
				held[key] = int(held.get(key, 0)) + (1 if r.ok else 0)
		var nw := _next_wait(cmds, i)
		if nw >= 0:
			for k in SHIFT:
				var key := "shift%+d" % k
				var wn := int(cmds[nw].args[0])
				var before := int(cmds[i - 1].args[0]) if i > 0 and cmds[i - 1].op == "wait" else -1
				if k > 0 and wn <= k or k < 0 and before <= -k:
					continue
				var r: Dictionary = await _run(sd, _shifted(cmds, i, nw, k))
				a.res[key] = r.ok
				total[key] = int(total.get(key, 0)) + 1
				held[key] = int(held.get(key, 0)) + (1 if r.ok else 0)
		out.actions.append(a)
	var summary := {}
	for key in total:
		summary[key] = "%d/%d" % [held[key], total[key]]
	out["summary"] = summary
	var strict: Array = []
	for a in out.actions:
		if a.res.has("late2") and not a.res.late2 or a.res.has("early2") and not a.res.early2:
			strict.append("%d '%s'" % [a.i, a.cmd])
	out["strict_2f"] = strict
	print("TOL %03d·%d actions=%d %s strict2f=%d" % [lv, si, out.actions.size(), JSON.stringify(summary), strict.size()])
	return out


## Index of the first `wait` after action i with no other action in between (-1 = none).
func _next_wait(cmds: Array, i: int) -> int:
	for j in range(i + 1, cmds.size()):
		if cmds[j].op == "wait":
			return j
		if cmds[j].op in ACTIONS or cmds[j].op in ["grounded", "launched", "clear", "tick"]:
			return -1
	return -1


## Action i moved k frames (k > 0 late: `wait k` before it; k < 0 early: the wait before it shortened), the wait
## at nw after it changed by −k so every later press keeps its time.
func _shifted(cmds: Array, i: int, nw: int, k: int) -> PackedStringArray:
	var out := PackedStringArray()
	for j in cmds.size():
		var c: Dictionary = cmds[j]
		if j == i and k > 0:
			out.append("wait %d" % k)
		if j == i - 1 and k < 0:
			out.append("wait %d" % (int(c.args[0]) + k))
			continue
		if j == nw:
			out.append("wait %d" % (int(c.args[0]) - k))
			continue
		out.append(("%s %s" % [c.op, " ".join(c.args)]).strip_edges())
	return out


## The solution with a `wait late` inserted before command i, or the wait before it shortened by `early`.
func _with(cmds: Array, i: int, late: int, early: int) -> PackedStringArray:
	var out := PackedStringArray()
	for j in cmds.size():
		var c: Dictionary = cmds[j]
		if j == i and late > 0:
			out.append("wait %d" % late)
		if j == i - 1 and early > 0 and c.op == "wait":
			out.append("wait %d" % (int(c.args[0]) - early))
			continue
		out.append(("%s %s" % [c.op, " ".join(c.args)]).strip_edges())
	return out


func _run(sd: StageDef, lines: PackedStringArray) -> Dictionary:
	var s: Stage = (load(sd.scene) as PackedScene).instantiate()
	add_child(s)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(lines)
	s.queue_free()
	await get_tree().physics_frame
	return r
