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
##   fly X Y       Batch 06 (reference L28, thrust rule): hold toward X until the feet cross X (the direction stays held after), the
##                 Jump button held or let go so that his feet come to height Y and stay there
##   alt Y         the same height rule until his feet reach Y; Left / Right stay as they are
##   hover X Y N   hang in the air near (X, Y) for N frames, letting go of Left / Right early enough to glide onto X
##   tick [N]      wait for the stage's Beat (Batch 06, reference L27): until its N-th tick of this life, or the next one; the
##                 held direction stays. A player hears the rhythm too, so a script does not count frames from the start
##                 tick +N (Level 030): the N-th tick since the clock got quicker (Beat.quick_with)
##   flag NAME     go on until that flag (Checkpoint node of a long stage, Level 030) is reached; the held direction stays
##   who NAME      Batch 10: from here on `to`, `grounded`, `hop`, `aim`, `stay`, `dir` mean that Nib (an EchoNib node); `who 0` = the first one again
##   see NAME X r|l  Batch 12: wait until that Walker comes past x going right / left (a player watches it, he does not count frames); the
##                 held direction stays
##   from NAME     only as the first line: start the life at that flag, as after a death there (routes of a later part)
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
var at := 0              ## Index of the command that is running.
var _dir := 0
const AIM_SLOP := 4.0
const AIM_MAX_FRAMES := 120

var _saw_pause := false   ## The last _frame() waited through a pause.
var _who: Player      ## The Nib the commands speak of (`who`); null = the stage's first.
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
			"alt":
				if c.args.size() != 1 or not String(c.args[0]).is_valid_float():
					errors.append("'alt' needs a height")
			"fly":
				if c.args.size() != 2 or not String(c.args[0]).is_valid_float() or not String(c.args[1]).is_valid_float():
					errors.append("'fly' needs a place and a height")
			"hover":
				if c.args.size() != 3 or not String(c.args[0]).is_valid_float() or not String(c.args[1]).is_valid_float() or not String(c.args[2]).is_valid_int():
					errors.append("'hover' needs a place, a height and a frame count")
			"hop", "grounded", "clear", "tick":
				if c.args.size() > 1 or (c.args.size() == 1 and not String(c.args[0]).is_valid_int()):
					errors.append("'%s' takes an optional frame count" % c.op)
			"see":
				if c.args.size() != 3 or not String(c.args[1]).is_valid_float() or not c.args[2] in ["r", "l"]:
					errors.append("'see' needs the name of a walker, a place and r or l")
			"flag", "from", "who":
				if c.args.size() != 1:
					errors.append("'%s' needs the name of a flag" % c.op)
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
	var p := _who if _who else stage.player
	if not _raw and p and p.reverse_x:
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
	_up = false
	_up_frames = THUMB
	_set_buttons(0)
	_press_jump(false)


## The thrust rule (Player.thrust_accel): Jump is held while Nib would come to rest below height y. A thumb is not a machine: once it
## has changed, it stays for THUMB frames at least, and the height is only good to FLY_SLOP pt.
const FLY_SLOP := 5.0
const THUMB := 4
var _up := false
var _up_frames := THUMB

func _hold_height(y: float) -> void:
	var p := stage.player
	var vy := p.velocity.y
	var rest := p.global_position.y + vy * absf(vy) / (2.0 * maxf(1.0, p.thrust_accel * p.rule_slow))
	var want := rest > y + (-FLY_SLOP if _up else FLY_SLOP)
	_up_frames += 1
	if want != _up and _up_frames >= THUMB:
		_up = want
		_up_frames = 0
	_press_jump(_up)


## Which way to hold so that Nib glides to rest at x (0 = let go).
func _glide_dir(x: float) -> int:
	var p := stage.player
	var run := (p.rule_run_speed if p.rule_run_speed > 0.0 else p.tuning.run_speed) * p.rule_slow
	var vx := p.velocity.x
	var rest := p.global_position.x + vx * absf(vx) / run * p.thrust_glide / 2.0
	var off := x - p.global_position.x
	if absf(off) <= AIM_SLOP:
		return 0
	var to := 1 if off > 0.0 else -1
	return 0 if vx * to > 0.0 and (rest - x) * to >= 0.0 else to      # let go in time; a glide a little too far is no reason to turn


func _let_go() -> void:
	_up = false
	_up_frames = THUMB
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
		at = i
		var ok := true
		if _up and not c.op in ["fly", "alt", "hover", "dir"]:
			_let_go()          # only the flying commands keep Jump held between them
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
			"see":
				var w := stage.get_node_or_null(String(c.args[0])) as Walker
				var wx := float(c.args[1])
				var wd := 1 if c.args[2] == "r" else -1
				ok = w != null and await _wait_until(func() -> bool: return w.way == wd and (w.at.x - wx) * wd >= 0.0, MAX_TO_FRAMES)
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
			"fly", "alt":
				var fy := float(c.args[-1])
				_raw = false
				var end := func() -> bool: return absf(p.global_position.y - fy) <= FLY_SLOP
				if c.op == "fly":
					var fx := float(c.args[0]) + float(offsets.get(i, 0.0))
					_dir = 1 if fx > p.global_position.x else -1
					var fd := _dir
					end = func() -> bool: return (p.global_position.x - fx) * fd >= 0.0
				ok = false
				for k in MAX_TO_FRAMES:
					if cleared or end.call():
						ok = true
						break
					if not _alive():
						break
					_hold_height(fy)
					await _frame()
			"hover":
				_raw = false
				for k in int(c.args[2]):
					if cleared or not _alive():
						break
					_dir = _glide_dir(float(c.args[0]))
					_hold_height(float(c.args[1]))
					await _frame()
				_dir = 0
				ok = _alive() or cleared
			"tick":
				var bt := _beat()
				var goal := int(c.args[0]) if c.args.size() > 0 else (bt.count + 1 if bt else 0)
				if bt and c.args.size() > 0 and String(c.args[0]).begins_with("+"):
					goal += bt.quick_from()
				ok = bt != null and await _wait_until(func() -> bool: return bt.count >= goal, MAX_TO_FRAMES)
			"flag":
				var flag := stage.get_node_or_null(NodePath(String(c.args[0]))) as Checkpoint
				ok = flag != null and await _wait_until(func() -> bool: return flag.reached, MAX_TO_FRAMES)
			"who":
				var echo := stage.get_node_or_null(NodePath(String(c.args[0]))) as EchoNib
				ok = echo != null or c.args[0] == "0"
				_who = echo.nib if echo else null
				p = _who if _who else stage.player
			"from":
				var home := stage.get_node_or_null(NodePath(String(c.args[0]))) as Checkpoint
				ok = home != null
				if home:
					stage.start_from(home)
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
