class_name Wind
extends TrapBase
## Batch 18 (Level 047 "Dust Devil", our own design, docs/research/batch17_l047_design.md §1.1): a rectangle of moving air. It is never seen
## before it blows; from the first frame of its ramp it draws grains (short dark lines moving with it, from a fixed seed: every life looks the same),
## and nothing where the air is still. What has grains blows, what has none is still, the grains' way is the wind's way. The lies are in when it
## starts and turns, never in what it shows.
##   rect           where the air moves (stage coords)
##   drift          pt/s, signed: added to Nib's own horizontal speed, whole in the air and `ground_share` of it on the ground (Player.set_wind);
##                  a Nib who holds nothing slides on the ground at ground_share × drift
##   ramp           pt/s²: no drift appears at once, it grows (and turns) at this rate
##   lift           pt/s²: > 0 an updraft (gravity is replaced by this lift towards a rise of rise_max; a jump that is faster falls back to it),
##                  < 0 a downdraft (this much more gravity, fall cap fall_max; a jump in it is low and short). 0 = horizontal wind only
##   start          ON: blows from frame 0 (honest: there is no before). ZONE: still until Nib enters trigger_rect. FIRED: still until a chain
##                  (fire_with) fires it
##   duration       s a started wind blows (0 = until the stage ends); it ramps down at the end
##   turn_with      a trap whose `triggered` turns the drift round (−drift ↔ +drift, ramped)
##   turn_on_still  s: the drift turns round whenever Nib goes this long with neither Left nor Right pressed (standing, or a jump on the spot: it is
##                  his hands the wind reads, not his feet); every time, not once (047·4). 0 = off
##   cycle_up / cycle_down   s: a started column breathes: lift up for cycle_up, then `down_lift` for cycle_down, and so on, never restarted (047·3)
##   shadows        walls (rects) that cast a lee: still air downwind of each for shadow_factor × its height, from its foot up to its top. The lee
##                  changes sides when the wind turns. No grains in a lee, no drift, no slide
##   grains         draw the grains (off only for tests)
##   seed           of the grain pattern (0 = from the trap's name)
## A life begins standing: the wind takes hold of Nib with his first press of Left, Right or Jump in the life (the respawn leaves him on the spawn
## point), then holds him until the next reset, also while he stands.
## It never kills by itself, but it carries him into what does: can_hurt. A lethal ball with wind_push rolls with it (traps/bouncing_ball.gd).
## Winds that overlap add their drifts; a sand front (traps/sand_front.gd) replaces them inside its band.

signal turned(wind: Wind, drift: float)

enum Start { ON, ZONE, FIRED }

const INK := Color("#5A4A2E")          ## Dark sand ink of the grains.
const GRAIN_LEN := 3.0
const GRAIN_SPEED := 4.0               ## × drift: how fast the grains go (they are lighter than he is).
const COLUMN_GRAIN := 600.0            ## pt/s the grains of a column rise or fall.
const MODULE := 48.0 * 48.0

@export var rect := Rect2(48, 144, 1200, 432)
@export var drift := 90.0
@export var ramp := 1200.0
@export var ground_share := 0.4
@export var lift := 0.0
@export var rise_max := 300.0
@export var fall_max := 900.0
@export var down_lift := -2600.0
@export var start: Start = Start.ON
@export var trigger_rect := Rect2()
@export var duration := 0.0
@export var turn_with: NodePath
@export var turn_on_still := 0.0
@export var cycle_up := 0.0
@export var cycle_down := 0.0
@export var shadows: Array[Rect2] = []
@export var shadow_factor := 2.0
@export var grains := true
@export var seed := 0

var now := 0.0            ## The drift this frame, ramped.
var want := 0.0           ## The drift it is going to (signed; the turn changes it).
var lift_now := 0.0       ## The lift this frame (0 when quiet).
var blowing := false
var turns := 0            ## Turns this life (tests).
var holds := 0            ## Frames it has had Nib this life (tests).
var _woke := false        ## He has moved or jumped in this life: from then on the wind has him (a life begins standing, as the respawn leaves him).
var _left := 0.0
var _still := 0
var _cycle := 0.0
var _travel := 0.0        ## pt the grains have gone (horizontal), wrapped.
var _rise := 0.0          ## pt the grains have gone (vertical).
var _grains: Grains
var _rng_seed := 0


class Grains extends Node2D:
	var wind: Wind
	var pts: PackedVector2Array = []

	func _draw() -> void:
		if wind == null or not wind.grains:
			return
		var h := wind.now
		var v := wind.lift_now
		if absf(h) < 1.0 and v == 0.0:
			return
		var r := wind.rect
		var lees := wind.lees()
		var n := wind.grain_count()
		for i in mini(n, pts.size()):
			var p := pts[i]
			var q := Vector2(r.position.x + fposmod(p.x + wind._travel, r.size.x), r.position.y + fposmod(p.y + wind._rise, r.size.y))
			var skip := false
			for l in lees:
				if l.has_point(q):
					skip = true
			if skip:
				continue
			if v != 0.0 and absf(h) < 1.0:
				draw_rect(Rect2(q.x, q.y, 1.5, Wind.GRAIN_LEN), Wind.INK)
			else:
				draw_rect(Rect2(q.x, q.y, Wind.GRAIN_LEN, 1.5), Wind.INK)


func _build() -> void:
	def_id = &"wind"
	process_physics_priority = -5          # before Nib: he gets this frame's wind before his step
	_rng_seed = seed if seed != 0 else hash(String(name) + String(trap_id))
	_grains = Grains.new()
	_grains.name = "Grains"
	_grains.wind = self
	_grains.z_index = 1
	var rng := RandomNumberGenerator.new()
	rng.seed = _rng_seed
	var pts := PackedVector2Array()
	for i in maxi(grain_count(true), 1):
		pts.append(Vector2(rng.randf() * rect.size.x, rng.randf() * rect.size.y))
	_grains.pts = pts
	add_child(_grains)
	if start == Start.ZONE and trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	_link.call_deferred()


func _link() -> void:
	var t := get_node_or_null(turn_with) as TrapBase if not turn_with.is_empty() else null
	if t and not t.triggered.is_connected(_on_turn_source):
		t.triggered.connect(_on_turn_source)


func _restore() -> void:
	blowing = start == Start.ON
	want = drift
	now = drift if blowing else 0.0          # from frame 0 there is no before: the wind is simply there
	lift_now = lift if blowing and cycle_up <= 0.0 else 0.0
	_left = duration
	_still = 0
	_woke = false
	_cycle = 0.0
	_travel = 0.0
	_rise = 0.0
	turns = 0
	holds = 0
	_grains.queue_redraw()


func _on_trigger(_p: Player) -> void:
	blowing = true
	_left = duration
	_cycle = 0.0
	_cue("trap")                 # the sound comes with the first grains: the ramp begins this frame


func _on_turn_source(_t: TrapBase) -> void:
	turn()


## The drift turns round (ramped, at `ramp`); the lee changes sides with it.
func turn() -> void:
	want = -want
	turns += 1
	turned.emit(self, want)


## How many grains for the present strength: 1 per module at |drift| 90, 2 at 150 (as designed), 2 per module in a column.
func grain_count(most := false) -> int:
	var modules := rect.get_area() / MODULE
	var h := absf(drift) if most else absf(now)
	var per := h / 90.0 * (1.0 + maxf(0.0, (h - 90.0) / 60.0) * 0.5)
	if lift != 0.0 and (most or lift_now != 0.0):
		per = maxf(per, 2.0)
	return int(round(modules * per))


## The still air downwind of every shadow wall for the drift's present way (`sign`: ±1; 0 = the way of `want`).
func lees(sign := 0) -> Array[Rect2]:
	var way := sign if sign != 0 else (1 if want > 0.0 else -1)
	var out: Array[Rect2] = []
	for w in shadows:
		var h := w.size.y
		if way > 0:
			out.append(Rect2(w.end.x, w.position.y, shadow_factor * h, h))
		else:
			out.append(Rect2(w.position.x - shadow_factor * h, w.position.y, shadow_factor * h, h))
	return out


## Nib's point the wind reads: the middle of his collider.
static func middle(p: Player) -> Vector2:
	return p.feet_rect().get_center()


func in_lee(pt: Vector2) -> bool:
	for l in lees(1 if now > 0.0 else -1):
		if l.has_point(pt):
			return true
	return false


## The drift at a point of the room now (0 outside the rect and in a lee).
func drift_at(pt: Vector2) -> float:
	if not rect.has_point(pt) or in_lee(pt):
		return 0.0
	return now


func _physics_process(delta: float) -> void:
	if not enabled:
		return
	var was_h := now
	var was_v := lift_now
	if blowing and duration > 0.0:
		_left -= delta
		if _left <= 0.0:
			blowing = false
			if state == State.TRIGGERED:
				_set_state(State.AFTER)
	var p := stage_player()
	if blowing and turn_on_still > 0.0 and p and p.is_active() and p.input_enabled and _woke:
		if absf(p.move_axis) < 0.01:          # hands off Left and Right: on the ground or in a jump on the spot
			_still += 1
			if _still >= roundi(turn_on_still * Engine.physics_ticks_per_second):
				_still = 0
				turn()
		else:
			_still = 0
	now = move_toward(now, want if blowing else 0.0, ramp * delta)
	if lift != 0.0:
		if not blowing:
			lift_now = 0.0
		elif cycle_up > 0.0:
			var period := cycle_up + cycle_down
			var phase := fmod(_cycle, period)
			lift_now = lift if phase < cycle_up else down_lift
			_cycle += delta
		else:
			lift_now = lift
	if p and p.is_active() and not _woke and (absf(p.move_axis) > 0.01 or Engine.get_physics_frames() - p.last_jump_press_frame <= 1):
		_woke = true
	if p and p.is_active() and _woke:
		var m := middle(p)
		if rect.has_point(m) and (now != 0.0 or lift_now != 0.0):
			var d := 0.0 if in_lee(m) else now * (ground_share if p.is_on_floor() else 1.0)
			p.set_wind(d, lift_now, rise_max, fall_max)
			holds += 1
	if absf(now) >= 1.0 or lift_now != 0.0 or absf(was_h) >= 1.0 or was_v != 0.0:
		_travel += now * GRAIN_SPEED * delta
		_rise += (-COLUMN_GRAIN if lift_now > 0.0 else (COLUMN_GRAIN if lift_now < 0.0 else 0.0)) * delta
		_grains.queue_redraw()


## Batch 18: the turn rule reads his hands (R3 tier table: a trigger that answers the player's own choice).
func reads_him() -> bool:
	return turn_on_still > 0.0


func can_hurt() -> bool:
	return not support_only and (drift != 0.0 or lift != 0.0)


func dynamic_reach() -> bool:
	return true


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(rect, Color(0.4, 0.7, 1.0, 0.08))
		for l in lees():
			draw_rect(l, Color(1.0, 1.0, 0.4, 0.12))
