extends TestSuite
## Every Level 001 stage (batch 1 design) must be clearable with real input, with zero deaths,
## through the intended route (StageDef.solution played by SolutionBot).

func _play(i: int) -> Dictionary:
	# production stages (R3 redesign): route() plays the production StageDef.solution
	var s := await add_stage(WorldRegistry.level_def(1).stages[i - 1].scene)
	var res := {"cleared": false, "deaths": 0, "frames": 0}
	s.cleared.connect(func(_s: Stage) -> void: res.cleared = true)
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: res.deaths += 1)
	var f0 := Engine.get_physics_frames()
	await route(i, s.player)
	await until(func() -> bool: return res.cleared or res.deaths > 0, 90)
	res.frames = Engine.get_physics_frames() - f0
	res.player_pos = s.player.global_position
	res.stage = s
	return res


func _assert_clear(i: int) -> Dictionary:
	var r := await _play(i)
	eq(r.deaths, 0, "S0%d route: no deaths" % i)
	check(r.cleared, "S0%d route: stage cleared through the exit" % i, r.player_pos)
	metric("s0%d_clear_time_s" % i, snappedf(r.frames / FPS, 0.01))
	return r


func test_stage_01_route() -> void:
	await _assert_clear(1)


func test_stage_02_route() -> void:
	await _assert_clear(2)


func test_stage_03_route() -> void:
	await _assert_clear(3)


func test_stage_04_route() -> void:
	var r := await _assert_clear(4)
	check((r.stage.get_node("Wave") as TrapBase).trigger_count == 1, "S04: the wave chased the runner once")
	eq((r.stage.get_node("Pillar") as TrapBase).trigger_count, 0, "S04: the pillar only sinks under a Nib who stops on it")


func test_stage_05_route() -> void:
	var r := await _assert_clear(5)
	var mx: MovingExit = r.stage.get_node("Door")
	eq(mx.hop_index, 1, "S05: the door hopped down before being reached")
	for n in ["Wave1", "Wave2", "D1"]:
		check((r.stage.get_node(n) as TrapBase).state != TrapBase.State.BEFORE, "S05: %s fired during the run" % n)
