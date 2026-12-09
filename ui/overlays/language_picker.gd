class_name LanguagePicker
extends Overlay
## Language picker (board 24). Lists only shipped locales with complete translations
## (Locale.available); each native name is drawn in its own locale's font. Picking applies live
## (no reload) and turns "Use device language" off. first_run: shown once on a device whose
## language we don't ship; Back / Skip keeps the fallback and records the answer.

signal picked(code: String)

var first_run := false
var buttons := {}   ## code -> Button


func setup(is_first_run: bool = false) -> LanguagePicker:
	first_run = is_first_run
	name = "LanguagePicker"
	add_child(Kit.scrim(0.85))
	var v := Kit.center_panel(self, 420)
	var ic := PixelIcon.new("globe", UiTheme.C.gold)
	ic.custom_minimum_size = Vector2(32, 32)
	var cc := CenterContainer.new()
	cc.add_child(ic)
	v.add_child(cc)
	v.add_child(Kit.label(tr("language.title"), "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER))
	var body := Kit.label(tr("language.body"), "MutedLabel", HORIZONTAL_ALIGNMENT_CENTER)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(360, 0)
	v.add_child(body)
	var row := Kit.hbox(10)
	for code in Locale.available:
		var c: String = code
		var b := Kit.button(Locale.native_name(c), "PrimaryButton" if Locale.current == c else "SecondaryButton",
			func() -> void: _pick(c))
		b.name = "Lang_" + c
		b.add_theme_font_override("font", UiTheme.font("display", c))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
		buttons[c] = b
	v.add_child(row)
	var skip := Kit.button(tr("language.keep") if first_run else tr("settings.close"), "SecondaryButton", back)
	skip.name = "Skip"
	v.add_child(skip)
	default_focus = buttons.get(Locale.current, skip)
	return self


func _pick(code: String) -> void:
	Settings.set_value("language/use_device", false)
	Settings.set_value("language/locale", code)
	Settings.set_value("meta/language_picked", true)
	picked.emit(code)
	close()


func back() -> void:
	if first_run:
		Settings.set_value("meta/language_picked", true)
	close()
