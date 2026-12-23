extends TestSuite
## Batch 09, stage 037·5: a door that shrinks away and grows again somewhere else (MovingExit.hop_vanish).

const HOME := Vector2(1100, 480)


func after_each() -> void:
	release_all()
	await super()


func _stage(vanish: Array[Vector3]) -> Array:
	var s := Stage.new()
	s.spawn_point = Vector2(700, 480)
	s.kill_y = 900.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 480, 1296, 240)] as Array[Rect2]
	s.add_child(t)
	var e := MovingExit.new()
	e.name = "Exit"
	e.anchors = [Vector2(400, 480), HOME] as Array[Vector2]
	e.triggers = [Rect2(300, 300, 300, 200)] as Array[Rect2]
	e.hop_time = 0.3
	e.hop_vanish = vanish
	s.add_child(e)
	world.add_child(s)
	await frames(5)
	return [s, e]


func test_it_shrinks_away_and_grows_at_the_other_end() -> void:
	var a := await _stage([Vector3(0.2, 0.2, 0.2)] as Array[Vector3])
	var s: Stage = a[0]
	var e: MovingExit = a[1]
	var full := e.door.sprite.scale
	hold_dir(-1)
	check(await until(func() -> bool: return e.hopping, 120) >= 0, "his step into the zone sends it away")
	var seen := {"small": 0, "gone": 0, "between": 0, "open": 0}
	var last := 99.0
	var n := 0
	while e.hopping and n < 120:
		var k := e.door.sprite.scale.x / full.x
		if e.door.position.x == 400.0:
			check(k <= last + 0.001, "at the old place it only gets smaller", [k, last])
			last = k
		seen.small += 1 if k > 0.0 and k < 1.0 else 0
		seen.gone += 1 if not e.door.sprite.visible else 0
		seen.between += 1 if e.door.position != Vector2(400, 480) and e.door.position != HOME else 0
		seen.open += 1 if e.door.enabled else 0
		near(e.door.sprite.position.y + 8.0 * e.door.sprite.scale.y, -24.0, 0.01, "around its middle")
		n += 1
		await frames(1)
	near(n, 36, 3, "0.6 s in all")
	near(seen.gone, 12, 3, "0.2 s of it gone")
	check(seen.small > 15, "it is seen getting smaller and bigger", seen.small)
	eq(seen.between, 0, "never on the way between the two places")
	eq(seen.open, 0, "nobody gets in meanwhile")
	eq(e.door.position, HOME, "it stands at the second place")
	near(e.door.sprite.scale.x, full.x, 0.001, "in full size")
	check(e.door.enabled and e.state == TrapBase.State.AFTER, "open again, the hop is over")
	var done := [false]
	s.cleared.connect(func(_s: Stage) -> void: done[0] = true)
	hold_dir(1)
	check(await until(func() -> bool: return done[0], 400) >= 0, "and it is the real one")


func test_a_death_in_the_middle_puts_it_back() -> void:
	var a := await _stage([Vector3(0.2, 0.2, 0.2)] as Array[Vector3])
	var e: MovingExit = a[1]
	for wait: int in [6, 18, 30]:
		e.fire()
		await frames(wait)
		e.reset()
		await frames(2)
		eq(e.door.position, Vector2(400, 480), "reset after %d frames: first place" % wait)
		check(e.door.sprite.visible and is_equal_approx(e.door.sprite.scale.x, 3.0) and e.door.enabled, "in full size, open")
		await frames(60)
		eq(e.door.position, Vector2(400, 480), "and it stays")


func test_without_the_option_it_travels_as_before() -> void:
	var a := await _stage([] as Array[Vector3])
	var e: MovingExit = a[1]
	e.fire()
	await frames(9)
	check(e.door.position.x > 450.0 and e.door.position.x < 1050.0, "under way", e.door.position)
	eq(e.door.sprite.scale, Vector2(3, 3), "in full size")
	await frames(20)
	eq(e.door.position, HOME, "arrived")
