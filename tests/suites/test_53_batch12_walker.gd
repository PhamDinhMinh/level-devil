extends TestSuite
## Batch 12, reference L42 (docs/research/batch12_l42_measured.md): the block that walks (Walker).


func _stage(more: Array[Node], solids: Array[Rect2] = [Rect2(0, 576, 1296, 144)], spawn := Vector2(300, 576), open := false) -> Stage:
	var s := Stage.new()
	s.open_sides = open
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for n in more:
		s.add_child(n)
	world.add_child(s)
	await frames(2)
	return s


func _walker(x: float, p := {}, nam := "Walker") -> Walker:
	var w := Walker.new()
	w.name = nam
	w.rect = Rect2(x - 21.0, 534, 42, 42)
	w.awake = true
	for k: String in p:
		w.set(k, p[k])
	return w


func _line(x: float, nam := "Line") -> LapLine:
	var l := LapLine.new()
	l.name = nam
	l.line = x
	return l


func test_it_walks_and_stops_at_a_wall_or_turns() -> void:
	var a := _walker(700)
	var b := _walker(700, {"turns": true, "rect": Rect2(679, 294, 42, 42)}, "Up")
	var s := await _stage([a, b], [Rect2(0, 576, 1296, 144), Rect2(560, 528, 40, 48), Rect2(0, 336, 1296, 24), Rect2(560, 280, 40, 56)], Vector2(300, 576))
	await frames(30)
	near(a.at.x, 700 - 32 * 1.6, 2.0, "96 pt/s to the left")
	await frames(60)
	near(a.at.x, 621.0, 0.2, "it stands at the wall")
	check(b.at.x > 630.0 and b.way == 1, "the other one has turned round")
	eq(b.turn_count, 1, "once")
	s.reset_stage()
	await frames(2)
	near(a.at.x, 700.0, 4.0, "a new life puts it back")


func test_it_waits_until_it_fires() -> void:
	var w := _walker(700, {"awake": false, "fire_with": NodePath("../Line")})
	var s := await _stage([_line(330.0), w])
	await frames(30)
	eq(w.at.x, 700.0, "it sleeps")
	hold_dir(1)
	await frames(12)
	hold_dir(0)
	await frames(10)
	check(w.at.x < 700.0, "off it goes")
	eq(s.player.state, Player.State.ACTIVE, "nobody is hurt")


func test_he_pushes_it_both_ways_at_the_set_speeds() -> void:
	for c: Array in [[0.0, 244.0], [-1.0, 148.0], [168.0, 168.0]]:
		var w := _walker(400, {"push_against": c[0]})
		var s := await _stage([w])
		hold_dir(1)
		await frames(40)
		var x := w.at.x
		await frames(30)
		near((w.at.x - x) * 2.0, c[1], 3.0, "against its way, %s" % c[0])
		near(s.player.feet_rect().end.x, w.at.x - 21.0, 1.0, "he is right behind it")
		hold_dir(0)
		await frames(3)
		s.queue_free()
		await frames(2)
	var w2 := _walker(500, {"push_along": 188.0})
	var s2 := await _stage([w2], [Rect2(0, 576, 1296, 144)], Vector2(600, 576))
	hold_dir(-1)
	await frames(60)
	var x2 := w2.at.x
	await frames(30)
	near((x2 - w2.at.x) * 2.0, 188.0, 3.0, "from behind")
	near(s2.player.feet_rect().position.x, w2.at.x + 21.0, 1.0, "he is right behind it")
	hold_dir(0)


func test_a_wall_ends_the_push_and_two_cannot_be_pushed() -> void:
	var w := _walker(400)
	var s := await _stage([w], [Rect2(0, 576, 1296, 144), Rect2(560, 528, 40, 48)])
	hold_dir(1)
	await frames(90)
	near(w.at.x, 539.0, 0.2, "up to the wall")
	near(s.player.feet_rect().end.x, 518.0, 1.0, "and he stands behind it")
	hold_dir(0)
	s.queue_free()
	await frames(2)
	var a := _walker(400, {}, "A")
	var b := _walker(520, {}, "B")
	s = await _stage([a, b])
	hold_dir(1)
	await frames(50)
	var x := a.at.x
	await frames(30)
	near((x - a.at.x) * 2.0, 96.0, 4.0, "the pair walks on")
	near(s.player.feet_rect().end.x, a.at.x - 21.0, 2.0, "and takes him along")
	hold_dir(0)


func test_who_stands_in_its_way() -> void:
	for c: Array in [[0.0, 0.0], [12.0, 12.0], [-1.0, 96.0]]:
		var w := _walker(350, {"shove": c[0]})
		var s := await _stage([w])
		await frames(40)
		var x := s.player.global_position.x
		await frames(30)
		near((x - s.player.global_position.x) * 2.0, c[1], 2.0, "shove %s" % c[0])
		eq(s.player.state, Player.State.ACTIVE, "it does not hurt")
		s.queue_free()
		await frames(2)


func test_he_rides_it_or_it_walks_away_under_him() -> void:
	for on: bool in [true, false]:
		var w := _walker(300, {"carry": on, "speed": 60.0})
		var s := await _stage([w], [Rect2(0, 576, 1296, 144)], Vector2(300, 534))
		await frames(18)
		near(s.player.global_position.y, 534.0, 0.5, "he stands on it")
		near(300.0 - s.player.global_position.x, (300.0 - w.at.x) if on else 0.0, 2.5, "carry %s" % on)
		s.queue_free()
		await frames(2)


func test_it_falls_over_an_edge() -> void:
	var w := _walker(700, {"rect": Rect2(679, 458, 42, 42)})
	var seen := []
	w.fell.connect(func(_w: Walker) -> void: seen.append("fell"))
	w.landed.connect(func(_w: Walker) -> void: seen.append("landed"))
	await _stage([w], [Rect2(0, 576, 1296, 144), Rect2(660, 500, 200, 24)])
	await frames(90)
	eq(w.at.y, 576.0, "it is down")
	eq(seen, ["fell", "landed"], "and has said so")
	check(w.at.x < 620.0, "walking on all the while")


func test_pace_hop_and_growth() -> void:
	var w := _walker(700, {"speed": 57.0, "pace_with": [NodePath("../Line")] as Array[NodePath], "pace_speeds": [75.0] as Array[float], "pace_hop": 14.0,
		"size_with": [NodePath("../Line")] as Array[NodePath], "sizes": [Vector2(106, 102)] as Array[Vector2]})
	await _stage([_line(330.0), w])
	hold_dir(1)
	await frames(12)
	hold_dir(0)
	var top := 0.0
	for i in 20:
		await frames(1)
		top = minf(top, w._lift)
	near(top, -14.0, 1.5, "it hops")
	await frames(20)
	eq(w._lift, 0.0, "and is down again")
	eq(w.size, Vector2(106, 102), "it has grown")
	var x := w.at.x
	await frames(30)
	near((x - w.at.x) * 2.0, 75.0, 2.0, "and is quicker")


func test_growing_beside_a_wall_it_moves_over_and_lifts_who_stands_on_it() -> void:
	var l := _line(-999.0)
	var w := _walker(640, {"speed": 0.0, "size_with": [NodePath("../Line")] as Array[NodePath], "sizes": [Vector2(142, 142)] as Array[Vector2]})
	var s := await _stage([l, w], [Rect2(0, 576, 1296, 144), Rect2(560, 300, 40, 276)], Vector2(640, 534))
	await frames(5)
	l.fire(null)
	await frames(40)
	near(w.current_rect().position.x, 600.0, 0.6, "flush with the wall")
	near(s.player.global_position.y, 434.0, 1.0, "he is up there")


func test_it_presses_buttons() -> void:
	var b := MovingBlock.new()
	b.name = "Button"
	b.block_rect = Rect2(500, 564, 24, 12)
	b.trigger_rect = Rect2(500, 560, 24, 16)
	b.solid = false
	b.steps = [{"to": Vector2(0, 6), "time": 0.03}] as Array[Dictionary]
	var w := _walker(600, {"presses": [NodePath("../Button")] as Array[NodePath]})
	var s := await _stage([b, w])
	await frames(20)
	eq(b.state, TrapBase.State.BEFORE, "not yet")
	await frames(30)
	check(b.state != TrapBase.State.BEFORE, "pressed")
	s.reset_stage()
	await frames(3)
	eq(b.state, TrapBase.State.BEFORE, "and again in the next life")


func test_the_killing_kind() -> void:
	var w := _walker(400, {"kills": true, "speed": 144.0})
	var s := await _stage([w])
	await frames(10)
	eq(s.player.state, Player.State.ACTIVE, "still alive")
	var died := [0.0]
	s.player.died.connect(func(_c: StringName) -> void: died[0] = w.at.x - s.player.global_position.x)
	await frames(40)
	near(died[0], 24.0, 4.0, "its touch kills")


func test_it_copies_his_jumps_up_to_a_line() -> void:
	var w := _walker(700, {"kills": true, "copies": true, "copy_until": 600.0, "speed": 144.0})
	var s := await _stage([w])
	await frames(3)
	press("jump")
	await frames(3)
	release("jump")
	for i in 6:
		await frames(1)
		near(w._lift, s.player.global_position.y - 576.0, 0.6, "as high as he is")
	await frames(40)
	eq(w._lift, 0.0, "down with him")
	check(w.at.x < 600.0, "past the line")
	press("jump")
	await frames(6)
	release("jump")
	check(s.player.global_position.y < 560.0, "he jumps")
	eq(w._lift, 0.0, "it does not")


func test_it_comes_in_from_outside_and_goes_out_again() -> void:
	var w := _walker(-60, {"dir": 1, "speed": 300.0})
	await _stage([w], [Rect2(0, 576, 1296, 144), Rect2(260, 320, 80, 20)] as Array[Rect2], Vector2(300, 320), true)      # Nib out of its way
	await frames(40)
	near(w.at.x, 145.0, 12.0, "it is in")
	eq(w.at.y, 576.0, "on the ground")
	await frames(260)
	check(w.at.x > 1290.0 or w.gone, "and out, not at %s" % w.at)


func test_a_hollow_one_does_not_hold_him() -> void:
	var w := _walker(300, {"hollow": true, "speed": 0.0})
	var s := await _stage([w], [Rect2(0, 576, 1296, 144)], Vector2(300, 520))
	await frames(30)
	near(s.player.global_position.y, 576.0, 0.6, "right through it")


func test_a_line_with_a_band_and_a_step_that_slides_back() -> void:
	var low := _line(360.0, "Low")
	low.band = Vector2(100, 200)
	var hit := _line(360.0, "Hit")
	hit.band = Vector2(500, 600)
	var back := _line(-999.0, "Back")
	var h := HiddenPlatform.new()
	h.name = "Step"
	h.platform_rect = Rect2(500, 400, 48, 12)
	h.reveal = HiddenPlatform.Reveal.ALWAYS
	h.action = HiddenPlatform.Action.MOVE
	h.move_offset = Vector2(48, 0)
	h.carry = false
	h.fire_with = NodePath("../Hit")
	h.back_with = NodePath("../Back")
	await _stage([low, hit, back, h])
	hold_dir(1)
	await frames(30)
	hold_dir(0)
	eq(low.state, TrapBase.State.BEFORE, "he is not up there")
	eq(hit.state, TrapBase.State.AFTER, "but here")
	near(h.body.position.x, 48.0, 0.1, "the step is out")
	back.fire(null)
	await frames(20)
	near(h.body.position.x, 0.0, 0.1, "and in again")


## 042·4: Nib grows because of a button, there is no dome to be seen or entered.
func test_a_growth_without_a_dome() -> void:
	var dome := BodyDome.new()
	dome.name = "Growing"
	dome.dome_rect = Rect2(60, 600, 0, 0)
	dome.custom_scale = Vector2(2, 2)
	dome.delay = 0.0
	dome.grow_time = 0.2
	var s := await _stage([dome], [Rect2(0, 576, 1296, 144)] as Array[Rect2], Vector2(300, 576))
	await frames(5)
	check(dome.get_node_or_null("Look") == null, "nothing to be seen")
	eq(dome.trigger_rects().size(), 0, "nothing to walk into")
	eq(s.player.body_scale, Vector2.ONE, "and nothing happens by itself")
	dome.fire()
	await frames(30)
	near(s.player.body_scale.x, 2.0, 0.02, "another trap makes him grow")
	check(s.player.is_active(), "and he lives on")


## The bot waits for a walker with its eyes, not with a clock.
func test_the_bot_sees_a_walker_pass() -> void:
	eq(SolutionBot.check_syntax(PackedStringArray(["see W 400 l"])).size(), 0, "the command")
	eq(SolutionBot.check_syntax(PackedStringArray(["see W 400"])).size(), 1, "needs a way")
	var w := _walker(300, {"dir": 1, "speed": 120.0, "awake": true})
	w.name = "W"
	var s := await _stage([w], [Rect2(0, 576, 1296, 144), Rect2(560, 320, 80, 20)] as Array[Rect2], Vector2(600, 320))
	await SolutionBot.new(get_tree(), s).run(PackedStringArray(["see W 400 r"]))
	near(w.at.x, 400.0 + 120 * 2.0, 5.0, "it had just come past (the bot looks on for 120 frames after its last line)")
