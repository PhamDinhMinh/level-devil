class_name ViewMask
extends Node2D
## R2.0 reference camera: flat bars over everything outside the stage's fixed view rect (the
## reference shows its 16:9 room centred, with plain bars on wider screens). Drawn in world space
## above the stage and below the HUD (a separate CanvasLayer). Visual only: no collision.

const REACH := 6000.0

var view := Rect2()


func _ready() -> void:
	z_index = 100
	z_as_relative = false


func set_view(r: Rect2) -> void:
	view = r
	visible = r.has_area()
	queue_redraw()


func _draw() -> void:
	if not view.has_area():
		return
	if SunsetMint.active():   # decorative light-teal walls, never dark bars (Visual Polish Gate)
		SunsetMint.draw_margins(self, view, REACH)
		return
	var c: Color = UiTheme.C.ui_bg
	var v := view
	draw_rect(Rect2(v.position.x - REACH, v.position.y - REACH, REACH, v.size.y + 2.0 * REACH), c)
	draw_rect(Rect2(v.end.x, v.position.y - REACH, REACH, v.size.y + 2.0 * REACH), c)
	draw_rect(Rect2(v.position.x, v.position.y - REACH, v.size.x, REACH), c)
	draw_rect(Rect2(v.position.x, v.end.y, v.size.x, REACH), c)
