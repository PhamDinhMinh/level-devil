extends TestSuite
## Phase 4.1.1 R2.0 · reference camera (docs/WORLD_01_CAMERA_REFERENCE_REPORT.md).
## The reference shows one fixed room per stage: a 1280 × 720 view of a 48 pt grid, centred, with
## bars on wider screens; the touch buttons sit under the lowest floor (≤ 576). Checked here:
## fit math on common aspect ratios, touch buttons against the room's play space, the camera never
## moving during play / death / restart / pause / zone change, no effect on physics, and the
## legacy production camera unchanged.

const VIEW := LabZones.ROOM_VIEW
const FLOOR_MAX := 576.0          ## Lowest floor top the reference uses (L7 S1, measured).
const INTERIOR := Rect2(48, 0, 1200, 720)   ## Inside the room walls.
## Canvas sizes for the project's 844 × 390 base with stretch aspect "expand".
const ASPECTS := {"4:3": 4.0 / 3.0, "16:10": 1.6, "16:9": 16.0 / 9.0, "18:9": 2.0, "19.5:9": 19.5 / 9.0,
	"20:9": 20.0 / 9.0, "21:9": 21.0 / 9.0}


static func canvas_for(aspect: float) -> Vector2:
	var base := Vector2(844, 390)
	return Vector2(390.0 * aspect, 390.0) if aspect >= base.x / base.y else Vector2(844.0, 844.0 / aspect)


func _to_world(p: Vector2, f: Dictionary) -> Vector2:
	var scr: Rect2 = f.screen
	return VIEW.position + (p - scr.position) / float(f.zoom)


func test_fit_and_buttons_on_common_aspects() -> void:
	var rows := {}
	var tc := TouchControls.new()
	world.add_child(tc)
	await frames(1)
	for k in ASPECTS:
		var cv := canvas_for(ASPECTS[k])
		var f := Stage.fit_view(VIEW, cv)
		tc.size = cv
		tc.max_top = Stage.control_top(VIEW, cv)
		tc.layout_buttons()
		var row := {"canvas": cv, "button_px": [snappedf((tc.buttons.move_left as Rect2).size.y, 0.1), snappedf((tc.buttons.jump as Rect2).size.y, 0.1)], "zoom": snappedf(f.zoom, 0.0001), "nib_screen_frac": snappedf(39.0 * f.zoom / cv.y, 0.0001)}
		var ok := true
		for a in tc.buttons:
			var r: Rect2 = tc.buttons[a]
			var w0 := _to_world(r.position, f)
			var w1 := _to_world(r.end, f)
			var wr := Rect2(w0, w1 - w0)
			row[a] = wr
			# Clear of the play space: under the lowest floor, or outside the room interior.
			var clear := wr.position.y >= FLOOR_MAX or not wr.intersects(INTERIOR)
			ok = ok and clear
			check(clear, "%s: %s button stays out of the play space" % [k, a], wr)
		var scr: Rect2 = f.screen
		check(is_equal_approx(scr.size.x, 1280.0 * f.zoom) and is_equal_approx(scr.size.y, 720.0 * f.zoom), "%s: the whole 1280 × 720 room is shown" % k)
		rows[k] = row
	# On 16:9 and wider the room fills the height: Nib is 39 / 720 of the screen, as in the reference.
	for k in ["16:9", "18:9", "19.5:9", "20:9", "21:9"]:
		near(rows[k].nib_screen_frac, 39.0 / 720.0, 0.0005, "%s: Nib is 5.4 %% of the screen height" % k)
	metric("aspects", rows)


func _lab(zone: int, camera := "REF") -> PhysicsLab:
	PhysicsLab.cfg = {"physics": "ps2", "camera": camera, "buffer": 0, "spike": 15, "zone": zone}
	var lab := PhysicsLab.new()
	world.add_child(lab)
	await frames(3)
	return lab


## Camera placement (position and zoom). The death shake is a separate camera.offset (reference-measured),
## checked in test_lifecycle_keeps_the_view.
func _cam_state(lab: PhysicsLab) -> Array:
	var c := lab.stage.camera
	return [c.position.round(), c.zoom]


func test_rooms_fixed_camera_through_play() -> void:
	for z in range(LabZones.ROOM_FIRST, LabZones.count() + 1):
		var lab := await _lab(z)
		var s := lab.stage
		check(s.view_rect == VIEW, "zone %d: fixed reference view" % z)
		check(s.view_mask.visible, "zone %d: bars outside the room" % z)
		var c0 := _cam_state(lab)
		near(c0[0].x, VIEW.get_center().x, 1.0, "zone %d: centred on the room (x)" % z)
		near(c0[0].y, VIEW.get_center().y, 1.0, "zone %d: centred on the room (y)" % z)
		var moved := 0
		var dir := 1 if s.player.global_position.x < 640.0 else -1
		for i in 150:
			hold_dir(dir)
			if i % 20 == 0:
				press("jump")
			elif i % 20 == 3:
				release("jump")
			await frames(1)
			if _cam_state(lab) != c0:
				moved += 1
		hold_dir(0)
		release("jump")
		eq(moved, 0, "zone %d: the camera never moved while running, jumping and falling" % z)
		lab.queue_free()
		await frames(2)


func test_spring_and_fall_keep_the_camera() -> void:
	var lab := await _lab(16)
	var s := lab.stage
	var c0 := _cam_state(lab)
	# Placed over the spring (a collision probe, not a route): it bounces Nib up to the shelf height.
	s.player.reset_to(Vector2(720, 520))
	var top := [600.0]
	var moved := [0]
	await until(func() -> bool:
		top[0] = minf(top[0], s.player.global_position.y)
		if _cam_state(lab) != c0:
			moved[0] += 1
		return s.player.velocity.y < -100.0, 60)
	await until(func() -> bool:
		top[0] = minf(top[0], s.player.global_position.y)
		if _cam_state(lab) != c0:
			moved[0] += 1
		return s.player.velocity.y > 0.0 and s.player.global_position.y < 560.0, 120)
	check(576.0 - top[0] > 150.0, "the spring launched Nib high", 576.0 - top[0])
	check(top[0] > VIEW.position.y + 48.0, "the spring apex stays inside the room view", top[0])
	eq(moved[0], 0, "spring bounce: camera fixed")
	lab.queue_free()
	await frames(2)
	var lab2 := await _lab(18)
	var c1 := _cam_state(lab2)
	var p := lab2.stage.player
	var n := [0]
	await until(func() -> bool:
		hold_dir(1)
		if _cam_state(lab2) != c1:
			n[0] += 1
		return not p.is_active() or p.global_position.x > 860.0, 300)
	hold_dir(0)
	await until(func() -> bool:
		if _cam_state(lab2) != c1:
			n[0] += 1
		return not p.is_active(), 120)
	check(not p.is_active(), "ran into the deep pit and fell out of the room")
	eq(n[0], 0, "drop from the shelf and the fall into the pit: camera fixed")
	lab2.queue_free()


func test_lifecycle_keeps_the_view() -> void:
	var lab := await _lab(15)
	var s := lab.stage
	var c0 := _cam_state(lab)
	s.player.die(&"test")
	var max_off := [0.0, 0.0]
	var n := [0]
	await until(func() -> bool:
		n[0] += 1
		max_off[0] = maxf(max_off[0], maxf(absf(s.camera.offset.x), absf(s.camera.offset.y)))
		if s.camera.offset != Vector2.ZERO:
			max_off[1] = float(n[0]) / 60.0
		return s.player.is_active() and n[0] > 60, 180)
	await frames(10)
	eq(_cam_state(lab), c0, "death and respawn: same view")
	# Reference (measured, L1 S1/S5): the whole frame shakes ~0.6 s, up to ~6 px of the 720 px view.
	check(max_off[0] <= Stage.REF_SHAKE_AMP + 0.01 and max_off[0] > 2.0, "death shake up to 6 pt per axis", max_off[0])
	check(max_off[1] >= 0.45 and max_off[1] <= 0.8, "death shake lasts ~0.6 s like the reference", max_off[1])
	eq(s.camera.offset, Vector2.ZERO, "shake over: offset back to zero")
	s.restart()
	await frames(3)
	eq(_cam_state(lab), c0, "restart: same view")
	get_tree().paused = true
	await frames(5)
	get_tree().paused = false
	await frames(2)
	eq(_cam_state(lab), c0, "pause / resume: same view")
	lab.set_option("zone", 16)
	await frames(3)
	eq(_cam_state(lab), c0, "next room (stage change): the same fixed framing")
	check(lab.stage.view_mask.visible, "bars still in place")
	lab.set_option("camera", "M")
	await frames(3)
	check(not lab.stage.view_rect.has_area() and not lab.stage.view_mask.visible, "other lab cameras: no fixed view, no bars")
	lab.queue_free()


func test_camera_does_not_change_physics() -> void:
	var apex := {}
	for cam in ["REF", "M"]:
		var lab := await _lab(15, cam)
		var p := lab.stage.player
		await wait_grounded(p)
		var y0 := p.global_position.y
		var mn := [y0]
		press("jump")
		await until(func() -> bool:
			mn[0] = minf(mn[0], p.global_position.y)
			return p.velocity.y > 0.0 and p.is_on_floor(), 90)
		release("jump")
		apex[cam] = y0 - mn[0]
		eq((p.shape.shape as RectangleShape2D).size, Vector2(24, 36), "%s: P-S2 collider" % cam)
		lab.queue_free()
		await frames(2)
	near(apex.REF, apex.M, 0.001, "same jump under REF and M")
	near(apex.REF, 60.0, 1.0, "P-S2 apex 60 pt")


func test_production_stages_keep_the_legacy_camera() -> void:
	var s := await add_stage(stage_path(1))
	check(not s.view_rect.has_area(), "Level 001 has no fixed reference view yet (R3)")
	eq(s.camera.zoom, Vector2.ONE, "legacy zoom 1")
	eq(s.camera.position, Stage.WORLD / 2.0, "legacy camera centred on the 840 × 384 world")
	check(not s.view_mask.visible, "no bars on legacy stages")


## Zone 19: Level 1-style collapse in the production look. The floor is one seamless surface; each
## trap segment is the only floor over its hole (no solid under it); it drops with no tell when Nib
## comes close, its support goes on that frame, and a player who keeps running falls and dies.
## A jump taken at the edge clears it. Zone 15's drop tile also opens a real hole now.
func test_level1_collapse_opens_a_real_hole() -> void:
	var lab := await _lab(19)
	var s := lab.stage
	var terr := s.get_node("Terrain") as RectTerrain
	var traps: Array[CollapsingFloor] = []
	for c in s.get_children():
		if c is CollapsingFloor:
			traps.append(c)
	eq(traps.size(), 2, "two collapse segments")
	for c in traps:
		var seg := c.segment_rect
		eq(seg.position.y, 480.0, "segment top level with the floor")
		var under := false
		var left := false
		var right := false
		for r: Rect2 in terr.solids:
			under = under or r.intersects(seg)
			left = left or (is_equal_approx(r.end.x, seg.position.x) and r.position.y == 480.0)
			right = right or (is_equal_approx(r.position.x, seg.end.x) and r.position.y == 480.0)
		check(not under, "no solid under the segment: the drop leaves a real hole", seg)
		check(left and right, "floor meets the segment on both sides (seamless)", seg)
		eq(c.body.collision_layer, 1, "segment is solid floor before the trigger")
		check(not c._vis.cracks, "no cracks before the trigger (no tell)")
	check(not lab.info_box.visible, "production look: no lab readout")
	check(not (s.get_node("Marks") as CanvasItem).visible, "production look: no lab rulers")
	# Keep running: the first segment goes before Nib reaches it, and he falls and dies.
	var p := s.player
	var at := [NAN]
	var low := [0.0]
	await until(func() -> bool:
		hold_dir(1)
		if is_nan(at[0]) and traps[0].body.collision_layer == 0:
			at[0] = p.global_position.x
		low[0] = maxf(low[0], p.global_position.y)
		return not p.is_active(), 300)
	release_all()
	check(not is_nan(at[0]), "the floor dropped")
	check(at[0] + 12.0 < traps[0].segment_rect.position.x, "it dropped before Nib reached it", at[0])
	check(not traps[0]._vis.cracks, "no cracks when it drops (no shake, no tell)")
	check(low[0] > 560.0, "Nib fell into the hole", low[0])
	eq(lab.deaths, 1, "running on kills")
	await until(func() -> bool: return p.is_active(), 180)
	eq(traps[0].body.collision_layer, 1, "respawn: the floor is back, seamless again")
	# A jump at the edge clears the 96 pt hole.
	var jumped := [false]
	await until(func() -> bool:
		hold_dir(1)
		if not jumped[0] and p.global_position.x >= 420.0:
			press("jump")
			jumped[0] = true
		elif jumped[0]:
			release("jump")
		return not p.is_active() or (p.global_position.x > 600.0 and p.is_on_floor()), 300)
	release_all()
	check(p.is_active() and p.global_position.x > 600.0, "a jump at the edge clears the hole", p.global_position)
	lab.queue_free()
	await frames(2)
	var lab15 := await _lab(15)
	var t15 := lab15.stage.get_node("Terrain") as RectTerrain
	for c in lab15.stage.get_children():
		if c is CollapseWave:
			for r: Rect2 in t15.solids:
				check(not r.intersects(c.strip_rect), "zone 15: no solid under the drop tile", r)
	lab15.queue_free()


## R3: every rebuilt stage uses the fixed 1296 × 720 reference room, P-S2 and Sunset Mint; its
## Nib spawns inside the room and the HUD reserve stays clear of the play area.
func test_r3_stages_use_the_reference_room() -> void:
	for lv in R3_LEVELS:
		var d := WorldRegistry.level_def(lv)
		for i in d.stages.size():
			var s := await add_stage(d.stages[i].scene)
			var tag := "L%03d s%02d" % [lv, i + 1]
			eq(s.view_rect, Stage.REF_VIEW, tag + ": reference view")
			check(s.baseline_physics, tag + ": P-S2")
			eq(s.art_style, &"sunset_mint", tag + ": Sunset Mint")
			eq(s.world_rect().size, Stage.ROOM, tag + ": 1296 × 720 room")
			check(Rect2(Vector2.ZERO, Stage.ROOM).has_point(s.spawn_point), tag + ": spawn inside the room")
			s.queue_free()
			await frames(2)
	Game.art_style = &"bright_hills"
