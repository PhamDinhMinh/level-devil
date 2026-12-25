extends TestSuite
## Level 047·4 "Don't Stop": the wind turns round whenever his hands leave Left and Right for 0.3 s (Wind.turn_on_still).

func after_each() -> void:
	release_all()
	await super()


func _stage() -> Stage:
	var s: Stage = await add_stage(WorldRegistry.level_def(47).stages[3].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


func test_a_change_of_direction_never_turns_the_wind_a_stand_of_18_frames_does() -> void:
	var s := await _stage()
	var w := s.get_node("Wind") as Wind
	hold_dir(1)
	await frames(20)
	for gap in [1, 2, 3]:
		hold_dir(0)
		await frames(gap)
		hold_dir(-1)
		await frames(6)
		hold_dir(0)
		await frames(gap)
		hold_dir(1)
		await frames(6)
	eq(w.turns, 0, "releases of one to three frames between presses never turn it")
	hold_dir(0)
	await frames(17)
	eq(w.turns, 0, "17 frames of nothing: not yet")
	await frames(2)
	eq(w.turns, 1, "18 frames (0.3 s): it turns")
	near(w.want, -150.0, 0.1, "round to −150")
	await frames(18)
	eq(w.turns, 2, "and again, every 0.3 s he goes on standing")
	hold_dir(1)
	await frames(3)
	hold_dir(0)
	press("jump")
	await frames(3)
	release("jump")
	await frames(16)
	eq(w.turns, 3, "a jump on the spot is standing too: his hands, not his feet")


func test_the_lee_and_the_ball_change_sides_with_the_turn() -> void:
	var s := await _stage()
	var w := s.get_node("Wind") as Wind
	var ball := s.get_node("Ball") as BouncingBall
	eq(w.lees(), [Rect2(672, 504, 144, 72)] as Array[Rect2], "with the wind to the right the lee is right of the wall")
	eq(w.drift_at(ball.pos), 0.0, "the ball rests in it")
	await frames(60)
	near(ball.pos.x, 696.0, 0.1, "and does not move")
	w.turn()
	await frames(20)
	eq(w.lees(), [Rect2(480, 504, 144, 72)] as Array[Rect2], "turned: the lee is left of the wall, over the step")
	near(w.drift_at(ball.pos), -150.0, 0.1, "the wind is on the ball now")
	await frames(30)
	near(ball.pos.x, 696.0, 0.5, "it is against the wall already: it stays")


## The words of SolutionBot without its wait for the door at the end (a standing Nib turns the wind every 0.3 s).
func _do(s: Stage, line: String) -> void:
	var p := s.player
	for c in SolutionBot.parse(PackedStringArray(line.split("|"))):
		var n := float(c.args[0]) if c.args.size() > 0 and String(c.args[0]).is_valid_float() else 0.0
		match c.op:
			"dir":
				hold_dir({"r": 1, "l": -1, "0": 0}[c.args[0]])
			"to":
				var dir := 1 if n > p.global_position.x else -1
				hold_dir(dir)
				await until(func() -> bool: return not p.is_active() or (p.global_position.x - n) * dir >= 0.0, 300)
			"wait", "still":
				if c.op == "still":
					hold_dir(0)
				await frames(int(n))
			"jump":
				press("jump")
				await frames(int(n))
				release("jump")
			"grounded":
				await frames(1)
				await until(func() -> bool: return not p.is_active() or p.is_on_floor(), 240)


func test_the_second_way_two_stops_on_the_step() -> void:
	var s := await _stage()
	var w := s.get_node("Wind") as Wind
	await _do(s, "dir r|to 270|jump 8|grounded|to 500|jump 8|grounded|dir 0|wait 33")
	eq(w.turns, 1, "a stop on the step turns the wind (at 18 frames)")
	near(w.now, -150.0, 10.0, "it blows to the left now (ramped round in the 15 frames after the turn)")
	await _do(s, "still 4")
	eq(w.turns, 2, "a second stop turns it back (36 frames of standing)")
	await _do(s, "dir r|wait 16")
	near(w.now, 150.0, 0.1, "to the right again")
	var bot := SolutionBot.new(get_tree(), s)
	var sd := WorldRegistry.level_def(47).stages[3]
	var sol := sd.solution
	var r := await bot.run(sol.slice(sol.find("dir 0", 6)))
	check(r.ok and bot.deaths == 0, "then the same way: up the wall's face, past the ball, pit 2 with the tailwind, door", r)
	eq(w.turns, 2, "no third turn on the way")


func test_the_solution_never_stops_and_the_wind_never_turns() -> void:
	var s := await _stage()
	var w := s.get_node("Wind") as Wind
	var sd := WorldRegistry.level_def(47).stages[3]
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(sd.solution)
	check(r.ok, "the solution clears", r)
	eq(w.turns, 0, "not one frame of standing on the way: the wind never turned")


func test_against_the_turned_wind_the_wall_is_passed_but_the_last_pit_is_not() -> void:
	var s := await _stage()
	var w := s.get_node("Wind") as Wind
	var p := s.player
	await _do(s, "dir r|to 270|jump 8|grounded|to 500|jump 8|grounded|dir 0|wait 26|jump 8|dir r|grounded|wait 20")
	eq(w.turns, 1, "one stop")
	check(p.is_active() and p.global_position.x > 624.0, "holding Right he still gets over the wall against the wind (244 − 150 in the air)", p.global_position)
	var deaths := s.deaths
	await _do(s, "to 900|jump 8|grounded|wait 30")
	eq(s.deaths, deaths + 1, "the last pit against the wind: 64 pt of jump, the pit")
