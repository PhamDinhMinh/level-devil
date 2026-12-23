extends TestSuite
## Batch 09, 037·1: BouncingBall, the ball that comes down a ramp (reference L37 S1). The way measured in the reference, the walls and corners,
## the same way in every life, rolling (bounce 0), flying straight on (gravity 0), what it does to Nib and to the stage's reset.

const Ball := preload("res://traps/bouncing_ball.gd")
## The room of the reference in play px (capture x − 160): left wall, lower floor, ramp, upper floor.
const REF: Array[Vector2] = [Vector2(48, -400), Vector2(48, 480), Vector2(160, 480), Vector2(1096, 192), Vector2(1500, 192)]


func after_each() -> void:
	release_all()
	await super()


func _ball(surface: Array[Vector2], start: Vector2, vel: Vector2, r := 48.0) -> Ball:
	var b := Ball.new()
	b.name = "Ball"
	b.start = start
	b.velocity = vel
	b.radius = r
	b.surface = surface
	return b


func _stage(nodes: Array, spawn := Vector2(100, 700)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 900.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 700, 1296, 48)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(4)
	return s


func test_the_measured_way() -> void:
	var b := _ball(REF, Vector2(1026, -48), Vector2(0, 360))
	await _stage([b])
	b.fire(null)
	# seconds after it passes y −48 → centre in the recording (research S1, 12 runs, ± 8; bounce 3 comes 0.05 s = 18 px early)
	var want := {36: Vector2(1026, 164), 73: Vector2(902, 71), 127: Vector2(721, 255), 150: Vector2(582, 224), 204: Vector2(270, 395)}
	var top := 9999.0
	var turn := 0.0
	for f in range(1, 900):
		await get_tree().physics_frame
		if want.has(f):
			check(b.pos.distance_to(want[f]) < 20.0, "%.2f s: where the reference had it" % (f / 60.0), [b.pos, want[f]])
		if f > 300:
			top = minf(top, b.pos.y)
			turn = maxf(turn, b.pos.x)
		if absf(b.vel.x) > 360.01 or absf(b.vel.y) > 360.01:
			check(false, "over the limit of 360 at frame %d" % f)
			break
	near(turn, 710.0, 25.0, "back from the wall it climbs to the middle of the ramp, no higher")
	check(b.disc.live, "and it is still there after 15 s")


func test_a_mirror_loses_nothing() -> void:
	var flat: Array[Vector2] = [Vector2(0, 0), Vector2(0, 500), Vector2(400, 500), Vector2(400, 0)]
	var b := _ball(flat, Vector2(200, 400), Vector2(100, 0), 20.0)
	await _stage([b])
	b.fire(null)
	var peak := 9999.0
	for f in 600:
		await get_tree().physics_frame
		if f > 480:
			peak = minf(peak, b.pos.y)
		if b.pos.x > 380.01 or b.pos.x < 19.99 or b.pos.y > 480.01:
			check(false, "inside the wall or the floor", b.pos)
			break
	near(peak, 400.0, 4.0, "after ten seconds of bounces it still comes up to where it started")
	near(absf(b.vel.x), 100.0, 0.01, "the walls turn it round and take nothing")


func test_the_same_in_every_life() -> void:
	var b := _ball(REF, Vector2(1026, -48), Vector2(0, 360))
	var s := await _stage([b])
	var ways: Array = []
	for life in 3:
		check(not b.disc.live and not b.disc.hazard.active, "life %d: not there before it is fired" % life)
		b.fire(null)
		var way := PackedVector2Array()
		for f in 400:
			await get_tree().physics_frame
			way.append(b.pos)
		ways.append(way)
		s.restart()
		await frames(4 + life * 3)
	eq(ways[1], ways[0], "the second life: to the point the same way")
	eq(ways[2], ways[0], "the third as well")


func test_it_rolls_without_a_hop() -> void:
	var line: Array[Vector2] = [Vector2(-240, 216), Vector2(216, 216), Vector2(1128, 504), Vector2(1248, 504), Vector2(1248, 216)]
	var b := _ball(line, Vector2(-40, 192), Vector2(300, 0), 24.0)
	b.bounce = 0.0
	await _stage([b])
	b.fire(null)
	var off := 0.0
	var last := -40.0
	var back := 0.0
	for f in 420:
		await get_tree().physics_frame
		back = maxf(back, last - b.pos.x)
		last = b.pos.x
		if b.pos.x > 400.0 and b.pos.x < 1120.0:
			var n := Geometry2D.get_closest_point_to_segment(b.pos, line[1], line[2])
			off = maxf(off, n.distance_to(b.pos) - 24.0)
	near(back, 0.0, 0.01, "always downhill, never back")
	near(off, 0.0, 0.5, "on the ramp it stays on the ground")
	near(b.pos.x, 1224.0, 0.5, "it comes to rest in the corner")
	near(b.pos.y, 480.0, 0.5, "on the floor")


func test_straight_on_and_gone() -> void:
	var b := _ball([] as Array[Vector2], Vector2(-180, 168), Vector2(750, 0))
	b.gravity = 0.0
	b.max_speed = 750.0
	await _stage([b])
	b.fire(null)
	await frames(60)
	near(b.pos.y, 168.0, 0.01, "no gravity: it keeps its height")
	near(b.pos.x, 570.0, 13.0, "750 pt/s")
	await frames(90)
	check(not b.disc.live and b.state == TrapBase.State.AFTER, "out of the picture it is gone")


func test_it_kills_and_goes_on() -> void:
	var b := _ball([Vector2(0, 700), Vector2(1296, 700)] as Array[Vector2], Vector2(300, 652), Vector2(-240, 0))
	var s := await _stage([b])
	var died := [0]
	s.player.died.connect(func(_c: StringName) -> void: died[0] += 1)
	await frames(20)
	eq(died[0], 0, "a ball that has not set off does nothing")
	b.fire(null)
	check(await until(func() -> bool: return died[0] > 0, 90) >= 0, "it rolls into him: dead")
	var at := b.pos.x
	await frames(4)
	check(b.pos.x < at, "it goes on after his death", [at, b.pos.x])
	check(await until(func() -> bool: return b.state == TrapBase.State.BEFORE, 300) >= 0, "the reset takes it back")
	check(not b.disc.live, "unseen again")
	eq(b.pos, b.start, "at its start")
