extends TestSuite
## Level 048·5 "The Far Shore" (docs/research/batch17_l048_design.md): every kind at once. The pool's account of every piece; the upper way and where
## it joins the lower; the luck of a jump at the FAR stone (the unseen one catches it); the two doors at the shore.

const Mir := preload("res://traps/mirage.gd")
const Pool := preload("res://traps/mirage_pool.gd")


func after_each() -> void:
	release_all()
	await super()


func _stage() -> Array:
	var s: Stage = await add_stage(WorldRegistry.level_def(48).stages[4].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return [s, SolutionBot.new(get_tree(), s)]


func _sol() -> PackedStringArray:
	return QaSpec.solution(WorldRegistry.level_def(48).stages[4])


func _lines(txt: String) -> PackedStringArray:
	return PackedStringArray(txt.split("|"))


func _reflected(p: Pool, r: Rect2) -> bool:
	var sy := p.surface()
	var m := Rect2(r.position.x, 2.0 * sy - r.end.y, r.size.x, r.size.y)
	return p.reflections().any(func(q: Rect2) -> bool: return q.intersection(m).get_area() >= m.get_area() * 0.9)


func test_048_5_the_water_tells_the_truth_of_every_kind() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var p := s.get_node("Pool") as Pool
	check(_reflected(p, Rect2(312, 432, 48, 48)), "the first stone (real) is reflected")
	check(_reflected(p, Rect2(408, 432, 72, 48)), "the unseen second stone is reflected")
	check(not _reflected(p, Rect2(504, 432, 48, 48)), "the FAR third stone is not")
	check(_reflected(p, Rect2(576, 432, 72, 48)), "the NEAR fourth stone is")
	check(_reflected(p, Rect2(696, 432, 72, 48)), "the SLIDE fifth stone is reflected at its true place")
	check(not _reflected(p, Rect2(792, 432, 72, 48)), "and not where it is drawn from afar")
	check(_reflected(p, Rect2(816, 432, 72, 48)), "the sixth (real) is")
	check(not _reflected(p, Rect2(936, 432, 48, 48)), "the painted seventh is not")
	check(_reflected(p, Rect2(984, 432, 72, 48)), "the eighth (real) is")
	check(not _reflected(p, Rect2(528, 312, 48, 12)), "the FAR slab is not")
	check(not _reflected(p, Rect2(720, 312, 96, 12)), "the painted slab is not")
	check(_reflected(p, Rect2(576, 312, 144, 12)) and _reflected(p, Rect2(816, 312, 192, 12)), "the real slabs are")


func test_048_5_the_upper_way_clears_and_joins_the_lower() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var l2 := s.get_node("L2") as Mir
	var teeth := s.get_node("TeethL5") as Mir
	var r := await bot.run(_lines("dir r|to 124|jump 2|grounded|jump 2|grounded|jump 2|grounded|to 474|jump 2|grounded|to 716|jump 2|grounded|dir r|wait 20|grounded|to 1098|jump 2|grounded|to 1230|dir 0|clear"))
	check(r.ok, "stair, slabs, over the FAR slab's hole and the painted slab, through the FAR teeth, off the end onto the quay, over its teeth, the real door", r)
	check(l2.trigger_count > 0 and teeth.trigger_count > 0, "the FAR slab and the FAR teeth went on the way")
	# the join: off the third slab's end, let go, onto the SLIDE stone below (the first stage is freed first: a door looks for the stage's Nib)
	s.queue_free()
	await frames(2)
	var pair2 := await _stage()
	var s2: Stage = pair2[0]
	var bot2: SolutionBot = pair2[1]
	r = await bot2.run(_lines("dir r|to 124|jump 2|grounded|jump 2|grounded|jump 2|grounded|to 474|jump 2|grounded|to 714|wait 4|dir 0|grounded|wait 4"))
	check(r.failed_at < 0 and bot2.deaths == 0 and absf(s2.player.global_position.y - 432.0) < 2.0 and s2.player.global_position.x > 696.0 and s2.player.global_position.x < 768.0,
		"off the third slab onto the fifth stone (its true place)", s2.player.global_position)
	var sol := _sol()
	r = await SolutionBot.new(get_tree(), s2).run(_lines("to 756|jump 2|grounded|to 876|jump 2|grounded") + sol.slice(sol.find("to 1098")))
	check(r.ok, "and on along the water to the door", r)


## A running jump from the first stone at the FAR third: the unseen second stone catches it from nearly every take-off, 8 of 9 (the design's accepted discovery).
func test_048_5_a_jump_at_the_far_stone_lands_on_the_unseen_one() -> void:
	var caught := 0
	var tries := 0
	for x in range(300, 352, 6):
		var pair := await _stage()
		var s: Stage = pair[0]
		var bot: SolutionBot = pair[1]
		var r := await bot.run(_lines("dir r|to 124|jump 2|grounded|jump 2|grounded|to %d|jump 2|grounded|dir 0|wait 10" % x))
		tries += 1
		if bot.deaths == 0 and absf(s.player.global_position.y - 432.0) < 2.0 and s.player.global_position.x >= 396.0 and s.player.global_position.x <= 492.0:
			caught += 1
		s.queue_free()
		await frames(2)
	metric("048_5_far_stone_jump_caught", "%d / %d" % [caught, tries])
	check(caught >= tries - 1, "the unseen stone catches the jump at the FAR one: a discovery, not a death (%d / %d)" % [caught, tries])


func test_048_5_the_two_doors_at_the_shore() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var d1 := s.get_node("D1") as ExitDoor
	var d2 := s.get_node("D2") as ExitDoor
	check(d1.visible and not d2.visible, "from the spawn: the false door is seen, the real one is not")
	var when_shown := [Vector2.ZERO, true]
	(s.get_node("NearDoor") as Mir).changed.connect(func() -> void:
		if d2.visible and when_shown[0] == Vector2.ZERO:
			when_shown[0] = s.player.global_position
			when_shown[1] = d1.visible)
	var r := await bot.run(_sol())
	check(r.ok, "the solution ends in the real door", r)
	check(when_shown[0].x > 1100.0 and when_shown[0].x < 1140.0, "the real door showed as he came past the quay's teeth (x ≈ 1121)", when_shown[0])
	check(not when_shown[1] or when_shown[0].x < 1137.0, "the false door was gone by then, or went within the next 16 pt", when_shown)
	check(not d1.visible, "the false door is gone at the end")


func test_048_5_from_every_stone_the_door_is_reached() -> void:
	var sol := _sol()
	for start: Array in [["the first stone", "to 318"], ["the unseen second", "to 464"], ["the fourth", "to 596"], ["the fifth", "to 724"], ["the sixth", "to 872"], ["the quay", "to 1098"]]:
		var pair := await _stage()
		var s: Stage = pair[0]
		var bot: SolutionBot = pair[1]
		await bot.run(sol.slice(0, sol.find(start[1])) + PackedStringArray(["dir 0", "wait 6"]))
		check(bot.deaths == 0, "%s: reached alive" % start[0])
		var r := await SolutionBot.new(get_tree(), s).run(sol.slice(sol.find(start[1])))
		check(r.ok, "%s: from here the door is reached" % start[0], r)
		s.queue_free()
		await frames(2)
