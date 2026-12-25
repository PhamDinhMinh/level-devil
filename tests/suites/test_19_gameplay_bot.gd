extends TestSuite
## Phase 4.0 gameplay validation (docs/GAMEPLAY_VALIDATION_GUIDE.md). Data-driven: every stage of
## every level in data/levels that has a StageDef.solution is checked, so new levels are covered
## by adding data, not code. Real input only (SolutionBot presses InputMap actions).

const LEVELS_DIR := "res://data/levels"
const WINDOW_STEP := 3.0          ## pt between probed take-off points
const WINDOW_SPAN := 36.0         ## probe ±36 pt around each scripted take-off
const MIN_WINDOW_FRAMES := 6
## R3 tier floors (DIFFICULTY_SYSTEM.md, R2.1 gate): the narrowest timing window per tier.
const R3_TIER_FLOOR_F := {1: 8, 2: 8, 3: 8, 4: 7, 5: 6, 6: 5, 7: 5}


func _levels() -> Array[LevelDef]:
	var out: Array[LevelDef] = []
	var files := Array(DirAccess.get_files_at(LEVELS_DIR)).map(func(f: String) -> String: return f.trim_suffix(".remap"))
	files.sort()
	for f in files:
		if f.ends_with(".tres"):
			var d := load(LEVELS_DIR.path_join(f)) as LevelDef
			if d and runner.filter.level_ok(d.number):   # --world / --level / --batch (tests/qa_filter.gd)
				out.append(d)
	return out


func _stages_with_solution() -> Array[StageDef]:
	var out: Array[StageDef] = []
	for d in _levels():
		for sd in d.stages:
			if sd and not sd.solution.is_empty() and runner.filter.stage_ok(sd):
				out.append(sd)
	return out


func _fresh(sd: StageDef) -> Array:
	for c in world.get_children():
		c.queue_free()
	await frames(2)
	var s := await add_stage(sd.scene)
	return [s, SolutionBot.new(get_tree(), s)]


func _exit_x(s: Stage) -> float:
	var g := StageGeometry.from_stage(s)
	return g.exits[0].x if g.exits.size() > 0 else 795.0


func _wait_control(s: Stage) -> bool:
	return await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 180) >= 0


## Per-test frame budget that grows with the stages: `clears` stage clears (≈ 30 s each, or as long as a long stage may take).
func _budget(clears: int) -> void:
	var secs := 0.0
	for sd in _stages_with_solution():
		secs += maxf(30.0, sd.par_time_s * 1.25)
	runner.timeout_frames = int(60 * clears * secs) + 60 * 60


func test_solution_scripts_parse() -> void:
	var n := 0
	for sd in _stages_with_solution():
		var errs := SolutionBot.check_syntax(sd.solution)
		eq(errs.size(), 0, "%s solution parses %s" % [sd.id, errs])
		n += 1
	check(n >= (5 if not runner.filter.active() else 1), "Level 001 stages carry solutions (any selected stage with --level / --stage)", n)
	eq(SolutionBot.check_syntax(PackedStringArray(["to x", "fly 3", "dir up"])).size(), 3, "bad commands rejected")
	eq(SolutionBot.check_syntax(PackedStringArray(["aim 420", "launched"])).size(), 0, "aim X is a command (steer onto a seen spring)")
	eq(SolutionBot.check_syntax(PackedStringArray(["aim"])).size(), 1, "aim needs a number")
	eq(SolutionBot.check_syntax(PackedStringArray(["stay 648 600", "stay 648"])).size(), 1, "stay needs a place and a time")


func test_intended_solution_clears_every_stage() -> void:
	_budget(2)
	for sd in _stages_with_solution():
		var pair := await _fresh(sd)
		var s: Stage = pair[0]
		var r: Dictionary = await (pair[1] as SolutionBot).run(sd.solution)
		check(r.ok, "%s: intended solution clears without dying" % sd.id, r)
		var secs: float = r.frames / FPS
		metric("%s_clear_s" % sd.id, snappedf(secs, 0.01))
		if sd.par_time_s > 0.0:
			check(secs <= sd.par_time_s * 1.25, "%s: bot clear %.2f s within par %.1f s (+25 %%)" % [sd.id, secs, sd.par_time_s])


func test_naive_player_gets_trolled() -> void:
	_budget(2)
	for sd in _stages_with_solution():
		if not sd.naive_dies:
			continue
		var pair := await _fresh(sd)
		var s: Stage = pair[0]
		var r: Dictionary = await (pair[1] as SolutionBot).run_naive(_exit_x(s))
		check(r.died and not r.cleared, "%s: holding run toward the exit dies (troll works)" % sd.id, r)


func test_death_resets_traps_then_solution_clears() -> void:
	_budget(2)
	for sd in _stages_with_solution():
		var pair := await _fresh(sd)
		var s: Stage = pair[0]
		var bot: SolutionBot = pair[1]
		# A stage that a naive run clears by design (L001 s04: the troll is stopping) gets 1 s of
		# running instead, so the forced death lands while its traps are active.
		await bot.run_naive(_exit_x(s), 600 if sd.naive_dies else 60)
		if bot.deaths == 0:
			# Stage without a naive death (e.g. moving exit): force one at a trap-active moment.
			s.player.die(&"test")
		check(await _wait_control(s), "%s: control returns after the death" % sd.id)
		for t in s.traps():
			eq(t.state, TrapBase.State.BEFORE, "%s: %s reset after death" % [sd.id, t.trap_id])
			eq(t.live_tween_count(), 0, "%s: %s has no tween left" % [sd.id, t.trap_id])
		if sd.solution.has("life"):      # Batch 20: a stage of several lives; the forced death is one too many, so it begins from a Restart
			bot.release_all()
			s.restart()
			await _wait_control(s)
		var bot2 := SolutionBot.new(get_tree(), s)
		var r := await bot2.run(sd.solution)
		check(r.ok, "%s: solution clears after a death (traps fully reset)" % sd.id, r)


func test_restart_mid_route_then_solution_clears() -> void:
	_budget(2)
	for sd in _stages_with_solution():
		var pair := await _fresh(sd)
		var s: Stage = pair[0]
		var half := sd.solution.slice(0, maxi(1, sd.solution.size() / 2))
		await (pair[1] as SolutionBot).run(half)
		s.restart()
		await frames(3)
		for t in s.traps():
			eq(t.state, TrapBase.State.BEFORE, "%s: %s BEFORE after mid-route restart" % [sd.id, t.trap_id])
		var bot2 := SolutionBot.new(get_tree(), s)
		var r := await bot2.run(sd.solution)
		check(r.ok, "%s: solution clears after a mid-route restart" % sd.id, r)


## Phase 4.2.1 M1: the wrong routes kept in each stage spec ("wrong", qa/levels/lNNN.json) must die,
## fire the traps they name, and leave the stage fully reset (the solution clears right after).
## Batch 01 keeps its own table in suite 21; from Level 006 every stage carries at least one route
## (tools/levels/build_batch01.py --check enforces it).
func test_spec_wrong_routes_die() -> void:
	var n := 0
	var secs := 0
	for sd in _stages_with_solution():
		var k := QaSpec.wrong_routes(String(sd.id)).size()
		n += k
		secs += k * maxi(45, sd.solution.size())
	if n == 0:
		skip("no spec wrong routes in the selected levels (Batch 01 keeps its table in suite 21)")
		return
	# Hang guard only: each route plus the solution replayed after it. 45 s per route since Batch 03
	# (014·5 replays a 27 s ride-the-plates solution after each of its 7 routes); one second per command where that is
	# more (Level 030: 33 s there and back, and routes that die near its end).
	runner.timeout_frames = 60 * secs + 60 * 60
	for sd in _stages_with_solution():
		for w: Dictionary in QaSpec.wrong_routes(String(sd.id)):
			var pair := await _fresh(sd)
			var s: Stage = pair[0]
			var bot: SolutionBot = pair[1]
			if w.get("ends", "dies") == "falls":      # Batch 16: a mistake there costs height, not a life
				var top := [INF]
				var see := func() -> void: top[0] = minf(top[0], s.player.global_position.y)
				get_tree().physics_frame.connect(see)
				await bot.run(PackedStringArray(w.route))
				get_tree().physics_frame.disconnect(see)
				check(bot.deaths == 0 and not bot.cleared and s.player.global_position.y > top[0] + 90.0,
					"%s: wrong route '%s' falls back" % [sd.id, w.label], {"top": top[0], "now": s.player.global_position.y, "deaths": bot.deaths, "cleared": bot.cleared})
			elif w.get("ends", "dies") == "after":      # Batch 20 (Level 049): the life after a naive death, no Restart: the ghost of that death is in the room
				await bot.run_naive(_exit_x(s), 600)
				check(bot.deaths >= 1, "%s: '%s': the naive run before it dies" % [sd.id, w.label])
				check(await _wait_control(s), "%s: '%s': control returns after the naive death" % [sd.id, w.label])
				bot = SolutionBot.new(get_tree(), s)
				await bot.run(PackedStringArray(w.route))
				check(bot.deaths >= 1 and not bot.cleared, "%s: wrong route '%s' dies in the life after a death" % [sd.id, w.label],
					{"deaths": bot.deaths, "cleared": bot.cleared})
			else:
				await bot.run(PackedStringArray(w.route))
				check(bot.deaths >= 1 and not bot.cleared, "%s: wrong route '%s' dies" % [sd.id, w.label],
					{"deaths": bot.deaths, "cleared": bot.cleared})
			for t: String in w.get("fires", []):
				check((s.get_node(t) as TrapBase).trigger_count > 0, "%s: '%s' fires %s" % [sd.id, w.label, t])
			check(await _wait_control(s), "%s: control returns after '%s'" % [sd.id, w.label])
			# a route may end with a direction held through the respawn: start the solution from a clean
			# Restart, as a player would (death resets are covered by test_death_resets_traps_…)
			bot.release_all()
			s.restart()
			await _wait_control(s)
			# a route of a later part of a long stage starts at a flag ("from NAME"): so does the way on from there
			var flag := String(w.route[0]).get_slice(" ", 1) if String(w.route[0]).begins_with("from ") else ""
			var rest := sd.solution
			if flag != "":
				rest = rest.slice(rest.find("flag " + flag))
				rest[0] = "from " + flag
			var p := _part_of(sd, sd.solution.size() - rest.size() + 1)
			if p.y < sd.solution.size() - 1:
				rest = _stopping(sd.solution.slice(p.x, p.y + 1))
				if flag != "":
					rest[0] = "from " + flag
			var again := SolutionBot.new(get_tree(), s)
			var r := await again.run(rest)
			check(r.ok or (p.y < sd.solution.size() - 1 and r.failed_at < 0 and again.deaths == 0), "%s: solution clears after '%s' (full reset)" % [sd.id, w.label], r)
	metric("spec_wrong_routes", n)


## Timing window: each scripted take-off (a `to X` right before a hop/jump) is moved ±36 pt in
## 3 pt steps; the contiguous range around the scripted X that still clears is the window.
## Nib's run speed at take-off i: a stage may have slowed him by then (016·5: 62 pt/s after four bumps), and the same
## distance then lasts longer. Never above the tuning speed (but for a stage whose speed follows a Beat).
func _takeoff_speed(sd: StageDef, i: int, run_speed: float) -> float:
	var pair := await _fresh(sd)
	var s: Stage = pair[0]
	var beats := s.traps().any(func(t: TrapBase) -> bool: return t is ControlRule and not (t as ControlRule).beat_speeds.is_empty())
	if not beats and not s.traps().any(func(t: TrapBase) -> bool: return t is ControlRule and ((t as ControlRule).fire_run_speed > 0.0 or (t as ControlRule).cell_hop)):
		return run_speed
	await (pair[1] as SolutionBot).run(sd.solution.slice(0, i + 1))
	var v := s.player.rule_run_speed
	if beats and v > 0.0:
		return v      # 027·2: the fast beat is faster than the tuning's run, so the same distance lasts shorter
	return minf(run_speed, v) if v > 0.0 else run_speed


## A stage with flags (Level 030) is played in parts: a take-off is good when he gets to the next flag from the last one, so every part is
## tried from its own flag. Returns the first command of the part command i is in, and the command that waits for the next flag (or the end).
func _part_of(sd: StageDef, i: int) -> Vector2i:
	var from := 0
	for k in sd.solution.size():
		if not sd.solution[k].begins_with("flag "):
			continue
		if k >= i:
			return Vector2i(from, k)
		from = k
	return Vector2i(from, sd.solution.size() - 1)


## --share=K/N: this process takes only every N-th take-off, from the K-th on (0-based). Level 030 is one stage of 106 s, so
## tools/qa_scope.py splits its sweep between processes; together they try every take-off.
func _share() -> Vector2i:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--share="):
			var p := a.trim_prefix("--share=").split("/")
			return Vector2i(int(p[0]), int(p[1]))
	return Vector2i(0, 1)


## A part that ends at a flag: he stands still there, or he would run on into the next part.
func _stopping(lines: PackedStringArray) -> PackedStringArray:
	if lines[-1].begins_with("flag "):
		lines.append("dir 0")
	return lines


## Plays the solution with command i moved by dx, or only the part of the stage that command is in.
func _try(sd: StageDef, i: int, dx: float) -> bool:
	var bot: SolutionBot = (await _fresh(sd))[1]
	var p := _part_of(sd, i)
	var lines := _stopping(sd.solution.slice(p.x, p.y + 1))
	if p.x > 0:
		lines[0] = "from " + lines[0].get_slice(" ", 1)
	var r := await bot.run(lines, {i - p.x: dx})
	return r.ok or (p.y < sd.solution.size() - 1 and r.failed_at < 0 and bot.deaths == 0)


func test_timing_windows_and_difficulty_estimate() -> void:
	if "--mode=realtime" in OS.get_cmdline_user_args():   # tools/run_tests.sh --realtime passes --mode=realtime
		# Deterministic only in fixed step; in real time it would take ~45 min of game time.
		metric("timing_windows", "skipped in --realtime (measured in the fixed-step run)")
		skip("deterministic only in fixed step; measured in the fixed-step run")
		return
	var share := _share()
	_budget(200)   # tries every take-off: many runs per stage (027·4: 9 take-offs on a 23 s route)
	for sd in _stages_with_solution():
		# R3 stages run on P-S2: windows in frames use the stage's own run speed
		var run_speed: float = ((await _fresh(sd))[0] as Stage).player.tuning.run_speed
		var cmds := SolutionBot.parse(sd.solution)
		var narrowest := 9999
		var nth := -1
		for i in cmds.size() - 1:
			# R3 solutions keep running through a take-off with "to X | dir r | hop"
			var through: bool = i + 2 < cmds.size() and cmds[i + 1].op == "dir" and cmds[i + 2].op in ["hop", "jump"]
			if cmds[i].op != "to" or not (cmds[i + 1].op in ["hop", "jump"] or through):
				continue
			if cmds.slice(i).any(func(c: Dictionary) -> bool: return c.op == "life"):
				continue      # Batch 20: only the last life has to be exact; the ones before it are there to die
			nth += 1
			if nth % share.y != share.x:
				continue
			var lo := 0.0
			var hi := 0.0
			for dir in [-1, 1]:
				var d := WINDOW_STEP
				while d <= WINDOW_SPAN:
					if not await _try(sd, i, d * dir):
						break
					if dir < 0:
						lo = d
					else:
						hi = d
					d += WINDOW_STEP
			var width_pt := lo + hi + WINDOW_STEP
			var frames_w := int(floor(width_pt / await _takeoff_speed(sd, i, run_speed) * FPS))
			narrowest = mini(narrowest, frames_w)
			metric("%s_takeoff%d_window_f" % [sd.id, i], frames_w)
		if narrowest == 9999:
			narrowest = -1
		else:
			check(narrowest >= MIN_WINDOW_FRAMES, "%s: narrowest take-off window %d f ≥ %d f" % [sd.id, narrowest, MIN_WINDOW_FRAMES])
		var pair2 := await _fresh(sd)
		var ids: Array = []
		for t in (pair2[0] as Stage).traps():
			if t.can_hurt():
				ids.append(TrapCatalog.id_of(t))
		var est := DifficultyEstimator.estimate(sd, ids, narrowest,
			DifficultyEstimator.chained_threats((pair2[0] as Stage).traps(), (pair2[0] as Stage).baseline_physics),
			DifficultyEstimator.control_changes((pair2[0] as Stage).traps()),
			# the R2.1 tier table (player-reading triggers) applies to R3 stages only
			DifficultyEstimator.reads_player((pair2[0] as Stage).traps()) if (pair2[0] as Stage).baseline_physics else 0,
			DifficultyEstimator.pursuers((pair2[0] as Stage).traps()) if (pair2[0] as Stage).baseline_physics else 0)
		metric("%s_difficulty" % sd.id, "declared D%d, estimate D%d %s" % [sd.difficulty, est.tier, est.why])
		if (pair2[0] as Stage).baseline_physics:
			# R3 stages: the additive estimator (calibrated on the Phase 4.1 stages) over-counts designs
			# that layer several features; their tier comes from the R2.1 tier table, so allow 2 tiers
			# and check the hard rule instead: every measured window meets the tier floor.
			# Batch 16: a stage in which nothing can hurt is paid for in height; the estimator counts dangerous traps only and
			# has nothing to go by there, so its figure stays a metric (the window floor below still holds).
			if (pair2[0] as Stage).traps().any(func(t: Node) -> bool: return (t as TrapBase).can_hurt()):
				check(absi(est.tier - sd.difficulty) <= 2, "%s: declared D%d within 2 tiers of estimate D%d (R3)" % [sd.id, sd.difficulty, est.tier], est.why)
			if narrowest >= 0:
				var floor_f: int = R3_TIER_FLOOR_F.get(sd.difficulty, 5)
				check(narrowest >= floor_f, "%s: narrowest window %d f meets the D%d floor %d f" % [sd.id, narrowest, sd.difficulty, floor_f])
		else:
			check(absi(est.tier - sd.difficulty) <= 1, "%s: declared D%d within 1 tier of estimate D%d" % [sd.id, sd.difficulty, est.tier], est.why)


## Batch 05: a level of an unreleased world is not playable in the game; only the QA replay's override opens it.
func test_unreleased_world_needs_the_qa_override() -> void:
	var n := 21
	if WorldRegistry.level_def(n) == null or WorldRegistry.is_released(n) and not WorldRegistry.allow_unreleased:
		return
	SaveService.reset_progress()
	for k in range(1, n):
		SaveService.complete_stage(k, 5, 5, 1000)
	check(not WorldRegistry.is_playable(n), "l021 (World 02, unreleased) is not playable in the game")
	WorldRegistry.allow_unreleased = true
	check(WorldRegistry.is_playable(n), "the QA replay override makes l021 playable")
	WorldRegistry.allow_unreleased = false
	check(not WorldRegistry.is_playable(n), "the override is off again")
	SaveService.reset_progress()


func test_level_runner_chains_saves_and_resumes() -> void:
	_budget(2)
	for d in _levels():
		if d.stages.any(func(sd: StageDef) -> bool: return sd.solution.is_empty()):
			continue
		# Batch 05: a level of a world that is not released yet (Level 021+, World 02, Design Gate draft) shows
		# Coming Soon in the runner by design; its stages are played directly by the other tests of this suite.
		if not WorldRegistry.is_released(d.number):
			continue
		SaveService.reset_progress()
		for k in range(1, d.number):
			SaveService.complete_stage(k, 5, 5, 1000)    # unlock up to this level
		var r := await add_runner(d.number)
		var cut := mini(2, d.stage_count() - 1)
		for i in range(1, cut + 1):
			check(await _run_runner_stage(r, i, d.stages[i - 1]), "l%03d s%02d cleared through the runner" % [d.number, i])
		await until(func() -> bool: return r.stage_index == cut + 1 and not r.transitioning, 240)
		r.queue_free()
		await frames(3)
		eq(SaveService.resume_stage(d.number, d.stage_count()), cut + 1, "l%03d resumes at stage %d" % [d.number, cut + 1])
		var r2 := await add_runner(d.number)
		eq(r2.stage_index, cut + 1, "a new runner starts at the saved stage")
		for i in range(cut + 1, d.stage_count() + 1):
			check(await _run_runner_stage(r2, i, d.stages[i - 1]), "l%03d s%02d cleared after resume" % [d.number, i])
		await until(func() -> bool: return r2.level_done, 240)
		check(r2.level_done and SaveService.is_completed(d.number), "l%03d completed and saved" % d.number)
		r2.queue_free()
		await frames(3)


func _run_runner_stage(r: LevelRunner, i: int, sd: StageDef) -> bool:
	if await until(func() -> bool: return r.stage_index == i and r.stage != null and not r.transitioning and r.stage.player.is_active() and r.stage.player.input_enabled, 300) < 0:
		return false
	var bot := SolutionBot.new(get_tree(), r.stage)
	var res := await bot.run(sd.solution)
	return res.ok


func test_templates_are_playable() -> void:
	var cases := {
		"t_corridor": ["to 520", "hop", "to 795"],
		"t_two_tier": ["to 420", "hop", "hop", "to 795"],
		"t_gauntlet": ["to 300", "hop", "to 470", "jump 4", "grounded", "to 590", "hop", "to 795"],
	}
	for t in cases:
		var sd := StageDef.new()
		sd.id = StringName(t)
		sd.scene = "res://scenes/stages/_templates/%s.tscn" % t
		var pair := await _fresh(sd)
		var r: Dictionary = await (pair[1] as SolutionBot).run(PackedStringArray(cases[t]))
		check(r.ok, "template %s has a working solution" % t, r)
		var pair2 := await _fresh(sd)
		var n: Dictionary = await (pair2[1] as SolutionBot).run_naive(_exit_x(pair2[0]))
		if t == "t_two_tier":
			# Puzzle template: the ledge wall stops a naive run; the troll is the blink timing.
			check(not n.cleared, "template %s cannot be cleared by holding run" % t, n)
		else:
			check(n.died, "template %s trolls a naive run" % t, n)


## Batch 20 (spec key "lives"): a route of several lives in one visit. The deaths before a `life` line are meant, any other one ends the run.
func test_bot_plays_several_lives_in_order() -> void:
	eq(SolutionBot.check_syntax(PackedStringArray(["life", "life 2"])).size(), 1, "life takes nothing")
	var s := await flat_stage([Rect2(0, 288, 400, 96), Rect2(480, 288, 360, 96)] as Array[Rect2])
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray("dir r|to 2000|hop|life|dir r|to 300|dir l|wait 5|dir r|to 2000|life|to 200|dir 0".split("|")))
	eq(bot.spent, 2, "two lives were meant to end")
	eq(bot.deaths, 0, "and no other one did")
	eq(int(r.failed_at), -1, "every line of the last life was played")
	check(s.player.global_position.x >= 200.0 and s.player.global_position.x < 400.0, "it ends where the last life's lines end", s.player.global_position)
	eq(s.deaths, 2, "the stage has counted both deaths")
	s = await flat_stage([Rect2(0, 288, 400, 96), Rect2(480, 288, 360, 96)] as Array[Rect2])
	bot = SolutionBot.new(get_tree(), s)
	r = await bot.run(PackedStringArray("dir r|to 2000|life|dir r|to 2000|to 100".split("|")))
	check(r.died and not r.ok and bot.deaths == 1 and int(r.failed_at) == 4, "a death in the last life is a death", r)


func test_bot_never_hangs_on_a_broken_route() -> void:
	var s := await flat_stage([Rect2(0, 288, 840, 96)] as Array[Rect2])
	var bot := SolutionBot.new(get_tree(), s)
	var f0 := Engine.get_physics_frames()
	var r := await bot.run(PackedStringArray(["to 2000"]))
	check(not r.ok and String(r.reason).begins_with("timeout"), "unreachable target ends as a timeout", r)
	check(Engine.get_physics_frames() - f0 <= SolutionBot.MAX_TO_FRAMES + 130, "bounded run time (no softlock in the validator)")


## Object count once the audio thread has caught up. Every Audio.play makes an AudioStreamPlayback that the
## audio server frees on its own, wall-clock thread; a fixed-step run plays faster than real time, so a
## sound-heavy route (012's flight: one "jump" per flap) leaves a few dozen playbacks pending for ≈ 0.5 s.
## Waits (wall clock, ≤ 2 s) until the count holds still over 100 ms; a real leak never goes away.
func _settled_object_count() -> int:
	var n := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	for i in 20:
		OS.delay_msec(100)
		await frames(1)
		var m := int(Performance.get_monitor(Performance.OBJECT_COUNT))
		if m == n:
			break
		n = m
	return n


func test_soak_solutions_repeat_without_growth() -> void:
	var sds := _stages_with_solution()
	if sds.is_empty():
		check(false, "no solutions to soak")
		return
	# Up to ~30 s of play per stage clear (the finale with its tide wait is ~17 s).
	_budget(4)
	var nodes0 := 0
	var objs: Array[int] = []
	for rep in 4:
		for sd in sds:
			var pair := await _fresh(sd)
			var r: Dictionary = await (pair[1] as SolutionBot).run(sd.solution)
			check(r.ok, "soak rep %d %s clears" % [rep, sd.id])
		for c in world.get_children():
			c.queue_free()
		await frames(4)
		objs.append(await _settled_object_count())
		if rep == 0:
			nodes0 = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var nodes1 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	metric("soak_objects", objs)
	check(absi(nodes1 - nodes0) <= 4, "node count flat across soak reps", "%d → %d" % [nodes0, nodes1])
	check(objs[objs.size() - 1] - objs[1] <= 50, "object count flat after warm-up", objs)
