extends Teleporter
## Batch 16 (Level 046 stage 4): a teleport square that hangs over a spring and wants to be over his head: while his feet are between the two heights of
## `band` and he is outside the tower on its side, it goes after him sideways at `speed`, never up or down; otherwise it goes home. He is much quicker.
##   band     y from, y to (stage coords)
##   reach    how far from home it goes (to the side where the sign points)

@export var band := Vector2.ZERO
@export var reach := 96.0
@export var speed := 90.0


func _build() -> void:
	super()
	def_id = &"square_over"


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p != null and p.is_active() and enabled:
		var at := to_local(p.global_position)
		var home := tile_rect.get_center().x
		var want := 0.0
		if at.y >= band.x and at.y <= band.y and (at.x - home) * signf(reach) > 0.0:
			want = clampf(at.x - home, minf(0.0, reach), maxf(0.0, reach))
		offset.x = move_toward(offset.x, want, speed * delta)
		tile.position = offset
	super(delta)


func _restore() -> void:
	super()
	offset = Vector2.ZERO


func _on_trigger(_p: Player) -> void:
	_set_state(State.BEFORE)


func dynamic_reach() -> bool:
	return true
