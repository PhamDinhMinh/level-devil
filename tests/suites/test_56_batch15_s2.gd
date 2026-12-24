extends TestSuite
## Batch 15, Level 045·2 "Change Places" (reference L45 S2, docs/research/batch15_l45_measured.md): TradingPlaces and PlacedDanger.

const Rule := preload("res://traps/trading_places.gd")
const Danger := preload("res://traps/placed_danger.gd")
## The other way round the first door (tools/levels/batch15/l045.py S2_LEFT).
const STOP := "traded|wait 3|dir 0|wait 14|"
const LEFT := "to 460|jump 6|" + STOP + "dir l|jump 6|dir 0|wait 16|dir r|" + STOP + "dir l|jump 6|dir 0|wait 16|dir r|" + STOP \
	+ "dir l|jump 6|dir 0|wait 16|dir r|" + STOP + "jump 6|grounded|wait 4|jump 6|grounded|wait 4|jump 6|grounded|wait 4|jump 6|grounded|wait 4|dir l|clear"


func _danger(nam: String, x: float, p := {}) -> Node2D:
	var d: Node2D = Danger.new()
	d.name = nam
	d.position = Vector2(-200, 480)
	d.comes = Danger.Comes.DOOR
	d.set_meta("x", x)
	for k: String in p:
		d.set(k, p[k])
	return d


## A room with the door at `door`, dangers already out at their places, and him at `spawn`.
func _stage(door: float, all: Array[Node2D] = [], spawn := 600.0) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(spawn, 480)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 480, 1296, 240), Rect2(0, 0, 48, 480), Rect2(1248, 0, 48, 480)] as Array[Rect2]
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	var e := ExitDoor.new()
	e.name = "Exit"
	e.position = Vector2(door, 480)
	s.add_child(e)
	var rule: TrapBase = Rule.new()
	rule.name = "Places"
	rule.door = NodePath("../Exit")
	var names: Array[NodePath] = []
	for d in all:
		s.add_child(d)
		names.append(NodePath("../" + d.name))
	rule.dangers = names
	s.add_child(rule)
	world.add_child(s)
	await frames(2)
	for d in all:
		if d.get_meta("x") > 0.0:
			d.come(d.get_meta("x"), s.player)
	return s


func _tap() -> void:
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	await frames(1)


func _door(s: Stage) -> ExitDoor:
	return s.get_node("Exit") as ExitDoor


func test_jump_changes_him_with_the_next_thing_in_front() -> void:
	var a := _danger("A", 800.0, {"speed": 0.0})
	var s := await _stage(1000.0, [a])
	await _tap()
	near(s.player.global_position.x, 800.0, 0.5, "he is where the teeth were")
	near(a.position.x, 600.0, 0.5, "and they are where he was")
	near(_door(s).position.x, 1000.0, 0.1, "nothing else has moved")
	check(s.player.is_active(), "nobody is hurt")
	await frames(40)
	await _tap()
	near(s.player.global_position.x, 1000.0, 0.5, "now the door is next")
	near(_door(s).position.x, 800.0, 0.5, "it has his place")
	await frames(40)
	await _tap()
	near(s.player.global_position.x, 1000.0, 0.5, "nothing in front of him: a jump as always")


func test_his_speed_goes_on() -> void:
	var a := _danger("A", 900.0, {"speed": 0.0})
	var s := await _stage(1100.0, [a], 300.0)
	hold_dir(1)
	await frames(20)
	await _tap()
	check(s.player.velocity.x > 240.0, "he runs on")
	hold_dir(0)


func test_the_way_he_presses_counts_and_not_only_the_way_he_looks() -> void:
	var a := _danger("A", 400.0, {"speed": 0.0})
	var s := await _stage(1000.0, [a])
	hold_dir(-1)
	await _tap()
	hold_dir(0)
	check(s.player.global_position.x < 401.0, "pressed together with Left: the thing on the left")


func test_the_door_trades_with_what_is_behind_him() -> void:
	var a := _danger("A", 300.0, {"speed": 0.0})
	var s := await _stage(760.0, [a])
	hold_dir(1)
	await until(func() -> bool: return s.get_node("Places").door_trades > 0, 60)
	hold_dir(0)
	near(_door(s).position.x, 300.0, 0.5, "the door is where the teeth were")
	check(a.position.x - s.player.global_position.x >= 95.0, "and they stand before his feet, but not on them")
	await frames(20)
	check(s.player.is_active(), "who lets go of the button lives")


func test_without_a_danger_behind_him_the_last_trade_and_then_he_is_in() -> void:
	var a := _danger("A", 1100.0, {"speed": 0.0})
	var s := await _stage(800.0, [a])
	hold_dir(1)
	await until(func() -> bool: return s.get_node("Places").last_done, 60)
	hold_dir(0)
	near(_door(s).position.x, 1100.0, 0.5, "it goes to the place of the farthest danger")
	await frames(20)
	check(s.player.is_active(), "he can still stop")
	await _tap()
	await frames(40)
	await _tap()
	await frames(40)
	var won := [false]
	s.cleared.connect(func(_x: Stage) -> void: won[0] = true)
	hold_dir(-1)
	await until(func() -> bool: return won[0], 200)
	hold_dir(0)
	check(won[0], "through the row and back: now it stays")


func test_dangers_come_after_him_and_stop_before_the_door() -> void:
	var a := _danger("A", 1100.0, {"speed": 120.0})
	var s := await _stage(900.0, [a])
	await frames(150)
	near(a.position.x, 900.0 + 112.0, 0.5, "it waits before the door")
	var b := _danger("B", 1000.0, {"speed": 120.0})
	s.queue_free()
	await frames(2)
	s = await _stage(300.0, [b])
	await until(func() -> bool: return not s.player.is_active(), 300)
	check(not s.player.is_active(), "and nothing holds it on its way to him")


func test_a_new_life_puts_everything_back() -> void:
	var a := _danger("A", 800.0, {"speed": 60.0})
	var s := await _stage(1000.0, [a])
	await _tap()
	await frames(30)
	s.reset_stage()
	await frames(2)
	near(_door(s).position.x, 1000.0, 0.1, "the door is at home")
	check(not a.out and not a._bite.active, "the teeth are in the ground")
	eq(s.get_node("Places").his_trades, 0, "nothing is counted")


## Whatever stands where: no thing ends up on him or outside the room after a trade.
func test_there_is_always_room() -> void:
	for x: float in [120.0, 140.0, 300.0, 1000.0, 1170.0]:
		for side: int in [1, -1]:
			var a := _danger("A", clampf(x + side * 45.0, 72.0, 1224.0), {"speed": 0.0})
			var b := _danger("B", clampf(x + side * 90.0, 72.0, 1224.0), {"speed": 0.0})
			var s := await _stage(1296.0 - x, [a, b], x)
			hold_dir(side)
			await _tap()
			hold_dir(0)
			await frames(3)
			if s.get_node("Places").his_trades > 0:
				check(s.player.is_active(), "from %d to %d he is alive" % [x, side])
				for t: Node2D in [a, b, _door(s)]:
					check(t.position.x >= 71.9 and t.position.x <= 1224.1, "%s is in the room" % t.name)
			s.queue_free()
			await frames(2)


func test_045_2_is_cleared_the_other_way_round_too() -> void:
	runner.timeout_frames = 3600
	var s := await add_stage("res://scenes/stages/l045/s02.tscn")
	var r := await SolutionBot.new(get_tree(), s).run(PackedStringArray(LEFT.split("|")))
	check(r.ok, "from the left", r)
