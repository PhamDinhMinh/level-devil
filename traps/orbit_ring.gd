class_name OrbitRing
extends TrapBase
## Batch 07 (reference L31 S5, docs/research/batch07_l31_measured.md R31-5-1…9): Nib without a floor. His first input (Left, Right or Jump)
## binds him to a ring that was not there a moment ago; from then on he circles round it like a moon, at one speed, and there is nothing he
## can do about it. Left / Right slide the ring (and him with it), Jump does nothing. He is let go by a death or the door only.
##
##   center      where the ring appears
##   radius      his distance from it (his body's middle, 18 pt above his feet)
##   spin        deg/s, + = clockwise on the screen; start_angle 180 = he starts at its left end
##   slide_speed pt/s while Left / Right is held, at once and with no slide after it; slide_range = the ring's own limits
##   turn_lines  the way round changes the first time his middle reaches turn_lines[0] (going right), then turn_lines[1], and so on; one
##               after the other, each once per life. Nothing shows it.
## Signal turned(ring, n) with every change of the way round.

signal turned(ring: OrbitRing, count: int)

const BODY := Vector2(0, -18)
const LOOK_R := 24.0

@export var center := Vector2(264, 312)
@export var radius := 144.0
@export var spin := 100.0
@export var start_angle := 180.0
@export var slide_speed := 130.0
@export var slide_range := Vector2(0, 1296)
@export var turn_lines: Array[float] = []

var bound := false
var ring := Vector2.ZERO
var angle := 180.0
var way := 1
var turns := 0
var look: RingLook


class RingLook extends Node2D:
	func _draw() -> void:
		draw_circle(Vector2.ZERO, LOOK_R, SunsetMint.EDGE)
		draw_circle(Vector2.ZERO, LOOK_R - 3.0, SunsetMint.BODY)
		draw_circle(Vector2.ZERO, 12.0, SunsetMint.EDGE)
		draw_circle(Vector2.ZERO, 9.0, SunsetMint.BODY)


func _build() -> void:
	def_id = &"orbit_ring"
	look = RingLook.new()
	look.name = "Look"
	look.z_index = 0
	add_child(look)


func _restore() -> void:
	bound = false
	ring = center
	angle = start_angle
	way = 1
	turns = 0
	look.position = ring
	look.visible = false
	var p := stage_player()
	if p and p.orbit == self:
		p.orbit = null


func _physics_process(_delta: float) -> void:
	if bound or not enabled:
		return
	var p := stage_player()
	if p == null or not p.is_active() or not p.input_enabled:
		return
	for a in ["move_left", "move_right", "jump"]:
		if Input.is_action_pressed(a):
			fire(p)
			return


func _on_trigger(p: Player) -> void:
	if p == null:
		p = stage_player()
	if p == null or not p.is_active():
		return
	bound = true
	look.visible = true
	p.orbit = self
	p.velocity = Vector2.ZERO
	_cue("trap")


## One physics frame of the bound Nib, called by the Player in place of his own movement. dir = the side he holds.
func carry(p: Player, dir: int, delta: float) -> void:
	ring.x = clampf(ring.x + dir * slide_speed * delta, slide_range.x, slide_range.y)
	angle += spin * way * delta
	look.position = ring
	var at := ring + Vector2.from_angle(deg_to_rad(angle)) * radius
	if turns < turn_lines.size() and at.x >= turn_lines[turns]:
		turns += 1
		way = -way
		turned.emit(self, turns)
		if turns == turn_lines.size():
			_set_state(State.AFTER)
	p.global_position = to_global(at - BODY)


func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_arc(center, radius, 0.0, TAU, 48, UiTheme.C.gold, 1.0)
		for x in turn_lines:
			draw_line(Vector2(x, 0), Vector2(x, 720), UiTheme.C.gold, 1.0)
