class_name SettingsPanel
extends Overlay
## Phase 2 settings panel: every row here has a real runtime effect (SETTINGS_SPECIFICATION.md).
## Full tabbed Settings UI + Control Customization editor are Phase 3.

var list: VBoxContainer

func setup() -> SettingsPanel:
	add_child(Kit.scrim(0.85))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 340)
	center.add_child(panel)
	var v := Kit.vbox(8)
	panel.add_child(v)
	var head := Kit.hbox(8)
	var title := Kit.label(tr("settings.title"), "TitleLabel")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var close_btn := Kit.button(tr("settings.close"), "SecondaryButton", close)
	head.add_child(close_btn)
	default_focus = close_btn
	ready.connect(func() -> void: close_btn.grab_focus())
	v.add_child(head)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 250)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	list = Kit.vbox(6)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	_build_rows()
	return self


func _build_rows() -> void:
	_section("settings.section.audio")
	_toggle("audio/mute_all")
	_slider("audio/master_volume")
	_toggle("audio/music")
	_slider("audio/music_volume")
	_toggle("audio/sfx")
	_slider("audio/sfx_volume")
	_section("settings.section.gameplay")
	for k in ["vibration", "screen_shake", "reduced_motion", "flash_effects", "auto_retry", "show_deaths", "show_stage_progress"]:
		_toggle("gameplay/" + k)
	_section("settings.section.controls")
	_choice("controls/handedness", [["right", tr("settings.controls.handedness.right")], ["left", tr("settings.controls.handedness.left")]])
	_slider("controls/button_size")
	_slider("controls/button_opacity")
	_section("settings.section.graphics")
	_choice("graphics/fps_limit", [[30, "30"], [60, "60"]])
	_section("settings.section.language")
	_toggle("language/use_device")
	var opts: Array = []
	for c in Locale.available:
		opts.append([c, Locale.native_name(c)])
	_choice("language/locale", opts)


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
	s.custom_minimum_size = Vector2(200, 24)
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
			Settings.set_value(key, value)
			for sib in h.get_children():
				if sib is Button:
					sib.theme_type_variation = "PrimaryButton" if sib == b else "SecondaryButton")
		h.add_child(b)
