extends TestSuite
## Batch 07, Level 032 "Solid Ground": a false door that kills and one that comes up out of the floor (FakeExit), and a block that is
## switched by any signal of another trap (MovingBlock.switch_signal): the pillars a button brings back.


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(200, 576)
	s.kill_y = 780.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 576, 1296, 144)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(4)
	return s


func _door(x: float) -> FakeExit:
	var d := FakeExit.new()
	d.name = "False"
	d.door_pos = Vector2(x, 576)
	d.trigger_rect = Rect2(x - 6, 544, 12, 32)
	d.kills = true
	return d


func _key(x: float) -> MovingBlock:
	var b := MovingBlock.new()
	b.name = "Key"
	b.block_rect = Rect2(20, 300, 48, 48)
	b.trigger_rect = Rect2(x, 440, 40, 136)
	b.steps = [{"to": Vector2(0, -10), "time": 0.1}, {"wait": 0.3, "to": Vector2(0, 0), "time": 0.1}] as Array[Dictionary]
	return b


func _die(s: Stage) -> void:
	if s.player.is_active():
		s.player.die(&"test")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 300)


func test_false_door_kills_inside_not_at_its_edge() -> void:
	var d := _door(400.0)
	var s := await _stage([d])
	check(d.can_hurt(), "it counts as a danger")
	eq(d.door.texture, preload("res://art/sprites/props/door.png"), "it looks like every other door")
	await run_to(s.player, 364.0)
	release_all()
	await frames(20)
	check(s.player.is_active(), "beside it, at its edge: nothing (x %.0f)" % s.player.global_position.x)
	hold_dir(1)
	check(await until(func() -> bool: return not s.player.is_active(), 60) >= 0, "inside it: dead")
	check(d.door.visible and d.door.modulate.a == 1.0, "and the door still stands there")
	release_all()
	await _die(s)
	eq(d.state, TrapBase.State.BEFORE, "ready for the next life")


func test_false_door_rises_on_a_sign() -> void:
	var d := _door(600.0)
	var k := _key(300.0)
	d.rise_with = NodePath("../Key")
	d.rise_delay = 0.4
	var s := await _stage([k, d])
	check(not d.door.visible and not d.up, "there is no door")
	await run_to(s.player, 330.0)
	release_all()
	await until(func() -> bool: return d.door.visible, 60)
	check(d.door.visible, "it comes up after the sign")
	check(not d.up, "nobody can go in while it does")
	await until(func() -> bool: return d.up, 30)
	near(d.door.position.y, 528.0, 0.01, "it stands on the floor")
	hold_dir(1)
	check(await until(func() -> bool: return not s.player.is_active(), 120) >= 0, "and it kills")
	release_all()
	await _die(s)
	check(not d.door.visible and not d.up, "gone in the next life")


func test_pillar_wears_away_and_comes_back_on_the_second_step_of_another_trap() -> void:
	var k := _key(300.0)
	var p := MovingBlock.new()
	p.name = "Pillar"
	p.block_rect = Rect2(700, 480, 96, 240)
	p.fire_with = NodePath("../Key")
	p.steps = [{"to": Vector2.ZERO, "size": Vector2(1, 240), "time": 1.0, "hide": true}] as Array[Dictionary]
	p.switch_with = NodePath("../Key")
	p.switch_signal = &"step_started"
	p.switch_signal_count = 2
	p.switch_steps = [{"to": Vector2.ZERO, "size": Vector2(48, 240), "time": 0.5}] as Array[Dictionary]
	var s := await _stage([k, p])
	await run_to(s.player, 300.0)
	release_all()
	await frames(4)
	check(p.size_now.x < 96.0 and not p.is_switched, "the first step only wears it")
	var least := [96.0]
	await until(func() -> bool:
		least[0] = minf(least[0], p.size_now.x)
		return p.is_switched, 60)
	check(p.is_switched, "the second one switches it")
	check(least[0] < 90.0, "it had got narrower (%.0f)" % least[0])
	await frames(40)
	near(p.size_now.x, 48.0, 0.1, "half of it is back")
	near(p.current_rect().get_center().x, 748.0, 0.1, "round its own middle")
	near(p.current_rect().position.y, 480.0, 0.1, "at its own height")
	await _die(s)
	near(p.size_now.x, 96.0, 0.1, "whole again in the next life")
	check(not p.is_switched, "and not switched")
