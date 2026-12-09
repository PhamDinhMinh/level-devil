class_name Overlay
extends Control
## Base for modal overlays: full-rect, dimmed, blocks input, works while the tree is paused.

signal closed

func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP

func close() -> void:
	if is_queued_for_deletion():
		return
	closed.emit()
	queue_free()


## Back / Esc while this overlay is on top. Default: close it. Override where Back means
## something else (e.g. a step back inside the overlay).
func back() -> void:
	close()


## Focus the default control (keyboard / gamepad); subclasses set default_focus.
var default_focus: Control

func focus_default() -> void:
	if default_focus and is_instance_valid(default_focus) and default_focus.is_visible_in_tree():
		default_focus.grab_focus()
