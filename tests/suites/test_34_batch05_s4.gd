extends TestSuite
## Batch 05 engine pieces for Level 021·4 (reference L21 S4, docs/research/batch05_l21_measured.md): Teleporter
## use_group (one use count shared by two stamps: the D stamps), and the stage's own race and wiring, played with real
## input (SolutionBot). Fixture numbers are fixture values; the stage numbers come from tools/levels/batch05/l021.py.

const FLOOR: Array[Rect2] = [Rect2(0, 288, 1296, 96)]
const L021 := "res://data/levels/l021.tres"


func after_each() -> void:
	release_all()


func _stage(traps: Array, solids: Array[Rect2] = FLOOR, spawn := Vector2(63, 288)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 700.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for tr in traps:
		s.add_child(tr)
	world.add_child(s)
	await frames(3)
	return s


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


func _stamp(n: String, x: float, group: StringName) -> Teleporter:
	var t := Teleporter.new()
	t.name = n
	t.tile_rect = Rect2(x, 240, 40, 48)
	t.block_look = true
	t.exit_points = [Vector2(1000, 288), Vector2(100, 288)] as Array[Vector2]
	t.uses_to_fire = 99
	t.travel_time = 0.2
	t.use_group = group
	return t


## Walk Nib right into the stamp from 40 pt left of it; returns where he reforms.
func _use(s: Stage, t: Teleporter) -> Vector2:
	s.player.global_position = Vector2(t.tile_rect.position.x - 40.0, 288)
	await frames(2)
	var n := t.use_count
	press("move_right")
	await until(func() -> bool: return t.use_count > n, 60)
	release_all()
	await until(func() -> bool: return s.player.input_enabled and not s.player.has_running_sequence() and not t.travelling, 90)
	await frames(2)
	return s.player.global_position


func test_l021_s4_use_group_shares_one_count() -> void:
	var a := _stamp("Left", 300, &"d")
	var b := _stamp("Right", 700, &"d")
	var s := await _stage([a, b])
	eq(a.group_members().size(), 2, "both stamps are in the group")
	near((await _use(s, b)).x, 1000.0, 30.0, "first use of the group (right stamp): exit 1")
	near((await _use(s, a)).x, 100.0, 30.0, "second use of the group (left stamp, its own first use): exit 2")
	eq(a.use_count, 1, "each stamp keeps its own use count")
	eq(a.group_uses, 2, "the left stamp counts both uses")
	eq(b.group_uses, 2, "the right stamp counts both uses")
	near((await _use(s, b)).x, 100.0, 30.0, "a third use keeps the last exit")
	s.reset_stage()
	await frames(2)
	eq(a.group_uses + b.group_uses, 0, "a reset clears the shared count")
	near((await _use(s, a)).x, 1000.0, 30.0, "after the reset the first use loops back again")
	await _free(s)


func test_l021_s4_same_stamp_twice_counts_for_the_group() -> void:
	var a := _stamp("Left", 300, &"d")
	var b := _stamp("Right", 700, &"d")
	var s := await _stage([a, b])
	near((await _use(s, b)).x, 1000.0, 30.0, "first use: exit 1")
	near((await _use(s, b)).x, 100.0, 30.0, "the same stamp again is the group's second use: exit 2")
	await _free(s)


func test_l021_s4_no_group_keeps_own_counts() -> void:
	var a := _stamp("Left", 300, &"")
	var b := _stamp("Right", 700, &"")
	var s := await _stage([a, b])
	near((await _use(s, b)).x, 1000.0, 30.0, "default: the right stamp's first use")
	near((await _use(s, a)).x, 1000.0, 30.0, "default: the left stamp's own first use, not the second exit")
	eq(a.group_members().size(), 1, "without a group a stamp is alone")
	await _free(s)


func _sd4() -> StageDef:
	var d := load(L021) as LevelDef
	return d.stages[3]


func _node(s: Stage, n: String) -> Node:
	return s.get_node_or_null(n)


func test_l021_s4_stage_wiring() -> void:
	var s := await add_stage(_sd4().scene)
	var dl := _node(s, "StampDL") as Teleporter
	var dr := _node(s, "StampDR") as Teleporter
	check(dl != null and dr != null, "both D stamps exist")
	eq(dl.use_group, dr.use_group, "the D stamps share one use group")
	check(dl.use_group != &"", "the group is set")
	eq(dl.group_members().size(), 2, "exactly the two D stamps are in it")
	var door := _node(s, "Door") as MovingExit
	var teeth := _node(s, "EndFloor") as Node2D
	check(door.anchors[-1].x - 15.0 > teeth.position.x, "the door's last stop is inside the spiked end", door.anchors[-1])
	check(door.hop_linear and door.hop_open[0], "the door slides at constant speed and can be caught while it slides")
	var e := _node(s, "StampE") as Teleporter
	var wall := _node(s, "EWall") as HiddenPlatform
	check(wall.platform_rect.end.x > e.tile_rect.end.x + 6.0, "the invisible wall keeps Nib off stamp E")
	for n in ["Connector", "GearE", "GearBottom", "RoomFloor", "RoomCeiling", "RoomLeft", "RoomRight"]:
		check(_node(s, n) != null, "%s exists" % n)
	s.queue_free()
	await frames(2)


## The solution with `pause` frames inserted where Nib stands in D before the last D stamp.
func _with_pause(sol: PackedStringArray, pause: int, tail: Array) -> PackedStringArray:
	var last := -1
	for i in sol.size():
		if sol[i] == "to 950":
			last = i
	var out := PackedStringArray()
	for i in sol.size():
		if i == last - 1:
			out.append("wait %d" % pause)
		out.append(sol[i])
	if not tail.is_empty():
		out.resize(out.size() - 2)      # the solution ends "dir r", "clear 600"
		for l in tail:
			out.append(l)
	return out


func test_l021_s4_race_allows_a_two_second_stop_not_three() -> void:
	runner.timeout_frames = 60 * 90
	var sd := _sd4()
	var s := await add_stage(sd.scene)
	var r: Dictionary = await SolutionBot.new(get_tree(), s).run(_with_pause(sd.solution, 120, []))
	check(r.ok and r.cleared, "a 2 s stop in D still catches the door", r)
	s.queue_free()
	await frames(2)
	s = await add_stage(sd.scene)
	r = await SolutionBot.new(get_tree(), s).run(_with_pause(sd.solution, 180, ["dir r", "wait 300"]))
	check(r.died and not r.cleared, "a 3 s stop in D loses the door to the teeth", r)
	s.queue_free()
	await frames(2)
