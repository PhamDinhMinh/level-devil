class_name BackgroundHills
extends Node2D
## Bright Hills far hills (board 46): three flat arcs in gp-bg-alt behind the terrain. Decor only:
## no collision, low contrast to the sky (1.2 : 1), flat colour (no gradient, shadow or outline).
## Placement comes from a hash of the stage id, so every stage has its own skyline and it never
## changes between visits. Each hill also fills straight down, so pits show hill, not a sky gap.

const WORLD := Vector2(840, 384)

var hills: Array[Vector3] = []    ## x = centre x, y = top y, z = radius
var room_width := WORLD.x          ## Room width (Sunset Mint ridges span it).
var floor_y := 288.0               ## Main floor top (Sunset Mint ridges sit on it).


## width / y_shift: rooms wider or taller than the 840 × 384 world (R2.0 reference rooms) spread the
## three hills over the room and lower them with its floor.
func setup(seed_text: String, width := WORLD.x, y_shift := 0.0) -> BackgroundHills:
	name = "Hills"
	hills.clear()
	room_width = width
	floor_y = 288.0 + y_shift
	z_index = -9
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(seed_text if seed_text != "" else "stage")
	var slots := [0.14, 0.5, 0.86]
	for i in slots.size():
		var r := rng.randf_range(110.0, 175.0)
		var cx: float = width * slots[i] + rng.randf_range(-60.0, 60.0)
		var top := rng.randf_range(170.0, 240.0) + y_shift
		hills.append(Vector3(cx, top, r))
	queue_redraw()
	return self


func _draw() -> void:
	if SunsetMint.active():
		SunsetMint.draw_background(self, -SunsetMint.MARGIN_REACH, room_width + SunsetMint.MARGIN_REACH, floor_y, room_width * 0.35)
		return
	var c: Color = UiTheme.C.gp_bg_alt
	for h in hills:
		var centre := Vector2(h.x, h.y + h.z)
		draw_circle(centre, h.z, c)
		draw_rect(Rect2(h.x - h.z, centre.y, h.z * 2.0, 2000.0), c)
