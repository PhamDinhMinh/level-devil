extends TestSuite
## Batch 17, Level 046 "Sinking Feeling" on its real stages (docs/research/batch17_l046_design.md §2, §4): the second way of every stage clears,
## the lies that depend on numbers hold (the long bed buries every walker, the right rim of the hourglass is out of reach, the drowned door
## takes nobody), the broom catches whoever does not sink, and no place is a softlock: a stander is buried, a stuck one wades off into a death
## or a way on. The scripts of the second ways are kept in step with tools/levels/batch17/l046.py (S1_B, S2_B, S3_HIGH, S4_B, S5_DRY).

const SECOND := {
	1: "dir r|to 445|dir r|jump 8|grounded|to 530|dir r|jump 8|grounded|to 700|dir 0|through|dir r|grounded|hop 3|hop 3|hop 3|dir 0|grounded|dir r|to 1340|clear 200",
	2: "dir r|to 270|dir r|jump 8|grounded|dir r|through|dir r|to 760|to 830|dir r|hop 3|hop 3|hop 3|hop 3|dir 0|grounded|dir r|to 1152|dir 0|clear 200",
	3: "dir r|to 100|dir r|jump 8|grounded|to 215|dir r|jump 8|grounded|to 335|dir r|jump 8|grounded|to 455|dir r|jump 8|grounded|to 560|dir r|hop 20|hop 20|hop 20|dir 0|grounded|dir r|to 975|dir 0|grounded|dir l|to 936|clear 300",
	4: "dir r|to 150|dir 0|wait 240|dir r|to 700|dir 0|through|grounded|dir r|to 760|dir r|hop 20|dir 0|grounded|dir r|to 880|dir r|jump 8|grounded|to 1180|clear 200",
	5: "dir r|to 300|dir r|hop 20|hop 20|hop 20|hop 20|hop 20|hop 20|dir 0|grounded|dir r|grounded|dir 0|grounded|dir 0|hop 20|hop 20|dir r|to 1080|dir r|jump 8|grounded|to 1198|clear 300",
}


func after_each() -> void:
	release_all()
	await super()


func _stage(i: int) -> Array:
	var s: Stage = await add_stage(WorldRegistry.level_def(46).stages[i - 1].scene)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return [s, SolutionBot.new(get_tree(), s)]


func _lines(script: String) -> PackedStringArray:
	return PackedStringArray(script.split("|"))


func _cause(s: Stage) -> Array:
	var out := [&""]
	s.player_died.connect(func(_st: Stage, c: StringName) -> void: out[0] = c)
	return out


func test_every_second_way_clears() -> void:
	runner.timeout_frames = 60 * 60 * 3
	for i in SECOND:
		var pair := await _stage(i)
		var r: Dictionary = await (pair[1] as SolutionBot).run(_lines(SECOND[i]))
		check(r.ok, "046·%d: the second way clears without a death" % i, r)
		metric("046_s%d_second_way_s" % i, snappedf(r.frames / 60.0, 0.01))
		(pair[0] as Stage).queue_free()
		await frames(2)


## The two ways of a stage are two ways, not one route told twice: each is known by where it goes.
func test_the_two_ways_are_different() -> void:
	runner.timeout_frames = 60 * 60 * 4
	for i in SECOND:
		var sd: StageDef = WorldRegistry.level_def(46).stages[i - 1]
		for second in [false, true]:
			var pair := await _stage(i)
			var s: Stage = pair[0]
			var fell := [-1.0]                       # x where he first passes under the upper floor (046·4: 460, 046·5: 440)
			var deep := 460.0 if i == 4 else 440.0
			var see := func() -> void:
				if fell[0] < 0.0 and s.player.global_position.y > deep:
					fell[0] = s.player.global_position.x
			get_tree().physics_frame.connect(see)
			var r: Dictionary = await (pair[1] as SolutionBot).run(_lines(SECOND[i]) if second else sd.solution)
			get_tree().physics_frame.disconnect(see)
			var what := "046·%d %s" % [i, "second way" if second else "solution"]
			check(r.ok, "%s clears" % what, r)
			match i:
				1, 2:
					eq((s.get_node("Shelf") as SandBed).trigger_count > 0, second, "%s: over the shelf or under it" % what)
				3:
					eq((s.get_node("Ledge") as SandBed).trigger_count > 0, second, "%s: over the high road or through the basin" % what)
				4:
					check(fell[0] > 624.0 if second else fell[0] < 624.0, "%s: sinks over its own landing" % what, fell[0])
				5:
					var hole := Vector2(912, 1008) if second else Vector2(624, 720)
					check(fell[0] > hole.x and fell[0] < hole.y, "%s: through its own hole" % what, fell[0])
			s.queue_free()
			await frames(2)


func test_the_solution_is_deterministic() -> void:
	runner.timeout_frames = 60 * 60 * 2
	for i in [3, 5]:
		var frames_seen: Array[int] = []
		for k in 2:
			var pair := await _stage(i)
			var sd: StageDef = WorldRegistry.level_def(46).stages[i - 1]
			var r: Dictionary = await (pair[1] as SolutionBot).run(sd.solution)
			check(r.ok, "046·%d run %d clears" % [i, k + 1], r)
			frames_seen.append(int(r.frames))
			(pair[0] as Stage).queue_free()
			await frames(2)
		eq(frames_seen[0], frames_seen[1], "046·%d: the same inputs take the same frames (every clock runs from control)" % i)


## 046·1: the long bed is too long to walk, from anywhere on it, in any gait that is not a hop; the shelf drops a stander alive.
func test_the_long_bed_buries_every_walker() -> void:
	runner.timeout_frames = 60 * 60 * 2
	for route in [
			["hold right", "dir r|wait 600"],
			["walk, a short stop, walk on", "dir r|to 700|dir 0|wait 20|dir r|wait 600"],
			["one hop, then walk", "dir r|to 585|dir r|hop 3|dir r|wait 600"],
			["two hops, then walk", "dir r|to 585|dir r|hop 3|hop 3|dir r|wait 600"]]:
		var pair := await _stage(1)
		var s: Stage = pair[0]
		var cause := _cause(s)
		var far := [0.0]
		var see := func() -> void: far[0] = maxf(far[0], s.player.global_position.x)
		get_tree().physics_frame.connect(see)
		await (pair[1] as SolutionBot).run(_lines(route[1]))
		get_tree().physics_frame.disconnect(see)
		check(s.deaths >= 1 and cause[0] == &"buried", "046·1 '%s': buried in the long bed" % route[0], [s.deaths, cause[0]])
		check(far[0] < 1104.0 - 9.0, "046·1 '%s': never reached the stone beyond it (x %.0f)" % [route[0], far[0]])
		s.queue_free()
		await frames(2)


func test_the_shelf_drops_a_stander_alive_onto_the_long_bed() -> void:
	var pair := await _stage(1)
	var s: Stage = pair[0]
	var shelf := s.get_node("Shelf") as SandBed
	var bed := s.get_node("BedB") as SandBed
	var p := s.player
	await run_to(p, 445.0)
	await jump(8)
	await wait_grounded(p)
	await run_to(p, 530.0)
	await jump(8)
	await wait_grounded(p)
	await run_to(p, 700.0)
	hold_dir(0)
	await frames(2)
	check(shelf.inside, "he stands on the shelf")
	var t := await until(func() -> bool: return not shelf.inside, 90)
	check(t >= 0 and t <= 45, "standing, the shelf lets him through within 0.67 s", t)
	await until(func() -> bool: return bed.inside, 90)
	eq(s.deaths, 0, "falling through the shelf is no death")
	check(bed.inside, "he stands in the bed below")
	near(bed.depth, 6.0, 0.6, "a landing: 6 in")
	# three bump hops and then a walk reach the stone: the long bed is only too long for a walker from its start
	var r := await (pair[1] as SolutionBot).run(_lines("dir r|hop 3|hop 3|hop 3|dir r|to 1340|clear 200"))
	check(r.ok, "from there, hops and a walk reach the stone and the door", r)


## 046·2: the door is for whoever walks out of the ceiling and jumps at once; the line never fires for an airborne crossing.
func test_the_door_on_sand_waits_less_than_a_second() -> void:
	var pair := await _stage(2)
	var s: Stage = pair[0]
	var post := s.get_node("Post") as SandDoor
	var line := s.get_node("Line") as TrapBase
	var door := s.get_node("Exit") as ExitDoor
	var sd: StageDef = WorldRegistry.level_def(46).stages[1]
	var up_to := sd.solution.slice(0, sd.solution.find("jump 8"))       # the solution up to the line; he then runs on along the last river
	var fired := [-1, -1]                                               # frame of the line, frame the door shut
	var see := func() -> void:
		var now := Engine.get_physics_frames()
		if fired[0] < 0 and line.trigger_count > 0:
			fired[0] = now
		if fired[0] >= 0 and fired[1] < 0 and not door.enabled:
			fired[1] = now
	get_tree().physics_frame.connect(see)
	await (pair[1] as SolutionBot).run(up_to)
	get_tree().physics_frame.disconnect(see)
	check(line.trigger_count > 0 and post.trigger_count > 0, "walking out of the ceiling fires the line and the post")
	check(fired[1] > fired[0], "the door shuts after the line", fired)
	near(float(fired[1] - fired[0]) / 60.0, 1.35, 0.12, "1.35 s after the line the door is under 24 out (the post drops 12, it sinks 10 pt/s)")
	eq(door.position.x, 1140.0, "the last river is still: the door does not drift")
	s.queue_free()
	await frames(2)
	pair = await _stage(2)
	s = pair[0]
	await (pair[1] as SolutionBot).run(_lines(SECOND[2]))
	eq((s.get_node("Line") as TrapBase).trigger_count, 0, "leaving the ceiling in the air never wakes the line")
	eq((s.get_node("Post") as SandDoor).trigger_count, 0, "and the door stands on its post")


## 046·3: a rim is reachable from the surface for 2.25 s and the basin takes longer; the door opens at 3 s; the teeth come at 5.4 s.
func test_the_right_rim_is_out_of_reach() -> void:
	runner.timeout_frames = 60 * 60 * 3
	for start in ["", "wait 10", "wait 20", "dir r|to 300|dir 0|wait 8"]:
		var pair := await _stage(3)
		var s: Stage = pair[0]
		var on_rim := [false]
		var see := func() -> void:
			var p := s.player
			if p.is_active() and p.is_on_floor() and p.global_position.x >= 1056.0 and absf(p.global_position.y - 480.0) < 2.0:
				on_rim[0] = true
		get_tree().physics_frame.connect(see)
		var route := ("dir r|to 370|dir r|hop 20|hop 20|hop 20|hop 20|hop 20|hop 20|dir r|to 1040|dir 0|wait 300")
		await (pair[1] as SolutionBot).run(_lines(start + ("|" if start != "" else "") + route))
		get_tree().physics_frame.disconnect(see)
		check(not on_rim[0], "046·3 hops for the right rim (%s): never on it (the post and the door, or the teeth, come first)" % ("at once" if start == "" else start), [on_rim[0], s.deaths])
		s.queue_free()
		await frames(2)


func test_the_hourglass_clock() -> void:
	var pair := await _stage(3)
	var s: Stage = pair[0]
	var basin := s.get_node("Basin") as SandBed
	var post := s.get_node("Post") as SandDoor
	var door := s.get_node("Exit") as ExitDoor
	var spout := s.get_node("Spout") as Spout
	check(not door.visible, "at the start the door is under the sand")
	await until(func() -> bool: return basin.level >= 532.0, 240)
	near(basin.clock, 2.17, 0.1, "the surface is 52 down at 2.17 s of control (24 pt/s)")
	check(not door.enabled and door.visible, "the door's top shows (4 out), it is not yet 24 out", post.door_out())
	check(not spout.pouring, "the spout waits until 2.5 s")
	await until(func() -> bool: return spout.pouring, 120)
	near(basin.clock, 2.5, 0.1, "the spout pours at 2.5 s")
	await until(func() -> bool: return door.enabled, 120)
	near(basin.clock, 3.0, 0.1, "the door is 24 out at 3.0 s")
	check(door.visible, "and seen")
	await seconds(2.6)
	check(basin.level > 605.0, "5.7 s: the surface is at the teeth tips", basin.level)
	# a Nib dropping in now dies on the teeth, with sand left or on the bare row
	var cause := _cause(s)
	await run_to(s.player, 300.0)
	await until(func() -> bool: return s.deaths > 0, 180)
	eq(cause[0], &"hazard", "whoever drops into the basin now is on the teeth")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 240)
	eq(basin.level, 480.0, "a new life: the basin is full again")
	check(not door.visible, "and the door is under the sand again")


func test_stuck_on_a_block_is_no_softlock() -> void:
	var pair := await _stage(3)
	var s: Stage = pair[0]
	var b1 := s.get_node("B1") as SandBed
	await (pair[1] as SolutionBot).run(_lines("dir r|to 100|dir r|jump 8|grounded|to 215|dir r|jump 8|grounded|dir 0|wait 120"))
	check(b1.inside and b1.depth >= 29.5, "standing on a block: stuck at the chin", b1.depth)
	check(not s.player.sand_jump, "the jump is dead")
	eq(s.deaths, 0, "alive")
	await run_to(s.player, 420.0, 300)
	await frames(2)
	check(not b1.inside, "he wades off its end")
	await until(func() -> bool: return s.deaths > 0 or (s.get_node("Basin") as SandBed).inside, 240)
	check((s.get_node("Basin") as SandBed).inside or s.deaths > 0, "and is in the basin (or dead): the life goes on")


## 046·4: a walker who never stops is caught by the broom; whoever stands over the teeth is caught too; the end ledge is no dead end.
func test_the_broom_catches_the_walker() -> void:
	var pair := await _stage(4)
	var s: Stage = pair[0]
	var cause := _cause(s)
	await (pair[1] as SolutionBot).run(_lines("dir r|wait 420"))
	check(s.deaths >= 1 and cause[0] == &"hazard", "holding right along the layer: the broom", cause[0])
	s.queue_free()
	await frames(2)
	pair = await _stage(4)
	s = pair[0]
	cause = _cause(s)
	# behind the broom a walker who never sinks is caught by its return
	await (pair[1] as SolutionBot).run(_lines("dir r|to 150|dir 0|wait 240|dir r|wait 600"))
	check(s.deaths >= 1 and cause[0] == &"hazard", "walking behind the broom to the end: its return", cause[0])


## 046·5: the trough is empty at 3 s, the lower sand rises 30 pt/s: the roof's teeth at 6.6 s, the door shut at 7.0 s, the roof at 8.0 s.
func test_the_turned_hourglass_clock() -> void:
	var pair := await _stage(5)
	var s: Stage = pair[0]
	var trough := s.get_node("Trough") as SandBed
	var lower := s.get_node("Lower") as SandBed
	var door := s.get_node("Exit") as ExitDoor
	var neck := s.get_node("Neck") as Spout
	check(neck.pouring, "the stream falls from the first frame")
	check(door.enabled and door.visible, "the door is open at the start")
	await until(func() -> bool: return trough.is_empty(), 240)
	near(trough.clock, 3.0, 0.1, "the trough is empty at 3.0 s of control (16 pt/s)")
	near(lower.level, 672.0 - 30.0 * lower.clock, 2.0, "the lower chamber rises 30 pt/s")
	await until(func() -> bool: return lower.level <= 474.5, 300)
	near(lower.clock, 6.6, 0.1, "6.6 s: the surface has reached the teeth under the upper floor")
	check(door.enabled and door.visible, "the door in its niche is still open then", (s.get_node("Ledge") as SandDoor).door_out())
	await until(func() -> bool: return not door.enabled, 120)
	near(lower.clock, 7.0, 0.1, "7.0 s: less than 30 of the door is out, it takes nobody any more")
	await until(func() -> bool: return lower.level <= 432.0, 120)
	near(lower.clock, 8.0, 0.1, "8.0 s: the sand is at the roof")
	await seconds(0.5)
	eq(lower.level, 432.0, "and rises no further")


## 046·5 cannot be waited out: whoever stands on the rim until the trough is empty is too late for the door, whatever he does at the ledge; a
## quarter of a second earlier is in time. The slow third way (hop on the spot under the plain roof, then step onto the ledge) is there too.
func test_the_turned_hourglass_cannot_be_waited_out() -> void:
	runner.timeout_frames = 60 * 60 * 4
	var run := "|dir r|to 600|dir r|jump 8|grounded|to 950|dir r|grounded|"
	var ledge := {
		"walk into the ledge": "dir r|wait 200",
		"jump at 1105": "to 1105|dir r|jump 8|wait 200",
		"jump at 1120": "to 1120|dir r|jump 8|wait 200",
		"jump at 1135": "to 1135|dir r|jump 8|wait 200",
		"mash Jump at the ledge": "to 1130|dir r|hop 3|hop 3|hop 3|hop 3|hop 3|hop 3|wait 200",
		"mash Jump from the landing": "dir r|hop 3|hop 3|hop 3|hop 3|hop 3|hop 3|hop 3|hop 3|hop 3|hop 3|wait 200"}
	for how in ledge:
		var pair := await _stage(5)
		var s: Stage = pair[0]
		var r: Dictionary = await (pair[1] as SolutionBot).run(_lines("dir r|to 150|dir 0|level Trough 383" + run + ledge[how]))
		check(not r.cleared and s.deaths >= 1, "046·5 waited for the empty trough, then '%s': dead" % how, r)
		s.queue_free()
		await frames(2)
	var over := "dir r|to 300|dir r|hop 20|hop 20|hop 20|hop 20|hop 20|hop 20|dir 0|grounded|dir r|grounded|dir 0|grounded|dir r|to 1080|dir 0"
	var in_time := {
		"off the rim at 2.75 s": "dir r|to 150|dir 0|level Trough 380" + run + "to 1120|dir r|jump 8|clear 200",
		"the slow third way": over + "|hop 20|hop 20|hop 20|hop 20|hop 20|dir r|clear 200"}
	for how in in_time:
		var pair := await _stage(5)
		var r: Dictionary = await (pair[1] as SolutionBot).run(_lines(in_time[how]))
		check(r.ok, "046·5 %s: clears" % how, r)
		(pair[0] as Stage).queue_free()
		await frames(2)


## 046·5 has no place where he is alive and stuck once the chamber is full: carried onto the ledge under the sand, hopping on and on under the
## plain roof, or dropping in long after.
func test_the_full_chamber_is_no_softlock() -> void:
	runner.timeout_frames = 60 * 60 * 3
	var over := "dir r|to 300|dir r|hop 20|hop 20|hop 20|hop 20|hop 20|hop 20|dir 0|grounded|dir r|grounded|dir 0|grounded|"
	var many := ""
	for i in 60:
		many += "|hop 3"
	for r in [
			["the flow carries him onto the ledge", over + "dir l|to 1080|dir 0|hop 20|hop 20|hop 20|hop 20|hop 20|hop 20|hop 20|hop 20|dir 0|wait 300"],
			["hopping on the spot for ever", over + "dir r|to 1060|dir 0" + many],
			["15 s on the rim, then down", "dir r|to 150|dir 0|wait 900|dir r|wait 400"]]:
		var pair := await _stage(5)
		var s: Stage = pair[0]
		await (pair[1] as SolutionBot).run(_lines(r[1]))
		check(s.deaths >= 1, "046·5 %s: dead, not stuck" % r[0], s.player.global_position)
		s.queue_free()
		await frames(2)


func test_a_landing_in_the_stream_must_be_left_at_once() -> void:
	var pair := await _stage(5)
	var s: Stage = pair[0]
	var cause := _cause(s)
	var lower := s.get_node("Lower") as SandBed
	await (pair[1] as SolutionBot).run(_lines("dir r|to 250|dir r|hop 20|hop 20|dir 0|grounded|dir r|to 600|dir r|through|dir r|wait 8|dir 0|grounded"))
	check(lower.inside, "he lands in the lower sand under the neck")
	var t := await until(func() -> bool: return s.deaths > 0, 60)
	check(t >= 0 and t <= 25, "standing in the stream: buried in about a third of a second", t)
	eq(cause[0], &"buried", "cause buried")


## 046·3: the floor line under the basin has a break where the post stands; the sand covers it until the basin is empty.
func test_the_basin_does_not_show_where_the_post_is() -> void:
	var s: Stage = await add_stage(WorldRegistry.level_def(46).stages[2].scene)
	var b := s.get_node("Basin") as SandBed
	var fill := func() -> Rect2:
		var rec := DrawRecorder.new()
		b.paint(rec)
		return rec.ops[0][0] if not rec.ops.is_empty() else Rect2()
	eq((fill.call() as Rect2).end.y, 636.0, "painted 12 pt over the floor line at 624")
	b.level = b.rect.end.y
	eq(fill.call(), Rect2(), "empty: nothing is painted, the floor is bare")


## R46-0-1: the three beds of 046·1 look the same at rest, whatever holds them up: each is one ochre fill from the surface to the edge of the room.
func test_the_three_beds_of_stage_one_look_equally_deep() -> void:
	var s: Stage = await add_stage(WorldRegistry.level_def(46).stages[0].scene)
	for n: String in ["BedA", "BedB", "BedC"]:
		var b := s.get_node(n) as SandBed
		var rec := DrawRecorder.new()
		b.paint(rec)
		var fill := Rect2()
		for op: Array in rec.ops:
			if (op[0] as Rect2).get_area() > fill.get_area():
				fill = op[0]
		eq(fill, Rect2(b.rect.position.x, 480.0, b.rect.size.x, 240.0), "%s is painted from 480 down to 720" % n)
		check(b.z_index >= (s.get_node("Terrain") as Node2D).z_index and b.get_index() > s.get_node("Terrain").get_index(), "%s is drawn over the stone under it" % n)
		if b._teeth:
			check(b._teeth.z_index < b.z_index, "%s: its teeth are behind the sand" % n)
