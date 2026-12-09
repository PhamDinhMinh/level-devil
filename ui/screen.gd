class_name Screen
extends Control
## Base for menu screens (Main Menu, World Overview, Adventure Map, debug launcher).
## - Full rect, owns a modal stack (bottom → top). Back / Esc closes the top modal first, then
##   calls on_back() (each screen decides: map → overview, overview → menu, menu → quit confirm).
## - Android Back arrives as NOTIFICATION_WM_GO_BACK_REQUEST; ignored while Nav is mid-transition.
## - Safe area: content should sit inside safe_rect() (design insets ∪ device cutouts).

const DESIGN_INSETS := Rect2(44, 12, 44, 16)   ## left, top, right, bottom (pt at 844 × 390)

var _modals: Array[Overlay] = []
var modal_layer: CanvasLayer
var _toast: Toast
var viewport_override := Vector2.ZERO   ## Tests: lay out as if the viewport had this size.


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _enter_tree() -> void:
	if modal_layer == null:
		modal_layer = CanvasLayer.new()
		modal_layer.layer = 20
		add_child(modal_layer, false, Node.INTERNAL_MODE_BACK)


func vp_size() -> Vector2:
	return viewport_override if viewport_override != Vector2.ZERO else get_viewport_rect().size


## Safe rect in viewport coordinates: design insets, widened by the device safe area on mobile.
func safe_rect() -> Rect2:
	var vp := vp_size()
	var l := DESIGN_INSETS.position.x
	var t := DESIGN_INSETS.position.y
	var r := DESIGN_INSETS.size.x
	var b := DESIGN_INSETS.size.y
	if OS.has_feature("mobile"):
		var win := Vector2(DisplayServer.window_get_size())
		var sa := DisplayServer.get_display_safe_area()
		if win.x > 0 and win.y > 0 and sa.size.x > 0:
			var k := vp / win
			l = maxf(l, sa.position.x * k.x)
			t = maxf(t, sa.position.y * k.y)
			r = maxf(r, (win.x - sa.end.x) * k.x)
			b = maxf(b, (win.y - sa.end.y) * k.y)
	return Rect2(l, t, vp.x - l - r, vp.y - t - b)


## ---- modals --------------------------------------------------------------------------------

func open_modal(o: Overlay) -> Overlay:
	# Never stack the same kind of modal twice (double tap on a button that opens it).
	for m in _modals:
		if is_instance_valid(m) and m.get_script() == o.get_script() and not m.is_queued_for_deletion():
			o.free()
			return m
	_modals.append(o)
	o.closed.connect(func() -> void: _forget(o))
	o.tree_exited.connect(func() -> void: _forget(o))
	modal_layer.add_child(o)
	_focus_top.call_deferred()
	return o


func _forget(o: Overlay) -> void:
	if o in _modals:
		_modals.erase(o)
		_focus_top.call_deferred()
		modals_changed()


func top_modal() -> Overlay:
	while not _modals.is_empty() and (not is_instance_valid(_modals[-1]) or _modals[-1].is_queued_for_deletion()):
		_modals.pop_back()
	return _modals[-1] if not _modals.is_empty() else null


func modal_count() -> int:
	top_modal()
	return _modals.size()


func close_all_modals() -> void:
	for m in _modals.duplicate():
		if is_instance_valid(m):
			m.close()
	_modals.clear()


func _focus_top() -> void:
	var top := top_modal()
	if top and top.is_inside_tree():
		top.focus_default()
	elif top == null:
		focus_default()


## Called when a modal opens / closes (screens refresh, e.g. after Settings changed something).
func modals_changed() -> void:
	pass


## Default keyboard / gamepad focus of the screen itself.
func focus_default() -> void:
	pass


## ---- back --------------------------------------------------------------------------------

func handle_back() -> void:
	if Nav.busy:
		return
	var top := top_modal()
	if top:
		top.back()
	else:
		on_back()


## Back with no modal open. Override per screen.
func on_back() -> void:
	pass


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		handle_back()
		get_viewport().set_input_as_handled()


## ---- toast ---------------------------------------------------------------------------------

func toast(text: String) -> void:
	if _toast == null or not is_instance_valid(_toast):
		_toast = Toast.new()
		modal_layer.add_child(_toast)
	_toast.show_text(text)
