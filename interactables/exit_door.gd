class_name ExitDoor
extends Node2D
## Exit door (GP/Door 30×48). Position = bottom-centre. Reached when the grounded player's
## collider overlaps the door by ≥ 50 % horizontally (|dx| ≤ 15) at the door's floor level.

signal reached(door: ExitDoor)

const TEX := preload("res://art/sprites/props/door.png")
const TEX_OPEN := preload("res://art/sprites/props/door_open.png")
const HALF_W := 15.0

@export var enabled := true
var sprite: Sprite2D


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


func set_open(open: bool) -> void:
	sprite.texture = TEX_OPEN if open else TEX


func overlaps(p: Player) -> bool:
	var feet := p.global_position
	return absf(feet.x - global_position.x) <= HALF_W and absf(feet.y - global_position.y) <= 6.0


func _physics_process(_d: float) -> void:
	if not enabled or not visible:
		return
	var p := get_tree().get_first_node_in_group(&"player") as Player
	if p and p.is_active() and p.is_on_floor() and overlaps(p):
		reached.emit(self)
