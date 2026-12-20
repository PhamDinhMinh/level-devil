extends TestSuite
## Batch 05 cell movement (ControlRule.cell_hop + phys_run_speed; reference L21, docs/research/batch05_l21_measured.md "Nib
## movement in L21"; owner's decision 2026-12-20: Level 021 only). Real input; numbers are the reference's measured ones.

const FLOOR: Array[Rect2] = [Rect2(0, 288, 1296, 96)]


func after_each() -> void:
	release_all()


func _step(y: float, x := 400.0, w := 96.0, solid := false) -> HiddenPlatform:
	var h := HiddenPlatform.new()
	h.platform_rect = Rect2(x, y, w, 12)
	h.one_way = not solid
	h.reveal = HiddenPlatform.Reveal.NEVER
	return h


func _stage(traps: Array, spawn_x := 448.0, rule_on := true, solids: Array[Rect2] = FLOOR) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(spawn_x, 288)
	s.kill_y = 700.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	if rule_on:
		var c := ControlRule.new()
		c.name = "Rule"
		c.cell_hop = true
		c.phys_run_speed = 137.0
		c.show_cue = false
		s.add_child(c)
	for tr in traps:
		s.add_child(tr)
	world.add_child(s)
	await frames(12)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


## Press Jump for `held` frames and follow Nib for `n` frames: rise (pt), frames until he stands again, |dx|.
func _jump(s: Stage, held := 4, n := 40) -> Dictionary:
	var p := s.player
	var from := p.global_position
	var top := from.y
	var stand := -1
	press("jump")
	for i in n:
		await frames(1)
		if i == held:
			release("jump")
		top = minf(top, p.global_position.y)
		if stand < 0 and i > 2 and p.is_on_floor():
			stand = i
	release("jump")
	return {"rise": from.y - top, "net": from.y - p.global_position.y, "dx": p.global_position.x - from.x, "frames": stand}


func test_l021_hop_climbs_exactly_one_cell() -> void:
	var s := await _stage([_step(240), _step(192)])
	var p := s.player
	for held in [2, 30]:
		p.reset_to(Vector2(448, 288))
		await frames(4)
		var r := await _jump(s, held)
		near(r.net, 48.0, 0.5, "one cell up, Jump held %d f" % held)
		near(r.rise, 48.0, 0.5, "no overshoot")
		near(r.dx, 0.0, 0.01, "no sideways motion")
		check(r.frames >= 10 and r.frames <= 14, "done in ≈ 0.17–0.2 s", r.frames)
		check(p.is_on_floor() and (p.collision_mask & (1 << 5)) != 0, "he stands on the step, the step layer is back on")
	eq(p.hop_count, 1, "a reset clears the count; one hop per press")
	near((await _jump(s)).net, 48.0, 0.5, "the next press climbs the next cell")
	await _free(s)


func test_l021_hop_ignores_a_held_direction_until_he_stands() -> void:
	var s := await _stage([_step(240, 300, 400)])
	var p := s.player
	hold_dir(1)
	await frames(20)
	var x0 := p.global_position.x
	press("jump")
	await frames(2)
	var xj := p.global_position.x
	await until(func() -> bool: return not p.is_hopping(), 30)
	near(p.global_position.x, xj, 0.01, "straight up with Right held")
	check(xj > x0, "he was walking before")
	await frames(20)
	check(p.global_position.x > xj + 30.0, "and walks on from the step")
	await _free(s)


func test_l021_hop_bumps_without_a_cell_or_under_a_solid() -> void:
	var lid: Array[Rect2] = [Rect2(0, 288, 1296, 96), Rect2(700, 192, 96, 24)]
	var s := await _stage([_step(240, 700), _step(192, 200)], 448.0, true, lid)
	var p := s.player
	for c in [[448.0, "open ground"], [248.0, "a step two cells up"], [748.0, "a step under a solid"]]:
		p.reset_to(Vector2(c[0], 288))
		await frames(4)
		var r := await _jump(s)
		check(r.rise > 2.0 and r.rise <= 4.5, "%s: a small bump" % c[1], r.rise)
		near(r.net, 0.0, 0.5, "%s: back on the floor" % c[1])
		eq(p.bump_count, 1, "%s: counted as a bump" % c[1])
	await _free(s)


func test_l021_hop_walk_speed_and_pose() -> void:
	var s := await _stage([])
	var p := s.player
	hold_dir(1)
	await frames(10)
	var x0 := p.global_position.x
	await frames(60)
	near(p.global_position.x - x0, 137.0, 2.0, "walks 137 pt/s")
	eq(String(p.sprite.animation), "walk", "upright walk, not the run pose")
	hold_dir(0)
	await _free(s)


func test_l021_hop_ends_when_nib_is_moved_killed_or_reset() -> void:
	var sp := Hazard.new()
	sp.rect = Rect2(700, 236, 96, 8)
	var s := await _stage([_step(240), _step(240, 700), sp])
	var p := s.player
	press("jump")
	await frames(5)
	check(p.is_hopping(), "hopping")
	s.restart()
	await frames(4)
	release_all()
	check(not p.is_hopping() and (p.collision_mask & (1 << 5)) != 0, "a Restart ends the hop and restores the collision")
	await until(func() -> bool: return p.is_active() and p.is_on_floor(), 120)
	press("jump")
	await frames(4)
	p.teleport_out()
	check(not p.is_hopping(), "a teleport ends the hop")
	p.teleport_in(Vector2(748, 288))
	release_all()
	await frames(30)
	near(p.global_position.y, 288.0, 0.5, "and he stands at the exit")
	var d := s.deaths
	press("jump")
	await frames(14)
	release_all()
	eq(s.deaths, d + 1, "a hazard on the way up kills")
	await _free(s)


func test_l021_hop_is_off_by_default() -> void:
	var s := await _stage([_step(240)], 600.0, false)
	check(not s.player.cell_hop and not ControlRule.new().cell_hop, "off by default")
	var r := await _jump(s, 30, 50)
	check(r.rise > 55.0, "P-S2's own jump", r.rise)
	eq(s.player.hop_count + s.player.bump_count, 0, "no hop, no bump")
	await _free(s)


## Only 021·1–4 carry the rule; 021·5 (the buttons drive the blocks) and every other level keep P-S2.
func test_l021_hop_rule_only_in_its_four_stages() -> void:
	for n in WorldRegistry.level_numbers() if WorldRegistry.has_method("level_numbers") else range(1, 22):
		if not runner.filter.level_ok(n):
			continue
		var d: LevelDef = WorldRegistry.level_def(n)
		for i in d.stages.size():
			var s: Stage = (load(d.stages[i].scene) as PackedScene).instantiate()
			var has := s.find_children("*", "ControlRule", true, false).any(func(c: Node) -> bool: return (c as ControlRule).cell_hop)
			eq(has, n == 21 and i < 4, "%03d·%d" % [n, i + 1])
			s.free()
