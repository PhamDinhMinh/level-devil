extends TestSuite
## Level 049·4 "Not You" (docs/research/batch17_l049_design.md R49-4): slabs under the ceiling hunt whoever stands still: him in life 1, the ghost in
## life 2 on until it is gone. One lying slab is the step over the wall; a slab that lands on the ghost shatters.

const SlabT := preload("res://traps/hunting_slab.gd")
const GhostT := preload("res://traps/ghost.gd")
const SCENE := "res://scenes/stages/l049/s04.tscn"


func before_each() -> void:
	release_all()
	await super()


func _fixture(nodes: Array) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(300, 576)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 0, 1296, 240), Rect2(0, 240, 48, 480), Rect2(1248, 240, 48, 480), Rect2(48, 576, 1200, 144)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(3)
	return s


func _slab(p := {}) -> HuntingSlab:
	var n := SlabT.new()
	n.name = "Slab"
	n.rect = Rect2(264, 240, 72, 48)
	n.range_x = Vector2(96, 1200)
	for k: String in p:
		n.set(k, p[k])
	return n


func _control(s: Stage) -> bool:
	return await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 400) >= 0


func _level() -> Stage:
	return await add_stage(SCENE)


func _solution() -> PackedStringArray:
	return WorldRegistry.level_def(49).stages[3].solution


func test_a_slab_follows_him_and_falls_on_whoever_stands_still_under_it() -> void:
	var n := _slab()
	var s := await _fixture([n])
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x >= 700.0, 200)
	check(n.cx > 300.0 and n.cx < s.player.global_position.x, "it follows him, slower than he runs (slab %.0f, Nib %.0f)" % [n.cx, s.player.global_position.x])
	hold_dir(0)
	var died := [0]
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: if c == &"crush": died[0] += 1)
	var fired := await until(func() -> bool: return n.dropping, 90)
	check(fired >= 0 and fired >= 14, "it falls once he has stood 0.25 s under it (%d f after he stopped)" % fired)
	var hit := await until(func() -> bool: return died[0] > 0, 60)
	check(hit >= 0 and hit >= 28, "whoever stays is crushed, about 0.56 s into the fall (%d f)" % hit)
	check(await _control(s), "control returns")
	check(not n.dropping and not n.lying and is_equal_approx(n.body.position.y, 0.0), "a death puts the slab back under the ceiling")
	s.queue_free()


func test_a_slab_that_he_steps_out_from_under_lies_as_a_step_and_never_rises() -> void:
	var n := _slab()
	var s := await _fixture([n])
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x >= 600.0, 200)
	hold_dir(0)
	await until(func() -> bool: return n.dropping, 90)
	hold_dir(-1)
	await frames(20)
	hold_dir(0)
	var landed := await until(func() -> bool: return n.lying, 60)
	check(landed >= 0 and s.player.is_active(), "he stepped aside: it lies, he lives")
	near(n.current_rect().end.y, 576.0, 0.5, "on the floor")
	eq(n.state, TrapBase.State.AFTER, "and is done for the life")
	hold_dir(1)
	await frames(30)
	await until(func() -> bool: return s.player.is_on_floor(), 60)
	jump(8)
	await until(func() -> bool: return s.player.is_on_floor() and s.player.global_position.y < 560.0, 90)
	near(s.player.global_position.y, 528.0, 1.0, "it is a 48 pt step he stands on")
	hold_dir(0)
	s.queue_free()


func test_a_slab_hunts_the_ghost_and_shatters_on_it_and_hunts_him_once_the_ghost_is_gone() -> void:
	var g := GhostT.new()
	g.name = "Ghost"
	g.hunted = true
	var n := _slab({"hunts": NodePath("../Ghost")})
	var s := await _fixture([g, n])
	# life 1: he stands at x 600 and is crushed there
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x >= 600.0, 200)
	hold_dir(0)
	await until(func() -> bool: return not s.player.is_active(), 120)
	check(await _control(s), "life 1 ends under the slab, control returns")
	# life 2: he goes the other way and stands still at once; the slab goes for the ghost, not for him
	hold_dir(-1)
	await frames(30)
	hold_dir(0)
	await until(func() -> bool: return g.is_showing(), 60)
	await frames(40)
	check(s.player.is_active() and not n.dropping, "he stands still 0.67 s and nothing falls on him while the ghost lives")
	var fell := await until(func() -> bool: return n.dropping, 200)
	check(fell >= 0 and absf(n.cx - 600.0) < 40.0, "the slab falls where the ghost stops (x %.0f)" % n.cx)
	await until(func() -> bool: return n.gone or n.lying, 60)
	check(n.gone and not n.body.visible, "it lands on the ghost and shatters")
	check(s.player.is_active(), "he is alive")
	s.queue_free()
	# and a slab that is left hunts him from the moment the ghost is gone
	g = GhostT.new()
	g.name = "Ghost"
	g.hunted = true
	n = _slab({"hunts": NodePath("../Ghost")})
	s = await _fixture([g, n])
	hold_dir(1)
	await frames(50)
	hold_dir(0)
	s.player.die(&"test")                      # a life with no stop: the ghost never calls the slab
	check(await _control(s), "control returns")
	await until(func() -> bool: return g.phase == Ghost.Phase.DONE, 200)
	check(not n.dropping and not n.lying, "the ghost of a life without a stop wastes no slab")
	var died := [0]
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: if c == &"crush": died[0] += 1)
	var t := await until(func() -> bool: return died[0] > 0, 120)
	check(t >= 0, "now it goes for him, who has been standing still since the ghost ended")
	s.queue_free()


func test_two_slabs_never_land_on_one_spot() -> void:
	var a := _slab({"range_x": Vector2(96, 1200)})
	a.name = "A"
	var b := _slab({"range_x": Vector2(96, 1200), "rect": Rect2(900, 240, 72, 48)})
	b.name = "B"
	var s := await _fixture([a, b])
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x >= 600.0, 200)
	hold_dir(0)
	await until(func() -> bool: return a.dropping or b.dropping, 90)
	hold_dir(-1)                                            # and he keeps walking: a stop would call the other one
	await until(func() -> bool: return a.lying or b.lying, 60)
	await frames(30)
	hold_dir(0)
	check((a.lying != b.lying) and not (a.dropping or b.dropping), "one lies, the other waits")
	s.queue_free()


func test_the_solution_clears_after_a_life_whose_ghost_wastes_a_slab() -> void:
	var s := await _level()
	var b := s.get_node("SlabB") as HuntingSlab
	var c := s.get_node("SlabC") as HuntingSlab
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 665|hop|to 900|dir 0|wait 120".split("|")))     # a stop at 900: crushed there
	check(bot.deaths == 1, "life 1: he stands still at 900 and is crushed")
	check(await _control(s), "control returns")
	var again := SolutionBot.new(get_tree(), s)
	var r := await again.run(_solution())
	check(r.ok and again.deaths == 0, "life 2: the solution clears while its ghost calls a slab down on itself", r)
	check(b.gone != c.gone, "one of the two slabs shattered on the ghost (B %s, C %s)" % [b.gone, c.gone])
	s.queue_free()


func test_standing_still_anywhere_in_range_ends_within_ten_seconds() -> void:
	var s := await _level()
	runner.timeout_frames = maxi(runner.timeout_frames, 60 * 60)
	for x in [300.0, 500.0, 900.0, 1030.0]:
		var bot := SolutionBot.new(get_tree(), s)
		var route := ["dir r", "to %d" % int(x), "dir 0", "wait 600"]
		if x > 672.0:
			route = ["dir r", "to 665", "hop", "to %d" % int(x), "dir 0", "wait 600"]
		var f0 := Engine.get_physics_frames()
		var died := [-1]
		var see := func(_s: Stage, _c: StringName) -> void: if died[0] < 0: died[0] = Engine.get_physics_frames() - f0
		s.player_died.connect(see)
		await bot.run(PackedStringArray(route))
		s.player_died.disconnect(see)
		check(died[0] >= 0 and died[0] < 600, "standing at x %.0f: a slab ends it within 10 s (%d f)" % [x, died[0]])
		check(await _control(s), "control returns")
		s.restart()
		await _control(s)
	s.queue_free()
