class_name BlockVisual
extends Node2D
## Draws one block for moving / animated pieces.
##   terrain (default)  same look as RectTerrain: a trap floor is indistinguishable from real floor.
##   stone              gp-block with a 2 pt ink edge and four rivets: an honest moving object
##                      (moving_block, falling slab), board 46.
## Cracks are the collapsing-floor tell and memory mark: two short sky-coloured strokes per tile
## (the pattern of the design boards).
##
## Visual Trap Consistency (Sunset Mint, after the user's R4 play): a terrain-look piece is drawn as
## if its REST rect were one more solid of the stage's RectTerrain. Stage._ready links every piece
## to the terrain (link_stage); while the piece sits at its rest place it then
##   - draws the mint top and the underside edge only where the joined terrain would (a block hanging
##     under the roof has no top of its own; a wall standing on the floor has no edge at its foot),
##   - bleeds like terrain (room edges and bottom), with the same dot rule,
##   - paints over the terrain's own top / underside edge where the joined mass would hide it
##     ("covers": the floor line under a wall, the roof edge over a hanging block).
## Once it leaves its rest place (it was triggered: dropping, rising, sliding) it is drawn as its own
## block: full top, own underside edge, no covers. Nothing here touches collision, hazards or timing.

const CRACK_A := [Vector2(4, 2), Vector2(9, 9), Vector2(7, 14), Vector2(12, 20)]
const CRACK_B := [Vector2(16, 3), Vector2(19, 8), Vector2(15, 13)]

@export var rect := Rect2()
@export var bleed_bottom := 1200.0
@export var bleed_moving := true     ## false: no bleed past the room once it has left its rest place (RotatingBody).
@export var stone := false
@export var top := true              ## false: a piece of roof (never a walkable mint top of its own).
## Batch 03: the one nub look (SunsetMint.draw_nub: a small rounded piece of the terrain material) of the buttons,
## switch bumps and turn stubs; never linked to the terrain. nub_base = the side touching the terrain; (0, 0) =
## auto: a wider than tall piece stands on a floor, a taller one sits on the nearer room side's face (worked out
## from where the piece is now, so a button that jumps walls turns with it).
@export var nub := false
@export var nub_base := Vector2.ZERO
@export var switch := false         ## a nub Nib presses (not solid): the one switch look, SunsetMint.draw_switch.
## Batch 05: other looks in the terrain colours, never linked to the terrain (they are seen for what they are).
##   LINE     a dashed one-way line (SunsetMint.draw_oneway), for a line that can act (HiddenPlatform.line_look)
##   CANNON   the block on a small foot with a muzzle of reference L23, facing `facing` (scenery: MovingBlock.cannon)
enum Look { BLOCK, LINE, CANNON }
@export var look: Look = Look.BLOCK
@export var facing := 1
var cracks := false

## Link to the stage terrain (set by link_stage; stage coordinates). Unlinked pieces keep the plain
## draw_block look (tests and legacy callers that build a BlockVisual alone).
var _linked := false
var _stage: Node2D
var _rest := Vector2.ZERO            ## This node's origin in stage coords at rest.
var _ctx: Array[Rect2] = []          ## Other solids as drawn (bled): terrain + other pieces at rest.
var _terrain: Array[Rect2] = []      ## Terrain solids (raw) whose edges a piece may cover.
var _world := Vector2.ZERO
var _world_top := 0.0
var _bleed := 1200.0
var _at_rest := true
## The body rect of the picture on the screen (set by _draw only): a moving piece whose bleed changes is drawn again.
var shown := Rect2()
## A behind-terrain piece (z 0) whose rest rect plugs a hole of the terrain (it overlaps no terrain solid): at rest it
## is drawn level with the terrain (z 1), so its covers hide the hole's edges (019·5 niches, owner's Manual QA
## 2026-12-19: the edges above and below each closed niche showed where it would open). Once it leaves its rest
## place it goes back behind the terrain. A piece hidden inside a wall is not a plug and never changes.
var _plug := false
var _base_z := 1
## Peers (other terrain-look pieces) with their rest rects: they join this piece's mass only while they are at rest
## (018·2, owner's Manual QA 2026-12-19: once the bump was pushed off, the slot tile under it still drew no top of
## its own, and the gap in the floor line showed where the slot is).
var _peers: Array = []          ## [BlockVisual, Rect2 bled rest rect]
var polys: Array[PackedVector2Array] = []        ## Batch 09: a piece made of convex polygons instead of `rect` (its own coords).
var _rest_polys: Array[PackedVector2Array] = []
## polys, on the way: the pieces that touch no other ground are painted once and go along with the node; those that do are painted anew at every
## step by the child _near (037·5: a whole ceiling painted at every step took the phone down to 38 frames a second).
enum Part { ALL, FAR, NEAR }
var _look: Array = []        ## What the FAR picture on the screen was painted for (_look_of).
var _near: Node2D
var _dots: Array = []        ## RectTerrain.slope_dots of each polygon at the rest place, worked out once.
var _slopes: Array[PackedVector2Array] = []      ## Batch 09: the slopes of the terrain, stage coords.


func _ready() -> void:
	z_index = 1
	if nub:
		set_notify_transform(true)


## Links every terrain-look BlockVisual under `stage` to its RectTerrain (called once from
## Stage._ready, when every trap has built its pieces at rest).
static func link_stage(stage: Node2D) -> void:
	var terrain: RectTerrain = null
	for c in stage.get_children():
		if c is RectTerrain:
			terrain = c
			break
	if terrain == null:
		return
	var pieces: Array[BlockVisual] = []
	_collect(stage, pieces)
	var to_stage := stage.global_transform.affine_inverse()
	var t_off := (to_stage * terrain.global_transform).origin
	var raw: Array[Rect2] = []
	for r in terrain.solids:
		raw.append(Rect2(r.position + t_off, r.size))
	var slopes: Array[PackedVector2Array] = []
	for poly in terrain.slopes:
		slopes.append(Transform2D(0.0, t_off) * poly)
	var rest: Array[Rect2] = []
	for v in pieces:
		v._rest = (to_stage * v.global_transform).origin
		rest.append(Rect2(v.rect.position + v._rest, v.rect.size))
	for i in pieces.size():
		var v := pieces[i]
		v._stage = stage
		v._world = terrain.world_size
		v._world_top = terrain.world_top
		v._bleed = terrain.bleed
		v._terrain = raw
		v._ctx = []
		for r in raw:
			v._ctx.append(RectTerrain.bleed_rect(r, v._world, v._bleed, v._world_top))
		for r in terrain.slope_bleeds():
			v._ctx.append(Rect2(r.position + t_off, r.size))
		v._slopes = slopes
		v._peers = []
		for j in pieces.size():
			# Peers count only when they are seen at rest (a start-hidden pillar is not there yet).
			if j != i and pieces[j].is_visible_in_tree():
				v._peers.append([pieces[j], RectTerrain.bleed_rect(rest[j], v._world, v._bleed, v._world_top)])
		v._linked = true
		v._rest_polys = v.polys
		v._at_rest = true
		v._base_z = v.z_index if not v._plug else v._base_z
		var r_rest := rest[i]
		v._plug = v._base_z < 1 and v.polys.is_empty()
		for r in raw:
			if r.intersection(r_rest).get_area() > 0.25:
				v._plug = false
				break
		v._apply_z()
		v.set_notify_transform(true)
		v.queue_redraw()


## Debug QA only (PerfTrace "vis" captures): draws every piece under `stage` the way it was drawn
## before the Visual Trap Consistency fix (unlinked draw_block, no stub pieces), for before/after shots.
static func unlink_stage(stage: Node2D) -> void:
	var pieces: Array[BlockVisual] = []
	_collect(stage, pieces)
	for v in pieces:
		v._linked = false
		v.set_notify_transform(false)
		if v.name == &"Stub":
			v.visible = false
		v.queue_redraw()


## Undoes unlink_stage.
static func relink_stage(stage: Node2D) -> void:
	var pieces: Array[BlockVisual] = []
	_collect(stage, pieces)
	for v in pieces:
		if v.name == &"Stub":
			v.visible = true
	link_stage(stage)


static func _collect(n: Node, out: Array[BlockVisual]) -> void:
	for c in n.get_children():
		if c is BlockVisual and not (c as BlockVisual).stone and not (c as BlockVisual).nub and (c as BlockVisual).look == Look.BLOCK:
			out.append(c)
		_collect(c, out)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and nub:
		queue_redraw()
		return
	if what == NOTIFICATION_TRANSFORM_CHANGED and _linked and is_instance_valid(_stage):
		if _check_rest():
			pass
		elif not polys.is_empty():
			_moved_polys()
		elif not _at_rest and not body_rect().is_equal_approx(shown):
			queue_redraw()        # it reached or left a room edge on its way: the old bleed must not travel with it


## Has it left its rest place, or come back to it? True = that has just changed.
func _check_rest() -> bool:
	if not _linked or not is_instance_valid(_stage):
		return false
	var r := _here().is_equal_approx(_rest) and polys == _rest_polys
	if r == _at_rest:
		return false
	_at_rest = r
	_apply_z()
	queue_redraw()
	for pr: Array in _peers:
		if is_instance_valid(pr[0]):
			(pr[0] as BlockVisual).queue_redraw()
			(pr[0] as BlockVisual)._redraw_near()
	return true


func _apply_z() -> void:
	if _plug:
		z_index = 1 if _at_rest else _base_z


func is_at_rest() -> bool:
	return _at_rest


func _draw() -> void:
	if _linked:
		shown = body_rect()
	if _in_layers():
		var here := _here()
		_look = _look_of(here, _touching(_own_at(here)))
		_paint_polys(self, Part.FAR)
		return
	_look = []
	paint(self)


## Draws the block on `ci` (this node, or a DrawRecorder in the headless visual tests).
func paint(ci: Object) -> void:
	if nub:
		if switch:
			SunsetMint.draw_switch(ci, rect, base_side())
		else:
			SunsetMint.draw_nub(ci, rect, base_side())
		return
	if look == Look.LINE:
		SunsetMint.draw_oneway(ci, Rect2(rect.position, Vector2(rect.size.x, 6)))
		return
	if look == Look.CANNON:
		draw_cannon(ci, rect, facing)
		return
	if not polys.is_empty():
		if SunsetMint.active():
			_paint_polys(ci)
		else:
			for q in polys:
				SunsetMint.draw_poly(ci, q, UiTheme.C.gp_terrain)
		return
	if SunsetMint.active():
		if stone:
			SunsetMint.draw_mover(ci, rect)
		elif _linked:
			_paint_as_terrain(ci)
		else:
			var v := rect
			if v.end.y >= 383.5:
				v.size.y += bleed_bottom
			SunsetMint.draw_block(ci, v)
		if cracks:
			draw_cracks(ci, rect, SunsetMint.SKY)
		return
	var v2 := rect
	if v2.end.y >= 383.5:
		v2.size.y += bleed_bottom
	if stone:
		draw_stone(self, rect)
	else:
		RectTerrain.draw_terrain(self, v2)
	if cracks:
		draw_cracks(self, rect, UiTheme.C.gp_bg)


## nub: the side of the piece that touches its terrain (SunsetMint.draw_nub `base`).
func base_side() -> Vector2i:
	if nub_base != Vector2.ZERO:
		return Vector2i(nub_base)
	if rect.size.x >= rect.size.y:
		return Vector2i(0, 1)
	var p := get_parent()
	while p != null and not p is Stage:
		p = p.get_parent()
	var cx := (global_transform * rect.get_center()).x
	if p is Stage:
		cx = ((p as Node2D).global_transform.affine_inverse() * global_transform * rect.get_center()).x
	return Vector2i(-1, 0) if cx < Stage.ROOM.x / 2.0 else Vector2i(1, 0)


## The body as drawn (this node's coords): the rest rect bled like terrain, or, once it has moved, bled only past the room edges the
## piece still touches where it is now: the tail of a pillar that hung from above the room stayed up there as a false column
## after it dropped into its slot (020·4, owner's Manual QA 2026-12-19: Nib walked "through" it).
func body_rect() -> Rect2:
	var r := Rect2(rect.position + _rest, rect.size)       # rest rect, stage coords
	if not _at_rest and not (bleed_moving and is_instance_valid(_stage)):
		return rect
	var d := Vector2.ZERO
	if not _at_rest:
		d = (_stage.global_transform.affine_inverse() * global_transform).origin - _rest
	var cur := RectTerrain.bleed_rect(Rect2(r.position + d, r.size), _world, _bleed, _world_top)
	return Rect2(cur.position - d - _rest, cur.size)


## The RectTerrain look of this piece (see the class comment). Everything is worked out and drawn in
## stage coords (the dot and notch grids belong to the world) through a proxy that moves it local.
func _paint_as_terrain(target: Object) -> void:
	var ci := Shift.new(target, -_rest)
	var r := Rect2(rect.position + _rest, rect.size)       # rest rect, stage coords
	var vr := body_rect()
	vr.position += _rest
	var all: Array[Rect2] = [vr]
	all.append_array(_ctx)
	for pr: Array in _peers:
		var pv: BlockVisual = pr[0]
		if is_instance_valid(pv) and pv._at_rest and pv.polys.is_empty() and pv.is_visible_in_tree():
			all.append(pr[1])
	# at rest it ends under the screen; once it has left, all of it is drawn: the cut end of a pillar that rises would come into view
	SunsetMint.draw_body(ci, vr, RectTerrain.body_min_y(r, _world_top), SunsetMint.DOT_MAX_Y if _at_rest else INF)
	# Batch 09: a piece at rest in or beside a slope: the slope is painted again over it, as one mass with it
	var near := vr.grow_individual(0.0, SunsetMint.SURFACE_H + SunsetMint.NOTCH, 0.0, SunsetMint.SURFACE_H + SunsetMint.NOTCH)
	var by: Array[PackedVector2Array] = []
	if _at_rest:
		by.assign((_slopes + _peer_polys()).filter(func(q: PackedVector2Array) -> bool: return RectTerrain.poly_box(q).grow(0.5).intersects(near)))
	if not by.is_empty():
		RectTerrain.paint_slope_bodies(ci, by, near, all)
	var whole: Array[Vector2] = [Vector2(vr.position.x, vr.end.x)]
	if r.position.y > _world_top + 0.5 and (top or _at_rest):
		for seg in (RectTerrain.exposed(all, 0, true, by) if _at_rest else whole):
			SunsetMint.draw_top(ci, seg.x, seg.y, r.position.y)
	if vr.end.y < _world.y - 0.5 or not (_at_rest or bleed_moving):
		for seg in (RectTerrain.exposed(all, 0, false, by) if _at_rest else whole):
			SunsetMint.draw_bottom_edge(ci, seg.x, seg.y, r.end.y)
	if not _at_rest:
		return
	if not by.is_empty():
		RectTerrain.paint_slope_edges(ci, by, all, near, Vector2(_world_top, _world.y))
	# Covers: terrain edges the joined mass would not draw, repainted as that terrain's body (+ dots).
	for t in _terrain:
		var tv := RectTerrain.bleed_rect(t, _world, _bleed, _world_top)
		var x0 := maxf(t.position.x, vr.position.x)
		var x1 := minf(t.end.x, vr.end.x)
		if x1 - x0 < 0.5:
			continue
		var y := t.position.y
		if y > _world_top + 0.5 and vr.position.y < y - 0.5 and vr.end.y >= y - 0.5:
			_cover(ci, Rect2(x0, y, x1 - x0, SunsetMint.SURFACE_H + SunsetMint.NOTCH).intersection(tv), t, vr, r)
		var yb := t.end.y
		if yb < _world.y - 0.5 and vr.position.y <= yb + 0.5 and vr.end.y > yb + 0.5:
			_cover(ci, Rect2(x0, yb - SunsetMint.EDGE_H, x1 - x0, SunsetMint.EDGE_H).intersection(tv), t, vr, r)


## Repaints `band` (an edge of terrain `t`) as plain body. Dots follow the body that is on top there: this piece's
## own rule inside it (020·1: a tall wall over a floor), the terrain's rule beside it.
func _cover(ci: Object, band: Rect2, t: Rect2, vr: Rect2, r: Rect2) -> void:
	if not band.has_area():
		return
	ci.draw_rect(band, SunsetMint.BODY)
	var y0 := clampf(vr.position.y, band.position.y, band.end.y)
	var y1 := clampf(vr.end.y, band.position.y, band.end.y)
	for part: Array in [[band.position.y, y0, t], [y0, y1, r], [y1, band.end.y, t]]:
		var area := Rect2(band.position.x, part[0], band.size.x, part[1] - part[0])
		if area.has_area():
			for d in SunsetMint.dot_rects(area, RectTerrain.body_min_y(part[2], _world_top)):
				ci.draw_rect(d[0], d[1])


## Batch 09: the polygons of this piece (its own coords) have changed: a block that changes its shape.
func set_polys(v: Array[PackedVector2Array]) -> void:
	if v != polys:
		_dots = []
	polys = v
	_check_rest()
	queue_redraw()
	_redraw_near()


func _here() -> Vector2:
	return (_stage.global_transform.affine_inverse() * global_transform).origin if is_instance_valid(_stage) else position


## The polygon pieces of the stage that wait at their places, stage coords.
func _peer_polys() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for pr: Array in _peers:
		var pv: BlockVisual = pr[0]
		if is_instance_valid(pv) and pv._at_rest and pv.is_visible_in_tree():
			for q in pv.polys:
				out.append(Transform2D(0.0, pv._rest) * q)
	return out


func _in_layers() -> bool:
	return not polys.is_empty() and _linked and not _at_rest and is_instance_valid(_stage) and SunsetMint.active()


func _moved_polys() -> void:
	if not _in_layers():
		queue_redraw()
		return
	var here := _here()
	var touch := _touching(_own_at(here))
	if _look.is_empty() or _look != _look_of(here, touch):
		queue_redraw()
	else:
		shown = body_rect()        # what is on the screen is still right here: _look says so
		if touch.is_empty():
			return                 # the picture goes along with the node as it is
	_redraw_near()


func _redraw_near() -> void:
	if polys.is_empty() or not _linked:
		return
	if _near == null:
		_near = Node2D.new()
		_near.name = "Near"
		add_child(_near)
		_near.draw.connect(func() -> void:
			if _in_layers():
				_paint_polys(_near, Part.NEAR))
	_near.queue_redraw()


## What the FAR picture depends on, and not on the place alone: which pieces touch other ground ([0]), what goes on outside the room (in own
## coords) and which pieces reach the room's top or bottom.
func _look_of(at: Vector2, touch: Array[int]) -> Array:
	var own := _own_at(at)
	var out := [touch]
	for b in RectTerrain.bleeds_of(own, _world, _bleed, _world_top):
		out.append(Rect2((b.position - at).snappedf(0.01), b.size.snappedf(0.01)))
	for q in own:
		var b := RectTerrain.poly_box(q)
		out.append(int(b.position.y <= _world_top + 0.5) + 2 * int(b.end.y >= _world.y - 0.5))
	return out


func _own_at(at: Vector2) -> Array[PackedVector2Array]:
	var own: Array[PackedVector2Array] = []
	for q in polys:
		own.append(Transform2D(0.0, at) * q)
	return own


## The other rects of the ground as they are now, stage coords.
func _rects_now() -> Array[Rect2]:
	var rects: Array[Rect2] = _ctx.duplicate()
	for pr: Array in _peers:
		var pv: BlockVisual = pr[0]
		if is_instance_valid(pv) and pv._at_rest and pv.polys.is_empty() and pv.is_visible_in_tree():
			rects.append(pr[1])
	return rects


## Which of the polygons (stage coords) lie in, on or under other ground. Side by side at an upright face does not count: no edge changes there.
func _touching(own: Array[PackedVector2Array]) -> Array[int]:
	var out: Array[int] = []
	var all := RectTerrain.poly_box(own[0])
	var boxes: Array[Rect2] = []
	for q in own:
		boxes.append(RectTerrain.poly_box(q).grow_individual(-0.1, 0.3, -0.1, 0.3))
		all = all.merge(boxes[-1])
	var ground: Array[PackedVector2Array] = []
	for r in _rects_now():
		if r.intersects(all):
			ground.append(RectTerrain.rect_poly(r))
	ground.append_array(_slopes)
	ground.append_array(_peer_polys())
	for g in ground:
		var b := RectTerrain.poly_box(g)
		if not b.intersects(all):
			continue
		for i in own.size():
			if boxes[i].intersects(b) and not out.has(i) and _meets(own[i], g):
				out.append(i)
	out.sort()
	return out


static func _meets(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for dy: float in [0.3, -0.3]:
		for c in Geometry2D.intersect_polygons(Transform2D(0.0, Vector2(0, dy)) * a, b):
			if SunsetMint.area(c) > 0.05:
				return true
	return false


## A piece made of polygons: always one mass with the ground it touches, at rest and on its way (a hill that slides over a floor or sinks
## into it has no line at its foot). Its dots go along with it.
## `part`: FAR and NEAR together give the picture of ALL (suite 47 compares them).
func _paint_polys(target: Object, part := Part.ALL) -> void:
	var at := _here()
	var ci := Shift.new(target, -at)
	var own := _own_at(at)
	var room := Vector2(_world_top, _world.y)
	var out := RectTerrain.bleeds_of(own, _world, _bleed, _world_top) if _linked else ([] as Array[Rect2])
	if _dots.size() != own.size():
		_dots = own.map(func(q: PackedVector2Array) -> Array: return RectTerrain.slope_dots(Transform2D(0.0, _rest - at) * q))
	var mine := own
	var dots := _dots
	var rects: Array[Rect2] = []
	var others: Array[PackedVector2Array] = []
	if part == Part.ALL:
		rects = _rects_now()
		others = _slopes + _peer_polys()
	else:
		var touch := _touching(own)
		mine = []
		dots = []
		for i in own.size():
			if touch.has(i) == (part == Part.NEAR):
				mine.append(own[i])
				dots.append(_dots[i])
		if part == Part.FAR:           # what goes on outside the room, of the touching pieces too: large, and the same at every step
			for r in out:
				SunsetMint.draw_body(ci, r, RectTerrain.body_min_y(r, _world_top))
		if mine.is_empty():
			return
	var deep := SunsetMint.SURFACE_H + SunsetMint.NOTCH
	var box := RectTerrain.poly_box(mine[0])
	for q in mine:
		box = box.merge(RectTerrain.poly_box(q))
	box = box.grow(deep)
	if part == Part.NEAR:
		var wide := box.grow(deep)          # also what lies under the edges at the rim of the box
		rects = _rects_now().filter(func(r: Rect2) -> bool: return r.intersects(wide))
		others = (_slopes + _peer_polys()).filter(func(q: PackedVector2Array) -> bool: return RectTerrain.poly_box(q).intersects(wide))
		own = own.filter(func(q: PackedVector2Array) -> bool: return RectTerrain.poly_box(q).intersects(wide))
	RectTerrain.paint_slope_bodies(ci, mine, Rect2(), rects, at - _rest, dots)
	if part == Part.ALL:
		for r in out:
			SunsetMint.draw_body(ci, r, RectTerrain.body_min_y(r, _world_top))
	if part == Part.FAR:
		RectTerrain.paint_slope_edges(ci, mine + own.filter(func(q: PackedVector2Array) -> bool: return not mine.has(q)), out, Rect2(), room, mine.size())
		return
	# edges of the ground that this piece covers now, painted as plain ground again
	for i in rects.size():
		var r := rects[i]
		if not mine.any(func(q: PackedVector2Array) -> bool: return RectTerrain.poly_box(q).grow(1.0).intersects(r)):
			continue        # it covers nothing of it
		for top: bool in [true, false]:
			if (r.position.y <= _world_top + 0.5) if top else (r.end.y >= _world.y - 0.5):
				continue
			# what this piece itself covers, whatever its peers cover: of two in the same place (037·2) each would leave the line to the other
			var now := RectTerrain.exposed(rects, i, top, _slopes + mine)
			for seg in RectTerrain.exposed(rects, i, top, _slopes):
				var hid: Array[Vector2] = [seg]
				for n in now:
					hid = RectTerrain._cut(hid, n.x, n.y)
				for h in hid:
					var band := Rect2(h.x, r.position.y, h.y - h.x, deep) if top else Rect2(h.x, r.end.y - SunsetMint.EDGE_H, h.y - h.x, SunsetMint.EDGE_H)
					band = band.intersection(r)
					ci.draw_rect(band, SunsetMint.BODY)
					for d in SunsetMint.dot_rects(band, RectTerrain.body_min_y(r, _world_top)):
						ci.draw_rect(d[0], d[1])
	RectTerrain.cover_slope_edges(ci, others, mine, rects, room)
	rects.append_array(out)
	if part == Part.ALL:
		RectTerrain.paint_slope_edges(ci, others + own, rects, box, room)
		return
	# only of the ground this piece lies in or on: over the rest nothing has been painted
	var met: Array[PackedVector2Array] = []
	var clear: Array[PackedVector2Array] = []
	for o in others:
		(met if mine.any(func(q: PackedVector2Array) -> bool: return _meets(q, o)) else clear).append(o)
	RectTerrain.paint_slope_edges(ci, met + own + clear, rects, box, room, met.size() + own.size())


## Forwards draw_rect to a CanvasItem (or DrawRecorder) moved by `o`.
class Shift:
	var ci: Object
	var o: Vector2

	func _init(target: Object, off: Vector2) -> void:
		ci = target
		o = off

	func draw_rect(r: Rect2, c: Color, _filled := true, _width := -1.0, _aa := false) -> void:
		ci.draw_rect(Rect2(r.position + o, r.size), c)

	func draw_colored_polygon(q: PackedVector2Array, c: Color) -> void:
		ci.draw_colored_polygon(Transform2D(0.0, o) * q, c)


## The cannon of reference L23: a terrain-coloured body on a small foot, its open muzzle on the `dir` side.
static func draw_cannon(ci: Object, r: Rect2, dir: int) -> void:
	var foot := 6.0
	var body := Rect2(r.position, Vector2(r.size.x, r.size.y - foot))
	ci.draw_rect(Rect2(r.get_center().x - 9.0, body.end.y, 18.0, foot), SunsetMint.EDGE)
	ci.draw_rect(body, SunsetMint.EDGE)
	ci.draw_rect(body.grow(-3.0), SunsetMint.BODY)
	ci.draw_rect(Rect2(body.position, Vector2(body.size.x, 3.0)), SunsetMint.SURFACE)
	var mx := body.end.x - 9.0 if dir > 0 else body.position.x
	ci.draw_rect(Rect2(mx, body.position.y + 6.0, 9.0, body.size.y - 12.0), SunsetMint.EDGE)
	ci.draw_rect(Rect2(mx - 6.0 if dir > 0 else mx + 9.0, body.position.y + 3.0, 6.0, body.size.y - 6.0), SunsetMint.SURFACE)


static func draw_stone(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, UiTheme.C.gp_block_edge)
	ci.draw_rect(r.grow(-2.0), UiTheme.C.gp_block)
	for f: Vector2 in [Vector2(0.18, 0.18), Vector2(0.82, 0.18), Vector2(0.18, 0.82), Vector2(0.82, 0.82)]:
		var c := r.position + Vector2(r.size.x * f.x, minf(r.size.y * f.y, r.size.y - 6.0))
		ci.draw_rect(Rect2(c - Vector2(2, 2), Vector2(4, 4)), UiTheme.C.gp_bg)


static func draw_cracks(ci: Object, r: Rect2, col: Color) -> void:
	var n := maxi(1, int(round(r.size.x / 24.0)))
	for i in n:
		var o := r.position + Vector2(i * 24, 0)
		for path: Array in [CRACK_A, CRACK_B]:
			var pts := PackedVector2Array()
			for p: Vector2 in path:
				pts.append(o + p)
			ci.draw_polyline(pts, col, 2.0)


func set_cracks(on: bool) -> void:
	cracks = on
	queue_redraw()
