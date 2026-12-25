extends TestSuite
## Level 047·2 "Hold On": three gusts from three identical ledge edges, the low way with the ball the fourth gust rolls (traps/bouncing_ball.gd wind_push).

func after_each() -> void:
	release_all()
	await super()


func _stage() -> Stage:
	var s: Stage = await add_stage(WorldRegistry.level_def(47).stages[1].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


func test_the_first_edge_catches_every_jump_from_before_the_line() -> void:
	# whoever jumps for the gap from anywhere in the last 48 pt before the line starts the gust in the air and falls short, or lands back on the ledge
	runner.timeout_frames = 60 * 60 * 10
	var caught := 0
	for x0 in range(288, 337, 8):
		var s := await _stage()
		var g := s.get_node("Gust1") as Wind
		var bot := SolutionBot.new(get_tree(), s)
		await bot.run(PackedStringArray(("dir r|to %d|jump 8|grounded|wait 90" % x0).split("|")))
		check(g.trigger_count > 0, "take-off at %d: the gust fires (the zone is 144 high)" % x0)
		var over := bot.deaths == 0 and s.player.global_position.x > 432.0 and s.player.global_position.y < 440.0
		check(not over, "take-off at %d: he does not reach the second ledge" % x0, {"x": s.player.global_position.x, "deaths": bot.deaths})
		if not over:
			caught += 1
		s.queue_free()
		await frames(2)
	metric("s2_early_jumps_caught", caught)


func test_the_gusts_fire_once_a_life_and_are_still_between() -> void:
	var s := await _stage()
	var g1 := s.get_node("Gust1") as Wind
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 318|dir 0|wait 72|dir l|to 250|dir r|to 318|dir 0|wait 10".split("|")))
	eq(g1.trigger_count, 1, "the first edge fires once (back and forth over it does not fire it again)")
	eq(g1.now, 0.0, "the room is still again after its second")
	eq(g1.grain_count(), 0, "no grains in still air")
	s.reset_stage()
	await frames(2)
	eq(g1.state, TrapBase.State.BEFORE, "a new life: armed again")


func test_the_low_way_clears_waiting_in_the_stones_lee() -> void:
	var s := await _stage()
	var p := s.player
	var ball := s.get_node("Ball") as BouncingBall
	var g4 := s.get_node("Gust4") as Wind
	eq(g4.lees(), [Rect2(744, 528, 96, 48)] as Array[Rect2], "the stone casts the gust's one lee, in front of it")
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray("dir l|to 72|grounded|dir r|to 324|jump 8|grounded|to 564|jump 8|grounded|dir r|to 800|dir 0|wait 90|dir l|to 752|dir r|wait 5|jump 8|grounded|jump 8|grounded|to 1080|jump 8|grounded|dir 0|wait 2|jump 8|dir r|grounded|dir l|to 1170|jump 8|grounded|to 1056|clear 200".split("|")))
	check(r.ok and bot.deaths == 0, "down the shaft, two tooth strips, the lee of the stone while the gust blows and the ball comes, over the stone and the ball, the stairs, the door", r)
	check(g4.trigger_count > 0, "landing east of the teeth started the gust against him")
	near(ball.pos.x, 912.0, 1.0, "the ball rolled with the gust and stopped against the stone")
	check(absf(ball.vel.x) < 1.0, "it rests again", ball.vel.x)
	check(ball.rolled > 150.0, "it rolled a long way", ball.rolled)
	metric("s2_ball_rolled_pt", snappedf(ball.rolled, 1.0))


func test_the_ball_rolls_only_with_grains_and_rolls_out_in_still_air() -> void:
	var s := await _stage()
	var ball := s.get_node("Ball") as BouncingBall
	await frames(60)
	near(ball.pos.x, 1080.0, 0.1, "at rest from frame 0, nothing blows")
	eq(ball.state, TrapBase.State.BEFORE, "it is no trap that fires")
	var g1 := s.get_node("Gust1") as Wind
	g1.fire()
	await seconds(0.5)
	check(ball.vel.x < -100.0, "a gust against the room rolls it left", ball.vel.x)
	await seconds(1.5)
	eq(ball.vel.x, 0.0, "after the second it rolls out in still air (300 pt/s²)")
	check(ball.pos.x < 1080.0 - 100.0 and ball.pos.x >= 912.0, "and rests between the stone and where it stood", ball.pos.x)
	s.reset_stage()
	await frames(2)
	near(ball.pos.x, 1080.0, 0.1, "reset: back where it was")
