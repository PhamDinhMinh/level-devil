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
const SHUT_TINT := Color(0.45, 0.45, 0.5, 1.0)      ## Level 049·5 (traps/family_door.gd): a door that takes nobody is drawn dark.
var sprite: Sprite2D
var visitor: Player        ## Batch 10: the Nib who came in last (a stage may have several, any of them will do).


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


func _physics_process(_d: float) -> void:
	if not enabled or not visible:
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
