class_name NibMascot
extends Control
## Nib drawn from the real player sprite sheet (art/sprites/player_sheet.png), pixel-scaled.
## Idle = idle1 ↔ idle2 every 0.5 s, driven by _process (no looping tween to clean up).
## Stops when Reduced Motion or Map Animation is off.

const IDLE_STEP := 0.5

var frame := "idle1"
var scale_px := 3            ## 1 art px = 3 pt (design grid).
var animate := true
var _t := 0.0


func _init(f: String = "idle1", s: int = 3) -> void:
	frame = f
	scale_px = s
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(Player.CELL) * s


static func motion_allowed() -> bool:
	return not Settings.get_value("gameplay/reduced_motion") and Settings.get_value("graphics/map_animation")


func _process(delta: float) -> void:
	if not animate or not frame.begins_with("idle") or not motion_allowed():
		return
	_t += delta
	if _t >= IDLE_STEP:
		_t = 0.0
		frame = "idle2" if frame == "idle1" else "idle1"
		queue_redraw()


func set_frame(f: String) -> void:
	frame = f
	queue_redraw()


func _draw() -> void:
	var tex := Player.frame_texture(frame)
	var sz := Vector2(Player.CELL) * scale_px
	draw_texture_rect(tex, Rect2((size - sz) / 2.0, sz), false)
