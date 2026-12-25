extends TestSuite
## Batch 18, Level 047 "Dust Devil" (our own design, docs/research/batch17_l047_design.md): the wind itself (traps/wind.gd, Player.set_wind) and
## stage 1 "Tailwind". Real inputs on real stages and on a flat fixture; fixed 60 fps.

const RUN := 244.0


func after_each() -> void:
	release_all()
	await super()


func _stage(i: int) -> Stage:
	var s: Stage = await add_stage(WorldRegistry.level_def(47).stages[i - 1].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


## A flat room with one wind over it (drift pt/s) and, if given, one shadow wall.
func _windy(drift: float, shadows: Array[Rect2] = [], solids: Array[Rect2] = []) -> Array:
	var s := Stage.new()
	s.spawn_point = Vector2(120, 576)
	s.kill_y = 760.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = ([Rect2(0, 576, 1296, 144), Rect2(0, 0, 48, 576), Rect2(1248, 0, 48, 576)] as Array[Rect2]) + solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	var w := Wind.new()
	w.name = "Wind"
	w.rect = Rect2(48, 0, 1200, 576)
	w.drift = drift
	w.shadows = shadows
	s.add_child(w)
	world.add_child(s)
	await frames(3)
	return [s, w]


func test_a_life_begins_standing_and_the_wind_takes_hold_with_the_first_press() -> void:
	var pair := await _windy(90.0)
	var s: Stage = pair[0]
	var p := s.player
	await frames(60)
	near(p.global_position.x, 120.0, 0.1, "before his first press the wind does not move him (the spawn point holds)")
	hold_dir(1)
	await frames(2)
	hold_dir(0)
	await frames(10)                 # his own run dies away first
	var x0 := p.global_position.x
	await frames(60)
	near(p.global_position.x - x0, 36.0 * 1.0, 3.0, "then a Nib who holds nothing slides at 0.4 × 90 = 36 pt/s on the ground")
	check(p.wind_frames > 50, "the wind had him most of the second", p.wind_frames)


func test_the_drift_is_added_whole_in_the_air_and_shared_on_the_ground() -> void:
	var pair := await _windy(90.0)
	var s: Stage = pair[0]
	var p := s.player
	hold_dir(1)
	await frames(30)
	var x0 := p.global_position.x
	await frames(30)
	near((p.global_position.x - x0) * 2.0, RUN + 36.0, 6.0, "running with the wind on the ground: 244 + 0.4 × 90 pt/s")
	hold_dir(0)
	await frames(20)
	# a standing jump: drift alone carries him about 39 pt
	x0 = p.global_position.x
	press("jump")
	await frames(8)
	release("jump")
	await until(func() -> bool: return p.is_on_floor(), 60)
	var drift := p.global_position.x - x0
	check(drift > 30.0 and drift < 50.0, "a standing jump drifts about 39 pt (plus the slide of its last frames)", drift)
	# a running jump: about 145 pt
	hold_dir(-1)
	await until(func() -> bool: return p.global_position.x < 300.0, 240)
	hold_dir(1)
	await frames(10)
	x0 = p.global_position.x
	press("jump")
	await frames(8)
	release("jump")
	await until(func() -> bool: return p.is_on_floor(), 60)
	var run := p.global_position.x - x0
	check(run > 135.0 and run < 160.0, "a running jump with the wind carries about 145 pt", run)
	metric("wind90_standing_jump_pt", snappedf(drift, 0.1))
	metric("wind90_running_jump_pt", snappedf(run, 0.1))


func test_against_the_wind_he_still_walks_and_nothing_pins_him() -> void:
	var pair := await _windy(-180.0)
	var s: Stage = pair[0]
	var p := s.player
	hold_dir(1)
	await frames(30)
	var x0 := p.global_position.x
	await frames(30)
	near((p.global_position.x - x0) * 2.0, RUN - 72.0, 6.0, "against 180 on the ground he walks at 244 − 72 pt/s: the strongest wind of the level never pins him")


func test_the_lee_of_a_wall_is_still_air_and_changes_sides_with_a_turn() -> void:
	var wall := Rect2(600, 480, 48, 96)
	var pair := await _windy(90.0, [wall] as Array[Rect2], [wall] as Array[Rect2])
	var s: Stage = pair[0]
	var w: Wind = pair[1]
	eq(w.lees(), [Rect2(648, 480, 192, 96)] as Array[Rect2], "a wall of 96 casts a lee of 192 downwind, from its foot to its top")
	check(w.in_lee(Vector2(700, 558)) and not w.in_lee(Vector2(560, 558)) and not w.in_lee(Vector2(700, 400)), "in the lee: downwind, below the wall's top")
	eq(w.drift_at(Vector2(700, 558)), 0.0, "no drift in the lee")
	eq(w.drift_at(Vector2(560, 558)), 90.0, "the full drift beside it")
	w.turn()
	await frames(20)
	eq(w.lees(), [Rect2(408, 480, 192, 96)] as Array[Rect2], "turned, the lee is on the other side")
	near(w.now, -90.0, 0.1, "the turn ramps the drift round within 20 frames (1200 pt/s²)")
	eq(w.turns, 1, "one turn counted")


func test_a_started_gust_ramps_blows_its_time_and_ramps_down() -> void:
	var pair := await _windy(0.0)
	var s: Stage = pair[0]
	var w: Wind = pair[1]
	w.drift = 150.0
	w.start = Wind.Start.FIRED
	w.duration = 1.0
	w.reset()
	await frames(2)
	eq(w.now, 0.0, "a FIRED wind is still before it fires")
	eq(w.grain_count(), 0, "and draws no grains")
	w.fire()
	await frames(4)
	check(w.now > 0.0 and w.now < 150.0, "it ramps (not there at once)", w.now)
	await frames(6)
	near(w.now, 150.0, 0.1, "at full strength after about 8 frames")
	check(w.grain_count() >= 2 * 25, "two grains per module at 150", w.grain_count())
	await seconds(1.0)
	check(w.now < 150.0, "after its second it ramps down", w.now)
	await frames(10)
	eq(w.now, 0.0, "and is still again")
	eq(w.state, TrapBase.State.AFTER, "a gust that has blown is AFTER")
	s.reset_stage()
	await frames(2)
	eq(w.state, TrapBase.State.BEFORE, "reset: BEFORE again, still")
	eq(w.now, 0.0, "no drift after the reset")


## ---- stage 1 Tailwind -----------------------------------------------------------------------------------------------------------------------

func test_s1_the_wall_cannot_be_jumped_from_the_floor_a_lesson_not_a_death() -> void:
	var s := await _stage(1)
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray("dir r|to 338|jump 2|dir 0|grounded|dir r|to 452|jump 8|grounded|to 620|jump 8|grounded|wait 30".split("|")))
	check(bot.deaths == 0, "jumping at the wall from the flat floor kills nobody", r)
	check(s.player.global_position.x < 720.0, "he is pressed back before the wall", s.player.global_position.x)


func test_s1_second_way_over_the_wall_a_jump_from_the_step_holding_right() -> void:
	var s := await _stage(1)
	var sd := WorldRegistry.level_def(47).stages[0]
	var sol := sd.solution
	var tail := sol.slice(sol.find("to 1040"))
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray("dir r|to 338|jump 2|dir 0|grounded|dir r|to 452|jump 8|grounded|to 650|jump 8|grounded|dir r|wait 2|jump 10|grounded".split("|")) + tail)
	check(r.ok and bot.deaths == 0, "from the step, a jump against the wall's face while holding Right rides up it and over: the door", r)


func test_s1_no_grains_in_the_lee_and_the_slide_stops_there() -> void:
	var s := await _stage(1)
	var w := s.get_node("Wind") as Wind
	check(w.in_lee(Vector2(800, 558)) and not w.in_lee(Vector2(980, 558)), "the lee of the wall is 768–960")
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 338|jump 2|dir 0|grounded|dir r|to 452|jump 8|grounded|to 650|jump 8|grounded|to 706|dir 0|wait 3|jump 10|dir r|grounded|to 800|dir 0".split("|")))
	var x0 := s.player.global_position.x
	await frames(60)
	near(s.player.global_position.x, x0, 1.0, "standing in the lee he does not slide")
