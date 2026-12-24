extends TestSuite
## Batch 15, Level 045 stage 3: the room that is only seen while he stands still (traps/dark_room.gd): what is hidden and shown, whose clock
## stands when, the belts that take him along, the false picture, and the second way through the stage.

const UPPER := "to 164|jump 3|dir 0|grounded|jump 3|dir l|grounded|jump 3|dir 0|grounded|dir r|to 80|jump 3|grounded|dir 0|wait 40|dir r|to 192|jump 3|grounded|dir 0|wait 50|dir r|to 314|jump 3|grounded|dir 0|wait 40|dir r|to 452|jump 3|grounded|to 640|dir 0|wait 50|dir r|wait 21|jump 3|grounded|wait 13|jump 3|grounded|dir 0|wait 50|dir r|to 1082|jump 3|clear 200"


func _stage() -> Stage:
	var sd: StageDef = WorldRegistry.level_def(45).stages[2]
	Settings.set_value("gameplay/auto_retry", true, false)
	var s: Stage = (load(sd.scene) as PackedScene).instantiate()
	world.add_child(s)
	await frames(3)
	return s


func _seen(s: Stage, nam: String) -> bool:
	return (s.get_node(nam) as CanvasItem).modulate.a > 0.5


func _walk(dir: String, n: int) -> void:
	Input.action_press(dir)
	await frames(n)
	Input.action_release(dir)


func test_the_picture_goes_with_the_first_step_and_comes_back() -> void:
	var s := await _stage()
	var d := s.get_node("Dark")
	await frames(120)
	eq(d.shows, 0, "the first look lasts as long as he likes")
	near(s.get_node("Saw1").disc_center().x, -62.0, 0.1, "and costs nothing")
	near(s.get_node("LongSlab").offset.x, 0.0, 0.01, "nothing moves in it")
	await _walk("move_right", 6)
	for n: String in ["Terrain", "PitA", "LongSlab", "RoadA", "Saw1"]:
		check(not _seen(s, n), n + " cannot be seen")
	check(_seen(s, "Exit"), "the door can")
	check(s.player.modulate.a > 0.5, "and he himself")
	await frames(30)
	eq(d.shows, 0, "he stands: the room is back")
	for n: String in ["Terrain", "PitA", "LongSlab", "RoadA", "Saw1"]:
		check(_seen(s, n), n + " is seen again")


func test_whose_clock_stands() -> void:
	var s := await _stage()
	await _walk("move_right", 10)
	await frames(30)
	var belt: MovingBlock = s.get_node("LongSlab")
	var saw_blade: SawBlade = s.get_node("Saw1")
	var at := belt.offset.x
	var x := saw_blade.disc_center().x
	check(at < -5.0, "the belt has moved in the dark")
	await frames(30)
	near(belt.offset.x, at, 0.01, "in the light it stands")
	near(saw_blade.disc_center().x - x, 75.0, 3.0, "and the saws come")
	x = saw_blade.disc_center().x
	await _walk("move_left", 10)
	check(belt.offset.x < at - 10.0, "in the dark it goes on")
	check(saw_blade.disc_center().x - x < 6.0, "and the saws stand")


func test_a_belt_that_stands_is_still_solid_and_takes_him_along() -> void:
	var s := await _stage()
	await _walk("move_right", 30)
	await frames(40)
	var x := s.player.global_position.x
	check(x > 270.0 and s.player.is_on_floor(), "he stands on the belt")
	await frames(20)
	near(s.player.global_position.x, x, 0.01, "in the light it does not carry him")
	near(s.player.global_position.y, 480.0, 0.5, "and holds him")


func test_death_shows_the_room_and_a_new_life_begins_lit() -> void:
	var s := await _stage()
	var d := s.get_node("Dark")
	var seen := [false]
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: seen[0] = _seen(s, "Terrain") and _seen(s, "PitA"))
	Input.action_press("move_right")
	for i in 200:
		await frames(1)
		if s.deaths > 0:
			break
	Input.action_release("move_right")
	eq(s.deaths, 1, "he fell")
	check(seen[0], "at the moment of death he sees on what")
	var at: float = s.get_node("BeltA1").offset.x
	await frames(5)
	near(s.get_node("BeltA1").offset.x, at, 0.01, "everything stands")
	await frames(60)
	eq(d.state, TrapBase.State.BEFORE, "a new life")
	eq(d.shows, 0, "it begins with the light on")
	near(s.get_node("LongSlab").offset.x, 0.0, 0.01, "and the floor closed")
	await _walk("move_right", 8)
	s.restart()
	await frames(2)
	eq(d.shows, 0, "Restart: the light is on")
	check(_seen(s, "Terrain"), "the room is there")


func test_the_false_picture() -> void:
	var s := await _stage()
	var d := s.get_node("Dark")
	await _walk("move_right", 70)
	s.player.global_position = Vector2(1030, 480)
	s.player.velocity = Vector2.ZERO
	await _walk("move_right", 4)
	eq(d.shows, 2, "beyond lie_x he sees a floor while he runs")
	check(not _seen(s, "Terrain") and d.get_node("Lie").visible, "it is the plain one, not the true one")
	await frames(30)
	eq(d.shows, 0, "he stands: the truth")
	check(_seen(s, "Terrain") and not d.get_node("Lie").visible, "with the last pit")


func test_the_upper_way_clears_too() -> void:
	var s := await _stage()
	var r := await SolutionBot.new(get_tree(), s).run(PackedStringArray(UPPER.split("|")))
	check(r.ok, "over the steps and the road: %s" % r)
