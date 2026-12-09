class_name LevelComplete
extends Overlay
## Level Complete (board 28): pips, deaths, time, unlock notice, Replay / Back to Map / Next (or Coming Soon).

signal next_requested
signal replay_requested
signal menu_requested

var next_btn: Button

func setup(level: int, deaths: int, time_ms: int, next_level: int) -> LevelComplete:
	add_child(Kit.scrim(0.55))
	var v := Kit.center_panel(self, 440)
	var title := Kit.label(tr("result.level_clear") % level, "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_color", UiTheme.C.gold)
	v.add_child(title)
	var pips := StagePips.new()
	pips.setup(5, 0, 5)
	var pc := CenterContainer.new()
	pc.add_child(pips)
	v.add_child(pc)
	var stats := Kit.hbox(32)
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	var secs := time_ms / 1000
	for s in [[str(deaths), tr("result.deaths")], ["%d:%02d" % [secs / 60, secs % 60], tr("result.time")]]:
		var c := Kit.vbox(0)
		c.add_child(Kit.label(s[0], "DisplayLabel", HORIZONTAL_ALIGNMENT_CENTER))
		c.add_child(Kit.label(s[1], "MutedLabel", HORIZONTAL_ALIGNMENT_CENTER))
		stats.add_child(c)
	v.add_child(stats)
	var un := Kit.label(tr("result.unlocked") % next_level, "", HORIZONTAL_ALIGNMENT_CENTER)
	un.add_theme_color_override("font_color", UiTheme.C.green)
	v.add_child(un)
	var row := Kit.hbox(10)
	var replay := Kit.button(tr("result.replay"), "SecondaryButton", func() -> void: replay_requested.emit())
	var menu := Kit.button(tr("result.map"), "SecondaryButton", func() -> void: menu_requested.emit())
	menu.name = "BackToMap"
	# Next only when the next level has content; otherwise the button says Coming Soon and opens
	# the Coming Soon screen (nothing is loaded).
	var next_ok := WorldRegistry.is_playable(next_level)
	next_btn = Kit.button(tr("result.next") if next_ok else tr("card.coming_soon"),
		"PrimaryButton" if next_ok else "SecondaryButton", func() -> void: next_requested.emit())
	next_btn.name = "Next"
	for b in [replay, menu, next_btn]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	v.add_child(row)
	default_focus = next_btn
	ready.connect(func() -> void: next_btn.grab_focus())
	return self
