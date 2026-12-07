class_name BlockVisual
extends Node2D
## Draws one terrain block (same look as RectTerrain) for moving/animated terrain pieces.

@export var rect := Rect2()
@export var bleed_bottom := 1200.0
var cracks := false

func _ready() -> void:
	z_index = 1

func _draw() -> void:
	var v := rect
	if v.end.y >= 383.5:
		v.size.y += bleed_bottom
	RectTerrain.draw_terrain(self, v)
	if cracks:
		for cx: float in [0.18, 0.47, 0.76]:
			var x := rect.position.x + rect.size.x * cx
			draw_line(Vector2(x, rect.position.y), Vector2(x + 4, rect.position.y + 10), Color(0, 0, 0, 0.45), 2.0)
			draw_line(Vector2(x + 4, rect.position.y + 10), Vector2(x - 2, rect.position.y + 18), Color(0, 0, 0, 0.45), 2.0)

func set_cracks(on: bool) -> void:
	cracks = on
	queue_redraw()
