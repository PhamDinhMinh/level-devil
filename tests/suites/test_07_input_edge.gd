extends TestSuite
## Ultra-short taps (press + release inside one physics tick) from real key and touch events.

func test_ultra_short_tap_key_events() -> void:
	var s := await flat_stage([Rect2(0, 288, 840, 96)])
	var p := s.player
	await frames(3)
	var e := InputEventKey.new()
	e.physical_keycode = KEY_SPACE
	e.pressed = true
	Input.parse_input_event(e)
	var r := e.duplicate()
	r.pressed = false
	Input.parse_input_event(r)
	var min_y := p.global_position.y
	for i in 40:
		await frames(1)
		min_y = minf(min_y, p.global_position.y)
	check(288 - min_y > 5.0, "press+release inside one tick still jumps", 288 - min_y)


func test_ultra_short_touch_tap() -> void:
	var r := await add_runner(1, 1)
	var p := r.stage.player
	await frames(5)
	var c: Vector2 = (r.hud.touch.buttons.jump as Rect2).get_center()
	var y0 := p.global_position.y
	touch(0, c, true)
	touch(0, c, false)
	var min_y := y0
	for i in 40:
		await frames(1)
		min_y = minf(min_y, p.global_position.y)
	check(y0 - min_y > 5.0, "touch tap released within one tick still jumps", y0 - min_y)
