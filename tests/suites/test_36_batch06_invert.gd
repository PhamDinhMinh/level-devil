extends TestSuite
## Batch 06 pieces of reference L26 (docs/research/batch06_l26_measured.md): the room that is shown upside down
## (Stage.view_flipped), groups of teeth that hide, pop out and move (SpikeRunner.count / start_hidden / "out"), a saw move
## relative to where the saw is ("by") and a square that stops working after n uses (Teleporter.uses_max).

const FLOOR: Array[Rect2] = [Rect2(0, 576, 1296, 144)]


func after_each() -> void:
	release_all()


func _stage(nodes: Array, flipped := false, spawn := Vector2(600, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	s.view_flipped = flipped
	var t := RectTerrain.new()
	t.solids = FLOOR
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(12)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


## Where a room point is on the screen, 0 = top edge of the room's picture, 1 = bottom edge.
func _screen_share(s: Stage, room_y: float) -> float:
	s.camera.force_update_scroll()
	var tf := s.get_viewport().get_canvas_transform()
	var top := (tf * Vector2(648, 0)).y
	var bottom := (tf * Vector2(648, 720)).y
	var y := (tf * Vector2(648, room_y)).y
	return (y - minf(top, bottom)) / absf(bottom - top)


func test_flipped_room_is_only_shown_upside_down() -> void:
	var a := await _stage([])
	near(_screen_share(a, 576.0), 0.8, 0.001, "an ordinary room: the floor is low on the screen")
	press("jump")
	await frames(10)
	var rise := 576.0 - a.player.global_position.y
	await _free(a)
	var b := await _stage([], true)
	near(_screen_share(b, 576.0), 0.2, 0.001, "shown upside down: the same floor is high on the screen")
	near(absf(b.camera.zoom.y), b.camera.zoom.x, 0.0001, "not stretched")
	eq(b.player.grav_sign, 1, "the room's gravity is the ordinary one")
	press("jump")
	await frames(10)
	near(576.0 - b.player.global_position.y, rise, 0.01, "and so is the jump")
	check(_screen_share(b, b.player.global_position.y) > 0.2, "which goes down the screen")
	await _free(b)


func test_flipped_room_keeps_hills_upright_and_pieces_falling() -> void:
	var s := await _stage([], true)
	var hills := s.get_node("Hills") as Node2D
	eq(signf(hills.get_global_transform().y.y), -1.0, "the hills are turned against the room: upright on the screen")
	near(hills.to_global(Vector2(0, 576)).y, 720.0 - 576.0, 0.01, "at their usual height")
	s.player.die(&"test")
	await frames(8)
	var burst: DeathBurst = null
	for c in s.get_children():
		if c is DeathBurst:
			burst = c
	check(burst != null and burst.fall < 0.0, "the pieces fall down the screen (up in the room)")
	await frames(60)
	await _free(s)


func test_flipped_room_checks_the_door_against_the_mirrored_hud() -> void:
	var v := LevelValidator.new()
	v._ref_hud = true
	var pause := Rect2(LevelValidator.REF_HUD_RECTS[0].position + Vector2(10, 10), Vector2(20, 20))
	var seen_from_room := Rect2(pause.position.x, 720.0 - pause.end.y, 20, 20)
	check(v._under_hud(pause) and not v._under_hud(seen_from_room), "ordinary room: the HUD is at the room's top")
	v._hud_flipped = true
	check(not v._under_hud(pause) and v._under_hud(seen_from_room), "shown upside down: it covers the room's bottom")


func _row(steps: Array[Dictionary]) -> SpikeRunner:
	var r := SpikeRunner.new()
	r.name = "Row"
	r.start = Vector2(300, 570)
	r.count = 2
	r.start_hidden = true
	r.behind_terrain = true
	r.steps = steps
	return r


func test_hidden_row_is_harmless_until_it_comes_out() -> void:
	var r := _row([{"out": true, "time": 0.05}, {"wait": 0.3, "to": Vector2(400, 570), "speed": 300.0}, {"out": false, "time": 0.05}])
	var s := await _stage([r])
	check(not r._teeth.visible and not r.hazard.active, "hidden: nothing to see, nothing to touch")
	eq(r._teeth.get_child_count(), 2, "two teeth")
	eq(r.holder.z_index, 0, "behind the terrain")
	r.fire()
	await frames(6)
	check(r._teeth.visible and r.hazard.active, "out")
	near(r._teeth.position.y, 0.0, 0.01, "all the way")
	await frames(45)
	near(r.holder.position.x, 400.0, 0.5, "it has moved")
	check(not r._teeth.visible and not r.hazard.active, "and is gone again")
	r.reset()
	check(not r.hazard.active and r.holder.position == Vector2(300, 570), "a new life starts with it hidden at home")
	await _free(s)


func test_row_hazard_covers_both_teeth_and_kills() -> void:
	var r := _row([{"out": true, "time": 0.05}])
	var s := await _stage([r], false, Vector2(600, 576))
	var left := INF
	var right := -INF
	for q in [r.hazard.rect] + r.hazard.extra:
		left = minf(left, q.position.x)
		right = maxf(right, q.end.x)
	near(left + right, 0.0, 0.01, "the hazard is centred on the row")
	check(right - left > 36.0 and right - left <= 48.0, "and as wide as two teeth", right - left)
	r.fire()
	await frames(8)
	s.player.global_position = Vector2(300, 576)
	await frames(4)
	eq(s.deaths, 1, "standing in it kills")
	await _free(s)


func test_saw_moves_by_a_distance_from_where_it_is() -> void:
	var w := SawBlade.new()
	w.name = "Saw"
	w.center = Vector2(200, 300)
	w.radius = 24.0
	w.patrol_a = Vector2(150, 300)
	w.patrol_b = Vector2(450, 300)
	w.patrol_speed = 240.0
	w.steps = [{"by": Vector2(120, 0), "speed": 300.0}]
	var s := await _stage([w])
	await frames(20)
	var x := w.pos.x
	w.fire()
	await frames(40)
	near(w.pos.x, x + 120.0, 0.5, "it ends 120 pt from where it was when it fired")
	await _free(s)


func test_square_stops_working_after_its_uses() -> void:
	var tp := Teleporter.new()
	tp.name = "Square"
	tp.tile_rect = Rect2(200, 560, 36, 16)
	tp.exit_points = [Vector2(600, 576), Vector2(700, 576)]
	tp.travel_time = 0.1
	tp.uses_max = 2
	var s := await _stage([tp])
	for want in [600.0, 700.0]:
		s.player.global_position = Vector2(218, 576)
		await frames(30)
		near(s.player.global_position.x, want, 1.0, "a use")
	s.player.global_position = Vector2(218, 576)
	await frames(30)
	near(s.player.global_position.x, 218.0, 1.0, "the third time nothing happens")
	eq(tp.use_count, 2, "and it is not a use")
	check(tp.tile.visible, "but it looks as before")
	tp.reset()
	s.player.global_position = Vector2(400, 576)
	await frames(5)
	s.player.global_position = Vector2(218, 576)
	await frames(30)
	near(s.player.global_position.x, 600.0, 1.0, "a new life starts from the first use")
	await _free(s)


func test_level_026_is_shown_upside_down_and_002_is_not() -> void:
	for k in range(1, 6):
		var st := (load("res://scenes/stages/l026/s%02d.tscn" % k) as PackedScene).instantiate() as Stage
		check(st.view_flipped, "026·%d is shown upside down" % k)
		st.free()
	for lv in range(1, 26):
		for k in range(1, 6):
			var st := (load("res://scenes/stages/l%03d/s%02d.tscn" % [lv, k]) as PackedScene).instantiate() as Stage
			check(not st.view_flipped, "%03d·%d is not" % [lv, k])
			st.free()


func test_fake_square_and_real_square_of_026_5() -> void:
	var s := (load("res://scenes/stages/l026/s05.tscn") as PackedScene).instantiate() as Stage
	var sq := s.get_node("Square") as Teleporter
	var up := s.get_node("SquareUp") as Teleporter
	eq(sq.uses_max, 2, "the travelling square works twice")
	check(sq.exit_points.size() == 2, "with one exit per use")
	check(sq.block_look and up.block_look, "both squares have the one look")
	s.free()
