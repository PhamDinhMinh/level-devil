extends TestSuite
## Batch 14, Level 044 S5 "Break Out" (reference L44 S5): the wall of bricks (brick_row), the door that runs (brick_door), the paddle that breaks
## (pong_paddle.break_off) and the ways that lead through.

const START := "press r|wait 4|press 0|meet 45|meet -50|meet 45|"


func _stage() -> Stage:
	return await add_stage(WorldRegistry.level_def(44).stages[4].scene)


func _run(s: Stage, route: String) -> Dictionary:
	return await SolutionBot.new(get_tree(), s).run(PackedStringArray(route.split("|")))


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


func test_the_left_half_first_is_a_way_too() -> void:
	runner.timeout_frames = 60 * 120
	for route: String in [START + "meet 5|meet -30|meet -35|meet -30|clear 300",
			"press l|wait 4|press 0|meet -45|meet 50|meet -45|meet -20|meet -40|meet -40|meet 35|meet 35|clear 300"]:
		var s := await _stage()
		var door := s.get_node("Runaway")
		var first := [0.0]
		door.triggered.connect(func(_t: TrapBase) -> void: first[0] = door.to_x, CONNECT_ONE_SHOT)
		var r := await _run(s, route)
		check(r.ok, "the left half first clears", r)
		eq(first[0], 988.0, "the door ran to the right end")
		eq(door.runs, 2, "and home again")
		await _free(s)


func test_the_right_half_first_sends_the_door_to_the_left_and_teeth_stay() -> void:
	var s := await _stage()
	var door := s.get_node("Runaway")
	var r := await _run(s, START + "meet 20|meet 40|meet 40")
	check(not r.died, "alive", r)
	eq(door.at_x, 308.0, "left end")
	eq((s.get_node("Exit") as Node2D).position, Vector2(308, 72), "the exit hangs there, from the ceiling")
	check((door.get_node("Teeth/Hazard") as Hazard).active, "teeth where it hung")
	await _free(s)


func test_a_low_brick_comes_down_and_breaks_the_paddle() -> void:
	var s := await _stage()
	var pad := s.get_node("Pad")
	var brick: Node2D = s.get_node("RowLow").bricks[3]
	s.get_node("RowLow").out(brick)
	eq(brick.now, 1, "it comes down")
	await until(func() -> bool: return brick.now == 2, 400)
	eq(pad.length, 108.0, "36 pt of 144 are off")
	near(pad.middle, 630.0, 0.1, "at the end the brick came down on")
	pad.break_off(36.0, 700.0)
	pad.break_off(36.0, 700.0)
	pad.break_off(36.0, 700.0)
	eq(pad.length, 36.0, "never less than this")
	eq(s.deaths, 0, "nobody died of it")
	await _free(s)


func test_a_touched_falling_brick_is_gone() -> void:
	var s := await _stage()
	var row := s.get_node("RowLow")
	row.out(row.bricks[0])
	await frames(30)
	check(row.bricks[0].ball_rect().position.y > 214.0, "on its way")
	row.bricks[0].ball_hit(s.player, Vector2.DOWN)
	check(not row.bricks[0].ball_rect().has_area(), "gone")
	await _free(s)


func test_from_above_a_brick_holds_for_a_while() -> void:
	var s := await _stage()
	var b: Node2D = s.get_node("RowTop").bricks[1]
	for i in 8:
		b.ball_hit(s.player, Vector2.UP)
	eq(b.now, 0, "eight touches")
	b.ball_hit(s.player, Vector2.UP)
	eq(b.now, 2, "the ninth is one too many")
	await _free(s)


func test_two_holes_at_once_count_as_one() -> void:
	var s := await _stage()
	var top := s.get_node("RowTop")
	var door := s.get_node("Runaway")
	top.out(top.bricks[1])
	top.out(top.bricks[2])
	await frames(60)
	eq(door.runs, 1, "one run")
	eq(door.at_x, 988.0, "to the far end")
	top.out(top.bricks[3])
	await frames(60)
	eq(door.at_x, 648.0, "home again after a hole on its side")
	check(not (door.get_node("Teeth/Hazard") as Hazard).active, "the teeth are in")
	await _free(s)


func test_a_death_puts_the_wall_back() -> void:
	var s := await _stage()
	var r := await _run(s, START + "meet -30|wait 300")
	check(r.died, "into the saw behind him", r)
	await until(func() -> bool: return s.player.is_active(), 180)
	await frames(2)
	for n: String in ["RowTop", "RowMid", "RowLow"]:
		eq(s.get_node(n).left(), s.get_node(n).count, "%s is whole" % n)
	eq(s.get_node("Pad").length, 144.0, "the paddle too")
	await _free(s)


func test_jump_does_nothing() -> void:
	var s := await _stage()
	press("jump")
	await frames(30)
	release("jump")
	eq(s.player.global_position, Vector2(648, 492), "he stands and waits")
	await _free(s)
