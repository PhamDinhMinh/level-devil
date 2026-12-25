class_name TriggerZone
extends Area2D
## Invisible trigger on L5 that reports an ACTIVE player entering it. Armed again on rearm().
##
## Phase 4.0: optional conditions on the player, checked every physics frame while the player is
## inside, so a zone can react to the player's *verb* and not only to position:
##   require  ANY       — inside the zone (Level 001 behaviour, default)
##            GROUNDED  — inside and standing
##            AIRBORNE  — inside and in the air
##            JUMP      — the player pressed jump this frame or the previous one while inside
##   require_dir  0 any · +1 moving right · −1 moving left (velocity.x sign, |vx| > 1 pt/s).
##            −1 on a zone the player has already passed = a "return-triggered" trap.
## R3 (World 01 redesign):
##   LANDED     inside and landed (airborne → floor) this frame or the previous one
##   max_speed  ≥ 0: only while |velocity.x| < max_speed (a standing hop, a stop on a pillar)
##   on_exit    fire when the player LEAVES the zone instead of entering it (a first move)
## Phase 4.3 (gravity flip, reference L13): GROUNDED is "standing", on a floor or, flipped, on an underside.
##   FLOOR      inside and standing on a floor with normal gravity
##   CEILING    inside and standing on an underside with the gravity flipped (Player.on_ceiling()), or hanging under it by ControlRule.phys_rise

signal player_entered(player: Player)

enum Require { ANY, GROUNDED, AIRBORNE, JUMP, LANDED, FLOOR, CEILING }

@export var rect := Rect2(0, 0, 24, 24)     ## Local rect.
@export var one_shot := true
@export var require: Require = Require.ANY
@export_range(-1, 1) var require_dir := 0
@export var max_speed := -1.0
@export var on_exit := false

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
	body_exited.connect(_on_body_exited)
	Game.debug_overlay_changed.connect(func(_on: bool) -> void: queue_redraw())


func _physics_process(_d: float) -> void:
	if _grace > 0:
		_grace -= 1
		return
	# Also fire if the player is already inside when the zone is (re)armed, or when a condition
	# (jump, direction, airborne) becomes true while the player stays inside.
	if armed and not on_exit and has_overlapping_bodies():
		for b in get_overlapping_bodies():
			_on_body_entered(b)


func _on_body_exited(b: Node2D) -> void:
	if on_exit:
		_fire(b)


func _on_body_entered(b: Node2D) -> void:
	if on_exit:
		return
	_fire(b)


func _fire(b: Node2D) -> void:
	if b is GhostBody:      # Batch 20 (Level 049·3): a ghost that presses counts as a Nib; the zone fires with no player
		if not armed or _grace > 0 or not (b as GhostBody).is_pressing() or not (b as GhostBody).meets(require) or (require_dir != 0 and not (b as GhostBody).goes(require_dir)):
			return
		if one_shot:
			armed = false
		fire_count += 1
		player_entered.emit(null)
		return
	if not armed or _grace > 0 or not (b is Player) or not b.is_active():
		return
	if not conditions_met(b):
		return
	if one_shot:
		armed = false
	fire_count += 1
	player_entered.emit(b)


func conditions_met(p: Player) -> bool:
	match require:
		Require.GROUNDED:
			if not p.is_on_floor():
				return false
		Require.AIRBORNE:
			if p.is_on_floor():
				return false
		Require.JUMP:
			if Engine.get_physics_frames() - p.last_jump_frame > 1:
				return false
		Require.LANDED:
			if not p.is_on_floor() or Engine.get_physics_frames() - p.last_land_frame > 1:
				return false
		Require.FLOOR:
			if not p.is_on_floor() or p.is_flipped():
				return false
		Require.CEILING:
			if not p.on_ceiling() and not (p.rise_accel > 0.0 and p.is_hanging()):
				return false
	if max_speed >= 0.0 and absf(p.velocity.x) >= max_speed:
		return false
	if require_dir != 0:
		if absf(p.velocity.x) <= 1.0 or signf(p.velocity.x) != float(require_dir):
			return false
	return true


func rearm() -> void:
	armed = true
	_grace = 2


func _draw() -> void:
	if Game.debug_overlay:
		draw_rect(rect, Color(1, 0.24, 0.96, 0.18))
		draw_rect(rect, UiTheme.C.tech_trigger, false, 1.5)
