extends TestSuite
## Movement / jump measurements on programmatic flat stages, driven by real input actions.

const FLOOR: Array[Rect2] = [Rect2(0, 288, 840, 96)]
var T: PlayerTuning = preload("res://player/player_tuning.tres")


func test_run_speed_accel_decel() -> void:
	var s := await flat_stage(FLOOR)
	var p := s.player
	hold_dir(1)
	var f_acc := await until(func() -> bool: return p.velocity.x >= T.run_speed - 0.01, 60)
	await frames(10)
	near(p.velocity.x, T.run_speed, 0.01, "top run speed 165")
	check(f_acc >= 0 and f_acc <= int(ceil(T.accel_time * FPS)) + 1, "reaches top speed in ≈0.06 s", "%d frames" % f_acc)
	hold_dir(0)
	var f_dec := await until(func() -> bool: return is_zero_approx(p.velocity.x), 60)
	check(f_dec >= 0 and f_dec <= int(ceil(T.decel_time * FPS)) + 1, "stops in ≈0.04 s", "%d frames" % f_dec)
	metric("accel_frames", f_acc)
	metric("decel_frames", f_dec)
	# Turnaround uses decel then accel.
	hold_dir(1)
	await frames(20)
	hold_dir(-1)
	var f_turn := await until(func() -> bool: return p.velocity.x <= -T.run_speed + 0.01, 60)
	check(f_turn >= 0 and f_turn <= 8, "full turnaround ≤ 8 frames", f_turn)


func test_jump_apex_and_air_time() -> void:
	var s := await flat_stage(FLOOR)
	var p := s.player
	await frames(3)
	var y0 := p.global_position.y
	var min_y := y0
	press("jump")
	var air := 0
	await frames(2)   # Input.action_press is seen on the next physics tick (same as real key events).
	air = 1
	while not p.is_on_floor() and air < 120:
		min_y = minf(min_y, p.global_position.y)
		air += 1
		await frames(1)
	release("jump")
	var apex := y0 - min_y
	near(apex, T.apex_height(), 1.5, "full jump apex ≈ 78 pt (v²/2g)")
	near(air / FPS, T.air_time(), 2.0 / FPS, "air time ≈ 0.743 s")
	metric("apex_pt", snappedf(apex, 0.01))
	metric("air_time_s", snappedf(air / FPS, 0.001))


func test_jump_distance_running() -> void:
	var s := await flat_stage(FLOOR)
	var p := s.player
	hold_dir(1)
	await frames(15)
	var x0 := p.global_position.x
	press("jump")
	await frames(2)
	await until(func() -> bool: return p.is_on_floor(), 120)
	release("jump")
	var dist := p.global_position.x - x0
	near(dist, T.run_speed * T.air_time(), 4.0, "running jump distance ≈ 122 pt")
	metric("jump_distance_pt", snappedf(dist, 0.1))


func test_variable_jump_height() -> void:
	var s := await flat_stage(FLOOR)
	var p := s.player
	await frames(3)
	var y0 := p.global_position.y
	var heights := {}
	for hold in [2, 6, 12, 40]:
		var min_y := y0
		press("jump")
		for i in hold:
			await frames(1)
			min_y = minf(min_y, p.global_position.y)
		release("jump")
		while not p.is_on_floor():
			await frames(1)
			min_y = minf(min_y, p.global_position.y)
		heights[hold] = y0 - min_y
		await frames(4)
	check(heights[2] < heights[6] and heights[6] < heights[12] and heights[12] <= heights[40] + 0.01,
		"apex grows with hold time", heights)
	check(heights[2] < 0.45 * T.apex_height(), "tap jump much lower than full jump", heights[2])
	near(heights[40], T.apex_height(), 1.5, "held jump reaches full apex")
	metric("apex_by_hold_frames", heights)


func test_coyote_time() -> void:
	# Ledge at x = 300; walk off and press jump N frames after leaving the floor.
	var ledge: Array[Rect2] = [Rect2(0, 288, 300, 96)]
	var results := {}
	# Input is seen one tick after the press, so "late" N means the jump is evaluated N+1 frames
	# after leaving the floor. Coyote 0.08 s = 4.8 frames → N ≤ 3 must jump, N ≥ 5 must not.
	for late in [1, 3, 5, 7]:
		var s := await flat_stage(ledge)
		var p := s.player
		hold_dir(1)
		await until(func() -> bool: return not p.is_on_floor(), 300)
		await frames(late - 1)
		press("jump")
		await frames(3)
		results[late] = p.velocity.y < 0.0
		release_all()
		s.queue_free()
		await frames(2)
	var limit := int(T.coyote_time * FPS)   # 0.08 s = 4.8 frames
	check(results[1] and results[3], "jump allowed within coyote window (≤ %d frames incl. input tick)" % limit, results)
	check(not results[5] and not results[7], "jump refused after coyote window", results)
	metric("coyote_results", results)


func test_jump_buffer() -> void:
	# Drop from a ledge onto low ground; press jump k frames before touchdown.
	var geo: Array[Rect2] = [Rect2(0, 200, 120, 184), Rect2(120, 288, 720, 96)]
	var s := await flat_stage(geo, Vector2(100, 200))
	var p := s.player
	hold_dir(1)
	await until(func() -> bool: return not p.is_on_floor(), 120)
	hold_dir(0)
	var fall_frames := await until(func() -> bool: return p.is_on_floor(), 120)
	s.queue_free()
	await frames(2)
	var results := {}
	for k in [3, 5, 9, 11]:
		s = await flat_stage(geo, Vector2(100, 200))
		p = s.player
		hold_dir(1)
		await until(func() -> bool: return not p.is_on_floor(), 120)
		hold_dir(0)
		await frames(fall_frames - k)
		press("jump")
		await frames(1)
		release("jump")
		var jumped := await until(func() -> bool: return p.velocity.y < -100.0, k + 3) >= 0
		results[k] = jumped
		s.queue_free()
		await frames(2)
	check(results[3] and results[5], "buffered press ≤ 0.10 s before landing jumps on touchdown", results)
	check(not results[9] and not results[11], "press > 0.10 s (+1 input tick) early is dropped", results)
	metric("buffer_results", results)


func test_walls_ceiling_one_way() -> void:
	var geo: Array[Rect2] = [Rect2(0, 288, 840, 96), Rect2(600, 0, 24, 288), Rect2(120, 220, 96, 12)]
	var s := await flat_stage(geo)
	var p := s.player
	hold_dir(1)
	await frames(200)
	near(p.global_position.x, 600 - T.collider_size.x / 2.0, 0.6, "wall stops the player at its face")
	hold_dir(0)
	# Ceiling: stand under the 12-pt slab (bottom y 232, 56 above floor) and jump → head bump.
	await run_to(p, 168)
	hold_dir(0)
	await frames(10)
	var y0 := p.global_position.y
	var min_y := y0
	press("jump")
	for i in 30:
		await frames(1)
		min_y = minf(min_y, p.global_position.y)
	release("jump")
	check(y0 - min_y <= (288.0 - T.collider_size.y) - 232.0 + 0.6, "ceiling caps the jump (head bump)", y0 - min_y)
	await wait_grounded(p)
	# One-way platform: jump up through it from below, land on top.
	var ow := OneWayPlatform.new()
	ow.rect = Rect2(420, 230, 72, 12)
	s.add_child(ow)
	await frames(2)
	await run_to(p, 456)
	hold_dir(0)
	await frames(8)
	await jump(30)
	await wait_grounded(p)
	near(p.global_position.y, 230, 0.6, "jumped up through one-way platform and stands on it")


func test_fall_speed_cap() -> void:
	var s := await flat_stage([Rect2(0, 900, 840, 96)], Vector2(63, -400), 5000.0)
	var p := s.player
	var vmax := 0.0
	for i in 120:
		await frames(1)
		vmax = maxf(vmax, p.velocity.y)
	near(vmax, T.max_fall_speed, 0.01, "fall speed capped at 600")


func test_spring_launch() -> void:
	var s := await flat_stage(FLOOR)
	var p := s.player
	var sp := Spring.new()
	sp.position = Vector2(200, 288)
	s.add_child(sp)
	await frames(2)
	# Walk to the spring, hop onto it.
	await run_to(p, 170)
	hold_dir(0)
	await frames(10)
	press("jump")
	hold_dir(1)
	await frames(6)
	hold_dir(0)
	release("jump")
	var launched := await until(func() -> bool: return p.velocity.y <= T.spring_velocity + 30.0, 90)
	check(launched >= 0, "standing on the spring launches the player", p.velocity.y)
	var top := p.global_position.y
	var min_y := top
	for i in 120:   # first arc only (the player lands back on the spring and bounces again)
		await frames(1)
		min_y = minf(min_y, p.global_position.y)
		if p.velocity.y >= 0.0:
			break
	var h := (288 - 18) - min_y
	near(h, T.spring_velocity * T.spring_velocity / (2.0 * T.gravity), 3.0, "spring apex ≈ 181 pt above spring top")
	eq(sp.launch_count >= 1, true, "spring launch counted")
	metric("spring_apex_pt", snappedf(h, 0.1))
