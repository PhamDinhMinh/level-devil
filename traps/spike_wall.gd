class_name SpikeWall
extends TrapBase
## Batch 06 (reference L29 S5, docs/research/batch06_l29_measured.md R29-5-1…3): a column from the top of the room to the bottom with
## teeth on both sides. It stands still until it fires (trigger_rect, chains), then moves at one constant speed for the rest of the
## life, over everything; nothing stops it and nothing shelters from it.
##   center_x     its middle at rest (stage-local)
##   half_body    half the width of the column itself; the teeth (12 pt) stand on both faces
##   speed / dir  pt/s, and the way it starts (+1 right)
##   turn_with    traps (Teleporter) whose turn_signal turns it round, at once, every time
## Kill shape: the column and half of the length of the teeth.

signal turned(wall: SpikeWall, dir: int)

const TEETH := preload("res://art/sprites/props/spike.png")

@export var center_x := 648.0
@export var half_body := 15.0
@export var y_range := Vector2(-24, 744)
@export var speed := 144.0
@export_range(-1, 1) var dir := 1
@export var trigger_rect := Rect2()
@export var turn_with: Array[NodePath] = []
@export var turn_signal := &"used"

var holder: Node2D
var hazard: Hazard
var dir_now := 1
var turns := 0


func _build() -> void:
	def_id = &"spike_wall"
	holder = Node2D.new()
	holder.name = "Wall"
	holder.z_index = 2
	add_child(holder)
	var h := y_range.y - y_range.x
	var vis := BlockVisual.new()
	vis.name = "Column"
	vis.rect = Rect2(-half_body, y_range.x, 2.0 * half_body, h)
	vis.bleed_bottom = 0.0
	vis.top = false
	holder.add_child(vis)
	for i in int(h / 24.0):
		for side: int in [-1, 1]:
			var s := Sprite2D.new()
			s.texture = TEETH
			s.scale = Vector2(3, 3)
			s.rotation_degrees = 90.0 * side
			s.position = Vector2(side * (half_body + 6.0), y_range.x + i * 24.0 + 12.0)
			holder.add_child(s)
	hazard = Hazard.new()
	hazard.rect = Rect2(-half_body - 6.0, y_range.x, 2.0 * half_body + 12.0, h)
	holder.add_child(hazard)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	_connect_turns.call_deferred()


func _connect_turns() -> void:
	for p in turn_with:
		var src := get_node_or_null(p)
		if src == null or not src.has_signal(turn_signal):
			push_warning("SpikeWall %s: nothing to turn with at %s" % [name, p])
			continue
		var argc := 0
		for d in src.get_signal_list():
			if d.name == turn_signal:
				argc = (d.args as Array).size()
		src.connect(turn_signal, _turn.unbind(argc))


func _restore() -> void:
	holder.position = Vector2(center_x, 0)
	dir_now = dir
	turns = 0


func _turn() -> void:
	if state == State.BEFORE:
		return
	dir_now = -dir_now
	turns += 1
	turned.emit(self, dir_now)


func _on_trigger(_p: Player) -> void:
	_cue("trap")


func _physics_process(delta: float) -> void:
	if state == State.TRIGGERED:
		holder.position.x += dir_now * speed * delta


## The wall's middle now (stage-local).
func wall_x() -> float:
	return holder.position.x
