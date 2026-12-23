extends TestSuite
## Visual Trap Consistency Review (Phase 4.1.1, after the user's R4 play). A disguised trap piece
## (collapsing floor, collapse wave, shifting gap, a block drawn as terrain, the roof block that falls)
## must look, BEFORE it acts, exactly like the normal terrain it pretends to be: same body, dots,
## mint top, underside edge and bleed, and no seam against the terrain it touches. Only the trap's
## designed tells (shakes, the 003·4 cluster wobble) may show it, and only once it is triggered.
##
## Headless runs have no renderer. The Sunset Mint terrain is made of flat axis-aligned rects only, so
## the art code's draw calls are recorded (DrawRecorder) and painted into an Image: that Image is the
## exact picture. Each R3 stage at rest is painted twice:
##   actual   the terrain, then every visible disguised piece as the game draws it;
##   merged   one terrain whose solids are the terrain plus the pieces' rest rects (what the same
##            shapes look like when they are plain terrain);
## and the two must be identical pixel for pixel over the whole room.
##
## Standard for all 200 levels (user decision 2026-12-15, docs/GAMEPLAY_DESIGN_RULES.md §3): the suite
## runs over EVERY produced stage, not a fixed list: each level with content in WorldRegistry, each
## stage built in the reference room (Stage.view_rect). A new batch is covered as soon as its
## LevelDef exists. Stages drawn in another art style are listed (TRAP_LOOK_OTHER_STYLE) and still get
## the style-independent checks (flush spikes, one tooth size, no per-frame redraw, reset).

const ROOM_PX := Vector2i(1296, 760)


func _stage_path(lv: int, i: int) -> String:
	return "res://scenes/stages/l%03d/s%02d.tscn" % [lv, i]


## Every produced stage (of the selected levels / stages): [tag, scene path] for each level with content, in level / stage order.
## Legacy stages outside the reference room are filtered after loading (_in_scope).
func _produced() -> Array:
	var out := []
	for lv in range(1, WorldRegistry.total_levels() + 1):
		if not WorldRegistry.has_content(lv):
			continue
		var def := WorldRegistry.level_def(lv)
		for sd in def.stages:
			if runner.filter.stage_ok(sd):    # --level / --stage narrow the stage loop (tests/qa_filter.gd)
				out.append(["%03d·%d" % [lv, sd.index], sd.scene])
	return out


## A loop over every stage may need more than the default per-test frame limit (100 stages from Phase 4.4 on).
func _allow_time() -> void:
	runner.timeout_frames = maxi(runner.timeout_frames, _produced().size() * 300)


func _in_scope(s: Stage) -> bool:
	return s.view_rect.has_area()


## Visible BlockVisuals drawn as terrain (not the honest stone mover, nub, cannon or one-way line), in tree (paint) order.
func _disguised(n: Node, out: Array[BlockVisual]) -> Array[BlockVisual]:
	for c in n.get_children():
		if c is BlockVisual and not (c as BlockVisual).stone and not (c as BlockVisual).nub and (c as BlockVisual).look == BlockVisual.Look.BLOCK \
				and (c as BlockVisual).is_visible_in_tree():
			out.append(c)
		_disguised(c, out)
	return out


func _offset(s: Stage, n: Node2D) -> Vector2:
	return (s.global_transform.affine_inverse() * n.global_transform).origin


## A room taller than the screen (Stage.room_top, Batch 06) is painted whole: its picture is that much taller.
func _px(s: Stage) -> Vector2i:
	return Vector2i(int(s.width()), ROOM_PX.y - int(s.room_top))


func _paint(s: Stage, merged: bool) -> Image:
	var px := _px(s)
	var up := Vector2(0, -s.room_top)
	var img := Image.create(px.x, px.y, false, Image.FORMAT_RGBA8)
	img.fill(SunsetMint.SKY)
	var terrain := s.get_node("Terrain") as RectTerrain
	var rec := DrawRecorder.new()
	rec.offset = _offset(s, terrain) + up
	var pieces := _disguised(s, [] as Array[BlockVisual])
	if merged:
		var t := RectTerrain.new()
		t.world_size = terrain.world_size
		t.bleed = terrain.bleed
		t.world_top = terrain.world_top
		var solids := terrain.solids.duplicate()
		var slopes := terrain.slopes.duplicate()
		for v in pieces:
			if v.polys.is_empty():
				solids.append(Rect2(v.rect.position + _offset(s, v), v.rect.size))
			for q in v.polys:
				slopes.append(Transform2D(0.0, _offset(s, v)) * q)
		t.solids = solids
		t.slopes = slopes
		t.paint_sunset(rec)
		t.free()
	else:
		terrain.paint_sunset(rec)
		for v in pieces:
			rec.offset = _offset(s, v) + up
			v.paint(rec)
	rec.paint(img)
	return img


## Pixels that differ, grouped by the trap they belong to (the trap whose piece is nearest).
func _diff(s: Stage, a: Image, b: Image) -> Dictionary:
	var pieces := _disguised(s, [] as Array[BlockVisual])
	var out := {}
	if a.get_data() == b.get_data():
		return out
	var top := s.room_top
	for iy in a.get_height():
		for x in a.get_width():
			if a.get_pixel(x, iy) == b.get_pixel(x, iy):
				continue
			var y := iy + top
			var who := "terrain"
			var best := INF
			for v in pieces:
				var r := Rect2(v.rect.position + _offset(s, v), v.rect.size)
				var d := Vector2(maxf(maxf(r.position.x - x, x - r.end.x), 0.0), maxf(maxf(r.position.y - y, y - r.end.y), 0.0)).length()
				if d < best:
					best = d
					who = _trap_name(v)
			out[who] = int(out.get(who, 0)) + 1
	return out


## On a failure the two pictures and their difference go to tests/output/trap_look/ (not committed).
func _dump(tag: String, a: Image, b: Image) -> void:
	var dir := ProjectSettings.globalize_path("res://tests/output/trap_look")
	DirAccess.make_dir_recursive_absolute(dir)
	var d := a.duplicate() as Image
	for y in a.get_height():
		for x in a.get_width():
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				d.set_pixel(x, y, Color.MAGENTA)
	a.save_png(dir + "/%s_actual.png" % tag)
	b.save_png(dir + "/%s_merged.png" % tag)
	d.save_png(dir + "/%s_diff.png" % tag)


func _trap_name(n: Node) -> String:
	var p := n
	while p and not p is TrapBase:
		p = p.get_parent()
	return String(p.name) if p else String(n.name)


func test_disguised_pieces_match_the_terrain_at_rest() -> void:
	_allow_time()
	var report := []
	var covered := 0
	var other := []
	for e: Array in _produced():
		var tag: String = e[0]
		var s := await add_stage(e[1])
		if _in_scope(s) and SunsetMint.active():
			covered += 1
			var actual := _paint(s, false)
			var merged := _paint(s, true)
			var d := _diff(s, actual, merged)
			if not d.is_empty():
				report.append("%s %s" % [tag, JSON.stringify(d)])
				_dump(tag.replace("·", "_"), actual, merged)
			eq(d.size(), 0, "%s: every disguised piece is pixel-identical to terrain at rest %s" % [tag, JSON.stringify(d)])
		elif _in_scope(s):
			other.append(tag)
		s.queue_free()
		await frames(2)
	# a --level / --stage run covers only its stages: the coverage floor holds for the full run
	check(covered >= (25 if not runner.filter.active() else 1), "pixel check covers every produced Sunset Mint stage (%d)" % covered)
	if not other.is_empty():
		print("TRAP_LOOK_OTHER_STYLE ", ", ".join(other))
	if not report.is_empty():
		print("TRAP_LOOK_DIFF ", " | ".join(report))
	Game.art_style = &"bright_hills"


## Surfaces a spike row may stand on or hang from (stage coords): terrain, every trap solid at rest
## and where trap solids end up (the 002·4 block that lands under the WBlock teeth).
func _surfaces(s: Stage) -> Array[Rect2]:
	var t := s.get_node("Terrain") as RectTerrain
	var out: Array[Rect2] = []
	for r in t.solids:
		out.append(Rect2(r.position + t.position, r.size))
	for tr in s.traps():
		out.append_array(tr.solid_rects())
		out.append_array(tr.after_rects())
		if tr is HollowGround:     # 033·3: ground of which only the outline is solid; its teeth stand on it like on any other
			out.append_array((tr as HollowGround).slabs)
	return out


## The block a row of teeth goes along with, where it waits (029·2, 033·5); no rect without one.
func _carrier_rects(s: Stage, h: HiddenSpikes) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var b := h.get_node_or_null(h.rides_on) as MovingBlock if not h.rides_on.is_empty() else null
	if b:
		out.append(b.block_rect)
	var ex := s.get_node_or_null("Exit") as Node2D
	if h.reveal_on_fire and ex:    # 033·3: teeth that come out on the door itself (24 x 48)
		out.append(Rect2(ex.position + Vector2(-12, -48), Vector2(24, 48)))
	return out


## Batch 09: both ends of a slanted row lie on one slanted edge of the terrain or of a block made of polygons.
func _on_slant(s: Stage, h: HiddenSpikes) -> bool:
	var all: Array[PackedVector2Array] = (s.get_node("Terrain") as RectTerrain).slopes.duplicate()
	for t in s.traps():
		if t is MovingBlock:
			all.append_array((t as MovingBlock).polys)
	for q in all:
		for top: bool in [true, false]:
			for e: Array in RectTerrain.slope_edges(q, top):
				if h.slant[0].x >= e[0].x - 0.5 and h.slant[1].x <= e[1].x + 0.5 and absf(RectTerrain.edge_y(e[0], e[1], h.slant[0].x) - h.slant[0].y) < 0.5 \
						and absf(RectTerrain.edge_y(e[0], e[1], h.slant[1].x) - h.slant[1].y) < 0.5:
					return true
	return false


func _on_top(rs: Array[Rect2], x0: float, x1: float, y: float) -> bool:
	for r in rs:
		if absf(r.position.y - y) < 0.5 and r.position.x <= x0 + 0.5 and r.end.x >= x1 - 0.5:
			return true
	return false


## A wall column (12 pt wide, h tall at p) against a wall face: left wall (dir 1) or right wall (dir -1).
func _beside(rs: Array[Rect2], p: Vector2, h: float, dir: int, reach := 12.0) -> bool:
	var face := p.x if dir > 0 else p.x + reach
	for r in rs:
		var edge := r.end.x if dir > 0 else r.position.x
		if absf(edge - face) < 0.5 and r.position.y <= p.y + 0.5 and r.end.y >= p.y + h - 0.5:
			return true
	return false


func _under(rs: Array[Rect2], x0: float, x1: float, y: float) -> bool:
	for r in rs:
		if absf(r.end.y - y) < 0.5 and r.position.x <= x0 + 0.5 and r.end.x >= x1 - 0.5:
			return true
	return false


## No row may float: an up row stands on a surface, a down row hangs flush under one, with the same
## tooth size as every other row of its stage (all up rows are 15 pt in the R3 stages). A falling
## cluster's visible top (its stub piece, else its teeth) hangs flush from the roof.
func test_spike_rows_sit_flush_like_static_rows() -> void:
	_allow_time()
	for e: Array in _produced():
		var s := await add_stage(e[1])
		var tag: String = e[0]
		if not _in_scope(s):
			s.queue_free()
			await frames(2)
			continue
		var rs := _surfaces(s)
		var talls := {}
		for c in s.get_children():
			if c is Spikes:
				var sp := c as Spikes
				var w := sp.count * 24.0
				if sp.direction == Spikes.Dir.UP:
					talls[sp.tall] = true
					check(_on_top(rs, sp.position.x, sp.position.x + w, sp.position.y + sp.tooth_height()), "%s %s stands on a surface" % [tag, sp.name])
				elif sp.direction == Spikes.Dir.DOWN:
					check(_under(rs, sp.position.x, sp.position.x + w, sp.position.y), "%s %s hangs flush" % [tag, sp.name])
			elif c is SlidingHazard and (c as SlidingHazard).ceiling:
				# Phase 4.2: a ceiling row (006·2 Turn, 006·4 Hush) hangs flush under a ceiling at rest
				var cp: Vector2 = c.spikes_pos
				check(_under(rs, cp.x, cp.x + c.count * 24.0, cp.y), "%s %s hangs flush under a ceiling" % [tag, c.name])
			elif c is HiddenSpikes and not (c as HiddenSpikes).slant.is_empty():
				check(_on_slant(s, c), "%s %s stands along a slanted face" % [tag, c.name])
			elif c is HiddenSpikes and (c as HiddenSpikes).wall_dir != 0:
				# Phase 4.2 (009·5): a wall column hides in, and comes out flush with, a wall face
				var hp: Vector2 = c.spikes_pos
				check(_beside(rs + _carrier_rects(s, c), hp, c.count * 24.0, (c as HiddenSpikes).wall_dir, (c as HiddenSpikes).reach), "%s %s sits flush on a wall" % [tag, c.name])
			elif c is HiddenSpikes and (c as HiddenSpikes).ceiling:
				# Phase 4.4 (016·1, 016·4): a ceiling row hides in, and hangs flush under, an underside
				var up: Vector2 = c.spikes_pos
				# 029·2: under a block that still waits, hidden, inside the floor
				# 034·5: a harmless row that never comes out further than its tips hangs 7 pt inside the ceiling; the real one follows it
				var sunk := 7.0 if (c as HiddenSpikes).harmless else 0.0
				var over: Array[Rect2] = rs + _carrier_rects(s, c)
				check(_under(over, up.x, up.x + c.count * 24.0, up.y) or _under(over, up.x, up.x + c.count * 24.0, up.y + sunk), "%s %s hangs flush under a ceiling" % [tag, c.name])
			elif c is SlidingHazard or c is HiddenSpikes:
				var p: Vector2 = c.spikes_pos
				var h := 15.0 if c.tall else 12.0
				talls[c.tall] = true
				var on: Array[Rect2] = rs + _carrier_rects(s, c) if c is HiddenSpikes else rs
				check(_on_top(on, p.x, p.x + c.count * 24.0, p.y + h), "%s %s rises from / slides on a surface" % [tag, c.name])
			elif c is FallingBlock and (c as FallingBlock).style == FallingBlock.Style.SPIKES:
				var fb := c as FallingBlock
				var found := fb.find_children("Stub", "BlockVisual", true, false)
				var stub: Node = found[0] if not found.is_empty() else null
				var top := fb.block_rect.position.y if stub else fb.block_rect.end.y - 12.0
				check(stub != null, "%s %s: the space above the teeth is drawn as a stub piece" % [tag, fb.name])
				check(_under(rs, fb.block_rect.position.x, fb.block_rect.end.x, top), "%s %s hangs flush from the roof" % [tag, fb.name])
		check(talls.size() <= 1, "%s: one tooth size for every up row" % tag)
		s.queue_free()
		await frames(2)
	Game.art_style = &"bright_hills"


## After the trigger a piece is its own block (002·4: the roof block falls with its own mint top and
## underside edge, so the landed step reads as a step); a reset puts it back into the roof, joined.
func test_pieces_leave_and_rejoin_the_terrain_look() -> void:
	var s := await add_stage(_stage_path(2, 4))
	var fb := s.get_node("Block") as FallingBlock
	var v := fb.find_children("*", "BlockVisual", true, false)[0] as BlockVisual
	check(v.is_at_rest(), "002·4 block at rest before the trigger")
	var rec := DrawRecorder.new()
	v.paint(rec)
	check(not rec.ops.any(func(op: Array) -> bool: return op[1] == SunsetMint.SURFACE), "at rest: no mint top under the roof")
	fb.fire()
	await seconds(0.5)
	check(not v.is_at_rest(), "falling / landed: no longer at rest")
	rec = DrawRecorder.new()
	v.paint(rec)
	check(rec.ops.any(func(op: Array) -> bool: return op[1] == SunsetMint.SURFACE), "landed: the step has its mint top")
	fb.reset()
	await frames(2)
	check(v.is_at_rest(), "after a reset: back at rest (joined to the roof)")
	s.queue_free()
	await frames(2)
	var s3 := await add_stage(_stage_path(3, 4))
	var k1 := s3.get_node("K1") as FallingBlock
	var stub := k1.find_children("Stub", "BlockVisual", true, false)[0] as BlockVisual
	k1.fire()
	await frames(3)
	rec = DrawRecorder.new()
	stub.paint(rec)
	check(not rec.ops.any(func(op: Array) -> bool: return op[1] == SunsetMint.SURFACE), "003·4 stub piece never draws a mint top, even mid-shake")
	s3.queue_free()
	await frames(2)
	Game.art_style = &"bright_hills"


## Death / Restart: every trap piece goes back to its exact rest look. Fire every trap of every
## produced stage, let them act, reset the stage the way a death does, and paint again: the picture
## must equal the merged-terrain picture. Also: no trap piece redraws every frame (no _process).
func test_reset_restores_the_rest_look_and_no_per_frame_redraw() -> void:
	_allow_time()
	for e: Array in _produced():
		var tag: String = e[0]
		var s := await add_stage(e[1])
		if not _in_scope(s):
			s.queue_free()
			await frames(2)
			continue
		for v in _disguised(s, [] as Array[BlockVisual]):
			check(not v.is_processing() and not v.is_physics_processing(), "%s %s: no per-frame redraw" % [tag, _trap_name(v)])
		if SunsetMint.active():
			s.player.input_enabled = false
			for t in s.traps():
				t.fire()
			await seconds(1.2)
			for t in s.traps():
				if t is Checkpoint:
					t.forget_memory()     # Level 030: a reached flag sets the second half off again at once, that is no rest look
			s.reset_stage()
			await frames(3)
			var pa := _paint(s, false)
			var pb := _paint(s, true)
			var d := _diff(s, pa, pb)
			if not d.is_empty():
				_dump(tag + "_reset", pa, pb)
			eq(d.size(), 0, "%s: after the traps fired and the stage reset, the rest look is exact %s" % [tag, JSON.stringify(d)])
		s.queue_free()
		await frames(2)
	Game.art_style = &"bright_hills"


## VTC 2026-12-15 (user report: "sọc sọc khi bắt đầu rơi hố"). Between its trigger and its drop
## (shake_time) a collapsing floor used to draw zigzag cracks and wobble ±2 px: a warning before the
## drop. The rest checks above never looked inside that window. Now: fire each collapsing floor of
## every produced stage, look half-way through its wait, and the stage must still be pixel-identical
## to plain terrain; the drop itself still comes after the full shake_time (timing unchanged).
func test_collapsing_floor_shows_nothing_before_it_drops() -> void:
	_allow_time()
	var checked := 0
	for e: Array in _produced():
		var tag: String = e[0]
		var s := await add_stage(e[1])
		if not _in_scope(s) or not SunsetMint.active():
			s.queue_free()
			await frames(2)
			continue
		s.player.input_enabled = false
		for t in s.traps():
			if not t is CollapsingFloor or (t as CollapsingFloor).shake_time < 0.05:
				continue
			var cf := t as CollapsingFloor
			checked += 1
			cf.fire()
			await seconds(cf.trigger_delay + cf.shake_time * 0.5)
			var v := cf.find_children("*", "BlockVisual", true, false)[0] as BlockVisual
			check(not v.cracks and v.position == Vector2.ZERO, "%s %s: no cracks, no wobble while it waits" % [tag, cf.name])
			var mid := _paint(s, false)
			var rest := _paint(s, true)
			var d := _diff(s, mid, rest)
			if not d.is_empty():
				_dump(("%s_%s_midwait" % [tag, cf.name]).replace("·", "_"), mid, rest)
			eq(d.size(), 0, "%s %s: mid-wait the stage is pixel-identical to plain terrain %s" % [tag, cf.name, JSON.stringify(d)])
			check(cf.body.collision_layer != 0, "%s %s: still solid mid-wait (the drop keeps its timing)" % [tag, cf.name])
			await seconds(cf.shake_time * 0.5 + 0.05)
			check(cf.body.collision_layer == 0, "%s %s: dropped after its full wait" % [tag, cf.name])
			s.reset_stage()
			await frames(3)
		s.queue_free()
		await frames(2)
	if runner.filter.active():
		metric("collapsing_floors_with_wait", checked)   # coverage floor: full run only
	else:
		check(checked >= 6, "every collapsing floor with a wait is covered (%d)" % checked)
	Game.art_style = &"bright_hills"


## ---- VTC shared regression (2026-12-15): the wait between TRIGGERED and the motion ----------------
## A trap's look: every CanvasItem under it (place, visibility, colour, alpha) plus BlockVisual cracks.
func _look(n: Node) -> Array:
	var out := []
	var items: Array = [n]
	items.append_array(n.find_children("*", "CanvasItem", true, false))
	for c in items:
		if not c is CanvasItem:
			continue
		var ci := c as CanvasItem
		var gp := (ci as Node2D).global_position.snapped(Vector2(0.01, 0.01)) if ci is Node2D else Vector2.ZERO
		out.append([str(n.get_path_to(ci)), gp, ci.is_visible_in_tree(), ci.modulate, ci.self_modulate,
			(ci as BlockVisual).cracks if ci is BlockVisual else false])
	return out


## Its physical state: bodies (place, layer), shapes (disabled) and hazards (active).
func _phys(n: Node) -> Array:
	var out := []
	for c in n.find_children("*", "", true, false):
		if c is CollisionObject2D:
			out.append([str(n.get_path_to(c)), (c as Node2D).global_position.snapped(Vector2(0.01, 0.01)), (c as CollisionObject2D).collision_layer])
		elif c is CollisionShape2D:
			out.append([str(n.get_path_to(c)), (c as CollisionShape2D).disabled])
		elif c is Hazard:
			out.append([str(n.get_path_to(c)), (c as Hazard).active])
	return out


func _sounds() -> int:
	var n := 0
	for k in Audio.played_count:
		n += int(Audio.played_count[k])
	return n


## The first load puts Nib on the spawn point, as every respawn does: no trap piece may touch him while it is built
## (Phase 4.4: the giant ball of 017·2 entered the tree at (0, 0) and pushed him 60 pt aside).
func test_nib_starts_on_the_spawn_point_at_the_first_load() -> void:
	_allow_time()
	for e: Array in _produced():
		var s := await add_stage(e[1])
		await frames(4)
		near(s.player.position.x, s.spawn_point.x, 0.5, "%s: Nib starts on the spawn point" % e[0])
		s.queue_free()
		await frames(2)


## Every produced stage, every trap with a wait (trigger_delay and/or pre_motion_time): fired alone
## (the other traps disabled), half-way through each wait it must look, sound and act exactly as at
## rest — no wobble, blink, colour or alpha change, cracks, cue or physical change. New levels are
## covered as soon as their LevelDef exists (all 200 levels).
func test_hidden_traps_show_and_play_nothing_while_they_wait() -> void:
	_allow_time()
	var checked := 0
	for e: Array in _produced():
		var tag: String = e[0]
		var s := await add_stage(e[1])
		if not _in_scope(s):
			s.queue_free()
			await frames(2)
			continue
		s.player.input_enabled = false
		var traps := s.traps()
		for x in traps:
			if x.trigger_delay + x.pre_motion_time() < 0.05:
				continue
			s.reset_stage()
			await frames(3)
			var was := {}
			for o in traps:
				if o != x:
					was[o] = o.enabled
					o.enabled = false
			var look0 := _look(x)
			var phys0 := _phys(x)
			var snd0 := _sounds()
			x.fire(null)
			if x.state != TrapBase.State.BEFORE:
				checked += 1
				var marks: Array[float] = []
				if x.trigger_delay >= 0.05:
					marks.append(x.trigger_delay * 0.5)
				if x.pre_motion_time() >= 0.05:
					marks.append(x.trigger_delay + x.pre_motion_time() * 0.5)
				var at := 0.0
				for m in marks:
					await seconds(m - at)
					at = m
					var what := "%s %s at +%.2f s" % [tag, x.name, m]
					check(_look(x) == look0, "%s: looks exactly as at rest (no wobble, blink, colour, cracks)" % what)
					check(_phys(x) == phys0, "%s: nothing physical changed yet" % what)
					eq(_sounds(), snd0, "%s: no sound yet" % what)
					if SunsetMint.active():
						var d := _diff(s, _paint(s, false), _paint(s, true))
						eq(int(d.get(String(x.name), 0)), 0, "%s: pixel-identical to plain terrain %s" % [what, JSON.stringify(d)])
			for o in was:
				o.enabled = was[o]
			s.reset_stage()
			await frames(3)
		s.queue_free()
		await frames(2)
	if runner.filter.active():
		metric("traps_with_wait", checked)   # coverage floor: full run only
	else:
		check(checked >= 10, "traps with a wait covered (%d)" % checked)
	Game.art_style = &"bright_hills"


## Each trap kind that can wait before it moves, in a fixture (most are unused by today's stages):
## with tells off the wait shows and plays nothing and the motion starts when it always did; with
## the legacy tells on, the same probe sees the tell (so the probe is real).
func _kind_fixtures() -> Array:
	var cf := CollapsingFloor.new()
	cf.name = "CF"
	cf.segment_rect = Rect2(600, 288, 96, 96)
	cf.trigger_rect = Rect2()
	cf.shake_time = 0.3
	var fb := FallingBlock.new()
	fb.name = "FB"
	fb.block_rect = Rect2(300, 96, 48, 48)
	fb.land_y = 288.0
	fb.shake_time = 0.3
	var nf := NervousFloor.new()
	nf.name = "NF"
	nf.tile_rect = Rect2(800, 288, 48, 96)
	nf.trigger_rect = Rect2()
	nf.wobble_time = 0.3
	nf.drop = true
	var hv := HiddenPlatform.new()
	hv.name = "HV"
	hv.platform_rect = Rect2(900, 200, 48, 24)
	hv.reveal = HiddenPlatform.Reveal.ALWAYS
	hv.action = HiddenPlatform.Action.VANISH
	hv.wobble_time = 0.1
	hv.blink_count = 2
	hv.blink_time = 0.1
	var hm := HiddenPlatform.new()
	hm.name = "HM"
	hm.platform_rect = Rect2(1000, 200, 48, 24)
	hm.reveal = hv.reveal
	hm.action = HiddenPlatform.Action.MOVE
	hm.wobble_time = 0.3
	var dp := DisappearingPlatform.new()
	dp.name = "DP"
	dp.platform_rect = Rect2(450, 200, 96, 24)
	dp.blink_count = 3
	dp.blink_time = 0.1
	dp.gone_time = -1.0
	var mb := MovingBlock.new()
	mb.name = "MB"
	mb.block_rect = Rect2(150, 150, 48, 24)
	mb.steps = [{"to": Vector2(0, -48), "time": 0.2, "shake": 0.3}] as Array[Dictionary]
	var sh := SlidingHazard.new()
	sh.name = "SH"
	sh.spikes_pos = Vector2(1100, 273)
	sh.offset = Vector2(-48, 0)
	sh.twitch_time = 0.3
	var rb := RotatingBody.new()
	rb.name = "RB"
	rb.rect = Rect2(30, 20, 96, 24)
	rb.pivot = Vector2(78, 32)
	rb.steps = [{"omega": 60.0, "wait": 0.3}] as Array[Dictionary]
	return [[cf, 0.3], [fb, 0.3], [nf, 0.31], [hv, 0.3], [hm, 0.3], [dp, 0.3], [mb, 0.3], [sh, 0.3], [rb, 0.3]]


func test_every_trap_kind_waits_without_tells_and_keeps_its_timing() -> void:
	for tells_on in [false, true]:
		GameplayPolicy.pre_motion_tells = tells_on
		var kinds := _kind_fixtures()
		var nodes: Array = []
		for k in kinds:
			nodes.append(k[0])
		var s := await _fixture_stage(nodes)
		s.player.input_enabled = false
		for k in kinds:
			var x: TrapBase = k[0]
			var wait: float = k[1]
			s.reset_stage()
			await frames(3)
			var look0 := _look(x)
			var phys0 := _phys(x)
			var snd0 := _sounds()
			x.fire(null)
			await seconds(wait * 0.5)
			var still := _look(x) == look0
			if tells_on:
				check(not still or _sounds() != snd0, "%s with legacy tells: the probe sees the tell" % x.name)
			else:
				check(still, "%s: no wobble, blink, alpha or cracks while it waits" % x.name)
				eq(_sounds(), snd0, "%s: silent while it waits" % x.name)
			if not tells_on:
				check(_phys(x) == phys0, "%s: physically at rest half-way through its wait" % x.name)
			await seconds(wait * 0.5 + 0.12)
			check(_phys(x) != phys0 or _look(x) != look0, "%s (tells %s): it acts once the wait is over" % [x.name, tells_on])
			if not tells_on:
				check(_sounds() > snd0, "%s: its sound comes with the motion" % x.name)
		s.queue_free()
		await frames(2)
	GameplayPolicy.pre_motion_tells = false


func _fixture_stage(traps: Array) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(63, 288)
	s.kill_y = 600.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 288, 1296, 96)] as Array[Rect2]
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for tr in traps:
		s.add_child(tr)
	world.add_child(s)
	await frames(3)
	return s
