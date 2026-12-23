extends TestSuite
## Batch 07, Level 031 "Round and Round": the ball ring (balls on a circle, the changes of its formula, balls that let go), the ring that
## carries Nib (OrbitRing), and the rest angle of a rotating body.


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array, solids: Array[Rect2] = [Rect2(0, 576, 1296, 144)] as Array[Rect2], spawn := Vector2(200, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 780.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = solids
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(4)
	return s


func _ring() -> BallRing:
	var r := BallRing.new()
	r.name = "Wheel"
	r.center = Vector2(900, 240)
	r.radius = 144.0
	r.spin = 30.0
	return r


func _changes(a: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.assign(a)
	return out


func _die(s: Stage) -> void:
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 300)


## The place the formula gives: centre + radius · (cos, sin).
func _at(r: BallRing, k: int, radius: float) -> Vector2:
	return r.center_now + Vector2.from_angle(deg_to_rad(r.slots[k] + r.angle)) * radius


func test_ring_turns_by_its_clock_and_starts_anew_with_every_life() -> void:
	var r := _ring()
	var s := await _stage([r])
	eq(r.balls.size(), 8, "eight balls")
	await frames(60)
	near(r.angle, r.clock * 30.0, 0.01, "30° a second")
	near(r.ball_at(2).distance_to(_at(r, 2, 144.0)), 0.0, 0.01, "ball 2 is where the formula has it")
	near(r.balls[2].position.distance_to(r.ball_at(2)), 0.0, 0.01, "and so is the disc that kills")
	await _die(s)
	check(r.clock < 0.2, "a new life starts the clock at 0 (%.2f s)" % r.clock)
	near(r.angle, r.clock * 30.0, 0.01, "and the balls at their first places")


func test_ball_kills_by_touch() -> void:
	var r := _ring()
	r.center = Vector2(200, 558)
	r.spin = 0.0
	r.radius = 60.0
	var s := await _stage([r])
	check(s.player.is_active(), "he stands in the middle of the ring")
	hold_dir(1)
	check(await until(func() -> bool: return not s.player.is_active(), 60) >= 0, "and walks into a ball")


func test_zone_change_once_a_life_in_order() -> void:
	var r := _ring()
	r.change_zones = [Rect2(300, 440, 40, 136), Rect2(214, 440, 14, 136)] as Array[Rect2]
	r.changes = _changes([{"zone": 0, "turn": true}, {"zone": 1, "needs": 0, "balls": [0], "radius": 300.0, "time": 0.5}])
	var s := await _stage([r])
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x > 270.0, 60)
	eq(r.started[1], -1.0, "the second line does nothing before the first")
	near(r.spin_now, 30.0, 0.001, "nothing has changed yet")
	await until(func() -> bool: return s.player.global_position.x > 320.0, 60)
	near(r.spin_now, -30.0, 0.001, "the first line turns the wheel round")
	release_all()
	await frames(10)
	hold_dir(-1)
	await until(func() -> bool: return r.started[1] >= 0.0, 60)
	check(r.started[1] > 0.0, "now the second line counts")
	await frames(15)
	var half := r.ball_at(0).distance_to(r.center_now)
	check(half > 200.0 and half < 260.0, "ball 0 is on its way out (%.0f)" % half)
	await frames(20)
	near(r.ball_at(0).distance_to(r.center_now), 300.0, 0.1, "and stays out there")
	near(r.ball_at(1).distance_to(r.center_now), 144.0, 0.1, "the others stay on their circle")
	near(r.spin_now, -30.0, 0.001, "going back over the first line changes nothing")
	await _die(s)
	near(r.spin_now, 30.0, 0.001, "a new life forgets it")
	near(r.ball_at(0).distance_to(r.center_now), 144.0, 0.1, "all of it")


func test_centre_travels_and_a_death_stops_what_has_not_begun() -> void:
	var r := _ring()
	r.trigger_rect = Rect2(180, 500, 60, 76)
	r.changes = _changes([{"spin": 180.0}, {"after": [0, 0.2], "center": Vector2(1000, 240), "time": 0.5},
		{"after": [0, 1.2], "center": Vector2(1000, 400), "time": 0.5}])
	var s := await _stage([r])
	await until(func() -> bool: return r.started[1] >= 0.0, 60)
	near(r.spin_now, 180.0, 0.001, "the first change is there")
	await frames(15)
	near(r.center_now.x, 950.0, 6.0, "half-way after half the time")
	s.player.die(&"test")
	var last := r.center_now.x
	var seen := [last]
	var third := [false]
	r.change_started.connect(func(_r: BallRing, i: int) -> void: third[0] = third[0] or i == 2)
	await until(func() -> bool:
		seen[0] = maxf(seen[0], r.center_now.x)
		return s.player.is_active(), 300)
	check(seen[0] > last, "after a death the motion that has begun goes on")
	check(not third[0], "nothing new begins")


func test_balls_fall_lie_roll_and_leave() -> void:
	var b := MovingBlock.new()
	b.name = "Key"
	b.block_rect = Rect2(20, 300, 48, 48)
	b.trigger_rect = Rect2(180, 500, 60, 76)
	b.steps = [{"to": Vector2(0, -10), "time": 0.1}] as Array[Dictionary]
	var r := _ring()
	r.slots = [0.0, 180.0] as Array[float]
	r.spin = 0.0
	r.change_with = [NodePath("../Key")] as Array[NodePath]
	r.changes = _changes([{"with": 0, "fall": 1900.0}, {"after": [0, 1.2], "roll": -260.0}])
	r.floors = [Rect2(1000, 576, 100, 48)] as Array[Rect2]
	var s := await _stage([b, r], [Rect2(0, 576, 600, 144)] as Array[Rect2])
	await until(func() -> bool: return r.started[0] >= 0.0, 60)
	await frames(65)
	near(r.ball_at(0).x, 1044.0, 0.1, "straight down")
	near(r.ball_at(0).y, 552.0, 0.1, "it lies on the floor under it")
	check(not r.balls[1].visible or r.ball_at(1).y > 776.0, "the other one has no floor and is gone")
	check(r.balls[0].live, "one that lies still kills")
	await until(func() -> bool: return r.started[1] >= 0.0, 60)
	await frames(6)
	check(r.ball_at(0).x < 1030.0, "then it rolls (%.0f)" % r.ball_at(0).x)
	await until(func() -> bool: return r.ball_at(0).y > 560.0, 60)
	check(r.ball_at(0).x < 1000.0, "over the end of the floor and down")
	await _die(s)
	near(r.ball_at(0).y, 240.0, 1.0, "back on the wheel in the new life")


func test_slope_takes_a_falling_ball_down_its_side() -> void:
	var roof := RotatingBody.new()
	roof.name = "Roof"
	roof.rect = Rect2(780, 389, 240, 48)
	roof.pivot = Vector2(900, 413)
	roof.tilt = 45.0
	roof.trigger_rect = Rect2(180, 500, 60, 76)
	roof.steps = [{"to": Vector2(0, 0), "time": 0.05}] as Array[Dictionary]
	var r := _ring()
	r.slots = [90.0] as Array[float]
	r.radius = 10.0
	r.spin = 0.0
	r.change_with = [NodePath("../Roof")] as Array[NodePath]
	r.changes = _changes([{"with": 0, "fall": 1900.0}])
	r.slope_with = NodePath("../Roof")
	var q := Vector2(900, 413)
	r.slope = [q + Vector2(120, -24).rotated(PI / 4), q + Vector2(-120, -24).rotated(PI / 4)] as Array[Vector2]
	r.floors = [Rect2(700, 576, 596, 48)] as Array[Rect2]
	await _stage([roof, r], [Rect2(0, 576, 1296, 144)] as Array[Rect2])
	near(roof.body.rotation, PI / 4, 0.001, "the roof stands at 45°")
	near(roof.carried(Vector2(1020, 389)).distance_to(r.slope[0]), 0.0, 0.01, "its corner is where the slope says")
	check(await until(func() -> bool: return r.ball_at(0).x > 920.0, 90) >= 0, "the ball runs down to the right")
	check(await until(func() -> bool: return absf(r.ball_at(0).y - 552.0) < 0.1, 90) >= 0, "comes down on the floor")
	var x := r.ball_at(0).x
	await frames(10)
	check(r.ball_at(0).x > x + 20.0, "and rolls on along it")


func test_ring_carries_the_door() -> void:
	var ex := MovingExit.new()
	ex.name = "Exit"
	ex.anchors = [Vector2(1100, 576)] as Array[Vector2]
	var r := _ring()
	r.slots = [0.0] as Array[float]
	r.spin = 90.0
	r.carries = NodePath("../Exit")
	var s := await _stage([ex, r])
	near(ex.door.position.distance_to(r.ball_at(0) + Vector2(0, 24)), 0.0, 0.01, "the door hangs where the ball would be")
	var was := ex.door.position
	await frames(20)
	check(ex.door.position.distance_to(was) > 30.0, "and rides round")
	check(not r.balls[0].live, "the ball itself is not there")
	check(s.player.is_active(), "nor does it hurt")


func test_orbit_binds_on_the_first_press_and_slides() -> void:
	var o := OrbitRing.new()
	o.name = "Moon"
	o.center = Vector2(344, 552)
	o.turn_lines = [380.0] as Array[float]
	var s := await _stage([o], [Rect2(176, 576, 48, 48)] as Array[Rect2])
	await frames(30)
	check(not o.bound and not o.look.visible, "nothing is there while he waits")
	near(s.player.global_position.x, 200.0, 0.1, "he stands on his block")
	press("jump")
	await frames(2)
	release("jump")
	check(o.bound and o.look.visible, "any press binds him")
	var p := s.player
	near((p.global_position + Vector2(0, -18)).distance_to(o.ring), 144.0, 0.1, "he is on the circle")
	eq(o.ring.x, 344.0, "Jump does not move the ring")
	hold_dir(1)
	await frames(30)
	near(o.ring.x, 344.0 + 65.0, 5.0, "Right slides it, 130 pt a second")
	release_all()
	await frames(2)
	var x := o.ring.x
	await frames(10)
	eq(o.ring.x, x, "and it stops at once")
	eq(o.way, 1, "clockwise so far")
	check(await until(func() -> bool: return o.turns == 1, 200) >= 0, "his middle comes over the line")
	eq(o.way, -1, "now the other way round")
	await frames(200)
	eq(o.turns, 1, "once")
	await _die(s)
	check(not o.bound and p.orbit == null and not o.look.visible, "a new life starts on the block")
	near(p.global_position.x, 200.0, 1.0, "at the spawn")
	eq(o.way, 1, "with the first way round")
