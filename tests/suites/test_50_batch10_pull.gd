extends TestSuite
## Batch 10, reference L39 (docs/research/batch10_l39_measured.md): gravity that turns over by the level's clock (ControlRule.beat_pull,
## Player.set_pull). Up is weak and has no limit, down is as always; he hangs from whatever is over his head and walks there.

const PULL := 219.0


func _stage(ceiling := true, air := 1.0, spawn := Vector2(300, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	var solids: Array[Rect2] = [Rect2(0, 576, 1296, 144)]
	if ceiling:
		solids.append(Rect2(0, 300, 1296, 48))
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	var b := Beat.new()
	b.name = "Clock"
	b.first = 2.0
	b.period = 2.0
	s.add_child(b)
	var c := ControlRule.new()
	c.name = "Pull"
	c.show_cue = false
	c.beat_with = NodePath("../Clock")
	c.beat_pull = PULL
	c.beat_pull_air = air
	s.add_child(c)
	world.add_child(s)
	await frames(2)
	return s


func _turn(s: Stage, n: int) -> void:
	await until(func() -> bool: return s.player.pull_count >= n, 700)


func test_he_rises_hangs_and_falls_by_the_clock() -> void:
	var s := await _stage()
	var p := s.player
	eq(p.pull_accel, 0.0, "normal at first")
	await _turn(s, 1)
	near((s.get_node("Clock") as Beat).clock, 2.0, 0.03, "the first turn")
	var y0 := p.global_position.y
	await frames(60)
	near(y0 - p.global_position.y, 0.5 * PULL, 4.0, "1 s of rising from rest")
	near(-p.velocity.y, PULL, 5.0, "no more than the pull gives him")
	await until(func() -> bool: return p.is_hanging(), 120)
	near(p.global_position.y, 348 + 36, 1.0, "his head is at the ceiling")
	await _turn(s, 2)
	await wait_grounded(p)
	near(p.global_position.y, 576, 1.0, "back on the floor")
	near(p.global_position.x, 300, 0.5, "straight up and down")


func test_he_walks_along_the_ceiling_and_jump_does_nothing() -> void:
	var s := await _stage(true, 0.8)
	var p := s.player
	await _turn(s, 1)
	hold_dir(1)
	await frames(20)
	near(p.velocity.x, 244 * 0.8, 1.0, "slower in the air after a turn")
	await until(func() -> bool: return p.is_hanging(), 120)
	await frames(8)
	near(p.velocity.x, 244, 1.0, "his usual speed along the ceiling")
	press("jump")
	await frames(6)
	check(p.is_hanging(), "a press does not take him off")
	release("jump")
	await _turn(s, 2)
	await frames(10)
	near(p.velocity.x, 244 * 0.8, 1.0, "and falling")
	await wait_grounded(p)
	await frames(8)
	near(p.velocity.x, 244, 1.0, "the usual speed on the floor")


func test_a_turn_stops_a_fall_and_keeps_a_jump() -> void:
	var s := await _stage(false)
	var p := s.player
	p.global_position = Vector2(300, 400)
	await frames(8)
	check(p.velocity.y > 200.0, "falling")
	p.set_pull(PULL)
	eq(p.velocity.y, 0.0, "stopped in the air")
	p.set_pull(0.0)
	await wait_grounded(p)
	press("jump")
	await frames(6)
	var v := p.velocity.y
	check(v < -200.0, "on his way up", v)
	p.set_pull(PULL)
	eq(p.velocity.y, v, "the jump goes on")
	release("jump")
	await frames(10)
	check(p.velocity.y < v, "even with the button let go", p.velocity.y)
	p.set_pull(0.0)
	eq(p.velocity.y, 0.0, "the turn back stops the rise")


func test_a_new_life_starts_the_right_way_up() -> void:
	var s := await _stage(false)
	var p := s.player
	s.kill_top_y = 200.0
	p.kill_top_y = 200.0
	await _turn(s, 1)
	p.velocity.y = -900.0
	await until(func() -> bool: return s.player.pull_count == 0, 300)
	eq(p.pull_accel, 0.0, "normal again")
	await until(func() -> bool: return p.is_active(), 300)
	await frames(90)
	eq(p.pull_count, 0, "the clock starts anew")
	near(p.global_position.y, 576, 1.0, "standing")


func test_no_other_level_knows_the_pull() -> void:
	var s := await flat_stage([Rect2(0, 288, 1296, 96)] as Array[Rect2])
	await frames(150)
	eq(s.player.pull_count, 0, "never turned")
	check(not s.player.is_hanging(), "not hanging")
