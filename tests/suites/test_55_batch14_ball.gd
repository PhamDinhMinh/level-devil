extends TestSuite
## Batch 14, reference L44 S1 and S5: Nib as a ball (Player.ride): two standing paddles (pong_ride) and one that lies (ball_ride).

const PONG := preload("res://traps/pong_ride.gd")
const BALL := preload("res://traps/ball_ride.gd")
const PADDLE := preload("res://traps/pong_paddle.gd")


class Brick extends Node2D:
	var rect := Rect2()
	var normals: Array[Vector2] = []

	func ball_rect() -> Rect2:
		return rect

	func ball_hit(_nib: Player, n: Vector2) -> void:
		normals.append(n)


func _paddle(nam: String, p: Dictionary) -> TrapBase:
	var t: TrapBase = PADDLE.new()
	t.name = nam
	for k: String in p:
		t.set(k, p[k])
	return t


func _stage(more: Array) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(648, 342)
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 0, 48, 720), Rect2(1248, 0, 48, 720), Rect2(48, 0, 1200, 72)] as Array[Rect2]
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for n: Node in more:
		s.add_child(n)
	world.add_child(s)
	await frames(2)
	return s


func _pong() -> Array:
	var ride: TrapBase = PONG.new()
	ride.name = "Ball"
	ride.paddle_l = NodePath("../L")
	ride.paddle_r = NodePath("../R")
	var s := await _stage([_paddle("L", {"side": -1, "middle_x": 144.0}), _paddle("R", {"side": 1}), ride])
	return [s, ride]


func test_pong_he_waits_and_the_button_says_which_way() -> void:
	for side: int in [-1, 1]:
		var a := await _pong()
		var s: Stage = a[0]
		await frames(40)
		eq(s.player.global_position, Vector2(648, 342), "he hangs where he starts")
		hold_dir(side)
		await frames(31)
		near(s.player.global_position.x, 648 + side * 110, 5.0, "220 pt/s to the side of the button")
		near((s.get_node("R") as Node).middle, 324 + side * 100, 5.0, "the right paddle goes down with Right")
		near((s.get_node("L") as Node).middle, 324 - side * 100, 5.0, "the left one the other way")
		hold_dir(0)
		s.queue_free()
		await frames(2)


func test_pong_the_spot_decides_the_way() -> void:
	for off: float in [-55.0, 0.0, 60.0]:
		var a := await _pong()
		var bot := SolutionBot.new(get_tree(), a[0])
		var got := [NAN]
		a[1].hit.connect(func(_n: int, _s: int) -> void: got[0] = a[1].slope, CONNECT_ONE_SHOT)
		var r := await bot.run(PackedStringArray(["press r", "wait 4", "press 0", "meet %d" % off]))
		near(got[0], signf(off) * 0.75 + (off - signf(off) * 48.0) / 24.0 * 0.15, 0.05, "slope from the spot %d" % off)
		check(not r.died, "he lives")
		(a[0] as Stage).queue_free()
		await frames(2)


func test_pong_the_same_spot_twice_kills_and_a_death_puts_all_back() -> void:
	var a := await _pong()
	var s: Stage = a[0]
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray(["press r", "wait 4", "press 0", "meet 10", "meet 10", "meet 10"]))
	check(r.died and a[1].hits == 2, "teeth where he touched the right paddle", r)
	await until(func() -> bool: return s.player.is_active(), 180)
	await frames(2)
	eq(a[1].hits, 0, "a new life")
	eq((s.get_node("R") as Node).length, 192.0, "long again")
	eq((s.get_node("R") as Node).bitten, -1, "no teeth")
	eq(s.player.global_position, Vector2(648, 342), "he hangs in the middle")


func _breakout(bricks: Array) -> Array:
	var ride: TrapBase = BALL.new()
	ride.name = "Ball"
	ride.paddle = NodePath("../Pad")
	var paths: Array[NodePath] = []
	for i in bricks.size():
		bricks[i].name = "Brick%d" % i
		paths.append(NodePath("../Brick%d" % i))
	ride.blocks = paths
	var s := await _stage([_paddle("Pad", {"lies": true, "middle_x": 648.0, "rest_y": 560.0})] + bricks + [ride])
	return [s, ride]


func test_ball_the_bot_plays_it_and_the_spot_decides_the_way() -> void:
	for off: float in [-40.0, 0.0, 40.0]:
		var a := await _breakout([])
		var bot := SolutionBot.new(get_tree(), a[0])
		var got := [Vector2.DOWN]
		a[1].hit.connect(func(_n: int, _o: float) -> void: got[0] = a[1].dir, CONNECT_ONE_SHOT)
		var r := await bot.run(PackedStringArray(["press l", "wait 4", "press 0", "meet %d" % off]))
		near(rad_to_deg(Vector2.UP.angle_to(got[0])), off / 96.0 * 60.0, 4.0, "angle from the spot %d" % off)
		check(not r.died, "he lives")
		(a[0] as Stage).queue_free()
		await frames(2)


func test_ball_a_block_throws_him_back_from_every_side() -> void:
	for c: Array in [[Vector2(-1, 0), Vector2(700, 300)], [Vector2(1, 0), Vector2(500, 300)], [Vector2(0, -1), Vector2(600, 200)], [Vector2(0, 1), Vector2(600, 400)]]:
		var b := Brick.new()
		b.rect = Rect2(552, 276, 96, 48)
		var a := await _breakout([b])
		var ride: TrapBase = a[1]
		var way: Vector2 = c[0]
		var now: Dictionary = {}
		var p: Vector2 = c[1]
		var d := way if way.x != 0.0 else -way
		for i in 60:
			now = ride.step(p, d, 5.0)
			p = now.at
			d = now.dir
			if not now.met.is_empty():
				break
		eq(now.met.size(), 1, "he meets it going %s" % way)
		eq(now.met[0][1], -(way if way.x != 0.0 else -way), "thrown back the way he came")
		check(not b.rect.intersects(Rect2(p - Vector2(12, 18), Vector2(24, 36))), "and he is not in it")
		(a[0] as Stage).queue_free()
		await frames(2)


func test_ball_missing_the_paddle_is_a_fall() -> void:
	var a := await _breakout([])
	var bot := SolutionBot.new(get_tree(), a[0])
	var r := await bot.run(PackedStringArray(["press l", "wait 600"]))
	check(r.died, "held to one side he falls past it", r)
