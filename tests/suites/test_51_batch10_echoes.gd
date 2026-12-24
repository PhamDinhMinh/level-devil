extends TestSuite
## Batch 10, reference L40 (docs/research/batch10_l40_measured.md): several Nibs on one set of buttons (EchoNib, Stage.nibs). Same buttons, each in
## his own place; one dies = all die, one in the door is enough; zones, teeth and blocks take each of them for a Nib.


func _stage(echoes: Array[Dictionary], more: Array[Node] = []) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(300, 576)
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 576, 1296, 144)] as Array[Rect2]
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for i in echoes.size():
		var e := EchoNib.new()
		e.name = "Echo%d" % (i + 1)
		for k in echoes[i]:
			e.set(k, echoes[i][k])
		s.add_child(e)
	for n in more:
		s.add_child(n)
	world.add_child(s)
	await frames(2)
	return s


func test_a_stage_without_echoes_has_one_nib() -> void:
	var s := await _stage([])
	eq(s.nibs().size(), 1, "one")
	eq(s.nibs()[0], s.player, "and he is the player")


func test_all_walk_and_jump_together() -> void:
	var s := await _stage([{"feet": Vector2(500, 576)}, {"feet": Vector2(700, 576)}])
	hold_dir(1)
	await frames(30)
	press("jump")
	await frames(12)
	release("jump")
	var p := s.player
	for i in 2:
		var q := s.echoes[i].nib
		near(q.global_position.x - p.global_position.x, 200.0 * (i + 1), 0.1, "side by side")
		near(q.global_position.y, p.global_position.y, 0.1, "and as high")
	check(p.global_position.y < 560.0, "in the air")


func test_a_mirrored_one_goes_the_other_way() -> void:
	var s := await _stage([{"feet": Vector2(600, 576), "mirror": true}])
	hold_dir(1)
	await frames(40)
	near(s.echoes[0].nib.global_position.x - 600.0, -(s.player.global_position.x - 300.0), 0.1, "the same way, mirrored")
	eq(s.echoes[0].nib.facing, -1, "and he looks there")


func test_own_speed_jump_and_fall() -> void:
	var s := await _stage([{"feet": Vector2(300, 576), "run_speed": 488.0, "jump_velocity": -870.0, "max_fall": 120.0}])
	var q := s.echoes[0].nib
	hold_dir(1)
	await frames(30)
	near(q.velocity.x, 488.0, 1.0, "twice as fast")
	near(s.player.velocity.x, 244.0, 1.0, "the first one as always")
	hold_dir(0)
	await frames(20)
	press("jump")
	var top := q.global_position.y
	for i in 60:
		await frames(1)
		top = minf(top, q.global_position.y)
	release("jump")
	check(576.0 - top > 130.0, "a high jump (%.0f)" % (576.0 - top))
	near(q.velocity.y, 120.0, 1.0, "and a slow fall")


func test_one_dies_all_die_once() -> void:
	var sp := Spikes.new()
	sp.position = Vector2(560, 564)
	sp.count = 2
	var s := await _stage([{"feet": Vector2(500, 576)}, {"feet": Vector2(900, 576)}], [sp])
	var deaths := [0]
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: deaths[0] += 1)
	hold_dir(1)
	await until(func() -> bool: return deaths[0] > 0, 120)
	hold_dir(0)
	eq(s.nibs().filter(func(p: Player) -> bool: return p.is_active()).size(), 0, "nobody obeys any more")
	var x := s.player.global_position.x
	check(x > 310.0 and x < 400.0, "the first Nib stands where he was, far from the teeth")
	await frames(10)
	near(s.player.global_position.x, x, 0.01, "and stays there")
	check(s.player.sprite.visible, "to be seen for a moment")
	check(not s.echoes[0].nib.sprite.visible, "the one on the teeth has burst")
	await until(func() -> bool: return s.player.is_active(), 120)
	await frames(1)
	eq(deaths[0], 1, "one death")
	eq(s.deaths, 1, "counted once")
	near(s.player.global_position.x, 300.0, 0.5, "all start again")
	near(s.echoes[0].nib.global_position.x, 500.0, 0.5, "each in his place")
	near(s.echoes[1].nib.global_position.x, 900.0, 0.5, "each in his place")
	check(s.nibs().all(func(p: Player) -> bool: return p.is_active() and p.sprite.visible), "alive")


func test_any_of_them_opens_the_door() -> void:
	var d := ExitDoor.new()
	d.position = Vector2(640, 576)
	var s := await _stage([{"feet": Vector2(560, 576)}], [d])
	var done := [false]
	s.cleared.connect(func(_s: Stage) -> void: done[0] = true)
	hold_dir(1)
	await until(func() -> bool: return d.visitor != null, 120)
	eq(d.visitor, s.echoes[0].nib, "the other one is in it")
	var x := s.player.global_position.x
	await until(func() -> bool: return done[0], 60)
	check(done[0], "cleared")
	near(s.player.global_position.x, x, 0.01, "the first one stopped where he was")
	eq(s.deaths, 0, "nobody died")


func test_restart_puts_all_back() -> void:
	var s := await _stage([{"feet": Vector2(500, 576)}])
	hold_dir(1)
	await frames(40)
	s.restart()
	near(s.player.global_position.x, 300.0, 0.01, "the first")
	near(s.echoes[0].nib.global_position.x, 500.0, 0.01, "and the other")


func test_a_block_carries_pushes_and_zones_count_each() -> void:
	var b := MovingBlock.new()
	b.name = "Lift"
	b.block_rect = Rect2(480, 552, 96, 24)
	b.trigger_rect = Rect2(500, 500, 40, 50)
	b.steps = [{"to": Vector2(0, -100), "time": 0.5}] as Array[Dictionary]
	var w := MovingBlock.new()
	w.name = "Wall"
	w.block_rect = Rect2(820, 528, 48, 48)
	w.fire_with = NodePath("../Lift")
	w.steps = [{"to": Vector2(80, 0), "time": 0.5}] as Array[Dictionary]
	var s := await _stage([{"feet": Vector2(528, 552)}, {"feet": Vector2(888, 576)}], [b, w])
	await frames(40)
	eq(b.trigger_count, 1, "the other Nib stands in its zone")
	near(s.echoes[0].nib.global_position.y, 452.0, 1.0, "lifted")
	near(s.echoes[1].nib.global_position.x, 868 + 80 + 12, 1.0, "pushed along")
	near(s.player.global_position.x, 300.0, 0.01, "the first one has nothing to do with it")
	eq(s.deaths, 0, "nobody hurt")


func test_crushed_once() -> void:
	var w := MovingBlock.new()
	w.name = "Wall"
	w.block_rect = Rect2(420, 528, 48, 48)
	w.trigger_rect = Rect2(480, 500, 60, 76)
	w.steps = [{"to": Vector2(80, 0), "time": 0.3}] as Array[Dictionary]
	var stop := MovingBlock.new()
	stop.name = "Stop"
	stop.block_rect = Rect2(540, 528, 48, 48)
	var s := await _stage([{"feet": Vector2(500, 576)}, {"feet": Vector2(510, 576)}], [w, stop])
	await until(func() -> bool: return s.deaths > 0, 60)
	eq(s.deaths, 1, "both squeezed, one death")
	eq(w.crushed_count, 1, "one of them did it")


func test_the_bot_can_speak_of_another() -> void:
	var s := await _stage([{"feet": Vector2(700, 576), "mirror": true}])
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray(["who Echo1", "to 600", "dir 0", "wait 1"]))
	check(s.echoes[0].nib.global_position.x <= 600.0, "he has come to 600")
	check(s.player.global_position.x > 380.0, "the first one went the other way")


## A wall that is only painted stands around him from the very first frame: it must not push him, and he is behind it.
func test_a_painted_wall_neither_pushes_nor_shows_him() -> void:
	var w := MovingBlock.new()
	w.name = "Wall"
	w.block_rect = Rect2(576, 480, 48, 96)
	w.solid = false
	w.stone = false
	w.in_front = true
	world.add_child(w)
	check(w.shape.disabled, "never solid, not even until the end of its first frame")
	world.remove_child(w)
	w.free()
	w = MovingBlock.new()
	w.block_rect = Rect2(576, 480, 48, 96)
	w.solid = false
	w.in_front = true
	var more: Array[Node] = [w]
	var s := await _stage([{"feet": Vector2(590, 576)}], more)
	var q := s.echoes[0].nib
	near(q.global_position.x, 590.0, 0.01, "he stands where he was put")
	near(q.global_position.y, 576.0, 0.01, "on the floor")
	check(w._vis.z_index > q.z_index, "the wall is painted over him")
	hold_dir(1)
	await frames(40)
	check(q.global_position.x > 640.0, "and he walks out of it")


func test_his_own_stop() -> void:
	var s := await _stage([{"feet": Vector2(300, 576), "stop_time": 0.232}])
	var q := s.echoes[0].nib
	hold_dir(1)
	await frames(40)
	hold_dir(0)
	await frames(40)
	check(q.global_position.x - s.player.global_position.x > 5.0, "he slides further than the first one")
