extends TestSuite
## Batch 08, Level 036·1: a MovingBlock step with "by" goes that far from wherever the block is when the step begins.


func after_each() -> void:
	release_all()
	await super()


func _block(nm: String, x: float, steps: Array[Dictionary]) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = nm
	b.block_rect = Rect2(x, 240, 48, 48)
	b.stone = false
	b.crush = false
	b.steps = steps
	return b


func _stage(blocks: Array[MovingBlock]) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(200, 336)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 336, 1296, 384)] as Array[Rect2]
	s.add_child(t)
	for b in blocks:
		s.add_child(b)
	world.add_child(s)
	await frames(6)
	return s


func test_by_falls_from_where_the_block_was_stopped() -> void:
	var b := _block("Ride", 600.0, [{"to": Vector2(400, 0), "speed": 80.0}] as Array[Dictionary])
	b.switch_steps = [{"by": Vector2(0, 90), "speed": 300.0}] as Array[Dictionary]
	var _s := await _stage([b])
	b.fire()
	await frames(60)
	var x := b.offset.x
	check(x > 40.0 and x < 120.0, "on its way (%.1f)" % x)
	b.switch_now()
	await frames(60)
	check(absf(b.offset.x - x) < 3.0, "it did not go sideways (%.1f, stopped at %.1f)" % [b.offset.x, x])
	check(absf(b.offset.y - 90.0) < 0.5, "and is 90 lower (%.1f)" % b.offset.y)


func test_by_adds_up_over_steps_and_to_is_as_before() -> void:
	var b := _block("By", 600.0, [{"to": Vector2(48, 0), "time": 0.1}, {"by": Vector2(48, -24), "time": 0.1}, {"by": Vector2(0, -24), "time": 0.1}] as Array[Dictionary])
	var c := _block("To", 900.0, [{"to": Vector2(48, 0), "time": 0.1}, {"to": Vector2(24, 0), "time": 0.1}] as Array[Dictionary])
	var _s := await _stage([b, c])
	b.fire()
	c.fire()
	await frames(40)
	check(b.offset.distance_to(Vector2(96, -48)) < 0.5, "48,0 then 48,-24 then 0,-24 (%s)" % b.offset)
	check(c.offset.distance_to(Vector2(24, 0)) < 0.5, "\"to\" counts from the first place (%s)" % c.offset)
	var r := b.after_rects()
	check(r[r.size() - 1].position.distance_to(Vector2(696, 192)) < 0.5, "the static check ends in the same place (%s)" % r[r.size() - 1])
