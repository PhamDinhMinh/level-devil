extends TestSuite
## Level 043·5 "Second Thoughts" (docs/research/batch13_l43_measured.md R43-5): gravity turns over under the door and once more above it.
## Played on the real stage. No engine option of its own.


func after_each() -> void:
	release_all()
	await super()


func _stage() -> Array:
	var s: Stage = await add_stage(WorldRegistry.level_def(43).stages[4].scene)
	return [s, SolutionBot.new(get_tree(), s)]


func _fired(s: Stage, n: String) -> bool:
	return (s.get_node(n) as TrapBase).trigger_count > 0


func test_gravity_turns_wherever_he_is_and_the_door_leaves_before_he_is_there() -> void:
	runner.timeout_frames = 6000
	for x: int in [400, 800, 1190]:
		var pair := await _stage()
		var s: Stage = pair[0]
		var lines := QaSpec.solution(WorldRegistry.level_def(43).stages[4])
		var at := lines.find("up -1790") + 1
		await (pair[1] as SolutionBot).run(lines.slice(0, at))
		await until(func() -> bool: return s.player.global_position.y < -1830.0, 60)
		release_all()
		s.player.global_position.x = x           # nothing in his way up here
		var door := s.get_node("Exit") as MovingExit
		check(door.door.ceiling, "the door hangs at the top (x %d)" % x)
		var top := [INF]
		check(await until(func() -> bool:
			top[0] = minf(top[0], s.player.global_position.y - 36.0)
			return _fired(s, "Over") and s.player.velocity.y > 50.0, 240) >= 0, "gravity turns over at x %d, and he sinks" % x)
		check(top[0] > -2304.0 and top[0] < -2250.0, "his head stops just short of the door: %.0f" % top[0])
		check(await until(func() -> bool: return not door.hopping, 60) >= 0 and door.door.position.y == 648.0 and not door.door.ceiling, "the door stands on the floor under his block")
		s.queue_free()
		await frames(2)


func test_the_switch_is_not_there_on_the_first_way_up() -> void:
	runner.timeout_frames = 3000
	var pair := await _stage()
	var s: Stage = pair[0]
	await (pair[1] as SolutionBot).run(PackedStringArray(["glide 1032"]))
	check(await until(func() -> bool: return s.player.global_position.y < 181.0, 200) >= 0 and s.deaths == 0, "he hangs in the pocket of the switch")
	check(not _fired(s, "Switch") and not _fired(s, "Down"), "nothing to press there yet")
	check(await until(func() -> bool: return s.deaths > 0, 200) >= 0, "the picture leaves him")


func test_the_last_turn_shuts_the_way_up_and_the_switch_ends_it() -> void:
	runner.timeout_frames = 6000
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var lines := QaSpec.solution(WorldRegistry.level_def(43).stages[4])
	await bot.run(lines.slice(0, lines.find("glide 1032") + 1))
	check(_fired(s, "Again"), "turned again")
	check((s.get_node("ShutL") as MovingBlock).current_rect().end.x >= 647.0 and (s.get_node("ShutR") as MovingBlock).current_rect().position.x <= 649.0, "the middle is shut")
	check(await until(func() -> bool: return _fired(s, "Down") and s.deaths == 0, 200) >= 0, "the roof of the pocket has the switch")
	check(s.player.pull_count == 4, "up, down, up, down: %d" % s.player.pull_count)
	await frames(20)
	check((s.get_node("FloorL") as HiddenSpikes).hazard.active and (s.get_node("BlockR") as HiddenSpikes).hazard.active, "teeth on the floor and on the block")
