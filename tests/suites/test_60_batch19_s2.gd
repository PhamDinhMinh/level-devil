extends TestSuite
## Level 048·2 "Look Closer" (docs/research/batch17_l048_design.md): NEAR pieces on the real stage. What shows itself, when, and how far ahead;
## the slab over the gap as the second way; from every floor the door is reached.

const Mir := preload("res://traps/mirage.gd")


func after_each() -> void:
	release_all()
	await super()


func _stage() -> Array:
	var s: Stage = await add_stage(WorldRegistry.level_def(48).stages[1].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return [s, SolutionBot.new(get_tree(), s)]


func _sol() -> PackedStringArray:
	return QaSpec.solution(WorldRegistry.level_def(48).stages[1])


func _lines(txt: String) -> PackedStringArray:
	return PackedStringArray(txt.split("|"))


func test_048_2_the_first_teeth_show_two_steps_from_the_spawn_96_ahead() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var t1 := s.get_node("T1") as Mir
	check(not t1.present[0], "at the spawn the teeth are not there")
	hold_dir(1)
	var frames_seen := await until(func() -> bool: return t1.present[0], 120)
	var at := s.player.global_position.x
	release_all()
	check(frames_seen >= 0 and at < 150.0 and at > 130.0, "they show when his middle is 96 pt from them (at x ≈ 144)", at)
	metric("048_2_t1_shows_at_x", snappedf(at, 0.1))
	metric("048_2_t1_frames_to_react", int((240.0 - 9.0 - at) / 244.0 * 60.0))
	check((240.0 - 9.0 - at) / 244.0 * 60.0 >= 20.0, "a runner has at least 20 frames to hop them")


func test_048_2_the_stone_over_the_gap_shows_before_the_edge() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var n1 := s.get_node("N1") as Mir
	await bot.run(_lines("dir r|to 200|jump 2|grounded|to 340|dir 0|wait 4"))
	check(not n1.present[0], "20 pt before the point it is still not there (the gap looks 192)")
	await bot.run(_lines("to 366|dir 0|wait 2"))
	check(n1.present[0] and s.player.is_on_floor() and s.player.global_position.x < 384.0, "it shows while he still stands on the floor, 18 pt before the edge")


func test_048_2_the_far_landing_goes_at_take_off_and_the_slab_is_the_second_way() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var f2 := s.get_node("F2") as Mir
	var u := s.get_node("U") as Mir
	var sol := _sol()
	# the slab: up the rungs at the floor's start, along the slab, hop its 48 hole (the FAR part goes 48 before his feet), drop onto the far floor
	var r := await bot.run(sol.slice(0, sol.find("to 710")) + _lines("to 580|dir 0|wait 3|jump 2|wait 20|grounded|jump 2|dir r|wait 12|dir 0|grounded|to 652|jump 2|grounded|to 900|jump 2|grounded|dir r|wait 25|dir 0|grounded|wait 4"))
	check(r.failed_at < 0 and bot.deaths == 0, "over the slab, over its hole, off its end onto the far floor", r)
	check(u.trigger_count > 0, "the slab's FAR part went as he came (and is back now that he is 60 away again)")
	check(s.player.global_position.x > 1080.0 and s.player.global_position.y > 570.0, "he stands on the far floor", s.player.global_position)
	check(f2.trigger_count > 0, "the far landing lie went as he came down beside it")
	var again := SolutionBot.new(get_tree(), s)
	r = await again.run(_lines("to 1110|dir r|wait 1|jump 2|grounded|to 1222|dir 0|clear"))
	check(r.ok, "and the door is reached", r)


func test_048_2_from_every_floor_the_door_is_reached() -> void:
	var sol := _sol()
	for start: Array in [["the first floor", "to 356"], ["the middle floor", "to 710"], ["the far floor", "to 1112"]]:
		var pair := await _stage()
		var s: Stage = pair[0]
		var bot: SolutionBot = pair[1]
		var head := sol.slice(0, sol.find(start[1]))
		if not head.is_empty():
			await bot.run(head + PackedStringArray(["dir 0", "wait 10"]))
		check(bot.deaths == 0, "%s: reached alive" % start[0])
		var r := await SolutionBot.new(get_tree(), s).run(sol.slice(sol.find(start[1])))
		check(r.ok, "%s: from here the door is reached" % start[0], r)
		s.queue_free()
		await frames(2)


func test_048_2_the_landing_teeth_show_as_he_lands_with_time_to_hop() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var t2 := s.get_node("T2") as Mir
	var sol := _sol()
	var shown_at := [INF]
	t2.shown.connect(func(_i: int) -> void: shown_at[0] = s.player.global_position.x)
	await bot.run(sol.slice(0, sol.find("to 1112")) + PackedStringArray(["dir 0", "wait 2"]))
	check(t2.present[0], "the teeth on the far floor are there once he has landed")
	var frames_left: float = (1152.0 - 9.0 - float(shown_at[0])) / 244.0 * 60.0
	metric("048_2_t2_shows_at_x", snappedf(float(shown_at[0]), 0.1))
	metric("048_2_t2_frames_to_hop", int(frames_left))
	check(frames_left >= 12.0, "a runner who lands has at least 12 frames before the teeth", frames_left)
