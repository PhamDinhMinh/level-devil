extends TestSuite
## Batch 16, Level 050·1: the floor whose gap goes to where he is going to land (traps/answering_floor.gd), and the stage itself: whatever has happened
## in a life, he can climb again without a Restart.

const Floor := preload("res://traps/answering_floor.gd")
const SCENE := "res://scenes/stages/l050/s01.tscn"

const UP := "dir r|to 226|jump 2|grounded|jump 2|grounded|to 440|dir 0|wait 8|jump 2|dir r|to 888|dir 0|wait 8|jump 2|dir r|grounded|to 1126|jump 2|grounded|jump 2|grounded|dir l|to 1214|jump 2|grounded"
const BY_PILLAR := "|to 716|jump 2|to 262|jump 2|grounded|to 178|dir 0"
const OFF_PILLAR := "|wait 14|jump 2|grounded|dir r|to 184|jump 2|grounded|to 614|jump 2|grounded"
const BY_STEP := "|to 716|jump 2|to 666|dir 0|grounded|wait 60|to 698|jump 2|dir r|grounded"
const LAST := "|to 846|jump 2|grounded|to 1080|dir 0|wait 6|jump 2|dir r|grounded|dir 0|wait 30|dir l|wait 6|dir 0|wait 8|jump 2|dir l|clear"
const BY_LIFT := "|to 200|dir 0|wait 5|dir l|jump 2|to 100|dir 0|grounded|wait 118|dir r|to 118|jump 2|to 166|dir 0|grounded"

## What people do who have not understood it, or do not want to: label, route.
const HABITS := [
	["nothing at all", "wait 300"],
	["holds right", "dir r|wait 600"],
	["holds left", "dir l|wait 600"],
	["holds right and jumps all the time", "dir r|R20:jump 2|wait 25"],
	["holds left and jumps all the time", "dir l|R20:jump 2|wait 25"],
	["jumps on the spot at the start", "R10:jump 2|wait 30"],
	["runs into the first gap", "dir r|to 226|jump 2|grounded|jump 2|grounded|wait 200"],
	["a running jump at the first gap", "dir r|to 226|jump 2|grounded|jump 2|grounded|to 620|jump 2|grounded|wait 60"],
	["a late running jump at the first gap", "dir r|to 226|jump 2|grounded|jump 2|grounded|to 638|jump 2|grounded|wait 60"],
	["hops along the first floor", "dir r|to 226|jump 2|grounded|jump 2|grounded|R12:jump 2|wait 30"],
	["back and forth before the first gap", "dir r|to 226|jump 2|grounded|jump 2|grounded|to 560|dir l|wait 30|dir r|wait 30|dir l|jump 2|wait 60"],
	["jumps on the spot and does not steer", "dir r|to 226|jump 2|grounded|jump 2|grounded|to 500|dir 0|wait 10|jump 2|wait 120"],
	["turns round on the bump", "dir r|to 226|jump 2|grounded|jump 2|grounded|to 440|dir 0|wait 8|jump 2|dir r|to 888|dir 0|wait 8|jump 2|dir r|grounded|dir l|jump 2|wait 90"],
	["straight back down from the second floor", UP + "|dir r|wait 200"],
	["hops along the second floor", UP + "|dir l|R14:jump 2|wait 28"],
	["stands on the step", UP + "|to 716|jump 2|to 666|dir 0|grounded|wait 400"],
	["off the step at once", UP + "|to 716|jump 2|to 666|dir 0|grounded|dir r|wait 200"],
	["jumps on the step", UP + "|to 716|jump 2|to 666|dir 0|grounded|R8:jump 2|wait 40"],
	["straight up from the step to the left", UP + "|to 716|jump 2|to 666|dir 0|grounded|wait 60|jump 2|dir l|wait 120"],
	["stands on the pillar", UP + BY_PILLAR + "|wait 300"],
	["jumps off the pillar to the right", UP + BY_PILLAR + "|jump 2|dir r|wait 120"],
	["jumps on the pillar too early", UP + BY_PILLAR + "|wait 1|jump 2|wait 120"],
	["stays on the block that rose", UP + BY_PILLAR + "|wait 14|jump 2|grounded|wait 200"],
	["stands at the top left", UP + BY_PILLAR + "|wait 14|jump 2|grounded|dir r|to 184|jump 2|grounded|dir 0|wait 300"],
	["starts and goes back at the top", UP + BY_PILLAR + "|wait 14|jump 2|grounded|dir r|to 184|jump 2|grounded|to 400|dir l|wait 200"],
	["runs on at the top", UP + BY_PILLAR + OFF_PILLAR + "|wait 200"],
	["stops before the hole", UP + BY_PILLAR + OFF_PILLAR + "|to 830|dir 0|wait 400"],
	["runs for the first door", UP + BY_STEP + "|to 846|jump 2|grounded|wait 200"],
	["a running jump to the first door", UP + BY_STEP + "|to 846|jump 2|grounded|to 1096|jump 2|grounded|wait 100"],
	["runs after the door", UP + BY_STEP + "|to 846|jump 2|grounded|to 1080|dir 0|wait 6|jump 2|dir r|grounded|dir 0|wait 30|dir l|wait 200"],
]


## A player who has understood the stage: looks at the room in every frame and climbs from wherever he stands.
class Climber:
	var s: Stage
	var aim := NAN            ## in the air: where he wants to come down.
	var way := 0
	var jump := false
	var cleared := false
	var falls := 0
	var used := {}            ## Which ways he has taken.
	var _best := 9999.0
	var by_step := false      ## Up by the step in the middle instead of the pillar.

	func _init(stage: Stage) -> void:
		s = stage
		s.cleared.connect(func(_x: Stage) -> void: cleared = true)

	func gap(n: String) -> Vector2:
		return (s.get_node(n) as Floor).now

	func block(n: String) -> MovingBlock:
		return s.get_node(n) as MovingBlock

	func think() -> void:
		var p := s.player
		way = 0
		jump = false
		if not p.is_active():
			return
		var x := p.global_position.x
		var y := p.global_position.y
		if not p.is_on_floor():
			if not is_nan(aim):
				way = 0 if absf(aim - x) < 5.0 else (1 if aim > x else -1)
			return
		if y > _best + 90.0:
			falls += 1
			_best = y
		_best = minf(_best, y)
		aim = NAN
		if x < 146.0 and y < 575.0 and y > 335.0:
			_lift(x, y)
		elif y > 560.0:
			_bottom(x)
		elif y > 500.0:
			_hop(1, 320.0)
		elif y > 470.0:
			_ground(x)
		elif y > 420.0:
			if x < 1000.0:
				way = 1
			else:
				_hop(1, 1222.0)
		elif y > 370.0:
			way = -1
			if x < 1216.0:
				_hop(-1, 1130.0)
		elif y > 320.0:
			_second(x)
		elif x > 630.0 and y > 230.0:
			_step(x, y)
		elif y > 270.0:
			_pillar(x)
		elif y > 220.0:
			way = 1
			if x > 184.0:
				_hop(1, 262.0)
		else:
			_top(x)

	func _hop(dir: int, to: float) -> void:
		jump = true
		way = dir
		aim = to

	## A jump from a stand: the gap comes here, he comes down beside it.
	func _stand_hop(dir: int, far := 100.0) -> void:
		if absf(s.player.velocity.x) > 1.0:
			return
		jump = true
		aim = s.player.global_position.x + dir * far

	func _lift(x: float, y: float) -> void:
		var l := block("Lift")
		if y > 337.0 or l.offset.y > -239.0:
			way = 0 if absf(x - 96.0) < 8.0 else (1 if x < 96.0 else -1)
			return
		used["lift"] = true
		way = 1
		if x > 116.0:
			_hop(1, 172.0)

	func _bottom(x: float) -> void:
		var l := block("Lift")
		if (s.get_node("Fell") as TrapBase).state == TrapBase.State.BEFORE:
			way = 1 if x < 230.0 else -1
			if x > 222.0 and x < 236.0:
				_hop(1, 262.0)
			return
		if not l._hidden and absf(l.offset.y + 12.0) < 0.5:
			way = -1
			if x < 164.0:
				_hop(-1, 100.0)
		elif absf(x - 190.0) > 6.0:
			way = 1 if x < 190.0 else -1

	func _ground(x: float) -> void:
		var g := gap("Ground")
		if x > 1120.0:
			_hop(1, 1180.0)
		elif x < 336.0 and g.x < 400.0:            # the gap is right at the beginning: a run, and down before the new one
			way = 1
			if x > 318.0:
				_hop(1, 366.0)
		elif x < 340.0 or x > 1080.0:
			way = 1
		elif g.x > x or (x > 880.0 and x < 912.0):
			_stand_hop(1)
		else:
			way = 1

	func _second(x: float) -> void:
		var g := gap("Middle")
		var open: Vector2 = gap("StepFloor")
		if x > 696.0:
			if open.y - open.x > 1.0 and x > 816.0:
				way = -1 if x > 850.0 else 0
				return
			way = -1
			if x < 716.0:
				_hop(-1, 672.0)
		elif x < 266.0 or (g.y < 342.0 and g.x < 245.0 and x < 336.0 and x < g.y + 14.0 and x > g.y - 12.0):
			_hop(-1, 224.0)
		elif g.x == 456.0 and x > 540.0:              # just before the floor that always stays: a running jump sends it on, and he comes down short
			way = -1
			if x < 566.0:
				_hop(-1, 528.0)
		elif g.y < x + 12.0 and g.x > 245.0:
			_stand_hop(-1)
		else:
			way = -1

	func _step(x: float, y: float) -> void:
		if not by_step:
			way = -1
			return
		used["step"] = true
		if y > 240.5:
			way = 0 if absf(x - 672.0) < 6.0 else (1 if x < 672.0 else -1)
			return
		way = 1
		if x > 696.0:
			_hop(1, 850.0)

	func _pillar(x: float) -> void:
		used["pillar"] = true
		var b := block("Pillar")
		if x > 178.0:
			way = -1
		if b.offset.x < -14.0 and b.offset.y < -40.0 and not b._hidden:
			way = 0
			_hop(0, 164.0)
			way = 0

	func _top(x: float) -> void:
		if x < 640.0:
			way = 1
			if x > 610.0:
				_hop(1, 760.0)
			return
		var g := gap("Ahead")
		if x < 1000.0:
			way = 1
			if g.y - g.x > 1.0 and g.x > x - 12.0:
				if g.y - g.x > 56.0:
					way = 1 if g.x - x > 40.0 else (-1 if g.x - x < 20.0 else 0)
				elif x > g.x - 4.0:
					_hop(1, g.y + 40.0)
			elif x > 960.0:
				_last(x)
			return
		_last(x)

	func _last(x: float) -> void:
		var door := (s.get_node("Door") as MovingExit)
		if door.hopping:
			return
		var g := gap("Last")
		var to := door.door.position.x
		var dir := 1 if to > x else -1
		if x < 1008.0 and g.x < 1060.0:                        # the gap is right at the beginning: a run, and down before the new one
			way = 1
			if x > 984.0:
				_hop(1, 1034.0)
			return
		if g.x < to + 6.0 and g.y > to - 6.0:                  # nothing under the door: call the gap away
			_stand_hop(-dir if absf(to - x) < 80.0 else dir, 60.0)
			return
		if (g.x > x and g.x < to) or (g.y < x and g.y > to):
			_stand_hop(dir, 108.0)
		else:
			way = dir


func _press(way: int, jump: bool) -> void:
	for a: Array in [["move_left", way < 0], ["move_right", way > 0], ["jump", jump]]:
		if a[1]:
			Input.action_press(a[0])
		else:
			Input.action_release(a[0])


func _climb(c: Climber, secs: float) -> int:
	var n := int(secs * FPS)
	for i in n:
		if c.cleared:
			_press(0, false)
			return i
		c.think()
		_press(c.way, c.jump)
		await frames(1)
	_press(0, false)
	return -1


func _stage() -> Stage:
	for c in world.get_children():
		c.queue_free()
	await frames(2)
	var s := await add_stage(SCENE)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 180)
	return s


## Any mess, then up without a Restart: nobody is ever stuck, and every piece is ready again.
func test_after_any_mess_he_climbs_again() -> void:
	var seeds := 14
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mess="):
			seeds = int(a.substr(7))
	runner.timeout_frames = seeds * 60 * 130 + 3600
	var rng := RandomNumberGenerator.new()
	var worst := 0.0
	for k in seeds:
		rng.seed = 4600 + k
		var s := await _stage()
		var c := Climber.new(s)
		c.by_step = k % 2 == 1
		var warm := rng.randi_range(0, 900)       # so many frames he plays well, then he does something else
		await _climb(c, warm / 60.0)
		var left := rng.randi_range(600, 1800)
		while left > 0 and not c.cleared:
			var n := rng.randi_range(4, 50)
			_press(rng.randi_range(-1, 1), false)
			var hop := rng.randf() < 0.5
			for i in n:
				if i == 0 and hop:
					Input.action_press("jump")
				if i == 3:
					Input.action_release("jump")
				await frames(1)
			left -= n
		if c.cleared:
			continue
		var from := s.player.global_position
		var f := await _climb(c, 90.0)
		worst = maxf(worst, f / 60.0)
		check(c.cleared, "seed %d: from (%d, %d) up to the door" % [k, from.x, from.y],
			{"at": s.player.global_position, "falls": c.falls, "used": c.used.keys()})
	metric("worst_climb_after_mess_s", worst)


func _bot(s: Stage) -> SolutionBot:
	return SolutionBot.new(get_tree(), s)


## "R20:a|b" = the lines a and b twenty times.
func _lines(route: String) -> PackedStringArray:
	var at := route.find("R")
	if at < 0:
		return PackedStringArray(route.split("|"))
	var head := route.substr(0, at)
	var n := int(route.substr(at + 1, route.find(":", at) - at - 1))
	var rep := route.substr(route.find(":", at) + 1)
	var out := head
	for i in n:
		out += ("" if i == 0 else "|") + rep
	return PackedStringArray(out.split("|"))


func test_both_ways_lead_to_the_door() -> void:
	runner.timeout_frames = 60 * 60
	for way: Array in [["by the pillar", UP + BY_PILLAR + OFF_PILLAR + LAST, 21.0 * 1.25], ["by the step", UP + BY_STEP + LAST, 14.0]]:
		var bot := _bot(await _stage())
		var r := await bot.run(_lines(way[1]))
		check(r.cleared and bot.deaths == 0, "%s: up and through the door" % way[0], r)
		check(r.frames < way[2] * FPS, "%s: in time" % way[0], r.frames)
		metric("clear_%s_f" % way[0], r.frames)


## Falls at three places, then the rest of the way without a Restart; the way back up is shorter than the first.
func test_after_a_fall_the_rest_of_the_route_still_clears() -> void:
	runner.timeout_frames = 60 * 150
	for way: Array in [
			["the first gap, then the lift", "dir r|to 226|jump 2|grounded|jump 2|grounded|to 628|jump 2|grounded" + BY_LIFT + OFF_PILLAR + LAST],
			["off the pillar, then the lift", UP + BY_PILLAR + "|wait 80|grounded" + BY_LIFT + OFF_PILLAR + LAST],
			["the hole at the top, then the pillar", UP + BY_PILLAR + OFF_PILLAR + "|to 930|grounded|dir l" + BY_PILLAR + OFF_PILLAR + LAST],
			["the hole at the top, then the step", UP + BY_PILLAR + OFF_PILLAR + "|to 930|grounded|dir l" + BY_STEP + LAST]]:
		var bot := _bot(await _stage())
		var r := await bot.run(_lines(way[1]))
		check(r.cleared and bot.deaths == 0, "%s: up again and through the door" % way[0], r)


## No habit gets through by itself, none kills, and none leaves him stuck.
func test_habits_neither_clear_nor_lock() -> void:
	runner.timeout_frames = HABITS.size() * 60 * 70
	var worst := 0.0
	for h: Array in HABITS:
		var s := await _stage()
		var bot := _bot(s)
		await bot.run(_lines(h[1]))
		check(not bot.cleared and bot.deaths == 0, "%s: neither the door nor a death" % h[0], {"cleared": bot.cleared, "deaths": bot.deaths})
		var c := Climber.new(s)
		var f := await _climb(c, 45.0)
		check(c.cleared, "%s: then up to the door" % h[0], {"at": s.player.global_position, "falls": c.falls})
		worst = maxf(worst, f / 60.0)
	metric("worst_climb_after_habit_s", worst)


func _put(p: Player, at: Vector2) -> void:
	p.global_position = at
	p.velocity = Vector2.ZERO


func test_gap_goes_where_he_will_land() -> void:
	var s := await _stage()
	var g := s.get_node("Ground") as Floor
	var p := s.player
	check(g.now == Vector2(640, 736), "the gap is there from the start", g.now)
	_put(p, Vector2(500, 479.9))
	await frames(5)
	Input.action_press("move_right")
	await frames(20)
	check(g.now == Vector2(640, 736) and g.moves == 0, "walking does not move it", g.now)
	Input.action_release("move_right")
	await frames(10)
	var x := p.global_position.x
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	await frames(14)
	check(g.moves == 1 and absf((g.now.x + g.now.y) / 2.0 - x) < 3.0, "a jump from a stand calls it to his feet", {"gap": g.now, "x": x})
	check(is_equal_approx(g.now.y - g.now.x, g.gap_width), "it keeps its width", g.now)
	s.restart()
	await until(func() -> bool: return p.is_active() and p.input_enabled, 180)
	check(g.now == Vector2(640, 736) and g.moves == 0, "a Restart puts it back", g.now)
	_put(p, Vector2(400, 479.9))
	await frames(5)
	Input.action_press("move_right")
	await frames(10)
	Input.action_press("jump")
	await frames(2)
	var from := p.global_position.x
	Input.action_release("jump")
	await frames(16)
	check(g.moves == 1 and absf((g.now.x + g.now.y) / 2.0 - (from + 101.0)) < 12.0, "a running jump sends it ahead", {"gap": g.now, "from": from})
	Input.action_release("move_right")


func test_gap_stays_for_a_jump_onto_the_step_and_beside_the_bump() -> void:
	var s := await _stage()
	var g := s.get_node("Middle") as Floor
	var p := s.player
	_put(p, Vector2(790, 335.9))
	await frames(5)
	Input.action_press("move_left")
	await until(func() -> bool: return p.global_position.x < 738.0, 60)
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	await until(func() -> bool: return p.is_on_floor(), 60)
	Input.action_release("move_left")
	check(p.global_position.y < 300.0 and g.moves == 0, "he lands on the step: no gap below", {"at": p.global_position, "moves": g.moves})
	check(g.gap_for(600.0) == Vector2(456, 552), "beside the step there is always floor to come down on", g.gap_for(600.0))
	var b := s.get_node("Ground") as Floor
	for x: float in [880.0, 930.0, 950.0, 1000.0]:
		var gap := b.gap_for(x)
		check(gap.y <= 912.0 or gap.x >= 960.0, "the foot of the bump stays (landing at %d)" % x, gap)


## A programme is ready again after its last step, and does not close on him.
func test_programme_runs_again_and_waits_for_him() -> void:
	var s := await _stage()
	var g := s.get_node("Ahead") as Floor
	var p := s.player
	for k in 2:
		_put(p, Vector2(990, 191.9))
		await frames(5)
		_put(p, Vector2(806, 191.9))
		await frames(3)
		check(g.state != TrapBase.State.BEFORE, "round %d: it starts" % (k + 1))
		_put(p, Vector2(1000, 335.9))
		check(await until(func() -> bool: return g.now.y - g.now.x > 100.0, 200) >= 0, "round %d: the wide one after the small one" % (k + 1))
		check(await until(func() -> bool: return g.state == TrapBase.State.BEFORE, 300) >= 0, "round %d: ready again" % (k + 1))
		check(g.now.y - g.now.x < 0.5, "round %d: shut" % (k + 1), g.now)
