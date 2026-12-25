extends TestSuite
## Level 047·5 "Dust to Dust": the sand fronts (traps/sand_front.gd), the lee against them, the column to the door, the expert's way.

func after_each() -> void:
	release_all()
	await super()


func _stage() -> Stage:
	var s: Stage = await add_stage(WorldRegistry.level_def(47).stages[4].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


func test_a_front_is_released_by_his_place_crosses_at_its_speed_and_hides_the_picture() -> void:
	var s := await _stage()
	var f1 := s.get_node("Front1") as SandFront
	var p := s.player
	eq(f1.state, TrapBase.State.BEFORE, "not released")
	check(is_nan(f1.front), "no band yet")
	hold_dir(1)
	await until(func() -> bool: return f1.trigger_count > 0, 240)
	hold_dir(-1)                     # back from the edge: the slide would take him into the dip
	check(f1.moving, "passing x 480 releases it")
	near(f1.front, 1944.0, 2.0, "it comes in at the far wall, outside the view")
	var x0 := f1.front
	await frames(60)
	hold_dir(0)
	near(x0 - f1.front, 150.0, 1.0, "150 pt/s to the left")
	eq(f1.band().size.x, 180.0, "180 wide")
	var dust := f1.get_node("Dust") as Node2D
	check(dust.visible and dust.z_index == 2, "the dust is drawn over the room and under Nib")
	# wait for it at the pit's near edge: it pushes a standing Nib left (the ground share) and covers him
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 492|grounded|dir 0|wait 2|jump 8|dir r|grounded|to 850|dir r|wait 1|jump 8|grounded|dir 0|wait 2|jump 8|dir r|grounded|to 1100|dir 0".split("|")))
	await until(func() -> bool: return f1.covered > 0, 600)
	check(f1.covered > 0, "the band reaches him")
	var xa := p.global_position.x
	await frames(30)
	check(p.global_position.x < xa - 20.0, "inside it a Nib who holds nothing is pushed left (0.4 × 150)", xa - p.global_position.x)
	await until(func() -> bool: return not f1.band().has_point(Wind.middle(p)), 240)
	check(f1.covered > 60 and f1.covered < 140, "he was in the dust 1.2 s, and longer for being pushed along with it", f1.covered)
	await until(func() -> bool: return f1.state == TrapBase.State.AFTER, 900)
	eq(f1.state, TrapBase.State.AFTER, "gone once it has left the room")
	s.reset_stage()
	await frames(2)
	check(f1.state == TrapBase.State.BEFORE and is_nan(f1.front), "reset: no band")


func test_the_lee_of_the_wall_holds_against_the_front() -> void:
	var s := await _stage()
	var f1 := s.get_node("Front1") as SandFront
	var p := s.player
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 492|grounded|dir 0|wait 2|jump 8|dir r|grounded|to 850|dir 0".split("|")))
	await until(func() -> bool: return f1.covered > 0, 900)
	var x0 := p.global_position.x
	await frames(60)
	near(p.global_position.x, x0, 0.5, "in the lee the band pushes nobody")
	check(f1.lees().size() == 1 and f1.lees()[0].has_point(Vector2(852, 558)), "the lee for the front is left of the wall")


func test_the_room_is_shown_again_when_he_dies_in_the_dust() -> void:
	var s := await _stage()
	var f1 := s.get_node("Front1") as SandFront
	var bot := SolutionBot.new(get_tree(), s)
	var sd := WorldRegistry.level_def(47).stages[4]
	# the wrong route that dies in the pit inside the dust
	var w: Dictionary = QaSpec.wrong_routes("l047_s05")[2]
	await bot.run(PackedStringArray(w.route))
	check(bot.deaths >= 1, "the route dies in the dust", w.label)
	check(not f1._shown, "the room was shown at the death")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 300)
	check(f1._shown and is_nan(f1.front), "a new life: the dust is away, the room plain")
	check(sd.naive_dies == false, "the naive run is stuck in the dip and alive: declared so")


func test_the_experts_way_the_144_with_the_wind_and_the_column_before_the_second_front() -> void:
	var s := await _stage()
	var f2 := s.get_node("Front2") as SandFront
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray("dir r|to 464|jump 8|grounded|to 850|dir r|wait 1|jump 8|grounded|dir 0|wait 2|jump 8|dir r|grounded|to 1270|jump 8|grounded|to 1656|stay 1656 46|dir r|to 1720|grounded|to 1840|clear".split("|")))
	check(r.ok and bot.deaths == 0, "over the dip with the wind, the pit before the first front, up the column before the second: the door", r)
	check(f2.trigger_count > 0, "the second front was released on the way")
	metric("s5_expert_clear_s", snappedf(r.frames / 60.0, 0.01))


func test_the_window_of_the_144_jump_meets_the_tier_floor() -> void:
	runner.timeout_frames = 60 * 60 * 10
	var good := 0
	for dx in range(-36, 37, 3):
		var s := await _stage()
		var bot := SolutionBot.new(get_tree(), s)
		await bot.run(PackedStringArray(("dir r|to %d|jump 8|grounded|wait 5" % (464 + dx)).split("|")))
		if bot.deaths == 0 and s.player.global_position.x > 614.0 and s.player.global_position.y < 580.0:
			good += 1
		s.queue_free()
		await frames(2)
	var window_f := int(floor(good * 3.0 / 292.0 * 60.0))      # he runs at 244 + 48 on the ground
	metric("s5_dip_jump_window_f", window_f)
	check(window_f >= 5, "the 144 with the tailwind is the stage's one precise action: at least 5 frames (D7 floor)", window_f)
