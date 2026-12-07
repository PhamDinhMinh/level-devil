class_name TriggerZone
extends Area2D
## Invisible trigger on L5 that reports an ACTIVE player entering it. Armed again on rearm().

signal player_entered(player: Player)

@export var rect := Rect2(0, 0, 24, 24)     ## Local rect.
@export var one_shot := true

var armed := true
var fire_count := 0
var _grace := 0     ## Physics frames to ignore after rearm (overlap data is one step stale).


func _ready() -> void:
	collision_layer = 1 << 4
	collision_mask = 1 << 1
	monitorable = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = rect.size
	cs.shape = r
	cs.position = rect.position + rect.size / 2.0
	add_child(cs)
	body_entered.connect(_on_body_entered)
	Game.debug_overlay_changed.connect(func(_on: bool) -> void: queue_redraw())


func _physics_process(_d: float) -> void:
	if _grace > 0:
		_grace -= 1
		return
	# Also fire if the player is already inside when the zone is (re)armed.
	if armed and has_overlapping_bodies():
		for b in get_overlapping_bodies():
			_on_body_entered(b)


func _on_body_entered(b: Node2D) -> void:
	if not armed or _grace > 0 or not (b is Player) or not b.is_active():
		return
	if one_shot:
		armed = false
	fire_count += 1
	player_entered.emit(b)


func rearm() -> void:
	armed = true
	_grace = 2


func _draw() -> void:
	if Game.debug_overlay:
		draw_rect(rect, Color(1, 0.24, 0.96, 0.18))
		draw_rect(rect, UiTheme.C.tech_trigger, false, 1.5)
