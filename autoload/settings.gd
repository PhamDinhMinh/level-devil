extends Node
## Player settings persisted in user://settings.cfg (ConfigFile), separate from progress.
## Only settings with a real runtime effect in Phase 2 are applied here (see SETTINGS_SPECIFICATION.md).

signal changed(key: String, value: Variant)

const DEFAULT_PATH := "user://settings.cfg"
const DEFAULTS := {
	"audio/mute_all": false,
	"audio/master_volume": 80,
	"audio/music": true,
	"audio/music_volume": 70,
	"audio/sfx": true,
	"audio/sfx_volume": 90,
	"gameplay/vibration": true,
	"gameplay/screen_shake": true,
	"gameplay/reduced_motion": false,
	"gameplay/flash_effects": true,
	"gameplay/auto_retry": true,
	"gameplay/show_deaths": true,
	"gameplay/show_stage_progress": true,
	"graphics/fps_limit": 60,
	"graphics/map_animation": true,
	"controls/handedness": "right",
	"controls/button_size": 100,
	"controls/button_opacity": 70,
	"language/use_device": true,
	"language/locale": "en",
	"meta/language_picked": false,   ## Internal: first-run language picker answered. Not a control.
}
const RANGES := {
	"audio/master_volume": [0, 100], "audio/music_volume": [0, 100], "audio/sfx_volume": [0, 100],
	"controls/button_size": [80, 130], "controls/button_opacity": [30, 100],
}
const CHOICES := {
	"graphics/fps_limit": [30, 60],
	"controls/handedness": ["right", "left"],
}

var path: String = DEFAULT_PATH
var _cfg := ConfigFile.new()


func _init() -> void:
	PerfTrace.mark("settings_init")


func _ready() -> void:
	var _pt0 := Time.get_ticks_usec()
	_ready_body()
	PerfTrace.span("settings_ready", Time.get_ticks_usec() - _pt0)
	PerfTrace.mark("settings_ready")


func _ready_body() -> void:
	load_settings()


func load_settings(p: String = "") -> void:
	if p != "":
		path = p
	_cfg = ConfigFile.new()
	var err := _cfg.load(path)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		push_warning("Settings: could not read %s (err %d), using defaults" % [path, err])
		_cfg = ConfigFile.new()
	for key in DEFAULTS:
		var parts: PackedStringArray = key.split("/")
		var v: Variant = _cfg.get_value(parts[0], parts[1], DEFAULTS[key])
		_cfg.set_value(parts[0], parts[1], _sanitize(key, v))
	_apply_all()


func get_value(key: String) -> Variant:
	var parts := key.split("/")
	return _cfg.get_value(parts[0], parts[1], DEFAULTS.get(key))


func set_value(key: String, value: Variant, persist: bool = true) -> void:
	assert(DEFAULTS.has(key), "Unknown setting " + key)
	var v: Variant = _sanitize(key, value)
	if get_value(key) == v:
		return
	var parts := key.split("/")
	_cfg.set_value(parts[0], parts[1], v)
	if persist:
		save()
	_apply(key)
	changed.emit(key, v)


## Settings → Other → Reset Settings. Progress is untouched; internal meta/ flags are kept.
func reset_to_defaults() -> void:
	for key in DEFAULTS:
		if not key.begins_with("meta/"):
			set_value(key, DEFAULTS[key], false)
	save()


func save() -> void:
	var err := _cfg.save(path)
	if err != OK:
		push_error("Settings: save failed (%d)" % err)


func _sanitize(key: String, v: Variant) -> Variant:
	var def: Variant = DEFAULTS[key]
	match typeof(def):
		TYPE_BOOL:
			return bool(v) if typeof(v) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT] else def
		TYPE_INT:
			if typeof(v) not in [TYPE_INT, TYPE_FLOAT]:
				return def
			var i := int(round(float(v)))
			if RANGES.has(key):
				i = clampi(i, RANGES[key][0], RANGES[key][1])
			if CHOICES.has(key) and i not in CHOICES[key]:
				return def
			return i
		TYPE_STRING:
			var s := str(v)
			if CHOICES.has(key) and s not in CHOICES[key]:
				return def
			return s
	return def


func _apply_all() -> void:
	for key in DEFAULTS:
		_apply(key)


func _apply(key: String) -> void:
	if key == "graphics/fps_limit":
		# Rendering cap only; physics stays at 60 Hz so gameplay is identical at 30 FPS.
		Engine.max_fps = int(get_value(key))
