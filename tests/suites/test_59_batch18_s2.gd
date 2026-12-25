extends WeatherSuite
## 047·2 "Cloud Nine": the clouds of the picture hold him and rain themselves away; the one he left hunts him and breaks the wall; the door flies off.

const LOW := [0, 1, 2]
const HIGH := [0, 1, 3, 4]


func _driver(c: CloudRide, way: Array) -> Callable:
	return func(p: Player) -> void:
		var x := p.global_position.x
		var y := p.global_position.y
		if c.dstate != CloudRide.Door.REST:          # after the door
			var fits := c.dc.x > 850.0 and c.dstate == CloudRide.Door.ROAM and absf(c.dc.y - 480.0) < 2.0
			if not p.is_on_floor() or y < 500.0:
				hold_dir(int(signf(c.dc.x - x)) if absf(c.dc.x - x) > 5.0 else 0)
				if x > 1060.0 and y < 345.0:
					hold_dir(-1)
			elif (c.act == CloudRide.Storm.CHARGE or c.act == CloudRide.Storm.BOLT and c.f < 8) and absf(c.s.x - x) < 34.0 and not (fits and x < 990.0):
				hold_dir(1 if c.s.x < 1010.0 else -1)
			elif x > 1128.0 and not c.broken:
				hold_dir(-1 if x > 1141.0 else 0)
			else:
				hold_dir(-1 if fits or x > 985.0 else 0)
				if fits and x < 968.0:
					press("jump")
			return
		if y < 340.0 and x > 1060.0:
			hold_dir(1)
			return
		if x > 948.0 and y > 500.0:                  # the bank: let it break the wall
			if c.broken:
				hold_dir(1)
			elif c.act in [CloudRide.Storm.CHARGE, CloudRide.Storm.BOLT] and c.s.x > 1000.0:
				hold_dir(-1 if x > c.s.x - 60.0 else 0)
			else:
				hold_dir(1 if x < 1066.0 else 0)
			return
		if not p.is_on_floor():
			var to := c.x.size()
			for k in way.size():
				if x < c.x[way[k]] + c.clouds[way[k]].size.x - 20.0:
					to = way[k]
					break
			hold_dir(1 if to == c.x.size() or x < c.x[to] + 24.0 else 0)
			return
		var on := c.under(p)
		var edge := 288.0 if on < 0 else c.x[on] + c.clouds[on].size.x
		var i := way.find(on) + 1
		var gap := (960.0 if way == LOW else 1080.0) - edge if i >= way.size() else c.x[way[i]] - edge
		hold_dir(1)
		if on == 3 and way == LOW:                    # down onto the one under it
			return
		if x > edge - 6.0:
			var most := 122.0 if on == 2 else (84.0 if way == HIGH and on > 0 else 98.0)
			if gap < most or (on >= 0 and c.wet[on] > 0.72):
				press("jump")
			else:
				hold_dir(0)


func test_clears_by_the_low_way_and_over_the_wall() -> void:
	for way: Array in [LOW, HIGH]:
		var s := await open_stage(2)
		var c := s.get_node("Clouds") as CloudRide
		var trail := []
		var see := func() -> void:
			var u := c.under(s.player)
			if u >= 0 and (trail.is_empty() or trail[-1][0] != u):
				trail.append([u, roundf(s.player.global_position.x), roundf(c.x[u]), snappedf(c.t, 0.01)])
		get_tree().physics_frame.connect(see)
		var n := await drive(s, _driver(c, way), 60 * 40)
		get_tree().physics_frame.disconnect(see)
		check(cleared, "%s: cleared (died of %s after %d f at %s, storm %s at %s, door %s at %s, clouds %s)" % [way, causes, n, s.player.global_position,
			CloudRide.Storm.keys()[c.act], c.s, CloudRide.Door.keys()[c.dstate], c.dc, trail])
		metric("l047_s2_%s_s" % ("low" if way == LOW else "high"), snappedf(n / 60.0, 0.01))
		metric("l047_s2_%s_tape" % ("low" if way == LOW else "high"), tape())
		s.queue_free()
		await frames(2)


func test_rest_and_reset() -> void:
	var s := await open_stage(2)
	var c := s.get_node("Clouds") as CloudRide
	await frames(90)
	check(c.x[0] == c.clouds[0].position.x and c.act == CloudRide.Storm.NONE, "nothing moves before he does")
	var s2 := await naive(2)
	await alive(s2)
	c = s2.get_node("Clouds") as CloudRide
	check(not c.going and c.act == CloudRide.Storm.NONE and not c.broken and c.gone.all(func(g: float) -> bool: return g == 0.0), "after a death all is as it was")
	near((s2.get_node("Exit") as Node2D).position.x, 1200.0, 0.1, "the door stands on the ground")


func test_the_painted_cloud_holds_nobody_and_a_real_one_rains_away() -> void:
	var s := await open_stage(2)
	var c := s.get_node("Clouds") as CloudRide
	s.player.global_position = Vector2(c.painted[0].get_center().x, 440)
	var n := await until(func() -> bool: return s.player.global_position.y > 540.0, 60)
	check(n >= 0, "he falls through the painted one")
	await until(func() -> bool: return causes.size() > 0, 60)
	await alive(s)
	s.player.global_position = Vector2(c.clouds[2].get_center().x, c.clouds[2].position.y - 4)
	await frames(12)
	eq(c.under(s.player), 2, "a real one holds him")
	n = await until(func() -> bool: return c.gone[2] > 0.0, 90)
	near(n / 60.0, 0.8, 0.25, "and has rained away soon")
