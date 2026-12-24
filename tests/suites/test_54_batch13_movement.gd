extends TestSuite
## Batch 13, reference L43 (docs/research/batch13_l43_measured.md): Nib hardly weighs anything. The way he sinks and rises (ControlRule phys_*,
## phys_stop_time, phys_rise, fire_rise), the picture of a tall room that looks ahead or goes on by itself (Stage.view_ahead, view_drive), and the
## bot commands `down` and `up`.

const TOP := -2880.0
const LEDGE := Rect2(600, -2700, 96, 48)       ## High up in the room.
const BLOCK := Rect2(600, 528, 96, 48)         ## Down at its bottom.
const FLOOR := Rect2(0, 672, 1296, 48)


func before_each() -> void:
	release_all()
	await super()


func _stage(rules: Array, solids: Array[Rect2], spawn: Vector2, props := {}) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	s.room_top = TOP
	for k: String in props:
		s.set(k, props[k])
	var t := RectTerrain.new()
	t.solids = solids
	s.add_child(t)
	for i in rules.size():
		var c := ControlRule.new()
		c.name = "Rule%d" % i
		c.show_cue = false
		c.apply_base = i == 0
		for k: String in rules[i]:
			c.set(k, rules[i][k])
		s.add_child(c)
	world.add_child(s)
	await frames(6)
	return s


func _sink(more := {}) -> Dictionary:
	var d := {"phys_run_speed": 450.0, "phys_gravity": 640.0, "phys_max_fall": 107.0, "phys_jump_velocity": -554.0, "phys_stop_time": 0.25}
	d.merge(more, true)
	return d


func _rise(more := {}) -> Dictionary:
	return _sink({"phys_rise": 230.0, "phys_rise_max": 255.0}).merged(more, true)


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


func test_he_sinks_at_his_top_speed_and_a_long_fall_does_not_kill() -> void:
	var s := await _stage([_sink()], [LEDGE, FLOOR], Vector2(648, -2700))
	var p := s.player
	hold_dir(1)
	await until(func() -> bool: return not p.is_on_floor(), 60)
	hold_dir(0)
	await frames(20)
	near(p.velocity.y, 107.0, 0.1, "top speed after a third of a second")
	var y0 := p.global_position.y
	await frames(60)
	near(p.global_position.y - y0, 107.0, 0.5, "107 pt in a second")
	press("jump")
	await frames(10)
	release("jump")
	near(p.velocity.y, 107.0, 0.1, "Jump does nothing in the air")
	p.global_position.y = 400.0
	check(await until(func() -> bool: return p.is_on_floor(), 240), "down")
	await frames(5)
	eq(s.deaths, 0, "alive")
	await _free(s)


func test_his_jump_is_high_and_slow() -> void:
	var s := await _stage([_sink()], [FLOOR], Vector2(648, 672))
	var p := s.player
	press("jump")
	await frames(6)
	release("jump")
	var top := 672.0
	var at := 6
	for i in 90:
		await frames(1)
		if p.global_position.y < top - 0.01:
			top = p.global_position.y
			at = i + 7
	near(672.0 - top, 240.0, 3.0, "five cells, also with a short press")
	near(float(at), 52.0, 2.0, "0.87 s to the top")
	await _free(s)


func test_steering_glides_out_on_the_ground_and_in_the_air() -> void:
	for air: bool in [false, true]:
		var s := await _stage([_sink()], [FLOOR], Vector2(300, 672))
		var p := s.player
		if air:
			p.global_position.y = 200.0
			await frames(2)
		hold_dir(1)
		await frames(20)
		near(p.velocity.x, 450.0, 0.1, "full speed")
		hold_dir(0)
		var x0 := p.global_position.x
		await frames(16)
		near(p.global_position.x - x0, 52.0, 5.0, "he glides on")
		eq(p.velocity.x, 0.0, "and stands after 0.25 s")
		hold_dir(1)
		await frames(10)
		hold_dir(-1)
		await frames(2)
		near(p.velocity.x, -450.0, 0.1, "a turn is at once")
		await _free(s)


func test_rising_waits_for_him_and_then_has_a_top_speed() -> void:
	var s := await _stage([_rise()], [BLOCK, FLOOR], Vector2(648, 528))
	var p := s.player
	await frames(60)
	eq(p.global_position.y, 528.0, "he stands")
	eq(p.pull_accel, 0.0, "nothing pulls him yet")
	press("jump")
	await frames(3)
	release("jump")
	await frames(27)
	near(528.0 - p.global_position.y, 0.5 * 230.0 * 0.25, 3.0, "Jump only lets go")
	await frames(60)
	near(p.velocity.y, -255.0, 0.1, "top speed")
	await _free(s)


func test_rising_over_an_edge_and_under_a_ceiling() -> void:
	var s := await _stage([_rise()], [BLOCK, FLOOR, Rect2(48, 0, 1200, 48)], Vector2(648, 528))
	var p := s.player
	hold_dir(1)
	await until(func() -> bool: return p.pull_accel > 0.0, 60)
	near(p.global_position.x, 718.0, 8.0, "over the edge")
	near(p.global_position.y, 528.0, 1.0, "at the height of the edge")
	hold_dir(0)
	check(await until(func() -> bool: return p.is_hanging(), 300), "he hangs")
	near(p.global_position.y, 48.0 + 36.0, 1.0, "head at the ceiling")
	var z := TriggerZone.new()
	z.rect = Rect2(0, 48, 1296, 60)
	z.require = TriggerZone.Require.CEILING
	s.add_child(z)
	await frames(6)
	eq(z.fire_count, 1, "a ceiling zone knows him")
	press("jump")
	await frames(10)
	release("jump")
	near(p.global_position.y, 84.0, 1.0, "Jump does nothing")
	var x0 := p.global_position.x
	hold_dir(-1)
	await frames(30)
	near(p.global_position.x, x0 - 225.0, 12.0, "he walks along it")
	await _free(s)


func test_without_the_wait_he_is_lifted_off_the_floor() -> void:
	var s := await _stage([_rise({"rise_holds": false})], [BLOCK, FLOOR], Vector2(648, 528))
	await frames(60)
	check(s.player.global_position.y < 450.0, "up without a button")
	await _free(s)


func test_he_turns_over_in_the_middle_of_a_life_and_a_new_life_starts_as_the_first() -> void:
	var up := {"trigger_rect": Rect2(0, -2400, 1296, 40), "fire_rise": 1, "phys_rise": 230.0, "phys_rise_max": 255.0}
	var down := {"trigger_rect": Rect2(0, -2640, 1296, 40), "fire_rise": 0, "enabled": true}
	var s := await _stage([_sink(), up], [LEDGE, FLOOR], Vector2(648, -2700))
	var p := s.player
	hold_dir(1)
	await frames(30)
	hold_dir(0)
	check(await until(func() -> bool: return p.pull_accel > 0.0, 300), "it turns over")
	near(p.velocity.y, 107.0, 8.0, "his speed is not touched")
	await frames(27)
	near(p.velocity.y, 0.0, 12.0, "half a second to stop")
	await frames(90)
	near(p.velocity.y, -255.0, 0.1, "and up")
	p.die(&"hazard")
	await until(func() -> bool: return p.is_active(), 120)
	await frames(10)
	eq(p.rise_accel, 0.0, "a new life sinks")
	eq(p.pull_accel, 0.0, "nothing pulls")
	eq(p.global_position, Vector2(648, -2700), "he stands on his ledge")
	hold_dir(1)
	await frames(30)
	hold_dir(0)
	check(await until(func() -> bool: return p.pull_accel > 0.0, 300), "the line works again")
	s.restart()
	await frames(10)
	eq([p.rise_accel, p.pull_accel, p.global_position], [0.0, 0.0, Vector2(648, -2700)], "Restart too")
	await _free(s)
	s = await _stage([_rise(), down], [BLOCK, FLOOR], Vector2(648, 528))
	p = s.player
	press("jump")
	await frames(2)
	release("jump")
	await frames(20)
	p.global_position.y = -2500.0
	check(await until(func() -> bool: return p.pull_accel <= 0.0, 300), "the other way round")
	await frames(60)
	near(p.velocity.y, 107.0, 0.1, "he sinks")
	s.restart()
	await frames(10)
	eq([p.rise_accel, p.pull_accel, p.global_position], [230.0, 0.0, Vector2(648, 528)], "and starts as one who rises")
	await _free(s)


func test_the_picture_looks_ahead() -> void:
	var s := await _stage([_sink()], [LEDGE, FLOOR], Vector2(648, -2200), {"view_ahead": 120.0})
	var p := s.player
	p.global_position.y = -1500.0
	await frames(3)
	near(s.camera.position.y - p.global_position.y, 102.0, 3.0, "more of what is under him")
	(s.get_node("Rule0") as ControlRule).phys_rise = 230.0
	p.set_rise(230.0, 255.0)
	await frames(10)
	check(s.camera.position.y - p.global_position.y > 40.0, "it glides")
	await frames(60)
	near(s.camera.position.y - p.global_position.y, -138.0, 5.0, "more of what is over him")
	await _free(s)


func test_the_picture_goes_on_by_itself_and_leaves_him_behind() -> void:
	var s := await _stage([_rise()], [BLOCK, FLOOR, Rect2(48, -200, 1200, 48)], Vector2(648, 528), {"view_drive": -255.0})
	var p := s.player
	await frames(60)
	eq(s.camera.position.y, 360.0, "it waits for him")
	press("jump")
	await frames(2)
	release("jump")
	check(await until(func() -> bool: return p.is_hanging(), 400), "he is caught under a ceiling")
	var c0 := s.camera.position.y
	await frames(30)
	near(s.camera.position.y - c0, -127.5, 2.0, "it goes on")
	eq(s.deaths, 0, "while he is in it")
	check(await until(func() -> bool: return s.deaths == 1, 200), "out of the picture he dies")
	await until(func() -> bool: return p.is_active(), 120)
	await frames(30)
	eq(s.camera.position.y, 360.0, "a new life starts below")
	eq(s.deaths, 1, "alive")
	press("jump")
	await frames(2)
	release("jump")
	await until(func() -> bool: return p.is_hanging(), 400)
	await frames(30)
	p.set_rise(0.0)
	var c1 := s.camera.position.y
	await frames(3)
	near(s.camera.position.y, c1, 20.0, "turned over: no jump of the picture")
	await frames(90)
	near(s.camera.position.y, p.global_position.y - 18.0, 3.0, "and it is with him again")
	eq(s.deaths, 1, "alive")
	await _free(s)


func test_the_bot_waits_for_a_height() -> void:
	eq(SolutionBot.check_syntax(["down -100", "up 20.5"]).size(), 0, "syntax")
	eq(SolutionBot.check_syntax(["down", "up x"]).size(), 2, "one number each")
	var s := await _stage([_sink()], [LEDGE, FLOOR], Vector2(648, -2700))
	var bot := SolutionBot.new(world.get_tree(), s)
	await bot.run(PackedStringArray(["to 720", "down -2500", "dir 0"]))
	near(s.player.global_position.y, -2500.0 + 107.0 * 2.0, 8.0, "stopped there (and 120 frames for the door)")
	await _free(s)
	s = await _stage([_rise()], [BLOCK, FLOOR], Vector2(648, 528))
	bot = SolutionBot.new(world.get_tree(), s)
	var r: Dictionary = await bot.run(PackedStringArray(["jump 4", "up 300"]))
	eq(r.failed_at, -1, "both ways")
	check(s.player.global_position.y < 300.0, "higher")
	await _free(s)


func test_the_bot_glides_to_a_place() -> void:
	eq(SolutionBot.check_syntax(["glide 100"]).size(), 0, "syntax")
	for speed: Vector2 in [Vector2(600, 0.33), Vector2(300, 0.17)]:
		var s := await _stage([_sink({"phys_run_speed": speed.x, "phys_stop_time": speed.y})], [LEDGE, FLOOR], Vector2(648, -2700))
		var p := s.player
		p.global_position = Vector2(200, -2600)
		var bot := SolutionBot.new(world.get_tree(), s)
		for x: float in [900.0, 860.0, 850.0, 400.0]:
			var r: Dictionary = await bot.run(PackedStringArray(["glide %d" % int(x)]))
			eq(r.failed_at, -1, "he comes to rest")
			near(p.global_position.x, x, speed.x / 60.0 + 0.5, "at %d" % int(x))
		await _free(s)


func test_all_of_it_is_off_by_default() -> void:
	var c := ControlRule.new()
	eq([c.phys_stop_time, c.phys_rise, c.phys_rise_max, c.fire_rise, c.fire_stop_time], [0.0, 0.0, 0.0, -1, 0.0], "rule")
	c.free()
	var s := await _stage([], [FLOOR], Vector2(648, 672))
	eq([s.view_ahead, s.view_drive, s.player.rise_accel, s.player.rule_stop_time], [0.0, 0.0, 0.0, 0.0], "stage and Nib")
	s.player.global_position.y = -1000.0
	await frames(2)
	near(s.camera.position.y, s.player.global_position.y - 18.0, 12.0, "he is in the middle")
	hold_dir(1)
	await frames(10)
	hold_dir(0)
	await frames(6)
	near(s.player.velocity.x, 0.0, 0.1, "P-S2 stops in 0.09 s")
	await _free(s)
