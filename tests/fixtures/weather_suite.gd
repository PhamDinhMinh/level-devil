class_name WeatherSuite
extends TestSuite
## Shared by the suites of Level 047: opens a stage and plays it with a driver, a player who watches and answers (called every frame).

var cleared := false
var causes: Array[StringName] = []


func after_each() -> void:
	release_all()
	await super()


func open_stage(i: int) -> Stage:
	cleared = false
	causes.clear()
	var s: Stage = await add_stage("res://scenes/stages/l047/s0%d.tscn" % i)
	s.cleared.connect(func(_s: Stage) -> void: cleared = true)
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: causes.append(c))
	await alive(s)
	return s


func alive(s: Stage) -> void:
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 240)


func drive(s: Stage, step: Callable, most: int, lives := 1) -> int:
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
	hold_dir(0)
	release("jump")
	return most


## Holding right dies within `most` s; returns the stage with him dead.
func naive(i: int, most := 3.0) -> Stage:
	var s := await open_stage(i)
	hold_dir(1)
	var n := await until(func() -> bool: return causes.size() > 0, int(most * 60.0))
	check(n >= 0, "047·%d: holding right dies within %.1f s" % [i, most])
	metric("l047_s%d_naive_s" % i, snappedf(n / 60.0, 0.01))
	hold_dir(0)
	return s
