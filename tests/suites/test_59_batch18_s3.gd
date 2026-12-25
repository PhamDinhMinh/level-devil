extends TestSuite
## Level 047·3 "Hot Air": columns of air (Wind.lift): one lifts, one presses down, one breathes once he has entered it.

func after_each() -> void:
	release_all()
	await super()


func _stage() -> Stage:
	var s: Stage = await add_stage(WorldRegistry.level_def(47).stages[2].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


func test_the_first_column_lifts_at_its_rate_to_its_rise_and_he_bobs_at_its_top() -> void:
	var s := await _stage()
	var p := s.player
	var y0 := p.global_position.y
	hold_dir(1)
	await until(func() -> bool: return p.global_position.x >= 290.0, 120)
	hold_dir(0)
	await frames(12)
	near(p.velocity.y, -300.0, 1.0, "lifted to 300 pt/s within a third of a second (1800 pt/s²)")
	await until(func() -> bool: return p.global_position.y < -150.0, 240)
	var top := INF
	for k in 90:
		top = minf(top, p.global_position.y)
		await frames(1)
	check(top < -192.0 and top > -240.0, "above the column's top he overshoots a little and falls back in: a bob", top)
	check(p.global_position.y < -100.0, "he hovers around the top", p.global_position.y)
	metric("s3_bob_top_y", snappedf(top, 0.1))
	# and leaves it left onto clean ground: no softlock up there
	hold_dir(-1)
	await until(func() -> bool: return p.is_on_floor(), 300)
	check(p.is_on_floor() and p.is_active() and p.global_position.x < 240.0, "steered out left, he comes down on the clean ground by the start", p.global_position)
	check(y0 > 500.0, "he started from the floor", y0)


func test_the_downdraft_makes_a_jump_low_and_short() -> void:
	var s := await _stage()
	var p := s.player
	# up the first column onto the bait ledge, then a running jump into the downdraft from its end
	hold_dir(1)
	await until(func() -> bool: return p.global_position.x >= 290.0, 120)
	hold_dir(0)
	await until(func() -> bool: return p.global_position.y <= 300.0, 240)
	hold_dir(1)
	await until(func() -> bool: return p.is_on_floor() and p.global_position.x >= 420.0, 240)
	hold_dir(0)
	await frames(20)
	near(p.global_position.y, 336.0, 1.0, "standing on the bait ledge")
	var d := s.get_node("ColD") as Wind
	check(d.rect.has_point(Vector2(560, 300)), "the downdraft stands over the gap")
	hold_dir(1)
	await until(func() -> bool: return p.global_position.x >= 505.0, 120)
	var x0 := p.global_position.x
	var top := p.global_position.y
	press("jump")
	await frames(10)
	release("jump")
	for k in 40:
		top = minf(top, p.global_position.y)
		if p.global_position.y > 340.0 and k > 5:
			break
		await frames(1)
	var rise := 336.0 - top
	check(rise < 50.0, "inside the downdraft the jump is low (under 50 pt, not 60: it is pressed down from its first frame)", rise)
	await until(func() -> bool: return not p.is_active() or p.is_on_floor(), 120)
	hold_dir(0)
	check(not p.is_active(), "it comes down on the teeth under the column (the slam, cap 2000)", p.global_position)
	check(p.global_position.x - x0 < 200.0, "he came down short of the next ledge", p.global_position.x - x0)
	metric("s3_bait_landing_x", snappedf(p.global_position.x, 0.1))


func test_the_last_column_is_quiet_until_entered_then_breathes_on_its_own_clock() -> void:
	var s := await _stage()
	var b := s.get_node("ColB") as Wind
	await frames(60)
	eq(b.state, TrapBase.State.BEFORE, "quiet: nothing has entered it")
	eq(b.lift_now, 0.0, "no lift, no grains before")
	eq(b.grain_count(), 0, "no grains before")
	var bot := SolutionBot.new(get_tree(), s)
	var sd := WorldRegistry.level_def(47).stages[2]
	var sol := sd.solution
	var r := await bot.run(sol.slice(0, sol.find("wait 64") + 1))
	check(bot.deaths == 0, "into it by a jump, out onto the second ledge, and the wait", r)
	check(b.trigger_count == 1, "it started with his entry")
	var f0 := Engine.get_physics_frames()
	# read the breath: the lift sign over the next 2.5 s
	var ups := 0
	var downs := 0
	for k in 150:
		if b.lift_now > 0.0:
			ups += 1
		elif b.lift_now < 0.0:
			downs += 1
		await frames(1)
	near(ups, 90.0, 4.0, "1.5 s of lift in every 2.5 s")
	near(downs, 60.0, 4.0, "1.0 s of pressing down")
	check(b.grain_count() > 0, "grains while it breathes")
	check(Engine.get_physics_frames() - f0 >= 150, "the clock ran")


func test_the_high_way_clears_without_the_wait() -> void:
	var s := await _stage()
	var sd := WorldRegistry.level_def(47).stages[2]
	var sol := sd.solution
	var bot := SolutionBot.new(get_tree(), s)
	# ride the first column, leave it onto the high ledge, over the downdraft's head onto the second ledge, then the breath starts with this first entry
	var high := PackedStringArray("dir r|to 290|dir 0|up 100|dir r|to 430|dir 0|grounded|to 520|jump 8|grounded|dir 0".split("|"))
	var r := await bot.run(high + sol.slice(sol.find("dir r", sol.find("wait 64"))))
	check(r.ok and bot.deaths == 0, "the high way: first column, high ledge, over the downdraft, and the breathing column from its first breath", r)
	var b := s.get_node("ColB") as Wind
	eq(b.trigger_count, 1, "the breathing column was entered once, from the ledge")
