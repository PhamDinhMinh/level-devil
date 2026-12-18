extends TestSuite
## Phase 4.4 batch 4 engine components (reference L17, L18, L20), as fixtures: BallBody (follow and drop, giant drop,
## clock piston, free bounce, ride), PushBlock (Nib pushes it, pit, stops, low friction, creep back, flee, slot) and
## RotatingBody (pivot, schedule, flip, carry, crush, path). Real input, P-S2 physics, the shared reset contract.
## Every number here is a fixture value; the reference numbers are in docs/research/batch04_l17 / l18 / l20_measured.md.

const FLOOR: Array[Rect2] = [Rect2(0, 288, 1296, 96)]


func after_each() -> void:
	release_all()


func _stage(traps: Array, solids: Array[Rect2] = FLOOR, spawn := Vector2(63, 288)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 700.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for tr in traps:
		s.add_child(tr)
	world.add_child(s)
	await frames(3)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


func _watch(s: Stage) -> Array:
	var causes := []
	s.player_died.connect(func(_st: Stage, c: StringName) -> void: causes.append(String(c)))
	return causes


func _death(causes: Array, max_frames := 300) -> String:
	await until(func() -> bool: return not causes.is_empty(), max_frames)
	return causes[0] if not causes.is_empty() else ""


func _steps(a: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d in a:
		out.append(d)
	return out


## Reset contract (as suites 30, 31): a reset mid-effect puts everything back, 120 cycles keep tweens and nodes flat.
func _contract(s: Stage, t: TrapBase, mid: float, home: Callable, label: String) -> void:
	s.restart()
	await frames(3)
	t.fire(null)
	await seconds(mid)
	check(not home.call(), "%s: it had left its rest state" % label)
	s.reset_stage()
	eq(t.live_tween_count(), 0, "%s: reset kills every tween" % label)
	check(home.call(), "%s: reset puts it home at once" % label)
	var nodes0 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var max_tw := 0
	for i in 120:
		t.fire(null)
		await frames(2)
		max_tw = maxi(max_tw, t._tweens.size())
		s.reset_stage()
		await frames(1)
	await frames(3)
	check(home.call(), "%s: home after 120 cycles" % label)
	check(max_tw <= 40, "%s: tracked tweens bounded" % label, max_tw)
	check(absi(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) - nodes0) <= 2, "%s: node count flat" % label)


## ---- BallBody ------------------------------------------------------------------------------------

func _ball(name: String, mode: BallBody.Mode, c: Vector2, r := 48.0) -> BallBody:
	var b := BallBody.new()
	b.name = name
	b.mode = mode
	b.center = c
	b.radius = r
	b.floor_y = 288.0
	b.apex_y = 60.0
	b.range_x = Vector2(0, 1296)
	return b


func test_ball_piston_keeps_its_clock_and_kills_only_below() -> void:
	var a := _ball("A", BallBody.Mode.PISTON, Vector2(400, 0))
	var b := _ball("B", BallBody.Mode.PISTON, Vector2(600, 0))
	a.period = 1.0
	b.period = 1.0
	b.phase = 0.5
	var s := await _stage([a, b])
	var hits := {"A": [], "B": []}
	for x: BallBody in [a, b]:
		x.landed_on_floor.connect(func(q: BallBody, _n: int) -> void: hits[String(q.name)].append(Engine.get_physics_frames()))
	await frames(250)
	check(hits.A.size() >= 4 and hits.B.size() >= 4, "both balls keep bouncing", hits)
	for i in range(1, 4):
		near(hits.A[i] - hits.A[i - 1], 60, 1, "A lands every period")
	near(posmod(hits.B[0] - hits.A[0], 60), 30, 1, "half a phase = half a period apart")
	near(a.body.position.x, 400.0, 0.001, "a piston never moves sideways")
	await _free(s)
	var k := _ball("K", BallBody.Mode.PISTON, Vector2(63, 0))
	k.period = 1.5
	k.phase = 0.5
	var s2 := await _stage([k])
	eq(await _death(_watch(s2), 120), "crush", "a ball that comes down on Nib kills him")
	await _free(s2)


func test_ball_clock_starts_with_nibs_control_every_life() -> void:
	var a := _ball("A", BallBody.Mode.PISTON, Vector2(500, 0))
	a.phase = 0.25
	var s := await _stage([a])
	await wait_grounded(s.player)
	await frames(20)
	var y0 := a.body.position.y
	s.restart()
	s.player.input_enabled = false
	await frames(3)
	var held := a.body.position.y
	await frames(30)
	near(a.body.position.y, held, 0.001, "the clock waits while Nib has no control")
	s.player.input_enabled = true
	await frames(23)
	check(a.body.position.y != held, "and runs once he has it")
	check(y0 != held, "it had moved in the first life")
	await _free(s)


func test_ball_is_rideable_up_and_down() -> void:
	var a := _ball("A", BallBody.Mode.PISTON, Vector2(300, 0))
	a.period = 3.0
	a.phase = 0.6
	a.apex_y = 150.0
	var s := await _stage([a], FLOOR, Vector2(300, 40))
	var died := _watch(s)
	check(await until(func() -> bool: return a.is_ridden_by(s.player), 120) >= 0 and a.is_ridden_by(s.player), "Nib lands on the ball")
	var worst := 0.0
	var off := 0
	for i in 360:
		await frames(1)
		if not a.is_ridden_by(s.player):
			off += 1
		worst = maxf(worst, absf(s.player.global_position.y - (a.body.global_position.y - 48.0)))
	eq(died, [], "two full bounces on its top do not kill")
	press("jump")
	await frames(3)
	check(s.player.global_position.y < a.body.global_position.y - 48.0 - 12.0, "and he can still jump off it")
	check(off <= 12, "he stays on it", off)
	check(worst < 14.0, "his feet stay at its top", worst)
	near(s.player.global_position.x, 300.0, 6.0, "he does not slide off a centred stand")
	await _free(s)


func test_ball_bounce_reflects_at_walls_and_off_its_peers() -> void:
	var a := _ball("A", BallBody.Mode.BOUNCE, Vector2(300, 0))
	var b := _ball("B", BallBody.Mode.BOUNCE, Vector2(700, 0))
	for x: BallBody in [a, b]:
		x.period = 1.5
		x.range_x = Vector2(200, 900)
		x.peer_group = &"t32_balls"
	a.vx = 300.0
	b.vx = -300.0
	var s := await _stage([a, b])
	var lo := INF
	var hi := -INF
	var close := INF
	var crossed := false
	for i in 900:
		await frames(1)
		lo = minf(lo, minf(a.pos.x, b.pos.x) - 48.0)
		hi = maxf(hi, maxf(a.pos.x, b.pos.x) + 48.0)
		close = minf(close, a.pos.distance_to(b.pos))
		crossed = crossed or a.pos.x > b.pos.x
	check(lo >= 199.9 and hi <= 900.1, "the balls stay in their range", [lo, hi])
	check(lo < 206.0 and hi > 894.0, "and reach both ends", [lo, hi])
	check(close > 80.0 and not crossed, "they bounce off each other and never pass through", [close, crossed])
	await _free(s)


func test_ball_drop_lands_on_floor_then_bounces_in_place() -> void:
	var a := _ball("A", BallBody.Mode.DROP, Vector2(600, -120), 100.0)
	a.period = 1.0
	a.apex_y = 180.0
	a.trigger_rect = Rect2(300, 188, 20, 100)
	var s := await _stage([a])
	var died := _watch(s)
	await wait_grounded(s.player)
	await seconds(1.0)
	near(a.body.position.y, -120.0, 0.001, "it waits above the room")
	await run_to(s.player, 320)
	release_all()
	await until(func() -> bool: return a.hits == 1, 200)
	near(a.pos.y, 188.0, 1.0, "it lands with its bottom on the floor, no tunnelling")
	var top := INF
	for i in 60:
		await frames(1)
		top = minf(top, a.pos.y + 100.0)
	near(top, 180.0, 1.5, "then bounces to the apex")
	eq(died, [], "Nib outside its landing zone lives")
	await _free(s)


func test_ball_follows_nib_and_drops_only_when_fired_and_he_stands_still() -> void:
	var a := _ball("A", BallBody.Mode.FOLLOW, Vector2(500, 60))
	a.follow_speed = 300.0
	a.still_time = 0.4
	a.trigger_rect = Rect2()
	var s := await _stage([a])
	var died := _watch(s)
	await wait_grounded(s.player)
	await seconds(2.5)
	near(a.pos.x, 63.0, 2.0, "it tracks Nib's x")
	eq(died, [], "still supported: it never drops")
	hold_dir(1)
	await frames(20)
	a.fire(null)
	await frames(90)
	eq(died, [], "a moving Nib is not dropped on")
	release_all()
	eq(await _death(died, 180), "crush", "a Nib who stands still is")
	await _free(s)


func test_ball_follower_comes_in_from_above_when_fired() -> void:
	var a := _ball("A", BallBody.Mode.FOLLOW, Vector2(500, 100))
	a.start_hidden = true
	a.enter_from = Vector2(500, -60)
	a.rise_speed = 320.0
	a.follow_speed = 300.0
	a.still_time = 9.0
	var s := await _stage([a])
	await frames(10)
	check(not a.body.visible, "nothing is seen before it fires")
	a.fire(null)
	await frames(15)
	check(a.body.visible and a.pos.y > -40.0 and a.pos.y < 60.0, "it comes down from above", a.pos)
	await seconds(2.5)
	near(a.pos.y, 100.0, 1.0, "to its height")
	near(a.pos.x, 63.0, 2.0, "and follows Nib")
	s.restart()
	await frames(3)
	check(not a.body.visible, "hidden again after a restart")
	await _free(s)


func test_jump_press_counts_on_a_fast_rising_ball() -> void:
	var b := _ball("Lift", BallBody.Mode.PISTON, Vector2(400, 200))
	b.floor_y = 560.0
	b.apex_y = 160.0
	b.period = 3.0
	b.phase = 0.6
	var s := await _stage([b], [Rect2(0, 600, 1296, 96)] as Array[Rect2], Vector2(63, 600))
	await wait_grounded(s.player)
	s.player.global_position = b.pos - Vector2(0, b.radius + 2.0)
	await until(func() -> bool: return b.hits > 0, 200)
	await frames(20)                       # 0.33 s after the bounce: up at about 400 pt/s
	check(b.velocity.y < -300.0, "the ball rises fast", b.velocity.y)
	var n := s.player.last_jump_frame
	press("jump")
	await frames(3)
	release("jump")
	check(s.player.last_jump_frame > n, "the jump press counts")
	await _free(s)


func test_ball_reset_contract() -> void:
	var a := _ball("A", BallBody.Mode.DROP, Vector2(600, -120), 100.0)
	var s := await _stage([a])
	await _contract(s, a, 0.5, func() -> bool: return a.body.position.is_equal_approx(a.center), "ball")
	await _free(s)


## ---- PushBlock -----------------------------------------------------------------------------------

func _block(name: String, r: Rect2) -> PushBlock:
	var b := PushBlock.new()
	b.name = name
	b.block_rect = r
	return b


func test_push_moves_at_run_speed_and_stops_at_a_wall() -> void:
	var b := _block("B", Rect2(200, 240, 48, 48))
	var s := await _stage([b], [Rect2(0, 288, 1296, 96), Rect2(600, 96, 48, 192)] as Array[Rect2])
	var died := _watch(s)
	await wait_grounded(s.player)
	hold_dir(1)
	await until(func() -> bool: return b.touched, 120)
	await frames(10)
	var x0 := b.current_rect().position.x
	await frames(30)
	near((b.current_rect().position.x - x0) / 0.5, 244.0, 8.0, "Nib pushes it at his run speed")
	check(s.player.feet_rect().end.x <= b.current_rect().position.x + 0.5, "he stays behind it")
	await seconds(1.5)
	near(b.current_rect().end.x, 600.0, 1.0, "it stops flush at a wall")
	check(s.player.feet_rect().end.x <= b.current_rect().position.x + 0.5, "Nib is not pressed into it")
	eq(died, [], "pushing against a wall never kills")
	await _free(s)


func test_push_stops_with_nib_and_respects_push_dir_and_jumps() -> void:
	var b := _block("B", Rect2(200, 240, 48, 48))
	b.push_dir = -1
	var s := await _stage([b])
	await wait_grounded(s.player)
	await run_to(s.player, 400, 90)
	near(b.offset.x, 0.0, 0.001, "push_dir −1: it cannot be pushed right")
	b.push_dir = 0
	await frames(20)
	release_all()
	await frames(8)
	var x := b.offset.x
	check(x > 20.0, "now it moves", x)
	await frames(30)
	near(b.offset.x, x, 0.01, "it stops with Nib")
	press("jump")
	hold_dir(1)
	await frames(16)
	near(b.offset.x, x, 8.0, "a Nib in the air does not push it")
	await _free(s)


func test_push_into_a_pit_settles_flush_and_is_walkable() -> void:
	var b := _block("B", Rect2(200, 240, 48, 48))
	var s := await _stage([b], [Rect2(0, 288, 400, 96), Rect2(400, 336, 48, 48), Rect2(448, 288, 848, 96)] as Array[Rect2])
	var settled := [0]
	b.settled.connect(func(_b: PushBlock) -> void: settled[0] += 1)
	await wait_grounded(s.player)
	hold_dir(1)
	await until(func() -> bool: return settled[0] > 0, 300)
	eq(settled[0], 1, "it fell into the pit and settled once")
	near(b.current_rect().position.y, 288.0, 0.6, "flush with the floor")
	check(await run_to(s.player, 700, 200), "Nib walks over the filled pit", s.player.global_position)
	await _free(s)


func test_push_fall_slide_settles_flush_with_the_far_side() -> void:
	var b := _block("B", Rect2(184, 240, 96, 48))
	b.fall_slide = 244.0
	var s := await _stage([b], [Rect2(0, 288, 424, 96), Rect2(424, 336, 144, 48), Rect2(568, 288, 728, 96)] as Array[Rect2])
	await wait_grounded(s.player)
	hold_dir(1)
	await until(func() -> bool: return b.falling, 300)
	release_all()
	await until(func() -> bool: return not b.falling, 120)
	near(b.current_rect().end.x, 568.0, 0.6, "it settles at the pit's far side")
	near(b.current_rect().position.y, 288.0, 0.6, "level with the floor")
	await _free(s)


func test_push_block_to_block_and_crush_below_a_falling_one() -> void:
	var a := _block("A", Rect2(200, 240, 48, 48))
	var c := _block("C", Rect2(400, 240, 48, 48))
	var s := await _stage([a, c])
	await wait_grounded(s.player)
	hold_dir(1)
	await seconds(2.0)
	near(a.current_rect().end.x, 400.0, 1.0, "a pushed block stops at the next one")
	near(c.offset.x, 0.0, 0.001, "and does not move it")
	await _free(s)
	var f := _block("F", Rect2(40, 60, 48, 48))
	var s2 := await _stage([f])
	eq(await _death(_watch(s2), 120), "crush", "a block that lands on Nib kills him")
	await _free(s2)


func test_push_low_friction_slides_on_creeps_back_and_is_kicked_by_a_jump() -> void:
	var b := _block("B", Rect2(200, 240, 96, 48))
	b.slide_decel = 400.0
	b.jump_kick = 120.0
	b.creep_back = 60.0
	b.creep_delay = 0.5
	var s := await _stage([b])
	await wait_grounded(s.player)
	hold_dir(1)
	await until(func() -> bool: return b.offset.x > 60.0, 200)
	release_all()
	var x := b.offset.x
	await seconds(0.45)
	check(b.offset.x > x + 30.0, "it slides on after Nib stops", b.offset.x - x)
	await seconds(5.0)
	near(b.offset.x, 0.0, 0.01, "then creeps back to its place and stops there")
	s.player.global_position = Vector2(230, 238)
	await frames(6)
	hold_dir(1)
	await frames(3)
	press("jump")
	await frames(4)
	check(b.vel.x < -50.0, "a running jump off its top kicks it back", b.vel.x)
	await _free(s)


func test_push_flee_keeps_ahead_and_falls_shelf_to_shelf() -> void:
	var b := _block("B", Rect2(150, 48, 48, 48))
	b.flee = true
	var s := await _stage([b], [Rect2(0, 96, 400, 48), Rect2(300, 240, 996, 48)] as Array[Rect2], Vector2(63, 96))
	var died := _watch(s)
	await wait_grounded(s.player)
	await frames(30)
	near(b.offset.x, 0.0, 0.001, "it stays while Nib stands")
	hold_dir(1)
	await seconds(0.7)
	var gap := b.current_rect().position.x - s.player.feet_rect().end.x
	check(gap > 0.0 and gap <= 65.0, "it runs ahead of him", gap)
	await until(func() -> bool: return b.current_rect().position.y > 100.0 and not b.falling, 240)
	near(b.current_rect().end.y, 240.0, 0.6, "and drops to the next shelf")
	eq(died, [], "no death")
	await _free(s)


func test_push_slot_locks_waits_and_plugs() -> void:
	var b := _block("B", Rect2(500, 96, 48, 192))
	b.floats = true
	b.push_dir = -1
	b.slot_x = 400.0
	b.slot_offset = Vector2(0, 48)
	b.slot_time = 0.2
	var s := await _stage([b], FLOOR, Vector2(700, 288))
	var done := [0]
	b.slotted.connect(func(_b: PushBlock) -> void: done[0] += 1)
	await wait_grounded(s.player)
	hold_dir(-1)
	await until(func() -> bool: return b.locked, 300)
	near(b.current_rect().position.x, 400.0, 0.01, "it locks exactly on its slot")
	await frames(15)
	near(b.offset.y, 0.0, 0.001, "waits")
	await frames(40)
	near(b.offset.y, 48.0, 0.01, "then drops into it")
	eq(done[0], 1, "slotted once")
	near(b.current_rect().position.x, 400.0, 0.01, "and is not pushed any more")
	await _free(s)


func test_push_slot_release_shoves_nib_back_then_frees_the_block() -> void:
	var b := _block("B", Rect2(300, 240, 48, 48))
	b.slot_x = 400.0
	b.slot_wait = 0.1
	b.slot_offset = Vector2(-60, 0)
	b.slot_time = 0.15
	b.slot_release = true
	var s := await _stage([b], FLOOR, Vector2(200, 288))
	var died := _watch(s)
	await wait_grounded(s.player)
	hold_dir(1)
	await until(func() -> bool: return b.locked, 200)
	release_all()
	var x0 := s.player.global_position.x
	await until(func() -> bool: return not b.locked, 60)
	near(b.current_rect().position.x, 340.0, 0.6, "it is moved back")
	check(s.player.global_position.x < x0 - 40.0, "and takes Nib along", s.player.global_position.x - x0)
	eq(died, [], "without hurting him")
	hold_dir(1)
	await until(func() -> bool: return b.current_rect().position.x > 450.0, 200)
	release_all()
	check(b.current_rect().position.x > 450.0, "then it can be pushed on, past its slot")
	await _free(s)


func test_push_block_shrinks_widens_and_sinks_on_a_signal() -> void:
	var src := _cradle("Src", Rect2(1200, 40, 24, 24))
	var a := _block("Shrinks", Rect2(300, 240, 100, 48))
	a.size_with = NodePath("../Src")
	a.size_rate = -50.0
	var b := _block("Widens", Rect2(700, 240, 40, 48))
	b.size_with = NodePath("../Src")
	b.size_rate = 200.0
	b.size_to = 160.0
	b.sink_delay = 0.6
	b.sink_speed = 40.0
	b.sink_depth = 30.0
	var s := await _stage([src, a, b])
	await frames(20)
	near(a.width, 100.0, 0.01, "nothing changes before the signal")
	src.fire(null)
	await frames(31)
	near(a.width, 50.0, 4.0, "it shrinks from both ends")
	near(a.current_rect().get_center().x, 350.0, 0.1, "about its centre")
	near(b.width, 160.0, 0.1, "the other one widens to its size")
	near(b.offset.y, 0.0, 0.1, "and has not sunk yet")
	await seconds(1.6)
	check(a.gone, "the shrinking one is gone")
	near(b.offset.y, 30.0, 0.1, "the wide one has sunk by its depth")
	s.restart()
	await frames(4)
	near(a.width, 100.0, 0.01, "a restart restores the width")
	check(not a.gone and not b.locked, "and both are free again")
	near(b.width, 40.0, 0.01, "narrow again")
	await _free(s)


func test_push_never_tunnels_and_resets() -> void:
	var b := _block("B", Rect2(200, 240, 48, 48))
	b.push_speed = 2400.0
	b.slide_decel = 100.0
	var s := await _stage([b], [Rect2(0, 288, 1296, 96), Rect2(600, 96, 12, 192)] as Array[Rect2])
	await wait_grounded(s.player)
	hold_dir(1)
	await seconds(1.5)
	check(b.current_rect().end.x <= 600.5, "a very fast push stops at a 12 pt wall", b.current_rect().end.x)
	release_all()
	s.reset_stage()
	await frames(3)
	near(b.offset.length(), 0.0, 0.001, "reset puts it home")
	check(not b.touched and not b.locked and not b.gone and b.state == TrapBase.State.BEFORE, "with a clean state")
	var v := _block("V", Rect2(700, 240, 48, 48))
	v.vanish_after = 0.5
	await _free(s)
	var s2 := await _stage([v], FLOOR, Vector2(640, 288))
	await wait_grounded(s2.player)
	hold_dir(1)
	await seconds(1.0)
	check(v.gone and not v.body.visible, "vanish_after removes a touched block")
	release_all()
	s2.reset_stage()
	await frames(3)
	check(not v.gone and v.body.visible and not v.shape.disabled, "and a reset brings it back")
	await _free(s2)


## ---- RotatingBody --------------------------------------------------------------------------------

func _rot(name: String, r: Rect2, pivot: Vector2, steps: Array) -> RotatingBody:
	var b := RotatingBody.new()
	b.name = name
	b.rect = r
	b.pivot = pivot
	b.steps = _steps(steps)
	return b


func test_rotation_schedule_angles_holds_and_signals() -> void:
	var b := _rot("R", Rect2(500, 100, 200, 48), Vector2(600, 124), [
		{"omega": 90.0, "time": 1.0}, {"omega": -45.0, "time": 1.0}, {"angle": 0.0, "time": 0.5, "wait": 0.5},
		{"hold": 0, "omega": 30.0}])
	b.hold_triggers = [Rect2(300, 188, 20, 100)] as Array[Rect2]
	var s := await _stage([b])
	var seen := []
	b.step_started.connect(func(_b: RotatingBody, i: int) -> void: seen.append(i))
	b.fire(null)
	await seconds(1.0)
	near(b.angle, 90.0, 2.0, "constant speed: 90 deg/s for 1 s")
	await seconds(1.0)
	near(b.angle, 45.0, 2.0, "reversal: −45 deg/s for 1 s")
	await seconds(0.4)
	near(b.angle, 45.0, 0.01, "a wait holds the angle")
	await seconds(1.6)
	near(b.angle, 0.0, 0.01, "back to an absolute angle, then held until Nib comes")
	eq(seen, [0, 1, 2], "each step signals once")
	await wait_grounded(s.player)
	await run_to(s.player, 320)
	await frames(30)
	check(b.angle > 8.0, "the hold zone releases the next step, which never ends", b.angle)
	await _free(s)


func test_rotation_carries_a_rider_and_translates() -> void:
	var b := _rot("R", Rect2(200, 240, 300, 48), Vector2(350, 264), [
		{"to": Vector2(200, 0), "speed": 120.0}, {"angle": 15.0, "time": 1.0}])
	var s := await _stage([b], [Rect2(0, 600, 1296, 96)] as Array[Rect2], Vector2(350, 240))
	var died := _watch(s)
	await wait_grounded(s.player)
	b.fire(null)
	await seconds(1.0)
	near(s.player.global_position.x, 350.0 + b.offset.x, 5.0, "Nib rides the slide")
	await seconds(1.8)
	check(s.player.is_on_floor(), "he stands on the tilted box")
	var foot := s.player.global_position
	var n := Vector2.UP.rotated(deg_to_rad(b.angle))
	var c := b.carried(Vector2(350, 240))
	check(absf((foot - c).dot(n)) < 8.0, "his feet are on its turned face", (foot - c).dot(n))
	eq(died, [], "carrying never kills")
	await _free(s)


func test_rotation_pushes_free_nib_and_crushes_him_against_terrain() -> void:
	# a wall that swings over the room: hinge at its foot, off the floor, comes down flat on Nib
	var w := _rot("W", Rect2(100, 0, 48, 280), Vector2(124, 270), [{"omega": 90.0, "time": 1.0}])
	var s := await _stage([w], FLOOR, Vector2(300, 288))
	await wait_grounded(s.player)
	var died := _watch(s)
	w.fire(null)
	eq(await _death(died, 120), "crush", "the slab crushes Nib against the floor")
	check(w.angle > 45.0, "only when it reaches him", w.angle)
	await _free(s)
	# the same swing pushing a Nib with room on the other side: shoved, not killed
	var p := _rot("P", Rect2(500, 150, 24, 130), Vector2(512, 150), [{"angle": -40.0, "time": 1.0}])
	var s2 := await _stage([p], FLOOR, Vector2(545, 288))
	await wait_grounded(s2.player)
	var died2 := _watch(s2)
	p.fire(null)
	await seconds(1.2)
	eq(died2, [], "pushed aside with room to go: alive")
	check(s2.player.global_position.x > 552.0, "and moved", s2.player.global_position.x)
	await _free(s2)


func test_rotation_flip_drops_nib_and_lies_flat_again() -> void:
	var b := _rot("F", Rect2(400, 288, 300, 48), Vector2(550, 312), [{"angle": 180.0, "time": 0.45, "solid": false, "snap": true}])
	b.trigger_rect = Rect2(520, 188, 20, 100)
	var s := await _stage([b], [Rect2(0, 288, 400, 48), Rect2(700, 288, 596, 48), Rect2(0, 552, 1296, 48)] as Array[Rect2])
	await wait_grounded(s.player)
	check(await run_to(s.player, 515, 200), "Nib walks over the seam like on plain floor")
	hold_dir(1)
	await until(func() -> bool: return b.state != TrapBase.State.BEFORE, 60)
	release_all()
	await until(func() -> bool: return s.player.global_position.y > 500.0 and s.player.is_on_floor(), 120)
	near(s.player.global_position.y, 552.0, 1.0, "he fell through to the lower floor")
	near(b.angle, 0.0, 0.001, "the panel is flat")
	check(b._vis.is_at_rest() and not b.shape.disabled, "drawn as terrain and solid again")
	await _free(s)


func test_rotation_until_a_zone_and_a_hold_that_expires() -> void:
	var b := _rot("U", Rect2(200, 288, 300, 48), Vector2(350, 312), [{"omega": -20.0, "until": 0}, {"omega": 40.0, "time": 0.2}])
	b.hold_triggers = [Rect2(700, 200, 20, 88)] as Array[Rect2]
	var f := _rot("W", Rect2(900, 288, 200, 48), Vector2(1000, 312), [{"hold": 0, "within": 0.3, "angle": 90.0, "time": 0.1}])
	f.hold_triggers = [Rect2(760, 200, 60, 88)] as Array[Rect2]
	var s := await _stage([b, f], [Rect2(0, 288, 200, 48), Rect2(500, 288, 400, 48)] as Array[Rect2], Vector2(600, 288))
	await until(func() -> bool: return s.player.is_active())
	b.fire(null)
	await seconds(0.5)
	near(b.angle, -10.0, 0.5, "it turns on while the zone is empty")
	s.player.global_position = Vector2(710, 288)
	await seconds(0.1)
	check(b.step_index != 0, "entering the zone ends the step")
	s.player.global_position = Vector2(790, 288)      # in W's zone before its step
	await frames(3)
	s.player.global_position = Vector2(600, 288)
	await frames(3)
	f.fire(null)
	await seconds(0.5)
	check(f.state == TrapBase.State.AFTER and f.angle == 0.0, "within: an old entry does not count and the wait runs out")
	s.reset_stage()
	await frames(3)
	s.player.global_position = Vector2(790, 288)
	await frames(3)
	f.fire(null)
	await seconds(0.3)
	near(f.angle, 90.0, 0.1, "within: Nib already in the zone counts")
	await _free(s)


func test_rotation_slides_under_nib_without_walking_him_down_the_slope() -> void:
	var b := _rot("S", Rect2(100, 288, 334, 23), Vector2(267, 299.5), [{"angle": 29.0, "time": 0.5}, {"to": Vector2(600, 0), "speed": 237.0}])
	var s := await _stage([b], [Rect2(0, 600, 1296, 48)] as Array[Rect2], Vector2(267, 288))
	await wait_grounded(s.player)
	b.fire(null)
	await seconds(0.7)
	var at := s.player.global_position.x - b.offset.x
	await seconds(1.5)
	near(s.player.global_position.x - b.offset.x, at, 4.0, "Nib keeps his place on the sliding slope")
	check(s.player.is_on_floor(), "and stands on it")
	await _free(s)


func test_rotation_at_rest_looks_like_terrain_and_resets() -> void:
	var b := _rot("W", Rect2(0, 0, 183, 720), Vector2(18, 266), [{"omega": 24.5}])
	var s := await _stage([b], FLOOR, Vector2(400, 288))
	check(b._vis.is_at_rest(), "at rest it is drawn joined to the terrain")
	b.fire(null)
	await frames(2)
	check(not b._vis.is_at_rest(), "a turn about an off-centre pivot leaves the rest look")
	await _free(s)
	var c := _rot("C", Rect2(500, 100, 200, 48), Vector2(600, 124), [{"omega": 120.0}])
	var s2 := await _stage([c])
	await _contract(s2, c, 0.5, func() -> bool: return is_zero_approx(c.body.rotation) and c.body.position == c.pivot and not c.shape.disabled, "rotating body")
	check(c._vis.is_at_rest(), "drawn at rest again after the resets")
	await _free(s2)


## ---- Small extensions ----------------------------------------------------------------------------

func _cradle(name: String, rect: Rect2) -> MovingBlock:      # a plain trap to fire others with
	var m := MovingBlock.new()
	m.name = name
	m.block_rect = rect
	m.steps = _steps([{"to": Vector2(0, -10), "time": 0.1}])
	return m


func test_saw_rides_a_rotating_body_and_boosts_on_a_signal() -> void:
	var b := _rot("Bar", Rect2(400, 100, 400, 24), Vector2(600, 112), [{"angle": 30.0, "time": 1.0}, {"to": Vector2(100, 0), "time": 1.0}])
	var w := SawBlade.new()
	w.name = "Peg"
	w.center = Vector2(760, 90)
	w.radius = 12.0
	w.cog = true
	w.ride = NodePath("../Bar")
	var s := await _stage([b, w])
	b.fire(null)
	await seconds(2.2)
	near(w.disc.global_position.distance_to(b.carried(Vector2(760, 90))), 0.0, 0.1, "the peg stays at its place on the bar")
	check(w.disc.global_position.distance_to(Vector2(760, 90)) > 80.0, "and has moved with it")
	await _free(s)
	var c := _cradle("C", Rect2(900, 100, 48, 48))
	var v := SawBlade.new()
	v.name = "Wall"
	v.center = Vector2(200, 60)
	v.boost_with = NodePath("../C")
	v.boost_speed = 120.0
	v.boost_radius = 36.0
	v.boost_time = 0.4
	v.steps = _steps([{"to": Vector2(1200, 60), "speed": 30.0}])
	var s2 := await _stage([c, v])
	v.fire(null)
	await seconds(1.0)
	near(v.pos.x, 230.0, 2.0, "30 pt/s first")
	near(v.radius_now, v.radius, 0.1, "at its own radius before the signal")
	c.fire(null)
	await seconds(1.0)
	near(v.pos.x, 350.0, 4.0, "120 pt/s after the signal")
	near(v.radius_now, 36.0, 0.1, "boost_radius: the same signal grows the disc")
	s2.reset_stage()
	await frames(3)
	check(not v.boosted and v.pos == v.center, "a reset takes the boost back")
	near(v.radius_now, v.radius, 0.1, "and the disc is small again")
	v.vanish_with = NodePath("../C")
	v._follow(v.vanish_with, v.vanish_signal, v._vanish)
	v.fire(null)
	await frames(20)
	c.fire(null)
	await frames(8)
	check(v.removed and not v.disc.live, "vanish_with: it sinks away on the signal")
	s2.reset_stage()
	await frames(3)
	check(not v.removed and v.disc.live and is_equal_approx(v.radius_now, v.radius), "and is back after a reset")
	await _free(s2)


func test_door_wraps_round_the_room_and_rides_a_ball() -> void:
	var e := MovingExit.new()
	e.name = "Exit"
	e.anchors = [Vector2(1100, 288), Vector2(200, 288)] as Array[Vector2]
	e.triggers = [] as Array[Rect2]
	e.hop_wrap = [true] as Array[bool]
	e.hop_time = 1.0
	var s := await _stage([e], FLOOR, Vector2(640, 288))
	e.fire(null)
	await seconds(0.3)
	check(e.door.position.x > 1150.0, "it runs away to the right", e.door.position.x)
	await seconds(0.4)
	check(e.door.position.x < 200.0, "and comes in on the left", e.door.position.x)
	await seconds(0.5)
	near(e.door.position.x, 200.0, 0.1, "to its new place")
	await _free(s)
	var d := MovingExit.new()
	d.name = "Exit"
	d.anchors = [Vector2(700, 288)] as Array[Vector2]
	d.triggers = [] as Array[Rect2]
	d.door_enter_airborne = true
	var b := _ball("Carrier", BallBody.Mode.BOUNCE, Vector2(700, 240))
	b.vx = 120.0
	b.period = 2.0
	b.start_on_fire = true
	b.solid = false
	b.exit_path = NodePath("../Exit")
	var s2 := await _stage([d, b])
	await frames(30)
	near(d.door.position.x, 700.0, 0.001, "the door rests until the launch")
	b.fire(null)
	await seconds(1.0)
	near(d.door.position.x, 820.0, 4.0, "then it goes with the ball")
	near(d.door.position.y, 60.0, 3.0, "up to the apex")
	s2.reset_stage()
	await frames(3)
	near(d.door.position.x, 700.0, 0.001, "and is home after a reset")
	await _free(s2)


func test_door_zones_in_turn_keep_a_line_crossed_too_early() -> void:
	for in_turn: bool in [true, false]:
		var e := MovingExit.new()
		e.name = "Exit"
		e.anchors = [Vector2(1100, 288), Vector2(900, 288), Vector2(1200, 288)] as Array[Vector2]
		e.triggers = [Rect2(500, 188, 8, 100), Rect2(300, 188, 8, 100)] as Array[Rect2]
		e.hop_time = 0.1
		e.zones_in_turn = in_turn
		var s := await _stage([e])
		await wait_grounded(s.player)
		await run_to(s.player, 540)          # over line 2 first, then line 1
		await frames(12)
		eq(e.hop_index, 1, "line 1 moves the door")
		await run_to(s.player, 250)
		await frames(12)
		eq(e.hop_index, 2 if in_turn else 1, "line 2 %s" % ("still works on the way back" if in_turn else "was used up (old behaviour kept)"))
		s.reset_stage()
		await frames(3)
		eq(e.hop_index, 0, "home after a reset")
		await _free(s)


func test_run_scale_stacks_and_resets_and_looks_are_shared() -> void:
	var a := ControlRule.new()
	a.name = "A"
	a.fire_run_scale = 0.5
	var b := ControlRule.new()
	b.name = "B"
	b.fire_run_scale = 0.5
	var h := HiddenPlatform.new()
	h.name = "H"
	h.platform_rect = Rect2(900, 200, 48, 24)
	h.reveal = HiddenPlatform.Reveal.NEVER
	h.dot_look = true
	var tp := Teleporter.new()
	tp.name = "T"
	tp.tile_rect = Rect2(1000, 240, 48, 48)
	tp.exit_feet = Vector2(200, 288)
	tp.block_look = true
	var s := await _stage([a, b, h, tp])
	a.fire(null)
	near(s.player.rule_run_speed, 122.0, 0.01, "one press halves the run speed")
	b.fire(null)
	near(s.player.rule_run_speed, 61.0, 0.01, "the next halves it again")
	s.restart()
	await frames(3)
	near(s.player.rule_run_speed, 0.0, 0.01, "a new life runs at full speed")
	check(h.body.get_node("Dot").visible and not h._vis.visible, "the dot cell shows its dot only")
	s.player.global_position = Vector2(985, 288)
	hold_dir(1)
	await until(func() -> bool: return tp.use_count > 0, 60)
	release_all()
	await seconds(1.0)
	near(s.player.global_position.x, 200.0, 3.0, "the teleport block works like a tile")
	await _free(s)


func test_ceiling_teeth_sweep_kill_jumpers_and_go_for_good() -> void:
	var c := _cradle("C", Rect2(1100, 100, 48, 48))
	var h := HiddenSpikes.new()
	h.name = "Teeth"
	h.spikes_pos = Vector2(120, 240)
	h.count = 30
	h.ceiling = true
	h.up_time = -1.0
	h.sweep_speed = 480.0
	h.sweep_fill = 1.0
	h.retract_with = NodePath("../C")
	var roof: Array[Rect2] = [Rect2(0, 288, 1296, 96), Rect2(0, 0, 1296, 240)]
	var s := await _stage([c, h], roof)
	var died := _watch(s)
	await wait_grounded(s.player)
	check(not h.is_raised(), "nothing at rest")
	h.fire(null)
	await seconds(0.5)
	var out := h._teeth.filter(func(z: Hazard) -> bool: return z.active).size()
	near(out, 11, 1.5, "480 pt/s: a tooth every 0.05 s")
	await seconds(0.6)
	eq(h._teeth.filter(func(z: Hazard) -> bool: return z.active).size(), 30, "the rest at once after sweep_fill")
	await run_to(s.player, 300)
	release_all()
	eq(died, [], "a Nib who walks fits under the teeth")
	press("jump")
	eq(await _death(died, 30), "hazard", "a Nib who jumps does not")
	release_all()
	await frames(60)          # the respawn resets the stage
	s.restart()
	await frames(3)
	h.fire(null)
	await seconds(1.2)
	c.fire(null)
	await frames(3)
	check(not h.is_raised(), "the signal takes them away")
	h.fire(null)
	await frames(30)
	check(not h.is_raised(), "for the rest of this life")
	await _free(s)


## ---- Level 001–015 untouched ---------------------------------------------------------------------

func test_saw_patrols_and_grows_only_once_fired() -> void:
	var saw := SawBlade.new()
	saw.name = "Saw"
	saw.center = Vector2(900, 288)
	saw.radius = 40.0
	saw.regrow_from = 20.0
	saw.regrow_time = 1.0
	saw.patrol_a = Vector2(600, 288)
	saw.patrol_b = Vector2(1000, 288)
	saw.patrol_dir = -1
	saw.patrol_speed = 200.0
	saw.patrol_on_fire = true
	var s := await _stage([saw])
	await frames(40)
	near(saw.disc.position.x, 900.0, 0.5, "it rests at its centre before it fires")
	near(saw.radius_now, 20.0, 0.1, "and does not grow yet")
	saw.fire(null)
	await frames(30)
	near(saw.disc.position.x, 800.0, 8.0, "fired, it patrols at its speed")
	check(saw.radius_now > 26.0 and saw.radius_now < 34.0, "and grows while it patrols", saw.radius_now)
	await frames(90)
	near(saw.radius_now, 40.0, 0.1, "until its full radius")
	s.restart()
	await frames(20)
	near(saw.disc.position.x, 900.0, 0.5, "a restart puts it back at rest")
	near(saw.radius_now, 20.0, 0.1, "at its first radius")
	await _free(s)


func test_hold_in_turn_ignores_an_entry_before_its_step() -> void:
	for in_turn: bool in [false, true]:
		var b := MovingBlock.new()
		b.name = "Button"
		b.block_rect = Rect2(600, 200, 48, 12)
		b.hold_triggers = [Rect2(40, 240, 60, 48)] as Array[Rect2]     # Nib stands in it from the start
		b.hold_in_turn = in_turn
		b.steps = _steps([{"to": Vector2(0, -10), "time": 0.5}, {"hold": 0, "to": Vector2(0, 40), "time": 0.05}])
		var s := await _stage([b])
		s.player.global_position.x = 70.0
		await frames(5)
		b.fire(null)
		press("move_right")
		await seconds(0.45)                                        # he has left the zone before the hold step waits
		await seconds(0.3)
		release_all()
		if in_turn:
			near(b.offset.y, -10.0, 0.6, "in turn: the early entry does not count, the block waits")
			press("move_left")
			await until(func() -> bool: return b.offset.y > 39.0, 120)
			release_all()
			near(b.offset.y, 40.0, 0.6, "in turn: coming back works")
		else:
			near(b.offset.y, 40.0, 0.6, "default: an entry at any time of the life counts")
		await _free(s)


func test_stamp_exit_points_go_one_further_at_each_use() -> void:
	var t := Teleporter.new()
	t.name = "Stamp"
	t.tile_rect = Rect2(200, 240, 48, 48)
	t.exit_points = [Vector2(120, 288), Vector2(500, 288), Vector2(900, 288)] as Array[Vector2]
	t.uses_to_fire = 99
	t.travel_time = 0.2
	var s := await _stage([t])
	eq(t.warp_pairs().size(), 3, "the validator sees every exit")
	for want: float in [120.0, 500.0, 900.0]:
		s.player.global_position = Vector2(150, 288)
		await frames(2)
		var n := t.use_count
		press("move_right")
		await until(func() -> bool: return t.use_count > n, 60)
		release_all()
		await until(func() -> bool: return s.player.input_enabled and not s.player.has_running_sequence() and absf(s.player.global_position.x - want) < 30.0, 90)
		near(s.player.global_position.x, want, 30.0, "use %d comes out at x %d" % [n + 1, int(want)])
	await _free(s)


func test_pad_on_a_rising_block_needs_its_slop() -> void:
	for slop: float in [2.0, 5.0]:
		var b := MovingBlock.new()
		b.name = "Lift"
		b.block_rect = Rect2(188, 264, 24, 24)
		b.steps = _steps([{"to": Vector2(0, -120), "speed": 100.0}])
		var pad := SpringTrap.new()
		pad.name = "Pad"
		pad.pad_pos = Vector2(200, 264)
		pad.launch = -700.0
		pad.ride = NodePath("../Lift")
		pad.stand_slop = slop
		var s := await _stage([b, pad])
		var launched := [0]
		pad.triggered.connect(func(_t: TrapBase) -> void: launched[0] += 1)
		b.fire(null)
		await frames(10)
		s.player.global_position = Vector2(200, 180)
		await frames(60)
		if slop > 2.0:
			check(launched[0] > 0 or s.player.velocity.y < -100.0, "slop 5: the rising pad launches Nib", s.player.global_position)
		eq(pad.stand_slop, slop, "stand_slop is exported")
		await _free(s)


func test_door_behind_a_block_that_leaves_is_not_blocked_for_good() -> void:
	for leaves: bool in [true, false]:
		var b := MovingBlock.new()
		b.name = "Lid"
		b.block_rect = Rect2(700, 192, 48, 96)
		b.steps = _steps([{"to": Vector2(0, -96), "time": 0.1, "hide": leaves}] if leaves else [{"to": Vector2(0, 0), "time": 0.1}])
		var s := await _stage([b])
		var g := StageGeometry.from_stage(s)
		check(g.blocked(Vector2(724, 288)), "it blocks the door's place at the start")
		eq(g.blocked(Vector2(724, 288), Vector2(18, 33), true), not leaves, "for good only if it never leaves (leaves = %s)" % leaves)
		await _free(s)


func test_door_takes_its_buttons_in_any_order_and_teeth_go_at_the_last_hop() -> void:
	var e := MovingExit.new()
	e.name = "Exit"
	e.anchors = [Vector2(900, 288), Vector2(900, 240), Vector2(900, 192), Vector2(900, 144)] as Array[Vector2]
	e.triggers = [Rect2(200, 240, 24, 48), Rect2(300, 240, 24, 48), Rect2(400, 240, 24, 48)] as Array[Rect2]
	e.zones_any_order = true
	e.hop_linear = true
	e.hop_time = 0.2
	e.pedestal = Vector2(48, 300)
	var h := HiddenSpikes.new()
	h.name = "Teeth"
	h.wall_dir = 1
	h.reach = 18.0
	h.count = 1
	h.spikes_pos = Vector2(48, 100)
	h.up_at_start = true
	h.retract_with = NodePath("../Exit")
	h.retract_signal = &"hop_started"
	h.retract_count = 3
	var s := await _stage([e, h])
	check(h.hazard.active and h.holder.position == Vector2.ZERO, "up_at_start: the teeth are out")
	near(h.hazard.rect.size.x, 14.0, 0.01, "reach: the kill rect is as long as the tooth")
	var p := s.player
	await until(func() -> bool: return p.is_active())
	p.global_position = Vector2(312, 288)
	await seconds(0.4)
	near(e.door.position.y, 240.0, 0.1, "the second button alone is worth one stop")
	var q := PhysicsPointQueryParameters2D.new()
	q.position = s.to_global(Vector2(900, 250))
	q.collision_mask = 1
	check(not s.get_world_2d().direct_space_state.intersect_point(q).is_empty(), "the pedestal is solid and follows the door")
	p.global_position = Vector2(412, 288)
	await frames(4)
	p.global_position = Vector2(212, 288)
	await frames(2)
	check(h.hazard.active, "the teeth stay for the first two stops")
	await seconds(0.6)
	near(e.door.position.y, 144.0, 0.1, "a button pressed while the door moves is not lost")
	check(not h.hazard.active, "the last stop takes the teeth away")
	p.global_position = Vector2(640, 288)
	await frames(2)
	s.reset_stage()
	await frames(3)
	check(h.hazard.active and e.door.position == e.anchors[0] and e.hop_index == 0, "a reset puts both back")
	await _free(s)


func test_catalog_entries_and_neutral_defaults() -> void:
	for id: StringName in [&"ball_body", &"push_block", &"rotating_body"]:
		check(TrapCatalog.has(id), "%s is catalogued" % id)
		check(load(TrapCatalog.entry(id).script) != null, "%s loads" % id)
	check(BlockVisual.new().bleed_moving, "BlockVisual keeps its old look by default")
