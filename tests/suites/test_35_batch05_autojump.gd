extends TestSuite
## Batch 05 pieces of reference L24 (docs/research/batch05_l24_measured.md): the automatic jump (ControlRule.auto_jump, Player),
## its steps, stop and growth, a row that goes away (SlidingHazard.remove_with), a line that slides under Nib
## (HiddenPlatform.carry), hanging doors in the validator.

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


func _rule(period: float, rises: Array[float]) -> ControlRule:
	var c := ControlRule.new()
	c.name = "Rule"
	c.show_cue = false
	c.jump_mode = Player.JumpMode.DISABLED
	c.auto_jump = period
	c.auto_rises = rises
	c.phys_gravity = 2350.0
	return c


func _source(n: String) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = n
	b.block_rect = Rect2(20, 20, 12, 12)
	b.solid = false
	b.steps = [{"to": Vector2(0, 1), "time": 0.01}] as Array[Dictionary]
	return b


## [height of the next full bounce, frames from its take-off to the following one].
func _bounce(p: Player) -> Array:
	var n := p.auto_count
	await until(func() -> bool: return p.auto_count > n, 300)
	var f0 := Engine.get_physics_frames()
	n = p.auto_count
	var top := 9999.0
	while p.auto_count == n and Engine.get_physics_frames() - f0 < 300:
		await frames(1)
		top = minf(top, p.global_position.y)
	return [576.0 - top, Engine.get_physics_frames() - f0]


func test_auto_jump_height_and_period_match_the_reference() -> void:
	# rise → landing-to-landing (s), reference L24 S1 and S2
	for row: Array in [[210.0, 1.0], [48.0, 0.5], [143.0, 0.8], [237.0, 1.0], [340.0, 1.3]]:
		var s := await _stage([_rule(0.1, [row[0]] as Array[float])])
		var b: Array = await _bounce(s.player)
		near(b[0], row[0], 9.0, "rise %d" % row[0])
		near(b[1] / 60.0, row[1], 0.101, "period of rise %d" % row[0])
		await _free(s)


func test_auto_jump_clock_loses_a_tick_in_the_air_and_ignores_the_button() -> void:
	var s := await _stage([_rule(1.25, [57.0] as Array[float])])
	var p := s.player
	var at: Array[int] = []
	p.jumped.connect(func() -> void: at.append(Engine.get_physics_frames()))
	for i in 8:
		press("jump")
		await frames(5)
		release("jump")
		await frames(55)
	eq(at.size(), 6, "six ticks in eight seconds, no jump of the button")
	for i in range(1, at.size()):
		eq(at[i] - at[i - 1], 75, "tick %d" % (i + 1))
	# lift Nib so that the next tick finds him in the air: it is lost, the clock does not shift
	var last := at[-1]
	await until(func() -> bool: return Engine.get_physics_frames() - last >= 60, 100)
	p.global_position.y = 420.0
	await frames(70)
	eq(at.size(), 6, "the tick in the air is lost")
	await until(func() -> bool: return at.size() == 7, 60)
	eq(at[-1] - last, 150, "the next one is on the old clock")
	await _free(s)


func test_auto_jump_steps_stop_growth_and_reset() -> void:
	var c := _rule(0.1, [48.0, 143.0, 96.0] as Array[float])
	c.auto_step_with = [NodePath("../One"), NodePath("../Two")] as Array[NodePath]
	c.auto_stop_with = NodePath("../Stop")
	c.auto_grow_with = NodePath("../Grow")
	c.auto_grow = [Vector2(0, 20), Vector2(1, 40), Vector2(3, 140)] as Array[Vector2]
	var src := [_source("One"), _source("Two"), _source("Stop"), _source("Grow")]
	var s := await _stage([c] + src)
	var p := s.player
	src[1].fire(null)
	near(p.auto_rise, 143.0, 0.01, "the first press is one step, whichever button it is")
	src[0].fire(null)
	near(p.auto_rise, 96.0, 0.01, "the second press the next")
	src[2].fire(null)
	near(p.auto_rise, 0.0, 0.01, "stopped")
	await seconds(1.0)
	var n := p.auto_count
	await seconds(1.0)
	eq(p.auto_count, n, "he stands and walks")
	src[3].fire(null)
	await seconds(2.0)
	near(p.auto_rise, 90.0, 2.0, "half way up the curve")
	await seconds(3.0)
	near(p.auto_rise, 140.0, 0.01, "and it stays at the end")
	near(c.grow_height(0.5), 30.0, 0.01, "straight between the points")
	s.reset_stage()
	await frames(3)
	near(p.auto_rise, 48.0, 0.01, "a new life starts from the first height")
	eq(c.auto_step, 0, "and with no button pressed")
	await _free(s)


func test_auto_jump_is_off_without_the_rule() -> void:
	var s := await _stage([])
	near(s.player.auto_period, 0.0, 0.0, "off by default")
	await seconds(3.0)
	eq(s.player.auto_count, 0, "he stands")
	await _free(s)


func test_sliding_hazard_remove_with_takes_it_away_for_the_life() -> void:
	var h := SlidingHazard.new()
	h.name = "Spike"
	h.spikes_pos = Vector2(100, 564)
	h.count = 1
	h.offset = Vector2(900, 0)
	h.linear = true
	h.move_time = 3.0
	h.start_hidden = true
	h.remove_with = NodePath("../Gone")
	var gone := _source("Gone")
	var s := await _stage([h, gone])
	h.fire(null)
	await seconds(1.0)
	check(h.hazard.active and h.row_rect().position.x > 300.0, "running", h.row_rect())
	gone.fire(null)
	await frames(2)
	check(not h.hazard.active and not h.holder.visible, "gone at once")
	var x := h.row_rect().position.x
	await seconds(0.5)
	near(h.row_rect().position.x, x, 0.01, "and it stays where it was")
	await seconds(3.0)
	check(s.player.is_active(), "it never reaches Nib")
	s.reset_stage()
	await frames(3)
	check(h.holder.visible and h.state == TrapBase.State.BEFORE, "back after a reset")
	await _free(s)


func test_hidden_platform_carry_off_slides_under_nib() -> void:
	for carry in [true, false]:
		var h := HiddenPlatform.new()
		h.name = "Row"
		h.platform_rect = Rect2(500, 480, 240, 12)
		h.one_way = true
		h.reveal = HiddenPlatform.Reveal.ALWAYS
		h.line_look = true
		h.action = HiddenPlatform.Action.MOVE
		h.move_offset = Vector2(48, 0)
		h.move_time = 0.5
		h.carry = carry
		var s := await _stage([h], Vector2(600, 480))
		await frames(20)
		var x := s.player.global_position.x
		h.fire(null)
		await seconds(0.8)
		near(h.current_rect().position.x, 548.0, 0.5, "the row has moved")
		near(s.player.global_position.x - x, 48.0 if carry else 0.0, 6.0, "carry %s" % carry)
		check(s.player.is_on_floor(), "he still stands on it")
		await _free(s)
