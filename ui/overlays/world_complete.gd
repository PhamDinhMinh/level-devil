class_name WorldComplete
extends Overlay
## World Complete (board 28 family). Reusable: shown by the Adventure Map when the level just
## finished was the world's last (boss) level. Real data only: levels cleared and total deaths of
## that world, and what happens next (next world unlocked, or Coming Soon). No rewards.
## W01 is never marked complete by the game itself in Phase 3 (its boss level has no content);
## tests drive this screen with a save fixture.

signal continue_requested

var world_order := 0
var continue_btn: Button


func setup(w: WorldDef) -> WorldComplete:
	world_order = w.order
	name = "WorldComplete"
	add_child(Kit.scrim(0.7))
	var v := Kit.center_panel(self, 440)
	var ic := PixelIcon.new("trophy", UiTheme.C.gold)
	ic.custom_minimum_size = Vector2(40, 40)
	var cc := CenterContainer.new()
	cc.add_child(ic)
	v.add_child(cc)
	var t := Kit.label(tr("world_complete.title") % w.order, "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	t.add_theme_color_override("font_color", UiTheme.C.gold)
	v.add_child(t)
	v.add_child(Kit.label(tr(w.name_key), "DisplayLabel", HORIZONTAL_ALIGNMENT_CENTER))
	var deaths := 0
	for lv in range(w.first_level, w.last_level() + 1):
		deaths += SaveService.deaths(lv)
	var done := SaveService.completed_count(w.first_level, w.last_level())
	var stats := Kit.label(tr("world_complete.body") % ["%d / %d" % [done, w.level_count], deaths], "MutedLabel", HORIZONTAL_ALIGNMENT_CENTER)
	stats.name = "Stats"
	v.add_child(stats)
	var nxt := WorldRegistry.world_by_order(w.order + 1)
	if nxt:
		var key := "world_complete.next" if nxt.released else "world_complete.next_soon"
		var nl := Kit.label(tr(key) % nxt.order, "", HORIZONTAL_ALIGNMENT_CENTER)
		nl.name = "Next"
		nl.add_theme_color_override("font_color", UiTheme.C.green if nxt.released else UiTheme.C.ui_text_muted)
		v.add_child(nl)
	continue_btn = Kit.button(tr("world_complete.continue"), "PrimaryButton", func() -> void:
		continue_requested.emit()
		close())
	continue_btn.name = "Continue"
	v.add_child(continue_btn)
	default_focus = continue_btn
	return self
