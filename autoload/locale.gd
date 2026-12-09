extends Node
## Localization: keys + TranslationServer. Catalog of 16 locales in res://i18n/locales.json;
## only locales flagged shipped=true (and with a strings file) are offered to players.

signal locale_changed(code: String)

const CATALOG_PATH := "res://i18n/locales.json"
const FALLBACK := "en"

var catalog: Array = []                 ## All 16 planned locales (dicts).
var available: PackedStringArray = []   ## Shipped locales that actually have translations.
var current: String = FALLBACK
var _translations := {}


func _init() -> void:
	PerfTrace.mark("locale_init")


func _ready() -> void:
	var _pt0 := Time.get_ticks_usec()
	_ready_body()
	PerfTrace.span("locale_ready", Time.get_ticks_usec() - _pt0)
	PerfTrace.mark("locale_ready")


func _ready_body() -> void:
	_load_catalog()
	Settings.changed.connect(_on_setting_changed)
	apply_from_settings()


func _load_catalog() -> void:
	var f := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text()) if f else null
	catalog = parsed.get("locales", []) if parsed is Dictionary else []
	available.clear()
	for entry in catalog:
		var code: String = entry.get("code", "")
		var strings_path := "res://i18n/%s.json" % code
		if entry.get("shipped", false) and FileAccess.file_exists(strings_path):
			if _load_strings(code, strings_path):
				available.append(code)
	if FALLBACK not in available:
		push_error("Locale: fallback locale missing")


func _load_strings(code: String, p: String) -> bool:
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return false
	var d: Variant = JSON.parse_string(f.get_as_text())
	if not d is Dictionary:
		push_error("Locale: invalid strings file " + p)
		return false
	var t := Translation.new()
	t.locale = code
	for k in d:
		t.add_message(k, str(d[k]))
	TranslationServer.add_translation(t)
	_translations[code] = d
	return true


func apply_from_settings() -> void:
	var code: String = Settings.get_value("language/locale")
	if Settings.get_value("language/use_device"):
		code = resolve(OS.get_locale())
	set_locale(code)


## Map an OS locale like "vi_VN" / "pt_BR" / "zh_Hant_TW" to the closest available locale.
func resolve(os_locale: String) -> String:
	var norm := os_locale.replace("-", "_")
	var parts := norm.split("_")
	var lang := parts[0].to_lower()
	for c in available:
		if c.replace("-", "_").to_lower() == norm.to_lower():
			return c
	for c in available:
		if c.split("-")[0].to_lower() == lang:
			return c
	return FALLBACK


func set_locale(code: String) -> void:
	if code not in available:
		code = FALLBACK
	current = code
	TranslationServer.set_locale(code)
	locale_changed.emit(code)


func native_name(code: String) -> String:
	for e in catalog:
		if e.get("code") == code:
			return e.get("native", code)
	return code


func is_rtl(code: String = "") -> bool:
	var c := current if code == "" else code
	for e in catalog:
		if e.get("code") == c:
			return e.get("rtl", false)
	return false


## Pixel display fonts lack Vietnamese/Turkish/non-Latin glyphs → whole roles switch to Noto Sans.
func uses_pixel_fonts(code: String = "") -> bool:
	var c := current if code == "" else code
	for e in catalog:
		if e.get("code") == c:
			return e.get("pixel_fonts", false)
	return false


func has_key(key: String, code: String = "") -> bool:
	var c := current if code == "" else code
	return _translations.has(c) and _translations[c].has(key)


func _on_setting_changed(key: String, _v: Variant) -> void:
	if key.begins_with("language/"):
		apply_from_settings()
