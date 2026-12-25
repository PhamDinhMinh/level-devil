extends TestSuite
## Level 048·4 "Pick a Door": five doors, five dangers, and the real one that only comes from behind.

const SCENE := "res://scenes/stages/l048/s04.tscn"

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


## Watches the doors and answers each; `over` = the fifth is jumped over first, then led into the pit. At the end he stands with his back to the real one.
func _drive(s: Stage, over: bool, most := 60 * 40) -> void:
	var t := s.get_node("Doors") as FiveDoors
	var p := s.player
	var held := 0
	for i in most:
		if cleared or not causes.is_empty():
			break
		var x := p.global_position.x
		var go := false
		if t.all_spent():
			hold_dir(0 if t.real_x != INF or x < 640.0 or x > 960.0 else -1)
		elif t.phase[1] == FiveDoors.Is.ACT and x < 480.0:
			hold_dir(0)
		elif t.phase[4] == FiveDoors.Is.ACT:
			var ahead := t.pos[4].x - x
			if over and ahead > 0.0:
				hold_dir(1)
				go = ahead < 84.0
			else:
				hold_dir(0 if over else (-1 if x > 700.0 else 0))
				go = not over and x < 962.0 and x > 930.0
		else:
			hold_dir(1)
			go = (x > 232.0 and x < 250.0) or (t.shot != Vector2.INF and absf(t.shot.x - x) < 80.0) or (x > 840.0 and x < 862.0)
		if go and p.is_on_floor():
			press("jump")
			held = 0
		held += 1
		if held > 4:
			release("jump")
		await frames(1)
	release_all()


func test_holding_right_dies_at_the_first_door() -> void:
	var s := await _open()
	hold_dir(1)
	var n := await until(func() -> bool: return not causes.is_empty(), 180)
	check(n >= 0 and s.player.global_position.x < 320.0, "the first door (%d f)" % n)


func test_cleared_by_watching_two_ways_round_the_fifth() -> void:
	for over in [false, true]:
		var s := await _open()
		var t := s.get_node("Doors") as FiveDoors
		await _drive(s, over)
		check(cleared, "over %s: cleared (died of %s at %s, phases %s, real %s, fifth %s f %s)" % [over, causes, s.player.global_position, t.phase, t.real_x, t.pos[4], t.f[4]])
		s.queue_free()
		await frames(2)


func test_the_real_one_is_gone_when_he_turns_to_it() -> void:
	var s := await _open()
	var t := s.get_node("Doors") as FiveDoors
	for i in 5:
		t.phase[i] = FiveDoors.Is.SPENT
	s.player.reset_to(Vector2(500, 528))
	s.player.facing = 1
	await until(func() -> bool: return t.real_x != INF, 120)
	check(t.real_x < 500.0, "it stands behind him", t.real_x)
	for k in 3:
		hold_dir(-1 if t.real_x < s.player.global_position.x else 1)
		await frames(3)
		hold_dir(0)
		check(t.turned == k + 1 and not (s.get_node("Exit") as ExitDoor).visible, "he turns: it is gone")
		await until(func() -> bool: return t.real_x != INF, 120)
	check(not cleared, "running after it never gets him there")
	await until(func() -> bool: return cleared, 200)
	check(cleared, "standing still does")


func test_a_reset_puts_the_five_back() -> void:
	var s := await _open()
	var t := s.get_node("Doors") as FiveDoors
	s.player.reset_to(Vector2(820, 528))
	hold_dir(1)
	await until(func() -> bool: return not causes.is_empty(), 200)
	hold_dir(0)
	check(t.pit_open, "the floor went with the fourth")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	check(not t.pit_open and t.phase.all(func(q: int) -> bool: return q == FiveDoors.Is.DOOR), "all five stand there again", t.phase)
	check(not (s.get_node("Exit") as ExitDoor).visible, "and the real one is nowhere")
