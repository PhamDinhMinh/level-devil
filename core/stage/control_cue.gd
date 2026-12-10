class_name ControlCue
extends Node2D
## Flat state badge above Nib for ControlRule stages (no shadow, no gradient). Shows only what
## differs from normal: swapped arrows (reversed), a crossed jump chevron (jump disabled), a
## chevron pointing at a spark (jump remapped onto the room), a double chevron (stronger jump).

const SIZE := Vector2(30, 14)

var reversed := false
var mode: Player.JumpMode = Player.JumpMode.NORMAL
var scale_j := 1.0


func _ready() -> void:
	position = Vector2(0, -52)
	z_index = 3


func set_state(rev: bool, m: Player.JumpMode, s: float) -> void:
	reversed = rev
	mode = m
	scale_j = s
	visible = rev or m != Player.JumpMode.NORMAL or not is_equal_approx(s, 1.0)
	queue_redraw()


func _draw() -> void:
	var r := Rect2(-SIZE / 2.0, SIZE)
	draw_rect(r, UiTheme.C.gp_terrain)
	var c := UiTheme.C.gold
	var y := 0.0
	var x := -9.0
	if reversed:
		# ⇄ : top arrow points left, bottom arrow points right.
		draw_line(Vector2(x - 5, y - 3), Vector2(x + 5, y - 3), c, 2.0)
		draw_line(Vector2(x - 5, y - 3), Vector2(x - 2, y - 6), c, 2.0)
		draw_line(Vector2(x - 5, y + 3), Vector2(x + 5, y + 3), c, 2.0)
		draw_line(Vector2(x + 5, y + 3), Vector2(x + 2, y + 6), c, 2.0)
	x = 7.0
	match mode:
		Player.JumpMode.DISABLED:
			draw_polyline(PackedVector2Array([Vector2(x - 5, y + 3), Vector2(x, y - 3), Vector2(x + 5, y + 3)]), c, 2.0)
			draw_line(Vector2(x - 6, y - 5), Vector2(x + 6, y + 5), UiTheme.C.red, 2.0)
		Player.JumpMode.REMAP:
			draw_polyline(PackedVector2Array([Vector2(x - 5, y + 2), Vector2(x - 1, y - 3), Vector2(x + 3, y + 2)]), c, 2.0)
			draw_circle(Vector2(x + 5, y - 4), 2.0, UiTheme.C.red)
		_:
			if scale_j > 1.01:
				draw_polyline(PackedVector2Array([Vector2(x - 5, y), Vector2(x, y - 5), Vector2(x + 5, y)]), c, 2.0)
				draw_polyline(PackedVector2Array([Vector2(x - 5, y + 5), Vector2(x, y), Vector2(x + 5, y + 5)]), c, 2.0)
			elif scale_j < 0.99:
				draw_polyline(PackedVector2Array([Vector2(x - 5, y + 3), Vector2(x, y - 2), Vector2(x + 5, y + 3)]), c, 2.0)
