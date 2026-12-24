extends TrapBase
## Batch 15 (reference L45 S5, docs/research/batch15_l45_measured.md: the game drops frames, things stand somewhere else all of a sudden). Ours has one
## rule for it: **the game skips whenever a button goes down.** Every piece of this kind then stands at once where it would have been `skip` seconds
## later; only Nib does not skip. Left, Right and Jump count alike, also where Jump does nothing else (in the air). Holding or letting go
## is no press, neither is a button that was already down when the life began.
##   A piece is one of two things:
##   saws    `count` ordinary saws in a row (first = the centre of saw 0, `pitch` apart to the right, places in `holes` stay empty), which moves at
##           `move` (pt/s) from the moment it fires, `gone` = the way (pt) after which it is over
##           level    it keeps to the height of Nib's middle, at `level` pt/s at most (0 = it does not)
##   a door  `carries` = a MovingExit without triggers: with every press its door goes on to the next of `places`, after the last one to the
##           first again. pillar (width, height) = the ground under it, which goes with it; whoever stands on it stays behind in the air (this is
##           not a lift: MovingExit.pedestal would take him along). It never fires by itself and waits for nothing
##   line_y  fires when his feet are at this height or lower (0 = off: fire_with and the like)
## What has skipped leaves its picture behind for TRAIL s: where it was and the way it went. It is drawn after the leap, never before.
## Death: the row goes on, nothing skips any more. Signal skipped(piece, n): the n-th skip of this life.

signal skipped(piece: Node, n: int)

const ACTIONS := [&"move_left", &"move_right", &"jump"]
const TRAIL := 0.3
const BODY := 18.0

@export var skip := 1.0
@export var line_y := 0.0
@export var first := Vector2.ZERO
@export var pitch := 48.0
@export var count := 0
@export var holes: Array[int] = []
@export var radius := 22.0
@export var hazard_inset := 2.0
@export var move := Vector2.ZERO
@export var gone := 760.0
@export var level := 0.0
@export var carries: NodePath
@export var places: Array[Vector2] = []
@export var pillar := Vector2.ZERO

var discs: Array[SawDisc] = []
var at := Vector2.ZERO          ## Centre of saw 0 now.
var way := 0.0                  ## s it has moved, the skipped ones included.
var skips := 0
var place := 0
var _held: Array[bool] = [true, true, true]
var _trail: SkipTrail
var _pillar: StaticBody2D


## The pictures left behind: nothing but a look.
class SkipTrail extends Node2D:
	var marks: Array[Vector2] = []
	var tex: Texture2D
	var r := 22.0
	var t := 0.0

	func leave(at_marks: Array[Vector2]) -> void:
		marks = at_marks
		t = TRAIL
		queue_redraw()

	func clear() -> void:
		marks.clear()
		t = 0.0
		queue_redraw()

	func _physics_process(delta: float) -> void:
		if t <= 0.0:
			return
		t -= delta
		if t <= 0.0:
			marks.clear()
		queue_redraw()

	func _draw() -> void:
		var a := 0.45 * clampf(t / TRAIL, 0.0, 1.0)
		for m in marks:
			if tex:
				draw_texture_rect(tex, Rect2(m - Vector2(15, 48), Vector2(30, 48)), false, Color(1, 1, 1, a))
			else:
				draw_circle(m, r, Color(UiTheme.C.gp_hazard, a * 0.6))


func _build() -> void:
	def_id = &"skip_piece"
	process_physics_priority = 1          # after Nib: a press moves him and the others in the same frame
	_trail = SkipTrail.new()
	_trail.name = "Trail"
	_trail.r = radius * 0.8
	if not carries.is_empty():
		_trail.tex = ExitDoor.TEX
	add_child(_trail)
	if pillar != Vector2.ZERO:
		_build_pillar()
	for k in count:
		if k in holes:
			continue
		var s := SawDisc.new()
		s.name = "Saw%d" % k
		s.r = radius
		s.inset = hazard_inset
		s.position = Vector2(k * pitch, 0)
		add_child(s)
		discs.append(s)


func _build_pillar() -> void:
	var box := Rect2(Vector2(-pillar.x / 2.0, 0.0), pillar)
	_pillar = StaticBody2D.new()          # static: it has no speed, however far it leaps
	_pillar.name = "Pillar"
	_pillar.collision_layer = 1 << 0
	_pillar.collision_mask = 0
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = box.size
	cs.shape = shape
	cs.position = box.get_center()
	_pillar.add_child(cs)
	var vis := BlockVisual.new()
	vis.rect = box
	vis.bleed_bottom = 0.0
	_pillar.add_child(vis)
	add_child(_pillar)
	vis.z_index = 0                       # after add_child: BlockVisual._ready sets z 1


func _restore() -> void:
	at = first
	way = 0.0
	skips = 0
	place = 0
	for i in ACTIONS.size():
		_held[i] = Input.is_action_pressed(ACTIONS[i])       # held since the last life: no press
	_trail.clear()
	for s in discs:
		s.set_live(false)
	if _pillar and not places.is_empty():
		_pillar.position = places[0]      # at once: the look of the terrain is worked out from where it stands at the start
	_put()
	_put_door.call_deferred()             # the MovingExit goes back to its first place in its own reset


func _on_trigger(_p: Player) -> void:
	for s in discs:
		s.set_live(true)
	_put()


## How many buttons went down in this frame.
func _presses(p: Player) -> int:
	var n := 0
	var hears := p.is_active() and p.input_enabled
	for i in ACTIONS.size():
		var down := Input.is_action_pressed(ACTIONS[i])
		if down and not _held[i]:
			if not hears:
				continue                  # pressed while he comes to life: it counts with his first step
			n += 1
		_held[i] = down
	return n


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not enabled:
		return
	var n := _presses(p)
	if not carries.is_empty():
		for k in n:
			_next_place()
		return
	if state == State.BEFORE:
		if line_y != 0.0 and p.is_active() and to_local(p.global_position).y >= line_y:
			fire(p)
		return
	if state != State.TRIGGERED:
		return
	way += delta
	if level > 0.0 and p.is_active():
		at.y = move_toward(at.y, to_local(p.global_position).y - BODY * p.body_scale.y, level * delta)
	if n > 0:
		var marks: Array[Vector2] = []
		for s in discs:
			for m in 3:
				marks.append(s.position + move * skip * n * m / 3.0)
		way += skip * n
		_trail.leave(marks)
		skips += n
		skipped.emit(self, skips)
	_put()
	if way * move.length() >= gone:
		for s in discs:
			s.set_live(false)
		_set_state(State.AFTER)


## How far it still is from the middle of this Nib, the way it moves (< 0 = past him; INF = it is not there). The bot watches it.
func ahead(p: Player) -> float:
	if state != State.TRIGGERED or move == Vector2.ZERO:
		return INF
	return (to_local(p.global_position) + Vector2(0, -BODY * p.body_scale.y) - at).dot(move.normalized())


func _put() -> void:
	at = Vector2(first.x + move.x * way, at.y if level > 0.0 else first.y + move.y * way)
	for s in discs:
		var k := int(String(s.name).trim_prefix("Saw"))
		s.position = at + Vector2(k * pitch, 0)
		s.art.rotation = way * (6.0 if move.x >= 0.0 else -6.0)


func _exit() -> MovingExit:
	return get_node_or_null(carries) as MovingExit if not carries.is_empty() else null


func _put_door() -> void:
	var ex := _exit()
	if ex and ex.door and not places.is_empty():
		ex.door.position = ex.to_local(to_global(places[place]))
	if _pillar and not places.is_empty():
		_pillar.position = places[place]


func _next_place() -> void:
	if places.is_empty():
		return
	if state == State.BEFORE:
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
	_trail.leave([places[place]] as Array[Vector2])
	place = (place + 1) % places.size()
	skips += 1
	_put_door()
	_cue("trap")
	skipped.emit(self, skips)


## DifficultyEstimator: every one of them answers what he does with the buttons.
func reads_presses() -> bool:
	return true


func can_hurt() -> bool:
	return not support_only and count > 0


## The door has several places and Nib sinks: the bot plays it.
func dynamic_reach() -> bool:
	return true


func _draw() -> void:
	super()
	if Game.debug_overlay and line_y != 0.0:
		draw_line(Vector2(0, line_y), Vector2(1296, line_y), UiTheme.C.gold, 1.5)
