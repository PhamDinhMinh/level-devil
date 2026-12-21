class_name DeathBurst
extends Node2D
## Pixel burst from the player's own sprite pixels (24 pooled squares, deterministic):
## burst 0.12 s (fast radial) → scatter 0.2 s (slow + fade). Frees itself afterwards.

const COUNT := 24
const BURST := 0.12
const SCATTER := 0.2

var _parts: Array = []     # [pos, vel, color]
var _t := 0.0
var fall := 300.0          ## Gravity of the pieces (pt/s²); negative in a room shown upside down.


func setup(frame_tex: AtlasTexture, facing: int, reduced_motion: bool) -> void:
	var img := frame_tex.atlas.get_image()
	var reg := frame_tex.region
	var pixels: Array = []
	for y in int(reg.size.y):
		for x in int(reg.size.x):
			var c := img.get_pixel(int(reg.position.x) + x, int(reg.position.y) + y)
			if c.a > 0.5:
				pixels.append([Vector2((x - 6) * facing, y - 14) * 3.0, c])
	var step := maxf(1.0, pixels.size() / float(COUNT))
	var speed := 260.0 if not reduced_motion else 150.0
	for i in COUNT:
		var p: Array = pixels[int(i * step) % maxi(1, pixels.size())] if not pixels.is_empty() else [Vector2.ZERO, Color.BLACK]
		var center := Vector2(0, -18)
		var dir: Vector2 = (p[0] - center).normalized()
		if dir == Vector2.ZERO:
			dir = Vector2.from_angle(i * TAU / COUNT)
		dir = dir.rotated(sin(i * 12.9898) * 0.35)
		_parts.append([p[0], dir * speed * (0.7 + 0.3 * fmod(i * 0.618, 1.0)), p[1]])
	z_index = 5


func _physics_process(delta: float) -> void:
	_t += delta
	var drag := 0.0 if _t < BURST else 6.0
	for p in _parts:
		p[1] = p[1] * (1.0 - drag * delta) + Vector2(0, fall * delta)
		p[0] += p[1] * delta
	queue_redraw()
	if _t >= BURST + SCATTER:
		queue_free()


func _draw() -> void:
	var a := 1.0 if _t < BURST else clampf(1.0 - (_t - BURST) / SCATTER, 0.0, 1.0)
	for p in _parts:
		var c: Color = p[2]
		c.a = a
		draw_rect(Rect2(p[0] - Vector2(1.5, 1.5), Vector2(3, 3)), c)
