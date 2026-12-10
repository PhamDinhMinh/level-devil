class_name SolutionBot
extends RefCounted
## Plays a StageDef.solution script with REAL input actions (Input.action_press), exactly like a
## thumb on the touch buttons — no teleports, no state pokes (docs/GAMEPLAY_VALIDATION_GUIDE.md).
## One command per line, `#` comments allowed. The held direction persists between commands.
##
##   to X          hold toward X until the player's feet cross X (direction stays held after)
##   dir r|l|0     set the held direction
##   wait N        let N physics frames pass
##   jump N        hold jump for N frames (variable jump: 30 = full, 4 = small hop)
##   hop [N]       jump N (default 30) then wait until grounded
##   grounded [M]  wait until standing (max M frames, default 240)
##   launched      wait until the player is launched upward fast (spring), max 90 frames
##   clear [M]     wait until the stage reports cleared (max M frames, default 300)
##
## run() returns {ok, cleared, died, frames, failed_at, reason}. The run stops at the first
## death or timeout. offsets shifts the X of `to` commands: {line_index: dx} (timing windows).

const MAX_TO_FRAMES := 900

var tree: SceneTree
var stage: Stage
var cleared := false
var deaths := 0
var _dir := 0


func _init(t: SceneTree, s: Stage) -> void:
	tree = t
	stage = s
	stage.cleared.connect(func(_s: Stage) -> void: cleared = true)
	stage.player_died.connect(func(_s: Stage, _c: StringName) -> void: deaths += 1)


static func parse(lines: PackedStringArray) -> Array:
	var out: Array = []
	for raw in lines:
		var line := raw.get_slice("#", 0).strip_edges()
		if line == "":
			continue
		var parts := line.split(" ", false)
		out.append({"op": parts[0], "args": parts.slice(1)})
	return out


static func check_syntax(lines: PackedStringArray) -> PackedStringArray:
	var errors := PackedStringArray()
	for c in parse(lines):
		match c.op:
			"to", "wait", "jump":
				if c.args.size() != 1 or not String(c.args[0]).is_valid_float():
					errors.append("'%s' needs one number" % c.op)
			"dir":
				if c.args.size() != 1 or not c.args[0] in ["r", "l", "0"]:
					errors.append("'dir' needs r, l or 0")
			"hop", "grounded", "clear":
				if c.args.size() > 1 or (c.args.size() == 1 and not String(c.args[0]).is_valid_int()):
					errors.append("'%s' takes an optional frame count" % c.op)
			"launched":
				pass
			_:
				errors.append("unknown command '%s'" % c.op)
	return errors


func _frame() -> void:
	_apply_dir()
	await tree.physics_frame


func _apply_dir() -> void:
	if _dir > 0:
		Input.action_release("move_left")
		Input.action_press("move_right")
	elif _dir < 0:
		Input.action_release("move_right")
		Input.action_press("move_left")
	else:
		Input.action_release("move_left")
		Input.action_release("move_right")


## Death is reported by Stage.player_died the moment it happens; an inactive player that has not
## died is entering the door (clear sequence), which is not a failure.
func _alive() -> bool:
	return deaths == 0


func _wait_until(cond: Callable, max_frames: int) -> bool:
	for i in max_frames:
		if cleared or cond.call():
			return true
		if not _alive():
			return false
		await _frame()
	return cleared or cond.call()


func release_all() -> void:
	_dir = 0
	for a in ["move_left", "move_right", "jump"]:
		Input.action_release(a)


func run(lines: PackedStringArray, offsets: Dictionary = {}) -> Dictionary:
	var f0 := Engine.get_physics_frames()
	var cmds := parse(lines)
	var p := stage.player
	var result := {"ok": false, "cleared": false, "died": false, "frames": 0, "failed_at": -1, "reason": ""}
	for i in cmds.size():
		var c: Dictionary = cmds[i]
		var ok := true
		match c.op:
			"to":
				var x := float(c.args[0]) + float(offsets.get(i, 0.0))
				_dir = 1 if x > p.global_position.x else -1
				var d := _dir
				ok = await _wait_until(func() -> bool: return (p.global_position.x - x) * d >= 0.0, MAX_TO_FRAMES)
			"dir":
				_dir = {"r": 1, "l": -1, "0": 0}[c.args[0]]
				_apply_dir()
			"wait":
				for k in int(c.args[0]):
					await _frame()
				ok = _alive() or cleared
			"jump":
				for k in int(c.args[0]):
					Input.action_press("jump")
					await _frame()
				Input.action_release("jump")
				ok = _alive() or cleared
			"hop":
				var h := int(c.args[0]) if c.args.size() > 0 else 30
				for k in h:
					Input.action_press("jump")
					await _frame()
				Input.action_release("jump")
				await _frame()
				ok = await _wait_until(func() -> bool: return p.is_on_floor(), 240)
			"grounded":
				await _frame()
				ok = await _wait_until(func() -> bool: return p.is_on_floor(), int(c.args[0]) if c.args.size() > 0 else 240)
			"launched":
				ok = await _wait_until(func() -> bool: return p.velocity.y < -500.0, 90)
			"clear":
				ok = await _wait_until(func() -> bool: return cleared, int(c.args[0]) if c.args.size() > 0 else 300)
		if cleared:
			break
		if not ok:
			result.failed_at = i
			result.reason = "died" if deaths > 0 else "timeout on '%s'" % " ".join([c.op] + Array(c.args))
			break
	# A route normally ends walking into the door: give the door sequence time to report.
	if result.failed_at < 0 and not cleared:
		await _wait_until(func() -> bool: return cleared, 120)
	release_all()
	result.cleared = cleared
	result.died = deaths > 0
	result.ok = cleared and deaths == 0
	result.frames = Engine.get_physics_frames() - f0
	if not result.ok and result.reason == "":
		result.reason = "died" if deaths > 0 else "script ended without clearing"
	return result


## Naive player: hold toward the exit (and nothing else) for up to max_frames.
func run_naive(exit_x: float, max_frames := 900) -> Dictionary:
	var p := stage.player
	_dir = 1 if exit_x > p.global_position.x else -1
	await _wait_until(func() -> bool: return cleared, max_frames)
	release_all()
	return {"died": deaths > 0, "cleared": cleared}
