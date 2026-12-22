extends TestSuite
## Shells (traps/shells.gd): bombs and bullets of reference L22 / L23 (docs/research/batch05_l22_measured.md).

const FLOOR: Array[Rect2] = [Rect2(0, 432, 1296, 200)]


func after_each() -> void:
	release_all()


func _shells(props: Dictionary) -> Shells:
	var x := Shells.new()
	x.name = "Row"
	x.shake = 0.0
	var o: Array[Vector2] = []
	o.assign(props.get("origins", [Vector2(600, -24)]))
	x.origins = o
	for k in ["duds", "fuse_shells", "drift_shells"]:
		if props.has(k):
			var a: Array[int] = []
			a.assign(props[k])
			x.set(k, a)
	if props.has("delays"):
		var d: Array[float] = []
		d.assign(props.delays)
		x.delays = d
	for k in props:
		if not k in ["origins", "duds", "fuse_shells", "drift_shells", "delays"]:
			x.set(k, props[k])
	return x


func _stage(traps: Array, spawn_x := 200.0, solids: Array[Rect2] = FLOOR) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(spawn_x, 432)
	s.kill_y = 800.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for tr in traps:
		s.add_child(tr)
	world.add_child(s)
	await frames(12)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


## Fires the row with Nib standing at x; → {died, frames until the first burst}.
func _drop_on(s: Stage, x: Shells, nib_x: float, n := 240) -> Dictionary:
	s.reset_stage()
	await frames(3)
	s.player.reset_to(Vector2(nib_x, 432))
	await frames(3)
	var out := {"died": false, "burst": -1}
	x.fire(null)
	for i in n:
		await frames(1)
		if out.burst < 0 and x.shells[0].phase == Shells.Phase.BLAST:
			out.burst = i
		if not s.player.is_active():
			out.died = true
			break
		if x.state == TrapBase.State.AFTER:
			break
	return out


func test_shells_wait_is_silent_and_invisible_then_the_row_flies() -> void:
	var x := _shells({"delays": [0.5], "speed": 215.0})
	var s := await _stage([x])
	x.fire(null)
	await seconds(0.4)
	check(not (x.shells[0].art as Node2D).visible, "nothing to see while it waits (VTC)")
	eq(x.shells[0].phase, Shells.Phase.WAIT, "still waiting")
	await seconds(0.2)
	eq(x.shells[0].phase, Shells.Phase.FLY, "it flies once the wait is over")
	check((x.shells[0].art as Node2D).visible, "and is seen")
	await _free(s)


func test_shells_fall_time_and_blast_edges_are_the_measured_ones() -> void:
	var x := _shells({"speed": 215.0})
	var s := await _stage([x])
	# 432 pt at 215 pt/s from −24 to 408 (the bomb's centre 24 over the floor) = 2.01 s
	var r := await _drop_on(s, x, 200.0)
	near(r.burst, 120.0, 3.0, "goes off on the floor after 2.0 s")
	check(not r.died, "far away it does not matter")
	for c in [[600.0 - 54.0, true], [600.0 + 54.0, true], [600.0 - 69.0, false], [600.0 + 69.0, false]]:
		r = await _drop_on(s, x, c[0])
		eq(r.died, c[1], "blast reaches Nib %d pt away" % absf(c[0] - 600.0))
	await _free(s)


func test_shells_neighbours_of_96_leave_no_gap_and_a_gap_of_240_does() -> void:
	var x := _shells({"origins": [Vector2(504, -24), Vector2(600, -24), Vector2(840, -24)], "speed": 215.0})
	var s := await _stage([x])
	check((await _drop_on(s, x, 552.0)).died, "between two neighbours")
	check(not (await _drop_on(s, x, 720.0)).died, "in the gap")
	await _free(s)


func test_shells_a_flying_shell_goes_off_on_nib() -> void:
	var x := _shells({"origins": [Vector2(600, 100)], "speed": 100.0})
	var s := await _stage([x], 600.0)
	var r := await _drop_on(s, x, 600.0, 400)
	check(r.died, "contact kills")
	check(x.shells[0].pos.y < 400.0, "before it has reached the floor", x.shells[0].pos.y)
	await _free(s)


func test_shells_a_plank_shields_but_not_past_its_end() -> void:
	var roof: Array[Rect2] = [Rect2(0, 432, 1296, 200), Rect2(530, 336, 142, 48)]
	for c in [[600.0, false, "under its middle"], [664.0, false, "just inside its end"], [680.0, true, "past its end: the blast reaches down"]]:
		var x := _shells({"origins": [Vector2(c[0], 100)], "speed": 200.0})
		var s := await _stage([x], 600.0, roof)
		var r := await _drop_on(s, x, c[0])
		eq(r.died, c[1], c[2])
		check(r.burst >= 0, "the bomb went off on the plank")
		await _free(s)


func test_shells_a_dud_is_a_step_and_never_kills() -> void:
	var x := _shells({"duds": [0], "speed": 215.0})
	var s := await _stage([x])
	x.fire(null)
	check(await until(func() -> bool: return x.shells[0].phase == Shells.Phase.DUD, 200) >= 0, "it lands and stays")
	await frames(2)
	s.player.reset_to(Vector2(600, 384))
	await frames(8)
	check(s.player.is_active() and s.player.is_on_floor(), "Nib stands on it")
	near(s.player.global_position.y, 384.0, 1.0, "48 pt over the floor")
	await _free(s)


func test_shells_a_dud_near_nibs_side_pushes_him_out_and_squarely_shuts_him_in() -> void:
	var x := _shells({"duds": [0], "speed": 215.0})
	var s := await _stage([x])
	await _drop_on(s, x, 612.0)
	await frames(3)
	check(s.player.is_active(), "near its side: alive")
	eq(x.caged, -1, "and pushed out")
	check(s.player.feet_rect().position.x >= 617.5, "beside the step", s.player.feet_rect())
	await _drop_on(s, x, 602.0)
	await frames(3)
	eq(x.caged, 0, "squarely under it: shut in (R22-2-3, owner 2026-12-20)")
	hold_dir(1)
	jump(20)
	await frames(60)
	hold_dir(0)
	near(s.player.global_position.x, 600.0, 14.0, "no way out")
	s.reset_stage()
	await frames(4)
	eq(x.caged, -1, "a restart frees him")
	hold_dir(1)
	await frames(30)
	check(s.player.global_position.x > 280.0, "and he can walk", s.player.global_position.x)
	await _free(s)


func test_shells_fuse_burns_from_the_first_touch_only() -> void:
	var x := _shells({"duds": [0], "fuse": 0.8, "fuse_shells": [0], "speed": 215.0})
	var s := await _stage([x])
	x.fire(null)
	await until(func() -> bool: return x.shells[0].phase == Shells.Phase.DUD, 200)
	await seconds(1.5)
	eq(x.shells[0].phase, Shells.Phase.DUD, "untouched it stays")
	s.player.reset_to(Vector2(600, 384))
	var n := await until(func() -> bool: return not s.player.is_active(), 120)
	near(n, 49.0, 5.0, "0.8 s after Nib stood on it")
	await _free(s)


func test_shells_the_rocket_lies_waits_flies_and_can_be_jumped() -> void:
	var x := _shells({"origins": [Vector2(900, -24)], "speed": 215.0, "rocket": 0, "rocket_dir": -1})
	var s := await _stage([x])
	s.player.input_enabled = true
	var r := await _drop_on(s, x, 400.0, 400)
	check(r.died, "standing still it hits him")
	s.reset_stage()
	await frames(3)
	s.player.reset_to(Vector2(400, 432))
	await frames(3)
	x.fire(null)
	await until(func() -> bool: return x.shells[0].phase == Shells.Phase.LYING, 300)
	var lie := await until(func() -> bool: return x.shells[0].phase == Shells.Phase.ROCKET, 60)
	near(lie, 30.0, 3.0, "lies still for 0.5 s")
	await until(func() -> bool: return x.shells[0].pos.x < 400.0 + 85.0, 200)
	await jump(20)
	await frames(30)
	check(s.player.is_active(), "one jump clears it")
	await _free(s)


func test_shells_drift_and_homing() -> void:
	var a := _shells({"origins": [Vector2(504, -24), Vector2(700, -24)], "speed": 215.0, "drift": Vector2(144, 0), "drift_at": 0.9,
		"drift_time": 0.5, "drift_shells": [0]})
	var s := await _stage([a])
	a.fire(null)
	await seconds(0.85)
	near(a.shells[0].pos.x, 504.0, 0.1, "straight at first")
	await seconds(0.7)
	near(a.shells[0].pos.x, 648.0, 0.5, "then 144 to the side")
	near(a.shells[1].pos.x, 700.0, 0.1, "its neighbour does not slide")
	await _free(s)
	var b := _shells({"origins": [Vector2(648, -24)], "speed": 107.0, "home_x": true, "home_range": Vector2(214, 1082)})
	s = await _stage([b], 400.0)
	b.fire(null)
	await frames(10)
	near(b.shells[0].pos.x, s.player.global_position.x, 1.0, "it starts over Nib")
	hold_dir(1)
	await frames(60)
	near(b.shells[0].pos.x, s.player.global_position.x, 6.0, "and follows him")
	hold_dir(-1)
	await frames(130)
	hold_dir(0)
	check(b.shells[0].pos.x >= 213.9, "never past its range", b.shells[0].pos.x)
	await _free(s)


func test_shells_reset_contract_and_rest() -> void:
	var x := _shells({"origins": [Vector2(504, -24), Vector2(600, -24)], "duds": [1], "speed": 300.0})
	var s := await _stage([x])
	check(not x.is_physics_processing(), "at rest nothing is stepped")
	for at in [20, 80, 100, 130]:
		x.fire(null)
		await frames(at)
		s.reset_stage()
		await frames(3)
		for i in 2:
			eq(x.shells[i].phase, Shells.Phase.WAIT, "reset at f%d: shell %d waits again" % [at, i])
			check(not (x.shells[i].art as Node2D).visible, "and is hidden")
			eq(x.shells[i].pos, x.origins[i], "at its start")
		check(not x.is_physics_processing(), "stepping is off")
		s.player.reset_to(Vector2(560, 432))
		hold_dir(1)
		await frames(20)
		hold_dir(0)
		check(s.player.global_position.x > 600.0, "no solid is left behind", s.player.global_position.x)
	x.fire(null)
	await until(func() -> bool: return x.state == TrapBase.State.AFTER, 300)
	check(not x.is_physics_processing(), "off again when every shell has done its work")
	await _free(s)


## Owner, 2026-12-22 (028·5 had fat bullets and stretched cannons): one bomb, one bullet, one cannon and one blast in the whole game, as in
## Level 022 / 023, and a bullet that waits in its cannon does not stick out of it.
func test_shells_and_cannons_have_one_size_in_every_level() -> void:
	var bullets := 0
	var cannons := 0
	for lv in range(22, WorldRegistry.total_levels() + 1):
		var def := WorldRegistry.level_def(lv)
		if def == null:
			continue
		for i in def.stages.size():
			var s: Stage = (load(def.stages[i].scene) as PackedScene).instantiate()
			var boxes: Array[Rect2] = []
			for n in s.get_children():
				var b := n as MovingBlock
				if b and b.cannon != 0:
					cannons += 1
					check(b.block_rect.size == Vector2(48, 48), "%03d·%d %s is the 48 × 48 cannon" % [lv, i + 1, b.name], b.block_rect.size)
					boxes.append(b.block_rect)
					var at := b.block_rect
					for st: Dictionary in b.steps:
						if st.has("to"):
							boxes.append(Rect2(at.position + (st.to as Vector2), at.size))
			for n in s.get_children():
				var x := n as Shells
				if x == null:
					continue
				var tag := "%03d·%d %s" % [lv, i + 1, x.name]
				if x.look != Shells.Look.BULLET:
					check(x.size == Vector2(36, 48), tag + " is the 36 × 48 bomb", x.size)
					continue
				bullets += 1
				check(x.size == Vector2(34, 48), tag + " is the 34 × 48 bullet", x.size)
				check(x.blast == Vector2(116, 110), tag + " has the common blast", x.blast)
				for o in x.origins:
					var lying := Rect2(o - Vector2(24, 17), Vector2(48, 34))
					var near_gun := boxes.filter(func(q: Rect2) -> bool: return q.has_point(o))
					if not near_gun.is_empty():
						check(near_gun.any(func(q: Rect2) -> bool: return q.grow(0.5).encloses(lying)), tag + " waits inside its cannon", lying)
			s.free()
	check(bullets >= 15 and cannons >= 12, "bullets and cannons checked", [bullets, cannons])
