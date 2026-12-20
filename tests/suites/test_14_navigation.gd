extends TestSuite
## Phase 3 navigation (docs/NAVIGATION_ARCHITECTURE.md): Nav swaps one screen at a time (here
## inside a test host instead of the whole scene), guards double taps during transitions,
## Back is hierarchical, the debug launcher is debug-only, nothing accumulates over many cycles.


func before_each() -> void:
	super()
	Game.force_release = false
	Nav.host = world


func after_each() -> void:
	await until(func() -> bool: return not Nav.busy, 120)
	Nav.host = null
	Game.force_release = false
	await super()


func _screen() -> Node:
	for c in world.get_children():
		if not c.is_queued_for_deletion():
			return c
	return null


func _go(screen: StringName, p: Dictionary = {}) -> bool:
	var ok: bool = await Nav.goto(screen, p)
	await frames(1)
	return ok


func test_goto_swaps_screens_without_stacking() -> void:
	check(await _go(&"main_menu"), "main menu opened")
	check(_screen() is MainMenu, "main menu is the screen")
	check(await _go(&"world_overview"), "overview opened")
	check(_screen() is WorldOverview, "overview is the screen")
	check(await _go(&"adventure_map", {"world": 1}), "map opened")
	check(_screen() is AdventureMap, "map is the screen")
	var live := world.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion())
	eq(live.size(), 1, "exactly one screen alive (old ones freed)")
	eq(Nav.current, &"adventure_map", "Nav.current follows")


func test_double_tap_guard_during_transition() -> void:
	Nav.goto(&"world_overview")   # not awaited: transition in flight
	await frames(1)
	check(Nav.busy, "busy during the fade")
	var second: bool = await Nav.goto(&"main_menu")
	check(not second, "second goto refused while busy")
	await until(func() -> bool: return not Nav.busy, 120)
	await frames(1)
	check(_screen() is WorldOverview, "only the first request happened")
	eq(world.get_child_count(), 1, "no duplicate screen")


func test_back_is_hierarchical() -> void:
	await _go(&"adventure_map", {"world": 1})
	(_screen() as Screen).handle_back()
	await until(func() -> bool: return not Nav.busy and _screen() is WorldOverview, 120)
	check(_screen() is WorldOverview, "Back on the map → World Overview")
	(_screen() as Screen).handle_back()
	await until(func() -> bool: return not Nav.busy and _screen() is MainMenu, 120)
	check(_screen() is MainMenu, "Back on the overview → Main Menu")
	var menu := _screen() as MainMenu
	menu.handle_back()
	await frames(2)
	check(menu.top_modal() is ConfirmDialog, "Back on the menu → quit confirm (no instant quit)")
	menu.handle_back()
	await frames(2)
	eq(menu.modal_count(), 0, "Back again closes the confirm first")
	check(not Game.quitting, "game did not quit")


func test_back_ignored_while_transitioning() -> void:
	await _go(&"adventure_map", {"world": 1})
	var m := _screen() as AdventureMap
	Nav.goto(&"world_overview")
	await frames(1)
	m.handle_back()
	m.handle_back()
	await until(func() -> bool: return not Nav.busy, 120)
	await frames(2)
	check(_screen() is WorldOverview, "Back during the fade did not queue another screen")


func test_modal_closes_before_screen_back() -> void:
	await _go(&"adventure_map", {"world": 1})
	var m := _screen() as AdventureMap
	m.settings_btn.pressed.emit()
	await frames(2)
	check(m.top_modal() is SettingsScreen, "settings modal open on the map")
	m.settings_btn.pressed.emit()
	await frames(2)
	eq(m.modal_count(), 1, "double tap does not stack a second Settings")
	m.handle_back()
	await frames(2)
	eq(m.modal_count(), 0, "Back closed Settings")
	check(_screen() == m, "still on the map")


func test_launcher_is_debug_only() -> void:
	check(Nav.allowed(&"launcher"), "debug build: launcher allowed")
	Game.force_release = true
	check(not Nav.allowed(&"launcher"), "release: launcher refused")
	check(not await Nav.goto(&"launcher"), "release: goto(launcher) returns false")
	check(not Nav.allowed(&"nonexistent"), "unknown screens refused")
	await _go(&"main_menu")
	check((_screen() as MainMenu).debug_btn == null, "release: no DEBUG button on the menu")
	Game.force_release = false


func test_release_cannot_read_autoplay_or_jump_stages() -> void:
	eq(PerfTrace.autoplay_request(false, "user://perf_autoplay.flag", PackedStringArray(["--perf-autoplay"])), "",
		"release build ignores the autoplay flag and args")
	eq(PerfTrace.autoplay_request(true, "user://__missing__.flag", PackedStringArray()), "", "debug: no flag → off")
	eq(PerfTrace.autoplay_request(true, "user://__missing__.flag", PackedStringArray(["--perf-autoplay"])), "perf",
		"debug: arg → perf")
	eq(PerfTrace.parse_r3_levels("r3"), [1, 2, 3, 4, 5], "r3 alone → 001–005")
	eq(PerfTrace.parse_r3_levels("r3 6-10"), [6, 7, 8, 9, 10], "r3 6-10 → 006–010")
	eq(PerfTrace.parse_r3_levels("r3 x"), [1, 2, 3, 4, 5], "r3 junk → 001–005")
	# Phase 4.2.1 M2: the state-based device replay (qa_app.py play), debug builds only like r3
	eq(PerfTrace.autoplay_request(false, "user://__missing__.flag", PackedStringArray(["--perf-r3"])), "", "release: no r3/play")
	eq(PerfTrace.parse_play("play 9"), {"a": 9, "b": 9, "first": 1, "last": 5}, "play 9 → all of 009")
	eq(PerfTrace.parse_play("play 6-10"), {"a": 6, "b": 10, "first": 1, "last": 5}, "play 6-10 → 006–010")
	eq(PerfTrace.parse_play("play 9 2-3"), {"a": 9, "b": 9, "first": 2, "last": 3}, "play 9 2-3 → 009·2–009·3")
	eq(PerfTrace.parse_play("play 9 4"), {"a": 9, "b": 9, "first": 4, "last": 4}, "play 9 4 → 009·4 only")
	eq(PerfTrace.parse_play("play x"), {"a": 1, "b": 1, "first": 1, "last": 5}, "play junk → 001")
	# Batch 05: "open L S" (qa_app.py open) = a hand play of a level, debug builds only like play
	var fp := "user://__open_test.flag"
	var f := FileAccess.open(fp, FileAccess.WRITE)
	f.store_string("open 21 3")
	f.close()
	eq(PerfTrace.autoplay_request(true, fp, PackedStringArray()), "open", "debug: open flag → open")
	eq(PerfTrace.autoplay_request(false, fp, PackedStringArray()), "", "release: the open flag is ignored")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fp))
	eq(PerfTrace.parse_play("open 21 3"), {"a": 21, "b": 21, "first": 3, "last": 3}, "open 21 3 → 021·3")
	Game.force_release = true
	Game.play_level(1, 4)
	eq(Game.pending_stage, 0, "release: a stage jump becomes resume")
	await until(func() -> bool: return not Nav.busy, 120)
	Game.force_release = false
	check(not Game.debug_overlay or Game.debug_features(), "debug overlay only with debug features")


func test_gameplay_exit_goes_to_map_of_level() -> void:
	await _go(&"main_menu")
	Nav.play_level(1, 1)
	await until(func() -> bool: return not Nav.busy, 180)
	await frames(2)
	check(_screen() is LevelRunner, "gameplay opened through Nav")
	var r := _screen() as LevelRunner
	r.pause()
	await frames(1)
	r._confirm_exit()
	await frames(1)
	(r.top_modal() as ConfirmDialog).confirm_btn.pressed.emit()
	await until(func() -> bool: return not Nav.busy and _screen() is AdventureMap, 180)
	check(_screen() is AdventureMap, "exit confirm → Adventure Map")
	eq((_screen() as AdventureMap).world_order, 1, "map of the level's world")
	check(not get_tree().paused, "tree unpaused after leaving gameplay")


func test_unplayable_level_never_loads() -> void:
	var g := guard_level()
	complete_levels_before(g)
	var t := MainMenu.continue_target()
	eq(t.kind, "map", "guard level unlocked but unplayable → CONTINUE opens the map")
	eq(t.level, g, "focused on the guard level")
	await _go(&"main_menu")
	(_screen() as MainMenu).play_btn.pressed.emit()
	await until(func() -> bool: return not Nav.busy and _screen() is AdventureMap, 180)
	check(_screen() is AdventureMap, "menu Continue → map, not gameplay")
	var m := _screen() as AdventureMap
	m.select(m.node_of(g))
	await frames(2)
	check(m.card != null and m.card.action_btn.disabled, "guard level card: Coming Soon, disabled")
	eq(m.card.state, "coming_soon", "card state coming_soon")


func test_fresh_install_play_goes_to_level_001() -> void:
	var t := MainMenu.continue_target()
	eq(t.kind, "play", "fresh: PLAY starts gameplay")
	eq(t.level, 1, "fresh: Level 001")
	check(t.fresh, "fresh flag")
	SaveService.complete_stage(1, 2, 5)
	t = MainMenu.continue_target()
	check(not t.fresh, "after progress: CONTINUE")
	eq(t.level, 1, "continue Level 001")


func test_opening_screens_never_writes_the_save() -> void:
	SaveService.complete_stage(1, 3, 5)
	var before: String = JSON.stringify(SaveService.data)
	SaveService.write_count = 0
	for s in [&"main_menu", &"world_overview", &"adventure_map", &"main_menu"]:
		await _go(s, {"world": 1})
	eq(SaveService.write_count, 0, "menus/map never write progress")
	eq(JSON.stringify(SaveService.data), before, "progress unchanged by UI")


func test_navigation_stress_100_cycles() -> void:
	var seq := [&"main_menu", &"world_overview", &"adventure_map"]
	await _go(&"main_menu")
	await frames(10)
	var obj0 := Performance.get_monitor(Performance.OBJECT_COUNT)
	var node0 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var samples: Array = []
	var instant: bool = Settings.get_value("gameplay/reduced_motion")
	Settings.set_value("gameplay/reduced_motion", true, false)   # instant fades: faster cycles
	for i in 100:
		var ok: bool = await Nav.goto(seq[i % 3], {"world": 1 + (i % 2)})
		if not ok:
			check(false, "cycle %d refused" % i)
			break
		if i % 20 == 19:
			await frames(3)
			samples.append(Performance.get_monitor(Performance.OBJECT_COUNT))
	await _go(&"main_menu")
	await frames(10)
	Settings.set_value("gameplay/reduced_motion", instant, false)
	var obj1 := Performance.get_monitor(Performance.OBJECT_COUNT)
	var node1 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	metric("nav_cycles", 100)
	metric("nav_objects_delta", obj1 - obj0)
	metric("nav_nodes_delta", node1 - node0)
	metric("nav_object_samples", samples)
	eq(world.get_child_count(), 1, "one screen after 100 cycles")
	check(node1 - node0 <= 5, "no node growth over 100 cycles", node1 - node0)
	check(obj1 - obj0 <= 60, "no linear object growth over 100 cycles", obj1 - obj0)
	if samples.size() >= 3:
		check(samples[-1] - samples[1] <= 40, "object count flat across cycles", samples)


## Phase 2.1 open item "RefCounted left at exit". Phase 4.0 narrowed it with a project-free
## reproduction (tools/repro/threaded_preload_token): Godot 4.7.2 leaks one internal LoadToken
## when a script whose constant preload()s another resource is first loaded on a loader thread
## (here OneWayPlatform via l001/s02). It is bounded by such scripts, not by paths or stages;
## repeating the same background loads must not grow the object count.
func test_threaded_load_tokens_bounded() -> void:
	var paths := ["res://scenes/stages/l001/s02.tscn", "res://scenes/stages/l001/s03.tscn"]
	var counts: Array = []
	for k in 4:
		var keep: Array = []
		for p in paths:
			Assets.warm(p, "PackedScene")
			await until(func() -> bool: return not Assets.is_pending(p), 300)
			keep.append(Assets.fetch(p))
		keep.clear()
		await frames(3)
		counts.append(Performance.get_monitor(Performance.OBJECT_COUNT))
	metric("threaded_load_object_counts", counts)
	eq(counts[3], counts[1], "repeated background loads do not grow the object count")
	# A request nobody fetches (screen left early) is released, not kept.
	Assets.warm(paths[0], "PackedScene")
	Assets.release(paths[0])
	eq(ResourceLoader.load_threaded_get_status(paths[0]), ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, "released request is gone")


## Object count once the audio thread has dropped the finished playbacks (the same three times in a row, 40 ms apart).
func _settled_objects() -> float:
	var last := -1.0
	var same := 0
	for i in 50:
		OS.delay_msec(40)
		await frames(1)
		var n := Performance.get_monitor(Performance.OBJECT_COUNT)
		same = same + 1 if n == last else 0
		last = n
		if same >= 2:
			break
	return last


## Phase 4.0 §14 "SettingsScreen reuse": Settings is built fresh on every open (cheap, always
## matches the live locale) and freed on close. 100 open / tab / close cycles on the map must not
## grow objects, nodes or Locale signal connections, and never stack a second instance.
## Each tap sound leaves one playback object until the audio thread drops it, in wall time, while a fixed-fps run is
## many times faster than real time: up to ~36 of them pile up and go at once. So every sample waits for that first. (The first Settings ever opened adds ~25 for good.)
func test_settings_open_close_100_cycles_no_growth() -> void:
	await _go(&"adventure_map", {"world": 1})
	var m := _screen() as AdventureMap
	await frames(5)
	var conn0 := Locale.locale_changed.get_connections().size()
	var obj0 := await _settled_objects()
	var node0 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var samples: Array = []
	var stacked := 0
	for i in 100:
		m.settings_btn.pressed.emit()
		await frames(1)
		var sc := m.top_modal() as SettingsScreen
		if sc == null or m.modal_count() != 1:
			stacked += 1
		else:
			sc.tab_buttons[SettingsScreen.TABS[i % SettingsScreen.TABS.size()]].pressed.emit()
		m.handle_back()
		await frames(2)
		if i % 20 == 19:
			samples.append(await _settled_objects())
	await frames(3)
	var grown := await _settled_objects() - obj0
	metric("settings_cycle_object_samples", samples)
	eq(stacked, 0, "exactly one Settings open per tap")
	eq(m.modal_count(), 0, "no Settings left open")
	eq(Locale.locale_changed.get_connections().size(), conn0, "Locale connections released")
	check(Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - node0 <= 5, "no node growth", Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - node0)
	check(samples[-1] - samples[0] <= 4, "object count flat across cycles", samples)
	check(grown <= 40, "no object growth over 100 cycles", grown)


## Phase 4.0 §14: background loads must not grow with the stage count. 1,000 distinct stage
## paths (copies of l001/s02 in user://) are warmed, fetched, instanced and dropped one by one,
## as LevelRunner does (warm, then a fetch that waits for the worker); the object count must stay flat and no request may stay registered.
func test_threaded_loads_flat_across_1000_stage_paths() -> void:
	var src := FileAccess.get_file_as_string("res://scenes/stages/l001/s02.tscn")
	var dir := "user://scale_stages"
	DirAccess.make_dir_recursive_absolute(dir)
	var counts: Array = []
	var left := 0
	for i in 1000:
		var p := "%s/s%04d.tscn" % [dir, i]
		var f := FileAccess.open(p, FileAccess.WRITE)
		f.store_string(src.replace("l001_s02", "scale_%04d" % i))
		f.close()
		Assets.warm(p, "PackedScene")
		var ps := Assets.fetch(p) as PackedScene   # load_threaded_get waits for the worker
		if ps == null:
			left += 1
		else:
			ps.instantiate().free()
		if ResourceLoader.load_threaded_get_status(p) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			left += 1
		DirAccess.remove_absolute(p)
		if i % 100 == 0 or i == 999:
			await frames(1)
			counts.append(Performance.get_monitor(Performance.OBJECT_COUNT))
	DirAccess.remove_absolute(dir)
	metric("load_1000_object_counts", counts)
	eq(left, 0, "every stage loaded and no request left registered")
	check(counts[-1] - counts[1] <= 10, "object count flat across 1,000 stage paths", counts)


## §20: PerfTrace keeps its marks only until its one-time report, at most MARK_CAP, so a long
## session (every stage load, restart and transition marks) cannot grow them without bound.
func test_perf_marks_bounded_in_long_sessions() -> void:
	for i in PerfTrace.MARK_CAP + 500:
		PerfTrace.mark("stage%d_controllable" % (i % 5 + 1))
	check(PerfTrace.marks.size() <= PerfTrace.MARK_CAP, "marks capped", PerfTrace.marks.size())
