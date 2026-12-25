extends TestSuite
## Level 048·3 "Still Waters" (docs/research/batch17_l048_design.md): the pool (traps/mirage_pool.gd) shows the truth and kills; the painted and the
## unseen pieces; the two ways over the first half.

const Pool := preload("res://traps/mirage_pool.gd")


func after_each() -> void:
	release_all()
	await super()


func _stage() -> Array:
	var s: Stage = await add_stage(WorldRegistry.level_def(48).stages[2].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return [s, SolutionBot.new(get_tree(), s)]


func _sol() -> PackedStringArray:
	return QaSpec.solution(WorldRegistry.level_def(48).stages[2])


func _lines(txt: String) -> PackedStringArray:
	return PackedStringArray(txt.split("|"))


func _reflected(p: Pool, r: Rect2) -> bool:
	var sy := p.surface()
	var m := Rect2(r.position.x, 2.0 * sy - r.end.y, r.size.x, r.size.y)
	return p.reflections().any(func(q: Rect2) -> bool: return q.intersection(m).get_area() >= m.get_area() * 0.9)


func test_048_3_the_water_reflects_what_is_really_there() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var p := s.get_node("Pool") as Pool
	check(p.reflections().size() >= 8, "the pool has a picture in it (%d rects)" % p.reflections().size())
	check(_reflected(p, Rect2(336, 432, 48, 48)), "the unseen stone is reflected")
	for x in [480, 624, 768]:
		check(_reflected(p, Rect2(x, 432, 48, 48)), "the stone at %d is reflected" % x)
	check(_reflected(p, Rect2(912, 432, 72, 48)), "the last stone is reflected")
	check(not _reflected(p, Rect2(1008, 432, 48, 48)), "the painted lip is not reflected")
	for q in p.reflections():
		check(q.position.y >= p.surface() - 0.01 and q.end.y <= p.rect.end.y + 0.01 and q.position.x >= p.rect.position.x - 0.01 and q.end.x <= p.rect.end.x + 0.01,
			"every reflection lies inside the water %s" % q)
	# the slabs: the real ones have a picture, the painted one has none
	check(_reflected(p, Rect2(336, 312, 96, 12)) and _reflected(p, Rect2(480, 312, 144, 12)), "the real slabs are reflected")
	check(not _reflected(p, Rect2(672, 312, 144, 12)), "the painted slab is not")
	check(not p.get_node("Water").is_processing() and not p.get_node("Water").is_physics_processing(), "the picture is drawn once, no per-frame work")


func test_048_3_the_water_kills_24_under_and_the_stones_hold() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var died := [&""]
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: died[0] = c)
	await bot.run(_lines("dir r|to 172|jump 2|grounded|jump 2|grounded|to 400|dir 0|wait 90"))
	eq(died[0], &"fall", "off the unseen stone into the water: a death by falling")
	var y := [INF]
	s.queue_free()
	await frames(2)
	var pair2 := await _stage()
	var s2: Stage = pair2[0]
	var gone := [false]
	s2.player_died.connect(func(_s: Stage, _c: StringName) -> void: gone[0] = true)
	var deep := func() -> void:
		if s2.player.is_active() and not gone[0]:
			y[0] = s2.player.global_position.y
	get_tree().physics_frame.connect(deep)
	await (pair2[1] as SolutionBot).run(_lines("dir r|to 172|jump 2|grounded|jump 2|grounded|to 400|dir 0|wait 90"))
	get_tree().physics_frame.disconnect(deep)
	near(y[0], 508.0, 10.0, "he dies when his feet are about 24 pt under the surface (480; the check runs before his move, so within one frame of fall)")


func test_048_3_the_upper_way_joins_the_lower_at_the_second_slab_s_end() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var sol := _sol()
	# stair, first slab, hop onto the second, walk off its end and let go: onto the stone below-right
	var r := await bot.run(_lines("dir r|to 172|jump 2|grounded|jump 2|grounded|jump 2|grounded|to 420|jump 2|grounded|to 612|wait 5|dir 0|grounded|wait 4"))
	check(r.failed_at < 0 and bot.deaths == 0 and absf(s.player.global_position.y - 432.0) < 2.0 and s.player.global_position.x > 624.0 and s.player.global_position.x < 672.0,
		"off the second slab's end onto the stone at 624", s.player.global_position)
	var again := SolutionBot.new(get_tree(), s)
	r = await again.run(sol.slice(sol.find("to 656")))
	check(r.ok, "and the rest of the water as in the solution", r)


func test_048_3_from_every_stone_the_door_is_reached() -> void:
	var sol := _sol()
	for start: Array in [["the unseen stone", "to 370"], ["the second stone", "to 512"], ["the third", "to 656"], ["the fourth", "to 800"], ["the last", "to 946"], ["the far quay", "to 1196"]]:
		var pair := await _stage()
		var s: Stage = pair[0]
		var bot: SolutionBot = pair[1]
		await bot.run(sol.slice(0, sol.find(start[1])) + PackedStringArray(["dir 0", "wait 6"]))
		check(bot.deaths == 0, "%s: reached alive" % start[0])
		var r := await SolutionBot.new(get_tree(), s).run(sol.slice(sol.find(start[1])))
		check(r.ok, "%s: from here the door is reached" % start[0], r)
		s.queue_free()
		await frames(2)
