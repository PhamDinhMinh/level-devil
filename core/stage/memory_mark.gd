class_name MemoryMark
extends Node2D
## Memory mark (Troll First, Fair Second, Design Gate 2026-12-10): a quiet trace a trap leaves
## once it has fired, so the next try is a plan instead of a guess. VISUAL ONLY: no collision,
## no area, no effect on timing or physics. Owned by a TrapBase; shown only after that trap has
## triggered in the current stage visit (never for a trap that has not fired).
##
## Shapes (stage-local), each a Dictionary:
##   {"groove": [a, b]}      a scratched rail / travel groove between two points (2 pt line,
##                           tick at each end): sliding_hazard travel, shifting_gap rail.
##   {"path": [p0, p1, ...]} a rail through several points with a dot per stop: moving_block.
##   {"outline": Rect2}      a dashed outline: the slot a falling slab came from.
## Cracks on a collapsing floor are drawn by its BlockVisual instead (they must move with it).

var shapes: Array[Dictionary] = []


func _ready() -> void:
	z_index = 1
	visible = false


func show_mark(on: bool) -> void:
	visible = on and not shapes.is_empty()
	queue_redraw()


func _draw() -> void:
	var c: Color = UiTheme.C.gp_mark
	for sh in shapes:
		if sh.has("groove"):
			var a: Vector2 = sh.groove[0]
			var b: Vector2 = sh.groove[1]
			draw_line(a, b, c, 2.0)
			var n := (b - a).orthogonal().normalized() * 3.0
			draw_line(a - n, a + n, c, 2.0)
			draw_line(b - n, b + n, c, 2.0)
		elif sh.has("path"):
			var pts := PackedVector2Array(sh.path)
			if pts.size() >= 2:
				draw_polyline(pts, c, 3.0)
			for p in pts:
				draw_circle(p, 3.0, c)
		elif sh.has("outline"):
			_dashed_rect(sh.outline, c)


func _dashed_rect(r: Rect2, c: Color) -> void:
	var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		var len := a.distance_to(b)
		var d := (b - a) / maxf(len, 0.001)
		var t := 0.0
		while t < len:
			draw_line(a + d * t, a + d * minf(t + 6.0, len), c, 2.0)
			t += 10.0
