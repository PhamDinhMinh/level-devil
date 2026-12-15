class_name DisappearingPlatform
extends TrapBase
## Trap #11: a platform that blinks blink_count times (blink_time each) after the player lands on
## it, then vanishes. gone_time > 0 brings it back and re-arms (cyclic); < 0 keeps it gone.
## The blink is the readable tell, so it is never shorter than 2 × 0.1 s.

@export var platform_rect := Rect2(360, 216, 96, 24)
@export var blink_count := 3
@export var blink_time := 0.15
@export var gone_time := 1.0
@export var trigger_rect := Rect2()     ## Empty → a band on the platform's top surface.

var body: StaticBody2D
var shape: CollisionShape2D
var _vis: BlockVisual


func _build() -> void:
	def_id = &"disappearing_platform"
	body = StaticBody2D.new()
	body.name = "Platform"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	add_child(body)
	shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = platform_rect.size
	shape.shape = s
	shape.position = platform_rect.position + platform_rect.size / 2.0
	body.add_child(shape)
	_vis = BlockVisual.new()
	_vis.rect = platform_rect
	_vis.bleed_bottom = 0.0
	add_child(_vis)
	var tr := trigger_rect
	if tr.size == Vector2.ZERO:
		tr = Rect2(platform_rect.position + Vector2(0, -8), Vector2(platform_rect.size.x, 8))
	_add_zone(tr)


func _restore() -> void:
	_vis.visible = true
	_vis.modulate.a = 1.0
	shape.set_deferred("disabled", false)


func _on_trigger(player: Player) -> void:
	var t := _tween()
	_announce_before("creak", player)
	if tells():
		for i in blink_count:
			t.tween_property(_vis, "modulate:a", 0.25, maxf(blink_time, 0.1) / 2.0)
			t.tween_property(_vis, "modulate:a", 1.0, maxf(blink_time, 0.1) / 2.0)
	elif blink_count > 0:
		t.tween_interval(blink_count * maxf(blink_time, 0.1))   # VTC: the blink's time, no blink
	_announce_after(t, "creak", player)
	t.tween_callback(func() -> void:
		_vis.visible = false
		shape.set_deferred("disabled", true)
		_set_state(State.AFTER))
	if gone_time > 0.0:
		t.tween_interval(gone_time)
		t.tween_callback(func() -> void:
			_restore()
			_set_state(State.BEFORE)
			for z in _zones():
				z.rearm())


func is_solid() -> bool:
	return not shape.disabled

func solid_rects() -> Array[Rect2]:
	return [Rect2(platform_rect.position + position, platform_rect.size)]


## VTC: the wait between the trigger and the motion (shown as nothing while tells are off).
func pre_motion_time() -> float:
	return blink_count * maxf(blink_time, 0.1)
