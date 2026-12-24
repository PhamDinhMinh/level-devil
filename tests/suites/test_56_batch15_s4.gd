extends TestSuite
## Batch 15, Level 045 stage 4: the way he goes is the shape he has (traps/size_rule.gd): both shapes, no room to grow, a wall, reversed
## buttons, a new life; and the second way through the stage.


func _room(solids: Array[Rect2], rule := {}) -> Array:
	var s := Stage.new()
	s.spawn_point = Vector2(300, 480)
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	var line := LapLine.new()
	line.name = "Line"
	line.trap_id = &"line"
	line.line = 320.0
	s.add_child(line)
	var r: TrapBase = (load("res://traps/size_rule.gd") as Script).new()
	r.name = "Size"
	r.trap_id = &"size"
	r.fire_with = NodePath("../Line")
	for k: String in rule:
		r.set(k, rule[k])
	s.add_child(r)
	Settings.set_value("gameplay/auto_retry", true, false)
	world.add_child(s)
	await frames(4)
	return [s, r]


func _step(action: String, n: int) -> void:
	Input.action_press(action)
	await frames(n)
	Input.action_release(action)


func _scale(p: Player, want: Vector2, what: String) -> void:
	near(p.body_scale.x, want.x, 0.01, what + ": width")
	near(p.body_scale.y, want.y, 0.01, what + ": height")
	var body := (p.shape.shape as RectangleShape2D).size
	var hurt := (p.hurt_shape.shape as RectangleShape2D).size
	near(body.x / 24.0, want.x, 0.01, what + ": the collider goes with it")
	near(hurt.y / 30.0, want.y, 0.01, what + ": and what can be hurt")
	near(p.sprite.scale.y / Player.ART_SCALE, want.y, 0.01, what + ": and the picture")


const TALL := Vector2(0.5, 3.0)
const FLAT := Vector2(4.0, 1.0 / 3.0)


func test_the_way_he_goes_is_his_shape() -> void:
	var q := await _room([Rect2(0, 480, 1296, 240)])
	var p: Player = q[0].player
	await _step("move_left", 4)
	_scale(p, Vector2.ONE, "before the line nothing happens")
	await _step("move_right", 30)
	_scale(p, FLAT, "to the right he is flat")
	await frames(30)
	_scale(p, FLAT, "standing he stays so")
	await _step("move_left", 3)
	await frames(12)
	_scale(p, TALL, "one step to the left and he is tall")
	Input.action_press("jump")
	await frames(3)
	Input.action_release("jump")
	await _step("move_right", 10)
	check(not p.is_on_floor(), "he is in the air")
	_scale(p, FLAT, "there it is the same")
	await frames(40)
	near(p.global_position.y, 480.0, 0.5, "his feet stay on the ground")


func test_growing_needs_room() -> void:
	# a slit 16 high from x 400 to 560
	var q := await _room([Rect2(0, 480, 1296, 240), Rect2(400, 300, 160, 164)])
	var p: Player = q[0].player
	await _step("move_right", 45)
	check(p.global_position.x > 440.0, "flat he fits into the slit")
	_scale(p, FLAT, "in the slit")
	await _step("move_left", 3)
	await frames(15)
	near(p.body_scale.x, 0.5, 0.01, "to the left he gets narrow in there")
	check(p.body_scale.y * 36.0 <= 16.0, "and not higher than the slit")
	check(p.is_active(), "it does not hurt him")
	await _step("move_left", 40)
	await frames(15)
	_scale(p, TALL, "outside he gets as tall as he should be")


func test_a_wall_does_not_change_the_rule() -> void:
	var q := await _room([Rect2(0, 480, 1296, 240), Rect2(420, 0, 40, 480)])
	var p: Player = q[0].player
	await _step("move_right", 60)
	_scale(p, FLAT, "flat against the wall")
	near(p.global_position.x, 372.0, 1.0, "half his width in front of it")
	await _step("move_left", 14)
	await _step("move_right", 60)
	_scale(p, FLAT, "and again, with room taken where there is some")
	near(p.global_position.x, 372.0, 1.0, "not in the wall")


func test_reversed_buttons_count_as_the_way_he_goes() -> void:
	var q := await _room([Rect2(0, 480, 1296, 240)])
	var p: Player = q[0].player
	await _step("move_right", 20)
	p.reverse_x = true
	await _step("move_right", 14)
	_scale(p, TALL, "he goes left")


func test_a_new_life_has_his_own_size() -> void:
	var q := await _room([Rect2(0, 480, 1296, 240)])
	var s: Stage = q[0]
	await _step("move_right", 20)
	eq(q[1].dir, 1, "the rule is on")
	s.player.die(&"test")
	await frames(90)
	_scale(s.player, Vector2.ONE, "after a death")
	await _step("move_left", 10)
	_scale(s.player, Vector2.ONE, "the rule waits for the line")
	eq(q[1].dir, 0, "and has forgotten his last step")


const ROWS := "to 842|dir l|wait 5|dir 0|wait 96|to 798|jump 13|to 716|dir 0|grounded|wait 82|to 932|wait 8|dir l|wait 5|dir 0|wait 95|dir r|to 1185|wait 20|dir l|wait 5|dir 0|wait 130|dir l|jump 13|to 1084|dir r|wait 4|dir 0|wait 95|dir l|clear 120"


func _plays(way: String) -> Dictionary:
	Settings.set_value("gameplay/auto_retry", true, false)
	var sd: StageDef = WorldRegistry.level_def(45).stages[3]
	var s: Stage = (load(sd.scene) as PackedScene).instantiate()
	world.add_child(s)
	await frames(3)
	var r: Dictionary = await SolutionBot.new(get_tree(), s).run(PackedStringArray(way.split("|")))
	s.queue_free()
	await frames(2)
	return r


func test_both_ways_out_of_the_press_lead_to_the_door() -> void:
	for t: int in [1, 24]:
		var a := await _plays("to 310|wait %d|dir l|to 120|dir 0|wait 145|dir r|" % t + ROWS)
		check(a.ok, "tall in the corner he came from, turned round %d frames after the line" % t, a.reason)
	var b := await _plays("dir r|wait 200|" + ROWS)
	check(b.ok, "flat in the low place", b.reason)
