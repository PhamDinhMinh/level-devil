class_name SettingsScreen
extends Overlay
## Phase 3 full Settings (board 25): tab rail on the left, one page per tab on the right.
## Tabs: General (language + Data: Reset Settings / Reset Progress / Licences), Audio, Gameplay, Controls (handedness / size / opacity + live layout
## preview), Accessibility & Graphics (Reduced Motion, Flash, Map Animation, FPS limit).
## Every control is backed by a real Settings key (meta "setting_key"); nothing decorative.
## All pages are built up front (cheap) and only the active one is visible, so a locale switch
## rebuilds in place and keeps the selected tab. Reset Progress uses a danger confirm that names
## what is lost, and is hidden in the in-game pause. Used from Main Menu, Map and Pause.

const TABS := ["general", "audio", "gameplay", "controls", "access"]
const TAB_ICONS := {"general": "globe", "audio": "sound", "gameplay": "play", "controls": "grid", "access": "gear"}

var tab := "general"
var allow_reset_progress := true   ## Hidden from the in-game pause (no progress wipe mid-run).
var pages := {}                    ## tab -> VBoxContainer
var tab_buttons := {}              ## tab -> Button
var list: VBoxContainer            ## Page currently being built (row helpers append to it).
var preview: Control
var _root: Control
var _rebuild_pending := false


func setup(start_tab: String = "general", reset_progress := true) -> SettingsScreen:
	tab = start_tab if start_tab in TABS else "general"
	allow_reset_progress = reset_progress
	name = "SettingsScreen"
	_build()
	if not Locale.locale_changed.is_connected(_on_locale):
		Locale.locale_changed.connect(_on_locale)
	return self


## Deferred: the change usually comes from a button inside this screen, which must not be freed
## while its own pressed signal is still being emitted.
func _on_locale(_code: String) -> void:
	_queue_rebuild()


func _queue_rebuild() -> void:
	if is_queued_for_deletion() or _rebuild_pending:
		return
	_rebuild_pending = true
	_rebuild_now.call_deferred()


func _rebuild_now() -> void:
	_rebuild_pending = false
	if is_queued_for_deletion():
		return
	_build()
	_focus_tab()


func _build() -> void:
	if _root:
		remove_child(_root)
		_root.queue_free()
	pages.clear()
	tab_buttons.clear()
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = UiTheme.C.ui_bg
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ins := Screen.DESIGN_INSETS
	margin.add_theme_constant_override("margin_left", int(ins.position.x))
	margin.add_theme_constant_override("margin_top", int(ins.position.y) + 4)
	margin.add_theme_constant_override("margin_right", int(ins.size.x))
	margin.add_theme_constant_override("margin_bottom", int(ins.size.y))
	_root.add_child(margin)
	var col := Kit.vbox(8)
	margin.add_child(col)
	# Header: back + title
	var head := Kit.hbox(12)
	var back_btn := Kit.icon_only("back", close, "SecondaryButton", 44)
	back_btn.name = "Back"
	back_btn.tooltip_text = tr("settings.close")
	default_focus = back_btn
	head.add_child(back_btn)
	var title := Kit.label(tr("settings.title"), "TitleLabel")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(title)
	col.add_child(head)
	# Body: tab rail + page
	var body := Kit.hbox(14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(body)
	var rail := Kit.vbox(5)
	rail.custom_minimum_size = Vector2(196, 0)
	body.add_child(rail)
	for t in TABS:
		var b := Kit.icon_button(tr("settings.tab." + t), TAB_ICONS[t], "SecondaryButton", _select.bind(t))
		b.name = "Tab_" + t
		b.custom_minimum_size = Vector2(196, 40)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		rail.add_child(b)
		tab_buttons[t] = b
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.name = "PageScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var stack := Kit.vbox(0)
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(stack)
	for t in TABS:
		list = Kit.vbox(4)
		list.name = "Page_" + t
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stack.add_child(list)
		pages[t] = list
		call("_page_" + t)
	_show(tab)


func _select(t: String) -> void:
	_show(t)


func _show(t: String) -> void:
	tab = t
	for k in pages:
		pages[k].visible = k == t
	for k in tab_buttons:
		var b: Button = tab_buttons[k]
		var v := "PrimaryButton" if k == t else "SecondaryButton"
		if b.theme_type_variation != v:
			b.theme_type_variation = v
			_recolor_icon_button(b, v)


func _recolor_icon_button(b: Button, v: String) -> void:
	var fg: Color = Game.ui_theme.get_color("font_color", v) if Game.ui_theme else Color.WHITE
	for n in b.find_children("*", "", true, false):
		if n is PixelIcon:
			n.color = fg
			n.queue_redraw()
		elif n is Label:
			n.add_theme_color_override("font_color", fg)


func _focus_tab() -> void:
	if tab_buttons.has(tab) and is_inside_tree():
		(tab_buttons[tab] as Button).grab_focus()


func focus_default() -> void:
	_focus_tab()


## ---- pages -----------------------------------------------------------------------------------

func _page_general() -> void:
	_section("settings.section.language")
	_toggle("language/use_device")
	var opts: Array = []
	for c in Locale.available:
		opts.append([c, Locale.native_name(c)])
	_choice("language/locale", opts)
	_note(tr("settings.language.more_soon"))
	# Data: the two resets are separate buttons with separate confirmations.
	_section("settings.section.data")
	var row := Kit.hbox(10)
	var reset_s := Kit.button(tr("settings.reset_settings"), "SecondaryButton", _confirm_reset_settings)
	reset_s.name = "ResetSettings"
	row.add_child(reset_s)
	if allow_reset_progress:
		var reset_p := Kit.button(tr("settings.reset_progress"), "DangerButton", _confirm_reset_progress)
		reset_p.name = "ResetProgress"
		row.add_child(reset_p)
	for b in row.get_children():
		(b as Button).custom_minimum_size = Vector2(0, 40)
		(b as Button).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_child(row)
	var lic := Kit.button(tr("settings.licences"), "SecondaryButton", func() -> void: _open_child(LicencesScreen.new().setup()))
	lic.name = "Licences"
	lic.custom_minimum_size = Vector2(0, 40)
	list.add_child(lic)


func _page_audio() -> void:
	_section("settings.section.audio")
	_toggle("audio/mute_all")
	_slider("audio/master_volume")
	_toggle("audio/music")
	_slider("audio/music_volume")
	_toggle("audio/sfx")
	_slider("audio/sfx_volume")


func _page_gameplay() -> void:
	_section("settings.section.gameplay")
	for k in ["vibration", "screen_shake", "auto_retry", "show_deaths", "show_stage_progress"]:
		_toggle("gameplay/" + k)


func _page_controls() -> void:
	_section("settings.section.controls")
	_choice("controls/handedness", [["right", tr("settings.controls.handedness.right")], ["left", tr("settings.controls.handedness.left")]])
	_slider("controls/button_size")
	_slider("controls/button_opacity")
	_section("settings.controls.preview")
	preview = _make_preview()
	list.add_child(preview)


func _page_access() -> void:
	_section("settings.section.accessibility")
	_toggle("gameplay/reduced_motion")
	_toggle("gameplay/flash_effects")
	_toggle("graphics/map_animation")
	_section("settings.section.graphics")
	_choice("graphics/fps_limit", [[30, "30"], [60, "60"]])


## Live mini-gameplay frame with the real TouchControls (input disabled) at 30 % scale.
func _make_preview() -> Control:
	const K := 0.3
	var frame := Panel.new()
	frame.name = "ControlsPreview"
	frame.custom_minimum_size = Vector2(844, 390) * K
	frame.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	frame.clip_contents = true
	var sb := StyleBoxFlat.new()
	sb.bg_color = UiTheme.C.gp_bg
	sb.border_color = UiTheme.C.ui_border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	frame.add_theme_stylebox_override("panel", sb)
	var ground := ColorRect.new()
	ground.color = UiTheme.C.gp_terrain
	ground.position = Vector2(0, 300 * K)
	ground.size = Vector2(844, 90) * K
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(ground)
	var holder := Control.new()
	holder.scale = Vector2(K, K)
	holder.size = Vector2(844, 390)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(holder)
	var tc := TouchControls.new()
	tc.name = "PreviewTouch"
	tc.insets = Screen.DESIGN_INSETS
	tc.interactive = false
	holder.add_child(tc)
	tc.size = Vector2(844, 390)
	return frame


## ---- rows (same builders as the Phase 2 panel; each row carries meta setting_key) -----------

func _key_label(key: String) -> String:
	return "settings." + key.replace("/", ".")


func _row(key: String) -> HBoxContainer:
	var h := Kit.hbox(10)
	h.set_meta("setting_key", key)
	h.custom_minimum_size = Vector2(0, 40)
	var names := Kit.vbox(0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.add_child(Kit.label(tr(_key_label(key))))
	h.add_child(names)
	list.add_child(h)
	return h


func _section(key: String) -> void:
	var l := Kit.label(tr(key).to_upper(), "PixelLabel")
	l.add_theme_color_override("font_color", UiTheme.C.gold)
	list.add_child(l)


func _note(text: String) -> void:
	var l := Kit.label(text, "MutedLabel")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(l)


func _toggle(key: String) -> void:
	var h := _row(key)
	var cb := CheckButton.new()
	cb.name = key.replace("/", "_")
	cb.button_pressed = Settings.get_value(key)
	cb.toggled.connect(func(on: bool) -> void:
		Audio.play("ui_tap")
		Settings.set_value(key, on))
	h.add_child(cb)


func _slider(key: String) -> void:
	var h := _row(key)
	var r: Array = Settings.RANGES[key]
	var s := HSlider.new()
	s.name = key.replace("/", "_")
	s.min_value = r[0]
	s.max_value = r[1]
	s.step = 5
	s.custom_minimum_size = Vector2(180, 24)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value = Settings.get_value(key)
	var val := Kit.label(str(Settings.get_value(key)), "PixelLabel")
	val.custom_minimum_size = Vector2(36, 0)
	s.value_changed.connect(func(x: float) -> void:
		val.text = str(int(x))
		Settings.set_value(key, int(x)))
	h.add_child(s)
	h.add_child(val)


func _choice(key: String, options: Array) -> void:
	var h := _row(key)
	var group := ButtonGroup.new()
	for o in options:
		var b := Button.new()
		b.text = str(o[1])
		b.toggle_mode = true
		b.button_group = group
		b.theme_type_variation = "PrimaryButton" if Settings.get_value(key) == o[0] else "SecondaryButton"
		b.button_pressed = Settings.get_value(key) == o[0]
		b.custom_minimum_size = Vector2(64, 36)
		var value: Variant = o[0]
		if key == "language/locale":
			b.add_theme_font_override("font", UiTheme.font("display", str(value)))
		b.pressed.connect(func() -> void:
			Audio.play("ui_tap")
			for sib in h.get_children():
				if sib is Button:
					sib.theme_type_variation = "PrimaryButton" if sib == b else "SecondaryButton"
			Settings.set_value(key, value))
		h.add_child(b)


## ---- resets ----------------------------------------------------------------------------------

func _confirm_reset_settings() -> void:
	_open_child(ConfirmDialog.make(tr("settings.reset_settings.title"), tr("settings.reset_settings.body"),
		tr("dialog.cancel"), tr("settings.reset_settings.confirm"), func() -> void:
			Settings.reset_to_defaults()
			Locale.apply_from_settings()
			_queue_rebuild(), "PrimaryButton"))


func _confirm_reset_progress() -> void:
	_open_child(ConfirmDialog.make(tr("settings.reset_progress.title"), tr("settings.reset_progress.body"),
		tr("dialog.cancel"), tr("settings.reset_progress.confirm"), func() -> void:
			SaveService.reset_progress()
			SaveService.flush()))


## Child dialogs go through the owning Screen's modal stack when there is one (Back closes them
## first); otherwise (in-game pause, tests) they are stacked on top of this overlay.
func _open_child(d: Overlay) -> void:
	var s := _owner_screen()
	if s:
		s.open_modal(d)
	elif get_parent() and get_parent().has_method("push_modal"):
		get_parent().push_modal(d)
	else:
		add_child(d)


func _owner_screen() -> Screen:
	var n: Node = get_parent()
	while n:
		if n is Screen:
			return n
		n = n.get_parent()
	return null
