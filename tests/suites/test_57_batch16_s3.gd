extends TestSuite
## Level 046·3 "Spring Cleaning" (docs/research/batch16_l46_measured.md R46-3): fly_spring and turning_niche on the real stage. Nothing kills here, so
## what is tested is that he always gets up again: a pilot that looks at the springs climbs from wherever a player has got himself to.

const Fly := preload("res://traps/fly_spring.gd")
const Niche := preload("res://traps/turning_niche.gd")


func after_each() -> void:
	release_all()
	await super()


func _stage() -> Stage:
	for c in world.get_children():
		c.queue_free()
	await frames(2)
	return await add_stage(WorldRegistry.level_def(46).stages[2].scene)


func _bot(s: Stage) -> SolutionBot:
	return SolutionBot.new(get_tree(), s)


## Plays `lines` and comes back at once (a run that ends without a door would wait two more seconds for it).
func _play(s: Stage, lines: PackedStringArray) -> void:
	await _bot(s).run(lines + PackedStringArray(["flag none"]))


func _solution() -> PackedStringArray:
	return QaSpec.solution(WorldRegistry.level_def(46).stages[2])


func _spring(s: Stage, n: String) -> Fly:
	return s.get_node(n) as Fly


## Steers by what is on the screen, like a player who knows the tower. `lag`: frames he is late.
class Pilot:
	var suite: TestSuite
	var s: Stage
	var lag := 0
	var last := ""            ## The spring that threw him last; "" = he has stood on ground since.
	var lowest := -INF        ## The deepest he fell after `run` began.
	var done := false
	var goal: Fly             ## The spring of the row he is on his way to.
	var near := false         ## Thrown by the row close enough to the block that turns.
	var _dirs: Array[int] = []

	func _init(t: TestSuite, st: Stage, late := 0) -> void:
		suite = t
		s = st
		lag = late
		s.cleared.connect(func(_x: Stage) -> void: done = true)
		for n in s.get_children():
			if n is Fly:
				n.triggered.connect(func(x: TrapBase) -> void:
					last = x.name
					goal = null
					near = last.begins_with("Row") and absf(s.player.global_position.x - 525.0) < 55.0)

	func spring(n: String) -> Fly:
		return s.get_node(n) as Fly

	func hold(d: int) -> void:
		_dirs.append(d)
		var now: int = _dirs[maxi(0, _dirs.size() - 1 - lag)]
		for a: Array in [["move_left", now < 0], ["move_right", now > 0]]:
			if a[1]:
				Input.action_press(a[0])
			else:
				Input.action_release(a[0])

	func toward(x: float, slop := 4.0) -> int:
		var d := x - s.player.global_position.x
		return 0 if absf(d) <= slop else (1 if d > 0.0 else -1)

	## Over a spring that throws where he looks: turn to `look` just before he is on it.
	func onto(n: String, look := 0, by := 0.0) -> int:
		var p := s.player
		var up := spring(n).at.y - p.global_position.y
		if look != 0 and p.velocity.y > 0.0 and up < 16.0 + 7.0 * lag and up > -4.0:
			return look
		return toward(spring(n).at.x + by)

	func row() -> Array:
		return ["Row1", "Row2", "Row3", "Row4"].map(func(n: String) -> Fly: return spring(n))

	func run(max_frames: int) -> int:
		var p := s.player
		var stood := 0
		var jump := 0
		for f in max_frames:
			if done:
				suite.release_all()
				return f
			var x := p.global_position.x
			var y := p.global_position.y
			lowest = maxf(lowest, y)
			stood = stood + 1 if p.is_on_floor() else 0
			var want_jump := false
			if stood >= 2:
				last = ""
			if stood >= 1 and y > 570.0:                       # on the floor
				var quick := spring("Quick").here
				var to := 668.0 if quick else (864.0 if x > 560.0 else 432.0)
				var gap := absf(x - to)
				hold(toward(to) if gap > 34.0 else (1 if x > to else -1))
				want_jump = p.is_on_wall() or (gap > 34.0 and gap < 56.0)
			elif stood >= 1 and absf(y - 48.0) < 3.0:          # on a ledge: wait for the row
				var left := x < 648.0
				var n := "LedgeL" if left else "LedgeR"
				var gap2 := absf(x - spring(n).at.x)
				var good := row().any(func(r: Fly) -> bool:
					var then: float = r.at.x + r.drift * r.way * 1.1
					return then > 500.0 and then < 540.0 if left else then < 830.0 and then > 770.0)
				if gap2 < 44.0:
					hold(1 if left else -1)
				elif gap2 > 60.0:
					hold(toward(spring(n).at.x))
				else:
					hold(0)
					want_jump = good
			elif stood >= 1 and stood < 200 and p.is_on_floor():
				hold(1 if x < 648.0 else -1)                   # on a block or a plate: off it, to the middle
				if last == "" and stood == 30:
					want_jump = true
			else:
				hold(_air(x, y))
			if want_jump and jump <= 0:
				jump = 12
			jump -= 1
			if jump > 2:
				Input.action_press("jump")
			else:
				Input.action_release("jump")
			await suite.frames(1)
		suite.release_all()
		return -1

	func _air(x: float, y: float) -> int:
		var niche := s.get_node("Niche") as Niche
		match last:
			"":
				if y > 480.0:
					return onto("Quick" if spring("Quick").here else ("ShortFloor" if x > 648.0 else "LongFloor"), 0 if spring("Quick").here or x > 648.0 else 1)
				if y > -20.0 and y < 48.0 and (x < 480.0 or x > 816.0):
					return toward(408.0 if x < 648.0 else 888.0)
				return toward(560.0) if y < -110.0 else toward(700.0)
			"LongFloor":
				return onto("LongBlock", -1)
			"Quick":
				return toward(850.0)
			"LongBlock":
				return toward(446.0 if x < 690.0 else (752.0 if y > 60.0 else 850.0))
			"ShortFloor":
				return onto("Short1")
			"Short1":
				return onto("Short2")
			"Short2":
				return onto("Short3")
			"Short3":
				return toward(850.0)                           # along the end of the ledge, and over it
			"LedgeL", "LedgeR", "Row1", "Row2", "Row3", "Row4":
				if near and (s.player.velocity.y < 0.0 or y < -245.0):
					return toward(507.0) if y > -268.0 and s.player.velocity.y < 0.0 else toward(458.0)
				if goal == null:                                # chosen once, as he leaves the last one
					for r: Fly in row():
						if r.name != last and not r.down and (goal == null or _far(r, x) < _far(goal, x)):
							goal = r
				return toward(goal.at.x)
			"Turner":
				var t := spring("Turner")
				if t.sideways:
					if s.player.velocity.y < 0.0 or y < -236.0:
						return toward(507.0)
					return -1
				return onto("Long", -1)
			"Long":
				return onto("Middle")
			"Middle":
				return onto("Right" if niche.side > 0 else "Left")
			"Right", "Left":
				var mine := 1 if last == "Right" else -1
				if niche.side == mine:
					return toward(648.0 + 24.0 * mine)
				return onto("Middle") if y > -810.0 else toward(648.0 + 66.0 * mine)
		return 0

	## How much he would rather have another spring of the row: near the block that turns, but no farther than one throw.
	func _far(r: Fly, x: float) -> float:
		var then := r.at.x + r.drift * r.way * 0.6
		var reach := 165.0 if last.begins_with("Row") else 112.0
		return absf(then - 515.0) + 10.0 * maxf(0.0, absf(then - x) - reach)


func test_a_spring_throws_once_until_he_has_touched_something_else() -> void:
	var s := await _stage()
	await _play(s, PackedStringArray(["to 806", "jump 10", "aim 862", "launched", "dir l", "to 812", "aim 804", "launched", "dir 0"]))
	var one := _spring(s, "Short1")
	check(one.trigger_count == 1 and one.down, "thrown once, and it is down")
	check(not _spring(s, "ShortFloor").down, "the one before is up again")
	check(await until(func() -> bool: return s.player.is_on_floor(), 120) >= 0, "he comes down")
	check(one.is_standing_on(s.player) and one.trigger_count == 1, "on the flat spring, and it does not throw him")
	await frames(120)
	check(one.down and s.player.is_on_floor(), "waiting does not help")
	Input.action_press("move_left")
	check(await until(func() -> bool: return not one.down, 60) >= 0, "the block beside it is enough")
	release_all()


func test_the_long_spring_throws_the_way_he_looks() -> void:
	for look: int in [1, -1]:
		var s := await _stage()
		await _play(s, PackedStringArray(["to 490", "jump 10", "to 430", "dir %s" % ("r" if look > 0 else "l"), "wait 2", "dir 0", "launched", "wait 3", "dir 0"]))
		check(s.player.facing == look and (s.player.global_position.x - 432.0) * look > 0.0, "looking %d: thrown that way" % look, s.player.global_position.x)
		var top := [INF]
		await until(func() -> bool:
			top[0] = minf(top[0], s.player.global_position.y)
			return s.player.velocity.y > 100.0, 120)
		check(top[0] < 260.0 if look > 0 else top[0] > 370.0, "looking %d: highest %.0f" % [look, top[0]])


func test_the_block_turns_and_throws_across_then_turns_back() -> void:
	var s := await _stage()
	var at := _solution().find("up -420")
	await _play(s, _solution().slice(0, at + 1))
	var t := _spring(s, "Turner")
	await frames(20)
	check(t.sideways and t.pad_rect().position.x == 480.0, "the spring points across", t.pad_rect())
	s = await _stage()
	await _play(s, _solution().slice(0, _solution().find("down -230") + 3))
	t = _spring(s, "Turner")
	check(t.trigger_count == 2 and s.player.velocity.x > 500.0, "thrown across", s.player.velocity)
	await frames(20)
	check(not t.sideways and t.pad_rect().position == Vector2(444, -250), "and it stands as before")


func test_the_row_turns_at_every_bounce_and_begins_the_same_in_every_life() -> void:
	var s := await _stage()
	var r := _spring(s, "Row3")
	await until(func() -> bool: return s.player.input_enabled, 120)
	await frames(60)
	var first := r.at.x
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 240)
	await frames(60)
	check(absf(r.at.x - first) < 2.5, "the same after a death", [first, r.at.x])
	s = await _stage()
	await _play(s, _solution().slice(0, _solution().find("up -275")))
	check(["Row1", "Row2", "Row3", "Row4"].all(func(n: String) -> bool: return _spring(s, n).way == -1), "all four go the other way")


func test_the_niche_turns_away_on_both_sides_and_waits_three_seconds() -> void:
	var s := await _stage()
	var n := s.get_node("Niche") as Niche
	var p := s.player
	var door := s.exits()[0]
	await until(func() -> bool: return p.input_enabled, 120)
	for side: int in [1, -1]:
		check(n.side == side and door.enabled and signf(door.position.x - 648.0) == side, "open on side %d" % side)
		p.global_position = Vector2(648.0 - 150.0 * side, -900.0)
		p.velocity = Vector2.ZERO
		await frames(4)
		check(n.side == side, "behind the wall nothing happens")
		p.global_position = Vector2(648.0 + 150.0 * side, -900.0)
		p.velocity = Vector2.ZERO
		await frames(3)
		check(n.side == -side and not door.enabled, "in front of it: it turns away, and is shut while it turns")
		p.global_position = Vector2(648.0 - 150.0 * side, 400.0)
		await frames(20)
		check(door.enabled and signf(door.position.x - 648.0) == -side, "open on the other side")
		await frames(150)
		p.global_position = Vector2(648.0 - 150.0 * side, -900.0)
		await frames(3)
		check(n.side == -side, "within three seconds it stays")
		p.global_position = Vector2(648.0, 400.0)
		await frames(20)


func test_the_floor_spring_comes_with_the_first_ledge() -> void:
	var s := await _stage()
	var q := _spring(s, "Quick")
	check(not q.here and not q.body.visible, "not there at first")
	await _play(s, _solution().slice(0, _solution().find("aim 410") + 2))
	await frames(20)
	check(q.here and q.body.visible and not q.pad.disabled, "there once he has used a ledge")
	release_all()
	s.restart()
	await frames(5)
	check(not q.here and q.pad.disabled, "gone after a Restart")


func test_both_ways_lead_up_for_a_quick_and_a_slow_player() -> void:
	runner.timeout_frames = 60 * 60 * 20
	for from: float in [470.0, 830.0]:
		for lag in 4:
			var s := await _stage()
			await _play(s, PackedStringArray(["to %d" % from, "dir 0"]))
			var pilot := Pilot.new(self, s, lag)
			var n := await pilot.run(60 * 90)
			check(n >= 0 and s.deaths == 0, "from x %d, %d frames late: at the door" % [from, lag], n)
			metric("046_s3_climb_%s_lag%d_s" % ["left" if from < 648.0 else "right", lag], n / 60.0)
	var s2 := await _stage()
	await _play(s2, _solution().slice(0, _solution().find("up -275")))       # up to the row, and then he falls past everything
	s2.player.global_position = Vector2(680.0, 300.0)
	s2.player.velocity = Vector2.ZERO
	var again := Pilot.new(self, s2)
	metric("046_s3_second_climb_s", (await again.run(60 * 90)) / 60.0)


func test_he_gets_up_again_from_anywhere() -> void:
	runner.timeout_frames = 60 * 60 * 60
	var worst := 0
	var falls := 0
	var sol := _solution()
	for k in 48:
		var s := await _stage()
		var rng := RandomNumberGenerator.new()
		rng.seed = 4600 + k
		await _play(s, sol.slice(0, rng.randi_range(0, sol.size() - 6)))        # as far as he knew the way …
		var pilot := Pilot.new(self, s, k % 4)
		for j in rng.randi_range(3, 12):                                      # … then any keys at all
			var d := rng.randi_range(-1, 1)
			release_all()
			if d != 0:
				Input.action_press("move_left" if d < 0 else "move_right")
			if rng.randf() < 0.4:
				Input.action_press("jump")
			await frames(rng.randi_range(5, 45))
		release_all()
		var n := await pilot.run(60 * 90)
		check(s.deaths == 0 and n >= 0, "try %d: up again without a Restart" % k, {"at": s.player.global_position, "last": pilot.last, "frames": n})
		worst = maxi(worst, n)
		falls += 1 if pilot.lowest > 570.0 else 0
	metric("046_s3_worst_s", worst / 60.0)
	metric("046_s3_from_the_floor", falls)
