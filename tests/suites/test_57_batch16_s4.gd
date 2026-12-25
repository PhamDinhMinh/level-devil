extends TestSuite
## Level 050·4 "Round the Tower" (docs/research/batch16_l46_measured.md R46-4): squares that go round, a side that pushes, rungs on the other side, a door
## that runs from a jump. Played on the real stage with real inputs. The climber below plays by the rules of the stage from wherever he stands: if he gets
## to the door from every place, nobody is stuck anywhere.

const FLOOR := 576.0


func after_each() -> void:
	release_all()
	await super()


func _stage() -> Array:
	var s: Stage = await add_stage(WorldRegistry.level_def(50).stages[3].scene)
	return [s, SolutionBot.new(get_tree(), s)]


## The words of SolutionBot, without its wait for the door at the end of every script.
func _do(b: SolutionBot, line: String) -> void:
	var p := b.stage.player
	var dir := 0
	for c in SolutionBot.parse(PackedStringArray(line.split("|"))):
		var n := float(c.args[0]) if c.args.size() > 0 and String(c.args[0]).is_valid_float() else 0.0
		match c.op:
			"dir":
				dir = {"r": 1, "l": -1, "0": 0}[c.args[0]]
				hold_dir(dir)
			"to":
				dir = 1 if n > p.global_position.x else -1
				hold_dir(dir)
				await until(func() -> bool: return b.cleared or (p.global_position.x - n) * dir >= 0.0, 200)
			"wait":
				await frames(int(n))
			"jump":
				press("jump")
				await frames(int(n))
				release("jump")
			"hop":
				press("jump")
				await frames(3)
				release("jump")
				await until(func() -> bool: return b.cleared or not p.is_active() or p.is_on_floor(), 200)
			"grounded":
				await until(func() -> bool: return b.cleared or not p.is_active() or p.is_on_floor(), 200)
			"launched":
				await until(func() -> bool: return b.cleared or p.velocity.y < -700.0, 90)
			"clear":
				await until(func() -> bool: return b.cleared, int(n))
	release_all()


func _up(s: Stage) -> float:
	return FLOOR - s.player.global_position.y


## One move of somebody who knows the rules, from the ground he stands on. way: −1 = he takes the left side after the first passage, 1 = the right one.
func _move(s: Stage, b: SolutionBot, way: int) -> void:
	var p := s.player
	var x := p.global_position.x
	var h := _up(s)
	if h < 100.0:                                                        # the floor: the left spring
		await _do(b, "to 392|launched|dir r|to 452|dir 0|grounded" if x > 392.0 else "to 330|launched|dir r|to 452|dir 0|grounded")
	elif h < 610.0 and x < 648.0:                                        # left below: up, and wait for a square
		if h < 470.0:
			await _do(b, "hop 3")
		else:
			await _do(b, "wait 10")
			if s.player.state == Player.State.FROZEN or s.player.global_position.x > 800.0:
				await until(func() -> bool: return s.player.is_active(), 60)
				await _do(b, "wait 10|dir l|to 852|dir 0|grounded")
	elif h < 610.0:                                                      # right below: the squares come down here. Off
		await _do(b, "to 884|dir l|to 700")
	elif h < 1100.0 and x > 432.0 and x < 480.0 and h > 640.0:           # the side that pushes
		var side := s.get_node("Side")
		if side._shove >= 0.0:
			await until(func() -> bool: return side._shove < 0.0, 200)
		await _do(b, "to 456|dir 0|hop 3" if absf(x - 456.0) > 14.0 else "hop 3|wait 2")
	elif h < 1100.0 and x > 800.0 and (h > 640.0 or way > 0):            # the side that loses its rungs
		if way < 0:
			await _do(b, "dir l|to 700|grounded")
		elif h < 760.0:
			await _do(b, "to 840|dir 0|hop 3" if absf(x - 840.0) > 8.0 else "hop 3")
		else:
			await _do(b, "jump 3|launched|dir r|to 936|dir 0|launched|wait 10|dir l|to 846|dir 0|grounded")
	elif h < 640.0 and x < 480.0 and way < 0:                            # its left mouth: up
		await _do(b, "to 456|dir 0|hop 3" if absf(x - 456.0) > 14.0 else "hop 3")
	elif h < 700.0:                                                      # the first passage
		if way > 0:
			await _do(b, "to 624|jump 3|to 840|dir 0|grounded" if x < 640.0 else "to 836|dir 0|grounded")
		else:
			await _do(b, "to 690|jump 3|to 460|dir 0|grounded" if x > 660.0 else "to 460|dir 0|grounded")
	elif h < 1140.0:                                                     # the second: to the side where the rungs are
		var top := s.get_node("TopRungs")
		await _do(b, "wait 22")
		var to: int = -top.side if top.side != 0 else 1
		if to > 0:
			await _do(b, "to 606|jump 3|to 836|dir 0|grounded" if x < 640.0 else "to 836|dir 0|grounded")
		else:
			await _do(b, "to 690|jump 3|to 460|dir 0|grounded" if x > 660.0 else "to 460|dir 0|grounded")
		for i in 4:
			if _up(s) > 1090.0:
				await _do(b, "hop 3")
	elif h < 1240.0 or (h < 1380.0 and (x < 480.0 or x > 816.0)):        # the top rungs
		if h < 1340.0:
			await _do(b, "hop 3")
		else:
			await _do(b, "dir r|jump 3|to 500|dir 0|grounded" if x < 648.0 else "dir l|jump 3|to 796|dir 0|grounded")
	elif h < 1260.0:                                                     # under the door: down the shaft, one hand on the wall
		await _do(b, "to 648|wait 10|grounded")
	else:                                                                # the rim
		var slab := s.get_node("Slab")
		await until(func() -> bool: return not slab.moving(), 60)
		if slab.end() == (-1 if x < 648.0 else 1) or absf(x - 648.0) < 120.0:
			await _do(b, "dir r|clear 40" if s.get_node("Exit").position.x > x else "dir l|clear 40")
		else:
			await _do(b, "hop 3")


## Plays on until the door or `limit` frames; −1 = he did not get there.
func _climb(s: Stage, b: SolutionBot, way: int, limit := 6000) -> int:
	var from := Engine.get_physics_frames()
	while not b.cleared and Engine.get_physics_frames() - from < limit:
		if OS.has_environment("S46P"): print("    f%d x%.0f h%.0f" % [Engine.get_physics_frames() - from, s.player.global_position.x, _up(s)])
		if not s.player.is_active():
			await frames(2)
		elif s.player.is_on_floor():
			await _move(s, b, way)
		else:
			b.release_all()
			Input.action_press("move_left")          # in the shaft: one hand on the wall
			for i in 40:
				if s.player.is_on_floor() or not s.player.is_active(): break
				await frames(1)
			b.release_all()
	return Engine.get_physics_frames() - from if b.cleared else -1


func test_both_ways_lead_to_the_door() -> void:
	runner.timeout_frames = 20000
	for way: int in [-1, 1]:
		var pair := await _stage()
		await until(func() -> bool: return pair[0].player.is_active() and pair[0].player.input_enabled, 120)
		var t := await _climb(pair[0], pair[1], way)
		print("   way %d: %d frames" % [way, t])
		check(t > 0 and t < 2400 and pair[0].deaths == 0, "way %d leads to the door without a fall: %d frames" % [way, t])
		pair[0].queue_free()
		await frames(2)


## Whatever he does, wherever it leaves him: whoever plays by the rules from there gets to the door without a Restart (the softlock test of this stage).
func test_nobody_is_stuck_after_any_fall() -> void:
	runner.timeout_frames = 400000
	var seeds: int = int(OS.get_environment("S46N")) if OS.has_environment("S46N") else 6
	for k in seeds:
		var pair := await _stage()
		var s: Stage = pair[0]
		var b: SolutionBot = pair[1]
		await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
		var rng := RandomNumberGenerator.new()
		rng.seed = 4600 + k
		var way := -1 if k % 2 == 0 else 1
		var was := []
		for round in 3:                                  # so far by the rules, then ten seconds of anything
			await _climb(s, b, way, rng.randi_range(200, 900))
			for i in 30:
				if b.cleared:
					break
				hold_dir(rng.randi_range(-1, 1))
				if rng.randf() < 0.6:
					press("jump")
				await frames(3)
				release("jump")
				await frames(rng.randi_range(2, 30))
			release_all()
			was.append(Vector2(s.player.global_position.x, _up(s)).round())
		var t := await _climb(s, b, way if rng.randf() < 0.5 else -way)
		if OS.has_environment("S46N"):
			print("   %d: left at %s, then %d frames" % [k, was, t])
		check(b.cleared and s.deaths == 0, "seed %d: left alone at %s he still gets to the door" % [k, was])
		s.queue_free()
		await frames(2)


func test_a_square_takes_him_the_way_it_goes() -> void:
	runner.timeout_frames = 6000
	for up: bool in [true, false]:
		var pair := await _stage()
		var s: Stage = pair[0]
		await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
		var sq := s.get_node("Squares")
		var uses := []
		sq.used.connect(func(_t: Node, u: bool) -> void: uses.append(u))
		s.player.global_position = Vector2(456 if up else 840, FLOOR - 480.0)
		await until(func() -> bool: return uses.size() > 0, 400)
		await until(func() -> bool: return s.player.is_active(), 60)
		check(uses == [up] and s.player.global_position.x > 648.0 == up and (_up(s) > 780.0) == up, "a square that goes %s: he is at %s" % ["up" if up else "down", s.player.global_position])
		s.queue_free()
		await frames(2)


func test_an_open_passage_catches_him_in_the_shaft() -> void:
	runner.timeout_frames = 6000
	for open: bool in [false, true]:
		var pair := await _stage()
		var s: Stage = pair[0]
		await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
		if open:
			(s.get_node("High1") as TrapBase).fire()
			await frames(30)
		hold_dir(-1)
		await until(func() -> bool: return s.player.global_position.x < 640.0 and _up(s) < 1200.0 and s.player.is_on_floor(), 300)
		check(absf(_up(s) - (1104.0 if open else 0.0)) < 3.0, "the passage is %s: he comes down at %.0f" % ["open" if open else "shut", _up(s)])
		release_all()
		s.queue_free()
		await frames(2)


func test_the_door_goes_away_from_him_and_changes_ends_at_every_jump() -> void:
	runner.timeout_frames = 6000
	for side: int in [-1, 1]:
		var pair := await _stage()
		var s: Stage = pair[0]
		await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
		var slab := s.get_node("Slab")
		s.player.global_position = Vector2(456.0 if side < 0 else 840.0, FLOOR - 1300.0)      # beside the tower, below the rim
		await frames(2)
		s.player.global_position = Vector2(504.0 if side < 0 else 792.0, FLOOR - 1400.0)
		await until(func() -> bool: return s.player.is_on_floor(), 60)
		await until(func() -> bool: return slab.end() != 0 and not slab.moving(), 60)
		check(slab.end() == -side, "he comes over the rim at %d: the door goes to the other end" % side)
		for k in 3:
			await jump(3)
			await until(func() -> bool: return s.player.is_on_floor() and not slab.moving(), 90)
			check(slab.end() == (side if k % 2 == 0 else -side), "jump %d: it has changed ends" % (k + 1))
		s.queue_free()
		await frames(2)
