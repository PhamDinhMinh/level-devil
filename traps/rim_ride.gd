extends TrapBase
## Batch 14 (reference L44 S2, docs/research/batch14_l44_measured.md R44-2-1 … -3): the ride of 044·2. Nib runs round a ring that has no
## weight in it: his feet to the middle, his head outwards, like on a very small planet. Left runs anticlockwise, Right clockwise, wherever
## he is; let go and he stands at once. Jump does nothing. Player.ride = this node (see player.gd); there is no other ground.
##   center      the middle of the ring
##   radius      of the circle his body's middle runs on (his feet are 18 pt nearer to the middle)
##   turn_speed  deg/s while a button is held, at once, no slide
##   start_angle where a life begins: 0 = the top, + = clockwise
## It triggers when he first runs in a life: whatever is to happen follows from that (fire_with, chain_delay), so nothing runs while he waits.
## The others of the stage (rim_thrower.gd, rim_door.gd) ask it: angle, last_way, heading(), gap_to(), point(), alive().

const BODY := Vector2(0, -18)          ## The middle of his body from his feet.
const HEADING_FRAMES := 18
const DASHES := 60
const DASH := 9.0

@export var center := Vector2(648, 352)
@export var radius := 228.0
@export var turn_speed := 90.0
@export var start_angle := 0.0

var angle := 0.0          ## Not wrapped: grows clockwise without end.
var last_way := 0         ## The way he ran last (±1; 0 = he has not run yet in this life).
var _trail: Array[float] = []
var look: RingLook


class RingLook extends Node2D:
	var r := 210.0

	func _draw() -> void:
		paint_card(self)

	## A thin line of dashes; `ci`: a CanvasItem or a DrawRecorder (cards).
	func paint_card(ci) -> void:
		for i in DASHES:
			var a := TAU * i / DASHES
			var out := Vector2.from_angle(a)
			var side := out.orthogonal() * DASH / 2.0
			ci.draw_colored_polygon(PackedVector2Array([out * r - side, out * r + side, out * (r - 3.0) + side, out * (r - 3.0) - side]), SunsetMint.EDGE)


func _build() -> void:
	def_id = &"rim_ride"
	look = RingLook.new()
	look.name = "Look"
	look.r = radius + BODY.y
	look.position = center
	look.z_index = 0
	add_child(look)
	_mount.call_deferred()


## The Stage makes its player after its children are ready.
func _mount() -> void:
	var p := stage_player()
	if p:
		p.ride = self
		ride_reset(p)


func ride_reset(nib: Player) -> void:
	angle = start_angle
	last_way = 0
	_trail.clear()
	_turn(nib)


func ride_step(nib: Player, delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right") if nib.input_enabled else 0.0
	var way := 0 if absf(axis) <= 0.01 else (1 if (axis > 0.0) != nib.reverse_x else -1)
	_trail.push_back(angle)
	if _trail.size() > HEADING_FRAMES:
		_trail.pop_front()
	angle += way * turn_speed * delta
	if way != 0:
		last_way = way
		nib.facing = way
		fire(nib)
	nib.velocity = Vector2.ZERO
	nib.global_position = to_global(point(angle, radius) - BODY)
	_turn(nib)
	var pose := &"run" if way != 0 else &"idle"
	if nib.sprite.animation != pose:
		nib.sprite.play(pose)


## His picture and what can be hit of him, turned round his body's middle.
func _turn(nib: Player) -> void:
	var a := deg_to_rad(angle)
	nib.sprite.flip_h = nib.facing < 0
	nib.sprite.rotation = a
	nib.sprite.position = BODY + (-BODY).rotated(a)
	nib.hurt_shape.rotation = a


func _on_trigger(_p: Player) -> void:
	_set_state(State.AFTER)


## ---- what the others ask --------------------------------------------------------------------------------------------------------

func alive() -> bool:
	var p := stage_player()
	return p != null and p.is_active()


## The place at that angle (0 = the top, + = clockwise) and distance from the middle.
func point(a: float, r: float) -> Vector2:
	return center + Vector2.UP.rotated(deg_to_rad(a)) * r


## deg/s he has made on average over the last frames: running on the spot from side to side comes to nothing.
func heading() -> float:
	return 0.0 if _trail.size() < 2 else (angle - _trail[0]) / _trail.size() * Engine.physics_ticks_per_second


## From him to the angle a, the short way (−180 … 180).
func gap_to(a: float) -> float:
	return wrapf(a - angle, -180.0, 180.0)


## He is at angle a, as near as his steps let him (the bot command `rim`).
func at_angle(a: float) -> bool:
	return absf(gap_to(a)) <= turn_speed / Engine.physics_ticks_per_second / 2.0 + 0.01


## ---- validators -----------------------------------------------------------------------------------------------------------------

## The place he starts on.
func floor_only_rects() -> Array[Rect2]:
	return [Rect2(point(start_angle, radius) - BODY - Vector2(12, 0), Vector2(24, 4))]


func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_arc(center, radius, 0.0, TAU, 72, UiTheme.C.gold, 1.0)
