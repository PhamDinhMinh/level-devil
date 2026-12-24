class_name ClawWall
extends TrapBase
## Batch 11 (reference L41 S1, S2, docs/research/batch11_l41_measured.md R41-1-12, R41-2-6): claws that wave at one side of the room and wait for
## whoever is shoved into them. They are there from the start of the life and kill at once.
##   rect        what kills (stage coords); the claws reach `tips` pt further, so that the picture is never shorter than the danger
##   dir         ±1 the way they reach (−1 = they stand at the right side of the room)
##   count       claws one above the other
## Firing (fire_with …) moves them `step_in` pt nearer in `step_time` s, once a life. Without a source they never move.

@export var rect := Rect2(1170, 192, 126, 240)
@export_range(-1, 1) var dir := -1
@export var tips := 12.0
@export var count := 5
@export var step_in := 0.0
@export var step_time := 0.3

const PERIOD := 0.5             ## s, one wave.

var holder: Node2D
var hazard: Hazard
var _art: ClawArt


## `ci`: a CanvasItem or a DrawRecorder (cards).
## A claw as a tapering curved shape: from `from` along `angle`, `length` long, `thick` at its root, bent by `bend` rad to its tip.
static func draw_claw(ci, from: Vector2, angle: float, length: float, thick: float, bend: float, col: Color) -> void:
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	var at := from
	const N := 6
	for i in N + 1:
		var k := float(i) / N
		var way := Vector2.from_angle(angle + bend * k)
		var half := way.orthogonal() * thick * 0.5 * (1.0 - k)
		if i < N:
			a.append(at + half)
			b.append(at - half)
		else:
			a.append(at)
		at += way * length / N
	b.reverse()
	a.append_array(b)
	ci.draw_colored_polygon(a, col)


class ClawArt extends Node2D:
	var rect := Rect2()
	var dir := -1
	var tips := 12.0
	var count := 5
	var t := 0.0

	func _process(delta: float) -> void:
		t = fmod(t + delta, PERIOD)
		queue_redraw()

	func _draw() -> void:
		paint(self)

	func paint(ci) -> void:
		var ink: Color = UiTheme.C.gp_hazard
		var root := rect.end.x if dir < 0 else rect.position.x
		var reach := rect.size.x + tips
		var h := rect.size.y / count
		var body := reach * 0.45
		var back := absf(get_parent().position.x) if get_parent() is Node2D else 0.0      # after the step nothing opens behind them
		ci.draw_rect(Rect2(root - body if dir < 0 else root - back, rect.position.y, body + back, rect.size.y), ink)
		for i in count:
			var y := rect.position.y + h * (i + 0.5)
			var up := -1.0 if i % 2 == 0 else 1.0
			var sway := sin(TAU * (t / PERIOD + 0.23 * i)) * 0.12
			var angle := (PI if dir < 0 else 0.0) + (sway - 0.35 * up) * dir
			ClawWall.draw_claw(ci, Vector2(root + dir * body * 0.9, y), angle, reach - body * 0.9 + 3.0, h * 1.05, 0.75 * up * dir, ink)


func _build() -> void:
	def_id = &"claw_wall"
	holder = Node2D.new()
	holder.name = "Claws"
	holder.z_index = 2
	add_child(holder)
	hazard = Hazard.new()
	hazard.rect = rect
	holder.add_child(hazard)
	_art = ClawArt.new()
	_art.rect = rect
	_art.dir = dir
	_art.tips = tips
	_art.count = count
	holder.add_child(_art)


func _restore() -> void:
	holder.position = Vector2.ZERO


func _on_trigger(_p: Player) -> void:
	_cue("trap")
	var t := _tween()
	t.tween_property(holder, "position:x", dir * step_in, maxf(0.01, step_time))
	t.tween_callback(func() -> void: _set_state(State.AFTER))
