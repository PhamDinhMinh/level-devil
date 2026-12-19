extends TestSuite
## Phase 4.2 batch 2 engine components (user brief 2026-12-15 §5), as fixtures: FirstInput, the
## moving platform extensions (switch / reversal, snap, size), the per-stage air carry switch,
## SpringTrap, Teleporter, BodyDome (Body Rule) and PuppetDoor. Real input where the player is
## involved, P-S2 physics (baseline_physics), the shared reset contract, and global physics
## untouched. Reference numbers: docs/BATCH_02_UNKNOWN_VERIFICATION.md.

const FLOOR: Array[Rect2] = [Rect2(0, 288, 1296, 96)]


## A P-S2 stage with the traps inside it before it enters the tree (Stage wires exits in _ready).
func _stage(traps: Array, solids: Array[Rect2] = FLOOR, spawn := Vector2(63, 288), air_keeps := true) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 600.0
	s.baseline_physics = true
	s.air_keeps_platform_speed = air_keeps
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)      # the 1296 pt room; the default 840 adds a side wall at x 840
	s.add_child(t)
	for tr in traps:
		s.add_child(tr)
	world.add_child(s)
	await frames(3)
	return s


func _block(rect: Rect2, steps: Array[Dictionary], loop := false) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = "Block"
	b.block_rect = rect
	b.steps = steps
	b.loop = loop
	return b


## Reset contract shared by every component: fire, reset mid-effect, no stale callbacks, bounded
## tweens and nodes over many cycles.
func _contract(s: Stage, t: TrapBase, mid: float, label: String) -> void:
	s.restart()
	await frames(3)
	t.fire(null)
	await seconds(mid)
	s.reset_stage()
	eq(t.live_tween_count(), 0, "%s: reset kills every tween" % label)
	await seconds(1.5)
	var nodes0 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var max_tw := 0
	for i in 120:
		t.fire(null)
		await frames(2)
		max_tw = maxi(max_tw, t._tweens.size())
		s.reset_stage()
		await frames(1)
	await frames(3)
	var nodes1 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	check(max_tw <= 40, "%s: tracked tweens bounded" % label, max_tw)
	check(absi(nodes1 - nodes0) <= 2, "%s: node count flat over 120 cycles" % label, "%d → %d" % [nodes0, nodes1])


## ---- FirstInput ------------------------------------------------------------------------------

func test_first_input_fires_on_the_first_press_only() -> void:
	var fi := FirstInput.new()
	fi.name = "First"
	var b := _block(Rect2(400, 240, 96, 24), [{"to": Vector2(120, 0), "time": 0.5}])
	b.fire_with = NodePath("../First")
	var s := await _stage([fi, b])
	await wait_grounded(s.player)
	await seconds(1.0)
	eq(fi.state, TrapBase.State.BEFORE, "no input: not fired")
	eq(b.state, TrapBase.State.BEFORE, "chained block waits")
	press("jump")
	await frames(2)
	release("jump")
	eq(fi.state, TrapBase.State.TRIGGERED, "the first press fires it")
	eq(fi.fired_on, &"jump", "fired_on records the action")
	check(b.state != TrapBase.State.BEFORE, "the chained block starts with it")
	await wait_grounded(s.player)
	hold_dir(1)
	await frames(5)
	hold_dir(0)
	eq(fi.trigger_count, 1, "later presses do not fire again")
	s.restart()
	await frames(3)
	eq(fi.state, TrapBase.State.BEFORE, "restart re-arms it")
	hold_dir(-1)
	await frames(2)
	hold_dir(0)
	eq(fi.fired_on, &"move_left", "fires again in the new life")


func test_first_input_ignores_input_while_dead_or_disabled() -> void:
	var fi := FirstInput.new()
	var s := await _stage([fi])
	await wait_grounded(s.player)
	s.player.input_enabled = false
	press("move_right")
	await frames(3)
	eq(fi.state, TrapBase.State.BEFORE, "input disabled: no fire")
	s.player.input_enabled = true
	await frames(2)
	release("move_right")
	eq(fi.state, TrapBase.State.TRIGGERED, "a key still held when control returns counts")
	await _contract(s, fi, 0.1, "first_input")


## ---- Moving platform: switch (L6 S2 reversal), snap, size --------------------------------------

func test_switch_reverses_a_row_for_good_when_the_rider_crosses_the_line() -> void:
	# Row moving right; the switch line is at x 600..640 for a rider (GROUNDED).
	var a := _block(Rect2(240, 240, 96, 24), [{"to": Vector2(700, 0), "time": 700.0 / 147.0}])
	a.name = "RowA"
	a.switch_rect = Rect2(600, 160, 40, 80)
	a.switch_steps = [{"to": Vector2(-200, 0), "time": 3.0}]
	var b := _block(Rect2(40, 240, 96, 24), [{"to": Vector2(700, 0), "time": 700.0 / 147.0}])
	b.name = "RowB"
	b.switch_with = NodePath("../RowA")
	b.switch_steps = [{"to": Vector2(-200, 0), "time": 3.0}]
	var s := await _stage([a, b], FLOOR, Vector2(288, 240))
	await wait_grounded(s.player)
	a.fire(null)
	b.fire(null)
	await until(func() -> bool: return a.is_switched, 400)
	check(a.is_switched, "riding across the line switches the row")
	near(s.player.global_position.x, 620, 30.0, "switched with Nib at the line")
	check(b.is_switched, "switch_with: the second block turns on the same frame")
	var x1 := a.current_rect().position.x
	await seconds(0.5)
	check(a.current_rect().position.x < x1 - 40.0, "the row now moves back", a.current_rect().position.x)
	eq(a.switch_count, 1, "switches once per life")
	s.restart()
	await frames(3)
	check(not a.is_switched and not b.is_switched, "restart restores the original sequence")
	near(a.current_rect().position.x, 240, 0.5, "row back at its start")


func test_snap_jumps_without_pushing_and_size_widens_from_the_top_centre() -> void:
	var b := _block(Rect2(400, 240, 96, 24), [
		{"to": Vector2(0, 0), "time": 0.2, "size": Vector2(192, 24)},
		{"hide": true, "to": Vector2(0, 0), "time": 0.05, "wait": 0.5},
		{"to": Vector2(-300, 0), "snap": true}])
	var s := await _stage([b], FLOOR, Vector2(100, 288))
	await wait_grounded(s.player)
	b.fire(null)
	await seconds(0.35)
	near(b.current_rect().size.x, 192, 0.5, "size step widened the block")
	near(b.current_rect().get_center().x, 448, 0.5, "widened around its centre")
	near(b.current_rect().position.y, 240, 0.5, "top edge unchanged")
	await seconds(0.6)
	near(b.offset.x, -300, 0.5, "snap step jumped to its target")
	near(s.player.global_position.x, 100, 1.0, "a snap never pushes the player")
	check(s.player.is_active(), "and never crushes")
	s.restart()
	await frames(3)
	near(b.current_rect().size.x, 96, 0.5, "reset restores the size")


## ---- Level 006 extensions (Design Gate approval 2026-12-15): speed, show, behind_terrain, -------
## step_started, sliding_hazard ceiling + return_with, a chain-only collapsing floor.

func test_speed_step_keeps_one_speed_wherever_the_block_switches() -> void:
	var b := _block(Rect2(400, 240, 96, 24), [{"to": Vector2(-300, 0), "speed": 150.0}])
	b.switch_steps = [{"to": Vector2(300, 0), "speed": 150.0, "size": Vector2(144, 24), "size_time": 0.4}]
	var s := await _stage([b], FLOOR, Vector2(100, 288))
	b.fire(null)
	await seconds(0.5)
	near(b.offset.x, -75.0, 4.0, "speed step: 150 pt/s from the start")
	b.switch_now()
	var x0 := b.offset.x
	await seconds(1.0)
	near(b.offset.x - x0, 150.0, 6.0, "switched rail: still 150 pt/s from where it turned")
	near(b.current_rect().size.x, 144, 0.5, "size_time: widened in 0.4 s, not over the whole ride")
	check(b.carry_stops().size() >= 3, "carry stops include the switched rail (static reach)")
	s.restart()
	await frames(3)


func test_snap_keeps_a_hidden_block_hidden_unless_show() -> void:
	var a := _block(Rect2(400, 200, 96, 24), [{"to": Vector2(0, 0), "time": 0.05, "hide": true},
		{"to": Vector2(-200, 0), "snap": true}])
	a.name = "A"
	var b := _block(Rect2(400, 120, 96, 24), [{"to": Vector2(0, 0), "time": 0.05, "hide": true},
		{"to": Vector2(-200, 0), "snap": true, "show": true}])
	b.name = "B"
	b.behind_terrain = true
	var s := await _stage([a, b], FLOOR, Vector2(100, 288))
	var steps := []
	a.step_started.connect(func(_blk: MovingBlock, i: int) -> void: steps.append(i))
	a.fire(null)
	b.fire(null)
	await seconds(0.3)
	check(not a.body.visible and a.shape.disabled, "a snap leaves a hidden block hidden (wraps behind a wall)")
	check(b.body.visible and not b.shape.disabled, "show: true makes it visible again after the snap")
	eq(steps, [0, 1], "step_started emitted for every step, in order")
	var vis := b.find_children("*", "BlockVisual", true, false)
	check(not vis.is_empty() and (vis[0] as CanvasItem).z_index == 0, "behind_terrain draws the block under the terrain (z 0)")
	s.restart()
	await frames(3)
	check(a.body.visible, "reset shows the block again")


func test_ceiling_row_hangs_down_and_returns_with_another_trap() -> void:
	var src := _block(Rect2(900, 200, 48, 24), [{"to": Vector2(0, 0), "time": 0.05}, {"to": Vector2(0, 0), "time": 0.05}])
	src.name = "Src"
	var h := SlidingHazard.new()
	h.name = "Row"
	h.spikes_pos = Vector2(300, 150)
	h.count = 3
	h.ceiling = true
	h.start_hidden = true
	h.visual_hazard = true
	h.offset = Vector2(0, 30)
	h.move_time = 0.1
	h.return_with = NodePath("../Src")
	h.return_with_step = 1
	h.return_with_delay = 0.5
	var sol: Array[Rect2] = [Rect2(0, 288, 1296, 96), Rect2(240, 0, 240, 150)]
	var s := await _stage([src, h], sol, Vector2(100, 288))
	check(not h.hazard.active and h.holder.position.y < 0.0, "start_hidden ceiling row waits up inside the ceiling")
	src.fire(null)                       # the source's step 1 starts before the row fires (006·4)
	await frames(2)
	h.fire(null)
	await seconds(0.25)
	check(h.hazard.active, "fired: the row is dangerous")
	near(h.row_rect().position.y, 180, 1.0, "and hangs 30 pt lower")
	check(h.row_rect().position.y > 150.0, "teeth point down from the ceiling")
	await seconds(0.5)
	check(not h.hazard.active, "return_with: harmless once the source's step + delay has passed")
	near(h.holder.position.y, -12.0, 1.0, "back up inside the ceiling")
	await _contract(s, h, 0.05, "ceiling sliding_hazard")


func test_collapsing_floor_without_a_zone_only_falls_by_chain() -> void:
	var f := CollapsingFloor.new()
	f.name = "F"
	f.segment_rect = Rect2(200, 288, 96, 96)
	f.trigger_rect = Rect2()
	f.shake_time = 0.0
	var sol: Array[Rect2] = [Rect2(0, 288, 200, 96), Rect2(296, 288, 1000, 96)]
	var s := await _stage([f], sol, Vector2(248, 288))
	await seconds(0.6)
	eq(f.state, TrapBase.State.BEFORE, "standing on it does nothing without a zone")
	check(s.player.is_active(), "Nib still stands on it")
	f.fire(null)
	await seconds(0.6)
	check(f.state == TrapBase.State.AFTER or s.player.global_position.y > 300.0, "a chain fire drops it")
	s.restart()
	await frames(3)


## ---- Air carry switch (U2: the reference keeps no platform speed in the air) ------------------

func _air_drift(air_keeps: bool) -> float:
	var b := _block(Rect2(100, 240, 192, 24), [{"to": Vector2(900, 0), "time": 900.0 / 147.0}])
	var s := await _stage([b], FLOOR, Vector2(196, 240), air_keeps)
	await wait_grounded(s.player)
	b.fire(null)
	await seconds(0.6)
	var x0 := s.player.global_position.x
	press("jump")
	await frames(2)
	await until(func() -> bool: return not s.player.is_on_floor(), 10)
	var xa := s.player.global_position.x
	await frames(12)
	var xb := s.player.global_position.x
	release("jump")
	check(not s.player.is_on_floor(), "still airborne when measured (%s)" % air_keeps)
	check(xa >= x0, "carried while riding (%s)" % air_keeps)
	return xb - xa


## Finding (2026-12-15): with the default (Godot adds the platform velocity on leave), the player's
## own ground deceleration (P-S2 decel 0.04 s) removes that speed within ≈ 2 frames when no
## direction is held, so the air drift is only ≈ 3 pt. The per-stage switch makes it exactly 0, as in
## the reference; the default stays as it is (Level 001–005 unchanged).
func test_air_carry_switch_both_modes() -> void:
	var d_ref := await _air_drift(false)
	near(d_ref, 0.0, 1.0, "air_keeps_platform_speed = false: x fixed in the air (reference U2)")
	for c in world.get_children():
		c.queue_free()
	await frames(2)
	var d_default := await _air_drift(true)
	check(d_default > 0.5 and d_default < 5.0, "default: only the first frames keep the platform speed", d_default)
	metric("air_drift_default_pt", d_default)


## ---- SpringTrap ------------------------------------------------------------------------------

func test_spring_trap_bounces_and_moves_on_events() -> void:
	var sp := SpringTrap.new()
	sp.pad_pos = Vector2(400, 288)
	sp.steps = [{"on": "bounce", "to": Vector2(200, 0), "time": 0.3}]
	var s := await _stage([sp], FLOOR, Vector2(400, 200))
	await until(func() -> bool: return sp.bounce_count > 0, 120)
	eq(sp.bounce_count, 1, "landing on top bounces")
	await frames(1)
	check(s.player.velocity.y < -800.0, "spring launch velocity", s.player.velocity.y)
	eq(sp.state, TrapBase.State.TRIGGERED, "the first bounce fires the trap")
	await seconds(0.5)
	near(sp.pad.position.x, 600, 0.5, "the 'on: bounce' step moved the pad")
	await wait_grounded(s.player)
	near(s.player.global_position.y, 288, 1.0, "Nib lands on the floor where the pad was")
	eq(sp.bounce_count, 1, "no second bounce")
	await _contract(s, sp, 0.1, "spring_trap")


func test_spring_trap_door_look_and_form_filter() -> void:
	var sp := SpringTrap.new()
	sp.look = SpringTrap.Look.DOOR
	sp.pad_pos = Vector2(400, 288)
	sp.form_filter = SpringTrap.FormFilter.CHANGED
	var s := await _stage([sp], FLOOR, Vector2(400, 200))
	near(sp.top_y(), 240, 0.5, "door look: 48 pt tall pad")
	eq(s.exits().size(), 0, "a door-look pad is not an exit")
	await wait_grounded(s.player)
	await seconds(0.3)
	eq(sp.bounce_count, 0, "form filter CHANGED: normal Nib does not bounce")
	near(s.player.global_position.y, 240, 1.0, "normal Nib stands on the decoy")
	s.player.set_form(Vector2(1, 0.5))
	await seconds(0.2)
	eq(sp.bounce_count, 1, "a changed form bounces")


## Level 007 engine needs: fire_signal (follow a spring's bounce, not its approach), rearm_with
## (a finished trap re-arms on another trap's signal), the pad edge slop, and the validator view
## of pads that move or ride a block.
func test_fire_signal_follows_the_bounce_not_the_approach() -> void:
	var sp := SpringTrap.new()
	sp.name = "Sp"
	sp.pad_pos = Vector2(600, 288)
	sp.approach_rect = Rect2(380, 240, 60, 48)
	sp.steps = [{"on": "approach", "to": Vector2(48, 0), "time": 0.1}]
	var hs := HiddenSpikes.new()
	hs.spikes_pos = Vector2(900, 273)
	hs.count = 2
	hs.tall = true
	hs.up_time = -1.0
	hs.fire_with = NodePath("../Sp")
	hs.fire_signal = &"bounced"
	var s := await _stage([sp, hs], FLOOR, Vector2(400, 288))
	await seconds(0.2)
	check(sp.state != TrapBase.State.BEFORE, "the approach fires the spring", sp.state)
	eq(hs.state, TrapBase.State.BEFORE, "a bounced-chained trap ignores the approach")
	sp.bounced.emit(sp)
	await frames(2)
	check(hs.state != TrapBase.State.BEFORE, "the bounce fires it", hs.state)
	s.reset_stage()


func test_rearm_with_puts_a_finished_trap_back() -> void:
	var src := SpringTrap.new()
	src.name = "Src"
	src.pad_pos = Vector2(1100, 288)
	var b := _block(Rect2(600, 240, 48, 48), [{"to": Vector2(0, -48), "time": 0.1},
		{"to": Vector2(0, 0), "time": 0.1}])
	b.rearm_with = NodePath("../Src")
	b.rearm_signal = &"bounced"
	b.crush = false
	var s := await _stage([src, b], FLOOR, Vector2(100, 288))
	b.fire(null)
	await seconds(0.1)
	src.bounced.emit(src)
	await frames(2)
	eq(b.state, TrapBase.State.TRIGGERED, "a running trap is not re-armed")
	await seconds(0.4)
	eq(b.state, TrapBase.State.AFTER, "the block is done")
	src.bounced.emit(src)
	await frames(2)
	eq(b.state, TrapBase.State.BEFORE, "the source's signal re-arms it")
	eq(b.trigger_count, 1, "re-arming is not a fire")
	b.fire(null)
	await seconds(0.4)
	eq(b.trigger_count, 2, "it fires again")
	eq(b.state, TrapBase.State.AFTER, "and runs its steps again")
	var resets := b.reset_count
	src.bounced.emit(src)
	await frames(2)
	eq(b.reset_count, resets, "a re-arm is not a stage reset")
	s.reset_stage()


func test_spring_pad_launches_a_rider_on_its_edge_as_it_slides_away() -> void:
	var sp := SpringTrap.new()
	sp.pad_pos = Vector2(400, 288)
	var s := await _stage([sp], FLOOR, Vector2(100, 288))
	var p := s.player
	await wait_grounded(p)
	# feet 24.9 pt from the pad centre (the physics margin): the 007·3 corner ride
	var half := SpringTrap.SPRING_SIZE.x / 2.0 + p.tuning.collider_size.x / 2.0
	p.global_position = Vector2(400 - half - 0.9, 270) + s.global_position
	await frames(2)
	check(sp.is_standing_on(p) or sp.bounce_count > 0, "feet resting on the edge count as on the pad")
	p.global_position = Vector2(400 - half - 3.0, 270) + s.global_position
	await frames(1)
	check(not sp.is_standing_on(p), "3 pt past the edge does not")
	s.reset_stage()


func test_spring_scoop_launches_a_standing_player_it_slides_into() -> void:
	var sp := SpringTrap.new()
	sp.pad_pos = Vector2(400, 288)
	sp.scoop = true
	sp.steps = [{"to": Vector2(200, 0), "time": 0.5}]
	var plain := SpringTrap.new()
	plain.pad_pos = Vector2(900, 288)
	plain.steps = [{"to": Vector2(-200, 0), "time": 0.5}]
	var s := await _stage([sp, plain], FLOOR, Vector2(500, 288))
	var p := s.player
	await wait_grounded(p)
	await seconds(0.3)
	eq(sp.bounce_count, 0, "a resting scoop pad does not launch a player beside it")
	sp.fire(null)
	await until(func() -> bool: return sp.bounce_count > 0, 60)
	eq(sp.bounce_count, 1, "the sliding scoop pad launches the player it meets")
	check(p.velocity.y < -800.0, "with the spring velocity", p.velocity.y)
	s.reset_stage()
	await frames(2)
	p.global_position = Vector2(760, 288) + s.global_position
	await wait_grounded(p)
	plain.fire(null)
	await seconds(0.6)
	eq(plain.bounce_count, 0, "without scoop a sliding pad only shoves the player")
	s.reset_stage()


func test_spring_validator_view_follows_steps_and_ride() -> void:
	var b := _block(Rect2(600, 288, 48, 48), [{"to": Vector2(0, -48), "time": 0.3}, {"to": Vector2(0, 0), "time": 0.3}])
	b.name = "Raised"
	var rider := SpringTrap.new()
	rider.pad_pos = Vector2(636, 288)
	rider.start_hidden = true
	rider.steps = [{"show": true, "time": 0.01}]
	rider.ride = NodePath("../Raised")
	var runner := SpringTrap.new()
	runner.pad_pos = Vector2(300, 288)
	runner.steps = [{"on": "bounce", "to": Vector2(200, 0), "time": 1.0}, {"to": Vector2(300, 0), "time": 0.5}]
	var s := await _stage([b, rider, runner], FLOOR, Vector2(100, 288))
	var tops: Array = rider.spring_rects().map(func(r: Rect2) -> float: return r.end.y)
	check(240.0 in tops, "a riding pad is also given at the block's raised stop", tops)
	var stops := runner.carry_stops()
	eq(stops.size(), 3, "a moving pad carries its rider: home and two step ends")
	near(stops[2].position.x + 12.0, 600, 0.5, "last stop at the last step")
	eq(SpringTrap.new().carry_stops().size(), 0, "a still pad carries nothing")
	var g := StageGeometry.from_stage(s)
	var raised := Rect2(600, 240, 48, 48)
	check(raised in g.floor_only or raised in g.solids, "the validator can stand on a stop the block leaves again",
		[g.floor_only, b.carry_stops()])
	s.reset_stage()


## ---- Teleporter (U3) -----------------------------------------------------------------------

func test_teleporter_travel_time_and_straight_drop() -> void:
	var tp := Teleporter.new()
	tp.tile_rect = Rect2(300, 282, 48, 6)
	tp.exit_feet = Vector2(800, 140)
	var s := await _stage([tp], FLOOR, Vector2(200, 288))
	await wait_grounded(s.player)
	await until(func() -> bool:
		hold_dir(1)
		return tp.travelling, 120)
	var touch_f := Engine.get_physics_frames()
	check(not s.player.sprite.visible and s.player.state == Player.State.FROZEN, "Nib dissolves at the tile")
	await until(func() -> bool:
		hold_dir(0)
		return s.player.is_active(), 120)
	var dt := float(Engine.get_physics_frames() - touch_f) / 60.0
	near(dt, 0.65, 0.04, "reforms 0.65 s after the touch")
	near(s.player.global_position.x, 800, 0.5, "at the exit")
	eq(s.player.velocity.x, 0.0, "no horizontal speed on reform")
	await frames(10)
	near(s.player.global_position.x, 800, 0.5, "an exit in the air drops Nib straight down")
	await wait_grounded(s.player)
	eq(tp.use_count, 1, "one use")


func test_teleporter_following_exit_uses_to_fire_and_one_shot() -> void:
	var tp := Teleporter.new()
	tp.name = "Tile"
	tp.tile_rect = Rect2(300, 282, 48, 6)
	tp.exit_feet = Vector2(600, 288)
	tp.exit_follows = true
	tp.uses_to_fire = 0
	tp.approach_rect = Rect2(200, 200, 60, 88)
	tp.steps = [{"on": "approach", "to": Vector2(100, 0), "time": 0.2}]
	var s := await _stage([tp], FLOOR, Vector2(150, 288))
	await wait_grounded(s.player)
	await until(func() -> bool:
		hold_dir(1)
		return tp.travelling, 200)
	hold_dir(0)
	eq(tp.state != TrapBase.State.BEFORE, true, "approach fired the trap (uses_to_fire 0)")
	near(tp.current_tile().position.x, 400, 0.5, "the tile drifted on approach")
	await until(func() -> bool: return s.player.is_active(), 120)
	near(s.player.global_position.x, 700, 0.5, "the exit moved with the tile")
	# one-shot + reset mid travel
	var t2 := Teleporter.new()
	t2.tile_rect = Rect2(900, 282, 48, 6)
	t2.exit_feet = Vector2(100, 288)
	t2.one_shot = true
	t2.uses_to_fire = 2
	s.add_child(t2)
	await frames(2)
	await until(func() -> bool:
		hold_dir(1)
		return t2.travelling, 300)
	hold_dir(0)
	eq(t2.state, TrapBase.State.BEFORE, "uses_to_fire 2: the first use does not fire")
	s.restart()
	await seconds(1.0)
	check(s.player.is_active() and s.player.sprite.visible, "restart during travel: Nib is back, no stale reform")
	near(s.player.global_position.x, 150, 1.0, "at the spawn, not at the exit")
	check(not t2.is_hidden and t2.use_count == 0, "tile restored")
	await _contract(s, tp, 0.1, "teleporter")


## Level 008 engine needs: a step that waits for another trap's signal (008·5 hunter), chains on
## the Nth use of a tile (008·4 chunks), and a reform that never lands inside terrain (008·2).
func test_teleporter_signal_step_and_fire_count() -> void:
	var src := Teleporter.new()
	src.name = "Src"
	src.tile_rect = Rect2(300, 282, 48, 6)
	src.exit_feet = Vector2(150, 288)
	var hunter := Teleporter.new()
	hunter.name = "Hunter"
	hunter.tile_rect = Rect2(900, 200, 48, 6)
	hunter.exit_feet = Vector2(900, 900)
	hunter.steps = [{"on": "signal", "source": NodePath("../Src"), "to": Vector2(-100, 0), "time": 0.1},
		{"on": "signal", "source": NodePath("../Src"), "hide": true, "time": 0.01}]
	hunter.fire_with = NodePath("../Src")
	hunter.fire_signal = &"used"
	var second := HiddenSpikes.new()
	second.name = "Second"
	second.spikes_pos = Vector2(1100, 273)
	second.count = 1
	second.tall = true
	second.up_time = -1.0
	second.fire_with = NodePath("../Src")
	second.fire_signal = &"used"
	second.fire_count = 2
	var s := await _stage([src, hunter, second], FLOOR, Vector2(150, 288))
	await wait_grounded(s.player)
	src.used.emit(src, 1)
	await frames(2)
	eq(hunter.state, TrapBase.State.TRIGGERED, "fire_with on a two-argument signal (used) fires")
	near(hunter.current_tile().position.x, 900, 0.5, "the signal step waits: the use that fired it does not count")
	eq(second.state, TrapBase.State.BEFORE, "fire_count 2: the first use does not fire")
	src.used.emit(src, 2)
	await seconds(0.2)
	near(hunter.current_tile().position.x, 800, 0.5, "the next signal moves the hunter")
	check(second.state != TrapBase.State.BEFORE, "fire_count 2: the second use fires", second.state)
	src.used.emit(src, 3)
	await seconds(0.1)
	check(hunter.is_hidden, "the third signal runs the hide step")
	s.reset_stage()
	await frames(2)
	eq(second.state, TrapBase.State.BEFORE, "reset clears the count")
	src.used.emit(src, 1)
	await frames(2)
	eq(second.state, TrapBase.State.BEFORE, "after a reset the count starts again")
	near(hunter.current_tile().position.x, 900, 0.5, "and the hunter is home, waiting again")


func test_teleporter_reform_never_inside_terrain() -> void:
	var tp := Teleporter.new()
	tp.tile_rect = Rect2(300, 282, 48, 6)
	tp.exit_feet = Vector2(610, 288)            # inside the wall x 600–672
	var solids: Array[Rect2] = [Rect2(0, 288, 1296, 96), Rect2(600, 0, 72, 288)]
	var s := await _stage([tp], solids, Vector2(200, 288))
	await wait_grounded(s.player)
	await until(func() -> bool:
		hold_dir(1)
		return tp.travelling, 120)
	hold_dir(0)
	await until(func() -> bool: return s.player.is_active(), 120)
	var x := s.player.global_position.x - s.global_position.x
	check(x <= 600 - 12 + 0.5 or x >= 672 + 12 - 0.5, "Nib reforms beside the wall, not in it", x)
	check(absf(x - 610) <= 96.0, "and near the exit", x)


func test_validator_follows_teleport_tiles() -> void:
	var tp := Teleporter.new()
	tp.tile_rect = Rect2(300, 282, 48, 6)
	tp.exit_feet = Vector2(1000, 100)
	var solids: Array[Rect2] = [Rect2(0, 288, 400, 96), Rect2(900, 288, 300, 96)]
	var s := await _stage([tp], solids, Vector2(100, 288))
	var g := StageGeometry.from_stage(s)
	check(g.reachable(Vector2(100, 288), Vector2(1100, 288), s.player.tuning), "a tile links two islands")
	tp.exit_feet = Vector2(1000, 900)
	var g2 := StageGeometry.from_stage(s)
	check(not g2.reachable(Vector2(100, 288), Vector2(1100, 288), s.player.tuning), "a tile into the void does not")


## ---- BodyDome (U8) -------------------------------------------------------------------------

## Look (2026-12-16): the reference stepped mound, on the 3 pt grid, inside the trigger rect; one look
## for every form; a ceiling dome is the same mound flipped. Visual only.
func test_body_dome_look_is_the_reference_mound() -> void:
	# Measured on the reference (OPPO, L9 S1 and a later L9 stage): 10 × 6 art px = 30 × 18 pt, a 10 × 1
	# foot, an 8 × 4 body and a 6 × 1 cap; the ceiling dome is the exact vertical flip. The size is fixed:
	# it never stretches to the trigger rect, whatever that rect is.
	var V := BodyDome._DomeVisual
	eq(V.SIZE, Vector2(30, 18), "the reference size")
	for r in [Rect2(153, 510, 30, 18), Rect2(144, 504, 48, 24), Rect2(504, 372, 96, 48), Rect2(1020, 564, 24, 12)]:
		for hanging in [false, true]:
			var v: Rect2 = V.visual_rect(r, hanging)
			var tag := "%s %s" % [r, "hangs" if hanging else "stands"]
			eq(v.size, Vector2(30, 18), "fixed 30 × 18, not stretched " + tag)
			near(v.get_center().x, r.get_center().x, 0.01, "centred on the trigger " + tag)
			if hanging:
				eq(v.position.y, r.position.y, "foot against the ceiling side " + tag)
			else:
				eq(v.end.y, r.end.y, "foot on the floor side " + tag)
			var ts: Array[Rect2] = V.tiers(v)
			eq(ts.size(), 3, "three tiers " + tag)
			eq([ts[0].size, ts[1].size, ts[2].size], [Vector2(18, 3), Vector2(24, 12), Vector2(30, 3)],
				"cap 6 × 1, body 8 × 4, foot 10 × 1 art px " + tag)
			eq(ts[0].merge(ts[1]).merge(ts[2]), v, "the tiers make the 30 × 18 box " + tag)
			for q in ts:
				near(q.get_center().x, v.get_center().x, 0.01, "tier centred " + tag)
	var up := BodyDome.new()
	up.dome_rect = Rect2(300, 264, 48, 24)
	var hung := BodyDome.new()
	hung.dome_rect = Rect2(600, 120, 96, 48)
	var sl: Array[Rect2] = [Rect2(0, 288, 1296, 96), Rect2(552, 0, 192, 120)]
	var s := await _stage([up, hung], sl, Vector2(63, 288))
	await frames(3)
	check(not up.get_node("Look").hang, "a dome on a floor stands up")
	check(hung.get_node("Look").hang, "a dome under a ceiling hangs")
	s.queue_free()


## Every Level 009 dome: the trigger is the visible 30 × 18 mound (no early change), its foot rests on
## terrain (floor below, or ceiling above when it hangs).
func test_body_dome_level_009_trigger_is_the_mound() -> void:
	var def := WorldRegistry.level_def(9)
	for sd in def.stages:
		var tag := "009·%d" % sd.index
		var st: Stage = (load(sd.scene) as PackedScene).instantiate()
		world.add_child(st)
		await frames(4)
		for d in st.find_children("*", "BodyDome", true, false):
			var look = d.get_node("Look")
			eq(d.dome_rect.size, Vector2(30, 18), "%s %s trigger is 30 × 18" % [tag, d.name])
			eq(BodyDome._DomeVisual.visual_rect(d.dome_rect, look.hang), d.dome_rect,
				"%s %s trigger == visual" % [tag, d.name])
			var foot_y: float = d.dome_rect.position.y - 1.0 if look.hang else d.dome_rect.end.y + 1.0
			check(look._solid_at(Vector2(d.dome_rect.get_center().x, foot_y)), "%s %s foot rests on terrain" % [tag, d.name])
		st.queue_free()
		await frames(2)


## 009·2 (owner review 2026-12-16): the take-off edge stays sunk below the room until R reverts Nib, so the
## far dome cannot be skipped (tiny hop) and Nib cannot run on after touching it (no back-off, no wave).
func test_009_2_takeoff_rises_only_with_the_revert() -> void:
	var sd: StageDef = WorldRegistry.level_def(9).stages[1]
	var st: Stage = (load(sd.scene) as PackedScene).instantiate()
	world.add_child(st)
	await frames(4)
	var tk: CollapseWave = st.find_child("Takeoff", true, false)
	var r: BodyDome = st.find_child("R", true, false)
	check(tk != null and r != null, "Takeoff and R exist")
	eq(tk.body.position.y, 192.0, "the take-off edge starts sunk below the room")
	r.form_applied.emit(r, r.form)
	await seconds(0.4)
	eq(tk.body.position.y, 192.0, "R's form alone does not raise it")
	r.form_reverted.emit(r)
	await seconds(0.45)
	eq(tk.body.position.y, 0.0, "R's revert raises it into place")
	st.queue_free()
	await frames(2)


## Nib standing 1 pt beside the mound's foot is not changed; touching it is.
func test_body_dome_changes_nib_only_on_contact() -> void:
	var d := BodyDome.new()
	d.dome_rect = Rect2(300, 270, 30, 18)
	d.form = BodyDome.Form.TINY
	d.delay = 0.0
	var s := await _stage([d], FLOOR, Vector2(200, 288))
	var half: float = s.player.tuning.collider_size.x / 2.0
	s.player.global_position.x = 300.0 - half - 1.0
	await wait_grounded(s.player)
	await frames(10)
	eq(d.state, TrapBase.State.BEFORE, "1 pt from the foot: no change")
	eq(s.player.body_scale, Vector2.ONE, "1 pt from the foot: normal body")
	s.player.global_position.x += 2.0
	await frames(4)
	check(d.state != TrapBase.State.BEFORE, "touching the foot fires the dome", d.state)
	s.player.die(&"test")
	s.queue_free()


func test_body_dome_level_009_orientation() -> void:
	var hanging := {"009·1": ["Shrink"], "009·2": ["Shrink"], "009·5": ["Flat"]}
	var def := WorldRegistry.level_def(9)
	for sd in def.stages:
		var tag := "009·%d" % sd.index
		var st: Stage = (load(sd.scene) as PackedScene).instantiate()
		world.add_child(st)
		await frames(4)
		var n := 0
		for d in st.find_children("*", "BodyDome", true, false):
			n += 1
			var want: bool = d.name in hanging.get(tag, [])
			eq(d.get_node("Look").hang, want, "%s %s %s" % [tag, d.name, "hangs" if want else "stands"])
		check(n > 0, tag + ": has domes")
		st.queue_free()
		await frames(2)


func test_body_dome_grows_gradually_after_the_delay() -> void:
	var d := BodyDome.new()
	d.dome_rect = Rect2(300, 240, 48, 48)
	d.form = BodyDome.Form.TALL
	d.delay = 0.6
	d.grow_time = 0.5
	var s := await _stage([d], FLOOR, Vector2(200, 288))
	await wait_grounded(s.player)
	await until(func() -> bool:
		hold_dir(1)
		return d.state != TrapBase.State.BEFORE, 120)
	hold_dir(0)
	await seconds(0.4)
	eq(s.player.body_scale, Vector2.ONE, "no change before the delay")
	await seconds(0.5)
	check(s.player.body_scale.y > 1.05 and s.player.body_scale.y < 1.95, "growth is gradual", s.player.body_scale)
	await seconds(0.4)
	eq(s.player.body_scale, Vector2(1, 2), "tall form complete")
	near(s.player.feet_rect().size.y, s.player.tuning.collider_size.y * 2.0, 0.01, "collider follows the form")
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active(), 240)
	eq(s.player.body_scale, Vector2.ONE, "death resets the form")
	eq(s.player.form_run, 1.0, "and the multipliers")


func test_body_dome_wide_bridges_a_pit_and_growth_stops_at_solids() -> void:
	var solids: Array[Rect2] = [Rect2(0, 288, 500, 96), Rect2(620, 288, 676, 96), Rect2(0, 0, 24, 384), Rect2(1100, 0, 24, 288)]
	var d := BodyDome.new()
	d.dome_rect = Rect2(200, 240, 48, 48)
	d.form = BodyDome.Form.WIDE
	d.delay = 0.1
	d.grow_time = 0.9
	var s := await _stage([d], solids, Vector2(150, 288))
	await wait_grounded(s.player)
	await until(func() -> bool:
		hold_dir(1)
		return d.applied_count > 0 or not s.player.is_active(), 300)
	near(s.player.body_scale.x, 9.0, 0.01, "wide ×9")
	var ok := await run_to(s.player, 900, 400)
	hold_dir(0)
	check(ok, "wide Nib walks over a 120 pt pit")
	near(s.player.global_position.y, 288, 1.0, "feet never dipped")
	# Very wide is clamped by the walls instead of overlapping them.
	var d2 := BodyDome.new()
	d2.dome_rect = Rect2(860, 240, 48, 48)
	d2.form = BodyDome.Form.VERY_WIDE
	d2.delay = 0.0
	d2.grow_time = 0.5
	s.add_child(d2)
	await frames(2)
	d2.fire(s.player)
	await seconds(0.8)
	var fr := s.player.feet_rect()
	check(fr.size.x < 960.0 * 0.5, "growth stopped by the wall (×40 would be 960 pt)", fr.size.x)
	check(fr.end.x <= 1100.5, "the body never overlaps the wall", fr.end.x)
	check(s.player.is_active(), "and never kills by itself")


func test_body_dome_timed_revert_and_physics_untouched() -> void:
	var d := BodyDome.new()
	d.dome_rect = Rect2(300, 240, 48, 48)
	d.form = BodyDome.Form.TINY
	d.delay = 0.0
	d.grow_time = 0.2
	d.revert_after = 1.3
	var s := await _stage([d], FLOOR, Vector2(200, 288))
	var base: PlayerTuning = load("res://player/player_tuning_ps2.tres")
	await wait_grounded(s.player)
	d.fire(s.player)
	await seconds(0.3)
	eq(s.player.body_scale, Vector2(0.5, 0.25), "tiny form")
	await seconds(1.0)
	eq(d.reverted_count, 0, "not reverted before its time")
	await seconds(0.6)
	eq(d.reverted_count, 1, "reverted after revert_after (no cue from the engine)")
	eq(s.player.body_scale, Vector2.ONE, "normal again")
	eq(s.player.tuning.jump_velocity, base.jump_velocity, "global jump untouched")
	eq(s.player.tuning.run_speed, base.run_speed, "global run untouched")
	eq(s.player.tuning.gravity, base.gravity, "global gravity untouched")
	await _contract(s, d, 0.1, "body_dome")


func test_body_dome_crush_and_revert_time() -> void:
	# crush: growth a solid stops kills (009·1 R2 / R4); without it the body just stops growing.
	var solids: Array[Rect2] = [Rect2(0, 288, 1296, 96), Rect2(280, 0, 120, 228)]
	var d := BodyDome.new()
	d.dome_rect = Rect2(316, 264, 48, 24)
	d.form = BodyDome.Form.TALL
	d.delay = 0.0
	d.grow_time = 0.3
	d.crush = true
	var s := await _stage([d], solids, Vector2(340, 288))
	await wait_grounded(s.player)
	d.fire(s.player)
	await until(func() -> bool: return not s.player.is_active(), 60)
	check(not s.player.is_active(), "growing into the block above kills with crush")
	# revert_time: the revert has its own duration (009·4: held, then a 1.2 s shrink).
	var d2 := BodyDome.new()
	d2.dome_rect = Rect2(600, 240, 48, 48)
	d2.form = BodyDome.Form.WIDE
	d2.delay = 0.0
	d2.grow_time = 0.1
	d2.revert_after = 0.2
	d2.revert_time = 1.0
	var s2 := await _stage([d2], FLOOR, Vector2(500, 288))
	await wait_grounded(s2.player)
	d2.fire(s2.player)
	await seconds(0.6)
	check(s2.player.body_scale.x > 2.0 and s2.player.body_scale.x < 8.5, "still shrinking 0.3 s into a 1.0 s revert", s2.player.body_scale)
	await seconds(0.9)
	eq(s2.player.body_scale, Vector2.ONE, "normal after revert_time")
	check(s2.player.is_active(), "the revert never kills")


func test_hidden_wall_spikes_wait_inside_the_wall() -> void:
	var h := HiddenSpikes.new()
	h.spikes_pos = Vector2(48, 240)
	h.count = 2
	h.wall_dir = 1
	h.up_time = -1.0
	var solids: Array[Rect2] = [Rect2(0, 288, 1296, 96), Rect2(0, 0, 48, 288)]
	var s := await _stage([h], solids, Vector2(200, 288))
	eq(h.holder.position, Vector2(-12 - HiddenSpikes.WALL_HIDE_MARGIN, 0), "lowered inside the left wall (tips 2 pt clear of the face)")
	check(not h.hazard.active, "harmless while hidden")
	h.fire(null)
	await seconds(0.2)
	eq(h.holder.position, Vector2.ZERO, "out of the wall when fired")
	check(h.hazard.active and h.hazard.rect.size.y > h.hazard.rect.size.x, "a vertical hazard column")
	s.reset_stage()
	await frames(2)
	eq(h.holder.position, Vector2(-12 - HiddenSpikes.WALL_HIDE_MARGIN, 0), "back inside after reset")


func test_collapse_wave_rises_with_another_trap_then_drops() -> void:
	var src := HiddenSpikes.new()
	src.name = "Src"
	src.spikes_pos = Vector2(900, 273)
	src.count = 1
	var w := CollapseWave.new()
	w.name = "Wave"
	w.strip_rect = Rect2(300, 288, 192, 24)
	w.tile_width = 48.0
	w.interval = 0.1
	w.rise_with = NodePath("../Src")
	w.rise_from = 96.0
	w.rise_time = 0.2
	var s := await _stage([src, w], [Rect2(0, 288, 300, 96)], Vector2(100, 288))
	await frames(2)
	eq(w.body.position.y, 96.0, "the strip waits 96 pt low")
	src.fire(null)
	await seconds(0.35)
	eq(w.body.position.y, 0.0, "risen when the source fires")
	w.fire(null)
	await seconds(0.6)
	eq(w.dropped, 4, "then the wave takes every tile")
	s.reset_stage()
	await frames(2)
	eq(w.body.position.y, 96.0, "reset puts it low again")
	eq(w.after_rects().size(), 1, "validator sees where it rises to")


func test_validator_spring_launch_and_body_reach() -> void:
	# A custom-launch spring reaches a ledge 240 pt up that the default spring could not; a wide
	# dome's reach_rects bridge a gap for the static estimate.
	var sp := SpringTrap.new()
	sp.pad_pos = Vector2(400, 594)
	sp.launch = -1147.0
	var d := BodyDome.new()
	d.dome_rect = Rect2(700, 552, 48, 24)
	d.form = BodyDome.Form.WIDE
	d.reach_rects = [Rect2(412, 576, 188, 1)]
	var solids: Array[Rect2] = [Rect2(600, 576, 696, 144), Rect2(388, 594, 24, 126), Rect2(200, 336, 120, 384)]
	var s := await _stage([sp, d], solids, Vector2(900, 576))
	var g := StageGeometry.from_stage(s)
	check(g.reachable(Vector2(900, 576), Vector2(260, 336), s.player.tuning), "spring launch + wide reach make the ledge reachable")
	d.reach_rects = []
	var g2 := StageGeometry.from_stage(s)
	check(not g2.reachable(Vector2(900, 576), Vector2(260, 336), s.player.tuning), "without the reach rect the stems are out of reach")


## ---- Level 010 extensions --------------------------------------------------------------------

func test_moving_block_stand_time_sinks_only_after_an_unbroken_stand() -> void:
	# 010·2 A1: standing on a pad 1.0 s without a break sinks it; leaving (a jump) resets the timer.
	var b := _block(Rect2(300, 264, 96, 24), [])
	b.stand_time = 1.0
	b.switch_steps = [{"to": Vector2(0, 24), "time": 0.2, "hide": true}] as Array[Dictionary]
	var s := await _stage([b], FLOOR, Vector2(348, 264))
	await wait_grounded(s.player)
	await seconds(0.6)
	check(not b.is_switched and b.stood > 0.5, "0.6 s on the pad: still up, timer running", b.stood)
	press("jump")
	await frames(4)
	release("jump")
	await wait_grounded(s.player)
	await frames(2)
	check(b.stood < 0.2, "a jump off the pad resets the timer", b.stood)
	await seconds(0.6)
	check(not b.is_switched, "0.6 s after the landing: still up (the earlier stand does not count)")
	await seconds(0.6)
	check(b.is_switched, "1.0 s without a break: the pad switches (sinks)")
	await seconds(0.4)
	check(b._hidden, "sunk and gone")
	s.restart()
	await frames(3)
	check(not b.is_switched and not b._hidden and b.stood < 0.1, "restart: up again, timer cleared", b.stood)


func test_moving_exit_per_hop_arc_time_and_open_slide() -> void:
	# 010·1 R4 (a dip under the floor), 010·3 R2 (an open slide Nib can catch).
	var me := MovingExit.new()
	me.anchors = [Vector2(300, 288), Vector2(600, 288), Vector2(150, 288)] as Array[Vector2]
	me.triggers = [] as Array[Rect2]
	me.hop_arcs = [0.0, -200.0] as Array[float]
	me.hop_times = [0.5, 0.3] as Array[float]
	me.hop_open = [true] as Array[bool]
	var s := await _stage([me], FLOOR, Vector2(1100, 288))
	me.fire(null)
	await seconds(0.25)
	check(me.hopping and me.door.enabled, "an open slide stays enterable while it moves")
	near(me.door.position.y, 288.0, 0.5, "arc 0: a flat slide")
	check(me.door.position.x > 360.0 and me.door.position.x < 540.0, "half-way along", me.door.position.x)
	await seconds(0.35)
	near(me.door.position.x, 600.0, 0.5, "hop 0 took its own time (0.5 s)")
	me._on_trigger(null)
	await seconds(0.15)
	check(not me.door.enabled, "a hop without hop_open is closed")
	check(me.door.position.y > 330.0, "a negative arc dips under the floor", me.door.position.y)
	await seconds(0.25)
	near(me.door.position.x, 150.0, 0.5, "hop 1 done in 0.3 s")
	check(me.door.enabled, "open again at its anchor")
	s.restart()
	await frames(3)
	near(me.door.position.x, 300.0, 0.5, "restart: back at anchor 0")


func test_validator_open_slide_puppet_and_decoy_door() -> void:
	var me := MovingExit.new()
	me.anchors = [Vector2(600, 288), Vector2(1104, 288)] as Array[Vector2]
	me.triggers = [] as Array[Rect2]
	me.hop_open = [true] as Array[bool]
	var s := await _stage([me], FLOOR, Vector2(100, 288))
	eq(StageGeometry.from_stage(s).exits, [Vector2(600, 288)] as Array[Vector2], "an open last slide is caught where it starts")
	me.hop_open = [] as Array[bool]
	eq(StageGeometry.from_stage(s).exits, [Vector2(1104, 288)] as Array[Vector2], "a closed hop: the final anchor")
	var pd := PuppetDoor.new()
	pd.door_feet = Vector2(900, 288)
	var s2 := await _stage([pd], FLOOR, Vector2(100, 288))
	var g2 := StageGeometry.from_stage(s2)
	check(g2.exits.is_empty() and g2.puppet_exits.size() == 1 and g2.puppet_exits[0] == Vector2(900, 288), "a puppet door is an exit without a route check", g2.puppet_exits)
	var sp := SpringTrap.new()
	sp.look = SpringTrap.Look.DOOR
	sp.pad_pos = Vector2(400, 288)
	var rs := sp.spring_rects()
	check(rs.size() == 1 and rs[0].size == SpringTrap.DOOR_SIZE, "a decoy door is a spring for the static estimate", rs)


## ---- PuppetDoor -----------------------------------------------------------------------------

func test_puppet_door_copies_input_and_can_be_entered() -> void:
	var pd := PuppetDoor.new()
	pd.door_feet = Vector2(900, 288)
	var s := await _stage([pd], FLOOR, Vector2(200, 288))
	var cleared := [false]
	s.cleared.connect(func(_s: Stage) -> void: cleared[0] = true)
	await wait_grounded(s.player)
	await frames(3)
	eq(pd.state, TrapBase.State.BEFORE, "start_active: BEFORE until the first input (clean reset)")
	var dx0 := pd.feet().x
	var px0 := s.player.global_position.x
	hold_dir(-1)
	await seconds(0.5)
	hold_dir(0)
	eq(pd.state, TrapBase.State.TRIGGERED, "start_active: the first input fires it")
	near(pd.feet().x - dx0, s.player.global_position.x - px0, 2.0, "the door moves with Nib, same speed")
	press("jump")
	await frames(3)
	check(pd.body.velocity.y < -100.0, "jump makes the door jump", pd.body.velocity.y)
	release("jump")
	await seconds(1.0)
	# Walk Nib into the door: both move right at the same speed, so hold right against a wall.
	var solids_ok := s.exits().size() == 1
	check(solids_ok, "the puppet's door is a stage exit")
	s.player.global_position = pd.feet() + Vector2(-40, 0)
	await wait_grounded(s.player)
	pd.mirror_x = true             # mirror: the door walks toward Nib
	await until(func() -> bool:
		hold_dir(1 if s.player.is_active() else 0)
		return cleared[0] or s.player.state == Player.State.DEAD, 300)
	hold_dir(0)
	check(cleared[0], "Nib enters the puppet door: stage cleared")


func test_puppet_door_hazard_and_fall_kill_the_run() -> void:
	var pd := PuppetDoor.new()
	pd.door_feet = Vector2(900, 288)
	var hz := Hazard.new()
	hz.rect = Rect2(960, 270, 24, 18)
	var solids: Array[Rect2] = [Rect2(0, 288, 1100, 96)]
	var s := await _stage([pd, hz], solids, Vector2(200, 288))
	var causes: Array = []
	s.player.died.connect(func(c: StringName) -> void: causes.append(c))
	await wait_grounded(s.player)
	await until(func() -> bool:
		hold_dir(1)
		return causes.size() > 0, 200)
	hold_dir(0)
	eq(causes, [&"door"], "the door touching spikes kills Nib (cause door)")
	eq(pd.broken_count, 1, "broken once")
	await until(func() -> bool: return s.player.is_active(), 240)
	check(pd.body.visible and pd.door.enabled, "the door is back after the respawn")
	near(pd.feet().x, 900, 0.5, "at its start")
	# Fall: no hazard on the left; the floor ends at x 0 for the door only if it walks off the right.
	hz.active = false
	causes.clear()
	await until(func() -> bool:
		hold_dir(1)
		return causes.size() > 0, 400)
	hold_dir(0)
	eq(causes, [&"door"], "a door that falls off the world kills Nib too")
	await _contract(s, pd, 0.1, "puppet_door")


func test_puppet_door_marks_chain_other_traps() -> void:
	# 010·5: traps follow the door's place (a mark it crosses), in the order of the crossings.
	var pd := PuppetDoor.new()
	pd.name = "Door"
	pd.door_feet = Vector2(900, 288)
	pd.marks = [800.0, 600.0] as Array[float]
	var first := _block(Rect2(200, 100, 48, 24), [{"to": Vector2(0, -20), "time": 0.2}])
	first.name = "First"
	first.fire_with = NodePath("../Door")
	first.fire_signal = &"passed"
	var second := _block(Rect2(300, 100, 48, 24), [{"to": Vector2(0, -20), "time": 0.2}])
	second.name = "Second"
	second.fire_with = NodePath("../Door")
	second.fire_signal = &"passed"
	second.fire_count = 2
	var s := await _stage([pd, first, second], FLOOR, Vector2(1100, 288))
	var hits: Array = []
	pd.passed.connect(func(_t: PuppetDoor, i: int) -> void: hits.append(i))
	await wait_grounded(s.player)
	await until(func() -> bool:
		hold_dir(-1)
		return pd.feet().x < 780.0, 120)
	hold_dir(0)
	eq(hits, [0], "the first mark is passed once")
	check(first.state != TrapBase.State.BEFORE and second.state == TrapBase.State.BEFORE, "fire_count 1 fires on the first crossing; 2 waits")
	await until(func() -> bool:
		hold_dir(-1)
		return pd.feet().x < 580.0, 120)
	hold_dir(0)
	eq(hits, [0, 1], "the second mark")
	check(second.state != TrapBase.State.BEFORE, "fire_count 2 fires on the second crossing")
	s.restart()
	await frames(3)
	hits.clear()
	await until(func() -> bool:
		hold_dir(-1)
		return pd.feet().x < 780.0, 120)
	hold_dir(0)
	eq(hits, [0], "restart re-arms the marks")


## ---- Catalogue -------------------------------------------------------------------------------

func test_catalog_registers_the_batch2_components() -> void:
	for id in [&"first_input", &"spring_trap", &"teleporter", &"body_dome", &"puppet_door"]:
		check(TrapCatalog.has(id), "catalogue has %s" % id)
		var sc: Script = load(TrapCatalog.entry(id)["script"])
		check(sc != null, "%s script loads" % id)
		var t: TrapBase = sc.new()
		eq(TrapCatalog.id_of(t), id, "%s: id_of before _ready" % id)
		t.free()
