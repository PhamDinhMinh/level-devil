class_name HeldPiece
extends TrapBase
## Rework of Level 049 (docs/BATCH_17_20_REWORK_BUILD.md §3): a piece of the terrain that is there or away as long as somebody stands on its switch: Nib,
## or a ghost that presses (traps/ghost.gd). The switch is the one of the whole game (SunsetMint.draw_switch), pressed it sinks 6.
##   rect         the piece, solid while it is at home
##   plate        whoever has his feet in it holds the switch
##   nub          the picture of the switch (24 × 12 on a floor); empty = none
##   away         where the picture goes while the piece is gone (a bridge falls, a gate sinks)
##   held_away    false = holding keeps it at home (a bridge); true = holding sends it away (a gate)
##   go_time      s of that way; it stops holding at once, and holds again when it is back and nobody stands in it
##   linger       s it still counts as held after the last one has left

signal changed(piece: HeldPiece, home: bool)

@export var rect := Rect2()
@export var plate := Rect2()
@export var nub := Rect2()
@export var away := Vector2(0, 240)
@export var held_away := false
@export var go_time := 0.2
@export var linger := 0.0

var home := true
var held := false
var body: AnimatableBody2D
var shape: CollisionShape2D
var vis: BlockVisual
var nub_vis: BlockVisual
var _k := 0.0                 ## 0 = at home, 1 = away
var _left := 0.0


func _build() -> void:
	def_id = &"held_piece"
	process_physics_priority = LifeRecorder.PRIORITY + 1
	body = AnimatableBody2D.new()
	body.name = "Body"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	body.sync_to_physics = false
	add_child(body)
	shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = rect.size
	shape.shape = s
	shape.position = rect.get_center()
	body.add_child(shape)
	vis = BlockVisual.new()
	vis.rect = rect
	vis.bleed_moving = false
	body.add_child(vis)
	vis.z_index = 0               # after add_child (BlockVisual._ready): the terrain hides what has sunk into it
	if nub.has_area():
		nub_vis = BlockVisual.new()
		nub_vis.rect = nub
		nub_vis.nub = true
		nub_vis.switch = true
		nub_vis.nub_base = Vector2(0, 1)
		add_child(nub_vis)
		nub_vis.z_index = 0


func _restore() -> void:
	held = not held_away          # at rest the piece is at home: who holds it is asked in the first frame of the life
	home = true
	_k = 0.0
	_left = 0.0
	body.position = Vector2.ZERO
	shape.set_deferred("disabled", false)
	if nub_vis:
		nub_vis.position = Vector2.ZERO


## Somebody stands on it now.
func someone() -> bool:
	var st := stage_node()
	if st == null:
		return false
	for p in st.nibs():
		if p.is_active() and p.is_on_floor() and plate.has_point(p.global_position - Vector2(0, 1)):
			return true
	for t in st.traps():
		if t is Ghost and (t as Ghost).is_pressing() and plate.has_point((t as Ghost).feet - Vector2(0, 1)):
			return true
	return false


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not p.is_active():
		return
	var now := someone()
	_left = linger if now else maxf(0.0, _left - delta)
	held = now or _left > 0.0
	if nub_vis:
		nub_vis.position.y = 6.0 if now else 0.0
	var want_home := held != held_away
	if want_home != home:
		home = want_home
		_cue("creak" if home else "trap")
		if state == State.BEFORE:
			fire(p)
		if not home:
			shape.set_deferred("disabled", true)
		changed.emit(self, home)
	_k = move_toward(_k, 0.0 if home else 1.0, delta / maxf(go_time, 0.001))
	body.position = away * _k * _k
	if home and _k <= 0.0 and shape.disabled and not rect.grow(-1.0).intersects(p.feet_rect()):
		shape.set_deferred("disabled", false)


func solid_rects() -> Array[Rect2]:
	return [Rect2(rect.position + position, rect.size)]


func dynamic_reach() -> bool:
	return true


func reads_a_stop() -> bool:
	return true
