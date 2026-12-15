extends TestSuite
## Save robustness, settings (live + persisted), localization & fonts, touch input, HUD layout.

const SAVE := "user://test_save.json"


func _write(p: String, text: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()


# ---- save -----------------------------------------------------------------------------------

func test_save_roundtrip_and_schema() -> void:
	SaveService.complete_stage(1, 1, 5)
	SaveService.record_death(1)
	SaveService.flush()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	eq(int(d.version), SaveService.SCHEMA_VERSION, "schema version written")
	eq(int(d.levels["1"].stages_done), 1, "stages_done written")
	eq(int(d.levels["1"].deaths), 1, "deaths written on flush")
	check(not FileAccess.file_exists(SAVE + ".tmp"), "no temp file left (atomic rename)")
	SaveService.load_save(SAVE)
	eq(SaveService.last_load_source, "main", "loaded from main file")
	eq(SaveService.stages_done(1), 1, "roundtrip ok")


func test_save_no_write_per_death_or_frame() -> void:
	SaveService.write_count = 0
	for i in 50:
		SaveService.record_death(1)
	await frames(30)
	eq(SaveService.write_count, 0, "50 deaths → 0 writes")
	SaveService.flush()
	SaveService.flush()
	eq(SaveService.write_count, 1, "flush writes once, second flush is a no-op")


func test_save_corrupt_main_recovers_backup() -> void:
	SaveService.complete_stage(1, 1, 5)
	SaveService.complete_stage(1, 2, 5)   # .bak now holds the 1-stage version
	_write(SAVE, "{ this is not json")
	SaveService.load_save(SAVE)
	eq(SaveService.last_load_source, "backup", "corrupt main → backup used")
	eq(SaveService.stages_done(1), 1, "backup progress restored")


func test_save_both_corrupt_defaults_no_crash() -> void:
	_write(SAVE, "\u0000\u0001garbage")
	_write(SAVE + ".bak", "[1,2,3]")
	SaveService.load_save(SAVE)
	eq(SaveService.last_load_source, "default", "both unreadable → defaults")
	eq(SaveService.stages_done(1), 0, "fresh progress")
	check(SaveService.save_now(), "can save again afterwards")


func test_save_truncated_and_wrong_types() -> void:
	# Phase 2.1: level 1 has stages_done 99 → clamped to 5, and 5/5 stages now also implies
	# completed (consistency rule). The non-bool "completed" / non-number "deaths" checks moved
	# to level 2, which has only 2 stages done, so the type validation is still asserted.
	_write(SAVE, '{"version": 1, "current_level": "x", "total_deaths": -5, "levels": {"1": {"stages_done": 99, "completed": "yes", "deaths": "many"}, "2": {"stages_done": 2, "completed": "yes", "deaths": "many"}, "abc": {}, "-2": {}, "3": 7}, "chests": [5, "a", 10.0]}')
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + ".bak"))
	SaveService.load_save(SAVE)
	eq(SaveService.last_load_source, "main", "hand-edited file still loads")
	eq(int(SaveService.data.current_level), 2, "bad current_level → derived from progress (level 1 complete → 2)")
	eq(int(SaveService.data.total_deaths), 0, "negative deaths clamped")
	eq(SaveService.stages_done(1), 5, "stages_done clamped to 5")
	eq(SaveService.is_completed(1), true, "5/5 stages ⇒ completed (consistency)")
	eq(SaveService.is_completed(2), false, "non-bool completed → false")
	eq(SaveService.deaths(1), 0, "non-number deaths → 0")
	eq(SaveService.deaths(2), 0, "non-number deaths → 0 (level 2)")
	eq(SaveService.data.levels.keys(), ["1", "2"], "invalid level keys dropped")
	eq(SaveService.data.chests, [5, 10], "invalid chest entries dropped")
	_write(SAVE, '{"version": 1, "levels": {"1": {"stages_')
	SaveService.load_save(SAVE)
	check(SaveService.last_load_source != "main", "truncated file rejected", SaveService.last_load_source)


func test_save_migration_v0() -> void:
	_write(SAVE, '{"version": 0, "current_level": 2, "levels": {"1": {"stages_done": 5, "completed": true, "deaths": 3}}}')
	SaveService.load_save(SAVE)
	eq(int(SaveService.data.version), SaveService.SCHEMA_VERSION, "v0 migrated to current schema")
	check(SaveService.is_completed(1) and SaveService.deaths(1) == 3, "v0 data preserved")
	eq(int(SaveService.data.levels["1"].best_time_ms), 0, "new field filled with default")


func test_settings_saved_separately() -> void:
	SaveService.reset_progress()
	Settings.set_value("audio/music_volume", 33)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	check(not d.has("audio") and not JSON.stringify(d).contains("music"), "save.json holds no settings")
	var cfg := ConfigFile.new()
	eq(cfg.load(Settings.path), OK, "settings.cfg exists")
	eq(cfg.get_value("audio", "music_volume"), 33, "setting persisted in settings.cfg")
	check(Settings.path != SaveService.path, "different files")


# ---- settings -------------------------------------------------------------------------------

func test_settings_sanitize_and_reload() -> void:
	Settings.set_value("audio/master_volume", 150, false)
	eq(Settings.get_value("audio/master_volume"), 100, "volume clamped to 100")
	Settings.set_value("controls/button_size", 10, false)
	eq(Settings.get_value("controls/button_size"), 80, "button size clamped to 80")
	Settings.set_value("graphics/fps_limit", 45, false)
	eq(Settings.get_value("graphics/fps_limit"), 60, "invalid FPS choice → default")
	Settings.set_value("controls/handedness", "middle", false)
	eq(Settings.get_value("controls/handedness"), "right", "invalid handedness → default")
	Settings.set_value("gameplay/auto_retry", false)
	Settings.load_settings(Settings.path)
	eq(Settings.get_value("gameplay/auto_retry"), false, "persisted value survives reload")
	_write(Settings.path, "[[[ broken")
	Settings.load_settings(Settings.path)
	eq(Settings.get_value("gameplay/auto_retry"), true, "corrupt settings.cfg → defaults, no crash")


func test_settings_apply_live_audio_fps() -> void:
	Settings.set_value("audio/music", false, false)
	check(Audio.bus_state("Music").muted, "music OFF mutes the Music bus")
	Settings.set_value("audio/music", true, false)
	Settings.set_value("audio/music_volume", 50, false)
	near(Audio.bus_state("Music").db, linear_to_db(0.5), 0.01, "music volume → bus dB")
	check(not Audio.bus_state("Music").muted, "music ON unmutes")
	Settings.set_value("audio/sfx", false, false)
	check(Audio.bus_state("SFX").muted, "SFX OFF mutes the SFX bus")
	Settings.set_value("audio/sfx", true, false)
	Settings.set_value("audio/master_volume", 0, false)
	check(Audio.bus_state("Master").muted, "master 0 mutes everything")
	Settings.set_value("audio/master_volume", 80, false)
	Settings.set_value("audio/mute_all", true, false)
	check(Audio.bus_state("Master").muted, "mute all")
	Settings.set_value("audio/mute_all", false, false)
	Settings.set_value("graphics/fps_limit", 30, false)
	eq(Engine.max_fps, 30, "FPS limit 30 applied")
	Settings.set_value("graphics/fps_limit", 60, false)
	eq(Engine.max_fps, 60, "FPS limit 60 applied")
	eq(Engine.physics_ticks_per_second, 60, "physics stays 60 Hz regardless")
	for b in ["Master", "Music", "SFX"]:
		check(AudioServer.get_bus_index(b) >= 0, "bus %s exists" % b)


func test_settings_apply_live_hud() -> void:
	var r := await add_runner(1, 1)
	var hud := r.hud
	await frames(2)
	Settings.set_value("gameplay/show_deaths", false, false)
	check(not hud.deaths_box.visible, "show deaths OFF hides the counter")
	Settings.set_value("gameplay/show_stage_progress", false, false)
	check(not hud.progress_box.visible, "show progress OFF hides the pips")
	Settings.set_value("gameplay/show_deaths", true, false)
	Settings.set_value("gameplay/show_stage_progress", true, false)
	if hud.sunset:
		# R3 World 01 (Sunset Mint, Visual Polish Gate): the minimal HUD never shows a death count.
		check(not hud.deaths_box.visible and hud.progress_box.visible, "pips back ON; deaths never shown in the minimal HUD")
	else:
		check(hud.deaths_box.visible and hud.progress_box.visible, "both back ON")
	var jr: Rect2 = hud.touch.buttons.jump
	var jump_w := jr.size.x
	check(jr.position.x > 422, "right-handed: jump on the right", jr)
	Settings.set_value("controls/handedness", "left", false)
	await frames(1)
	check((hud.touch.buttons.jump as Rect2).position.x < 422, "left-handed: jump on the left")
	check((hud.touch.buttons.move_left as Rect2).position.x > 422, "left-handed: move pad on the right")
	Settings.set_value("controls/handedness", "right", false)
	Settings.set_value("controls/button_size", 130, false)
	await frames(1)
	near((hud.touch.buttons.jump as Rect2).size.x, jump_w * 1.3, 0.01, "button size 130 % → jump 1.3 × its 100 % width")
	Settings.set_value("controls/button_opacity", 40, false)
	await frames(1)
	near(hud.touch.modulate.a, 0.4, 0.001, "button opacity applied")


func test_settings_panel_has_real_controls_only() -> void:
	var sp := SettingsScreen.new().setup()
	world.add_child(sp)
	await frames(2)
	var keys: Array = []
	for n in sp.find_children("*", "", true, false):
		if n.has_meta("setting_key"):
			keys.append(n.get_meta("setting_key"))
	for k in Settings.DEFAULTS:
		if k == "language/use_device" or k == "language/locale" or k == "audio/mute_all" or k.begins_with("meta/"):
			continue
		check(k in keys, "settings panel exposes %s" % k)
	for k in keys:
		check(Settings.DEFAULTS.has(k), "control %s is backed by a real setting" % k)
	sp.queue_free()


# ---- localization ---------------------------------------------------------------------------

func test_locales_catalog_and_shipping() -> void:
	eq(Locale.catalog.size(), 16, "16 locales planned in locales.json")
	eq(Array(Locale.available), ["en", "vi"], "only shipped + translated locales are offered")
	eq(Locale.resolve("vi_VN"), "vi", "vi_VN → vi")
	eq(Locale.resolve("en_GB"), "en", "en_GB → en")
	eq(Locale.resolve("fr_FR"), "en", "unshipped fr → fallback en")
	eq(Locale.native_name("vi"), "Tiếng Việt", "native name")


func test_translations_complete_and_switch_live() -> void:
	var en: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://i18n/en.json"))
	var vi: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://i18n/vi.json"))
	var missing := en.keys().filter(func(k: String) -> bool: return not vi.has(k))
	eq(missing, [], "every English key has a Vietnamese translation")
	var extra := vi.keys().filter(func(k: String) -> bool: return not en.has(k))
	eq(extra, [], "no orphan Vietnamese keys")
	Settings.set_value("language/locale", "vi", false)
	eq(TranslationServer.get_locale(), "vi", "TranslationServer switched to vi")
	eq(tr("pause.title"), vi["pause.title"], "tr() returns Vietnamese")
	Settings.set_value("language/locale", "en", false)
	eq(tr("pause.title"), en["pause.title"], "tr() back to English")
	check(not "game_name" in en and not "app.name" in en, "game name is not a translation key")


func test_placeholders_match() -> void:
	var en: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://i18n/en.json"))
	var vi: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://i18n/vi.json"))
	var bad: Array = []
	for k in en:
		if str(en[k]).count("%") != str(vi[k]).count("%"):
			bad.append(k)
	eq(bad, [], "format placeholders match in every string")


func test_fonts_cover_shipped_strings() -> void:
	for code in Locale.available:
		var strings: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://i18n/%s.json" % code))
		var chars := {}
		for k in strings:
			for ch in str(strings[k]):
				if ch != " " and ch != "\n" and ch != "%":
					chars[ch] = true
		for role in ["display", "pixel", "body"]:
			var f: Font = UiTheme.font(role, code)
			var miss: Array = []
			for ch in chars:
				if not f.has_char(ch.unicode_at(0)):
					miss.append(ch)
			eq(miss, [], "%s font '%s' covers every %s character" % [role, f.resource_name if f.resource_name else f.get_class(), code])
	check(not Locale.uses_pixel_fonts("vi"), "Vietnamese uses Noto Sans (pixel fonts lack its diacritics)")
	check(Locale.uses_pixel_fonts("en"), "English keeps the pixel fonts")


# ---- input ----------------------------------------------------------------------------------

func test_multitouch_move_and_jump_together() -> void:
	var r := await add_runner(1, 1)
	var tc := r.hud.touch
	await frames(2)
	var xf := tc.get_global_transform_with_canvas()
	var mr := Rect2(xf * (tc.buttons.move_right as Rect2).get_center(), Vector2.ZERO)
	var jb := Rect2(xf * (tc.buttons.jump as Rect2).get_center(), Vector2.ZERO)
	var ml := Rect2(xf * (tc.buttons.move_left as Rect2).get_center(), Vector2.ZERO)
	touch(0, mr.position, true)
	await get_tree().process_frame
	touch(1, jb.position, true)
	await get_tree().process_frame
	check(Input.is_action_pressed("move_right") and Input.is_action_pressed("jump"), "two fingers: move + jump held together")
	await frames(3)
	check(r.stage.player.velocity.y < 0.0 and r.stage.player.velocity.x > 0.0, "player runs and jumps at once")
	touch(1, jb.position, false)
	await get_tree().process_frame
	check(Input.is_action_pressed("move_right") and not Input.is_action_pressed("jump"), "lifting jump keeps moving")
	drag(0, ml.position)
	await get_tree().process_frame
	check(Input.is_action_pressed("move_left") and not Input.is_action_pressed("move_right"), "slide thumb right → left switches direction")
	touch(0, ml.position, false)
	await get_tree().process_frame
	eq(tc.pressed_actions(), [], "all released")
	# Stuck-input guard: a finger held while pausing is released.
	touch(2, mr.position, true)
	await get_tree().process_frame
	r.pause()
	check(not Input.is_action_pressed("move_right"), "touch released on pause")
	eq(tc.pressed_actions(), [], "touch tracker cleared on pause")
	r.resume()


func test_keyboard_and_gamepad_mapped() -> void:
	var want := {"move_left": [KEY_LEFT, KEY_A], "move_right": [KEY_RIGHT, KEY_D], "jump": [KEY_SPACE, KEY_UP, KEY_W], "pause": [KEY_ESCAPE]}
	for a in want:
		var keys: Array = []
		var joy := false
		for e in InputMap.action_get_events(a):
			if e is InputEventKey:
				keys.append((e as InputEventKey).physical_keycode if (e as InputEventKey).physical_keycode else (e as InputEventKey).keycode)
			elif e is InputEventJoypadButton or e is InputEventJoypadMotion:
				joy = true
		for k in want[a]:
			check(k in keys, "%s bound to %s" % [a, OS.get_keycode_string(k)])
		check(joy, "%s has a gamepad binding" % a)


func test_keyboard_event_moves_player() -> void:
	var s := await add_stage(stage_path(1))
	var e := InputEventKey.new()
	e.physical_keycode = KEY_D
	e.keycode = KEY_D
	e.pressed = true
	Input.parse_input_event(e)
	await frames(20)
	check(s.player.velocity.x > 100.0, "keyboard D moves right")
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	var jb := InputEventJoypadButton.new()
	jb.button_index = JOY_BUTTON_A
	jb.pressed = true
	Input.parse_input_event(jb)
	await frames(3)
	check(s.player.velocity.y < 0.0, "gamepad A jumps")
	jb = jb.duplicate()
	jb.pressed = false
	Input.parse_input_event(jb)


# ---- HUD layout across aspect ratios --------------------------------------------------------

func test_hud_layout_aspects() -> void:
	var r := await add_runner(1, 1)
	var hud := r.hud
	var sizes := {"16:9": Vector2(844, 475), "19.5:9": Vector2(844, 390), "20:9": Vector2(867, 390), "21:9": Vector2(910, 390), "4:3": Vector2(844, 633)}
	var report := {}
	for k in sizes:
		hud.root.size = sizes[k]
		await get_tree().process_frame
		await get_tree().process_frame
		var area := Rect2(Vector2.ZERO, sizes[k])
		var safe := Rect2(hud.insets.position, sizes[k] - hud.insets.position - hud.insets.size)
		if hud.sunset:
			# R3 reference HUD (board 49): everything sits inside the stage's fixed view, which
			# refits on every size; the device safe area (notch, gesture bar) still applies.
			var dev := Rect2(hud.insets.position - Hud.DESIGN_INSETS.position,
				hud.insets.size - Hud.DESIGN_INSETS.size)
			var dev_safe := Rect2(dev.position, sizes[k] - dev.position - dev.size)
			safe = hud.play_rect.intersection(dev_safe)
		var rects := {"pause": hud.pause_btn.get_rect(), "restart": hud.restart_btn.get_rect(),
			"pips": hud.progress_box.get_rect()}
		if hud.deaths_box.visible:
			rects["deaths"] = hud.deaths_box.get_rect()
		for b in hud.touch.buttons:
			rects[b] = hud.touch.buttons[b]
		# Touch buttons follow the approved reference layout (WORLD_01_TOUCH_CONTROLS_REVIEW §6): on
		# screens taller than 16:9 they sit in the band under the room, outside the play area, so they are
		# held to the device safe area. HUD icons stay inside the play area. Suite 28 checks the layout itself.
		var touch_safe := safe
		if hud.sunset:
			var dev2 := Rect2(hud.insets.position - Hud.DESIGN_INSETS.position,
				hud.insets.size - Hud.DESIGN_INSETS.size)
			touch_safe = Rect2(dev2.position, sizes[k] - dev2.position - dev2.size)
		var bad: Array = []
		for n in rects:
			var rc: Rect2 = rects[n]
			var bound: Rect2 = touch_safe if hud.touch.buttons.has(n) else safe
			if not bound.grow(0.5).encloses(rc):
				bad.append(n)
		eq(bad, [], "%s: all HUD elements inside the safe area" % k)
		var names := rects.keys()
		var overlaps: Array = []
		for i in names.size():
			for j in range(i + 1, names.size()):
				if (rects[names[i]] as Rect2).intersects(rects[names[j]]):
					overlaps.append("%s/%s" % [names[i], names[j]])
		eq(overlaps, [], "%s: no HUD overlaps" % k)
		report[k] = {"jump": rects.jump, "pause": rects.pause}
	metric("hud_layouts", str(report))
