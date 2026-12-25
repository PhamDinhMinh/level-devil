extends TestSuite
## Level 048·2 "The One Below": the one in the water is real; the gap in both halves changes the two over; before the door they change over by themselves.

const SCENE := "res://scenes/stages/l048/s02.tscn"

var cleared := false
var causes: Array[StringName] = []


func after_each() -> void:
	release_all()
	await super()


func _open() -> Stage:
	cleared = false
	causes.clear()
	var s: Stage = await add_stage(SCENE)
	s.cleared.connect(func(_s: Stage) -> void: cleared = true)
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: causes.append(c))
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


## Reads the half of the real one: hops its teeth and its holes. `walk_in` = the gaps he goes into on foot.
func _drive(s: Stage, walk_in: Array, most := 1200) -> void:
	var t := s.get_node("Halves") as TwoHalves
	var held := 0
	hold_dir(1)
	for i in most:
		if cleared or not causes.is_empty():
			break
		var p := s.player
		var x := p.global_position.x
		if p.is_on_floor():
			var ground := t.lower if t.below else t.upper
			var go := false
			for q: Rect2 in (t.lower_teeth if t.below else t.upper_teeth):
				go = go or (q.position.x - x > 8.0 and q.position.x - x < 22.0)
			if not TwoHalves.has_ground(ground, x + 12.0) and TwoHalves.has_ground(ground, x - 2.0):
				var gap := 0 if x < 400.0 else (1 if x < 600.0 else 2)
				go = go or not walk_in.has(gap)
			if go:
				press("jump")
				held = 0
		held += 1
		if held > 4:
			release("jump")
		await frames(1)
	release_all()


func test_holding_right_dies_on_teeth_that_are_only_in_the_water() -> void:
	var s := await _open()
	hold_dir(1)
	var n := await until(func() -> bool: return not causes.is_empty(), 180)
	check(n >= 0 and s.player.global_position.x < 260.0, "dead after %d f at %.0f" % [n, s.player.global_position.x])


func test_two_ways_to_be_the_wrong_one_before_the_door() -> void:
	for walk_in in [[], [1, 2]]:           # jump into the wide gap (once through) and over the second; or on foot into both
		var s := await _open()
		var t := s.get_node("Halves") as TwoHalves
		await _drive(s, walk_in)
		check(cleared, "%s: cleared (died of %s at %s, %d changes)" % [walk_in, causes, s.player.global_position, t.changes])
		metric("l048_s2_changes_%d" % walk_in.size(), t.changes)
		s.queue_free()
		await frames(2)


func test_coming_as_the_real_one_finds_no_door() -> void:
	var s := await _open()
	var t := s.get_node("Halves") as TwoHalves
	await _drive(s, [1])
	check(not cleared and t.changes == 3 and not t.below, "he is the upper one now and there is no door for him (%s, %d changes, at %s)" % [causes, t.changes, s.player.global_position])


func test_the_picture_carries_and_kills_nobody_and_a_reset_puts_all_back() -> void:
	var s := await _open()
	var t := s.get_node("Halves") as TwoHalves
	s.player.reset_to(Vector2(262, 312))
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x > 340.0, 60)
	check(causes.is_empty(), "through the teeth of the bank")
	await until(func() -> bool: return not causes.is_empty(), 60)
	eq(causes, [&"fall"] as Array[StringName], "and through the bank itself, where the water has a hole")
	hold_dir(0)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	t.change(s.player)
	check(not t.below and not (s.get_node("Exit") as ExitDoor).enabled, "changed over: no door")
	s.restart()
	await frames(2)
	check(t.below and t.changes == 0 and (s.get_node("Exit") as ExitDoor).enabled, "Restart: the lower one again")
