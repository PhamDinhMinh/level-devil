extends TestSuite
## Batch 14, reference L44 S2 (docs/research/batch14_l44_measured.md): the ring he runs round (rim_ride.gd), what flies out of its middle
## (rim_thrower.gd) and its door (rim_door.gd).

const Ride := preload("res://traps/rim_ride.gd")
const Thrower := preload("res://traps/rim_thrower.gd")
const Door := preload("res://traps/rim_door.gd")
const C := Vector2(648, 352)

## The way round to the left: the other hand, another end (the wheels stand elsewhere, the door is free at once).
const LEFT := "press l|wait 235|press 0|wait 40|press l|wait 38|press 0|wait 39|press l|wait 39|press 0|wait 109|press l|wait 40|press 0|wait 56|press l|wait 40|press 0|wait 56|press l|wait 38|press 0|wait 40|press l|wait 20|press 0|wait 37|press l|wait 20|press 0|wait 37|press l|wait 20|press 0|wait 37|press l|wait 30|press 0|wait 80|press l|rim 174|press r|rim 315|press 0|clear 200"


func _ride() -> TrapBase:
	var t: TrapBase = Ride.new()
	t.name = "Ring"
	return t


func _thrower(p := {}, nam := "T") -> TrapBase:
	var t: TrapBase = Thrower.new()
	t.name = nam
	t.set("ride", NodePath("../Ring"))
	t.fire_with = NodePath("../Ring")
	for k: String in p:
		t.set(k, p[k])
	return t


func _stage(more: Array[Node]) -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(648, 142)
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 652, 1296, 68)] as Array[Rect2]
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for n in more:
		s.add_child(n)
	world.add_child(s)
	await frames(2)
	return s


func test_he_runs_round_and_stands_at_once() -> void:
	var ring := _ride()
	var s := await _stage([ring])
	await frames(20)
	near(s.player.global_position.y, 142.0, 0.1, "he does not fall")
	eq(ring.state, TrapBase.State.BEFORE, "nothing has begun")
	hold_dir(1)
	await frames(60)
	hold_dir(0)
	await frames(1)
	near(ring.angle, 90.0, 1.6, "a quarter in a second, clockwise")
	near(s.player.global_position.x, C.x + 228.0, 1.0, "at the right")
	near(s.player.sprite.rotation, PI / 2.0, 0.05, "his head outwards")
	var a: float = ring.angle
	await frames(10)
	eq(ring.angle, a, "no slide")
	hold_dir(-1)
	await frames(30)
	hold_dir(0)
	await frames(1)
	near(ring.angle, 45.0, 1.6, "Left is anticlockwise there too")
	s.restart()
	await frames(2)
	eq(ring.angle, 0.0, "a new life begins at the top")
	eq(s.player.sprite.rotation, 0.0, "upright")
	s.queue_free()


func test_at_lead_and_fork() -> void:
	var ring := _ride()
	var at := _thrower({"count": 1, "chain_delay": 0.5}, "At")
	var lead := _thrower({"count": 1, "chain_delay": 0.5, "aim": &"lead", "speed": 380.0}, "Lead")
	var fork := _thrower({"count": 1, "chain_delay": 0.5, "aim": &"fork", "spread": 50.0}, "Fork")
	var s := await _stage([ring, at, lead, fork])
	hold_dir(1)
	var here := 0.0
	for i in 60:
		await frames(1)
		if at.throws == 1:
			here = ring.angle
			break
	near(at._a[0], here, 1.6, "at him")
	near(lead._a[0], here + 90.0 * 228.0 / 380.0, 3.2, "where he will be")
	near(fork._a[1] - fork._a[0], 100.0, 0.1, "to both sides")
	near((fork._a[1] + fork._a[0]) / 2.0, here, 1.6, "of him")
	hold_dir(0)
	s.queue_free()


func test_trembling_does_not_fool_the_lead() -> void:
	var ring := _ride()
	var lead := _thrower({"count": 1, "chain_delay": 1.0, "aim": &"lead", "speed": 380.0}, "Lead")
	var s := await _stage([ring, lead])
	for i in 80:
		hold_dir(1 if (i / 4) % 2 == 0 else -1)
		await frames(1)
		if lead.throws == 1:
			break
	eq(lead.throws, 1, "thrown")
	check(absf(ring.gap_to(lead._a[0])) < 14.0, "it comes for the place he trembles on: %.1f" % ring.gap_to(lead._a[0]))
	hold_dir(0)
	s.queue_free()


func test_wheels_stay_and_roll_against_him() -> void:
	var ring := _ride()
	var w := _thrower({"count": 2, "gap": 0.2, "chain_delay": 0.1, "speed": 600.0, "ball_radius": 30.0, "stay_at": 258.0, "roll_speed": 30.0, "look": &"claws"}, "Wheels")
	var s := await _stage([ring, w])
	var hits := [0]
	w.connect("rolling", func(_t: TrapBase) -> void: hits[0] += 1)
	hold_dir(-1)
	await frames(60)
	hold_dir(0)
	eq(hits[0], 1, "they roll once both stand")
	eq(w.roll_way, 1, "he ran left, they roll right")
	near(w.disc_at(0).distance_to(C), 258.0, 0.5, "at the rim")
	var a: float = w._a[0]
	await frames(30)
	near(w._a[0] - a, 15.0, 1.0, "30 deg/s")
	s.reset_stage()
	await frames(2)
	check(not w.out(0) and w.roll_way == 0, "a new life takes them away")
	s.queue_free()


func test_the_door_goes_away_from_him_and_leaves_once() -> void:
	var ring := _ride()
	var ex := MovingExit.new()
	ex.name = "Exit"
	ex.anchors = [C] as Array[Vector2]
	ex.triggers = [] as Array[Rect2]
	var door: TrapBase = Door.new()
	door.name = "Door"
	door.set("ride", NodePath("../Ring"))
	door.set("exit", NodePath("../Exit"))
	door.set("places", [90.0, 270.0] as Array[float])
	door.fire_with = NodePath("../Ring")
	door.chain_delay = 0.3
	var s := await _stage([ring, ex, door])
	var done := [false]
	s.cleared.connect(func(_s: Stage) -> void: done[0] = true)
	await frames(5)
	check(not ex.door.sprite.visible, "no door yet")
	hold_dir(1)
	await frames(30)
	eq(door.place, 1, "it goes to the far holder")
	hold_dir(-1)
	for i in 200:
		await frames(1)
		if door.flights == 1:
			break
	hold_dir(0)
	eq(door.flights, 1, "it leaves when he is near")
	eq(door.place, 0, "for the other one")
	await frames(150)
	eq(door.phase, Door.STAND, "there it stands")
	near(ex.door.rotation, PI / 2.0, 0.01, "its foot to the middle, like his")
	hold_dir(1)
	for i in 200:
		await frames(1)
		if done[0]:
			break
	hold_dir(0)
	check(done[0], "and takes him")
	eq(door.flights, 1, "it does not leave twice")
	s.queue_free()


## A disc that has gone out over him must not kill in the frame it comes out of the middle again.
func test_a_disc_comes_back_from_the_middle() -> void:
	var ring := _ride()
	var w := _thrower({"count": 1, "chain_delay": 0.1, "speed": 600.0, "ball_radius": 48.0, "stay_at": 258.0}, "Wheels")
	var s := await _stage([ring, w])
	for round in 2:
		hold_dir(1)
		await frames(2)
		hold_dir(0)
		await frames(20)
		eq(s.player.state, Player.State.ACTIVE, "it is on its way, round %d" % round)
		await frames(15)
		check(s.player.state != Player.State.ACTIVE, "now it is there")
		s.restart()
		await frames(2)
	s.queue_free()


func test_044_2_the_way_round_to_the_left_clears() -> void:
	var s: Stage = (load("res://scenes/stages/l044/s02.tscn") as PackedScene).instantiate()
	world.add_child(s)
	await frames(2)
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(PackedStringArray(LEFT.split("|")))
	check(r.ok, "the other way round: %s" % r.reason)
	s.queue_free()
