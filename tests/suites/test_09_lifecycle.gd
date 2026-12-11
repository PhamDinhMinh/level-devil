extends TestSuite
## Phase 2.1 lifecycle regressions: player animation sequences (door / respawn / death burst)
## cancelled by restart, pause or scene change must leave no stale tween, callback or state.


## Flat floor with an exit door 60 pt right of the spawn.
func _door_stage() -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(63, 288)
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 288, 840, 96)] as Array[Rect2]
	s.add_child(t)
	var d := ExitDoor.new()
	d.position = Vector2(123, 288)
	s.add_child(d)
	world.add_child(s)
	await frames(2)
	return s


func _reach_door(s: Stage) -> void:
	await until(func() -> bool:
		hold_dir(1)
		return s.player.state == Player.State.DOOR, 120)
	hold_dir(0)


func _assert_clean(p: Player, what: String) -> void:
	eq(p.state, Player.State.ACTIVE, what + ": player ACTIVE")
	eq(p.sprite.modulate, Color.WHITE, what + ": sprite fully opaque, no tint")
	check(p.sprite.visible, what + ": sprite visible")
	check(not p.sprite.flip_h and p.facing == 1, what + ": facing right")
	check(not p.has_running_sequence(), what + ": no sequence tween running")


func _assert_controllable(p: Player, what: String) -> void:
	var x0 := p.global_position.x
	hold_dir(1)
	await frames(12)
	hold_dir(0)
	check(p.global_position.x > x0 + 10.0, what + ": player responds to input", p.global_position.x - x0)


func test_restart_during_enter_door() -> void:
	var s := await _door_stage()
	var cleared := [0]
	s.cleared.connect(func(_s: Stage) -> void: cleared[0] += 1)
	await _reach_door(s)
	eq(s.player.state, Player.State.DOOR, "door sequence started")
	await frames(8)   # mid-fade (alpha already lowered)
	check(s.player.sprite.modulate.a < 1.0, "fade in progress before restart", s.player.sprite.modulate.a)
	s.restart()
	await frames(30)  # well past the 0.3 s fade
	_assert_clean(s.player, "restart mid-door")
	eq(cleared[0], 0, "cancelled door never clears the stage")
	await _assert_controllable(s.player, "restart mid-door")


func test_restart_during_respawn() -> void:
	var s := await add_stage(proto_path(3))
	var respawned := [0]
	s.respawned.connect(func(_s: Stage, _ms: float) -> void: respawned[0] += 1)
	await run_to(s.player, 320)
	hold_dir(0)
	await until(func() -> bool: return s.player.state == Player.State.RESPAWNING, 60)
	eq(s.player.state, Player.State.RESPAWNING, "respawn running")
	s.restart()
	await frames(30)
	_assert_clean(s.player, "restart mid-respawn")
	eq(respawned[0], 0, "cancelled respawn does not report a respawn")
	eq(s.player.global_position, s.spawn_point, "at spawn")
	await _assert_controllable(s.player, "restart mid-respawn")


func test_restart_during_death_burst() -> void:
	var s := await add_stage(proto_path(3))
	await run_to(s.player, 320)
	hold_dir(0)
	await until(func() -> bool: return s.get_children().any(func(c: Node) -> bool: return c is DeathBurst), 30)
	check(not s.player.sprite.visible, "body hidden during burst")
	s.restart()
	await frames(2)
	eq(s.get_children().filter(func(c: Node) -> bool: return c is DeathBurst).size(), 0, "burst removed by restart")
	eq(s.camera.offset, Vector2.ZERO, "shake cleared by restart")
	await frames(40)   # past the old death timeline: nothing may respawn / re-hide the player
	_assert_clean(s.player, "restart mid-burst")
	await _assert_controllable(s.player, "restart mid-burst")


func test_restart_during_death_flash() -> void:
	var s := await add_stage(proto_path(3))
	await run_to(s.player, 320)
	hold_dir(0)
	await frames(1)
	eq(s.player.state, Player.State.DEAD, "dead (flash)")
	s.restart()
	await frames(45)
	_assert_clean(s.player, "restart mid-flash")


func test_pause_resume_during_door() -> void:
	var s := await _door_stage()
	s.process_mode = Node.PROCESS_MODE_PAUSABLE   # like LevelRunner.world_root
	var cleared := [0]
	s.cleared.connect(func(_s: Stage) -> void: cleared[0] += 1)
	await _reach_door(s)
	await frames(8)
	get_tree().paused = true
	var a := s.player.sprite.modulate.a
	await frames(40)
	near(s.player.sprite.modulate.a, a, 0.001, "door fade frozen while paused")
	eq(cleared[0], 0, "not cleared while paused")
	get_tree().paused = false
	await frames(30)
	eq(cleared[0], 1, "door completes after resume, exactly once")


func test_restart_resets_facing_and_landing() -> void:
	var s := await add_stage(stage_path(1))
	var p := s.player
	await run_to(p, 150)
	hold_dir(-1)
	await frames(10)
	hold_dir(0)
	await jump(20)
	await frames(10)
	check(p.facing == -1 and p.sprite.flip_h, "facing left before restart")
	s.restart()
	await frames(1)
	_assert_clean(p, "restart after turning")
	check(p._land_timer <= 0.0, "landing timer cleared", p._land_timer)
	eq(p._anim_lock, "", "no forced animation left")
	await frames(2)
	eq(p.sprite.animation, &"idle", "idle animation after restart")


func test_scene_freed_during_door_no_stale_signal() -> void:
	var s := await _door_stage()
	var cleared := [0]
	s.cleared.connect(func(_s: Stage) -> void: cleared[0] += 1)
	await _reach_door(s)
	s.queue_free()
	await frames(30)
	eq(cleared[0], 0, "freed stage never emits cleared")
	check(not is_instance_valid(s), "stage freed")


func test_repeated_restarts_mid_sequences_leave_no_tweens() -> void:
	var s := await _door_stage()
	for i in 20:
		await _reach_door(s)
		await frames(i % 5)
		s.restart()
		await frames(1)
	_assert_clean(s.player, "20 restarts mid-door")
	eq(get_tree().get_processed_tweens().filter(func(t: Tween) -> bool: return t.is_running()).size(), 0,
		"no running tweens left in the tree")
