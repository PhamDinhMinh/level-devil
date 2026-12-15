class_name NervousFloor
extends TrapBase
## Tutorial troll (Stage 01): a floor tile that wobbles 0.15 s and sinks 12 pt. Harmless.
## recover_after >= 0: the tile rises back to floor level that many seconds after it sank
## (recover_time to rise, carrying a rider). A dip that stays would leave a 12 pt edge the player
## cannot walk up, so a walk-through dip (batch 1: L001 s01, s05) must recover.
## R1.3 HOLE-03: the visual and the collision always move together (one body), so what the player
## sees is what holds him. The 12 pt dip reads like a hole that does not drop Nib, so R2 decides
## per stage: remove it, or set `drop` to turn it into a real drop:
##   drop               after the wobble, the support goes at once (as collapsing_floor) and the
##                      tile falls away as a visual; Nib falls. sink / recover are then unused.

@export var tile_rect := Rect2(696, 288, 48, 96)
@export var trigger_rect := Rect2(672, 192, 24, 96)
@export var sink := 12.0
@export var wobble_time := 0.15
@export var recover_after := -1.0
@export var recover_time := 0.12
@export var drop := false
@export var fall_gravity := 1130.0

var body: AnimatableBody2D
var _vis: Node2D
var _shape: CollisionShape2D
var _falling := false
var _vy := 0.0


func _build() -> void:
	def_id = &"nervous_floor"
	body = AnimatableBody2D.new()
	body.name = "Tile"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	body.sync_to_physics = true
	add_child(body)
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = tile_rect.size
	cs.shape = s
	cs.position = tile_rect.position + tile_rect.size / 2.0
	body.add_child(cs)
	_shape = cs
	_vis = BlockVisual.new()
	_vis.rect = tile_rect
	body.add_child(_vis)
	_add_zone(trigger_rect)


func _restore() -> void:
	body.position = Vector2.ZERO
	_vis.position = Vector2.ZERO
	body.collision_layer = 1 << 0
	body.visible = true
	_shape.set_deferred("disabled", false)
	_falling = false
	_vy = 0.0


func _on_trigger(player: Player) -> void:
	var t := _tween()
	_announce_before("creak", player, true)
	_wobble_or_wait(t, _vis, wobble_time, 3, 0.01)   # VTC: tells off → the same wait, no wobble
	_announce_after(t, "creak", player, true)
	if drop:
		t.tween_callback(_start_drop)
		return
	t.tween_property(body, "position:y", sink, 0.12)
	if recover_after >= 0.0:
		t.tween_interval(recover_after)
		t.tween_property(body, "position:y", 0.0, recover_time)
	t.tween_callback(func() -> void: _set_state(State.AFTER))


## HOLE-03 drop: support off on this frame (immediate layer change), the tile falls as a visual.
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
		_shape.set_deferred("disabled", true)
		_set_state(State.AFTER)


## True while the tile can hold the player (tests: what is seen is what holds).
func supports() -> bool:
	return body.collision_layer != 0 and not _shape.disabled


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_rect(tile_rect, UiTheme.C.tech_collision, false, 1.5)

func solid_rects() -> Array[Rect2]:
	return [Rect2(tile_rect.position + position, tile_rect.size)]


## VTC: the wait between the trigger and the motion (shown as nothing while tells are off).
func pre_motion_time() -> float:
	return maxf(wobble_time, 0.0) + 0.01
