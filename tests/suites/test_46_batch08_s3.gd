extends TestSuite
## Batch 08, 036·3: MovingBlock.carrier (tiles that travel with another block and still run steps of their own), the "leave" step that ends the
## common way, and "quiver", a tremble that is drawn whatever the policy on tells says.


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
	t.solids = [Rect2(0, 408, 96, 48)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(6)
	return s


func _way() -> MovingBlock:
	var b := MovingBlock.new()
	b.name = "Way"
	b.block_rect = Rect2(600, 800, 96, 48)
	b.solid = false
	b.steps = [{"to": Vector2(-300, 0), "speed": 80.0}] as Array[Dictionary]
	return b


func _tile(name: String, x: float, steps: Array[Dictionary]) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = name
	b.block_rect = Rect2(x, 408, 48, 48)
	b.crush = false
	b.carrier = NodePath("../Way")
	b.steps = steps
	return b


func test_tiles_stay_together_and_carry_him() -> void:
	var way := _way()
	var plain := _tile("Plain", 600, [] as Array[Dictionary])
	var busy := _tile("Busy", 648, [{"to": Vector2.ZERO, "time": 0.1}, {"to": Vector2.ZERO, "time": 0.13}, {"to": Vector2.ZERO, "time": 0.17}] as Array[Dictionary])
	var s := await _stage([way, plain, busy], Vector2(636, 408))
	way.fire()
	busy.fire()
	for i in 60:
		await frames(1)
		near(busy.current_rect().position.x - plain.current_rect().position.x, 48.0, 0.01, "no seam opens, however many steps one of them runs")
	near(way.offset.x, -80.0, 3.0, "the way of one second")
	near(s.player.global_position.x, 636.0 + way.offset.x, 3.0, "he is carried")
	check(s.player.is_on_floor(), "and stands")


func test_own_steps_add_to_the_way_and_leave_ends_it() -> void:
	var way := _way()
	var up := _tile("Up", 600, [{"to": Vector2(0, -48), "time": 0.2}] as Array[Dictionary])
	var fall := _tile("Fall", 648, [{"wait": 0.3, "leave": true, "to": Vector2(0, 360), "speed": 600.0, "hide": true}] as Array[Dictionary])
	var s := await _stage([way, up, fall], Vector2(48, 408))
	for life in 2:
		way.fire()
		up.fire()
		fall.fire()
		await frames(15)
		near(fall.offset.y, 0.0, 0.01, "it goes along while it waits")
		near(fall.offset.x, way.offset.x, 0.01, "with the others")
		await frames(20)
		near(up.offset.y, -48.0, 0.01, "risen")
		near(up.offset.x, way.offset.x, 0.01, "and still on the way")
		check(fall.offset.y > 30.0, "it falls")
		var x := fall.offset.x
		await frames(10)
		near(fall.offset.x, x, 0.01, "straight down: the way goes on without it")
		check(way.offset.x < x - 8.0, "(the way does go on)")
		s.restart()
		await until(func() -> bool: return s.player.is_active() and not s.player.has_running_sequence(), 300)
		for b in [way, up, fall]:
			near(b.offset.length(), 0.0, 0.01, "%s is back (life %d)" % [b.name, life])


func test_quiver_is_drawn_and_moves_nothing() -> void:
	var way := _way()
	var tile := _tile("Tile", 600, [{"quiver": 0.4, "to": Vector2(0, 5), "time": 0.06}, {"to": Vector2.ZERO, "time": 0.14}] as Array[Dictionary])
	await _stage([way, tile], Vector2(48, 408))
	check(not TrapBase.tells(), "the policy: no tells")
	tile.fire()
	var seen := {}
	for i in 20:
		await frames(1)
		seen[tile._vis.position.x] = true
		near(tile.offset.length(), 0.0, 0.01, "the block itself does not move")
	check(seen.has(2.0) and seen.has(-2.0), "the picture trembles to both sides")
	await frames(30)
	near(tile._vis.position.x, 0.0, 0.01, "and settles")
	near(tile.offset.length(), 0.0, 0.01, "the block has caught itself")
	tile.reset()
	near(tile._vis.position.x, 0.0, 0.01, "nothing is left of it")
