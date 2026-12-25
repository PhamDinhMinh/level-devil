class_name SandDoor
extends TrapBase
## Batch 17 (Level 046 "Sinking Feeling", R46-0-10, our own design): the stage's exit door (an ExitDoor node of the stage, `door`) standing in a bed
## of sand. On a post it stands still (the post is a piece of stone the sand hides); once the trap fires the post drops `post_drop` pt in
## `post_time` s and the door stands on sand: it sinks `door_sink` pt/s and rides the bed's flow. It can be entered while at least `out_min` pt of
## it are out of the sand; what is under the surface is covered by the sand (the bed draws over it), so a door under the surface is not seen at
## all. Without a post the door stands on the sand from the start of every life (it sinks from the first frame he has control).
##   door          the ExitDoor (a sibling, "../Exit"; give it enter_airborne, his feet are under the surface)
##   bed           the SandBed it stands in
##   post          rect of the stone post under it (ZERO = none); solid, drawn as terrain under the sand
##   post_drop / post_time   how the post goes when the trap fires (fire_with / a zone)
##   door_sink     pt/s the door sinks once nothing holds it; out_min: pt of door that must be out of the sand for him to enter it
## Deterministic; no tell: the post drops when its signal comes, with the door on it.

const DOOR_H := 48.0

@export var door: NodePath
@export var bed: NodePath
@export var post := Rect2()
@export var post_drop := 36.0
@export var post_time := 0.15
@export var door_sink := 24.0
@export var out_min := 24.0
@export var fixed := false              ## the door stands on terrain that never moves (046·5: a ledge the sand rises over); only `out` counts

var afloat := false                 ## nothing holds it: it sinks and drifts
var _door: ExitDoor
var _home := Vector2.ZERO
var _bed: SandBed
var _post_body: StaticBody2D
var _post_vis: BlockVisual


func _build() -> void:
	def_id = &"sand_door"
	if post.size != Vector2.ZERO:
		_post_body = StaticBody2D.new()
		_post_body.name = "Post"
		_post_body.collision_layer = 1 << 0
		_post_body.collision_mask = 0
		var cs := CollisionShape2D.new()
		var shp := RectangleShape2D.new()
		shp.size = post.size
		cs.shape = shp
		cs.position = post.size / 2.0
		_post_body.add_child(cs)
		_post_vis = BlockVisual.new()
		_post_vis.rect = Rect2(Vector2.ZERO, post.size)
		_post_vis.bleed_bottom = 0.0
		_post_body.add_child(_post_vis)
		_post_body.position = post.position
		add_child(_post_body)
		_post_vis.z_index = 0               # under the sand (z 1)


func _restore() -> void:
	_link()
	if _door:
		if _home == Vector2.ZERO:
			_home = _door.position
		_door.position = _home
		_door.visible = true
		_door.enabled = true
	afloat = post.size == Vector2.ZERO and not fixed
	if _post_body:
		_post_body.position = post.position
		if _post_body.is_inside_tree():
			PhysicsServer2D.body_set_state(_post_body.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, _post_body.global_transform)
	_update_door()


func _link() -> void:
	if _door == null:
		_door = get_node_or_null(door) as ExitDoor
	if _bed == null:
		_bed = get_node_or_null(bed) as SandBed


func _on_trigger(_p: Player) -> void:
	_link()
	if _post_body == null or _door == null:
		afloat = not fixed
		_set_state(State.AFTER)
		return
	_cue("trap")
	var t := _tween()
	t.tween_method(func(k: float) -> void:
		_post_body.position = post.position + Vector2(0, post_drop * k)
		_door.position = _home + Vector2(0, post_drop * k), 0.0, 1.0, maxf(0.01, post_time))
	t.tween_callback(func() -> void:
		afloat = true
		_set_state(State.AFTER))


func _physics_process(delta: float) -> void:
	if not enabled:
		return
	_link()
	var p := stage_player()
	if afloat and p and p.is_active() and p.input_enabled and _bed and _door:
		_door.position.y += door_sink * delta
		_door.position.x += _bed.flow_now * delta
	_update_door()


## How much of the door stands out of the sand decides whether it can be entered and whether it is drawn at all.
func _update_door() -> void:
	if _door == null:
		return
	var out := door_out()
	_door.enabled = out >= out_min
	_door.visible = out > 0.0


## pt of the door out of the sand.
func door_out() -> float:
	if _door == null:
		return DOOR_H
	return DOOR_H - (_door.position.y - (_bed.level if _bed else INF))


func solid_rects() -> Array[Rect2]:
	return [post] if post.size != Vector2.ZERO else []


func can_hurt() -> bool:
	return false
