extends TestSuite
## Level 049·5 "Family Reunion" (docs/BATCH_17_20_REWORK_BUILD.md §3): his former lives line up beside the door and open it; the first of them carries it off to the other
## end, the others run at him, the one inside comes out again; a life that ended on the switch holds the door where it is.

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
	await _naive(5, 3.0)


## He dies `first` times in the tile, then runs to the door, back to where it is now, and over everything that comes at him.
func _driver(s: Stage, first: int) -> Callable:
	var fam := s.get_node("Family") as FamilyDoor
	var back := s.get_node("BackTeeth") as TrapBase
	return func(p: Player) -> void:
		var x := p.global_position.x
		var floor_ := p.is_on_floor()
		if causes.size() < first:
			hold_dir(1)
			return
		var way := 1 if fam.act <= FamilyDoor.Act.OPEN else -1
		hold_dir(way)
		if not floor_ or Input.is_action_pressed("jump"):
			return
		if way > 0 and x > 458.0 and x < 484.0 or way < 0 and x > 572.0 and x < 598.0:
			_jump()
		if way < 0 and back.state != TrapBase.State.BEFORE and x > 700.0 and x < 750.0:
			_jump()
		if way < 0:
			for g in fam._ghosts():
				if g.phase == Ghost.Phase.HUNT and g.feet.x < x and x - g.feet.x < 120.0:
					_jump()


func test_running_back_after_the_door_clears_with_one_and_with_several_in_the_family() -> void:
	for first in [1, 3]:
		var s := await _open(5)
		var n := await _drive(s, _driver(s, first), 60 * 40, first + 1)
		check(cleared and causes.size() == first, "cleared with %d former lives" % first, [causes, n, s.player.global_position])
		s.queue_free()
		await frames(2)


func test_the_door_is_shut_to_a_stranger_and_carried_off_by_the_family() -> void:
	var s := await _open(5)
	var fam := s.get_node("Family") as FamilyDoor
	var exit := s.get_node("Exit") as ExitDoor
	s.player.global_position = Vector2(1100, 528)
	hold_dir(1)
	await frames(90)
	check(not cleared and fam.act == FamilyDoor.Act.SHUT, "life 1: he stands before it and it stays shut")
	for i in 2:
		var n := causes.size()
		hold_dir(0)
		await frames(20)
		s.player.die(&"test")
		await until(func() -> bool: return causes.size() > n and s.player.is_active() and s.player.input_enabled, 300)
	check(await until(func() -> bool: return fam.act == FamilyDoor.Act.OPEN, 600) >= 0, "with a former life beside it, it opens")
	await frames(200)
	eq(fam._ghosts().filter(func(g: Ghost) -> bool: return g.is_waiting()).size(), 2, "both of them stand there")
	s.player.global_position = Vector2(960, 528)
	hold_dir(1)
	check(await until(func() -> bool: return fam.act == FamilyDoor.Act.THERE, 200) >= 0 and not cleared, "he comes near and it is gone")
	near(exit.position.x, fam.other.x, 0.5, "it is at the other end now")
	hold_dir(0)
	check(await until(func() -> bool: return causes.size() == 3, 300) >= 0 and causes[-1] == &"ghost", "and the other one gets whoever stands and looks", causes)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 300)
	check(exit.position.x > 1100.0 and fam.act == FamilyDoor.Act.SHUT, "the next life finds the door where it was, shut")


func test_a_life_that_ended_on_the_switch_holds_the_door() -> void:
	var s := await _open(5)
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray("dir r|to 456|jump 22|grounded|to 800|dir 0|wait 90|life|dir r|to 2000|life|wait 300|dir r|to 456|jump 22|grounded|to 742|jump 22|grounded|to 1190|clear".split("|")))
	check(r.ok, "the door is held, nobody takes it, he walks in", r)
	eq((s.get_node("Family") as TrapBase).trigger_count, 0, "it has not been carried off")
