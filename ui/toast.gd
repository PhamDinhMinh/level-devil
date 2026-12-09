class_name Toast
extends PanelContainer
## Short non-blocking message at the bottom centre (e.g. "Clear World 01 to unlock").
## One reusable node per screen; its tween is killed before each new message (no tween build-up).

const SHOW_TIME := 1.8

var _label: Label
var _tween: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label = Kit.label("", "", HORIZONTAL_ALIGNMENT_CENTER)
	add_child(_label)
	modulate.a = 0.0


func show_text(text: String) -> void:
	_label.text = text
	reset_size()
	var vp := get_viewport_rect().size
	position = Vector2((vp.x - size.x) / 2.0, vp.y - size.y - 72)
	if _tween:
		_tween.kill()
	var reduced: bool = Settings.get_value("gameplay/reduced_motion")
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, 0.0 if reduced else 0.12)
	_tween.tween_interval(SHOW_TIME)
	_tween.tween_property(self, "modulate:a", 0.0, 0.0 if reduced else 0.2)


func text() -> String:
	return _label.text
