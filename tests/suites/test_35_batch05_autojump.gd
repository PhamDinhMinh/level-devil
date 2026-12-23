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


## Owner's play of 024·5, 2026-12-21: with a direction held while he fell, Nib flew over the next floor and its trap. A jump under the
## blocks now reaches the next floor and never the one after it, from a stand and from a run, up to the last coyote frame.
func test_twelve_cells_no_skip_from_floor_1() -> void:
	await _no_skip(192.0, 384.0)


func test_twelve_cells_no_skip_from_floor_2() -> void:
	await _no_skip(336.0, 544.0)


func test_twelve_cells_no_skip_from_floor_4() -> void:
	await _no_skip(768.0, 960.0)


func test_twelve_cells_no_skip_from_floor_5() -> void:
	await _no_skip(912.0, 1120.0)


## edge = right end of the floor he leaves, second = left end of the floor after the next one.
func _no_skip(edge: float, second: float) -> void:
	var pack: PackedScene = load("res://scenes/stages/l024/s05.tscn")
	var landed := 0
	var far := 0.0
	for x: float in [edge - 18.0, edge - 6.0, edge + 6.0, edge + 15.0]:      # the last two: a run off the edge, on coyote time
		for hold in [0, 5, 10, 15]:
			var s: Stage = pack.instantiate()
			world.add_child(s)
			await frames(2)
			s.player.global_position = Vector2(edge - 40.0, 576.0)
			await frames(2)
			press("move_right")
			await until(func() -> bool: return s.player.global_position.x >= x or not s.player.is_active(), 30)
			if hold > 0:
				release("move_right")
			press("jump")
			if hold > 0:
				await frames(hold)
			press("move_right")
			await frames(4)
			release("jump")
			await until(func() -> bool: return s.player.is_on_floor() or not s.player.is_active(), 80)
			if s.player.is_active() and s.player.is_on_floor() and s.player.global_position.x > edge + 24.0:      # falling into the pit is no landing
				landed += 1
				far = maxf(far, s.player.global_position.x)
			await _free(s)
	check(landed > 0, "the next floor can be reached", landed)
	check(far < second - 12.0, "and never the one after it", far)


func test_bump_run_scale_slows_only_after_the_bump_and_until_the_landing() -> void:
	var c := ControlRule.new()
	c.name = "Rule"
	c.show_cue = false
	c.bump_run_scale = 0.4
	var s := await _stage([c], Vector2(300, 576), [Rect2(0, 576, 1296, 144), Rect2(0, 440, 1296, 48)] as Array[Rect2])
	press("move_right")
	await frames(6)
	near(s.player.velocity.x, s.player.tuning.run_speed, 0.5, "full speed on the floor")
	press("jump")
	await until(func() -> bool: return s.player.head_bumped, 60)
	check(s.player.head_bumped, "his head meets the ceiling")
	await frames(3)
	near(s.player.velocity.x, s.player.tuning.run_speed * 0.4, 0.5, "40 % after the bump")
	release("jump")
	await until(func() -> bool: return s.player.is_on_floor(), 60)
	await frames(4)
	near(s.player.velocity.x, s.player.tuning.run_speed, 0.5, "full speed again after the landing")
	s.reset_stage()
	await frames(3)
	check(not s.player.head_bumped, "a new life starts without it")
	near(s.player.rule_bump_run, 0.4, 0.001, "and with the rule")
	await _free(s)


## Owner, 2026-12-23: every switch is the nub of 021·5; from Level 022 on 24 along its terrain and 12 out, on a floor, a ceiling and a wall
## alike; a pressed one that stays keeps half of itself out.
func test_switches_have_one_size() -> void:
	var seen := 0
	var named := RegEx.create_from_string("(?i)^(button|btn|switch)\\d*$")
	for lv in range(22, WorldRegistry.total_levels() + 1):
		var def := WorldRegistry.level_def(lv)
		if def == null:
			continue
		for i in def.stages.size():
			var s: Stage = (load(def.stages[i].scene) as PackedScene).instantiate()
			for n in s.get_children():
				var b := n as MovingBlock
				if b == null:
					continue
				var tag := "%03d·%d %s" % [lv, i + 1, b.name]
				if not b.nub:      # a switch drawn as anything else would slip past the size check
					check(named.search(b.name) == null, tag + " is a switch, so it has the shared switch look (nub)")
					continue
				seen += 1
				check(not b.solid and not b.crush and not b.stone, tag + " never blocks or crushes")
				var wall := b.nub_base.x != 0.0
				check(b.block_rect.size == (Vector2(12, 24) if wall else Vector2(24, 12)), tag + " is 24 along its terrain, 12 out", b.block_rect.size)
				for st: Dictionary in b.steps + b.switch_steps:
					if not st.get("hide", false) and not st.get("snap", false) and absf((st.to as Vector2).x if wall else (st.to as Vector2).y) > 0.0:
						check(absf((st.to as Vector2).x if wall else (st.to as Vector2).y) in [6.0, 12.0, 14.0], tag + " sinks half or all", st.to)
			s.free()
	check(seen >= 20, "buttons checked", seen)


## The drawn button: a wall one has a full 3 pt underside whatever its height, and nothing is drawn outside its box or twice.
func test_wall_button_is_drawn_whole() -> void:
	for h: float in [18.0, 24.0]:
		for side: int in [-1, 1]:
			var rec := DrawRecorder.new()
			var box := Rect2(0, 0, 12, h)
			SunsetMint.draw_nub(rec, box, Vector2i(side, 0))
			var y := 0.0
			for op: Array in rec.ops:
				var q: Rect2 = op[0]
				near(q.position.y, y, 0.001, "rows follow each other (%d high)" % int(h))
				check(box.encloses(q), "row inside the box", q)
				y = q.end.y
			near(y, h, 0.001, "drawn down to its end")
			var under: Array = rec.ops[-1]
			near((under[0] as Rect2).size.y, 3.0, 0.001, "underside 3 pt")
			check(under[1] == SunsetMint.EDGE, "underside in the edge colour")


## Owner, 2026-12-23: one look for every switch of the game, frozen levels included: plain terrain, one narrower dark row away from it, no mint cap.
func test_every_switch_has_the_one_look() -> void:
	var seen := 0
	for lv in range(1, WorldRegistry.total_levels() + 1):
		var def := WorldRegistry.level_def(lv)
		if def == null:
			continue
		for i in def.stages.size():
			var s: Stage = (load(def.stages[i].scene) as PackedScene).instantiate()
			world.add_child(s)
			for n in s.get_children():
				var b := n as MovingBlock
				if b == null or not b.nub or b.solid:
					continue
				seen += 1
				var tag := "%03d·%d %s" % [lv, i + 1, b.name]
				var vis := b.find_children("*", "BlockVisual", true, false)[0] as BlockVisual
				var rec := DrawRecorder.new()
				vis.paint(rec)
				eq(rec.ops.size(), 2, tag + ": body and one dark row")
				check(rec.ops.all(func(op: Array) -> bool: return op[1] != SunsetMint.SURFACE), tag + ": no mint cap")
				check(rec.ops.all(func(op: Array) -> bool: return vis.rect.encloses(op[0])), tag + ": inside its box")
				var side := Vector2(vis.base_side())
				var body: Rect2 = rec.ops[0][0]
				var dark: Rect2 = rec.ops[1][0]
				check((body.get_center() - dark.get_center()).normalized().is_equal_approx(side), tag + ": the dark row is away from its terrain", side)
			s.free()
	check(seen >= 60, "switches looked at", seen)
