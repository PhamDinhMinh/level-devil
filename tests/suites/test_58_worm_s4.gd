extends WormDriver
## Level 046·4 "Swallowed" (traps/worm_swallow.gd): from the side the mouth kills, from above it is the way; the belly answers every landing; both ways in; reset.


## high: he climbs to the second stone and steps off it into the mouth; else he jumps in from the first.
func _eaten(s: Stage, high: bool) -> Callable:
	var w := s.get_node("Worm") as WormSwallow
	return func(p: Player) -> void:
		var x := p.global_position.x
		var y := p.global_position.y
		var ground := p.is_on_floor()
		if w.phase == WormSwallow.Phase.BELLY:
			var low := y > 372.0
			hold_dir(-1 if low else 1)
			if not low and w.fallen and w.ring_f < 0 and x > 2270.0 and x < 2304.0:
				hold_dir(-1)
			for r in w.meals:
				var d := (r.get_center().x - x) * (-1.0 if low else 1.0)
				if ground and absf(r.end.y - y) < 4.0 and d > 0.0 and d < 62.0:
					press("jump")
			return
		match w.phase:
			WormSwallow.Phase.DOOR:
				hold_dir(1)
			WormSwallow.Phase.EAT:
				hold_dir(-1 if x > 340.0 else 0)
			_:
				if not ground and w.phase != WormSwallow.Phase.GAPE:
					hold_dir(1)
				elif y > 500.0:
					hold_dir(1)
					if ground and ((w.phase == WormSwallow.Phase.WAIT and x > 570.0 and x < 620.0)):
						press("jump")
				elif not ground:
					hold_dir(0 if absf(x - w.wx) < 8.0 else (1 if x < w.wx else -1))
				elif high:
					hold_dir(1)
					if y > 440.0 and x > 660.0:
						press("jump")
					elif y < 440.0 and x > 780.0 and w.up < 1.0:
						hold_dir(0)
				elif w.phase == WormSwallow.Phase.GAPE and w.up >= 1.0:
					hold_dir(-1)
					if x < 662.0:
						press("jump")
				else:
					hold_dir(1 if x < 680.0 else 0)


func test_holding_right_dies_at_the_door() -> void:
	var s := await naive(4)
	await ready_again(s)
	eq((s.get_node("Worm") as WormSwallow).phase, WormSwallow.Phase.DOOR, "the door is there again")


func test_both_ways_in_lead_out() -> void:
	for high in [false, true]:
		var s := await open(4)
		var w := s.get_node("Worm") as WormSwallow
		var n := await drive(s, _eaten(s, high), 60 * 40)
		check(cleared, "%s: cleared (died of %s after %d f at %s; %s, mouth %.0f, gulps %d, walls %s, ring %d)" % ["high" if high else "low", causes, n, s.player.global_position,
			WormSwallow.Phase.keys()[w.phase], w.wx, w.gulps, w.walls, w.ring_f])
		check(w.fallen, "the door was swallowed deeper")
		metric("s4_%s_s" % ("high" if high else "low"), snappedf(n / 60.0, 0.01))
		s.queue_free()
		await frames(2)


## Whoever waits in the belly is digested; the next life starts in front of the door, on the first screen.
func test_the_belly_closes_and_a_death_puts_everything_back() -> void:
	var s := await open(4)
	var w := s.get_node("Worm") as WormSwallow
	w.fire(s.player)
	w._arrive(s.player)
	check(s.view_at(200.0, 1416.0) == WormSwallow.SECOND_SCREEN, "the second screen is shown")
	var n := await until(func() -> bool: return causes.size() > 0, 60 * 20)
	check(n > 60 and causes[0] == &"worm", "the wall reaches him in the end (no softlock)", n)
	metric("s4_digested_s", snappedf(n / 60.0, 0.01))
	await ready_again(s)
	eq([w.phase, w.gulps, w.fallen, s.player.visible], [WormSwallow.Phase.DOOR, 0, false, true], "all is back")
	check(s.view_at(528.0, 96.0) == WormSwallow.FIRST_SCREEN, "on the first screen")
	near(s.player.global_position.x, 96.0, 4.0, "at the start")


func test_a_landing_in_the_belly_is_a_gulp() -> void:
	var s := await open(4)
	var w := s.get_node("Worm") as WormSwallow
	w._arrive(s.player)
	await until(func() -> bool: return w._arrived, 60)
	await frames(10)
	eq(w.gulps, 0, "not his coming down the throat")
	press("jump")
	await frames(40)
	release("jump")
	eq(w.gulps, 1, "every landing after that makes it gulp")
	eq(w.wall_to.x, 1344.0 + 120.0 * w.gulps, "and the wall comes a step nearer")
