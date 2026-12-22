class_name LevelRunner
extends Node
## Plays one level: Stage 1 → … → Stage 5 → Level Complete. Saves after each cleared stage,
## resumes at the next unfinished stage, counts each death once, auto-pauses on focus loss.
## Guard: if WorldRegistry.is_playable(level) is false NOTHING is loaded — Coming Soon instead.
##
## Modals are a stack (Pause → Settings / Confirm on top). Back / Esc always acts on the TOP
## modal first. While any modal is open the tree is paused (Level Complete freezes the player
## instead) and the run timer stops. Pause requested during a stage transition (button, focus
## loss, Back) is applied as soon as the transition ends.
##
## Run time = active gameplay only (docs/PHASE_2_1_REVIEW_REPORT.md "Playtime"): counted in
## physics time while a stage is playable, including deaths/respawns and restarts; not counted
## while paused, in Settings/dialogs, during transitions, after Level Complete or in background.

signal stage_loaded(stage: Stage)
signal level_completed(level: int)
signal coming_soon_shown(level: int)

const TRANSITION_OUT := 0.2
const BANNER_TIME := 0.4
const TRANSITION_IN := 0.2

var _warmed_next := ""          ## Next stage warmed in the background (released on exit).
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
var level_done := false
var run_ms := 0.0                 ## Active run time (ms) incl. time stored at earlier checkpoints.
var _modals: Array[Overlay] = []  ## Bottom → top.
var _pause_pending := false
## Bottom-most modal (Pause / Level Complete / Coming Soon); kept for existing callers/tests.
var _overlay: Overlay:
	get:
		return _modals[0] if not _modals.is_empty() else null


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
	# "Tap to retry" (Auto Retry off): a touch on the controls counts too (they keep their touches).
	hud.touch.touch_started.connect(func() -> void:
		if stage and stage.waiting_for_retry:
			stage.confirm_retry())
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
	level_done = false
	PerfTrace.mark("level_start")
	run_ms = float(SaveService.begin_run(n, first))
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
	var t0 := Time.get_ticks_usec()
	var packed := fetch_scene(sd.scene)
	var t1 := Time.get_ticks_usec()
	stage = packed.instantiate()
	var t2 := Time.get_ticks_usec()
	Game.art_style = &"bright_hills"   # an R3 stage sets its own style in _enter_tree; legacy ones keep this
	world_root.add_child(stage)
	PerfTrace.span("stage%d_load" % i, t1 - t0)
	PerfTrace.span("stage%d_instantiate" % i, t2 - t1)
	PerfTrace.span("stage%d_enter_tree" % i, Time.get_ticks_usec() - t2)
	PerfTrace.mark("stage%d_ready" % i)
	_mark_controllable.call_deferred(i)
	# Warm the NEXT stage of this level in the background so the transition frame does not
	# block on load() (measured 38 ms on device). One stage ahead only — never whole levels.
	if i < def.stage_count() and def.stages[i].has_content():
		_warmed_next = def.stages[i].scene
		warm_scene(_warmed_next)
	stage.cleared.connect(_on_stage_cleared)
	stage.player_died.connect(_on_player_died)
	stage.respawned.connect(func(_s: Stage, _ms: float) -> void: hud.show_retry_hint(false))
	stage.awaiting_retry.connect(func(_s: Stage) -> void: hud.show_retry_hint(true))
	hud.set_stage(i, def.stage_count(), i - 1)
	if stage.parts() > 1:       # one long stage (Level 030): the marks count its parts
		hud.set_stage(1, stage.parts(), 0)
		stage.part_changed.connect(func(p: int) -> void: hud.set_stage(p, stage.parts(), p - 1))
	hud.set_deaths(SaveService.deaths(level))
	_hook_embers(stage)
	_apply_stage_view(stage)
	hud.set_controls_visible(true)
	hud.visible = true
	stage_loaded.emit(stage)


## R3: a fixed reference room (Stage.view_rect) gets the reference layout: touch buttons under the
## control line and, in Sunset Mint, the minimal HUD (pause, 5 pips, restart) inside the play area.
## Legacy stages keep the Phase 4.1 HUD.
func _apply_stage_view(st: Stage) -> void:
	hud.set_progress_solid(st.hud_solid_progress)
	hud.set_ref_view(st.view_rect, SunsetMint.active())
	if not st.view_rect.has_area() and hud.sunset:
		hud.set_sunset(false)


## Leaving gameplay before the warmed next stage was used: release its loader request.
func _exit_tree() -> void:
	Assets.release(_warmed_next)
	Game.art_style = &"bright_hills"   # menus, map and legacy stages keep Bright Hills


## Background (threaded) load of a scene; no-op if it is already cached or requested.
static func warm_scene(path: String) -> void:
	Assets.warm(path, "PackedScene")


## Gets a scene: from the threaded request if one exists (waits for it), else a normal load().
static func fetch_scene(path: String) -> PackedScene:
	return Assets.fetch(path) as PackedScene


## First frame where the player of stage i can actually be controlled.
func _mark_controllable(i: int) -> void:
	while stage and stage_index == i and (transitioning or not stage.player.is_active() or not stage.player.input_enabled):
		await get_tree().process_frame
	PerfTrace.mark("stage%d_controllable" % i)


func _on_player_died(_s: Stage, _cause: StringName) -> void:
	SaveService.record_death(level)
	hud.set_deaths(SaveService.deaths(level))


func _on_stage_cleared(s: Stage) -> void:
	# Exactly once per stage: ignore a stale stage, a second clear, or a clear during a transition.
	if s != stage or transitioning or level_done:
		return
	if stage_index >= def.stage_count():
		level_done = true
	SaveService.complete_stage(level, stage_index, def.stage_count(), int(run_ms))
	if stage_index < def.stage_count():
		_transition_to(stage_index + 1)
	else:
		_complete_level()


func _transition_to(i: int) -> void:
	PerfTrace.mark("transition_start")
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
		load_stage(i)
		if stage:
			stage.player.input_enabled = false)   # no control while fading in
	t.tween_property(fade, "color:a", 0.0, TRANSITION_IN)
	t.tween_callback(_end_transition)


func _end_transition() -> void:
	PerfTrace.mark("transition_end")
	transitioning = false
	if stage:
		stage.player.input_enabled = true
	hud.set_controls_visible(true)
	if _pause_pending:
		_pause_pending = false
		pause()


func _complete_level() -> void:
	var ms := int(run_ms)
	level_done = true
	Game.release_all_inputs()
	hud.touch.release_all()
	hud.set_controls_visible(false)
	if stage:
		stage.player.freeze()
	var lc := LevelComplete.new().setup(level, SaveService.deaths(level), ms, level + 1)
	lc.next_requested.connect(func() -> void: Game.play_level(level + 1))
	lc.replay_requested.connect(func() -> void: Game.play_level(level, 1))
	lc.menu_requested.connect(func() -> void: Nav.exit_gameplay(level, true))
	_open(lc)
	level_completed.emit(level)


func _show_coming_soon(n: int) -> void:
	hud.visible = false
	var cs := ComingSoon.new().setup(n)
	cs.back_requested.connect(func() -> void: Nav.exit_gameplay(level))
	_open(cs)
	coming_soon_shown.emit(n)


## Replaces every modal (Level Complete / Coming Soon).
func _open(o: Overlay) -> void:
	for m in _modals.duplicate():
		_close_modal(m)
	_push(o)


## Used by overlays that stack a child dialog (Settings → Reset Settings confirm).
func push_modal(o: Overlay) -> void:
	_push(o)


func _push(o: Overlay) -> void:
	_modals.append(o)
	o.closed.connect(func() -> void: _forget(o))
	o.tree_exited.connect(func() -> void: _forget(o))
	overlays.add_child(o)
	_focus_top.call_deferred()


func _forget(o: Overlay) -> void:
	if o in _modals:
		_modals.erase(o)
		_focus_top.call_deferred()


func _close_modal(o: Overlay) -> void:
	_forget(o)
	if is_instance_valid(o) and not o.is_queued_for_deletion():
		o.queue_free()


func top_modal() -> Overlay:
	return _modals[-1] if not _modals.is_empty() else null


func modal_count() -> int:
	return _modals.size()


## Keyboard / gamepad focus always sits in the top modal (never on a button hidden underneath).
func _focus_top() -> void:
	var top := top_modal()
	if top and is_instance_valid(top) and top.is_inside_tree():
		top.focus_default()


func is_paused() -> bool:
	return get_tree().paused


func pause() -> void:
	if transitioning:
		_pause_pending = true
		return
	if get_tree().paused or stage == null or level_done or not _modals.is_empty():
		return
	Game.release_all_inputs()
	hud.touch.release_all()
	get_tree().paused = true
	_store_run_time()
	SaveService.flush()
	var pm := PauseMenu.new().setup(level, stage_index, def.stage_count(), stage_index - 1)
	if stage.parts() > 1:
		pm = PauseMenu.new().setup(level, stage.part(), stage.parts(), stage.part() - 1)
	pm.resume_requested.connect(resume)
	pm.restart_requested.connect(func() -> void:
		resume()
		restart_stage())
	pm.settings_requested.connect(func() -> void: _push(SettingsScreen.new().setup("general", false)))
	pm.exit_requested.connect(_confirm_exit)
	_push(pm)


## Closes the pause menu and everything stacked on it, then unpauses.
func resume() -> void:
	for m in _modals.duplicate():
		if m is PauseMenu or m is SettingsScreen or m is ConfirmDialog:
			_close_modal(m)
	if not _modals.is_empty():
		return
	Game.release_all_inputs()
	get_tree().paused = false


func restart_stage() -> void:
	if stage and not transitioning and not level_done and _modals.is_empty():
		stage.restart()
		hud.touch.resync()   # a thumb still holding a direction keeps moving after the restart


func _confirm_exit() -> void:
	var done := stage_index - 1
	var d := ConfirmDialog.make(tr("dialog.exit_level.title"),
		tr("dialog.exit_level.body") % [done, def.stage_count(), done + 1],
		tr("dialog.stay"), tr("dialog.exit"), func() -> void:
			_store_run_time()
			SaveService.flush()
			Nav.exit_gameplay(level), "SecondaryButton")
	_push(d)


## Back / Esc / gamepad Start: the top modal handles it first.
func handle_back() -> void:
	var top := top_modal()
	if top is SettingsScreen or top is ConfirmDialog:
		top.close()
	elif top is PauseMenu:
		resume()
	elif top is LevelComplete or top is ComingSoon:
		Nav.exit_gameplay(level, top is LevelComplete)
	else:
		pause()


func _store_run_time() -> void:
	if def and not level_done:
		SaveService.set_run_ms(level, int(run_ms))


func _counting_time() -> bool:
	return stage != null and not get_tree().paused and not transitioning and not level_done and _modals.is_empty()


func _physics_process(delta: float) -> void:
	if _counting_time():
		run_ms += delta * 1000.0


func _on_focus_lost() -> void:
	pause()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		handle_back()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("restart") and not get_tree().paused:
		restart_stage()


## Android back button / gesture (quit_on_go_back is off): same as Esc. Quit / app pause:
## store the active run time before the save is flushed.
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			handle_back()
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED:
			_store_run_time()
			SaveService.flush()


## Ember chip: counts pickups collected in this life; a death brings them back (count resets).
func _hook_embers(st: Stage) -> void:
	var total := st.pickups_total()
	var refresh := func() -> void:
		if is_instance_valid(st):
			hud.set_embers(st.pickups_collected(), total)
	for t in st.traps():
		if t is Pickup:
			(t as Pickup).collected.connect(func(_p: Pickup) -> void: refresh.call())
	st.respawned.connect(func(_s: Stage, _ms: float) -> void: refresh.call())
	refresh.call()
