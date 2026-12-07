class_name Kit
extends RefCounted
## Tiny helpers to build themed UI in code (theme variations come from UiTheme).

static func label(text: String, variation: String = "", align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	if variation != "":
		l.theme_type_variation = variation
	l.horizontal_alignment = align
	return l


static func button(text: String, variation: String = "PrimaryButton", cb: Callable = Callable()) -> Button:
	var b := Button.new()
	b.text = text
	b.theme_type_variation = variation
	b.custom_minimum_size = Vector2(0, 48)
	b.focus_mode = Control.FOCUS_ALL
	if cb.is_valid():
		b.pressed.connect(func() -> void:
			Audio.play("ui_tap")
			cb.call())
	return b


static func vbox(sep: int = 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func hbox(sep: int = 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


## Full-screen dim layer that blocks input to what is underneath.
static func scrim(alpha: float = 0.8) -> ColorRect:
	var s := ColorRect.new()
	s.color = Color(UiTheme.C.ui_bg, alpha)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	return s


## Centered panel inside a full-rect parent.
static func center_panel(parent: Control, width: float) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, 0)
	center.add_child(panel)
	var v := vbox(10)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(v)
	return v
