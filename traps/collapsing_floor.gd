class_name CollapsingFloor
extends TrapBase
## Trap #05 (Stage 02): identical-looking floor segment. Feet in the trigger band → wait
## shake_time → the segment drops. Restored on reset. The wait shows nothing (no cracks, no wobble)
## unless GameplayPolicy.pre_drop_tells is on (VTC 2026-12-15: no warning before a drop).
## R1.3 HOLE-01 fix: the support collision is switched off on the frame the drop starts, so the
## floor never carries Nib down (before, the AnimatableBody2D fell at Nib's own gravity and kept
## him "on floor" for the whole drop). The falling segment is visual only from that moment.

@export var segment_rect := Rect2(216, 288, 240, 96)
@export var trigger_rect := Rect2(264, 270, 192, 18)
@export var shake_time := 0.25
@export var fall_gravity := 1130.0

var body: AnimatableBody2D
var shape: CollisionShape2D
var _vis: BlockVisual
var _falling := false
var _vy := 0.0


func _build() -> void:
	def_id = &"collapsing_floor"
	body = AnimatableBody2D.new()
	body.name = "Segment"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	body.sync_to_physics = true
	add_child(body)
	shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = segment_rect.size
	shape.shape = s
	shape.position = segment_rect.position + segment_rect.size / 2.0
	body.add_child(shape)
	_vis = BlockVisual.new()
	_vis.rect = segment_rect
	body.add_child(_vis)
	if trigger_rect.size != Vector2.ZERO:     # Phase 4.2: no zone = fired only by a chain (fire_with)
		_add_zone(trigger_rect)


func _restore() -> void:
	_falling = false
	_vy = 0.0
	body.position = Vector2.ZERO
	body.collision_layer = 1 << 0
	_vis.position = Vector2.ZERO
	_vis.set_cracks(false)
	body.visible = true
	shape.set_deferred("disabled", false)


## Memory: the segment keeps its cracks on every retry after its first drop.
func _apply_memory(on: bool) -> void:
	_vis.set_cracks(on and memory_mark)


func _on_trigger(player: Player) -> void:
	_cue("trap")
	if player:
		player.play_surprise()
	var t := _tween()
	if GameplayPolicy.pre_drop_tells and shake_time > 0.0:
		_vis.set_cracks(true)    # legacy tell (off by policy): cracks + a ±2 px wobble
		var steps := 6
		for i in steps:
			t.tween_property(_vis, "position:x", 2.0 if i % 2 == 0 else -2.0, shake_time / steps)
		t.tween_property(_vis, "position:x", 0.0, 0.0)
	elif shake_time > 0.0:
		t.tween_interval(shake_time)   # same timing, no picture change: the floor looks normal until it drops
	t.tween_callback(_start_drop)


## The drop: support goes at once (layer change is immediate, no deferred one-frame lag), the
## visual falls on its own. Nib then falls (after his normal coyote frames).
func _start_drop() -> void:
	body.collision_layer = 0
	_falling = true
	_vy = 0.0


func _physics_process(delta: float) -> void:
	if not _falling:
		return
	_vy += fall_gravity * delta
	body.position.y += _vy * delta
	if body.position.y > 520.0:
		_falling = false
		body.visible = false
		shape.set_deferred("disabled", true)
		_set_state(State.AFTER)

func solid_rects() -> Array[Rect2]:
	return [Rect2(segment_rect.position + position, segment_rect.size)]
