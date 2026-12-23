extends TestSuite
## Batch 08, Level 033: a button that kills (FirstInput.kills, free_presses) and ground that is only an outline (HollowGround).


func after_each() -> void:
	release_all()
	await super()


func _stage(solids: Array[Rect2], nodes: Array, spawn := Vector2(400, 336)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = solids
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(6)
	return s


func _curse(actions: Array, free := 0) -> FirstInput:
	var c := FirstInput.new()
	c.name = "Curse"
	c.kills = true
	c.actions = PackedStringArray(actions)
	c.free_presses = free
	return c


func _again(s: Stage) -> void:
	release_all()
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 300)


const FLOOR: Array[Rect2] = [Rect2(0, 336, 1296, 384)]


func test_the_forbidden_button_kills_at_once() -> void:
	var c := _curse(["move_left"])
	var s := await _stage(FLOOR, [c])
	check(c.can_hurt(), "it counts as a danger")
	hold_dir(1)
	await frames(30)
	check(s.player.is_active() and s.player.global_position.x > 440.0, "Right is free")
	release_all()
	await frames(40)
	press("jump")
	await frames(6)
	release("jump")
	check(s.player.is_active(), "Jump is free")
	hold_dir(-1)
	await frames(2)
	check(not s.player.is_active(), "Left in the air: dead at once")
	await _again(s)
	eq(c.state, TrapBase.State.BEFORE, "ready for the next life")
	await frames(20)
	s.player.velocity.x = -200.0
	await frames(2)
	check(s.player.is_active(), "being moved to the left is not the button")
	hold_dir(-1)
	await frames(2)
	check(not s.player.is_active(), "and it kills again")


func test_one_free_press_then_none() -> void:
	var c := _curse(["jump"], 1)
	var s := await _stage(FLOOR, [c])
	press("jump")
	await frames(20)
	check(s.player.is_active(), "the first press, held for long: one press")
	release("jump")
	await frames(60)
	eq(c.presses, 1, "one counted")
	press("jump")
	await frames(2)
	check(not s.player.is_active(), "the second press kills")
	await _again(s)
	eq(c.presses, 0, "a new life starts from nothing")
	press("jump")
	await frames(4)
	check(s.player.is_active(), "one free press again")


func test_without_the_option_nothing_changes() -> void:
	var c := FirstInput.new()
	c.name = "First"
	var s := await _stage(FLOOR, [c])
	hold_dir(-1)
	await frames(10)
	check(s.player.is_active() and not c.can_hurt(), "an ordinary first input hurts nobody")
	eq(c.state != TrapBase.State.BEFORE, true, "and has fired")


func _key(x: float, key_name: String) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = key_name
	b.block_rect = Rect2(x - 12, 324, 24, 12)
	b.nub = true
	b.solid = false
	b.crush = false
	b.trigger_rect = Rect2(x - 12, 300, 24, 36)
	b.steps = [{"to": Vector2(0, 6), "time": 0.05}] as Array[Dictionary]
	return b


func test_a_switch_changes_what_is_forbidden() -> void:
	var a := _curse(["move_left"])
	a.stop_with = NodePath("../Key")
	var b := _curse(["move_right"])
	b.name = "Curse2"
	b.start_with = NodePath("../Key")
	var s := await _stage(FLOOR, [_key(500, "Key"), a, b])
	check(a.on and not b.on, "at first only Left is forbidden")
	hold_dir(1)
	check(await until(func() -> bool: return b.on, 90) >= 0, "the switch changes it")
	check(not a.on, "Left is free now")
	await frames(20)
	check(s.player.is_active(), "a finger that was down already is spared for a moment")
	release_all()
	hold_dir(-1)
	await frames(10)
	check(s.player.is_active(), "Left: free")
	release_all()
	hold_dir(1)
	await frames(2)
	check(not s.player.is_active(), "a new press of Right kills at once")
	await _again(s)
	check(a.on and not b.on, "a new life starts as the first")
	hold_dir(1)
	await until(func() -> bool: return b.on, 90)
	await frames(26)
	check(s.player.is_active(), "still held, 0.43 s")
	await frames(8)
	check(not s.player.is_active(), "held for longer than the grace: dead")


func _hollow() -> Array:
	var g := HollowGround.new()
	g.name = "Hollow"
	g.slabs = [Rect2(200, 240, 500, 48), Rect2(200, 384, 500, 48), Rect2(800, 240, 300, 480)] as Array[Rect2]
	var rule := ControlRule.new()
	rule.name = "Rule"
	rule.jump_mode = Player.JumpMode.REMAP
	rule.show_cue = false
	return [rule, g]


func _press_jump(s: Stage) -> void:
	press("jump")
	await frames(2)
	release("jump")
	await until(func() -> bool: return s.player.is_on_floor() or not s.player.is_active(), 90)
	await frames(2)


func test_jump_sinks_him_one_line_at_a_time() -> void:
	var n := _hollow()
	var s := await _stage([Rect2(0, 600, 1296, 120)], n, Vector2(400, 240))
	var ys: Array[float] = []
	for want in [288.0, 384.0, 432.0, 600.0]:
		await _press_jump(s)
		ys.append(s.player.global_position.y)
		near(s.player.global_position.y, want, 1.5, "he rests on the next line")
	await _press_jump(s)
	near(s.player.global_position.y, 600.0, 1.5, "ordinary ground does not let him through (%s)" % [ys])


func test_inside_a_slab_he_walks_between_its_ends() -> void:
	var s := await _stage([Rect2(0, 600, 1296, 120)], _hollow(), Vector2(400, 240))
	await _press_jump(s)
	hold_dir(1)
	await frames(150)
	check(s.player.global_position.x > 670.0 and s.player.global_position.x < 700.0, "the right end holds him (x %.0f)" % s.player.global_position.x)
	near(s.player.global_position.y, 288.0, 1.5, "still inside")
	hold_dir(-1)
	await frames(200)
	check(s.player.global_position.x < 230.0 and s.player.global_position.x > 200.0, "so does the left one (x %.0f)" % s.player.global_position.x)


func test_a_press_at_the_very_edge_does_not_stick() -> void:
	var s := await _stage([Rect2(0, 600, 1296, 120)], _hollow(), Vector2(400, 240))
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x > 698.0, 200)
	release_all()
	s.player.global_position = Vector2(698, 240)
	s.player.velocity = Vector2.ZERO
	await frames(3)
	await _press_jump(s)
	near(s.player.global_position.y, 288.0, 1.5, "in the slab, beside its end (x %.0f)" % s.player.global_position.x)


func test_ground_without_a_lower_edge_swallows_him() -> void:
	var s := await _stage([Rect2(0, 600, 700, 120)], _hollow(), Vector2(950, 240))
	press("jump")
	await frames(2)
	release("jump")
	check(await until(func() -> bool: return not s.player.is_active(), 120) >= 0, "gone")
