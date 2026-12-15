extends TestSuite
## Phase 4.1 batch 1 stages beyond the intended solution (the solution itself is test_19):
##   - every designed WRONG move dies (the troll works), real input only;
##   - after that death the trap's memory mark is shown (only for traps that fired) and an
##     active Restart Stage clears it;
##   - pause in the middle of an active trap, resume, and the solution still clears;
##   - the solution clears again after a wrong-move death (full reset).
## Wrong moves come from the "wrong" lists of the approved Pencil boards (Design Gate 2026-12-10).

## stage id → list of [label, bot script, traps expected to carry a memory mark after the death]
const WRONG := {
	# R3 (R2.1 Level 001, board 50): the naive plays each stage is built to punish
	"l001_s01": [
		["hold run to the door", ["to 120"], ["A"]],
		["panic jump as A drops", ["to 728", "hop", "to 120"], ["A"]],
		["jump A and land on B", ["to 690", "hop", "to 120"], ["A", "B"]],
	],
	"l001_s02": [
		["hold run to the door", ["to 1176"], ["A"]],
		["clear A and stop on the landing", ["to 424", "hop", "grounded", "dir 0", "wait 60"], ["A", "L"]],
		["bunny hop the whole bridge", ["to 424", "hop", "grounded", "hop", "grounded", "hop", "to 1176"], ["A"]],
	],
	"l001_s03": [
		["hold run to the door", ["to 1212"], ["P1"]],
		["full jump over the second strip", ["to 376", "dir 0", "wait 30", "to 418", "hop", "to 940", "jump 20", "to 1212"], ["P2"]],
	],
	"l001_s04": [
		["hold right under the block", ["dir r", "hop", "to 1200"], ["Wave"]],
		["rest on the pillar", ["dir r", "hop", "to 540", "hop", "grounded", "dir 0", "wait 120"], ["Wave"]],
	],
	"l001_s05": [
		["hold run to the door", ["to 240"], ["Wave1"]],
		["stop at the old door", ["to 836", "hop", "to 432", "dir 0", "wait 120"], ["Wave1", "D1"]],
	],
	"l002_s01": [
		["hold run off the ledge into R1 (no jump, it never moves)", ["to 1176"], []],
		["slow step off the ledge onto R0", ["to 236", "dir 0", "wait 30", "dir r", "wait 3", "dir 0", "wait 60"], []],
		["running jump into Z1 lands on the moved row", ["to 500", "hop", "to 1176"], ["R1"]],
		["bait hop learned on R1, used on R2", ["to 420", "hop", "to 565", "hop", "to 790", "dir 0", "wait 20", "hop", "wait 30"], ["R1", "R2"]],
	],
	"l002_s02": [
		["walk into A", ["to 110"], ["A"]],
		["normal jump over B lands on its pounce", ["to 960", "hop 10", "to 700", "hop 10", "to 110"], ["A", "B"]],
	],
	"l002_s03": [
		["clean shaft without steering", ["to 370", "dir l", "wait 60"], ["SL"]],
		["take the near door", ["to 900", "grounded", "to 1176", "dir 0", "wait 60"], ["SR", "FakeDoor"]],
		["wait below", ["to 900", "grounded", "dir 0", "wait 400"], ["Crawler"]],
	],
	"l002_s04": [
		["climb without waiting for the block", ["to 690", "dir r", "hop", "to 775", "dir r", "hop", "dir r", "hop", "dir r", "hop", "dir r", "hop"], ["Block"]],
		["hold right", ["dir r", "wait 400"], ["WStart"]],
		["go back down", ["to 690", "dir r", "hop", "to 600", "dir 0", "wait 200"], ["WVb"]],
	],
	"l002_s05": [
		["hide in the dip ahead", ["to 440", "to 520", "dir 0", "wait 200"], ["Tide"]],
		["run for the door", ["to 1212"], ["Tide"]],
		["stand still after the trigger", ["to 440", "dir 0", "wait 200"], ["Tide"]],
	],
	"l003_s01": [
		["hold run into the shaft", ["to 1176"], []],
		["stand at the far edge", ["to 466", "dir r", "hop", "dir 0", "wait 200"], ["Pillar"]],
		["stay on the retreat spot", ["to 466", "dir r", "hop", "to 588", "dir l", "hop", "dir 0", "wait 200"], ["Pillar", "R"]],
	],
	"l003_s02": [
		["hold run", ["to 120"], ["Pa", "Pusher"]],
		["stop at the edge", ["to 420", "dir 0", "wait 100"], ["Pa", "Pusher"]],
		["jump before the pit has grown", ["to 480", "dir l", "hop", "to 120"], ["Pa"]],
	],
	"l003_s03": [
		["hold right into the block", ["dir r", "wait 300"], ["Block"]],
		["outrun the charge", ["dir r", "hop", "dir r", "wait 300"], ["Block"]],
	],
	"l003_s04": [
		["stand still on the ride", ["to 260", "dir r", "hop", "dir 0", "wait 300"], ["Ride", "K1"]],
		["walk back off the ride", ["to 260", "dir r", "hop", "dir 0", "wait 6", "dir l", "wait 20", "dir 0", "wait 120"], ["Ride"]],
	],
	"l003_s05": [
		["hold run into the spikes", ["to 120"], ["Wall"]],
		["jump the shaft from the strip at once", ["to 790", "dir l", "hop", "to 410", "dir l", "hop", "to 120"], ["Wall", "Pillar"]],
		["second jump too soon after the bait", ["to 790", "dir l", "hop", "to 410", "dir 0", "grounded", "hop", "dir 0", "wait 4", "dir l", "hop", "to 120"], ["Pillar"]],
	],
	# R3 (R2.1 Level 004, board 50)
	"l004_s01": [
		["hold run along the trail", ["to 1176"], ["H1"]],
		["jump early and land on H1", ["to 530", "dir r", "hop", "to 1176"], ["H1"]],
		["jump for the floating embers", ["to 612", "dir r", "hop", "to 760", "dir r", "hop", "to 1176"], ["H1", "L2"]],
	],
	"l004_s02": [
		["stop on the bridge", ["to 250", "dir r", "hop", "to 400", "dir 0", "wait 120"], ["A1"]],
		["walk on over the decoy ember", ["to 250", "dir r", "hop", "to 1176"], ["A1"]],
		["walk off the end of the bridge", ["to 250", "dir r", "hop", "to 528", "dir r", "hop", "to 1176"], ["A1", "E"]],
	],
	"l004_s03": [
		["hold run into the honest hole", ["to 1176"], []],
		["jump for the raised ember", ["to 410", "dir r", "hop", "to 740", "dir r", "hop", "to 1176"], ["Slab"]],
	],
	"l004_s04": [
		["full jump from the ledge", ["to 266", "dir r", "hop", "to 1176"], []],
		["stop on the third stone", ["to 266", "dir r", "jump 3", "wait 14", "dir 0", "grounded", "to 376", "dir r", "jump 3", "wait 18", "dir 0", "grounded", "to 494", "dir r", "hop", "to 630", "dir 0", "wait 60"], ["S3"]],
		["short hop to the last ember's old place", ["to 266", "dir r", "jump 3", "wait 14", "dir 0", "grounded", "to 376", "dir r", "jump 3", "wait 18", "dir 0", "grounded", "to 494", "dir r", "hop", "to 640", "dir r", "jump 3", "wait 10", "dir 0", "wait 60"], ["S3", "S4"]],
	],
	"l004_s05": [
		["jump off the first hill for the ember", ["to 170", "dir r", "hop", "to 280", "dir r", "hop", "to 1176"], []],
		["rest after the line", ["to 170", "dir r", "hop", "to 300", "dir 0", "grounded", "to 318", "dir r", "hop", "dir 0", "wait 6", "to 466", "dir 0", "wait 10", "dir r", "wait 2", "dir 0", "wait 14", "grounded", "dir r", "hop", "dir 0", "wait 2", "dir r", "hop", "dir 0", "wait 400"], ["E0"]],
	],
	# R3 (R2.1 Level 005, board 50). `press` holds the raw button: a player who keeps the old mapping.
	"l005_s01": [
		["press right on the pillar", ["press r", "wait 60"], []],
		["normal hands for the gap", ["to 650", "press r", "jump 30", "wait 60"], []],
	],
	"l005_s02": [
		["keep holding the old key after the line", ["to 1080", "dir l", "hop", "to 890", "dir l", "hop", "press r", "wait 60"], []],
		["jump set 3 on the old beat", ["to 1080", "dir l", "hop", "to 890", "dir l", "hop", "to 700", "dir l", "hop", "to 120"], []],
	],
	"l005_s03": [
		["hold run into the first row", ["to 1200"], []],
		["press as the row is reached", ["to 300", "jump 2", "to 1200"], ["R1"]],
		["no fourth press for the late row", ["to 250", "jump 2", "to 490", "jump 2", "to 727", "jump 2", "to 1100", "dir r", "hop", "to 1200"], ["R1"]],
		["walk into the pit after the line", ["to 250", "jump 2", "to 490", "jump 2", "to 727", "jump 2", "to 925", "jump 2", "to 1200"], ["R1", "JumpBack"]],
	],
	"l005_s04": [
		["super jump into the roof spikes", ["to 420", "dir r", "hop", "to 1176"], ["L1"]],
		["super jump in zone 2 out of habit", ["to 476", "dir r", "hop", "to 860", "dir r", "hop", "to 1176"], ["L1"]],
		["walk into the pit", ["to 476", "dir r", "hop", "to 735", "dir r", "hop", "to 1176"], ["L1", "L2", "L3"]],
	],
	"l005_s05": [
		["keep the first key after shaft 1", ["to 320", "dir r", "hop", "press l", "wait 60"], []],
		["expect a flip after shaft 3", ["to 320", "dir r", "hop", "to 510", "dir r", "hop", "to 700", "dir r", "hop", "press r", "wait 60"], []],
	],
}


func _def(id: String) -> StageDef:
	var n := int(id.substr(1, 3))
	var d := WorldRegistry.level_def(n)
	return d.stages[int(id.substr(6, 2)) - 1] if d else null


func _fresh(sd: StageDef) -> Stage:
	for c in world.get_children():
		c.queue_free()
	await frames(2)
	return await add_stage(sd.scene)


func _marked(t: TrapBase) -> bool:
	if t is CollapsingFloor:
		return (t as CollapsingFloor)._vis.cracks
	var m := t.get_node_or_null("MemoryMark") as MemoryMark
	return m != null and m.visible


## R1.3 HINT-01: memory marks are off by policy (GameplayPolicy.memory_marks), so a wrong move
## fires its traps (w[2]) but leaves no mark, even where the old data sets memory_mark.
func test_wrong_moves_die_and_leave_no_memory_marks() -> void:
	runner.timeout_frames = 60 * 30 * WRONG.size() + 60 * 60
	for id in WRONG:
		var sd := _def(id)
		if sd == null or not runner.filter.stage_ok(sd):   # --level / --trap (tests/qa_filter.gd)
			continue
		for w in WRONG[id]:
			var s := await _fresh(sd)
			var bot := SolutionBot.new(get_tree(), s)
			for t in s.traps():
				check(not _marked(t), "%s: %s has no mark before playing" % [id, t.name])
			await bot.run(PackedStringArray(w[1]))
			check(bot.deaths >= 1 and not bot.cleared, "%s: wrong move '%s' dies" % [id, w[0]], {"deaths": bot.deaths, "cleared": bot.cleared})
			await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 180)
			for t in s.traps():
				check(not _marked(t) and not t.remembered, "%s: %s shows no memory mark after '%s' (HINT-01)" % [id, t.name, w[0]])
			for n in w[2]:
				check((s.get_node(n) as TrapBase).trigger_count > 0, "%s: %s fired by the wrong move" % [id, n])
			var bot2 := SolutionBot.new(get_tree(), s)
			var r := await bot2.run(sd.solution)
			check(r.ok, "%s: solution clears after '%s' (marks are visual only)" % [id, w[0]], r)
			s.restart()
			await frames(2)
			for t in s.traps():
				check(not _marked(t), "%s: Restart Stage clears %s" % [id, t.name])


func test_pause_mid_trap_then_solution_clears() -> void:
	runner.timeout_frames = 60 * 30 * WRONG.size() + 60 * 60
	for id in WRONG:
		var sd := _def(id)
		if sd == null or not runner.filter.stage_ok(sd):   # --level / --trap (tests/qa_filter.gd)
			continue
		var s := await _fresh(sd)
		s.process_mode = Node.PROCESS_MODE_PAUSABLE   # like LevelRunner.world_root
		var bot := SolutionBot.new(get_tree(), s)
		var half := sd.solution.slice(0, maxi(1, (sd.solution.size() + 1) / 2))
		# Pause about 0.3 s into the second half, while traps are mid-effect.
		var states_before: Array = []
		var paused_ok := true
		var box := {}
		_run_into(bot, sd.solution, box)
		await frames(int(half.size() * 30))
		for t in s.traps():
			states_before.append([t.state, t.live_tween_count()])
		var p0 := s.player.global_position
		get_tree().paused = true
		await get_tree().create_timer(0.6, true, false, true).timeout
		if s.player.global_position != p0:
			paused_ok = false
		var states_mid: Array = []
		for t in s.traps():
			states_mid.append([t.state, t.live_tween_count()])
		get_tree().paused = false
		check(paused_ok, "%s: player frozen while paused" % id)
		eq(states_mid, states_before, "%s: trap states frozen while paused" % id)
		await until(func() -> bool: return box.has("r"), 60 * 40)
		var r: Dictionary = box.get("r", {"ok": false, "reason": "no result"})
		check(r.ok, "%s: solution still clears after a pause mid-route" % id, r)


func _run_into(bot: SolutionBot, lines: PackedStringArray, box: Dictionary) -> void:
	box["r"] = await bot.run(lines)


func test_hud_rule_catches_a_covered_door() -> void:
	var v := LevelValidator.new()
	# The pre-QA L002 s04 door (135, 48) sat under the level chip; its new spot (240, 48) is clear.
	check(v._under_hud(Rect2(135 - 13, 8, 26, 40)), "old L002 s04 door is flagged under the HUD")
	check(not v._under_hud(Rect2(240 - 13, 8, 26, 40)), "new L002 s04 door is clear of the HUD")
	check(not v._under_hud(Rect2(48 - 9, 63, 18, 33)), "L002 s03 spawn (48, 96) is clear of the HUD")


## Level 005 rule lines (M7 readability fix): colour is never the only cue. Every drawn line has a
## pattern; one colour always uses the same pattern and two colours never share one, across the
## whole level, so the five stages teach one consistent language.
## R2.1 Level 005 (cards 005·1–005·5): every rule line is unmarked and no badge is shown, even after
## deaths (R2.0 user decision). The drawn-line patterns (ControlRule.LineStyle) stay in the engine for a
## stage that opts in with lines_after_deaths ≥ 0; none in World 01 does.
func test_level_005_rule_lines_are_unmarked() -> void:
	var rules := 0
	var lines := 0
	for i in range(1, 6):
		var st: Stage = (load("res://scenes/stages/l005/s%02d.tscn" % i) as PackedScene).instantiate()
		var stack: Array[Node] = [st]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			stack.append_array(n.get_children())
			if n is ControlRule:
				var cr := n as ControlRule
				rules += 1
				lines += cr.toggle_triggers.size() + (1 if cr.trigger_rect.size != Vector2.ZERO else 0)
				eq(cr.line_color.a, 0.0, "L005 s%02d %s: no line colour" % [i, cr.name])
				eq(cr.lines_after_deaths, -1, "L005 s%02d %s: lines never drawn" % [i, cr.name])
				eq(cr.cue_after_deaths, -1, "L005 s%02d %s: badge never shown" % [i, cr.name])
		st.free()
	check(rules >= 9, "all L005 rules found", rules)
	check(lines >= 8, "all L005 rule lines found", lines)


func test_reachability_follows_block_carries() -> void:
	# R3 003·4: the exit ledge is 720 pt across the pit; only the ride carries Nib over there.
	var st: Stage = (load("res://scenes/stages/l003/s04.tscn") as PackedScene).instantiate()
	var g := StageGeometry.from_stage(st)
	var tuning: PlayerTuning = Stage.BASELINE_TUNING
	check(g.carries.size() >= 2, "the ride reports its carry path", g.carries.size())
	check(g.reachable(st.spawn_point, g.exits[0], tuning), "exit reachable by riding the block")
	g.carries.clear()
	check(not g.reachable(st.spawn_point, g.exits[0], tuning), "without the carry the exit ledge is out of reach")
	st.free()
