extends TestSuite
## Phase 4.0 level pipeline: the real data validates clean; every validator rule fires on a
## deliberately broken fixture (built in code, packed to user://, never committed); schema v1
## resources still load; level files are loaded one at a time (1,000-level scalability).

const FIX_DIR := "user://fixtures"


func _clear_fixtures() -> void:
	DirAccess.make_dir_recursive_absolute(FIX_DIR)
	for f in DirAccess.get_files_at(FIX_DIR):
		DirAccess.remove_absolute(FIX_DIR.path_join(f))


func _own(n: Node, root: Node) -> void:
	for c in n.get_children():
		c.owner = root
		_own(c, root)


## Builds a stage scene, packs it to user://fixtures/<name>.tscn and returns the path.
func _fixture(fname: String, sid: String, spawn: Vector2, solids: Array[Rect2], extra: Array = [], door := Vector2(795, 288), baseline := false) -> String:
	var s := Stage.new()
	s.baseline_physics = baseline
	s.name = "Fixture"
	s.stage_id = StringName(sid)
	s.spawn_point = spawn
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = solids
	s.add_child(t)
	if door.x >= 0.0:
		var d := ExitDoor.new()
		d.name = "Exit"
		d.position = door
		s.add_child(d)
	for e in extra:
		s.add_child(e)
	_own(s, s)
	var ps := PackedScene.new()
	ps.pack(s)
	var path := FIX_DIR.path_join(fname + ".tscn")
	ResourceSaver.save(ps, path)
	s.free()
	return path


func _level(n: int, scenes: Array[String], v2 := false) -> LevelDef:
	var def := LevelDef.new()
	def.number = n
	def.world = 1
	def.schema_version = 2 if v2 else 1
	def.teaching_goal = "fixture" if v2 else ""
	for i in scenes.size():
		var sd := StageDef.new()
		sd.id = StringName("l%03d_s%02d" % [n, i + 1])
		sd.index = i + 1
		sd.name_key = "stage.fixture"
		sd.scene = scenes[i]
		sd.spawn = Vector2(63, 288)
		if v2:
			sd.difficulty = 2
			sd.teaching_goal = "fixture"
			sd.solution = PackedStringArray(["to 795"])
		def.stages.append(sd)
	return def


func _codes_for(def: LevelDef) -> PackedStringArray:
	var v := LevelValidator.new()
	v.validate_level(def)
	v.finish()
	return v.codes()


const FLOOR: Array[Rect2] = [Rect2(0, 288, 840, 96)]


func test_real_levels_validate_clean() -> void:
	var v := LevelValidator.new()
	v.validate_dir("res://data/levels")
	v.finish()
	# Level 029 is a draft with stages 1–3 only: reference S4 and S5 are not recorded yet (owner, 2026-12-22). Take this
	# exception out when they are built: without the warning it fails.
	var open_drafts := 0
	for i in v.issues:
		printerr("    %s %s %s" % [i.code, i.stage, i.message])
		if i.code == "SCHEMA_STAGE_COUNT" and i.level == 29:
			open_drafts += 1
	eq(v.error_count(), 0, "data/levels: no validation errors")
	eq(open_drafts, 1, "Level 029 is still the one level that is short of stages")
	eq(v.warning_count(), open_drafts, "data/levels: no other validation warnings")
	check(v.stages_checked >= 5, "every shipped stage checked", v.stages_checked)
	metric("levels_checked", v.levels_checked)


func test_good_fixture_is_clean() -> void:
	_clear_fixtures()
	var sh := SlidingHazard.new()
	sh.name = "Slide"
	sh.trap_id = &"l003_s01_slide"
	sh.spikes_pos = Vector2(400, 276)
	sh.trigger_rect = Rect2(300, 200, 48, 88)
	var p := _fixture("good", "l003_s01", Vector2(63, 288), FLOOR, [sh])
	var def := _level(3, [p, p, p, p, p] as Array[String])
	for i in 5:
		def.stages[i].id = StringName("l003_s%02d" % (i + 1))
	var codes := _codes_for(def)
	# Same scene in 5 slots: only the expected ID / duplicate-layout findings, nothing else.
	for c in codes:
		check(c in ["ID_SCENE_MISMATCH", "DUPLICATE_LAYOUT", "TRAP_ID_PREFIX"], "only slot-reuse findings on a good scene", c)
	check("ID_SCENE_MISMATCH" in codes, "scene stage_id is compared with the slot id")
	check("DUPLICATE_LAYOUT" in codes, "identical layouts detected across stages")


func test_spawn_and_exit_rules() -> void:
	_clear_fixtures()
	var air := _fixture("air", "l004_s01", Vector2(63, 200), FLOOR)
	var blocked := _fixture("blocked", "l004_s02", Vector2(63, 288), [Rect2(0, 288, 840, 96), Rect2(48, 240, 48, 48)] as Array[Rect2])
	var no_exit := _fixture("noexit", "l004_s03", Vector2(63, 288), FLOOR, [], Vector2(-1, 0))
	var high := _fixture("high", "l004_s04", Vector2(63, 288), [Rect2(0, 288, 840, 96), Rect2(720, 120, 120, 24)] as Array[Rect2], [], Vector2(795, 120))
	var oob := _fixture("oob", "l004_s05", Vector2(63, 288), FLOOR, [], Vector2(900, 288))
	var def := _level(4, [air, blocked, no_exit, high, oob] as Array[String])
	def.stages[0].spawn = Vector2(63, 200)
	var codes := _codes_for(def)
	check("SPAWN_NO_GROUND" in codes, "spawn in the air flagged")
	check("SPAWN_BLOCKED" in codes, "spawn inside a solid flagged")
	check("EXIT_MISSING" in codes, "stage without exit flagged")
	check("EXIT_UNREACHABLE" in codes, "exit 168 pt above the floor flagged unreachable (apex ≈ 78 pt)")
	check("EXIT_OUT_OF_BOUNDS" in codes, "exit outside the world flagged")


func test_ceiling_reach_is_report_only_on_accepted_levels() -> void:
	_clear_fixtures()
	# 72 pt step; an 80 pt-high corridor caps the rise at 47 pt (head 33) → only the ceiling check fails.
	var solids: Array[Rect2] = [Rect2(0, 288, 840, 96), Rect2(600, 216, 240, 72), Rect2(0, 150, 600, 58)]
	var low := _fixture("ceiling_low", "l005_s01", Vector2(63, 288), solids, [], Vector2(795, 216))
	var open := _fixture("ceiling_open", "l005_s02", Vector2(63, 288), [Rect2(0, 288, 840, 96), Rect2(600, 216, 240, 72)] as Array[Rect2], [], Vector2(795, 216))
	var sev := func(n: int, path: String) -> String:
		var v := LevelValidator.new()
		v.validate_level(_level(n, [path] as Array[String]))
		for i in v.issues:
			if i.code == "EXIT_UNREACHABLE":
				return "unreachable"
			if i.code == "CEILING_REACH":
				return i.severity
		return ""
	eq(sev.call(5, low), LevelValidator.INFO, "accepted level (≤ 010): ceiling finding is info only")
	eq(sev.call(11, low), LevelValidator.WARNING, "new level (011+): ceiling finding is a warning")
	eq(sev.call(11, open), "", "no ceiling: no finding")


func test_unreachable_exit_is_info_only_for_bot_verified_dynamic_stages() -> void:
	_clear_fixtures()
	# exit 168 pt above the floor: statically unreachable. Flight (or a rideable saw) is outside the static model.
	var solids: Array[Rect2] = [Rect2(0, 288, 840, 96), Rect2(720, 120, 120, 24)]
	var fly := ControlRule.new()
	fly.name = "Flight"
	fly.flight = true
	var flight := _fixture("dyn_flight", "l011_s01", Vector2(63, 288), solids, [fly], Vector2(795, 120))
	var ride := SawBlade.new()
	ride.name = "Ride"
	ride.center = Vector2(400, 400)
	ride.rideable = true
	var rider := _fixture("dyn_ride", "l011_s02", Vector2(63, 288), solids, [ride], Vector2(795, 120))
	var plain := _fixture("dyn_plain", "l011_s03", Vector2(63, 288), solids, [], Vector2(795, 120))
	var sev := func(path: String, with_solution: bool) -> String:
		var def := _level(11, [path] as Array[String], with_solution)
		var v := LevelValidator.new()
		v.validate_level(def)
		for i in v.issues:
			if i.code == "EXIT_UNREACHABLE":
				return i.severity
		return ""
	eq(sev.call(flight, true), LevelValidator.INFO, "flight + bot solution: info (dynamic: bot-verified)")
	eq(sev.call(rider, true), LevelValidator.INFO, "rideable saw + bot solution: info")
	eq(sev.call(flight, false), LevelValidator.ERROR, "flight without a bot solution: still an error")
	eq(sev.call(plain, true), LevelValidator.ERROR, "no dynamic piece: still an error, even with a solution")


func test_reachability_uses_jump_physics() -> void:
	_clear_fixtures()
	# 96 pt gap: a running jump clears ≈ 120 pt → reachable. 168 pt gap → unreachable.
	var ok := _fixture("gap_ok", "l005_s01", Vector2(63, 288), [Rect2(0, 288, 360, 96), Rect2(456, 288, 384, 96)] as Array[Rect2])
	var far := _fixture("gap_far", "l005_s02", Vector2(63, 288), [Rect2(0, 288, 360, 96), Rect2(528, 288, 312, 96)] as Array[Rect2])
	var step := _fixture("step", "l005_s03", Vector2(63, 288), [Rect2(0, 288, 840, 96), Rect2(600, 216, 240, 72)] as Array[Rect2], [], Vector2(795, 216))
	var spring := Spring.new()
	spring.name = "Spring"
	spring.position = Vector2(560, 288)
	var tall := _fixture("spring", "l005_s04", Vector2(63, 288), [Rect2(0, 288, 840, 96), Rect2(600, 168, 240, 120)] as Array[Rect2], [spring], Vector2(795, 168))
	var spikes := Spikes.new()
	spikes.name = "Spikes"
	spikes.count = 7
	spikes.position = Vector2(300, 276)
	var spiky := _fixture("spiky", "l005_s05", Vector2(63, 288), FLOOR, [spikes])
	var def := _level(5, [ok, far, step, tall, spiky] as Array[String])
	var v := LevelValidator.new()
	v.validate_level(def)
	var by_stage := {}
	for i in v.issues:
		if i.code == "EXIT_UNREACHABLE":
			by_stage[i.stage] = true
	check(not by_stage.has("l005_s01"), "96 pt gap is jumpable")
	check(by_stage.has("l005_s02"), "168 pt gap is not")
	check(not by_stage.has("l005_s03"), "72 pt step is jumpable")
	check(not by_stage.has("l005_s04"), "120 pt ledge is reachable with the spring")
	check(by_stage.has("l005_s05"), "168 pt of static spikes cannot be jumped")


func test_trap_rules() -> void:
	_clear_fixtures()
	var wave := CollapseWave.new()
	wave.name = "Wave"
	wave.trap_id = &"l006_s01_wave"
	wave.strip_rect = Rect2(200, 288, 192, 96)
	wave.interval = 0.1                      # 480 pt/s > run speed
	wave.trigger_rect = Rect2(200, 200, 24, 88)
	wave.audio_cue = &"kaboom"               # not an SFX
	var a := SlidingHazard.new()
	a.name = "A"
	a.trap_id = &"l006_s01_a"
	a.fire_with = NodePath("../B")
	var b := SlidingHazard.new()
	b.name = "B"
	b.trap_id = &"l006_s01_a"                # duplicate id
	b.fire_with = NodePath("../A")           # cycle A ↔ B
	var dangling := SlidingHazard.new()
	dangling.name = "Dangling"
	dangling.trap_id = &"other_prefix"
	dangling.armed_by = NodePath("../Nope")
	dangling.trigger_rect = Rect2(900, 0, 24, 24)    # outside the world
	var blink := DisappearingPlatform.new()
	blink.name = "Blink"
	blink.trap_id = &"l006_s01_blink"
	blink.blink_time = 0.05
	var noid := FakeFloor.new()
	noid.name = "NoId"
	var solids: Array[Rect2] = [Rect2(0, 288, 200, 96), Rect2(392, 288, 448, 96)]
	var p := _fixture("traps", "l006_s01", Vector2(63, 288), solids, [wave, a, b, dangling, blink, noid])
	var def := _level(6, [p] as Array[String], true)
	def.stages[0].difficulty = 1
	var ref := TrapRef.new()
	ref.trap_id = &"l006_s01_wave"
	ref.def_id = &"collapse_wave"
	ref.params = {"interval": "fast", "bogus": 1}
	var ghost := TrapRef.new()
	ghost.trap_id = &"l006_s01_ghost"
	ghost.def_id = &"fake_floor"
	def.stages[0].traps = [ref, ghost] as Array[TrapRef]
	var codes := _codes_for(def)
	for c in ["WAVE_SPEED", "TRAP_AUDIO", "TRAP_ID_DUPLICATE", "DEP_CYCLE", "DEP_MISSING",
			"TRIGGER_OUT_OF_BOUNDS", "TELL_TOO_SHORT", "TRAP_NO_ID", "TRAP_ID_PREFIX", "TRAP_TIER",
			"MANIFEST_MISSING", "TRAP_PARAM", "SCHEMA_STAGE_COUNT"]:
		check(c in codes, "rule %s fires" % c, codes)


## R1.3: rules that apply once a stage is on the P-S2 baseline (Stage.baseline_physics).
func test_baseline_rules_hole_width_and_chase() -> void:
	_clear_fixtures()
	var mk := func(baseline: bool, tag: String) -> PackedStringArray:
		var narrow := CollapsingFloor.new()
		narrow.name = "Narrow"
		narrow.trap_id = &"l006_s01_narrow"
		narrow.segment_rect = Rect2(200, 288, 24, 96)
		narrow.trigger_rect = Rect2(200, 270, 24, 18)
		var wide := CollapsingFloor.new()
		wide.name = "Wide"
		wide.trap_id = &"l006_s01_wide"
		wide.segment_rect = Rect2(400, 288, 48, 96)
		wide.trigger_rect = Rect2(400, 270, 48, 18)
		var fast := CollapseWave.new()
		fast.name = "Fast"
		fast.trap_id = &"l006_s01_fast"
		fast.strip_rect = Rect2(500, 288, 96, 96)
		fast.interval = 0.15                 # 320 pt/s, faster than the P-S2 run (244)
		var slow := CollapseWave.new()
		slow.name = "Slow"
		slow.trap_id = &"l006_s01_slow"
		slow.strip_rect = Rect2(600, 288, 96, 96)
		slow.interval = 0.5                  # 96 pt/s
		var solids: Array[Rect2] = [Rect2(0, 288, 200, 96), Rect2(224, 288, 176, 96), Rect2(448, 288, 52, 96), Rect2(696, 288, 144, 96)]
		var path := _fixture("baseline_" + tag, "l006_s01", Vector2(63, 288), solids, [narrow, wide, fast, slow], Vector2(795, 288), baseline)
		var v := LevelValidator.new()
		v.validate_level(_level(6, [path] as Array[String]))
		var out := PackedStringArray()
		for i in v.issues:
			out.append("%s:%s" % [i.code, i.message.get_slice(" ", 0)])
		return out
	var b: PackedStringArray = mk.call(true, "on")
	check("TRAP_HOLE_NARROW:l006_s01_narrow" in b, "baseline: a 24 pt trap hole is an error", b)
	check(not ("TRAP_HOLE_NARROW:l006_s01_wide" in b), "baseline: a 48 pt trap hole passes", b)
	check(not b.has("WAVE_SPEED:l006_s01_fast"), "baseline: a chase faster than the player is allowed", b)
	check("CHASE_SLOW:l006_s01_slow" in b, "baseline: a chase slower than the player is flagged", b)
	var l: PackedStringArray = mk.call(false, "off")
	check(not l.has("TRAP_HOLE_NARROW:l006_s01_narrow"), "legacy layout: hole rule not applied (no mass application)", l)
	check("WAVE_SPEED:l006_s01_fast" in l and not ("CHASE_SLOW:l006_s01_slow" in l), "legacy layout keeps the old wave rule", l)


func test_schema_v2_rules_and_tags() -> void:
	_clear_fixtures()
	var p := _fixture("v2", "l007_s01", Vector2(63, 288), FLOOR)
	var def := _level(7, [p] as Array[String], true)
	def.teaching_goal = ""
	def.stages[0].difficulty = 0
	def.stages[0].teaching_goal = ""
	def.stages[0].solution = PackedStringArray()
	def.stages[0].tags = PackedStringArray(["timing", "made_up_tag"])
	def.stages[0].mechanic = &"laser_shark"
	def.stages[0].id = &"l007_s9"
	var codes := _codes_for(def)
	for c in ["DESIGN_NO_GOAL", "DESIGN_DIFFICULTY", "BOT_NO_SOLUTION", "TAG_UNKNOWN", "DESIGN_MECHANIC", "ID_FORMAT"]:
		check(c in codes, "v2 rule %s fires" % c, codes)
	var v1 := _level(7, [p] as Array[String], false)
	var c1 := _codes_for(v1)
	check(not ("DESIGN_DIFFICULTY" in c1 or "BOT_NO_SOLUTION" in c1), "v1 levels are not held to v2 design rules")


func test_similarity_detection() -> void:
	_clear_fixtures()
	var p1 := _fixture("sim1", "l008_s01", Vector2(63, 288), FLOOR)
	var p2 := _fixture("sim2", "l008_s02", Vector2(63, 288), [Rect2(0, 288, 600, 96), Rect2(648, 288, 192, 96)] as Array[Rect2])
	var def := _level(8, [p1, p2] as Array[String])
	def.stages[0].tags = PackedStringArray(["floor", "drop", "timing", "first_contact"])
	def.stages[0].mechanic = &"collapsing_floor"
	def.stages[1].tags = PackedStringArray(["floor", "drop", "timing", "first_contact"])
	def.stages[1].mechanic = &"collapsing_floor"
	var codes := _codes_for(def)
	check("SIMILAR_STAGE" in codes, "two stages with the same tags and mechanic flagged as similar")
	eq(LevelValidator.jaccard(PackedStringArray(["a", "b"]), PackedStringArray(["b", "c"])), 1.0 / 3.0, "jaccard")


func test_v1_resources_load_and_level001_unchanged() -> void:
	var def := WorldRegistry.level_def(1)
	check(def != null and def.has_content(), "Level 001 still loads and is playable")
	eq(def.stage_count(), 5, "Level 001 keeps 5 stages")
	for sd in def.stages:
		check(sd.has_content(), "%s scene exists" % sd.id)


func test_level_files_load_one_at_a_time() -> void:
	# Scalability: asking for one level must not load others. Levels without a file are a cached
	# null (no I/O retry), and the cache only holds levels actually requested.
	WorldRegistry.reload()
	var before: int = WorldRegistry._level_cache.size()
	WorldRegistry.level_def(1)
	WorldRegistry.level_def(999)
	eq(WorldRegistry._level_cache.size(), before + 2, "only the two requested levels are cached")
	eq(WorldRegistry.level_def(999), null, "a level without a file is null, not a crash")
	check(WorldRegistry.total_levels() >= 200, "world totals come from WorldDefs, not from level files", WorldRegistry.total_levels())


func test_new_level_tool_skeleton_needs_design() -> void:
	var root := "user://gen"
	var NewLevel: GDScript = load("res://tools/levels/new_level.gd")
	var r: Dictionary = NewLevel.create(12, ["t_corridor", "t_gauntlet", "t_two_tier", "t_corridor", "t_gauntlet"], root, true)
	check(r.ok, "skeleton written", r.get("error", ""))
	var again: Dictionary = NewLevel.create(12, ["t_corridor"], root, false)
	check(not again.ok, "refuses to overwrite without --force")
	var v := LevelValidator.new()
	v.validate_level_file(r.def)
	v.finish()
	var codes := v.codes()
	for c in codes:
		check(c in ["DESIGN_NO_GOAL", "DESIGN_DIFFICULTY", "BOT_NO_SOLUTION", "DUPLICATE_LAYOUT"],
			"skeleton only fails on missing design data or reused layouts", c)
	check("BOT_NO_SOLUTION" in codes and "DESIGN_NO_GOAL" in codes, "skeleton is blocked until designed")
	check("DUPLICATE_LAYOUT" in codes, "reusing a template twice is caught")
	# A designer fills it in and edits the reused layouts: clean.
	var def: LevelDef = load(r.def)
	def.teaching_goal = "fixture"
	for sd in def.stages:
		sd.difficulty = 2
		sd.teaching_goal = "fixture"
		sd.solution = PackedStringArray(["to 795"])
	var v2 := LevelValidator.new()
	v2.validate_level(def)
	var left := v2.codes()
	for c in left:
		check(c == "DUPLICATE_LAYOUT", "only the reused layouts remain", c)
	for t in ["t_corridor", "t_two_tier", "t_gauntlet"]:
		var s: Stage = (load("res://scenes/stages/_templates/%s.tscn" % t) as PackedScene).instantiate()
		var g := StageGeometry.from_stage(s)
		check(g.exits.size() == 1 and g.reachable(s.spawn_point, g.exits[0], preload("res://player/player_tuning.tres")), "template %s exit reachable" % t)
		s.free()
