extends TestSuite
## Level 048·5 "The End": the letters come down into the room; the H has to be let down round him; then the question mark.

const SCENE := "res://scenes/stages/l048/s05.tscn"

var cleared := false
var causes: Array[StringName] = []


func after_each() -> void:
	release_all()
	await super()


func _open() -> Stage:
	cleared = false
	causes.clear()
	var s: Stage = await add_stage(SCENE)
	s.cleared.connect(func(_s: Stage) -> void: cleared = true)
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: causes.append(c))
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


## Watches the letters. `side` = where he hides from the D: -1 left of the step, +1 right of it.
func _drive(s: Stage, side: int, still_at_mark := false, most := 60 * 60) -> void:
	var t := s.get_node("Letters") as TheEnd
	var p := s.player
	var held := 0
	for i in most:
		if cleared or not causes.is_empty():
			break
		var x := p.global_position.x
		var go := false
		match t.act:
			TheEnd.Act.DOOR:
				hold_dir(1)
			TheEnd.Act.E:
				hold_dir(-1 if t.vy > 0.0 else (1 if x < 462.0 else 0))
			TheEnd.Act.T, TheEnd.Act.N:
				var lead := t.act == TheEnd.Act.N and t.stabs > 0
				if t.f <= TheEnd.OVER:
					hold_dir((1 if x < 300.0 else -1) if lead and t.f > 14 else (0 if x < 330.0 else -1))
					go = x > 600.0 and x < 642.0          # over the step, away from the second E
				elif t.at[TheEnd.T if t.act == TheEnd.Act.T else TheEnd.N].y > 400.0 and t.vy < 0.0:
					hold_dir(0)
				else:
					hold_dir(-1 if x < t.aim and x > 130.0 else 1)
					if absf(x - t.aim) > 78.0:
						hold_dir(0)
			TheEnd.Act.D:
				var to := 490.0 if side < 0 else 638.0
				hold_dir(0 if absf(x - to) < 5.0 else (1 if x < to else -1))
				go = side > 0 and x > 470.0 and x < 516.0
			TheEnd.Act.H:
				hold_dir(-1 if x > 400.0 and t.f < 20 else 0)
			TheEnd.Act.MARK:
				hold_dir(0 if still_at_mark else -1)
			TheEnd.Act.OUT:
				hold_dir((1 if x < t.aim else -1) if absf(x - t.aim) > 6.0 else 0)
			_:
				hold_dir(0)
		if go and p.is_on_floor():
			press("jump")
			held = 0
		held += 1
		if held > 4:
			release("jump")
		await frames(1)
	release_all()


func _where(s: Stage) -> String:
	var t := s.get_node("Letters") as TheEnd
	return "died of %s at %s in %s, f %d, stabs %d, aim %.0f" % [causes, s.player.global_position, TheEnd.Act.keys()[t.act], t.f, t.stabs, t.aim]


func test_holding_right_dies_soon() -> void:
	var s := await _open()
	hold_dir(1)
	var n := await until(func() -> bool: return not causes.is_empty(), 240)
	check(n >= 0 and n <= 180, "THE END, and then dead (%d f, %s)" % [n, _where(s)])


func test_cleared_by_watching_from_either_side_of_the_step() -> void:
	for side in [-1, 1]:
		var s := await _open()
		await _drive(s, side)
		check(cleared, "side %d: cleared (%s)" % [side, _where(s)])
		s.queue_free()
		await frames(2)


func test_standing_still_saves_from_the_h_and_kills_under_the_mark() -> void:
	var s := await _open()
	var t := s.get_node("Letters") as TheEnd
	await _drive(s, -1, true)
	check(not cleared and t.act == TheEnd.Act.MARK, "the question mark (%s)" % _where(s))


func test_a_death_keeps_the_end_seen_and_restart_forgets_it() -> void:
	var s := await _open()
	var t := s.get_node("Letters") as TheEnd
	hold_dir(1)
	await until(func() -> bool: return not causes.is_empty(), 240)
	hold_dir(0)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	check(t.fooled and t.act == TheEnd.Act.E and not (s.get_node("Exit") as ExitDoor).visible, "the letters hang there, no door")
	s.restart()
	await frames(2)
	check(not t.fooled and t.act == TheEnd.Act.DOOR and (s.get_node("Exit") as ExitDoor).visible, "Restart: the first door again")


func test_the_h_leaves_room_wherever_he_stands_on_the_floor() -> void:
	for x: float in [62.0, 500.0, 632.0, 1000.0, 1234.0]:
		var s := await _open()
		var t := s.get_node("Letters") as TheEnd
		t.act = TheEnd.Act.H
		t.f = 0
		t._put_door(false)
		t._steps[0].collision_layer = 1
		s.player.reset_to(Vector2(x, 528))
		await until(func() -> bool: return t.act == TheEnd.Act.MARK or not causes.is_empty(), 300)
		check(causes.is_empty() and t.act == TheEnd.Act.MARK, "standing still at %.0f (%s)" % [x, _where(s)])
		s.queue_free()
		await frames(2)
