extends TestSuite
## Batch 06 pieces of reference L27 (docs/research/batch06_l27_measured.md): the level's clock (Beat), teeth and floor cells that go
## with it (BeatSpikes, BeatBlock), and what a tick may do to the controls (ControlRule.beat_reverse, beat_speeds, beat_stops).

const FLOOR: Array[Rect2] = [Rect2(0, 576, 1296, 144)]
const PERIOD_F := 72            ## 1.20 s

var ticks: Array[int] = []


func after_each() -> void:
	release_all()


func _stage(nodes: Array, spawn := Vector2(200, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = FLOOR
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(2)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


func _clock() -> Beat:
	var b := Beat.new()
	b.name = "Clock"
	return b


func _teeth(name: String, phase: int, x := 600.0) -> BeatSpikes:
	var h := BeatSpikes.new()
	h.name = name
	h.beat = ^"../Clock"
	h.phase = phase
	h.count = 2
	h.spikes_pos = Vector2(x, 564)
	return h


func _to_tick(b: Beat, n: int) -> void:
	await until(func() -> bool: return b.count >= n, 900)


func test_clock_keeps_time_whatever_nib_does_and_restarts_with_the_life() -> void:
	var b := _clock()
	var s := await _stage([b])
	ticks.clear()
	var at: Array[float] = []
	b.tick.connect(func(_b: Beat, _n: int) -> void:
		ticks.append(Engine.get_physics_frames())
		at.append(b.clock))
	await until(func() -> bool: return b.running, 60)
	var t0 := Engine.get_physics_frames()
	var c0 := b.clock              # the clock may already have run for a frame or three when the test looks
	press("move_right")
	await frames(60)
	press("jump")
	await _to_tick(b, 4)
	release_all()
	near(at[0], 1.28, 0.017, "the first tick 1.28 s after he has control, to the frame")
	near(ticks[0] - t0, (1.28 - c0) * 60.0, 1.01, "and its seconds are the game's own frames")
	for i in 3:
		eq(ticks[i + 1] - ticks[i], PERIOD_F, "then one every 1.20 s (%d)" % (i + 2))
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and b.count == 0, 300)
	var t1 := Engine.get_physics_frames()
	var c1 := b.clock
	ticks.clear()
	await _to_tick(b, 1)
	near(ticks[-1] - t1, (1.28 - c1) * 60.0, 1.01, "a new life starts the clock again")
	await _free(s)


func test_picture_trembles_with_the_tick_and_not_before() -> void:
	var b := _clock()
	var s := await _stage([b])
	var early := false
	while b.count == 0:
		early = early or s.is_trembling()
		await frames(1)
	check(not early, "nothing moves before the tick (VTC)")
	await frames(1)
	check(s.is_trembling(), "it trembles with it")
	await frames(12)
	check(not s.is_trembling(), "for a moment only")
	s.shake(9.0, 1.5)
	await _to_tick(b, 2)
	await frames(1)
	near(s._shake_amp, 9.0, 0.001, "a stronger shake goes on undisturbed")
	s._shake_t = 0.0
	for key in ["gameplay/screen_shake", "gameplay/reduced_motion"]:
		var was: bool = Settings.get_value(key)
		Settings.set_value(key, key == "gameplay/reduced_motion")
		s.shake(9.0, 1.0)
		check(not s.is_shaking(), "%s: no screen shake" % key)
		await _to_tick(b, b.count + 1)
		var moved := false
		for i in 6:
			await frames(1)
			moved = moved or s.camera.offset.length() > 0.2
		check(moved, "%s: the sign of the tick stays" % key)
		Settings.set_value(key, was)
	await frames(12)
	eq(s.camera.offset, Vector2.ZERO, "and the room stands still again")
	await _free(s)


## 027·4 (R27-4-2, the owner's exception to VTC): the room trembles 0.15–0.2 s before the teeth rise and after they have sunk.
func test_teeth_of_027_4_are_announced_as_in_the_reference() -> void:
	var s := (load("res://scenes/stages/l027/s04.tscn") as PackedScene).instantiate() as Stage
	world.add_child(s)
	await frames(2)
	var b := s.get_node("Clock") as Beat
	var pit := s.get_node("PitA") as BeatSpikes
	await until(func() -> bool: return b.running, 120)
	for n in [1, 3]:
		await until(func() -> bool: return s.is_trembling() and b.count == n - 1 and b.clock > b.first + (n - 2) * b.period + 0.5, 200)
		var t0 := b.clock
		var y0 := pit.holder.position
		await until(func() -> bool: return pit.holder.position != y0, 60)
		var lead := b.clock - t0
		check(lead >= 0.14 and lead <= 0.21, "rise %d comes 0.15–0.2 s after the first trembling" % n, lead)
		await until(func() -> bool: return not s.is_trembling(), 60)
		await until(func() -> bool: return s.is_trembling(), 120)
		check(b.count == n + 1 and not pit.is_up, "the next trembling comes when they have gone down", b.count)
		await until(func() -> bool: return not s.is_trembling(), 60)
	s.queue_free()
	await frames(2)


func test_two_sets_of_teeth_change_places() -> void:
	var b := _clock()
	var up := _teeth("B", 0)
	var down := _teeth("A", 1, 800.0)
	var s := await _stage([b, up, down])
	check(up.is_raised() and not down.is_raised(), "a life starts with set B up")
	await _to_tick(b, 1)
	await frames(2)
	check(not up.is_raised() and not down.is_raised(), "for a moment both are down")
	await frames(12)
	check(down.is_raised() and not up.is_raised(), "then the other one is up")
	eq(down.holder.position, Vector2.ZERO, "to its full height")
	await _to_tick(b, 2)
	await frames(14)
	check(up.is_raised() and not down.is_raised(), "and back")
	await _free(s)


func test_teeth_that_join_later_and_teeth_that_leave() -> void:
	var b := _clock()
	var place := ControlRule.new()
	place.name = "Place"
	place.apply_base = false
	place.show_cue = false
	var join := _teeth("Join", 1)
	join.from_with = ^"../Place"
	join.from_rises = 2
	var leave := _teeth("Leave", 1, 800.0)
	leave.until_with = ^"../Place"
	var gone := _teeth("Gone", 1, 900.0)
	gone.until_with = ^"../Place"
	gone.until_gone = true
	var s := await _stage([b, place, join, leave, gone])
	await _to_tick(b, 1)
	await frames(14)
	check(leave.is_raised() and gone.is_raised() and not join.is_raised(), "before: the one row is there, the other is not")
	place.fire(null)
	await frames(1)
	check(leave.is_raised(), "a row that is up stays until its tick")
	check(not gone.is_raised() and not gone.holder.visible, "one whose floor opens is gone at once")
	await _to_tick(b, 3)
	await frames(14)
	check(not leave.is_raised() and not gone.is_raised(), "neither comes back")
	check(not join.is_raised(), "the new row lets the first rise pass")
	await _to_tick(b, 5)
	await frames(14)
	check(join.is_raised(), "and comes with the second one")
	s.reset_stage()
	await frames(2)
	check(not join.is_raised() and gone.holder.visible, "a new life starts from the beginning")
	await _free(s)


func test_floor_cell_slides_from_under_him_and_comes_back() -> void:
	var b := _clock()
	var c := BeatBlock.new()
	c.name = "Cell"
	c.beat = ^"../Clock"
	c.block_rect = Rect2(600, 480, 48, 48)
	c.stone = false
	c.crush = false
	c.carry_x = false
	var s := await _stage([b, c], Vector2(624, 480))
	await _to_tick(b, 1)
	near(s.player.global_position.y, 480.0, 1.0, "he stands on it")
	await frames(12)
	eq(c.offset, Vector2(-48, 0), "it has slid away in 0.16 s")
	await frames(20)
	near(s.player.global_position.x, 624.0, 1.0, "it did not carry him")
	near(s.player.global_position.y, 576.0, 1.0, "he fell")
	await _to_tick(b, 2)
	await frames(12)
	eq(c.offset, Vector2.ZERO, "it is back")
	await _free(s)


func test_floor_cell_that_joins_in_later() -> void:
	var b := _clock()
	var place := ControlRule.new()
	place.name = "Place"
	place.apply_base = false
	place.show_cue = false
	var c := BeatBlock.new()
	c.name = "Cell"
	c.beat = ^"../Clock"
	c.beat_to = Vector2(48, 0)
	c.block_rect = Rect2(600, 480, 48, 48)
	c.from_with = ^"../Place"
	var s := await _stage([b, place, c])
	await _to_tick(b, 1)
	await frames(12)
	eq(c.offset, Vector2.ZERO, "it stays while he is not near")
	place.fire(null)
	await frames(12)
	eq(c.offset, Vector2.ZERO, "and still until the next tick")
	await _to_tick(b, 3)
	await frames(12)
	eq(c.offset, Vector2(48, 0), "then it goes with the others")
	await _free(s)


func _speed(s: Stage, n := 10) -> float:
	var x := s.player.global_position.x
	await frames(n)
	return (s.player.global_position.x - x) * 60.0 / n


func test_tick_changes_his_speed_for_a_held_button_and_in_the_air() -> void:
	var b := _clock()
	var r := ControlRule.new()
	r.show_cue = false
	r.beat_with = ^"../Clock"
	r.beat_speeds.assign([605.0, 105.0])
	r.beat_stops.assign([0.19, 0.03])
	b.first = 0.3
	b.period = 0.5
	r.name = "Pace"
	var s := await _stage([b, r], Vector2(60, 576))
	press("move_right")
	await frames(8)
	near(await _speed(s, 6), 244.0, 3.0, "his own speed before the first tick")
	await _to_tick(b, 1)
	await frames(6)
	near(await _speed(s), 605.0, 3.0, "fast after the first")
	press("jump")
	await _to_tick(b, 2)
	check(not s.player.is_on_floor(), "in the air")
	await frames(3)
	near(await _speed(s, 6), 105.0, 3.0, "slow after the second, in mid-air")
	await _to_tick(b, 3)
	await frames(8)
	var x := s.player.global_position.x
	release_all()
	await frames(16)
	near(s.player.global_position.x - x, 57.0, 9.0, "letting go of the fast one: a long slide")
	s.reset_stage()
	await frames(2)
	near(s.player.rule_stop_time, 0.0, 0.001, "a new life has his own slide again")
	near(s.player.rule_run_speed, 0.0, 0.001, "and his own speed")
	await _free(s)


func test_tick_swaps_left_and_right_at_once() -> void:
	var b := _clock()
	b.period = 0.5
	var r := ControlRule.new()
	r.name = "Swap"
	r.show_cue = false
	r.beat_with = ^"../Clock"
	r.beat_reverse = true
	var s := await _stage([b, r], Vector2(200, 576))
	press("move_right")
	await frames(20)
	check(await _speed(s) > 200.0, "Right goes right")
	await _to_tick(b, 1)
	await frames(4)
	check(await _speed(s) < -200.0, "after the tick the same held button goes left")
	press("jump")
	await _to_tick(b, 2)
	await frames(4)
	check(await _speed(s) > 200.0, "and right again after the next, in the air as well")
	await _to_tick(b, 3)
	check(s.player.reverse_x, "swapped")
	s.reset_stage()
	await frames(2)
	check(not s.player.reverse_x, "a new life starts the right way round")
	await _free(s)


func test_bot_waits_for_a_tick() -> void:
	var b := _clock()
	var s := await _stage([b])
	var bot := SolutionBot.new(get_tree(), s)
	eq(SolutionBot.check_syntax(PackedStringArray(["tick", "tick 3"])).size(), 0, "tick [N] is a command")
	eq(SolutionBot.check_syntax(PackedStringArray(["tick x"])).size(), 1, "with a number or without")
	await bot.run(PackedStringArray(["tick 2"]))
	check(b.count >= 2, "the script goes on after the second tick")
	await _free(s)
