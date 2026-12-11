class_name Hud
extends CanvasLayer
## Gameplay HUD (board 27): pause, level label, 5 stage pips, death counter, restart and the
## multi-touch controls. Everything is anchored to the safe area: design insets L/R 44, T 12,
## B 16, enlarged by the device safe area on mobile.

signal pause_pressed
signal restart_pressed

const DESIGN_INSETS := Rect2(44, 12, 44, 16)   ## left, top, right, bottom

var root: Control
var touch: TouchControls
var level_label: Label
var stage_label: Label
var pips: StagePips
var deaths_label: Label
var deaths_box: Control
var embers_box: Control         ## Ember count (Level 004): shown only on stages with embers.
var embers_label: Label
var progress_box: Control
var retry_label: Label
var pause_btn: Button
var restart_btn: Button
var insets := DESIGN_INSETS


func _ready() -> void:
	layer = 10
	root = Control.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	touch = TouchControls.new()
	touch.name = "TouchControls"
	root.add_child(touch)
	pause_btn = _icon_button("pause", func() -> void: pause_pressed.emit())
	restart_btn = _icon_button("restart", func() -> void: restart_pressed.emit())
	level_label = _chip(root, "")
	# Stage progress on a dark chip like the other HUD items (Phase 4.1 QA): dark text straight on
	# the world vanished over terrain and ceiling slabs (L005 s04 / s05).
	progress_box = PanelContainer.new()
	progress_box.name = "Progress"
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(UiTheme.C.ui_surface, 0.92)
	psb.set_corner_radius_all(8)
	psb.content_margin_left = 10; psb.content_margin_right = 10
	psb.content_margin_top = 4; psb.content_margin_bottom = 6
	progress_box.add_theme_stylebox_override("panel", psb)
	progress_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pv := Kit.vbox(4)
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_label = Kit.label("", "PixelLabel", HORIZONTAL_ALIGNMENT_CENTER)
	stage_label.add_theme_color_override("font_color", UiTheme.C.ui_text)
	pv.add_child(stage_label)
	pips = StagePips.new()
	pv.add_child(pips)
	progress_box.add_child(pv)
	root.add_child(progress_box)
	deaths_box = _death_chip()
	embers_box = _ember_chip()
	retry_label = Kit.label(tr("retry.tap"), "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	retry_label.add_theme_color_override("font_color", UiTheme.C.ui_text_dark)
	retry_label.visible = false
	root.add_child(retry_label)
	root.resized.connect(_layout)
	Settings.changed.connect(func(k: String, _v: Variant) -> void:
		if k.begins_with("gameplay/show"):
			_apply_visibility())
	_apply_visibility()
	_layout()


func _icon_button(icon: String, cb: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(44, 44)
	b.size = Vector2(44, 44)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void:
		Audio.play("ui_tap")
		cb.call())
	var ic := PixelIcon.new(icon, UiTheme.C.ui_text)
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ic.offset_left = 10; ic.offset_top = 10; ic.offset_right = -10; ic.offset_bottom = -10
	b.add_child(ic)
	root.add_child(b)
	return b


func _chip(parent: Control, text: String) -> Label:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiTheme.C.ui_surface, 0.92)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10; sb.content_margin_right = 10
	sb.content_margin_top = 6; sb.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Kit.label(text, "PixelLabel")
	l.add_theme_color_override("font_color", UiTheme.C.gold)
	p.add_child(l)
	parent.add_child(p)
	return l


func _ember_chip() -> Control:
	var p := PanelContainer.new()
	p.name = "Embers"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiTheme.C.ui_surface, 0.92)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8; sb.content_margin_right = 10
	sb.content_margin_top = 4; sb.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := Kit.hbox(6)
	var dot := Control.new()
	dot.custom_minimum_size = Vector2(14, 14)
	dot.draw.connect(func() -> void:
		var c := dot.size / 2.0
		dot.draw_circle(c, 6.0, UiTheme.C.gp_pickup)
		dot.draw_arc(c, 5.0, 0.0, TAU, 20, UiTheme.C.gp_pickup_edge, 2.0))
	h.add_child(dot)
	embers_label = Kit.label("0/0", "PixelLabel")
	embers_label.add_theme_color_override("font_color", UiTheme.C.gold)
	h.add_child(embers_label)
	p.add_child(h)
	p.visible = false
	root.add_child(p)
	return p


func _death_chip() -> Control:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiTheme.C.ui_surface, 0.92)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8; sb.content_margin_right = 10
	sb.content_margin_top = 5; sb.content_margin_bottom = 5
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := Kit.hbox(6)
	var ic := PixelIcon.new("skull", UiTheme.C.ui_text_muted)
	ic.custom_minimum_size = Vector2(16, 16)
	h.add_child(ic)
	deaths_label = Kit.label("0", "PixelLabel")
	deaths_label.add_theme_color_override("font_color", UiTheme.C.ui_text)
	h.add_child(deaths_label)
	p.add_child(h)
	root.add_child(p)
	return p


## Device safe area (mobile only) converted to viewport units, unioned with the design insets.
func compute_insets() -> Rect2:
	var ins := DESIGN_INSETS
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var win := Vector2(DisplayServer.window_get_size())
		var vp := root.size
		if win.x > 0 and win.y > 0 and safe.size.x > 0:
			var k := vp / win
			ins.position.x = maxf(ins.position.x, safe.position.x * k.x)
			ins.position.y = maxf(ins.position.y, safe.position.y * k.y)
			ins.size.x = maxf(ins.size.x, (win.x - safe.end.x) * k.x)
			ins.size.y = maxf(ins.size.y, (win.y - safe.end.y) * k.y)
	return ins


func _layout() -> void:
	insets = compute_insets()
	var w := root.size.x
	var l := insets.position.x
	var t := insets.position.y
	var r := w - insets.size.x
	pause_btn.position = Vector2(l + 12, t + 4)
	var lp := level_label.get_parent() as Control
	lp.position = Vector2(l + 66, t + 8)
	embers_box.reset_size()
	embers_box.position = Vector2(l + 66, t + 42)
	progress_box.reset_size()
	progress_box.position = Vector2(w / 2.0 - progress_box.size.x / 2.0, t + 4)
	restart_btn.position = Vector2(r - 56, t + 4)
	deaths_box.reset_size()
	deaths_box.position = Vector2(r - 66 - deaths_box.size.x, t + 10)
	retry_label.reset_size()
	retry_label.position = Vector2(w / 2.0 - retry_label.size.x / 2.0, root.size.y * 0.35)
	touch.insets = insets
	touch.layout_buttons()


func _apply_visibility() -> void:
	deaths_box.visible = Settings.get_value("gameplay/show_deaths")
	progress_box.visible = Settings.get_value("gameplay/show_stage_progress")


func set_level(n: int) -> void:
	level_label.text = tr("hud.level") % n
	_layout.call_deferred()


func set_stage(current: int, total: int, done: int) -> void:
	stage_label.text = tr("hud.stage") % [current, total]
	pips.setup(total, current, done)
	_layout.call_deferred()


## Embers collected in this life / embers on the stage; total 0 hides the chip.
func set_embers(n: int, total: int) -> void:
	embers_box.visible = total > 0
	embers_label.text = "%d/%d" % [n, total]
	_layout.call_deferred()


func set_deaths(n: int) -> void:
	deaths_label.text = str(n)
	_layout.call_deferred()


func show_retry_hint(on: bool) -> void:
	retry_label.text = tr("retry.tap")
	retry_label.visible = on


func set_controls_visible(on: bool) -> void:
	touch.visible = on
	if not on:
		touch.release_all()
