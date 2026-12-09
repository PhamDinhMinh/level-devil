extends TestSuite
## Desktop visual QA + performance sampling (windowed, real time, real renderer).
##   godot --path . res://tests/qa/qa_capture.tscn [-- --only=perf]
## Screenshots → tests/output/screens/*.png, metrics → tests/output/perf.json.
## Uses its own save/settings files (never the player's).

const OUT := "res://tests/output/screens"
var perf := {}
var _args := {}
var _target := Vector2i(1688, 780)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.auto_pause_on_focus_loss = false
	world = Node.new()
	world.name = "QAWorld"
	get_tree().root.add_child.call_deferred(world)   # like the real game: scenes are root children
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			var kv := a.substr(2).split("=", true, 1)
			_args[kv[0]] = kv[1]
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for f in ["user://qa_save.json", "user://qa_save.json.bak", "user://qa_settings.cfg"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	Settings.load_settings("user://qa_settings.cfg")
	SaveService.load_save("user://qa_save.json")
	before_each()
	_set_window(Vector2i(1688, 780))
	await frames(10)
	var only: String = _args.get("only", "")
	if only == "" or only == "screens":
		await _screens()
	if only == "" or only == "aspects":
		await _aspects()
	if only == "" or only == "perf":
		await _perf()
	if not perf.is_empty():
		var f := FileAccess.open("res://tests/output/perf.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(perf, "  "))
		f.close()
	print("QA done: ", JSON.stringify(perf))
	get_tree().quit()


func _set_window(sz: Vector2i) -> void:
	_target = sz
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(sz)
	DisplayServer.window_set_position(Vector2i(0, 40))


## macOS occasionally shrinks the unfocused window; re-assert the target size.
func _ensure_window() -> void:
	if DisplayServer.window_get_size() != _target:
		_set_window(_target)
		for i in 6:
			await get_tree().process_frame


func shot(name_: String) -> void:
	await _ensure_window()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(OUT.path_join(name_ + ".png"))
	print("  shot ", name_, " ", img.get_size())


func _clear() -> void:
	release_all()
	get_tree().paused = false
	for c in world.get_children():
		c.queue_free()
	await frames(3)


func _screens() -> void:
	# Launcher (EN / VI)
	var l: Control = (load("res://scenes/debug/launcher.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(l)   # the launcher is a root scene in the game
	await frames(5)
	await shot("01_launcher_en")
	Settings.set_value("language/locale", "vi", false)
	await frames(5)
	await shot("02_launcher_vi")
	Settings.set_value("language/locale", "en", false)
	l.queue_free()
	await _clear()
	# Each stage: start, mid-route, and debug overlay.
	for i in range(1, 6):
		var r := await add_runner(1, i)
		await frames(20)
		await shot("1%d_stage%d_start" % [i, i])
		Game.set_debug_overlay(true)
		await frames(2)
		await shot("1%d_stage%d_debug" % [i, i])
		Game.set_debug_overlay(false)
		await _clear()
	# Trap moments
	var r3 := await add_runner(1, 3)
	await run_to(r3.stage.player, 262)
	await jump(8)
	await wait_grounded(r3.stage.player)
	hold_dir(0)
	await frames(8)
	await shot("20_s03_hidden_spikes_up")
	await run_to(r3.stage.player, 380)
	await frames(6)
	await shot("21_death_burst")
	await until(func() -> bool: return r3.stage.player.is_active(), 120)
	await _clear()
	var r4 := await add_runner(1, 4)
	await run_to(r4.stage.player, 570)
	await frames(9)
	await shot("22_s04_door_hopping")
	await _clear()
	var r5 := await add_runner(1, 5)
	await run_to(r5.stage.player, 420)
	await jump(30)
	await wait_grounded(r5.stage.player)
	await run_to(r5.stage.player, 588)
	hold_dir(0)
	press("jump")
	hold_dir(1)
	await frames(10)
	hold_dir(0)
	release("jump")
	await until(func() -> bool: return r5.stage.player.velocity.y < -500.0, 60)
	hold_dir(1)
	await frames(18)
	await shot("23_s05_spring_launch")
	await _clear()
	# Overlays
	var rp := await add_runner(1, 2)
	await frames(10)
	rp.pause()
	await frames(4)
	await shot("30_pause")
	rp._confirm_exit()
	await frames(4)
	await shot("31_exit_confirm")
	await _clear()
	var sp := SettingsScreen.new().setup()
	var cl := CanvasLayer.new()
	world.add_child(cl)
	cl.add_child(sp)
	await frames(4)
	await shot("32_settings")
	Settings.set_value("language/locale", "vi", false)
	await _clear()
	sp = SettingsScreen.new().setup()
	cl = CanvasLayer.new()
	world.add_child(cl)
	cl.add_child(sp)
	await frames(4)
	await shot("33_settings_vi")
	Settings.set_value("language/locale", "en", false)
	await _clear()
	# Auto Retry OFF death screen
	Settings.set_value("gameplay/auto_retry", false, false)
	var ra := await add_runner(1, 3)
	await run_to(ra.stage.player, 320)
	hold_dir(0)
	await seconds(1.0)
	await shot("34_retry_hint")
	Settings.set_value("gameplay/auto_retry", true, false)
	await _clear()
	# Level complete (real run of stage 5 after marking 1–4 done) and Coming Soon.
	for i in range(1, 5):
		SaveService.complete_stage(1, i, 5)
	var rc := await add_runner(1, 5)
	await route(5, rc.stage.player)
	await until(func() -> bool: return rc._overlay is LevelComplete, 120)
	await frames(30)
	await shot("35_level_complete")
	await _clear()
	var rs := await add_runner(2, 0)
	await frames(10)
	await shot("36_coming_soon_l002")
	Settings.set_value("language/locale", "vi", false)
	await _clear()
	rs = await add_runner(2, 0)
	await frames(10)
	await shot("37_coming_soon_vi")
	Settings.set_value("language/locale", "en", false)
	await _clear()
	# Accessibility variants
	Settings.set_value("controls/handedness", "left", false)
	Settings.set_value("controls/button_size", 130, false)
	Settings.set_value("controls/button_opacity", 40, false)
	var rh := await add_runner(1, 1)
	await frames(10)
	await shot("38_left_handed_big_buttons")
	before_each()
	await _clear()


func _aspects() -> void:
	# 585-px-high base (1.5× of 390) so every ratio fits a 1080p screen without clamping.
	var sizes := {"16x9": Vector2i(1040, 585), "19_5x9": Vector2i(1266, 585), "20x9": Vector2i(1300, 585),
		"21x9": Vector2i(1365, 585), "4x3": Vector2i(1040, 780)}
	for k in sizes:
		_set_window(sizes[k])
		await frames(10)
		var r := await add_runner(1, 4)
		await frames(15)
		await shot("40_aspect_%s" % k)
		await _clear()
	_set_window(Vector2i(1688, 780))
	await frames(10)


## Real-time sampling while the bot plays stages 1–5 (rendering + physics + HUD).
func _perf() -> void:
	SaveService.reset_progress()
	_set_window(Vector2i(1688, 780))
	await _ensure_window()
	await frames(30)
	var r := await add_runner(1, 1)
	var sizes_seen := {}
	var phys: Array = []
	var proc: Array = []
	var frames_ms: Array = []
	var last := Time.get_ticks_usec()
	var done := [false]
	r.level_completed.connect(func(_n: int) -> void: done[0] = true)
	var sampler := func() -> void:
		while not done[0]:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			frames_ms.append((now - last) / 1000.0)
			last = now
			phys.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
			proc.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
			sizes_seen[str(DisplayServer.window_get_size())] = true
	sampler.call()
	var t0 := Time.get_ticks_msec()
	for i in range(1, 6):
		await route(i, r.stage.player)
		await until(func() -> bool: return (i < 5 and r.stage_index == i + 1 and not r.transitioning) or done[0], 240)
	var dur := (Time.get_ticks_msec() - t0) / 1000.0
	done[0] = true
	await frames(2)
	var slow: Array = []
	for i in frames_ms.size():
		if frames_ms[i] > 20.0:
			slow.append([i, snappedf(frames_ms[i], 0.1)])
	frames_ms.sort()
	phys.sort()
	proc.sort()
	var n := frames_ms.size()
	var avg := 0.0
	for x in frames_ms:
		avg += x
	avg /= maxf(n, 1)
	perf = {
		"duration_s": snappedf(dur, 0.01),
		"frames": n,
		"fps_avg": snappedf(1000.0 / avg, 0.1),
		"frame_ms_avg": snappedf(avg, 0.01),
		"frame_ms_p50": snappedf(frames_ms[n / 2], 0.01),
		"frame_ms_p95": snappedf(frames_ms[int(n * 0.95)], 0.01),
		"frame_ms_p99": snappedf(frames_ms[int(n * 0.99)], 0.01),
		"frame_ms_max": snappedf(frames_ms[-1], 0.01),
		"frames_over_20ms": frames_ms.filter(func(x: float) -> bool: return x > 20.0).size(),
		"slow_frames_index_ms": slow,
		"physics_ms_p50": snappedf(phys[phys.size() / 2], 0.003),
		"physics_ms_max": snappedf(phys[-1], 0.003),
		"process_ms_p50": snappedf(proc[proc.size() / 2], 0.003),
		"process_ms_max": snappedf(proc[-1], 0.003),
		"static_mem_mb": snappedf(OS.get_static_memory_usage() / 1048576.0, 0.01),
		"video_mem_mb": snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.01),
		"node_count": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"object_count": Performance.get_monitor(Performance.OBJECT_COUNT),
		"orphan_nodes": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"level_completed": r._overlay is LevelComplete,
		"stage_reached": r.stage_index,
		"deaths": SaveService.deaths(1),
		"renderer": RenderingServer.get_current_rendering_method(),
		"adapter": RenderingServer.get_video_adapter_name(),
		"vsync": DisplayServer.window_get_vsync_mode(),
		"max_fps_setting": Engine.max_fps,
		"window_sizes_during_run": sizes_seen.keys(),
	}
	await _clear()
