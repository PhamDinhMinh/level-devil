extends TestSuite
## Batch 14, 044·3 (reference L44 S3): the field of cogs round the ship (traps/cog_field.gd), and the ways through the stage.

const ShipRide := preload("res://traps/ship_ride.gd")
const CogField := preload("res://traps/cog_field.gd")
const SCENE := "res://scenes/stages/l044/s03.tscn"
## The two other ways that are meant (the first is the stage's solution): never over an edge; after the door over the right edge.
const WAYS := {
	"never over an edge": ["ship 521 537 30 110", "ship 288 261 30 110", "ship 940 317 30 240", "ship 453 395 30 110", "clear 300"],
	"over the edge after the door": ["ship 560 540 30 110", "ship 1608 417 30 190", "ship 955 449 30 240", "ship 936 520 30 190", "clear 300"],
}

var ship: ShipRide
var fld: CogField


func _stage() -> Stage:
	var s: Stage = load(SCENE).instantiate()
	world.add_child(s)
	await frames(3)
	ship = s.get_node("Ship")
	fld = s.get_node("Field")
	return s


func _tap_jump() -> void:
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")


func test_nothing_moves_before_him_and_the_nearest_cog_hears() -> void:
	var s := await _stage()
	await frames(120)
	eq(fld.items[2].p, Vector2(960, 520), "all wait for his first button")
	check(not (s.get_node("Exit") as ExitDoor).visible, "no door")
	hold_dir(1)
	await frames(2)
	hold_dir(0)
	await frames(10)
	near((fld.items[2].v as Vector2).angle(), Vector2(-62, -44).angle(), 0.01, "a turn: they drift, nobody comes")
	fld.items[3].p = Vector2(500, 500)
	var was: Vector2 = fld.items[1].v
	await _tap_jump()
	var to: Vector2 = ship.middle() - fld.items[3].p
	near((fld.items[3].v as Vector2).angle_to(to), 0.0, 0.05, "a push: the nearest one comes")
	eq(fld.items[1].v, was, "the others do not")
	s.queue_free()


func test_silence_brings_one_too() -> void:
	var s := await _stage()
	hold_dir(1)
	await frames(2)
	hold_dir(0)
	fld.items[2].v = Vector2(0, 5)
	fld.items[3].p = Vector2(400, 400)
	fld.items[3].v = Vector2(0, 1)
	await frames(185)
	near((fld.items[3].v as Vector2).angle_to(ship.middle() - fld.items[3].p), 0.0, 0.05, "after three seconds it comes to look")
	s.queue_free()


func test_the_big_one_breaks_and_the_door_runs_and_dashes() -> void:
	var s := await _stage()
	var door := s.get_node("Exit") as ExitDoor
	hold_dir(1)
	await frames(2)
	hold_dir(0)
	fld.clock = 4.0
	fld.items[0].p = Vector2(800, 300)
	fld.items[1].p = Vector2(860, 300)
	for i in [2, 3]:
		fld.items[i].on = false
	await frames(3)
	check(fld.broken and not fld.items[0].on and not fld.items[1].on, "both are gone")
	check(fld.items[4].on and fld.items[5].on and door.visible, "two pieces and the door")
	await frames(30)
	check(door.enabled and fld.door_at.x > 900.0, "it shot away from him")
	for i in [4, 5]:
		fld.items[i].on = false
		fld._place(fld.items[i])
	s.player.global_position = Vector2(850, fld.door_at.y + 18.0)
	var x := fld.door_at.x
	await frames(30)
	check(fld.door_at.x > x + 20.0, "it runs from him")
	s.player.global_position = Vector2(fld.door_at.x - 60.0, fld.door_at.y + 18.0)
	await frames(2)
	eq(fld.hops, 1, "he is on it: it dashes")
	check(not door.enabled, "nobody gets in meanwhile")
	await frames(30)
	check(fld.door_at.x < 400.0 and door.enabled, "in again on the other side")
	s.player.global_position = Vector2(fld.door_at.x, fld.door_at.y + 18.0)
	await frames(3)
	eq(s.player.state, Player.State.DOOR, "the second time it takes him")
	s.queue_free()


func test_an_edge_closes_behind_him() -> void:
	var s := await _stage()
	for i in fld.items.size():
		fld.items[i].on = false
		fld._place(fld.items[i])
	var dead := [0]
	s.player_died.connect(func(_s: Stage, _c: StringName) -> void: dead[0] += 1)
	hold_dir(1)
	await frames(2)
	hold_dir(0)
	s.player.global_position.x = 1050.0
	ship.speed = Vector2(200, 0)
	await frames(8)
	eq(ship.laps, 1, "through")
	eq((s.get_node("TeethLeft") as TrapBase).trigger_count, 0, "not while he is in it")
	await frames(30)
	for n in ["TeethLeft", "TeethRight"]:
		eq((s.get_node(n) as TrapBase).trigger_count, 1, "%s are out" % n)
	eq((s.get_node("TeethTop") as TrapBase).trigger_count, 0, "the other two edges are still open")
	eq(dead[0], 0, "alive")
	ship.speed = Vector2(-300, 0)
	await frames(30)
	eq(dead[0], 1, "the second time it kills")
	s.queue_free()


func test_the_other_ways_clear_too() -> void:
	for way: String in WAYS:
		var s := await _stage()
		var r: Dictionary = await SolutionBot.new(get_tree(), s).run(PackedStringArray(WAYS[way]))
		check(r.ok, "%s: %s" % [way, r.reason])
		eq((s.get_node("TeethLeft") as TrapBase).trigger_count, 0 if way.begins_with("never") else 1, "its edges")
		s.queue_free()
		await frames(2)


func test_nobody_waits_it_out() -> void:
	for x: int in [290, 460, 620]:
		for y: int in [150, 250, 344, 440, 540]:
			await _dies(["hang %d %d 1500" % [x, y]])


func test_nobody_waits_it_out_on_the_right() -> void:
	for x: int in [840, 1010]:
		for y: int in [150, 250, 344, 440, 540]:
			await _dies(["hang %d %d 1500" % [x, y]])


func test_nobody_just_holds_the_buttons() -> void:
	for go: Array in [["press r", "wait 1500"], ["press l", "wait 1500"], ["jump 500"], ["press r", "jump 500"], ["press l", "jump 500"]]:
		await _dies(go)


func _dies(go: Array) -> void:
	var s := await _stage()
	var r: Dictionary = await SolutionBot.new(get_tree(), s).run(PackedStringArray(go))
	check(r.died and not r.cleared, "%s: he dies" % " | ".join(go))
	s.queue_free()
	await frames(2)
