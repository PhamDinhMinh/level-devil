extends TestSuite
## Phase 4.1.1 Difficulty Audit · "a hole appears but Nib does not fall" (docs/WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md §5).
##
## For every floor-removing trap in Levels 001–005 (collapsing_floor, collapse_wave, shifting_gap,
## fake_floor, disappearing_platform, hidden_platform VANISH/MOVE, moving_block hide/move-away,
## nervous_floor), compare what the player SEES with what the physics DOES:
##   static   after the trap has finished, Nib is put (feet on the old surface, speed 0) over every
##            column where the floor is visibly gone; he must fall (or die) within 40 frames;
##   dynamic  Nib stands on the surface first, then the trap fires under him; he must fall;
##   overlap  no other solid (terrain or another trap's BEFORE solid) may sit inside a removed rect.
## nervous_floor is the one intended "fake hole": it sinks 12 pt and must NOT drop Nib (reported).
## Teleports are allowed here: this is a collision audit, not a route test (routes stay in 19/21).

## Audit findings still open (production gameplay is not changed until the user approves the
## upgrade plan). While an id is listed, its test asserts that the defect STILL reproduces, so the
## suite stays green and a fix cannot land silently: the fix must remove the id, and the same test
## then asserts the corrected behaviour.
##   (none)   HOLE-01 was fixed in R1.3: collapsing_floor drops its support collision when the
##            drop starts (traps/collapsing_floor.gd _start_drop).
const OPEN_BUGS := []

const FALL := 24.0       ## A real fall: feet at least one tile under the old surface top.
const HALF := 9.0        ## Half of the legacy collider width (18 pt); R3 stages use _half(p).


## Half the collider width of the stage's Nib (P-S2 stages use a 24 pt collider).
func _half(p: Player) -> float:
	return maxf(HALF, p.tuning.collider_size.x / 2.0)


## Another solid (terrain or a neighbouring trap still in BEFORE) under Nib's feet at column x:
## the column is then not an open hole for this trap, Nib legitimately stands on the neighbour.
func _supported_elsewhere(s: Stage, t: TrapBase, x: float, top: float) -> bool:
	var feet := Rect2(x - _half(s.player), top - 1.0, _half(s.player) * 2.0, 2.0)
	for o: Rect2 in _other_solids(s, t):
		if o.intersects(feet):
			return true
	return false


func _stage_ids() -> Array:
	var out := []
	for lv in range(1, 6):
		var d := WorldRegistry.level_def(lv)
		if d == null:
			continue
		for i in d.stages.size():
			out.append([lv, i + 1, d.stages[i]])
	return out


func _fresh(sd: StageDef) -> Stage:
	for c in world.get_children():
		c.queue_free()
	await frames(2)
	return await add_stage(sd.scene)


## Rects (stage coords) that are floor in BEFORE and empty once the trap has finished.
func _removed(t: TrapBase) -> Array[Rect2]:
	var o := t.position
	var out: Array[Rect2] = []
	if t is CollapsingFloor:
		out.append(Rect2((t as CollapsingFloor).segment_rect.position + o, (t as CollapsingFloor).segment_rect.size))
	elif t is CollapseWave:
		out.append(Rect2((t as CollapseWave).strip_rect.position + o, (t as CollapseWave).strip_rect.size))
	elif t is ShiftingGap:
		var g := t as ShiftingGap
		out.append(Rect2(Vector2(g.gap_to, g.strip_rect.position.y) + o, Vector2(g.gap_width, g.strip_rect.size.y)))
	elif t is FakeFloor:
		out.append(Rect2((t as FakeFloor).tile_rect.position + o, (t as FakeFloor).tile_rect.size))
	elif t is DisappearingPlatform:
		out.append(Rect2((t as DisappearingPlatform).platform_rect.position + o, (t as DisappearingPlatform).platform_rect.size))
	elif t is HiddenPlatform:
		var h := t as HiddenPlatform
		if h.action == HiddenPlatform.Action.VANISH:
			out.append(Rect2(h.platform_rect.position + o, h.platform_rect.size))
		elif h.action == HiddenPlatform.Action.MOVE:
			var a := Rect2(h.platform_rect.position + o, h.platform_rect.size)
			var b := Rect2(a.position + h.move_offset, a.size)
			if not a.intersects(b):
				out.append(a)
	return out


func _is_target(t: TrapBase) -> bool:
	return t is CollapsingFloor or t is CollapseWave or t is ShiftingGap or t is FakeFloor \
		or t is DisappearingPlatform or (t is HiddenPlatform and (t as HiddenPlatform).action != HiddenPlatform.Action.NONE)


func _finish(t: TrapBase, max_frames: int = 600) -> void:
	t.fire(null)
	if t is FakeFloor:
		return
	if t is DisappearingPlatform:
		# cyclic platforms come back: sample right after they vanish
		await until(func() -> bool: return not (t as DisappearingPlatform).is_solid(), max_frames)
		return
	await until(func() -> bool: return t.state == TrapBase.State.AFTER, max_frames)
	await frames(2)


## Clean slate between samples: cancels a pending death sequence (reset_stage bumps the stage's
## sequence id) and parks Nib at the spawn, so a fall from the previous sample cannot die later
## and restore the floor in the middle of the next one.
func _park(s: Stage) -> void:
	s.player.reset_to(s.spawn_point)
	s.player.input_enabled = false
	s.reset_stage()
	await frames(2)
	# R3: some spawns stand on a trap (001·5 Wave1). Frozen, Nib cannot fall with it while the
	# trap runs out, die, and reset the stage in the middle of _finish. _place unfreezes him.
	s.player.set_physics_process(false)


func _place(p: Player, x: float, feet_y: float) -> void:
	p.set_physics_process(true)
	p.reset_to(Vector2(x, feet_y))
	await until(func() -> bool: return p.is_active(), 120)
	p.input_enabled = false
	p.global_position = Vector2(x, feet_y)
	p.velocity = Vector2.ZERO


## Did Nib leave the surface downward (or die) within n frames?
func _falls(p: Player, top: float, n: int = 40) -> bool:
	var deaths := [0]
	var cb := func(_c: StringName) -> void: deaths[0] += 1
	p.died.connect(cb)
	var ok := await until(func() -> bool: return deaths[0] > 0 or not p.is_active() or p.global_position.y > top + FALL, n) >= 0
	p.died.disconnect(cb)
	return ok


func _other_solids(s: Stage, skip: TrapBase) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for n in s.get_children():
		if n is RectTerrain:
			for r in (n as RectTerrain).solids:
				out.append(r)
	for t in s.traps():
		if t != skip:
			out.append_array(t.solid_rects())
	return out


func test_static_terrain_never_hides_under_a_removed_floor() -> void:
	runner.timeout_frames = 60 * 60
	var rows := []
	for e in _stage_ids():
		var s := await _fresh(e[2])
		for t in s.traps():
			if not _is_target(t):
				continue
			for r: Rect2 in _removed(t):
				for o: Rect2 in _other_solids(s, t):
					var i := r.intersection(o)
					var bad := i.size.x > 0.5 and i.size.y > 0.5
					check(not bad, "L%03d s%02d %s: no other solid inside removed %s" % [e[0], e[1], t.name, r], o)
					if bad:
						rows.append("L%03d s%02d %s overlaps %s" % [e[0], e[1], t.name, o])
	metric("overlaps", rows)


func test_static_open_hole_drops_nib_at_every_column() -> void:
	runner.timeout_frames = 60 * 60 * 20
	var rows := []
	for e in _stage_ids():
		var sd: StageDef = e[2]
		var s := await _fresh(sd)
		for t in s.traps():
			if not _is_target(t):
				continue
			for r: Rect2 in _removed(t):
				var h := _half(s.player)
				var x := r.position.x + h + 1.0
				var held := []
				while x <= r.end.x - h - 1.0:
					if _supported_elsewhere(s, t, x, r.position.y):
						x += 12.0
						continue
					await _park(s)
					await _finish(t)
					await _place(s.player, x, r.position.y)
					if not await _falls(s.player, r.position.y):
						held.append(int(x))
					x += 12.0
				check(held.is_empty(), "L%03d s%02d %s: Nib falls through the open hole %s" % [e[0], e[1], t.name, r], {"held_at_x": held})
				rows.append({"stage": "L%03d s%02d" % [e[0], e[1]], "trap": String(t.name), "rect": str(r), "held_at_x": held})
	metric("static", rows)


func test_dynamic_floor_removed_under_standing_nib() -> void:
	runner.timeout_frames = 60 * 60 * 12
	var rows := []
	for e in _stage_ids():
		var sd: StageDef = e[2]
		var s := await _fresh(sd)
		for t in s.traps():
			if not _is_target(t) or t is FakeFloor:
				continue
			# a dodging stone (MOVE) carries a rider with it: that is a moving platform, not a hole
			if t is HiddenPlatform and (t as HiddenPlatform).action == HiddenPlatform.Action.MOVE:
				continue
			for r: Rect2 in _removed(t):
				# shifting gap: stand where the hole arrives; the rest: stand on the surface itself
				for fx in [0.25, 0.5, 0.75]:
					var x: float = r.position.x + r.size.x * fx
					x = clampf(x, r.position.x + _half(s.player) + 1.0, r.end.x - _half(s.player) - 1.0)
					await _park(s)
					await _place(s.player, x, r.position.y)
					await frames(3)
					# R3 001·5: the old door stands on Wave2; Nib placed inside it simply exits
					if s.exits().any(func(d: ExitDoor) -> bool: return d.enabled and d.overlaps(s.player)):
						continue
					var stood := s.player.is_on_floor()
					# watch from the moment the trap fires: riding a dropping segment into the kill
					# plane is a fall too (the stage then respawns Nib at the spawn)
					var seen := [0, r.position.y]
					var cb := func(_c: StringName) -> void: seen[0] += 1
					s.player.died.connect(cb)
					var watch := func() -> void: seen[1] = maxf(seen[1], s.player.global_position.y)
					get_tree().physics_frame.connect(watch)
					await _finish(t)
					await frames(60)
					get_tree().physics_frame.disconnect(watch)
					s.player.died.disconnect(cb)
					var fell: bool = seen[0] > 0 or seen[1] > r.position.y + FALL
					check(not stood or fell, "L%03d s%02d %s: Nib standing at x %d falls when the floor goes" % [e[0], e[1], t.name, int(x)], {"stood": stood})
					rows.append({"stage": "L%03d s%02d" % [e[0], e[1]], "trap": String(t.name), "x": int(x), "stood": stood, "fell": fell})
	metric("dynamic", rows)


## The intended fake hole: nervous_floor sinks 12 pt and recovers. It must never drop Nib, and the
## audit records how deep it looks so the report can judge whether it reads as a real pit.
func test_nervous_floor_is_a_visible_dip_that_never_drops() -> void:
	var rows := []
	check(true, "nervous_floor audit ran (R3 Level 001 has none; zero instances is valid)")
	for e in _stage_ids():
		var s := await _fresh(e[2])
		for t in s.traps():
			if not (t is NervousFloor):
				continue
			var n := t as NervousFloor
			var r := Rect2(n.tile_rect.position + n.position, n.tile_rect.size)
			await _place(s.player, r.get_center().x, r.position.y)
			await frames(3)
			t.fire(s.player)
			var low := r.position.y
			for i in 40:
				await frames(1)
				low = maxf(low, s.player.global_position.y)
			check(s.player.is_active() and low < r.position.y + FALL, "L%03d s%02d %s: dip never drops Nib" % [e[0], e[1], t.name], low)
			rows.append({"stage": "L%03d s%02d" % [e[0], e[1]], "trap": String(t.name), "sink_pt": n.sink, "nib_lowest_dy": low - r.position.y, "recover_after": n.recover_after})
	metric("nervous", rows)


## HOLE-01. After the shake, the segment of every collapsing_floor must leave Nib: within 6 frames
## of the drop starting he is no longer on the floor, and a jump pressed 6 frames into the drop
## cannot lift his feet back above the old surface.
func test_hole01_falling_floor_does_not_carry_nib() -> void:
	runner.timeout_frames = 60 * 60 * 3
	var rows := []
	var bad := 0
	for e in _stage_ids():
		var s := await _fresh(e[2])
		for t in s.traps():
			if not (t is CollapsingFloor):
				continue
			var c := t as CollapsingFloor
			var r := Rect2(c.segment_rect.position + c.position, c.segment_rect.size)
			await _park(s)
			await _place(s.player, r.get_center().x, r.position.y)
			await frames(3)
			s.player.input_enabled = true
			t.fire(null)
			await until(func() -> bool: return c._falling, 240)
			var on_floor_frames := 0
			for i in 6:
				await frames(1)
				if s.player.is_on_floor():
					on_floor_frames += 1
			for i in 12:
				press("jump")
				await frames(1)
			release("jump")
			var best := 9999.0
			for i in 40:
				await frames(1)
				if s.player.is_active():
					best = minf(best, s.player.global_position.y)
			var carried := on_floor_frames >= 6
			var escaped := best < r.position.y - 1.0
			if carried or escaped:
				bad += 1
			rows.append({"stage": "L%03d s%02d" % [e[0], e[1]], "trap": String(t.name),
				"on_floor_frames_of_6": on_floor_frames, "apex_above_old_top": r.position.y - best})
	metric("hole01", rows)
	if "HOLE-01" in OPEN_BUGS:
		check(bad > 0, "HOLE-01 still reproduces (open; remove it from OPEN_BUGS with the fix)", rows)
	else:
		check(bad == 0, "HOLE-01: no collapsing floor carries Nib or lets him jump out", rows)


## HOLE-02 (measurement, design input). How far past a floor edge Nib still stands: the collider is
## 18 pt wide and the sprite 30 pt, so up to 24 of 30 sprite pt can hang over an open hole while
## he is held. Recorded so a change to the collider or the edge rule is visible in the report.
func test_hole02_edge_support_is_measured() -> void:
	var s := await flat_stage([Rect2(0, 288, 300, 96)], Vector2(100, 288), 2000.0)
	var held := 0.0
	for dx in [0.0, 3.0, 6.0, 8.0, 8.9, 9.5, 12.0]:
		await _place(s.player, 300.0 + dx, 288.0)
		await frames(20)
		if s.player.global_position.y < 289.0:
			held = dx
	metric("edge_hold_pt", held)
	near(held, 8.9, 0.01, "HOLE-02: Nib is held until his centre is 9 pt past the edge (collider half width)")
