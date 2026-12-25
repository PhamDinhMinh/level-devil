extends WeatherSuite
## 047·3 "Sundown": right is later, left is earlier, walls count too; the sun cheats at the door and then goes the other way.


## Cleared either by day over the bridge (he holds the evening back at the left wall) or by night over the stars; after the cheat he pushes the stone (or the right wall).
func _driver(c: DayClock, by_day: bool, slow_end: bool) -> Callable:
	var mem := {"pushed": false, "again": false}
	return func(p: Player) -> void:
		var x := p.global_position.x
		if c.cheated:
			var need := c.day_len + (150.0 if not slow_end else 0.0)
			if not mem.again:
				if slow_end:
					hold_dir(1)
					if c.night and c.t < c.day_len + c.night_len - 110.0:
						mem.again = true
				else:
					hold_dir(-1)
					if c.night and c.up > 0.1 and p.is_on_floor():
						press("jump")
					if c.night and not p.is_on_floor() and c.up > 0.3:
						mem.again = true
			else:
				hold_dir(int(signf(1176.0 - x)))
			return
		if by_day and not mem.pushed:
			hold_dir(-1)
			mem.pushed = c.t < 130.0
			return
		if not by_day and x < 576.0 and x > 520.0 and not c.night and not mem.pushed:
			hold_dir(0)
			mem.pushed = true
			return
		if not by_day and mem.pushed and not c.night:
			mem["back"] = mem.get("back", 0) + 1
			hold_dir(1 if x < 560.0 and x > 60.0 else -1)
			return
		hold_dir(1)
		if p.is_on_floor():
			if (c.night and ((x > 566.0 and x < 580.0) or (x > 684.0 and x < 704.0) or (x > 780.0 and x < 804.0))) or (c.night and x > 916.0 and x < 936.0) or (x > 1010.0 and x < 1050.0):
				press("jump")


func test_clears_by_day_and_waits_for_the_night_again() -> void:
	for slow in [false, true]:
		var s := await open_stage(3)
		var c := s.get_node("Day") as DayClock
		var n := await drive(s, _driver(c, true, slow), 60 * 40)
		check(cleared, "%s end: cleared (died of %s after %d f at %s, time %.0f, night %s, cheated %s)" % ["slow" if slow else "quick", causes, n, s.player.global_position, c.t, c.night, c.cheated])
		metric("l047_s3_%s_s" % ("slow" if slow else "quick"), snappedf(n / 60.0, 0.01))
		metric("l047_s3_%s_tape" % ("slow" if slow else "quick"), tape())
		s.queue_free()
		await frames(2)


func test_time_goes_on_against_a_wall_and_the_bridge_goes_with_the_day() -> void:
	var s := await open_stage(3)
	var c := s.get_node("Day") as DayClock
	await frames(60)
	eq(c.t, c.start, "it stands while he stands")
	check(not s.get_node("Exit").visible, "no door by day")
	hold_dir(-1)
	await frames(60)
	near(s.player.global_position.x, 60.0, 1.0, "he is at the wall")
	var t0 := c.t
	await frames(30)
	near(c.t, t0 - 122.0, 3.0, "and it still gets earlier")
	hold_dir(0)
	s.queue_free()
	await frames(2)
	s = await naive(3)
	c = s.get_node("Day") as DayClock
	await alive(s)
	check(not c.night and not c.cheated and c.t == c.start, "after a death it is the same afternoon again")


func test_the_stars_hold_him_by_night_and_fall() -> void:
	var s := await open_stage(3)
	var c := s.get_node("Day") as DayClock
	c.t = c.day_len + 100.0
	await frames(2)
	s.player.global_position = Vector2(c.stars[0].get_center().x, c.stars[0].position.y - 6)
	await frames(10)
	check(s.player.is_on_floor(), "a star holds him")
	var n := await until(func() -> bool: return s.player.global_position.y > 540.0, 60)
	check(n >= 0, "and falls soon after")
