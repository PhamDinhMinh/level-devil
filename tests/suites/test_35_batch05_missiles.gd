extends TestSuite
## Batch 05 pieces of reference L23 (docs/research/batch05_l23_measured.md): the looping cannon, per-shell directions, homing
## missiles (traps/shells.gd), launch pads (traps/launch_pad.gd), the cannon and dashed-line looks (core/stage/block_visual.gd).

const FLOOR: Array[Rect2] = [Rect2(0, 576, 1296, 144)]


func after_each() -> void:
	release_all()


func _stage(traps: Array, spawn := Vector2(200, 576), solids: Array[Rect2] = FLOOR) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for tr in traps:
		s.add_child(tr)
	world.add_child(s)
	await frames(12)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


func _missile(at: Vector2, d := Vector2.RIGHT, dist := 100.0) -> Shells:
	var x := Shells.new()
	x.name = "Missile"
	x.shake = 0.0
	x.size = Vector2(34, 48)
	x.look = Shells.Look.BULLET
	x.origins = [at] as Array[Vector2]
	x.dir = d
	x.speed = 500.0
	x.chase_shells = [0] as Array[int]
	x.chase_dist = dist
	x.chase_wait = 0.1
	x.chase_speed = 89.0
	return x


func _pads(places: Array[Vector2]) -> LaunchPad:
	var x := LaunchPad.new()
	x.name = "Springs"
	x.pads = places
	return x


func _source() -> MovingBlock:
	var b := MovingBlock.new()
	b.name = "Stop"
	b.block_rect = Rect2(20, 20, 12, 12)
	b.solid = false
	b.steps = [{"to": Vector2(0, 1), "time": 0.01}] as Array[Dictionary]
	return b


func test_shells_loop_keeps_its_period_until_it_is_stopped() -> void:
	var x := Shells.new()
	x.name = "Steady"
	x.shake = 0.0
	x.origins = [Vector2(1176, 311), Vector2(1176, 311), Vector2(1176, 311), Vector2(1176, 311)] as Array[Vector2]
	x.dir = Vector2.LEFT
	x.speed = 240.0
	x.size = Vector2(34, 48)
	x.stagger = 1.5
	x.loop_time = 6.0
	x.stop_with = NodePath("../Stop")
	var stop := _source()
	var s := await _stage([x, stop])
	var at: Array[int] = []
	x.launched.connect(func(_t: Shells, _i: int) -> void: at.append(Engine.get_physics_frames()))
	x.fire(null)
	await seconds(10.0)
	eq(at.size(), 7, "one bullet every 1.5 s, the pool goes round")
	for i in range(1, at.size()):
		near(at[i] - at[i - 1], 90.0, 1.0, "bullet %d is 1.5 s after the one before" % (i + 1))
	stop.fire(null)
	await seconds(3.2)
	eq(at.size(), 7, "stopped: nothing more, not even the one that was due")
	await until(func() -> bool: return x.state == TrapBase.State.AFTER, 400)
	check(not x.is_physics_processing(), "and it rests when the last one has left")
	s.reset_stage()
	await frames(3)
	x.fire(null)
	await seconds(2.0)
	eq(at.size(), 9, "after a reset it fires again")
	await _free(s)


func test_shells_dirs_send_each_its_own_way() -> void:
	var x := Shells.new()
	x.name = "Volley"
	x.origins = [Vector2(1100, 72), Vector2(100, 168)] as Array[Vector2]
	x.dirs = [Vector2.LEFT, Vector2.RIGHT] as Array[Vector2]
	x.speed = 432.0
	x.size = Vector2(34, 48)
	var s := await _stage([x])
	x.fire(null)
	await frames(61)
	near(x.shells[0].pos.x, 1100.0 - 432.0, 9.0, "left")
	near(x.shells[1].pos.x, 100.0 + 432.0, 9.0, "right")
	near(x.shells[0].pos.y, 72.0, 0.01, "level")
	await _free(s)


func test_shells_missile_hangs_then_flies_straight_at_nib_through_terrain() -> void:
	var wall: Array[Rect2] = [Rect2(0, 576, 1296, 144), Rect2(500, 300, 48, 276)]
	var x := _missile(Vector2(100, 400))
	var s := await _stage([x], Vector2(900, 576), wall)
	x.fire(null)
	check(await until(func() -> bool: return x.shells[0].phase == Shells.Phase.HANG, 60) >= 0, "it stops")
	near(x.shells[0].pos.x, 200.0, 0.1, "after chase_dist")
	check(await until(func() -> bool: return x.shells[0].phase == Shells.Phase.CHASE, 20) >= 0, "and turns")
	var a: Vector2 = x.shells[0].pos
	await frames(60)
	var b: Vector2 = x.shells[0].pos
	near((b - a).length(), 89.0, 2.0, "89 pt in a second")
	near((b - a).angle(), (Vector2(900, 558) - a).angle(), 0.03, "straight at Nib's middle")
	hold_dir(-1)
	await seconds(1.0)
	hold_dir(0)
	near((x.shells[0].head as Vector2).angle(), (s.player.global_position + Vector2(0, -18) - x.shells[0].pos).angle(), 0.1, "it turns with him")
	var died := await until(func() -> bool: return not s.player.is_active(), 900)
	check(died >= 0, "through the wall it reaches a Nib who stands still")
	await _free(s)


func test_shells_missile_goes_off_on_its_block_and_gets_faster_on_a_boost() -> void:
	var block: Array[Rect2] = [Rect2(0, 576, 1296, 144), Rect2(624, 144, 48, 48)]
	var x := _missile(Vector2(300, 168))
	x.chase_hits = [Rect2(624, 144, 48, 48)] as Array[Rect2]
	x.chase_boost = 30.0
	x.boost_with = [NodePath("../Stop")] as Array[NodePath]
	var up := _source()
	var s := await _stage([x, up], Vector2(1000, 168), block)
	s.player.set_physics_process(false)      # hold Nib in the air right of the block
	s.player.global_position = Vector2(1000, 186)
	x.fire(null)
	await until(func() -> bool: return x.shells[0].phase == Shells.Phase.CHASE, 60)
	up.fire(null)
	await frames(2)
	var a: Vector2 = x.shells[0].pos
	await frames(60)
	near((x.shells[0].pos - a).length(), 119.0, 2.0, "119 pt/s after the boost")
	check(await until(func() -> bool: return x.shells[0].phase == Shells.Phase.BLAST, 300) >= 0, "the block sets it off")
	check(x.shells[0].pos.x < 624.0, "on its near side", x.shells[0].pos.x)
	check(s.player.is_active(), "Nib behind it is safe")
	s.player.set_physics_process(true)
	await _free(s)


func test_launch_pad_throws_from_above_from_the_side_and_from_below() -> void:
	var x := _pads([Vector2(400, 567), Vector2(700, 471), Vector2(1000, 471), Vector2(1040, 329)])
	x.bases = [1, 2, 3] as Array[int]
	var s := await _stage([x])
	var p := s.player
	hold_dir(1)
	check(await until(func() -> bool: return x.bounce_count == 1, 90) >= 0, "walking on from the floor fires it")
	hold_dir(0)
	var top := 576.0
	for i in 60:
		await frames(1)
		top = minf(top, p.global_position.y)
	near(576.0 - top, 180.0, 12.0, "up about 180 pt")
	p.reset_to(Vector2(700, 440))
	check(await until(func() -> bool: return x.bounce_count == 2, 30) >= 0, "landing on it fires it")
	p.reset_to(Vector2(1010, 440))
	await until(func() -> bool: return x.bounce_count == 3, 30)
	check(await until(func() -> bool: return x.bounce_count == 4, 30) >= 0, "a second plate met on the way up fires too")
	top = p.global_position.y
	for i in 40:
		await frames(1)
		top = minf(top, p.global_position.y)
	near(329.0 - top, 180.0, 14.0, "the throw starts again there, it does not add up")
	await _free(s)


func test_launch_pad_base_corner_holds_nib_and_a_jump_press_cancels_the_throw() -> void:
	var x := _pads([Vector2(400, 471), Vector2(800, 567)])
	x.bases = [0] as Array[int]
	var s := await _stage([x], Vector2(200, 576))
	var p := s.player
	p.reset_to(Vector2(400 - 24 - 12 + 4, 460))       # 4 pt over the plate's end
	await frames(20)
	eq(x.bounce_count, 0, "too little of him is over the plate")
	check(p.is_on_floor(), "he stands on the base's outer end")
	near(p.global_position.y, 480.0, 1.0, "9 pt under the plate's top")
	p.reset_to(Vector2(800, 480))
	await until(func() -> bool: return p.global_position.y > 553.0, 60)
	press("jump")
	await until(func() -> bool: return x.bounce_count == 1, 10)
	release("jump")
	var top := p.global_position.y
	for i in 40:
		await frames(1)
		top = minf(top, p.global_position.y)
	check(570.0 - top < 190.0, "thrown at most once", 570.0 - top)
	await _free(s)


func test_weak_line_and_cannon_looks() -> void:
	var real := OneWayPlatform.new()
	real.rect = Rect2(0, 0, 96, 12)
	var weak := HiddenPlatform.new()
	weak.platform_rect = Rect2(0, 0, 96, 12)
	weak.one_way = true
	weak.reveal = HiddenPlatform.Reveal.ALWAYS
	weak.line_look = true
	Game.art_style = &"sunset_mint"
	var s := await _stage([real, weak])
	var a := DrawRecorder.new()
	var b := DrawRecorder.new()
	SunsetMint.draw_oneway(a, Rect2(0, 0, 96, 6))
	(weak.find_children("*", "BlockVisual", true, false)[0] as BlockVisual).paint(b)
	eq(JSON.stringify(b.ops), JSON.stringify(a.ops), "a line that gives way is drawn exactly like one that holds")
	Game.art_style = &"bright_hills"
	await _free(s)
	var gun := MovingBlock.new()
	gun.block_rect = Rect2(300, 528, 48, 48)
	gun.solid = false
	gun.cannon = 1
	s = await _stage([gun])
	hold_dir(1)
	await frames(70)
	check(s.player.global_position.x > 400.0, "Nib walks through a cannon")
	await _free(s)
