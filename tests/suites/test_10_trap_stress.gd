extends TestSuite
## Phase 2.1 trap-engine lifecycle: tween bookkeeping over many cycles without a stage reset,
## reset at any moment, re-arm with the player still inside the zone, disabled traps.

const CYCLES := 1000


func _sample() -> Dictionary:
	return {
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"static_mem_kb": int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1024.0),
	}


func _connections(t: TrapBase) -> int:
	var n := 0
	for sig in ["triggered", "state_changed", "was_reset"]:
		n += t.get_signal_connection_list(sig).size()
	for z in t._zones():
		n += z.get_signal_connection_list("player_entered").size() + z.get_signal_connection_list("body_entered").size()
	return n


## Hidden Spikes with short timings; the player stands inside the trigger zone but left of the
## spike row, so every re-arm fires the trap again (no stage reset, no input).
func _cycling_spikes() -> Array:
	var s := await flat_stage([Rect2(0, 288, 840, 96)] as Array[Rect2], Vector2(120, 288))
	var hs := HiddenSpikes.new()
	hs.trap_id = &"stress"
	hs.spikes_pos = Vector2(300, 276)
	hs.count = 3
	hs.trigger_rect = Rect2(96, 200, 48, 88)
	hs.pop_time = 0.02
	hs.up_time = 0.02
	hs.retract_time = 0.02
	s.add_child(hs)
	await frames(2)
	return [s, hs]


func test_hidden_spikes_1000_cycles_no_reset() -> void:
	runner.timeout_frames = 60 * 60 * 10
	var pair := await _cycling_spikes()
	var s: Stage = pair[0]
	var hs: HiddenSpikes = pair[1]
	var max_tracked := 0
	var samples := {}
	var conn0 := _connections(hs)
	var dbg0 := Game.debug_overlay_changed.get_connections().size()
	var guard := 0
	while hs.trigger_count < CYCLES and guard < CYCLES * 20:
		await frames(1)
		guard += 1
		max_tracked = maxi(max_tracked, hs._tweens.size())
		if hs.trigger_count == 50 and not samples.has("c50"):
			samples["c50"] = _sample()
		if hs.trigger_count == CYCLES - 1 and not samples.has("c999"):
			samples["c999"] = _sample()
		for c in [250, 500, 750]:
			if hs.trigger_count == c and not samples.has("c%d" % c):
				samples["c%d" % c] = _sample()
	eq(hs.trigger_count, CYCLES, "%d trigger cycles completed without reset" % CYCLES)
	eq(hs.reset_count, 0, "never reset")
	check(s.player.is_active(), "player alive (never touched the spikes)")
	check(max_tracked <= 8, "tracked tweens stay bounded (≤ 8)", max_tracked)
	eq(_connections(hs), conn0, "trap/zone signal connections unchanged")
	eq(Game.debug_overlay_changed.get_connections().size(), dbg0, "no duplicate debug-overlay connections")
	var a: Dictionary = samples.get("c50", {})
	var b: Dictionary = samples.get("c999", {})
	if a and b:
		eq(b.nodes - a.nodes, 0, "node count flat between cycle 50 and 999")
		# Finished tweens are freed in batches, so the count oscillates; it must stay in a band.
		var objs: Array = []
		for k in ["c50", "c250", "c500", "c750", "c999"]:
			if samples.has(k):
				objs.append(samples[k].objects)
		check(objs.max() - objs.min() <= 200, "object count stays in a ≤ 200 band over 1000 cycles", objs)
		check(b.objects - a.objects <= 128, "no object growth cycle 50 → 999 (≤ 128)", b.objects - a.objects)
		metric("objects_c50_c999", [a.objects, b.objects])
		metric("nodes_c50_c999", [a.nodes, b.nodes])
		metric("static_mem_kb_c50_c999", [a.static_mem_kb, b.static_mem_kb])
		metric("resources_c50_c999", [a.resources, b.resources])
	metric("max_tracked_tweens", max_tracked)
	var trend: Array = []
	for k in ["c50", "c250", "c500", "c750", "c999"]:
		if samples.has(k):
			trend.append([k, samples[k].objects, samples[k].static_mem_kb])
	metric("trend_objects_mem", trend)
	metric("frames", guard)
	# Reset at the end still works and leaves nothing running.
	var before_reset := _sample()
	hs.reset()
	await frames(2)
	var after_reset := _sample()
	metric("objects_before_after_reset", [before_reset.objects, after_reset.objects])
	check(after_reset.objects <= (a.objects if a else after_reset.objects) + 128, "objects return to the cycle-50 level after reset (retention, not a leak)",
		[a.get("objects"), after_reset.objects])
	eq(hs.live_tween_count(), 0, "reset after 1000 cycles kills everything")
	eq(hs._tweens.size(), 0, "tracked list cleared by reset")


func test_reset_at_every_phase() -> void:
	var pair := await _cycling_spikes()
	var hs: HiddenSpikes = pair[1]
	# Reset on each frame offset of a cycle: always lands back in a clean BEFORE state.
	for off in 12:
		await until(func() -> bool: return hs.state == TrapBase.State.TRIGGERED, 30)
		await frames(off)
		hs.reset()
		eq(hs.state, TrapBase.State.BEFORE, "reset at +%d frames → BEFORE" % off)
		check(not hs.is_raised(), "reset at +%d → spikes lowered" % off)
		eq(hs.live_tween_count(), 0, "reset at +%d → no live tweens" % off)
		await frames(1)
		check(not hs.is_raised() or hs.state == TrapBase.State.TRIGGERED, "no stale callback raised the spikes at +%d" % off)


func test_rearm_with_player_inside_zone() -> void:
	var pair := await _cycling_spikes()
	var hs: HiddenSpikes = pair[1]
	await until(func() -> bool: return hs.trigger_count >= 3, 120)
	check(hs.trigger_count >= 3, "re-armed zone fires again while the player stays inside", hs.trigger_count)


func test_disabled_trap_after_reset() -> void:
	var pair := await _cycling_spikes()
	var hs: HiddenSpikes = pair[1]
	await until(func() -> bool: return hs.trigger_count >= 1, 30)
	hs.set_enabled(false)
	hs.reset()
	var n := hs.trigger_count
	await frames(30)
	eq(hs.trigger_count, n, "disabled trap does not fire after reset")
	for z in hs._zones():
		check(not z.armed, "disabled trap's zone stays disarmed after reset")
	hs.set_enabled(true)
	await frames(10)
	check(hs.trigger_count > n, "re-enabled trap fires (player still inside)")


func test_all_level_traps_bounded_after_many_restarts() -> void:
	for i in range(1, 6):
		var s := await add_stage(stage_path(i))
		for k in 30:
			s.restart()
			await frames(3)
		for t in s.traps():
			check(t._tweens.size() <= 4, "S0%d %s: tracked tweens bounded after 30 restarts" % [i, t.name], t._tweens.size())
		s.queue_free()
		await frames(2)
