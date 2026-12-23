extends TestSuite
## Batch 09, Level 038 part A: the ball of the first ramp on the way measured in the reference (docs/research/batch09_l38_measured.md, P1), and the
## row in front of Nib that comes towards him and stops in his way. BouncingBall itself: test_48_batch09_s1.gd.


func after_each() -> void:
	release_all()
	await super()


func _stage() -> Stage:
	var s: Stage = (load(WorldRegistry.level_def(38).stages[0].scene) as PackedScene).instantiate()
	world.add_child(s)
	await frames(4)
	return s


func test_the_ball_goes_the_measured_way() -> void:
	var s := await _stage()
	var b := s.get_node("ABall") as BouncingBall
	b.fire(null)
	check(await until(func() -> bool: return b.pos.y >= 52.0, 200) >= 0, "it comes out of the ceiling")
	# seconds after its centre passes y 52 -> centre in the recording, moved to our ramp (+8, +1)
	var want := {18: Vector2(754, 138), 38: Vector2(637, 187), 58: Vector2(538, 255), 77: Vector2(439, 345), 106: Vector2(290, 313)}
	for f in range(1, 107):
		await get_tree().physics_frame
		if want.has(f):
			check(b.pos.distance_to(want[f]) < 16.0, "%.2f s: where the reference had it" % (f / 60.0), [b.pos, want[f]])


func test_the_front_row_comes_and_stops() -> void:
	var s := await _stage()
	var row := s.get_node("AFront") as SpikeRunner
	(s.get_node("ABehind") as SpikeRunner).enabled = false      # or it gets him while he stands there
	await frames(60)
	eq(row.holder.position.x, 492.0, "nothing moves while he stands")
	press("move_right")
	await frames(20)
	release("move_right")
	await frames(80)
	eq(row.holder.position.x, 384.0, "it has stopped in his way")
	await frames(60)
	eq(row.holder.position.x, 384.0, "for good")
