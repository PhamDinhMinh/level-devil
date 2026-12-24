class_name LaunchPad
extends TrapBase
## Launch pads (Batch 05 engine component; reference L23 S4 / S5 springs, docs/research/batch05_l23_measured.md R23-4-7,
## R23-5-1…3): thin plates in the terrain colours that throw Nib up when his feet touch the plate from ANY side: landing on
## it, walking on from the floor, or rising past it. SpringTrap is the other kind: a solid pad that only launches from its top.
##   pads        x = middle, y = top of each plate (stage coords)
##   width       of a plate
##   launch      upward speed (pt/s); the default lifts Nib ≈ 180 pt with P-S2 gravity. It restarts from the pad he touches
##               (chains do not add up) and is not cut by releasing Jump
##   bases       pads that hang in the air: a stem and two small side blocks under the plate (one-way: Nib can rest on their
##               outer ends, R23-5-3); the others stand on a floor `stem` pt below the plate
##   jump_cancels   a Jump press in the very frame of the contact gives only a normal jump (R23-4-8)
##   single_use  pads that fold away 0.2 s after their first launch
## The plate pops up for 0.2 s after a launch. The trap fires on the first launch; `bounced(trap, i)` on every one.

## Batch 11 (reference L41 S5), off by default:
##   rise_with   the pads are not there until that trap triggers; then they stand on their floor at once
##   sink_with   they are gone again once that trap triggers
@export var rise_with: NodePath
@export var sink_with: NodePath
signal bounced(trap: LaunchPad, index: int)

const PLATE_H := 6.0
const POP := 24.0
const POP_TIME := 0.2
const SENSOR := 6.0             ## The lowest part of Nib's body that feels a plate (a head rising past it does nothing).
const MIN_OVERLAP := 6.0        ## Less than this over the plate's end does not fire it (R23-5-3).

@export var pads: Array[Vector2] = [Vector2(400, 279)]
@export var width := 48.0
@export var launch := 967.0
@export var stem := 9.0
@export var bases: Array[int] = []
@export var jump_cancels := true
@export var single_use: Array[int] = []

var plates: Array[PadArt] = []
var bounce_count := 0
var _cool: Array[float] = []
var _used: Array[bool] = []
var present := true             ## The pads are there.


## One pad: the plate at its height `up`, the stem and, in the air, the two side blocks.
class PadArt extends Node2D:
	var width := 48.0
	var stem := 9.0
	var floating := false
	var up := 0.0

	func rects() -> Array:
		var out := []
		out.append([Rect2(-5, PLATE_H - up, 10, stem - PLATE_H + up + (6.0 if floating else 0.0)), SunsetMint.EDGE])
		if floating:
			for x: float in [-width / 2.0, width / 2.0 - 12.0]:
				out.append([Rect2(x, stem, 12, 6), SunsetMint.BODY])
			out.append([Rect2(-width / 2.0 + 12.0, stem + 2.0, width - 24.0, 3), SunsetMint.EDGE])
		out.append([Rect2(-width / 2.0, -up, width, PLATE_H), SunsetMint.BODY])
		out.append([Rect2(-width / 2.0, -up, width, 3), SunsetMint.SURFACE])
		return out

	func _draw() -> void:
		for r: Array in rects():
			draw_rect(r[0], r[1])


func _build() -> void:
	def_id = &"launch_pad"
	for i in pads.size():
		var a := PadArt.new()
		a.name = "Pad%d" % (i + 1)
		a.width = width
		a.stem = stem
		a.floating = i in bases
		a.position = pads[i]
		a.z_index = 1
		add_child(a)
		plates.append(a)
		_cool.append(0.0)
		_used.append(false)
		if i in bases:
			var b := StaticBody2D.new()
			b.name = "Base"
			b.collision_layer = 1 << 5
			b.collision_mask = 0
			a.add_child(b)
			for x: float in [-width / 2.0 + 6.0, width / 2.0 - 6.0]:
				var cs := CollisionShape2D.new()
				var s := RectangleShape2D.new()
				s.size = Vector2(12, 6)
				cs.shape = s
				cs.position = Vector2(x, stem + 3.0)
				cs.one_way_collision = true
				cs.one_way_collision_margin = 4.0
				b.add_child(cs)


func _connect_chain() -> void:
	super()
	for pair: Array in [[rise_with, true], [sink_with, false]]:
		var src := get_node_or_null(pair[0]) as TrapBase if not (pair[0] as NodePath).is_empty() else null
		if src and not src.triggered.is_connected(_on_present.bind(pair[1])):
			src.triggered.connect(_on_present.bind(pair[1]))


func _on_present(_t: TrapBase, on: bool) -> void:
	_set_present(on)
	if on:
		_cue("trap")


func _set_present(on: bool) -> void:
	present = on
	for i in pads.size():
		plates[i].visible = on and not _used[i]
		_set_base(i, on and not _used[i])


func _restore() -> void:
	bounce_count = 0
	for i in pads.size():
		_cool[i] = 0.0
		_used[i] = false
		plates[i].up = 0.0
		plates[i].visible = true
		_set_base(i, true)
		plates[i].queue_redraw()
	_set_present(rise_with.is_empty())


func _set_base(i: int, on: bool) -> void:
	for b in plates[i].get_children():
		for cs in b.get_children():
			(cs as CollisionShape2D).set_deferred("disabled", not on)


func plate_rect(i: int) -> Rect2:
	return Rect2(to_global(pads[i]) - Vector2(width / 2.0, 0.0), Vector2(width, PLATE_H))


func _physics_process(delta: float) -> void:
	var p := stage_player()
	for i in pads.size():
		if _cool[i] > 0.0:
			_cool[i] -= delta
			if _cool[i] <= 0.0:
				plates[i].up = 0.0
				plates[i].queue_redraw()
				if i in single_use:
					_used[i] = true
					plates[i].visible = false
					_set_base(i, false)
			continue
		if not enabled or not present or _used[i] or p == null or not p.is_active():
			continue
		var r := plate_rect(i)
		var f := p.feet_rect()
		if f.end.y <= r.position.y or f.end.y - SENSOR >= r.end.y or minf(f.end.x, r.end.x) - maxf(f.position.x, r.position.x) < MIN_OVERLAP:
			continue
		_launch(i, p)


func _launch(i: int, p: Player) -> void:
	_cool[i] = POP_TIME
	plates[i].up = POP
	plates[i].queue_redraw()
	bounce_count += 1
	Audio.play("spring")
	if jump_cancels and p.input_enabled and Input.is_action_just_pressed("jump"):
		p.launch(p.tuning.jump_velocity)
	else:
		p.launch(-absf(launch))
	if state == State.BEFORE:
		fire(p)
	bounced.emit(self, i)


func can_hurt() -> bool:
	return false


func dynamic_reach() -> bool:
	return true
