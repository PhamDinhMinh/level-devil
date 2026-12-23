extends TestSuite
## Batch 08, 036·5: MovingBlock.solid_inset (a toothed pillar with no rim to stand on), a plank that a toothed pillar comes up through, and
## a plank that does not carry its rider sideways but takes him up while it gets shorter.


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array, spawn: Vector2) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 600, 1296, 48)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(4)
	return s


func _pillar(inset: float) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = "Pillar"
	b.block_rect = Rect2(400, 400, 48, 200)
	b.crush = false
	b.stone = false
	b.solid_inset = inset
	b.trigger_rect = Rect2(1000, 300, 48, 48)
	b.steps = [{"to": Vector2(0, -48), "size": Vector2(96, 200), "time": 0.2}] as Array[Dictionary]
	return b


## The left edge of the solid box where he can just stand: feet at 400 over the pillar's rim.
func _stands_at(inset: float, x: float) -> bool:
	var s := await _stage([_pillar(inset)], Vector2(x, 399))
	await frames(20)
	var on := s.player.global_position.y < 410.0
	s.queue_free()
	await frames(2)
	return on


func test_inset_takes_the_rim_away() -> void:
	check(await _stands_at(0.0, 392.0), "default: 4 pt of him over the edge are enough to stand on")
	check(not await _stands_at(6.0, 392.0), "inset 6: at the same place he falls")
	check(await _stands_at(6.0, 400.0), "inset 6: farther in he stands")


func test_inset_follows_size_and_reset() -> void:
	var b := _pillar(6.0)
	var s := await _stage([b], Vector2(100, 600))
	var box := b.shape.shape as RectangleShape2D
	near(box.size.x, 36.0, 0.01, "48 drawn, 36 solid")
	b.fire(null)
	await frames(20)
	near(box.size.x, 84.0, 0.01, "96 drawn, 84 solid")
	near(b.current_rect().size.x, 84.0, 0.01, "current_rect is the solid box")
	near(b.current_rect().position.x, 382.0, 0.01, "in the middle of the picture")
	s.restart()
	await frames(4)
	near(box.size.x, 36.0, 0.01, "a restart puts it back")


func test_default_is_the_whole_block() -> void:
	var b := _pillar(0.0)
	await _stage([b], Vector2(100, 600))
	near((b.shape.shape as RectangleShape2D).size.x, 48.0, 0.01, "solid = picture")
	near(b.current_rect().position.x, 400.0, 0.01, "same place")


func test_the_plank_lifts_but_does_not_carry() -> void:
	var b := MovingBlock.new()
	b.name = "Plank"
	b.block_rect = Rect2(300, 500, 240, 48)
	b.crush = false
	b.stone = false
	b.carry_x = false
	b.trigger_rect = Rect2(1000, 300, 48, 48)
	b.steps = [{"to": Vector2(-60, 0), "speed": 120.0}, {"to": Vector2(-60, -48), "size": Vector2(192, 48), "time": 0.4}] as Array[Dictionary]
	var s := await _stage([b], Vector2(420, 500))
	b.fire(null)
	await frames(31)
	near(s.player.global_position.x, 420.0, 0.5, "it slides under him")
	await frames(30)
	near(s.player.global_position.y, 452.0, 1.0, "up it takes him along")
	near(s.player.global_position.x, 420.0, 0.5, "and he is still where he was")


## Every place across the pillar's left edge: he dies on the teeth or falls past them, he never comes to stand.
func test_no_place_to_stand_beside_the_teeth() -> void:
	for k in 25:
		var x := 384.0 + k * 0.5
		var b := _pillar(6.0)
		var t := HiddenSpikes.new()
		t.name = "Teeth"
		t.spikes_pos = Vector2(400, 388)
		t.count = 2
		t.up_time = -1.0
		t.up_at_start = true
		t.rides_on = NodePath("../Pillar")
		var died := [false]
		var s := await _stage([b, t], Vector2(x, 340))
		s.player.died.connect(func(_c: StringName) -> void: died[0] = true)
		await frames(20)
		check(died[0] or s.player.global_position.y > 410.0, "x %.1f: dead or past it" % x, {"y": s.player.global_position.y})
		s.queue_free()
		await frames(2)
