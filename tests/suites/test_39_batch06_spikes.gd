extends TestSuite
## Batch 06 pieces of reference L29 (docs/research/batch06_l29_measured.md): running spikes that are all called off at once
## (SpikeRunner.cut_with), a hidden cell that shows itself where a head hits it (HiddenPlatform ON_HEAD), a block whose move makes the
## room tremble (MovingBlock step "tremble"), the wall of spikes that turns round at every teleport (SpikeWall), and the five stages
## of Level 029 that rest on them.

const FLOOR: Array[Rect2] = [Rect2(0, 576, 1296, 144)]


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array, spawn := Vector2(200, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 744.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = FLOOR
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(4)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


func _block() -> MovingBlock:
	var b := MovingBlock.new()
	b.name = "Block"
	b.block_rect = Rect2(900, 528, 48, 48)
	b.start_hidden = true
	b.steps = [{"to": Vector2.ZERO, "time": 0.02}] as Array[Dictionary]
	return b


func _runner(cut := true) -> SpikeRunner:
	var k := SpikeRunner.new()
	k.name = "Runner"
	k.start = Vector2(700, 570)
	k.steps = [{"to": Vector2(1000, 570), "speed": 100.0}] as Array[Dictionary]
	if cut:
		k.cut_with = NodePath("../Block")
		k.cut_delay = 0.5
		k.cut_steps = [{"to": Vector2(400, 570), "speed": 600.0}] as Array[Dictionary]
	return k


func test_running_spike_is_called_off_and_turns_where_it_is() -> void:
	var b := _block()
	var k := _runner()
	var s := await _stage([b, k])
	k.fire()
	b.fire()
	await seconds(0.45)
	near(k.holder.position.x, 745.0, 5.0, "it still runs its own way before the delay is over")
	await seconds(0.2)
	check(k.is_cut and k.holder.position.x < 700.0, "then it turns at once and runs back faster", k.holder.position.x)
	await until(func() -> bool: return k.state == TrapBase.State.AFTER, 60)
	eq(k.holder.position, Vector2(400, 570), "to the end of its new way, and the old one is forgotten")
	k.reset()
	b.reset()
	await frames(2)
	check(not k.is_cut and k.holder.position == k.start, "a reset gives it back its first steps")
	k.fire()
	await seconds(0.7)
	near(k.holder.position.x, 770.0, 5.0, "which run undisturbed as long as nothing calls it off")
	await _free(s)


func test_resting_spike_goes_too_and_a_reset_stops_the_clock() -> void:
	var b := _block()
	var k := _runner()
	var s := await _stage([b, k])
	b.fire()
	await seconds(0.7)
	check(k.holder.position.x < 650.0, "a spike that has not moved yet goes with the others", k.holder.position.x)
	k.reset()
	b.reset()
	await frames(2)
	b.fire()
	await seconds(0.3)
	k.reset()
	await seconds(0.5)
	eq(k.holder.position, k.start, "a reset before the delay is over calls the turn off as well")
	await _free(s)


func test_runner_without_cut_is_unchanged() -> void:
	var b := _block()
	var k := _runner(false)
	var s := await _stage([b, k])
	k.fire()
	b.fire()
	await seconds(1.0)
	near(k.holder.position.x, 800.0, 5.0, "no cut_with: the steps run to their end")
	await _free(s)


func test_hidden_cell_shows_itself_to_a_head_only() -> void:
	var h := HiddenPlatform.new()
	h.name = "Lid"
	h.platform_rect = Rect2(176, 480, 48, 48)      # 48 over the floor: 12 of air over his head
	h.reveal = HiddenPlatform.Reveal.ON_HEAD
	var s := await _stage([h])
	await frames(10)
	check(not h.revealed and not h._vis.visible, "standing under it shows nothing")
	press("jump")
	await frames(2)
	release("jump")
	await frames(8)
	check(h.revealed and h._vis.visible, "his head against it does")
	check(s.player.global_position.y > 560.0, "and the jump ends there", s.player.global_position.y)
	s.reset_stage()
	await frames(4)
	check(not h.revealed, "the next life sees nothing again")
	await _free(s)


func test_room_trembles_only_while_the_step_moves() -> void:
	var b := _block()
	b.start_hidden = false
	b.steps = [{"to": Vector2(0, -60), "time": 0.4, "tremble": 1.5}, {"wait": 0.3, "to": Vector2.ZERO, "time": 0.1}] as Array[Dictionary]
	var s := await _stage([b])
	check(not s.is_trembling(), "still at rest")
	b.fire()
	await seconds(0.2)
	check(s.is_trembling(), "it trembles while the block rises")
	await seconds(0.35)
	check(not s.is_trembling(), "and is quiet once it hangs")
	await _free(s)


func _level_stage(i: int) -> Stage:
	return await add_stage("res://scenes/stages/l029/s%02d.tscn" % i)


func test_029_1_three_turn_together_and_come_back() -> void:
	var s := await _level_stage(1)
	var block := s.get_node("Block") as MovingBlock
	var abc: Array[SpikeRunner] = [s.get_node("SpikeA"), s.get_node("SpikeB"), s.get_node("SpikeC")]
	block.fire()
	await frames(3)
	s.player.global_position = Vector2(696, 336)      # on the block, out of their way
	s.player.reset_physics_interpolation()
	await seconds(0.85)
	check(abc.all(func(k: SpikeRunner) -> bool: return not k.is_cut), "0.9 s after the block they are where they were")
	await seconds(0.2)
	check(abc.all(func(k: SpikeRunner) -> bool: return k.is_cut), "0.98 s after it all three have turned")
	near(abc[2].holder.position.x - abc[0].holder.position.x, 48.0, 1.0, "side by side")
	await seconds(1.65)
	var back := s.get_node("Return") as SpikeRunner
	check(back.is_out and back.holder.position.x < 1330.0 and back.holder.position.x > 1200.0, "2.7 s after it the row comes in from the right", back.holder.position.x)
	await _free(s)


func test_029_2_pyramid_steps_fit_a_jump_and_its_teeth_sit_on_it() -> void:
	var s := await _level_stage(2)
	var tops: Array[float] = []
	for i in range(1, 7):
		var b := s.get_node("Step%d" % i) as MovingBlock
		check(b._hidden, "%s waits out of sight" % b.name)
		b.fire()
		tops.append(b.block_rect.position.y)
	for i in 5:
		eq(tops[i] - tops[i + 1], 48.0, "steps of 48 pt")
	await seconds(2.7)
	var base := s.get_node("Step1") as MovingBlock
	near(base.offset.y, -384.0, 0.1, "it hangs 96 pt over the floor after 2.6 s")
	near(384.0 - (base.block_rect.position.y - 294.0), 54.0, 0.1, "standing, its first step is 54 pt high: a jump is 60")
	for n in ["Tip", "StepTooth1", "StepTooth10"]:
		var k := s.get_node(n) as SpikeRunner
		near(k.position.y, base.offset.y, 0.1, "%s has gone up with it" % n)
	await _free(s)


func test_029_3_the_lid_is_there_with_the_spike_and_not_before() -> void:
	var s := await _level_stage(3)
	var lids: Array[HiddenPlatform] = []
	for c in s.get_children():
		if c is HiddenPlatform:
			lids.append(c)
	eq(lids.size(), 23, "23 cells from 96 to 1200")
	check(lids.all(func(h: HiddenPlatform) -> bool: return h.shape.disabled), "no ceiling before the spike moves")
	(s.get_node("Spike") as SpikeRunner).fire()
	await frames(4)
	check(lids.all(func(h: HiddenPlatform) -> bool: return not h.shape.disabled and not h._vis.visible), "then all of it, and none of it to be seen")
	await _free(s)


func test_spike_wall_waits_moves_and_turns_with_the_teleports() -> void:
	var tele := Teleporter.new()
	tele.name = "Square"
	tele.tile_rect = Rect2(300, 540, 36, 36)
	tele.exit_feet = Vector2(500, 576)
	tele.travel_time = 0.3
	var w := SpikeWall.new()
	w.name = "Wall"
	w.center_x = 900.0
	w.speed = 120.0
	w.dir = -1
	w.turn_with = [NodePath("../Square")] as Array[NodePath]
	var s := await _stage([tele, w])
	await seconds(0.3)
	eq(w.wall_x(), 900.0, "it stands still until it fires")
	s.player.global_position = Vector2(318, 576)
	await frames(2)
	eq(w.dir_now, -1, "a teleport before that changes nothing")
	await seconds(0.6)
	w.fire()
	await seconds(0.5)
	near(w.wall_x(), 840.0, 3.0, "then it moves at its one speed")
	s.player.global_position = Vector2(318, 576)
	await frames(3)
	eq(w.dir_now, 1, "it turns when he touches the square, not when he arrives")
	var x := w.wall_x()
	await seconds(0.25)
	near(w.wall_x(), x + 30.0, 3.0, "the same speed the other way")
	s.reset_stage()
	await frames(3)
	check(w.wall_x() == 900.0 and w.dir_now == -1 and w.state == TrapBase.State.BEFORE, "the next life starts from its place")
	await _free(s)


func test_spike_wall_kills_from_both_sides() -> void:
	for side: float in [-1.0, 1.0]:
		var w := SpikeWall.new()
		w.name = "Wall"
		w.center_x = 700.0
		var s := await _stage([w])
		var died := [0]
		s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] += 1)
		s.player.global_position = Vector2(700.0 + side * 45.0, 576)
		await frames(3)
		eq(died[0], 0, "45 pt from its middle he lives")
		s.player.global_position = Vector2(700.0 + side * 28.0, 576)
		await frames(3)
		eq(died[0], 1, "28 pt from it he does not")
		await _free(s)


func test_029_4_the_drawn_hole_carries_and_the_button_opens_the_real_one() -> void:
	var s := await _level_stage(4)
	var door := s.get_node("Trapdoor") as MovingBlock
	var button := s.get_node("Button") as MovingBlock
	s.player.global_position = Vector2(360, 431)
	s.player.velocity = Vector2.ZERO
	await seconds(0.4)
	near(s.player.global_position.y, 432.0, 1.0, "he stands on the hole of the fourth floor")
	check(button._hidden and door.offset == Vector2.ZERO, "no button and no way down yet")
	(s.get_node("Drop3") as TrapBase).fire()
	await seconds(0.8)
	check(not button._hidden, "0.7 s after his fall the button is out")
	s.player.global_position = Vector2(1215, 432)
	await seconds(0.4)
	near(door.offset.x, 48.0, 0.5, "touched, it opens the floor at the wall")
	await _free(s)


func test_029_5_the_last_line_turns_his_buttons_round_for_this_life_only() -> void:
	var s := await _level_stage(5)
	var p := s.player
	p.global_position = Vector2(360, 144)
	(s.get_node("Slow") as TrapBase).fire()
	await frames(3)
	press("move_right")
	await seconds(0.3)
	release("move_right")
	check(p.global_position.x < 345.0 and p.global_position.x > 320.0, "Right takes him to the left, slowly", p.global_position.x)
	s.reset_stage()
	await seconds(0.5)
	var x := p.global_position.x
	press("move_left")
	await seconds(0.2)
	release("move_left")
	check(p.global_position.x < x - 25.0, "in the next life Left is Left again, at his own speed", p.global_position.x - x)
	await _free(s)


## Owner, 2026-12-22 (029·5 had smaller gates than the levels before it): one teleport square in the whole game, 40 × 40 as in 016·3 and
## 021·4. Level 026 (36 × 36) was approved before this and is left out here; the stamps of 016 and 018 come out of the terrain.
func test_teleport_squares_have_one_size() -> void:
	var seen := 0
	for lv in range(21, WorldRegistry.total_levels() + 1):
		var def := WorldRegistry.level_def(lv)
		if def == null or lv == 26:
			continue
		for i in def.stages.size():
			var s: Stage = (load(def.stages[i].scene) as PackedScene).instantiate()
			for n in s.get_children():
				var t := n as Teleporter
				if t:
					seen += 1
					check(t.block_look and t.tile_rect.size == Vector2(40, 40), "%03d·%d %s is the 40 × 40 square" % [lv, i + 1, t.name], t.tile_rect.size)
					near(t.travel_time, 0.65, 0.001, "and takes the same time")
			s.free()
	check(seen >= 12, "squares checked", seen)
