extends TestSuite
## Batch 13, Level 043 stage 3 (our own additions): the hunter (SawBlade step keys "after" and "level", hold_traps) and the door that throws
## him out (MovingExit.hop_throw).


func _stage(more: Array[Node], spawn := Vector2(300, 576)) -> Stage:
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


func _line(x: float, nam: String) -> LapLine:
	var l := LapLine.new()
	l.name = nam
	l.line = x
	return l


func _saw(steps: Array[Dictionary], p := {}) -> SawBlade:
	var w := SawBlade.new()
	w.name = "Hunter"
	w.center = Vector2(900, 200)
	w.fire_with = NodePath("../Go")
	w.steps = steps
	for k: String in p:
		w.set(k, p[k])
	return w


func test_a_step_waits_for_another_trap() -> void:
	var go := _line(-900, "Go")
	var on := _line(-900, "On")
	var w := _saw([{"to": Vector2(900, 100), "time": 0.0}, {"after": 0, "to": Vector2(1000, 100), "speed": 600.0}])
	w.hold_traps = [NodePath("../On")] as Array[NodePath]
	var s := await _stage([go, on, w])
	go.fire()
	await frames(40)
	near(w.pos.x, 900.0, 0.1, "it stands and waits")
	near(w.pos.y, 100.0, 0.1, "the first step is done")
	on.fire()
	await frames(20)
	near(w.pos.x, 1000.0, 0.1, "the trap has fired: it goes on")
	s.reset_stage()
	await frames(3)
	go.fire()
	await frames(40)
	near(w.pos.x, 900.0, 0.1, "a new life: it waits again")


func test_a_trap_that_fired_earlier_counts() -> void:
	var go := _line(-900, "Go")
	var on := _line(-900, "On")
	var w := _saw([{"after": 0, "to": Vector2(1000, 200), "speed": 600.0}])
	w.hold_traps = [NodePath("../On")] as Array[NodePath]
	await _stage([go, on, w])
	on.fire()
	await frames(5)
	go.fire()
	await frames(15)
	near(w.pos.x, 1000.0, 0.1, "no second firing is needed")


func test_it_looks_for_his_height_and_then_goes_straight() -> void:
	var go := _line(-900, "Go")
	var w := _saw([{"level": 1.0, "level_speed": 420.0}, {"by": Vector2(-200, 0), "speed": 400.0}, {"level": 0.5, "level_speed": 360.0, "level_off": -60.0}])
	var s := await _stage([go, w])
	go.fire()
	await frames(31)
	near(w.pos.y, 410.0, 15.0, "on its way at 420 pt/s")
	near(w.pos.x, 900.0, 0.1, "x stays")
	await frames(28)
	near(w.pos.y, s.player.global_position.y - 18.0, 1.0, "level with his middle")
	await frames(35)
	near(w.pos.x, 700.0, 0.1, "straight across")
	await frames(30)
	near(w.pos.y, s.player.global_position.y - 78.0, 1.0, "level_off")


func test_the_door_throws_him_out() -> void:
	var e := MovingExit.new()
	e.name = "Exit"
	e.anchors = [Vector2(500, 576), Vector2(1000, 576)] as Array[Vector2]
	e.triggers = [Rect2(460, 500, 80, 76)] as Array[Rect2]
	e.hop_throw = [600.0] as Array[float]
	var s := await _stage([e])
	hold_dir(1)
	var top := 576.0
	for i in 110:
		await frames(1)
		top = minf(top, s.player.global_position.y)
	hold_dir(0)
	near(top, 506.0, 4.0, "thrown up: 600² / (2 · 2596) = 69 pt")
	eq(e.hop_index, 1, "the door has made its hop")
	check(s.player.is_active(), "he was not let in")


func test_without_hop_throw_he_stays_on_the_ground() -> void:
	var e := MovingExit.new()
	e.name = "Exit"
	e.anchors = [Vector2(500, 576), Vector2(1000, 576)] as Array[Vector2]
	e.triggers = [Rect2(460, 500, 80, 76)] as Array[Rect2]
	var s := await _stage([e])
	hold_dir(1)
	var top := 576.0
	for i in 90:
		await frames(1)
		top = minf(top, s.player.global_position.y)
	hold_dir(0)
	near(top, 576.0, 1.0, "nothing throws him")
