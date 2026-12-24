extends TestSuite
## Batch 13, Level 043 stage 2 (reference L43 S2 and our own additions): the row of saws (SawRow), the height that sets something off (FallLine)
## and the room that is a loop (RoomLoop).

const Row := preload("res://traps/saw_row.gd")
const Fall := preload("res://traps/fall_line.gd")
const Loop := preload("res://traps/room_loop.gd")


func before_each() -> void:
	release_all()
	await super()


func _stage(more: Array[Node], spawn := Vector2(300, 100)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 2000.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 0, 48, 720), Rect2(1248, 0, 48, 720)] as Array[Rect2]
	s.add_child(t)
	var light := ControlRule.new()
	light.name = "Light"
	light.show_cue = false
	light.phys_run_speed = 450.0
	light.phys_gravity = 640.0
	light.phys_max_fall = 107.0
	light.phys_stop_time = 0.25
	s.add_child(light)
	for n in more:
		s.add_child(n)
	world.add_child(s)
	await frames(3)
	return s


func _fall(nam: String, line: float, p := {}) -> Node:
	var l := Fall.new()
	l.name = nam
	l.line = line
	for k: String in p:
		l.set(k, p[k])
	return l


func _loop(bottom: float, top: float) -> Node:
	var l := Loop.new()
	l.name = "Loop"
	l.bottom = bottom
	l.top = top
	return l


## Out of his way at the right, unless a test puts it elsewhere.
func _row(p := {}) -> Node:
	var w := Row.new()
	w.name = "Row"
	w.y = 600.0
	w.first = 700.0
	w.speed = 150.0
	for k: String in p:
		w.set(k, p[k])
	return w


func test_a_row_is_one_formula_and_wraps() -> void:
	var w := _row()
	var s := await _stage([w])
	var x0: float = w.saw_x(0)
	await frames(60)
	near(w.saw_x(0) - x0, 150.0, 0.5, "150 pt in a second")
	near(fposmod(w.saw_x(3) - w.saw_x(2), 1368.0), 228.0, 0.01, "the saws keep their distance")
	await frames(240)
	var inside := true
	for k in 6:
		inside = inside and w.saw_x(k) >= -36.0 and w.saw_x(k) < 1332.0
	check(inside, "every saw is still in the room or behind its walls")
	s.reset_stage()
	await frames(2)
	near(w.saw_x(0), 700.0, 30.0, "a new life starts it from its place")


func test_changes_follow_their_traps() -> void:
	var w := _row({"holes": [2] as Array[int], "change_with": [NodePath("../A"), NodePath("../B")] as Array[NodePath],
		"changes": [{"with": 0, "turn": true, "radius": 48.0, "time": 0.2}, {"with": 0, "fill": 2, "time": 0.2}, {"with": 1, "speed": 0.0},
			{"with": 1, "after": 0.2, "y": 500.0, "rate": 200.0}] as Array[Dictionary]})
	var a := _fall("A", 5000.0)
	var b := _fall("B", 5000.0)
	var s := await _stage([a, b, w])
	check(not w.discs[2].live and w.discs[1].live, "a hole has no saw")
	a.fire()
	await frames(20)
	near(w.speed_now, -150.0, 0.01, "it has turned round")
	near(w.discs[1].r, 48.0, 0.01, "it has grown")
	check(w.discs[2].live and is_equal_approx(w.discs[2].r, 48.0), "a saw stands in the hole")
	b.fire()
	await frames(6)
	near(w.speed_now, 0.0, 0.01, "it stands")
	near(w.y_now, 600.0, 0.01, "it does not rise yet")
	await frames(60)
	near(w.y_now, 500.0, 0.01, "it has risen")
	s.reset_stage()
	await frames(2)
	near(w.speed_now, 150.0, 0.01, "a new life: speed")
	near(w.y_now, 600.0, 0.01, "height")
	near(w.discs[1].r, 24.0, 0.01, "size")
	check(not w.discs[2].live, "the hole is open again")


func test_a_saw_of_a_row_kills() -> void:
	var w := _row({"y": 180.0, "first": 300.0, "speed": 0.0})
	var s := await _stage([w])
	var dead := [0]
	s.player.died.connect(func(_c: StringName) -> void: dead[0] += 1)
	await frames(60)
	check(dead[0] >= 1, "he sinks onto it and dies")


func test_the_room_is_a_loop() -> void:
	var l := _loop(200.0, -100.0)
	var s := await _stage([l])
	var times := [0]
	l.triggered.connect(func(_t: TrapBase) -> void: times[0] += 1)
	var x := s.player.global_position.x
	while times[0] == 0 and s.player.global_position.y < 400.0:
		await frames(1)
	near(s.player.global_position.y, -100.0, 6.0, "out at the bottom, in at the top")
	near(s.player.global_position.x, x, 0.1, "at the same place sideways")
	near(s.player.velocity.y, 107.0, 1.0, "with the same speed")
	eq(l.lap, 2, "the second lap")
	await frames(190)
	eq(times[0], 2, "it fires every time")
	eq(l.lap, 3, "the third lap")
	s.reset_stage()
	await frames(2)
	eq(l.lap, 1, "a new life starts with the first")


func test_heights_count_their_laps() -> void:
	var first := _fall("First", 150.0, {"loop": NodePath("../Loop"), "to_lap": 1})
	var later := _fall("Later", 150.0, {"loop": NodePath("../Loop"), "from_lap": 2, "rearm_with": NodePath("../Loop")})
	var l := _loop(200.0, 100.0)
	await _stage([l, first, later])
	var n := [0, 0]
	first.triggered.connect(func(_t: TrapBase) -> void: n[0] += 1)
	later.triggered.connect(func(_t: TrapBase) -> void: n[1] += 1)
	while l.lap < 4:
		await frames(1)
	eq(n[0], 1, "only on the first lap")
	eq(n[1], 2, "on the second and the third")


func test_a_row_carries_the_door() -> void:
	var ex := MovingExit.new()
	ex.name = "Exit"
	ex.anchors = [Vector2(900, 400)] as Array[Vector2]
	ex.triggers = [] as Array[Rect2]
	var w := _row({"start_hidden": true, "door_at": 1, "carries": NodePath("../Exit"), "change_with": [NodePath("../A")] as Array[NodePath],
		"changes": [{"with": 0, "show": true, "x": 100.0}] as Array[Dictionary]})
	var a := _fall("A", 5000.0)
	await _stage([ex, a, w])
	near(ex.door.position.x, 900.0, 0.1, "the row is not there: the door stands at its own place")
	check(not w.discs[0].live, "no saw is there")
	a.fire()
	await frames(2)
	near(ex.door.position.x, w.saw_x(1), 0.1, "the door goes with the row")
	near(ex.door.position.y, 624.0, 0.1, "its foot under the middle of the row")
	check(w.discs[0].live and not w.discs[1].live, "no saw in its place")
