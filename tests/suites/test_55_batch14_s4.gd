extends TestSuite
## Batch 14, Level 044 stage 4 (docs/research/batch14_l44_measured.md): the cannon that follows him (traps/tracking_gun.gd), and the second way
## through the stage. The first way is the stage's solution (suite 19).

const ShipRide := preload("res://traps/ship_ride.gd")
const TrackingGun := preload("res://traps/tracking_gun.gd")
const ROOM: Array[Rect2] = [Rect2(0, 0, 1296, 48), Rect2(0, 576, 1296, 144)]
const UP := "wait 30|ship 1060 330 40 120|"
const SHELF := "ship 1060 220 30 100|hang 1180 215 80|turn 0|wait 25|ship 1050 210 30 110|"
const HIGH := "hang 1012 286 70|ship 1030 140 40 100|ship 780 120 40|"
const LOW := "ship 1020 130 20 100|hang 1050 230 60|ship 980 286 30|ship 780 285 40 110|"
const PRESS := "hang 570 250 90|hang 570 440 150|hang 680 470 80|wait 80|"
const OUT := "hang 560 440 50|ship 545 320 40 130|hang 450 250 60|hang 392 226 70|ship 330 120 30 120|"
const HATCH := "hang 170 120 60|ship 168 260 30 80|hang 220 440 100|hang 250 470 60|wait 100"
const GATE := "hang 570 270 90|ship 570 390 24 90|ship 540 450 30 90|ship 330 455 40|ship 265 470 30 90|ship 200 480 14 70|hang 252 480 120|wait 100"


func _fly_stage() -> Array:
	var g := TrackingGun.new()
	g.name = "Gun"
	g.zone = Rect2(48, 48, 900, 300)
	g.heights = Vector2(74, 300)
	var ship := ShipRide.new()
	ship.name = "Ship"
	var s := Stage.new()
	s.spawn_point = Vector2(640, 218)
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.solids = ROOM
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	s.add_child(ship)
	s.add_child(g)
	world.add_child(s)
	await frames(3)
	return [s, ship, g]


func test_the_cannon_follows_and_fires_where_he_will_be() -> void:
	var a := await _fly_stage()
	var s: Stage = a[0]
	var g: TrackingGun = a[2]
	near(g.y, 120.0, 8.0, "it starts where it rests")
	await frames(75)
	near(g.y, 200.0, 2.0, "and slides to his height")
	eq(g.shots, 1, "one shot once it has been there for a moment")
	await frames(30)
	eq(g.bullets.size(), 1, "the bullet is on its way")
	await frames(200)
	check(s.player.global_position.x == s.start_point().x and g.shots <= 2, "it has hit him, and a new life starts with nothing in the air: %d" % g.shots)
	near(g.mark(Vector2(640, 200), Vector2(0, -40)), 200.0 - 40.0 * (640.0 - 96.0) / 200.0 if 200.0 - 40.0 * 2.72 > 120.0 else 120.0, 1.0, "it aims ahead of a climbing ship (2 s at most)")


func test_the_cannon_leaves_the_near_and_the_hidden_alone() -> void:
	var a := await _fly_stage()
	var s: Stage = a[0]
	var g: TrackingGun = a[2]
	s.player.global_position = Vector2(300, 218)
	await frames(200)
	eq(g.shots, 0, "nobody nearer than min_range")
	s.player.global_position = Vector2(640, 440)
	await frames(200)
	eq(g.shots, 0, "nobody outside its zone")


func _route(line: String) -> Dictionary:
	var sd: StageDef = WorldRegistry.level_def(44).stages[3]
	var s: Stage = (load(sd.scene) as PackedScene).instantiate()
	world.add_child(s)
	await frames(2)
	var b := SolutionBot.new(get_tree(), s)
	var r: Dictionary = await b.run(line.split("|"))
	r["deaths"] = b.deaths
	s.queue_free()
	await frames(2)
	return r


func _clears(what: String, line: String) -> void:
	var r := await _route(line)
	check(r.cleared and r.deaths == 0, "%s clears" % what, str(r))


func test_high_switch_gate_high_pass() -> void:
	await _clears("high switch, gate, high pass", UP + SHELF + HIGH + GATE)


func test_high_switch_gate_low_pass() -> void:
	await _clears("high switch, gate, low pass", UP + SHELF + LOW + GATE)


func test_low_switch_hatch_low_pass() -> void:
	await _clears("low switch, hatch, low pass", UP + LOW + PRESS + OUT + HATCH)


func test_too_late_at_the_gate_is_no_dead_end() -> void:
	await _clears("high switch first, then the low one and the hatch", UP + SHELF + HIGH + PRESS + OUT + HATCH)
