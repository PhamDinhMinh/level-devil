extends TestSuite
## Batch 14, reference L44 S3 and S4 (docs/research/batch14_l44_measured.md): Nib is a ship (traps/ship_ride.gd).

const ShipRide := preload("res://traps/ship_ride.gd")
const FLOOR: Array[Rect2] = [Rect2(0, 576, 1296, 144)]
const NONE: Array[Rect2] = [Rect2(0, 700, 1296, 20)]


func _ship(p := {}) -> ShipRide:
	var t := ShipRide.new()
	t.name = "Ship"
	for k: String in p:
		t.set(k, p[k])
	return t


func _stage(more: Array[Node], solids := NONE, spawn := Vector2(640, 378)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for n in more:
		s.add_child(n)
	world.add_child(s)
	await frames(3)
	return s


func _push(on: bool) -> void:
	if on:
		Input.action_press("jump")
	else:
		Input.action_release("jump")


func test_he_turns_pushes_and_glides() -> void:
	var t := _ship()
	var s := await _stage([t])
	eq(s.player.ride, t, "he is the ship")
	await frames(20)
	near(t.middle().y, 360.0, 0.1, "and hangs still")
	hold_dir(1)
	await frames(60)
	hold_dir(0)
	near(t.angle, 133.0, 3.0, "133 deg in a second")
	near(t.middle().x, 640.0, 0.1, "turning alone does not move him")
	t.angle = 90.0
	_push(true)
	await frames(60)
	_push(false)
	near(t.speed.x, 155.0, 5.0, "215 − 60 pt/s² to the right")
	near(t.middle().y, 360.0, 1.0, "straight on")
	await frames(60)
	near(t.speed.x, 95.0, 6.0, "he slows down by himself")
	await frames(120)
	eq(t.speed, Vector2.ZERO, "until he stands")
	eq(t.pushes, 1, "one push")
	s.restart()
	await frames(2)
	near(t.angle, 0.0, 0.1, "upright in a new life")
	near(t.middle().x, 640.0, 0.1, "at the start")


func test_edges_join() -> void:
	var t := _ship({"field": Rect2(240, 100, 800, 500)})
	var s := await _stage([t], NONE, Vector2(1000, 378))
	t.speed = Vector2(200, 0)
	await frames(20)
	check(t.middle().x < 300.0 and t.laps == 1, "out on the right, in on the left")
	near(t.middle().y, 360.0, 0.5, "at the same height")
	t.speed = Vector2(0, -400)
	await frames(50)
	check(t.middle().y > 300.0 and t.laps == 2, "out at the top, in at the bottom")
	s.queue_free()
	var u := _ship({"field": Rect2(240, 100, 800, 500), "joins": "ends"})
	var s2 := await _stage([u], NONE, Vector2(1000, 378))
	u.speed = Vector2(200, 0)
	await frames(30)
	near(u.middle().x, 1040.0, 0.1, "an edge that does not join stops him")
	eq(s2.player.state, Player.State.ACTIVE, "alive")
	s2.queue_free()
	var w := _ship({"field": Rect2(240, 100, 800, 500), "joins": "ends", "edge_kills": true})
	var s3 := await _stage([w], NONE, Vector2(1000, 378))
	w.speed = Vector2(200, 0)
	await frames(30)
	check(s3.player.state != Player.State.ACTIVE, "or kills him")


func test_he_lands_and_crashes() -> void:
	for c: Array in [[50.0, 0.0, true], [150.0, 0.0, false], [50.0, 60.0, false], [50.0, 25.0, true]]:
		var t := _ship({"solid": true, "sink": 25.0})
		var s := await _stage([t], FLOOR, Vector2(640, 576))
		await frames(5)
		check(t.standing and s.player.is_on_floor(), "he stands at the start")
		var dead := [0]
		s.player_died.connect(func(_s: Stage, _c: StringName) -> void: dead[0] += 1)
		s.player.global_position.y = 560.0
		t.standing = false
		t.angle = c[1]
		t.speed = Vector2(0, c[0])
		await frames(50)
		eq(dead[0] == 0 and t.standing, c[2], "at %s pt/s, leaning %s" % [c[0], c[1]])
		if c[2]:
			near(t.angle, 0.0, 0.1, "he comes upright")
			near(s.player.global_position.y, 576.0, 0.6, "feet on the floor")
		s.queue_free()
		await frames(2)


func test_he_takes_off_sinks_and_stops_at_a_wall() -> void:
	var t := _ship({"solid": true, "sink": 25.0, "bump_speed": -1.0})
	var s := await _stage([t], [Rect2(0, 576, 1296, 144), Rect2(700, 300, 40, 276)], Vector2(640, 576))
	await frames(5)
	_push(true)
	await frames(40)
	_push(false)
	check(not t.standing and s.player.global_position.y < 560.0, "off the floor")
	await frames(150)
	near(t.speed.y, 25.0, 0.5, "he sinks slowly")
	t.speed = Vector2(160, 0)
	await frames(30)
	check(s.player.global_position.x < 690.0 and absf(t.speed.x) < 1.0, "the wall stops him")
	eq(s.player.state, Player.State.ACTIVE, "bump_speed −1: alive")


func test_the_bot_can_fly() -> void:
	for p: Dictionary in [{"field": Rect2(240, 100, 800, 500)}, {"sink": 25.0}, {"gravity": 60.0, "drag": 0.0}]:
		var t := _ship(p)
		var s := await _stage([t])
		var b := SolutionBot.new(get_tree(), s)
		var r: Dictionary = await b.run(PackedStringArray(["ship 850 250", "ship 400 480", "turn 45", "hang 640 300 300"]))
		eq(r.reason, "script ended without clearing", "it got everywhere with %s" % p)
		near(t.middle().distance_to(Vector2(640, 300)), 0.0, 45.0 if t.gravity == 0.0 else 130.0, "and hangs there")
		s.queue_free()
		await frames(2)


func test_half_over_an_edge_he_is_seen_on_both_sides() -> void:
	var t := _ship({"field": Rect2(240, 100, 800, 500)})
	var s := await _stage([t], NONE, Vector2(1034, 378))
	t.angle = 50.0
	await frames(2)
	var twin := t.get_node("OtherHalf") as Sprite2D
	var nib := s.player.sprite
	check(twin.visible, "his other half")
	near(twin.global_transform.origin.distance_to(nib.global_transform.origin - Vector2(800, 0)), 0.0, 0.5, "one field further")
	near(twin.global_rotation, nib.global_rotation, 0.001, "turned like him")
	eq([twin.global_scale.snapped(Vector2(0.01, 0.01)), twin.offset, twin.centered], [nib.global_scale.snapped(Vector2(0.01, 0.01)), nib.offset, nib.centered], "the same picture")
	check(s.player.z_index < 1 and t.z_index < 1, "both go under the frame (the terrain is at 1)")
	s.player.global_position.x = 900.0
	await frames(2)
	check(not twin.visible, "away from the edge there is only one of him")
