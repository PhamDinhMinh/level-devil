extends WormDriver
## Level 046·1 "Bait" (traps/sand_worm.gd): the trial stage the owner approved on 2026-12-25; the tests come from suite 62.


func _hunted(p: Player, w: SandWorm, left_goal: float) -> void:
	var stop := false
	if w.phase == SandWorm.Phase.AIM or (w.phase == SandWorm.Phase.BITE and w.f < 32):
		stop = w.tgt < p.global_position.x and p.global_position.x - w.tgt < 92.0
		if absf(w.tgt - p.global_position.x) < 70.0:
			hold_dir(1 if p.global_position.x >= w.tgt else -1)
			return
	hold_dir(0 if stop else (-1 if p.global_position.x > left_goal else 1))


func test_bait_can_be_cleared_over_the_boulder() -> void:
	var s := await open(1)
	var w := s.get_node("Worm") as SandWorm
	var seen := []
	var n := await drive(s, func(p: Player) -> void:
		if seen.is_empty() or seen[-1] != w.phase:
			seen.append(w.phase)
		var x := p.global_position.x
		if w.hunting:
			_hunted(p, w, w.door_back)
			if p.is_on_floor() and x > 1008.0 and x < 1050.0 and Input.is_action_pressed("move_left"):
				press("jump")
		elif w.carried:
			hold_dir(0 if x > 1050.0 else 1)
		elif not w.spat:
			hold_dir(1 if x < 950.0 else 0)
			if p.is_on_floor() and ((x > 650.0 and x < 700.0) or (x > 862.0 and x < 900.0)):
				press("jump")
		else:
			hold_dir(1 if (s.get_node("Exit") as ExitDoor).enabled else 0), 60 * 25)
	check(cleared, "cleared by watching it (died of %s after %d f at x %.0f, phases %s)" % [causes, n, s.player.global_position.x, seen])
	metric("s1_clear_s", snappedf(n / 60.0, 0.01))
	check(w.carried and w.bites >= 1, "the door was carried off and it hunted him (%d bites)" % w.bites)


func test_bait_the_door_eats_him_and_everything_is_back_after() -> void:
	var s := await naive(1)
	var w := s.get_node("Worm") as SandWorm
	eq(causes[0], &"worm", "the door has eaten him")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	eq(w.phase, SandWorm.Phase.BAIT, "the door stands there again")
	await frames(40)
	eq(w.phase, SandWorm.Phase.BAIT, "coming back to life is no noise")
	check(not (s.get_node("Exit") as ExitDoor).enabled, "and the real one is away")


## Second way: a hop far from the door calls the worm (and the door with it); then past it on the right.
func test_bait_a_hop_at_the_left_calls_it_away() -> void:
	var s := await open(1)
	var w := s.get_node("Worm") as SandWorm
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x > 300.0)
	press("jump")
	await frames(20)
	release("jump")
	await until(func() -> bool: return s.player.is_on_floor())
	hold_dir(-1)
	var n := await until(func() -> bool: return w.phase == SandWorm.Phase.BITE, 200)
	check(n >= 0 and causes.is_empty(), "it comes and he is no longer there")
	near(w.wx, 400.0, 60.0, "it bites where he landed")
	hold_dir(0)
