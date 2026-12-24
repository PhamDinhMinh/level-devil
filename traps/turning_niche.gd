extends TrapBase
## Batch 16 (Level 046 stage 3; reference L46 S3, R46-3-6): a door in a niche that is open on one side only: a slab, the door on one half of it
## and a wall on the other, up to `head`. When Nib comes in front of the open side, wall and door change places, so that he looks at the wall. It has to
## stand for `hold` s before it can do it again: in that time the other side is open to him.
##   foot         the middle of the slab's upper edge (stage coords); the door stands `half` / 2 to the open side of it
##   half         width of the wall, and of the room for the door
##   head         top of the wall (stage coords)
##   door         the ExitDoor it carries
##   open_side    the side that is open at first
##   reach        in front = up to reach.x pt from the middle, his feet between reach.y pt above the slab and `below` pt under its top
##   turn_time, hold   seconds; hold counts from the moment it begins to turn
## Fires every time it turns (`triggered`). The door cannot be entered while it turns. Harmless.

@export var foot := Vector2(648, 300)
@export var half := 48.0
@export var slab := 48.0
@export var head := 0.0
@export var door: NodePath
@export_range(-1, 1, 2) var open_side := 1
@export var reach := Vector2(200, 200)
@export var below := 30.0
@export var turn_time := 0.3
@export var hold := 3.0

var side := 1                   ## The open side now (while it turns: the one it will be).
var turns := 0
var wall: AnimatableBody2D
var _door: ExitDoor
var _vis: BlockVisual
var _k := 1.0                   ## 1 … −1: where the door stands, in halves of the slab.
var _wait := 0.0


func _build() -> void:
	def_id = &"turning_niche"
	side = open_side
	var base := StaticBody2D.new()
	base.name = "Slab"
	base.collision_layer = 1 << 0
	base.collision_mask = 0
	add_child(base)
	_box(base, slab_rect())
	var bv := BlockVisual.new()
	bv.rect = slab_rect()
	bv.bleed_bottom = 0.0
	add_child(bv)
	wall = AnimatableBody2D.new()
	wall.name = "Wall"
	wall.collision_layer = 1 << 0
	wall.collision_mask = 0
	wall.sync_to_physics = false
	add_child(wall)
	_box(wall, wall_rect())
	_vis = BlockVisual.new()
	_vis.rect = wall_rect()
	_vis.bleed_bottom = 0.0
	wall.add_child(_vis)


func _box(b: CollisionObject2D, r: Rect2) -> void:
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = r.size
	cs.shape = s
	cs.position = r.get_center()
	b.add_child(cs)


func slab_rect() -> Rect2:
	return Rect2(foot - Vector2(half, 0), Vector2(half * 2.0, slab))


## The wall at rest.
func wall_rect() -> Rect2:
	return Rect2(foot.x - (half if open_side > 0 else 0.0), head, half, foot.y - head)


func _restore() -> void:
	side = open_side
	turns = 0
	_wait = 0.0
	_k = side
	_place()
	if _door:
		_door.enabled = true


func _connect_chain() -> void:
	super()
	_door = get_node_or_null(door) as ExitDoor
	_place()


func _place() -> void:
	wall.position.x = (open_side - _k) * half / 2.0
	if _door:
		_door.position.x = foot.x + _k * half / 2.0


func in_front(p: Player) -> bool:
	var d := to_local(p.global_position) - foot
	return d.x * side > 0.0 and absf(d.x) <= reach.x and d.y <= below and d.y >= -reach.y


func _physics_process(delta: float) -> void:
	_wait -= delta
	var p := stage_player()
	if p == null or not p.is_active() or not enabled:
		return
	if _wait <= 0.0 and in_front(p):
		turns += 1
		_wait = hold
		side = -side
		if _door:
			_door.enabled = false
		_cue("trap")
		var t := _tween()
		t.tween_method(_move, _k, float(side), turn_time)
		t.tween_callback(func() -> void:
			if _door:
				_door.enabled = true)
		fire(p)


func _move(k: float) -> void:
	_k = k
	_place()
	var p := stage_player()        # whoever stands in the way of the wall goes out in front of it
	if p == null or not p.is_active():
		return
	var b := p.feet_rect()
	var w := Rect2(to_global(wall_rect().position + wall.position), wall_rect().size)
	if w.grow(-0.5).intersects(b):
		p.global_position.x = w.end.x + b.size.x / 2.0 if side < 0 else w.position.x - b.size.x / 2.0


func _on_trigger(_p: Player) -> void:
	_set_state(State.BEFORE)


func can_hurt() -> bool:
	return false


func dynamic_reach() -> bool:
	return true


func solid_rects() -> Array[Rect2]:
	return [slab_rect(), wall_rect()]


func trigger_rects() -> Array[Rect2]:
	return []
