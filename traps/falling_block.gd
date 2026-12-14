class_name FallingBlock
extends TrapBase
## Trap #09 Falling Block / #03 Falling Spikes. An object above drops when the player enters the
## trigger (usually the column under it): shake shake_time → fall under fall_gravity until its
## bottom reaches land_y. The underside is a hazard only while falling.
##   style BLOCK  → solid block; with solid_after it stays as a step (bait, then use it).
##   style SPIKES → a downward spike row; it embeds and disappears on landing.

enum Style { BLOCK, SPIKES }

@export var style: Style = Style.BLOCK
@export var block_rect := Rect2(384, 48, 48, 48)    ## BEFORE rect (world).
@export var land_y := 288.0                          ## Surface it lands on (bottom stops here).
@export var trigger_rect := Rect2()
@export var shake_time := 0.15
@export var fall_gravity := 1600.0
@export var solid_after := true
@export var stone := true            ## BLOCK style: stone look; false = a ceiling slab that looks like terrain.

var body: AnimatableBody2D
var shape: CollisionShape2D
var hazard: Hazard
var _art: Node2D
var _falling := false
var _vy := 0.0


func _build() -> void:
	def_id = &"falling_spikes" if style == Style.SPIKES else &"falling_block"
	body = AnimatableBody2D.new()
	body.name = "Body"
	body.collision_layer = (1 << 0) if style == Style.BLOCK else 0
	body.collision_mask = 0
	body.sync_to_physics = false
	add_child(body)
	shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = block_rect.size
	shape.shape = s
	shape.position = block_rect.position + block_rect.size / 2.0
	body.add_child(shape)
	if style == Style.BLOCK:
		var v := BlockVisual.new()
		v.rect = block_rect
		v.bleed_bottom = 0.0
		v.stone = stone
		_art = v
	else:
		_art = Node2D.new()
		var n := maxi(1, int(block_rect.size.x / 24.0))
		for i in n:
			var sp := Sprite2D.new()
			sp.texture = preload("res://art/sprites/props/spike.png")
			sp.centered = false
			sp.flip_v = true
			sp.scale = Vector2(3, 3)
			sp.position = Vector2(block_rect.position.x + i * 24, block_rect.end.y - 12)
			_art.add_child(sp)
	body.add_child(_art)
	hazard = Hazard.new()
	hazard.rect = Rect2(block_rect.position + Vector2(3, block_rect.size.y - 8), Vector2(block_rect.size.x - 6, 8))
	body.add_child(hazard)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _restore() -> void:
	_falling = false
	_vy = 0.0
	body.position = Vector2.ZERO
	_art.position = Vector2.ZERO
	body.visible = true
	hazard.active = false
	shape.set_deferred("disabled", style != Style.BLOCK)


func _on_trigger(_player: Player) -> void:
	_cue("trap")
	var t := _tween()
	for i in 4:
		t.tween_property(_art, "position:x", 2.0 if i % 2 == 0 else -2.0, shake_time / 4.0)
	t.tween_property(_art, "position:x", 0.0, 0.0)
	t.tween_callback(func() -> void:
		_falling = true
		hazard.active = true)


func _physics_process(delta: float) -> void:
	if not _falling:
		return
	_vy += fall_gravity * delta
	var stop := land_y - block_rect.end.y
	body.position.y = minf(body.position.y + _vy * delta, stop)
	_crush_check()
	if body.position.y >= stop:
		_falling = false
		hazard.active = false
		if style == Style.SPIKES or not solid_after:
			body.visible = false
			shape.set_deferred("disabled", true)
		Audio.play("land")
		_set_state(State.AFTER)


## R3: a solid block that comes down on Nib crushes him. The 8 pt hazard strip alone can step past
## the hurtbox at a fast fall (002·4: 240 pt in 0.3 s), and the moved body would then push Nib into
## the floor and leave him stuck there alive (softlock). Any overlap of the falling body with his
## collider is a crush.
func _crush_check() -> void:
	if style != Style.BLOCK:
		return
	var p := stage_player()
	if p == null or not p.is_active():
		return
	var cs := p.tuning.collider_size
	var pr := Rect2(p.global_position - Vector2(cs.x / 2.0, cs.y), cs).grow(-1.0)
	var br := Rect2(global_position + block_rect.position + body.position, block_rect.size)
	if pr.intersects(br):
		p.die(&"crush")


## Memory: the slot the block fell from keeps a dashed outline.
func memory_shapes() -> Array[Dictionary]:
	return [{"outline": block_rect.grow(-1.0)}]


func after_rects() -> Array[Rect2]:
	if style != Style.BLOCK or not solid_after:
		return []
	return [Rect2(Vector2(block_rect.position.x, land_y - block_rect.size.y) + position, block_rect.size)]


func current_rect() -> Rect2:
	return Rect2(block_rect.position + body.position, block_rect.size)

func solid_rects() -> Array[Rect2]:
	return [Rect2(block_rect.position + position, block_rect.size)] if style == Style.BLOCK else [] as Array[Rect2]
