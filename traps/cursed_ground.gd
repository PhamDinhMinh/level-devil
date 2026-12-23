class_name CursedGround
extends TrapBase
## Batch 08 (reference L34 S1, docs/research/batch08_l34_measured.md R34-1-1, -2): bare ground that kills him who touches it with his feet.
## It is not drawn: the ground looks like every other, as in the reference; what carries him there are the thorns (hidden_spikes, harmless).
##
##   strips   the pieces of floor: x, top and width count (the height is ignored). They bite HEIGHT pt deep, EDGE pt short of both ends,
##            so that a foot over the edge by a hair is forgiven.
##   late     safe until this trap fires (zone, chain): after trigger_delay `turning` is emitted (thorns can go in with it: retract_with,
##            retract_signal), and `warn` seconds later the strips kill, for the rest of the life. Without it they kill from the start.

signal turning(ground: CursedGround)

const HEIGHT := 5.0
const EDGE := 3.0

@export var strips: Array[Rect2] = []
@export var trigger_rect := Rect2()
@export var late := false
@export var warn := 0.25

var hazard: Hazard


func _build() -> void:
	def_id = &"cursed_ground"
	var rects: Array[Rect2] = []
	for s in strips:
		rects.append(Rect2(s.position.x + EDGE, s.position.y - HEIGHT, s.size.x - 2.0 * EDGE, HEIGHT))
	hazard = Hazard.new()
	hazard.name = "Curse"
	if rects.size() > 0:
		hazard.rect = rects[0]
		hazard.extra = rects.slice(1)
	add_child(hazard)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _restore() -> void:
	hazard.active = not late


func _on_trigger(_player: Player) -> void:
	_cue("trap")
	turning.emit(self)
	_after(warn, func() -> void:
		hazard.active = true
		_set_state(State.AFTER))
