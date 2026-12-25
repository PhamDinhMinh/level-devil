extends TestSuite
## Level 049·4 "Not You" (docs/BATCH_17_20_REWORK_BUILD.md §3): the slabs go for the ghost of his last life, then the ghost comes to stand beside him and they come with it.
## Life 1 is played by the solution (suite 19); here the ghost is the bait for both slabs.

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


func test_holding_right_dies_soon() -> void:
	await _naive(4, 3.0)


## He waits until the ghost has had its slab, climbs, lures the ghost to the second wall, lets the slab fall on it, climbs, and stops for the last one.
func _driver(s: Stage) -> Callable:
	var g := s.get_node("Ghost") as Ghost
	var a := s.get_node("SlabA") as HuntingSlab
	var b := s.get_node("SlabB") as HuntingSlab
	var c := s.get_node("SlabC") as HuntingSlab
	var mem := {"wall": false}
	return func(p: Player) -> void:
		var x := p.global_position.x
		var y := p.global_position.y
		var floor_ := p.is_on_floor()
		if causes.is_empty():
			hold_dir(1)
			return
		if y > 485.0:                                     # below
			hold_dir(1 if x < 430.0 or a.lying else 0)
			if floor_ and a.lying and (y < 560.0 or (x > a.cx - 80.0 and x < a.cx - 48.0)) and not Input.is_action_pressed("jump"):
				_jump()
			return
		if y > 390.0 and x < 990.0 and not c.dropping and not c.lying:                    # the first ledge
			if b.lying:
				hold_dir(1)
				if floor_ and (y < 440.0 or (x > b.cx - 80.0 and x < b.cx - 48.0)) and not Input.is_action_pressed("jump"):
					_jump()
			elif b.dropping:
				hold_dir(-1 if x > b.cx - 80.0 else 0)
			elif not mem.wall:
				hold_dir(1 if x < 940.0 else 0)
				mem.wall = x > 930.0 and x - g.feet.x < 46.0
			elif g.feet.x > x + 20.0 and x < 900.0:
				hold_dir(0)
			else:
				hold_dir(-1)
			return
		if c.lying:
			hold_dir(1)
			if floor_ and x < c.cx - 36.0 and x > c.cx - 76.0:
				_jump()
		else:
			hold_dir(-1 if x > 1000.0 and c.dropping else (0 if c.dropping else 1))


func test_the_ghost_is_the_bait_for_both_slabs() -> void:
	var s := await _open(4)
	var g := s.get_node("Ghost") as Ghost
	var b := s.get_node("SlabB") as HuntingSlab
	var hit := [INF]
	b.triggered.connect(func(_t: TrapBase) -> void: hit[0] = absf(b.cx - g.feet.x))
	var n := await _drive(s, _driver(s), 60 * 40, 2)
	check(cleared and causes.size() == 1, "cleared in the second life", [causes, n, s.player.global_position, b.cx, b.lying])
	check(hit[0] <= 26.0, "the second slab fell on the ghost, not on him", hit[0])


func test_the_ghost_wastes_the_first_slab_and_comes_to_stand_beside_him() -> void:
	var s := await _open(4)
	var g := s.get_node("Ghost") as Ghost
	var a := s.get_node("SlabA") as HuntingSlab
	hold_dir(1)
	await until(func() -> bool: return causes.size() == 1, 300)
	eq(causes[0], &"crush", "in life 1 the slab is for him")
	hold_dir(0)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	check(await until(func() -> bool: return a.lying, 300) >= 0 and causes.size() == 1, "he stands still; the slab falls on the ghost")
	check(a.body.visible and a.cx > 540.0, "and lies at the foot of the wall, whole", a.cx)
	check(await until(func() -> bool: return absf(g.feet.x - s.player.global_position.x) < 40.0, 400) >= 0, "the ghost gets up and comes to him", g.feet)
	await frames(60)
	near(absf(g.feet.x - s.player.global_position.x), g.beside, 6.0, "and stays beside him")
	eq(causes.size(), 1, "it does him no harm")


func test_a_life_that_cannot_be_won_can_be_ended() -> void:
	var s := await _open(4)
	hold_dir(-1)
	check(await until(func() -> bool: return causes.size() == 1, 300) >= 0, "the teeth in the corner")


## Life 1, no ghost: he is the bait himself and steps out from under each slab.
func test_whoever_steps_aside_in_time_clears_it_in_one_life() -> void:
	var s := await _open(4)
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray(("dir r|to 575|dir 0|fired SlabA|dir l|to 500|dir 0|wait 50|dir r|to 505|jump 22|grounded|jump 22|grounded|to 938|dir 0|fired SlabB|dir l|to 872|dir 0|wait 50|dir r|to 878|jump 22|grounded|jump 22|grounded|dir l|to 1002|dir 0|wait 40|dir r|to 1015|jump 22|grounded|to 1212|clear").split("|")))
	check(r.ok and s.deaths == 0, "cleared without a death", r)
