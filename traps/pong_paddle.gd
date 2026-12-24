extends TrapBase
## Batch 14 (reference L44 S1): one paddle of the ball game (pong_ride moves it). A plain piece of terrain, 192 long, later 144.
## Three places on its front, 48 each: top (0), middle (1), bottom (2); on the long paddle the two outer ones are 72.
## lies = true: it lies flat and looks up (ball_ride moves it left and right): `middle` is then an x, middle_x its x at rest and rest_y the
## height of its middle; the places go from left (0) to right (2).
## bite(cell): two teeth come out there, and stay until he has touched this paddle somewhere else. bite(−1) = none.

const TEETH := preload("res://art/sprites/props/spike.png")
const THICK := 48.0
const THICK_LYING := 24.0
const CELL := 48.0
const SHRINK_TIME := 0.4
const BITE_TIME := 0.2
const LEAST := 36.0                 ## break_off leaves at least this much.

@export var side := 1               ## +1 = it stands at the right and looks to the left.
@export var middle_x := 1152.0
@export var rest_y := 324.0
@export var lies := false
@export var long := 192.0
@export var short := 144.0

var middle := 324.0
var length := 192.0
var bitten := -1
var _short := false
var _out: Array[float] = [0.0, 0.0, 0.0]        ## How far the teeth of each place are out, 0 … 1.
var _teeth: Array[Node2D] = []
var holder: Node2D
var visual: BlockVisual
var _chip: BlockVisual              ## The piece that was broken off last, on its way down.
var _chip_speed := 0.0


func _build() -> void:
	def_id = &"pong_paddle"
	holder = Node2D.new()
	holder.name = "Paddle"
	add_child(holder)
	for c in 3:
		var row := Node2D.new()
		row.name = "Teeth%d" % c
		holder.add_child(row)
		for k: float in [-12.0, 12.0]:
			var s := Sprite2D.new()
			s.texture = TEETH
			s.scale = Vector2(3, 3)
			s.rotation_degrees = 0.0 if lies else -90.0 * side
			s.position = Vector2(offset_of(c) + k, 0) if lies else Vector2(0, offset_of(c) + k)
			row.add_child(s)
		_teeth.append(row)
	visual = BlockVisual.new()
	visual.name = "Block"
	visual.bleed_bottom = 0.0
	visual.bleed_moving = false
	holder.add_child(visual)
	visual.z_index = 0              # after add_child (BlockVisual._ready): ceiling and floor are drawn over it


func _restore() -> void:
	length = long
	_short = false
	_chip_speed = 0.0
	if _chip:
		_chip.visible = false
	bitten = -1
	_out = [0.0, 0.0, 0.0]
	move_to(middle_x if lies else rest_y)
	_show()


func move_to(along: float) -> void:
	middle = along
	holder.position = Vector2(along, rest_y) if lies else Vector2(middle_x, along)


## x of its front (lies: y of its top).
func face() -> float:
	return rest_y - THICK_LYING / 2.0 if lies else middle_x - side * THICK / 2.0


static func cell_at(off: float) -> int:
	return 0 if off < -CELL / 2.0 else (2 if off > CELL / 2.0 else 1)


static func offset_of(cell: int) -> float:
	return (cell - 1) * CELL


func bite(cell: int) -> void:
	bitten = cell
	if cell >= 0:
		fire(null)
		_cue("trap")


func shorten() -> void:
	_short = true


## `lies` only (044·5): a piece of `by` pt breaks off at the end nearer to x and falls down.
func break_off(by: float, x: float) -> void:
	by = minf(by, length - LEAST)
	if by <= 0.0:
		return
	var s := 1.0 if x >= middle else -1.0
	if _chip == null:
		_chip = BlockVisual.new()
		_chip.name = "Chip"
		_chip.bleed_bottom = 0.0
		_chip.bleed_moving = false
		add_child(_chip)
	_chip.rect = Rect2(-by / 2.0, -THICK_LYING / 2.0, by, THICK_LYING)
	_chip.position = Vector2(middle + s * (length - by) / 2.0, rest_y)
	_chip.visible = true
	_chip.queue_redraw()
	_chip_speed = 60.0
	length -= by
	move_to(middle - s * by / 2.0)
	_show()
	_cue("trap")


func grow_step(delta: float) -> void:
	if _chip_speed > 0.0:
		_chip_speed += 900.0 * delta
		_chip.position.y += _chip_speed * delta
		if _chip.position.y > rest_y + 120.0:
			_chip.visible = false
			_chip_speed = 0.0
	if _short and length > short:
		length = move_toward(length, short, (long - short) / SHRINK_TIME * delta)
	for c in 3:
		_out[c] = move_toward(_out[c], 1.0 if c == bitten else 0.0, delta / BITE_TIME)
	_show()


func _show() -> void:
	for c in 3:
		_teeth[c].visible = _out[c] > 0.0
		if lies:
			_teeth[c].position.y = -(THICK_LYING / 2.0 - 6.0 + 12.0 * _out[c])
		else:
			_teeth[c].position.x = -side * (THICK / 2.0 - 6.0 + 12.0 * _out[c])
	var r := Rect2(-length / 2.0, -THICK_LYING / 2.0, length, THICK_LYING) if lies else Rect2(-THICK / 2.0, -length / 2.0, THICK, length)
	if visual.rect != r:
		visual.rect = r
		visual.queue_redraw()


func rect_now() -> Rect2:
	return Rect2(visual.rect.position + holder.position, visual.rect.size)


## For the difficulty estimate: its teeth come where he has touched it.
func reads_him() -> bool:
	return true
