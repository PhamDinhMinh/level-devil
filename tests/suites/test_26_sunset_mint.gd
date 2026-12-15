extends TestSuite
## R2.0 Visual Polish Gate · Sunset Mint (G2 final) trial in Physics Lab zones 16 and 19.
## Visual / UI only: these checks pin that the new look changes nothing in geometry, colliders,
## hazards or traps; that it is drawn from world grids (a trap segment is pixel-identical to the
## floor next to it); that the HUD is minimal and inside the play area; that the touch buttons have
## the design sizes under the control line; and that production stages keep Bright Hills.
## Headless runs have no renderer, so the "visual regression" here is on the exact draw lists the
## art code produces (rects and colours), not on screenshots (device captures are in the report).

const VIEW := LabZones.ROOM_VIEW


func _lab(zone: int, camera := "REF") -> PhysicsLab:
	PhysicsLab.cfg = {"physics": "ps2", "camera": camera, "buffer": 0, "spike": 15, "zone": zone}
	var lab := PhysicsLab.new()
	world.add_child(lab)
	await frames(3)
	return lab


func _free(lab: PhysicsLab) -> void:
	lab.queue_free()
	await frames(2)


## Everything that decides gameplay in a lab stage: solids, trap rects, hazards, props, spawn, player.
func _gameplay_snapshot(s: Stage) -> Dictionary:
	var out := {"solids": (s.get_node("Terrain") as RectTerrain).solids.duplicate(), "spawn": s.spawn_point,
		"kill_y": s.kill_y, "collider": s.player.tuning.collider_size, "run": s.player.tuning.run_speed,
		"nodes": []}
	for c in s.get_children():
		if c is CollapsingFloor:
			out.nodes.append(["collapse", c.segment_rect, c.trigger_rect, c.shake_time, c.memory_mark])
		elif c is Spikes:
			out.nodes.append(["spikes", c.position, c.count, c.tall, c.hazard_rect()])
		elif c is Spring:
			out.nodes.append(["spring", c.position])
		elif c is ExitDoor:
			out.nodes.append(["door", c.position])
		elif c is MovingBlock:
			out.nodes.append(["mover", c.block_rect, c.steps])
	return out


func test_style_is_scoped_to_the_trial_zones() -> void:
	eq(Game.art_style, &"bright_hills", "default style is Bright Hills")
	for z in [16, 19]:
		var lab := await _lab(z)
		eq(Game.art_style, &"sunset_mint", "zone %d: Sunset Mint" % z)
		check(SunsetMint.active(), "zone %d: art code sees the style" % z)
		var bg := lab.stage.get_node("Background") as ColorRect
		eq(bg.color, SunsetMint.SKY, "zone %d: sunset sky" % z)
		await _free(lab)
	for z in [15, 17, 18, 1]:
		var lab := await _lab(z)
		eq(Game.art_style, &"bright_hills", "zone %d keeps Bright Hills" % z)
		check(not lab.hud.sunset, "zone %d: classic HUD" % z)
		await _free(lab)
	var lab2 := await _lab(19, "K")
	eq(Game.art_style, &"bright_hills", "zone 19 without the REF camera keeps Bright Hills")
	await _free(lab2)
	var lab3 := await _lab(19)
	lab3.set_option("zone", 15)
	await frames(2)
	eq(Game.art_style, &"bright_hills", "switching zone 19 → 15 goes back to Bright Hills")
	check(not lab3.hud.sunset and lab3.hud.level_label.get_parent().visible, "classic HUD restored (level chip back)")
	await _free(lab3)
	eq(Game.art_style, &"bright_hills", "leaving the lab restores Bright Hills")
	var s := await add_stage(stage_path(1))
	eq((s.get_node("Background") as ColorRect).color, UiTheme.C.gp_bg, "production stage L001 s01 keeps the Bright Hills sky")
	s.queue_free()
	await frames(2)


func test_geometry_and_hazards_unchanged() -> void:
	for z in [16, 19]:
		var a := await _lab(z)
		var snap_new := _gameplay_snapshot(a.stage)
		check(SunsetMint.active(), "zone %d built in Sunset Mint" % z)
		await _free(a)
		var b := await _lab(z, "K")   # the same zone in Bright Hills (non-REF camera)
		check(not SunsetMint.active(), "zone %d rebuilt in Bright Hills" % z)
		var snap_old := _gameplay_snapshot(b.stage)
		await _free(b)
		eq(var_to_str(snap_new), var_to_str(snap_old), "zone %d: solids, traps, hazards, props, spawn and player identical in both styles" % z)
		eq(snap_new.collider, Vector2(24, 36), "zone %d: P-S2 collider 24 × 36" % z)
		near(snap_new.run, 244.0, 0.01, "zone %d: P-S2 run speed" % z)


func test_trap_segments_are_seamless() -> void:
	var lab := await _lab(19)
	var s := lab.stage
	var terr := s.get_node("Terrain") as RectTerrain
	var pieces: Array[Rect2] = []
	for r in terr.solids:
		if r.position.y == 480.0:
			pieces.append(r)
	for c in s.get_children():
		if c is CollapsingFloor:
			pieces.append(c.segment_rect)
	pieces.sort_custom(func(p: Rect2, q: Rect2) -> bool: return p.position.x < q.position.x)
	var whole := Rect2(pieces[0].position, Vector2(pieces[-1].end.x - pieces[0].position.x, pieces[0].size.y))
	for i in pieces.size() - 1:
		near(pieces[i].end.x, pieces[i + 1].position.x, 0.001, "piece %d meets the next (no gap)" % i)
	var min_y := 480.0 + SunsetMint.TOP_CLEAR
	var joined := {}
	for p in pieces:
		for d in SunsetMint.dot_rects(p, min_y):
			joined[var_to_str(d)] = true
	var expected := {}
	var split_xs := pieces.map(func(p: Rect2) -> float: return p.position.x)
	for d in SunsetMint.dot_rects(whole, min_y):
		# A dot that crosses a seam is drawn as two clipped halves; compare after splitting the same way.
		var r: Rect2 = d[0]
		var cuts := [r.position.x]
		for x in split_xs:
			if x > r.position.x and x < r.end.x:
				cuts.append(x)
		cuts.append(r.end.x)
		for k in cuts.size() - 1:
			expected[var_to_str([Rect2(cuts[k], r.position.y, cuts[k + 1] - cuts[k], r.size.y), d[1]])] = true
	eq(joined.size(), expected.size(), "same number of dot pixels whether drawn as pieces or as one floor")
	check(joined.keys().all(func(k: String) -> bool: return expected.has(k)), "every dot pixel of the pieces is in the one-floor pattern (no seam, no tell)")
	var nj := []
	for p in pieces:
		nj.append_array(SunsetMint.notch_rects(p.position.x, p.end.x, 480.0))
	var nw := SunsetMint.notch_rects(whole.position.x, whole.end.x, 480.0)
	var area_j := 0.0
	for n in nj:
		area_j += n.get_area()
	var area_w := 0.0
	for n in nw:
		area_w += n.get_area()
	near(area_j, area_w, 0.001, "surface notches identical across the seams")
	for c in s.get_children():
		if c is CollapsingFloor:
			check(not c._vis.stone and not c._vis.cracks, "collapse segment drawn as terrain, no cracks")
	var light := 0
	var cells := 0
	for i in range(0, 1000):
		var h := SunsetMint.hash2(i * SunsetMint.DOT_CELL_X, SunsetMint.DOT_ROW0 + 64 * (i % 7)) % 15
		cells += 1
		if h < SunsetMint.DOT_KEEP:
			light += 1
	var density := float(light) / cells
	near(density, 7.0 / 15.0, 0.06, "pixel detail density ≈ 47 % of cells (G2 67 %, −30 %)")
	metric("dot_density", density)
	await _free(lab)


func test_exposed_edges_follow_collision() -> void:
	var z := LabZones.new()
	z.build(16).free()
	var solids := z.solids.duplicate()
	var t := RectTerrain.new()
	t.world_size = Vector2(LabZones.ROOM_W, LabZones.ZH)
	var vis: Array[Rect2] = []
	for r in solids:
		vis.append(t.visual_rect(r))
	var floor_i := solids.find(Rect2(48, 576, 1200, 144))
	var shelf_i := solids.find(Rect2(48, 432, 576, 48))
	var ceil_i := solids.find(Rect2(48, 0, 1200, 48))
	check(floor_i >= 0 and shelf_i >= 0 and ceil_i >= 0, "zone 16 floor, shelf and ceiling found")
	eq(RectTerrain.exposed(vis, floor_i, true), [Vector2(48, 1248)] as Array[Vector2], "floor: the mint top spans exactly the collision top")
	eq(RectTerrain.exposed(vis, shelf_i, true), [Vector2(48, 624)] as Array[Vector2], "shelf: mint top")
	eq(RectTerrain.exposed(vis, shelf_i, false), [Vector2(48, 624)] as Array[Vector2], "shelf: bottom edge")
	eq(RectTerrain.exposed(vis, ceil_i, false), [Vector2(48, 1248)] as Array[Vector2], "ceiling: bottom edge")
	# Stacked rects: a block standing on the floor hides that part of the floor's top.
	var stack: Array[Rect2] = [Rect2(0, 100, 300, 50), Rect2(100, 50, 50, 50)]
	eq(RectTerrain.exposed(stack, 0, true), [Vector2(0, 100), Vector2(150, 300)] as Array[Vector2], "covered top parts get no surface")
	t.free()
	eq(SunsetMint.SURFACE_H + SunsetMint.EDGE_H, 12.0, "surface 9 + edge 3 pt on the 3 pt art grid")


func test_hud_is_minimal_and_inside_the_play_area() -> void:
	var lab := await _lab(19)
	var hud := lab.hud
	var f := Stage.fit_view(VIEW, hud.root.size)
	var play: Rect2 = f.screen
	var k := float(f.zoom)
	check(hud.sunset, "Sunset Mint HUD on")
	check(not hud.level_label.get_parent().visible, "no LEVEL label")
	check(not hud.deaths_box.visible, "no death counter")
	check(not hud.embers_box.visible, "no ember chip")
	check(not hud.stage_label.visible, "no stage text, pips only")
	check(hud.progress_box.visible and hud.pips.sunset and hud.pips.total == 5, "5 stage pips")
	check(hud.pause_btn.visible and hud.restart_btn.visible, "pause and restart")
	var visible_texts := 0
	for n in hud.root.find_children("*", "Label", true, false):
		if (n as Label).is_visible_in_tree() and (n as Label).text != "":
			visible_texts += 1
	eq(visible_texts, 0, "no text at all on the gameplay HUD (no timer, score or labels)")
	var pb := hud.pause_btn.get_node("SunsetBox") as Control
	var rb := hud.restart_btn.get_node("SunsetBox") as Control
	var pr := Rect2(pb.global_position, pb.size)
	var rr := Rect2(rb.global_position, rb.size)
	near(pr.size.x, 44.0 * k, 0.01, "pause box 44 pt")
	near(pr.position.x, play.position.x + 24.0 * k, 0.5, "pause 24 pt from the play area's left edge")
	near(rr.end.x, play.end.x - 24.0 * k, 0.5, "restart 24 pt from the play area's right edge")
	near(pr.position.y, play.position.y + 24.0 * k, 0.5, "pause 24 pt from the top")
	check(play.encloses(pr) and play.encloses(rr), "both boxes inside the play area")
	check(hud.pause_btn.size.x >= 44.0, "pause keeps a 44 unit touch target", hud.pause_btn.size)
	var prog := Rect2(hud.progress_box.global_position, hud.progress_box.size)
	near(prog.get_center().x, play.get_center().x, 0.5, "pips centred on the play area")
	check(play.encloses(prog), "pips inside the play area")
	# Deaths are still counted (QA / difficulty), only not shown.
	var s := lab.stage
	s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active(), 180)
	eq(lab.deaths, 1, "death still counted by the lab")
	eq(s.deaths, 1, "death still counted by the stage")
	check(not hud.deaths_box.visible, "and still not shown")
	await _free(lab)


func test_touch_buttons_design_size_and_place() -> void:
	var lab := await _lab(16)
	var tc := lab.hud.touch
	var f := Stage.fit_view(VIEW, lab.hud.root.size)
	var play: Rect2 = f.screen
	var k := float(f.zoom)
	check(tc.sunset, "outline buttons on")
	var sk: float = Settings.get_value("controls/button_size") / 100.0
	# Touch Controls Review (2026-12-15): all three 174 × 72, as measured on the reference.
	near(tc.buttons.move_left.size.x, 174.0 * k * sk, 0.01, "left 174 pt wide")
	near(tc.buttons.move_left.size.y, 72.0 * k * sk, 0.01, "left 72 pt tall")
	near(tc.buttons.move_right.size.x, 174.0 * k * sk, 0.01, "right 174 pt wide")
	near(tc.buttons.jump.size.x, 174.0 * k * sk, 0.01, "jump 174 pt wide")
	near(tc.buttons.jump.size.y, 72.0 * k * sk, 0.01, "jump 72 pt tall")
	for a in tc.buttons:
		var r: Rect2 = tc.buttons[a]
		# Touch Controls Review: anchored to the screen bottom, so on screens taller than 16:9 the
		# buttons sit in the bar under the room; always on screen and under the control line.
		check(Rect2(Vector2.ZERO, lab.hud.root.size).encloses(r), "%s on screen" % a, r)
		if is_equal_approx(play.end.y, lab.hud.root.size.y):
			check(play.encloses(r), "%s inside the 1280 × 720 play area" % a, r)
		var top_pt := (r.position.y - play.position.y) / k
		check(top_pt >= Stage.CONTROL_LINE + 4.0, "%s under the control line (play y %.0f)" % [a, top_pt])
	check(not tc.buttons.move_left.intersects(tc.buttons.move_right), "left and right do not overlap")
	# Still the same multi-touch input.
	var c: Vector2 = tc.buttons.jump.get_center()
	touch(0, c, true)
	await frames(1)
	check(Input.is_action_pressed("jump"), "touching Jump presses jump")
	touch(0, c, false)
	await frames(1)
	check(not Input.is_action_pressed("jump"), "release")
	await _free(lab)


func test_margins_and_background_are_decor_only() -> void:
	var lab := await _lab(19)
	var s := lab.stage
	for r in SunsetMint.margin_rects(VIEW, ViewMask.REACH):
		check(not r.intersects(VIEW), "margin wall never covers the play area", r)
	var seams := SunsetMint.margin_seams(VIEW)
	check(seams.size() > 0, "margin walls have brick seams (textured, unlike walkable ground)")
	check(seams.all(func(r: Rect2) -> bool: return not r.intersects(VIEW)), "seams stay outside the play area")
	check(SunsetMint.MARGIN != SunsetMint.BODY and SunsetMint.MARGIN.get_luminance() > SunsetMint.BODY.get_luminance() + 0.1, "margin lighter than terrain (reads as decor)")
	var hills := s.get_node("Hills") as BackgroundHills
	eq(hills.get_child_count(), 0, "background has no nodes (no collision)")
	eq(s.view_mask.get_child_count(), 0, "margin mask has no nodes (no collision)")
	for layer: Array in SunsetMint.RIDGES:
		var steps := SunsetMint.ridge_steps(0, LabZones.ROOM_W, 480.0, layer)
		var ok := true
		for p: Vector2 in steps:
			ok = ok and fmod(p.y, 3.0) == 0.0 and p.y > 480.0 - 160.0 and p.y < 480.0
		check(ok, "ridge %s: 3 pt steps, low (within 160 pt over the floor)" % layer[2].to_html(false))
	await _free(lab)


func test_palette_matches_the_design_board() -> void:
	var want := {"SKY": "ffc9a0", "RIDGE_FAR": "f9bfac", "RIDGE_MID": "f9aaa5", "RIDGE_NEAR": "f295a7",
		"BODY": "1fb39c", "SURFACE": "c8ffea", "EDGE": "13897c", "INK": "2b2233", "BUTTON": "c8ffea", "JUMP": "ffd45a",
		"MARGIN": "8fd3c4"}
	var consts := (load("res://core/stage/sunset_mint.gd") as Script).get_script_constant_map()
	for k in want:
		eq((consts[k] as Color).to_html(false), want[k], "%s = board 49 value" % k)
	var door := (load("res://art/sprites/props/door.png") as Texture2D).get_image()
	eq(door.get_pixel(0, 4).to_html(false), SunsetMint.INK.to_html(false), "door frame is the official ink")
	eq(door.get_pixel(4, 4).to_html(false), "fff4d6", "door panel keeps the official cream")
