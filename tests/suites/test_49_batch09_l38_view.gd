extends TestSuite
## Batch 09, Level 038: one long stage with a flag where two parts meet. OPPO, 2026-12-24: a flag whose part begins left of what the screen
## shows already sent the camera away to the right for good; the bot does not look at the screen and cleared the stage all the same.


func _in_view(s: Stage) -> bool:
	var v := Rect2(s.camera.position - s.view_rect.size / 2.0, s.view_rect.size)
	return v.grow(-20.0).has_point(s.player.global_position - Vector2(0, 16)) and v.position.x >= 0.0 and v.end.x <= s.width()


func test_the_picture_stays_with_him_at_every_flag() -> void:
	var s := await add_stage("res://scenes/stages/l038/s01.tscn")
	check(_in_view(s), "at the start")
	for n: String in ["FB", "FC", "FD", "FE"]:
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


## The same for a part that begins right of what the screen shows (Level 030): the edge glides there and stays.
func test_a_new_part_ahead_glides_and_stays() -> void:
	var s := await add_stage("res://scenes/stages/l030/s01.tscn")
	var c := s.get_node("F2") as Checkpoint
	s.player.global_position = Vector2(c.trigger_rect.get_center().x, c.feet.y - 1.0)
	await frames(60)
	check(c.reached and _in_view(s), "in the picture")
	near(s._part_x, c.part_left + s.view_rect.position.x, 0.5, "the edge of the part")
