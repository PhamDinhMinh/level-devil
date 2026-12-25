extends WormDriver
## Level 046·2 "Free Ride" (traps/worm_ferry.gd): a driver that watches the worm clears it in two ways, every trick answers what he does, a death puts it back.

## fast: he runs for its head and lets himself be thrown; else he paces about its middle and jumps from its front when it stops.
func _rider(s: Stage, fast: bool) -> Callable:
	var w := s.get_node("Ferry") as WormFerry
	return func(p: Player) -> void:
		var x := p.global_position.x
		var rel := x - w.wx
		if w.tail_awake and x > 1104.0 and p.is_on_floor():
			hold_dir(1 if x < 1200.0 else -1)
			return
		if w.phase == WormFerry.Phase.ASLEEP:
			hold_dir(1)
			if x > 300.0 and p.is_on_floor():
				press("jump")
			return
		if not p.is_on_floor():
			hold_dir(1 if (rel < 0.0 or (not w._on_back(p) and x > w.far_end() - 40.0)) else (-1 if rel > 40.0 else 0))
			return
		if w.phase == WormFerry.Phase.TURN and w.way > 0 and not fast:
			hold_dir(1)
			if rel > 52.0:
				press("jump")
			return
		if not w._on_back(p):
			hold_dir(1)
			return
		var dir := 1 if Input.is_action_pressed("move_right") else -1
		if w.way > 0 and fast:
			hold_dir(1 if rel < 30.0 else -1)
			return
		if rel > 34.0:
			dir = -1
		elif rel < -34.0:
			dir = 1
		elif w.way > 0 and w.pace > 210.0:
			dir = -1
		hold_dir(dir)


func test_holding_right_dies_in_the_teeth() -> void:
	var s := await naive(2)
	await ready_again(s)
	eq((s.get_node("Ferry") as WormFerry).phase, WormFerry.Phase.ASLEEP, "it is away again")


func test_a_rider_who_watches_clears_it() -> void:
	for fast in [false, true]:
		var s := await open(2)
		var w := s.get_node("Ferry") as WormFerry
		var n := await drive(s, _rider(s, fast), 60 * 60)
		check(cleared, "%s: cleared (died of %s after %d f at %s; worm %s at %.0f way %d, turned %d thrown %d bucked %d tail %s)" % ["fast" if fast else "slow", causes, n, s.player.global_position,
			WormFerry.Phase.keys()[w.phase], w.wx, w.way, w.turned, w.thrown, w.bucked, w.tail_awake])
		check(w.tail_awake, "the bank has swum off with him")
		eq(w.thrown > 0, fast, "thrown over its head only when ridden fast")
		print("ROUTE ", hands())
		metric("s2_%s_s" % ("fast" if fast else "slow"), snappedf(n / 60.0, 0.01))
		s.queue_free()
		await frames(2)


func test_standing_still_on_it_drowns_him_and_walking_brings_it_up() -> void:
	var s := await open(2)
	var w := s.get_node("Ferry") as WormFerry
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x > 300.0)
	press("jump")
	await until(func() -> bool: return w.riding, 120)
	release("jump")
	hold_dir(0)
	check(w.riding, "the leap is caught")
	var n := await until(func() -> bool: return causes.size() > 0, 240)
	check(n > 40, "it dives under a stander, with time to answer", n)
	metric("s2_still_f", n)
