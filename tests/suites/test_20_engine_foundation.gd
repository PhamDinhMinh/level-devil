extends TestSuite
## Phase 4.1 batch 1 engine foundation: Moving Solid Block (rise, slide, sink, push, carry,
## crush, sequence with hold zones), Hidden Platform, Pickup and Control Rules. Every feature is
## checked with a real-input player where it matters, plus the shared contract: reset state,
## collision restored, pause / resume, death and restart, scene transition, memory (bounded
## nodes and tweens), and global player physics untouched.

const FLOOR: Array[Rect2] = [Rect2(0, 288, 840, 96)]


func _stage_with(trap: TrapBase, solids: Array[Rect2] = FLOOR, spawn := Vector2(63, 288)) -> Stage:
	var s := await flat_stage(solids, spawn, 600.0)
	s.add_child(trap)
	await frames(3)
	return s


func _conn(t: TrapBase) -> Array:
	var out: Array = [t.triggered.get_connections().size()]
	for z in t._zones():
		out.append(z.player_entered.get_connections().size())
	return out


## Shared contract: fire, reset mid-effect, no stale callbacks, zones re-armed, no duplicate
## connections, bounded tweens and nodes over many cycles.
func _contract(s: Stage, t: TrapBase, mid: float, label: String) -> void:
	s.restart()
	await frames(3)
	var sig := _conn(t)
	eq(t.state, TrapBase.State.BEFORE, "%s starts BEFORE" % label)
	t.fire(null)
	check(t.state != TrapBase.State.BEFORE, "%s leaves BEFORE when fired" % label)
	await seconds(mid)
	s.reset_stage()
	eq(t.live_tween_count(), 0, "%s: reset kills every tween" % label)
	eq(t.state, TrapBase.State.BEFORE, "%s: BEFORE after reset" % label)
	await seconds(2.0)
	eq(t.state, TrapBase.State.BEFORE, "%s: no stale callback after reset" % label)
	for z in t._zones():
		check(z.armed, "%s: zone %s re-armed" % [label, z.name])
	for i in 10:
		s.reset_stage()
	await frames(2)
	eq(_conn(t), sig, "%s: no duplicate connections after 11 resets" % label)
	var nodes0 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var max_tw := 0
	for i in 150:
		t.fire(null)
		await frames(2)
		max_tw = maxi(max_tw, t._tweens.size())
		s.reset_stage()
		await frames(1)
	await frames(3)
	var nodes1 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	check(max_tw <= 40, "%s: tracked tweens bounded" % label, max_tw)
	check(absi(nodes1 - nodes0) <= 2, "%s: node count flat over 150 cycles" % label, "%d → %d" % [nodes0, nodes1])
	metric("%s_max_tracked_tweens" % label, max_tw)


func _block(rect: Rect2, steps: Array[Dictionary]) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = "Block"
	b.block_rect = rect
	b.steps = steps
	return b


## ---- Moving Solid Block --------------------------------------------------------------------

func test_block_slide_pushes_the_player() -> void:
	var b := _block(Rect2(240, 240, 48, 48), [{"to": Vector2(300, 0), "time": 1.2}])
	var s := await _stage_with(b, FLOOR, Vector2(330, 288))
	await wait_grounded(s.player)
	b.fire(null)
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 200)
	check(s.player.is_active(), "a pushed player is not killed in open space")
	check(s.player.feet_rect().position.x >= b.current_rect().end.x - 0.5, "the player was pushed ahead of the block", s.player.global_position.x)
	near(b.current_rect().position.x, 540, 0.5, "block parked at its target")


func test_block_crushes_against_a_wall() -> void:
	var solids: Array[Rect2] = [Rect2(0, 288, 840, 96), Rect2(480, 0, 24, 288)]
	var b := _block(Rect2(240, 240, 48, 48), [{"to": Vector2(240, 0), "time": 1.0}])
	var s := await _stage_with(b, solids, Vector2(440, 288))
	var causes: Array = []
	s.player.died.connect(func(c: StringName) -> void: causes.append(c))
	await wait_grounded(s.player)
	b.fire(null)
	await until(func() -> bool: return causes.size() > 0, 120)
	eq(causes, [&"crush"], "push into a wall kills with cause crush")
	eq(b.crushed_count, 1, "crush counted once")


func test_block_without_crush_stops_pushing() -> void:
	var solids: Array[Rect2] = [Rect2(0, 288, 840, 96), Rect2(480, 0, 24, 288)]
	var b := _block(Rect2(240, 240, 48, 48), [{"to": Vector2(240, 0), "time": 1.0}])
	b.crush = false
	var s := await _stage_with(b, solids, Vector2(440, 288))
	await wait_grounded(s.player)
	b.fire(null)
	await seconds(1.3)
	check(s.player.is_active(), "crush off: the player survives")


func test_block_carries_a_rider_and_a_wall_stops_the_rider() -> void:
	var b := _block(Rect2(120, 216, 72, 24), [{"to": Vector2(240, 0), "time": 1.2}])
	var s := await _stage_with(b, FLOOR, Vector2(156, 216))
	await wait_grounded(s.player)
	var x0 := s.player.global_position.x
	b.fire(null)
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 200)
	await frames(2)
	near(s.player.global_position.x, x0 + 240, 3.0, "rider carried the full distance")
	near(s.player.global_position.y, 216, 1.0, "rider still on top")
	# A low wall in the path scrapes the rider off instead of crushing.
	var solids: Array[Rect2] = [Rect2(0, 288, 840, 96), Rect2(360, 120, 24, 70)]
	var b2 := _block(Rect2(120, 216, 72, 24), [{"to": Vector2(360, 0), "time": 1.4}])
	var s2 := await _stage_with(b2, solids, Vector2(156, 216))
	await wait_grounded(s2.player)
	b2.fire(null)
	await seconds(1.6)
	check(s2.player.is_active(), "a ledge scrapes the rider off, no crush")
	check(s2.player.global_position.x < 362, "rider stopped at the ledge", s2.player.global_position.x)


func test_block_rise_from_hidden_and_sink_away() -> void:
	var b := _block(Rect2(300, 288, 48, 48), [
		{"to": Vector2(0, -48), "time": 0.2, "shake": 0.2},
		{"to": Vector2(0, 0), "time": 0.3, "wait": 2.5, "hide": true}])
	b.start_hidden = true
	var s := await _stage_with(b)
	check(not b.body.visible and b.shape.disabled, "hidden before it rises")
	eq(b.solid_rects().size(), 0, "a hidden block reports no BEFORE solid to validators")
	b.fire(null)
	await seconds(0.1)
	eq(b.offset, Vector2.ZERO, "shake telegraph runs before the move")
	await seconds(0.4)
	check(b.body.visible and not b.shape.disabled, "visible and solid once risen")
	await run_to(s.player, 330, 120)
	check(s.player.global_position.x < 300, "the risen pillar blocks the walk", s.player.global_position.x)
	hold_dir(0)
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 200)
	check(not b.body.visible and b.shape.disabled, "sinks away and is gone")
	await run_to(s.player, 380, 120)
	check(s.player.global_position.x >= 380, "path open after it sank")


func test_block_rising_under_the_player_lifts_then_crushes_on_a_ceiling() -> void:
	var b := _block(Rect2(288, 288, 48, 48), [{"to": Vector2(0, -60), "time": 0.5}])
	b.start_hidden = true
	var s := await _stage_with(b, FLOOR, Vector2(312, 288))
	await wait_grounded(s.player)
	b.fire(null)
	await seconds(0.7)
	check(s.player.is_active(), "lifted by the rising block")
	near(s.player.global_position.y, 228, 1.5, "standing on the risen block")
	var solids: Array[Rect2] = [Rect2(0, 288, 840, 96), Rect2(240, 200, 144, 24)]
	var b2 := _block(Rect2(288, 288, 48, 48), [{"to": Vector2(0, -60), "time": 0.5}])
	b2.start_hidden = true
	var s2 := await _stage_with(b2, solids, Vector2(312, 288))
	var causes: Array = []
	s2.player.died.connect(func(c: StringName) -> void: causes.append(c))
	await wait_grounded(s2.player)
	b2.fire(null)
	await seconds(0.7)
	eq(causes, [&"crush"], "rising into a ceiling with the player on top crushes")


func test_block_sequence_waits_for_a_hold_zone() -> void:
	var b := _block(Rect2(480, 240, 48, 48), [
		{"to": Vector2(-48, 0), "time": 0.2},
		{"hold": 0, "to": Vector2(120, 0), "time": 0.3}])
	b.hold_triggers = [Rect2(200, 150, 24, 138)]
	var s := await _stage_with(b)
	b.fire(null)
	await seconds(1.0)
	eq(b.offset, Vector2(-48, 0), "first step done, second waits for its hold zone")
	eq(b.state, TrapBase.State.TRIGGERED, "still TRIGGERED while holding")
	await run_to(s.player, 230)
	hold_dir(0)
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 120)
	eq(b.offset, Vector2(120, 0), "hold zone released the second step")
	s.reset_stage()
	await frames(3)
	b.fire(null)
	await seconds(0.6)
	eq(b.offset, Vector2(-48, 0), "hold flags cleared by reset (waits again)")


func test_block_hold_zone_entered_early_does_not_wait() -> void:
	var b := _block(Rect2(600, 240, 48, 48), [
		{"to": Vector2(-24, 0), "time": 0.2},
		{"hold": 0, "to": Vector2(48, 0), "time": 0.2}])
	b.hold_triggers = [Rect2(100, 150, 24, 138)]
	var s := await _stage_with(b)
	await run_to(s.player, 130)
	hold_dir(0)
	b.fire(null)
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 120)
	eq(b.offset, Vector2(48, 0), "a hold zone entered before the step does not block it")


func test_block_loop_keeps_running_and_reset_stops_it() -> void:
	var b := _block(Rect2(500, 192, 48, 24), [{"to": Vector2(96, 0), "time": 0.3}, {"to": Vector2.ZERO, "time": 0.3}])
	b.loop = true
	var s := await _stage_with(b)
	b.fire(null)
	await seconds(2.0)
	eq(b.state, TrapBase.State.TRIGGERED, "a looping block never reaches AFTER")
	s.reset_stage()
	await seconds(1.0)
	eq(b.offset, Vector2.ZERO, "reset stops the loop")
	eq(b.live_tween_count(), 0, "no tween left running")


func test_block_pause_resume() -> void:
	var b := _block(Rect2(500, 192, 48, 24), [{"to": Vector2(200, 0), "time": 1.0}])
	var s := await _stage_with(b)
	s.process_mode = Node.PROCESS_MODE_PAUSABLE   # like LevelRunner.world_root
	b.fire(null)
	await seconds(0.3)
	get_tree().paused = true
	var held := b.offset
	await seconds(0.5)
	eq(b.offset, held, "paused: the block does not move")
	get_tree().paused = false
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 120)
	eq(b.offset, Vector2(200, 0), "resumed and finished")


func test_block_death_and_restart_restore_it() -> void:
	var b := _block(Rect2(300, 288, 48, 48), [{"to": Vector2(0, -48), "time": 0.2}])
	b.start_hidden = true
	var s := await _stage_with(b)
	b.fire(null)
	await seconds(0.5)
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active(), 120)
	eq(b.state, TrapBase.State.BEFORE, "death → respawn resets the block")
	check(b.shape.disabled and b.offset == Vector2.ZERO, "hidden and home after the respawn")
	b.fire(null)
	await seconds(0.5)
	s.restart()
	await frames(2)
	check(b.state == TrapBase.State.BEFORE and b.shape.disabled, "HUD restart resets it too")


func test_block_reset_contract() -> void:
	var b := _block(Rect2(500, 192, 48, 24), [{"to": Vector2(96, 0), "time": 0.5, "shake": 0.1}])
	b.trigger_rect = Rect2(700, 150, 24, 138)
	var s := await _stage_with(b)
	await _contract(s, b, 0.3, "moving_block")


## ---- Hidden Platform -----------------------------------------------------------------------

func _platform(rect: Rect2) -> HiddenPlatform:
	var h := HiddenPlatform.new()
	h.name = "Hidden"
	h.platform_rect = rect
	return h


func test_hidden_platform_reveals_on_contact() -> void:
	var solids: Array[Rect2] = [Rect2(0, 288, 192, 96)]
	var h := _platform(Rect2(192, 288, 96, 24))
	var s := await _stage_with(h, solids)
	check(not h.revealed and not h._vis.visible, "invisible at the start")
	await run_to(s.player, 240)
	hold_dir(0)
	await frames(10)
	check(s.player.is_active(), "an invisible platform still holds the player")
	check(h.revealed and h._vis.visible, "revealed once stood on")
	eq(h.contact_count, 1, "one contact counted")
	s.restart()
	await frames(2)
	check(not h.revealed, "hidden again after a reset (keep_revealed off)")
	GameplayPolicy.keep_revealed = true   # the feature itself, behind the R1.3 policy flag
	h.keep_revealed = true
	await run_to(s.player, 230)
	hold_dir(0)
	await frames(5)
	s.reset_stage()
	await frames(2)
	check(h.revealed, "keep_revealed: stays visible after a death")
	s.restart()
	await frames(2)
	check(not h.revealed and not h._vis.visible, "keep_revealed: an active Restart Stage hides it again")
	await run_to(s.player, 230)
	hold_dir(0)
	await frames(5)
	check(h.revealed, "keep_revealed: found again after the restart")
	h.reveal = HiddenPlatform.Reveal.ALWAYS
	s.restart()
	await frames(2)
	check(h.revealed, "reveal ALWAYS: still visible after a Restart Stage")


func test_hidden_platform_vanish_and_move() -> void:
	var solids: Array[Rect2] = [Rect2(0, 288, 192, 96)]
	var h := _platform(Rect2(192, 288, 120, 24))
	h.action = HiddenPlatform.Action.VANISH
	h.trigger_rect = Rect2(260, 150, 24, 138)
	h.wobble_time = 0.2
	var s := await _stage_with(h, solids)
	await run_to(s.player, 270)
	hold_dir(0)
	await until(func() -> bool: return h.state == TrapBase.State.AFTER, 120)
	check(h.shape.disabled, "vanished: not solid")
	await until(func() -> bool: return not s.player.is_active(), 120)
	check(not s.player.is_active(), "the player falls when it vanishes")
	var h2 := _platform(Rect2(400, 216, 48, 24))
	h2.action = HiddenPlatform.Action.MOVE
	h2.move_offset = Vector2(48, 0)
	var _s2 := await _stage_with(h2)
	h2.fire(null)
	await until(func() -> bool: return h2.state == TrapBase.State.AFTER, 60)
	near(h2.current_rect().position.x, 448, 0.5, "MOVE: dodged by its offset")


func test_hidden_platform_one_way() -> void:
	var h := _platform(Rect2(120, 230, 96, 12))
	h.one_way = true
	h.reveal = HiddenPlatform.Reveal.ALWAYS
	var s := await _stage_with(h, FLOOR, Vector2(160, 288))
	await wait_grounded(s.player)
	await jump(30)
	await until(func() -> bool: return s.player.is_on_floor() and s.player.velocity.y == 0.0, 120)
	near(s.player.global_position.y, 230, 1.0, "jumped up through a one-way hidden platform and landed on it")
	eq(h.floor_only_rects().size(), 1, "validators see it as floor-only")


func test_hidden_platform_reset_contract() -> void:
	var h := _platform(Rect2(400, 216, 48, 24))
	h.action = HiddenPlatform.Action.VANISH
	h.trigger_rect = Rect2(700, 150, 24, 138)
	var s := await _stage_with(h)
	await _contract(s, h, 0.15, "hidden_platform")
	check(not h.shape.disabled and h.body.visible, "hidden platform solid again after the contract")


## ---- Pickup ----------------------------------------------------------------------------------

func _pickup(at: Vector2) -> Pickup:
	var p := Pickup.new()
	p.name = "Pickup"
	p.pos = at
	return p


func test_pickup_collect_and_reset() -> void:
	var k := _pickup(Vector2(240, 270))
	var s := await _stage_with(k)
	var got: Array = []
	k.collected.connect(func(pk: Pickup) -> void: got.append(pk))
	await run_to(s.player, 300)
	hold_dir(0)
	eq(got.size(), 1, "walking through collects it once")
	check(k.is_collected and not k._dot.visible, "collected pickup is hidden")
	eq(s.pickups_collected(), 1, "Stage counts collected pickups")
	s.reset_stage()
	await frames(2)
	check(not k.is_collected and k._dot.visible, "back after a death by default")
	k.keep_collected = true
	await run_to(s.player, 200)
	await run_to(s.player, 300)
	hold_dir(0)
	s.reset_stage()
	await frames(2)
	check(k.is_collected and not k._dot.visible, "keep_collected: stays gone after a death")


func test_pickup_hazard_and_become_hazard() -> void:
	var k := _pickup(Vector2(240, 270))
	k.kind = Pickup.Kind.HAZARD
	var s := await _stage_with(k)
	await run_to(s.player, 300, 200)
	check(not s.player.is_active(), "a HAZARD pickup kills on touch")
	var k2 := _pickup(Vector2(300, 270))
	k2.on_fire = Pickup.OnFire.BECOME_HAZARD
	k2.trigger_rect = Rect2(150, 150, 24, 138)
	var s2 := await _stage_with(k2)
	await run_to(s2.player, 160)
	await frames(2)
	eq(k2.current_kind, Pickup.Kind.HAZARD, "trigger changes its meaning to HAZARD")
	await run_to(s2.player, 340, 200)
	check(not s2.player.is_active(), "the changed pickup now kills")
	eq(k2.collect_count, 0, "a hazard is never collected")
	s2.reset_stage()
	await frames(2)
	eq(k2.current_kind, Pickup.Kind.COLLECT, "reset restores its BEFORE meaning")


func test_pickup_drift_wraps_and_move() -> void:
	var k := _pickup(Vector2(800, 100))
	k.on_fire = Pickup.OnFire.DRIFT
	k.drift_velocity = Vector2(120, 0)
	k.wrap_rect = Rect2(0, 0, 840, 384)
	var s := await _stage_with(k)
	k.fire(null)
	await seconds(0.5)
	check(k.current_pos().x < 100, "drifted off the right edge and wrapped to the left", k.current_pos().x)
	s.reset_stage()
	await frames(2)
	eq(k.current_pos(), Vector2(800, 100), "reset puts it home and stops the drift")
	await seconds(0.3)
	eq(k.current_pos(), Vector2(800, 100), "no drift after reset")
	var k2 := _pickup(Vector2(500, 200))
	k2.on_fire = Pickup.OnFire.MOVE
	var _s2 := await _stage_with(k2)
	k2.fire(null)
	await until(func() -> bool: return k2.state == TrapBase.State.AFTER, 60)
	eq(k2.current_pos(), Vector2(500, 176), "MOVE: slid by its offset")


func test_pickup_reset_contract() -> void:
	var k := _pickup(Vector2(500, 200))
	k.on_fire = Pickup.OnFire.MOVE
	k.trigger_rect = Rect2(700, 150, 24, 138)
	var s := await _stage_with(k)
	await _contract(s, k, 0.1, "pickup")


## ---- Control Rules ---------------------------------------------------------------------------

func _rule() -> ControlRule:
	var r := ControlRule.new()
	r.name = "Rule"
	return r


func test_rule_reverse_and_touch_cue() -> void:
	var r := _rule()
	r.reverse_x = true
	r.cue_after_deaths = 0      # R1.3: the badge waits for a death by default (suite 24)
	var s := await _stage_with(r, FLOOR, Vector2(400, 288))
	check(s.player.reverse_x, "reverse applied to the player")
	check(Game.controls_reversed, "reversed state published (the arrows still do not swap: HINT-01)")
	check(r.cue != null and r.cue.visible, "state badge visible above Nib")
	hold_dir(1)
	await frames(20)
	hold_dir(0)
	check(s.player.global_position.x < 395, "holding right moves left", s.player.global_position.x)
	s.queue_free()
	await frames(2)
	check(not Game.controls_reversed, "leaving the stage clears the touch cue")


func test_rule_jump_disabled_and_strength() -> void:
	var r := _rule()
	r.jump_mode = Player.JumpMode.DISABLED
	var s := await _stage_with(r)
	await wait_grounded(s.player)
	await jump(20)
	await frames(5)
	check(s.player.is_on_floor(), "jump disabled: the player stays on the floor")
	check(s.player.last_jump_press_frame > 0, "the press itself is still recorded")
	var r2 := _rule()
	r2.jump_scale = 1.5
	var s2 := await _stage_with(r2)
	await wait_grounded(s2.player)
	var y0 := s2.player.global_position.y
	var top := [y0]
	press("jump")
	await until(func() -> bool:
		top[0] = minf(top[0], s2.player.global_position.y)
		press("jump")
		return s2.player.velocity.y > 0.0, 120)
	release("jump")
	var normal := s2.player.tuning.apex_height()
	near(y0 - top[0], normal * 2.25, normal * 0.12, "jump_scale 1.5 → apex × 2.25")


func test_rule_jump_remap_pulses_targets() -> void:
	var s := await flat_stage(FLOOR, Vector2(63, 288), 600.0)
	var sh := SlidingHazard.new()
	sh.name = "Leap"
	sh.spikes_pos = Vector2(400, 276)
	sh.offset = Vector2(0, -90)
	sh.move_time = 0.08
	sh.return_after = 0.3
	s.add_child(sh)
	var r := _rule()
	r.jump_mode = Player.JumpMode.REMAP
	r.remap_targets = [NodePath("../Leap")]
	s.add_child(r)
	await frames(3)
	await wait_grounded(s.player)
	await jump(4)
	await frames(3)
	check(s.player.is_on_floor(), "remapped jump does not lift the player")
	eq(sh.trigger_count, 1, "the press fired the target")
	await seconds(0.7)
	await jump(4)
	await frames(3)
	eq(sh.trigger_count, 2, "a later press fires it again once it is back")
	eq(r.remap_count, 2, "two remapped presses")


func test_rule_toggle_on_landing() -> void:
	var r := _rule()
	r.reverse_x = true
	r.toggle_on_landing = true
	var s := await _stage_with(r, FLOOR, Vector2(400, 288))
	await wait_grounded(s.player)
	await jump(10)
	await wait_grounded(s.player)
	await frames(2)
	check(not s.player.reverse_x, "a landing swapped reversed → normal")
	check(not Game.controls_reversed, "touch cue follows the swap")
	await jump(10)
	await wait_grounded(s.player)
	await frames(2)
	check(s.player.reverse_x, "the next landing swaps back")
	s.reset_stage()
	await frames(2)
	check(s.player.reverse_x, "reset re-applies the base rule")


func test_rule_toggle_lines_fire_once_per_life() -> void:
	var r := _rule()
	r.toggle_triggers = [Rect2(200, 150, 12, 138)]
	var s := await _stage_with(r)
	await run_to(s.player, 230)
	hold_dir(0)
	await frames(3)
	check(s.player.reverse_x, "crossing the line reversed the controls")
	# Reversed now: holding right walks left, back across the line.
	await until(func() -> bool:
		hold_dir(1)
		return s.player.global_position.x < 180, 120)
	await until(func() -> bool:
		hold_dir(-1)
		return s.player.global_position.x > 240, 120)
	hold_dir(0)
	await frames(3)
	eq(r.toggle_count, 1, "the line swapped only once")
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active(), 120)
	check(not s.player.reverse_x, "a new life starts from the base rule")
	await run_to(s.player, 230)
	hold_dir(0)
	await frames(3)
	eq(r.toggle_count, 1, "the line is armed again in the new life (count restarts at reset)")


func test_rule_fire_sets_rule_and_physics_untouched() -> void:
	var r := _rule()
	r.trigger_rect = Rect2(200, 150, 24, 138)
	r.fire_reverse = ControlRule.FireReverse.SET_REVERSED
	r.fire_jump_scale = 1.3
	var s := await _stage_with(r)
	var base_tuning: PlayerTuning = load("res://player/player_tuning.tres")
	await run_to(s.player, 215)
	await frames(3)
	check(s.player.reverse_x and is_equal_approx(s.player.jump_scale, 1.3), "trigger applied the new rule")
	eq(s.player.tuning.jump_velocity, base_tuning.jump_velocity, "global jump velocity untouched")
	eq(s.player.tuning.run_speed, base_tuning.run_speed, "global run speed untouched")
	eq(s.player.tuning.gravity, base_tuning.gravity, "global gravity untouched")


func test_rule_pause_keeps_state_and_reset_contract() -> void:
	var r := _rule()
	r.reverse_x = true
	r.trigger_rect = Rect2(700, 150, 24, 138)
	r.fire_reverse = ControlRule.FireReverse.TOGGLE
	var s := await _stage_with(r)
	s.process_mode = Node.PROCESS_MODE_PAUSABLE
	get_tree().paused = true
	await frames(10)
	get_tree().paused = false
	check(s.player.reverse_x, "pause / resume keeps the rule")
	await _contract(s, r, 0.05, "control_rule")
	check(s.player.reverse_x, "base rule in force after the contract")


## ---- scene transition / memory -------------------------------------------------------------

func _full_stage() -> Stage:
	var s := await flat_stage(FLOOR, Vector2(63, 288), 600.0)
	var b := _block(Rect2(500, 192, 48, 24), [{"to": Vector2(96, 0), "time": 0.3}])
	b.trigger_rect = Rect2(100, 150, 24, 138)
	s.add_child(b)
	var h := _platform(Rect2(300, 216, 48, 24))
	s.add_child(h)
	var k := _pickup(Vector2(150, 270))
	s.add_child(k)
	var r := _rule()
	r.reverse_x = true
	r.toggle_on_landing = true
	s.add_child(r)
	await frames(3)
	return s


func test_scene_transition_memory_flat() -> void:
	var s0 := await _full_stage()
	s0.queue_free()
	await frames(3)
	var nodes0 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var objs0 := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	for i in 20:
		var s := await _full_stage()
		(s.get_node("Block") as TrapBase).fire(null)
		await frames(5)
		s.queue_free()
		await frames(2)
	await frames(5)
	var nodes1 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var objs1 := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	check(absi(nodes1 - nodes0) <= 2, "nodes flat over 20 stage loads", "%d → %d" % [nodes0, nodes1])
	check(objs1 - objs0 <= 40, "objects flat over 20 stage loads", "%d → %d" % [objs0, objs1])
	check(not Game.controls_reversed, "no control state leaks out of a freed stage")
	metric("foundation_nodes_drift", nodes1 - nodes0)
	metric("foundation_objects_drift", objs1 - objs0)


## ---- Memory mark (Design Gate 2026-12-10: Troll First, Fair Second) --------------------------

## One trap of every kind that carries a memory mark in batch 1, each with memory_mark on.
func _memory_traps() -> Array[TrapBase]:
	var cf := CollapsingFloor.new()
	cf.name = "Floor"
	cf.segment_rect = Rect2(480, 288, 72, 96)
	cf.trigger_rect = Rect2(480, 250, 72, 38)
	var sg := ShiftingGap.new()
	sg.name = "Gap"
	sg.strip_rect = Rect2(600, 288, 240, 96)
	sg.gap_from = 744.0
	sg.gap_to = 648.0
	var sh := SlidingHazard.new()
	sh.name = "Row"
	sh.spikes_pos = Vector2(240, 276)
	sh.count = 2
	sh.offset = Vector2(96, 0)
	sh.move_time = 0.2
	var fb := FallingBlock.new()
	fb.name = "Slab"
	fb.block_rect = Rect2(360, 120, 48, 24)
	fb.land_y = 288.0
	var mb := _block(Rect2(120, 200, 48, 24), [{"to": Vector2(0, -48), "time": 0.2}, {"to": Vector2(96, -48), "time": 0.2}])
	mb.name = "Lift"
	var out: Array[TrapBase] = [cf, sg, sh, fb, mb]
	for t in out:
		t.memory_mark = true
	return out


## The mark mechanism itself, behind GameplayPolicy.memory_marks (off by default since R1.3
## HINT-01; suite 24 checks the default).
func _memory_stage() -> Stage:
	GameplayPolicy.memory_marks = true
	var s := await flat_stage([Rect2(0, 288, 480, 96)], Vector2(63, 288), 600.0)
	for t in _memory_traps():
		s.add_child(t)
	await frames(3)
	return s


## Visual-only check: a memory mark adds no collision object, area or shape.
func _mark_has_no_physics(t: TrapBase) -> bool:
	var m := t.get_node_or_null("MemoryMark")
	if m == null:
		return true
	for n in m.find_children("*", "", true, false):
		if n is CollisionObject2D or n is CollisionShape2D or n is Area2D:
			return false
	return not (m is CollisionObject2D)


func _mark_on(t: TrapBase) -> bool:
	if t is CollapsingFloor:
		return (t as CollapsingFloor)._vis.cracks
	var m := t.get_node_or_null("MemoryMark") as MemoryMark
	return m != null and m.visible


func test_memory_mark_hidden_until_the_trap_fires() -> void:
	var s := await _memory_stage()
	for t in s.traps():
		check(not _mark_on(t), "%s: no mark before its first trigger" % t.name)
		check(not t.remembered, "%s: nothing remembered yet" % t.name)
	# Death and respawn before anything fired: still no mark (nothing is revealed early).
	s.player.die(&"test")
	await seconds(1.0)
	for t in s.traps():
		check(not _mark_on(t), "%s: no mark after a death that did not fire it" % t.name)
	s.free()


func test_memory_mark_survives_death_and_clears_on_restart() -> void:
	var s := await _memory_stage()
	for t in s.traps():
		t.fire(null)
	await seconds(0.4)
	s.player.die(&"test")
	await seconds(1.0)
	check(s.player.is_active(), "player respawned")
	for t in s.traps():
		eq(t.state, TrapBase.State.BEFORE, "%s: reset to BEFORE on respawn" % t.name)
		check(_mark_on(t), "%s: memory mark shown after death + respawn" % t.name)
		check(t.memory_visible(), "%s: memory_visible()" % t.name)
		check(_mark_has_no_physics(t), "%s: mark is visual only" % t.name)
	for i in 5:
		s.player.die(&"test")
		await seconds(1.0)
	for t in s.traps():
		check(_mark_on(t), "%s: mark kept over 5 more deaths" % t.name)
	s.restart()
	await frames(2)
	for t in s.traps():
		check(not _mark_on(t), "%s: active Restart Stage clears the mark" % t.name)
		check(not t.remembered, "%s: forgotten after restart" % t.name)
	s.free()


func test_memory_mark_changes_no_collision_or_timing() -> void:
	# Two identical stages: one with memory on and remembered, one without. Same geometry, same
	# trap timing and the same player run, frame for frame.
	var trace: Array = []
	GameplayPolicy.memory_marks = true
	for with_mark in [false, true]:
		var s := await flat_stage(FLOOR, Vector2(63, 288), 600.0)
		var cf := CollapsingFloor.new()
		cf.segment_rect = Rect2(240, 288, 72, 96)
		cf.trigger_rect = Rect2(240, 250, 72, 38)
		cf.shake_time = 0.3
		cf.memory_mark = with_mark
		s.add_child(cf)
		await frames(3)
		if with_mark:
			cf.fire(null)
			await seconds(0.1)
			s.reset_stage()
			await frames(2)
			check(cf._vis.cracks, "marked run shows cracks")
		var shape_before := [cf.shape.disabled, (cf.shape.shape as RectangleShape2D).size, cf.shape.global_position]
		var xs: Array[float] = []
		Input.action_press("move_right")
		for i in 40:
			await frames(1)
			xs.append(snappedf(s.player.global_position.y, 0.01))
		Input.action_release("move_right")
		var fall_t := -1
		for i in 120:
			await frames(1)
			if cf.state == TrapBase.State.AFTER:
				fall_t = i
				break
		trace.append({"shape": shape_before, "ys": xs, "fall": fall_t})
		s.free()
		await frames(2)
	eq(trace[1].shape, trace[0].shape, "collision shape identical with a memory mark")
	eq(trace[1].ys, trace[0].ys, "player path identical with a memory mark")
	eq(trace[1].fall, trace[0].fall, "trap timing identical with a memory mark")


func test_memory_mark_off_by_default_and_not_saved() -> void:
	var cf := CollapsingFloor.new()
	cf.segment_rect = Rect2(240, 288, 72, 96)
	var s := await _stage_with(cf)
	check(not cf.memory_mark, "memory_mark is off by default")
	cf.fire(null)
	await seconds(0.2)
	s.reset_stage()
	await frames(2)
	check(not cf._vis.cracks, "a trap without memory_mark leaves no cracks")
	check(cf.get_node_or_null("MemoryMark") == null, "no mark node without memory_mark")
	var saved := JSON.stringify(SaveService.data)
	check(not saved.contains("memory") and not saved.contains("remember"), "nothing about memory marks in the save", saved)
	s.free()


func test_memory_mark_new_stage_instance_starts_clean() -> void:
	# A stage change or leaving the level frees the Stage; the next one starts with no marks.
	var s := await _memory_stage()
	for t in s.traps():
		t.fire(null)
	await seconds(0.3)
	s.reset_stage()
	s.queue_free()
	await frames(2)
	var s2 := await _memory_stage()
	for t in s2.traps():
		check(not _mark_on(t) and not t.remembered, "%s: fresh stage instance has no mark" % t.name)
	s2.free()


## SolutionBot under reversed controls (L005): `to` / `dir` move Nib where asked by pressing the
## opposite button; `press` and run_naive hold the literal button.
func test_bot_follows_reversed_controls() -> void:
	var r := _rule()
	r.reverse_x = true
	var s := await _stage_with(r)
	var bot := SolutionBot.new(get_tree(), s)
	var res: Dictionary = await bot.run(PackedStringArray(["to 300", "dir 0", "wait 5"]))
	check(s.player.global_position.x >= 300.0, "bot 'to' reached x 300 under reversed X", s.player.global_position.x)
	eq(res.failed_at, -1, "no command failed")
	var x0 := s.player.global_position.x
	await bot.run(PackedStringArray(["press r", "wait 20", "press 0"]))
	check(s.player.global_position.x < x0 - 20.0, "'press r' holds the real right button (moves left when reversed)", s.player.global_position.x)
	await bot.run(PackedStringArray(["dir r", "wait 20", "dir 0"]))
	check(s.player.global_position.x > x0 - 10.0, "'dir r' moves right again", s.player.global_position.x)
	bot.release_all()
	s.free()


## Bright Hills far hills (board 46): decor behind the terrain, no collision, the same skyline on
## every visit of a stage and different skylines between stages.
func test_background_hills_are_stable_decor() -> void:
	var a := BackgroundHills.new().setup("l004_s02")
	var b := BackgroundHills.new().setup("l004_s02")
	var c := BackgroundHills.new().setup("l005_s03")
	eq(a.hills, b.hills, "same stage id → same hills")
	check(a.hills != c.hills, "different stages → different hills")
	check(a.z_index < 0, "hills draw behind the terrain")
	eq(a.get_child_count(), 0, "decor only: no bodies or shapes")
	for h in a.hills:
		check(h.y >= 120.0, "hill tops stay below the HUD band", h)
	a.free(); b.free(); c.free()
