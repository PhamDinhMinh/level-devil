extends TestSuite
## Level 049·3 "Burnt Bridges" (docs/research/batch17_l049_design.md R49-3): the ghost does not kill; it presses every switch he pressed, at double
## speed. A gate it opened more than 2 s before he arrives is shut again for the life: the far part of his old lane is spent.

const SCENE := "res://scenes/stages/l049/s03.tscn"
const CLIMB := "dir l|to 350|jump 4|grounded|wait 3|jump 4|grounded|wait 3|jump 4|grounded|wait 3|dir r|jump 4|grounded"
const UP := CLIMB + "|to 686|hop|to 1000|grounded|dir r|to 1030|jump 3|grounded|jump 3|grounded|dir 0|wait 48|dir r|jump 4|grounded|to 1200|clear"
const SLOW := "dir r|to 440|dir 0|wait 200|dir r|to 676|dir 0|wait 200|dir r|wait 100"      # the switches pressed late (at ≈ 3.8 s and ≈ 8.3 s), the pit
const OUT := "to 720|dir 0|wait 2|jump 4|grounded|wait 2|jump 4|grounded|wait 2|jump 4|grounded|wait 2|dir l|jump 8|grounded|dir r|to 686|hop|to 1000|grounded|dir r|to 1030|jump 3|grounded|jump 3|grounded|dir 0|wait 48|dir r|jump 4|grounded|to 1200|clear"


func before_each() -> void:
	release_all()
	await super()


func _level() -> Stage:
	return await add_stage(SCENE)


func _control(s: Stage) -> bool:
	return await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 400) >= 0


func _solution() -> PackedStringArray:
	return WorldRegistry.level_def(49).stages[2].solution


func test_the_upper_lane_clears_in_life_one_and_after_the_naive_death() -> void:
	for after_death in [false, true]:
		var s := await _level()
		var bot := SolutionBot.new(get_tree(), s)
		if after_death:
			await bot.run_naive(1200.0, 600)
			check(bot.deaths == 1, "the naive run dies in the pit")
			check(await _control(s), "control returns")
			bot = SolutionBot.new(get_tree(), s)
		var r := await bot.run(PackedStringArray(UP.split("|")))
		check(r.ok and bot.deaths == 0, "the upper lane clears (%s)" % ["life 1", "with the naive ghost"][int(after_death)], r)
		s.queue_free()
		await frames(2)


func test_the_ghost_presses_his_switches_at_double_speed_and_does_not_kill() -> void:
	var s := await _level()
	var g := s.get_node("Ghost") as Ghost
	var sw1 := s.get_node("SwL1") as TrapBase
	var sw2 := s.get_node("SwL2") as TrapBase
	var bot := SolutionBot.new(get_tree(), s)
	var f0 := [Engine.get_physics_frames()]
	var t1 := [-1]
	var t2 := [-1]
	sw1.triggered.connect(func(_t: TrapBase) -> void: t1[0] = Engine.get_physics_frames() - f0[0])
	sw2.triggered.connect(func(_t: TrapBase) -> void: t2[0] = Engine.get_physics_frames() - f0[0])
	await bot.run_naive(1200.0, 600)
	check(bot.deaths == 1 and t1[0] > 0 and t2[0] > t1[0], "the naive run presses both lower switches and dies in the pit (%d, %d f)" % [t1[0], t2[0]])
	var life := [t1[0], t2[0]]
	check(await _control(s), "control returns")
	f0[0] = Engine.get_physics_frames()
	t1[0] = -1
	t2[0] = -1
	var died := [0]
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] += 1)
	await frames(40)                                            # he stands at the spawn: the ghost forms on him and passes through
	check(g.is_showing() and died[0] == 0, "the ghost passes through him: no death")
	await until(func() -> bool: return t2[0] >= 0, 240)
	var ok1: bool = t1[0] >= 0 and absi(int(t1[0]) - (30 + int(life[0]) / 2)) <= 3
	var ok2: bool = t2[0] >= 0 and absi(int(t2[0]) - (30 + int(life[1]) / 2)) <= 3
	check(ok1 and ok2, "it presses them at 0.5 s + half his own time (%d, %d f; he took %d, %d)" % [t1[0], t2[0], life[0], life[1]])
	eq(died[0], 0, "still no death")
	s.queue_free()


## A slow first life spends the far gate of its lane: in life 2 the ghost opens L2 two seconds and more before he gets there and it is shut again.
func test_a_slow_life_spends_the_far_gate_and_the_other_lane_is_still_open() -> void:
	var s := await _level()
	var l2 := s.get_node("L2") as MovingBlock
	var u1 := s.get_node("U1") as TrapBase
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray(SLOW.split("|")))
	check(bot.deaths == 1, "life 1: both switches pressed late, death in the pit")
	check(await _control(s), "control returns")
	var again := SolutionBot.new(get_tree(), s)
	var r := await again.run(PackedStringArray(SLOW.split("|")))
	check(not r.ok and again.deaths == 0 and s.player.global_position.x < 850.0, "life 2 at the same pace: the ghost opened L2 two seconds before him, he stands before the shut gate (x %.0f)" % s.player.global_position.x, r)
	eq(l2.state, TrapBase.State.AFTER, "L2 has run its one shot this life (opened by the ghost, closed again)")
	eq(u1.state, TrapBase.State.BEFORE, "the upper lane's gates are untouched")
	var out := SolutionBot.new(get_tree(), s)
	var r2 := await out.run(PackedStringArray(OUT.split("|")))
	check(r2.ok and out.deaths == 0, "up the ladder under the hole, back to the second upper switch and over the upper lane: the life is still won", r2)
	s.queue_free()


func test_the_platform_teeth_pop_at_the_top_step_and_a_hop_or_a_wait_passes_them() -> void:
	var s := await _level()
	var teeth := s.get_node("PlatformTeeth") as HiddenSpikes
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 930|hop|jump 3|grounded|jump 3|grounded|jump 4|grounded|dir 0|wait 60".split("|")))
	check(bot.deaths == 1 and teeth.trigger_count >= 1, "straight onto the platform: the teeth")
	check(await _control(s), "control returns")
	s.restart()
	await _control(s)
	var again := SolutionBot.new(get_tree(), s)
	var r := await again.run(_solution())
	check(r.ok and again.deaths == 0, "a wait on the top step, then the door", r)
	s.queue_free()
