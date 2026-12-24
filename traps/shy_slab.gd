extends TrapBase
## Batch 16 (Level 046 stage 4; reference L46 S4, R46-4-12): a slab with the door on it in a hollow that is wider than the slab. What it leaves open is a hole.
##   He comes over the rim: it goes to the end of the hollow that is farther from him.
##   He jumps, on the rim or in the hollow: it changes ends. So the door runs away from whoever jumps to it, and comes to whoever jumps on the spot.
##   left, right, top   the hollow and the upper edge of the slab (stage coords); size = the slab
##   rim_y              from this height upwards he is on the rim; he has to have been lower than `under_y` before the rim counts as a new arrival
##   door               the ExitDoor it carries; it cannot be entered on the way
## Fires every time it goes. Harmless: it pushes, it does not crush.

@export var left := 528.0
@export var right := 768.0
@export var top := -768.0
@export var size := Vector2(108, 48)
@export var outer := 48.0
@export var rim_y := -816.0
@export var under_y := -760.0
@export var speed := 440.0
@export var door: NodePath

var slab: AnimatableBody2D
var goal := 0.0                 ## x of its left end, where it goes to.
var changes := 0
var _new := true                ## He comes from below.
var _door: ExitDoor
var _vis: BlockVisual


func _build() -> void:
	def_id = &"shy_slab"
	slab = AnimatableBody2D.new()
	slab.name = "Slab"
	slab.collision_layer = 1 << 0
	slab.collision_mask = 0
	slab.sync_to_physics = false
	add_child(slab)
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = size
	cs.shape = s
	cs.position = size / 2.0
	slab.add_child(cs)
	_vis = BlockVisual.new()
	_vis.rect = Rect2(Vector2.ZERO, size)
	_vis.bleed_bottom = 0.0
	slab.add_child(_vis)


func _restore() -> void:
	_new = true
	changes = 0
	goal = (left + right - size.x) / 2.0
	slab.position = Vector2(goal, top)
	_carry()


func _connect_chain() -> void:
	super()
	_door = get_node_or_null(door) as ExitDoor
	_carry()
	var p := stage_player()
	if p and not p.jumped.is_connected(_jumped):
		p.jumped.connect(_jumped)


func moving() -> bool:
	return not is_equal_approx(slab.position.x, goal)


## −1 = at the left end, 1 = at the right one, 0 = in the middle (nobody has been here).
func end() -> int:
	return int(signf(goal - (left + right - size.x) / 2.0))


func _carry() -> void:
	if _door:
		_door.position = slab.position + Vector2(size.x / 2.0, 0)
		_door.enabled = not moving()


func _go(to: int) -> void:
	var x := left if to < 0 else right - size.x
	if is_equal_approx(x, goal):
		return
	goal = x
	changes += 1
	_cue("trap")
	fire(stage_player())


func _here(at: Vector2) -> bool:
	return at.x > left - outer - 12.0 and at.x < right + outer + 12.0 and at.y <= top + 2.0


func _jumped() -> void:
	var p := stage_player()
	if enabled and not _new and p and p.is_active() and _here(to_local(p.global_position)):
		_go(-end())


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not p.is_active():
		return
	var at := to_local(p.global_position)
	if at.y > under_y:
		_new = true
	elif _new and p.is_on_floor() and _here(at):
		_new = false
		_go(1 if at.x < (left + right) / 2.0 else -1)
	if not moving():
		return
	slab.position.x = move_toward(slab.position.x, goal, speed * delta)
	_carry()
	_make_way(p)


## Whoever is beside it goes along in front of it; at the wall he is let through below it, or lands on it if he is nearly over it.
func _make_way(p: Player) -> void:
	var r := Rect2(to_global(slab.position), size)
	var f := p.feet_rect()
	if not r.grow(-0.5).intersects(f):
		return
	if f.end.y <= r.position.y + 20.0:
		p.global_position.y = r.position.y - 0.1
		return
	var x := r.position.x - f.size.x / 2.0 - 0.1 if goal < r.position.x else r.end.x + f.size.x / 2.0 + 0.1
	if x - f.size.x / 2.0 >= to_global(Vector2(left, 0)).x and x + f.size.x / 2.0 <= to_global(Vector2(right, 0)).x:
		p.global_position.x = x
	else:
		p.global_position.y = r.end.y + f.size.y + 0.1


func _on_trigger(_p: Player) -> void:
	_set_state(State.BEFORE)


func can_hurt() -> bool:
	return false


func dynamic_reach() -> bool:
	return true


func floor_only_rects() -> Array[Rect2]:
	return [Rect2(Vector2((left + right - size.x) / 2.0, top), size)]
