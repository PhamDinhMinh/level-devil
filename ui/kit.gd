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


## Button with a PixelIcon before its label. The label colour follows the variation's font colour.
static func icon_button(text: String, icon: String, variation: String = "PrimaryButton", cb: Callable = Callable()) -> Button:
	var b := button("", variation, cb)
	b.set_meta("label_text", text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fg: Color = Game.ui_theme.get_color("font_color", variation) if Game.ui_theme else Color.WHITE
	var ic := PixelIcon.new(icon, fg)
	ic.custom_minimum_size = Vector2(16, 16)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(ic)
	var l := label(text)
	l.add_theme_color_override("font_color", fg)
	l.add_theme_font_override("font", Game.ui_theme.get_font("font", variation))
	l.add_theme_font_size_override("font_size", Game.ui_theme.get_font_size("font_size", variation))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(l)
	b.add_child(row)
	b.custom_minimum_size.x = maxf(b.custom_minimum_size.x, l.get_minimum_size().x + 64)
	return b


## Square icon-only button (map HUD Home / Settings / arrows, Settings back).
static func icon_only(icon: String, cb: Callable = Callable(), variation: String = "SecondaryButton", px: float = 44.0) -> Button:
	var b := button("", variation, cb)
	b.custom_minimum_size = Vector2(px, px)
	var ic := PixelIcon.new(icon, Game.ui_theme.get_color("font_color", variation) if Game.ui_theme else Color.WHITE)
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ic.offset_left = px * 0.26; ic.offset_top = px * 0.26
	ic.offset_right = -px * 0.26; ic.offset_bottom = -px * 0.26
	b.add_child(ic)
	return b


## Rounded chip (World title chip, progress "6 / 20").
static func chip(text: String, color: Color = UiTheme.C.ui_text, variation: String = "PixelLabel") -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiTheme.C.ui_bg, 0.9)
	sb.border_color = UiTheme.C.ui_border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 12; sb.content_margin_right = 12
	sb.content_margin_top = 4; sb.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", sb)
	var l := label(text, variation)
	l.add_theme_color_override("font_color", color)
	l.name = "Text"
	p.add_child(l)
	return p


## Thin progress bar (flat): track + fill.
static func bar(ratio: float, width: float, color: Color = UiTheme.C.green, h: float = 6.0) -> Control:
	var track := ColorRect.new()
	track.color = Color(1, 1, 1, 0.14)
	track.custom_minimum_size = Vector2(width, h)
	var fill := ColorRect.new()
	fill.name = "Fill"
	fill.color = color
	fill.size = Vector2(width * clampf(ratio, 0.0, 1.0), h)
	track.add_child(fill)
	return track
