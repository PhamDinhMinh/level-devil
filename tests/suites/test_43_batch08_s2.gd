extends TestSuite
## Batch 08, Level 033·2: a saw that is only a picture (SawBlade.harmless).


func after_each() -> void:
	release_all()
	await super()


func _saw(harmless: bool) -> SawBlade:
	var b := SawBlade.new()
	b.name = "Saw"
	b.center = Vector2(600, 320)
	b.radius = 60.0
	b.harmless = harmless
	b.start_hidden = true
	b.trigger_rect = Rect2(470, 240, 40, 96)
	b.steps = [{"to": Vector2(560, 320), "speed": 300.0}] as Array[Dictionary]
	return b


func _stage(b: SawBlade) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(400, 336)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 336, 1296, 384)] as Array[Rect2]
	s.add_child(t)
	s.add_child(b)
	world.add_child(s)
	await frames(6)
	return s


func test_the_picture_of_a_saw_hurts_nobody() -> void:
	var b := _saw(true)
	var s := await _stage(b)
	check(not b.can_hurt(), "it does not count as a danger")
	hold_dir(1)
	await frames(60)
	check(b.disc.live and b.disc.visible, "it is there")
	await frames(60)
	check(s.player.is_active() and s.player.global_position.x > 660.0, "he has walked through it, rolling and parked (x %.0f)" % s.player.global_position.x)


func test_every_other_saw_still_kills() -> void:
	var b := _saw(false)
	var s := await _stage(b)
	check(b.can_hurt(), "a danger")
	hold_dir(1)
	check(await until(func() -> bool: return not s.player.is_active(), 120) >= 0, "dead")
