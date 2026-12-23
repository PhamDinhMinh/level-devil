class_name SunsetMint
extends RefCounted
## World 01 art direction "Sunset Mint" (G2 final, Visual Polish Gate; Pencil board 49 and its
## SM/* components). VISUAL ONLY: nothing here touches geometry, colliders, hurtboxes or trap timing.
## Active while Game.art_style == &"sunset_mint" (trial: Physics Lab zones 16 and 19).
##
## World units are pt; with the REF camera on a 1600 × 720 phone 1 pt = 1 px, so every size here is
## the design-board pixel size. Sizes sit on the 3 pt art-pixel grid (Nib: 1 art px = 3 pt).
##
## Terrain: flat body, a mint surface whose top is exactly the collision top, a 3 pt dark-teal edge
## under it, sparse pixel dots and surface notches on WORLD grids. Because the grids belong to the
## world and every piece is clipped to its own rect, a trap segment drawn next to real floor is
## pixel-identical to it (no seam, no tell). No side lines (a side line would mark trap seams).

const SKY := Color("#FFC9A0")
const RIDGE_FAR := Color("#F9BFAC")      ## G2 ridges −13 % saturation (final polish).
const RIDGE_MID := Color("#F9AAA5")
const RIDGE_NEAR := Color("#F295A7")
const SUN := Color("#FFF1C4")
const CLOUD := Color("#FFDDC2")
const BODY := Color("#1FB39C")
const SURFACE := Color("#C8FFEA")
const EDGE := Color("#13897C")
const DOT_LIGHT := Color("#3FC6AF")
const DOT_DARK := Color("#17A08C")
const INK := Color("#2B2233")            ## Official prop ink (door / spring / spike PNGs).
const ACCENT := Color("#FFD45A")
const BUTTON := Color("#C8FFEA")
const JUMP := Color("#FFD45A")
const MARGIN := Color("#8FD3C4")         ## Decor outside the play area (never collision).
const MARGIN_SEAM := Color("#80C7B7")
const HUD_FILL := Color(1, 1, 1, 0.35)
const PIP_TODO := Color(0.1686, 0.1333, 0.2, 0.2)   ## INK at 20 %.

const SURFACE_H := 9.0
const EDGE_H := 3.0
const NOTCH := 6.0
const NOTCH_STEP := 32
const DOT_CELL_X := 44
const DOT_CELL_Y := 64
const DOT_ROW0 := 24
const DOT_KEEP := 7          ## Of 15 hash buckets: 0–3 light dot, 4–6 dark dash (≈47 % of cells; G2 had 67 %).
const TOP_CLEAR := 24.0      ## No dots in the first 24 pt under a walkable top.
const DOT_MAX_Y := 760.0     ## Nothing is drawn under the screen bottom (bleed rects are huge).
## Background (offsets from the main floor top; design floor 480 → 360 / 404 / 456).
const RIDGES := [
	[-120.0, [[20.0, 0.0038, 1.1], [8.0, 0.012, 0.2]], RIDGE_FAR],
	[-76.0, [[22.0, 0.0047, 0.3], [9.0, 0.014, 1.7]], RIDGE_MID],
	[-24.0, [[16.0, 0.0064, 2.1], [8.0, 0.018, 0.4]], RIDGE_NEAR],
]
const RIDGE_STEP := 15.0
const DESIGN_X := 152.0      ## Board x = world x + 152 (REF view on the 1600 px board).
const CLOUDS := [Vector3(144, 150, 96), Vector3(488, 212, 64), Vector3(1088, 128, 112)]
const SUN_R := 48.0
const SUN_Y := 112.0
const MARGIN_REACH := 640.0  ## Seams are drawn this far out from the play area.


static func active() -> bool:
	return Game.art_style == &"sunset_mint"


## Deterministic 32-bit integer hash of a world grid cell (same cell → same pattern everywhere).
static func hash2(a: int, b: int) -> int:
	var h := ((a * 73856093) ^ (b * 19349663)) & 0xFFFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	return (h ^ (h >> 16)) & 0x7FFFFFFF


## Pixel dots of the world pattern that fall inside body rect `r` (clipped to it), none above
## `min_y`. Returns [[Rect2, Color], ...].
static func dot_rects(r: Rect2, min_y: float) -> Array:
	var out := []
	var area := r.intersection(Rect2(r.position.x, r.position.y, r.size.x, DOT_MAX_Y - r.position.y)) if r.position.y < DOT_MAX_Y else Rect2()
	if not area.has_area():
		return out
	var i0 := int(floor(area.position.x / DOT_CELL_X)) - 1
	var i1 := int(ceil(area.end.x / DOT_CELL_X))
	var j0 := int(floor((area.position.y - DOT_ROW0) / DOT_CELL_Y)) - 1
	var j1 := int(ceil((area.end.y - DOT_ROW0) / DOT_CELL_Y))
	for i in range(i0, i1 + 1):
		var gx := i * DOT_CELL_X
		for j in range(j0, j1 + 1):
			var gy := DOT_ROW0 + j * DOT_CELL_Y
			var h := hash2(gx, gy) % 15
			if h >= DOT_KEEP:
				continue
			var light := h < 4
			var d := Rect2(gx + (hash2(gx, gy + 1) % 8) * 3, gy + (hash2(gx + 1, gy) % 8) * 3,
				6.0 if light else 12.0, 6.0 if light else 3.0)
			if d.position.y < min_y:
				continue
			var c := d.intersection(area)
			if c.has_area():
				out.append([c, DOT_LIGHT if light else DOT_DARK])
	return out


## Surface notches (mint pixels hanging into the edge line) on the world grid, clipped to x0..x1.
static func notch_rects(x0: float, x1: float, top: float) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var band := Rect2(x0, top, x1 - x0, SURFACE_H + NOTCH)
	for i in range(int(floor(x0 / NOTCH_STEP)) - 1, int(ceil(x1 / NOTCH_STEP)) + 1):
		var gx := i * NOTCH_STEP
		if hash2(gx, 7) % 4 != 0:
			continue
		var c := Rect2(gx + 9.0, top + SURFACE_H, NOTCH, NOTCH).intersection(band)
		if c.has_area():
			out.append(c)
	return out


## `max_y`: the body is not drawn below it (INF: all of it, for a piece that has left its place).
static func draw_body(ci: Object, r: Rect2, min_y: float, max_y := DOT_MAX_Y) -> void:
	var v := r
	if v.end.y > max_y and v.position.y < max_y:
		v.size.y = max_y - v.position.y
	ci.draw_rect(v, BODY)
	for d in dot_rects(r, min_y):
		ci.draw_rect(d[0], d[1])


## A walkable top from x0 to x1 at collision y `top`.
static func draw_top(ci: Object, x0: float, x1: float, top: float) -> void:
	ci.draw_rect(Rect2(x0, top, x1 - x0, SURFACE_H), SURFACE)
	ci.draw_rect(Rect2(x0, top + SURFACE_H, x1 - x0, EDGE_H), EDGE)
	for n in notch_rects(x0, x1, top):
		ci.draw_rect(n, SURFACE)


## The underside of a ceiling or shelf (bottom collision y `bottom`).
static func draw_bottom_edge(ci: Object, x0: float, x1: float, bottom: float) -> void:
	ci.draw_rect(Rect2(x0, bottom - EDGE_H, x1 - x0, EDGE_H), EDGE)


## ---- slopes (Batch 09, RectTerrain.slopes) ----
## The strip between y0 and y1 pt under the line a–b, measured straight down: at a joint it meets the rows of the level ground beside it.
static func slope_band(a: Vector2, b: Vector2, y0: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([a + Vector2(0, y0), b + Vector2(0, y0), b + Vector2(0, y1), a + Vector2(0, y1)])


## A sloping walkable top from a to b (left to right): the rows of draw_top, following the line. [[polygon, Color], ...]
static func slope_top(a: Vector2, b: Vector2) -> Array:
	var out := [[slope_band(a, b, 0.0, SURFACE_H), SURFACE], [slope_band(a, b, SURFACE_H, SURFACE_H + EDGE_H), EDGE]]
	for n in notch_rects(a.x, b.x, 0.0):
		var p := Vector2(n.position.x, RectTerrain.edge_y(a, b, n.position.x))
		var q := Vector2(n.end.x, RectTerrain.edge_y(a, b, n.end.x))
		out.append([slope_band(p, q, SURFACE_H, SURFACE_H + NOTCH), SURFACE])
	return out


static func area(q: PackedVector2Array) -> float:
	var s := 0.0
	for i in q.size():
		s += q[i].cross(q[(i + 1) % q.size()])
	return absf(s) / 2.0


## A flat polygon; slivers left over from cutting are skipped (they cannot be triangulated).
static func draw_poly(ci: Object, q: PackedVector2Array, c: Color) -> void:
	if q.size() >= 3 and area(q) >= 0.05:
		ci.draw_colored_polygon(q, c)


## One terrain-look block with an exposed top (moving / falling pieces, BlockVisual).
static func draw_block(ci: Object, r: Rect2) -> void:
	draw_body(ci, r, r.position.y + TOP_CLEAR)
	if r.position.y > 0.5:
		draw_top(ci, r.position.x, r.end.x, r.position.y)


## Honest moving platform: an ink block with pixel-cut corners and two mint rivets.
static func draw_mover(ci: Object, r: Rect2) -> void:
	ci.draw_rect(Rect2(r.position.x + 3, r.position.y, r.size.x - 6, r.size.y), INK)
	ci.draw_rect(Rect2(r.position.x, r.position.y + 3, r.size.x, r.size.y - 6), INK)
	var y := r.position.y + (r.size.y - 6.0) / 2.0
	ci.draw_rect(Rect2(r.position.x + 9, y, 6, 6), SURFACE)
	ci.draw_rect(Rect2(r.end.x - 15, y, 6, 6), SURFACE)


## THE switch of the game (owner, 2026-12-23: the small nub under the ceiling of 021·5, the same on a floor, a ceiling and a wall, every level):
## a plain piece of its terrain, BODY, with one narrower 3 pt EDGE row on the side away from its terrain. No mint cap. `base` is the side that
## touches the terrain: (0, 1) on a floor, (0, −1) under a ceiling, (−1, 0) on a left-hand face, (1, 0) on a right-hand face. Pressed = it sinks
## into its terrain (drawn behind it). Rects only (DrawRecorder-safe); no collision here.
static func draw_switch(ci: Object, r: Rect2, base := Vector2i(0, 1)) -> void:
	var body := r
	var cap := r
	if base.x != 0:
		body.size.x -= 3.0
		cap = Rect2(r.end.x - 3.0 if base.x < 0 else r.position.x, r.position.y + 3.0, 3.0, r.size.y - 6.0)
		if base.x > 0:
			body.position.x += 3.0
	else:
		body.size.y -= 3.0
		cap = Rect2(r.position.x + 3.0, r.position.y if base.y > 0 else r.end.y - 3.0, r.size.x - 6.0, 3.0)
		if base.y > 0:
			body.position.y += 3.0
	ci.draw_rect(body, BODY)
	ci.draw_rect(cap, EDGE)


## Batch 03 (owner playtest 2026-12-17: "the touch-point icon looks ugly", then "no black lump: like the picture"):
## the look of the small solid nubs that stick out of the terrain: the L012 turn stubs (MovingBlock.nub and solid). Until 2026-12-23 the
## switches had it too; they are drawn by draw_switch now. It is a tiny piece of the terrain block it belongs to, in
## the terrain's own material: teal BODY, a 3 pt mint SURFACE top with the 3 pt dark-teal EDGE line under it when
## its top is open, a 3 pt EDGE underside when its bottom is open, and 3 pt pixel-cut corners on the side away
## from its base, so it reads as a rounded little ledge / hump of that terrain. `base` is the side that touches
## the terrain: (0, 1) on a floor, (0, −1) under a ceiling, (1, 0) on a right-hand face (sticks out left),
## (−1, 0) on a left-hand face (sticks out right). No ink, no new colour. Pressed = it sinks into its terrain
## (drawn behind it): only its rounded mint top stays out. Rects only (DrawRecorder-safe); no collision here.
static func draw_nub(ci: Object, r: Rect2, base := Vector2i(0, 1)) -> void:
	var top_open := base != Vector2i(0, -1)
	var bottom_open := base != Vector2i(0, 1)
	var rows := maxi(1, int(ceil(r.size.y / 3.0 - 0.01)))
	for k in rows:
		var y := r.position.y + k * 3.0
		var h := minf(3.0, r.end.y - y)
		if h <= 0.0:
			break
		var first := k == 0
		var last := k == rows - 1
		if base.x != 0 and rows > 3:      # on a wall the underside is always a full 3 pt row; the row above gives way
			if last:
				y = r.end.y - 3.0
				h = 3.0
			elif k == rows - 2:
				h = minf(3.0, r.end.y - 3.0 - y)
		var col := BODY
		if top_open and first:
			col = SURFACE
		elif top_open and k == 1 and rows > 2:
			col = EDGE
		elif bottom_open and last:
			col = EDGE
		# pixel-cut corners: the corners that touch neither the base nor its terrain
		var x0 := r.position.x
		var x1 := r.end.x
		var cut_l := base.x != -1 and ((first and base.y != -1) or (last and base.y != 1))
		var cut_r := base.x != 1 and ((first and base.y != -1) or (last and base.y != 1))
		if cut_l:
			x0 += 3.0
		if cut_r:
			x1 -= 3.0
		if x1 - x0 > 0.0:
			ci.draw_rect(Rect2(x0, y, x1 - x0, h), col)


## Batch 03 (owner playtest 2026-12-17, "the black bar looks ugly", 015·5 and the 011·4 rungs): a one-way line in
## the terrain colours instead of the dark tiled sprite. Only its collision band (`r`, the top 6 pt) is drawn: a
## row of 18 pt dashes in 24 pt cells (3 pt gap at each end, 6 between), each a mint walkable top over the dark-teal
## edge, so it reads as a thin floor you can pass through from below. Clipped to the line's own width.
static func draw_oneway(ci: Object, r: Rect2) -> void:
	var half := floorf(r.size.y / 2.0)
	var x := r.position.x
	while x < r.end.x - 0.5:
		var x0 := x + 3.0
		var x1 := minf(x + 21.0, r.end.x - 3.0)
		if x1 - x0 > 0.5:
			ci.draw_rect(Rect2(x0, r.position.y, x1 - x0, half), SURFACE)
			ci.draw_rect(Rect2(x0, r.position.y + half, x1 - x0, r.size.y - half), EDGE)
		x += 24.0


## Ridge tops [x, y] for one layer between x0 and x1 (3 pt snapped, 15 pt steps).
static func ridge_steps(x0: float, x1: float, floor_y: float, layer: Array) -> Array:
	var out := []
	var x := floorf(x0 / RIDGE_STEP) * RIDGE_STEP
	while x < x1:
		var sx := x + DESIGN_X
		var y: float = floor_y + float(layer[0])
		for a: Array in layer[1]:
			y += float(a[0]) * sin(sx * float(a[1]) + float(a[2]))
		out.append(Vector2(x, roundf(y / 3.0) * 3.0))
		x += RIDGE_STEP
	return out


## Sky decor + three stepped pixel ridges tied to the main floor. Decor only (z behind terrain).
static func draw_background(ci: CanvasItem, x0: float, x1: float, floor_y: float, sun_x: float) -> void:
	var sy := SUN_Y
	for row in range(-6, 6):
		var yc := row * 8.0 + 4.0
		var w := roundf(sqrt(maxf(0.0, SUN_R * SUN_R - yc * yc)) / 8.0) * 8.0
		if w > 0.0:
			ci.draw_rect(Rect2(sun_x - w, sy + row * 8.0, w * 2.0, 8.0), SUN)
	for c: Vector3 in CLOUDS:
		ci.draw_rect(Rect2(c.x + 15, c.y, c.z - 30, 9), CLOUD)
		ci.draw_rect(Rect2(c.x, c.y + 9, c.z, 9), CLOUD)
	for layer: Array in RIDGES:
		for p: Vector2 in ridge_steps(x0, x1, floor_y, layer):
			ci.draw_rect(Rect2(p.x, p.y, RIDGE_STEP, DOT_MAX_Y + 400.0 - p.y), layer[2])


## Rects of the decorative margin walls around `view` (everything outside the play area).
static func margin_rects(view: Rect2, reach: float) -> Array[Rect2]:
	var v := view
	return [
		Rect2(v.position.x - reach, v.position.y - reach, reach, v.size.y + 2.0 * reach),
		Rect2(v.end.x, v.position.y - reach, reach, v.size.y + 2.0 * reach),
		Rect2(v.position.x, v.position.y - reach, v.size.x, reach),
		Rect2(v.position.x, v.end.y, v.size.x, reach),
	]


## Light-teal brick seams of the side margins (rows of 48, columns of 40, half-offset).
static func margin_seams(view: Rect2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var rows := int(ceil(view.size.y / 48.0))
	for r in rows:
		var y := view.position.y + r * 48.0
		var hh := minf(45.0, view.end.y - y)
		out.append(Rect2(view.position.x - MARGIN_REACH, y + 45.0, MARGIN_REACH, 3.0))
		out.append(Rect2(view.end.x, y + 45.0, MARGIN_REACH, 3.0))
		var off := -20.0 if r % 2 == 1 else 0.0
		var c := off
		while c < MARGIN_REACH:
			if c > 0.0:
				out.append(Rect2(view.position.x - 160.0 + c, y, 3.0, hh))   # left: bricks start 160 out
				out.append(Rect2(view.end.x + c, y, 3.0, hh))
			c += 40.0
		c = off - 40.0
		while c > -MARGIN_REACH:
			out.append(Rect2(view.position.x - 160.0 + c, y, 3.0, hh))
			c -= 40.0
	var keep: Array[Rect2] = []
	for s in out:
		if not s.intersects(view):
			keep.append(s)
	return keep


static func draw_margins(ci: CanvasItem, view: Rect2, reach: float) -> void:
	for r in margin_rects(view, reach):
		ci.draw_rect(r, MARGIN)
	for s in margin_seams(view):
		ci.draw_rect(s, MARGIN_SEAM)


## Outline box with pixel-rounded corners (HUD boxes, touch buttons): StyleBoxFlat, no shadow.
static func outline_box(col: Color, width: float, radius: float, fill := Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.draw_center = fill.a > 0.0
	sb.border_color = col
	sb.set_border_width_all(maxi(1, int(round(width))))
	sb.set_corner_radius_all(int(round(radius)))
	sb.anti_aliasing = false
	sb.shadow_size = 0
	return sb
