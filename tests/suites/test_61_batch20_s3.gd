extends TestSuite
## Level 049·3 "Burnt Bridges" (docs/BATCH_17_20_REWORK_BUILD.md §3): the floor over the pit is there as long as somebody stands where he was born; the ghost of the life in
## which he stood there longest does it for him, until he is across: then it comes after him and steps on the switch that takes the last floor away.

const S := "res://scenes/stages/l049/s0%d.tscn"

var cleared := false
var causes: Array[StringName] = []


func after_each() -> void:
	release_all()
	await super()


func _open(i: int) -> Stage:
	cleared = false
	causes.clear()
	var s: Stage = await add_stage(S % i)
	s.cleared.connect(func(_s: Stage) -> void: cleared = true)
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: causes.append(c))
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


func _jump() -> void:
	press("jump")


## Calls `step` every frame until the stage is cleared, he dies, or `most` frames have gone. The driver holds a direction and may ask for a jump.
func _drive(s: Stage, step: Callable, most: int, lives := 1) -> int:
	var held := 0
	for i in most:
		if cleared or causes.size() >= lives:
			hold_dir(0)
			release("jump")
			return i
		if s.player.is_active():
			step.call(s.player)
		if Input.is_action_pressed("jump"):
			held += 1
			if held > 22:
				release("jump")
				held = 0
		await frames(1)
	return most


func _naive(i: int, most_s: float) -> Stage:
	var s := await _open(i)
	hold_dir(1)
	var n := await until(func() -> bool: return causes.size() > 0, int(most_s * 60.0))
	check(n >= 0, "stage %d: holding right dies within %.1f s" % [i, most_s])
	metric("l049_s%d_naive_s" % i, snappedf(n / 60.0, 0.01))
	hold_dir(0)
	return s


func test_holding_right_dies_soon() -> void:
	await _naive(3, 3.0)


## Life 1: he stands `rest` frames, then goes. Then he crosses; at the last floor `feint` = out over it and back, otherwise he runs and jumps off it as it falls.
func _driver(s: Stage, rest: int, feint: bool) -> Callable:
	var g := s.get_node("Ghost") as Ghost
	var plank := s.get_node("Plank") as HeldPiece
	var mem := {"t": 0, "out": false}
	return func(p: Player) -> void:
		var x := p.global_position.x
		var floor_ := p.is_on_floor()
		if causes.is_empty():
			mem.t += 1
			hold_dir(1 if mem.t > rest else 0)
			return
		if x < 820.0 or not floor_ and x < 930.0 and not mem.out:
			hold_dir(1)
			return
		if x < 850.0:                                   # over the switch
			hold_dir(1)
			if floor_:
				_jump()
			return
		if g.pending() and g.phase in [Ghost.Phase.SHOW, Ghost.Phase.POST] and g.feet.x < 800.0:
			hold_dir(1 if x < 930.0 else 0)             # he waits for it
			return
		if feint:
			if g.phase == Ghost.Phase.POST:
				if x >= 996.0:
					mem.out = true
				hold_dir(-1 if mem.out else 1)
				if floor_ and x > 936.0 and not mem.out:
					_jump()
			elif not g.pending() and plank.home and not plank.shape.disabled:
				hold_dir(1)
			else:
				hold_dir(-1 if not floor_ and x > 940.0 else 0)
			return
		hold_dir(1)
		if x > 1000.0 and p.velocity.y >= 0.0 and not plank.home:      # it falls: off it, while his feet still remember it
			_jump()


func test_both_ways_over_the_last_floor_clear() -> void:
	for feint in [true, false]:
		var s := await _open(3)
		var n := await _drive(s, _driver(s, 190, feint), 60 * 40, 2)
		check(cleared and causes.size() == 1, "%s: cleared in the second life" % ["a jump off the falling floor", "out and back"][int(feint)], [causes, n, s.player.global_position])
		s.queue_free()
		await frames(2)


func test_the_ghost_leaves_when_he_left_and_the_patient_life_is_kept() -> void:
	var s := await _open(3)
	var g := s.get_node("Ghost") as Ghost
	for rest in [20, 190, 5]:                       # short, long, short again
		var before := causes.size()
		hold_dir(0)
		await frames(rest)
		hold_dir(1)
		await until(func() -> bool: return causes.size() > before or cleared or s.player.global_position.x > 820.0, 400)
		if causes.size() == before:
			break
		hold_dir(0)
		await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	eq(causes.size(), 2, "a life after a short one ends in the pit, the life after a long one does not")
	check(s.player.global_position.x > 820.0, "he is across", s.player.global_position)
	hold_dir(1)
	await until(func() -> bool: return causes.size() == 3, 300)        # over the switch: the last floor goes under him
	check(causes[-1] == &"fall", "whoever runs over the second switch loses the last floor")
	hold_dir(0)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	hold_dir(1)
	check(await until(func() -> bool: return s.player.global_position.x > 820.0, 300) >= 0, "after a third death the patient life still holds the floor for him")
	await until(func() -> bool: return g.phase == Ghost.Phase.POST and g.feet.x > 830.0 or causes.size() == 4, 200)
	check(not (s.get_node("Bridge") as HeldPiece).home or causes.size() == 4, "and the floor behind him goes when it leaves its place")
	s.restart()
	await frames(3)
	check(not g.pending(), "Restart forgets every life")
