extends TestSuite
## Level 049·2 "Stepping Stones" (docs/BATCH_17_20_REWORK_BUILD.md §3, taken over from the trial stage): a driver who watches and answers clears it, but not
## without dying; holding right dies soon; the stones wake, are put back by a death and forgotten by Restart.

const S := "res://scenes/stages/l049/s0%d.tscn"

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
	metric("l049_s%d_naive_s" % i, snappedf(n / 60.0, 0.01))
	hold_dir(0)
	return s


## ---- 2 Stepping Stones ----------------------------------------------------------------------------------------------------------------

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
	var s := await _open(2)
	var k := s.get_node("Stones") as StoneLives
	var n := await _drive(s, _stones_driver(s), 60 * 90, 14)
	check(cleared, "cleared after %d deaths %s, %d f, at %s, stones %s" % [causes.size(), causes, n, s.player.global_position, k.stones.map(func(q: StoneLives.Stone) -> Vector2: return q.home)])
	check(causes.size() >= 2, "not without dying (%d)" % causes.size())
	metric("l049_s2_deaths", causes.size())
	s.restart()
	await frames(3)
	eq(k.stones.size(), 0, "Restart takes the stones away")

func test_holding_right_dies_soon() -> void:
	await _naive(2, 3.0)


func test_the_stones_wake_past_the_pit_and_lie_where_they_were_after_a_death() -> void:
	var s := await _open(2)
	var k := s.get_node("Stones") as StoneLives
	var sd: StageDef = WorldRegistry.level_def(49).stages[1]
	var lines := sd.solution
	var bot := SolutionBot.new(get_tree(), s)
	var until_pit := lines.slice(0, lines.find("to 1030"))
	until_pit.append_array(PackedStringArray(["to 960", "dir 0"]))
	await bot.run(until_pit)
	eq(bot.spent, 2, "two lives are given for the two steps")
	check(k.awake, "past the pit they wake")
	var homes := k.stones.map(func(q: StoneLives.Stone) -> Vector2: return q.home)
	hold_dir(0)
	var n := await until(func() -> bool: return causes.size() > 2, 400)
	check(n >= 0 and causes[-1] == &"crush", "whoever stands still under them is crushed", causes)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	check(not k.awake, "the next life finds them asleep")
	for i in homes.size():
		check(k.stones[i].feet == homes[i], "stone %d stands where it stood" % i, k.stones[i].feet)
