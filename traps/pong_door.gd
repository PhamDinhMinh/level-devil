extends TrapBase
## Batch 14 (reference L44 S1): the door of the ball game lies on its side on the front of a paddle and goes up and down with it.
##   hang(paddle, cell)   it comes out where Nib has just touched that paddle
##   slip(cell)           once a life it slides along the paddle to that place; where it was, his teeth come out
## He is in it as soon as he meets that place of the paddle. exit_path = the stage's ExitDoor (enabled = false: this trap says when).

const DEEP := 48.0
const SLIDE := 300.0
const OUT_TIME := 0.25

@export var exit_path: NodePath

var on: Node2D                      ## The paddle it hangs on (null = nowhere yet).
var cell := 1
var moved := false
var _along := 0.0                   ## pt under the middle of the paddle, now.
var _out := 0.0
var _exit: ExitDoor


func _build() -> void:
	def_id = &"pong_door"
	_exit = get_node(exit_path) if not exit_path.is_empty() else null


func _restore() -> void:
	on = null
	moved = false
	_out = 0.0
	if _exit:
		_exit.visible = false


func hang(paddle: Node2D, where: int) -> void:
	on = paddle
	cell = where
	_along = paddle.offset_of(where)
	fire(null)
	_cue("trap")
	step(0.0)


func slip(to: int) -> void:
	moved = true
	if to == cell:
		return
	on.bite(cell)
	cell = to
	_cue("trap")


## x at which he is in the door.
func mouth() -> float:
	return on.face() - on.side * DEEP / 2.0


func height() -> float:
	return on.middle + _along


func step(delta: float) -> void:
	if on == null:
		return
	_out = minf(1.0, _out + delta / OUT_TIME)
	_along = move_toward(_along, on.offset_of(cell), SLIDE * delta)
	_exit.visible = true
	_exit.rotation_degrees = -90.0 * on.side
	_exit.sprite.position = Vector2(-15, -DEEP / 2.0)
	_exit.sprite.scale = Vector2(3, 3)
	_exit.position = Vector2(mouth() + on.side * DEEP * (1.0 - _out), height())
	_exit.z_index = 0


func enter(nib: Player) -> void:
	_exit.visitor = nib
	_exit.reached.emit(_exit)


func can_hurt() -> bool:
	return false


## For the difficulty estimate: it answers what he has just done.
func reads_him() -> bool:
	return true
