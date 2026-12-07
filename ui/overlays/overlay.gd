class_name Overlay
extends Control
## Base for modal overlays: full-rect, dimmed, blocks input, works while the tree is paused.

signal closed

func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP

func close() -> void:
	closed.emit()
	queue_free()
