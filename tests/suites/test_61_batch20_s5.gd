extends TestSuite
## Level 049·5 "Family Reunion" (docs/research/batch17_l049_design.md R49-5): two ghosts (the last life forwards, the one before backwards) and a
## door that is shut while any of them is in the room. The bot word `ghost_gone`, the 30 s cap, the memory ceiling.

const SCENE := "res://scenes/stages/l049/s05.tscn"
const UP := "dir l|to 350|jump 4|grounded|wait 3|jump 4|grounded|wait 3|jump 4|grounded|wait 3|dir r|jump 4|grounded|to 376|jump 4|grounded|jump 4|grounded|jump 4|grounded|to 900|hop|to 1040|hop|dir 0|ghost_gone|to 1212|clear"


func before_each() -> void:
	release_all()
	await super()


func _level() -> Stage:
	return await add_stage(SCENE)


func _control(s: Stage) -> bool:
	return await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 400) >= 0


func _solution() -> PackedStringArray:
	return WorldRegistry.level_def(49).stages[4].solution


func _door(s: Stage) -> ExitDoor:
	return s.get_node("Exit") as ExitDoor


func test_the_top_lane_is_a_second_way_in_life_one() -> void:
	var s := await _level()
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray(UP.split("|")))
	check(r.ok and bot.deaths == 0, "over the top lane and off its end to the door", r)
	s.queue_free()


func test_the_door_is_open_in_life_one_and_shut_while_a_ghost_is_due() -> void:
	var s := await _level()
	var door := _door(s)
	var a := s.get_node("GhostA") as Ghost
	check(not door.is_shut(), "life 1: the door is open from the start")
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run_naive(1212.0, 600)
	check(bot.deaths == 1, "the naive run dies in the pit")
	check(await _control(s), "control returns")
	hold_dir(-1)                                              # he steps off the spawn: the ghost forms there
	check(door.is_shut() and a.pending() and not a.is_showing(), "life 2, before the ghost has even appeared: the door is shut")
	check(door.sprite.self_modulate != Color.WHITE, "and drawn shut")
	await until(func() -> bool: return a.phase == Ghost.Phase.DONE, 400)
	hold_dir(0)
	check(door.is_shut(), "the moment the ghost has faded it is still shut")
	var opened := await until(func() -> bool: return not door.is_shut(), 40)
	near(float(opened), 18.0, 2.0, "it opens 0.3 s later")
	check(door.sprite.self_modulate == Color.WHITE, "and is drawn open")
	s.queue_free()


func test_reaching_the_shut_door_does_nothing_and_the_solution_waits_for_it() -> void:
	var s := await _level()
	var door := _door(s)
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 500|dir 0|wait 600|dir r|wait 70".split("|")))      # a long first life: its ghost stands at 500 for 10 s
	check(bot.deaths == 1, "life 1 dies after a long stop")
	check(await _control(s), "control returns")
	var cleared := [false]
	s.cleared.connect(func(_s: Stage) -> void: cleared[0] = true)
	var fast := SolutionBot.new(get_tree(), s)
	var sol := _solution()
	var rush := sol.slice(0, sol.find("ghost_gone"))
	rush.append_array(PackedStringArray(["to 1212", "dir 0", "wait 20"]))
	await fast.run(rush)
	check(fast.deaths == 0 and not cleared[0] and door.is_shut() and absf(s.player.global_position.x - 1212.0) < 16.0,
		"he stands in the shut door and nothing happens", {"x": s.player.global_position.x, "shut": door.is_shut()})
	var rest := SolutionBot.new(get_tree(), s)
	var r := await rest.run(PackedStringArray(["ghost_gone", "clear"]))      # he stands in the door: it takes him once it opens
	check(r.ok, "ghost_gone waits until the last ghost has faded, then the door takes him", r)
	s.queue_free()


func test_life_three_has_two_ghosts_on_their_own_lives_and_the_door_waits_for_the_longer() -> void:
	var s := await _level()
	var door := _door(s)
	var a := s.get_node("GhostA") as Ghost
	var b := s.get_node("GhostB") as Ghost
	# life 1: the floor with a stop (long); life 2: straight into the pit (short)
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 500|dir 0|wait 90|dir r|wait 70".split("|")))
	check(bot.deaths == 1, "life 1 dies after a stop at 500")
	check(await _control(s), "control returns")
	var n1 := int(s.recorder.life(1).n)
	var bot2 := SolutionBot.new(get_tree(), s)
	await bot2.run_naive(1212.0, 600)
	check(bot2.deaths == 1, "life 2 dies in the pit")
	check(await _control(s), "control returns")
	var n2 := int(s.recorder.life(1).n)
	check(n1 > n2 + 60, "the first life was the longer one (%d vs %d frames)" % [n1, n2])
	eq(s.recorder.lives.size(), 2, "two lives are kept")
	check(s.recorder.bytes() <= 72 * 1024, "within 72 KB (%d)" % s.recorder.bytes())
	hold_dir(-1)                                         # he keeps to the left wall: off both paths
	await until(func() -> bool: return a.is_showing() and b.is_showing(), 60)
	check(a.is_showing() and b.is_showing(), "both ghosts are in the room")
	check(b.feet.x > 500.0 and a.feet.x < 450.0, "A runs life 2 forwards from the spawn, B comes back from life 1's death (A %.0f, B %.0f)" % [a.feet.x, b.feet.x])
	await until(func() -> bool: return a.phase == Ghost.Phase.DONE, 400)
	check(door.is_shut() and b.is_showing(), "A is gone, B is still in the room: the door stays shut")
	await until(func() -> bool: return b.phase == Ghost.Phase.DONE, 600)
	await until(func() -> bool: return not door.is_shut(), 40)
	check(not door.is_shut(), "the door opens after the longer ghost")
	hold_dir(0)
	s.queue_free()


func test_a_ghost_in_this_stage_is_cut_at_thirty_seconds() -> void:
	var s := await _level()
	runner.timeout_frames = maxi(runner.timeout_frames, 60 * 90)
	var a := s.get_node("GhostA") as Ghost
	eq(a.max_time, 30.0, "the stage caps its ghosts at 30 s")
	check(await run_to(s.player, 500.0), "he walks to x 500")
	hold_dir(0)
	await frames(60 * 32)
	s.player.die(&"test")
	check(await _control(s), "control returns after a 32 s life")
	hold_dir(-1)                                              # off the spawn, where the ghost forms, and away from where it stands
	await until(func() -> bool: return a.is_showing(), 60)
	var f0 := Engine.get_physics_frames()
	await until(func() -> bool: return a.phase == Ghost.Phase.DONE, 60 * 35)
	hold_dir(0)
	var lasted := Engine.get_physics_frames() - f0
	check(lasted <= 30 * 60 + 15 and lasted >= 30 * 60 - 2, "it replays 30 s of it, then fades (%d f)" % lasted)
	s.queue_free()
