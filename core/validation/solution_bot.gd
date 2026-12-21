class_name SolutionBot
extends RefCounted
## Plays a StageDef.solution script with REAL input actions (Input.action_press), exactly like a
## thumb on the touch buttons — no teleports, no state pokes (docs/GAMEPLAY_VALIDATION_GUIDE.md).
## One command per line, `#` comments allowed. The held direction persists between commands.
##
##   to X          hold toward X until the player's feet cross X (direction stays held after)
##   dir r|l|0     set the held MOVEMENT direction
##   press r|l|0   hold a literal BUTTON regardless of control rules (wrong-move probes)
##   wait N        let N physics frames pass
##   jump N        hold jump for N frames (variable jump: 30 = full, 4 = small hop)
##   hop [N]       jump N (default 30) then wait until grounded
##   grounded [M]  wait until standing (max M frames, default 240)
##   launched      wait until the player is launched upward fast (spring), max 90 frames
##   aim X         in the air, steer toward X (hold toward it, let go within AIM_SLOP pt) until the
##                 next spring launch or a landing, max 120 frames: a player steering onto a spring
##                 they can see (007·5 shifting row), so a script survives a different take-off
##   stay X N      keep near X for N frames: walk back to it whenever more than AIM_SLOP pt off (a player holding
##                 his place on a piece that turns under him, 020·3); then the direction is let go
##   tick [N]      wait for the stage's Beat (Batch 06, reference L27): until its N-th tick of this life, or the next one; the
##                 held direction stays. A player hears the rhythm too, so a script does not count frames from the start
##   clear [M]     wait until the stage reports cleared (max M frames, default 300)
##
## `to` and `dir` describe where Nib should move. Under a ControlRule that reverses X (L005) the
## bot presses the opposite button, frame by frame, like a player reading the on-screen cue and
## the drawn rule lines. `press` holds the button itself and ignores the rule.
##
## run() returns {ok, cleared, died, frames, failed_at, reason}. The run stops at the first
## death or timeout. offsets shifts the X of `to` commands: {line_index: dx} (timing windows).

const MAX_TO_FRAMES := 900

var tree: SceneTree
var stage: Stage
var cleared := false
var deaths := 0
var _dir := 0
const AIM_SLOP := 4.0
const AIM_MAX_FRAMES := 120

var _saw_pause := false   ## The last _frame() waited through a pause.
var _raw := false     ## true after `press`: _dir is a button, not a movement direction.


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
			"to", "wait", "jump", "aim":
				if c.args.size() != 1 or not String(c.args[0]).is_valid_float():
					errors.append("'%s' needs one number" % c.op)
			"stay":
				if c.args.size() != 2 or not String(c.args[0]).is_valid_float() or not String(c.args[1]).is_valid_int():
					errors.append("'stay' needs a place and a frame count")
			"dir", "press":
				if c.args.size() != 1 or not c.args[0] in ["r", "l", "0"]:
					errors.append("'%s' needs r, l or 0" % c.op)
			"hop", "grounded", "clear", "tick":
				if c.args.size() > 1 or (c.args.size() == 1 and not String(c.args[0]).is_valid_int()):
					errors.append("'%s' takes an optional frame count" % c.op)
			"launched":
				pass
			_:
				errors.append("unknown command '%s'" % c.op)
	return errors


## A jump press made while the tree is paused is lost (just-pressed lasts one frame), and a
## player cannot press jump behind the pause menu anyway: wait for the game to resume first.
func _unpaused() -> void:
	while tree.paused:
		await tree.physics_frame


## One GAME frame: frames while the tree is paused do not count (a player's timing pauses too).
func _frame() -> void:
	_apply_dir()
	await tree.physics_frame
	_saw_pause = tree.paused
	while tree.paused:
		await tree.physics_frame


func _apply_dir() -> void:
	var b := _dir
	if not _raw and stage.player and stage.player.reverse_x:
		b = -b
	_set_buttons(b)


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
	_raw = false
	_set_buttons(0)
	_press_jump(false)


## The input backend: which movement button is held (-1 left, 0 none, +1 right) and the jump
## button. Actions by default; tests override these to drive the real on-screen touch controls.
func _set_buttons(b: int) -> void:
	if b > 0:
		Input.action_release("move_left")
		Input.action_press("move_right")
	elif b < 0:
		Input.action_release("move_right")
		Input.action_press("move_left")
	else:
		Input.action_release("move_left")
		Input.action_release("move_right")


func _press_jump(on: bool) -> void:
	if on:
		Input.action_press("jump")
	else:
		Input.action_release("jump")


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
				_raw = false
				_dir = 1 if x > p.global_position.x else -1
				var d := _dir
				ok = await _wait_until(func() -> bool: return (p.global_position.x - x) * d >= 0.0, MAX_TO_FRAMES)
			"dir", "press":
				_raw = c.op == "press"
				_dir = {"r": 1, "l": -1, "0": 0}[c.args[0]]
				_apply_dir()
			"wait":
				for k in int(c.args[0]):
					await _frame()
				ok = _alive() or cleared
			"jump":
				await _unpaused()
				for k in int(c.args[0]):
					_press_jump(true)
					await _frame()
				_press_jump(false)
				ok = _alive() or cleared
			"hop":
				await _unpaused()
				var h := int(c.args[0]) if c.args.size() > 0 else 30
				for k in h:
					_press_jump(true)
					await _frame()
					# A pause between the press and Nib's physics swallows it: tap again, like a player.
					if _saw_pause and k < 3 and p.is_on_floor() and p.velocity.y >= 0.0:
						_press_jump(false)
						await _frame()
				_press_jump(false)
				await _frame()
				ok = await _wait_until(func() -> bool: return p.is_on_floor(), 240)
			"grounded":
				await _frame()
				ok = await _wait_until(func() -> bool: return p.is_on_floor(), int(c.args[0]) if c.args.size() > 0 else 240)
			"launched":
				ok = await _wait_until(func() -> bool: return p.velocity.y < -500.0, 90)
			"aim":
				var ax := float(c.args[0]) + float(offsets.get(i, 0.0))
				_raw = false
				var rising := p.velocity.y < -500.0      # still in the launch that started this aim
				var done := false
				var grounded_frames := 0
				for k in AIM_MAX_FRAMES:
					if cleared or not _alive():
						break
					grounded_frames = grounded_frames + 1 if p.is_on_floor() else 0
					if (not rising and p.velocity.y < -500.0) or grounded_frames >= 3:
						done = true
						break
					if p.velocity.y >= -500.0:
						rising = false
					var dx := ax - p.global_position.x
					_dir = 0 if absf(dx) <= AIM_SLOP else (1 if dx > 0.0 else -1)
					await _frame()
				ok = done or cleared
			"stay":
				var sx := float(c.args[0])
				_raw = false
				for k in int(c.args[1]):
					if cleared or not _alive():
						break
					var off := sx - p.global_position.x
					_dir = 0 if absf(off) <= AIM_SLOP else (1 if off > 0.0 else -1)
					await _frame()
				_dir = 0
				ok = _alive() or cleared
			"tick":
				var bt := _beat()
				var goal := int(c.args[0]) if c.args.size() > 0 else (bt.count + 1 if bt else 0)
				ok = bt != null and await _wait_until(func() -> bool: return bt.count >= goal, MAX_TO_FRAMES)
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


## The stage's clock (null = none).
func _beat() -> Beat:
	for t in stage.traps():
		if t is Beat:
			return t
	return null


## Naive player: hold toward the exit (and nothing else) for up to max_frames.
func run_naive(exit_x: float, max_frames := 900) -> Dictionary:
	var p := stage.player
	_raw = true      # a naive player holds the button toward the exit and ignores control rules
	_dir = 1 if exit_x > p.global_position.x else -1
	await _wait_until(func() -> bool: return cleared, max_frames)
	release_all()
	return {"died": deaths > 0, "cleared": cleared}
