extends TestSuite
## Level 048·4 "Door to Door" (docs/research/batch17_l048_design.md): the SLIDE pit, the FAR door that recedes, the NEAR door on the shelf, the two
## tooth rows; the found way (the trip to the false door and back) clears too, and a Nib under the vanished door is never stuck.

const Mir := preload("res://traps/mirage.gd")


func after_each() -> void:
	release_all()
	await super()


func _stage() -> Array:
	var s: Stage = await add_stage(WorldRegistry.level_def(48).stages[3].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return [s, SolutionBot.new(get_tree(), s)]


func _lines(txt: String) -> PackedStringArray:
	return PackedStringArray(txt.split("|"))


## The found way, written out (the spec keeps it in its comments as S4_B).
const WAY_B := "dir r|to 920|jump 2|grounded|to 1046|jump 2|grounded|to 1158|dir l|wait 1|jump 2|grounded|to 1030|jump 2|grounded|" \
	+ "to 484|dir 0|wait 3|jump 2|wait 20|grounded|jump 2|dir r|wait 12|dir 0|grounded|to 560|jump 2|grounded|to 676|jump 2|grounded|to 792|dir 0|clear"


func test_048_4_the_pit_picture_slides_into_its_place_as_he_comes() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var p := s.get_node("P") as Mir
	var vis := p.get_node("Piece0").get_child(1) as BlockVisual
	near(vis.position.x, 96.0, 0.01, "from the spawn the floor piece is drawn 96 pt to the right: the pit seems to be at 960–1056")
	check(vis.is_at_rest(), "at rest the picture is one with the terrain")
	await bot.run(_lines("dir r|to 660|dir 0|wait 3"))
	near(vis.position.x, 96.0, 0.5, "at 288 pt it still stands displaced")
	await bot.run(_lines("to 756|dir 0|wait 3"))
	check(vis.position.x > 20.0 and vis.position.x < 76.0, "half way it is half way", vis.position.x)
	await bot.run(_lines("to 866|dir 0|wait 3"))
	near(vis.position.x, 0.0, 0.01, "from 96 pt on the picture is true: the pit is at 1056–1152")
	check(p.get_node("Piece0").position == Vector2.ZERO, "the solid never moved")


func test_048_4_the_far_door_recedes_and_the_near_door_is_seen_from_the_shelf_only() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var d1 := s.get_node("D1") as ExitDoor
	var d2 := s.get_node("D2") as ExitDoor
	check(d1.visible and d1.enabled, "the floor door is in plain view from the spawn")
	check(not d2.visible and not d2.enabled, "the shelf door is not there from the floor")
	await bot.run(_lines("dir r|to 920|jump 2|grounded|to 1046|jump 2|grounded|dir 0|wait 6"))
	check(bot.deaths == 0 and s.player.global_position.x > 1152.0, "over the teeth and the pit", s.player.global_position)
	check(not d1.visible and not d1.enabled and d1.mirage_hidden, "within 48 the door is gone: not drawn, takes nobody")
	check(not d2.visible, "the shelf door is still not seen from the floor (126 pt below it)")
	hold_dir(1)
	await frames(30)
	release_all()
	check(s.player.is_active() and bot.deaths == 0, "walking into the place of the door: nothing happens")
	# back away: it returns
	await bot.run(_lines("to 1180|dir 0|wait 3"))
	check(not d1.visible, "at 1180 (d 5) still gone")
	await bot.run(_lines("to 1128|dir 0|wait 3"))
	check(d1.visible and d1.enabled, "60 pt away it is back")


func test_048_4_the_found_way_clears() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var d1 := s.get_node("D1") as ExitDoor
	var seen_gone := [false]
	(s.get_node("FarDoor") as Mir).changed.connect(func() -> void: seen_gone[0] = seen_gone[0] or not d1.visible)
	var r := await bot.run(_lines(WAY_B))
	check(r.ok, "the trip to the false door, back over the pit and the teeth, up the rungs, into the real door", r)
	check(seen_gone[0], "the false door went on the way")


func test_048_4_a_nib_under_the_vanished_door_can_always_leave() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	await bot.run(_lines("dir r|to 920|jump 2|grounded|to 1046|jump 2|grounded|to 1200|dir 0|wait 30"))
	check(bot.deaths == 0 and s.player.is_active(), "standing where the door was")
	var again := SolutionBot.new(get_tree(), s)
	var r := await again.run(_lines("to 1158|dir l|wait 1|jump 2|grounded|dir 0|wait 2"))
	check(r.failed_at < 0 and again.deaths == 0 and s.player.global_position.x < 1056.0, "the pit can be jumped back", s.player.global_position)


func test_048_4_the_far_teeth_go_and_the_real_ones_stay() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var a := s.get_node("TeethA") as Mir
	var b := s.get_node("TeethB") as HiddenSpikes
	check(a.present[0] and a.get_node("Teeth0").get_child(2).active, "from the spawn: the FAR row is there and bites")
	check(b.is_raised(), "the real row is out from the start")
	await bot.run(_lines("dir r|to 484|dir 0|wait 3|jump 2|wait 20|grounded|jump 2|dir r|wait 12|dir 0|grounded|to 560|jump 2|grounded|dir 0|wait 4"))
	check(bot.deaths == 0 and absf(s.player.global_position.y - 432.0) < 2.0, "on the shelf", s.player.global_position)
	check(not a.present[0], "the FAR row went as he came onto the shelf (within 48)")
	check(b.is_raised(), "the real row stays")
