extends TestSuite
## Batch 11, reference L41 (docs/research/batch11_l41_measured.md): Nib runs by himself (Player.runner through ControlRule), the lines that count
## his runs (LapLine), the claws at the side of the room (ClawWall), the door that turns over, spring boards that come and go.


func _stage(rule: Dictionary, more: Array[Node] = [], solids: Array[Rect2] = [Rect2(0, 576, 1296, 144)], spawn := Vector2(648, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	if not rule.is_empty():
		var c := ControlRule.new()
		c.name = "Runner"
		c.show_cue = false
		for k: String in rule:
			c.set(k, rule[k])
		s.add_child(c)
	for n in more:
		s.add_child(n)
	world.add_child(s)
	await frames(2)
	return s


func _line(x: float, dir: int, lap: int, nam := "Line") -> LapLine:
	var l := LapLine.new()
	l.name = nam
	l.line = x
	l.dir = dir
	l.lap = lap
	return l


func _tap(action: String) -> void:
	press(action)
	await frames(2)
	release(action)


func test_he_stands_until_the_first_button_and_then_runs_by_himself() -> void:
	var s := await _stage({"runner": &"jump", "runner_start": -1})
	var p := s.player
	await frames(40)
	eq(p.global_position.x, 648.0, "he waits")
	eq(p.facing, -1, "and looks along his way")
	await _tap("move_right")
	await frames(20)
	near(p.velocity.x, -244.0, 1.0, "Right sets him off, to the left")
	hold_dir(1)
	await frames(20)
	near(p.velocity.x, -244.0, 1.0, "and has no say any more")
	hold_dir(0)
	press("jump")
	await frames(6)
	release("jump")
	check(p.velocity.y < 0.0 and p.global_position.y < 560.0, "Jump jumps")
	near(p.velocity.x, -244.0, 1.0, "running on")


func test_jump_may_be_the_first_button_but_not_for_a_change_of_side() -> void:
	var s := await _stage({"runner": &"jump", "runner_start": 1})
	await _tap("jump")
	await frames(10)
	near(s.player.velocity.x, 244.0, 1.0, "off")
	s.queue_free()
	await frames(2)
	s = await _stage({"runner": &"swap", "runner_start": 1, "runner_slab": Vector2(576, 624)}, [], [Rect2(0, 576, 1296, 48)])
	await _tap("jump")
	await frames(20)
	eq(s.player.global_position, Vector2(648, 576), "nothing")
	await _tap("move_left")
	await frames(20)
	near(s.player.velocity.x, 244.0, 1.0, "off")


func test_jump_turns_him_round() -> void:
	var s := await _stage({"runner": &"turn", "runner_start": -1})
	var p := s.player
	await _tap("jump")
	await frames(20)
	near(p.velocity.x, -244.0, 1.0, "the first press only sets him off")
	press("jump")
	await frames(2)
	near(p.velocity.x, 244.0, 1.0, "round, at once and at full speed")
	await frames(20)
	near(p.velocity.x, 244.0, 1.0, "holding it does nothing more")
	near(p.global_position.y, 576.0, 0.2, "no jump")
	release("jump")


func test_he_changes_sides_through_the_slab() -> void:
	var s := await _stage({"runner": &"swap", "runner_start": 1, "runner_slab": Vector2(576, 624)}, [], [Rect2(0, 576, 1296, 48)], Vector2(100, 576))
	var p := s.player
	await _tap("move_right")
	await frames(10)
	press("jump")
	await frames(Player.SWAP_FRAMES + 2)
	release("jump")
	near(p.global_position.y, 624.0, 0.5, "underneath")
	check(p.is_flipped(), "head down")
	near(p.velocity.x, 244.0, 1.0, "running on")
	eq(p.swap_count, 1, "one change")
	await _tap("jump")
	await _tap("jump")
	await frames(Player.SWAP_FRAMES * 2 + 2)
	eq(p.swap_count, 3, "a press during a change counts right after it")
	near(p.global_position.y, 624.0, 0.5, "up and down again")


func test_he_turns_at_the_ends_of_his_run_and_lines_count_the_runs() -> void:
	var first := _line(500, -1, 0, "First")
	var second := _line(500, 0, 1, "Second")
	var relay := _line(-999, 0, -1, "Relay")
	relay.fire_with = NodePath("../Second")
	relay.chain_delay = 0.2
	var s := await _stage({"runner": &"jump", "runner_start": -1, "runner_ends": Vector2(400, 900)}, [first, second, relay])
	var p := s.player
	await _tap("move_left")
	await until(func() -> bool: return first.trigger_count > 0, 200)
	near(p.global_position.x, 500.0, 9.0, "the first line on the way there")
	eq(second.trigger_count, 0, "the second one not yet")
	await until(func() -> bool: return p.runner_turns == 1, 200)
	near(p.global_position.x, 400.0, 6.0, "round at the end")
	await until(func() -> bool: return second.trigger_count > 0, 200)
	near(p.global_position.x, 500.0, 9.0, "the second line on the way back")
	eq(relay.trigger_count, 0, "a relay waits")
	await frames(14)
	eq(relay.trigger_count, 1, "and goes on")
	await until(func() -> bool: return p.runner_turns == 2, 200)
	near(p.global_position.x, 900.0, 6.0, "and at the other end")
	eq(first.trigger_count + second.trigger_count, 2, "each line once a life")


func test_a_new_life_stands_still_again() -> void:
	var l := _line(500, -1, 0)
	var s := await _stage({"runner": &"turn", "runner_start": -1, "runner_ends": Vector2(400, 900)}, [l])
	var p := s.player
	await _tap("move_left")
	await until(func() -> bool: return p.runner_turns == 1, 300)
	p.global_position = Vector2(648, 900)
	await until(func() -> bool: return not p.is_active(), 60)
	await until(func() -> bool: return p.is_active(), 300)
	await frames(30)
	eq(p.global_position.x, 648.0, "he waits for a button")
	eq(p.runner_turns, 0, "runs are counted anew")
	eq(l.state, TrapBase.State.BEFORE, "and the line is ready")


func test_on_the_spot_a_block_shoves_him_into_the_claws() -> void:
	var b := MovingBlock.new()
	b.name = "Road"
	b.block_rect = Rect2(300, 528, 48, 48)
	b.trigger_rect = Rect2(0, 0, 1296, 720)
	b.steps = [{"to": Vector2(700, 0), "speed": 450.0}] as Array[Dictionary]
	b.crush = false
	var w := ClawWall.new()
	w.name = "Claws"
	w.rect = Rect2(900, 480, 96, 96)
	var s := await _stage({"runner": &"jump", "runner_start": -1, "runner_spot": true}, [b, w])
	var p := s.player
	await _tap("move_left")
	await frames(10)
	near(p.global_position.x, 648.0, 0.5, "he runs on the spot")
	await until(func() -> bool: return p.global_position.x > 700.0, 200)
	check(p.is_active(), "a block only shoves him")
	await until(func() -> bool: return not p.is_active(), 200)
	near(p.global_position.x, 890.0, 12.0, "the claws take him")


func test_the_claws_come_nearer_once() -> void:
	var w := ClawWall.new()
	w.name = "Claws"
	w.rect = Rect2(900, 480, 96, 96)
	w.step_in = 40.0
	w.step_time = 0.2
	var s := await _stage({}, [w], [Rect2(0, 576, 1296, 144)], Vector2(870, 576))
	await frames(30)
	check(s.player.is_active(), "beside them he lives")
	eq(w.holder.position.x, 0.0, "they do not move by themselves")
	w.fire(s.player)
	await until(func() -> bool: return not s.player.is_active(), 60)
	check(w.holder.position.x < 0.0, "now they have him")
	await until(func() -> bool: return s.player.is_active(), 300)
	eq(w.holder.position.x, 0.0, "back in the next life")


func test_a_first_jump_is_only_a_hop() -> void:
	var s := await _stage({"runner": &"jump", "runner_start": -1, "runner_spot": true, "runner_hop": 14.0, "gravity_flip": true}, [],
		[Rect2(0, 576, 1296, 144), Rect2(0, 0, 1296, 384)])
	var p := s.player
	press("jump")
	var top := 576.0
	for i in 40:
		await frames(1)
		top = minf(top, p.global_position.y)
	release("jump")
	near(576.0 - top, 14.0, 2.0, "14 pt")
	near(p.global_position.y, 576.0, 0.5, "and down again")
	await _tap("jump")
	await until(func() -> bool: return p.is_flipped() and p.is_on_floor(), 120)
	near(p.global_position.y, 384.0, 1.0, "the next one turns gravity over")


func test_a_door_that_turns_over() -> void:
	var d := MovingExit.new()
	d.name = "Exit"
	d.anchors = [Vector2(500, 576), Vector2(700, 624)] as Array[Vector2]
	d.triggers = [] as Array[Rect2]
	d.fire_with = NodePath("../Line")
	d.hop_times = [0.4] as Array[float]
	d.hop_flip = [true] as Array[bool]
	var s := await _stage({"runner": &"swap", "runner_start": 1, "runner_slab": Vector2(576, 624)}, [d, _line(200, 1, 0)], [Rect2(0, 576, 1296, 48)], Vector2(100, 576))
	check(not d.door.ceiling, "it stands")
	var won := [0]
	s.cleared.connect(func(_x: Stage) -> void: won[0] += 1)
	await _tap("move_right")
	await until(func() -> bool: return d.hop_index > 0 or d.hopping, 200)
	await frames(30)
	check(d.door.ceiling and d.door.sprite.flip_v, "it hangs")
	near(d.door.position.y, 624.0, 0.5, "from the underside")
	await run_to(s.player, 760.0, 200)
	eq(won[0], 0, "from the top he cannot go in")
	s.player.global_position = Vector2(600, 576)
	await _tap("jump")
	await until(func() -> bool: return won[0] > 0, 120)
	eq(won[0], 1, "hanging beside it he can")


func test_boards_come_and_go() -> void:
	var pad := LaunchPad.new()
	pad.name = "Pad"
	pad.pads = [Vector2(500, 567)] as Array[Vector2]
	pad.rise_with = NodePath("../On")
	pad.sink_with = NodePath("../Off")
	var on := _line(0, 0, -1, "On")
	var off := _line(0, 0, -1, "Off")
	var s := await _stage({}, [pad, on, off], [Rect2(0, 576, 1296, 144)], Vector2(500, 576))
	await frames(20)
	check(not pad.plates[0].visible, "nothing to see")
	eq(pad.bounce_count, 0, "nothing throws him")
	on.fire(s.player)
	await frames(2)
	check(pad.plates[0].visible, "there it is")
	s.player.global_position = Vector2(500, 550)
	await frames(20)
	eq(pad.bounce_count, 1, "and it throws him")
	off.fire(s.player)
	await frames(6)
	check(not pad.plates[0].visible, "gone")


func test_the_wheel_of_claws_turns_on_the_spot() -> void:
	var plain := SawBlade.new()
	plain.name = "Plain"
	plain.center = Vector2(200, 400)
	var wheel := SawBlade.new()
	wheel.name = "Wheel"
	wheel.center = Vector2(1000, 400)
	wheel.claws = true
	wheel.idle_spin = -6.0
	await _stage({}, [plain, wheel])
	await frames(30)
	eq(plain.disc.art.rotation, 0.0, "a saw as before")
	check(not plain.disc.art.claws, "with its teeth")
	near(wheel.disc.art.rotation, -3.0, 0.3, "half a second of turning")
	check(wheel.disc.art.claws, "and claws")


func test_no_other_level_knows_the_runner() -> void:
	var s := await _stage({})
	var p := s.player
	eq(p.runner, &"", "off")
	await _tap("move_left")
	await frames(30)
	eq(p.velocity.x, 0.0, "a tap is a tap")
	eq(p.runner_turns + p.swap_count, 0, "and nothing counts")


func test_a_restart_in_the_frame_of_a_death_does_not_kill_again() -> void:
	var w := ClawWall.new()
	w.name = "Claws"
	w.rect = Rect2(900, 480, 96, 96)
	w.step_in = 60.0
	w.step_time = 0.1
	var s := await _stage({}, [w], [Rect2(0, 576, 1296, 144)], Vector2(870, 576))
	var p := s.player
	w.fire(p)
	while p.is_active():
		await get_tree().physics_frame
	s.restart()                    # before the physics of this frame: the claws are back, the physics server does not know yet
	var died := [0]
	p.died.connect(func(_c: StringName) -> void: died[0] += 1)
	await frames(20)
	eq(died[0], 0, "alive at the start")
	check(p.is_active(), "and in control")
