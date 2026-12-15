extends Control
## Debug launcher (debug builds only; Nav.allowed() refuses it in release, and the release entry
## is the Main Menu): jump straight to any stage of Levels 001–005, continue from save, test the
## Coming Soon guard (Level 006), open settings, switch language, reset progress, debug overlay.
## Opened with --launcher on the command line or from the Main Menu's DEBUG button.

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Locale.locale_changed.connect(func(_c: String) -> void: _rebuild.call_deferred())
	SaveService.progress_changed.connect(func() -> void: _rebuild.call_deferred())
	Audio.stop_music()
	_rebuild()
	PerfTrace.mark("launcher_ready")
	_warm_continue()
	if PerfTrace.autoplay and not PerfTrace.has_meta("autoplay_started"):
		PerfTrace.set_meta("autoplay_started", true)
		PerfTrace.run_autoplay()


## Warm what "Continue" needs (level runner + the stage it resumes) in background threads while
## the menu is idle. Requested from _ready: measured on device, starting it after the first frame
## did not complete in time, and the effect on the first frame is within run-to-run noise.
func _warm_continue() -> void:
	LevelRunner.warm_scene(Game.LEVEL_SCENE)
	var d1 := WorldRegistry.level_def(1)
	if d1:
		var rs := SaveService.resume_stage(1, d1.stage_count())
		if d1.stages[rs - 1].has_content():
			LevelRunner.warm_scene(d1.stages[rs - 1].scene)


func _rebuild() -> void:
	for c in get_children():
		c.queue_free()
	var bg := ColorRect.new()
	bg.color = UiTheme.C.ui_bg
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in [["left", 56], ["right", 56], ["top", 18], ["bottom", 20]]:
		margin.add_theme_constant_override("margin_" + side[0], side[1])
	add_child(margin)
	var cols := Kit.hbox(28)
	margin.add_child(cols)
	# Left column: identity + progress.
	var left := Kit.vbox(6)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(left)
	var name_l := Kit.label(Game.app_name(), "HeroLabel")
	name_l.add_theme_color_override("font_color", UiTheme.C.gold)
	left.add_child(name_l)
	left.add_child(Kit.label(tr("launcher.title"), "PixelLabel"))
	left.add_child(Kit.label(tr("launcher.subtitle"), "MutedLabel"))
	var done := SaveService.stages_done(1)
	var status := tr("launcher.completed") if SaveService.is_completed(1) else tr("launcher.in_progress")
	var prog := Kit.label(tr("launcher.progress") % [done, status, SaveService.deaths(1)], "MutedLabel")
	prog.name = "Progress"
	left.add_child(prog)
	var resume := SaveService.resume_stage(1)
	var cont_text := tr("launcher.replay") if SaveService.is_completed(1) else tr("launcher.continue") % resume
	var cont := Kit.button(cont_text, "PrimaryButton", func() -> void: Game.play_level(1))
	cont.name = "Continue"
	left.add_child(cont)
	# Stage jump: one row per batch 1 level (L001–L005), a button per stage. Levels / stages
	# without content are disabled. Level 001 keeps the node names Stage1..Stage5.
	var grid := GridContainer.new()
	grid.name = "StageGrid"
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	for lv in range(1, 6):
		var def := WorldRegistry.level_def(lv)
		var tag := Kit.label("L%03d" % lv, "KeyLabel")
		tag.custom_minimum_size = Vector2(44, 0)
		grid.add_child(tag)
		for i in range(1, 6):
			var lvl := lv
			var idx := i
			var b := Kit.button("%d" % i if lv > 1 else tr("launcher.stage") % i, "SecondaryButton", func() -> void: Game.play_level(lvl, idx))
			b.name = "Stage%d" % i if lv == 1 else "L%dStage%d" % [lv, i]
			b.custom_minimum_size = Vector2(0, 30)
			b.add_theme_font_size_override("font_size", 12)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.disabled = def == null or i > def.stage_count() or not def.stages[i - 1].has_content()
			grid.add_child(b)
	var scroll := ScrollContainer.new()
	scroll.name = "StageScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	left.add_child(scroll)
	var l2 := Kit.button(tr("launcher.level2"), "SecondaryButton", func() -> void: Game.play_level(6))
	l2.name = "Level2"
	left.add_child(l2)
	# Right column: settings & tools.
	var right := Kit.vbox(8)
	right.custom_minimum_size = Vector2(250, 0)
	cols.add_child(right)
	right.add_child(Kit.button(tr("launcher.settings"), "SecondaryButton", func() -> void:
		add_child(SettingsScreen.new().setup())))
	var langs := Kit.hbox(6)
	for code in Locale.available:
		var c: String = code
		var lb := Kit.button(Locale.native_name(c), "PrimaryButton" if Locale.current == c else "SecondaryButton", func() -> void:
			Settings.set_value("language/use_device", false)
			Settings.set_value("language/locale", c))
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.add_theme_font_size_override("font_size", 14)
		# Each native name is drawn in its own locale's font (no per-glyph font mixing).
		lb.add_theme_font_override("font", UiTheme.font("display", c))
		langs.add_child(lb)
	right.add_child(Kit.label(tr("launcher.language"), "PixelLabel"))
	right.add_child(langs)
	var lab := Kit.button(tr("launcher.physics_lab"), "SecondaryButton", func() -> void: Nav.goto(&"physics_lab"))
	lab.name = "PhysicsLab"
	right.add_child(lab)
	var dbg := CheckButton.new()
	dbg.text = tr("launcher.debug")
	dbg.button_pressed = Game.debug_overlay
	dbg.toggled.connect(Game.set_debug_overlay)
	right.add_child(dbg)
	right.add_child(Kit.button(tr("launcher.reset"), "DangerButton", func() -> void:
		add_child(ConfirmDialog.make(tr("dialog.reset_progress.title"), tr("dialog.reset_progress.body"),
			tr("dialog.cancel"), tr("dialog.reset_progress.confirm"), SaveService.reset_progress))))
	var ver := Kit.label("v" + Game.app_info.version + " · " + Locale.current, "KeyLabel")
	right.add_child(ver)


## Android Back (quit_on_go_back is off) / Esc: close the top panel first. Android Back on the
## bare launcher goes to the Main Menu (Esc on desktop does nothing there).
func handle_back(to_menu_if_empty: bool = false) -> bool:
	for i in range(get_child_count() - 1, -1, -1):
		var c := get_child(i)
		if c is Overlay and not c.is_queued_for_deletion():
			c.close()
			return true
	if to_menu_if_empty and not Nav.busy:
		Nav.goto(&"main_menu")
	return false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_back(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and handle_back():
		get_viewport().set_input_as_handled()
