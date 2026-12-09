extends TestSuite
## Long-session soak (opt-in): tools/run_tests.sh --realtime -- --suite=13_soak --soak=20
## Repeats, until the time is up: a full Level 001 run with the input bot, deaths/respawns,
## restarts, pause → settings → dialog → resume, EN ↔ VI switches and save reloads. Samples
## objects / nodes / orphan nodes / memory after every cycle and checks the trend.
## Without --soak it records one "skipped" check (not a pass).


func _minutes() -> float:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--soak="):
			return float(a.trim_prefix("--soak="))
	return 0.0


func _sample(cycle: int, t0: int) -> Dictionary:
	return {
		"cycle": cycle, "s": (Time.get_ticks_msec() - t0) / 1000.0,
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"static_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.01),
	}


func _slope(pts: Array, key: String) -> float:
	var n := float(pts.size())
	var sx := 0.0; var sy := 0.0; var sxx := 0.0; var sxy := 0.0
	for p in pts:
		var x: float = p.cycle
		var y: float = p[key]
		sx += x; sy += y; sxx += x * x; sxy += x * y
	var den := n * sxx - sx * sx
	return 0.0 if is_zero_approx(den) else (n * sxy - sx * sy) / den


func _clear_world() -> void:
	get_tree().paused = false
	for c in world.get_children():
		c.queue_free()
	await frames(3)


func _cycle(i: int, counts: Dictionary) -> void:
	# 1. Full Level 001 run (fresh run or replay).
	var r := await add_runner(1, 1)
	for st in range(1, 6):
		await route(st, r.stage.player)
		await until(func() -> bool: return (st < 5 and r.stage_index == st + 1 and not r.transitioning) or r.level_done, 300)
	if r.level_done:
		counts.levels += 1
	await _clear_world()
	# 2. Deaths, restarts, pause / settings / dialog on Stage 3.
	r = await add_runner(1, 3)
	for k in 4:
		await run_to(r.stage.player, 320)
		hold_dir(0)
		await until(func() -> bool: return r.stage.player.is_active(), 120)
		counts.deaths += 1
	for k in 6:
		hold_dir(1)
		await frames(5)
		hold_dir(0)
		r.restart_stage()
		await frames(2)
		counts.restarts += 1
	for k in 3:
		r.pause()
		await frames(2)
		(r.top_modal() as PauseMenu).settings_requested.emit()
		await frames(4)
		r.handle_back()
		await frames(2)
		(r.top_modal() as PauseMenu).exit_requested.emit()
		await frames(3)
		r.handle_back()      # closes the confirm dialog
		await frames(2)
		r.handle_back()      # resumes
		await frames(4)
		counts.pauses += 1
	await _clear_world()
	# 3. Language switch with a live HUD, then save reload.
	r = await add_runner(1, 1)
	for code in ["vi", "en"]:
		Settings.set_value("language/use_device", false, false)
		Settings.set_value("language/locale", code)
		await frames(5)
		counts.locale_switches += 1
	SaveService.flush()
	SaveService.load_save(SaveService.path)
	counts.save_reloads += 1
	await _clear_world()


func test_long_session() -> void:
	var minutes := _minutes()
	if minutes <= 0.0:
		check(true, "SKIPPED (opt-in: --soak=MINUTES)")
		metric("skipped", true)
		return
	runner.timeout_frames = int(minutes * 60.0 * 60.0 * 3.0) + 60 * 600
	var t0 := Time.get_ticks_msec()
	var samples: Array = []
	var counts := {"levels": 0, "deaths": 0, "restarts": 0, "pauses": 0, "locale_switches": 0, "save_reloads": 0}
	var i := 0
	while (Time.get_ticks_msec() - t0) < minutes * 60000.0:
		await _cycle(i, counts)
		samples.append(_sample(i, t0))
		print("    soak cycle %d  %s" % [i, JSON.stringify(samples[-1])])
		i += 1
	var elapsed := (Time.get_ticks_msec() - t0) / 60000.0
	check(elapsed >= minutes, "ran ≥ %.0f minutes" % minutes, snappedf(elapsed, 0.1))
	eq(counts.levels, i, "every cycle completed Level 001")
	check(samples.size() >= 3, "≥ 3 samples", samples.size())
	# Discard the first cycle (first-use caches: shaders, fonts, translations).
	var steady := samples.slice(1)
	var node_vals: Array = steady.map(func(s: Dictionary) -> int: return s.nodes)
	var orphan_vals: Array = steady.map(func(s: Dictionary) -> int: return s.orphans)
	eq(node_vals.max() - node_vals.min(), 0, "node count identical after every cycle")
	eq(orphan_vals.max(), 0, "no orphan nodes")
	var obj_slope := _slope(steady, "objects")
	var mem_slope := _slope(steady, "static_mb")
	check(obj_slope < 2.0, "object trend flat (< 2 objects / cycle)", snappedf(obj_slope, 0.01))
	check(mem_slope < 0.05, "static memory trend flat (< 0.05 MB / cycle)", snappedf(mem_slope, 0.001))
	metric("minutes", snappedf(elapsed, 0.1))
	metric("cycles", i)
	metric("counts", counts)
	metric("object_slope_per_cycle", snappedf(obj_slope, 0.01))
	metric("static_mb_slope_per_cycle", snappedf(mem_slope, 0.001))
	metric("first_last", [samples[0], samples[-1]])
	metric("samples", samples)
