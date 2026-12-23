extends TestSuite
## Batch 09, 037·2: two polygon blocks that rest in the same place and look like one mountain. At rest there must be no line at its foot (each
## of the two used to leave the ground's edge to the other one); apart, each stands on the floor as one mass with it.

const HILL := [Vector2(268, 480), Vector2(540, 208), Vector2(812, 480)]


func after_each() -> void:
	release_all()
	Game.art_style = &"bright_hills"
	await super()


func _half(bname: String, way: float) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = bname
	b.polys = [PackedVector2Array(HILL)] as Array[PackedVector2Array]
	b.steps = [{"to": Vector2(way * 288.0, 0), "speed": 960.0}] as Array[Dictionary]
	b.stone = false
	b.crush = false
	return b


func _stage(nodes: Array) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(1176, 480)
	s.kill_y = 900.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	s.art_style = &"sunset_mint"
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 480, 1296, 240)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(12)
	return s


## Pixels of the ground's edge (mint or dark row) from x0 to x1 at the height of the floor; the terrain first, then the pieces, as the game paints.
func _lines(s: Stage, pieces: Array, x0: int, x1: int) -> int:
	var img := Image.create(1296, 760, false, Image.FORMAT_RGBA8)
	img.fill(SunsetMint.SKY)
	var rec := DrawRecorder.new()
	(s.get_node("Terrain") as RectTerrain).paint_sunset(rec)
	for b: MovingBlock in pieces:
		rec.offset = b._vis.global_position
		b._vis.paint(rec)
	rec.paint(img)
	var n := 0
	for x in range(x0, x1):
		for y in range(480, 494):
			var c := img.get_pixel(x, y)
			n += 1 if c.is_equal_approx(SunsetMint.SURFACE) or c.is_equal_approx(SunsetMint.EDGE) else 0
	return n


func test_no_line_at_the_foot_of_two_in_one_place() -> void:
	var a := _half("Left", -1.0)
	var b := _half("Right", 1.0)
	var s := await _stage([a, b])
	check(_lines(s, [], 300, 780) > 0, "without them the floor has its edge there")
	eq(_lines(s, [a, b], 300, 780), 0, "both at rest in one place: no line at the foot")
	a.fire(null)
	b.fire(null)
	await frames(30)
	near(a.offset.x, -288.0, 0.1, "apart")
	eq(_lines(s, [a, b], 10, 500), 0, "the left one stands on the floor without a line")
	eq(_lines(s, [a, b], 580, 1070), 0, "the right one too")
	check(_lines(s, [a, b], 526, 554) > 0, "between them the floor has its edge again")
	s.reset_stage()
	await frames(3)
	eq(_lines(s, [a, b], 300, 780), 0, "after a reset as at the start")


## Behind the terrain layer: the saw and the door are hidden by the mountain (it is painted a layer above them).
func test_the_mountain_hides_what_waits_in_it() -> void:
	var a := _half("Left", -1.0)
	var saw := SawBlade.new()
	saw.center = Vector2(540, 438)
	saw.radius = 150.0
	saw.behind_terrain = true
	var door := ExitDoor.new()
	door.position = Vector2(48, 480)
	var s := await _stage([saw, a, door])
	check(a._vis.z_index > saw.disc.z_index, "above the saw", [a._vis.z_index, saw.disc.z_index])
	check(a._vis.z_index > door.z_index + door.sprite.z_index, "above the door")
	a.fire(null)
	await frames(30)
	check(a._vis.z_index > saw.disc.z_index, "also when it has moved")
	for q: Vector2 in [Vector2(33, 432), Vector2(63, 432), Vector2(33, 479), Vector2(63, 479)]:
		check(Geometry2D.is_point_in_polygon(q, a.current_polys()[0]), "the door at x 48 is wholly inside the left mountain", q)
	check(s.player.is_active(), "nobody hurt")
