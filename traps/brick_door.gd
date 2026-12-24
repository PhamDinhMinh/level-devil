extends TrapBase
## Batch 14 (Level 044 S5, ours): the door of the ball game with bricks (ball_ride). It hangs upside down on the ceiling over the wall and runs from
## every hole that opens in the row right under it (brick_row, signal opened):
##   at home, a hole on one side     it slides to the end of the OTHER side, and teeth come out of the ceiling where it hung
##   away, a hole on its new side    it slides home again, the teeth go in. With a hole on both sides it has nowhere left to run to.
##   while it runs                   it hears nothing
## He is in it as soon as he touches it. exit_path = the stage's ExitDoor (enabled = false: this trap says when); it stands in the stage
## with its top at the ceiling, where its home is, and is hung up from there.

const TEETH := preload("res://art/sprites/props/spike.png")
const SIZE := Vector2(30, 48)
const TOOTH_TIME := 0.15

@export var exit_path: NodePath
@export var row: NodePath
@export var ends := Vector2(308, 988)       ## x where it stops on the left and on the right.
@export var speed := 520.0
@export var teeth := 3

var at_x := 648.0
var to_x := 648.0
var runs := 0
var _home := Vector2.ZERO
var _out := 0.0                     ## How far the teeth are out, 0 … 1.
var _exit: ExitDoor
var _row: Node2D
var _hazard: Hazard


func _build() -> void:
	def_id = &"brick_door"
	_exit = get_node_or_null(exit_path)
	if _exit:
		_home = _exit.position - Vector2(0, SIZE.y)      # the middle of its top, on the ceiling
	_row = Node2D.new()
	_row.name = "Teeth"
	add_child(_row)
	for i in teeth:
		var s := Sprite2D.new()
		s.texture = TEETH
		s.scale = Vector2(3, 3)
		s.flip_v = true
		s.position = Vector2((i - (teeth - 1) / 2.0) * 24.0, 0)
		_row.add_child(s)
	_hazard = Hazard.new()
	_hazard.name = "Hazard"
	_hazard.rect = Rect2(-teeth * 12.0 + 3.0, -6, teeth * 24.0 - 6.0, 10)
	_row.add_child(_hazard)
	var bricks := get_node_or_null(row)
	if bricks:
		bricks.opened.connect(_heard)


func _restore() -> void:
	at_x = _home.x
	to_x = _home.x
	runs = 0
	_out = 0.0
	_show()


func _heard(x: float) -> void:
	if runs == 0:
		to_x = ends.y if x < _home.x else ends.x
	elif runs == 1 and at_x == to_x and (x - _home.x) * (to_x - _home.x) > 0.0:
		to_x = _home.x
	else:
		return
	runs += 1
	fire(null)
	_cue("trap")


func _physics_process(delta: float) -> void:
	at_x = move_toward(at_x, to_x, speed * delta)
	var clear := absf(at_x - _home.x) > teeth * 12.0 + SIZE.x / 2.0
	_out = move_toward(_out, 1.0 if runs == 1 and clear else 0.0, delta / TOOTH_TIME)
	_show()
	var p := stage_player()
	if p and p.is_active() and p.ride and p.ride.started and rect_now().intersects(p.feet_rect()):
		_exit.visitor = p
		_exit.reached.emit(_exit)


func rect_now() -> Rect2:
	return Rect2(at_x - SIZE.x / 2.0, _home.y, SIZE.x, SIZE.y)


func _show() -> void:
	_exit.position = Vector2(at_x, _home.y)
	if _exit.sprite:
		_exit.show_at(1.0, true)
	_row.position = Vector2(_home.x, _home.y - 6.0 + 12.0 * _out)
	_row.visible = _out > 0.0
	_hazard.active = _out > 0.5


func dynamic_reach() -> bool:
	return true
