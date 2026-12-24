extends TestSuite
## Batch 15, reference L45 S1 (docs/research/batch15_l45_measured.md): the buttons change hands (traps/takeover.gd).

const Takeover := preload("res://traps/takeover.gd")

var trap: TrapBase


## A plain room: teeth in front of him, the switch at 200, the door at `door_x`, a pit only if asked for.
func _room(spawn_x := 700.0, p := {}, pit := false, door_x := 1100.0) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(spawn_x, 480)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	var solids: Array[Rect2] = [Rect2(0, 0, 1296, 240), Rect2(0, 240, 48, 480), Rect2(1248, 240, 48, 480)]
	if pit:
		solids.append_array([Rect2(48, 480, 466, 240), Rect2(610, 480, 638, 240)] as Array[Rect2])
	else:
		solids.append(Rect2(48, 480, 1200, 240))
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	trap = Takeover.new()
	trap.name = "Baton"
	trap.set("trigger_rect", Rect2(48, 240, 1200, 240))
	trap.set("teeth_feet", Vector2(800, 480))
	trap.set("switch_feet", Vector2(200, 480))
	trap.set("door", NodePath("../Exit"))
	trap.set("pit_x", 562.0)
	for k: String in p:
		trap.set(k, p[k])
	s.add_child(trap)
	var e := ExitDoor.new()
	e.name = "Exit"
	e.position = Vector2(door_x, 480)
	s.add_child(e)
	world.add_child(s)
	await frames(2)
	return s


## The buttons by hand, without the bot's wait at the end: press r|l|0, wait N, jump N, led X (the one who obeys gets to x), x X (Nib gets to x).
func _do(s: Stage, line: String) -> void:
	for c in line.split("|", false):
		var q := c.split(" ")
		match q[0]:
			"press": hold_dir({"r": 1, "l": -1, "0": 0}[q[1]])
			"wait": await frames(int(q[1]))
			"jump":
				press("jump")
				await frames(int(q[1]))
				release("jump")
			"led", "x":
				var at := func() -> float: return trap.led_x() if q[0] == "led" else s.player.global_position.x
				var side := signf(float(q[1]) - at.call())
				for i in 600:
					if (float(q[1]) - at.call()) * side <= 0.0 or not s.player.is_active():
						break
					await frames(1)


func _bot(s: Stage, line: String) -> Dictionary:
	var bot := SolutionBot.new(runner.get_tree(), s)
	var r := await bot.run(PackedStringArray(line.split("|")))
	bot.release_all()
	return r


const UP := "press r|x 726|jump 6|wait 20|press 0|wait 50"


func test_over_the_teeth_he_hangs_and_the_teeth_obey() -> void:
	var s := await _room()
	await _do(s, UP)
	var p := s.player
	eq(trap.who, Takeover.Who.TEETH, "the teeth obey")
	near(p.global_position.y, 240.0, 0.1, "he hangs under the ceiling")
	near(absf(p.rotation), PI, 0.01, "upside down")
	var x := p.global_position.x
	var t0: float = trap.t_body.position.x
	await _do(s, "press l|wait 30")
	near(t0 - trap.t_body.position.x, 122.0, 8.0, "his run speed")
	near(p.global_position.x, x, 0.1, "he does not move")
	await _do(s, "press 0|wait 10|jump 6")
	await frames(6)
	check(trap.t_body.position.y < 435.0, "his jump", trap.t_body.position.y)
	eq(p.state, Player.State.ACTIVE, "he lives")


func test_the_buttons_go_from_teeth_to_switch_to_door() -> void:
	var s := await _room()
	await _do(s, UP + "|press l|led 236|press 0|wait 12")
	eq(trap.who, Takeover.Who.SWITCH, "touched: the switch obeys")
	check(trap.t_body.position.x - trap.s_body.position.x >= 45.0, "the teeth have started back")
	await _do(s, "press l|wait 8|press r|wait 60")
	eq(trap.who, Takeover.Who.TEETH, "the switch touches them: the teeth obey again")
	await _do(s, "press 0|wait 12|press l|wait 60|press 0")
	check(trap.who != Takeover.Who.DOOR, "not the door yet")
	s.queue_free()
	await frames(2)
	s = await _room()
	await _do(s, UP + "|press l|led 252|jump 6|led 168|press 0|wait 15|press r|led 1060|wait 20|press 0")
	eq(trap.who, Takeover.Who.DOOR, "then the door")
	check(not trap.s_body.visible, "the switch is gone")
	await frames(80)
	check(trap.s_body.visible, "and comes out again")
	near(trap.s_body.position.x, 200.0, 0.1, "at home")
	near((s.get_node("Exit") as ExitDoor).position.x, trap.d_body.position.x, 0.1, "the exit goes with its body")


func test_the_door_on_the_switch_brings_him_down_and_both_obey() -> void:
	var s := await _room()
	await _do(s, UP + "|press l|led 252|jump 6|led 168|press 0|wait 15|press r|led 1060|wait 20|press 0|wait 80|press l|led 226|press 0|wait 4")
	eq(trap.who, Takeover.Who.DOOR, "while he falls only the door obeys")
	await frames(62)
	var p := s.player
	eq(trap.who, Takeover.Who.BOTH, "down")
	check(p.ride == null and p.rotation == 0.0, "he is himself again")
	near(p.global_position.y, 480.0, 0.5, "on the floor")
	var x := p.global_position.x
	var dx: float = trap.d_body.position.x
	await _do(s, "press r|wait 20|press 0|wait 8")
	near(x - p.global_position.x, trap.d_body.position.x - dx, 6.0, "the same way, the other way round")
	check(trap.d_body.position.x > dx + 60.0, "the door went right")
	var r := await _bot(s, "press r|clear 200")
	check(r.cleared, "they meet, and he is in", r)


func test_teeth_break_the_door() -> void:
	var s := await _room()
	var cause := [&"", true]
	s.player.died.connect(func(c: StringName) -> void: cause.assign([c, (s.get_node("Exit") as ExitDoor).visible]))
	await _do(s, UP + "|press r|wait 100")
	eq(cause[0], &"door", "it breaks and he is dead")
	check(not cause[1], "the door is gone")


func test_what_falls_into_the_pit_costs_his_life() -> void:
	var s := await _room(700.0, {}, true)
	var cause := [&""]
	s.player.died.connect(func(c: StringName) -> void: cause[0] = c)
	await _do(s, UP + "|press l|wait 150")
	eq(cause[0], &"fall", "the teeth fell, he dies")


func test_teeth_nobody_leads_pace_up_and_down() -> void:
	var s := await _room(700.0, {"pace": 96.0, "pace_left": Vector2(124, 486), "pace_right": Vector2(634, 1224)})
	await _do(s, UP + "|press l|led 236|press 0|wait 12")
	var lo := INF
	var hi := -INF
	for i in 600:
		await frames(1)
		lo = minf(lo, trap.t_body.position.x)
		hi = maxf(hi, trap.t_body.position.x)
		if trap.who == Takeover.Who.TEETH:
			break
	check(hi > 480.0 and hi < 492.0, "as far as the pit", hi)
	eq(trap.who, Takeover.Who.TEETH, "back at the switch that stands still they have the buttons again")


func test_a_new_life_and_a_restart_put_everything_back() -> void:
	var s := await _room()
	for step: String in ["", "|press l|led 236|press 0|wait 12", "|press l|led 252|jump 6|led 168|press 0|wait 15|press r|led 1060|wait 20|press 0|wait 80|press l|led 226|press 0|wait 70"]:
		await _do(s, UP + step)
		check(trap.who != Takeover.Who.NIB, "it has begun")
		s.restart()
		await frames(3)
		var p := s.player
		eq(trap.who, Takeover.Who.NIB, "nobody but him obeys")
		check(p.ride == null and p.rotation == 0.0 and not p.reverse_x, "he is himself")
		near(p.global_position.x, 700.0, 0.1, "at the start")
		near(trap.t_body.position.x, 800.0, 0.1, "teeth home")
		near((s.get_node("Exit") as ExitDoor).position.x, 1100.0, 0.1, "door home")
		check(not trap.s_body.visible, "no switch")


## The stage itself: all three ways to the end, and the two ways past the switch.
func test_045_1_has_more_than_one_way() -> void:
	const A := "dir r|to 512|jump 6|to 726|jump 6|wait 20|press 0|wait 40"
	const C := A + "|press l|led 620|jump 6|led 252|jump 6|led 168|press 0|wait 20|press r|wait 6|led 518|jump 6|led 990|press 0|wait 10"
	const D := C + "|press l|led 660|press 0|wait 190|press l|led 612|jump 6|led 340|jump 6"
	var ways := {
		"he jumps the pit": D + "|led 144|press 0|grounded 200|wait 55|press r|to 610|jump 6|clear 200",
		"both to the walls, the door jumps it": D + "|grounded 200|wait 115|press r|led 240|jump 6|led 518|jump 6|clear 200",
		"the door runs while he falls": C + "|press l|led 660|press 0|wait 300|press l|led 624|jump 6|led 440|jump 6|led 215|press r|led 340|jump 6|led 518|jump 6|clear 200",
	}
	for k: String in ways:
		var s := await _045()
		var r := await _bot(s, ways[k])
		check(r.cleared, k, r)
		s.queue_free()
		await frames(2)
	var s2 := await _045()
	await _bot(s2, A + "|press l|led 620|jump 6|led 240|press 0|wait 285|press r|jump 6|led 518|jump 6|led 990|press 0|wait 10")
	eq(s2.get_node("Baton").who, Takeover.Who.DOOR, "touched from the right: wait for the teeth, jump them, on to the door")


func _045() -> Stage:
	var s: Stage = (load("res://scenes/stages/l045/s01.tscn") as PackedScene).instantiate()
	world.add_child(s)
	await frames(2)
	return s
