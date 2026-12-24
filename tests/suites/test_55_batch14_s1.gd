extends TestSuite
## Level 044 S1 "Two Paddles" (reference L44 S1): Nib steers himself by the spot where he meets a paddle, so many ways lead to the door.

const SCENE := "res://scenes/stages/l044/s01.tscn"
const RIGHT := "press r|wait 4|press 0|"
const LEFT := "press l|wait 4|press 0|"


func _play(route: String) -> Array:
	for c in world.get_children():
		c.queue_free()
	await frames(2)
	var s := await add_stage(SCENE)
	var r: Dictionary = await SolutionBot.new(get_tree(), s).run(PackedStringArray(route.split("|")))
	return [s, r]


func test_many_ways_lead_through() -> void:
	for c: Array in [
		["served to the right, door on the left", RIGHT + "meet 6|meet -48|meet 48|meet -10|meet -38|meet -48 641|meet 48"],
		["another way, same side", RIGHT + "meet -58|meet -10|meet 38|meet 38|meet -58|meet -48 641|meet 48"],
		["served to the left, door on the right", LEFT + "meet -58|meet -10|meet 38|meet 38|meet -10|meet 48 655|meet -48"],
		["straight at the door, and after it when it slides", RIGHT + "meet 6|meet -48|meet 48|meet -10|meet -38|meet 0 480|meet -48"],
		["past the door, and in a round later", RIGHT + "meet -58|meet -10|meet 38|meet 38|meet -58|meet -48 641|meet -58|meet -10|meet 48"],
	]:
		var a := await _play(c[1])
		check(a[1].ok, c[0], a[1])


func test_the_saw_sits_where_he_last_came_through() -> void:
	var a := await _play(RIGHT + "meet 6|meet -48|wait 60")
	var s: Stage = a[0]
	var ball: Node = s.get_node("Ball")
	var saw: Node = s.get_node("MidSaw")
	eq(saw.trigger_count, 1, "it comes after the second hit")
	check(saw.disc.live, "to be seen")
	ball.slope = -ball.slope                 # back along his way
	near(saw.disc.position.y, ball.height_at(648.0), 8.0, "at the height at which he crossed the middle")


func test_the_door_slides_once_and_leaves_his_teeth() -> void:
	var a := await _play(RIGHT + "meet 6|meet -48|meet 48|meet -10|meet -38|meet 0 600")
	var s: Stage = a[0]
	var door: Node = s.get_node("LyingDoor")
	var pad: Node = s.get_node("PaddleL")
	eq(door.on, pad, "it hangs on the paddle of the fourth hit")
	check(door.moved and door.cell == 0, "he aimed at the middle: it is at the top now")
	eq(pad.bitten, 1, "his teeth are back in the middle")
	check((s.get_node("Exit") as ExitDoor).visible, "the door is there")


func test_two_thirds_of_a_paddle_can_be_brought_to_every_height() -> void:
	var s := await add_stage(SCENE)
	var ball: Node = s.get_node("Ball")
	ball._pl.length = 144.0
	ball._pr.length = 144.0
	for y: float in [90.0, 200.0, 324.0, 448.0, 558.0]:
		var n := 0
		for off: float in [-48.0, 0.0, 48.0]:
			if absf(y - off - 324.0) - 16.0 <= ball.reach():      # at least 8 pt inside the third
				n += 1
		check(n >= 2, "only one of them has teeth, so there is always a way at height %d" % y, n)
