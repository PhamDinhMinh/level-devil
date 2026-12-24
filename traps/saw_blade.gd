class_name SawBlade
extends TrapBase
## Saw blade (Batch 03 engine component; reference L11, docs/research/batch03_l11_measured.md). A spinning
## disc whose kill shape is the disc (a circle, radius − hazard_inset; side and bottom contact kill by
## default). Positions are trap-local = stage coords and always the disc CENTRE: a "half disc" on a floor
## or wall is a disc whose centre sits on the surface, drawn behind the terrain (behind_terrain / "z").
##
## Base behaviour (from the start of every life, until the trap fires):
##   patrol_a / patrol_b   the two ends of a straight patrol (both zero = no patrol: the saw rests at
##                         `center`). It starts at `center` moving toward b (patrol_dir +1) or a (−1), at
##                         patrol_speed, turns at once or after patrol_pause. Every reset puts it back at
##                         `center` with patrol_dir (L11: all saws restart on respawn).
##   regrow_from > 0       after each (re)start the radius starts here and grows to `radius` in regrow_time,
##                         whatever Nib does (L11 S3 R2).
##   regrow_first          (default true) the regrow also runs in the first life of the stage visit. false: the
##                         first life starts at full `radius` and only a stage reset (death / Restart) starts the
##                         regrow (L11 S3 R1 / R2: idle at r 83 on entry, r 23 → 83 after every respawn).
##   start_hidden          fully hidden (invisible, harmless, not standable) until a step acts (VTC).
##   start_on_control      (default off) the patrol and the regrow wait at their start until Nib has control
##                         (active with input on), so every life starts them at the same moment relative to Nib:
##                         after a death the respawn takes ≈ 11 f, which otherwise shifts the patrol phase.
## Firing stops the base patrol where the saw is and runs `steps` in order (once per life; then AFTER).
## Step keys (all optional):
##   "hold": int      wait until hold zone N (hold_triggers[N], hold_require) has been entered
##   "wait": float    pause, the saw still
##   "to": Vector2    straight move of the centre to this point, at "speed" (pt/s) or in "time" s
##                    (time 0 = snap). Rush-and-park, a wall swap (time 0.1), a climb, a bounce leg.
##   "by": Vector2    Batch 06 (reference L26 S3): like "to", but this far from where the saw is when the step starts
##   "roll": ±1       roll along x at "speed" until "until_x" (then the step ends). "fall" (default true):
##                    with nothing solid at "probe" pt under the centre (default 2 = a half disc on its
##                    surface) it falls with "gravity" (default 1800 pt/s²) and is removed below despawn_y.
##                    A roll with neither until_x nor a radius change ends only when the saw is removed.
##                    Phase 4.3 (reference L15): "roll": 0 rolls TOWARD Nib (his side when the step starts);
##                    "wrap_x": [x0, x1] makes the roll a conveyor: past x1 it comes back in at x0 (and the
##                    other way), so the roll never ends (L15 S4 belt; no removal at the room's sides).
##   "radius": float  resize to this in "radius_time" s (default: "time", else 0.3), in parallel with the
##                    move; radius ≤ 0.5 at the end removes the saw (a shrink to nothing)
##   "rise": float    pop-up: the disc rises from one diameter below its place (behind the terrain) in
##                    this many s, then is drawn in front (L11: ≤ 0.07 s, then it stays)
##   "z": 0 | 1       behind / in front of the terrain from this step on
##   "show": false    the step acts without showing a hidden saw (default: acting shows it)
##   "hide": true     removed (hidden, harmless) at the end of the step
##   "duck": float    (with a "to" or "roll") the saw sinks under a jumper: once an AIRBORNE Nib's centre x is
##                    over the disc (|dx| ≤ its radius) with his feet above its top, it shrinks to this radius in
##                    "duck_time" s (default 0.05) and stays so for the rest of the move; when the move ends it
##                    re-emerges to its radius in duck_time before the next step (L11 S2: the chaser sinks to a
##                    23 × 11 bump under an airborne Nib, then re-emerges at its park point)
##   "duck_stop": float  (with "duck", default none) once ducked, the move goes on this many s more and then
##                    ends where the saw is (it re-emerges there): the step stops short of its "to" / until_x
##                    (L11 S2 phone check 2026-12-17: the chaser stops ≈ 0.2 s after it sank under Nib)
## Every step emits step_started(saw, i) when its action starts, so another trap can chain to one step
## (fire_with = this saw, fire_signal = "step_started", fire_count = i + 1).
## Triggers (besides trigger_rect + zone_require / zone_dir, fire_with + chain_delay (e.g. after a
## FirstInput = "Nib first moves + delay"), armed_by, trigger_delay):
##   jump_over        while the saw moves, its leading edge reaches the centre x of an AIRBORNE Nib whose
##                    feet are above the disc top (at most jump_over_height above). jump_over_dir: 0 any,
##                    +1 / −1 only while the saw moves right / left. The saw stops on that frame (L11 S1).
##   turn_end ±1      a decision at a patrol turn: when the patrol turns at end b (+1) or a (−1) and Nib's
##                    centre x is beyond turn_x (turn_side +1: ≥, −1: ≤), the trap fires (the saw stays at
##                    the turn); otherwise it keeps patrolling (L11 S2, a hypothesis in the research).
##   turn_once        (default off) the turn decision is taken once per life: at the first turn at turn_end
##                    with Nib's centre at or past the disc centre (on turn_side), it fires if Nib is beyond
##                    turn_x, else it patrols on for the rest of the life. Turns with Nib short of the centre
##                    do not count (L11 S2 011-2a: later left turns with Nib far past did not chase).
##   cross_chase      (default off; with turn_once) before the turn decision, an AIRBORNE Nib whose centre x
##                    gets cross_margin past the disc's edge on turn_side (right edge for +1) takes the decision
##                    at once: the saw stops where it is and fires (L11 S2 phone check 2026-12-17: the chase
##                    also starts mid-patrol once a jumper is past the saw's right edge, not only at a turn).
##   timer_trigger_rect  (default none) a second trigger: Nib entering it (timer_require) starts a timer and
##                    the saw fires timer_delay s later unless it has fired already (e.g. "0.55 s after Nib
##                    lands past the saw" next to an x line; phase-locked to Nib).
## Kill shape: kill_band (default 1.0 = the whole disc) < 1 makes only the middle band |x| ≤ kill_band · r
## deadly: the sides are safe (L11 S5 011-5a: flying saws' side overlaps did not kill).
## Comes again (softlock guard, default off): again_rect set, once the steps have ended (AFTER) and Nib's
## feet have been inside again_rect for again_delay s, the saw runs its steps again from `center` (a hidden
## saw stays hidden until its first step acts), as often as that holds. Never before its first run.
## Phase 4.4 (reference L18 S5, L20 S5), all off by default:
##   ride             a RotatingBody this saw sits on: every position above is then a place on that body AT REST and
##                    the disc is drawn and kills where the body carries it (L20 S5: pegs that slide along the bar).
##   boost_with       a trap whose boost_signal sets the speed of the running and later "to" / "roll" moves to
##   boost_speed      boost_speed pt/s for the rest of the life (L18 S5: the saw wall speeds up after the teleport).
##   boost_radius     > 0: the same signal also grows the disc to this radius in boost_time s (L18 S5).
##   patrol_on_fire   the saw rests at `center` until it fires; then its patrol and its regrow start (it has no steps)
##                    (L16 S4: both saws start a fixed time after Nib's first input).
##   vanish_with      a trap whose vanish_signal (its vanish_count-th emission this life) makes the saw sink away in
##                    vanish_time s, whatever it is doing (L16 S1: saw A sinks at the moment saw B starts to roll).
##   cog              drawn as a cog in the terrain colour (L20 S5: every lethal peg has this one look).
## Batch 05 (reference L21 S3: the cog wall speeds up when any of several sealing traps fires), off by default:
##   boost_with_any   more boost sources beside boost_with: the boost_signal of any of them boosts the saw (the
##                    boost does not stack: a second source sets the same boost_speed again). Empty = boost_with only.
## Batch 08 (reference L33 S5: a saw that only carries him), both off by default:
##   harmless         looks like every other saw and does nothing to him
##   push_at          with harmless, > 0: while the saw moves sideways, a Nib in front of its centre and nearer to it than this many pt is
##                    taken along at that distance, at the saw's speed. A saw that backs away from him leaves him where he is; a wall stops him.
## Batch 13 (Level 043, stage 3: the hunter), both step keys off by default:
##   "after": int     the step waits until the trap hold_traps[int] has triggered in this life (a hold zone, "hold", cannot follow a trap)
##   "level": float   for this many s the saw goes up or down to Nib's height (his middle, "level_off" pt lower) at "level_speed" pt/s
##                    (default 160); x stays. Then the next step starts from the height it has reached ("by" = straight on from there)
## Rideable top (rideable): a one-way cap, the chord of a ride_arc° arc on top of the disc (60° = one
## radius wide); Nib stands on it and is carried (engine platform velocity).

signal step_started(saw: SawBlade, index: int)

const BODY_OFFSET := Vector2(0, -18)    ## Nib's body centre from his feet (P-S2 collider 36 pt).
const CAP_H := 6.0
const METAL := Color("#C9C2D1")

@export var center := Vector2(400, 288)
@export var radius := 24.0
@export var hazard_inset := 2.0
@export var spin := 9.0                  ## rad/s (look only), rolls with the horizontal motion.
@export var behind_terrain := false
@export var start_hidden := false
@export var regrow_from := 0.0
@export var regrow_time := 1.0
@export var regrow_first := true
@export var patrol_a := Vector2.ZERO
@export var patrol_b := Vector2.ZERO
@export_range(-1, 1) var patrol_dir := 1
@export var patrol_speed := 200.0
@export var patrol_pause := 0.0
@export var steps: Array[Dictionary] = []
@export var hold_triggers: Array[Rect2] = []
@export var hold_require: TriggerZone.Require = TriggerZone.Require.ANY
@export var hold_traps: Array[NodePath] = []      ## Batch 13: the traps a step's "after" waits for.
@export var despawn_y := 800.0
@export var rideable := false
@export var ride_arc := 60.0
@export var trigger_rect := Rect2()
@export var jump_over := false
@export_range(-1, 1) var jump_over_dir := 0
@export var jump_over_height := 240.0
@export_range(-1, 1) var turn_end := 0
@export var turn_x := 0.0
@export_range(-1, 1) var turn_side := 1
@export var start_on_control := false
@export var turn_once := false
@export var timer_trigger_rect := Rect2()
@export var timer_require: TriggerZone.Require = TriggerZone.Require.ANY
@export var timer_delay := 0.0
@export_range(0.0, 1.0) var kill_band := 1.0
@export var again_rect := Rect2()
@export var again_delay := 0.0
@export var cross_chase := false
@export var cross_margin := 4.0
@export var ride: NodePath
@export var boost_with: NodePath
@export var boost_with_any: Array[NodePath] = []
@export var boost_signal := &"triggered"
@export var boost_speed := 0.0
@export var boost_radius := 0.0
@export var boost_time := 0.4
@export var patrol_on_fire := false
@export var vanish_with: NodePath
@export var vanish_signal := &"step_started"
@export var vanish_count := 1
@export var vanish_time := 0.06
@export var cog := false
@export var harmless := false
## Batch 11 (reference L41 S2, S5), off by default: claws = a hub with curved claws instead of the saw's teeth; idle_spin = rad/s it turns on the spot.
@export var claws := false
@export var idle_spin := 0.0
@export var push_at := 0.0

var disc: SawDisc
var pos := Vector2.ZERO              ## Centre now (trap-local).
var radius_now := 24.0
var _right_end := 1500.0             ## Past this a rolling saw is gone; a wide room (Stage.room_width) moves it out.
var patrolling := false
var step_index := -1                 ## Running step (−1 = none).
var removed := false                 ## Hidden for good this life (despawned / shrunk away / "hide").
var jump_overs := 0
var turn_checks := 0
var _dir := 1
var _pause := 0.0
var _vx := 0.0
var _phase := 0                      ## 0 hold, 1 wait, 2 act.
var _t := 0.0
var _move_speed := 0.0
var _rise_k := 1.0                   ## 1 = risen.
var _live_next := false              ## A hidden saw that starts a "rise": made live on the next frame, once its
                                     ## disc sits below its place (the overlaps then see the lowered disc).
var _rise_time := 0.0
var _vy := 0.0
var _to := Vector2.ZERO      ## Where the running "to" / "by" move ends.
var _roll_dir := 1.0         ## The running roll step's direction (+1 right, -1 left).
var _rad_from := 0.0
var _rad_to := -1.0
var _rad_t := 0.0
var _rad_T := 0.0
var _regrow := false
var _regrow_t := 0.0
var _hold_hit: Array[bool] = []
var _lead_prev := 0.0                ## Signed leading edge − Nib x on the last frame (jump_over).
var _lead_ok := false
var _await_control := false          ## start_on_control: still waiting for Nib's control this life.
var _turn_decided := false           ## turn_once: the decision has been taken this life.
var _duck := false                   ## The running step has ducked under Nib.
var _duck_from := 0.0                ## Radius before the duck (re-emerges to it).
var _emerge := -1.0                  ## Re-emerging after a duck: time left (−1 = not).
var _again_t := 0.0
var again_count := 0                 ## Times it came again (this life).
var _duck_t := 0.0                   ## Time since the running step ducked (duck_stop).
var cross_fires := 0                 ## cross_chase decisions that fired (tests).
var boosted := false
var _vanish_hits := 0
var _ride: RotatingBody


func _build() -> void:
	var room := stage_node()
	if room:
		_right_end = maxf(1500.0, room.width())
	def_id = &"saw_blade"
	disc = SawDisc.new()
	disc.name = "Disc"
	disc.inset = hazard_inset
	disc.rideable = rideable
	disc.arc = ride_arc
	disc.band = kill_band
	disc.harmless = harmless
	disc.art.cog = cog
	disc.art.claws = claws
	add_child(disc)
	if not ride.is_empty():
		process_physics_priority = 2      # after its body has moved
	_connect_phase44.call_deferred()
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	if timer_trigger_rect.size != Vector2.ZERO:
		var tz := TriggerZone.new()
		tz.name = "Timer"
		tz.rect = timer_trigger_rect
		tz.require = timer_require
		add_child(tz)
		tz.player_entered.connect(func(p: Player) -> void: _after(timer_delay, func() -> void: fire(p)))
	for i in hold_triggers.size():
		var z := TriggerZone.new()
		z.name = "Hold%d" % i
		z.rect = hold_triggers[i]
		z.require = hold_require
		add_child(z)
		z.player_entered.connect(func(_p: Player) -> void: _hold_hit[i] = true)


## The body this saw rides and the trap that speeds it up (siblings may not be ready in _build).
func _connect_phase44() -> void:
	_ride = get_node_or_null(ride) as RotatingBody if not ride.is_empty() else null
	_follow(boost_with, boost_signal, _boost)
	for path in boost_with_any:
		_follow(path, boost_signal, _boost)
	_follow(vanish_with, vanish_signal, _vanish)


## Connects `to` (no arguments) to a signal of another trap, whatever arguments that signal has.
func _follow(path: NodePath, sig: StringName, to: Callable) -> void:
	var src := get_node_or_null(path) if not path.is_empty() else null
	if src == null or not src.has_signal(sig):
		return
	var argc := 0
	for d in src.get_signal_list():
		if d.name == sig:
			argc = (d.args as Array).size()
	src.connect(sig, to.unbind(argc) if argc > 0 else to)


func _vanish() -> void:
	_vanish_hits += 1
	if _vanish_hits != vanish_count or removed:
		return
	patrolling = false
	step_index = -1
	_regrow = false
	var t := _tween()
	t.tween_property(self, "radius_now", 0.0, vanish_time)
	t.tween_callback(func() -> void:
		_remove()
		_set_state(State.AFTER))


func _boost() -> void:
	boosted = true
	if step_index >= 0 and _phase == 2 and (steps[step_index].has("to") or steps[step_index].has("by")):
		_move_speed = boost_speed
	if boost_radius > 0.0:
		var t := _tween()
		t.tween_property(self, "radius_now", boost_radius, boost_time)


func _place(p: Vector2) -> Vector2:
	return to_local(_ride.to_global(_ride.carried(p))) if _ride else p


func _restore() -> void:
	boosted = false
	_vanish_hits = 0
	pos = center
	_dir = 1 if patrol_dir >= 0 else -1
	_pause = 0.0
	_vx = 0.0
	_vy = 0.0
	patrolling = has_patrol() and not patrol_on_fire
	step_index = -1
	removed = false
	_phase = 0
	_t = 0.0
	_rise_k = 1.0
	_live_next = false
	_rad_to = -1.0
	_regrow = regrow_from > 0.0 and (regrow_first or reset_count > 0)
	_regrow_t = 0.0
	radius_now = regrow_from if _regrow else radius
	_hold_hit.resize(hold_triggers.size())
	_hold_hit.fill(false)
	for z in _zones():
		if z.name.begins_with("Hold"):
			z.rearm()
	_lead_ok = false
	_await_control = start_on_control
	_turn_decided = false
	_duck = false
	_duck_t = 0.0
	_emerge = -1.0
	_again_t = 0.0
	again_count = 0
	disc.z_index = 0 if behind_terrain else 1
	disc.art.rotation = 0.0
	disc.set_radius(radius_now)
	disc.position = pos
	disc.set_live(not start_hidden)


func has_patrol() -> bool:
	return patrol_a != patrol_b


## ---- per frame -------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if disc == null:
		return
	if _live_next:
		_live_next = false
		if not removed:
			disc.set_live(true)
	var before := disc.position
	var p := _player()
	if _await_control:
		if p == null or not p.input_enabled:
			return
		_await_control = false
	if patrolling:
		_patrol(delta, p)
	elif step_index >= 0:
		_run_step(delta)
	elif again_rect.size != Vector2.ZERO and state == State.AFTER:
		_check_again(delta, p)
	if _regrow and not (patrol_on_fire and state == State.BEFORE):
		_regrow_t += delta
		radius_now = lerpf(regrow_from, radius, clampf(_regrow_t / maxf(regrow_time, 0.001), 0.0, 1.0))
		_regrow = _regrow_t < regrow_time
	disc.set_radius(radius_now)
	disc.position = _place(pos + Vector2(0, 2.0 * radius_now * (1.0 - _rise_k)))
	_vx = (disc.position.x - before.x) / delta if delta > 0.0 else 0.0
	if harmless and push_at > 0.0:
		_take_along(p)
	if disc.visible and spin != 0.0 and absf(_vx) > 1.0:
		disc.art.rotation += spin * delta * signf(_vx)
	elif disc.visible and idle_spin != 0.0:
		disc.art.rotation += idle_spin * delta
	_check_jump_over(p)


## push_at: Nib in front of the moving saw's centre is kept push_at pt ahead of it (never pulled back, never through a solid).
func _take_along(p: Player) -> void:
	if p == null or not disc.live or absf(_vx) <= 1.0:
		return
	var dir := signf(_vx)
	var at := to_local(p.global_position) + BODY_OFFSET
	var ahead := (at.x - disc.position.x) * dir
	if ahead < 0.0 or ahead >= push_at or absf(at.y - disc.position.y) >= radius_now:
		return
	p.move_and_collide(Vector2((push_at - ahead) * dir, 0.0))
	p.velocity.x = 0.0


func _patrol(delta: float, p: Player) -> void:
	if cross_chase and turn_once and not _turn_decided and p and not p.is_on_floor():
		var edge := pos.x + radius_now * turn_side
		if (to_local(p.global_position).x - edge) * turn_side >= cross_margin:
			_turn_decided = true
			cross_fires += 1
			fire(p)
			return
	if _pause > 0.0:
		_pause -= delta
		return
	var target := patrol_b if _dir > 0 else patrol_a
	pos = pos.move_toward(target, patrol_speed * delta)
	if pos.is_equal_approx(target):
		pos = target
		_dir = -_dir
		_pause = patrol_pause
		var end := 1 if target == patrol_b else -1
		if turn_end != 0 and end == turn_end and not _turn_decided:
			turn_checks += 1
			if turn_once and p:
				_turn_decided = (to_local(p.global_position).x - pos.x) * turn_side >= 0.0
			if p and (p.global_position.x - global_position.x - turn_x) * turn_side >= 0.0:
				fire(p)


func _run_step(delta: float) -> void:
	var st: Dictionary = steps[step_index]
	if _phase == 0:
		var h := int(st.get("hold", -1))
		if h >= 0 and h < _hold_hit.size() and not _hold_hit[h]:
			return
		if st.has("after") and not _has_triggered(int(st["after"])):
			return
		_phase = 1
		_t = 0.0
	if _phase == 1:
		_t += delta
		if _t < float(st.get("wait", 0.0)) - 0.0001:
			return
		_begin_act(st)
	if _emerge >= 0.0:
		_emerge -= delta
		var dt := maxf(float(st.get("duck_time", 0.05)), 0.0001)
		radius_now = lerpf(_duck_from, _rad_from, clampf(_emerge / dt, 0.0, 1.0))
		if _emerge <= 0.0:
			radius_now = _duck_from
			_emerge = -1.0
			_next()
		return
	var moved := _act_move(st, delta)
	if st.has("duck"):
		_duck_step(st)
		if _duck and st.has("duck_stop"):
			_duck_t += delta
			if _duck_t >= float(st["duck_stop"]) - 0.0001:
				moved = true                  # duck_stop: the move ends here, short of its target
	var sized := true
	if _rad_to >= 0.0:
		_rad_t += delta
		radius_now = lerpf(_rad_from, _rad_to, clampf(_rad_t / maxf(_rad_T, 0.0001), 0.0, 1.0))
		sized = _rad_t >= _rad_T
		if sized:
			_rad_to = -1.0
			if radius_now <= 0.5:
				_remove()
	if removed:
		_next()
		return
	if st.has("roll") and not st.has("until_x"):
		if not st.has("radius") or not sized:
			return                        # an open roll ends with its resize, or when it is removed
		moved = true
	if moved and sized:
		if st.get("hide", false):
			_remove()
		if _duck and not removed:
			_duck = false
			_rad_to = -1.0
			_rad_from = radius_now               # the bump re-emerges to the pre-duck radius
			_emerge = maxf(float(st.get("duck_time", 0.05)), 0.0001)
			return
		_next()


## hold_traps[i] has triggered in this life.
func _has_triggered(i: int) -> bool:
	var t := get_node_or_null(hold_traps[i]) as TrapBase if i >= 0 and i < hold_traps.size() else null
	return t != null and t.state != State.BEFORE


func _begin_act(st: Dictionary) -> void:
	_phase = 2
	_t = 0.0
	_vy = 0.0
	_regrow = false if st.has("radius") else _regrow
	if st.has("z"):
		disc.z_index = int(st["z"])
	var go_live: bool = not disc.live and not removed and st.get("show", true)
	if go_live and st.has("rise"):
		disc.position = pos + Vector2(0, 2.0 * radius_now)   # lowered first: never live at full height
		_live_next = true
	elif go_live:
		disc.set_live(true)
	if st.has("roll"):
		_roll_dir = signf(float(st["roll"]))
		if _roll_dir == 0.0:
			var p := _player()
			_roll_dir = 1.0 if p == null or to_local(p.global_position).x >= pos.x else -1.0
	if st.has("rise"):
		_rise_time = maxf(float(st["rise"]), 0.001)
		_rise_k = 0.0
		disc.z_index = 0
	if st.has("to") or st.has("by"):
		var to: Vector2 = st["to"] if st.has("to") else pos + st["by"]
		_to = to
		if st.has("speed"):
			_move_speed = maxf(float(st["speed"]), 1.0)
		else:
			var tm := float(st.get("time", 0.3))
			_move_speed = INF if tm <= 0.0 else maxf(pos.distance_to(to) / tm, 0.001)
		if boosted:
			_move_speed = boost_speed
	if st.has("radius"):
		_rad_from = radius_now
		_rad_to = maxf(float(st["radius"]), 0.0)
		_rad_t = 0.0
		_rad_T = float(st.get("radius_time", st.get("time", 0.3)))
	if tells():
		_cue("trap")
	step_started.emit(self, step_index)


## Moves for this frame; true when the step's move is done (or it has none).
func _act_move(st: Dictionary, delta: float) -> bool:
	if st.has("rise") and _rise_k < 1.0:
		_rise_k = minf(1.0, _rise_k + delta / _rise_time)
		if _rise_k >= 1.0 and not st.has("z"):
			disc.z_index = 1
		return _rise_k >= 1.0 and not st.has("to") and not st.has("by") and not st.has("roll")
	if st.has("level"):
		_t += delta
		var p := _player()
		if p:
			var y := to_local(p.global_position).y + BODY_OFFSET.y + float(st.get("level_off", 0.0))
			pos.y = move_toward(pos.y, y, float(st.get("level_speed", 160.0)) * delta)
		return _t >= float(st["level"]) - 0.0001
	if st.has("to") or st.has("by"):
		var to := _to
		pos = to if _move_speed == INF else pos.move_toward(to, _move_speed * delta)
		return pos.is_equal_approx(to)
	if st.has("roll"):
		var dir := _roll_dir
		var sp := boost_speed if boosted else float(st.get("speed", 200.0))
		pos.x += dir * sp * delta
		if st.has("wrap_x"):
			var w: Array = st["wrap_x"]
			var x0 := float(w[0])
			var x1 := float(w[1])
			if pos.x > x1:
				pos.x -= x1 - x0
			elif pos.x < x0:
				pos.x += x1 - x0
			return false
		if st.has("until_x"):
			var ux := float(st["until_x"])
			if (pos.x - ux) * dir >= 0.0:
				pos.x = ux
				return true
		if st.get("fall", true):
			if _vy > 0.0 or not _supported(float(st.get("probe", 2.0))):
				_vy += float(st.get("gravity", 1800.0)) * delta
				pos.y += _vy * delta
		if pos.y > despawn_y or pos.x < -radius_now - 200.0 or pos.x > _right_end + radius_now:
			_remove()
		return false
	return true


## "duck": sink once under an airborne Nib over the disc (see the header).
func _duck_step(st: Dictionary) -> void:
	if _duck:
		return
	var p := _player()
	if p == null or p.is_on_floor():
		return
	var lp := to_local(p.global_position)
	if absf(lp.x - pos.x) > radius_now or lp.y > pos.y - radius_now + 2.0:
		return
	_duck = true
	_duck_t = 0.0
	_duck_from = radius_now
	_rad_from = radius_now
	_rad_to = maxf(float(st["duck"]), 0.5)
	_rad_t = 0.0
	_rad_T = float(st.get("duck_time", 0.05))


## Comes again (again_rect): Nib's feet in the rect for again_delay s after the steps ended → run them again.
func _check_again(delta: float, p: Player) -> void:
	if steps.is_empty() or p == null or not again_rect.has_point(to_local(p.global_position)):
		_again_t = 0.0
		return
	_again_t += delta
	if _again_t < again_delay - 0.0001:
		return
	_again_t = 0.0
	again_count += 1
	pos = center
	removed = false
	_rise_k = 1.0
	_live_next = false
	_rad_to = -1.0
	_duck = false
	_emerge = -1.0
	radius_now = radius
	_vy = 0.0
	disc.z_index = 0 if behind_terrain else 1
	disc.set_live(not start_hidden)
	_set_state(State.TRIGGERED)
	step_index = 0
	_phase = 0


## Something solid (L1 World) `probe` pt under the centre.
func _supported(probe: float) -> bool:
	if not is_inside_tree():
		return true
	var q := PhysicsPointQueryParameters2D.new()
	q.position = to_global(pos + Vector2(0, probe))
	q.collision_mask = 1 << 0
	q.collide_with_bodies = true
	return not get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()


func _next() -> void:
	step_index += 1
	_phase = 0
	_t = 0.0
	_rad_to = -1.0
	if step_index >= steps.size():
		step_index = -1
		_set_state(State.AFTER)


func _remove() -> void:
	removed = true
	disc.set_live(false)


func _check_jump_over(p: Player) -> void:
	if not jump_over or p == null or absf(_vx) <= 1.0 or not disc.live:
		_lead_ok = false
		return
	var dir := signf(_vx)
	var lead := disc.position.x + dir * radius_now
	var d := (lead - to_local(p.global_position).x) * dir     # < 0 before the edge reaches Nib
	var was := _lead_prev
	var had := _lead_ok
	_lead_prev = d
	_lead_ok = true
	if not had or not (was < 0.0 and d >= 0.0):
		return
	if jump_over_dir != 0 and int(dir) != jump_over_dir:
		return
	var feet := to_local(p.global_position).y
	var top := disc.position.y - radius_now
	if p.is_on_floor() or feet > top + 2.0 or feet < top - jump_over_height:
		return
	if state == State.BEFORE and enabled and _chain_armed:
		jump_overs += 1
		fire(p)


func fire(player: Player = null) -> void:
	var was := state
	super(player)
	if was == State.BEFORE and state != State.BEFORE:
		patrolling = patrol_on_fire and trigger_delay <= 0.0     # it stops on the trigger frame, then its steps run
		_vx = 0.0


func _on_trigger(_player: Player) -> void:
	if not tells():
		_cue("trap")
	patrolling = patrol_on_fire
	if patrol_on_fire:
		if not disc.live:
			disc.set_live(true)
		return
	if steps.is_empty():
		_set_state(State.AFTER)
		return
	step_index = 0
	_phase = 0


func _player() -> Player:
	var p := stage_player()
	return p if p and p.is_active() else null


## ---- validators / tests --------------------------------------------------------------------

func can_hurt() -> bool:
	return super() and not harmless


## World-space centre of the disc now.
func disc_center() -> Vector2:
	return disc.global_position


func floor_only_rects() -> Array[Rect2]:
	if not rideable or start_hidden:
		return []
	var w := SawDisc.cap_width(radius, ride_arc)
	return [Rect2(center + position + Vector2(-w / 2.0, -radius), Vector2(w, CAP_H))]


## A rideable saw carries Nib along its steps: the static estimate has no carry stops for it.
func dynamic_reach() -> bool:
	return rideable


func trigger_rects() -> Array[Rect2]:
	var out := super()
	for r in hold_triggers:
		out.append(Rect2(r.position + position, r.size))
	return out


func pre_motion_time() -> float:
	return 0.0


func _draw() -> void:
	super()
	if Game.debug_overlay:
		if has_patrol():
			draw_line(patrol_a, patrol_b, UiTheme.C.red, 1.0)
		var at := center
		for st in steps:
			if st.has("to"):
				draw_line(at, st["to"], UiTheme.C.red, 1.0)
				at = st["to"]
