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
var _skip_reason := ""     ## Set by skip(): the runner reports SKIP, never PASS.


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


## Marks the running test as skipped (SKIP in the report, not counted as a pass). Checks already
## recorded still count: a failed check makes the test FAIL even if it then skips.
func skip(reason: String) -> void:
	_skip_reason = reason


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


## Phase 4.1 Level 001 scenes, frozen as fixtures when R3 replaced the production stages with the
## R2.1 redesign (2026-12-14): the death, restart, input and HUD suites test engine behaviour on a
## stable layout. Production stages are covered by suites 18, 19, 21, 22 and 27.
func stage_path(i: int) -> String:
	return "res://tests/fixtures/legacy_l001/s%02d.tscn" % i


## Levels already rebuilt by R3 on the R2.1 design (P-S2 physics, 1296×720 reference view, Sunset
## Mint). Grows Level by Level; the scope tests check both sides of the line.
const R3_LEVELS := [1, 2, 3, 4, 5]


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
	GameplayPolicy.reset_defaults()


func after_each() -> void:
	release_all()
	get_tree().paused = false
	for c in world.get_children():
		c.queue_free()
	await frames(2)


## ---- Level 001 routes (real input only) ---------------------------------------------------
## Plays the intended solution of Level 001 stage i (StageDef.solution, the approved batch 1
## design) with SolutionBot: real InputMap actions, as a thumb would. Returns when the player is
## entering the exit (or died / timed out); the caller checks Stage.cleared and the death count.

func route(i: int, p: Player) -> void:
	var n: Node = p.get_parent()
	while n and not (n is Stage):
		n = n.get_parent()
	var sd: StageDef = WorldRegistry.level_def(1).stages[i - 1]
	var bot := SolutionBot.new(get_tree(), n as Stage)
	await bot.run(sd.solution)
	hold_dir(0)


## Prototype Level 001 scenes (pre-4.1), kept as test fixtures for the trap behaviour suites.
func proto_path(i: int) -> String:
	return "res://tests/fixtures/proto_l001/s%02d.tscn" % i


## First World 01 level without content: the Coming Soon guard. Moves forward as batch levels
## land (Level 002 in Phase 3, Level 006 once Batch 1 is complete).
func guard_level() -> int:
	var n := 1
	while WorldRegistry.level_def(n) != null:
		n += 1
	return n


## Completes every level before `n` (5/5 stages each), so `n` is the newest unlocked level.
func complete_levels_before(n: int) -> void:
	for lv in range(1, n):
		for i in range(1, 6):
			SaveService.complete_stage(lv, i, 5)
