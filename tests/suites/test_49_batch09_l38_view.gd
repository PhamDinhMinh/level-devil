extends TestSuite
## The camera of a long room. OPPO, 2026-12-24: a flag whose part begins left of what the screen shows already sent the camera away to the right
## for good; the bot does not look at the screen and cleared the stage all the same. Found in Level 038, whose flags are gone since (owner,
## 2026-12-24); the test puts them back into its room, because the camera (Stage.set_part_edge) is shared.
## Name, feet x, feet y, part_left: the flags Level 038 had.
const FLAGS := [["FB", 900, 120, 0], ["FC", 1464, 432, 960], ["FD", 2232, 144, 1440], ["FE", 3144, 288, 2208]]


func _in_view(s: Stage) -> bool:
	var v := Rect2(s.camera.position - s.view_rect.size / 2.0, s.view_rect.size)
	return v.grow(-20.0).has_point(s.player.global_position - Vector2(0, 16)) and v.position.x >= 0.0 and v.end.x <= s.width()


func test_the_picture_stays_with_him_at_every_flag() -> void:
	var s := (load("res://scenes/stages/l038/s01.tscn") as PackedScene).instantiate() as Stage
	for f: Array in FLAGS:
		var cp := Checkpoint.new()
		cp.name = f[0]
		cp.feet = Vector2(f[1], f[2])
		cp.trigger_rect = Rect2(cp.feet - Vector2(12, 72), Vector2(24, 72))
		cp.part_left = f[3]
		s.add_child(cp)
	world.add_child(s)
	await frames(4)
	check(_in_view(s), "at the start")
	for f: Array in FLAGS:
		var n: String = f[0]
		var c := s.get_node(NodePath(n)) as Checkpoint
		s.player.global_position = c.feet - Vector2(0, 1)
		for i in 90:
			await frames(1)
			if not check(_in_view(s), "%s, frame %d: he is in the picture (camera %.0f, he %.0f)" % [n, i, s.camera.position.x, s.player.global_position.x]):
				break
		check(c.reached, "%s is reached" % n)
	s.reset_stage()
	s.player.reset_to(s.start_point())
	await frames(3)
	check(_in_view(s), "a new life at the last flag")


## Level 038 as it is, without flags: the picture goes with him to the right and back again, and a new life starts at the beginning.
func test_without_flags_the_picture_goes_with_him_both_ways() -> void:
	var s := await add_stage("res://scenes/stages/l038/s01.tscn")
	eq(s.parts(), 1, "one part")
	for f: Array in FLAGS + [FLAGS[1], FLAGS[0]]:
		s.player.global_position = Vector2(f[1], int(f[2]) - 1)
		await frames(3)
		check(_in_view(s), "x %d: he is in the picture (camera %.0f)" % [f[1], s.camera.position.x])
	eq(s.start_point(), s.spawn_point, "the next life starts at the beginning")


## The same for a part that begins right of what the screen shows (Level 030): the edge glides there and stays.
func test_a_new_part_ahead_glides_and_stays() -> void:
	var s := await add_stage("res://scenes/stages/l030/s01.tscn")
	var c := s.get_node("F2") as Checkpoint
	s.player.global_position = Vector2(c.trigger_rect.get_center().x, c.feet.y - 1.0)
	await frames(60)
	check(c.reached and _in_view(s), "in the picture")
	near(s._part_x, c.part_left + s.view_rect.position.x, 0.5, "the edge of the part")
