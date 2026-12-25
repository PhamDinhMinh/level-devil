class_name FamilyDoor
extends TrapBase
## Rework of Level 049·5 "Family Reunion" (docs/BATCH_17_20_REWORK_BUILD.md §3). The door is shut to a stranger: it opens when one of his former lives (`family`, Ghost traps
## with after = WAIT) stands beside it. When he comes within `near` of it the one nearest the door goes in and takes it along to `other`, at the far end of the room;
## the others stop being friendly (Ghost.hunt). When he comes near the door there (`near_other`), the one inside comes out at him; then the door is an ordinary door.
##   clamp        a switch: while somebody stands on it the door cannot be carried off, and lets him in. Two clamps come out of the floor beside the door
##   nub          the picture of that switch

signal carried_off
signal came_out

@export var door: NodePath
@export var family: Array[NodePath] = []
@export var other := Vector2.ZERO
@export var near := 170.0
@export var near_other := 260.0
@export var clamp := Rect2()
@export var nub := Rect2()

enum Act { SHUT, OPEN, CARRIED, THERE, FREE }
var act: Act = Act.SHUT
var clamped := false
var thief: Ghost
var exit: ExitDoor
var _home := Vector2.ZERO
var _wait := 0.0
var _nub_vis: BlockVisual
var _jaws: Array[BlockVisual] = []


func _build() -> void:
	def_id = &"family_door"
	process_physics_priority = LifeRecorder.PRIORITY + 2
	exit = get_node_or_null(door) as ExitDoor
	if exit:
		_home = exit.position
	_nub_vis = BlockVisual.new()
	_nub_vis.rect = nub
	_nub_vis.nub = true
	_nub_vis.switch = true
	_nub_vis.nub_base = Vector2(0, 1)
	add_child(_nub_vis)
	_nub_vis.z_index = 0
	for side: float in [-1.0, 1.0]:
		var v := BlockVisual.new()
		v.rect = Rect2(_home.x + side * 24.0 - 6.0, _home.y - 24.0, 12, 24)
		v.stone = true
		v.bleed_bottom = 0.0
		v.position.y = 24.0
		add_child(v)
		v.z_index = 0
		_jaws.append(v)


func _restore() -> void:
	act = Act.SHUT
	clamped = false
	thief = null
	_wait = 0.0
	if exit:
		exit.position = _home
		exit.visible = true
		exit.enabled = false
		if exit.sprite:
			exit.sprite.self_modulate = ExitDoor.SHUT_TINT
			exit.set_open(false)
	_nub_vis.position.y = 0.0
	for v in _jaws:
		v.position.y = 24.0
		v.visible = false


func _ghosts() -> Array[Ghost]:
	var out: Array[Ghost] = []
	for np in family:
		var g := get_node_or_null(np) as Ghost
		if g:
			out.append(g)
	return out


func _on_clamp(p: Player) -> bool:
	if p.is_on_floor() and clamp.has_point(p.global_position - Vector2(0, 1)):
		return true
	return _ghosts().any(func(g: Ghost) -> bool: return g.is_pressing() and clamp.has_point(g.feet - Vector2(0, 1)))


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not p.is_active() or exit == null:
		return
	var pressed := _on_clamp(p)
	_nub_vis.position.y = 6.0 if pressed else 0.0
	if pressed != clamped and act <= Act.OPEN:
		_cue("creak")
	clamped = pressed and act <= Act.OPEN
	for v in _jaws:
		v.position.y = move_toward(v.position.y, 0.0 if clamped else 24.0, 200.0 * delta)
		v.visible = v.position.y < 24.0
	var d := absf(p.global_position.x - exit.position.x)
	match act:
		Act.SHUT, Act.OPEN:
			var here := _ghosts().filter(func(g: Ghost) -> bool: return g.is_waiting() or g.stays)
			act = Act.OPEN if not here.is_empty() else Act.SHUT
			exit.enabled = act == Act.OPEN and clamped
			exit.sprite.self_modulate = Color.WHITE if act == Act.OPEN else ExitDoor.SHUT_TINT
			var line := here.filter(func(g: Ghost) -> bool: return not g.stays)
			if act == Act.OPEN and not clamped and d < near and not line.is_empty():
				line.sort_custom(func(a: Ghost, b: Ghost) -> bool: return absf(a.feet.x - _home.x) < absf(b.feet.x - _home.x))
				thief = line[0]
				fire(p)
				_cue("door")
				exit.set_open(true)
				thief.hide_in()
				_wait = 0.2
				act = Act.CARRIED
				for i in range(1, line.size()):
					(line[i] as Ghost).hunt(0.35 + 0.25 * i)
		Act.CARRIED:
			_wait -= delta
			if _wait <= 0.0:
				exit.set_open(false)
				exit.position = other
				act = Act.THERE
				carried_off.emit()
		Act.THERE:
			if d < near_other:
				exit.set_open(true)
				thief.come_out(other)
				act = Act.FREE
				_wait = 0.35
				came_out.emit()
		Act.FREE:
			_wait -= delta
			if _wait <= 0.0:
				exit.enabled = true
				exit.set_open(false)


func dynamic_reach() -> bool:
	return true


func reads_a_stop() -> bool:
	return true
