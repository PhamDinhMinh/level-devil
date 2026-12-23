extends TestSuite
## Batch 08, 034·3 (docs/research/batch08_l34_measured.md R34-3-2): rows of teeth that come by the clock, lap after lap
## (SpikeRunner.cycle, step keys "at" and "quiet"), and that start a new clock when they are cut.

const FLOOR: Array[Rect2] = [Rect2(0, 576, 1296, 144)]


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(200, 576)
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
	s.queue_free()
	await frames(2)


func _row(up: float, cyc: float) -> SpikeRunner:
	var k := SpikeRunner.new()
	k.start = Vector2(700, 570)
	k.start_hidden = true
	k.cycle = cyc
	k.steps = [{"at": up, "out": true, "time": 0.05}, {"to": Vector2(760, 570), "speed": 300.0, "quiet": true},
		{"out": false, "time": 0.05}, {"to": Vector2(700, 570), "time": 0.02}] as Array[Dictionary]
	return k


## Frames after `from` at which step 0 of the row starts.
func _log(k: SpikeRunner, into: Array) -> void:
	k.step_started.connect(func(_r: SpikeRunner, i: int) -> void:
		if i == 0:
			into.append(Engine.get_physics_frames()))


func test_laps_keep_the_clock() -> void:
	var a := _row(0.2, 1.0)
	var b := _row(0.7, 1.0)
	var s := await _stage([a, b])
	var la := []
	var lb := []
	_log(a, la)
	_log(b, lb)
	var t0 := Engine.get_physics_frames()
	a.fire()
	b.fire()
	await frames(60 * 8 + 5)
	check(la.size() == 8 and lb.size() == 8, "eight laps in eight seconds (%d, %d)" % [la.size(), lb.size()])
	for i in mini(la.size(), lb.size()):
		check(absi(la[i] - t0 - 12 - 60 * i) <= 2, "lap %d of the first comes on time (%d)" % [i, la[i] - t0])
		check(absi(lb[i] - t0 - 42 - 60 * i) <= 2, "lap %d of the second comes on time (%d)" % [i, lb[i] - t0])
	s.reset_stage() if s.has_method("reset_stage") else a.reset()
	check(a.lap == 0 and not a.is_out, "a new life starts without laps, the row in its floor")
	await _free(s)


func test_a_cut_starts_a_new_clock() -> void:
	var b := MovingBlock.new()
	b.name = "Block"
	b.block_rect = Rect2(900, 528, 48, 48)
	b.steps = [{"to": Vector2.ZERO, "time": 0.02}] as Array[Dictionary]
	var a := _row(0.2, 1.0)
	a.cut_with = NodePath("../Block")
	a.cut_steps = [{"at": 0.5, "out": true, "time": 0.05}, {"out": false, "time": 0.05}] as Array[Dictionary]
	var s := await _stage([b, a])
	a.fire()
	await frames(77)
	var l := []
	_log(a, l)
	var t0 := Engine.get_physics_frames()
	b.fire()
	await frames(100)
	check(a.is_cut and l.size() == 2, "cut, two laps by the new clock (%d)" % l.size())
	if l.size() == 2:
		check(absi(l[0] - t0 - 30) <= 3 and absi(l[1] - l[0] - 60) <= 2, "0.5 s after the cut, then every second (%d, %d)" % [l[0] - t0, l[1] - t0])
	await _free(s)


func test_without_a_cycle_the_row_finishes_as_before() -> void:
	var a := _row(0.1, 0.0)
	var s := await _stage([a])
	a.fire()
	await frames(60)
	check(a.state == TrapBase.State.AFTER and a.lap == 0, "one run, then done")
	await _free(s)
