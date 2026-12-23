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
		v._peers = []
		for j in pieces.size():
			# Peers count only when they are seen at rest (a start-hidden pillar is not there yet).
			if j != i and pieces[j].is_visible_in_tree():
				v._peers.append([pieces[j], RectTerrain.bleed_rect(rest[j], v._world, v._bleed, v._world_top)])
		v._linked = true
		v._at_rest = true
		v._base_z = v.z_index if not v._plug else v._base_z
		var r_rest := rest[i]
		v._plug = v._base_z < 1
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
		var here := (_stage.global_transform.affine_inverse() * global_transform).origin
		var r := here.is_equal_approx(_rest)
		if r != _at_rest:
			_at_rest = r
			_apply_z()
			queue_redraw()
			for pr: Array in _peers:
				if is_instance_valid(pr[0]):
					(pr[0] as BlockVisual).queue_redraw()
		elif not _at_rest and not body_rect().is_equal_approx(shown):
			queue_redraw()        # it reached or left a room edge on its way: the old bleed must not travel with it


func _apply_z() -> void:
	if _plug:
		z_index = 1 if _at_rest else _base_z


func is_at_rest() -> bool:
	return _at_rest


func _draw() -> void:
	if _linked:
		shown = body_rect()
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
		if is_instance_valid(pv) and pv._at_rest and pv.is_visible_in_tree():
			all.append(pr[1])
	# at rest it ends under the screen; once it has left, all of it is drawn: the cut end of a pillar that rises would come into view
	SunsetMint.draw_body(ci, vr, RectTerrain.body_min_y(r, _world_top), SunsetMint.DOT_MAX_Y if _at_rest else INF)
	var whole: Array[Vector2] = [Vector2(vr.position.x, vr.end.x)]
	if r.position.y > _world_top + 0.5 and (top or _at_rest):
		for seg in (RectTerrain.exposed(all, 0, true) if _at_rest else whole):
			SunsetMint.draw_top(ci, seg.x, seg.y, r.position.y)
	if vr.end.y < _world.y - 0.5 or not (_at_rest or bleed_moving):
		for seg in (RectTerrain.exposed(all, 0, false) if _at_rest else whole):
			SunsetMint.draw_bottom_edge(ci, seg.x, seg.y, r.end.y)
	if not _at_rest:
		return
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


## Forwards draw_rect to a CanvasItem (or DrawRecorder) moved by `o`.
class Shift:
	var ci: Object
	var o: Vector2

	func _init(target: Object, off: Vector2) -> void:
		ci = target
		o = off

	func draw_rect(r: Rect2, c: Color, _filled := true, _width := -1.0, _aa := false) -> void:
		ci.draw_rect(Rect2(r.position + o, r.size), c)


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
