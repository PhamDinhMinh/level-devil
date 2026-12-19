extends TestSuite
## Batch 05 engine pieces for 021·3 (reference L21 S3, docs/research/batch05_l21_measured.md): TrapBase.cancel_with (the
## first of two traps wins: the near door shaft closes, the far one stays open), MovingBlock.extra_triggers (either of
## two zones fires one block: both blinking cells shut when Nib enters either side shaft) and SawBlade.boost_with_any
## (the cog wall speeds up when any sealing trap fires). Fixtures with real input and P-S2 physics, then the stage.

const FLOOR: Array[Rect2] = [Rect2(0, 288, 1296, 96)]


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


func _steps(a: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d in a:
		out.append(d)
	return out


## A terrain-look cell high above the floor that shows (turns to terrain) when it fires.
func _cell(name: String, x: float, zone: Rect2) -> MovingBlock:
	var m := MovingBlock.new()
	m.name = name
	m.block_rect = Rect2(x, 96, 48, 48)
	m.stone = false
	m.start_hidden = true
	m.crush = false
	m.trigger_rect = zone
	m.steps = _steps([{"to": Vector2.ZERO, "time": 0.05}])
	return m


func _walk_to(s: Stage, x: float, max_frames := 400) -> void:
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x >= x, max_frames)
	hold_dir(0)
	await frames(2)


func test_l021_s3_cancel_with_first_of_two_wins() -> void:
	var a := _cell("A", 300, Rect2(300, 240, 48, 48))
	var b := _cell("B", 600, Rect2(600, 240, 48, 48))
	a.cancel_with = NodePath("../B")
	b.cancel_with = NodePath("../A")
	var s := await _stage([a, b])
	check(a.after_rects().is_empty() and b.after_rects().is_empty(), "a block with cancel_with leaves no after rect (static estimate)")
	await _walk_to(s, 700.0)
	eq(a.state, TrapBase.State.AFTER, "the first zone Nib enters fires its block")
	check(a.body.visible, "and the block shows")
	eq(b.state, TrapBase.State.BEFORE, "the other block never fires, though Nib walked through its zone")
	check(b.cancelled and not b.body.visible, "it is cancelled and stays open")
	check(b._zones().all(func(z: TriggerZone) -> bool: return not z.armed), "its zones are disarmed")
	b.fire(null)
	eq(b.trigger_count, 0, "a cancelled trap ignores fire() (chains) too")
	s.reset_stage()
	await frames(2)
	check(not a.cancelled and not b.cancelled, "a reset arms both again")
	check(a._zones().all(func(z: TriggerZone) -> bool: return z.armed) and b._zones().all(func(z: TriggerZone) -> bool: return z.armed),
			"and their zones")
	b.fire(null)
	await frames(6)
	eq(b.state, TrapBase.State.AFTER, "the other one can win in the next life")
	check(a.cancelled and a.state == TrapBase.State.BEFORE, "and then the first one is cancelled")
	await _free(s)


func test_l021_s3_extra_triggers_fire_one_block_from_either_zone() -> void:
	var m := _cell("Pair", 800, Rect2(900, 240, 48, 48))
	m.extra_triggers = [Rect2(300, 240, 48, 48)] as Array[Rect2]
	var s := await _stage([m])
	eq(m.trigger_rects().size(), 2, "trigger_rects lists the extra zone (DEV views, validator)")
	eq(m._zones().size(), 2, "one zone per rect")
	await _walk_to(s, 340.0)
	eq(m.trigger_count, 1, "the extra zone fires the block")
	await _walk_to(s, 960.0)
	eq(m.trigger_count, 1, "the second zone does not fire it again in the same life")
	s.reset_stage()
	await frames(2)
	check(m.state == TrapBase.State.BEFORE and not m.body.visible, "a reset hides it again")
	var plain := _cell("Plain", 800, Rect2(900, 240, 48, 48))
	eq(plain.extra_triggers.size(), 0, "default: no extra zone (older blocks unchanged)")
	plain.free()
	await _free(s)


func _cradle(name: String, rect: Rect2) -> MovingBlock:
	var m := MovingBlock.new()
	m.name = name
	m.block_rect = rect
	m.steps = _steps([{"to": Vector2(0, -10), "time": 0.1}])
	return m


func test_l021_s3_boost_with_any_source_speeds_the_saw_once() -> void:
	var c1 := _cradle("C1", Rect2(900, 100, 48, 48))
	var c2 := _cradle("C2", Rect2(1000, 100, 48, 48))
	var w := SawBlade.new()
	w.name = "Cog"
	w.cog = true
	w.center = Vector2(600, 700)
	w.radius = 40.0
	w.boost_with_any = [NodePath("../C1"), NodePath("../C2")] as Array[NodePath]
	w.boost_speed = 80.0
	w.steps = _steps([{"to": Vector2(600, -400), "speed": 40.0}])
	var s := await _stage([c1, c2, w], FLOOR, Vector2(63, 288))
	w.fire(null)
	await seconds(1.0)
	near(w.pos.y, 660.0, 2.0, "40 pt/s up before any seal")
	c2.fire(null)
	await seconds(1.0)
	near(w.pos.y, 580.0, 3.0, "80 pt/s after the second source")
	c1.fire(null)
	await seconds(1.0)
	near(w.pos.y, 500.0, 3.0, "a second source does not stack")
	s.reset_stage()
	await frames(3)
	check(not w.boosted and w.pos == w.center, "a reset takes the boost back")
	w.fire(null)
	c1.fire(null)
	await seconds(1.0)
	near(w.pos.y, 620.0, 3.0, "the first source boosts too")
	await _free(s)


func test_l021_s3_blink_cell_reset_contract() -> void:
	var m := _cell("Blink", 400, Rect2())
	m.steps = _steps([{"to": Vector2.ZERO, "time": 0.05, "transient": true},
			{"wait": 1.4, "to": Vector2.ZERO, "time": 0.05, "hide": true}])
	var s := await _stage([m])
	check(m.after_rects().is_empty(), "a blink leaves no after rect (its shut step is transient)")
	m.fire(null)
	await seconds(0.5)
	check(m.body.visible, "shut half-way through the blink")
	await seconds(1.2)
	check(not m.body.visible and m.state == TrapBase.State.AFTER, "open again after 1.5 s, for the life")
	m.fire(null)
	await seconds(0.5)
	check(not m.body.visible, "once per life")
	s.reset_stage()
	await frames(1)
	m.fire(null)
	await seconds(0.3)
	s.reset_stage()
	eq(m.live_tween_count(), 0, "a reset mid-blink kills every tween")
	check(not m.body.visible and m.state == TrapBase.State.BEFORE, "and opens it at once")
	await _free(s)


## 021·3 itself: the cog wall waits for the first input, rises at its base speed, doubles at a seal, and the door shafts
## are a pair (one fires, the other is cancelled); a reset puts everything back.
func test_l021_s3_stage_cogs_and_door_pair() -> void:
	if not runner.filter.level_ok(21):
		return
	var sd: StageDef = WorldRegistry.level_def(21).stages[2]
	var s: Stage = (load(sd.scene) as PackedScene).instantiate()
	world.add_child(s)
	await frames(2)
	s.restart()
	await frames(3)
	var cog: SawBlade = s.get_node("Cog2")
	check(not cog.disc.live, "the cogs are hidden before Nib moves")
	await seconds(1.0)
	check(not cog.disc.live and cog.pos == cog.center, "and wait for him")
	hold_dir(-1)
	await frames(2)
	hold_dir(0)
	await seconds(0.4)
	check(not cog.disc.live, "0.4 s after the first input they have not shown yet")
	await seconds(0.3)
	check(cog.disc.live, "they show ≈ 0.5 s after it")
	var y0 := cog.pos.y
	await seconds(1.0)
	near(y0 - cog.pos.y, cog.steps[0]["speed"], 2.0, "base rise speed")
	(s.get_node("BoxSeal") as TrapBase).fire(null)
	await frames(2)
	y0 = cog.pos.y
	await seconds(1.0)
	near(y0 - cog.pos.y, cog.boost_speed, 3.0, "a seal doubles it")
	check(cog.boost_speed >= 2.0 * float(cog.steps[0]["speed"]) - 0.01 and float(cog.steps[0]["speed"]) >= 30.0,
			"never slower than the reference (30 / 60)")
	var dl: TrapBase = s.get_node("DoorL")
	var dr: TrapBase = s.get_node("DoorR")
	dr.fire(null)
	await frames(2)
	check(dl.cancelled and dl.state == TrapBase.State.BEFORE, "the right door shaft closes, the left is cancelled")
	s.reset_stage()
	await frames(3)
	check(not cog.disc.live and cog.pos == cog.center and not cog.boosted, "a reset puts the cogs back down, unboosted")
	check(not dl.cancelled and not dr.cancelled and dl.state == TrapBase.State.BEFORE and dr.state == TrapBase.State.BEFORE,
			"and opens both door shafts")
	s.queue_free()
	await frames(2)
