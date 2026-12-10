extends TestSuite
## Phase 4.0 trap engine: zone conditions (grounded / airborne / jump / direction), trigger delay,
## chains (fire_with / armed_by), audio cue hook, params validation, and the six new World 01
## traps: each one's behaviour with a real-input player plus the generic reset contract
## (tweens killed, BEFORE restored, no stale callbacks, zones re-armed, no duplicate connections,
## collision restored, bounded objects over many resets).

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


## Generic contract for any trap that can be fired directly.
func _contract(s: Stage, t: TrapBase, mid: float, label: String) -> void:
	s.restart()          # behaviour checks may have left the trap AFTER
	await frames(3)
	var sig := _conn(t)
	eq(t.state, TrapBase.State.BEFORE, "%s starts BEFORE" % label)
	var n0 := t.trigger_count
	t.fire(null)
	check(t.state != TrapBase.State.BEFORE, "%s leaves BEFORE when fired" % label)
	t.fire(null)
	eq(t.trigger_count, n0 + 1, "%s: a second fire while triggered is ignored" % label)
	await seconds(mid)
	s.reset_stage()
	eq(t.live_tween_count(), 0, "%s: reset kills every tween" % label)
	eq(t.state, TrapBase.State.BEFORE, "%s: BEFORE after reset" % label)
	await seconds(2.5)
	eq(t.state, TrapBase.State.BEFORE, "%s: no stale callback after reset" % label)
	for z in t._zones():
		check(z.armed, "%s: zone re-armed" % label)
	for i in 10:
		s.reset_stage()
	await frames(2)
	eq(_conn(t), sig, "%s: no duplicate connections after 11 resets" % label)


## Many fire→reset cycles: tracked tweens and node count stay bounded (no growth per cycle).
func _bounded(s: Stage, t: TrapBase, label: String, cycles := 200) -> void:
	var nodes0 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var max_tw := 0
	for i in cycles:
		t.fire(null)
		await frames(2)
		max_tw = maxi(max_tw, t._tweens.size())
		s.reset_stage()
		await frames(1)
	await frames(3)
	var nodes1 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	check(max_tw <= 40, "%s: tracked tweens bounded over %d cycles" % [label, cycles], max_tw)
	eq(t.live_tween_count(), 0, "%s: no live tween after the last reset" % label)
	check(absi(nodes1 - nodes0) <= 2, "%s: node count flat over %d cycles" % [label, cycles], "%d → %d" % [nodes0, nodes1])
	metric("%s_max_tracked_tweens" % label, max_tw)


## ---- zone conditions ---------------------------------------------------------------------

func _probe(require: TriggerZone.Require, dir := 0) -> Array:
	var s := await flat_stage(FLOOR, Vector2(63, 288), 600.0)
	var z := TriggerZone.new()
	z.rect = Rect2(120, 150, 120, 138)
	z.require = require
	z.require_dir = dir
	z.one_shot = false
	s.add_child(z)
	var hits := [0]
	z.player_entered.connect(func(_p: Player) -> void: hits[0] += 1)
	await frames(3)
	return [s, z, hits]


func test_zone_jump_requires_a_jump_inside() -> void:
	var r := await _probe(TriggerZone.Require.JUMP)
	var s: Stage = r[0]
	var hits: Array = r[2]
	await run_to(s.player, 180)
	hold_dir(0)
	await frames(10)
	eq(hits[0], 0, "walking into a JUMP zone does not fire it")
	await jump(10)
	check(hits[0] >= 1, "jumping inside the zone fires it", hits[0])


func test_zone_grounded_vs_airborne() -> void:
	var r := await _probe(TriggerZone.Require.AIRBORNE)
	var s: Stage = r[0]
	var hits: Array = r[2]
	await run_to(s.player, 180)
	hold_dir(0)
	await frames(5)
	eq(hits[0], 0, "standing inside an AIRBORNE zone does not fire it")
	await jump(10)
	check(hits[0] >= 1, "airborne inside the zone fires it", hits[0])
	var r2 := await _probe(TriggerZone.Require.GROUNDED)
	var s2: Stage = r2[0]
	await run_to(s2.player, 180)
	check((r2[2] as Array)[0] >= 1, "GROUNDED zone fires for a walking player")


func test_zone_direction_return_trigger() -> void:
	var r := await _probe(TriggerZone.Require.ANY, -1)
	var s: Stage = r[0]
	var hits: Array = r[2]
	await run_to(s.player, 300)
	eq(hits[0], 0, "a left-only zone ignores the player passing rightwards")
	await run_to(s.player, 160)
	check(hits[0] >= 1, "it fires when the player comes back leftwards (return trigger)", hits[0])
	hold_dir(0)


## ---- delay / chain / cue / params --------------------------------------------------------

func test_trigger_delay_and_cancel_on_reset() -> void:
	var sh := SlidingHazard.new()
	sh.spikes_pos = Vector2(500, 276)
	sh.offset = Vector2(-48, 0)
	sh.trigger_delay = 0.5
	var s := await _stage_with(sh)
	sh.fire(null)
	eq(sh.state, TrapBase.State.TRIGGERED, "delayed trap is TRIGGERED at once (no double trigger)")
	await seconds(0.3)
	eq(sh.holder.position, Vector2.ZERO, "effect has not started during the delay")
	s.reset_stage()
	await seconds(0.6)
	eq(sh.holder.position, Vector2.ZERO, "reset during the delay cancels the pending effect")
	sh.fire(null)
	await seconds(0.9)
	eq(sh.holder.position, Vector2(-48, 0), "effect runs after the delay")


func test_chain_fire_with_and_armed_by() -> void:
	var s := await flat_stage(FLOOR, Vector2(63, 288), 600.0)
	var a := SlidingHazard.new()
	a.name = "A"
	a.spikes_pos = Vector2(600, 276)
	s.add_child(a)
	var b := SlidingHazard.new()
	b.name = "B"
	b.spikes_pos = Vector2(700, 276)
	b.fire_with = NodePath("../A")
	b.chain_delay = 0.2
	s.add_child(b)
	var c := SlidingHazard.new()
	c.name = "C"
	c.spikes_pos = Vector2(400, 276)
	c.trigger_rect = Rect2(200, 200, 48, 88)
	c.armed_by = NodePath("../A")
	s.add_child(c)
	await frames(3)
	check(not c._zones()[0].armed, "gated trap starts disarmed")
	c.fire(null)
	eq(c.state, TrapBase.State.BEFORE, "gated trap ignores fire() before its gate")
	a.fire(null)
	await frames(2)
	eq(b.state, TrapBase.State.BEFORE, "chained trap waits chain_delay")
	await seconds(0.3)
	check(b.state != TrapBase.State.BEFORE, "chained trap fired after its source")
	check(c._zones()[0].armed, "gate opened by the source trigger")
	s.reset_stage()
	await frames(3)
	check(not c._zones()[0].armed, "reset closes the gate again")
	eq(b.triggered.get_connections().size(), 0, "chain connections live on the source only")
	eq(a.triggered.get_connections().size(), 2, "source keeps exactly one connection per chained trap")
	for i in 10:
		s.reset_stage()
	await frames(2)
	eq(a.triggered.get_connections().size(), 2, "no duplicate chain connections after resets")


func test_audio_cue_override_and_mute() -> void:
	var sh := SlidingHazard.new()
	sh.spikes_pos = Vector2(500, 276)
	var s := await _stage_with(sh)
	var before: int = Audio.played_count.get("trap", 0)
	sh.fire(null)
	eq(Audio.played_count.get("trap", 0), before + 1, "default cue plays once")
	s.reset_stage()
	sh.audio_cue = &"creak"
	var creak: int = Audio.played_count.get("creak", 0)
	sh.fire(null)
	eq(Audio.played_count.get("creak", 0), creak + 1, "audio_cue overrides the default")
	s.reset_stage()
	sh.audio_cue = &"none"
	var t0: int = Audio.played_count.get("trap", 0)
	var c0: int = Audio.played_count.get("creak", 0)
	sh.fire(null)
	check(Audio.played_count.get("trap", 0) == t0 and Audio.played_count.get("creak", 0) == c0, "audio_cue none is silent")


func test_apply_params_validates() -> void:
	var sh := SlidingHazard.new()
	sh.trap_id = &"p"
	var errs := sh.apply_params({"count": 4, "move_time": 1, "offset": Vector2(24, 0)})
	eq(errs.size(), 0, "valid params accepted (int → float allowed)")
	eq(sh.count, 4, "param applied")
	errs = sh.apply_params({"bogus": 1, "count": "three"})
	eq(errs.size(), 2, "unknown key and wrong type both rejected")
	check(sh.param_schema().has("trigger_delay") and not sh.param_schema().has("trap_id"), "schema lists params, not identity")
	sh.free()


## ---- new traps: behaviour ------------------------------------------------------------------

func test_sliding_hazard_jump_reactive() -> void:
	var sh := SlidingHazard.new()
	sh.spikes_pos = Vector2(330, 276)
	sh.count = 2
	sh.offset = Vector2(48, 0)
	sh.trigger_rect = Rect2(150, 150, 200, 138)
	sh.zone_require = TriggerZone.Require.JUMP
	var s := await _stage_with(sh)
	await run_to(s.player, 240)
	eq(sh.state, TrapBase.State.BEFORE, "walking up does not slide a jump-reactive row")
	await jump(30)
	await frames(30)
	eq(sh.holder.position, Vector2(48, 0), "the jump slides the row to its fixed offset")
	hold_dir(0)
	await _contract(s, sh, 0.05, "sliding_hazard")
	await _bounded(s, sh, "sliding_hazard")


func test_shifting_gap_collision_follows() -> void:
	var g := ShiftingGap.new()
	g.strip_rect = Rect2(0, 288, 840, 96)
	g.gap_from = 600.0
	g.gap_to = 360.0
	g.gap_width = 48.0
	g.trigger_rect = Rect2(300, 150, 48, 138)
	var s := await _stage_with(g, [] as Array[Rect2])
	near(s.player.global_position.y, 288, 0.6, "player stands on the strip")
	await run_to(s.player, 300)
	hold_dir(0)
	await seconds(0.5)
	eq(g.state, TrapBase.State.AFTER, "gap moved when approached")
	near(g.gap_x, 360.0, 0.01, "gap ends at its fixed position")
	# Walk through the OLD gap position: it is floor now. Jump the new gap first.
	var ok := await wait_grounded(s.player)
	check(ok, "player still alive before the new gap")
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x > 330, 120)
	await jump(30)
	await run_to(s.player, 650)
	hold_dir(0)
	await frames(20)
	check(s.player.is_active(), "player survives crossing the old gap position (now floor)")
	near(s.player.global_position.y, 288, 0.6, "feet on the filled strip at the old gap")
	await _contract(s, g, 0.1, "shifting_gap")
	near(g.gap_x, 600.0, 0.01, "reset puts the gap back")
	await _bounded(s, g, "shifting_gap")


func test_collapse_wave_beatable_by_running_only() -> void:
	var w := CollapseWave.new()
	w.strip_rect = Rect2(144, 288, 576, 96)
	w.interval = 0.36
	w.first_delay = 0.35     # the trigger sits on tile 0: give the runner a head start
	w.trigger_rect = Rect2(150, 150, 24, 138)
	var solids: Array[Rect2] = [Rect2(0, 288, 144, 96), Rect2(720, 288, 120, 96)]
	var s := await _stage_with(w, solids)
	check(w.wave_speed() < s.player.tuning.run_speed, "wave slower than run speed (beatable)", w.wave_speed())
	var ok := await run_to(s.player, 760)
	hold_dir(0)
	check(ok and s.player.is_active(), "running without stopping outruns the wave")
	s.restart()
	await frames(3)
	await run_to(s.player, 180)
	hold_dir(0)
	await seconds(1.0)
	check(not s.player.is_active() or s.player.global_position.y > 300, "standing still on the strip falls")
	await seconds(1.0)
	await _contract(s, w, 0.5, "collapse_wave")
	eq(w.dropped, 0, "reset restores every tile")
	await _bounded(s, w, "collapse_wave", 100)


func test_fake_floor_drops_player_and_reveals() -> void:
	var f := FakeFloor.new()
	f.tile_rect = Rect2(240, 288, 48, 96)
	var solids: Array[Rect2] = [Rect2(0, 288, 240, 96), Rect2(288, 288, 552, 96)]
	var s := await _stage_with(f, solids)
	await run_to(s.player, 264)
	hold_dir(0)
	await seconds(0.6)
	check(not s.player.is_active() or s.player.global_position.y > 300, "player falls through the fake tile")
	check(f.revealed, "fake tile revealed after the first fall")
	s.reset_stage()
	await frames(2)
	check(f.revealed, "reveal survives reset (learnability aid)")
	await _contract(s, f, 0.05, "fake_floor")


func test_falling_block_kills_then_becomes_step() -> void:
	var b := FallingBlock.new()
	b.block_rect = Rect2(300, 60, 48, 48)
	b.land_y = 288
	b.trigger_rect = Rect2(300, 150, 48, 138)
	var s := await _stage_with(b)
	var deaths := [0]
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: deaths[0] += 1)
	await run_to(s.player, 324)
	hold_dir(0)
	await until(func() -> bool: return deaths[0] > 0, 90)
	eq(deaths[0], 1, "player standing under the block is crushed once")
	await seconds(1.0)
	eq(b.state, TrapBase.State.BEFORE, "the death reset put the block back up")
	# Bait it from the side: fire, step away, let it land.
	b.fire(null)
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 120)
	eq(b.state, TrapBase.State.AFTER, "block landed")
	near(b.current_rect().end.y, 288, 0.5, "block rests on the floor")
	check(not b.shape.disabled and not b.hazard.active, "landed block is a safe solid step")
	await run_to(s.player, 270)
	hold_dir(0)
	await frames(10)
	for i in 30:                 # jump with a short push right: lands on the 48 pt block
		press("jump")
		hold_dir(1 if i < 16 else 0)
		await frames(1)
	release("jump")
	await wait_grounded(s.player)
	near(s.player.global_position.y, 240, 1.0, "player can stand on the landed block")
	eq(deaths[0], 1, "standing on it is safe")
	await _contract(s, b, 0.1, "falling_block")
	near(b.current_rect().position.y, 60, 0.5, "reset lifts the block back")
	await _bounded(s, b, "falling_block")


func test_falling_spikes_bait_and_pass() -> void:
	var b := FallingBlock.new()
	b.style = FallingBlock.Style.SPIKES
	b.block_rect = Rect2(300, 60, 48, 24)
	b.land_y = 288
	b.trigger_rect = Rect2(276, 150, 24, 138)    # just BEFORE the column: bait it
	var s := await _stage_with(b)
	eq(b.def_id, &"falling_spikes", "style picks the catalogue id")
	await run_to(s.player, 284)
	hold_dir(-1)
	await frames(12)
	hold_dir(0)
	await seconds(0.8)
	check(s.player.is_active(), "baited spikes fall in front of the player")
	check(not b.body.visible, "spikes embed and disappear")
	var ok := await run_to(s.player, 420)
	hold_dir(0)
	check(ok, "player passes under the empty ceiling afterwards")


func test_disappearing_platform_cycle() -> void:
	var p := DisappearingPlatform.new()
	p.platform_rect = Rect2(200, 288, 96, 24)
	p.gone_time = 0.6
	p.blink_time = 0.3       # 0.9 s tell
	var solids: Array[Rect2] = [Rect2(0, 288, 200, 96), Rect2(296, 288, 544, 96)]
	var s := await _stage_with(p, solids)
	await run_to(s.player, 240)
	hold_dir(0)
	await seconds(0.2)
	check(p.is_solid(), "platform still solid while blinking (the tell)")
	await seconds(0.9)
	check(not s.player.is_active() or s.player.global_position.y > 300, "player falls once it vanishes")
	await seconds(0.8)
	await frames(2)
	check(p.is_solid() and p.state == TrapBase.State.BEFORE, "platform returns and re-arms")
	await _contract(s, p, 0.1, "disappearing_platform")
	await _bounded(s, p, "disappearing_platform")


## ---- catalogue ---------------------------------------------------------------------------

func test_catalog_scripts_exist_and_ids_match() -> void:
	for id in TrapCatalog.TRAPS:
		var e: Dictionary = TrapCatalog.TRAPS[id]
		check(ResourceLoader.exists(e.script), "catalog script exists: %s" % id)
		var n: Node = (load(e.script) as GDScript).new()
		if n is TrapBase:
			if n is FallingBlock and id == &"falling_spikes":
				(n as FallingBlock).style = FallingBlock.Style.SPIKES
			n._build()
			eq(n.def_id, id, "def_id matches the catalogue key")
		n.free()
	var covered := TrapCatalog.covered_library_numbers()
	metric("library_covered", covered.size())
	check(covered.size() >= 11, "at least 11 of the 32 library traps covered", covered)
