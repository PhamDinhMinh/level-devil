extends TestSuite
## Batch 08, Level 035·2: a clock that ends with its lap when another trap has triggered (MovingBlock.loop_until), and a push that
## leaves a little space (MovingBlock.push_gap), so that he falls at the end of a floor instead of hanging on its edge.


func after_each() -> void:
	release_all()
	await super()


func _block(n: String) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = n
	b.stone = false
	b.crush = false
	b.carry_x = false
	return b


func _clock(until: String) -> MovingBlock:
	var b := _block("Clock")
	b.block_rect = Rect2(600, 336, 48, 48)
	b.loop = true
	b.loop_until = NodePath(until)
	b.steps = [{"to": Vector2(0, -48), "time": 0.1}, {"wait": 0.1, "to": Vector2.ZERO, "time": 0.1}, {"wait": 0.1, "to": Vector2.ZERO, "snap": true}] as Array[Dictionary]
	return b


func _other() -> MovingBlock:
	var b := _block("Other")
	b.block_rect = Rect2(900, 336, 48, 48)
	b.steps = [{"to": Vector2(0, -48), "time": 0.1}] as Array[Dictionary]
	return b


func _stage(parts: Array, spawn := Vector2(200, 336)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(96, 336, 408, 72), Rect2(552, 336, 744, 72)] as Array[Rect2]
	s.add_child(t)
	for p: Node in parts:
		s.add_child(p)
	world.add_child(s)
	await frames(6)
	return s


func _rises(c: MovingBlock) -> Array:
	var n := [0]
	c.step_started.connect(func(_b: MovingBlock, i: int) -> void: if i == 0: n[0] += 1)
	return n


func test_the_clock_ends_with_the_lap_in_which_the_other_trap_triggers() -> void:
	var c := _clock("../Other")
	var s := await _stage([c, _other()])
	var n := _rises(c)
	c.fire()
	await frames(80)
	check(n[0] >= 3, "it goes on for ever", {"laps": n[0]})
	while not (c.offset.y < -40.0):
		await frames(1)
	(s.get_node("Other") as MovingBlock).fire()
	var laps: int = n[0]
	check(c.offset.y < -40.0, "it does not stop in the middle of a lap")
	await frames(80)
	eq(n[0], laps, "no new lap")
	eq(c.offset, Vector2.ZERO, "the last lap was played to its end")
	eq(c.state, TrapBase.State.AFTER, "and the block is done")


func test_a_reset_starts_the_clock_again() -> void:
	var c := _clock("../Other")
	var s := await _stage([c, _other()])
	c.fire()
	(s.get_node("Other") as MovingBlock).fire()
	await frames(60)
	eq(c.state, TrapBase.State.AFTER, "done after one lap")
	c.reset()
	s.get_node("Other").reset()
	var n := _rises(c)
	c.fire()
	await frames(80)
	check(n[0] >= 3, "it goes on for ever again", {"laps": n[0]})


func test_without_the_option_the_clock_never_ends() -> void:
	var c := _clock("")
	var s := await _stage([c, _other()])
	var n := _rises(c)
	c.fire()
	(s.get_node("Other") as MovingBlock).fire()
	await frames(80)
	check(n[0] >= 3, "the other trap means nothing to it", {"laps": n[0]})


## Pushes Nib to the right until the block is flush with the end of the floor (504); returns the space between them.
func _pushed(gap: float) -> float:
	var b := _block("Pusher")
	b.block_rect = Rect2(300, 288, 48, 48)
	b.push_gap = gap
	b.steps = [{"to": Vector2(156, 0), "speed": 600.0}] as Array[Dictionary]
	var s := await _stage([b], Vector2(400, 336))
	b.fire()
	while b.offset.x < 156.0:
		await frames(1)
	return s.player.feet_rect().position.x - b.current_rect().end.x


func test_push_gap_leaves_that_much_space() -> void:
	var a := await _pushed(5.0)
	check(absf(a - 5.0) < 0.6, "5 pt", {"space": a})


func test_without_push_gap_he_stays_at_its_side() -> void:
	var a := await _pushed(0.1)
	check(a < 0.6, "none to speak of, as before", {"space": a})
