extends TestSuite
## Level 049·2 "Rewind" (docs/research/batch17_l049_design.md R49-2): the ghost of the last life comes back the way he went, from the death to the
## spawn. The lower lane is the second way; the landing teeth bite a drop off the ledge's end and spare a runner on the floor.

const SCENE := "res://scenes/stages/l049/s02.tscn"
const LOW := "dir r|to 520|hop|to 860|dir 0|tick 4|dir r|clear"


func before_each() -> void:
	release_all()
	await super()


func _level() -> Stage:
	return await add_stage(SCENE)


func _control(s: Stage) -> bool:
	return await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 400) >= 0


func _solution() -> PackedStringArray:
	return WorldRegistry.level_def(49).stages[1].solution


func test_the_floor_is_the_second_way_in_life_one_and_after_the_naive_death() -> void:
	for after_death in [false, true]:
		var s := await _level()
		var bot := SolutionBot.new(get_tree(), s)
		if after_death:
			await bot.run_naive(1212.0, 600)
			check(bot.deaths == 1, "the naive run dies in the pit")
			check(await _control(s), "control returns")
			bot = SolutionBot.new(get_tree(), s)
		var r := await bot.run(PackedStringArray(LOW.split("|")))
		check(r.ok and bot.deaths == 0, "the floor way clears (%s)" % ["life 1", "with the reversed naive ghost"][int(after_death)], r)
		s.queue_free()
		await frames(2)


func test_the_reversed_ghost_starts_at_the_death_and_ends_at_the_spawn() -> void:
	var s := await _level()
	var g := s.get_node("Ghost") as Ghost
	var bot := SolutionBot.new(get_tree(), s)
	await bot.run_naive(1212.0, 600)
	check(bot.deaths == 1, "the naive run dies")
	check(await _control(s), "control returns")
	hold_dir(-1)                                              # he keeps out of its way, against the left wall
	var shown := await until(func() -> bool: return g.is_showing(), 60)
	check(shown >= 0, "the ghost shows itself")
	check(g.feet.x > 500.0, "it appears at the pit, where the life ended (x %.0f)" % g.feet.x)
	var first := g.feet
	await frames(10)
	check(g.feet.y < first.y, "a fall replayed backwards is a rise")
	var ended := await until(func() -> bool: return g.phase != Ghost.Phase.SHOW, 300)
	check(ended >= 0, "it ends")
	near(g.feet.x, 380.0, 2.0, "at the spawn")
	hold_dir(0)
	s.queue_free()


func test_a_drop_off_the_ledge_end_dies_on_the_landing_teeth_and_the_jump_clears_them() -> void:
	var s := await _level()
	var teeth := s.get_node("Landing") as HiddenSpikes
	var sol := _solution()
	var bot := SolutionBot.new(get_tree(), s)
	var drop := sol.slice(0, sol.size() - 3)
	drop.append_array(PackedStringArray(["to 1100", "dir 0", "wait 60"]))
	await bot.run(drop)
	check(bot.deaths == 1 and teeth.trigger_count == 1, "running off the end lands on the teeth, which pop", {"deaths": bot.deaths, "fires": teeth.trigger_count})
	check(await _control(s), "control returns")
	s.restart()
	await _control(s)
	var n0 := teeth.trigger_count
	var again := SolutionBot.new(get_tree(), s)
	var r := await again.run(sol)
	check(r.ok and teeth.trigger_count == n0, "the running jump off the end lands past them: they never pop", r)
	s.queue_free()


func test_a_runner_on_the_floor_never_lands_on_the_teeth_and_a_hop_there_does() -> void:
	var s := await _level()
	var teeth := s.get_node("Landing") as HiddenSpikes
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray(LOW.split("|")))
	check(r.ok and teeth.trigger_count == 0, "the floor way runs over them without landing: no pop", r)
	s.queue_free()
	s = await _level()
	teeth = s.get_node("Landing") as HiddenSpikes
	bot = SolutionBot.new(get_tree(), s)
	await bot.run(PackedStringArray("dir r|to 520|hop|to 860|dir 0|tick 4|dir r|to 1000|hop|dir 0|wait 60".split("|")))
	check(bot.deaths == 1 and teeth.trigger_count == 1, "a hop that comes down on them pops them under his feet")
	s.queue_free()


func test_the_lane_he_did_not_take_is_free_of_the_reversed_ghost() -> void:
	var s := await _level()
	var g := s.get_node("Ghost") as Ghost
	var bot := SolutionBot.new(get_tree(), s)
	# life 1 on the floor, slowly: a long recording that comes back along the floor
	await bot.run(PackedStringArray("dir r|to 480|dir 0|wait 60|dir r|wait 60".split("|")))
	check(bot.deaths == 1, "life 1 dies in the pit after a stop on the floor")
	check(await _control(s), "control returns")
	var up := SolutionBot.new(get_tree(), s)
	var r := await up.run(_solution())
	check(r.ok and up.deaths == 0 and g.kills == 0, "the ledge way clears while the ghost runs the floor back", r)
	s.queue_free()
