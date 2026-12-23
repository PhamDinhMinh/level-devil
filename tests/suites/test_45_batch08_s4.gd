extends TestSuite
## Batch 08, Level 035·4: a block whose speed is set by switches (MovingBlock.pace_with).


func after_each() -> void:
	release_all()
	await super()


func _switch(n: String) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = n
	b.block_rect = Rect2(900, 336, 24, 12)
	b.solid = false
	b.nub = true
	b.steps = [{"to": Vector2(0, -12), "time": 0.05}, {"to": Vector2(0, -6), "time": 0.05}] as Array[Dictionary]
	return b


func _ceiling(paced: bool, wait := 0.0) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = "Ceiling"
	b.block_rect = Rect2(0, -720, 1296, 720)
	b.stone = false
	b.steps = [{"wait": wait, "to": Vector2(0, 240), "speed": 60.0}] as Array[Dictionary]
	if paced:
		b.pace_with = [NodePath("../A"), NodePath("../B")] as Array[NodePath]
		b.pace_speeds = [120.0, 30.0] as Array[float]
	return b


func _stage(c: MovingBlock) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(400, 336)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 336, 1296, 384)] as Array[Rect2]
	s.add_child(t)
	s.add_child(_switch("A"))
	s.add_child(_switch("B"))
	s.add_child(c)
	world.add_child(s)
	await frames(6)
	return s


## pt/s over half a second.
func _speed(c: MovingBlock) -> float:
	var y := c.offset.y
	await frames(30)
	return (c.offset.y - y) * 2.0


func test_each_switch_sets_the_speed_and_the_last_one_counts() -> void:
	var c := _ceiling(true)
	var s := await _stage(c)
	c.fire()
	await frames(3)
	check(absf(await _speed(c) - 60.0) < 3.0, "its own speed first")
	(s.get_node("A") as MovingBlock).fire()
	await frames(10)
	check(absf(await _speed(c) - 120.0) < 3.0, "the first switch: faster, in the middle of the move")
	(s.get_node("B") as MovingBlock).fire()
	await frames(10)
	check(absf(await _speed(c) - 30.0) < 3.0, "the second: slower")


func test_a_switch_before_the_move_counts_and_does_not_shorten_the_wait() -> void:
	var c := _ceiling(true, 0.5)
	var s := await _stage(c)
	c.fire()
	(s.get_node("A") as MovingBlock).fire()
	await frames(26)
	check(c.offset.y == 0.0, "it still waits")
	await frames(8)
	check(absf(await _speed(c) - 120.0) < 3.0, "then it sets off at the switch's speed")


func test_a_reset_gives_it_its_own_speed_back() -> void:
	var c := _ceiling(true)
	var s := await _stage(c)
	c.fire()
	(s.get_node("A") as MovingBlock).fire()
	await frames(20)
	c.reset()
	s.get_node("A").reset()
	check(c.pace == 0.0 and c.offset == Vector2.ZERO, "back at its place")
	c.fire()
	await frames(3)
	check(absf(await _speed(c) - 60.0) < 3.0, "its own speed")
	(s.get_node("A") as MovingBlock).fire()
	await frames(10)
	check(absf(await _speed(c) - 120.0) < 3.0, "and the switch works again")


func test_without_the_option_nothing_changes() -> void:
	var c := _ceiling(false)
	var s := await _stage(c)
	c.fire()
	(s.get_node("A") as MovingBlock).fire()
	await frames(10)
	check(absf(await _speed(c) - 60.0) < 3.0, "its own speed")
