extends WeatherSuite
## 047·5 "Catch the Sun": the door is in the sun. It follows, falls, sticks, sets, rises; then it is caught in the pit or reached over the clouds.


func _driver(u: SunDoor, k: CloudRide, by_clouds: bool) -> Callable:
	var mem := {"next": 0}
	return func(p: Player) -> void:
		var x := p.global_position.x
		var y := p.global_position.y
		var d := u.c.x - x
		match u.phase:
			SunDoor.Phase.SKY, SunDoor.Phase.FOLLOW:        # over the bridge, then stop
				hold_dir(1 if x < 900.0 else 0)
				if p.is_on_floor() and x > 578.0 and x < 600.0:
					press("jump")
			SunDoor.Phase.DROP:
				hold_dir(1 if u.c.x + u.v.x * 0.2 < x else -1)
				if x > 1190.0:
					hold_dir(-1)
				if y < 500.0:
					hold_dir(0)
			SunDoor.Phase.HOP, SunDoor.Phase.ROLL:          # keep the pit between it and him
				var side := 1 if u.c.x < 648.0 else -1
				var home := 800.0 if side > 0 else 500.0
				if u.c.y < 440.0 and absf(d) < 150.0 and u.phase == SunDoor.Phase.HOP:
					hold_dir(int(-signf(u.v.x)))
				elif (x - 648.0) * side < 0.0:
					var toward := side
					hold_dir(toward)
					if p.is_on_floor() and ((side > 0 and x > 576.0 and x < 606.0) or (side < 0 and x < 720.0 and x > 690.0)):
						press("jump")
					elif signf(d) == toward and absf(d) < 120.0:
						hold_dir(-toward)
				else:
					hold_dir(int(signf(home - x)) if absf(home - x) > 8.0 else 0)
			SunDoor.Phase.STUCK:
				hold_dir(int(signf(d)) if absf(d) > 6.0 else 0)
				if not u.fooled and absf(d) < 120.0:
					hold_dir(0)
			SunDoor.Phase.SINK:
				hold_dir(int(-signf(d)) if absf(d) < 130.0 else 0)
			SunDoor.Phase.NIGHT:
				if u.f < 45:
					hold_dir(0)
				else:
					hold_dir(1 if x < 648.0 else -1)
					if x > 520.0 and x < 780.0:
						hold_dir(0)
			SunDoor.Phase.RISE:
				hold_dir(int(-signf(d)) if absf(d) < 90.0 and u.c.y > 380.0 else 0)
			SunDoor.Phase.HANG:
				if not by_clouds:
					if x > 696.0 or x < 600.0:
						hold_dir(int(signf(d)) if absf(d) > 20.0 else 0)
					if p.is_on_floor() and x < 722.0 and x > 690.0:
						press("jump")
					return
				if k.here < 1.0:
					hold_dir(int(signf(90.0 - x)) if absf(90.0 - x) > 6.0 else 0)
					if p.is_on_floor() and x < 722.0 and x > 690.0:
						press("jump")
					return
				var on := k.under(p)
				if p.is_on_floor():
					mem.next = on + 1
				var next: int = mem.next
				var to := u.c.x if next >= 5 else k.x[next] + k.clouds[next].size.x / 2.0
				hold_dir(int(signf(to - x)) if absf(to - x) > 6.0 else 0)
				if p.is_on_floor() and absf(to - x) < (90.0 if on >= 0 else 60.0):
					press("jump")


func test_clears_in_the_pit_and_over_the_clouds() -> void:
	for sky in [false, true]:
		var s := await open_stage(5)
		var u := s.get_node("Sun") as SunDoor
		var k := s.get_node("Clouds") as CloudRide
		var seen := []
		var see := func() -> void:
			if seen.is_empty() or seen[-1] != SunDoor.Phase.keys()[u.phase]:
				seen.append(SunDoor.Phase.keys()[u.phase])
		get_tree().physics_frame.connect(see)
		var n := await drive(s, _driver(u, k, sky), 60 * 60)
		get_tree().physics_frame.disconnect(see)
		check(cleared, "clouds %s: cleared (died of %s after %d f at %s, sun %s, %s)" % [sky, causes, n, s.player.global_position, u.c, seen])
		metric("l047_s5_%s_s" % ("clouds" if sky else "pit"), snappedf(n / 60.0, 0.01))
		metric("l047_s5_%s_tape" % ("clouds" if sky else "pit"), tape())
		s.queue_free()
		await frames(2)


func test_no_door_at_rest_and_all_back_after_a_death() -> void:
	var s := await open_stage(5)
	var u := s.get_node("Sun") as SunDoor
	check(not s.get_node("Exit").visible and not u._sun.visible, "no door, and the sun is the one of the backdrop")
	s.queue_free()
	await frames(2)
	s = await naive(5)
	u = s.get_node("Sun") as SunDoor
	await alive(s)
	eq(u.phase, SunDoor.Phase.SKY, "the sun is in the sky again")
	check(u._bodies.all(func(b: StaticBody2D) -> bool: return b.collision_layer == 1), "the bridge is whole")
	eq((s.get_node("Clouds") as CloudRide).here, 0.0, "no clouds yet")
