class_name RectTerrain
extends Node2D
## Static solid terrain from world-space rects (top-left, size). Collision on L1 World.
## Visual: flat gp-terrain with a grass top (draw_terrain); rects touching the world edges/bottom
## bleed outward so wider/taller screens never show a cut-off world (board 34).
## (TileMapLayer is planned once tile art exists; rects match the Level 001 design 1:1.)

@export var solids: Array[Rect2] = []
@export var world_size := Vector2(840, 384)
@export var bleed := 1200.0
@export var world_top := 0.0          ## Batch 06: top of a room taller than the screen (Stage.room_top).
## Phase 4.3: false = no invisible side walls (Stage.open_sides; Nib dies leaving the room sideways).
@export var side_walls := true

func _ready() -> void:
	z_index = 1
	var body := StaticBody2D.new()
	body.name = "Body"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	add_child(body)
	for r in solids:
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = r.size
		cs.shape = s
		cs.position = r.position + r.size / 2.0
		body.add_child(cs)
	# World side walls (invisible) so the player cannot leave the 840 pt stage.
	for x in ([-24.0, world_size.x] if side_walls else []):
		var w := CollisionShape2D.new()
		var ws := RectangleShape2D.new()
		ws.size = Vector2(24, 2000.0 - world_top)
		w.shape = ws
		w.position = Vector2(x + 12, world_size.y - (2000.0 - world_top) / 2.0)
		body.add_child(w)


func visual_rect(r: Rect2) -> Rect2:
	return bleed_rect(r, world_size, bleed, world_top)


## Edge bleed of one solid (static: trap pieces drawn as terrain use the same rule, BlockVisual).
static func bleed_rect(r: Rect2, world: Vector2, amount: float, top := 0.0) -> Rect2:
	var v := r
	if is_equal_approx(r.position.x, 0.0):
		v.position.x -= amount
		v.size.x += amount
	if is_equal_approx(r.end.x, world.x):
		v.size.x += amount
	if r.end.y >= world.y - 0.5:
		v.size.y += amount
	if r.position.y <= top + 0.5:
		# Hangs from the top of the world (ceiling slab): extend upward so its grass top stays
		# off-screen on tall screens instead of showing a grass line along the top edge.
		v.position.y -= amount
		v.size.y += amount
	return v


func _draw() -> void:
	if SunsetMint.active():
		_draw_sunset()
		return
	for r in solids:
		draw_terrain(self, visual_rect(r))


## Sunset Mint (R2.0 Visual Polish Gate): bodies first, then the mint tops and ceiling edges on the
## parts no other solid touches, so joined rects read as one mass. Collision is unchanged.
## `ci` is this node or a DrawRecorder (suite 27 paints the records into an Image).
func _draw_sunset() -> void:
	paint_sunset(self)


func paint_sunset(ci: Object) -> void:
	var vis: Array[Rect2] = []
	for r in solids:
		vis.append(visual_rect(r))
	for i in solids.size():
		SunsetMint.draw_body(ci, vis[i], body_min_y(solids[i], world_top))
	for i in solids.size():
		var r := solids[i]
		if r.position.y > world_top + 0.5:
			for seg in exposed(vis, i, true):
				SunsetMint.draw_top(ci, seg.x, seg.y, r.position.y)
		if r.end.y < world_size.y - 0.5:
			for seg in exposed(vis, i, false):
				SunsetMint.draw_bottom_edge(ci, seg.x, seg.y, r.end.y)


## First y where a solid's body may show pixel dots (none just under a walkable top).
static func body_min_y(r: Rect2, top := 0.0) -> float:
	return r.position.y + SunsetMint.TOP_CLEAR if r.position.y > top + 0.5 else -INF


## x-intervals (Vector2(x0, x1)) of rect i's top (or bottom) edge that no other rect touches.
static func exposed(rects: Array[Rect2], i: int, top: bool) -> Array[Vector2]:
	var r := rects[i]
	var y := r.position.y if top else r.end.y
	var segs: Array[Vector2] = [Vector2(r.position.x, r.end.x)]
	for j in rects.size():
		if j == i:
			continue
		var o := rects[j]
		# Another rect covers this edge if it spans across y (touching from the open side or overlapping).
		var covers := (o.position.y < y - 0.5 and o.end.y >= y - 0.5) if top else (o.position.y <= y + 0.5 and o.end.y > y + 0.5)
		if not covers:
			continue
		var next: Array[Vector2] = []
		for s in segs:
			if o.end.x <= s.x or o.position.x >= s.y:
				next.append(s)
				continue
			if o.position.x > s.x:
				next.append(Vector2(s.x, o.position.x))
			if o.end.x < s.y:
				next.append(Vector2(o.end.x, s.y))
		segs = next
	return segs


## Bright Hills: flat earth, a 6 pt grass top and a 2 pt light grass line on every walkable top.
## Flat colour only (no gradient, shadow or bevel). Thin rects (< 8 pt) are all grass.
const GRASS := 6.0
const GRASS_LINE := 2.0

static func draw_terrain(ci: CanvasItem, v: Rect2) -> void:
	ci.draw_rect(v, UiTheme.C.gp_terrain)
	var g := minf(GRASS, v.size.y)
	ci.draw_rect(Rect2(v.position, Vector2(v.size.x, g)), UiTheme.C.gp_terrain_edge)
	ci.draw_rect(Rect2(v.position, Vector2(v.size.x, minf(GRASS_LINE, g))), UiTheme.C.gp_terrain_light)
