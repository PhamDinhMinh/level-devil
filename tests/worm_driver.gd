class_name WormDriver
extends TestSuite
## Shared by the suites of Level 046 (58_worm_*): opens a stage, lets a watching driver play it, and writes his hands down as a bot route (`hands()`), from
## which the fixed `solution` of the spec was taken.

var cleared := false
var causes: Array[StringName] = []
var _hands: Array = []        ## [dir, jump, frames]


func after_each() -> void:
	release_all()
	await super()


func open(i: int) -> Stage:
	cleared = false
	causes.clear()
	_hands.clear()
	var s: Stage = await add_stage("res://scenes/stages/l046/s0%d.tscn" % i)
	s.cleared.connect(func(_s: Stage) -> void: cleared = true)
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: causes.append(c))
	await ready_again(s)
	return s


func ready_again(s: Stage) -> void:
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 240)


## Calls `step` every frame until the stage is cleared, he has died `lives` times, or `most` frames have gone.
func drive(s: Stage, step: Callable, most: int, lives := 1) -> int:
	var held := 0
	for i in most:
		if cleared or causes.size() >= lives:
			hold_dir(0)
			release("jump")
			return i
		if s.player.is_active():
			step.call(s.player)
		var j := Input.is_action_pressed("jump")
		var dir := int(Input.is_action_pressed("move_right")) - int(Input.is_action_pressed("move_left"))
		if not _hands.is_empty() and _hands[-1][0] == dir and _hands[-1][1] == j:
			_hands[-1][2] += 1
		else:
			_hands.append([dir, j, 1])
		if j:
			held += 1
			if held > 22:
				release("jump")
				held = 0
		await frames(1)
	return most


func hands() -> String:
	var out := PackedStringArray()
	var was := 9
	for h: Array in _hands:
		if h[0] != was:
			out.append("dir %s" % {1: "r", -1: "l", 0: "0"}[h[0]])
			was = h[0]
		out.append(("jump %d" if h[1] else "wait %d") % h[2])
	out.append("clear 300")
	return "|".join(out)


## Holding right from the start dies soon.
func naive(i: int) -> Stage:
	var s := await open(i)
	hold_dir(1)
	var n := await until(func() -> bool: return causes.size() > 0, 180)
	check(n >= 0, "stage %d: holding right dies within 3 s" % i, n)
	metric("s%d_naive_s" % i, snappedf(n / 60.0, 0.01))
	hold_dir(0)
	return s


func door_of(s: Stage) -> ExitDoor:
	return s.get_node("Exit") as ExitDoor
