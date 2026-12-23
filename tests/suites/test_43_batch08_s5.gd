extends TestSuite
## Batch 08, Level 033 stage 5: a saw that only carries him (SawBlade.harmless, push_at), a door that comes on by itself
## (MovingExit.hop_after), a held button that does not count (FirstInput.fresh_only).

const FLOOR: Array[Rect2] = [Rect2(0, 336, 1296, 384)]


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array, spawn := Vector2(600, 336)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = FLOOR
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(6)
	return s


func _saw(push: float, mild := true) -> SawBlade:
	var b := SawBlade.new()
	b.name = "Saw"
	b.center = Vector2(900, 312)
	b.radius = 72.0
	b.harmless = mild
	b.push_at = push
	b.steps = [{"to": Vector2(400, 312), "speed": 450.0}, {"wait": 0.2, "to": Vector2(500, 312), "speed": 450.0}] as Array[Dictionary]
	return b


func test_a_harmless_saw_takes_him_along() -> void:
	var b := _saw(60.0)
	var s := await _stage([b])
	check(not b.can_hurt(), "it does not count as a danger")
	b.fire()
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 200)
	check(s.player.is_active(), "it does nothing to him")
	near(s.player.global_position.x, 340.0, 1.0, "taken along, 60 pt before its centre; it backed off without him")
	near(s.player.global_position.y, 336.0, 1.0, "still on the floor")


func test_a_harmless_saw_without_push_runs_through_him() -> void:
	var b := _saw(0.0)
	var s := await _stage([b])
	b.fire()
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 200)
	check(s.player.is_active(), "alive")
	near(s.player.global_position.x, 600.0, 0.5, "where he was")


func test_an_ordinary_saw_still_kills() -> void:
	var b := _saw(0.0, false)
	var s := await _stage([b])
	check(b.can_hurt(), "a danger")
	b.fire()
	check(await until(func() -> bool: return not s.player.is_active(), 200) >= 0, "dead")


func _door(after: Array) -> MovingExit:
	var e := MovingExit.new()
	e.name = "Exit"
	e.anchors = [Vector2(1100, 336), Vector2(900, 336), Vector2(800, 336)] as Array[Vector2]
	e.triggers = [] as Array[Rect2]
	e.hop_linear = true
	e.hop_time = 0.2
	e.hop_after.assign(after)
	return e


func test_a_door_comes_on_by_itself() -> void:
	var e := _door([0.5])
	var s := await _stage([e], Vector2(200, 336))
	e.fire()
	await frames(20)
	near(e.door.position.x, 900.0, 0.5, "it has stopped")
	await frames(18)
	near(e.door.position.x, 900.0, 0.5, "it stands there")
	await frames(24)
	near(e.door.position.x, 800.0, 0.5, "and comes on")
	eq(e.state, TrapBase.State.AFTER, "done")
	e.reset()
	near(e.door.position.x, 1100.0, 0.5, "a new life starts at the first place")
	check(s.player.is_active(), "nobody hurt")


func test_without_the_option_the_door_waits() -> void:
	var e := _door([])
	await _stage([e], Vector2(200, 336))
	e.fire()
	await frames(120)
	near(e.door.position.x, 900.0, 0.5, "one hop, then it waits for a zone")


func _first(fresh: bool) -> FirstInput:
	var c := FirstInput.new()
	c.name = "First"
	c.actions = PackedStringArray(["jump"])
	c.fresh_only = fresh
	return c


func test_a_held_button_does_not_count_when_fresh_only() -> void:
	press("jump")
	await frames(3)
	var c := _first(true)
	await _stage([c])
	await frames(20)
	eq(c.state, TrapBase.State.BEFORE, "held from before: nothing")
	release("jump")
	await frames(3)
	press("jump")
	await frames(3)
	check(c.state != TrapBase.State.BEFORE, "a new press counts")


func test_a_held_button_counts_as_before_without_it() -> void:
	press("jump")
	await frames(3)
	var c := _first(false)
	await _stage([c])
	await frames(6)
	check(c.state != TrapBase.State.BEFORE, "as before")
