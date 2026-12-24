extends TestSuite
## Level 046·5 "Round Trip" (docs/research/batch16_l46_measured.md R46-5): one climb where every trick comes twice, two ways at the half, a door that falls
## back to the start. Played on the real stage with real inputs. The climber below plays by the rules of the stage from wherever he stands: if he gets to
## the door from every place, a fall never needs a Restart and nobody is stuck anywhere.

const LEFT := -1      ## over the pillars
const RIGHT := 1      ## over the springs


func after_each() -> void:
	release_all()
	await super()


func _stage() -> Array:
	var s: Stage = await add_stage(WorldRegistry.level_def(46).stages[4].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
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
				await until(func() -> bool: return b.cleared or (p.global_position.x - n) * dir >= 0.0, 120)
			"run":                                                       # up to an edge, running that way
				dir = 1 if c.args[1] == "r" else -1
				if (p.global_position.x - n) * dir > -4.0:
					hold_dir(-dir)
					await until(func() -> bool: return (p.global_position.x - n) * dir < -14.0, 90)
				hold_dir(dir)
				await until(func() -> bool: return b.cleared or (p.global_position.x - n) * dir >= 0.0, 200)
			"wait":
				await frames(int(n))
			"jump":
				press("jump")
				await frames(int(n))
				release("jump")
			"grounded":
				await frames(1)
				await until(func() -> bool: return b.cleared or p.is_on_floor(), 240)
			"launched":
				await until(func() -> bool: return b.cleared or p.velocity.y < -500.0, 60)
			"over":                                                      # steer over a place while he flies
				await frames(4)
				await until(func() -> bool:
					hold_dir(0 if absf(p.global_position.x - n) < 6.0 else (1 if n > p.global_position.x else -1))
					return b.cleared or p.is_on_floor() or p.velocity.y < -500.0, 200)
	release_all()


## Where a moving piece stands now, against where it was built.
func _off(s: Stage, n: String) -> Vector2:
	return s.get_node(n).offset


func _on(s: Stage, n: String, x: float, w: float) -> bool:
	var dx := s.player.global_position.x - x - _off(s, n).x
	return dx > -9.0 and dx < w + 9.0


## One move of somebody who knows the rules, from the ground he stands on.
func _move(s: Stage, b: SolutionBot, way: int) -> void:
	var p := s.player
	var x := p.global_position.x
	var y := p.global_position.y
	var at := func(h: float) -> bool: return absf(y - h) < 5.0
	if (s.get_node("Exit") as TrapBase).trigger_count > 0:               # the door is down: right and down, a jump where something stands in the way
		if at.call(238.0) or at.call(288.0):
			await _do(b, "dir l|to 1180|dir r|wait 10")                  # the two rungs at the wall hold him
			return
		if y > 180.0 and y < 560.0 and x > 1120.0:
			await _do(b, "to 1215|wait 6" if x < 1205.0 else "wait 6")
			return
		hold_dir(1)
		await frames(6)
		if absf(p.global_position.x - x) < 4.0 and p.is_on_floor():
			await _do(b, "dir r|jump 16|wait 10")
		return
	var step := _off(s, "Step").y
	if x > 1119.0 and x < 1209.0 and y > 180.0 and absf(y - 336.0 - step) < 8.0:       # on the lift: up with it
		await until(func() -> bool: return p.global_position.y < 196.0 or not p.is_on_floor(), 200)
		await _do(b, "wait 3|dir l|to 1100|dir 0|grounded" if p.global_position.y < 200.0 else "wait 1")
	elif y > 570.0:                                                      # the ground
		if step > 100.0 or x > 1127.0 and step != 0.0:
			if step < 180.0 or x > 1119.0:
				await _do(b, "to 1095|dir 0|wait 10")
			elif x < 984.0:
				await _do(b, "run 955 r|jump 16|to 1095|dir 0|grounded")
			else:
				await _do(b, "run 1095 r|jump 16|to 1160|dir 0|grounded")
		elif x < 1000.0:
			await _do(b, "run 955 r|jump 16|to 1019|dir 0|grounded")
		else:
			await _do(b, "run 1088 l|jump 16|to 1019|dir 0|grounded" if x < 1085.0 else "run 1088 l|jump 16|to 1019|dir 0|grounded")
	elif at.call(528.0):
		await _do(b, "run 995 l|jump 16|to 900|dir 0|grounded" if step == 0.0 else "to 1095|dir 0|grounded")
	elif at.call(480.0):
		await _do(b, "run 876 l|jump 16|to 780|dir 0|grounded" if step == 0.0 else "dir r|to 960|grounded")
	elif at.call(432.0):
		await _do(b, "run 756 l|jump 16|to 660|dir 0|grounded" if step == 0.0 else "dir r|to 840|grounded")
	elif at.call(384.0):
		await _do(b, "run 696 r|jump 16|to 800|dir 0|grounded")
	elif at.call(336.0) and x < 860.0:
		await _do(b, "run 838 r|jump 16|to 975|dir 0|grounded")
	elif at.call(336.0):
		await _do(b, "run 1019 r|jump 16|to 1160|dir 0|grounded" if step == 0.0 else "to 1095|dir 0|grounded")
	elif at.call(288.0) or at.call(238.0):
		await _do(b, "to 1222|dir 0|jump 16|grounded" if y > 250.0 else "run 1206 l|jump 16|to 1100|dir 0|grounded")
	elif at.call(192.0):                                                 # first storey
		await _do(b, "run 1100 l|jump 16|to 1040|dir 0|grounded")
	elif at.call(144.0):
		await _do(b, "run 991 l|jump 16|to 930|dir 0|grounded")
	elif at.call(96.0):
		await _do(b, "run 895 l|jump 16|to 840|dir 0|grounded")
	elif at.call(48.0) and x > 750.0:
		await _do(b, "run 800 l|jump 16|to %d|dir 0|grounded" % (700 if _off(s, "Shove").x > 100.0 else 655))
	elif at.call(48.0) or at.call(0.0) or at.call(-48.0) and x < 681.0:
		await _do(b, "to 648|dir 0|jump 16|grounded" if absf(x - 648.0) > 14.0 else "jump 16|grounded")
	elif at.call(-96.0) or at.call(-48.0):
		if _off(s, "Bridge").x < 263.0:
			await frames(4)
		else:
			await _do(b, "run 905 r|jump 16|to 960|dir 0|grounded")
	elif at.call(-144.0):
		await _do(b, "run 965 r|jump 16|to 1010|dir 0|grounded")
	elif at.call(-192.0) and x > 1136.0:                                 # between the first spring and the wall: over it
		await _do(b, "dir l|jump 16|to 1100|dir 0|grounded")
	elif at.call(-192.0) and x > 980.0:                                  # second storey: two ways
		if way == RIGHT:
			await _do(b, "run 1122 r|jump 16|over 1164|launched" if x < 1122.0 else "to 1110|dir 0|grounded")
			if p.velocity.y < -500.0:
				await _do(b, "dir l|to 1056|over 1020")
		else:
			await until(func() -> bool: return _off(s, "Foot1").y > -4.0, 200)
			await _do(b, "run 990 l|jump 16|to 866|dir 0|grounded")
	elif x > 990.0 and y < -300.0 and y > -400.0:                        # the second spring
		await _do(b, "jump 16|over 1020|launched|dir r|to 1056|over 1068")
		if p.velocity.y < -500.0:
			await _do(b, "dir l|to 960|dir 0|grounded")
	elif x > 990.0 and y < -400.0 and y > -500.0:                        # the third
		await _do(b, "jump 16|over 1068|launched|dir l|to 960|dir 0|grounded")
	elif _on(s, "Foot1", 840.0, 48.0) and x > 842.0 and y > -340.0 and y < -180.0:
		await until(func() -> bool: return p.global_position.y < -332.0 or not p.is_on_floor(), 120)
		await _do(b, "wait 2|dir l|run 798 l|jump 16|to 680|dir 0|grounded" if p.global_position.y < -332.0 else "wait 1")
	elif at.call(-336.0):
		await until(func() -> bool: return _off(s, "Foot2").y > -4.0, 200)
		await _do(b, "run 798 l|jump 16|to 680|dir 0|grounded")
	elif x > 640.0 and x < 705.0 and y > -440.0 and y < -180.0:           # the second foot
		await until(func() -> bool: return p.global_position.y < -428.0 or not p.is_on_floor(), 200)
		if p.global_position.y < -428.0:
			await until(func() -> bool: return _off(s, "Foot3").y == 0.0, 200)
			await _do(b, "run 598 l|jump 16|to 474|dir 0|grounded")
		else:
			await _do(b, "wait 1")
	elif at.call(-432.0) and x > 540.0:
		await until(func() -> bool: return _off(s, "Foot3").y == 0.0, 200)
		await _do(b, "run 598 l|jump 16|to 474|dir 0|grounded")
	elif y < -190.0 and y > -230.0:                                      # the left side of the second storey
		if _off(s, "Foot2").y != 0.0:
			await until(func() -> bool: return _off(s, "Foot2").y > 94.0, 300)
			await _do(b, "to 676|dir 0|wait 2")
		else:
			await _do(b, "dir r|to 670|grounded")
	elif at.call(-528.0):
		await _do(b, "dir r|run 465 r|jump 16|to 560|dir 0|grounded")
	elif y < -425.0 and y > -500.0:
		await _do(b, "jump 16|grounded")
	elif at.call(-576.0):                                                # the slab: turn round and ride what comes
		await _do(b, "to %d|dir 0" % (610 if x < 756.0 else 902))
		var who := "ChaserL" if x < 756.0 else "ChaserR"
		var home := 552.0 if x < 756.0 else 960.0
		await until(func() -> bool: return _off(s, who).y < -20.0 and absf(home + _off(s, who).x - p.global_position.x) < 48.0, 90)
		await _do(b, "jump 16|over %d" % int(p.global_position.x))
	elif y < -600.0 and y > -640.0:                                      # on its back
		if absf(x - 756.0) < 16.0:
			await _do(b, "jump 16|grounded")
		else:
			await frames(1)
	elif at.call(-672.0) or at.call(-720.0):
		await _do(b, "jump 16|grounded")
	elif at.call(-768.0):
		await until(func() -> bool: return _off(s, "Slide1").x == 0.0 and _off(s, "Slide2").x == 0.0, 300)
		await _do(b, "run 782 r|jump 16|to 884|dir 0|grounded")
		if absf(p.global_position.y + 816.0) < 5.0:
			await _do(b, "dir r|jump 16|to 1019|dir 0|grounded")
		if absf(p.global_position.y + 816.0) < 5.0:
			await _do(b, "dir r|jump 16|to 1130|dir 0|grounded")
	elif at.call(-816.0):                                                # a slide went away under him: back to the slab
		await _do(b, "dir r|to 1090|grounded")
	elif at.call(-852.0):
		await _do(b, "dir r|wait 6")
	else:
		await _do(b, "wait 5")


## Plays on until the door or `limit` frames; −1 = he did not get there.
func _climb(s: Stage, b: SolutionBot, way: int, limit := 6000) -> int:
	var from := Engine.get_physics_frames()
	while not b.cleared and Engine.get_physics_frames() - from < limit:
		if OS.has_environment("S46P"):
			print("    f%d x%.0f y%.0f" % [Engine.get_physics_frames() - from, s.player.global_position.x, s.player.global_position.y])
		if s.player.is_on_floor():
			await _move(s, b, way)
		else:
			await frames(1)
	release_all()
	return Engine.get_physics_frames() - from if b.cleared else -1


func test_both_ways_lead_to_the_door() -> void:
	runner.timeout_frames = 20000
	for way: int in [LEFT, RIGHT]:
		var pair := await _stage()
		var t := await _climb(pair[0], pair[1], way)
		check(t > 0 and t < 2400 and pair[0].deaths == 0, "way %d leads to the door without a fall: %d frames" % [way, t])
		pair[0].queue_free()
		await frames(2)


## A fall is no Restart: what he has set going stays, and from there the climb goes on to the door.
func test_he_climbs_again_after_every_fall() -> void:
	runner.timeout_frames = 60000
	for c: Array in [["the lift is at the bottom", 500.0, ["Step"]], ["off the bridge", -100.0, ["Step", "Shove", "Bridge"]],
			["off the pillars", -440.0, ["Step", "Shove", "Bridge", "Foot2"]], ["off the slab", -580.0, ["Step", "Shove", "Bridge"]], ["off the top row", -760.0, ["Tile"]]]:
		for way: int in [LEFT, RIGHT]:
			var pair := await _stage()
			var s: Stage = pair[0]
			var b: SolutionBot = pair[1]
			var goal: float = 200.0 if c[1] == 500.0 else c[1]
			var from := Engine.get_physics_frames()
			while s.player.global_position.y > goal and Engine.get_physics_frames() - from < 3000:
				if s.player.is_on_floor():
					await _move(s, b, way)
				else:
					await frames(1)
			var top := s.player.global_position.y
			hold_dir(-1 if way == LEFT else 1)
			await frames(20)
			release_all()
			s.player.global_position = Vector2(1090, 540)                # the deepest fall there is
			await frames(20)
			check(top <= goal and s.player.global_position.y > 500.0, "%s, way %d: he is on the ground again" % [c[0], way], top)
			var t := await _climb(s, b, way)
			check(t > 0 and t < 2400 and s.deaths == 0, "%s, way %d: up again without a Restart in %d frames" % [c[0], way, t])
			s.queue_free()
			await frames(2)


## Whatever he does, wherever it leaves him: whoever plays by the rules from there gets to the door (the softlock test of this stage).
func test_nobody_is_stuck_after_any_fall() -> void:
	runner.timeout_frames = 4000000
	var seeds: int = int(OS.get_environment("S46N")) if OS.has_environment("S46N") else 6
	for k in seeds:
		var pair := await _stage()
		var s: Stage = pair[0]
		var b: SolutionBot = pair[1]
		var rng := RandomNumberGenerator.new()
		rng.seed = 4650 + k
		var way := LEFT if k % 2 == 0 else RIGHT
		var was := []
		for round in 3:                                  # so far by the rules, then some seconds of anything
			await _climb(s, b, way, rng.randi_range(100, 900))
			for i in 25:
				if b.cleared:
					break
				hold_dir(rng.randi_range(-1, 1))
				if rng.randf() < 0.6:
					press("jump")
				await frames(3)
				await frames(rng.randi_range(0, 14))
				release("jump")
				await frames(rng.randi_range(2, 25))
			release_all()
			was.append(s.player.global_position.round())
		var t := await _climb(s, b, way if rng.randf() < 0.5 else -way)
		if OS.has_environment("S46N"):
			print("   %d: left at %s, then %d frames, deaths %d, now %s" % [k, was, t, s.deaths, s.player.global_position])
		check(b.cleared and s.deaths == 0, "seed %d: left alone at %s he still gets to the door" % [k, was])
		s.queue_free()
		await frames(2)
