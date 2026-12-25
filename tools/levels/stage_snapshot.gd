extends Node
## Stage snapshot for the Pencil exporter (Phase 4.2.1 M3, tools/levels/pencil_export.py).
##   godot --headless --path . res://tools/levels/stage_snapshot.tscn --fixed-fps 60 -- \
##     --stage=9,2 --out=/abs/path.json [--frames=0,120,300] [--every=4]
## Plays the stage's solution (QaSpec / StageDef) with the SolutionBot, exactly as the tests do, and
## records what the game itself shows, in stage coordinates:
##   - snapshots: the visible pieces at frame 0, at every trap burst (+BURST_SETTLE frames), at the
##     clear, and at any --frames; each piece read from the node tree (terrain solids, BlockVisual
##     rects, spike / spring / door sprites, domes, teleport tiles, embers, Nib and his body scale);
##     Phase 4.4: a turned piece (RotatingBody) also carries its four corners ("q"), a ball or a cog peg is a saw entry
##     with "ball" / "cog"; pieces behind the terrain come before it, so the card's terrain covers them as in the game;
##     a bomb or bullet (Shells) is a saw entry with "bomb" (its length), "a" (its turn) and "bl" (its blast);
##     a cannon, a button (nub) or a launch pad is a saw entry with "art" (its rects), a dashed line that can act is a plain one-way line;
##   - fires: [frame, trap] for every TrapBase.triggered;
##   - route: Nib's feet every --every frames (the DEV solution line);
##   - zones: every trap's trigger rects (the DEV zones).
## Pieces sunk inside terrain (a lowered hidden spike row) are dropped: the player cannot see them.

const SUN_HEX := "#FFF1C4"   ## The raised flag: a colour the card renderers have no name for.
const PLACED_DANGER := preload("res://traps/placed_danger.gd")
const BURST_GAP := 30       ## fires closer than this belong to one burst
const BURST_SETTLE := 24    ## snapshot this many frames after a burst starts

var _out := {}
var _stage: Stage
var _f0 := 0
var _want: Dictionary = {}
var _fires: Array = []
var _route: Array = []
var _snaps: Array = []
var _every := 4
var _last_burst := -1000


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1]
	var ls := String(args.get("stage", "1,1")).split(",")
	var def := WorldRegistry.level_def(int(ls[0]))
	var sd: StageDef = def.stages[int(ls[1]) - 1]
	_every = int(args.get("every", "4"))
	for f in String(args.get("frames", "")).split(",", false):
		_want[int(f)] = "override"
	Settings.set_value("gameplay/auto_retry", true, false)
	_stage = (load(sd.scene) as PackedScene).instantiate()
	add_child(_stage)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_f0 = Engine.get_physics_frames()
	for t in _stage.traps():
		t.triggered.connect(_on_fire)
	_snaps.append(_snap(0, "rest", []))
	_watch()
	var bot := SolutionBot.new(get_tree(), _stage)
	var r := await bot.run(QaSpec.solution(sd))
	var fr := Engine.get_physics_frames() - _f0
	_out = {"stage": String(sd.id), "level": int(ls[0]), "index": int(ls[1]), "difficulty": sd.difficulty,
		"par": sd.par_time_s, "result": {"ok": r.ok, "frames": r.frames, "reason": r.reason},
		"room": {"w": int(_stage.width()), "h": 720}, "spawn": [_stage.spawn_point.x, _stage.spawn_point.y],
		"fires": _fires, "route": _route, "zones": _zones(), "snapshots": _snaps, "end_frame": fr}
	var f := FileAccess.open(String(args.get("out", "user://stage_snapshot.json")), FileAccess.WRITE)
	f.store_string(JSON.stringify(_out, " "))
	f.close()
	print("SNAPSHOT %s ok=%s frames=%d snapshots=%d fires=%d" % [sd.id, r.ok, r.frames, _snaps.size(), _fires.size()])
	get_tree().quit()


func _on_fire(t: TrapBase) -> void:
	var f := Engine.get_physics_frames() - _f0
	_fires.append([f, String(t.name)])
	if f - _last_burst >= BURST_GAP:
		_last_burst = f
		_want[f + BURST_SETTLE] = "burst"


func _watch() -> void:
	while is_instance_valid(_stage):
		await get_tree().physics_frame
		var f := Engine.get_physics_frames() - _f0
		var p := _stage.player
		if f % _every == 0 and p.is_active():
			_route.append([snappedf(p.global_position.x, 0.5), snappedf(p.global_position.y, 0.5)])
		if _want.has(f):
			var since: Array = []
			for e in _fires:
				if e[0] <= f and e[0] > f - BURST_SETTLE - BURST_GAP:
					since.append(e[1])
			_snaps.append(_snap(f, _want[f], since))


## ---- one snapshot ---------------------------------------------------------------------------

func _local(n: Node2D) -> Transform2D:
	return _stage.global_transform.affine_inverse() * n.global_transform


func _snap(frame: int, why: String, fired: Array) -> Dictionary:
	var terrain: Array = []
	var t := _stage.get_node("Terrain") as RectTerrain
	for r in t.solids:
		var rr := Rect2(r.position + t.position, r.size)
		terrain.append({"x": rr.position.x, "y": rr.position.y, "w": rr.size.x, "h": rr.size.y,
			"top": rr.position.y > 0.5, "bot": rr.position.y < 0.5 and rr.end.y < 719.5, "k": "solid"})
	var solid_rects: Array[Rect2] = []
	for r in t.solids:
		solid_rects.append(Rect2(r.position + t.position, r.size))
	var blocks: Array = []
	var spikes: Array = []
	var springs: Array = []
	var doors: Array = []
	var domes: Array = []
	var tiles: Array = []
	var embers: Array = []
	var saws: Array = []
	var oneways: Array = []
	var poly_pieces: Array = []          # blocks made of polygons, teeth on slanted faces (entries with "sl")
	var poly_solids: Array[PackedVector2Array] = _slopes_of(t)
	var slant_teeth: Array = []
	var behind: Array = []               # BlockVisuals drawn behind the terrain (z 0)
	var rest: Array = []                 # [entry, rect, piece] of the axis-aligned terrain pieces, for _edges
	var covers: Array = []               # [inverse transform, rect] of the pieces drawn in front of a door
	var stack: Array[Node] = [_stage]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.push_front(c)
		if not n is CanvasItem or not (n as CanvasItem).is_visible_in_tree():
			continue
		var owner_trap := _trap_of(n)
		var key := String(owner_trap.name) if owner_trap else _top_name(n)
		if n is MovingBlock and (n as MovingBlock).spiked and (n as MovingBlock).spiked_silhouette:
			# The ink silhouette (013·4) has no BlockVisual or Spikes sprites: record it as a block ("sil") with its
			# top and bottom teeth as rows (24 pt card teeth over the body width).
			var mb := n as MovingBlock
			if mb.body.is_visible_in_tree():
				var r := mb.current_rect()
				r.position = _stage.global_transform.affine_inverse() * r.position
				blocks.append({"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y, "n": key, "k": key,
					"sil": true})
				var nt := maxi(1, int(round(r.size.x / 24.0)))
				for i in nt:
					spikes.append({"r": Rect2(r.position.x + i * 24.0, r.position.y - 12.0, 24, 12), "d": "u", "k": key})
					spikes.append({"r": Rect2(r.position.x + i * 24.0, r.end.y, 24, 12), "d": "d", "k": key})
			continue
		if n is OneWayPlatform and (n as OneWayPlatform).flat:
			var ow := n as OneWayPlatform
			var o2 := _local(ow).origin
			oneways.append({"x": o2.x, "y": o2.y, "w": ow.rect.size.x, "h": 12.0, "k": key})
			continue
		if n is HollowGround:                # Batch 08: ground that is only an outline looks like all the other ground
			for hr in (n as HollowGround).slabs:
				hr.position += _local(n as Node2D).origin
				terrain.append({"x": hr.position.x, "y": hr.position.y, "w": hr.size.x, "h": hr.size.y, "top": true, "bot": hr.end.y < 719.5, "n": key, "k": key})
				solid_rects.append(hr)
			continue
		if n is BlockVisual and not (n as BlockVisual).polys.is_empty():     # Batch 09: a block made of polygons, as the game paints it
			var pr := DrawRecorder.new()
			pr.offset = _local(n as Node2D).origin
			(n as BlockVisual).paint(pr)
			var pb := Rect2()
			for q in (n as BlockVisual).polys:
				var qb := RectTerrain.poly_box(Transform2D(0.0, pr.offset) * q)
				pb = qb if not pb.has_area() else pb.merge(qb)
				poly_solids.append(Transform2D(0.0, pr.offset) * q)
			poly_pieces.append({"x": pb.position.x, "y": pb.position.y, "w": pb.size.x, "h": pb.size.y, "top": true, "bot": false, "n": key, "k": key, "sl": _sl(pr.ops)})
			continue
		if n is BlockVisual:
			var bv := n as BlockVisual
			var o := _local(bv).origin
			var r := Rect2(bv.rect.position + o, bv.rect.size)
			var xf := _local(bv)
			if bv.z_index > 0 and not bv.nub and bv.look == BlockVisual.Look.BLOCK:
				covers.append([xf.affine_inverse(), bv.rect])
			if absf(xf.get_rotation()) > 0.005:
				var q := []
				var box := Rect2(xf * bv.rect.position, Vector2.ZERO)
				for c: Vector2 in [bv.rect.position, Vector2(bv.rect.end.x, bv.rect.position.y), bv.rect.end, Vector2(bv.rect.position.x, bv.rect.end.y)]:
					var w: Vector2 = xf * c
					box = box.expand(w)
					q.append([snappedf(w.x, 0.1), snappedf(w.y, 0.1)])
				var te := {"x": box.position.x, "y": box.position.y, "w": box.size.x, "h": box.size.y, "top": true, "bot": false,
					"n": key, "k": key, "q": q}
				if _z(bv) <= 0:              # it waits behind the terrain (031·4)
					behind.append(te.merged({"bk": true}))
				else:
					terrain.append(te)
				continue
			if bv.look == BlockVisual.Look.LINE:
				oneways.append({"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": 12.0, "k": key}.merged({"b": true} if bv.z_index <= 0 else {}))
			elif bv.look == BlockVisual.Look.CANNON:
				var rec := DrawRecorder.new()
				BlockVisual.draw_cannon(rec, Rect2(-r.size / 2.0, r.size), bv.facing)
				saws.append(_art(r.get_center(), r.size.x / 2.0, rec.ops, key, bv.z_index <= 0))
			elif bv.nub:
				var nr := DrawRecorder.new()
				if bv.switch:
					SunsetMint.draw_switch(nr, Rect2(-r.size / 2.0, r.size), bv.base_side())
				else:
					SunsetMint.draw_nub(nr, Rect2(-r.size / 2.0, r.size), bv.base_side())
				saws.append(_art(r.get_center(), r.size.x / 2.0, nr.ops, key, bv.z_index <= 0))
			elif bv.stone:
				blocks.append({"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y, "n": key, "k": key})
			else:
				var e := {"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y, "top": bv.top, "bot": false, "n": key, "k": key}
				(terrain if bv.z_index > 0 else behind).append(e)
				rest.append([e, r, bv])
				solid_rects.append(r)
		elif n is Sprite2D and (n as Sprite2D).texture:
			var sp := n as Sprite2D
			var bed := sp.get_parent().get_parent() as SandBed      # Batch 17: teeth in a bed are behind the sand until its surface is below their tips
			if bed and sp.get_parent().name == &"Teeth" and bed.level <= sp.position.y:
				continue
			if sp.modulate.a < 0.05 or sp.self_modulate.a < 0.05:
				continue
			var path := sp.texture.resource_path.get_file()
			var turn := absf(fposmod(rad_to_deg(_local(sp).get_rotation()) + 45.0, 90.0) - 45.0)
			if path.begins_with("spike") and turn > 1.0:     # Batch 09: a tooth on a slanted face: its steps as one polygon
				slant_teeth.append(_slant_tooth(sp, key))
				continue
			var r := _sprite_rect(sp)
			if path.begins_with("spike"):
				spikes.append({"r": r, "d": _spike_dir(sp), "k": key, "sp": sp})
			elif path.begins_with("spring"):
				springs.append({"x": r.position.x, "y": r.end.y, "pressed": "compressed" in path, "n": key, "k": key})
			elif path.begins_with("one_way"):
				oneways.append({"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y, "k": key})
			elif path.begins_with("door") and absf(absf(wrapf(_local(sp).get_rotation(), -PI, PI)) - PI / 2.0) < 0.1:
				saws.append(_turned_picture(sp, key))      # Batch 14: a door that lies on its side (044·1)
			elif path.begins_with("door"):
				if _z(sp) <= 0 and _inside(r, solid_rects):
					continue            # a door that waits behind the ground (032·1)
				var turned := _turned(sp)
				if not turned.is_empty():
					var foot := _local(sp) * (sp.texture.get_size() * Vector2(0.5, 1.0))      # also of a door that turns round its middle (044·3)
					doors.append({"x": snappedf(foot.x, 0.5), "y": snappedf(foot.y, 0.5), "open": "open" in path, "fake": false, "k": key}.merged(turned))
					continue
				doors.append({"x": r.get_center().x, "y": r.end.y, "open": "open" in path,
					"fake": owner_trap is FakeExit, "k": key}.merged({"hangs": true} if sp.flip_v else {}))
		elif n is BodyDome and not (n as BodyDome).dome_rect.has_area():
			continue                    # Batch 12: fired by another trap, nothing to be seen
		elif n is BodyDome:
			var d := n as BodyDome
			var r := Rect2(d.dome_rect.position + _local(d).origin, d.dome_rect.size)
			domes.append({"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y,
				"flip": _hangs(r, solid_rects), "n": key, "k": key})
		elif n is Teleporter:
			var tp := n as Teleporter
			if tp.tile and tp.tile.is_visible_in_tree():
				var o := _local(tp.tile).origin
				tiles.append({"x": tp.tile_rect.position.x + o.x, "y": tp.tile_rect.position.y + o.y,
					"w": tp.tile_rect.size.x, "h": tp.tile_rect.size.y, "n": key, "k": key}.merged({"sq": true} if tp.block_look else {}))
		elif n is SawDisc:
			var sd := n as SawDisc
			if sd.live and sd.visible and sd.art.claws:
				var cr := DrawRecorder.new()
				sd.art.paint_claws(cr)
				saws.append(_polys(_local(sd.art), sd.r, cr.ops, key, sd.z_index <= 0))
			elif sd.live and sd.visible:      # a ghost of a BallRing kills and is not seen
				var o := _local(sd).origin
				saws.append({"x": snappedf(o.x, 0.5), "y": snappedf(o.y, 0.5), "r": snappedf(sd.r, 0.5), "k": key,
					"b": sd.z_index <= 0, "cog": sd.art.cog})   # behind the terrain (half discs in a floor or wall)
		elif n is ClawWall.ClawArt:          # Batch 11: claws at a side of the room
			var ca := n as ClawWall.ClawArt
			var wr := DrawRecorder.new()
			ca.paint(wr)
			saws.append(_polys(_local(ca), ca.rect.size.x / 2.0, wr.ops, key, false))
		elif n is Walker.WalkerArt:          # Batch 12: the small one that walks
			var wa := n as Walker.WalkerArt
			if wa.is_visible_in_tree():
				var pr := DrawRecorder.new()
				wa.paint(pr)
				saws.append(_polys(_local(wa), wa.box.x / 2.0, pr.ops, key, false))
		elif n.has_method("paint_card"):     # Batch 14: a piece of a ride that paints itself from flat polygons
			var rr := DrawRecorder.new()
			n.call("paint_card", rr)
			saws.append(_polys(_local(n as Node2D), 1.0, rr.ops, key, true))
		elif n.name == &"Teeth" and n.get_parent().get_script() == PLACED_DANGER:      # Batch 15: tall teeth that change places
			if (n as Node2D).is_visible_in_tree():
				var tr := DrawRecorder.new()
				n.paint(tr)
				saws.append(_polys(_local(n as Node2D), n.count * 12.0, tr.ops, key, true))
		elif n is BallBody.BallArt:
			var ba := n as BallBody.BallArt
			var bo := _local(ba).origin
			saws.append({"x": snappedf(bo.x, 0.5), "y": snappedf(bo.y, 0.5), "r": snappedf(ba.r, 0.5), "k": key,
				"b": ba.z_index <= 0, "cog": false, "ball": true})
		elif n is OrbitRing.RingLook:
			var ro := _local(n as Node2D).origin
			for rr: float in [OrbitRing.LOOK_R, 12.0]:     # two discs, as RingLook._draw
				saws.append({"x": snappedf(ro.x, 0.5), "y": snappedf(ro.y, 0.5), "r": rr, "k": key, "b": true, "cog": false, "ball": true})
		elif n is Shells.ShellArt:
			var sa := n as Shells.ShellArt
			var so := _local(sa).origin
			var e := {"x": snappedf(so.x, 0.5), "y": snappedf(so.y, 0.5), "r": snappedf(sa.size.x / 2.0, 0.5), "k": key, "b": sa.z_index <= 0,
				"cog": false, "ball": true, "bomb": snappedf(sa.size.y, 0.5), "a": roundf(rad_to_deg(sa.rotation)), "look": sa.look}
			if sa.blast_rect.has_area():
				e["bl"] = [so.x + sa.blast_rect.position.x, so.y + sa.blast_rect.position.y, sa.blast_rect.size.x, sa.blast_rect.size.y, sa.seed_i, snappedf(sa.blast_k, 0.01)]
			saws.append(e)
		elif n.has_method(&"card_paint"):      # Level 046, the rework: the worm, its sand and its belly as the game paints them now
			var wb := DrawRecorder.new()
			n.call(&"card_paint", wb)
			if not wb.ops.is_empty():
				saws.append(_polys(_local(n as Node2D), _stage.width(), wb.ops, key, false))
		elif n is SandBed:              # Batch 17: the sand as the game paints it now (its surface moves), flat polygons
			var sb := DrawRecorder.new()
			(n as SandBed).paint(sb)
			if not sb.ops.is_empty():
				saws.append(_polys(_local(n as Node2D), (n as SandBed).rect.size.x / 2.0, sb.ops, key, false))
		elif n is Spout:                # Batch 17: the pipe mouth and its column of sand
			var so := DrawRecorder.new()
			(n as Spout).paint(so)
			if not so.ops.is_empty():
				saws.append(_polys(_local(n as Node2D), (n as Spout).mouth.size.x, so.ops, key, false))
		elif n is Checkpoint:
			var cp := n as Checkpoint
			var fr := DrawRecorder.new()
			Checkpoint.draw_flag(fr, Vector2.ZERO, cp.up)
			saws.append(_art(_local(cp) * cp.feet, 24.0, fr.ops, key, true))
		elif n is LaunchPad.PadArt:
			var pa := n as LaunchPad.PadArt
			saws.append(_art(_local(pa).origin, pa.width / 2.0, pa.rects(), key, pa.z_index <= 0))
		elif n is Pickup:
			var pk := n as Pickup
			if not pk._dot.visible:
				continue            # already picked up
			var o := _local(pk).origin
			embers.append({"x": pk.pos.x + o.x, "y": pk.pos.y + o.y, "k": key})
		elif n is HiddenPlatform and (n as HiddenPlatform).dot_look and (n as HiddenPlatform).body.is_visible_in_tree():
			var c := (n as HiddenPlatform).platform_rect.get_center() + _local((n as HiddenPlatform).body).origin
			embers.append({"x": c.x, "y": c.y, "k": key})      # a solid cell that looks like a pickup (016·3)
	_edges(t, terrain.slice(0, t.solids.size()), rest)
	if not t.slopes.is_empty():
		terrain = _with_slopes(t, terrain, rest)
	if not poly_solids.is_empty():       # level teeth in or behind a hill: as pieces that the hill is painted over
		spikes = spikes.filter(func(e: Dictionary) -> bool:
			if _z(e.sp) > 0 or _inside(e.r, solid_rects) or not poly_solids.any(func(q: PackedVector2Array) -> bool: return not Geometry2D.intersect_polygons(RectTerrain.rect_poly(e.r), q).is_empty()):
				return true
			slant_teeth.append(_slant_tooth(e.sp, e.k))
			return false)
	for th: Dictionary in slant_teeth:   # a tooth that waits inside the ground is not to be seen
		var tip: Array = th.sl[0][0]
		if not poly_solids.any(func(q: PackedVector2Array) -> bool: return tip.all(func(v: Array) -> bool: return Geometry2D.is_point_in_polygon(Vector2(v[0], v[1]), q))):
			terrain.append_array(_above_ground(th, solid_rects))
	terrain = behind + terrain + poly_pieces
	doors = doors.filter(func(d: Dictionary) -> bool: return not _covered(Rect2(d.x - 15.0, d.y - 48.0, 30, 48), covers))
	if not poly_pieces.is_empty():       # 037·2: a mountain that slides in front of the door
		doors = doors.filter(func(d: Dictionary) -> bool: return not poly_solids.any(func(q: PackedVector2Array) -> bool:
			return Geometry2D.clip_polygons(RectTerrain.rect_poly(Rect2(d.x - 15.0, d.y - 48.0, 30, 48)), q).is_empty()))
	# drop sprites sunk in terrain (hidden rows), then join teeth into rows
	var rows: Array = []
	for s in spikes:
		if _inside(s.r, solid_rects):
			continue
		rows.append(s)
	var p := _stage.player
	var nib := _nib(p)
	var shot := {"frame": frame, "why": why, "fired": fired, "terrain": terrain, "blocks": blocks,
		"spikes": _join_rows(rows), "springs": springs, "doors": doors, "domes": domes, "tiles": tiles,
		"embers": embers, "saws": saws, "oneways": oneways, "nib": nib}
	if not _stage.echoes.is_empty():     # Batch 10: the other Nibs
		shot["echoes"] = _stage.echoes.filter(func(e: EchoNib) -> bool: return not _painted_over(e.nib)).map(func(e: EchoNib) -> Dictionary: return _nib(e.nib))
	if _stage.scrolls():                 # Batch 06: where the camera stands in a room taller than the screen
		shot["view_top"] = snappedf(_stage.view_at(p.global_position.y).position.y, 1.0)
	return shot


## Behind a wall that is only painted (MovingBlock.in_front).
func _painted_over(p: Player) -> bool:
	return _stage.traps().any(func(t: TrapBase) -> bool:
		return t is MovingBlock and (t as MovingBlock).in_front and (t as MovingBlock).body.visible and (t as MovingBlock).current_rect().encloses(p.feet_rect().grow(-4.0)))


func _nib(p: Player) -> Dictionary:
	var pose := "idle"
	if not p.is_on_floor():
		pose = "jump" if p.velocity.y < 0.0 else "fall"
	elif absf(p.velocity.x) > 10.0:
		pose = "run"
	if p.ride != null:
		pose = "run" if p.sprite.animation == &"run" else "idle"
	return {"x": snappedf(p.global_position.x, 0.5), "y": snappedf(p.global_position.y, 0.5), "p": pose,
		"sx": snappedf(p.body_scale.x, 0.01), "sy": snappedf(p.body_scale.y, 0.01), "fl": p.facing < 0,
		"alive": p.is_active(), "gf": p.is_flipped() or absf(p.rotation) > PI / 2.0}.merged(_turned(p.sprite) if absf(p.rotation) <= PI / 2.0 else {})      # turned over (Batch 15, Takeover): he hangs


## Batch 14: a picture that is turned (Nib on a ride: round the middle of his body; a door: round its foot): "tn" degrees clockwise.
func _turned(n: Node2D) -> Dictionary:
	var a := roundf(rad_to_deg(wrapf(_local(n).get_rotation(), -PI, PI)))
	return {"tn": a} if absf(a) >= 1.0 else {}


## A piece drawn from plain rects ([Rect2, Color] around its origin): a saw entry with "art" = [x, y, w, h, colour name].
func _art(at: Vector2, r: float, ops: Array, key: String, is_behind: bool) -> Dictionary:
	var names := {SunsetMint.BODY: "body", SunsetMint.EDGE: "edge", SunsetMint.SURFACE: "surf", SunsetMint.SUN: SUN_HEX}
	var out := []
	for op: Array in ops:
		var q: Rect2 = op[0]
		out.append([q.position.x, q.position.y, q.size.x, q.size.y, names.get(op[1], "body")])
	return {"x": snappedf(at.x, 0.5), "y": snappedf(at.y, 0.5), "r": snappedf(r, 0.5), "k": key, "b": is_behind, "cog": false, "art": out}


## A piece of flat polygons (claws): a saw entry with "pl" = [[points around its origin, colour], ...].
func _polys(xf: Transform2D, r: float, ops: Array, key: String, is_behind: bool) -> Dictionary:
	var out := []
	for op: Array in ops:
		var pts: PackedVector2Array = op[2] if op.size() > 2 else RectTerrain.rect_poly(op[0])
		out.append([Array(pts).map(func(v: Vector2) -> Array: return [snappedf(xf.basis_xform(v).x, 0.1), snappedf(xf.basis_xform(v).y, 0.1)]), "#" + (op[1] as Color).to_html(false).to_upper()])
	return {"x": snappedf(xf.origin.x, 0.5), "y": snappedf(xf.origin.y, 0.5), "r": snappedf(r, 0.5), "k": key, "b": is_behind, "cog": false, "pl": out}


## A sprite that is turned: its picture as flat polygons, one for each run of one colour in a row of art pixels.
func _turned_picture(sp: Sprite2D, key: String) -> Dictionary:
	var img := sp.texture.get_image()
	var sz := img.get_size()
	var o := -Vector2(sz) / 2.0 if sp.centered else Vector2.ZERO
	var ops := []
	for y in sz.y:
		var x := 0
		while x < sz.x:
			var c := img.get_pixel(sz.x - 1 - x if sp.flip_h else x, sz.y - 1 - y if sp.flip_v else y)
			var n := 1
			while x + n < sz.x and img.get_pixel(sz.x - 1 - x - n if sp.flip_h else x + n, sz.y - 1 - y if sp.flip_v else y) == c:
				n += 1
			if c.a > 0.5:
				ops.append([Rect2(o + Vector2(x, y), Vector2(n, 1)), c])
			x += n
	return _polys(_local(sp), sz.y * sp.scale.y / 2.0, ops, key, true)


## The stage child a node belongs to ("PitSp" for a tooth sprite of a static Spikes row).
func _top_name(n: Node) -> String:
	var q := n
	while q.get_parent() and q.get_parent() != _stage:
		q = q.get_parent()
	return String(q.name)


## The layer a piece is really drawn on (z_index adds up along the parents); the terrain is on 1.
func _z(n: CanvasItem) -> int:
	var z := 0
	var q: Node = n
	while q is CanvasItem and q != _stage:
		z += (q as CanvasItem).z_index
		if not (q as CanvasItem).z_as_relative:
			break
		q = q.get_parent()
	return z


func _trap_of(n: Node) -> TrapBase:
	var q := n
	while q and q != _stage:
		if q is TrapBase:
			return q
		q = q.get_parent()
	return null


func _sprite_rect(sp: Sprite2D) -> Rect2:
	var sz := sp.texture.get_size()
	var r := Rect2(-sz / 2.0 if sp.centered else Vector2.ZERO, sz)
	var xf := _local(sp)
	var pts := [xf * r.position, xf * Vector2(r.end.x, r.position.y), xf * r.end, xf * Vector2(r.position.x, r.end.y)]
	var out := Rect2(pts[0], Vector2.ZERO)
	for q in pts:
		out = out.expand(q)
	return Rect2(out.position.round(), out.size.round())


func _spike_dir(sp: Sprite2D) -> String:
	var rot := wrapf(rad_to_deg(_local(sp).get_rotation()), -180.0, 180.0)
	if absf(rot - 90.0) < 5.0:
		return "r"
	if absf(rot + 90.0) < 5.0:
		return "l"
	var flipped := sp.flip_v != (absf(absf(rot) - 180.0) < 5.0)
	return "d" if flipped else "u"


func _hangs(r: Rect2, solids: Array[Rect2]) -> bool:
	for s in solids:
		if absf(s.end.y - r.position.y) < 1.5 and s.position.x < r.end.x and s.end.x > r.position.x:
			return true
	return false


func _inside(r: Rect2, solids: Array[Rect2]) -> bool:
	for s in solids:
		if s.grow(0.5).encloses(r):
			return true
	return false


## Gives every terrain entry the parts of its top ("ts") and underside ("bs") the game draws (RectTerrain.exposed,
## BlockVisual): edges inside the joined mass are hidden; a piece that left its rest place shows all of its own.
func _edges(t: RectTerrain, solids: Array, pieces: Array) -> void:
	var all: Array[Rect2] = []
	var entries: Array = []
	var slopes := _slopes_of(t)
	for e: Dictionary in solids:
		all.append(RectTerrain.bleed_rect(Rect2(e.x, e.y, e.w, e.h), t.world_size, t.bleed, t.world_top))
		entries.append(e)
	for p: Array in pieces:
		if (p[2] as BlockVisual).is_at_rest():
			all.append(RectTerrain.bleed_rect(p[1], t.world_size, t.bleed, t.world_top))
			entries.append(p[0])
		else:
			p[0]["ts"] = [[p[0].x, p[0].x + p[0].w]] if p[0].top else []
			p[0]["bs"] = [[p[0].x, p[0].x + p[0].w]]
	for i in all.size():
		var e: Dictionary = entries[i]
		e["ts"] = RectTerrain.exposed(all, i, true, slopes).map(func(v: Vector2) -> Array: return [v.x, v.y]) if e.y > t.world_top + 0.5 else []
		e["bs"] = RectTerrain.exposed(all, i, false, slopes).map(func(v: Vector2) -> Array: return [v.x, v.y]) if e.y + e.h < t.world_size.y - 0.5 else []


## Recorded draw calls as [[points, colour name], ...].
func _sl(ops: Array) -> Array:
	var names := {SunsetMint.BODY: "body", SunsetMint.EDGE: "edge", SunsetMint.SURFACE: "surf", SunsetMint.DOT_LIGHT: "#3FC6AF", SunsetMint.DOT_DARK: "#17A08C"}
	var out := []
	for op: Array in ops:
		var pts: PackedVector2Array = op[2] if op.size() > 2 else RectTerrain.rect_poly(op[0])
		out.append([Array(pts).map(func(v: Vector2) -> Array: return [snappedf(v.x, 0.1), snappedf(v.y, 0.1)]), names.get(op[1], "body")])
	return out


func _slant_tooth(sp: Sprite2D, key: String) -> Dictionary:
	var sz := sp.texture.get_size()
	var o := -sz / 2.0 if sp.centered else Vector2.ZERO
	var rows := int(sz.y)
	var left := []
	var right := []
	for r in rows:                      # the steps of the tooth: one art pixel wide at the tip, the whole width at the foot
		var w := lerpf(2.0, sz.x, float(r) / maxf(1.0, rows - 1.0))
		for y: float in [r, r + 1.0]:
			var ty := sz.y - y if sp.flip_v else y
			left.push_front(_local(sp) * (o + Vector2((sz.x - w) / 2.0, ty)))
			right.append(_local(sp) * (o + Vector2((sz.x + w) / 2.0, ty)))
	var b := Rect2(left[0], Vector2.ZERO)
	for v: Vector2 in left + right:
		b = b.expand(v)
	return {"x": b.position.x, "y": b.position.y, "w": b.size.x, "h": b.size.y, "top": false, "bot": false, "n": key, "k": key,
		"sl": [[(left + right).map(func(v: Vector2) -> Array: return [snappedf(v.x, 0.1), snappedf(v.y, 0.1)]), "#2B2233"]]}


func _slopes_of(t: RectTerrain) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for poly in t.slopes:
		out.append(Transform2D(0.0, t.position) * poly)
	return out


## Batch 09: one terrain entry per slope with "sl" = [[points, colour name], ...], what the game paints of it (body, dots, mint top). It
## comes after everything it makes one mass with (terrain and pieces at rest) and before the pieces that have moved.
func _with_slopes(t: RectTerrain, terrain: Array, pieces: Array) -> Array:
	var moved := pieces.filter(func(p: Array) -> bool: return not (p[2] as BlockVisual).is_at_rest()).map(func(p: Array) -> Dictionary: return p[0])
	var rects: Array[Rect2] = []
	for r in t.solids:
		rects.append(RectTerrain.bleed_rect(Rect2(r.position + t.position, r.size), t.world_size, t.bleed, t.world_top))
	for r in t.slope_bleeds():
		rects.append(Rect2(r.position + t.position, r.size))
	for p: Array in pieces:
		if (p[2] as BlockVisual).is_at_rest() and _z(p[2]) > 0:
			rects.append(RectTerrain.bleed_rect(p[1], t.world_size, t.bleed, t.world_top))
	var out: Array = terrain.filter(func(e: Dictionary) -> bool: return not e in moved)
	for poly in _slopes_of(t):
		var others: Array[Rect2] = rects.duplicate()
		var rec := DrawRecorder.new()
		RectTerrain.paint_slope_bodies(rec, [poly] as Array[PackedVector2Array])
		RectTerrain.paint_slope_edges(rec, [poly] as Array[PackedVector2Array], others)
		var sl := _sl(rec.ops)
		var b := RectTerrain.poly_box(poly)
		out.append({"x": b.position.x, "y": b.position.y, "w": b.size.x, "h": b.size.y, "top": true, "bot": false, "n": "Terrain", "k": "slope", "sl": sl})
	return out + moved


## The whole rect lies under one piece drawn in front of it (020·1: the door inside the wall's foot).
## 037·2: what is still to be seen of a tooth that goes down into level ground with its hill (the ground is painted over it).
func _above_ground(th: Dictionary, ground: Array[Rect2]) -> Array:
	var left: Array = [PackedVector2Array(th.sl[0][0].map(func(v: Array) -> Vector2: return Vector2(v[0], v[1])))]
	for r in ground:
		var g := RectTerrain.rect_poly(r)
		var next: Array = []
		for q: PackedVector2Array in left:
			next.append_array(Geometry2D.clip_polygons(q, g))
		left = next
	var out: Array = []
	for q: PackedVector2Array in left:
		out.append(th.merged({"sl": [[Array(q).map(func(v: Vector2) -> Array: return [snappedf(v.x, 0.1), snappedf(v.y, 0.1)]), th.sl[0][1]]]}, true))
	return out


func _covered(r: Rect2, covers: Array) -> bool:
	for c in covers:
		var box: Rect2 = (c[1] as Rect2).grow(0.5)
		if [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)].all(func(q: Vector2) -> bool: return box.has_point(c[0] * q)):
			return true
	return false


## Adjacent teeth (same row, same direction, 24 pt apart) → one row {x, y, n, d, k}.
func _join_rows(teeth: Array) -> Array:
	teeth.sort_custom(func(a, b) -> bool:
		if a.d != b.d:
			return a.d < b.d
		if a.k != b.k:
			return a.k < b.k
		var vert: bool = a.d == "r" or a.d == "l"
		var pa: Vector2 = a.r.position
		var pb: Vector2 = b.r.position
		if vert:
			return pa.x < pb.x or (pa.x == pb.x and pa.y < pb.y)
		return pa.y < pb.y or (pa.y == pb.y and pa.x < pb.x))
	var out: Array = []
	for s in teeth:
		var vertical: bool = s.d == "r" or s.d == "l"
		if not out.is_empty():
			var last: Dictionary = out[-1]
			var step: Vector2 = Vector2(0, 24 * int(last.n)) if vertical else Vector2(24 * int(last.n), 0)
			if last.d == s.d and last.k == s.k and Vector2(last.x, last.y) + step == (s.r as Rect2).position:
				last.n += 1
				continue
		out.append({"x": s.r.position.x, "y": s.r.position.y, "n": 1, "d": s.d, "k": s.k})
	return out


func _zones() -> Array:
	var out: Array = []
	for t in _stage.traps():
		for r in t.trigger_rects():
			if r.size.x > 0.0 and r.size.y > 0.0:
				out.append({"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y, "trap": String(t.name)})
	return out
