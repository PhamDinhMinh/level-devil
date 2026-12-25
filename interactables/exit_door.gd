class_name ExitDoor
extends Node2D
## Exit door (GP/Door 30×48). Position = bottom-centre. Reached when the grounded player's
## collider overlaps the door by ≥ 50 % horizontally (|dx| ≤ 15) at the door's floor level.
## Phase 4.3 enter_airborne (reference L12 flight, L11 S5 saw ride; default off): also reached on overlap in
## the air or riding above the floor: ≥ 50 % horizontally and Nib's collider overlapping the door's height.

signal reached(door: ExitDoor)

const TEX := preload("res://art/sprites/props/door.png")
const TEX_OPEN := preload("res://art/sprites/props/door_open.png")
const HALF_W := 15.0

@export var enabled := true
@export var enter_airborne := false
## Batch 11 (reference L41 S2, S4): the door hangs upside down from an underside; its position is then the middle of its top, on that underside.
var ceiling := false
## Batch 20 (Level 049·5): the door is shut (takes nobody, drawn dark) while any of these ghosts (traps/ghost.gd) is in the room or still to come
## this life, and opens open_delay s after the last one has faded. Empty = an ordinary door.
@export var shut_while: Array[NodePath] = []
@export var open_delay := 0.3
const SHUT_TINT := Color(0.45, 0.45, 0.5, 1.0)
var _open_wait := 0
var sprite: Sprite2D
var visitor: Player        ## Batch 10: the Nib who came in last (a stage may have several, any of them will do).
## Batch 19 (Level 048): a mirage door (traps/mirage.gd `door`) is not there while hidden: not drawn, takes nobody. Set by the Mirage every frame it changes.
var mirage_hidden := false


func _ready() -> void:
	add_to_group(&"stage_resettable")
	sprite = Sprite2D.new()
	sprite.texture = TEX
	sprite.centered = false
	sprite.scale = Vector2(3, 3)
	sprite.position = Vector2(-15, -48)
	add_child(sprite)


func reset() -> void:
	set_open(false)
	_open_wait = 0
	if sprite:
		sprite.self_modulate = Color.WHITE


## The picture at k of its size, around its foot line.
func show_at(k: float, hangs: bool) -> void:
	ceiling = hangs
	sprite.flip_v = hangs
	sprite.visible = k > 0.0
	sprite.scale = Vector2(3, 3) * k
	sprite.position = Vector2(-15.0 * k, 0.0 if hangs else -48.0 * k)


func set_open(open: bool) -> void:
	sprite.texture = TEX_OPEN if open else TEX


func overlaps(p: Player) -> bool:
	var feet := p.global_position
	return absf(feet.x - global_position.x) <= HALF_W and absf(feet.y - global_position.y) <= 6.0 and p.is_flipped() == ceiling


## enter_airborne: the collider overlaps the door picture (≥ 50 % horizontally, any part of its height).
func overlaps_body(p: Player) -> bool:
	var f := p.feet_rect()
	return absf(p.global_position.x - global_position.x) <= HALF_W \
		and f.position.y < global_position.y and f.end.y > global_position.y - 48.0


## Batch 20: true while the door takes nobody because a ghost is (or is still to be) in the room.
func is_shut() -> bool:
	if shut_while.is_empty():
		return false
	for np in shut_while:
		var g := get_node_or_null(np)
		if g and g.has_method(&"pending") and g.pending():
			return true
	return _open_wait > 0


func _physics_process(_d: float) -> void:
	if not enabled or not visible:
		return
	if not shut_while.is_empty():
		var any := false
		for np in shut_while:
			var g := get_node_or_null(np)
			any = any or (g != null and g.has_method(&"pending") and g.pending())
		if any:
			_open_wait = int(round(open_delay * 60.0))
		elif _open_wait > 0:
			_open_wait -= 1
		var shut := any or _open_wait > 0
		sprite.self_modulate = SHUT_TINT if shut else Color.WHITE
		if shut:
			return
	# Batch 20: the door asks its own Stage for the Nibs (a test may hold a stage that is being freed, whose player is still in the group).
	var own: Node = get_parent()
	while own and not (own is Stage):
		own = own.get_parent()
	var p := (own as Stage).player if own else get_tree().get_first_node_in_group(&"player") as Player
	if p == null:
		return
	var st := p.get_parent() as Stage
	for q: Player in (st.nibs() if st else [p]):
		if q.is_active() and ((q.is_on_floor() and overlaps(q)) or (enter_airborne and overlaps_body(q))):
			visitor = q
			reached.emit(self)
			return


## Batch 19 (Level 048): hidden by a Mirage: not drawn, not enterable; back as it was when the mirage lets it.
func set_mirage_hidden(on: bool) -> void:
	mirage_hidden = on
	visible = not on
	enabled = not on
