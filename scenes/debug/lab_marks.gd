class_name LabMarks
extends Node2D
## Physics lab (debug only): labels, rulers and module ticks drawn in world space.

var marks: Array = []
var floor_y := 600.0
var width := 1680.0
const INK := Color(0.17, 0.13, 0.2, 0.85)
const GUIDE := Color(0.17, 0.13, 0.2, 0.35)


func _ready() -> void:
	z_index = 3


func _draw() -> void:
	var font := ThemeDB.fallback_font
	# Module ticks (48 pt) along the floor line, longer every 240 pt.
	var x := 0.0
	while x <= width:
		var long := is_zero_approx(fmod(x, 240.0))
		draw_line(Vector2(x, floor_y + 2.0), Vector2(x, floor_y + (12.0 if long else 6.0)), GUIDE, 1.0)
		x += 48.0
	for m in marks:
		match m[0]:
			"text":
				var size := font.get_string_size(m[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
				draw_string(font, m[1] - Vector2(size.x / 2.0, 0), m[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)
			"hline":
				draw_dashed_line(Vector2(m[1], m[3]), Vector2(m[2], m[3]), GUIDE, 1.0, 4.0)
				if m[4] != "":
					draw_string(font, Vector2(m[2] + 6.0, m[3] + 4.0), m[4], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
			"vline":
				draw_dashed_line(Vector2(m[1], m[2]), Vector2(m[1], m[3]), INK, 1.0, 3.0)
