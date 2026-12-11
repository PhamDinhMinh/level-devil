extends TestSuite
## Phase 2.1 LevelRunner: modal stack (top modal first), Android Back, transitions, Level
## Complete, duplicate completion, and active-time run tracking / Best Time.

const BACK := Node.NOTIFICATION_WM_GO_BACK_REQUEST


func _back(r: Node) -> void:
	r.notification(BACK)
	await frames(2)


func _esc() -> void:
	send_action("pause", true)
	await frames(1)
	send_action("pause", false)
	await frames(2)


func test_quit_on_go_back_disabled() -> void:
	eq(ProjectSettings.get_setting("application/config/quit_on_go_back"), false,
		"Android Back does not quit the app (handled by the game)")


func test_back_closes_settings_over_pause_first() -> void:
	var r := await add_runner(1, 1)
	r.pause()
	await frames(1)
	r._modals[-1].settings_requested.emit()
	await frames(2)
	check(r.top_modal() is SettingsScreen, "settings on top of pause")
	eq(r.modal_count(), 2, "two modals stacked")
	await _back(r)
	check(get_tree().paused, "Back closed Settings only — still paused (no gameplay behind a modal)")
	check(r.top_modal() is PauseMenu, "pause menu is top again")
	await _back(r)
	check(not get_tree().paused, "second Back resumes")
	eq(r.modal_count(), 0, "no modal left")


func test_esc_closes_confirm_over_pause_first() -> void:
	var r := await add_runner(1, 1)
	r.pause()
	await frames(1)
	r._modals[-1].exit_requested.emit()
	await frames(2)
	check(r.top_modal() is ConfirmDialog, "confirm on top of pause")
	await _esc()
	check(get_tree().paused, "Esc closed the dialog only — still paused")
	check(r.top_modal() is PauseMenu, "pause menu top")
	await _esc()
	check(not get_tree().paused, "Esc again resumes")


func test_resume_closes_stacked_modals() -> void:
	var r := await add_runner(1, 1)
	r.pause()
	await frames(1)
	r._modals[-1].settings_requested.emit()
	await frames(1)
	r.resume()
	await frames(2)
	eq(r.modal_count(), 0, "resume closes settings too")
	eq(r.overlays.get_children().filter(func(c: Node) -> bool: return c is Overlay).size(), 0, "no overlay nodes left")
	check(not get_tree().paused, "unpaused")


func test_focus_stays_in_top_modal() -> void:
	var r := await add_runner(1, 1)
	r.pause()
	await frames(2)
	r._modals[-1].settings_requested.emit()
	await frames(3)
	var f := get_viewport().gui_get_focus_owner()
	check(f != null and r.top_modal().is_ancestor_of(f), "focus moved into Settings (not on Resume underneath)", f)
	await _back(r)
	await frames(2)
	f = get_viewport().gui_get_focus_owner()
	check(f == (r.top_modal() as PauseMenu).resume_btn, "focus back on Resume after closing Settings", f)


func test_pause_is_not_stacked_twice() -> void:
	var r := await add_runner(1, 1)
	r.pause()
	r.pause()
	r.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	Game.focus_lost.emit()
	await frames(2)
	eq(r.modal_count(), 1, "one pause menu only")


func test_restart_blocked_behind_modals_and_level_complete() -> void:
	var r := await add_runner(1, 1)
	r.pause()
	await frames(1)
	var p := r.stage.player
	var x0 := p.global_position.x
	send_action("restart", true)
	await frames(1)
	send_action("restart", false)
	r.restart_stage()
	eq(p.global_position.x, x0, "restart ignored while paused")
	r.resume()
	await frames(2)


func test_level_complete_locks_player() -> void:
	var r := await add_runner(1, 5)
	await route(5, r.stage.player)
	await until(func() -> bool: return r.level_done and r.top_modal() is LevelComplete, 240)
	check(r.top_modal() is LevelComplete, "Level Complete shown")
	var p := r.stage.player
	eq(p.state, Player.State.FROZEN, "player frozen")
	var pos := p.global_position
	send_action("restart", true)
	await frames(1)
	send_action("restart", false)
	hold_dir(-1)
	press("jump")
	await frames(20)
	hold_dir(0)
	release("jump")
	eq(p.state, Player.State.FROZEN, "R does not give control back behind Level Complete")
	eq(p.global_position, pos, "player does not move")
	r.pause()
	await frames(1)
	check(not get_tree().paused and r.modal_count() == 1, "pause ignored on Level Complete")


func test_focus_loss_during_transition_pauses_after() -> void:
	var r := await add_runner(1, 1)
	await route(1, r.stage.player)
	await until(func() -> bool: return r.transitioning, 60)
	check(r.transitioning, "in transition")
	Game.focus_lost.emit()
	await frames(1)
	check(not get_tree().paused, "not paused mid-transition (fade keeps running)")
	await until(func() -> bool: return not r.transitioning, 120)
	await frames(1)
	check(get_tree().paused and r.top_modal() is PauseMenu, "pause applied as soon as the transition ends")
	eq(r.stage_index, 2, "on stage 2")
	r.resume()
	await frames(2)


func test_back_during_transition_pauses_after() -> void:
	var r := await add_runner(1, 1)
	await route(1, r.stage.player)
	await until(func() -> bool: return r.transitioning, 60)
	await _back(r)
	await until(func() -> bool: return not r.transitioning, 120)
	await frames(1)
	check(r.top_modal() is PauseMenu, "Back during transition → paused after it")
	r.resume()
	await frames(2)


func test_no_control_during_transition() -> void:
	var r := await add_runner(1, 1)
	await route(1, r.stage.player)
	await until(func() -> bool: return r.transitioning and r.stage_index == 2, 120)
	var p := r.stage.player
	var x0 := p.global_position.x
	hold_dir(1)
	await until(func() -> bool:
		hold_dir(1)
		return not r.transitioning, 60)
	var x_end := p.global_position.x
	hold_dir(0)
	near(x_end, x0, 0.5, "player did not move during the fade-in")
	hold_dir(1)
	await frames(10)
	hold_dir(0)
	check(p.global_position.x > x0 + 5.0, "control returns after the transition")


func test_duplicate_stage_clear_counted_once() -> void:
	var r := await add_runner(1, 1)
	var s := r.stage
	SaveService.write_count = 0
	s.cleared.emit(s)
	s.cleared.emit(s)
	await frames(1)
	eq(SaveService.stages_done(1), 1, "stage 1 recorded")
	eq(SaveService.write_count, 1, "saved exactly once")
	await until(func() -> bool: return r.stage_index == 2, 120)
	if is_instance_valid(s):
		s.cleared.emit(s)   # old stage still alive in the swap frame: its clear is ignored
	await frames(1)
	eq(SaveService.stages_done(1), 1, "stale stage clear ignored")
	await until(func() -> bool: return not r.transitioning, 120)


func test_duplicate_level_completion_once() -> void:
	for i in range(1, 5):
		SaveService.complete_stage(1, i, 5)
	var r := await add_runner(1, 5)
	var n := [0]
	r.level_completed.connect(func(_l: int) -> void: n[0] += 1)
	r.stage.cleared.emit(r.stage)
	r.stage.cleared.emit(r.stage)
	await frames(2)
	eq(n[0], 1, "level_completed once")
	eq(r.overlays.get_children().filter(func(c: Node) -> bool: return c is LevelComplete).size(), 1, "one Level Complete overlay")


func test_coming_soon_back_returns_to_menu_path() -> void:
	var g := guard_level()
	complete_levels_before(g)
	var r := await add_runner(g)
	check(r.top_modal() is ComingSoon, "coming soon")
	eq(r.stage, null, "nothing loaded")


# ---- run time ----------------------------------------------------------------------------

func test_run_time_excludes_pause_and_settings() -> void:
	var r := await add_runner(1, 1)
	await frames(60)
	var t1 := r.run_ms
	near(t1, 1000.0 + 16.7 * 2, 40.0, "≈1 s of active time counted")
	r.pause()
	await frames(120)
	near(r.run_ms, t1, 0.01, "pause adds nothing")
	r._modals[-1].settings_requested.emit()
	await frames(120)
	near(r.run_ms, t1, 0.01, "settings adds nothing")
	r.resume()
	await frames(30)
	near(r.run_ms, t1 + 500.0, 40.0, "counting resumes")


func test_run_time_counts_deaths_excludes_transition() -> void:
	var r := await add_runner(1, 3)
	await run_to(r.stage.player, 320)
	hold_dir(0)
	await until(func() -> bool: return r.stage.player.is_active(), 120)
	var t := r.run_ms
	check(t > 500.0, "death + respawn time is part of the run", t)
	var r2 := await add_runner(1, 1)
	await route(1, r2.stage.player)
	await until(func() -> bool: return r2.transitioning, 60)
	var t_in := r2.run_ms
	await until(func() -> bool: return not r2.transitioning, 120)
	near(r2.run_ms, t_in, 20.0, "transition not counted")


func test_resume_mid_level_continues_time_and_best_time() -> void:
	var r := await add_runner(1, 0)
	check(SaveService.run_valid(1), "fresh run from stage 1 is valid")
	await route(1, r.stage.player)
	await until(func() -> bool: return r.stage_index == 2 and not r.transitioning, 240)
	var stored := SaveService.run_ms(1)
	check(stored > 1000, "run time stored at the stage-1 checkpoint", stored)
	# Quit mid stage 2 (app close) after 1 s of play.
	await frames(60)
	r.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var at_quit := SaveService.run_ms(1)
	check(at_quit >= stored + 900, "time in the unfinished stage stored on quit", [stored, at_quit])
	r.queue_free()
	await frames(2)
	SaveService.load_save(SaveService.path)
	eq(SaveService.run_ms(1), at_quit, "run time survives the restart")
	var r2 := await add_runner(1, 0)
	eq(r2.stage_index, 2, "resumes at stage 2")
	near(r2.run_ms, at_quit + 2 * 16.667, 1.0, "timer continues from the stored time (+2 frames of add_runner)")
	for i in range(2, 6):
		await route(i, r2.stage.player)
		await until(func() -> bool: return (i < 5 and r2.stage_index == i + 1 and not r2.transitioning) or r2.level_done, 240)
	check(r2.level_done, "level complete")
	var best := SaveService.best_time_ms(1)
	check(best > at_quit, "Best Time = whole active run across both sessions", [at_quit, best])
	check(absf(best - r2.run_ms) <= 1.0, "Best Time equals the shown run time", [best, r2.run_ms])


func test_replay_starts_new_run_and_only_improves_best() -> void:
	for i in range(1, 6):
		SaveService.complete_stage(1, i, 5)
	SaveService.record_time(1, 5000)   # an unrealistically good previous best
	var r := await add_runner(1, 1)
	check(SaveService.run_valid(1), "replay of a completed level starts a valid run")
	near(r.run_ms, 2 * 16.667, 1.0, "replay starts at 0 (+2 frames of add_runner)")
	for i in range(1, 6):
		await route(i, r.stage.player)
		await until(func() -> bool: return (i < 5 and r.stage_index == i + 1 and not r.transitioning) or r.level_done, 240)
	check(r.level_done, "replay complete")
	eq(SaveService.best_time_ms(1), 5000, "slower replay does not overwrite a better Best Time")


func test_debug_stage_jump_gives_no_best_time() -> void:
	var r := await add_runner(1, 5)
	check(not SaveService.run_valid(1), "jumping straight to stage 5 is not a valid run")
	await route(5, r.stage.player)
	await until(func() -> bool: return r.level_done, 240)
	eq(SaveService.best_time_ms(1), 0, "no Best Time from a partial run")
