class_name TestSuite
extends Node
## Base class for test suites. Each `test_*` method may be a coroutine.
## The bot only drives the game through InputMap actions (Input.action_press / release),
## exactly like keyboard, gamepad and touch do — no teleports, no state pokes in route tests.
## Coroutines resume on SceneTree.physics_frame, i.e. before nodes run _physics_process
## in that same step, so a press is visible to the player in that frame.

const FPS := 60.0

var runner: Node
var world: Node
var _checks: Array = []
var _metrics: Dictionary = {}


## ---- assertions -------------------------------------------------------------------------

func check(cond: bool, what: String, detail: Variant = "") -> bool:
	_checks.append({"ok": cond, "what": what, "detail": str(detail)})
	if not cond:
		printerr("    ✗ %s  %s" % [what, str(detail)])
	return cond


func eq(a: Variant, b: Variant, what: String) -> bool:
	return check(a == b, what, "got %s, expected %s" % [str(a), str(b)])


func near(a: float, b: float, tol: float, what: String) -> bool:
	return check(absf(a - b) <= tol, what, "got %.3f, expected %.3f ± %.3f" % [a, b, tol])


func metric(key: String, value: Variant) -> void:
	_metrics[key] = value


## ---- time -------------------------------------------------------------------------------

func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func seconds(s: float) -> void:
	await frames(int(ceil(s * FPS)))


## Waits until cond() is true (checked every physics frame). Returns frames waited, or -1 on timeout.
func until(cond: Callable, max_frames: int = 600) -> int:
	for i in max_frames:
		if cond.call():
			return i
		await get_tree().physics_frame
	return -1 if not cond.call() else max_frames


## ---- input bot ---------------------------------------------------------------------------

func press(action: String) -> void:
	Input.action_press(action)


func release(action: String) -> void:
	Input.action_release(action)


func release_all() -> void:
	for a in ["move_left", "move_right", "jump", "pause", "restart"]:
		Input.action_release(a)


func hold_dir(dir: int) -> void:
	if dir > 0:
		release("move_left")
		press("move_right")
	elif dir < 0:
		release("move_right")
		press("move_left")
	else:
		release("move_left")
		release("move_right")


## Presses jump for `hold` frames, then releases (variable jump height via real input).
func jump(hold: int = 30) -> void:
	for i in hold:
		press("jump")   # re-asserted every frame: focus changes release all actions (by design)
		await frames(1)
	release("jump")


## Holds a direction until the player's x crosses `x`. Returns false on timeout/death.
func run_to(p: Player, x: float, max_frames: int = 900) -> bool:
	var dir := 1 if x > p.global_position.x else -1
	var ok := await until(func() -> bool:
		hold_dir(dir)   # re-asserted every frame, like a thumb kept on the button
		return not p.is_active() or (p.global_position.x - x) * dir >= 0.0, max_frames) >= 0
	return ok and p.is_active()


func wait_grounded(p: Player, max_frames: int = 240) -> bool:
	await frames(1)
	return await until(func() -> bool: return not p.is_active() or p.is_on_floor(), max_frames) >= 0 and p.is_active()


## Sends a real InputEvent through the viewport (for _unhandled_input / UI paths).
func send_action(action: String, pressed: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	Input.parse_input_event(e)


## Touch events are pushed into the viewport in viewport (canvas) coordinates — the same entry
## point the window uses after applying its stretch transform. (Headless has no real window, so
## Input.parse_input_event would never route screen touches.)
func touch(index: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = pressed
	get_viewport().push_input(e, true)


func drag(index: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	get_viewport().push_input(e, true)


## ---- fixtures ----------------------------------------------------------------------------

func add_stage(path: String) -> Stage:
	var s: Stage = (load(path) as PackedScene).instantiate()
	world.add_child(s)
	await frames(2)
	return s


func stage_path(i: int) -> String:
	return "res://scenes/stages/l001/s%02d.tscn" % i


## Programmatic stage made of solid rects (physics measurements).
func flat_stage(solids: Array[Rect2], spawn := Vector2(63, 288), kill := 2000.0) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = kill
	var t := RectTerrain.new()
	t.solids = solids
	s.add_child(t)
	world.add_child(s)
	await frames(2)
	return s


func add_runner(level: int, stage_i: int = 0) -> LevelRunner:
	Game.pending_level = level
	Game.pending_stage = stage_i
	var r: LevelRunner = (load("res://scenes/level/level_runner.tscn") as PackedScene).instantiate()
	world.add_child(r)
	await frames(2)
	return r


func before_each() -> void:
	release_all()
	Game.release_all_inputs()
	get_tree().paused = false
	for k in Settings.DEFAULTS:
		if not k.begins_with("language/"):
			Settings.set_value(k, Settings.DEFAULTS[k], false)
	Settings.set_value("language/use_device", false, false)
	Settings.set_value("language/locale", "en", false)
	SaveService.reset_progress()
	SaveService.write_count = 0


func after_each() -> void:
	release_all()
	get_tree().paused = false
	for c in world.get_children():
		c.queue_free()
	await frames(2)


## ---- Level 001 routes (real input only) ---------------------------------------------------
## Each returns when the player is entering the exit (or died / timed out). The caller checks
## Stage.cleared and the death count. Geometry: docs/LEVEL_001_DESIGN.md.

func route(i: int, p: Player) -> void:
	match i:
		1: await _route_1(p)
		2: await _route_2(p)
		3: await _route_3(p)
		4: await _route_4(p)
		5: await _route_5(p)
	hold_dir(0)


func _hop(p: Player, hold: int = 30) -> bool:
	await jump(hold)
	return await wait_grounded(p)


## S01: jump the 72-pt pit, clear the 24-pt step, jump over the nervous tile, walk into the door.
func _route_1(p: Player) -> void:
	if not await run_to(p, 270): return
	if not await _hop(p): return
	if not await run_to(p, 525): return
	if not await _hop(p): return
	if not await run_to(p, 680): return
	if not await _hop(p): return
	await run_to(p, 795)


## S02: hop onto the one-way platform before the collapse band, then jump to the far floor.
func _route_2(p: Player) -> void:
	if not await run_to(p, 210): return
	if not await _hop(p): return
	if not await run_to(p, 350): return
	if not await _hop(p): return
	await run_to(p, 795)


## S03: jump the visible spikes onto the one-way platform (over the hidden spikes), drop past them.
func _route_3(p: Player) -> void:
	if not await run_to(p, 277): return
	if not await _hop(p): return
	if not await run_to(p, 520): return
	if not await wait_grounded(p): return
	await run_to(p, 795)


## S04: chase the moving door: floor → step (door hops to the top-left ledge) → P1 → P2 → ledge.
func _route_4(p: Player) -> void:
	if not await run_to(p, 680): return
	if not await _hop(p): return
	hold_dir(0)
	await frames(30)
	if not await run_to(p, 500): return
	if not await _hop(p): return
	if not await run_to(p, 368): return
	if not await _hop(p): return
	if not await run_to(p, 225): return
	if not await _hop(p): return
	await run_to(p, 69)


## S05: jump the pit, hop onto the spring, ride it to the high ledge, walk to the real door.
func _route_5(p: Player) -> void:
	if not await run_to(p, 420): return
	if not await _hop(p): return
	if not await run_to(p, 588): return
	hold_dir(0)
	await frames(12)
	press("jump")
	hold_dir(1)
	await frames(10)
	hold_dir(0)
	release("jump")
	if await until(func() -> bool: return p.velocity.y < -500.0 or not p.is_active(), 90) < 0: return
	hold_dir(1)
	if not await wait_grounded(p, 180): return
	await run_to(p, 795)
