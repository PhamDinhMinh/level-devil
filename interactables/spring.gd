class_name Spring
extends Node2D
## Spring (GP/Spring 24×18), a solid bounce pad. Position = bottom-centre.
## Landing on top launches the player with tuning.spring_velocity (not cut by releasing jump).
## Solid (L1) so walking into it does NOT launch: in Stage 05 the player must choose to land on it
## (a running jump over it carries the player into the fake exit — the intended troll).

const TEX := preload("res://art/sprites/props/spring.png")
const TEX_PRESSED := preload("res://art/sprites/props/spring_compressed.png")
const SIZE := Vector2(24, 18)

var sprite: Sprite2D
var launch_count := 0
var _cooldown := 0.0


func _ready() -> void:
	add_to_group(&"stage_resettable")
	var body := StaticBody2D.new()
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = SIZE
	cs.shape = r
	cs.position = Vector2(0, -SIZE.y / 2.0)
	body.add_child(cs)
	add_child(body)
	sprite = Sprite2D.new()
	sprite.texture = TEX
	sprite.centered = false
	sprite.scale = Vector2(3, 3)
	sprite.position = Vector2(-12, -18)
	add_child(sprite)


func top_y() -> float:
	return global_position.y - SIZE.y


func is_standing_on(p: Player) -> bool:
	return p.is_on_floor() and absf(p.global_position.y - top_y()) <= 2.0 \
		and absf(p.global_position.x - global_position.x) < SIZE.x / 2.0 + p.tuning.collider_size.x / 2.0


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	var p := get_tree().get_first_node_in_group(&"player") as Player
	if p and p.is_active() and is_standing_on(p):
		p.launch(p.tuning.spring_velocity)
		launch_count += 1
		_cooldown = 0.15
		Audio.play("spring")
		sprite.texture = TEX_PRESSED
		get_tree().create_timer(0.1, false, true).timeout.connect(func() -> void:
			if is_instance_valid(sprite):
				sprite.texture = TEX)


func reset() -> void:
	_cooldown = 0.0
	sprite.texture = TEX
