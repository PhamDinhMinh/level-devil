extends TestSuite
## Level 030 "The Way Back" (our own design, five wide stages) and the engine parts made for it: a room wider than the screen
## (Stage.room_width), the checkpoint, the jet pack that a rule turns on and off (ControlRule.fire_thrust) and the clock that gets
## quicker (Beat.quick_with), teeth that do nothing (HiddenSpikes.harmless) and a flag that keeps nothing (Checkpoint.fake).

const W := 3456.0


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array, width := W) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(200, 576)
	s.kill_y = 744.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	s.room_width = width
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 576, maxf(width, 1296.0), 144)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(4)
	return s


func _flag() -> Checkpoint:
	var c := Checkpoint.new()
	c.name = "Turn"
	c.trigger_rect = Rect2(900, 440, 40, 136)
	c.feet = Vector2(960, 576)
	return c


func _die(s: Stage) -> void:
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 300)


func test_camera_follows_along_a_wide_room_and_stops_at_its_ends() -> void:
	var s := await _stage([])
	eq(s.world_rect(), Rect2(0, 0, W, 720), "the room is that much wider")
	eq(Stage.room_of(s.get_node("Terrain")), Rect2(0, 0, W, 720), "for its pieces too")
	eq(s.camera.position, Vector2(648, 360), "at the left end the picture is the ordinary room")
	s.player.global_position.x = 1700.0
	await frames(3)
	near(s.camera.position.x, 1700.0, 1.0, "half-way he is in the middle of the screen")
	near(s.view_mask.position.x, 1700.0 - 648.0, 1.0, "the light walls stand still on the screen")
	eq(s.camera.position.y, 360.0, "and it does not move up or down")
	s.player.global_position.x = W - 60.0
	await frames(3)
	near(s.camera.position.x, W - 648.0, 0.1, "at the right end the picture ends with the room")


func test_an_ordinary_room_does_not_scroll() -> void:
	var s := await _stage([], 0.0)
	check(not s.scrolls(), "one screen")
	eq(s.world_rect(), Rect2(Vector2.ZERO, Stage.ROOM), "the reference room")
	eq(s.view_at(576.0, 1200.0), Stage.REF_VIEW, "whatever his place")


func test_checkpoint_keeps_the_place_and_a_restart_forgets_it() -> void:
	var cp := _flag()
	var b := MovingBlock.new()
	b.name = "B"
	b.block_rect = Rect2(1500, 300, 48, 48)
	b.fire_with = NodePath("../Turn")
	b.steps = [{"to": Vector2(0, -48), "time": 0.1}] as Array[Dictionary]
	var s := await _stage([cp, b])
	await _die(s)
	near(s.player.global_position.x, 200.0, 0.5, "before the flag a life starts at the start")
	eq(b.state, TrapBase.State.BEFORE, "and nothing has happened")
	s.player.global_position.x = 918.0
	await until(func() -> bool: return cp.reached, 60)
	check(cp.reached and b.state != TrapBase.State.BEFORE, "the flag is reached, and what follows it goes off")
	for k in 2:
		await _die(s)
		near(s.player.global_position.x, 960.0, 0.5, "life %d after it starts at the flag" % (k + 1))
		check(b.state != TrapBase.State.BEFORE, "with what follows it gone off again")
	s.restart()
	await frames(3)
	near(s.player.global_position.x, 200.0, 0.5, "a Restart starts from the beginning")
	check(not cp.reached and cp.state == TrapBase.State.BEFORE and b.state == TrapBase.State.BEFORE, "with everything as it was")


func test_a_rule_turns_the_jet_pack_on_and_off() -> void:
	var on := ControlRule.new()
	on.name = "On"
	on.apply_base = false
	on.show_cue = false
	on.fire_thrust = 1
	on.thrust = 1280.0
	on.phys_run_speed = 183.0
	var off := ControlRule.new()
	off.name = "Off"
	off.apply_base = false
	off.show_cue = false
	off.fire_thrust = 0
	var base := ControlRule.new()
	base.name = "Base"
	base.show_cue = false
	var s := await _stage([base, on, off])
	on.fire(null)
	eq(s.player.thrust_accel, 1280.0, "on")
	eq(s.player.rule_run_speed, 183.0, "with its own speed")
	off.fire(null)
	eq(s.player.thrust_accel, 0.0, "off")
	eq(s.player.rule_run_speed, 0.0, "and the ordinary run is back")
	s.restart()
	await frames(3)
	on.fire(null)
	await _die(s)
	eq(s.player.thrust_accel, 0.0, "a new life starts without it")


func test_the_clock_gets_quicker() -> void:
	var c := Beat.new()
	c.name = "Clock"
	c.quick_with = NodePath("../Turn")
	c.quick_period = 0.9
	var cp := _flag()
	var s := await _stage([c, cp])
	var at: Array[int] = []
	c.tick.connect(func(_b: Beat, _n: int) -> void: at.append(Engine.get_physics_frames()))
	await until(func() -> bool: return at.size() == 3, 400)
	eq([at[1] - at[0], at[2] - at[1]], [72, 72], "1.2 s apart at first")
	cp.fire(null)
	var f := Engine.get_physics_frames()
	await until(func() -> bool: return at.size() == 6, 400)
	near(at[3] - f, 54.0, 1.0, "then 0.9 s after the flag")
	eq([at[4] - at[3], at[5] - at[4]], [54, 54], "and 0.9 s apart")
	s.restart()
	at.clear()
	await until(func() -> bool: return at.size() == 2, 400)
	eq(at[1] - at[0], 72, "a new start is slow again")


func _teeth(harmless: bool) -> HiddenSpikes:
	var h := HiddenSpikes.new()
	h.name = "Paper"
	h.spikes_pos = Vector2(600, 564)
	h.count = 2
	h.up_at_start = true
	h.harmless = harmless
	return h


func test_harmless_teeth_look_the_same_and_do_nothing() -> void:
	var h := _teeth(true)
	var s := await _stage([h])
	check(h.holder.visible and not h.can_hurt(), "they are out, and cannot hurt")
	s.player.global_position.x = 616.0
	await frames(30)
	check(s.player.is_active(), "he stands in them and lives")
	s.restart()
	await frames(3)
	check(not h.hazard.active, "after a new start too")


func test_ordinary_teeth_are_real() -> void:
	var h := _teeth(false)
	var s := await _stage([h])
	check(h.can_hurt(), "nothing asked for: they hurt")
	s.player.global_position.x = 616.0
	await until(func() -> bool: return not s.player.is_active(), 30)
	check(not s.player.is_active(), "and kill")


func test_a_flag_that_lies_goes_up_and_keeps_nothing() -> void:
	var cp := _flag()
	cp.fake = true
	var s := await _stage([cp])
	s.player.global_position.x = 918.0
	await until(func() -> bool: return cp.state != TrapBase.State.BEFORE, 60)
	check(cp.up, "it goes up like a real one")
	check(not cp.reached, "but nothing is kept")
	await _die(s)
	near(s.player.global_position.x, 200.0, 0.5, "he starts at the start")
	check(not cp.up, "and the flag is down again")


func test_a_rolling_saw_goes_on_to_the_end_of_a_wide_room() -> void:
	var saw := SawBlade.new()
	saw.name = "Chaser"
	saw.center = Vector2(1400, 576)
	saw.radius = 24.0
	saw.steps = [{"roll": 1, "speed": 400.0, "until_x": 2000.0, "fall": false}] as Array[Dictionary]
	await _stage([saw])
	saw.fire(null)
	await until(func() -> bool: return saw.pos.x >= 2000.0 or saw.removed, 200)
	check(not saw.removed, "it is still there past the width of one screen")
	near(saw.pos.x, 2000.0, 1.0, "and stops where it was told to")


func test_030_second_half_starts_at_the_flag_in_its_own_state() -> void:
	var s := await add_stage("res://scenes/stages/l030/s05.tscn")
	var cp := s.get_node("Turn") as Checkpoint
	await frames(60)
	near((s.get_node("Door") as MovingExit).door.position.x, 3324.0, 0.5, "on the way there the door stands at the far end")
	s.player.global_position = Vector2(3200, 576)
	await until(func() -> bool: return cp.reached, 60)
	await frames(120)
	await _die(s)
	near(s.player.global_position.x, 3240.0, 0.5, "he is back at the flag")
	check(s.player.thrust_accel > 0.0, "with his jet pack")
	await frames(120)
	check(not (s.get_node("Floor") as MovingBlock).body.visible, "the floor of the third room is gone")
	near((s.get_node("Door") as MovingExit).door.position.x, 96.0, 0.5, "the door is at the start")
	for n in ["Gun", "Marchers"]:
		eq((s.get_node(n) as TrapBase).state, TrapBase.State.BEFORE, "%s belongs to the way there" % n)
		check((s.get_node(n) as TrapBase).cancelled, "%s cannot go off any more" % n)
	s.restart()
	await frames(3)
	near(s.player.global_position.x, 168.0, 0.5, "Restart: the whole stage again")
	eq(s.player.thrust_accel, 0.0, "without the jet pack")
