extends TestSuite
## Batch 09 (reference L37): moving blocks made of polygons (MovingBlock.polys) and teeth along slanted faces (HiddenSpikes.slant). Hills that
## slide, grow and sink, a mountain that comes apart, ceilings with slanted faces that come down.

const FLOOR: Array[Rect2] = [Rect2(0, 480, 1296, 240)]


func after_each() -> void:
	release_all()
	Game.art_style = &"bright_hills"
	await super()


func _hill(x: float, w := 160.0, y := 480.0) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + w / 2.0, y - w / 2.0), Vector2(x + w, y)])


func _block(bname: String, polys: Array[PackedVector2Array], steps: Array[Dictionary], kw := {}) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = bname
	b.trap_id = StringName(bname)
	b.polys = polys
	b.steps = steps
	b.stone = false
	for k: String in kw:
		b.set(k, kw[k])
	return b


func _stage(nodes: Array, spawn := Vector2(120, 480), solids := FLOOR, slopes: Array[PackedVector2Array] = []) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 900.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	s.art_style = &"sunset_mint"
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = solids
	t.slopes = slopes
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(12)
	return s


## Feet above the block's surface under his box (0 = he stands on it).
func _gap(b: MovingBlock, p: Player) -> float:
	var f := p.feet_rect()
	return RectTerrain.span_y(b.current_polys(), f.position.x, f.end.x) - f.end.y


func test_walk_and_stand_on_it_before_it_moves() -> void:
	var b := _block("Hill", [_hill(400)], [])
	var s := await _stage([b])
	var p := s.player
	hold_dir(1)
	var air := 0
	for i in 400:
		await get_tree().physics_frame
		air += 0 if p.is_on_floor() else 1
		if p.global_position.x > 700.0:
			break
	hold_dir(0)
	eq(air, 0, "over the hill and down again, always on the ground")
	near(p.global_position.y, 480.0, 0.2, "on the floor behind it")
	check(p.is_active(), "unhurt")


## S4: a hill slides sideways under him: he is lifted, its top passes, he goes down its back; his x stays.
func test_a_hill_passes_under_him() -> void:
	for speed: float in [300.0, 480.0]:
		for start: float in [700.0, 480.0]:       # in its way on the floor, or standing on its top
			var b := _block("Hill", [_hill(400)], [{"to": Vector2(480, 0), "speed": speed}] as Array[Dictionary], {"carry_x": false})
			var s := await _stage([b], Vector2(start, 480.0 if start > 600.0 else 380.0))
			var p := s.player
			await until(func() -> bool: return p.is_on_floor(), 60)
			await frames(5)
			var x := p.global_position.x
			var high := p.global_position.y
			b.fire()
			var worst := 0.0
			var over := 0.0
			for i in 130:
				await get_tree().physics_frame
				high = minf(high, p.global_position.y)
				worst = maxf(worst, absf(p.global_position.x - x))
				if not is_nan(_gap(b, p)):
					over = maxf(over, -_gap(b, p))
			var what := "%d pt/s, from x %d" % [int(speed), int(start)]
			check(p.is_active(), what + ": it does not kill")
			near(worst, 0.0, 0.1, what + ": his x stays")
			near(high, 400.0, 1.0, what + ": lifted to its top")
			check(over < 0.2, what + ": never inside it", over)
			near(p.global_position.y, 480.0, 0.3, what + ": down on the floor again")
			s.queue_free()
			await frames(2)


## S2: a mountain comes apart in two halves; whoever stands on one goes along, also down.
func test_carried_along_exactly() -> void:
	var left := _block("Left", [_hill(500, 300)], [{"to": Vector2(-240, 0), "speed": 96.0}, {"to": Vector2(-240, 200), "speed": 169.0}] as Array[Dictionary])
	var right := _block("Right", [_hill(500, 300)], [{"to": Vector2(240, 0), "speed": 96.0}] as Array[Dictionary])
	var s := await _stage([left, right], Vector2(560, 380))
	var p := s.player
	await until(func() -> bool: return p.is_on_floor(), 60)
	await frames(5)
	var x := p.global_position.x
	var y := p.global_position.y
	left.fire()
	right.fire()
	await seconds(1.0)
	near(p.global_position.x - x, left.offset.x, 0.3, "sideways with the half he stands on")
	near(p.global_position.y, y, 0.3, "at the same height")
	near(left.offset.x, -96.0, 2.0, "it has moved 96 pt")
	await until(func() -> bool: return left.offset.y > 40.0, 200)
	near(_gap(left, p), 0.0, 0.5, "and down with it")
	near(p.global_position.x - x, -240.0, 0.5, "nothing lost on the way")
	await seconds(2.0)
	near(p.global_position.y, 480.0, 0.3, "it is gone: he stands on the floor")
	check(p.is_active(), "unhurt")


## S4: a hill grows: height and feet 150 pt/s, 1.75 s. He is lifted by the face that rises under him and can walk on it meanwhile.
func test_a_hill_grows() -> void:
	var g := 262.5
	var b := _block("Hill", [_hill(500)], [{"polys": [_hill(500 - g, 160 + 2 * g)], "time": 1.75}, {"wait": 0.2, "polys": [_hill(500)], "speed": 600.0}] as Array[Dictionary])
	var s := await _stage([b], Vector2(520, 440))
	var p := s.player
	await until(func() -> bool: return p.is_on_floor(), 60)
	await frames(5)
	var x := p.global_position.x
	b.fire()
	var worst := 0.0
	for i in 60:
		await get_tree().physics_frame
		worst = maxf(worst, absf(_gap(b, p)))
	near(b.current_rect().size.y, 80.0 + 150.0, 3.0, "150 pt/s in height")
	near(worst, 0.0, 0.6, "he stays on its face")
	near(p.global_position.x, x, 0.1, "lifted straight up")
	hold_dir(1)
	await seconds(0.6)
	release_all()
	check(p.is_active() and p.global_position.x > x + 60.0, "he walks on it while it grows", p.global_position.x - x)
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 300)
	near(b.current_rect().size.y, 80.0, 0.1, "the second shape: small again")
	check(p.is_active(), "unhurt")
	b.reset()
	eq(b.polys_now, b.polys, "a reset puts the shape back")


## S3, S5: a ceiling with slanted faces comes down.
func _ceiling() -> Array[PackedVector2Array]:
	# three teeth of 45° under a flat slab, one piece each
	var out: Array[PackedVector2Array] = []
	for i in 3:
		var x := 400.0 + i * 160.0
		out.append(PackedVector2Array([Vector2(x, -200), Vector2(x + 160, -200), Vector2(x + 160, 240), Vector2(x + 80, 320), Vector2(x, 240)]))
	return out


func test_a_ceiling_crushes_with_its_slanted_faces() -> void:
	for x: float in [440.0, 480.0, 560.0]:        # under a face, under a point, in the notch between two
		for crush: bool in [true, false]:
			var b := _block("Roof", _ceiling(), [{"to": Vector2(0, 230), "speed": 300.0}] as Array[Dictionary], {"crush": crush})
			var s := await _stage([b], Vector2(x, 480))
			var p := s.player
			b.fire()
			var died := await until(func() -> bool: return not p.is_active(), 60)
			if crush:
				check(died >= 0, "x %d: crushed" % int(x))
				eq(b.crushed_count, 1, "by the block")
				check(b.offset.y < 230.0, "as soon as there is no room left", b.offset.y)
			else:
				check(died < 0, "x %d: crush off: he lives" % int(x))
			s.queue_free()
			await frames(2)
	# a Nib in the air is pushed down first
	var b2 := _block("Roof", _ceiling(), [{"to": Vector2(0, 60), "speed": 300.0}] as Array[Dictionary])
	var s2 := await _stage([b2], Vector2(440, 480))
	b2.fire()
	press("jump")
	await seconds(1.0)
	release("jump")
	check(s2.player.is_active(), "room enough: a jump against the face that comes down does not kill")
	near(s2.player.global_position.y, 480.0, 0.2, "he is back on the floor")


## One block with a roof piece over a hill: he stands on the hill under the roof, goes along, and is set on the hill, not thrown past the other piece.
func test_a_roof_and_a_hill_in_one_block() -> void:
	var both: Array[PackedVector2Array] = [PackedVector2Array([Vector2(500, 100), Vector2(800, 100), Vector2(800, 250), Vector2(500, 250)]), _hill(500, 300)]
	var b := _block("Both", both, [{"to": Vector2(120, 0), "speed": 96.0}] as Array[Dictionary])
	var s := await _stage([b], Vector2(560, 380))
	var p := s.player
	await until(func() -> bool: return p.is_on_floor(), 60)
	await frames(5)
	var at := p.global_position
	b.fire()
	await seconds(1.0)
	near(p.global_position.x - at.x, b.offset.x, 0.3, "carried by the hill under the roof")
	near(p.global_position.y, at.y, 0.3, "at the same height")
	await until(func() -> bool: return b.state == TrapBase.State.AFTER, 60)
	p.global_position = at + b.offset + Vector2(0, 3)
	b._press_polys(p, Vector2.ZERO, false)
	near(p.global_position.y, at.y, 0.3, "a little inside the hill: up onto it")


func test_lifted_into_a_ceiling() -> void:
	var b := _block("Hill", [_hill(500)], [{"polys": [_hill(300, 560)], "time": 1.0}] as Array[Dictionary])
	var s := await _stage([b], Vector2(560, 380), [Rect2(0, 480, 1296, 240), Rect2(0, 0, 1296, 300)] as Array[Rect2])
	await until(func() -> bool: return s.player.is_on_floor(), 60)
	b.fire()
	check(await until(func() -> bool: return not s.player.is_active(), 90) >= 0, "a growing hill crushes him against the roof")


## ---- teeth ----------------------------------------------------------------------------------------------------------------------

func _teeth(tname: String, a: Vector2, b: Vector2, kw := {}) -> HiddenSpikes:
	var h := HiddenSpikes.new()
	h.name = tname
	h.trap_id = StringName(tname)
	h.slant = PackedVector2Array([a, b])
	h.up_at_start = true
	h.visual_hazard = true
	for k: String in kw:
		h.set(k, kw[k])
	return h


func test_teeth_on_slanted_faces() -> void:
	# on the ground: walking up into them kills, before them he is safe
	var ramp := PackedVector2Array([Vector2(300, 480), Vector2(480, 300), Vector2(480, 720), Vector2(300, 720)])
	var row := _teeth("Row", Vector2(400, 380), Vector2(470, 310))
	var s := await _stage([row], Vector2(200, 480), [Rect2(0, 480, 300, 240), Rect2(480, 300, 816, 420)] as Array[Rect2], [ramp])
	eq(row.count, 4, "as many teeth as fit on 99 pt")
	var top := row.frame.transform * Vector2(0, -12)
	near(absf((top - Vector2(400, 380)).dot(Vector2(1, -1).normalized())), 0.0, 0.01, "square to the face")
	check(top.y < 380.0 and top.x < 400.0, "pointing out of the ground", top)
	hold_dir(1)
	var died := await until(func() -> bool: return not s.player.is_active(), 200)
	check(died >= 0 and s.player.global_position.x > 365.0 and s.player.global_position.x < 400.0, "he dies at their foot, not before", s.player.global_position)
	release_all()
	s.queue_free()
	await frames(2)
	# on a ceiling block, along with it
	var roof := _block("Roof", _ceiling(), [{"to": Vector2(0, 200), "speed": 300.0}] as Array[Dictionary])
	var under := _teeth("Under", Vector2(400, 240), Vector2(480, 320), {"ceiling": true, "rides_on": NodePath("../Roof")})
	var s2 := await _stage([roof, under], Vector2(440, 480))
	var tip := under.frame.global_transform * Vector2(40, -12)
	check(tip.y > 240.0 + tip.x - 400.0 + 12.0, "hanging teeth point down and out of the face", tip)
	check(under.is_raised(), "out from the start")
	await frames(20)
	check(s2.player.is_active(), "harmless up there")
	roof.fire()
	died = await until(func() -> bool: return not s2.player.is_active(), 60)
	near((under.frame.global_transform * Vector2(40, -12)).y - tip.y, roof.offset.y, 0.01, "they come down with it")
	check(died >= 0 and roof.crushed_count == 0, "and kill before the face does", roof.offset)


func test_hidden_teeth_in_a_slope() -> void:
	var ramp := PackedVector2Array([Vector2(300, 480), Vector2(480, 300), Vector2(480, 720), Vector2(300, 720)])
	var row := _teeth("Row", Vector2(340, 440), Vector2(440, 340), {"up_at_start": false, "up_time": -1.0})
	var s := await _stage([row], Vector2(390, 340), [Rect2(0, 480, 300, 240), Rect2(480, 300, 816, 420)] as Array[Rect2], [ramp])
	await until(func() -> bool: return s.player.is_on_floor(), 60)
	await frames(30)
	check(s.player.is_active(), "he stands over the hidden row unhurt")
	for i in row.holder.get_child_count():
		var sp := row.holder.get_child(i) as Sprite2D
		for c: Vector2 in [Vector2(0, 0), Vector2(8, 0), Vector2(0, 4), Vector2(8, 4)]:
			if not Geometry2D.is_point_in_polygon(sp.global_transform * c, ramp):
				check(false, "tooth %d is all inside the ground" % i, sp.global_transform * c)
	row.fire()
	check(await until(func() -> bool: return not s.player.is_active(), 20) >= 0, "out: they kill")


## ---- look -----------------------------------------------------------------------------------------------------------------------

func _picture(s: Stage, pieces: Array, merged: bool) -> Image:
	var img := Image.create(1296, 760, false, Image.FORMAT_RGBA8)
	img.fill(SunsetMint.SKY)
	var t := s.get_node("Terrain") as RectTerrain
	var rec := DrawRecorder.new()
	if merged:
		var m := RectTerrain.new()
		m.world_size = t.world_size
		m.solids = t.solids
		m.slopes = t.slopes.duplicate()
		for b: MovingBlock in pieces:
			m.slopes.append_array(b.current_polys())
		m.paint_sunset(rec)
		m.free()
	else:
		t.paint_sunset(rec)
		for b: MovingBlock in pieces:
			rec.offset = b._vis.global_position
			b._vis.paint(rec)
	rec.paint(img)
	return img


func _differ(a: Image, b: Image) -> int:
	if a.get_data() == b.get_data():
		return 0
	var n := 0
	for y in a.get_height():
		for x in a.get_width():
			n += 0 if a.get_pixel(x, y) == b.get_pixel(x, y) else 1
	return n


func _save(img: Image, tag: String) -> void:
	var dir := ProjectSettings.globalize_path("res://tests/output/slopes")
	DirAccess.make_dir_recursive_absolute(dir)
	img.save_png(dir + "/%s.png" % tag)


## At rest the picture is the one of plain ground of that shape, pixel for pixel; on the way there is no line where it touches the ground.
func test_one_mass_with_the_ground() -> void:
	var roof := _block("Roof", _ceiling(), [{"to": Vector2(0, 100), "speed": 300.0}] as Array[Dictionary])
	var hill := _block("Hill", [_hill(300)], [{"to": Vector2(150, 0), "speed": 300.0}, {"to": Vector2(150, 90), "speed": 300.0}] as Array[Dictionary])
	var half := _block("Half", [_hill(700, 200)], [{"to": Vector2(60, 0), "speed": 300.0}] as Array[Dictionary])
	var slab := [Rect2(0, 480, 1296, 240), Rect2(0, 0, 400, 240), Rect2(880, 0, 416, 240), Rect2(400, 0, 480, 40)] as Array[Rect2]
	var fixed := [_hill(960), PackedVector2Array([Vector2(800, 480), Vector2(860, 420), Vector2(920, 480)])] as Array[PackedVector2Array]
	var s := await _stage([roof, hill, half], Vector2(120, 480), slab, fixed)
	var all := [roof, hill, half]
	var a := _picture(s, all, false)
	var b := _picture(s, all, true)
	_save(a, "moving_rest")
	if not eq(_differ(a, b), 0, "at rest: pixel for pixel like plain ground"):
		_save(b, "moving_rest_merged")
	for m: MovingBlock in all:
		m.fire()
	await frames(9)
	a = _picture(s, all, false)
	_save(a, "moving_way")
	var lines := 0                      # inside the mass no mint and no dark row: the foot of the hill on the floor
	var f := hill.current_rect()
	for x in range(int(f.position.x) + 24, int(f.end.x) - 24):
		for y in range(476, 500):
			lines += 1 if a.get_pixel(x, y).is_equal_approx(SunsetMint.SURFACE) or a.get_pixel(x, y).is_equal_approx(SunsetMint.EDGE) else 0
	eq(lines, 0, "a hill that slides over the floor has no line at its foot")
	await seconds(1.0)
	a = _picture(s, [hill], false)
	b = _picture(s, [], false)
	eq(_differ(a, b), 0, "sunk into the floor: nothing of it is left to see")
	s.reset_stage()
	await frames(3)
	eq(_differ(_picture(s, all, false), _picture(s, all, true)), 0, "after a reset it is as at the start")


## ---- validator, builder -----------------------------------------------------------------------------------------------------------

func test_validator_knows_them() -> void:
	var b := _block("Hill", [_hill(500, 300)], [{"to": Vector2(200, 0), "speed": 300.0}] as Array[Dictionary])
	var s := await _stage([b], Vector2(120, 480), [Rect2(0, 480, 1296, 240), Rect2(960, 340, 336, 140)] as Array[Rect2])
	var g := StageGeometry.from_stage(s)
	eq(g.block_polys.size(), 1, "the polygons of the block")
	check(g.supported(Vector2(600, g.slope_feet(600.0))), "ground on its face")
	check(g.reachable(Vector2(120, 480), Vector2(1100, 340), Stage.BASELINE_TUNING), "over the hill, where it goes, up to a ledge out of reach from the floor")
	b.polys = [] as Array[PackedVector2Array]
	check(not StageGeometry.from_stage(s).reachable(Vector2(120, 480), Vector2(1100, 340), Stage.BASELINE_TUNING), "not without it")


func test_builder_writes_them() -> void:
	var code := "import sys; sys.path.insert(0, '%s'); import build_batch01 as b; h=[(0, 480), (80, 400), (160, 480)]; " % ProjectSettings.globalize_path("res://tools/levels") \
		+ "st={'spawn': b.v(0, 0), 'solids': [b.r(0, 480, 9, 9)], 'nodes': [('trap', 'Hill', {'script': 'moving_block', 'polys': [h], 'steps': [{'polys': [h], 'time': 1}]}), ('trap', 'T', {'script': 'hidden_spikes', 'slant': [(0, 480), (80, 400)]})]}; " \
		+ "print(b.slope_errors(st)); print('|'.join(x.replace(chr(10), ' ') for x in b.build_scene(99, 1, st)[1].split('[node') ))"
	var out := []
	OS.execute("python3", ["-B", "-c", code], out, true)
	var text := String(out[0])
	check(text.begins_with("[]"), "nothing to complain about", text.left(200))
	check("polys = Array[PackedVector2Array]([PackedVector2Array(0, 480, 80, 400, 160, 480)])" in text, "the block's polygons")
	check("\"polys\": Array[PackedVector2Array]([PackedVector2Array(0, 480, 80, 400, 160, 480)])" in text, "a step's polygons")
	check("slant = PackedVector2Array(0, 480, 80, 400)" in text, "a slanted row")
