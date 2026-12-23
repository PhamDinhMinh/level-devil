extends TestSuite
## Batch 08, Level 035·5: a row of teeth that comes back once he has stood on a block (SpikeRunner.cut_signal).


func after_each() -> void:
	release_all()
	await super()


func _stage(signal_name := &"") -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(400, 288)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 336, 1296, 384)] as Array[Rect2]
	s.add_child(t)
	var b := MovingBlock.new()
	b.name = "Step"
	b.block_rect = Rect2(376, 288, 48, 48)
	b.carry_x = false
	b.stand_time = 0.2
	b.steps = [{"to": Vector2(0, -2), "time": 0.05}] as Array[Dictionary]
	b.switch_steps = [{"to": Vector2(0, 48), "time": 0.5, "hide": true}] as Array[Dictionary]
	s.add_child(b)
	var r := SpikeRunner.new()
	r.name = "Row"
	r.start = Vector2(900, 330)
	r.count = 2
	r.steps = [{"to": Vector2(1000, 330), "speed": 450.0}] as Array[Dictionary]
	r.cut_with = NodePath("../Step")
	r.cut_delay = 0.5
	r.cut_steps = [{"to": Vector2(700, 330), "speed": 450.0}] as Array[Dictionary]
	if signal_name != &"":
		r.cut_signal = signal_name
	s.add_child(r)
	world.add_child(s)
	return s


func test_the_row_follows_the_signal_and_not_the_trigger() -> void:
	var s := await _made(&"switched")
	var b := s.get_node("Step") as MovingBlock
	var r := s.get_node("Row") as SpikeRunner
	s.player.global_position = Vector2(600, 336)      # nobody on the block
	await frames(3)
	b.fire()
	await frames(60)
	check(not r.is_cut and r.holder.position.x == 900.0, "the block's trigger alone does nothing (x %.0f)" % r.holder.position.x)
	b.switched.emit(b)
	await frames(24)
	check(not r.is_cut, "it waits for cut_delay")
	await frames(40)
	check(r.is_cut and absf(r.holder.position.x - 700.0) < 1.0, "then it runs its cut_steps (x %.0f)" % r.holder.position.x)


func test_standing_on_the_block_brings_the_row_and_a_reset_undoes_it() -> void:
	var s := await _made(&"switched")
	var b := s.get_node("Step") as MovingBlock
	var r := s.get_node("Row") as SpikeRunner
	b.fire()
	check(await until(func() -> bool: return r.is_cut, 120) >= 0, "he stands on it: the row sets off")
	check(b.is_switched, "the block has gone down")
	r.reset()
	check(not r.is_cut and r.holder.position.x == 900.0, "back at its place")


func test_without_the_option_the_trigger_counts_as_before() -> void:
	var s := await _made()
	var b := s.get_node("Step") as MovingBlock
	var r := s.get_node("Row") as SpikeRunner
	s.player.global_position = Vector2(600, 336)
	await frames(3)
	b.fire()
	await frames(24)
	check(not r.is_cut, "it waits for cut_delay")
	await frames(12)
	check(r.is_cut, "the trigger calls it")


func _made(signal_name := &"") -> Stage:
	var s := _stage(signal_name)
	await frames(6)
	return s
