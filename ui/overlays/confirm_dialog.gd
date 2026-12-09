class_name ConfirmDialog
extends Overlay
## Two-button confirmation. Default focus = the safe (cancel) option.

var confirm_btn: Button
var cancel_btn: Button

static func make(title: String, body: String, cancel_text: String, confirm_text: String,
		on_confirm: Callable, confirm_variation: String = "DangerButton", on_cancel: Callable = Callable()) -> ConfirmDialog:
	var d := ConfirmDialog.new()
	d.add_child(Kit.scrim(0.8))
	var v := Kit.center_panel(d, 420)
	v.add_child(Kit.label(title, "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER))
	var b := Kit.label(body, "MutedLabel", HORIZONTAL_ALIGNMENT_CENTER)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(370, 0)
	v.add_child(b)
	var row := Kit.hbox(12)
	d.cancel_btn = Kit.button(cancel_text, "SecondaryButton", func() -> void:
		d.close()
		if on_cancel.is_valid():
			on_cancel.call())
	d.confirm_btn = Kit.button(confirm_text, confirm_variation, func() -> void:
		d.close()
		on_confirm.call())
	d.cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.confirm_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(d.cancel_btn)
	row.add_child(d.confirm_btn)
	v.add_child(row)
	d.default_focus = d.cancel_btn
	d.ready.connect(func() -> void: d.cancel_btn.grab_focus())
	return d
