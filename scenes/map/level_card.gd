class_name LevelCard
extends PanelContainer
## Level Card (board 21 component): 240 pt wide, #251F45, radius 16, 3 pt blue stroke.
## Shows only real data: level number, world, 5 stage bars from the save, deaths, best time,
## status. Action: PLAY (fresh) / CONTINUE (stages done) / REPLAY (completed), or a disabled
## COMING SOON for levels without gameplay. No stars, coins or rewards.
## The map places it next to the selected node, inside the clear area (never over the node or
## the HUD); see AdventureMap.place_card().
##
## Compact mode (board 43, Phase 4.1): screens under 400 pt tall (every landscape phone) get one
## 272 × 64 row: a level badge, one line of status, 16 × 6 pips and a flat 48 × 48 gold action
## tile. No close button: tapping the map outside closes it. Same node names (Title, StageBars,
## Status, Action) as the full card.

signal play_requested(level: int)
signal close_requested

const WIDTH := 240.0
const COMPACT_SIZE := Vector2(272, 64)
const COMPACT_BELOW_H := 400.0   ## Viewport height (pt) under which the map uses the compact card.

var level := 0
var state := ""
var action_btn: Button
var close_btn: Button
var status_label: Label
var compact := false


func setup(lv: int, node_state: String, use_compact := false, has_chest := false) -> LevelCard:
	level = lv
	state = node_state
	name = "LevelCard"
	mouse_filter = Control.MOUSE_FILTER_STOP
	if use_compact:
		return _setup_compact(has_chest)
	custom_minimum_size = Vector2(WIDTH, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = UiTheme.C.ui_surface
	sb.border_color = UiTheme.C.blue
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(14)
	add_theme_stylebox_override("panel", sb)
	var v := Kit.vbox(6)
	add_child(v)
	var head := Kit.hbox(8)
	var tcol := Kit.vbox(0)
	tcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var w := WorldRegistry.world_of_level(lv)
	var wl := Kit.label(tr("world.number") % (w.order if w else 0), "PixelLabel")
	wl.add_theme_font_size_override("font_size", 10)
	wl.add_theme_color_override("font_color", UiTheme.C.gold)
	tcol.add_child(wl)
	var title := Kit.label(tr("card.level") % lv, "DisplayLabel")
	title.name = "Title"
	title.add_theme_font_size_override("font_size", 22)
	tcol.add_child(title)
	head.add_child(tcol)
	close_btn = Kit.icon_only("close", func() -> void: close_requested.emit(), "SecondaryButton", 28)
	close_btn.name = "Close"
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	head.add_child(close_btn)
	v.add_child(head)
	# Stage bars (5 × h10): green done, gold next, dim todo.
	var done := SaveService.stages_done(lv)
	var completed := SaveService.is_completed(lv)
	var bars := Kit.hbox(4)
	bars.name = "StageBars"
	for i in 5:
		var r := ColorRect.new()
		r.custom_minimum_size = Vector2(0, 10)
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if completed or i < done:
			r.color = UiTheme.C.green
		elif i == done and state in ["current", "in_progress"]:
			r.color = UiTheme.C.gold
		else:
			r.color = Color(1, 1, 1, 0.15)
		bars.add_child(r)
	v.add_child(bars)
	status_label = Kit.label(_status_text(done, completed), "KeyLabel")
	status_label.name = "Status"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.custom_minimum_size.x = WIDTH - 28.0   # autowrap needs a width, else it grows tall
	v.add_child(status_label)
	if state != "coming_soon":
		var stats := Kit.hbox(16)
		stats.name = "Stats"
		stats.add_child(_stat("skull", str(SaveService.deaths(lv))))
		var best := SaveService.best_time_ms(lv)
		stats.add_child(_stat("clock", _fmt_ms(best) if best > 0 else "--:--"))
		v.add_child(stats)
	var playable := NodeState.playable(state)
	var text := tr("card.coming_soon")
	if playable:
		text = tr("card.replay") if completed else (tr("card.continue") % (done + 1) if done > 0 else tr("card.play"))
	action_btn = Kit.icon_button(text, "play" if playable else "hourglass",
		"PrimaryButton" if playable else "SecondaryButton",
		func() -> void: if NodeState.playable(state): play_requested.emit(level))
	action_btn.name = "Action"
	action_btn.disabled = not playable
	action_btn.custom_minimum_size = Vector2(0, 40)
	v.add_child(action_btn)
	return self


func _setup_compact(has_chest: bool) -> LevelCard:
	compact = true
	custom_minimum_size = COMPACT_SIZE
	var sb := StyleBoxFlat.new()
	sb.bg_color = UiTheme.C.ui_surface
	sb.border_color = UiTheme.C.blue
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(5)
	sb.content_margin_left = 8
	add_theme_stylebox_override("panel", sb)
	var row := Kit.hbox(10)
	add_child(row)
	var done := SaveService.stages_done(level)
	var completed := SaveService.is_completed(level)
	# Level badge: the number on a darker tile (gold tile on a chest level, as on the board).
	var badge := PanelContainer.new()
	badge.name = "Badge"
	badge.custom_minimum_size = Vector2(42, 42)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = UiTheme.C.gold if has_chest and not completed else UiTheme.C.ui_surface_2
	bsb.set_corner_radius_all(8)
	badge.add_theme_stylebox_override("panel", bsb)
	var title := Kit.label("%03d" % level, "PixelLabel")
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", UiTheme.C.ui_text_dark if has_chest and not completed else UiTheme.C.ui_text)
	badge.add_child(title)
	row.add_child(badge)
	var col := Kit.vbox(6)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	status_label = Kit.label(_compact_text(done, completed, has_chest), "KeyLabel")
	status_label.name = "Status"
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", UiTheme.C.ui_text)
	status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	status_label.custom_minimum_size.x = 148.0
	status_label.clip_text = true
	col.add_child(status_label)
	var bars := Kit.hbox(3)
	bars.name = "StageBars"
	for i in 5:
		var r := ColorRect.new()
		r.custom_minimum_size = Vector2(16, 6)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if completed or i < done:
			r.color = UiTheme.C.green
		elif i == done and state in ["current", "in_progress"]:
			r.color = UiTheme.C.gold
		else:
			r.color = Color(1, 1, 1, 0.15)
		bars.add_child(r)
	col.add_child(bars)
	row.add_child(col)
	var playable := NodeState.playable(state)
	var text := tr("card.coming_soon")
	if playable:
		text = tr("card.replay") if completed else (tr("card.continue") % (done + 1) if done > 0 else tr("card.play"))
	var icon := "hourglass"
	if playable:
		icon = "restart" if completed else "play"
	action_btn = Kit.icon_only(icon, func() -> void: if NodeState.playable(state): play_requested.emit(level),
		"PrimaryButton" if playable else "SecondaryButton", 48.0)
	action_btn.name = "Action"
	action_btn.set_meta("label_text", text)    # the full-card wording, for tests and accessibility
	action_btn.tooltip_text = text
	action_btn.disabled = not playable
	action_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(action_btn)
	return self


func _compact_text(done: int, completed: bool, has_chest: bool) -> String:
	if state == "coming_soon":
		return tr("card.compact.coming_soon")
	if completed:
		var best := SaveService.best_time_ms(level)
		return tr("card.compact.best") % _fmt_ms(best) if best > 0 else tr("card.compact.completed")
	if has_chest:
		return tr("card.compact.chest") % done
	if done > 0:
		return tr("card.compact.progress") % [done, done + 1]
	return tr("card.compact.new")


func _status_text(done: int, completed: bool) -> String:
	if state == "coming_soon":
		return tr("card.status.coming_soon")
	if completed:
		return tr("card.status.completed")
	if done > 0:
		return tr("card.status.progress") % [done, 5]
	return tr("card.status.new")


func _stat(icon: String, text: String) -> HBoxContainer:
	var h := Kit.hbox(6)
	var ic := PixelIcon.new(icon, UiTheme.C.ui_text_muted)
	ic.custom_minimum_size = Vector2(14, 14)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	h.add_child(Kit.label(text, "PixelLabel"))
	return h


static func _fmt_ms(ms: int) -> String:
	var s := ms / 1000
	return "%d:%02d.%d" % [s / 60, s % 60, (ms % 1000) / 100]
