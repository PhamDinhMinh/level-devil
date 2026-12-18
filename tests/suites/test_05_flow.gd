extends TestSuite
## Level flow through the real LevelRunner: 5 stages → Level Complete, saving, resume,
## first empty level unlocked-but-not-loaded (Coming Soon guard), pause, focus loss, input release.

func _play_through(r: LevelRunner, from_stage: int) -> Dictionary:
	var res := {"completed": false, "loaded": [], "deaths": 0}
	r.level_completed.connect(func(_n: int) -> void: res.completed = true)
	r.stage_loaded.connect(func(st: Stage) -> void: res.loaded.append(st.stage_id))
	for i in range(from_stage, 6):
		var s := r.stage
		check(s != null and r.stage_index == i, "stage %d loaded" % i, r.stage_index)
		var deaths0 := SaveService.deaths(1)
		await route(i, s.player)
		var ok := await until(func() -> bool:
			return (i < 5 and r.stage_index == i + 1 and not r.transitioning) or (i == 5 and res.completed), 240)
		check(ok >= 0, "stage %d → next" % i)
		res.deaths += SaveService.deaths(1) - deaths0
		if ok < 0:
			break
	return res


func test_full_level_001_playthrough() -> void:
	var r := await add_runner(1, 0)
	eq(r.stage_index, 1, "fresh save starts at stage 1")
	var res := await _play_through(r, 1)
	check(res.completed, "Level Complete reached after stage 5")
	eq(res.deaths, 0, "full run with zero deaths")
	eq(res.loaded, [&"l001_s02", &"l001_s03", &"l001_s04", &"l001_s05"], "stages loaded in order")
	check(r._overlay is LevelComplete, "Level Complete overlay shown")
	check(SaveService.is_completed(1), "Level 001 marked completed")
	eq(SaveService.stages_done(1), 5, "5/5 stages saved")
	check(SaveService.is_unlocked(2), "Level 002 unlocked")
	check(WorldRegistry.is_playable(2), "…and playable (Batch 1 content)")
	eq(int(SaveService.data.current_level), 2, "current level advanced to 2")
	check(int(SaveService.data.levels["1"].best_time_ms) > 0, "best time recorded")
	# Persisted on disk, not just in memory.
	var on_disk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveService.path))
	eq(on_disk.levels["1"].completed, true, "completion is on disk")


func test_coming_soon_guard_first_empty_level() -> void:
	# Even with every earlier level completed (guard unlocked) nothing is loaded for the guard.
	var g := guard_level()
	complete_levels_before(g)
	var st := WorldRegistry.status(g)
	# World 01 is complete from Level 020 on, so the first empty level may be in a world that is not released yet.
	eq(st, {"exists": true, "released": WorldRegistry.is_released(g), "has_content": false, "unlocked": true, "completed": false, "playable": false},
		"Level %03d status: unlocked, no content" % g)
	eq(WorldRegistry.level_def(g), null, "no LevelDef for the guard level")
	var shown := [0]
	Game.pending_level = g
	Game.pending_stage = 0
	var r: LevelRunner = (load("res://scenes/level/level_runner.tscn") as PackedScene).instantiate()
	r.coming_soon_shown.connect(func(_n: int) -> void: shown[0] += 1)
	world.add_child(r)
	await frames(3)
	eq(shown[0], 1, "Coming Soon shown")
	eq(r.stage, null, "no stage instantiated")
	eq(r.world_root.get_child_count(), 0, "world is empty")
	check(r._overlay is ComingSoon, "Coming Soon overlay")
	check(not r.hud.visible, "gameplay HUD hidden")


func test_unreleased_and_out_of_range_levels_guarded() -> void:
	for n in [21, 150, 200, 201, 0, -3]:
		check(not WorldRegistry.is_playable(n), "level %d not playable" % n)
	eq(WorldRegistry.total_levels(), 200, "200 levels from 10 WorldDefs (data-driven)")
	check(not WorldRegistry.is_released(21), "world 02 unreleased")
	var src := FileAccess.get_file_as_string("res://autoload/world_registry.gd")
	check(not "200" in src, "no hardcoded level count in WorldRegistry")


func test_resume_from_save() -> void:
	SaveService.complete_stage(1, 1, 5)
	SaveService.complete_stage(1, 2, 5)
	# Simulate app restart: reload from disk.
	SaveService.load_save(SaveService.path)
	eq(SaveService.stages_done(1), 2, "progress survives reload")
	var r := await add_runner(1, 0)
	eq(r.stage_index, 3, "resumes at stage 3")
	eq(r.hud.pips.done, 2, "HUD pips show 2 done")


func test_death_resets_only_current_stage() -> void:
	var r := await add_runner(1, 2)
	var res := await _play_through_one(r, 2)
	eq(r.stage_index, 3, "on stage 3 after clearing 2")
	await run_to(r.stage.player, 320)
	hold_dir(0)
	await until(func() -> bool: return r.stage.player.is_active(), 120)
	eq(r.stage_index, 3, "death keeps the player on stage 3")
	eq(SaveService.stages_done(1), 2, "stage 2 stays done")


func _play_through_one(r: LevelRunner, i: int) -> bool:
	await route(i, r.stage.player)
	return await until(func() -> bool: return r.stage_index == i + 1 and not r.transitioning, 240) >= 0


func test_transition_timing() -> void:
	var r := await add_runner(1, 1)
	await route(1, r.stage.player)
	var f := await until(func() -> bool: return r.transitioning, 60)
	var t := await until(func() -> bool: return not r.transitioning, 120)
	check(f >= 0 and t >= 0, "stage transition runs")
	check(t / FPS <= 1.0, "transition ≤ 1.0 s", "%.2f s" % (t / FPS))
	metric("transition_s", snappedf(t / FPS, 0.01))
	check(r.stage.player.is_active(), "control on the next stage")


func test_pause_resume_and_input_release() -> void:
	var r := await add_runner(1, 1)
	var p := r.stage.player
	hold_dir(1)
	press("jump")
	await frames(10)
	r.pause()
	check(get_tree().paused, "tree paused")
	check(r._overlay is PauseMenu, "pause menu shown")
	check(not Input.is_action_pressed("move_right") and not Input.is_action_pressed("jump"), "inputs released on pause")
	var x := p.global_position.x
	await get_tree().process_frame
	await get_tree().process_frame
	eq(p.global_position.x, x, "player frozen while paused")
	r.resume()
	check(not get_tree().paused, "resumed")
	await frames(10)
	eq(p.velocity.x, 0.0, "no stuck input after resume: player comes to rest")
	# The stage's own physics (R3: Level 001 is on P-S2, 244 pt/s with a 0.09 s stop ≈ 11 pt).
	var slide := p.tuning.run_speed * p.tuning.decel_time / 2.0 + 1.0
	check(p.global_position.x - x <= slide, "only the normal decel slide (≤ %.0f pt)" % slide, p.global_position.x - x)


func test_pause_action_toggles() -> void:
	var r := await add_runner(1, 1)
	send_action("pause", true)
	await get_tree().process_frame
	send_action("pause", false)
	await get_tree().process_frame
	check(get_tree().paused, "pause action pauses")
	send_action("pause", true)
	await get_tree().process_frame
	send_action("pause", false)
	await get_tree().process_frame
	check(not get_tree().paused, "pause action again resumes")


func test_focus_loss_pauses_and_releases() -> void:
	var r := await add_runner(1, 1)
	hold_dir(1)
	await frames(5)
	Game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await get_tree().process_frame
	check(get_tree().paused, "focus loss auto-pauses")
	check(not Input.is_action_pressed("move_right"), "held input released on focus loss")
	r.resume()


func test_inputs_released_on_stage_change() -> void:
	var r := await add_runner(1, 1)
	await route(1, r.stage.player)
	hold_dir(1)   # keep holding through the transition
	await until(func() -> bool: return r.stage_index == 2, 120)
	check(not Input.is_action_pressed("move_right"), "inputs released when the next stage loads")


func test_restart_action() -> void:
	var r := await add_runner(1, 1)
	await run_to(r.stage.player, 200)
	hold_dir(0)
	send_action("restart", true)
	await get_tree().process_frame
	send_action("restart", false)
	await frames(2)
	check(r.stage.player.global_position.distance_to(r.stage.spawn_point) < 0.5, "restart action → spawn")


func test_android_back_toggles_pause() -> void:
	var r := await add_runner(1, 1)
	r.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().process_frame
	check(get_tree().paused and r._overlay is PauseMenu, "back request opens the pause menu")
	r.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().process_frame
	check(not get_tree().paused, "second back request resumes")
