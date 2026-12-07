class_name LevelRunner
extends Node
## Plays one level: Stage 1 → … → Stage 5 → Level Complete. Saves after each cleared stage,
## resumes at the next unfinished stage, counts each death once, auto-pauses on focus loss.
## Guard: if WorldRegistry.is_playable(level) is false NOTHING is loaded — Coming Soon instead.

signal stage_loaded(stage: Stage)
signal level_completed(level: int)
signal coming_soon_shown(level: int)

const TRANSITION_OUT := 0.2
const BANNER_TIME := 0.4
const TRANSITION_IN := 0.2

var level := 1
var def: LevelDef
var stage_index := 1
var stage: Stage
var world_root: Node2D
var hud: Hud
var overlays: CanvasLayer
var fade: ColorRect
var banner: Label
var transitioning := false
var _overlay: Overlay
var _level_start_ms := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world_root = Node2D.new()
	world_root.name = "World"
	world_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world_root)
	hud = Hud.new()
	hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(hud)
	hud.pause_pressed.connect(pause)
	hud.restart_pressed.connect(restart_stage)
	overlays = CanvasLayer.new()
	overlays.layer = 20
	overlays.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(overlays)
	fade = ColorRect.new()
	fade.color = Color(UiTheme.C.ui_bg, 0.0)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fl := CanvasLayer.new()
	fl.layer = 30
	add_child(fl)
	fl.add_child(fade)
	banner = Kit.label("", "HeroLabel", HORIZONTAL_ALIGNMENT_CENTER)
	banner.add_theme_color_override("font_color", UiTheme.C.green)
	banner.set_anchors_preset(Control.PRESET_CENTER)
	banner.visible = false
	fl.add_child(banner)
	Game.focus_lost.connect(_on_focus_lost)
	start(Game.pending_level, Game.pending_stage)


func start(n: int, requested_stage: int = 0) -> void:
	level = n
	if not WorldRegistry.is_playable(n):
		_show_coming_soon(n)
		return
	def = WorldRegistry.level_def(n)
	var first := requested_stage if requested_stage > 0 else SaveService.resume_stage(n, def.stage_count())
	first = clampi(first, 1, def.stage_count())
	hud.set_level(n)
	_level_start_ms = Time.get_ticks_msec()
	load_stage(first)
	Audio.play_music()


func load_stage(i: int) -> void:
	Game.release_all_inputs()
	hud.touch.release_all()
	if stage:
		stage.queue_free()
		stage = null
	var sd: StageDef = def.stages[i - 1]
	if not sd.has_content():
		_show_coming_soon(level)
		return
	stage_index = i
	stage = (load(sd.scene) as PackedScene).instantiate()
	world_root.add_child(stage)
	stage.cleared.connect(_on_stage_cleared)
	stage.player_died.connect(_on_player_died)
	stage.respawned.connect(func(_s: Stage, _ms: float) -> void: hud.show_retry_hint(false))
	stage.awaiting_retry.connect(func(_s: Stage) -> void: hud.show_retry_hint(true))
	hud.set_stage(i, def.stage_count(), i - 1)
	hud.set_deaths(SaveService.deaths(level))
	hud.set_controls_visible(true)
	hud.visible = true
	stage_loaded.emit(stage)


func _on_player_died(_s: Stage, _cause: StringName) -> void:
	SaveService.record_death(level)
	hud.set_deaths(SaveService.deaths(level))


func _on_stage_cleared(_s: Stage) -> void:
	SaveService.complete_stage(level, stage_index, def.stage_count())
	if stage_index < def.stage_count():
		_transition_to(stage_index + 1)
	else:
		_complete_level()


func _transition_to(i: int) -> void:
	transitioning = true
	hud.set_controls_visible(false)
	var reduced: bool = Settings.get_value("gameplay/reduced_motion")
	banner.text = tr("transition.stage_clear") % stage_index
	banner.reset_size()
	banner.position = fade.size / 2.0 - banner.size / 2.0
	var t := create_tween()
	t.tween_property(fade, "color:a", 1.0, TRANSITION_OUT)
	t.tween_callback(func() -> void: banner.visible = true)
	t.tween_interval(BANNER_TIME if not reduced else 0.2)
	t.tween_callback(func() -> void:
		banner.visible = false
		load_stage(i))
	t.tween_property(fade, "color:a", 0.0, TRANSITION_IN)
	t.tween_callback(func() -> void: transitioning = false)


func _complete_level() -> void:
	var ms := Time.get_ticks_msec() - _level_start_ms
	SaveService.record_time(level, ms)
	SaveService.flush()
	hud.set_controls_visible(false)
	if stage:
		stage.player.freeze()
	var lc := LevelComplete.new().setup(level, SaveService.deaths(level), ms, level + 1)
	lc.next_requested.connect(func() -> void: Game.play_level(level + 1))
	lc.replay_requested.connect(func() -> void: Game.play_level(level, 1))
	lc.menu_requested.connect(Game.goto_launcher)
	_open(lc)
	level_completed.emit(level)


func _show_coming_soon(n: int) -> void:
	hud.visible = false
	var cs := ComingSoon.new().setup(n)
	cs.back_requested.connect(Game.goto_launcher)
	_open(cs)
	coming_soon_shown.emit(n)


func _open(o: Overlay) -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = o
	overlays.add_child(o)


func is_paused() -> bool:
	return get_tree().paused


func pause() -> void:
	if get_tree().paused or stage == null or transitioning or (_overlay and is_instance_valid(_overlay)):
		return
	Game.release_all_inputs()
	hud.touch.release_all()
	get_tree().paused = true
	SaveService.flush()
	var pm := PauseMenu.new().setup(level, stage_index, def.stage_count(), stage_index - 1)
	pm.resume_requested.connect(resume)
	pm.restart_requested.connect(func() -> void:
		resume()
		restart_stage())
	pm.settings_requested.connect(func() -> void:
		var sp := SettingsPanel.new().setup()
		overlays.add_child(sp))
	pm.exit_requested.connect(_confirm_exit)
	_open(pm)


func resume() -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null
	Game.release_all_inputs()
	get_tree().paused = false


func restart_stage() -> void:
	if stage and not transitioning:
		stage.restart()


func _confirm_exit() -> void:
	var done := stage_index - 1
	var d := ConfirmDialog.make(tr("dialog.exit_level.title"),
		tr("dialog.exit_level.body") % [done, def.stage_count(), done + 1],
		tr("dialog.stay"), tr("dialog.exit"), func() -> void:
			SaveService.flush()
			Game.goto_launcher(), "SecondaryButton")
	overlays.add_child(d)


func _on_focus_lost() -> void:
	pause()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if get_tree().paused and _overlay is PauseMenu:
			resume()
		else:
			pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("restart") and not get_tree().paused:
		restart_stage()


## Android back button / gesture: same as the pause key (pause ↔ resume).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if get_tree().paused and _overlay is PauseMenu:
			resume()
		else:
			pause()
