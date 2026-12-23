extends TestSuite
## Batch 08, 033·4: a forbidden button that changes with the PRESS of a switch (FirstInput.start_signal / stop_signal and their counts) and a
## line that comes with another trap and then gives way as usual (HiddenPlatform.appear_with).


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array, spawn: Vector2) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 336, 1296, 48)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(6)
	return s


## Comes out when he passes x 460, is pressed at about x 570.
func _switch() -> MovingBlock:
	var b := MovingBlock.new()
	b.name = "Key"
	b.block_rect = Rect2(588, 336, 24, 12)
	b.solid = false
	b.crush = false
	b.nub = true
	b.start_hidden = true
	b.hold_in_turn = true
	b.trigger_rect = Rect2(472, 240, 40, 96)
	b.hold_triggers = [Rect2(584, 320, 32, 16)] as Array[Rect2]
	b.steps = [{"to": Vector2(0, -12), "time": 0.07}, {"hold": 0, "to": Vector2(0, -6), "time": 0.05}] as Array[Dictionary]
	return b


func _curse(name: String, action: String) -> FirstInput:
	var c := FirstInput.new()
	c.name = name
	c.kills = true
	c.actions = PackedStringArray([action])
	return c


func test_the_press_turns_it_not_the_switch_coming_out() -> void:
	var a := _curse("A", "move_left")
	a.stop_with = NodePath("../Key")
	a.stop_signal = &"step_started"
	a.stop_count = 2
	var b := _curse("B", "move_right")
	b.start_with = NodePath("../Key")
	b.start_signal = &"step_started"
	b.start_count = 2
	var key := _switch()
	var s := await _stage([key, a, b], Vector2(400, 336))
	for life in 2:
		hold_dir(1)
		check(await until(func() -> bool: return key.state != TrapBase.State.BEFORE, 60) >= 0, "the switch comes out")
		await frames(8)
		check(a.on and not b.on, "out, not pressed: nothing has changed (life %d)" % life)
		check(await until(func() -> bool: return b.on, 60) >= 0, "pressed: it changes")
		check(not a.on, "and the other one is free")
		near(s.player.global_position.x, 574.0, 8.0, "at the switch")
		release_all()
		await frames(3)
		hold_dir(1)
		await frames(2)
		check(not s.player.is_active(), "a new press kills")
		release_all()
		await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 300)
		check(a.on and not b.on, "a new life starts as the first")


func test_a_line_comes_with_another_trap_and_gives_way() -> void:
	var key := _switch()
	var line := HiddenPlatform.new()
	line.name = "Line"
	line.platform_rect = Rect2(376, 288, 48, 6)
	line.one_way = true
	line.line_look = true
	line.reveal = HiddenPlatform.Reveal.ALWAYS
	line.appear_with = NodePath("../Key")
	line.armed_by = NodePath("../Key")
	line.trigger_rect = Rect2(376, 276, 48, 12)
	line.zone_require = TriggerZone.Require.GROUNDED
	line.action = HiddenPlatform.Action.VANISH
	line.blink_count = 0
	line.trigger_delay = 0.7
	var s := await _stage([key, line], Vector2(400, 336))
	check(not line.body.visible and line.shape.disabled, "not there")
	press("jump")
	await frames(2)
	release("jump")
	await frames(40)
	near(s.player.global_position.y, 336.0, 1.5, "nothing to stand on")
	key.fire(null)
	await frames(2)
	check(line.body.visible and not line.shape.disabled, "there")
	press("jump")
	await frames(2)
	release("jump")
	await frames(40)
	near(s.player.global_position.y, 288.0, 1.5, "he stands on it")
	await frames(40)
	near(s.player.global_position.y, 336.0, 1.5, "it has given way")
	s.restart()
	await frames(4)
	check(not line.body.visible and line.shape.disabled, "a restart takes it away again")
