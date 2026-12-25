extends WeatherSuite
## 047·1 "Nice Weather" (the trial stage the owner approved): the sun of the picture falls, hunts him, sets in the pit and rises before the door.


func _driver(s: Stage, high: bool) -> Callable:
	var u := s.get_node("Sun") as FallingSun
	return func(p: Player) -> void:
		var x := p.global_position.x
		var y := p.global_position.y
		match u.phase:
			FallingSun.Phase.SKY:
				hold_dir(1)
			FallingSun.Phase.DROP:
				hold_dir(-1 if x > 345.0 else 0)
			FallingSun.Phase.DAY:
				hold_dir(1)
			FallingSun.Phase.RISE:
				hold_dir(-1 if u.c.x - x < 80.0 else 0)
			FallingSun.Phase.NIGHT:
				hold_dir(1)
				if y > 560.0 and p.is_on_floor():
					press("jump")
			_:
				if high:
					hold_dir(1 if x < 1036.0 else 0)
					if p.is_on_floor() and ((y > 520.0 and x > 872.0 and x < 890.0) or (y < 500.0 and y > 470.0 and x > 965.0)):
						press("jump")
				else:
					hold_dir(1 if x < 920.0 else 0)


func test_clears_from_the_hole_and_from_the_line() -> void:
	for high in [false, true]:
		var s := await open_stage(1)
		var u := s.get_node("Sun") as FallingSun
		var n := await drive(s, _driver(s, high), 60 * 30)
		check(cleared, "%s: cleared (died of %s after %d f at %s, sun %s at %s)" % ["the line" if high else "the hole", causes, n, s.player.global_position, FallingSun.Phase.keys()[u.phase], u.c])
		metric("l047_s1_%s_s" % ("line" if high else "hole"), snappedf(n / 60.0, 0.01))
		s.queue_free()
		await frames(2)


func test_it_is_a_picture_until_he_runs_under_it() -> void:
	var s := await open_stage(1)
	var u := s.get_node("Sun") as FallingSun
	await frames(120)
	eq(u.phase, FallingSun.Phase.SKY, "it hangs there")
	check(not u._sun.visible, "and is the one of the backdrop: nothing of the trap is drawn")
	near(s.width() * 0.35, u.sky.x, 0.5, "in the place where the backdrop paints it")


func test_holding_right_dies_and_everything_is_back() -> void:
	var s := await naive(1)
	eq(causes[0], &"sun", "of the sun")
	await alive(s)
	var u := s.get_node("Sun") as FallingSun
	eq(u.phase, FallingSun.Phase.SKY, "it hangs in the sky again")
	check(u.burn.all(func(b: float) -> bool: return b == INF), "and the bridge is whole")
	s.restart()
	await frames(3)
	eq(u.phase, FallingSun.Phase.SKY, "Restart too")
