class_name FakeFloor
extends TrapBase
## Trap #06: drawn exactly like terrain but has no collision; the player drops through. The zone
## on its surface only records the trigger (stats, chains). With reveal_after_first = true the
## tile keeps a faint dashed outline after the first fall, across resets: a learnability aid for
## early worlds (Rule 2 in TRAP_LIBRARY.md: surprising once, then readable).

@export var tile_rect := Rect2(384, 288, 48, 96)
@export var reveal_after_first := true

var _vis: BlockVisual
var revealed := false


func _build() -> void:
	def_id = &"fake_floor"
	_vis = BlockVisual.new()
	_vis.rect = tile_rect
	add_child(_vis)
	_add_zone(Rect2(tile_rect.position + Vector2(0, -6), Vector2(tile_rect.size.x, 10)))


func _restore() -> void:
	queue_redraw()


func _on_trigger(_player: Player) -> void:
	if reveal_after_first:
		revealed = true      # deliberately NOT cleared by _restore()
	_set_state(State.AFTER)


func _draw() -> void:
	super()
	if revealed:
		var r := tile_rect
		var c := Color(0, 0, 0, 0.35)
		var x := r.position.x
		while x < r.end.x:
			draw_line(Vector2(x, r.position.y + 1), Vector2(minf(x + 6, r.end.x), r.position.y + 1), c, 2.0)
			x += 12
