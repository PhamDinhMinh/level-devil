class_name ThrustPuffs
extends Node2D
## Batch 06 (reference L28): the small dark flakes that fly out under Nib while his jet pack pushes (Player.thrust_accel). Look only.
## They stay where they were blown out (top level), fall behind and shrink away. No randomness that a test could see: the sideways
## drift comes from a counter.

const LIFE := 0.32
const EVERY := 2            ## Physics frames between two flakes.
const SPEED := 150.0

var player: Player
var _flakes: Array[Dictionary] = []     ## {p: place, v: speed, t: age, s: size}
var _n := 0


func _ready() -> void:
	top_level = true
	z_index = 1


func clear() -> void:
	_flakes.clear()
	queue_redraw()


func count() -> int:
	return _flakes.size()


func _physics_process(delta: float) -> void:
	if player == null:
		return
	global_position = Vector2.ZERO
	if player.thrusting and player.is_active():
		_n += 1
		if _n % EVERY == 0:
			var side := float((_n / EVERY * 7) % 9 - 4)
			_flakes.append({"p": player.global_position + Vector2(side * 2.0, -2.0), "v": Vector2(side * 9.0, SPEED), "t": 0.0,
				"s": 6.0 if (_n / EVERY) % 3 == 0 else 3.0})
	if _flakes.is_empty():
		return
	for f in _flakes:
		f.t += delta
		f.p += f.v * delta
	_flakes = _flakes.filter(func(f: Dictionary) -> bool: return f.t < LIFE)
	queue_redraw()


func _draw() -> void:
	for f in _flakes:
		var s: float = f.s if f.t < LIFE * 0.6 else 3.0
		draw_rect(Rect2((f.p as Vector2 - Vector2(s, s) / 2.0).snapped(Vector2(1.5, 1.5)), Vector2(s, s)), SunsetMint.INK)
