extends TestSuite
## Batch 08, Level 034·1: bare ground that kills beside thorns that carry (CursedGround), and a row that goes in under him.


func after_each() -> void:
	release_all()
	await super()


func _row(x: float, node_name: String) -> HiddenSpikes:
	var h := HiddenSpikes.new()
	h.name = node_name
	h.spikes_pos = Vector2(x, 321)
	h.count = 2
	h.tall = true
	h.visual_hazard = true
	h.up_time = -1.0
	h.up_at_start = true
	h.harmless = true
	return h


func _stage(nodes: Array) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(400, 336)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 336, 1296, 384)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(6)
	return s


func _again(s: Stage) -> void:
	release_all()
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 300)


func test_thorns_carry_and_the_bare_floor_kills() -> void:
	var g := CursedGround.new()
	g.name = "Ground"
	g.strips = [Rect2(424, 336, 48, 8)] as Array[Rect2]
	var s := await _stage([g, _row(376, "Row")])
	check(g.can_hurt(), "the ground counts as a danger")
	await frames(60)
	check(s.player.is_active(), "he stands in the thorns as long as he likes")
	hold_dir(1)
	check(await until(func() -> bool: return not s.player.is_active(), 60) >= 0, "one step onto the bare floor: dead")
	check(s.player.global_position.x > 415.0 and s.player.global_position.x < 430.0, "at the end of the thorns (x %.0f)" % s.player.global_position.x)
	await _again(s)
	press("jump")
	hold_dir(1)
	await frames(40)
	check(s.player.is_active() and s.player.global_position.x > 480.0, "over it he lives, and past it the floor is safe (x %.0f)" % s.player.global_position.x)


func test_a_row_that_goes_in_kills_only_after_it_was_seen() -> void:
	var g := CursedGround.new()
	g.name = "Turn"
	g.strips = [Rect2(376, 336, 48, 8)] as Array[Rect2]
	g.late = true
	g.trigger_rect = Rect2(376, 300, 48, 36)
	g.zone_require = TriggerZone.Require.GROUNDED
	g.trigger_delay = 0.8
	g.warn = 0.25
	var row := _row(376, "Row")
	row.retract_with = NodePath("../Turn")
	row.retract_signal = &"turning"
	row.retract_time = 0.25
	var s := await _stage([g, row])
	for life in 2:
		check(await until(func() -> bool: return g.state != TrapBase.State.BEFORE, 30) >= 0, "standing on it starts it")
		check(not g.hazard.active and row.holder.position == Vector2.ZERO, "at first nothing to see, nothing kills")
		check(await until(func() -> bool: return row.holder.position.y > 1.0, 60) >= 0, "the thorns go in")
		check(s.player.is_active() and not g.hazard.active, "he sees it and lives")
		check(await until(func() -> bool: return not s.player.is_active(), 30) >= 0, "then it is bare floor, and it kills")
		near(row.holder.position.y, 15.0, 1.5, "all the thorns were in by then")
		await _again(s)
