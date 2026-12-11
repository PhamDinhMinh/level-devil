extends TestSuite
## Death → respawn pipeline: counted once, stage reset, back at spawn without reloading,
## control in ≤ 0.65 s, accessibility toggles, Auto Retry OFF, 100-death stress without leaks.

const MAX_CONTROL_S := 0.65


func _die_on_spikes(s: Stage) -> void:
	await run_to(s.player, 320)
	hold_dir(0)


func test_death_counted_once_and_respawn() -> void:
	var r := await add_runner(1, 3)
	var s := r.stage
	var deaths0 := SaveService.deaths(1)
	var died := [0]
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] += 1)
	await run_to(s.player, 320)
	hold_dir(0)
	# Re-entrant deaths in the same frame (hazard + fall + extra call) are ignored.
	s.player.die(&"extra")
	s.player.die(&"hazard")
	await frames(1)
	eq(died[0], 1, "player_died emitted exactly once")
	eq(SaveService.deaths(1), deaths0 + 1, "death counter +1 exactly")
	eq(r.hud.deaths_label.text, str(deaths0 + 1), "HUD death counter updated")
	var stage_before := s
	var back := await until(func() -> bool: return s.player.is_active(), 120)
	check(back >= 0, "control returns")
	eq(s.player.global_position, s.spawn_point, "respawned at the stage spawn")
	check(r.stage == stage_before and is_instance_valid(stage_before), "stage not reloaded (same instance)")
	eq(r.stage_index, 3, "still on the same stage")
	var frames_ms := s.respawn_frames[0] * 1000.0 / FPS
	check(frames_ms <= MAX_CONTROL_S * 1000.0, "control back ≤ 0.65 s (game time)", "%.0f ms" % frames_ms)
	metric("respawn_game_ms", frames_ms)
	eq(SaveService.write_count, 0, "a death does not write the save file")


func test_death_resets_traps() -> void:
	var s := await add_stage(proto_path(3))   # trap behaviour fixture (prototype S03)
	var hs: HiddenSpikes = s.get_node("HiddenSpikes")
	await run_to(s.player, 262)
	await jump(8)
	await wait_grounded(s.player)
	await run_to(s.player, 470)
	await until(func() -> bool: return s.player.is_active(), 120)
	eq(hs.state, TrapBase.State.BEFORE, "hidden spikes reset after death")
	check(not hs.is_raised(), "spikes lowered at respawn")
	eq(hs.live_tween_count(), 0, "no tweens survive the respawn")


func test_effects_toggles() -> void:
	var s := await add_stage(proto_path(3))   # fixture: visible spikes at x 288 (a quick hazard death)
	Settings.set_value("gameplay/flash_effects", false, false)
	Settings.set_value("gameplay/screen_shake", false, false)
	await run_to(s.player, 320)
	hold_dir(0)
	await frames(1)
	check(s.player.sprite.modulate != Color.WHITE, "flash OFF → tint instead of white flash")
	await frames(6)
	eq(s.camera.offset, Vector2.ZERO, "screen shake OFF → camera never moves")
	await until(func() -> bool: return s.player.is_active(), 120)
	Settings.set_value("gameplay/flash_effects", true, false)
	Settings.set_value("gameplay/screen_shake", true, false)
	await run_to(s.player, 320)
	hold_dir(0)
	await frames(1)
	eq(s.player.sprite.animation, &"flash", "flash ON → white flash frame")
	var moved := await until(func() -> bool: return s.camera.offset != Vector2.ZERO, 10)
	check(moved >= 0, "screen shake ON → camera shakes")
	await until(func() -> bool: return s.player.is_active(), 120)
	eq(s.camera.offset, Vector2.ZERO, "shake ends")
	Settings.set_value("gameplay/reduced_motion", true, false)
	await run_to(s.player, 320)
	hold_dir(0)
	var moved2 := await until(func() -> bool: return s.camera.offset != Vector2.ZERO, 20)
	eq(moved2, -1, "Reduced Motion forces screen shake off")
	await until(func() -> bool: return s.player.is_active(), 120)


func test_auto_retry_off_waits_for_input() -> void:
	Settings.set_value("gameplay/auto_retry", false, false)
	var r := await add_runner(1, 3)
	var s := r.stage
	await run_to(s.player, 200)      # new S03: walking left ends in the slid pit (240–312)
	hold_dir(0)
	await seconds(1.5)
	check(not s.player.is_active() and s.waiting_for_retry, "Auto Retry OFF: waits on the death screen")
	check(r.hud.retry_label.visible, "retry hint shown")
	send_action("jump", true)
	await frames(1)
	send_action("jump", false)
	var back := await until(func() -> bool: return s.player.is_active(), 60)
	check(back >= 0, "jump confirms the retry")
	check(not r.hud.retry_label.visible, "retry hint hidden after respawn")


func test_restart_button_resets_without_death() -> void:
	var r := await add_runner(1, 1)
	var s := r.stage
	var cf: CollapsingFloor = s.get_node("Strip")
	await run_to(s.player, 270)
	await jump(30)
	await wait_grounded(s.player)
	await run_to(s.player, 530)
	hold_dir(0)
	await frames(5)
	eq(cf.state, TrapBase.State.TRIGGERED, "standing on the strip set it off")
	r.restart_stage()
	await frames(2)
	eq(SaveService.deaths(1), 0, "restart does not count a death")
	check(s.player.global_position.distance_to(s.spawn_point) < 0.5, "restart returns to spawn", s.player.global_position)
	eq(cf.state, TrapBase.State.BEFORE, "restart resets traps")
	await seconds(1.0)
	check(s.player.is_active(), "no stale death sequence after restart")
	eq(SaveService.deaths(1), 0, "still no deaths after the collapse would have finished")


func test_stress_100_deaths() -> void:
	var r := await add_runner(1, 3)
	var s := r.stage
	var n0 := get_tree().get_node_count()
	var mem0 := OS.get_static_memory_usage()
	var objs0 := Performance.get_monitor(Performance.OBJECT_COUNT)
	var conns0 := s.player.died.get_connections().size()
	var t0 := Time.get_ticks_msec()
	var died := [0]
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] += 1)
	for i in 100:
		if i % 10 == 0:
			# Every 10th death is a real hazard death: walking left into the sliding pit (S03).
			await run_to(s.player, 200)
			hold_dir(0)
		else:
			s.player.die(&"stress")
		await until(func() -> bool: return s.player.is_active(), 120)
	var wall := Time.get_ticks_msec() - t0
	await frames(30)
	eq(died[0], 100, "100 deaths, each counted once")
	eq(SaveService.deaths(1), 100, "save counter = 100")
	eq(s.respawn_times_ms.size(), 100, "100 respawns completed")
	var worst_frames: int = s.respawn_frames.max()
	check(worst_frames * 1000.0 / FPS <= MAX_CONTROL_S * 1000.0, "worst respawn ≤ 0.65 s (game time)", worst_frames)
	var times := s.respawn_times_ms.duplicate()
	times.sort()
	var n1 := get_tree().get_node_count()
	check(n1 <= n0 + 2, "node count stable after 100 deaths", "%d → %d" % [n0, n1])
	eq(s.player.died.get_connections().size(), conns0, "no extra signal connections")
	var objs1 := Performance.get_monitor(Performance.OBJECT_COUNT)
	check(objs1 - objs0 < 200, "object count stable", "%d → %d" % [objs0, objs1])
	for t in s.traps():
		eq(t.live_tween_count(), 0, "%s: no leftover tweens" % t.name)
	eq(SaveService.write_count, 0, "no save writes during 100 deaths")
	metric("stress_wall_ms_total", wall)
	metric("respawn_wall_ms_median", snappedf(times[50], 0.1))
	metric("respawn_wall_ms_max", snappedf(times[-1], 0.1))
	metric("respawn_game_ms_max", worst_frames * 1000.0 / FPS)
	metric("node_count_before_after", [n0, n1])
	metric("object_count_before_after", [objs0, objs1])
	metric("static_mem_delta_kb", (OS.get_static_memory_usage() - mem0) / 1024)
