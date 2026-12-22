extends TestSuite
## Batch 06 pieces of reference L28 (docs/research/batch06_l28_measured.md): the jet pack (Player.thrust_accel, ControlRule.thrust), the
## slow-down (fire_slow), pieces that ride on a moving block (TrapBase.rides_on), a block that shrinks to its middle, and a room taller
## than the screen (Stage.room_top).

const FLOOR: Array[Rect2] = [Rect2(0, 576, 1296, 144)]


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array, solids: Array[Rect2] = FLOOR, spawn := Vector2(200, 576), top := 0.0) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 744.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	s.room_top = top
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = solids
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(4)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


func _jet() -> ControlRule:
	var c := ControlRule.new()
	c.name = "Jet"
	c.show_cue = false
	c.thrust = 1280.0
	c.thrust_rise = 300.0
	c.thrust_glide = 0.47
	c.phys_run_speed = 183.0
	c.phys_gravity = 1280.0
	c.phys_max_fall = 300.0
	return c


func test_held_jump_climbs_and_a_released_one_falls_as_measured() -> void:
	var s := await _stage([_jet()])
	var p := s.player
	press("jump")
	await frames(1)
	var y0 := p.global_position.y
	await frames(6)
	check(p.velocity.y < -100.0 and p.velocity.y > -160.0, "no jump impulse: after 6 frames he has only begun to climb", p.velocity.y)
	check(y0 - p.global_position.y < 12.0, "and has risen a few points", y0 - p.global_position.y)
	await frames(24)
	near(p.velocity.y, -300.0, 0.1, "full climb 300 pt/s")
	release("jump")
	var n := await until(func() -> bool: return p.velocity.y >= 299.9, 60)
	near(n / 60.0, 600.0 / 1280.0, 0.035, "from full climb to full fall in 0.47 s")
	press("jump")
	await frames(1)
	var low := p.global_position.y
	await until(func() -> bool: return p.velocity.y <= 0.0, 40)
	near(p.global_position.y - low, 35.0, 6.0, "he goes on about 35 pt before he turns")
	await _free(s)


func test_he_glides_in_the_air_and_stops_on_the_floor() -> void:
	var s := await _stage([_jet()])
	var p := s.player
	press("move_right")
	await frames(20)
	near(p.velocity.x, 183.0, 0.1, "183 pt/s on the floor")
	release("move_right")
	var x0 := p.global_position.x
	await frames(12)
	check(absf(p.velocity.x) < 1.0 and p.global_position.x - x0 < 14.0, "on the floor he stops as always", p.global_position.x - x0)
	press("jump")
	press("move_right")
	await frames(30)
	near(p.velocity.x, 183.0, 0.1, "183 pt/s in the air")
	release("move_right")
	x0 = p.global_position.x
	var n := await until(func() -> bool: return absf(p.velocity.x) < 0.5, 60)
	near(n / 60.0, 0.47, 0.05, "in the air he glides on for 0.47 s")
	near(p.global_position.x - x0, 43.0, 4.0, "and about 40 pt")
	await _free(s)


func test_a_ceiling_holds_him_and_he_slides_along_it() -> void:
	var s := await _stage([_jet()], [Rect2(0, 576, 1296, 144), Rect2(0, 0, 1296, 432)] as Array[Rect2])
	var p := s.player
	press("jump")
	await frames(50)
	near(p.feet_rect().position.y, 432.0, 0.5, "his head is at the ceiling")
	press("move_right")
	var x0 := p.global_position.x
	await frames(60)
	near(p.global_position.x - x0, 183.0, 6.0, "he slides along it at full speed")
	check(p.is_active(), "and it does not hurt")
	release("jump")
	await until(func() -> bool: return p.is_on_floor(), 60)
	check(p.is_on_floor(), "let go, he comes down again")
	await _free(s)


func test_slow_down_lasts_for_the_life_and_no_longer() -> void:
	var slow := ControlRule.new()
	slow.name = "Slow"
	slow.apply_base = false
	slow.show_cue = false
	slow.fire_slow = 0.125
	var s := await _stage([_jet(), slow])
	var p := s.player
	press("jump")
	press("move_right")
	await frames(40)
	slow.fire(null)
	await frames(2)
	near(p.velocity.x, 183.0 / 8.0, 1.0, "at once an eighth of his speed sideways")
	near(p.velocity.y, -300.0 / 8.0, 1.0, "and upwards")
	release_all()
	await frames(40)
	near(p.velocity.y, 300.0 / 8.0, 1.0, "and downwards")
	p.die(&"test")
	await until(func() -> bool: return p.is_active(), 300)
	press("move_right")
	await frames(20)
	near(p.velocity.x, 183.0, 0.1, "a new life has the full speed again")
	eq(p.rule_slow, 1.0, "the factor is gone")
	await _free(s)


func test_everything_is_off_without_the_rule() -> void:
	var s := await _stage([])
	var p := s.player
	eq(p.thrust_accel, 0.0, "no thrust")
	eq(p.rule_slow, 1.0, "no slow-down")
	eq(s.room_top, 0.0, "one screen")
	eq(s.world_rect(), Rect2(Vector2.ZERO, Stage.ROOM), "the reference room")
	var cam := s.camera.position
	press("jump")
	await frames(2)
	near(p.velocity.y, Stage.BASELINE_TUNING.jump_velocity + 2596.0 / 60.0 * 1.0, 45.0, "a press is a jump")
	await frames(30)
	eq(s.camera.position, cam, "the camera stands still")
	check(p.get_node_or_null("ThrustPuffs") == null, "no flakes")
	await _free(s)


func test_flakes_fly_only_while_he_pushes() -> void:
	var s := await _stage([_jet()])
	var puffs := s.player.get_node("ThrustPuffs") as ThrustPuffs
	eq(puffs.count(), 0, "none while he stands")
	press("jump")
	await frames(20)
	check(puffs.count() > 4, "flakes under him", puffs.count())
	release("jump")
	await frames(30)
	eq(puffs.count(), 0, "gone half a second after he has let go")
	await _free(s)


func test_a_button_rides_on_a_moving_block() -> void:
	var b := MovingBlock.new()
	b.name = "Column"
	b.block_rect = Rect2(624, -480, 48, 624)
	b.crush = false
	b.steps = [{"to": Vector2(0, 120), "speed": 60.0}] as Array[Dictionary]
	var k := MovingBlock.new()
	k.name = "Btn"
	k.block_rect = Rect2(612, 104, 12, 32)
	k.solid = false
	k.nub = true
	k.trigger_rect = Rect2(560, 94, 74, 52)
	k.rides_on = ^"../Column"
	k.steps = [{"to": Vector2(6, 0), "time": 0.05}] as Array[Dictionary]
	var s := await _stage([_jet(), k, b])
	b.fire(null)
	await frames(60)
	near(k.position.y, 60.0, 2.0, "a second later it is 60 pt lower with its block")
	s.player.reset_to(Vector2(590, 120))
	await frames(4)
	eq(k.state, TrapBase.State.BEFORE, "its touch place is no longer where it was")
	s.player.reset_to(Vector2(590, 214))
	await frames(6)
	check(k.state != TrapBase.State.BEFORE, "but where it is now")
	s.restart()
	await frames(4)
	eq(k.position, Vector2.ZERO, "a reset takes both home")
	await _free(s)


func test_a_block_shrinks_to_its_middle() -> void:
	var b := MovingBlock.new()
	b.name = "B"
	b.block_rect = Rect2(600, 300, 48, 48)
	b.steps = [{"size": Vector2(2, 2), "center": true, "time": 0.5, "hide": true}] as Array[Dictionary]
	var s := await _stage([b])
	b.fire(null)
	await frames(15)
	near(b.current_rect().get_center().y, 324.0, 0.1, "half-way its middle has not moved")
	near(b.current_rect().size.x, 25.0, 3.0, "and it is half as big")
	await frames(25)
	check(not b.body.visible, "then it is gone")
	s.restart()
	await frames(3)
	eq(b.current_rect(), Rect2(600, 300, 48, 48), "a reset brings it back whole")
	check(b.body.visible, "and seen")
	await _free(s)


func test_camera_follows_up_a_tall_room_and_stops_at_its_ends() -> void:
	var top := -960.0
	var solids: Array[Rect2] = [Rect2(0, 576, 1296, 144), Rect2(0, top, 48, 720 - top), Rect2(1248, top, 48, 720 - top), Rect2(48, top, 1200, 48)]
	var s := await _stage([_jet()], solids, Vector2(200, 576), top)
	var p := s.player
	eq(s.world_rect(), Rect2(0, top, 1296, 720 - top), "the room is that much taller")
	eq(s.camera.position, Vector2(648, 360), "at the bottom the picture is the start screen")
	press("jump")
	await until(func() -> bool: return p.global_position.y < -100.0, 400)
	await frames(1)
	near(s.camera.position.y, p.global_position.y - 18.0, 6.0, "half-way up he is in the middle of the screen")
	near(s.view_mask.position.y, s.camera.position.y - 360.0, 0.1, "the light walls beside the room stand still on the screen")
	await until(func() -> bool: return p.is_on_ceiling(), 600)
	await frames(30)
	eq(s.camera.position.y, top + 360.0, "at the top the picture ends with the room")
	near(p.feet_rect().position.y, top + 48.0, 0.5, "and its roof is where it was built")
	p.die(&"test")
	await until(func() -> bool: return p.is_active(), 300)
	await frames(2)
	eq(s.camera.position.y, 360.0, "a new life starts on the start screen")
	await _free(s)


func test_terrain_above_the_start_screen_keeps_its_edges() -> void:
	var r := RectTerrain.bleed_rect(Rect2(600, -500, 48, 48), Stage.ROOM, 1200.0, -960.0)
	eq(r, Rect2(600, -500, 48, 48), "a block up there does not grow to the room's top")
	r = RectTerrain.bleed_rect(Rect2(600, -960, 48, 48), Stage.ROOM, 1200.0, -960.0)
	eq(r, Rect2(600, -2160, 48, 1248), "one that hangs from the top does")


func test_the_bot_can_fly() -> void:
	eq(SolutionBot.check_syntax(PackedStringArray(["fly 100 200", "alt 300", "hover 10 20 30"])).size(), 0, "fly, alt and hover are commands")
	eq(SolutionBot.check_syntax(PackedStringArray(["fly 100", "alt", "hover 10 20"])).size(), 3, "with all their numbers")
	var s := await _stage([_jet()])
	var bot := SolutionBot.new(get_tree(), s)
	var ys: Array[float] = []
	bot.run(PackedStringArray(["fly 700 300", "hover 760 300 150"]))
	await until(func() -> bool: return s.player.global_position.x > 755.0, 600)
	for i in 80:
		ys.append(s.player.global_position.y)
		await frames(1)
	check(ys.min() > 280.0 and ys.max() < 320.0, "he holds his height to 20 pt", [ys.min(), ys.max()])
	near(s.player.global_position.x, 760.0, 14.0, "and his place")
	await frames(200)
	await _free(s)
