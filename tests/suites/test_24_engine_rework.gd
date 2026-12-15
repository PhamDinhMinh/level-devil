extends TestSuite
## Phase 4.1.1 R1.3 · Engine and gameplay foundation fixes (docs/WORLD_01_ENGINE_REWORK_REPORT.md).
## One fixture per defect (HOLE-01, HOLE-02, HOLE-03, HINT-01, W01-002) that reproduces it, then
## asserts the fixed behaviour; and the shared mechanisms played with the approved P-S2 baseline
## (Stage.baseline_physics). Teleports (reset_to) are used only to place Nib for a collision
## measurement; every movement test drives real InputMap actions or real touch events.

const FLOOR: Array[Rect2] = [Rect2(0, 288, 840, 96)]
const FLIP_X := 300.0


## A programmatic stage on the official P-S2 baseline (flat_stage is legacy physics).
func _ps2_stage(solids: Array[Rect2], spawn := Vector2(63, 288), kill := 600.0) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = kill
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = solids
	s.add_child(t)
	world.add_child(s)
	await frames(2)
	return s


func _with(s: Stage, trap: Node) -> void:
	s.add_child(trap)
	await frames(3)


func _place(p: Player, x: float, y := 288.0) -> void:
	p.reset_to(Vector2(x, y))
	await frames(1)
	await until(func() -> bool: return p.is_on_floor(), 10)


## Frames (from now) until Nib's feet are `depth` pt under `top`, or -1 within `max_f`.
func _fall_frames(p: Player, top: float, depth: float, max_f := 60) -> int:
	return await until(func() -> bool: return not p.is_active() or p.global_position.y >= top + depth, max_f)


# ---- baseline hook -----------------------------------------------------------------------------

func test_baseline_hook_is_per_stage() -> void:
	var s := await _ps2_stage(FLOOR)
	eq(s.player.tuning, Stage.BASELINE_TUNING, "baseline_physics stage uses the official P-S2 resource")
	eq(s.player.tuning.label, "P-S2", "baseline label")
	eq(s.player.tuning.collider_size, Vector2(24, 36), "P-S2 collider 24×36")
	eq(s.player.tuning.hurtbox_size, Vector2(18, 30), "P-S2 hurtbox 18×30")
	near(s.player.tuning.apex_height(), 60.0, 0.5, "P-S2 apex 60 pt")
	near(s.player.tuning.air_time(), 0.43, 0.01, "P-S2 air time ≈ 0.43 s")
	eq((s.player.shape.shape as RectangleShape2D).size, Vector2(24, 36), "collider shape fitted from the baseline")
	var legacy := await flat_stage(FLOOR)
	eq(legacy.player.tuning.label, "current", "a stage without baseline_physics keeps legacy physics (no mass application)")
	for lv in range(1, 6):
		var d := WorldRegistry.level_def(lv)
		for sd in d.stages:
			var st: Stage = (load(sd.scene) as PackedScene).instantiate()
			if lv in R3_LEVELS:
				check(st.baseline_physics, "L%03d %s: R3 stage runs on P-S2" % [lv, sd.scene.get_file()])
			else:
				check(not st.baseline_physics, "L%03d %s stays legacy until R3 normalises it" % [lv, sd.scene.get_file()])
			st.free()


# ---- HOLE-01 · collapsing floor leaves Nib at once ---------------------------------------------

func _hole01(x: float, dir: int) -> Dictionary:
	var solids: Array[Rect2] = [Rect2(0, 288, 240, 96), Rect2(336, 288, 504, 96)]
	var s := await _ps2_stage(solids, Vector2(120, 288))
	var cf := CollapsingFloor.new()
	cf.name = "Floor"
	cf.segment_rect = Rect2(240, 288, 96, 96)
	cf.trigger_rect = Rect2()
	cf.shake_time = 0.1
	await _with(s, cf)
	var p := s.player
	await _place(p, x)
	if dir != 0:
		hold_dir(dir)
		await frames(2)
	cf.fire(null)
	await until(func() -> bool: return cf._falling, 60)
	var on := 0
	for i in 6:
		await frames(1)
		hold_dir(dir)
		if p.is_on_floor():
			on += 1
	var fell := await _fall_frames(p, 288.0, 24.0, 60)
	hold_dir(0)
	var out := {"on_floor_after_drop": on, "fell": fell >= 0, "x": p.global_position.x}
	s.queue_free()
	await frames(2)
	return out


func test_hole01_ps2_floor_leaves_nib_in_both_directions() -> void:
	var rows := {}
	# Collider 24 pt (half 12): x 254 / 322 is the last spot fully over the segment.
	for c in [["mid_still", 288.0, 0], ["left_inner_edge", 254.0, 0], ["right_inner_edge", 322.0, 0], ["running_right", 270.0, 1], ["running_left", 306.0, -1]]:
		var r: Dictionary = await _hole01(c[1], c[2])
		rows[c[0]] = r
		check(r.on_floor_after_drop <= 1, "%s: no support after the drop starts (≤ 1 frame)" % c[0], r)
		check(r.fell, "%s: Nib falls with the floor" % c[0], r)
	# Still partly on the fixed floor (6 pt of collider on it): that floor really holds him.
	for c in [["left_overlap_6pt", 246.0], ["right_overlap_6pt", 330.0]]:
		var r: Dictionary = await _hole01(c[1], 0)
		rows[c[0]] = r
		check(not r.fell, "%s: reasonable support remains, so he stays (no early fall)" % c[0], r)
	metric("hole01_ps2", rows)


func test_hole01_carrier_platform_still_carries() -> void:
	var s := await _ps2_stage(FLOOR, Vector2(156, 216))
	var b := MovingBlock.new()
	b.name = "Carrier"
	b.block_rect = Rect2(120, 216, 72, 24)
	b.steps = [{"to": Vector2(0, -48), "time": 0.6}, {"to": Vector2(240, -48), "time": 1.0}] as Array[Dictionary]
	await _with(s, b)
	await wait_grounded(s.player)
	var x0 := s.player.global_position.x
	b.fire(null)
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 200)
	await frames(2)
	near(s.player.global_position.y, 168.0, 1.5, "an intentional carrier lifts the rider (HOLE-01 fix does not touch it)")
	near(s.player.global_position.x, x0 + 240.0, 3.0, "and carries it sideways")
	check(s.player.is_on_floor(), "rider still standing on the carrier")


# ---- HOLE-02 · edge support with the P-S2 collider ------------------------------------------------

func _stands(s: Stage, x: float) -> bool:
	await _place(s.player, x)
	await frames(20)
	return s.player.is_active() and s.player.global_position.y <= 288.5


func test_hole02_ps2_edge_support_both_sides() -> void:
	# A 48 pt hole between x 240 and 288. Collider half-width 12 pt.
	var solids: Array[Rect2] = [Rect2(0, 288, 240, 96), Rect2(288, 288, 552, 96)]
	var s := await _ps2_stage(solids, Vector2(120, 288))
	var rows := {}
	rows.left_1pt_overlap = await _stands(s, 251.0)
	rows.left_no_overlap = await _stands(s, 252.5)
	rows.right_1pt_overlap = await _stands(s, 277.0)
	rows.right_no_overlap = await _stands(s, 275.5)
	check(rows.left_1pt_overlap, "left edge: 1 pt of collider on the floor still holds (no early fall)")
	check(not rows.left_no_overlap, "left edge: no overlap → falls (no standing on air)")
	check(rows.right_1pt_overlap, "right edge: 1 pt of collider on the floor still holds")
	check(not rows.right_no_overlap, "right edge: no overlap → falls")
	# What hangs over the hole while he still stands: sprite 30 pt, collider 24 pt.
	rows.sprite_over_hole_max_pt = 251.0 - 240.0 + 15.0
	rows.collider_over_hole_max_pt = 251.0 - 240.0 + 12.0
	metric("hole02_ps2", rows)


func _run_over(gap: float, dir: int) -> bool:
	var x0 := 240.0
	var solids: Array[Rect2] = [Rect2(0, 288, x0, 96), Rect2(x0 + gap, 288, 840 - x0 - gap, 96)]
	var spawn := Vector2(120, 288) if dir > 0 else Vector2(x0 + gap + 150, 288)
	var s := await _ps2_stage(solids, spawn, 420.0)
	await wait_grounded(s.player)
	var target := x0 + gap + 60.0 if dir > 0 else x0 - 60.0
	await run_to(s.player, target, 240)
	hold_dir(0)
	await frames(30)
	var crossed := s.player.is_active() and s.player.global_position.y <= 288.5
	s.queue_free()
	await frames(2)
	return crossed


func test_hole02_ps2_trap_hole_48_catches_a_runner_both_ways() -> void:
	var rows := {}
	for gap in [24.0, 48.0, 72.0]:
		for dir in [1, -1]:
			rows["gap%d_%s" % [int(gap), "right" if dir > 0 else "left"]] = await _run_over(gap, dir)
	check(not rows.gap48_right and not rows.gap48_left, "a 48 pt trap hole catches a full-speed runner both ways", rows)
	check(not rows.gap72_right and not rows.gap72_left, "a 72 pt hole catches him too", rows)
	check(rows.gap24_right and rows.gap24_left, "a 24 pt hole is run over (why trap holes are ≥ 48 pt)", rows)
	metric("hole02_run_over", rows)


func test_hole02_no_invisible_support_or_death_zone_over_open_holes() -> void:
	# After every floor-removing trap has finished, nothing solid or deadly is left where the
	# floor is visibly gone (an invisible ledge or an invisible kill zone).
	var s := await _ps2_stage([Rect2(0, 288, 240, 96), Rect2(480, 288, 360, 96)], Vector2(120, 288), 2000.0)
	var cf := CollapsingFloor.new()
	cf.segment_rect = Rect2(240, 288, 96, 96)
	cf.trigger_rect = Rect2()
	cf.shake_time = 0.05
	var cw := CollapseWave.new()
	cw.strip_rect = Rect2(336, 288, 144, 96)
	cw.interval = 0.05
	await _with(s, cf)
	await _with(s, cw)
	cf.fire(null)
	cw.fire(null)
	await until(func() -> bool: return cf.state == TrapBase.State.AFTER and cw.state == TrapBase.State.AFTER, 240)
	await frames(3)
	var held := []
	for x in range(258, 466, 12):
		s.player.reset_to(Vector2(x, 280))
		await frames(1)
		var f := await _fall_frames(s.player, 288.0, 30.0, 40)
		if f < 0 or not s.player.is_active():
			held.append(x)
	eq(held, [], "Nib falls freely (and alive) over every column of the opened floor")


# ---- HOLE-03 · nervous floor: what is seen is what holds -----------------------------------------

func test_hole03_nervous_floor_visual_matches_collision() -> void:
	var s := await _ps2_stage([Rect2(0, 288, 240, 96), Rect2(288, 288, 552, 96)], Vector2(120, 288))
	var n := NervousFloor.new()
	n.tile_rect = Rect2(240, 288, 48, 96)
	n.trigger_rect = Rect2()
	n.recover_after = 0.2
	await _with(s, n)
	await _place(s.player, 264.0)
	n.fire(null)
	var vis_off := 0.0
	var feet_off := 0.0
	var sank := 0.0
	for i in 40:
		await frames(1)
		# The visual is a child of the moving body: its drawn top is the solid top (only the
		# ±2 pt sideways wobble is visual-only).
		vis_off = maxf(vis_off, absf(n._vis.position.y))
		if s.player.is_on_floor():
			feet_off = maxf(feet_off, absf(s.player.global_position.y - (288.0 + n.body.position.y)))
		sank = maxf(sank, n.body.position.y)
	eq(vis_off, 0.0, "dip: the drawn tile and its collision never separate")
	check(feet_off <= 12.0 / 0.12 / 60.0 + 0.01, "dip: the feet follow the tile within one frame of its motion", feet_off)
	near(sank, 12.0, 0.5, "dip sinks 12 pt (kept only as an R2 per-stage decision)")
	metric("hole03_dip", {"visual_vs_collision_pt": vis_off, "feet_lag_pt": feet_off, "sink": sank})


func test_hole03_nervous_floor_drop_option_is_a_real_drop() -> void:
	var s := await _ps2_stage([Rect2(0, 288, 240, 96), Rect2(288, 288, 552, 96)], Vector2(120, 288), 2000.0)
	var n := NervousFloor.new()
	n.tile_rect = Rect2(240, 288, 48, 96)
	n.trigger_rect = Rect2()
	n.drop = true
	await _with(s, n)
	await _place(s.player, 264.0)
	n.fire(null)
	await until(func() -> bool: return not n.supports(), 60)
	var on := 0
	for i in 4:
		await frames(1)
		if s.player.is_on_floor():
			on += 1
	check(on <= 1, "drop: support goes with the drop (≤ 1 frame)", on)
	check(await _fall_frames(s.player, 288.0, 24.0, 60) >= 0, "drop: Nib falls through")
	s.reset_stage()
	await frames(2)
	check(n.supports() and n.body.position == Vector2.ZERO and n.body.visible, "reset restores the tile and its collision")


# ---- HINT-01 · no helper hints by default ----------------------------------------------------------

func test_hint01_touch_arrows_never_swap() -> void:
	var tc := TouchControls.new()
	world.add_child(tc)
	await frames(1)
	Game.set_controls_reversed(true)
	eq(tc.icon_for("move_left"), "left", "reversed: the left button keeps its left arrow")
	eq(tc.icon_for("move_right"), "right", "reversed: the right button keeps its right arrow")
	GameplayPolicy.touch_arrow_swap = true
	eq(tc.icon_for("move_left"), "right", "the old swap still exists behind the policy flag")
	GameplayPolicy.reset_defaults()
	Game.set_controls_reversed(false)


func test_hint01_memory_marks_off_by_default() -> void:
	var s := await _ps2_stage(FLOOR)
	var cf := CollapsingFloor.new()
	cf.segment_rect = Rect2(480, 288, 96, 96)
	cf.trigger_rect = Rect2()
	cf.memory_mark = true          # what the old batch 01 data sets
	await _with(s, cf)
	cf.fire(null)
	await seconds(0.4)
	s.reset_stage()
	await frames(2)
	check(not cf.memory_visible() and not cf._vis.cracks, "memory_mark data is ignored by default: no cracks after a death")
	GameplayPolicy.memory_marks = true
	cf.fire(null)
	await seconds(0.4)
	s.reset_stage()
	await frames(2)
	check(cf.memory_visible() and cf._vis.cracks, "policy on: the mark still works (kept for a future assist option)")


func test_hint01_secret_path_hides_again_after_death() -> void:
	var s := await _ps2_stage([Rect2(0, 288, 192, 96)], Vector2(63, 288), 2000.0)
	var h := HiddenPlatform.new()
	h.platform_rect = Rect2(192, 288, 96, 24)
	h.keep_revealed = true          # old data
	await _with(s, h)
	await run_to(s.player, 230)
	hold_dir(0)
	await frames(5)
	check(h.revealed, "found by standing on it")
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active(), 120)
	await frames(2)
	check(not h.revealed and not h._vis.visible, "after a death the secret path is hidden again (keep_revealed off by policy)")


func test_hint01_rule_cue_and_lines_never_by_default() -> void:
	var s := await _ps2_stage(FLOOR, Vector2(400, 288))
	var r := ControlRule.new()
	r.name = "Rule"
	r.reverse_x = true
	r.line_color = Color(0.31, 0.639, 1, 1)
	r.toggle_triggers = [Rect2(600, 150, 12, 138)]
	await _with(s, r)
	await frames(2)
	check(s.player.reverse_x, "the rule itself applies from the start")
	check(not r.cue.visible, "first life: no state badge over Nib")
	check(not r.lines_shown(), "first life: rule lines not drawn")
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active(), 120)
	await frames(2)
	check(not r.cue.visible, "after a death: still no badge (R2.0 decision: never by default)")
	check(not r.lines_shown(), "after a death: still no lines")
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active(), 120)
	await frames(2)
	check(not r.cue.visible and not r.lines_shown(), "after more deaths: still nothing")
	r.cue_after_deaths = 1
	r.lines_after_deaths = 1
	r._publish()
	check(r.cue.visible and r.lines_shown(), "a stage may still opt in (N deaths ≥ 0)")
	var r0 := ControlRule.new()
	r0.reverse_x = true
	r0.cue_after_deaths = 0
	var s2 := await _ps2_stage(FLOOR, Vector2(400, 288))
	await _with(s2, r0)
	await frames(2)
	check(r0.cue.visible, "cue_after_deaths 0: a stage may still show it from the start")


# ---- W01-002 · the flip wins over held input ------------------------------------------------------

## Runs right across a flip line, then the thumb does `after`:
##   "hold"   keeps the same button (right)
##   "switch" changes to the other button at once (left, which now means right again)
## Returns frames in the 12 after the flip in which Nib moves back (vx < 0).
func _flip(after: String, use_touch: bool, lock: int) -> Dictionary:
	var s := await _ps2_stage(FLOOR, Vector2(120, 288))
	var r := ControlRule.new()
	r.name = "Flip"
	r.flip_velocity = true
	r.flip_lock_frames = lock
	r.toggle_triggers = [Rect2(FLIP_X, 150, 12, 138)]
	await _with(s, r)
	var tc: TouchControls = null
	if use_touch:
		tc = TouchControls.new()
		world.add_child(tc)
		await frames(1)
		tc.size = Vector2(1280, 720)      # no Control parent here: give it the phone's canvas
		tc.layout_buttons()
	var p := s.player
	await wait_grounded(p)
	# TouchControls compares raw screen positions with its button rects (it lives on the HUD's
	# CanvasLayer in the game), so the screen point is the rect centre itself.
	var right_pt := (tc.buttons.move_right as Rect2).get_center() if tc else Vector2.ZERO
	var left_pt := (tc.buttons.move_left as Rect2).get_center() if tc else Vector2.ZERO
	if tc:
		touch(0, right_pt, true)
		await frames(1)
		check(Input.is_action_pressed("move_right"), "touch: the right button is held")
	await until(func() -> bool:
		if not tc:
			hold_dir(1)
		return p.reverse_x, 240)
	if after == "switch":
		if tc:
			drag(0, left_pt)
		else:
			hold_dir(-1)
	var back := 0
	var first_forward := -1
	for i in 12:
		await frames(1)
		if not tc:
			hold_dir(1 if after == "hold" else -1)
		if p.velocity.x < -1.0:
			back += 1
		elif p.velocity.x > 1.0 and first_forward < 0:
			first_forward = i
	if tc:
		touch(0, Vector2.ZERO, false)
		tc.queue_free()
	hold_dir(0)
	var out := {"back_frames": back, "first_forward": first_forward, "active": p.is_active()}
	s.queue_free()
	await frames(2)
	return out


func test_w01002_flip_beats_held_input_keyboard_and_touch() -> void:
	var rows := {}
	for dev in [["keys", false], ["touch", true]]:
		for after in ["hold", "switch"]:
			var r: Dictionary = await _flip(after, dev[1], 8)
			rows["%s_%s" % [dev[0], after]] = r
			check(r.back_frames >= 8, "%s, %s: the back-slide lasts the full 8-frame lock" % [dev[0], after], r)
			if after == "switch":
				check(r.first_forward >= 8 and r.first_forward <= 9, "%s: control returns on the first frame after the lock (no lag)" % dev[0], r)
	metric("w01002_fixed", rows)


func test_w01002_reproduces_without_the_lock() -> void:
	# The pre-fix behaviour (lock 0): switching buttons at the line cancels the back-slide at once.
	var r: Dictionary = await _flip("switch", false, 0)
	check(r.back_frames <= 1, "lock 0 (before R1.3): the held input overrides the flip", r)
	var t: Dictionary = await _flip("switch", true, 0)
	check(t.back_frames <= 1, "lock 0 on touch: same defect", t)
	metric("w01002_before", {"keys_switch": r, "touch_switch": t})


func test_w01002_lock_cleared_by_death_and_restart() -> void:
	var s := await _ps2_stage(FLOOR, Vector2(120, 288))
	await wait_grounded(s.player)
	s.player.push_x(-200.0, 30)
	s.restart()
	await frames(2)
	eq(s.player.x_lock_frames, 0, "restart clears a running flip lock (no loss of control)")
	hold_dir(1)
	await frames(3)
	hold_dir(0)
	check(s.player.velocity.x > 0.0 or s.player.global_position.x > 120.0, "input works at once after restart")


# ---- shared mechanisms on the P-S2 baseline ----------------------------------------------------

func test_ps2_spring_launch() -> void:
	var s := await _ps2_stage(FLOOR, Vector2(200, 200))
	var sp := Spring.new()
	sp.position = Vector2(200, 288)
	await _with(s, sp)
	var top := [400.0]
	await until(func() -> bool:
		top[0] = minf(top[0], s.player.global_position.y)
		return sp.launch_count > 0 and s.player.velocity.y > 0.0, 240)
	var apex: float = 270.0 - top[0]
	var want := s.player.tuning.spring_velocity * s.player.tuning.spring_velocity / (2.0 * s.player.tuning.gravity)
	near(apex, want, 4.0, "P-S2 spring apex = v²/2g (≈ 181 pt, 3 × the jump)")
	metric("ps2_spring_apex", apex)


func test_ps2_moving_block_push_and_crush() -> void:
	var s := await _ps2_stage([Rect2(0, 288, 840, 96), Rect2(480, 0, 24, 288)], Vector2(440, 288))
	var b := MovingBlock.new()
	b.block_rect = Rect2(240, 240, 48, 48)
	b.steps = [{"to": Vector2(240, 0), "time": 1.0}] as Array[Dictionary]
	await _with(s, b)
	var causes: Array = []
	s.player.died.connect(func(c: StringName) -> void: causes.append(c))
	await wait_grounded(s.player)
	b.fire(null)
	await until(func() -> bool: return causes.size() > 0, 120)
	eq(causes, [&"crush"], "P-S2 collider is crushed against a wall")


func test_ps2_sliding_hazard_and_falling_block_kill() -> void:
	var s := await _ps2_stage(FLOOR, Vector2(400, 288))
	var sh := SlidingHazard.new()
	sh.spikes_pos = Vector2(300, 273)
	sh.tall = true
	sh.visual_hazard = true
	sh.offset = Vector2(96, 0)
	sh.move_time = 0.15
	await _with(s, sh)
	var causes: Array = []
	s.player.died.connect(func(c: StringName) -> void: causes.append(c))
	await wait_grounded(s.player)
	sh.fire(null)
	await until(func() -> bool: return causes.size() > 0, 60)
	eq(causes.size(), 1, "sliding 15 pt spikes kill the P-S2 hurtbox")
	await until(func() -> bool: return s.player.is_active(), 120)
	var fb := FallingBlock.new()
	fb.block_rect = Rect2(576, 48, 48, 48)
	fb.land_y = 288.0
	fb.shake_time = 0.05
	await _with(s, fb)
	await _place(s.player, 600.0)
	causes.clear()
	fb.fire(null)
	await until(func() -> bool: return causes.size() > 0, 120)
	eq(causes.size(), 1, "a falling block kills Nib under it")


func test_ps2_collapse_wave_and_hidden_platform_vanish() -> void:
	var s := await _ps2_stage([Rect2(0, 288, 96, 96), Rect2(576, 288, 264, 96)], Vector2(48, 288), 2000.0)
	var cw := CollapseWave.new()
	cw.strip_rect = Rect2(96, 288, 480, 96)
	cw.interval = 0.12
	await _with(s, cw)
	await _place(s.player, 216.0)
	cw.fire(null)
	check(await _fall_frames(s.player, 288.0, 24.0, 90) >= 0, "the wave drops a P-S2 Nib standing on it")
	var s2 := await _ps2_stage([Rect2(0, 288, 192, 96)], Vector2(63, 288), 2000.0)
	var h := HiddenPlatform.new()
	h.platform_rect = Rect2(192, 288, 96, 24)
	h.trigger_rect = Rect2(230, 200, 24, 88)
	h.action = HiddenPlatform.Action.VANISH
	await _with(s2, h)
	await run_to(s2.player, 240)
	hold_dir(0)
	check(await _fall_frames(s2.player, 288.0, 24.0, 90) >= 0, "a vanishing hidden platform drops a P-S2 Nib")


func test_ps2_reversed_controls() -> void:
	var s := await _ps2_stage(FLOOR, Vector2(400, 288))
	var r := ControlRule.new()
	r.reverse_x = true
	await _with(s, r)
	await wait_grounded(s.player)
	hold_dir(1)
	await frames(10)
	hold_dir(0)
	check(s.player.global_position.x < 370.0, "reversed: right moves left at P-S2 speed", s.player.global_position.x)


func test_ps2_death_respawn_restart_pause_keep_the_baseline() -> void:
	var s := await _ps2_stage(FLOOR, Vector2(120, 288))
	s.process_mode = Node.PROCESS_MODE_PAUSABLE
	await wait_grounded(s.player)
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active(), 120)
	eq(s.player.tuning.label, "P-S2", "respawn keeps the baseline")
	eq(s.deaths, 1, "stage death count")
	check(s.respawn_frames.size() == 1 and s.respawn_frames[0] <= 40, "respawn ≤ 40 frames", s.respawn_frames)
	s.restart()
	await frames(2)
	eq(s.player.tuning.label, "P-S2", "restart keeps the baseline")
	eq(s.deaths, 1, "a Restart does not count a death")
	hold_dir(1)
	await frames(10)
	var vx := s.player.velocity.x
	get_tree().paused = true
	await frames(10)
	get_tree().paused = false
	await frames(1)
	hold_dir(0)
	near(vx, s.player.tuning.run_speed, 0.5, "P-S2 run speed 244")
	check(s.player.velocity.x > 0.0, "pause / resume keeps motion")


func test_ps2_traps_reset_and_cleanup() -> void:
	var s := await _ps2_stage([Rect2(0, 288, 240, 96), Rect2(336, 288, 504, 96)], Vector2(60, 288), 2000.0)
	var cf := CollapsingFloor.new()
	cf.segment_rect = Rect2(240, 288, 96, 96)
	cf.trigger_rect = Rect2()
	var n := NervousFloor.new()
	n.tile_rect = Rect2(600, 288, 48, 96)
	n.trigger_rect = Rect2()
	n.drop = true
	var r := ControlRule.new()
	r.flip_velocity = true
	r.toggle_triggers = [Rect2(700, 150, 12, 138)]
	for t in [cf, n, r]:
		await _with(s, t)
	var nodes0 := s.get_child_count()
	for k in 5:
		cf.fire(null)
		n.fire(null)
		await seconds(0.3)
		s.reset_stage()
		await frames(2)
	for t in [cf, n, r]:
		eq((t as TrapBase).state, TrapBase.State.BEFORE, "%s back to BEFORE" % t.get_class())
		eq((t as TrapBase).live_tween_count(), 0, "no live tween after reset")
	check(cf.body.collision_layer == 1 and n.supports(), "support collision restored")
	eq(s.get_child_count(), nodes0, "no nodes left behind")
