extends TestSuite
## Batch 09 (reference L37): ground with a sloping top (RectTerrain.slopes). Walk up and down, stand, jump, joints with level ground,
## speed, look (also of a hidden piece beside it), route estimate and bot, stage builder.

const A := Vector2(300, 480)          ## Foot and head of the test ramp (17°, as in stage 1 of the reference).
const B := Vector2(888, 300)
const FLAT: Array[Rect2] = [Rect2(0, 480, 300, 240), Rect2(888, 300, 408, 420)]


func after_each() -> void:
	release_all()
	Game.art_style = &"bright_hills"
	await super()


func _ramp(a := A, b := B, bottom := 720.0) -> PackedVector2Array:
	return PackedVector2Array([a, b, Vector2(b.x, bottom), Vector2(a.x, bottom)])


func _stage(solids: Array[Rect2], slopes: Array[PackedVector2Array], spawn := Vector2(120, 480), nodes: Array = []) -> Stage:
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
	await frames(10)
	return s


## Walks from where Nib is until his feet cross x; what every frame looked like.
func _walk(p: Player, x: float) -> Dictionary:
	var dir := 1 if x > p.global_position.x else -1
	hold_dir(dir)
	await frames(8)
	var out := {"air": 0, "wall": 0, "dx": [], "ys": [], "xs": []}
	var last := p.global_position
	for i in 600:
		await get_tree().physics_frame
		var at := p.global_position
		out.dx.append((at.x - last.x) * dir)
		out.air += 0 if p.is_on_floor() else 1
		out.wall += 1 if p.is_on_wall() else 0
		out.xs.append(at.x)
		out.ys.append(at.y)
		last = at
		if (at.x - x) * dir >= 0.0:
			break
	hold_dir(0)
	return out


## Never off the ground, never stopped; `share` × the run speed across the screen on the slope a–b, full speed on the level, nothing outside the two
## at the joints.
func _walk_ok(w: Dictionary, p: Player, a: Vector2, b: Vector2, share: float, what: String) -> void:
	eq(w.air, 0, what + ": never off the ground")
	eq(w.wall, 0, what + ": never stopped by a side")
	var step := p.tuning.run_speed / 60.0
	var on := step * share
	var worst := 0.0
	for i in w.xs.size():
		if w.xs[i] > a.x + 24.0 and w.xs[i] < b.x - 24.0:
			worst = maxf(worst, absf(w.dx[i] - on))
	near(worst, 0.0, 0.06, what + ": %.0f pt/s across the screen on the slope, every frame" % (on * 60.0))
	check(w.dx.min() >= on - 0.35 and w.dx.max() <= step + 0.25, what + ": no catch and no jerk at the joints", [w.dx.min(), w.dx.max(), on, step])


func _turns_back(ys: Array, sign_: float) -> int:
	var n := 0
	for i in range(1, ys.size()):
		n += 1 if (ys[i] - ys[i - 1]) * sign_ > 0.05 else 0
	return n


func test_walk_up_and_down() -> void:
	for b: Vector2 in [B, Vector2(480, 300)]:          # 17° and the steepest, 45°
		var deg := "%d°" % roundi(rad_to_deg((b - A).angle()) * -1.0)
		var s := await _stage([Rect2(0, 480, 300, 240), Rect2(b.x, 300, 1296 - b.x, 420)], [_ramp(A, b)])
		var p := s.player
		var up := await _walk(p, b.x + 120.0)
		_walk_ok(up, p, A, b, 1.0 if b == B else 0.64, deg + " up")
		# the last frame on the slope carries his corner up to 2 pt past the edge of the plateau, the next one puts him on it
		check(_turns_back(up.ys, 1.0) <= 1 and up.ys.min() > 297.0, deg + " up: he never sinks back", up.ys.min())
		near(p.global_position.y, 300.0, 0.2, deg + ": on the plateau")
		await frames(20)
		var down := await _walk(p, 150.0)
		_walk_ok(down, p, A, b, 1.0 if b == B else 0.71, deg + " down")
		eq(_turns_back(down.ys, -1.0), 0, deg + " down: he never hops")
		near(p.global_position.y, 480.0, 0.2, deg + ": back on the floor")
		s.queue_free()
		await frames(2)
	# the mirrored ramp, a thin wedge on a floor that runs on under it
	var m := await _stage([Rect2(0, 480, 1296, 240)], [PackedVector2Array([Vector2(300, 300), Vector2(888, 480), Vector2(300, 480)])], Vector2(1100, 480))
	var w := await _walk(m.player, 330.0)
	eq(w.air + w.wall, 0, "wedge, to the left: neither off the ground nor stopped")
	eq(_turns_back(w.ys, 1.0), 0, "wedge: he never sinks back")
	check(m.player.global_position.y < 320.0, "up on the wedge", m.player.global_position)


func test_over_a_mountain() -> void:
	# reference L37 stage 3: 45° up, a short summit, 45° down
	var up_ := _ramp(Vector2(192, 576), Vector2(576, 192))
	var down_ := _ramp(Vector2(720, 192), Vector2(1104, 576))
	var s := await _stage([Rect2(0, 576, 192, 144), Rect2(576, 192, 144, 528), Rect2(1104, 576, 192, 144)], [up_, down_], Vector2(100, 576))
	var p := s.player
	var w := await _walk(p, 1200.0)
	eq(w.air + w.wall, 0, "over the mountain without a hop or a stop")
	near(p.global_position.y, 576.0, 0.2, "down on the other side")
	await frames(20)
	w = await _walk(p, 100.0)
	eq(w.air + w.wall, 0, "and back")


func test_he_stands_still_on_it() -> void:
	for b: Vector2 in [B, Vector2(480, 300)]:
		var mid := (A + b) / 2.0
		var s := await _stage([Rect2(0, 480, 300, 240), Rect2(b.x, 300, 1296 - b.x, 420)], [_ramp(A, b)], mid - Vector2(0, 60))
		var p := s.player
		check(await until(func() -> bool: return p.is_on_floor(), 60) >= 0, "he lands on the slope")
		await frames(2)
		var at := p.global_position
		var off := 0.0
		var air := 0
		for i in 180:
			await get_tree().physics_frame
			off = maxf(off, at.distance_to(p.global_position))
			air += 0 if p.is_on_floor() else 1
		near(off, 0.0, 0.05, "three seconds on the slope: no slide, no jitter")
		eq(air, 0, "always on the ground")
		near(p.velocity.length(), 0.0, 0.01, "at rest")
		near(at.x, mid.x, 0.5, "the landing did not push him")
		await _walk(p, mid.x + 40.0)
		await frames(12)
		at = p.global_position
		await frames(60)
		near(at.distance_to(p.global_position), 0.0, 0.05, "and after a walk")
		s.queue_free()
		await frames(2)


func _jump_height(p: Player) -> Array:
	var y0 := p.global_position.y
	var best := y0
	press("jump")
	var n := 0
	for i in 90:
		await get_tree().physics_frame
		best = minf(best, p.global_position.y)
		n += 1
		if i == 30:
			release("jump")
		if i > 5 and p.is_on_floor():
			break
	release("jump")
	return [y0 - best, n]


func test_jump_and_coyote() -> void:
	var s := await _stage(FLAT, [_ramp()])
	var p := s.player
	var flat := await _jump_height(p)
	await frames(10)
	await _walk(p, 600.0)
	await frames(15)
	check(p.is_on_floor(), "standing on the slope")
	var x := p.global_position.x
	var on := await _jump_height(p)
	near(on[0], flat[0], 0.6, "a jump from the slope is as high as from the floor")
	near(on[1], flat[1], 1.0, "and as long")
	await frames(5)
	near(p.global_position.x, x, 1.0, "he comes down where he stood")
	# a running jump
	hold_dir(1)
	await frames(10)
	press("jump")
	await frames(3)
	check(not p.is_on_floor(), "a running jump leaves the slope")
	near(p.velocity.x, p.tuning.run_speed, 0.5, "full speed in the air")
	release("jump")
	release_all()
	s.queue_free()
	await frames(2)
	# coyote: off the open upper end of a slope
	var e := await _stage([Rect2(0, 480, 300, 240)], [_ramp()], Vector2(120, 480))
	var q := e.player
	hold_dir(1)
	check(await until(func() -> bool: return q.global_position.x > 500.0 and not q.is_on_floor(), 400) >= 0, "over the edge")
	press("jump")
	await frames(2)
	check(q.velocity.y < -300.0, "a jump one frame after the edge still counts", q.velocity)


func test_the_speeds_are_two_settings() -> void:
	var tn := Stage.BASELINE_TUNING.duplicate() as PlayerTuning
	near(tn.slope_share(17.1, true) * tn.run_speed, 243.0, 2.0, "17° up, as measured")
	near(tn.slope_share(45.0, true) * tn.run_speed, 156.0, 2.0, "45° up, as measured")
	near(tn.slope_share(45.0, false) * tn.run_speed, 172.0, 2.0, "45° down, as measured")
	tn.slope_up_speed = 0.4
	tn.slope_down_speed = 0.6
	tn.slope_free_deg = 0.0
	var b := Vector2(300.0 + 200.0 / tan(PI / 8.0), 280)       # 22.5°: half way to 45°
	var s := await _stage([Rect2(0, 480, 300, 240), Rect2(b.x, 280, 1296 - b.x, 440)], [_ramp(A, b)])
	var p := s.player
	p.tuning = tn
	await _walk(p, 450.0)
	var w := await _walk(p, 700.0)
	near(w.dx[-1], tn.run_speed / 60.0 * 0.7, 0.05, "up")
	w = await _walk(p, 500.0)
	near(w.dx[-1], tn.run_speed / 60.0 * 0.8, 0.05, "down")
	w = await _walk(p, 1100.0)
	near(w.dx[-1], tn.run_speed / 60.0, 0.05, "full speed on the plateau")


## ---- look ---------------------------------------------------------------------------------------------------------------------

func _picture(t: RectTerrain, pieces: Array = []) -> Image:
	var img := Image.create(1296, 760, false, Image.FORMAT_RGBA8)
	img.fill(SunsetMint.SKY)
	var rec := DrawRecorder.new()
	t.paint_sunset(rec)
	for v: BlockVisual in pieces:
		rec.offset = v.global_position
		v.paint(rec)
	rec.paint(img)
	return img


func _save(img: Image, tag: String) -> void:
	var dir := ProjectSettings.globalize_path("res://tests/output/slopes")
	DirAccess.make_dir_recursive_absolute(dir)
	img.save_png(dir + "/%s.png" % tag)


func _is(img: Image, x: int, y: int, c: Color) -> bool:
	return img.get_pixel(x, y).to_html(false) == c.to_html(false)


## Rows of the first ground from the sky down in column x: [y of the first row, mint rows, dark rows].
func _column(img: Image, x: int) -> Array:
	var y := 0
	while y < 759 and _is(img, x, y, SunsetMint.SKY):
		y += 1
	var top := y
	while _is(img, x, y, SunsetMint.SURFACE):
		y += 1
	var mint := y - top
	while _is(img, x, y, SunsetMint.EDGE):
		y += 1
	return [top, mint, y - top - mint]


func test_the_top_follows_the_slope() -> void:
	var s := await _stage(FLAT, [_ramp()])
	var img := _picture(s.get_node("Terrain"))
	_save(img, "ramp")
	var last := 480
	for x in range(60, 1240):
		var c := _column(img, x)
		var want := 480.0 if x < 300 else (300.0 if x >= 888 else RectTerrain.edge_y(A, B, x + 0.5))
		# 9 mint and 3 dark rows; under a notch 15 and none; ± 1 where the line crosses a pixel
		var rows: bool = (c[1] >= 8 and c[1] <= 10 and c[2] >= 2 and c[2] <= 4) or (c[1] >= 14 and c[1] <= 16 and c[2] == 0)
		if absf(c[0] - want) > 1.0 or not rows or absi(c[0] - last) > 1:
			check(false, "column %d: top, mint, dark" % x, [c, want])
			break
		last = c[0]
	eq(last, 300, "every column from the floor to the plateau has its mint top and dark row")
	# no line where the bodies meet: under the tops only body and dots
	var seam := 0
	for x: int in [298, 299, 300, 301, 886, 887, 888, 889]:
		for y in range(_column(img, x)[0] + 20, 700):
			seam += 1 if _is(img, x, y, SunsetMint.EDGE) or _is(img, x, y, SunsetMint.SURFACE) or _is(img, x, y, SunsetMint.SKY) else 0
	eq(seam, 0, "no seam and no line between slope and rects")


func test_a_wedge_on_a_floor_has_one_top() -> void:
	var s := await _stage([Rect2(0, 480, 1296, 240)], [PackedVector2Array([A, B, Vector2(888, 480)])])
	var img := _picture(s.get_node("Terrain"))
	_save(img, "wedge")
	for x: int in [200, 299, 301, 310, 340, 600, 880]:
		var c := _column(img, x)
		check(c[1] >= 8 and c[1] <= 16, "column %d has one mint top" % x, c)
		var more := 0
		for y in range(c[0] + 20, 700):
			more += 1 if _is(img, x, y, SunsetMint.SURFACE) or _is(img, x, y, SunsetMint.EDGE) else 0
		eq(more, 0, "column %d: no second line under it" % x)
	eq(_column(img, 900)[0], 480, "past its upright side the floor is open again")


## A piece that waits in the ground is not to be told from it, also where a slope touches it (the rule of suite 27).
func test_hidden_pieces_beside_a_slope() -> void:
	var cases := {"floor piece at the foot": Rect2(204, 480, 96, 240), "floor under the wedge": Rect2(252, 480, 144, 240),
		"piece of the plateau": Rect2(888, 300, 96, 420), "block standing in the slope": Rect2(560, 340, 96, 380)}
	for tag: String in cases:
		var r: Rect2 = cases[tag]
		var rest: Array[Rect2] = []
		for q: Rect2 in [Rect2(0, 480, 1296, 240), Rect2(888, 300, 408, 420)]:
			if q.intersects(r) and is_equal_approx(q.position.y, r.position.y):      # the piece takes the place of that part of the ground
				if r.position.x > q.position.x:
					rest.append(Rect2(q.position, Vector2(r.position.x - q.position.x, q.size.y)))
				rest.append(Rect2(r.end.x, q.position.y, q.end.x - r.end.x, q.size.y))
			else:
				rest.append(q)
		var poly := PackedVector2Array([A, B, Vector2(888, 480)])
		var v := BlockVisual.new()
		v.rect = Rect2(Vector2.ZERO, r.size)
		v.position = r.position
		var s := await _stage(rest, [poly], Vector2(120, 480), [v])
		var actual := _picture(s.get_node("Terrain"), [v])
		var whole := RectTerrain.new()
		whole.world_size = Stage.ROOM
		whole.solids = rest + ([r] as Array[Rect2])
		whole.slopes = [poly]
		var merged := _picture(whole)
		whole.free()
		var n := 0
		for y in 760:
			for x in 1296:
				n += 0 if actual.get_pixel(x, y) == merged.get_pixel(x, y) else 1
		if n > 0:
			_save(actual, "piece_actual")
			_save(merged, "piece_merged")
		eq(n, 0, tag + ": pixel for pixel like plain ground")
		s.queue_free()
		await frames(2)


func test_without_slopes_nothing_changes() -> void:
	var s := await _stage([Rect2(0, 480, 1296, 240)], [])
	check(not s.get_node("Terrain").is_in_group(RectTerrain.SLOPES), "no slope: Player never asks")
	near(s.player.floor_max_angle, deg_to_rad(45.0), 0.001, "and what counts as a floor stays")
	var rec := DrawRecorder.new()
	(s.get_node("Terrain") as RectTerrain).paint_sunset(rec)
	check(rec.ops.all(func(op: Array) -> bool: return op.size() == 2), "rects only")
	var g := StageGeometry.from_stage(s)
	eq(g.slopes.size() + g.slope_steps.size(), 0, "nothing in the validator's picture")


## ---- validator, bot, builder ----------------------------------------------------------------------------------------------------

func _door(at: Vector2) -> ExitDoor:
	var d := ExitDoor.new()
	d.name = "Exit"
	d.position = at
	return d


func test_route_estimate_and_bot() -> void:
	var goal := Vector2(1150, 300)
	var tn := Stage.BASELINE_TUNING
	var bare := await _stage(FLAT, [], Vector2(120, 480), [_door(goal)])
	check(not StageGeometry.from_stage(bare).reachable(bare.spawn_point, goal, tn), "without the slope no way up (180 pt)")
	bare.queue_free()
	await frames(2)
	var s := await _stage(FLAT, [_ramp()], Vector2(120, 480), [_door(goal)])
	var g := StageGeometry.from_stage(s)
	check(g.reachable(s.spawn_point, goal, tn, true), "the slope is a way to the door")
	var rest := g.slope_feet(600.0)
	var ground := RectTerrain.edge_y(A, B, 600)
	check(g.supported(Vector2(600, rest)) and g.supported(Vector2(600, ground)), "a start or a door on the slope has ground")
	check(not g.supported(Vector2(600, rest - 12.0)) and not g.supported(Vector2(600, ground + 20.0)), "above it and in it: none")
	check(not g.blocked(Vector2(600, rest)) and not g.blocked(Vector2(600, ground)), "not stuck there")
	check(g.blocked(Vector2(600, rest + 60.0)), "stuck in the body of it")
	check(g.reachable(Vector2(600, rest), goal, tn), "a route may start on it")
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray(["to 500", "dir 0", "wait 20", "grounded", "hop 30", "to 700", "hop 6", "grounded", "to 1150", "clear"]))
	check(r.ok, "the bot walks, stops, hops and lands on the slope and reaches the door", r)


func test_builder() -> void:
	var code := "import sys; sys.path.insert(0, 'tools/levels'); import build_batch01 as b; print(b.gd([b.ramp(300, 480, 888, 300, 720)])); " \
		+ "print(b.slope_errors({'slopes': [b.ramp(300, 480, 480, 300), b.ramp(300, 480, 888, 300, 480)]})); " \
		+ "print(len(b.slope_errors({'slopes': [b.ramp(0, 480, 100, 300), [(0, 0), (9, 9), (0, 9), (9, 0)]]})))"
	var out := []
	OS.execute("python3", ["-B", "-c", code.replace("'tools/levels'", "'%s'" % ProjectSettings.globalize_path("res://tools/levels"))], out, true)
	var lines := String(out[0]).strip_edges().split("\n")
	if eq(lines.size(), 3, "the builder ran"):
		eq(str_to_var(lines[0]), [_ramp()] as Array[PackedVector2Array], "ramp() → the scene value")
		eq(lines[1], "[]", "a 45° ramp and a wedge are fine")
		eq(lines[2], "2", "too steep, not convex: refused")


## ---- peaks and valleys (reference L37 stage 5: a floor line of five 45° peaks) ----------------------------------------------------

const PEAK_W := 160.0

func _peaks() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for i in 5:
		var x := 200.0 + i * PEAK_W
		out.append(PackedVector2Array([Vector2(x, 480), Vector2(x + PEAK_W / 2.0, 480 - PEAK_W / 2.0), Vector2(x + PEAK_W, 480)]))
	return out


func test_peaks_and_valleys() -> void:
	var s := await _stage([Rect2(0, 480, 1296, 240)], _peaks())
	var p := s.player
	for goal: float in [1150.0, 100.0]:
		var w := await _walk(p, goal)
		var what := "over five peaks to x %d" % int(goal)
		eq(w.air, 0, what + ": he never flies off")
		eq(w.wall, 0, what + ": he never catches")
		check(w.dx.min() > 2.0 and w.dx.max() < 4.2, what + ": no stop and no jerk", [w.dx.min(), w.dx.max()])
		var step := 0.0
		for i in range(1, w.ys.size()):
			step = maxf(step, absf(w.ys[i] - w.ys[i - 1]))
		check(step < 7.0, what + ": no drop longer than the point under his box", step)
		await frames(20)
	# he stops anywhere: in a valley and on a point
	for x: float in [360.0, 440.0]:
		await _walk(p, x)
		await frames(15)
		var at := p.global_position
		await frames(60)
		near(at.distance_to(p.global_position), 0.0, 0.05, "he stands still at x %d" % int(x))


func test_jump_from_a_peak() -> void:
	var s := await _stage([Rect2(0, 480, 1296, 240)], _peaks())
	var p := s.player
	for x: float in [240.0, 280.0, 292.0, 330.0]:         # on the way up, on the point, just over it, on the way down
		p.reset_to(Vector2(120, 480))
		await frames(20)
		hold_dir(1)
		await until(func() -> bool: return p.global_position.x >= x, 300)
		var y0 := p.global_position.y
		check(p.is_on_floor(), "on the ground at x %d" % int(x))
		press("jump")
		var best := y0
		for i in 20:
			await get_tree().physics_frame
			best = minf(best, p.global_position.y)
		release("jump")
		hold_dir(0)
		check(y0 - best > 55.0 and y0 - best < 66.0, "a running jump at x %d rises as always" % int(x), y0 - best)
		await until(func() -> bool: return p.is_on_floor(), 120)
