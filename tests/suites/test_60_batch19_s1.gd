extends TestSuite
## Level 048·1 "Stage Clear!" (docs/BATCH_17_20_REWORK_BUILD.md): the first clear is a lie; cleared by a driver that watches, holding right dies soon.

const S := "res://scenes/stages/l048/s0%d.tscn"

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
	metric("l048_s%d_naive_s" % i, snappedf(n / 60.0, 0.01))
	hold_dir(0)
	return s


func test_holding_right_dies_soon() -> void:
	await _naive(1, 3.0)


func _clear_driver(s: Stage) -> Callable:
	var c := s.get_node("Clear") as FalseClear
	return func(p: Player) -> void:
		var x := p.global_position.x
		if c.act == FalseClear.Act.SECOND and c.dark_done and c._fade.color.a > 0.0:
			hold_dir(-1 if x > 1000.0 else 0)
			return
		hold_dir(1)
		if p.is_on_floor() and c.act != FalseClear.Act.AWAY and ((x > 322.0 and x < 346.0) or (x > 580.0 and x < 608.0) or (c.dark_done and x > 1010.0 and x < 1044.0)):
			_jump()


func test_the_first_clear_is_a_lie_and_the_second_door_is_real() -> void:
	var s := await _open(1)
	var c := s.get_node("Clear") as FalseClear
	var log_ := {}
	var n := await _drive(s, func(p: Player) -> void:
		if c.act == FalseClear.Act.AWAY and not log_.has("away"):
			log_["away"] = true
			check(not cleared, "the stage does not count as cleared")
			check(s.view_at(p.global_position.y, p.global_position.x) == FalseClear.SECOND_SCREEN, "the second screen is shown")
		if c.act == FalseClear.Act.SECOND and not log_.has("back"):
			log_["back"] = true
			check(p.global_position.y < 300.0 and absf(p.global_position.x - 800.0) < 20.0, "he comes out of the ceiling", p.global_position)
		_clear_driver(s).call(p), 60 * 30)
	check(cleared and log_.size() == 2, "cleared (died of %s after %d f at %s, act %s)" % [causes, n, s.player.global_position, FalseClear.Act.keys()[c.act]])
	metric("l048_s1_clear_s", snappedf(n / 60.0, 0.01))


func test_whoever_runs_on_in_the_dark_dies_and_is_not_fooled_twice() -> void:
	var s := await _open(1)
	var c := s.get_node("Clear") as FalseClear
	var n := await _drive(s, func(p: Player) -> void:
		var was := c.dark_done
		c.dark_done = false
		_clear_driver(s).call(p)
		c.dark_done = was, 60 * 30)
	check(not cleared and causes.size() == 1, "the teeth in the dark (%d f)" % n)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	eq(c.act, FalseClear.Act.SECOND, "the next life goes straight to the real door")
	near(c._fade.color.a, 0.0, 0.01, "and nothing is dark any more")
	s.restart()
	await frames(3)
	eq(c.act, FalseClear.Act.FIRST, "Restart forgets it")
