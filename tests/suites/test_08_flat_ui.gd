extends TestSuite
## Phase 2.1 Flat UI (docs/FLAT_UI_GUIDELINES.md): no bottom base, bevel or shadow on any button
## state, no content shift when pressed, a visible focus ring, and a distinct disabled state.


func _flat(sb: StyleBox) -> StyleBoxFlat:
	return sb as StyleBoxFlat


func test_theme_buttons_are_flat() -> void:
	var t: Theme = Game.ui_theme
	for v in UiTheme.BUTTON_VARIATIONS:
		var normal := _flat(t.get_stylebox("normal", v))
		check(normal != null, "%s normal is a StyleBoxFlat" % v)
		for st in UiTheme.BUTTON_STATES:
			var sb := _flat(t.get_stylebox(st, v))
			if not check(sb != null, "%s.%s exists" % [v, st]):
				continue
			check(sb.shadow_size == 0 and sb.shadow_offset == Vector2.ZERO, "%s.%s: no shadow" % [v, st])
			eq(sb.border_width_bottom, sb.border_width_top, "%s.%s: no bottom base (bottom = top border)" % [v, st])
			eq(sb.border_width_left, sb.border_width_top, "%s.%s: even border" % [v, st])
			check(not sb.skew, "%s.%s: no skew" % [v, st])
			# Same content box in every state → the label never moves when pressed/hovered.
			for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
				eq(sb.get_content_margin(side), normal.get_content_margin(side), "%s.%s: content margin %d unchanged" % [v, st, side])
			eq(sb.corner_radius_top_left if st != "focus" else UiTheme.BUTTON_RADIUS, UiTheme.BUTTON_RADIUS, "%s.%s: radius kept" % [v, st])
		var pressed := _flat(t.get_stylebox("pressed", v))
		check(pressed.bg_color != normal.bg_color, "%s: pressed state changes colour" % v)
		eq(pressed.border_width_top, 0, "%s: pressed has no border" % v)
		var focus := _flat(t.get_stylebox("focus", v))
		check(not focus.draw_center and focus.border_width_top >= 2, "%s: focus ring ≥ 2 px" % v)
		check(focus.expand_margin_top > 0, "%s: focus ring drawn outside (no layout change)" % v)
		var dis := _flat(t.get_stylebox("disabled", v))
		check(dis.bg_color != normal.bg_color, "%s: disabled fill differs" % v)
		check(t.get_color("font_disabled_color", v).a < 0.6, "%s: disabled label muted" % v)


func test_panel_has_no_drop_shadow() -> void:
	var p := _flat(Game.ui_theme.get_stylebox("panel", "PanelContainer"))
	check(p.shadow_size == 0 and p.shadow_offset == Vector2.ZERO, "panel: no drop shadow / offset base")


func test_no_bevel_code_left_in_ui() -> void:
	# Source scan: nothing in ui/ or scenes/ builds a bottom base or a shadow for UI.
	var offenders: Array = []
	for dir in ["res://ui", "res://ui/theme", "res://ui/hud", "res://ui/overlays", "res://scenes/debug", "res://scenes/level"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"):
				continue
			var src := FileAccess.get_file_as_string(dir.path_join(f))
			for bad in ["border_width_bottom", "shadow_offset", "shadow_size", "shadow_color"]:
				if bad in src:
					offenders.append("%s:%s" % [f, bad])
	eq(offenders, [], "no bottom-border bevel or shadow in UI code")


func test_pressed_button_content_does_not_move() -> void:
	var b := Kit.button("OK", "PrimaryButton")
	b.position = Vector2(100, 100)
	world.add_child(b)
	await frames(2)
	var normal_rect := b.get_theme_stylebox("normal").get_minimum_size()
	var pressed_rect := b.get_theme_stylebox("pressed").get_minimum_size()
	eq(pressed_rect, normal_rect, "pressed min size == normal min size")
	var sz := b.size
	b.button_pressed = true
	b.toggle_mode = true
	await frames(1)
	eq(b.size, sz, "button size unchanged when pressed")


func test_hud_icon_buttons_flat() -> void:
	var r := await add_runner(1, 1)
	for b in [r.hud.pause_btn, r.hud.restart_btn]:
		var sb := b.get_theme_stylebox("normal") as StyleBoxFlat
		eq(sb.border_width_bottom, 0, "HUD %s: no bottom base" % b.name)
		check(sb.shadow_size == 0, "HUD %s: no shadow" % b.name)


func test_touch_theme_has_no_sticky_hover() -> void:
	var t := UiTheme.build("en", 1)
	for v in UiTheme.BUTTON_VARIATIONS:
		var n := _flat(t.get_stylebox("normal", v))
		var h := _flat(t.get_stylebox("hover", v))
		eq(h.bg_color, n.bg_color, "%s: touch hover = normal (no stuck highlight after a tap)" % v)
		check(_flat(t.get_stylebox("pressed", v)).bg_color != n.bg_color, "%s: touch still shows pressed" % v)
	var d := UiTheme.build("en", 0)
	check(_flat(d.get_stylebox("hover", "PrimaryButton")).bg_color != _flat(d.get_stylebox("normal", "PrimaryButton")).bg_color, "desktop keeps a hover highlight")
