extends TestSuite
## Batch 09: a moving piece made of polygons is painted in two layers (BlockVisual.Part): what touches no other ground once, the rest at every
## step. OPPO, 2026-12-24: 037·5 ran at 38 frames a second when the whole ceiling was painted at every step.

const PIECES := [
	["s02", "Left", [Vector2(-1.6, 0), Vector2(-150, 0), Vector2(-288, 0), Vector2(-288, 80), Vector2(-288, 200)]],
	["s02", "Right", [Vector2(100, 0), Vector2(288, 90)]],
	["s03", "Ceiling", [Vector2(0, 5), Vector2(0, 50), Vector2(0, 95), Vector2(0, 96)]],
	["s03", "Block", [Vector2(0, 10), Vector2(0, 72)]],
	["s04", "HillA", [Vector2(-30, 0), Vector2(-72, 0)]],
	["s04", "HillC", [Vector2(-100, 0), Vector2(-248, 0), Vector2(100, 0), Vector2(192, 40)]],
	["s05", "Ceiling", [Vector2(0, 1), Vector2(0, 40.4), Vector2(0, 96), Vector2(0, 143.3), Vector2(0, 191), Vector2(0, 192)]],
]


func _picture(s: Stage, rec: DrawRecorder) -> Image:
	var t := s.get_node("Terrain") as RectTerrain
	var ground := DrawRecorder.new()
	t.paint_sunset(ground)
	var img := Image.create(1296, 720, false, Image.FORMAT_RGBA8)
	img.fill(SunsetMint.SKY)
	ground.paint(img)
	rec.paint(img)
	return img


func test_two_layers_give_the_whole_picture() -> void:
	for p: Array in PIECES:
		var s := await add_stage("res://scenes/stages/l037/%s.tscn" % p[0])
		var b := s.get_node(NodePath(p[1])) as MovingBlock
		var v := b._vis
		var far: DrawRecorder = null       # as on the screen: kept as long as _look_of says it is still right
		var look := []
		for at: Vector2 in p[2]:
			b._set_offset(at)
			v._check_rest()
			check(v._in_layers(), "%s %s is on its way" % [p[0], p[1]])
			var here := v._here()
			if far == null or look != v._look_of(here, v._touching(v._own_at(here))):
				far = DrawRecorder.new()
				v._paint_polys(far, BlockVisual.Part.FAR)
				look = v._look_of(here, v._touching(v._own_at(here)))
			var two := DrawRecorder.new()
			two.offset = here
			for op: Array in far.ops:
				if op.size() > 2:
					two.draw_colored_polygon(op[2], op[1])
				else:
					two.draw_rect(op[0], op[1])
			v._paint_polys(two, BlockVisual.Part.NEAR)
			var one := DrawRecorder.new()
			one.offset = here
			v._paint_polys(one)
			var a := _picture(s, one).get_data()
			var c := _picture(s, two).get_data()
			var n := 0
			for i in range(0, a.size(), 4):
				n += int(a[i] != c[i] or a[i + 1] != c[i + 1])
			check(n <= 12, "%s %s at %s: %d pixels differ" % [p[0], p[1], at, n])
		s.queue_free()
		await frames(2)


## The big ceilings are painted a few times on their way, not at every step.
func test_a_ceiling_goes_along_as_it_is() -> void:
	for p: Array in [["s03", 96], ["s05", 192]]:
		var s := await add_stage("res://scenes/stages/l037/%s.tscn" % p[0])
		var b := s.get_node("Ceiling") as MovingBlock
		var looks := {}
		for y in range(1, int(p[1]) + 1):
			b._set_offset(Vector2(0, y))
			b._vis._check_rest()
			var h := b._vis._here()
			looks[str(b._vis._look_of(h, b._vis._touching(b._vis._own_at(h))))] = true
		check(looks.size() <= 8, "%s: painted %d times on %d steps" % [p[0], looks.size(), p[1]])
		b._set_offset(Vector2(0, 60))
		b._set_offset(Vector2(0, 60))
		var t := Time.get_ticks_usec()
		for i in 20:
			b._vis._look_of(b._vis._here(), b._vis._touching(b._vis._own_at(b._vis._here())))
			b._vis._paint_polys(DrawRecorder.new(), BlockVisual.Part.NEAR)
		var near := (Time.get_ticks_usec() - t) / 20
		t = Time.get_ticks_usec()
		for i in 5:
			b._vis._paint_polys(DrawRecorder.new())
		print("    %s ceiling: a step costs %d us, the whole picture %d us" % [p[0], near, (Time.get_ticks_usec() - t) / 5])
		s.queue_free()
		await frames(2)


## OPPO, 2026-12-24: the two tiles before the door (a peer painted after the mountain) showed their mint top inside the mountain over them,
## and the teeth of the sunken mountain stood in the hole they leave.
func test_the_mountain_hides_the_tiles_and_leaves_nothing_in_the_hole() -> void:
	var s := await add_stage("res://scenes/stages/l037/s02.tscn")
	var left := s.get_node("Left") as MovingBlock
	left._set_offset(Vector2(-288, 0))
	left._vis._check_rest()
	var all := DrawRecorder.new()
	(s.get_node("Terrain") as RectTerrain).paint_sunset(all)
	for c in s.get_children():      # as on the screen: one after the other
		if c is MovingBlock and c != s.get_node("Right"):
			all.offset = (c as MovingBlock)._vis._here()
			(c as MovingBlock)._vis.paint(all)
	all.offset = Vector2.ZERO
	var img := Image.create(1296, 720, false, Image.FORMAT_RGBA8)
	img.fill(SunsetMint.SKY)
	all.paint(img)
	var lines := 0
	for x in range(40, 200):
		for y in range(470, 500):
			lines += int(img.get_pixel(x, y).is_equal_approx(SunsetMint.SURFACE))
	eq(lines, 0, "no mint line of the tiles inside the mountain")
	left.reset()
	await frames(2)
	left._hold_hit.fill(true)
	left.fire(null)
	await until(func() -> bool: return left.state == TrapBase.State.AFTER, 400)
	await frames(5)
	for t: String in ["TeethOut", "TeethIn"]:
		var h := s.get_node(NodePath(t)) as HiddenSpikes
		var top := minf(h.frame.global_position.y, h.frame.to_global(Vector2(h.slant[0].distance_to(h.slant[1]), 0)).y) - 40.0      # the higher end of the row, less a tooth
		check(top > 720.0, "%s are far under the picture (%.0f)" % [t, top])
