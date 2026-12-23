class_name LicencesScreen
extends Overlay
## Licences of the shipped fonts (SIL OFL 1.1) and of the engine (W01-030): Settings → General → Data.
## The texts are the files next to the fonts, shown unchanged in English; the Android preset ships them through
## its include filter (tools/setup_android_preset.py). Keep NOTICES in step with art/fonts/README.md.

const NOTICES := [
	["Pixelify Sans, Pixelify Sans LD (modified: the digit 5 is redrawn)", "res://art/fonts/OFL_PixelifySans.txt"],
	["Silkscreen", "res://art/fonts/OFL_Silkscreen.txt"],
	["Noto Sans", "res://art/fonts/OFL_NotoSans.txt"],
]

var scroll: ScrollContainer


func setup() -> LicencesScreen:
	name = "LicencesScreen"
	add_child(Kit.scrim(0.85))
	var v := Kit.center_panel(self, 640)
	v.add_child(Kit.label(tr("licences.title"), "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER))
	scroll = ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(600, 210)
	scroll.focus_mode = Control.FOCUS_ALL
	v.add_child(scroll)
	var texts := Kit.vbox(8)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(texts)
	for n in NOTICES:
		_notice(texts, n[0], FileAccess.get_file_as_string(n[1]))
	_notice(texts, "Godot Engine", Engine.get_license_text())
	var done := Kit.button(tr("settings.close"), "SecondaryButton", back)
	done.name = "Close"
	v.add_child(done)
	default_focus = done
	return self


func _notice(into: VBoxContainer, title: String, body: String) -> void:
	var head := Kit.label(title)
	head.add_theme_color_override("font_color", UiTheme.C.gold)
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	into.add_child(head)
	var text := Kit.label(clean(body), "MutedLabel")
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	into.add_child(text)


## The files have Windows line ends; a Label would draw each one as two.
static func clean(body: String) -> String:
	return body.replace("\r", "").strip_edges()
