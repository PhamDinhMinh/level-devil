class_name MainMenu
extends Screen
## Main Menu (board 22). Background = the current world's map art; title is live text from
## config (app_info.tres), never baked into art. Play / Continue comes from real progress:
## - no progress: PLAY → Level 001 Stage 1;
## - progress on a playable level: CONTINUE · LV n → that level, resume stage;
## - the current level has no gameplay yet (e.g. Level 002): CONTINUE · LV n opens the Adventure
##   Map focused on it (its Level Card says Coming Soon). Nothing unplayable is ever loaded.

var bg: TextureRect
var title: Label
var play_btn: Button
var map_btn: Button
var settings_btn: Button
var world_chip: PanelContainer
var progress_label: Label
var progress_bar: Control
var nib: NibMascot
var ledge: ColorRect
var version: Label
var debug_btn: Button
var _content: Control


func _ready() -> void:
	_build()
	_refresh()
	get_viewport().size_changed.connect(_layout)
	SaveService.progress_changed.connect(_refresh)
	Locale.locale_changed.connect(_on_locale)   # method callable: auto-disconnected when freed
	_layout()
	PerfTrace.mark("menu_ready")
	Audio.play_music()
	_maybe_first_run_language.call_deferred()
	if PerfTrace.autoplay and not PerfTrace.has_meta("autoplay_started"):
		PerfTrace.set_meta("autoplay_started", true)
		PerfTrace.run_autoplay()
	focus_default.call_deferred()


## What PLAY / CONTINUE does, from real progress only.
static func continue_target() -> Dictionary:
	var cur := SaveService.current_level()
	var fresh: bool = SaveService.data["levels"].is_empty()
	var w := WorldRegistry.world_of_level(cur)
	if WorldRegistry.is_playable(cur):
		return {"kind": "play", "level": cur, "fresh": fresh}
	return {"kind": "map", "level": cur, "world": w.order if w else 1, "fresh": false}


func _build() -> void:
	bg = TextureRect.new()
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	add_child(_scrim())
	_content = Control.new()
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)
	_build_content()


func _on_locale(_code: String) -> void:
	_rebuild()


func _rebuild() -> void:
	for c in _content.get_children():
		c.queue_free()
	_build_content()
	_refresh()
	_layout()
	focus_default()


func _build_content() -> void:
	title = Kit.label(Game.app_name(), "HeroLabel")
	title.add_theme_color_override("font_color", UiTheme.C.gold)
	title.add_theme_font_size_override("font_size", 38)
	_content.add_child(title)
	var tag := Kit.label(tr("menu.tagline"), "MutedLabel")
	tag.name = "Tagline"
	_content.add_child(tag)
	world_chip = Kit.chip("", UiTheme.C.ui_text)
	_content.add_child(world_chip)
	var col := Kit.vbox(10)
	col.name = "Buttons"
	_content.add_child(col)
	play_btn = Kit.icon_button("", "play", "PrimaryButton", _on_play)
	map_btn = Kit.icon_button(tr("menu.adventure_map"), "map", "SecondaryButton", _on_map)
	settings_btn = Kit.icon_button(tr("menu.settings"), "gear", "SecondaryButton", _on_settings)
	for b in [play_btn, map_btn, settings_btn]:
		b.custom_minimum_size = Vector2(270, 42)
		col.add_child(b)
	var prog := Kit.vbox(4)
	prog.name = "Progress"
	progress_label = Kit.label("", "PixelLabel")
	prog.add_child(progress_label)
	progress_bar = Kit.bar(0.0, 270)
	prog.add_child(progress_bar)
	_content.add_child(prog)
	ledge = ColorRect.new()
	ledge.color = UiTheme.C.gp_terrain
	ledge.custom_minimum_size = Vector2(96, 22)
	ledge.size = ledge.custom_minimum_size
	ledge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(ledge)
	nib = NibMascot.new("idle1", 3)
	_content.add_child(nib)
	version = Kit.label("v" + str(Game.app_info.version), "KeyLabel")
	_content.add_child(version)
	if Game.debug_features():
		debug_btn = Kit.button(tr("menu.debug_launcher"), "SecondaryButton", func() -> void: Nav.goto(&"launcher"))
		debug_btn.custom_minimum_size = Vector2(0, 32)
		debug_btn.add_theme_font_size_override("font_size", 12)
		_content.add_child(debug_btn)


## Left-side contrast scrim over the art (keeps text ≥ 7:1 on any world's map).
func _scrim() -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(UiTheme.C.ui_bg, 0.86))
	g.set_color(1, Color(UiTheme.C.ui_bg, 0.0))
	g.set_offset(1, 0.62)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 4
	var t := TextureRect.new()
	t.texture = gt
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _refresh() -> void:
	var cur := SaveService.current_level()
	var w := WorldRegistry.world_of_level(cur)
	if w == null:
		w = WorldRegistry.worlds[0]
	var tex := Assets.fetch(w.background) as Texture2D
	if bg.texture != tex:
		bg.texture = tex
	(world_chip.get_node("Text") as Label).text = "%s · %s" % [tr("world.number") % w.order, tr(w.name_key).to_upper()]
	var t := continue_target()
	var label := tr("menu.play") if t.fresh else tr("menu.continue") % t.level
	_set_button_text(play_btn, label)
	var done := SaveService.completed_count(1, WorldRegistry.total_levels())
	progress_label.text = "%s   %d / %d" % [tr("menu.total_progress"), done, WorldRegistry.total_levels()]
	var fill := progress_bar.get_node("Fill") as ColorRect
	fill.size.x = progress_bar.custom_minimum_size.x * float(done) / maxf(1.0, WorldRegistry.total_levels())


func _set_button_text(b: Button, text: String) -> void:
	for l in b.find_children("*", "Label", true, false):
		(l as Label).text = text
	b.custom_minimum_size.x = maxf(270, b.get_child(0).get_minimum_size().x + 48)


func _layout() -> void:
	var r := safe_rect()
	title.position = r.position + Vector2(4, 8)
	var tag := _content.get_node("Tagline") as Control
	title.reset_size()
	tag.position = Vector2(title.position.x + 2, title.position.y + title.size.y - 6)
	world_chip.reset_size()
	world_chip.position = Vector2(r.end.x - world_chip.size.x, r.position.y + 10)
	var col := _content.get_node("Buttons") as Control
	col.reset_size()
	col.position = Vector2(r.position.x + 4, r.position.y + maxf(118.0, r.size.y * 0.33))
	var prog := _content.get_node("Progress") as Control
	prog.reset_size()
	prog.position = Vector2(r.position.x + 4, r.end.y - prog.size.y - 4)
	ledge.position = Vector2(r.end.x - 150, r.end.y - 92)   # above the version / DEBUG row
	nib.reset_size()
	# The sprite's two bottom rows are empty: sink Nib by them so the feet touch the ledge.
	nib.position = Vector2(ledge.position.x + 30, ledge.position.y - nib.size.y + 2 * nib.scale_px)
	version.reset_size()
	version.position = Vector2(r.end.x - version.size.x, r.end.y - version.size.y)
	if debug_btn:
		debug_btn.reset_size()
		debug_btn.position = Vector2(version.position.x - debug_btn.size.x - 10, r.end.y - debug_btn.size.y + 4)


func focus_default() -> void:
	if play_btn and is_instance_valid(play_btn) and top_modal() == null:
		play_btn.grab_focus()


func _on_play() -> void:
	var t := continue_target()
	if t.kind == "play":
		Nav.play_level(t.level)
	else:
		Nav.open_map(t.world, t.level)


func _on_map() -> void:
	var cur := SaveService.current_level()
	var w := WorldRegistry.world_of_level(cur)
	Nav.open_map(w.order if w else 1, cur)


func _on_settings() -> void:
	open_modal(SettingsScreen.new().setup())


func on_back() -> void:
	open_modal(ConfirmDialog.make(tr("dialog.quit.title"), tr("dialog.quit.body"),
		tr("dialog.cancel"), tr("dialog.quit.confirm"), Game.quit_game, "DangerButton"))


func modals_changed() -> void:
	_refresh()


## First launch on a device whose language we don't ship: ask once (board 24 modal).
func _maybe_first_run_language() -> void:
	if Settings.get_value("meta/language_picked") or not Settings.get_value("language/use_device"):
		return
	var dev := OS.get_locale()
	if Locale.resolve(dev) == Locale.FALLBACK and not dev.begins_with(Locale.FALLBACK):
		open_modal(LanguagePicker.new().setup(true))
