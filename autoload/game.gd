extends Node
## Global game flow: input map, UI theme, scene navigation, focus handling, debug flags.

signal focus_lost
signal debug_overlay_changed(on: bool)

const LAUNCHER_SCENE := "res://scenes/debug/launcher.tscn"
const LEVEL_SCENE := "res://scenes/level/level_runner.tscn"
const GAME_ACTIONS := ["move_left", "move_right", "jump", "pause", "restart"]

var app_info: AppInfo = preload("res://config/app_info.tres")
var ui_theme: Theme
var font_cache := {}       ## UiTheme.font() cache (role_kind → Font).
var debug_overlay := false
var pending_level := 1
var auto_pause_on_focus_loss := true   ## QA capture turns this off (its window is never focused).
var pending_stage := 0     ## 0 = resume from save.


func _init() -> void:
	PerfTrace.mark("game_init")


func _ready() -> void:
	var _pt0 := Time.get_ticks_usec()
	_ready_body()
	PerfTrace.span("game_ready", Time.get_ticks_usec() - _pt0)
	PerfTrace.mark("game_ready")


func _ready_body() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false   # quit through quit_game() for an orderly shutdown
	_setup_input()
	_rebuild_theme(Locale.current)
	Locale.locale_changed.connect(_rebuild_theme)


func app_name() -> String:
	return app_info.app_name


func _setup_input() -> void:
	# Each event is tagged: ["k", key] keyboard (physical), ["b", button] joypad, ["a", axis, dir] joypad axis.
	var map := {
		"move_left": [["k", KEY_LEFT], ["k", KEY_A], ["b", JOY_BUTTON_DPAD_LEFT], ["a", JOY_AXIS_LEFT_X, -1.0]],
		"move_right": [["k", KEY_RIGHT], ["k", KEY_D], ["b", JOY_BUTTON_DPAD_RIGHT], ["a", JOY_AXIS_LEFT_X, 1.0]],
		"jump": [["k", KEY_SPACE], ["k", KEY_W], ["k", KEY_UP], ["k", KEY_Z], ["b", JOY_BUTTON_A]],
		"pause": [["k", KEY_ESCAPE], ["k", KEY_P], ["b", JOY_BUTTON_START]],
		"restart": [["k", KEY_R], ["b", JOY_BUTTON_Y]],
		"debug_overlay": [["k", KEY_F3]],
	}
	for action in map:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.35)
		InputMap.action_erase_events(action)
		for e in map[action]:
			var ev: InputEvent
			match e[0]:
				"k":
					ev = InputEventKey.new()
					ev.physical_keycode = e[1]
				"b":
					ev = InputEventJoypadButton.new()
					ev.button_index = e[1]
				"a":
					ev = InputEventJoypadMotion.new()
					ev.axis = e[1]
					ev.axis_value = e[2]
			InputMap.action_add_event(action, ev)


## Release every gameplay action so nothing stays "held" across pause, focus loss or stage changes.
func release_all_inputs() -> void:
	for a in GAME_ACTIONS:
		if InputMap.has_action(a):   # focus events can arrive before _ready() builds the map
			Input.action_release(a)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_overlay"):
		set_debug_overlay(not debug_overlay)


func set_debug_overlay(on: bool) -> void:
	debug_overlay = on
	debug_overlay_changed.emit(on)


## Orderly exit: flush the save, stop audio and let the AudioServer free finished playbacks
## (they are released on later frames) before the engine quits. Used by window close, Android
## Back on the launcher and the test runner.
var quitting := false

func quit_game(code: int = 0) -> void:
	if quitting:
		return
	quitting = true
	SaveService.flush()
	Audio.shutdown()
	# The mixer releases stopped playbacks on its own thread (~10 ms buffers): wait a short
	# real-time interval, not a frame count (frames can be much shorter in fixed-fps runs).
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 120:
		await get_tree().process_frame
	get_tree().quit(code)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()
		return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		release_all_inputs()
		if auto_pause_on_focus_loss:
			focus_lost.emit()


## Exit: release theme/font references held by the engine-wide theme and the static cache, so
## fonts and their TextServer RIDs are freed before the engine shuts the TextServer down.
func _exit_tree() -> void:
	get_tree().root.theme = null
	ThemeDB.fallback_font = null
	var dt := ThemeDB.get_default_theme()
	if dt:
		dt.default_font = null
		dt.clear()
	ui_theme = null
	UiTheme.clear_cache()


func vibrate(ms: int) -> void:
	if Settings.get_value("gameplay/vibration"):
		Input.vibrate_handheld(ms)


func goto_launcher() -> void:
	release_all_inputs()
	get_tree().paused = false
	get_tree().change_scene_to_file(LAUNCHER_SCENE)


## Request a level. The level runner re-checks WorldRegistry.is_playable() and shows
## Coming Soon instead of loading anything when the level has no content.
func play_level(level: int, stage: int = 0) -> void:
	release_all_inputs()
	pending_level = level
	pending_stage = stage
	get_tree().paused = false
	get_tree().change_scene_to_packed(LevelRunner.fetch_scene(LEVEL_SCENE))


## Theme inheritance stops at non-Control parents (HUD/overlays live under CanvasLayers and the
## LevelRunner Node), so the built theme is also merged into the engine default theme and the
## fallback font is set: every Control gets the design tokens wherever it sits in the tree.
func _rebuild_theme(code: String) -> void:
	var t0 := Time.get_ticks_usec()
	ui_theme = UiTheme.build(code)
	PerfTrace.span("theme_build", Time.get_ticks_usec() - t0)
	get_tree().root.theme = ui_theme
	ThemeDB.get_default_theme().merge_with(ui_theme)
	ThemeDB.get_default_theme().default_font = ui_theme.default_font
	ThemeDB.get_default_theme().default_font_size = ui_theme.default_font_size
	ThemeDB.fallback_font = ui_theme.default_font
	get_tree().root.propagate_notification(Control.NOTIFICATION_THEME_CHANGED)
