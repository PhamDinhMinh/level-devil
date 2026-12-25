extends TestSuite
## Level 049·1 "Right Behind You" (docs/BATCH_17_20_REWORK_BUILD.md §3): the ghost of his last life sets off what killed him, turns round where he died, comes back at
## him, then follows his own steps; the gate is open only while somebody stands on its switch. Drivers watch and answer; nothing is counted out.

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
	await _naive(1, 3.0)


## Life 1: as he likes, into the tile. Then: `high` waits on the line for the ghost to pass below, otherwise he meets it on the floor and jumps over it.
func _driver(s: Stage, high: bool) -> Callable:
	var g := s.get_node("Ghost") as Ghost
	var passed := [false]
	return func(p: Player) -> void:
		var x := p.global_position.x
		if not g.pending():
			hold_dir(1)
			return
		var floor_ := p.is_on_floor()
		if g.phase == Ghost.Phase.TRAIL or (g.phase == Ghost.Phase.BACK and g.feet.x < x - 30.0):
			passed[0] = true
		if not passed[0]:
			if high:
				if x < 244.0:
					hold_dir(1)
				elif p.global_position.y > 500.0:
					hold_dir(1)
					if floor_:
						_jump()
				else:
					hold_dir(0)
			else:
				hold_dir(1 if x < 190.0 else 0)
				if floor_ and g.phase == Ghost.Phase.BACK and g.feet.y < 530.0 and g.feet.x > x and g.feet.x - x < 110.0:
					_jump()
			return
		hold_dir(1)
		if floor_ and ((x > (340.0 if p.global_position.y < 500.0 else 362.0) and x < 390.0) or (x > 640.0 and x < 662.0)):
			_jump()


func test_both_ways_past_the_ghost_clear() -> void:
	for high in [true, false]:
		var s := await _open(1)
		var n := await _drive(s, _driver(s, high), 60 * 30, 2)
		check(cleared and causes.size() == 1, "%s: cleared in the second life" % ["over it", "from the line"][int(high)], [causes, n, s.player.global_position])
		s.queue_free()
		await frames(2)


func test_the_ghost_springs_the_tile_turns_and_kills_whoever_follows_it() -> void:
	var s := await _open(1)
	var g := s.get_node("Ghost") as Ghost
	var tile := s.get_node("Tile") as TrapBase
	hold_dir(1)
	await until(func() -> bool: return causes.size() == 1, 300)
	hold_dir(0)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	eq(tile.state, TrapBase.State.BEFORE, "the tile is whole again")
	check(await until(func() -> bool: return tile.state != TrapBase.State.BEFORE, 200) >= 0, "the ghost takes it away; he has not moved")
	eq(causes.size(), 1, "and it does him no harm on its way")
	check(await until(func() -> bool: return g.phase == Ghost.Phase.TURN, 200) >= 0, "where he died it stops")
	var n := await until(func() -> bool: return causes.size() == 2, 300)
	check(n > 20 and causes[-1] == &"ghost", "then it comes back and gets him where he stands", [n, causes])
	s.restart()
	await frames(3)
	check(not g.pending(), "Restart forgets it")


func test_the_gate_shuts_before_him_and_opens_for_the_one_behind() -> void:
	var s := await _open(1)
	var gate := s.get_node("Gate") as HeldPiece
	check(gate.home and not gate.held, "the gate is shut at rest")
	s.player.global_position = Vector2(800, 528)
	hold_dir(1)
	check(await until(func() -> bool: return not gate.home, 60) >= 0, "his foot on the switch opens it")
	var n := await until(func() -> bool: return gate.home, 120)
	check(n >= 0 and s.player.global_position.x < 1040.0, "it is shut again before he is there", s.player.global_position.x)
	await frames(120)
	check(not cleared and s.player.global_position.x < 1050.0, "alone he does not get in")
	hold_dir(-1)
	check(await until(func() -> bool: return causes.size() == 1, 400) >= 0, "a life without a ghost can be ended: back over the tile")
