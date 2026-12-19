extends TestSuite
## Phase 4.5 batch 5, Level 021·5 (reference L21 S5 "the buttons drive the blocks, not Nib",
## docs/research/batch05_l21_measured.md R21-5-1 … R21-5-8): ControlRule move_mode, PuppetBlocks (the input-driven
## grid group), MovingBlock carry_x = false and pop_in, and the stage itself (routes, touch buttons, reset, random
## input). Real input, P-S2 physics, the shared reset contract. Every number here is a fixture value unless it reads
## the stage.

const DEEP := 5.0
const STUCK := 3
const S5 := "res://scenes/stages/l021/s05.tscn"


func after_each() -> void:
	release_all()
	await super()


## The L21 S5 room in miniature: ceiling at 96, walls outside x 384–912, no floor; Nib on his block at col 4 row 7.
func _fixture(pusher := true) -> Dictionary:
	var s := Stage.new()
	s.spawn_point = Vector2(600, 432)
	s.kill_y = 780.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 0, 384, 720), Rect2(912, 0, 384, 720), Rect2(384, 0, 528, 96)] as Array[Rect2]
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	var nb := MovingBlock.new()
	nb.name = "NibBlock"
	nb.block_rect = Rect2(576, 432, 48, 48)
	nb.stone = false
	nb.carry_x = false
	var pu := MovingBlock.new()
	pu.name = "Pusher"
	pu.block_rect = Rect2(528, 96, 48, 48)
	pu.stone = false
	pu.carry_x = false
	pu.start_hidden = true
	var g := PuppetBlocks.new()
	g.name = "Blocks"
	g.blocks = [NodePath("../NibBlock")] as Array[NodePath]
	if pusher:
		g.join_block = NodePath("../Pusher")
		g.join_after = 6
	g.bounds = Rect2(336, 48, 624, 672)
	var rule := ControlRule.new()
	rule.name = "Rule"
	rule.jump_mode = Player.JumpMode.REMAP
	rule.move_mode = Player.JumpMode.REMAP
	rule.show_cue = false
	rule.remap_targets = [NodePath("../Blocks")] as Array[NodePath]
	for n in [rule, g, nb, pu]:
		s.add_child(n)
	world.add_child(s)
	await frames(3)
	return {"stage": s, "rule": rule, "group": g, "nib_block": nb, "pusher": pu}


func _watch(s: Stage) -> Array:
	var causes := []
	s.player_died.connect(func(_st: Stage, c: StringName) -> void: causes.append(String(c)))
	return causes


## One tap of a button: pressed for 2 frames, then released, then `rest` frames (a step is 0.2 s + 0.1 s lockout).
func _tap(action: String, rest := 22) -> void:
	press(action)
	await frames(2)
	release(action)
	await frames(rest)


func _lifts(n: int) -> void:
	for i in n:
		await _tap("jump")


## ---- ControlRule move_mode, PuppetBlocks --------------------------------------------------------------------------

func test_l021_s5_buttons_drive_the_blocks_not_nib() -> void:
	var f := await _fixture()
	var s: Stage = f.stage
	var p := s.player
	var nb: MovingBlock = f.nib_block
	var g: PuppetBlocks = f.group
	var causes := _watch(s)
	eq(p.move_mode, Player.JumpMode.REMAP, "the rule turns Left / Right into presses for the group")
	var top := [p.global_position.y]
	press("jump")
	for i in 40:                       # a held Jump: one press = one cell, Nib never jumps by himself
		await frames(1)
		top[0] = minf(top[0], p.global_position.y)
	release("jump")
	await frames(12)
	eq(g.lifts, 1, "a 40-frame hold is one lift")
	near(nb.offset.y, -48.0, 0.01, "the block rose one cell")
	near(p.global_position.y, 384.0, 0.6, "Nib rode up on it")
	check(top[0] >= 384.0 - 0.6, "Nib never jumped above his block", top[0])
	check(p.is_on_floor() and p.is_active(), "Nib stands on the lifted block")
	eq(f.rule.remap_count, 1, "the press went through the ControlRule remap path")
	# before the pusher exists Right slides the block from under him (decision: no sideways carry)
	var x0 := p.global_position.x
	await _tap("move_right", 14)
	near(nb.offset.x, 48.0, 0.01, "Right slid the block one cell")
	near(p.global_position.x, x0, 0.01, "Nib stayed where he stood")
	eq(await _death_of(causes), "fall", "and fell out of the bottomless room")
	s.queue_free()


func _death_of(causes: Array, max_frames := 200) -> String:
	await until(func() -> bool: return not causes.is_empty(), max_frames)
	return causes[0] if not causes.is_empty() else ""


func test_l021_s5_presses_during_a_step_are_dropped() -> void:
	var f := await _fixture(false)
	var g: PuppetBlocks = f.group
	var nb: MovingBlock = f.nib_block
	await _tap("jump", 2)              # frame 0: the step runs 0.2 s (12 frames)
	await _tap("jump", 4)              # frame 4: still in the step
	eq(g.lifts, 1, "the second press during the step did nothing")
	eq(g.dropped, 1, "it was dropped, not buffered")
	await frames(4)                    # frame 14: the step has ended, the 0.1 s lockout runs
	await _tap("jump", 20)
	eq(g.lifts, 1, "a press just after the step is dropped too")
	eq(g.dropped, 2, "dropped")
	near(nb.offset.y, -48.0, 0.01, "no buffered lift came later")
	await _tap("jump", 30)
	eq(g.lifts, 2, "a press after the lockout lifts")
	near(nb.offset.y, -96.0, 0.01, "one cell more")
	f.stage.queue_free()


func test_l021_s5_pusher_pops_in_on_the_sixth_lift_and_a_seventh_crushes() -> void:
	var f := await _fixture()
	var s: Stage = f.stage
	var p := s.player
	var pu: MovingBlock = f.pusher
	var g: PuppetBlocks = f.group
	var causes := _watch(s)
	await _lifts(5)
	check(not pu.body.visible, "no pusher after five lifts")
	press("jump")
	await frames(2)
	release("jump")
	await until(func() -> bool: return pu.body.visible, 30)
	await frames(6)
	var mid := pu.current_rect()
	check(mid.size.x < 47.0 and mid.size.x > 2.0, "it grows (mid pop-in)", mid)
	check(mid.get_center().distance_to(Vector2(552, 120)) < 0.6, "from its centre, beside Nib at col 3 row 0", mid)
	await _tap("move_right", 0)        # during the pop-in: dropped
	eq(g.slides, 0, "a press during the pop-in is dropped")
	await frames(30)
	eq(pu.current_rect(), Rect2(528, 96, 48, 48), "full size, flush with the ceiling")
	eq(g.members.size(), 2, "it joined the group")
	near(p.global_position.y, 144.0, 0.6, "Nib in row 0 (six lifts)")
	check(p.global_position.x - 12.0 - pu.current_rect().end.x > 11.0, "a 12 pt gap between the pusher and Nib")
	await _tap("jump", 4)
	eq(await _death_of(causes, 30), "crush", "a seventh lift presses Nib into the ceiling")
	await frames(10)
	near(pu.offset.y, -48.0, 0.01, "the pusher went up into the ceiling with the group")
	s.queue_free()


func test_l021_s5_right_pushes_nib_and_left_leaves_him() -> void:
	var f := await _fixture()
	var s: Stage = f.stage
	var p := s.player
	var nb: MovingBlock = f.nib_block
	var causes := _watch(s)
	await _lifts(6)
	await frames(20)
	await _tap("move_right")
	near(p.global_position.x, 636.1, 0.3, "Right: the pusher shoved Nib one cell")
	check(p.is_on_floor(), "he is still on his block")
	await _tap("move_right")
	near(p.global_position.x, 684.1, 0.3, "two cells")
	near(nb.offset.x, 96.0, 0.01, "his block came along")
	await _tap("move_left", 14)
	near(nb.offset.x, 48.0, 0.01, "Left: the blocks slid back one cell")
	near(p.global_position.x, 684.1, 0.01, "Nib was not carried left")
	eq(await _death_of(causes), "fall", "the block slid from under him: he fell")
	s.queue_free()


func test_l021_s5_carry_x_and_move_mode_default_off() -> void:
	var a := MovingBlock.new()
	a._build()
	check(a.body is AnimatableBody2D and a.carry_x, "default MovingBlock: engine carry (AnimatableBody2D), as before")
	a.free()
	var b := MovingBlock.new()
	b.carry_x = false
	b._build()
	check(not (b.body is AnimatableBody2D) and b.body is StaticBody2D, "carry_x off: a plain StaticBody2D (no platform velocity)")
	b.free()
	var r := ControlRule.new()
	eq(r.move_mode, Player.JumpMode.NORMAL, "ControlRule.move_mode defaults to NORMAL")
	check(not r.dynamic_reach(), "a default rule keeps the static reach model")
	r.free()
	# a default rule: Nib walks as before
	var s := await flat_stage([Rect2(0, 288, 1296, 96)] as Array[Rect2], Vector2(100, 288), 700.0)
	var rule := ControlRule.new()
	rule.show_cue = false
	s.add_child(rule)
	await frames(3)
	eq(s.player.move_mode, Player.JumpMode.NORMAL, "Nib's move_mode stays NORMAL")
	hold_dir(1)
	await frames(20)
	hold_dir(0)
	check(s.player.global_position.x > 130.0, "and he walks", s.player.global_position.x)
	s.queue_free()


func test_l021_s5_move_mode_disabled_stops_walking() -> void:
	var s := await flat_stage([Rect2(0, 288, 1296, 96)] as Array[Rect2], Vector2(100, 288), 700.0)
	var rule := ControlRule.new()
	rule.show_cue = false
	rule.move_mode = Player.JumpMode.DISABLED
	s.add_child(rule)
	await frames(3)
	hold_dir(1)
	await frames(20)
	hold_dir(0)
	near(s.player.global_position.x, 100.0, 0.01, "DISABLED: Left / Right do nothing")
	eq(rule.move_remap_count, 0, "and nothing is remapped")
	s.queue_free()


## Reset contract (as suites 30–32): a reset mid-step / mid-pop-in puts everything back; 120 cycles stay flat.
func test_l021_s5_reset_contract() -> void:
	var f := await _fixture()
	var s: Stage = f.stage
	var g: PuppetBlocks = f.group
	var nb: MovingBlock = f.nib_block
	var pu: MovingBlock = f.pusher
	await _lifts(5)
	g.pulse()                          # the 6th lift: the pop-in starts after join_delay
	await frames(9)
	check(pu.body.visible and nb.offset.y < -240.0, "mid pop-in")
	s.reset_stage()
	s.player.reset_to(s.spawn_point)
	eq(nb.offset, Vector2.ZERO, "reset: Nib's block home")
	check(not pu.body.visible and pu.size_now == pu.block_rect.size, "reset: the pusher hidden, full size again")
	check(g.lifts == 0 and g.slides == 0 and not g.busy and g.members.size() == 1, "reset: counters and group cleared")
	eq(g.live_tween_count() + nb.live_tween_count() + pu.live_tween_count(), 0, "reset kills every tween")
	await frames(2)
	g.pulse()
	await frames(20)
	near(nb.offset.y, -48.0, 0.01, "after a reset the first press lifts at once")
	var nodes0 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var max_tw := 0
	for i in 120:
		s.reset_stage()
		s.player.reset_to(s.spawn_point)
		await frames(1)
		g.pulse()
		await frames(2)
		max_tw = maxi(max_tw, g._tweens.size() + nb._tweens.size())
	s.reset_stage()
	s.player.reset_to(s.spawn_point)
	await frames(3)
	eq(nb.offset, Vector2.ZERO, "home after 120 cycles")
	check(max_tw <= 40, "tracked tweens bounded", max_tw)
	check(absi(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) - nodes0) <= 2, "node count flat")
	s.queue_free()


## ---- the stage ------------------------------------------------------------------------------------------------------

func _causes_of_route(lines: PackedStringArray) -> Dictionary:
	var s := await add_stage(S5)
	var causes := _watch(s)
	var bot := SolutionBot.new(get_tree(), s)
	var res: Dictionary = await bot.run(lines)
	var g := s.get_node("Blocks") as PuppetBlocks
	var out := {"res": res, "cause": causes[0] if not causes.is_empty() else "", "lifts": g.lifts, "slides": g.slides,
		"x": s.player.global_position.x}
	s.queue_free()
	await frames(2)
	return out


func test_l021_s5_solution_and_wrong_routes_die_for_their_reasons() -> void:
	var sd: StageDef = WorldRegistry.level_def(21).stages[4]
	var ok := await _causes_of_route(sd.solution)
	check(ok.res.ok, "021·5: the solution clears with no death", ok.res)
	eq([ok.lifts, ok.slides], [6, 7], "six lifts, six pushes (the door stepped aside: one more than the reference), one drop")
	var want := {"slide before the pusher is there": "fall", "a seventh lift": "crush",
		"drop at once after the lifts": "fall", "keep pushing into the lane": "crush",
		"drop where the door was": "fall", "one push too many": "crush"}
	var routes := QaSpec.wrong_routes(String(sd.id))
	eq(routes.size(), want.size(), "every wrong route of the spec is checked here")
	for w: Dictionary in routes:
		var r := await _causes_of_route(PackedStringArray(w.route))
		eq(r.cause, want.get(w.label, "?"), "021·5 '%s' dies by %s" % [w.label, want.get(w.label, "?")])


## A bot line "press r", "wait 2", "press 0" is one tap = one cell; a long hold is one cell too.
func test_l021_s5_bot_taps_are_one_cell_each() -> void:
	var r := await _causes_of_route(PackedStringArray(["jump 4", "wait 22", "press r", "wait 40", "press 0", "wait 30"]))
	eq([r.lifts, r.slides], [1, 1], "a 40-frame hold of Right is one slide")
	r = await _causes_of_route(PackedStringArray(["jump 4", "wait 22", "dir l", "wait 2", "dir 0", "wait 30"]))
	eq(r.slides, 1, "'dir l' taps Left the same way (no reversed controls here)")


## The touch buttons press the same actions: the solution clears when played on them.
class TouchBot extends SolutionBot:
	var suite: TestSuite
	var tc: TouchControls
	var _move := 0
	var _jump := false

	func _set_buttons(b: int) -> void:
		if b == _move:
			return
		var pos: Vector2 = (tc.buttons.move_right if b > 0 else tc.buttons.move_left).get_center() if b != 0 else Vector2.ZERO
		if b == 0:
			suite.touch(0, Vector2.ZERO, false)
		elif _move == 0:
			suite.touch(0, pos, true)
		else:
			suite.drag(0, pos)
		_move = b

	func _press_jump(on: bool) -> void:
		if on == _jump:
			return
		suite.touch(1, (tc.buttons.jump as Rect2).get_center(), on)
		_jump = on


func test_l021_s5_clears_on_the_touch_buttons() -> void:
	# The touch buttons as the HUD lays them out on the OPPO (1600 × 720), without the LevelRunner (World 02 is not
	# released yet, so the runner shows Coming Soon for Level 021).
	var tc := TouchControls.new()
	world.add_child(tc)
	await frames(1)
	var canvas := Vector2(390.0 * 1600.0 / 720.0, 390.0)
	tc.size = canvas
	var fv := Stage.fit_view(Stage.REF_VIEW, canvas)
	tc.set_sunset(true, fv.screen, float(fv.zoom))
	var s := await add_stage(S5)
	var bot := TouchBot.new(get_tree(), s)
	bot.suite = self
	bot.tc = tc
	var res: Dictionary = await bot.run(WorldRegistry.level_def(21).stages[4].solution)
	check(res.ok, "021·5 clears on the touch buttons", res)
	eq((s.get_node("Blocks") as PuppetBlocks).slides, 7, "every touch tap was one cell")
	tc.release_all()
	tc.queue_free()
	s.queue_free()
	await frames(2)


## ---- random input (suite 33 contract) ------------------------------------------------------------------------------

## --monkey=N sets the episodes (default 10), as suite 33.
func _episodes() -> int:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--monkey="):
			return int(a.trim_prefix("--monkey="))
	return 10


func _inside(s: Stage) -> String:
	var p := s.player
	var f := p.feet_rect().grow(-DEEP)
	var q := PhysicsShapeQueryParameters2D.new()
	var box := RectangleShape2D.new()
	box.size = f.size
	q.shape = box
	q.transform = Transform2D(0.0, f.get_center())
	q.collision_mask = 1 << 0
	var ex: Array[RID] = [p.get_rid()]
	q.exclude = ex
	var hit := s.get_world_2d().direct_space_state.intersect_shape(q, 1)
	if hit.is_empty():
		return ""
	var c: Node = hit[0].collider
	return "%s/%s" % [c.get_parent().name, c.name]


func _signature(s: Stage) -> Dictionary:
	var out := {}
	for t in s.traps():
		out["%s.state" % s.get_path_to(t)] = [t.state, t.live_tween_count()]
		if t is MovingBlock:
			var b := t as MovingBlock
			out["%s.block" % t.name] = [b.offset, b.body.visible, b.size_now]
		if t is MovingExit:
			out["%s.door" % t.name] = (t as MovingExit).door.position
	var g := s.get_node("Blocks") as PuppetBlocks
	out["group"] = [g.lifts, g.slides, g.busy, g.members.size()]
	out["nib"] = [s.player.global_position.snapped(Vector2(0.01, 0.01)), s.player.velocity, s.player.move_mode,
		s.player.jump_mode]
	return out


func _diff(a: Dictionary, b: Dictionary) -> String:
	for k in a:
		if a[k] != b.get(k):
			return "%s: %s, at first %s" % [k, b.get(k), a[k]]
	return ""


## Each episode plays the solution cut off at a seeded line (a place a real player reaches: lifted, pusher in, pushed
## along the lane, over the door), then random taps take over; the contract is checked on every random frame.
func test_l021_s5_random_input_never_leaves_nib_inside_a_solid() -> void:
	runner.timeout_frames = maxi(runner.timeout_frames, _episodes() * 2400 + 600)
	var sol := WorldRegistry.level_def(21).stages[4].solution
	var s := await add_stage(S5)
	s.restart()
	await frames(3)
	var home := _signature(s)
	var deaths := [0]
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: deaths[0] += 1)
	var rng := RandomNumberGenerator.new()
	var acts := ["jump", "move_left", "move_right"]
	var broke := ""
	var reached := {"pusher": 0, "lane": 0, "door": 0}
	for ep in _episodes():
		rng.seed = 2105 + ep
		var cut := rng.randi_range(0, sol.size() - 2)
		var bot := SolutionBot.new(get_tree(), s)
		await bot.run(sol.slice(0, cut))
		var g := s.get_node("Blocks") as PuppetBlocks
		if g.members.size() == 2:
			reached.pusher += 1
		if (s.get_node("LaneBlock") as TrapBase).state != TrapBase.State.BEFORE:
			reached.lane += 1
		if (s.get_node("Door") as TrapBase).state != TrapBase.State.BEFORE:
			reached.door += 1
		var deep := 0
		for fr in 900:
			if rng.randf() < 0.12:
				var a: String = acts[0] if rng.randf() < 0.35 else acts[rng.randi_range(1, 2)]
				press(a)
				if rng.randf() < 0.1:
					press(acts[rng.randi_range(0, 2)])
			elif rng.randf() < 0.4:
				release_all()
			await frames(1)
			if s.player.is_active():
				deep = deep + 1 if _inside(s) != "" else 0
				if deep > STUCK:
					broke = "ep %d (cut %d) frame %d: alive inside %s at %s" % [ep, cut, fr, _inside(s), s.player.global_position]
					break
				if s.player.global_position.y > s.kill_y + 60.0:
					broke = "ep %d frame %d: alive below the room" % [ep, fr]
					break
			else:
				deep = 0
		release_all()
		if broke != "":
			break
		await frames(2)        # a tap made in the last frame still counts (no legacy just-pressed): let it land first
		s.restart()
		await frames(3)
		var d := _diff(home, _signature(s))
		if d != "":
			broke = "ep %d: restart left %s" % [ep, d]
			break
	check(broke == "", "random input: never stuck inside a solid alive, every restart clean", broke)
	check(deaths[0] >= 5, "the random player died (the stage is lethal)", deaths[0])
	check(reached.pusher >= 3 and reached.lane >= 1 and reached.door >= 1, "episodes start in every phase", reached)
	metric("l021_s5_random", {"deaths": deaths[0], "reached": reached})
	s.queue_free()
