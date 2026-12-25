extends TestSuite
## Batch 16, Level 050 (built as 046) stage 2 (reference L46 S2 and our own additions): lines that answer what he does (Rungs), the pillar that ducks behind his
## back, pushes and lifts (Pusher), the second way up, and the climb after a fall without a Restart.

const Rungs := preload("res://traps/rungs.gd")
const Pusher := preload("res://traps/pusher.gd")


func before_each() -> void:
	release_all()
	await super()


func _stage(more: Array[Node], spawn := Vector2(640, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 0, 48, 720), Rect2(1248, 0, 48, 720), Rect2(48, 576, 900, 144)] as Array[Rect2]
	s.add_child(t)
	for n in more:
		s.add_child(n)
	world.add_child(s)
	await frames(3)
	return s


func _rungs(mode: int, lines: Array[Rect2], p := {}) -> Node:
	var n := Rungs.new()
	n.name = "Rungs"
	n.mode = mode
	n.lines = lines
	for k: String in p:
		n.set(k, p[k])
	return n


func _pusher(p := {}) -> Node:
	var n := Pusher.new()
	n.name = "Pusher"
	n.x_from = 200.0
	n.x_to = 940.0
	for k: String in p:
		n.set(k, p[k])
	return n


func _face(d: String) -> void:
	Input.action_press(d)
	await frames(1)
	Input.action_release(d)
	await frames(12)


func test_a_shy_line_is_there_behind_his_back() -> void:
	var n := _rungs(Rungs.Mode.SHY, [Rect2(300, 500, 96, 6), Rect2(900, 500, 96, 6)] as Array[Rect2])
	var s := await _stage([n])
	await _face("move_right")
	check(n.is_there(0) and not n.is_there(1), "he looks right: only the left one is there")
	await _face("move_left")
	check(n.is_there(1) and not n.is_there(0), "he looks left: only the right one is there")
	s.reset_stage()


func test_the_shy_line_under_him_stays() -> void:
	var n := _rungs(Rungs.Mode.SHY, [Rect2(600, 500, 96, 6)] as Array[Rect2])
	var s := await _stage([n])
	s.player.global_position = Vector2(620, 480)
	s.player.facing = -1
	await frames(40)
	near(s.player.global_position.y, 500.0, 1.0, "he stands on it")
	await _face("move_right")
	near(s.player.global_position.y, 500.0, 1.0, "and still does when he looks at its middle")
	s.reset_stage()


func test_a_restless_line_goes_from_under_him_and_comes_back() -> void:
	var n := _rungs(Rungs.Mode.RESTLESS, [Rect2(600, 500, 96, 6)] as Array[Rect2], {"back": 0.5})
	var s := await _stage([n])
	s.player.global_position = Vector2(640, 480)
	await frames(60)
	near(s.player.global_position.y, 576.0, 1.0, "he stood still: it is gone")
	await frames(40)
	check(n.is_there(0), "it is back")
	s.reset_stage()


func test_the_pillar_is_tall_only_while_he_looks_and_never_kills() -> void:
	var n := _pusher()
	var s := await _stage([n])
	var died := [0]
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] += 1)
	await _face("move_left")
	n.fire()
	await frames(20)
	near(n.height(), 96.0, 0.5, "he looks at it: tall")
	await _face("move_right")
	near(n.height(), 20.0, 0.5, "he has turned his back: low")
	await frames(140)
	eq(died[0], 0, "it pushes, it does not kill")
	check(s.player.global_position.x > 940.0, "it has pushed him over the edge", s.player.global_position)
	eq(n.state, TrapBase.State.BEFORE, "it is ready again")
	n.fire()
	eq(n.runs, 2, "and comes a second time in the same life")
	s.reset_stage()


func test_the_pillar_carries_him_and_lifts_him() -> void:
	var n := _pusher({"lift": 192.0})
	var s := await _stage([n])
	await _face("move_right")
	n.fire()
	while n.current_rect().end.x < 600.0:
		await frames(1)
	s.player.global_position = Vector2(n.current_rect().get_center().x + 6.0, n.current_rect().position.y - 4.0)      # the jump itself is the bot's business
	await frames(150)
	near(s.player.global_position.y, 576.0 - 192.0, 1.5, "he stands on top of it")
	near(n.current_rect().end.x, 940.0, 1.0, "at the end of its way")
	await frames(60)
	near(n.height(), 192.0, 0.5, "it waits as long as he is on it")
	s.reset_stage()


func _level() -> Stage:
	var s: Stage = (load("res://scenes/stages/l050/s02.tscn") as PackedScene).instantiate()
	world.add_child(s)
	await frames(3)
	return s


func _solution() -> PackedStringArray:
	return WorldRegistry.level_def(50).stages[1].solution


## Where he goes when he is not on the usual way: the wall ladder instead of the steps.
const WALLWAY := "dir r|to 1080|jump 6|grounded|wait 1|jump 6|grounded|dir l|jump 6|grounded|dir r|jump 6|grounded|dir l|jump 6|grounded|dir r|jump 6|grounded|dir l|jump 6|grounded|to 1124|jump 6|wait 11|dir r|wait 1|dir 0|grounded|wait 4|dir l|to 1036|jump 6|grounded|wait 1|jump 6|grounded"


func test_the_wall_ladder_is_a_second_way() -> void:
	var s := await _level()
	var sol := _solution()
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray(WALLWAY.split("|")) + sol.slice(sol.find("to 600")))
	check(r.ok and bot.deaths == 0, "up the wall and on to the door", r)


func test_he_can_climb_again_after_every_fall() -> void:
	var sol := _solution()
	runner.timeout_frames = 60 * 70 * QaSpec.wrong_routes("l050_s02").size()
	for w: Dictionary in QaSpec.wrong_routes("l050_s02"):
		var s := await _level()
		var bot := SolutionBot.new(get_tree(), s)
		await bot.run(PackedStringArray(w.route))
		var again := SolutionBot.new(get_tree(), s)
		var r := await again.run(PackedStringArray(["dir r", "wait 420", "dir 0", "wait 90"]) + sol)
		check(r.ok and again.deaths == 0, "'%s': the solution clears without a Restart" % w.label, r)
		again.release_all()
		s.queue_free()
		await frames(2)
