class_name ComingSoon
extends Overlay
## Shown when a level is unlocked by progress but has no content / is unreleased.
## Nothing is loaded behind it.

signal back_requested

func setup(level: int) -> ComingSoon:
	var bg := ColorRect.new()
	bg.color = UiTheme.C.ui_bg
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var v := Kit.center_panel(self, 440)
	var ic := PixelIcon.new("lock", UiTheme.C.gold)
	ic.custom_minimum_size = Vector2(36, 36)
	var cc := CenterContainer.new()
	cc.add_child(ic)
	v.add_child(cc)
	v.add_child(Kit.label(tr("coming_soon.title"), "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER))
	var b := Kit.label(tr("coming_soon.body") % level, "MutedLabel", HORIZONTAL_ALIGNMENT_CENTER)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(380, 0)
	v.add_child(b)
	var back := Kit.button(tr("coming_soon.back"), "PrimaryButton", func() -> void: back_requested.emit())
	v.add_child(back)
	default_focus = back
	ready.connect(func() -> void: back.grab_focus())
	return self
