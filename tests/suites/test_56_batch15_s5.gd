extends TestSuite
## Batch 15, Level 045 stage 5: SkipPiece (traps/skip_piece.gd): with every press of a button everything except Nib is a second further on, the
## door at its next place; the bot command `close`; the ways through 045·5 that are not its solution.

const Piece := preload("res://traps/skip_piece.gd")


func _stage(more: Array[Node], spawn := Vector2(200, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 576, 1296, 144)] as Array[Rect2]
	s.add_child(t)
	for n in more:
		s.add_child(n)
	world.add_child(s)
	await frames(3)
	return s


func _row(p := {}) -> Node:
	var w: Node = Piece.new()
	w.name = "Row"
	w.first = Vector2(600, 40)
	w.count = 4
	w.move = Vector2(0, 60)
	w.line_y = 500.0
	for k: String in p:
		w.set(k, p[k])
	return w


func _tap(action: StringName, n := 3) -> void:
	Input.action_press(action)
	await frames(n)
	Input.action_release(action)
	await frames(2)


func _clear() -> void:
	for a: StringName in [&"move_left", &"move_right", &"jump"]:
		Input.action_release(a)


func test_a_press_is_a_second() -> void:
	_clear()
	var w := _row({"holes": [1] as Array[int]})
	var s := await _stage([w])
	eq(w.discs.size(), 3, "a hole has no saw")
	eq(w.state, TrapBase.State.TRIGGERED, "he is lower than its line: it is on its way")
	var y0: float = w.at.y
	await frames(30)
	near(w.at.y - y0, 30.0, 1.1, "half a second without a press: its own speed")
	for a: StringName in [&"jump", &"move_left", &"move_right"]:
		var y1: float = w.at.y
		await _tap(a, 20)
		near(w.at.y - y1, 60.0 + 22.0, 1.1, "%s: one second more, however long it is held" % a)
	eq(w.skips, 3, "three presses, three skips")
	eq(w.discs[0].position, w.at, "the saw stands where the row is")
	s.queue_free()
	await frames(2)


func test_only_nib_does_not_skip_and_a_death_starts_anew() -> void:
	_clear()
	var w := _row()
	var s := await _stage([w])
	Input.action_press("move_right")
	await frames(10)
	s.reset_stage()
	await frames(5)
	eq(w.skips, 0, "a button held since the last life is no press")
	check(w.at.y < 60.0, "the row began anew")
	var x := s.player.global_position.x
	_clear()
	await frames(20)
	x = s.player.global_position.x
	await _tap(&"jump")
	near(s.player.global_position.x, x, 0.1, "he stays where he is")
	eq(w.skips, 1, "one press")
	s.player.die(&"test")
	await _tap(&"jump")
	eq(w.skips, 1, "a dead Nib presses nothing")
	s.queue_free()
	await frames(2)


func test_it_waits_for_his_height_and_ends() -> void:
	_clear()
	var w := _row({"line_y": 590.0, "gone": 90.0})
	var s := await _stage([w])
	eq(w.state, TrapBase.State.BEFORE, "he is not low enough")
	check(not w.discs[0].live, "nothing to be seen before")
	eq(w.ahead(s.player), INF, "nothing comes")
	await _tap(&"jump")
	near(w.way, 0.0, 0.001, "what is not there does not skip")
	w.fire()
	await frames(4)
	check(w.discs[0].live, "it is there")
	near(w.ahead(s.player), s.player.global_position.y - 18.0 - w.at.y, 0.1, "how far it still is")
	await _tap(&"jump")
	await _tap(&"jump")
	eq(w.state, TrapBase.State.AFTER, "it is over after its way")
	check(not w.discs[0].live, "and gone")
	s.queue_free()
	await frames(2)


func test_level_keeps_to_his_height() -> void:
	_clear()
	var w := _row({"count": 1, "first": Vector2(40, 540), "move": Vector2(60, 0), "level": 60.0})
	var s := await _stage([w], Vector2(900, 576))
	await frames(40)
	near(w.at.y, s.player.global_position.y - 18.0, 1.1, "as high as his middle")
	var x: float = w.at.x
	await _tap(&"jump", 1)
	near(w.at.x - x, 60.0 + 3.0, 1.1, "a second further on, sideways")
	s.queue_free()
	await frames(2)


func test_the_door_goes_round_with_its_pillar() -> void:
	_clear()
	var ex := MovingExit.new()
	ex.name = "Exit"
	ex.anchors = [Vector2(600, 500)] as Array[Vector2]
	ex.triggers = [] as Array[Rect2]
	var h := _row({"count": 0, "line_y": 0.0, "carries": NodePath("../Exit"), "pillar": Vector2(48, 76),
		"places": [Vector2(600, 500), Vector2(900, 500), Vector2(1100, 500)] as Array[Vector2]})
	var s := await _stage([ex, h])
	near(ex.door.position.x, 600.0, 0.1, "the first place")
	s.player.global_position = Vector2(620, 500)
	await frames(5)
	check(s.player.is_on_floor(), "he stands on the pillar, beside the door")
	await _tap(&"move_left", 1)
	near(ex.door.position.x, 900.0, 0.1, "a press: the next place")
	near(h.get_node("Pillar").position.x, 900.0, 0.1, "its pillar too")
	await frames(3)
	check(absf(s.player.global_position.x - 620.0) < 30.0, "he is not taken along")
	check(not s.player.is_on_floor(), "and has nothing under him")
	await _tap(&"jump")
	await _tap(&"jump")
	near(ex.door.position.x, 600.0, 0.1, "after the last place comes the first")
	await _tap(&"jump")
	s.reset_stage()
	await frames(4)
	near(ex.door.position.x, 600.0, 0.1, "a new life: the first place")
	s.queue_free()
	await frames(2)


func _play(lines: String) -> Dictionary:
	var sd: StageDef = WorldRegistry.level_def(45).stages[4]
	Settings.set_value("gameplay/auto_retry", true, false)
	var s: Stage = (load(sd.scene) as PackedScene).instantiate()
	world.add_child(s)
	await frames(2)
	var bot := SolutionBot.new(world.get_tree(), s)
	var r := await bot.run(PackedStringArray(lines.split("|")))
	_clear()
	s.queue_free()
	await frames(2)
	return r


const GAP := "dir r|to 650|dir 0|close First -52|"
const LEAP := "dir r|to 316|dir 0|close First 65|jump 3|close WallB -60|"
const LEFT := "close FromLeft 90|jump 3|close FromRight 90|jump 3|close Fourth 80|jump 3|close Fourth -80|dir r|"
const RIGHT := "dir r|to 938|dir 0|close FromRight 90|jump 3|close FromLeft 90|jump 3|close Fourth 80|jump 3|close Fourth -80|dir l|to 888|dir 0|"


func test_the_other_ways_through_the_finale() -> void:
	var ways := {
		"first row by a press, left gap, the place in the middle": LEAP + LEFT + "to 842|dir 0|close Late 90|jump 3|close Later 90|jump 3|clear 400",
		"first row by a press, left gap, the left place, put right at the end": LEAP + LEFT + "to 556|dir 0|close Late 90|jump 3|wait 10|jump 3|wait 10|jump 3|clear 400",
		"first row by its gap, left gap, the left place, counted before": GAP + "dir l|to 358|dir 0|" + LEFT + "to 556|dir 0|wait 8|jump 3|wait 8|jump 3|close Late 110|jump 3|clear 400",
		"beside the door on its pillar: off it and back": GAP + RIGHT.replace("to 888", "to 858") + "close Late 90|jump 3|close Later 90|jump 3|grounded 400|wait 30|dir r|wait 4|dir 0|jump 3|clear 200",
	}
	for k: String in ways:
		var r := await _play(ways[k])
		check(r.cleared and not r.died, k, r)
