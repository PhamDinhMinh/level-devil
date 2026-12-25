extends WormDriver
## Level 046·3 "Two Mouths" (traps/worm_pair.gd): what the two do together, the two ways to a door that is a door, the bait, the third time, the reset.


## Calls them to the place before the ledge, keeps clear, climbs the heads. bump: on the ledge he hops first, and the second one knocks itself out.
func _climber(s: Stage, bump: bool) -> Callable:
	var w := s.get_node("Pair") as WormPair
	return func(p: Player) -> void:
		var x := p.global_position.x
		var y := p.global_position.y
		if y < 440.0 and x > 940.0:                               # on the ledge
			if bump and w.bumps == 0:
				hold_dir(1 if x < 1000.0 else 0)
				if x >= 1000.0 and p.is_on_floor() and w.b.phase == WormPair.Phase.LAIR:
					press("jump")
				return
			hold_dir(1 if w.b.phase != WormPair.Phase.LAIR and w.b.phase != WormPair.Phase.TURN else 0)
			return
		if w.a.phase == WormPair.Phase.STUN and not w.a.bumped and w.b.phase == WormPair.Phase.STUN:
			hold_dir(1)
			if p.is_on_floor() and ((y > 520.0 and x > w.a.x - 80.0) or (y < 490.0 and x > w.b.x + 16.0)):
				press("jump")
			return
		if w.state == TrapBase.State.BEFORE and y < 490.0:       # softly down: nothing to be done, it is a landing
			hold_dir(1)
			return
		for k: WormPair.Worm in [w.a, w.b]:                      # away from the one that is after him
			if k.phase in [WormPair.Phase.SWIM, WormPair.Phase.HOLD] and absf(k.tgt - x) < 100.0:
				hold_dir(-1 if x <= k.tgt and x > 210.0 else 1)
				return
		if w.a.phase == WormPair.Phase.LAIR and w.b.phase == WormPair.Phase.LAIR:
			hold_dir(1 if x < 850.0 else 0)
			if x >= 850.0 and p.is_on_floor():
				press("jump")
			return
		if w.a.phase == WormPair.Phase.TURN or w.a.phase == WormPair.Phase.SWIM:
			hold_dir(-1 if x > w.a.tgt - 110.0 else 0)
			return
		hold_dir(0)


func test_holding_right_dies_and_all_is_back() -> void:
	var s := await naive(3)
	var w := s.get_node("Pair") as WormPair
	await ready_again(s)
	eq([w.a.phase, w.b.phase, w.rams], [WormPair.Phase.LAIR, WormPair.Phase.LAIR, 0], "both are at home again")
	check(not door_of(s).enabled, "and the door is bait again")


func test_both_ways_to_the_door() -> void:
	for bump in [false, true]:
		var s := await open(3)
		var w := s.get_node("Pair") as WormPair
		var n := await drive(s, _climber(s, bump), 60 * 40)
		check(cleared, "%s: cleared (died of %s after %d f at %s; rams %d bumps %d, a %s %.0f, b %s %.0f)" % ["bump" if bump else "race", causes, n, s.player.global_position, w.rams, w.bumps,
			WormPair.Phase.keys()[w.a.phase], w.a.x, WormPair.Phase.keys()[w.b.phase], w.b.x])
		print("ROUTE ", hands())
		metric("s3_%s_s" % ("bump" if bump else "race"), snappedf(n / 60.0, 0.01))
		s.queue_free()
		await frames(2)


## The third call they answer one after the other: no step, and the second one strikes where he goes.
func test_the_third_time_one_hangs_back() -> void:
	var s := await open(3)
	var w := s.get_node("Pair") as WormPair
	w.rams = 2
	hold_dir(1)
	await until(func() -> bool: return w.a.phase == WormPair.Phase.TURN, 60)
	w.a.tgt = 880.0
	w.b.tgt = 880.0
	hold_dir(0)
	var n := await until(func() -> bool: return w.held == 1, 200)
	check(n >= 0 and w.a.phase != WormPair.Phase.STUN and w.b.phase != WormPair.Phase.STUN, "no ram")


func test_a_trodden_head_wakes() -> void:
	var s := await open(3)
	var w := s.get_node("Pair") as WormPair
	w.a.tgt = 880.0
	w._ram(s.player)
	await frames(2)
	s.player.global_position = Vector2(w.a.x, 440)
	await frames(4)
	await until(func() -> bool: return s.player.is_on_floor(), 60)
	await frames(1)
	check(w.a.wake <= 36 and w.b.wake > 60, "the one he stands on, not the other", [w.a.wake, w.b.wake])
	var n := await until(func() -> bool: return causes.size() > 0, 60)
	check(n > 20, "and bites him, with time to go", n)
	s.restart()
	await frames(3)
	eq([w.a.phase, w.rams], [WormPair.Phase.LAIR, 0], "Restart puts both home")
