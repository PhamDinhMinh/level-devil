class_name DrawRecorder
extends RefCounted
## Stand-in for a CanvasItem in the Sunset Mint art code: it records draw_rect calls (moved by
## `offset`) instead of drawing, and can paint them into an Image. Headless runs have no renderer, so
## the visual tests (suite 27, Visual Trap Consistency) compare pixels painted from these records:
## the Sunset Mint terrain is made of axis-aligned flat rects only, so the Image is the exact picture. Slopes (Batch 09) are flat
## polygons: a pixel belongs to one if its middle does.

var ops: Array = []          ## [Rect2, Color] in paint order; a polygon: [its box, Color, PackedVector2Array].
var offset := Vector2.ZERO


func draw_rect(r: Rect2, c: Color, _filled := true, _width := -1.0, _aa := false) -> void:
	ops.append([Rect2(r.position + offset, r.size), c])


func draw_colored_polygon(pts: PackedVector2Array, c: Color) -> void:
	var q := pts.duplicate()
	for i in q.size():
		q[i] += offset
	ops.append([RectTerrain.poly_box(q), c, q])


## Only the wheel of claws (Batch 11) is recorded with round parts.
func draw_circle(at: Vector2, radius: float, c: Color, _filled := true, _width := -1.0, _aa := false) -> void:
	var q := PackedVector2Array()
	for i in 24:
		q.append(at + Vector2.from_angle(TAU * i / 24.0) * radius)
	draw_colored_polygon(q, c)


## Polylines (collapse cracks) are a tell, not terrain; recorded as their bounding box so a test
## that expects none sees them.
func draw_polyline(pts: PackedVector2Array, c: Color, _width := -1.0, _aa := false) -> void:
	if pts.is_empty():
		return
	var b := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		b = b.expand(p)
	ops.append([Rect2(b.position + offset, b.size.max(Vector2.ONE)), c])


## Paints the ops over `img` (1 px = 1 pt, image origin = `origin` in the recorded space).
func paint(img: Image, origin := Vector2.ZERO) -> void:
	var bounds := Rect2i(Vector2i.ZERO, img.get_size())
	for op: Array in ops:
		var r: Rect2 = op[0]
		if op.size() > 2:
			_paint_poly(img, op[2], r, op[1], origin)
			continue
		var p := Rect2i(Vector2i((r.position - origin).round()), Vector2i(r.size.round()))
		p = p.intersection(bounds)
		if p.has_area():
			img.fill_rect(p, op[1])


func _paint_poly(img: Image, q: PackedVector2Array, box: Rect2, c: Color, origin: Vector2) -> void:
	for y in range(maxi(0, int(floorf(box.position.y - origin.y))), mini(img.get_height(), int(ceilf(box.end.y - origin.y)))):
		var at := y + 0.5037 + origin.y        # a hair beside the middle, so no corner lies on the line
		var xs := PackedFloat32Array()
		for i in q.size():
			var a := q[i]
			var b := q[(i + 1) % q.size()]
			if (a.y < at) != (b.y < at):
				xs.append(a.x + (b.x - a.x) * (at - a.y) / (b.y - a.y) - origin.x)
		xs.sort()
		for k in range(0, xs.size() - 1, 2):
			var x0 := clampi(roundi(xs[k]), 0, img.get_width())
			var x1 := clampi(roundi(xs[k + 1]), 0, img.get_width())
			if x1 > x0:
				img.fill_rect(Rect2i(x0, y, x1 - x0, 1), c)
