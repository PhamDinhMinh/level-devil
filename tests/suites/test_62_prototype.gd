extends TestSuite
## Prototype stages (Level 051, docs/BATCH_17_20_REWORK_PROPOSAL.md): each can be cleared by someone who watches and answers (a driver, not a fixed
## script), holding right dies soon, the surprises happen in their order, a death puts everything back.

const S := "res://scenes/stages/l051/s0%d.tscn"

var cleared := false
var causes: Array[StringName] = []


func after_each() -> void:
	release_all()
	await super()


func _open(i: int) -> Stage:
	cleared = false
	causes.clear()
	var s: Stage = await add_stage(S % i)
	s.cleared.connect(func(_s: Stage) -> void: cleared = true)
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: causes.append(c))
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


func _jump() -> void:
	press("jump")


## Calls `step` every frame until the stage is cleared, he dies, or `most` frames have gone. The driver holds a direction and may ask for a jump.
func _drive(s: Stage, step: Callable, most: int, lives := 1) -> int:
	var held := 0
	for i in most:
		if cleared or causes.size() >= lives:
			hold_dir(0)
			release("jump")
			return i
		if s.player.is_active():
			step.call(s.player)
		if Input.is_action_pressed("jump"):
			held += 1
			if held > 22:
				release("jump")
				held = 0
		await frames(1)
	return most


func _naive(i: int, most_s: float) -> Stage:
	var s := await _open(i)
	hold_dir(1)
	var n := await until(func() -> bool: return causes.size() > 0, int(most_s * 60.0))
	check(n >= 0, "stage %d: holding right dies within %.1f s" % [i, most_s])
	metric("proto_s%d_naive_s" % i, snappedf(n / 60.0, 0.01))
	hold_dir(0)
	return s


func test_holding_right_dies_soon() -> void:
	for i in [1, 2, 3, 4]:
		var s := await _naive(i, 3.0)
		s.queue_free()
		await frames(2)


## ---- 1 Bait ---------------------------------------------------------------------------------------------------------------------------

func _hunted(p: Player, w: SandWorm, left_goal: float) -> void:
	var stop := false
	if w.phase == SandWorm.Phase.AIM or (w.phase == SandWorm.Phase.BITE and w.f < 32):
		stop = w.tgt < p.global_position.x and p.global_position.x - w.tgt < 92.0
		if absf(w.tgt - p.global_position.x) < 70.0:
			hold_dir(1 if p.global_position.x >= w.tgt else -1)
			return
	hold_dir(0 if stop else (-1 if p.global_position.x > left_goal else 1))


func test_bait_can_be_cleared_over_the_boulder() -> void:
	var s := await _open(1)
	var w := s.get_node("Worm") as SandWorm
	var seen := []
	var n := await _drive(s, func(p: Player) -> void:
		if seen.is_empty() or seen[-1] != w.phase:
			seen.append(w.phase)
		var x := p.global_position.x
		if w.hunting:
			_hunted(p, w, w.door_back)
			if p.is_on_floor() and x > 1008.0 and x < 1050.0 and Input.is_action_pressed("move_left"):
				_jump()
		elif w.carried:
			hold_dir(0 if x > 1050.0 else 1)
		elif not w.spat:
			hold_dir(1 if x < 950.0 else 0)
			if p.is_on_floor() and ((x > 650.0 and x < 700.0) or (x > 862.0 and x < 900.0)):
				_jump()
		else:
			hold_dir(1 if (s.get_node("Exit") as ExitDoor).enabled else 0), 60 * 25)
	check(cleared, "cleared by watching it (died of %s after %d f at x %.0f, phases %s)" % [causes, n, s.player.global_position.x, seen])
	metric("proto_s1_clear_s", snappedf(n / 60.0, 0.01))
	check(w.carried and w.bites >= 1, "the door was carried off and it hunted him (%d bites)" % w.bites)


func test_bait_the_door_eats_him_and_everything_is_back_after() -> void:
	var s := await _naive(1, 3.0)
	var w := s.get_node("Worm") as SandWorm
	eq(causes[0], &"worm", "the door has eaten him")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	eq(w.phase, SandWorm.Phase.BAIT, "the door stands there again")
	await frames(40)
	eq(w.phase, SandWorm.Phase.BAIT, "coming back to life is no noise")
	check(not (s.get_node("Exit") as ExitDoor).enabled, "and the real one is away")


## Second way: a hop far from the door calls the worm (and the door with it); then past it on the right.
func test_bait_a_hop_at_the_left_calls_it_away() -> void:
	var s := await _open(1)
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


## ---- 2 Nice Weather -------------------------------------------------------------------------------------------------------------------

func _sun_driver(s: Stage, high: bool) -> Callable:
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
					_jump()
			_:
				if high:
					hold_dir(1 if x < 1036.0 else 0)
					if p.is_on_floor() and ((y > 520.0 and x > 872.0 and x < 890.0) or (y < 500.0 and y > 470.0 and x > 965.0)):
						_jump()
				else:
					hold_dir(1 if x < 920.0 else 0)


func test_nice_weather_clears_from_the_hole_and_from_the_line() -> void:
	for high in [false, true]:
		var s := await _open(2)
		var u := s.get_node("Sun") as FallingSun
		var n := await _drive(s, _sun_driver(s, high), 60 * 30)
		check(cleared, "%s: cleared (died of %s after %d f at %s, sun %s at %s)" % ["the line" if high else "the hole", causes, n, s.player.global_position, FallingSun.Phase.keys()[u.phase], u.c])
		metric("proto_s2_%s_s" % ("line" if high else "hole"), snappedf(n / 60.0, 0.01))
		s.queue_free()
		await frames(2)


func test_the_sun_is_a_picture_until_he_runs_under_it() -> void:
	var s := await _open(2)
	var u := s.get_node("Sun") as FallingSun
	await frames(120)
	eq(u.phase, FallingSun.Phase.SKY, "it hangs there")
	check(not u._sun.visible, "and is the one of the backdrop: nothing of the trap is drawn")
	near(s.width() * 0.35, u.sky.x, 0.5, "in the place where the backdrop paints it")


## ---- 3 Stage Clear! -------------------------------------------------------------------------------------------------------------------

func _clear_driver(s: Stage) -> Callable:
	var c := s.get_node("Clear") as FalseClear
	return func(p: Player) -> void:
		var x := p.global_position.x
		if c.act == FalseClear.Act.SECOND and c.dark_done and c._fade.color.a > 0.0:
			hold_dir(-1 if x > 1000.0 else 0)
			return
		hold_dir(1)
		if p.is_on_floor() and c.act != FalseClear.Act.AWAY and ((x > 322.0 and x < 346.0) or (x > 580.0 and x < 608.0) or (c.dark_done and x > 1010.0 and x < 1044.0)):
			_jump()


func test_the_first_clear_is_a_lie_and_the_second_door_is_real() -> void:
	var s := await _open(3)
	var c := s.get_node("Clear") as FalseClear
	var log_ := {}
	var n := await _drive(s, func(p: Player) -> void:
		if c.act == FalseClear.Act.AWAY and not log_.has("away"):
			log_["away"] = true
			check(not cleared, "the stage does not count as cleared")
			check(s.view_at(p.global_position.y, p.global_position.x) == FalseClear.SECOND_SCREEN, "the second screen is shown")
		if c.act == FalseClear.Act.SECOND and not log_.has("back"):
			log_["back"] = true
			check(p.global_position.y < 300.0 and absf(p.global_position.x - 800.0) < 20.0, "he comes out of the ceiling", p.global_position)
		_clear_driver(s).call(p), 60 * 30)
	check(cleared and log_.size() == 2, "cleared (died of %s after %d f at %s, act %s)" % [causes, n, s.player.global_position, FalseClear.Act.keys()[c.act]])
	metric("proto_s3_clear_s", snappedf(n / 60.0, 0.01))


func test_whoever_runs_on_in_the_dark_dies_and_is_not_fooled_twice() -> void:
	var s := await _open(3)
	var c := s.get_node("Clear") as FalseClear
	var n := await _drive(s, func(p: Player) -> void:
		var was := c.dark_done
		c.dark_done = false
		_clear_driver(s).call(p)
		c.dark_done = was, 60 * 30)
	check(not cleared and causes.size() == 1, "the teeth in the dark (%d f)" % n)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	eq(c.act, FalseClear.Act.SECOND, "the next life goes straight to the real door")
	near(c._fade.color.a, 0.0, 0.01, "and nothing is dark any more")
	s.restart()
	await frames(3)
	eq(c.act, FalseClear.Act.FIRST, "Restart forgets it")


## ---- 4 Stepping Stones ----------------------------------------------------------------------------------------------------------------

func _stones_driver(s: Stage) -> Callable:
	var k := s.get_node("Stones") as StoneLives
	return func(p: Player) -> void:
		var x := p.global_position.x
		var y := p.global_position.y
		if not k.awake:
			hold_dir(1)
			var stone_ahead := k.stones.any(func(q: StoneLives.Stone) -> bool: return q.feet.x - x > 0.0 and q.feet.x - x < 62.0 and q.feet.y > 500.0 and q.feet.y < 560.0)
			if p.is_on_floor() and (stone_ahead or (y < 500.0 and x < 432.0) or (x > 572.0 and x < 600.0) or (x > 610.0 and x < 792.0 and x > 600.0 + 0.0 and _over_stone(k, p))):
				_jump()
			return
		if y < 440.0:
			hold_dir(1)
			return
		for q in k.stones:                      # on a head: up the wall
			if p.is_on_floor() and absf(q.feet.x - x) < 28.0 and absf(y - q.feet.y + 48.0) < 6.0:
				hold_dir(1)
				_jump()
				return
		var near_wall: StoneLives.Stone = null
		for q in k.stones:
			if q.t >= 0.0 and absf(q.to.x - x) < 46.0:          # it comes down here
				var away := signf(x - q.to.x) if absf(x - q.to.x) > 6.0 else (-1.0 if x > 924.0 else 1.0)
				hold_dir(int(away))
				return
			if q.t < 0.0 and q.feet.x > 940.0 and q.feet.y > 500.0:
				near_wall = q
		if near_wall:
			hold_dir(int(signf(near_wall.feet.x - x)))
			if absf(near_wall.feet.x - x) < 64.0 and p.is_on_floor():
				_jump()
			return
		hold_dir(1 if x < 1010.0 else 0)


func _over_stone(k: StoneLives, p: Player) -> bool:
	return k.stones.any(func(q: StoneLives.Stone) -> bool: return p.global_position.x > q.feet.x + 8.0 and absf(p.global_position.y - q.feet.y + 48.0) < 6.0)


func test_stepping_stones_needs_deaths_and_can_be_cleared_with_them() -> void:
	runner.timeout_frames = 60 * 60 * 3
	var s := await _open(4)
	var k := s.get_node("Stones") as StoneLives
	var n := await _drive(s, _stones_driver(s), 60 * 90, 14)
	check(cleared, "cleared after %d deaths %s, %d f, at %s, stones %s" % [causes.size(), causes, n, s.player.global_position, k.stones.map(func(q: StoneLives.Stone) -> Vector2: return q.home)])
	check(causes.size() >= 2, "not without dying (%d)" % causes.size())
	metric("proto_s4_deaths", causes.size())
	s.restart()
	await frames(3)
	eq(k.stones.size(), 0, "Restart takes the stones away")
