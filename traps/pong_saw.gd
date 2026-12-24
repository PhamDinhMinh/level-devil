extends TrapBase
## Batch 14 (Level 044 S1, ours): a saw on the middle line of the ball game. It is not there at first; pong_ride sends it (go) to the height at
## which Nib has just come through the middle, so the same way twice ends in it. Over it or under it, both will do.

@export var line_x := 648.0
@export var radius := 28.0
@export var speed := 300.0

const GROW_TIME := 0.3

var target := NAN
var disc: SawDisc
var _size := 0.0


func _build() -> void:
	def_id = &"pong_saw"
	disc = SawDisc.new()
	disc.name = "Disc"
	disc.r = radius
	disc.live = false
	disc.z_index = 2
	add_child(disc)


func _restore() -> void:
	target = NAN
	_size = 0.0
	disc.set_live(false)
	disc.position = Vector2(line_x, 324)


func go(y: float) -> void:
	if is_nan(target):
		disc.position.y = y
		fire(null)
		_cue("trap")
	target = y


func step(delta: float) -> void:
	if is_nan(target):
		return
	if _size < 1.0:
		_size = minf(1.0, _size + delta / GROW_TIME)
		disc.set_radius(radius * _size)
		disc.set_live(true)
	disc.position.y = move_toward(disc.position.y, target, speed * delta)
	disc.art.rotation += 9.0 * delta


## For the difficulty estimate: it answers what he has just done.
func reads_him() -> bool:
	return true
