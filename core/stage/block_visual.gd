class_name BlockVisual
extends Node2D
## Draws one block for moving / animated pieces.
##   terrain (default)  same look as RectTerrain: a trap floor is indistinguishable from real floor.
##   stone              gp-block with a 2 pt ink edge and four rivets: an honest moving object
##                      (moving_block, falling slab), board 46.
## Cracks are the collapsing-floor tell and memory mark: two short sky-coloured strokes per tile
## (the pattern of the design boards).

const CRACK_A := [Vector2(4, 2), Vector2(9, 9), Vector2(7, 14), Vector2(12, 20)]
const CRACK_B := [Vector2(16, 3), Vector2(19, 8), Vector2(15, 13)]

@export var rect := Rect2()
@export var bleed_bottom := 1200.0
@export var stone := false
var cracks := false

func _ready() -> void:
	z_index = 1

func _draw() -> void:
	var v := rect
	if v.end.y >= 383.5:
		v.size.y += bleed_bottom
	if SunsetMint.active():
		if stone:
			SunsetMint.draw_mover(self, rect)
		else:
			SunsetMint.draw_block(self, v)
		if cracks:
			draw_cracks(self, rect, SunsetMint.SKY)
		return
	if stone:
		draw_stone(self, rect)
	else:
		RectTerrain.draw_terrain(self, v)
	if cracks:
		draw_cracks(self, rect, UiTheme.C.gp_bg)


static func draw_stone(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, UiTheme.C.gp_block_edge)
	ci.draw_rect(r.grow(-2.0), UiTheme.C.gp_block)
	for f: Vector2 in [Vector2(0.18, 0.18), Vector2(0.82, 0.18), Vector2(0.18, 0.82), Vector2(0.82, 0.82)]:
		var c := r.position + Vector2(r.size.x * f.x, minf(r.size.y * f.y, r.size.y - 6.0))
		ci.draw_rect(Rect2(c - Vector2(2, 2), Vector2(4, 4)), UiTheme.C.gp_bg)


static func draw_cracks(ci: CanvasItem, r: Rect2, col: Color) -> void:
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
