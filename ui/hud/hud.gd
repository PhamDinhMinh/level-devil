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
## Sunset Mint HUD (Visual Polish Gate, trial): only pause (left), the 5 stage pips (centre) and
## restart (right), as 44 pt outline boxes inside the play area. No level label, death count,
## embers, timer or score. Deaths are still counted by the stage / runner (QA), only not shown.
var sunset := false
var play_rect := Rect2()
var play_k := 1.0
var _progress_sb: StyleBox
## Stage.hud_solid_progress: the Sunset Mint progress chip gets an opaque fill (see set_progress_solid).
var progress_solid := false
## R3: the stage's fixed reference view (Stage.view_rect). While set, every layout refits the play
## area, the touch buttons' top line and (in Sunset Mint) the HUD boxes to the current screen size,
## so a resize never leaves them at stale positions.
var ref_view := Rect2()
var _ref_sunset := false
const SM_BOX := 44.0
const SM_INSET := 24.0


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
	touch.blockers = [pause_btn, restart_btn]   # the touch zones never take the HUD buttons' touches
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
	_progress_sb = psb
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
	var box := Panel.new()
	box.name = "SunsetBox"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.visible = false
	b.add_child(box)
	var ic := PixelIcon.new(icon, UiTheme.C.ui_text)
	ic.name = "Icon"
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
	return device_insets(DESIGN_INSETS)


## Device safe area (cutout, rounded corners) in viewport units, at least `base` on each side.
func device_insets(base := Rect2()) -> Rect2:
	var ins := base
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


## Sunset Mint look on/off. `area` = the stage view on screen (canvas), `k` = canvas units per pt.
func set_sunset(on: bool, area := Rect2(), k := 1.0) -> void:
	sunset = on and area.has_area()
	play_rect = area
	play_k = k
	var s := SM_BOX * k
	for b: Button in [pause_btn, restart_btn]:
		b.flat = sunset
		var box := b.get_node("SunsetBox") as Panel
		box.visible = sunset
		var ic := b.get_node("Icon") as PixelIcon
		ic.color = SunsetMint.INK if sunset else UiTheme.C.ui_text
		if sunset:
			box.add_theme_stylebox_override("panel", SunsetMint.outline_box(SunsetMint.INK, 2.0 * k, 8.0 * k, SunsetMint.HUD_FILL))
			box.position = (b.size - Vector2(s, s)) / 2.0
			box.size = Vector2(s, s)
			var inset := (b.size.x - 32.0 * k) / 2.0   # pixel glyph ≈ 20 pt, like the board icon
			ic.offset_left = inset; ic.offset_top = inset; ic.offset_right = -inset; ic.offset_bottom = -inset
		else:
			ic.offset_left = 10; ic.offset_top = 10; ic.offset_right = -10; ic.offset_bottom = -10
		ic.queue_redraw()
	if sunset:
		var sb := StyleBoxFlat.new()
		sb.bg_color = SunsetMint.SKY.blend(SunsetMint.HUD_FILL) if progress_solid else SunsetMint.HUD_FILL
		sb.set_corner_radius_all(int(round(8.0 * k)))
		sb.content_margin_left = 10.0 * k; sb.content_margin_right = 10.0 * k
		sb.content_margin_top = 7.0 * k; sb.content_margin_bottom = 7.0 * k
		progress_box.add_theme_stylebox_override("panel", sb)
	else:
		progress_box.add_theme_stylebox_override("panel", _progress_sb)
	stage_label.visible = not sunset
	if sunset:
		embers_box.visible = false
	(level_label.get_parent() as Control).visible = not sunset
	pips.set_sunset(sunset, k)
	touch.set_sunset(sunset, area, k)
	_apply_visibility()
	_layout()


## Stage.hud_solid_progress: true = the Sunset Mint progress chip is filled with HUD_FILL over the sky, opaque (the
## colour it shows on an open sky), so terrain behind it does not show through. Look only.
func set_progress_solid(on: bool) -> void:
	if on == progress_solid:
		return
	progress_solid = on
	if sunset:
		set_sunset(true, play_rect, play_k)


## R3: follow a stage's fixed reference view (empty rect = legacy layout).
func set_ref_view(view: Rect2, sunset_on: bool) -> void:
	ref_view = view
	_ref_sunset = sunset_on and view.has_area()
	if not view.has_area():
		touch.max_top = -1.0
		if sunset:
			set_sunset(false)
			return
	_layout()


## Refits to ref_view; true when it re-laid out the HUD itself (set_sunset → _layout).
func _fit_ref() -> bool:
	if not ref_view.has_area() or root == null:
		return false
	var f := Stage.fit_view(ref_view, root.size)
	touch.max_top = Stage.control_top(ref_view, root.size)
	if _ref_sunset and (not sunset or not (f.screen as Rect2).is_equal_approx(play_rect) or not is_equal_approx(float(f.zoom), play_k)):
		set_sunset(true, f.screen, float(f.zoom))
		return true
	return false


func _layout() -> void:
	if _fit_ref():
		return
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
	touch.safe = device_insets()
	if sunset:
		_layout_sunset()
	touch.layout_buttons()


func _layout_sunset() -> void:
	var k := play_k
	var s := SM_BOX * k
	var p := play_rect
	pause_btn.position = p.position + Vector2(SM_INSET, SM_INSET) * k + Vector2(s, s) / 2.0 - pause_btn.size / 2.0
	restart_btn.position = Vector2(p.end.x - (SM_INSET + SM_BOX) * k, p.position.y + SM_INSET * k) + Vector2(s, s) / 2.0 - restart_btn.size / 2.0
	progress_box.reset_size()
	progress_box.position = Vector2(p.get_center().x - progress_box.size.x / 2.0, p.position.y + 34.0 * k)


func _apply_visibility() -> void:
	deaths_box.visible = Settings.get_value("gameplay/show_deaths") and not sunset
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
	embers_box.visible = total > 0 and not sunset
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
