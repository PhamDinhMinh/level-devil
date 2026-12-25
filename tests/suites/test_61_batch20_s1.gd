extends TestSuite
## Batch 20, Level 049 "Déjà Vu" (docs/research/batch17_l049_design.md R49-0, R49-1): the room remembers his last life. The core piece
## (core/stage/life_recorder.gd) and the ghost (traps/ghost.gd) on a fixture, then stage 049·1 "Right Behind You": both ways clear in life 1 and in
## the life after the naive death, the ghost kills whoever waits where he waited, Restart forgets it, a death does not.

const GhostT := preload("res://traps/ghost.gd")
const SCENE := "res://scenes/stages/l049/s01.tscn"
const UP := "dir l|to 350|jump 4|grounded|wait 3|jump 4|grounded|wait 3|jump 4|grounded|wait 3|dir r|jump 4|grounded|to 812|hop|to 1130|hop|clear"


func before_each() -> void:
	release_all()
	await super()


func _fixture(ghosts: Array, spawn := Vector2(300, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 0, 48, 720), Rect2(1248, 0, 48, 720), Rect2(48, 576, 1200, 144)] as Array[Rect2]
	s.add_child(t)
	for g in ghosts:
		s.add_child(g)
	world.add_child(s)
	await frames(3)
	return s


func _ghost(p := {}) -> Ghost:
	var g := GhostT.new()
	g.name = "Ghost"
	for k: String in p:
		g.set(k, p[k])
	return g


func _control(s: Stage) -> bool:
	return await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 400) >= 0


func _level() -> Stage:
	return await add_stage(SCENE)


func _solution() -> PackedStringArray:
	return WorldRegistry.level_def(49).stages[0].solution


## ---- the recorder and the ghost on a fixture ------------------------------------------------------------------------------------------

func test_a_stage_without_a_ghost_has_no_recorder_and_one_with_records_only_deaths() -> void:
	var plain := await _fixture([])
	eq(plain.recorder, null, "no ghost trap: no recorder")
	plain.queue_free()
	var s := await _fixture([_ghost({"touch": Ghost.Touch.KILLS})])
	check(s.recorder != null, "a ghost trap: the stage has a LifeRecorder")
	var g := s.get_node("Ghost") as Ghost
	eq(s.recorder.lives.size(), 0, "life 1: nothing remembered yet")
	check(not g.pending(), "life 1: no ghost")
	hold_dir(1)
	await frames(60)
	hold_dir(0)
	await frames(20)
	check(not g.art.visible, "life 1: nothing is drawn")
	var frames_alive := s.recorder._x.size()
	s.player.die(&"test")
	check(await _control(s), "control returns")
	eq(s.recorder.lives.size(), 1, "the life that ended in a death is kept")
	check(int(s.recorder.lives[0].n) >= frames_alive and int(s.recorder.lives[0].n) >= 80, "the whole life is in it (%d frames)" % int(s.recorder.lives[0].n))
	check(g.pending(), "life 2: a ghost is due")
	s.queue_free()


func test_the_ghost_appears_after_the_lag_and_replays_the_recorded_feet() -> void:
	var s := await _fixture([_ghost({"touch": Ghost.Touch.NONE})])
	var g := s.get_node("Ghost") as Ghost
	hold_dir(1)
	await frames(45)
	hold_dir(0)
	await frames(15)
	s.player.die(&"test")
	check(await _control(s), "control returns")
	var life: Dictionary = s.recorder.life(1)
	var shown := await until(func() -> bool: return g.is_showing(), 60)
	check(shown >= 0, "the ghost shows itself")
	near(float(shown), 30.0, 2.0, "about 0.5 s (30 f) after control came back")
	near(g.feet.x, float(life.x[0]), 0.01, "its first frame is where the life began (the spawn)")
	await frames(20)
	near(g.feet.x, float(life.x[20]), 0.01, "20 frames later it stands where he stood 20 frames into that life")
	check(g.art.visible and is_equal_approx(g.art.modulate.a, 0.45), "drawn with the official sprite at alpha 0.45")
	var ended := await until(func() -> bool: return g.phase == Ghost.Phase.DONE, 300)
	check(ended >= 0, "it ends when the recording ends")
	check(not g.art.visible, "and is gone (VANISH)")
	check(not g.pending(), "no ghost is pending any more")
	eq(g.state, TrapBase.State.BEFORE, "its trap state never left BEFORE")
	s.queue_free()


func test_a_deadly_ghost_kills_whoever_stands_where_he_stood_and_restart_forgets_it() -> void:
	var s := await _fixture([_ghost({"touch": Ghost.Touch.KILLS})])
	var g := s.get_node("Ghost") as Ghost
	await frames(40)                      # he stands at the spawn for 0.67 s
	s.player.die(&"test")
	check(await _control(s), "control returns")
	var died := [0]
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: if c == &"ghost": died[0] += 1)
	var t := await until(func() -> bool: return died[0] > 0, 120)
	check(t >= 0 and t <= 34, "standing at the spawn, he is killed by the ghost when it forms on him (%d f)" % t)
	eq(g.kills, 1, "the ghost counts its kill")
	check(await _control(s), "control returns again")
	check(g.pending(), "a death keeps the ghost (the last life is now the one he just lost)")
	s.restart()
	await frames(3)
	check(not g.pending() and s.recorder.lives.is_empty(), "Restart forgets every life")
	await frames(60)
	check(not g.art.visible, "and no ghost comes")
	s.queue_free()


func test_a_ghost_that_runs_leaves_a_moving_nib_alone_and_a_reversed_one_comes_back_from_the_death() -> void:
	var s := await _fixture([_ghost({"touch": Ghost.Touch.KILLS, "reverse": true})])
	var g := s.get_node("Ghost") as Ghost
	hold_dir(1)
	await frames(90)
	hold_dir(0)
	var x_death := s.player.global_position.x
	s.player.die(&"test")
	check(await _control(s), "control returns")
	hold_dir(1)                            # he runs the same way: the reversed ghost comes towards him
	var died := [0]
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: if c == &"ghost": died[0] += 1)
	var shown := await until(func() -> bool: return g.is_showing(), 60)
	check(shown >= 0, "it shows itself")
	near(g.feet.x, x_death, 1.0, "the reversed ghost appears where he died")
	await until(func() -> bool: return died[0] > 0 or g.phase == Ghost.Phase.DONE, 200)
	hold_dir(0)
	eq(died[0], 1, "repeating the life meets it head-on")
	s.queue_free()


func test_a_recording_is_capped_at_sixty_seconds() -> void:
	var s := await _fixture([_ghost({"touch": Ghost.Touch.NONE})])
	runner.timeout_frames = maxi(runner.timeout_frames, 60 * 80)
	await frames(3700)
	eq(s.recorder._x.size(), LifeRecorder.MAX_FRAMES, "no more than 3600 frames are kept while he lives")
	s.player.die(&"test")
	check(await _control(s), "control returns")
	eq(int(s.recorder.life(1).n), LifeRecorder.MAX_FRAMES, "the life is kept at 60 s")
	check(s.recorder.bytes() <= 72 * 1024, "at most 72 KB are held (%d)" % s.recorder.bytes())
	s.queue_free()


func test_a_ghost_fires_a_zone_only_when_it_presses() -> void:
	for presses in [false, true]:
		var s := await _fixture([_ghost({"touch": Ghost.Touch.NONE, "presses": presses})])
		var sp := HiddenSpikes.new()
		sp.name = "Teeth"
		sp.spikes_pos = Vector2(900, 564)
		sp.count = 2
		sp.trigger_rect = Rect2(500, 520, 48, 56)
		s.add_child(sp)
		await frames(2)
		hold_dir(1)
		await until(func() -> bool: return s.player.global_position.x > 600.0, 200)
		hold_dir(0)
		check(sp.trigger_count == 1, "he fired the zone himself")
		s.player.die(&"test")
		check(await _control(s), "control returns")
		eq(sp.state, TrapBase.State.BEFORE, "the zone's trap is reset")
		var n0 := sp.trigger_count
		var fired := await until(func() -> bool: return sp.trigger_count > n0, 150)
		if presses:
			check(fired >= 0, "a pressing ghost fires the zone as a Nib would")
		else:
			check(fired < 0, "a ghost that does not press is not a Nib for the zone")
		s.queue_free()


## ---- 049·1 Right Behind You ---------------------------------------------------------------------------------------------------------------

func test_the_ledge_is_the_second_way_in_life_one_and_after_the_naive_death() -> void:
	for after_death in [false, true]:
		var s := await _level()
		var bot := SolutionBot.new(get_tree(), s)
		if after_death:
			await bot.run_naive(1224.0, 600)
			check(bot.deaths == 1, "the naive run dies in the pit")
			check(await _control(s), "control returns")
			bot = SolutionBot.new(get_tree(), s)
		var r := await bot.run(PackedStringArray(UP.split("|")))
		check(r.ok and bot.deaths == 0, "the ledge way clears (%s)" % ["life 1", "with the naive ghost"][int(after_death)], r)
		s.queue_free()
		await frames(2)


func test_the_lower_way_dies_if_he_waits_on_the_old_path_and_clears_if_he_does_not() -> void:
	var s := await _level()
	var bot := SolutionBot.new(get_tree(), s)
	# life 1: the lower way with a stop before the pit (a careful first life)
	var r := await bot.run(PackedStringArray("dir r|to 500|dir 0|wait 70|dir r|to 665|hop|to 800|dir 0|tick 6|dir r|to 1100|hop|clear".split("|")))
	check(r.ok, "a careful lower way clears life 1", r)
	s.queue_free()
	s = await _level()
	bot = SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 500|dir 0|wait 70|dir r|wait 75".split("|")))      # a death after a stop at 500 (one death: the wait ends inside the respawn)
	check(bot.deaths == 1, "life 1 ends in the pit after a stop at x 500")
	check(await _control(s), "control returns")
	var g := s.get_node("Ghost") as Ghost
	var again := SolutionBot.new(get_tree(), s)
	var r2 := await again.run(PackedStringArray("dir r|to 500|dir 0|wait 70|dir r|wait 75".split("|")))
	check(again.deaths == 1 and g.kills == 1, "the same stop at 500 in life 2 meets the ghost", r2)
	check(await _control(s), "control returns")
	var third := SolutionBot.new(get_tree(), s)
	var r3 := await third.run(_solution())
	check(r3.ok and third.deaths == 0, "the solution, which never stops before the pit, clears with that ghost in the room", r3)
	s.queue_free()


func test_the_beat_teeth_are_up_and_down_for_the_same_time() -> void:
	var s := await _level()
	var teeth := s.get_node("Teeth") as BeatSpikes
	s.player.input_enabled = false
	var changes: Array[int] = []
	var was := teeth.is_up
	for i in 300:
		await frames(1)
		if teeth.is_up != was:
			was = teeth.is_up
			changes.append(i)
	check(changes.size() >= 4, "the row changes several times in 5 s (%d)" % changes.size())
	var ok := true
	for k in range(1, changes.size()):
		ok = ok and absi(changes[k] - changes[k - 1] - 36) <= 1
	check(ok, "every phase lasts 0.6 s (36 f): %s" % str(changes))
	s.queue_free()
