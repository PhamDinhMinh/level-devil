extends TestSuite
## Phase 3 Settings / language / menus: tabs, every control backed by a real persisted setting,
## Reset Settings vs Reset Progress (separate, confirmed), language picker (live, shipped only),
## World Overview data, EN/VI completeness of Phase 3 screens.


func _settings(start := "general") -> SettingsScreen:
	var s := SettingsScreen.new().setup(start)
	var cl := CanvasLayer.new()
	world.add_child(cl)
	cl.add_child(s)
	await frames(2)
	return s


func _rows(s: Node) -> Dictionary:
	var out := {}
	for n in s.find_children("*", "", true, false):
		if n.has_meta("setting_key"):
			out[n.get_meta("setting_key")] = n
	return out


func test_tabs_and_pages() -> void:
	var s := await _settings()
	eq(s.pages.size(), 5, "5 tabs")
	for t in SettingsScreen.TABS:
		check(s.tab_buttons.has(t), "tab button " + t)
	check(s.pages["general"].visible and not s.pages["audio"].visible, "only the active page visible")
	s.tab_buttons["controls"].pressed.emit()
	await frames(1)
	eq(s.tab, "controls", "tab switched")
	check(s.pages["controls"].visible, "controls page visible")
	check(s.find_child("ControlsPreview", true, false) != null, "controls layout preview present")
	var rows := _rows(s)
	check(rows.has("graphics/map_animation"), "Map Animation is a real control")
	check(rows.has("gameplay/reduced_motion"), "Reduced Motion on Accessibility")
	check((rows["gameplay/reduced_motion"] as Node).get_parent() == s.pages["access"], "Reduced Motion lives on the Access tab")
	check((rows["graphics/fps_limit"] as Node).get_parent() == s.pages["access"], "FPS on the Access tab")


func test_controls_persist_to_disk() -> void:
	var s := await _settings("audio")
	var rows := _rows(s)
	var slider := (rows["audio/music_volume"] as Node).find_children("*", "HSlider", true, false)[0] as HSlider
	slider.value = 35
	var toggle := (rows["graphics/map_animation"] as Node).find_children("*", "CheckButton", true, false)[0] as CheckButton
	toggle.button_pressed = false
	await frames(1)
	eq(Settings.get_value("audio/music_volume"), 35, "slider applied")
	eq(Settings.get_value("graphics/map_animation"), false, "toggle applied")
	var cfg := ConfigFile.new()
	cfg.load(Settings.path)
	eq(cfg.get_value("audio", "music_volume"), 35, "slider persisted")
	eq(cfg.get_value("graphics", "map_animation"), false, "toggle persisted")


func test_controls_preview_follows_settings() -> void:
	var s := await _settings("controls")
	var tc := s.find_child("PreviewTouch", true, false) as TouchControls
	check(tc != null, "preview uses the real TouchControls")
	check(not tc.interactive, "preview does not take touches")
	touch(0, tc.get_global_transform_with_canvas() * (tc.buttons.jump as Rect2).get_center(), true)
	await frames(1)
	check(not Input.is_action_pressed("jump"), "tapping the preview jump does not press Jump")
	touch(0, Vector2.ZERO, false)
	var jx: float = (tc.buttons.jump as Rect2).position.x
	Settings.set_value("controls/handedness", "left", false)
	await frames(1)
	check((tc.buttons.jump as Rect2).position.x < jx, "left-handed: jump moves left in the preview")
	Settings.set_value("controls/button_opacity", 40, false)
	await frames(1)
	near(tc.modulate.a, 0.4, 0.001, "opacity previewed")


func test_reset_settings_keeps_progress() -> void:
	SaveService.complete_stage(1, 3, 5)
	Settings.set_value("audio/music_volume", 10, false)
	var s := await _settings()
	(s.find_child("ResetSettings", true, false) as Button).pressed.emit()
	await frames(1)
	var d := s.find_children("*", "ConfirmDialog", true, false)
	check(d.size() == 1, "Reset Settings asks first")
	eq(Settings.get_value("audio/music_volume"), 10, "nothing reset before confirm")
	(d[0] as ConfirmDialog).confirm_btn.pressed.emit()
	await frames(2)
	eq(Settings.get_value("audio/music_volume"), Settings.DEFAULTS["audio/music_volume"], "settings reset")
	eq(SaveService.stages_done(1), 3, "progress kept")


func test_reset_progress_is_separate_and_confirmed() -> void:
	SaveService.complete_stage(1, 3, 5)
	Settings.set_value("audio/music_volume", 10, false)
	var s := await _settings()
	(s.find_child("ResetProgress", true, false) as Button).pressed.emit()
	await frames(1)
	var d := s.find_children("*", "ConfirmDialog", true, false)
	check(d.size() == 1, "Reset Progress asks first")
	check((d[0] as ConfirmDialog).default_focus == (d[0] as ConfirmDialog).cancel_btn, "safe option focused")
	(d[0] as ConfirmDialog).cancel_btn.pressed.emit()
	await frames(1)
	eq(SaveService.stages_done(1), 3, "cancel keeps progress")
	(s.find_child("ResetProgress", true, false) as Button).pressed.emit()
	await frames(1)
	(s.find_children("*", "ConfirmDialog", true, false)[0] as ConfirmDialog).confirm_btn.pressed.emit()
	await frames(1)
	eq(SaveService.stages_done(1), 0, "confirm deletes progress")
	eq(Settings.get_value("audio/music_volume"), 10, "settings kept")


## W01-030: every shipped font file has its notice in the app, whole and with its copyright line.
func test_licences_screen_shows_every_font_notice() -> void:
	var s := await _settings()
	(s.find_child("Licences", true, false) as Button).pressed.emit()
	await frames(2)
	var found := s.find_children("*", "LicencesScreen", true, false)
	eq(found.size(), 1, "Licences opens from Settings")
	var l := found[0] as LicencesScreen
	var shown := ""
	for n in l.find_children("*", "Label", true, false):
		shown += (n as Label).text + "\n"
	for n in LicencesScreen.NOTICES:
		var text := FileAccess.get_file_as_string(n[1])
		check(text.begins_with("Copyright") and shown.contains(LicencesScreen.clean(text)), "whole notice shown: %s" % n[0])
	check(not shown.contains("\r"), "no doubled line ends")
	check(shown.contains(Engine.get_license_text().strip_edges()), "engine licence shown")
	for f in DirAccess.get_files_at("res://art/fonts"):
		if f.ends_with(".ttf"):
			var fam := (load("res://art/fonts/" + f) as FontFile).get_font_name()
			check(LicencesScreen.NOTICES.any(func(n: Array) -> bool: return fam in String(n[0])), "%s (%s) has a notice" % [f, fam])
	l.back()
	await frames(2)
	eq(s.find_children("*", "LicencesScreen", true, false).size(), 0, "Back closes it")


func test_pause_settings_hide_reset_progress() -> void:
	var s := SettingsScreen.new().setup("general", false)
	world.add_child(s)
	await frames(1)
	check(s.find_child("ResetProgress", true, false) == null, "no Reset Progress mid-run")


func test_locale_switch_keeps_tab() -> void:
	var s := await _settings("audio")
	Settings.set_value("language/locale", "vi", false)
	await frames(2)
	eq(s.tab, "audio", "tab kept after live locale switch")
	check(s.pages["audio"].visible, "audio page still shown")
	var title := s.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == "Cài đặt")
	check(title.size() >= 1, "title in Vietnamese")
	Settings.set_value("language/locale", "en", false)


func test_language_picker_lists_shipped_only_and_applies_live() -> void:
	var p := LanguagePicker.new().setup(true)
	world.add_child(p)
	await frames(1)
	eq(p.buttons.keys(), Array(Locale.available), "only shipped locales")
	p.buttons["vi"].pressed.emit()
	await frames(1)
	eq(Locale.current, "vi", "picked live")
	eq(Settings.get_value("language/use_device"), false, "device language off after a pick")
	eq(Settings.get_value("meta/language_picked"), true, "answer recorded")
	Settings.set_value("language/locale", "en", false)
	Settings.set_value("meta/language_picked", false, false)


func test_reset_settings_keeps_internal_meta() -> void:
	Settings.set_value("meta/language_picked", true, false)
	Settings.reset_to_defaults()
	eq(Settings.get_value("meta/language_picked"), true, "first-run answer survives Reset Settings")
	Settings.set_value("meta/language_picked", false, false)


func test_world_overview_from_registry_and_save() -> void:
	var o: WorldOverview = (load("res://scenes/menu/world_overview.tscn") as PackedScene).instantiate()
	world.add_child(o)
	await frames(3)
	eq(o.cards.size(), WorldRegistry.world_count() + 1, "one card per world + the future-worlds card")
	eq(WorldOverview.world_state(WorldRegistry.world_by_order(1)), "current", "W01 current")
	eq(WorldOverview.world_state(WorldRegistry.world_by_order(2)), "locked", "W02 locked")
	check(o.find_child("Card_ComingSoon", true, false) != null, "future worlds card")
	await until(func() -> bool: return o.thumbnails_loaded() >= 1, 120)
	check(o.thumbnails_loaded() < WorldRegistry.world_count(), "thumbnails lazy (not all at once)", o.thumbnails_loaded())


func test_phase3_keys_translated_with_diacritics() -> void:
	var vi: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://i18n/vi.json"))
	for k in ["menu.play", "worlds.title", "map.locked.title", "card.replay", "settings.tab.access",
			"settings.reset_progress.body", "world.w05.name", "world_complete.title"]:
		check(vi.has(k), "vi has " + k)
	check(vi["settings.reset_progress.body"].contains("ộ") or vi["settings.reset_progress.body"].contains("ờ"), "Vietnamese diacritics kept")
	for w in WorldRegistry.worlds:
		check(vi.has(w.name_key), "world name translated: " + w.name_key)


func test_main_menu_live_locale_and_no_hardcoded_text() -> void:
	var m: MainMenu = (load("res://scenes/menu/main_menu.tscn") as PackedScene).instantiate()
	world.add_child(m)
	await frames(2)
	var en_play: String = m.map_btn.get_meta("label_text")
	Settings.set_value("language/locale", "vi", false)
	await frames(2)
	check(m.map_btn.get_meta("label_text") != en_play, "menu switched live to Vietnamese")
	Settings.set_value("language/locale", "en", false)
	await frames(2)
	eq(m.map_btn.get_meta("label_text"), en_play, "and back")


## §16: one UI action = one sound. Kit buttons play `ui_tap` themselves; map nodes, toggles and
## choice buttons are not Kit buttons and play it once each; sliders are silent while dragged.
func test_one_sound_per_action() -> void:
	var taps := func() -> int: return int(Audio.played_count.get("ui_tap", 0))
	var s := await _settings("gameplay")
	var rows := _rows(s)
	var cb := (rows["gameplay/screen_shake"] as Node).find_children("*", "CheckButton", true, false)[0] as CheckButton
	var n0: int = taps.call()
	cb.button_pressed = not cb.button_pressed
	eq(taps.call() - n0, 1, "toggle → one tap sound")
	cb.button_pressed = not cb.button_pressed
	n0 = taps.call()
	var slider := (rows["audio/music_volume"] as Node).find_children("*", "HSlider", true, false)[0] as HSlider
	var v0 := slider.value
	for v in [10, 20, 30, 40]:
		slider.value = v
	eq(taps.call() - n0, 0, "slider drag → no sound")
	slider.value = v0
	var choice := (rows["controls/handedness"] as Node).find_children("*", "Button", true, false).filter(
		func(b: Node) -> bool: return not (b is CheckButton))[0] as Button
	n0 = taps.call()
	choice.pressed.emit()
	eq(taps.call() - n0, 1, "choice button → one tap sound")
	Settings.set_value("controls/handedness", Settings.DEFAULTS["controls/handedness"], false)
	s.queue_free()
	await frames(1)
	Nav.params = {"world": 1}
	Nav.current = &"adventure_map"
	var m: AdventureMap = (load("res://scenes/map/adventure_map.tscn") as PackedScene).instantiate()
	world.add_child(m)
	await frames(2)
	n0 = taps.call()
	m.select(m.node_of(1))
	eq(taps.call() - n0, 1, "map node select → one tap sound")
	n0 = taps.call()
	(m.find_child("Recenter", true, false) as Button).pressed.emit()
	eq(taps.call() - n0, 1, "HUD button → one tap sound")
	n0 = taps.call()
	m._on_gate()
	eq(taps.call() - n0, 1, "gate → one tap sound")
	m.queue_free()
	await frames(1)
