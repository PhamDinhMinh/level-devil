class_name RectTerrain
extends Node2D
## Static solid terrain from world-space rects (top-left, size). Collision on L1 World.
## Visual: flat gp-terrain with a grass top (draw_terrain); rects touching the world edges/bottom
## bleed outward so wider/taller screens never show a cut-off world (board 34).
## (TileMapLayer is planned once tile art exists; rects match the Level 001 design 1:1.)

@export var solids: Array[Rect2] = []
## Batch 09 (reference L37): ground with a sloping top, one convex polygon each (stage coords, any winding), solid on the same body as the
## rects. Its look, its place in the validator and the walk on it (PlayerTuning.slope_speed) follow from the points. Empty (default) = off.
@export var slopes: Array[PackedVector2Array] = []
@export var world_size := Vector2(840, 384)
@export var bleed := 1200.0
@export var world_top := 0.0          ## Batch 06: top of a room taller than the screen (Stage.room_top).
## Phase 4.3: false = no invisible side walls (Stage.open_sides; Nib dies leaving the room sideways).
@export var side_walls := true

const SLOPES := &"slope_terrain"      ## Group of every terrain that has slopes (Player._slope_run).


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
	for poly in slopes:
		var cs := CollisionShape2D.new()
		var s := ConvexPolygonShape2D.new()
		s.points = poly
		cs.shape = s
		body.add_child(cs)
	if not slopes.is_empty():
		add_to_group(SLOPES)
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
	for r in slope_bleeds():
		draw_terrain(self, r)
	for poly in slopes:
		draw_colored_polygon(poly, UiTheme.C.gp_terrain)
		for e in slope_edges(poly, true):
			for g: Array in [[GRASS, UiTheme.C.gp_terrain_edge], [GRASS_LINE, UiTheme.C.gp_terrain_light]]:
				for q in Geometry2D.intersect_polygons(SunsetMint.slope_band(e[0], e[1], 0.0, g[0]), poly):
					SunsetMint.draw_poly(self, q, g[1])


## Sunset Mint (R2.0 Visual Polish Gate): bodies first, then the mint tops and ceiling edges on the
## parts no other solid touches, so joined rects read as one mass. Collision is unchanged.
## `ci` is this node or a DrawRecorder (suite 27 paints the records into an Image).
func _draw_sunset() -> void:
	paint_sunset(self)


func paint_sunset(ci: Object) -> void:
	var raw: Array[Rect2] = solids.duplicate()
	var vis: Array[Rect2] = []
	for r in solids:
		vis.append(visual_rect(r))
	for r in slope_bleeds():
		raw.append(r)
		vis.append(r)
	paint_slope_bodies(ci, slopes)
	for i in raw.size():
		SunsetMint.draw_body(ci, vis[i], body_min_y(raw[i], world_top))
	for i in raw.size():
		var r := raw[i]
		if r.position.y > world_top + 0.5:
			for seg in exposed(vis, i, true, slopes):
				SunsetMint.draw_top(ci, seg.x, seg.y, r.position.y)
		if r.end.y < world_size.y - 0.5:
			for seg in exposed(vis, i, false, slopes):
				SunsetMint.draw_bottom_edge(ci, seg.x, seg.y, r.end.y)
	paint_slope_edges(ci, slopes, vis, Rect2(), Vector2(world_top, world_size.y))


## ---- slopes (Batch 09) ------------------------------------------------------------------------------------------------------
## Everything here gives nothing for a stage without slopes. `clip` (BlockVisual): only what lies inside that rect is painted.

## The upper (or lower) edges of a convex polygon, each as [left point, right point]; upright sides are neither.
static func slope_edges(poly: PackedVector2Array, top: bool) -> Array:
	var mid := Vector2.ZERO
	for p in poly:
		mid += p / poly.size()
	var out := []
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		if absf(a.x - b.x) < 0.01:
			continue
		if a.x > b.x:
			var c := a
			a = b
			b = c
		if (mid.y > edge_y(a, b, mid.x)) == top:
			out.append([a, b])
	out.sort_custom(func(p: Array, q: Array) -> bool: return p[0].x < q[0].x)
	return out


## Height of the line a–b at x.
static func edge_y(a: Vector2, b: Vector2, x: float) -> float:
	return a.y + (b.y - a.y) * (x - a.x) / (b.x - a.x)


## Height of the polygon's top (or underside) at x; NAN beside it.
static func slope_y(poly: PackedVector2Array, x: float, top := true) -> float:
	for e in slope_edges(poly, top):
		if x >= e[0].x - 0.01 and x <= e[1].x + 0.01:
			return edge_y(e[0], e[1], x)
	return NAN


## The x-interval the polygon has just above (dir −1) or just below (dir +1) the height y; ZERO = none.
static func slope_span(poly: PackedVector2Array, y: float, dir: int) -> Vector2:
	var at := y + dir * 0.02
	var x0 := INF
	var x1 := -INF
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		if (a.y < at) != (b.y < at):
			var x := a.x + (b.x - a.x) * (at - a.y) / (b.y - a.y)
			x0 = minf(x0, x)
			x1 = maxf(x1, x)
	return Vector2(roundf(x0 * 10.0) / 10.0, roundf(x1 * 10.0) / 10.0) if x1 > x0 else Vector2.ZERO


static func poly_box(poly: PackedVector2Array) -> Rect2:
	var b := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		b = b.expand(p)
	return b


static func rect_poly(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## The floor normals of the slopes whose tops run through `box` (global coords).
func slopes_under(box: Rect2) -> Array[Vector2]:
	return slopes_in(slopes, Rect2(to_local(box.position), box.size))


## Highest point of the polygons' tops (or lowest of their undersides) between x0 and x1; NAN = nothing there.
static func span_y(polys: Array[PackedVector2Array], x0: float, x1: float, top := true) -> float:
	var best := NAN
	for poly in polys:
		for e in slope_edges(poly, top):
			var a := maxf(x0, e[0].x)
			var b := minf(x1, e[1].x)
			if b <= a:
				continue
			for x: float in [a, b]:
				var y := edge_y(e[0], e[1], x)
				best = y if is_nan(best) else (minf(best, y) if top else maxf(best, y))
	return best


static func slopes_in(polys: Array[PackedVector2Array], box: Rect2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for poly in polys:
		if not poly_box(poly).intersects(box):
			continue
		for e in slope_edges(poly, true):
			var d: Vector2 = (e[1] - e[0]).normalized()
			if absf(d.y) > 0.01 and not Geometry2D.intersect_polyline_with_polygon(PackedVector2Array(e), rect_poly(box)).is_empty():
				out.append(Vector2(d.y, -d.x))
	return out


## Slopes that reach a side or the bottom of the room go on outside it like the rects do (visual_rect): level, as plain rects.
func slope_bleeds() -> Array[Rect2]:
	return bleeds_of(slopes, world_size, bleed, world_top)


static func bleeds_of(polys: Array[PackedVector2Array], world: Vector2, amount: float, top := 0.0) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for poly in polys:
		var b := poly_box(poly)
		var deep := amount if b.end.y >= world.y - 0.5 else 0.0
		var high := amount if b.position.y <= top + 0.5 else 0.0
		for side: Array in [[0.0, b.position.x, -amount], [world.x, b.end.x, 0.0]]:
			if is_equal_approx(side[0], side[1]):
				var y := slope_y(poly, side[0])
				var h := slope_y(poly, side[0], false) + deep - y
				if h > 0.0:
					out.append(Rect2(side[0] + side[2], y - high, amount, h + high))
		if deep > 0.0:
			var w := slope_span(poly, b.end.y, -1)
			if w != Vector2.ZERO:
				out.append(Rect2(w.x, b.end.y, w.y - w.x, deep))
		if high > 0.0:
			var w := slope_span(poly, b.position.y, 1)
			if w != Vector2.ZERO:
				out.append(Rect2(w.x, b.position.y - high, w.y - w.x, high))
	return out


## `minus`: rects that lie on top of the slopes there (BlockVisual paints after them). `shift`: how far the dot pattern has moved (a block).
## `dots`: slope_dots of each polygon, worked out before (a block on its way), without the shift.
static func paint_slope_bodies(ci: Object, polys: Array[PackedVector2Array], clip := Rect2(), minus: Array[Rect2] = [], shift := Vector2.ZERO, dots := []) -> void:
	for i in polys.size():
		var poly := polys[i]
		var parts: Array[PackedVector2Array] = [poly]
		if clip.has_area():
			parts = Geometry2D.intersect_polygons(poly, rect_poly(clip))
		for q in _outside(parts, minus):
			SunsetMint.draw_poly(ci, q, SunsetMint.BODY)
		for d: Array in (slope_dots(Transform2D(0.0, -shift) * poly) if dots.is_empty() else dots[i]):
			var r := Rect2(d[0].position + shift, d[0].size)
			if clip.has_area():
				r = r.intersection(clip)
				if not r.has_area():
					continue
			if not minus.any(func(m: Rect2) -> bool: return m.intersects(r)):
				ci.draw_rect(r, d[1])
			elif not minus.any(func(m: Rect2) -> bool: return m.encloses(r)):
				for q in _outside([rect_poly(r)] as Array[PackedVector2Array], minus):
					SunsetMint.draw_poly(ci, q, d[1])


## The dots of the world pattern that lie wholly inside the polygon, clear of its top. [[Rect2, Color], ...]
static func slope_dots(poly: PackedVector2Array) -> Array:
	var out := []
	var tops := slope_edges(poly, true)
	var lows := slope_edges(poly, false)
	for d in SunsetMint.dot_rects(poly_box(poly), -INF):
		var r: Rect2 = d[0]
		var inside := true
		for x: float in [r.position.x, r.end.x]:
			for e: Array in tops:
				inside = inside and r.position.y >= edge_y(e[0], e[1], x) + SunsetMint.TOP_CLEAR
			for e: Array in lows:
				inside = inside and r.end.y <= edge_y(e[0], e[1], x)
		if inside:
			out.append(d)
	return out


## What is left of the polygons outside the rects.
static func _outside(parts: Array[PackedVector2Array], minus: Array[Rect2]) -> Array[PackedVector2Array]:
	for m in minus:
		var next: Array[PackedVector2Array] = []
		for q in parts:
			if not poly_box(q).intersects(m):
				next.append(q)
				continue
			var cut := Geometry2D.clip_polygons(q, rect_poly(m))
			# a rect in the middle of it would leave a ring, which cannot be drawn in one piece: leave that one whole
			next.append_array(cut if not cut.any(Geometry2D.is_polygon_clockwise) else ([q] as Array[PackedVector2Array]))
		parts = next
	return parts


## The mint tops and the undersides of the slopes, on the parts no other ground covers (`rects`: every rect of the mass, as drawn). A top
## that runs out in a thin wedge goes on into the ground it stands on, never into the air under it.
## `room`: heights of the room's top and bottom; an edge that lies there is no edge (visual_rect). `first`: only the edges of the first so many
## polygons (the others are ground beside them).
static func paint_slope_edges(ci: Object, polys: Array[PackedVector2Array], rects: Array[Rect2], clip := Rect2(), room := Vector2(-INF, INF), first := -1) -> void:
	if polys.is_empty():
		return
	var mass: Array[PackedVector2Array] = polys.duplicate()
	for r in rects:
		mass.append(rect_poly(r))
	for i in (polys.size() if first < 0 else first):
		for top: bool in [true, false]:
			for e: Array in slope_edges(polys[i], top):
				if (top and maxf(e[0].y, e[1].y) <= room.x + 0.5) or (not top and minf(e[0].y, e[1].y) >= room.y - 0.5):
					continue
				if clip.has_area() and not Rect2(e[0], Vector2.ZERO).expand(e[1]).grow(SunsetMint.SURFACE_H + SunsetMint.NOTCH).intersects(clip):
					continue
				for seg in _open_parts(e, mass, i, top):
					var a := Vector2(seg.x, edge_y(e[0], e[1], seg.x))
					var b := Vector2(seg.y, edge_y(e[0], e[1], seg.y))
					var bands := SunsetMint.slope_top(a, b) if top else [[SunsetMint.slope_band(a, b, -SunsetMint.EDGE_H, 0.0), SunsetMint.EDGE]]
					for band: Array in bands:
						if clip.has_area():
							for q in Geometry2D.intersect_polygons(band[0], rect_poly(clip)):
								_paint_in(ci, q, band[1], mass, i)
						else:
							_paint_in(ci, band[0], band[1], mass, i)


## Where polygons `by` have come to lie on the edges of `polys`: those parts painted as plain ground again.
static func cover_slope_edges(ci: Object, polys: Array[PackedVector2Array], by: Array[PackedVector2Array], rects: Array[Rect2], room: Vector2) -> void:
	var mass: Array[PackedVector2Array] = polys.duplicate()
	for r in rects:
		mass.append(rect_poly(r))
	for i in polys.size():
		if not by.any(func(q: PackedVector2Array) -> bool: return poly_box(q).grow(1.0).intersects(poly_box(polys[i]))):
			continue
		for top: bool in [true, false]:
			for e: Array in slope_edges(polys[i], top):
				if (top and maxf(e[0].y, e[1].y) <= room.x + 0.5) or (not top and minf(e[0].y, e[1].y) >= room.y - 0.5):
					continue
				var now := _open_parts(e, mass + by, i, top)
				for seg in _open_parts(e, mass, i, top):
					var hid: Array[Vector2] = [seg]
					for n in now:
						hid = _cut(hid, n.x, n.y)
					for h in hid:
						var a := Vector2(h.x, edge_y(e[0], e[1], h.x))
						var b := Vector2(h.y, edge_y(e[0], e[1], h.y))
						var band := SunsetMint.slope_band(a, b, 0.0, SunsetMint.SURFACE_H + SunsetMint.NOTCH) if top else SunsetMint.slope_band(a, b, -SunsetMint.EDGE_H, 0.0)
						_paint_in(ci, band, SunsetMint.BODY, mass, i)


## `band` where it lies inside the mass (polygon `own` of it first: as a rule all of it is in there).
static func _paint_in(ci: Object, band: PackedVector2Array, col: Color, mass: Array[PackedVector2Array], own: int) -> void:
	if Geometry2D.clip_polygons(band, mass[own]).all(func(q: PackedVector2Array) -> bool: return SunsetMint.area(q) < 0.05):
		SunsetMint.draw_poly(ci, band, col)
		return
	for m in mass:
		for q in Geometry2D.intersect_polygons(band, m):
			SunsetMint.draw_poly(ci, q, col)


## x-intervals of the edge e of polygon `own` with nothing of the mass on its open side.
static func _open_parts(e: Array, mass: Array[PackedVector2Array], own: int, top: bool) -> Array[Vector2]:
	var off := Vector2(0, -0.05 if top else 0.05)
	var lines: Array[PackedVector2Array] = [PackedVector2Array([e[0] + off, e[1] + off])]
	for j in mass.size():
		if j == own:
			continue
		var next: Array[PackedVector2Array] = []
		for l in lines:
			next.append_array(Geometry2D.clip_polyline_with_polygon(l, mass[j]))
		lines = next
	var out: Array[Vector2] = []
	for l in lines:
		var x0 := minf(l[0].x, l[-1].x)
		var x1 := maxf(l[0].x, l[-1].x)
		x0 = e[0].x if x0 - e[0].x < 0.3 else x0      # the thin start of a wedge
		x1 = e[1].x if e[1].x - x1 < 0.3 else x1
		if x1 - x0 > 0.05:
			out.append(Vector2(x0, x1))
	return out


## First y where a solid's body may show pixel dots (none just under a walkable top).
static func body_min_y(r: Rect2, top := 0.0) -> float:
	return r.position.y + SunsetMint.TOP_CLEAR if r.position.y > top + 0.5 else -INF


## x-intervals (Vector2(x0, x1)) of rect i's top (or bottom) edge that no other rect touches.
## `polys`: slopes that may stand on it (or hang from it).
static func exposed(rects: Array[Rect2], i: int, top: bool, polys: Array[PackedVector2Array] = []) -> Array[Vector2]:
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
		segs = _cut(segs, o.position.x, o.end.x)
	for poly in polys:
		var span := slope_span(poly, y, -1 if top else 1)
		if span != Vector2.ZERO:
			segs = _cut(segs, span.x, span.y)
	return segs


static func _cut(segs: Array[Vector2], a: float, b: float) -> Array[Vector2]:
	var next: Array[Vector2] = []
	for s in segs:
		if b <= s.x or a >= s.y:
			next.append(s)
			continue
		if a > s.x:
			next.append(Vector2(s.x, a))
		if b < s.y:
			next.append(Vector2(b, s.y))
	return next


## Bright Hills: flat earth, a 6 pt grass top and a 2 pt light grass line on every walkable top.
## Flat colour only (no gradient, shadow or bevel). Thin rects (< 8 pt) are all grass.
const GRASS := 6.0
const GRASS_LINE := 2.0

static func draw_terrain(ci: CanvasItem, v: Rect2) -> void:
	ci.draw_rect(v, UiTheme.C.gp_terrain)
	var g := minf(GRASS, v.size.y)
	ci.draw_rect(Rect2(v.position, Vector2(v.size.x, g)), UiTheme.C.gp_terrain_edge)
	ci.draw_rect(Rect2(v.position, Vector2(v.size.x, minf(GRASS_LINE, g))), UiTheme.C.gp_terrain_light)
