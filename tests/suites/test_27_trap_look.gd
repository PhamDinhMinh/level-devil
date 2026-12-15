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

const ROOM_PX := Vector2i(1296, 760)


func _stage_path(lv: int, i: int) -> String:
	return "res://scenes/stages/l%03d/s%02d.tscn" % [lv, i]


## Visible BlockVisuals drawn as terrain (not the honest stone mover), in tree (paint) order.
func _disguised(n: Node, out: Array[BlockVisual]) -> Array[BlockVisual]:
	for c in n.get_children():
		if c is BlockVisual and not (c as BlockVisual).stone and (c as BlockVisual).is_visible_in_tree():
			out.append(c)
		_disguised(c, out)
	return out


func _offset(s: Stage, n: Node2D) -> Vector2:
	return (s.global_transform.affine_inverse() * n.global_transform).origin


func _paint(s: Stage, merged: bool) -> Image:
	var img := Image.create(ROOM_PX.x, ROOM_PX.y, false, Image.FORMAT_RGBA8)
	img.fill(SunsetMint.SKY)
	var terrain := s.get_node("Terrain") as RectTerrain
	var rec := DrawRecorder.new()
	rec.offset = _offset(s, terrain)
	var pieces := _disguised(s, [] as Array[BlockVisual])
	if merged:
		var t := RectTerrain.new()
		t.world_size = terrain.world_size
		t.bleed = terrain.bleed
		var solids := terrain.solids.duplicate()
		for v in pieces:
			solids.append(Rect2(v.rect.position + _offset(s, v), v.rect.size))
		t.solids = solids
		t.paint_sunset(rec)
		t.free()
	else:
		terrain.paint_sunset(rec)
		for v in pieces:
			rec.offset = _offset(s, v)
			v.paint(rec)
	rec.paint(img)
	return img


## Pixels that differ, grouped by the trap they belong to (the trap whose piece is nearest).
func _diff(s: Stage, a: Image, b: Image) -> Dictionary:
	var pieces := _disguised(s, [] as Array[BlockVisual])
	var out := {}
	for y in ROOM_PX.y:
		for x in ROOM_PX.x:
			if a.get_pixel(x, y) == b.get_pixel(x, y):
				continue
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
	for y in ROOM_PX.y:
		for x in ROOM_PX.x:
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
	var report := []
	for lv in R3_LEVELS:
		for i in range(1, 6):
			var s := await add_stage(_stage_path(lv, i))
			check(SunsetMint.active(), "%03d·%d drawn in Sunset Mint" % [lv, i])
			var actual := _paint(s, false)
			var merged := _paint(s, true)
			var d := _diff(s, actual, merged)
			if not d.is_empty():
				report.append("%03d·%d %s" % [lv, i, JSON.stringify(d)])
				_dump("%03d_%d" % [lv, i], actual, merged)
			eq(d.size(), 0, "%03d·%d: every disguised piece is pixel-identical to terrain at rest %s" % [lv, i, JSON.stringify(d)])
			s.queue_free()
			await frames(2)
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
	return out


func _on_top(rs: Array[Rect2], x0: float, x1: float, y: float) -> bool:
	for r in rs:
		if absf(r.position.y - y) < 0.5 and r.position.x <= x0 + 0.5 and r.end.x >= x1 - 0.5:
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
	for lv in R3_LEVELS:
		for i in range(1, 6):
			var s := await add_stage(_stage_path(lv, i))
			var tag := "%03d·%d" % [lv, i]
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
				elif c is SlidingHazard or c is HiddenSpikes:
					var p: Vector2 = c.spikes_pos
					var h := 15.0 if c.tall else 12.0
					talls[c.tall] = true
					check(_on_top(rs, p.x, p.x + c.count * 24.0, p.y + h), "%s %s rises from / slides on a surface" % [tag, c.name])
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
