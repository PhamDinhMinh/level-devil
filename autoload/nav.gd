extends Node
## Central navigation (docs/NAVIGATION_ARCHITECTURE.md).
##
## One screen at a time: goto() swaps the current scene with change_scene_to_packed(), so the old
## screen is freed and nothing stacks up. Back is hierarchical, not a history stack:
##   Adventure Map → World Overview → Main Menu → (quit confirm)
##   Gameplay → Pause / Exit confirm → Adventure Map
## Modals live inside a screen (Screen / LevelRunner keep their own modal stack); Back always
## closes the top modal first. While a transition runs, every goto() and Back is ignored
## (double-tap guard). Progress is flushed before every screen change.

signal screen_changed(screen: StringName)

const SCREENS := {
	&"main_menu": "res://scenes/menu/main_menu.tscn",
	&"world_overview": "res://scenes/menu/world_overview.tscn",
	&"adventure_map": "res://scenes/map/adventure_map.tscn",
	&"gameplay": "res://scenes/level/level_runner.tscn",
	&"launcher": "res://scenes/debug/launcher.tscn",   ## Debug builds only.
	&"physics_lab": "res://scenes/debug/physics_lab.tscn",   ## Debug builds only (Phase 4.1.1 R1.2).
}
const FADE_OUT := 0.14
const FADE_IN := 0.16

var current: StringName = &""
var params: Dictionary = {}      ## Arguments for the screen being opened (read in its _ready).
var busy := false                ## A transition is running: input to navigation is ignored.
var change_count := 0            ## For tests / stress runs.
var host: Node                   ## Tests only: screens are swapped inside this node instead of
                                 ## replacing the whole scene (the test runner stays alive).
var _fade: ColorRect
var _layer: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.layer = 100
	add_child(_layer)
	_fade = ColorRect.new()
	_fade.color = Color(UiTheme.C.ui_bg, 0.0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_fade)


func path_of(screen: StringName) -> String:
	return SCREENS.get(screen, "")


## Is this screen allowed in this build? The debug launcher never opens in release builds.
func allowed(screen: StringName) -> bool:
	if not SCREENS.has(screen):
		return false
	return not (screen in [&"launcher", &"physics_lab"]) or Game.debug_features()


## Opens a screen. Returns false (and does nothing) while another transition runs, for unknown
## or disallowed screens, or while the game is quitting.
func goto(screen: StringName, p: Dictionary = {}) -> bool:
	if busy or Game.quitting or not allowed(screen):
		return false
	busy = true
	Game.release_all_inputs()
	SaveService.flush()
	var instant: bool = Settings.get_value("gameplay/reduced_motion")
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP     # swallow taps during the transition
	if not instant:
		await _tween_fade(1.0, FADE_OUT)
	get_tree().paused = false
	params = p
	current = screen
	var packed := LevelRunner.fetch_scene(SCREENS[screen])
	if host and is_instance_valid(host):
		for c in host.get_children():
			c.queue_free()
		host.add_child(packed.instantiate())
	else:
		var err := get_tree().change_scene_to_packed(packed)
		if err != OK:
			push_error("Nav: cannot open %s (%d)" % [screen, err])
	await get_tree().process_frame      # old scene freed, new scene added
	await get_tree().process_frame      # new scene's _ready done
	change_count += 1
	screen_changed.emit(screen)
	if not instant:
		await _tween_fade(0.0, FADE_IN)
	else:
		_fade.color.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	return true


func _tween_fade(to: float, time: float) -> void:
	var t := create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_property(_fade, "color:a", to, time)
	await t.finished


## Gameplay entry: the level runner re-checks WorldRegistry.is_playable() and shows Coming Soon
## instead of loading anything when the level has no content.
func play_level(level: int, stage: int = 0) -> bool:
	Game.pending_level = level
	Game.pending_stage = stage
	return await goto(&"gameplay", {"level": level, "stage": stage})


func open_map(world: int, focus_level: int = 0, just_completed: int = 0) -> bool:
	return await goto(&"adventure_map", {"world": world, "focus_level": focus_level, "just_completed": just_completed})


## Back from gameplay / Level Complete / Coming Soon: the map of that level's world, focused on it.
## completed: the level was just finished (the map plays the unlock of the next node).
func exit_gameplay(level: int, completed: bool = false) -> bool:
	var w := WorldRegistry.world_of_level(level)
	if w == null:
		return await goto(&"main_menu")
	return await open_map(w.order, level, level if completed else 0)
