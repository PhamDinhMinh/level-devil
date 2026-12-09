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
	for i in range(1, 6):
		SaveService.complete_stage(1, i, 5)
	var t := MainMenu.continue_target()
	eq(t.kind, "map", "Level 002 unlocked but unplayable → CONTINUE opens the map")
	eq(t.level, 2, "focused on Level 002")
	await _go(&"main_menu")
	(_screen() as MainMenu).play_btn.pressed.emit()
	await until(func() -> bool: return not Nav.busy and _screen() is AdventureMap, 180)
	check(_screen() is AdventureMap, "menu Continue → map, not gameplay")
	var m := _screen() as AdventureMap
	m.select(m.node_of(2))
	await frames(2)
	check(m.card != null and m.card.action_btn.disabled, "Level 002 card: Coming Soon, disabled")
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


## Phase 2.1 open item "RefCounted left at exit": Godot keeps one internal loader token per
## distinct path ever loaded in the background (seen as "RefCounted" leaks at exit), even when
## the request is fetched properly. It is bounded by the number of distinct paths — repeating
## the same background loads must not grow the object count.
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


## §20: PerfTrace keeps its marks only until its one-time report, at most MARK_CAP, so a long
## session (every stage load, restart and transition marks) cannot grow them without bound.
func test_perf_marks_bounded_in_long_sessions() -> void:
	for i in PerfTrace.MARK_CAP + 500:
		PerfTrace.mark("stage%d_controllable" % (i % 5 + 1))
	check(PerfTrace.marks.size() <= PerfTrace.MARK_CAP, "marks capped", PerfTrace.marks.size())
