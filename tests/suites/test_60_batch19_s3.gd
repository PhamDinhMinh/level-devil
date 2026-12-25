extends TestSuite
## Level 048·3 "Still Waters": the pool shows what holds; what he has used is a lie from then on; the door leaps into the pool and has to be followed.

const SCENE := "res://scenes/stages/l048/s03.tscn"
const OUT := "dir r|to 284|jump 2|grounded|to 420|jump 2|grounded|to 564|jump 2|grounded|to 708|jump 2|grounded|to 852|jump 2|grounded|to 990|jump 2|grounded|wait 2|jump 2|grounded|wait 2|jump 2|grounded|to 1160|"
const HIGH := "to 1138|jump 2|grounded|to 996|jump 2|grounded|to 856|jump 2|grounded|to 622|dir 0|clear"
const LOW := "to 1012|jump 2|grounded|to 868|jump 2|grounded|to 726|jump 2|to 622|dir 0|clear"

var cleared := false
var causes: Array[StringName] = []


func after_each() -> void:
	release_all()
	await super()


func _open() -> Stage:
	cleared = false
	causes.clear()
	var s: Stage = await add_stage(SCENE)
	s.cleared.connect(func(_s: Stage) -> void: cleared = true)
	s.player_died.connect(func(_s: Stage, c: StringName) -> void: causes.append(c))
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


func _play(s: Stage, route: String) -> Dictionary:
	var bot := SolutionBot.new(get_tree(), s)
	var res := await bot.run(PackedStringArray(route.split("|")))
	bot.release_all()
	return res


func test_holding_right_dies_on_the_first_stone() -> void:
	var s := await _open()
	hold_dir(1)
	var n := await until(func() -> bool: return not causes.is_empty(), 180)
	check(n >= 0 and s.player.global_position.x < 360.0, "through the first stone (%d f)" % n)


func test_two_ways_back_to_the_door_in_the_water() -> void:
	for way in [HIGH, LOW]:
		var s := await _open()
		var res := await _play(s, OUT + way)
		check(cleared, "cleared (%s, %s at %s)" % [res, causes, s.player.global_position])
		s.queue_free()
		await frames(2)


func test_what_he_has_used_is_a_lie_and_a_death_puts_all_back() -> void:
	var s := await _open()
	var w := s.get_node("Waters") as StillWaters
	var res := await _play(s, OUT + "dir 0|wait 60")
	check(causes.is_empty(), "he is on the far bank (%s)" % res)
	eq([1, 3, 5, 7, 9].map(func(i: int) -> bool: return w.holds[i]), [false, false, false, false, false], "used up")
	check(w.holds[6] and w.holds[8] and w.gone, "the others hold, the door has left")
	near((s.get_node("Exit") as ExitDoor).position.y, 672.0, 0.5, "and stands on the ground of the pool")
	s.player.reset_to(Vector2(800, 440))
	await until(func() -> bool: return not causes.is_empty(), 90)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 200)
	check(w.holds[7] and not w.holds[0] and not w.gone, "all back after a death")
	near((s.get_node("Exit") as ExitDoor).position.x, 1200.0, 0.5, "the door too")


func test_only_where_the_door_stands_there_is_no_water() -> void:
	var s := await _open()
	s.player.reset_to(Vector2(612, 400))
	await until(func() -> bool: return not causes.is_empty(), 90)
	eq(causes, [&"fall"] as Array[StringName], "before the door has come it is water like all of it")
