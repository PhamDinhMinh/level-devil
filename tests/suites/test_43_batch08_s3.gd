extends TestSuite
## Batch 08, 033·3: HollowGround.through (a plank between two slabs lets him through as well), no creeping down the inside of a slab's
## end, and SpikeRunner.loop_from (teeth that walk to and fro for ever).


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array, spawn: Vector2, solids: Array[Rect2] = [Rect2(0, 0, 48, 720)]) -> Stage:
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


func _rule() -> ControlRule:
	var rule := ControlRule.new()
	rule.name = "Rule"
	rule.jump_mode = Player.JumpMode.REMAP
	rule.show_cue = false
	return rule


func _plank_stage(through: bool) -> Stage:
	var g := HollowGround.new()
	g.name = "Hollow"
	g.slabs = [Rect2(200, 240, 200, 48), Rect2(544, 240, 200, 48)] as Array[Rect2]
	if through:
		g.through = [NodePath("../Plank")] as Array[NodePath]
	var b := MovingBlock.new()
	b.name = "Plank"
	b.block_rect = Rect2(400, 288, 144, 18)
	b.stone = false
	b.crush = false
	b.trigger_rect = Rect2(410, 260, 120, 28)
	b.zone_require = TriggerZone.Require.GROUNDED
	b.steps = [{"wait": 0.4, "to": Vector2(0, -48), "speed": 145.0}] as Array[Dictionary]
	return await _stage([_rule(), g, b], Vector2(470, 286))


func _tap() -> void:
	press("jump")
	await frames(2)
	release("jump")


func test_the_plank_lets_him_through_at_any_moment() -> void:
	for w in [2, 20, 27, 34, 41, 60]:       # at rest, just before it rises, three times on its way up, at rest again
		var s := await _plank_stage(true)
		await frames(w)
		await _tap()
		check(await until(func() -> bool: return not s.player.is_active(), 120) >= 0, "pressed after %d frames: he is gone" % w)
		s.queue_free()
		await frames(2)


func test_the_plank_is_whole_again_in_the_next_life() -> void:
	var s := await _plank_stage(true)
	await _tap()
	await until(func() -> bool: return not s.player.is_active(), 120)
	release_all()
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 300)
	await frames(90)
	check(s.player.is_active() and s.player.is_on_floor(), "it carries him")
	near(s.player.global_position.y, 240.0, 1.5, "and lifts him")


func test_without_the_option_a_block_is_a_block() -> void:
	var s := await _plank_stage(false)
	await _tap()
	await frames(60)
	check(s.player.is_active(), "he stands on it as before")


func test_a_wall_he_pushes_against_does_not_hold_him() -> void:
	var g := HollowGround.new()
	g.name = "Hollow"
	g.slabs = [Rect2(200, 240, 300, 480)] as Array[Rect2]
	var s := await _stage([_rule(), g], Vector2(212, 240))
	hold_dir(-1)
	await _tap()
	await frames(30)
	check(s.player.velocity.y > 500.0 or not s.player.is_active(), "he falls, he does not creep (vy %.0f)" % s.player.velocity.y)


func _runner(loop: int) -> SpikeRunner:
	var w := SpikeRunner.new()
	w.name = "Walk"
	w.start = Vector2(600, 330)
	w.trigger_rect = Rect2(150, 280, 100, 56)
	w.steps = [{"to": Vector2(630, 330), "speed": 90.0}, {"to": Vector2(600, 330), "speed": 90.0}] as Array[Dictionary]
	w.loop_from = loop
	return w


func test_teeth_that_walk_for_ever() -> void:
	var w := _runner(0)
	var s := await _stage([w], Vector2(200, 336), [Rect2(0, 336, 1296, 384)])
	var turns := [0]
	w.step_started.connect(func(_r: SpikeRunner, _i: int) -> void: turns[0] += 1)
	await frames(200)
	check(turns[0] >= 8, "still walking (%d turns)" % turns[0])
	check(w.state != TrapBase.State.AFTER, "never done")
	s.reset_stage()
	near(w.holder.position.x, 600.0, 0.1, "a new life starts at its place")


func test_without_the_option_they_stop() -> void:
	var w := _runner(-1)
	await _stage([w], Vector2(200, 336), [Rect2(0, 336, 1296, 384)])
	await frames(120)
	eq(w.state, TrapBase.State.AFTER, "done after the last step")
