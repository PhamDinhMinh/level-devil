extends WeatherSuite
## 047·4 "Change of Scenery": floor and painted hills change places, then with every jump; the door rides away on the hills.


## y of the hills at x when `f` more frames have gone.
func _later(c: SceneChange, x: float, f: int) -> float:
	return c.MID - c.AMP * cos(TAU * (x - c.crest + c.SPEED * f / 60.0) / c.WAVE)


## Would a jump now, holding `dir`, come down on ground that holds him?
func _lands(c: SceneChange, x: float, y: float, dir: int, to_hills: bool) -> bool:
	var vy := -558.1
	for k in range(1, 50):
		vy += 2596.0 / 60.0
		y += vy / 60.0
		x = clampf(x + dir * 244.0 / 60.0, 60.0, 1236.0)
		if vy <= 0.0:
			continue
		if x < c.ground.x or x > c.ground.y:
			if y >= 528.0:
				return true
			continue
		if to_hills:
			if y >= _later(c, x, k):
				return _later(c, x, k) < 552.0
		elif y >= 528.0:
			return x < c.gap.x or x > c.gap.y
	return false


func _driver(c: SceneChange, early: bool) -> Callable:
	return func(p: Player) -> void:
		var x := p.global_position.x
		var y := p.global_position.y
		if not p.has_footing():
			return                                     # he keeps the way he jumped
		var goal := 1
		if c.act == SceneChange.Act.RIDE:
			goal = int(signf(c.door_at() - x))
		if c.act == SceneChange.Act.REST or c.act == SceneChange.Act.FLOOR and x < (520.0 if early else 690.0):
			hold_dir(1)
			return
		if x > c.ground.y and goal > 0:
			hold_dir(1)
			return
		var next := c.act == SceneChange.Act.FLOOR or c.act == SceneChange.Act.RIDE
		if c.act == SceneChange.Act.FLOOR and x > c.gap.y:
			hold_dir(1)
			return
		if c.hills() and x > c.ground.x and x < c.ground.y:
			var deep := maxf(maxf(_later(c, x + goal * 28.0, 7), _later(c, x + goal * 56.0, 14)), _later(c, x, 10))
			if deep > 572.0:
				for dir: int in [goal, 0, -goal]:
					if _lands(c, x, y, dir, next):
						hold_dir(dir)
						press("jump")
						return
				if _later(c, x + goal * 12.0, 3) > 578.0:
					hold_dir(-goal)
					return
			hold_dir(goal)
			return
		# the floor before its hole, or the bank: wait for a crest
		if _lands(c, x, y, goal, next):
			hold_dir(goal)
			press("jump")
		else:
			hold_dir(goal if (goal > 0 and x < 715.0) or (goal < 0 and x > 1000.0) else 0)


func test_clears_over_the_hole_and_by_changing_before_it() -> void:
	for early in [false, true]:
		var s := await open_stage(4)
		var c := s.get_node("Scene") as SceneChange
		var trail := []
		var see := func() -> void:
			if trail.is_empty() or trail[-1][0] != c.changes:
				trail.append([c.changes, SceneChange.Act.keys()[c.act], roundf(s.player.global_position.x), roundf(s.player.global_position.y)])
		get_tree().physics_frame.connect(see)
		var n := await drive(s, _driver(c, early), 60 * 40)
		get_tree().physics_frame.disconnect(see)
		check(cleared, "early %s: cleared (died of %s after %d f at %s, %s, door %.0f, %s)" % [early, causes, n, s.player.global_position, SceneChange.Act.keys()[c.act], c.door_at(), trail])
		metric("l047_s4_%s_s" % ("early" if early else "hole"), snappedf(n / 60.0, 0.01))
		metric("l047_s4_%s_tape" % ("early" if early else "hole"), tape())
		s.queue_free()
		await frames(2)


func test_holding_right_dies_and_the_floor_is_floor_again() -> void:
	var s := await naive(4)
	var c := s.get_node("Scene") as SceneChange
	await alive(s)
	eq(c.act, SceneChange.Act.REST, "the floor is floor")
	check(c._blocks.all(func(b: Node2D) -> bool: return b.visible), "and looks like it")
	near((s.get_node("Exit") as Node2D).position.x, 1176.0, 0.1, "the door is back")


func test_standing_still_on_the_hills_is_no_rest() -> void:
	var s := await open_stage(4)
	hold_dir(1)
	await until(func() -> bool: return (s.get_node("Scene") as SceneChange).act == SceneChange.Act.HILLS)
	hold_dir(0)
	var n := await until(func() -> bool: return causes.size() > 0, 60 * 5)
	check(n > 30, "the next trough comes to him", n)
