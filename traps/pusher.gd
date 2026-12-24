extends MovingBlock
## Batch 16 (reference L46 S2, docs/research/batch16_l46_measured.md R46-2-5, -6, -9): a pillar that comes up out of a floor and runs along it. It
## pushes, it never kills. How high it is depends on him: as long as he looks at it, it stands `tall`; as soon as he turns his back on it, or is over
## it or on it, it ducks to `low`, and a jump clears it or lands on it. Whoever stands on it is carried along.
##   floor_y, x_from, x_to   the floor it runs on; its left edge where it comes up; its leading edge where the way ends
##   line, line_dir, band    it comes when he passes this x that way with his feet between these two heights (or by fire_with, as every trap)
##   lift       0 = it goes down at the end. > 0: with him on it, it grows to this height there, stays until he has left it and goes down `stay` s later
## When it is gone it is ready again (state BEFORE), in the same life: what it costs is the way, so it has to be there the next time as well.
## Signals: triggered, and lifted when it begins to grow under him.

signal lifted(trap: Node)

const RISE := 0.12           ## s from nothing to its height, and back.
const DUCK := 700.0          ## pt/s: how fast it grows and ducks on the way.

enum Phase { AWAY, UP, RUN, LIFT, WAIT, DOWN }

@export var floor_y := 576.0
@export var x_from := 300.0
@export var x_to := 900.0
@export var width := 48.0
@export var low := 20.0
@export var tall := 96.0
@export var speed := 330.0
@export var line := 0.0
@export_range(-1, 1) var line_dir := 0
@export var band := Vector2.ZERO
@export var lift := 0.0
@export var lift_speed := 260.0
@export var stay := 0.5

var phase: Phase = Phase.AWAY
var runs := 0                ## How often it has come in this life.
var _last := NAN
var _left_for := 0.0


func _build() -> void:
	block_rect = Rect2(x_from, floor_y, width, low)
	stone = false
	crush = false
	start_hidden = true
	super()
	def_id = &"pusher"


func _restore() -> void:
	super()
	phase = Phase.AWAY
	runs = 0
	_last = NAN
	_left_for = 0.0


func _on_trigger(_p: Player) -> void:
	runs += 1
	_cue("trap")
	_snapping = true
	_stand(0.0, 2.0)
	_snapping = false
	_set_hidden(false)
	phase = Phase.UP


func height() -> float:
	return size_now.y


func way() -> int:
	return 1 if x_to > x_from else -1


## Its place: so far along the floor, so high. One step: first along, then up (a rider is taken by both).
func _stand(along: float, h: float) -> void:
	size_now = Vector2(width, h)
	offset = Vector2(along, -h)


func _physics_process(delta: float) -> void:
	_watch_line()
	if phase == Phase.AWAY:
		return
	var p := stage_player()
	var rider := p != null and p.is_active() and _is_riding(p)
	var along := offset.x
	var h := height()
	var end := absf(x_to - x_from) - width if way() > 0 else -absf(x_to - x_from)
	match phase:
		Phase.UP:
			h = move_toward(h, _want(p), tall / RISE * delta)
			if is_equal_approx(h, _want(p)):
				phase = Phase.RUN
		Phase.RUN:
			h = move_toward(h, _want(p), DUCK * delta)
			along = move_toward(along, end, speed * delta)
			if is_equal_approx(along, end):
				if lift > 0.0 and rider:
					phase = Phase.LIFT
					lifted.emit(self)
				else:
					phase = Phase.DOWN
		Phase.LIFT:
			h = move_toward(h, lift, lift_speed * delta)
			if is_equal_approx(h, lift):
				phase = Phase.WAIT
				_left_for = 0.0
		Phase.WAIT:
			_left_for = 0.0 if rider else _left_for + delta
			if _left_for >= stay:
				phase = Phase.DOWN
		Phase.DOWN:
			h = move_toward(h, 2.0, maxf(tall, h) / RISE * delta)
			if h <= 2.0:
				_set_hidden(true)
				phase = Phase.AWAY
				_set_state(State.AFTER)
				_set_state(State.BEFORE)
				return
	_stand(along, h)


## The height he gives it: he looks at it (tall), or he does not, or is over it (low).
func _want(p: Player) -> float:
	if p == null or not p.is_active():
		return low
	var r := current_rect()
	var f := p.feet_rect()
	if f.end.x > r.position.x + 1.0 and f.position.x < r.end.x - 1.0 and f.end.y <= r.position.y + 3.0:
		return low
	return tall if (r.get_center().x - p.global_position.x) * p.facing > 0.0 else low


## On its way it only ever pushes aside: it grows beside him, not under his feet.
func _push(p: Player, d: Vector2) -> void:
	super(p, Vector2(d.x, 0.0) if d.x != 0.0 else d)


func _watch_line() -> void:
	var p := stage_player()
	if line_dir == 0 or p == null or not p.is_active():
		_last = NAN
		return
	var was := _last
	_last = p.global_position.x
	if is_nan(was) or (was - line) * line_dir >= 0.0 or (_last - line) * line_dir < 0.0:
		return
	if p.global_position.y >= band.x and p.global_position.y <= band.y:
		fire(p)


func can_hurt() -> bool:
	return false


func dynamic_reach() -> bool:
	return true
