extends TestSuite
## Batch 17, Level 046 "Sinking Feeling": the quicksand engine (traps/sand_bed.gd, traps/spout.gd, traps/sand_door.gd, Player.set_sand) on
## fixture stages, rule by rule (docs/research/batch17_l046_design.md R46-0): sinking at 36 pt/s standing and 12 walking, a landing at 6,
## the jump dead from 24, buried at 36, a stone bottom, teeth, a shelf that lets him through, wading out over a flush edge, a flow and its turn,
## a surface that drains or fills, a stream, a door on a post. Every number is read from the real Nib with real input at fixed 60 fps.

const F := 288.0


func after_each() -> void:
	release_all()
	await super()


## A P-S2 stage of solids with the player on it.
func _stage(solids: Array[Rect2], spawn := Vector2(63, F)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 700.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	world.add_child(s)
	await frames(2)
	return s


## Stone on both sides of a 192 pt bed of sand (300–492).
func _two_stones() -> Array[Rect2]:
	return [Rect2(0, F, 300, 96), Rect2(492, F, 804, 96)] as Array[Rect2]


func _bed(s: Stage, rect: Rect2, props := {}) -> SandBed:
	var b := SandBed.new()
	b.name = "Bed"
	b.rect = rect
	for k in props:
		b.set(k, props[k])
	s.add_child(b)
	await frames(2)
	return b


func _control(s: Stage) -> void:
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)


## Walks him into the bed and stops him at x.
func _stand_at(s: Stage, x: float) -> void:
	await _control(s)
	await run_to(s.player, x)
	hold_dir(0)
	await frames(1)


func _cause(s: Stage) -> Array:
	var out := [&""]
	s.player_died.connect(func(_st: Stage, c: StringName) -> void: out[0] = c)
	return out


func test_standing_sinks_at_36_and_buries_in_a_second() -> void:
	var s := await _stage(_two_stones())
	var cause := _cause(s)
	var b := await _bed(s, Rect2(300, F, 192, 96))
	await _stand_at(s, 396.0)
	var d0 := b.depth
	await seconds(0.5)
	near(b.depth - d0, 18.0, 3.0, "standing half a second: 18 pt deeper (36 pt/s)")
	near(s.player.global_position.y, F + b.depth, 1.0, "his feet are the surface plus his depth")
	check(s.player.sand_run < 1.0 and s.player.sand_run > 0.0, "his run is scaled while he is in the sand", s.player.sand_run)
	await seconds(0.7)
	eq(cause[0], &"buried", "a stand of a second buries him (cause buried)")
	eq(s.deaths, 1, "one death")


func test_walking_sinks_at_12_and_a_flush_edge_lets_him_out() -> void:
	var s := await _stage(_two_stones())
	var b := await _bed(s, Rect2(300, F, 192, 96))
	await _control(s)
	var deepest := [0.0]
	var seen := func() -> void: deepest[0] = maxf(deepest[0], b.depth)
	get_tree().physics_frame.connect(seen)
	var ok := await run_to(s.player, 560.0, 300)
	get_tree().physics_frame.disconnect(seen)
	check(ok, "he walks the 192 pt bed and out onto the stone beyond it")
	check(deepest[0] > 6.0 and deepest[0] < 16.0, "walking he sank slowly (12 pt/s), under 16 pt in all", deepest[0])
	eq(s.deaths, 0, "nothing killed him")
	eq(b.depth, 0.0, "out of the sand his depth is forgotten")
	eq(s.player.sand_run, 1.0, "and his run is his own again")


func test_a_landing_starts_at_6_and_the_jump_dies_at_24() -> void:
	var s := await _stage(_two_stones())
	var b := await _bed(s, Rect2(300, F, 192, 96))
	await _control(s)
	await run_to(s.player, 230.0)
	hold_dir(1)
	await jump(8)
	await until(func() -> bool: return b.inside, 90)
	near(b.depth, 6.0, 0.6, "a landing puts him 6 pt in at once")
	hold_dir(0)
	await until(func() -> bool: return b.depth >= 12.0, 60)
	var y0 := s.player.global_position.y
	await jump(8)
	await frames(6)
	check(s.player.global_position.y < y0 - 10.0, "at a depth of 12 the jump still works", [y0, s.player.global_position.y])
	await until(func() -> bool: return b.inside and b.depth >= 25.0, 120)
	check(not s.player.sand_jump, "chest-deep (24+) the jump is dead")
	y0 = s.player.global_position.y
	await jump(8)
	await frames(6)
	check(s.player.global_position.y >= y0 - 1.0, "the button does nothing at that depth", [y0, s.player.global_position.y])


func test_a_stone_bottom_stops_him_alive_and_he_wades_out() -> void:
	var s := await _stage(_two_stones())
	var b := await _bed(s, Rect2(300, F, 192, 30), {"cap": 30.0})
	await _stand_at(s, 396.0)
	await seconds(1.5)
	near(b.depth, 30.0, 0.5, "stuck at the chin: the bottom at 30 holds him")
	eq(s.deaths, 0, "alive")
	check(not s.player.sand_jump, "and the jump is dead")
	var ok := await run_to(s.player, 540.0, 240)
	check(ok and s.deaths == 0, "wading to the flush edge lifts him out onto the stone")
	eq(b.depth, 0.0, "depth forgotten")


func test_a_face_above_the_surface_holds_him_in() -> void:
	# the stone on the right stands 48 above the sand: no way out there, he sinks against it (R46-0-6)
	var s := await _stage([Rect2(0, F, 300, 96), Rect2(492, F - 48, 804, 144)] as Array[Rect2])
	var cause := _cause(s)
	await _bed(s, Rect2(300, F, 192, 96))
	await _control(s)
	hold_dir(1)
	await until(func() -> bool: return s.deaths > 0, 240)
	eq(cause[0], &"buried", "pressed against a face taller than the surface he is buried")


func test_teeth_in_the_sand_kill_at_their_depth() -> void:
	var s := await _stage(_two_stones())
	var cause := _cause(s)
	var b := await _bed(s, Rect2(300, F, 192, 45), {"teeth_at": 30.0})
	await _stand_at(s, 396.0)
	var t := await until(func() -> bool: return s.deaths > 0, 120)
	check(t >= 0, "a stander meets the teeth")
	eq(cause[0], &"hazard", "cause: the teeth")
	check(t >= 35 and t <= 55, "at about a depth of 30: 0.7–0.9 s from the stand", t)
	check(b.depth <= 30.5, "he never went deeper than the teeth", b.depth)


func test_a_shelf_lets_a_stander_through_and_the_bot_sees_it() -> void:
	var s := await _stage([Rect2(0, F, 1296, 96)] as Array[Rect2])
	var shelf := await _bed(s, Rect2(300, F - 48, 192, 24), {"through": true})
	await _control(s)
	await run_to(s.player, 260.0)
	hold_dir(1)
	await jump(10)
	await until(func() -> bool: return shelf.inside, 90)
	check(shelf.inside, "he stands on the shelf of sand")
	hold_dir(0)
	var falls0 := s.player.sand_falls
	var t := await until(func() -> bool: return s.player.sand_falls > falls0, 90)
	check(t >= 0 and t <= 45, "standing, it lets him through within 0.67 s", t)
	await wait_grounded(s.player)
	near(s.player.global_position.y, F, 1.0, "he lands on the floor below, alive")
	eq(s.deaths, 0, "no death")
	check(not shelf.inside and shelf.depth == 0.0, "the shelf has forgotten him")


func test_a_flow_carries_him_and_turns_on_his_first_landing() -> void:
	var s := await _stage(_two_stones())
	var b := await _bed(s, Rect2(300, F, 192, 96), {"flow": 120.0, "flow_on_enter": true, "flow_to": -180.0, "flow_delay": 0.25, "flow_ramp": 0.2})
	eq(b.flow_now, 120.0, "the flow is there from the first frame")
	await _control(s)
	await run_to(s.player, 230.0)
	hold_dir(1)
	await jump(8)
	await until(func() -> bool: return b.inside, 90)
	hold_dir(0)
	await frames(5)                       # his own run has stopped
	var x0 := s.player.global_position.x
	await frames(6)
	near(s.player.global_position.x - x0, 12.0, 3.0, "a stander is carried at 120 pt/s (12 pt in 6 frames)")
	await seconds(0.3)
	check(b.flow_now < 120.0, "0.25 s after the landing the flow turns", b.flow_now)
	await seconds(0.25)
	eq(b.flow_now, -180.0, "and runs the other way at 180 after its 0.2 s ramp")
	x0 = s.player.global_position.x
	await frames(6)
	check(s.player.global_position.x < x0 - 8.0, "he is carried back")


func test_the_surface_drains_from_control_and_a_fill_lifts_him() -> void:
	var s := await _stage(_two_stones())
	var b := await _bed(s, Rect2(300, F, 192, 96), {"level_rate": 24.0, "level_end": F + 96.0})
	await _control(s)
	var l0 := b.level
	check(l0 <= F + 3.0, "the surface rests at the rect's top until he has control", l0)
	await seconds(1.0)
	near(b.level - l0, 24.0, 1.5, "one second of control: the surface is 24 lower")
	s.queue_free()
	await frames(2)
	var s2 := await _stage(_two_stones())
	var line := LapLine.new()                 # his step into the bed starts the fill
	line.name = "Line"
	line.line = 380.0
	s2.add_child(line)
	var b2 := await _bed(s2, Rect2(300, F, 192, 96), {"level_rate": -30.0, "level_end": F - 60.0, "level_with": NodePath("../Line")})
	await _control(s2)
	await run_to(s2.player, 396.0)
	hold_dir(0)
	await frames(2)
	check(b2.level < F - 0.5 and b2.inside, "the fill has begun under him", [b2.level, b2.inside])
	var y0 := s2.player.global_position.y
	var d0 := b2.depth
	await seconds(0.4)
	check(s2.player.global_position.y - y0 < (b2.depth - d0) - 10.0, "a rising surface lifts him while he sinks in it", [y0, s2.player.global_position.y, d0, b2.depth])
	near(s2.player.global_position.y, b2.level + b2.depth, 1.0, "his feet stay at the surface plus his depth")


func test_a_spout_pours_on_its_clock_and_its_stream_sinks_him_faster() -> void:
	var s := await _stage(_two_stones())
	var cause := _cause(s)
	var b := await _bed(s, Rect2(300, F, 192, 96))
	var sp := Spout.new()
	sp.name = "Spout"
	sp.mouth = Rect2(378, 48, 36, 18)
	sp.bed = NodePath("../Bed")
	sp.start_delay = 0.5
	s.add_child(sp)
	await frames(2)
	check(not sp.pouring and b.stream == Vector2.ZERO, "quiet before its time")
	await _control(s)
	await seconds(0.6)
	check(sp.pouring, "it pours 0.5 s after he has control")
	eq(sp.state, TrapBase.State.AFTER, "pouring, it has fired (chains can follow)")
	near(b.stream.x, 381.0, 0.5, "the bed knows the stream's left edge")
	await run_to(s.player, 396.0)
	hold_dir(0)
	var t := await until(func() -> bool: return s.deaths > 0, 90)
	check(t >= 0 and t <= 30, "standing in the stream he is buried in about a third of a second (96 pt/s)", t)
	eq(cause[0], &"buried", "cause buried")


func test_a_door_on_a_post_sinks_once_the_post_drops() -> void:
	var s := await _stage(_two_stones())
	var b := await _bed(s, Rect2(300, F, 192, 96), {"flow": 30.0})
	var door := ExitDoor.new()
	door.name = "Exit"
	door.position = Vector2(396, F)
	door.enter_airborne = true
	s.add_child(door)
	var sd := SandDoor.new()
	sd.name = "Post"
	sd.door = NodePath("../Exit")
	sd.bed = NodePath("../Bed")
	sd.post = Rect2(384, F, 24, 48)
	sd.post_drop = 12.0
	sd.post_time = 0.15
	sd.door_sink = 16.0
	s.add_child(sd)
	await frames(2)
	check(door.enabled and door.visible, "on its post the door stands and can be entered")
	eq(sd.door_out(), 48.0, "all of it is out")
	await _control(s)
	sd.fire(null)
	await seconds(0.2)
	near(sd.door_out(), 36.0, 1.5, "the post has dropped 12: 36 out")
	check(sd.afloat, "nothing holds the door now")
	await seconds(0.5)
	check(sd.door_out() < 29.0 and sd.door_out() > 26.0, "it sinks 16 pt/s", sd.door_out())
	check(door.enabled, "still 24 out: it can be entered")
	check(door.position.x > 396.0 + 10.0, "and it rides the flow", door.position.x)
	await seconds(0.4)
	check(sd.door_out() < 24.0 and not door.enabled, "under 24 out the door takes nobody", sd.door_out())
	await seconds(1.5)
	check(not door.visible, "under the surface it is not drawn")
	# a reset puts everything back
	s.reset_stage()
	await frames(2)
	eq(door.position, Vector2(396, F), "reset: the door is back on its post")
	check(door.enabled and door.visible and not sd.afloat, "reset: standing, visible, held")


func test_a_death_resets_the_bed_and_nib_forgets_the_sand() -> void:
	var s := await _stage(_two_stones())
	var b := await _bed(s, Rect2(300, F, 192, 96), {"level_rate": 24.0, "level_end": F + 96.0, "flow": 60.0, "flow_on_enter": true, "flow_to": -60.0, "flow_delay": 0.1})
	await _stand_at(s, 396.0)
	await until(func() -> bool: return s.deaths > 0, 120)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 240)
	eq(b.level, F, "the surface is back at the top")
	eq(b.flow_now, 60.0, "the flow runs as at the start")
	eq(b.state, TrapBase.State.BEFORE, "the bed waits again (state BEFORE)")
	eq(b.depth, 0.0, "nobody in it")
	eq(s.player.sand_run, 1.0, "Nib runs at his own speed")
	check(s.player.sand_jump, "and can jump")
	eq(s.player.sand_falls, 0, "the count of falls is a life's")


func test_the_bot_words_read_the_sand() -> void:
	eq(SolutionBot.check_syntax(PackedStringArray(["sunk 24", "level Bed 312", "through"])).size(), 0, "sunk N, level NAME Y and through parse")
	eq(SolutionBot.check_syntax(PackedStringArray(["sunk", "level 312", "through 2"])).size(), 3, "and refuse wrong arguments")
	var s := await _stage(_two_stones())
	var b := await _bed(s, Rect2(300, F, 192, 96), {"level_rate": 24.0, "level_end": F + 96.0})
	await _control(s)
	var bot := SolutionBot.new(get_tree(), s)
	var seen := [0.0]
	var see := func() -> void:
		if seen[0] == 0.0 and b.depth >= 12.0:
			seen[0] = b.depth
	get_tree().physics_frame.connect(see)
	var r := await bot.run(PackedStringArray(["level Bed 300", "dir r", "to 330", "dir 0", "sunk 12", "dir l", "hop 20", "dir 0"]))
	get_tree().physics_frame.disconnect(see)
	check(r.failed_at < 0 and bot.deaths == 0, "the bot waits for the surface and for his depth, then jumps out alive", r)
	check(b.level >= 300.0, "level Bed 300: the surface has passed 300", b.level)
	check(seen[0] >= 12.0 and seen[0] < 14.0, "sunk 12: it went on the moment he was 12 in", seen[0])
	check(not b.inside, "and he jumped out of the bed (its edges stand above the sunk surface: no wading out)")


## Stone under a rising surface (a ledge, a post): it carries him at its own height, the sand neither lifts nor wedges him, and he is buried there
## once 36 of sand stands over his feet; a step off it puts him into the sand as deep as he is.
func test_stone_under_a_rising_surface_carries_him_and_he_is_buried_there() -> void:
	var solids := _two_stones()
	solids.append(Rect2(380, F, 40, 96))                 # a post in the bed, flush at first
	var s := await _stage(solids, Vector2(400, F))
	var cause := _cause(s)
	var b := await _bed(s, Rect2(300, F, 192, 96), {"level_rate": -30.0, "level_end": F - 60.0})
	await _control(s)
	await until(func() -> bool: return b.level <= F - 24.0, 120)
	near(s.player.global_position.y, F, 1.0, "24 of sand over the post: he still stands on the stone")
	check(s.player.is_active(), "and he is alive")
	await until(func() -> bool: return s.deaths > 0, 60)
	eq(cause[0], &"buried", "36 of sand over his feet: buried")
	near(s.player.global_position.y, F, 1.0, "on the stone, not lifted")
	await _control(s)
	await until(func() -> bool: return b.level <= F - 12.0, 120)
	await run_to(s.player, 440.0)
	check(b.inside and b.depth >= 10.0, "a step off the stone: in the sand, as deep as he was", b.depth)
