extends TestSuite
## Batch 05 pieces of reference L25 (docs/research/batch05_l25_measured.md): a dashed line that is only drawn, one that leaves at a
## constant speed, one that comes and goes (HiddenPlatform.fake / linear / APPEAR), the pit that is always under Nib
## (ShiftingGap.follow) and the floor spike that turns into an arrow (SpikeRunner).

const FLOOR: Array[Rect2] = [Rect2(0, 576, 1296, 144)]


func after_each() -> void:
	release_all()


func _stage(nodes: Array, spawn := Vector2(600, 576), solids: Array[Rect2] = FLOOR) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(12)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


func _line(n: String, rect: Rect2) -> HiddenPlatform:
	var h := HiddenPlatform.new()
	h.name = n
	h.platform_rect = rect
	h.one_way = true
	h.reveal = HiddenPlatform.Reveal.ALWAYS
	h.line_look = true
	return h


func _put(p: Player, at: Vector2) -> void:
	p.global_position = at
	p.velocity = Vector2.ZERO
	await frames(2)       # he is off the floor he stood on


func test_fake_line_is_drawn_like_a_real_one_but_never_holds() -> void:
	var real := _line("Real", Rect2(200, 400, 96, 12))
	var fake := _line("Fake", Rect2(400, 400, 96, 12))
	fake.fake = true
	var s := await _stage([real, fake])
	check(fake.body.visible and fake._vis.visible, "the fake line is drawn")
	eq(fake._vis.look, real._vis.look, "with the look of a real one")
	eq(fake._vis.rect.size, real._vis.rect.size, "and its size")
	eq(fake._vis.z_index, real._vis.z_index, "in the same layer")
	check(fake.floor_only_rects().is_empty() and fake.solid_rects().is_empty(), "the validator does not count on it")
	var p := s.player
	await _put(p, Vector2(248, 380))
	await until(func() -> bool: return p.is_on_floor(), 60)
	near(p.global_position.y, 400.0, 1.0, "Nib stands on the real line")
	await _put(p, Vector2(448, 380))
	await until(func() -> bool: return p.is_on_floor(), 90)
	near(p.global_position.y, 576.0, 1.0, "and falls through the fake one")
	fake.reset()
	await frames(3)
	check(fake.shape.disabled, "a reset does not make it real")
	await _free(s)


func test_line_leaves_at_constant_speed_without_nib() -> void:
	var h := _line("Run", Rect2(560, 400, 96, 12))
	h.action = HiddenPlatform.Action.MOVE
	h.carry = false
	h.linear = true
	h.move_offset = Vector2(192, 0)
	h.move_time = 0.64
	var s := await _stage([h], Vector2(608, 400))
	near(s.player.global_position.y, 400.0, 1.0, "Nib stands on it")
	h.fire()
	await frames(13)
	var a := h.body.position.x
	await frames(12)
	near(h.body.position.x - a, 60.0, 6.0, "300 pt/s in its first half")
	near(s.player.global_position.x, 608.0, 1.0, "Nib stays where he was")
	await until(func() -> bool: return h.state == TrapBase.State.AFTER, 60)
	near(h.body.position.x, 192.0, 0.5, "it stops at its new place")
	h.reset()
	await frames(2)
	near(h.body.position.x, 0.0, 0.01, "a reset brings it back")
	await _free(s)


func test_line_that_comes_and_goes() -> void:
	var h := _line("Bridge", Rect2(560, 400, 96, 12))
	h.action = HiddenPlatform.Action.APPEAR
	h.stay_time = 0.5
	var s := await _stage([h])
	check(not h.body.visible and h.shape.disabled, "not there at the start: neither seen nor solid")
	h.fire()
	await frames(3)
	check(h.body.visible and not h.shape.disabled, "it comes, and it holds")
	await seconds(0.55)
	check(not h.body.visible and h.shape.disabled, "and goes again after stay_time")
	eq(h.state, TrapBase.State.AFTER, "for the rest of the life")
	h.reset()
	h.fire()
	await frames(3)
	check(h.body.visible, "after a reset it comes again")
	h.reset()
	await frames(3)
	check(not h.body.visible and h.shape.disabled, "a reset in the middle takes it away")
	await seconds(0.6)
	check(not h.body.visible, "and nothing of the old run is left")
	await _free(s)


func test_pit_is_always_under_nib() -> void:
	var g := ShiftingGap.new()
	g.name = "Pit"
	g.strip_rect = Rect2(48, 480, 1200, 240)
	g.gap_from = 576.0
	g.gap_to = 576.0
	g.follow = true
	var ledge: Array[Rect2] = [Rect2(300, 384, 700, 24)]
	var s := await _stage([g], Vector2(600, 384), ledge)
	var worst := 0.0
	for d in ["move_right", "move_left"]:
		press(d)
		for i in 40:
			await frames(1)
			worst = maxf(worst, absf(g.gap_x + 24.0 - s.player.global_position.x))
		release_all()
		await frames(10)
	check(worst <= 5.0, "the pit's middle is his x in every frame (worst %.1f pt)" % worst)
	near(g._left.position.x + (g._left.shape as RectangleShape2D).size.x / 2.0, g.gap_x, 0.6, "the floor's collision ends at the pit")
	await _put(s.player, Vector2(1100, 440))
	await until(func() -> bool: return s.player.global_position.y > 560.0, 60)
	check(s.player.global_position.y > 560.0, "wherever he falls, he falls into it")
	check(absf(g.gap_x + 24.0 - 1100.0) <= 5.0, "and it was there at once")
	await _free(s)


func test_pit_without_follow_stays() -> void:
	var g := ShiftingGap.new()
	g.gap_from = 504.0
	var s := await _stage([g])
	press("move_right")
	await frames(20)
	near(g.gap_x, 504.0, 0.01, "a pit without follow does not know Nib")
	await _free(s)


func _runner() -> SpikeRunner:
	var k := SpikeRunner.new()
	k.name = "Runner"
	k.start = Vector2(200, 570)
	k.hold_triggers = [Rect2(900, 500, 60, 76)] as Array[Rect2]
	k.steps = [{"to": Vector2(320, 570), "speed": 300.0}, {"hold": 0, "wait": 0.1, "to": Vector2(320, 540), "time": 0.2, "angle": 90.0},
		{"to": Vector2(440, 540), "speed": 215.0}] as Array[Dictionary]
	return k


func test_runner_spike_moves_waits_and_turns() -> void:
	var k := _runner()
	var s := await _stage([k])
	var seen: Array[int] = []
	k.step_started.connect(func(_r: SpikeRunner, i: int) -> void: seen.append(i))
	check(k.hazard.active, "it kills from the start")
	k.fire()
	await seconds(0.2)
	near(k.holder.position.x, 260.0, 8.0, "300 pt/s along the floor")
	await seconds(0.6)
	eq(k.holder.position, Vector2(320, 570), "then it waits for his next line")
	await _put(s.player, Vector2(930, 576))
	await seconds(0.45)
	near(k.holder.rotation_degrees, 90.0, 0.1, "it lies down as an arrow")
	near(k.holder.position.y, 540.0, 0.1, "above the floor")
	await until(func() -> bool: return k.state == TrapBase.State.AFTER, 60)
	eq(k.holder.position, Vector2(440, 540), "and flies to its last place")
	eq(seen, [0, 1, 2] as Array[int], "one signal per step")
	k.reset()
	await frames(2)
	check(k.holder.position == k.start and k.holder.rotation_degrees == 0.0 and k.hazard.active, "a reset puts it back, tip up")
	await _free(s)


func test_runner_spike_kills_lying_down_too() -> void:
	var k := _runner()
	k.steps = [{"to": Vector2(560, 552), "time": 0.05, "angle": 90.0}, {"to": Vector2(700, 552), "speed": 215.0}] as Array[Dictionary]
	var s := await _stage([k], Vector2(640, 576))
	var causes: Array[StringName] = []
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: causes.append(c))
	k.fire()
	await until(func() -> bool: return not causes.is_empty(), 60)
	eq(causes.slice(0, 1), [&"hazard"] as Array[StringName], "the arrow kills")
	await _free(s)
