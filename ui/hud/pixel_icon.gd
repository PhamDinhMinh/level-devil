class_name PixelIcon
extends Control
## Simple vector icons drawn in code (no icon assets needed): pause, restart, left, right,
## jump, skull, gear, play, home, check, lock.

@export var icon := "pause"
@export var color := Color.WHITE

func _init(i: String = "pause", c: Color = Color.WHITE) -> void:
	icon = i
	color = c
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var s := minf(size.x, size.y)
	var o := (size - Vector2(s, s)) / 2.0
	var u := s / 24.0
	var p := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * u
	var w := maxf(2.0, 2.6 * u)
	match icon:
		"pause":
			draw_rect(Rect2(p.call(6, 5), Vector2(4, 14) * u), color)
			draw_rect(Rect2(p.call(14, 5), Vector2(4, 14) * u), color)
		"restart":
			draw_arc(p.call(12, 12), 7 * u, deg_to_rad(-60), deg_to_rad(250), 24, color, w)
			draw_colored_polygon(PackedVector2Array([p.call(14, 2), p.call(19, 6.5), p.call(13, 9)]), color)
		"left":
			draw_polyline(PackedVector2Array([p.call(15, 5), p.call(8, 12), p.call(15, 19)]), color, w * 1.3)
		"right":
			draw_polyline(PackedVector2Array([p.call(9, 5), p.call(16, 12), p.call(9, 19)]), color, w * 1.3)
		"jump":
			draw_polyline(PackedVector2Array([p.call(5, 12), p.call(12, 5), p.call(19, 12)]), color, w * 1.3)
			draw_polyline(PackedVector2Array([p.call(5, 19), p.call(12, 12), p.call(19, 19)]), color, w * 1.3)
		"skull":
			draw_circle(p.call(12, 10), 7 * u, color)
			draw_rect(Rect2(p.call(8, 14), Vector2(8, 5) * u), color)
			var bg := Color(0, 0, 0, 0.85)
			draw_circle(p.call(9, 10), 2 * u, bg)
			draw_circle(p.call(15, 10), 2 * u, bg)
		"gear":
			for i in 8:
				var a := i * TAU / 8.0
				draw_line(p.call(12, 12), p.call(12, 12) + Vector2.from_angle(a) * 9 * u, color, 3.4 * u)
			draw_circle(p.call(12, 12), 6 * u, color)
			draw_circle(p.call(12, 12), 2.5 * u, Color(0, 0, 0, 0.85))
		"play":
			draw_colored_polygon(PackedVector2Array([p.call(7, 4), p.call(19, 12), p.call(7, 20)]), color)
		"home":
			draw_colored_polygon(PackedVector2Array([p.call(3, 12), p.call(12, 4), p.call(21, 12)]), color)
			draw_rect(Rect2(p.call(6, 12), Vector2(12, 8) * u), color)
		"check":
			draw_polyline(PackedVector2Array([p.call(5, 12), p.call(10, 17), p.call(19, 7)]), color, w * 1.3)
		"lock":
			draw_arc(p.call(12, 10), 5 * u, PI, TAU, 12, color, w)
			draw_rect(Rect2(p.call(5, 10), Vector2(14, 10) * u), color)
