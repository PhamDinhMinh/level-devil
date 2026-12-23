extends TestSuite
## Phase 4.2 M0: the runner's content filters (tests/qa_filter.gd). A filter may only narrow stage
## loops and trap-named tests; shared-engine tests must always stay in the run.


func test_level_world_and_batch_parsing() -> void:
	var f := QaFilter.from_args({"level": "006-010"})
	eq(f.levels.keys().size(), 5, "--level=006-010 selects five levels")
	check(f.level_ok(6) and f.level_ok(10) and not f.level_ok(5) and not f.level_ok(11), "range bounds are inclusive")
	f = QaFilter.from_args({"level": "3,7"})
	check(f.level_ok(3) and f.level_ok(7) and not f.level_ok(4), "--level=3,7 is a list")
	f = QaFilter.from_args({"batch": "2"})
	check(f.level_ok(6) and f.level_ok(10) and not f.level_ok(5) and not f.level_ok(11), "--batch=2 is levels 006-010")
	f = QaFilter.from_args({"world": "1"})
	eq(f.levels.keys().size(), 20, "--world=01 is the 20 levels of World 01")
	check(f.level_ok(1) and f.level_ok(20) and not f.level_ok(21), "World 01 is levels 001-020")
	f = QaFilter.from_args({"world": "1", "batch": "1", "level": "4-9"})
	var ls: Array = f.levels.keys()
	ls.sort()
	eq(ls, [4, 5], "several filters narrow each other (AND)")
	f = QaFilter.from_args({"batch": "1", "level": "9"})
	check(not f.level_ok(9) and not f.level_ok(1) and f.active(), "filters that do not overlap select nothing, not everything")
	f = QaFilter.from_args({})
	check(not f.active() and f.level_ok(123), "no filter = full run")


func test_bad_filters_are_refused() -> void:
	check(not QaFilter.from_args({"trap": "laser_shark"}).errors.is_empty(), "unknown trap is an error")
	check(not QaFilter.from_args({"level": "9-3"}).errors.is_empty(), "reversed range is an error")
	check(not QaFilter.from_args({"world": "99"}).errors.is_empty(), "unknown world is an error")
	check(not QaFilter.from_args({"batch": "0"}).errors.is_empty(), "batch 0 is an error")
	check(QaFilter.from_args({"trap": "pickup,moving_block"}).errors.is_empty(), "known traps are accepted")


func test_stage_and_trap_selection() -> void:
	var l3 := WorldRegistry.level_def(3)
	var l4 := WorldRegistry.level_def(4)
	if not check(l3 != null and l4 != null, "levels 003 and 004 exist"):
		return
	var f := QaFilter.from_args({"level": "3"})
	check(f.traps.has(&"moving_block"), "a level filter selects the traps its stages use", f.traps)
	check(l3.stages.all(func(sd: StageDef) -> bool: return f.stage_ok(sd)), "every stage of the level is selected")
	check(not l4.stages.any(func(sd: StageDef) -> bool: return f.stage_ok(sd)), "other levels' stages are not")
	f = QaFilter.from_args({"trap": "pickup"})
	check(l4.stages.any(func(sd: StageDef) -> bool: return f.stage_ok(sd)), "--trap=pickup selects Level 004 stages")
	check(not l3.stages.any(func(sd: StageDef) -> bool: return f.stage_ok(sd)), "--trap=pickup skips Level 003 (no pickup)")
	eq(QaFilter.level_of(l4.stages[1]), 4, "level number read from the stage id")


func test_trap_suite_tests_keep_shared_engine() -> void:
	var f := QaFilter.from_args({"trap": "moving_block"})
	check(f.test_ok("20_engine_foundation", "test_block_slide_pushes_the_player"), "alias test_block_ → moving_block runs")
	check(not f.test_ok("20_engine_foundation", "test_pickup_collect_and_reset"), "another trap's test is skipped")
	check(not f.test_ok("17_trap_engine_v2", "test_falling_block_kills_then_becomes_step"), "falling_block is not read as moving_block")
	# Shared engine: no trap in the name → always runs.
	for t in ["test_memory_mark_survives_death_and_clears_on_restart", "test_scene_transition_memory_flat",
			"test_chain_fire_with_and_armed_by", "test_zone_grounded_vs_airborne", "test_reset_at_every_phase"]:
		check(f.test_ok("20_engine_foundation", t) and f.test_ok("17_trap_engine_v2", t) and f.test_ok("10_trap_stress", t), "%s always runs" % t)
	# Non-trap suites are never narrowed by a trap filter.
	check(f.test_ok("01_physics", "test_pickup_anything"), "non-trap suites ignore the trap filter")
	check(QaFilter.from_args({}).test_ok("20_engine_foundation", "test_pickup_collect_and_reset"), "no filter runs everything")
	eq(f.traps_named_by("test_rule_toggle_on_landing"), [&"control_rule"] as Array[StringName], "alias test_rule_ → control_rule")


func test_every_trap_is_known_to_the_filter() -> void:
	var known := QaFilter.new().all_traps()
	for id in TrapCatalog.TRAPS:
		var path: String = TrapCatalog.TRAPS[id].script
		check(path.get_file().get_basename() in known, "catalog trap %s is filterable (%s)" % [id, path])
	check(known.size() >= 15, "all trap scripts are listed", known.size())
	check("moving_block" in known and "control_rule" in known and "pickup" in known, "batch 1 traps are listed")


## Phase 4.2.1 M1/M2: qa/levels/lNNN.json is generated with the scenes from the same spec, so its
## solutions equal the .tres ones; and the Android preset template keeps qa/* out of every export but
## the QA app (tools/android/qa_app.py build lifts the exclusion for that build only).
func test_qa_spec_files_match_the_levels_and_stay_out_of_release() -> void:
	var n := 0
	for lv in range(1, WorldRegistry.total_levels() + 1):
		if not WorldRegistry.has_content(lv):
			continue
		var def := WorldRegistry.level_def(lv)
		check(not QaSpec.level(lv).is_empty(), "qa/levels/l%03d.json exists" % lv)
		for sd in def.stages:
			eq(PackedStringArray(QaSpec.stage(String(sd.id)).get("solution", [])), sd.solution,
				"%s: QA solution equals the .tres solution" % sd.id)
			eq(QaSpec.solution(sd), sd.solution, "%s: QaSpec.solution prefers the resource" % sd.id)
			n += 1
		if lv >= 6:
			for sd in def.stages:
				check(not QaSpec.wrong_routes(String(sd.id)).is_empty(), "%s keeps wrong routes" % sd.id)
				check(not QaSpec.stage(String(sd.id)).get("map", []).is_empty(), "%s keeps its R/A map" % sd.id)
	check(n >= 50, "every produced stage checked", n)
	var tpl := FileAccess.get_file_as_string("res://tools/android/export_presets.template.cfg")
	check("qa/*" in tpl.get_slice("exclude_filter=", 1).get_slice("\n", 0), "preset template excludes qa/*")
	check("art/fonts/OFL_*.txt" in tpl.get_slice("include_filter=", 1).get_slice("\n", 0), "preset template ships the font licences")
	var empty := StageDef.new()
	empty.id = &"l009_s02"
	eq(QaSpec.solution(empty), PackedStringArray(QaSpec.stage("l009_s02").solution),
		"an emptied resource (binary export) falls back to the QA file")
