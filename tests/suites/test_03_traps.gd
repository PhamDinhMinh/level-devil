extends TestSuite
## Trap engine: activation by real input, Before/Triggered/After, reset hygiene (tweens killed,
## triggers re-armed, collision restored, door back at start, no stale callbacks, no duplicate
## signal connections), enable/disable — plus "the naive player gets trolled" scenarios.

func _trap(s: Stage, n: String) -> TrapBase:
	return s.get_node(n) as TrapBase


func _conn_signature(t: TrapBase) -> Array:
	var out: Array = []
	for z in t.find_children("*", "TriggerZone", true, false):
		out.append((z as TriggerZone).player_entered.get_connections().size())
	out.append(t.triggered.get_connections().size())
	return out


## Generic reset contract, exercised on every trap of Level 001.
func _reset_contract(stage_i: int, trap_name: String, mid_wait: float) -> void:
	var s := await add_stage(stage_path(stage_i))
	var t := _trap(s, trap_name)
	var sig_before := _conn_signature(t)
	eq(t.state, TrapBase.State.BEFORE, "%s starts in BEFORE" % trap_name)
	# Fire, reset mid-animation, then make sure nothing from the old run fires later.
	if t is MovingExit:
		(t as MovingExit)._on_zone(0, s.player)
	else:
		t.fire(s.player)
	check(t.state != TrapBase.State.BEFORE, "%s leaves BEFORE when fired" % trap_name)
	eq(t.trigger_count, 1, "%s trigger counted once" % trap_name)
	await seconds(mid_wait)
	s.reset_stage()
	eq(t.live_tween_count(), 0, "%s: reset kills all tweens" % trap_name)
	eq(t.state, TrapBase.State.BEFORE, "%s back to BEFORE after reset" % trap_name)
	await seconds(2.0)
	eq(t.state, TrapBase.State.BEFORE, "%s: no stale callback changed state after reset" % trap_name)
	for z in t.find_children("*", "TriggerZone", true, false):
		check((z as TriggerZone).armed, "%s: trigger %s re-armed" % [trap_name, z.name])
	# Reset many times: connections must not multiply.
	for i in 10:
		s.reset_stage()
	await frames(2)
	eq(_conn_signature(t), sig_before, "%s: no duplicate signal connections after 11 resets" % trap_name)
	eq(t.reset_count, 11, "%s reset counted" % trap_name)


func test_nervous_floor_reset_contract() -> void:
	await _reset_contract(1, "NervousFloor", 0.08)
	var s: Stage = world.get_child(world.get_child_count() - 1)
	var nf: NervousFloor = _trap(s, "NervousFloor")
	eq(nf.body.position, Vector2.ZERO, "nervous tile back at rest height")


func test_collapsing_floor_reset_contract() -> void:
	await _reset_contract(2, "CollapsingFloor", 0.6)
	var s: Stage = world.get_child(world.get_child_count() - 1)
	var cf: CollapsingFloor = _trap(s, "CollapsingFloor")
	eq(cf.body.position, Vector2.ZERO, "collapse segment back in place")
	check(cf.body.visible and not cf.shape.disabled, "collapse segment collision restored", cf.shape.disabled)


func test_collapsing_floor_full_fall_then_reset() -> void:
	var s := await add_stage(stage_path(2))
	var cf: CollapsingFloor = _trap(s, "CollapsingFloor")
	cf.fire(null)
	await until(func() -> bool: return cf.state == TrapBase.State.AFTER, 240)
	check(cf.shape.disabled, "segment collision disabled once it has fallen away")
	s.reset_stage()
	await frames(2)
	check(not cf.shape.disabled and cf.body.position == Vector2.ZERO, "collision restored after reset")
	# Player can stand on it again: walk onto the segment outside the trigger band.
	await run_to(s.player, 240)
	hold_dir(0)
	await frames(20)
	near(s.player.global_position.y, 288, 0.6, "player stands on restored segment")


func test_hidden_spikes_reset_contract() -> void:
	await _reset_contract(3, "HiddenSpikes", 0.05)
	var s: Stage = world.get_child(world.get_child_count() - 1)
	var hs: HiddenSpikes = _trap(s, "HiddenSpikes")
	check(not hs.hazard.active and hs.holder.position.y == 12.0, "spikes lowered and harmless after reset")


func test_hidden_spikes_cycle_and_rearm() -> void:
	var s := await add_stage(stage_path(3))
	var hs: HiddenSpikes = _trap(s, "HiddenSpikes")
	hs.fire(null)
	await seconds(0.1)
	check(hs.is_raised(), "spikes raised within pop time")
	await seconds(hs.up_time + hs.retract_time + 0.1)
	check(not hs.is_raised(), "spikes retract after up_time")
	eq(hs.state, TrapBase.State.BEFORE, "spikes back to BEFORE (re-armed) after retract")
	hs.fire(null)
	eq(hs.trigger_count, 2, "spikes can fire again after re-arm")


func test_moving_exit_reset_contract() -> void:
	await _reset_contract(4, "MovingExit", 0.15)
	var s: Stage = world.get_child(world.get_child_count() - 1)
	var mx: MovingExit = _trap(s, "MovingExit")
	eq(mx.door.position, mx.anchors[0], "door returns to its first anchor")
	check(mx.door.enabled and mx.hop_index == 0, "door enabled, hop index 0")


func test_moving_exit_not_clearable_while_hopping() -> void:
	var s := await add_stage(stage_path(4))
	var mx: MovingExit = _trap(s, "MovingExit")
	var cleared := [false]
	s.cleared.connect(func(_s: Stage) -> void: cleared[0] = true)
	mx._on_zone(0, s.player)
	check(mx.hopping and not mx.door.enabled, "door disabled during hop")
	# Even standing exactly where the door is mid-hop cannot clear the stage.
	var reached := [0]
	mx.door.reached.connect(func(_d: ExitDoor) -> void: reached[0] += 1)
	for i in int(mx.hop_time * FPS) - 2:
		await frames(1)
	eq(reached[0], 0, "no exit contact registered mid-hop")
	await seconds(0.2)
	eq(mx.hop_index, 1, "hop 1 complete")
	eq(mx.door.position, mx.anchors[1], "door landed on anchor 2")
	check(not cleared[0], "stage not cleared by the hop")
	# Trigger 2 only works after hop 1; trigger 1 again does nothing.
	mx._on_zone(0, s.player)
	eq(mx.hop_index, 1, "out-of-order trigger ignored")


func test_fake_exit_reset_contract() -> void:
	await _reset_contract(5, "FakeExit", 0.1)
	var s: Stage = world.get_child(world.get_child_count() - 1)
	var fe: FakeExit = _trap(s, "FakeExit")
	var sp: HiddenSpikes = _trap(s, "FakeExitSpikes")
	check(fe.door.visible and is_equal_approx(fe.door.modulate.a, 1.0), "fake door visible again")
	check(not sp.is_raised(), "linked spikes lowered")


func test_disabled_trap_does_not_fire() -> void:
	var s := await add_stage(stage_path(2))
	var cf: CollapsingFloor = _trap(s, "CollapsingFloor")
	cf.set_enabled(false)
	await run_to(s.player, 330)
	hold_dir(0)
	await frames(40)
	eq(cf.trigger_count, 0, "disabled trap ignores its trigger")
	check(s.player.is_active(), "player safe on disabled collapse floor")
	cf.set_enabled(true)
	await frames(2)
	eq(cf.trigger_count, 1, "re-enabled trap fires (player is already inside the zone)")


## ---- trolls: the naive approach dies, the trap is what kills ------------------------------

func _deaths_after(stage_i: int, steps: Callable, max_frames: int = 600) -> Dictionary:
	var s := await add_stage(stage_path(stage_i))
	var res := {"deaths": 0, "cause": &"", "stage": s}
	s.player_died.connect(func(_s: Stage, c: StringName) -> void:
		res.deaths += 1
		res.cause = c)
	await steps.call(s.player)
	await until(func() -> bool: return res.deaths > 0, max_frames)
	hold_dir(0)
	return res


func test_troll_s01_nervous_floor_scares_only() -> void:
	var s := await add_stage(stage_path(1))
	var p := s.player
	var nf: NervousFloor = _trap(s, "NervousFloor")
	await run_to(p, 270)
	await jump(30)
	await wait_grounded(p)
	await run_to(p, 525)
	await jump(30)
	await wait_grounded(p)
	await run_to(p, 720)  # walk onto the nervous tile
	hold_dir(0)
	await seconds(0.5)
	check(nf.trigger_count == 1 and nf.state == TrapBase.State.AFTER, "nervous floor triggered and sank")
	check(p.is_active(), "nervous floor does not kill")
	near(p.global_position.y, 288 + nf.sink, 0.6, "player rides the tile down %d pt" % nf.sink)
	# Getting out needs a hop (12-pt lip) while moving right, then the door is reachable.
	var cleared := [false]
	s.cleared.connect(func(_s: Stage) -> void: cleared[0] = true)
	hold_dir(1)
	await jump(30)
	await wait_grounded(p)
	await run_to(p, 795)
	await until(func() -> bool: return cleared[0], 60)
	check(cleared[0], "stage still clearable after the scare")


func test_troll_s02_walk_on_collapse_dies() -> void:
	var r := await _deaths_after(2, func(p: Player) -> void:
		await run_to(p, 300)
		hold_dir(0))
	eq(r.deaths, 1, "walking onto the segment → falls with it")
	eq(r.cause, &"fall", "death cause is the fall")
	check(_trap(r.stage, "CollapsingFloor").trigger_count == 1, "collapse fired")


func test_troll_s02_cannot_jump_over_trigger() -> void:
	# A running jump that misses the platform lands inside the trigger band (it spans the whole segment).
	var r := await _deaths_after(2, func(p: Player) -> void:
		await run_to(p, 150)
		await jump(30)
		await wait_grounded(p)
		hold_dir(0))
	check(_trap(r.stage, "CollapsingFloor").trigger_count == 1, "jumping over the start of the segment still triggers it")
	eq(r.deaths, 1, "and the player falls")


func test_troll_s02_sprint_and_jump_fails() -> void:
	# Design claim: you cannot outrun the collapse. Sprint in from the spawn and jump at every
	# take-off point along the segment (after the trigger) — every attempt must end in the pit.
	var survivors: Array = []
	for x in range(266, 440, 6):
		var s := await add_stage(stage_path(2))
		var p := s.player
		var died := [false]
		s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] = true)
		await run_to(p, x)
		await jump(40)
		hold_dir(1)
		await until(func() -> bool: return died[0] or (p.is_on_floor() and p.global_position.x > 456), 180)
		if not died[0]:
			survivors.append(x)
		hold_dir(0)
		s.queue_free()
		await frames(2)
	eq(survivors, [], "no sprint-and-jump take-off beats the collapse")


func test_troll_s03_hidden_spikes_kill() -> void:
	var r := await _deaths_after(3, func(p: Player) -> void:
		await run_to(p, 262)
		await jump(8)   # short hop: clears visible spikes, lands on the floor before the hidden row
		await wait_grounded(p)
		await run_to(p, 470))
	eq(r.deaths, 1, "walking on after the visible spikes → hidden spikes")
	eq(r.cause, &"hazard", "killed by a hazard")
	check(_trap(r.stage, "HiddenSpikes").trigger_count >= 1, "hidden spikes fired")


func test_troll_s03_visible_spikes_kill() -> void:
	var r := await _deaths_after(3, func(p: Player) -> void:
		await run_to(p, 300))
	eq(r.deaths, 1, "visible spikes are hazards")


func test_troll_s04_door_runs_away() -> void:
	var s := await add_stage(stage_path(4))
	var mx: MovingExit = _trap(s, "MovingExit")
	var cleared := [false]
	s.cleared.connect(func(_s: Stage) -> void: cleared[0] = true)
	await run_to(s.player, 640)
	hold_dir(0)
	await seconds(0.6)
	check(not cleared[0], "running straight at the first door does not clear")
	eq(mx.hop_index, 1, "door hopped to the step")


func test_troll_s05_fake_exit_kills() -> void:
	var r := await _deaths_after(5, func(p: Player) -> void:
		await run_to(p, 420)
		await jump(30)
		await wait_grounded(p)
		await run_to(p, 588)
		await jump(30)   # jump over the spring (holding right)
		await wait_grounded(p)
		await run_to(p, 705))
	var fe: FakeExit = _trap(r.stage, "FakeExit")
	check(fe.trigger_count == 1, "fake exit triggered by entering it")
	eq(r.deaths, 1, "fake exit → spikes kill")
	check(not r.stage.player.is_active() or r.deaths == 1, "did not clear via the fake door")


## ---- margins for the tight spots flagged in Phase 1 ----------------------------------------

func _sweep(stage_i: int, xs: Array, until_x: float, ok_fn: Callable) -> Array:
	var ok: Array = []
	for x in xs:
		var s := await add_stage(stage_path(stage_i))
		var p := s.player
		var died := [false]
		s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] = true)
		await run_to(p, x)
		await jump(40)
		await wait_grounded(p)
		var good: bool = not died[0] and ok_fn.call(p)
		if good:
			ok.append(x)
		hold_dir(0)
		s.queue_free()
		await frames(2)
	return ok


func test_margin_s02_platform_takeoff_window() -> void:
	var xs: Array = range(180, 266, 2)
	var ok := await _sweep(2, xs, 0, func(p: Player) -> bool: return absf(p.global_position.y - 216) < 1.0)
	check(ok.size() >= 6, "S02: one-way platform reachable from a ≥ 12 pt take-off window", ok)
	metric("s02_takeoff_window", [ok.min() if ok else null, ok.max() if ok else null, ok.size() * 2])


## Phase 2.1: platform moved from 360,216 144×12 to 348,228 144×12 (60 pt above the floor
## instead of 72; 12 pt further left) — the full-speed take-off window grew from 14 pt to ≈38 pt.
## The threshold was raised accordingly (was ≥ 6 pt "tight by design").
const S03_PLATFORM_TOP := 228.0

func test_margin_s03_platform_takeoff_window() -> void:
	runner.timeout_frames = 60 * 60 * 10
	var xs: Array = range(230, 292, 1)
	var ok := await _sweep(3, xs, 0, func(p: Player) -> bool: return absf(p.global_position.y - S03_PLATFORM_TOP) < 1.0)
	check(ok.size() >= 30, "S03: full-speed take-off window ≥ 30 pt", [ok.min() if ok else null, ok.max() if ok else null, ok.size()])
	metric("s03_takeoff_window", [ok.min() if ok else null, ok.max() if ok else null, ok.size()])


func test_margin_s03_stop_and_jump_window() -> void:
	runner.timeout_frames = 60 * 60 * 10
	var ok: Array = []
	for x in range(230, 292, 2):
		var s := await add_stage(stage_path(3))
		var p := s.player
		var died := [false]
		s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] = true)
		await run_to(p, x)
		hold_dir(0)
		await frames(20)   # come to a full stop, then jump while pressing right
		hold_dir(1)
		await jump(40)
		await wait_grounded(p)
		if not died[0] and absf(p.global_position.y - S03_PLATFORM_TOP) < 1.0:
			ok.append(x)
		hold_dir(0)
		s.queue_free()
		await frames(2)
	check(ok.size() * 2 >= 30, "S03: stop-and-jump window ≥ 30 pt", [ok.min() if ok else null, ok.max() if ok else null, ok.size() * 2])
	metric("s03_stop_jump_window", [ok.min() if ok else null, ok.max() if ok else null, ok.size() * 2])


func test_s03_short_hop_still_trapped() -> void:
	# The trap must stay meaningful: a short hop over the visible spikes lands on the floor in
	# the reveal zone, and walking on is fatal.
	for hold in [6, 10, 14]:
		var s := await add_stage(stage_path(3))
		var p := s.player
		await run_to(p, 262)
		await jump(hold)
		await wait_grounded(p)
		check(absf(p.global_position.y - 288.0) < 1.0, "hold %d: short hop lands on the floor, not the platform" % hold, p.global_position)
		var died := [false]
		s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] = true)
		await run_to(p, 470)
		check(died[0], "hold %d: walking on → hidden spikes" % hold)
		hold_dir(0)
		s.queue_free()
		await frames(2)


func test_margin_s05_spring_landing() -> void:
	var s := await add_stage(stage_path(5))
	var p := s.player
	await run_to(p, 420)
	await jump(30)
	await wait_grounded(p)
	await run_to(p, 588)
	hold_dir(0)
	await frames(12)
	press("jump")
	hold_dir(1)
	await frames(10)
	hold_dir(0)
	release("jump")
	await until(func() -> bool: return p.velocity.y < -500.0, 90)
	var min_y := p.global_position.y
	hold_dir(1)
	await frames(1)
	while not p.is_on_floor():
		min_y = minf(min_y, p.global_position.y)
		await frames(1)
	hold_dir(0)
	near(p.global_position.y, 132, 0.6, "spring lands the player on the high ledge")
	var clearance := 132.0 - min_y
	check(clearance >= 30.0, "spring apex clears the ledge top by ≥ 30 pt", clearance)
	check(p.global_position.x - 720.0 >= 9.0, "landing is on the ledge, not its edge", p.global_position.x)
	metric("s05_spring_apex_over_ledge_pt", snappedf(clearance, 0.1))
	metric("s05_landing_x", snappedf(p.global_position.x, 0.1))


func test_one_way_platform_width_matches_art_tiles() -> void:
	# OneWayPlatform draws ceil(width / 72) art tiles: a width that is not a multiple of 72
	# would draw art past the collider (caught in Phase 2.1 review).
	for i in range(1, 6):
		var s := await add_stage(stage_path(i))
		for n in s.find_children("*", "OneWayPlatform", true, false):
			var w: float = (n as OneWayPlatform).rect.size.x
			check(is_zero_approx(fmod(w, 72.0)), "S0%d %s: width %d is a whole number of 72-pt tiles" % [i, n.name, w])
		s.queue_free()
		await frames(2)
