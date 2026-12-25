extends WormDriver
## Level 046·5 "The Floor Wakes" (traps/worm_floor.gd): each block answers what he does; the door changes ends; a driver who watches clears it.


## from: the block he lets himself be lifted on for the last jump (1 = beside the head, 2 = one further, over the gap).
func _walker(s: Stage, from: int) -> Callable:
	var w := s.get_node("Floor") as WormFloor
	return func(p: Player) -> void:
		var x := p.global_position.x
		var ground := p.is_on_floor()
		var way := -1 if w.act in [WormFloor.Act.AWAY, WormFloor.Act.HOME] else 1
		var m := w.segs[w.mouth]
		var h := w.top - p.global_position.y
		if w.act == WormFloor.Act.HOME and w.under(p) == 0:
			hold_dir(1 if x < 110.0 else (-1 if x > 130.0 else 0))
			return
		if w.act == WormFloor.Act.HOME and x < w.segs[from].x + 100.0 and w.segs[from].dive < 0:       # up
			if not ground:
				hold_dir(-1)
				return
			var need := 110.0 if from == 1 else 260.0
			if h < need and w.under(p) == from:
				hold_dir(0 if x < w.segs[from].x + 40.0 else -1)
			else:
				hold_dir(-1)
				if w.under(p) == from and x < w.segs[from].x + 6.0:
					press("jump")
			return
		var edge := (m.x - 20.0 - x) if way > 0 else (x - m.x - WormFloor.WIDE - 20.0)                 # to the mouth
		if ground and edge > -8.0 and edge < 90.0 and not (w.mouth_f > int(w.mouth_open * 60.0) + 8 and w.mouth_f < int(w.mouth_open * 60.0) + 22):
			hold_dir(way if edge > 6.0 else 0)
			return
		hold_dir(way)
		if w.act == WormFloor.Act.TILT and ground:
			var i := w.under(p)
			if i >= 4 and i < 7 and w.segs[i + 1].x - x < 34.0 and w.segs[i + 1].h > w.segs[i].h + 8.0:
				press("jump")


func test_holding_right_dies_in_the_mouth() -> void:
	var s := await naive(5)
	await ready_again(s)
	var w := s.get_node("Floor") as WormFloor
	eq([w.act, w.segs[w.mouth_first].h], [WormFloor.Act.ASLEEP, 0.0], "it sleeps again")


func test_it_can_be_cleared() -> void:
	for from in [1, 2]:
		var s := await open(5)
		var w := s.get_node("Floor") as WormFloor
		var n := await drive(s, _walker(s, from), 60 * 60)
		check(cleared, "from %d: cleared (died of %s after %d f at %s; %s, mouth %d %d, lifts %d dives %d, h %s)" % [from, causes, n, s.player.global_position, WormFloor.Act.keys()[w.act], w.mouth, w.mouth_f,
			w.lifts, w.dives, w.segs.map(func(q: WormFloor.Seg) -> int: return int(q.h))])
		metric("s5_from%d_s" % from, snappedf(n / 60.0, 0.01))
		s.queue_free()
		await frames(2)


func test_a_stander_is_carried_into_the_teeth_and_a_lander_goes_under() -> void:
	for hop in [false, true]:
		var s := await open(5)
		var w := s.get_node("Floor") as WormFloor
		await run_to(s.player, 400.0)
		hold_dir(0)
		await until(func() -> bool: return w.mouth_f >= 0, 60)
		check(w.act == WormFloor.Act.AWAKE, "it is awake")
		hold_dir(-1)
		await frames(20)
		hold_dir(0)
		if hop:
			press("jump")
			await frames(10)
			release("jump")
		var n := await until(func() -> bool: return causes.size() > 0, 600)
		check(n > 45, "%s: he had time to go" % ("lander" if hop else "stander"), n)
		eq(causes[0] if not causes.is_empty() else &"", &"worm" if hop else &"hazard", "how he dies")
		s.restart()
		await frames(3)
		check(w.act == WormFloor.Act.ASLEEP and w.segs.all(func(q: WormFloor.Seg) -> bool: return q.h == 0.0), "Restart puts the floor to sleep")
		s.queue_free()
		await frames(2)
