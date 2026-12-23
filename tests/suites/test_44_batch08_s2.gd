extends TestSuite
## Batch 08, Level 034·2: thorns that bite past the ends of their shelf (HiddenSpikes.overhang), off by default.


func after_each() -> void:
	release_all()
	await super()


func _stage(overhang: float) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(400, 336)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(300, 336, 200, 48)] as Array[Rect2]
	s.add_child(t)
	var h := HiddenSpikes.new()
	h.name = "Row"
	h.spikes_pos = Vector2(308, 324)
	h.count = 8
	h.up_time = -1.0
	h.overhang = overhang
	s.add_child(h)
	world.add_child(s)
	await frames(6)
	return s


func _at_the_edge(s: Stage) -> void:
	s.player.global_position = Vector2(509, 336)
	s.player.velocity = Vector2.ZERO
	await frames(4)
	check(s.player.is_on_floor(), "he stands with his middle over the edge")
	(s.get_node("Row") as HiddenSpikes).fire(null)
	await frames(20)


func test_without_the_option_the_edge_is_safe() -> void:
	var s := await _stage(0.0)
	await _at_the_edge(s)
	check(s.player.is_active(), "unhurt, as before")


func test_with_the_option_the_edge_kills() -> void:
	var s := await _stage(12.0)
	check((s.get_node("Row") as HiddenSpikes).hazard.rect == Rect2(299, 328, 210, 8), "12 pt further at both ends")
	await _at_the_edge(s)
	check(not s.player.is_active(), "dead")
