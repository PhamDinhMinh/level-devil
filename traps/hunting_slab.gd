class_name HuntingSlab
extends TrapBase
## Batch 20 (Level 049·4 "Not You", docs/research/batch17_l049_design.md R49-4): a stone slab that hangs under the ceiling and goes after
## somebody. Its target is the ghost (`hunts`) while that one is in the room, else the first Nib (and in life 1, when there is no ghost).
##   rect           its place at rest (stage coords); it moves only sideways until it drops
##   range_x        the x range of its centre; outside it the slab waits at the nearer end
##   follow_speed   pt/s it follows the target's x (slower than a run: it falls behind a runner, catches up when he slows)
##   still_time     s the target has to stand still (on the ground, no sideways motion) with the slab over it (|dx| ≤ OVER) before it drops
##   fall_gravity   pt/s² of the drop (it falls like a thing let go: 288 pt in 0.6 s; it reaches a standing Nib's head after 0.56 s, so whoever
##                  sees it start and steps aside lives); whoever is under it when it lands, or in its way, is crushed
##   land_y         the floor it lands on; landed it lies as a solid step (a 72 × 48 slab: 48 up) and never rises again this life
##   shatters_on_ghost   a slab that lands on the ghost is gone for the life (no step from it)
##   waits_for_lying     it does not drop while another slab lies under the target spot
## Rework of 2026-12-25:
##   over           |dx| within which it is over its target (wider for one that has to reach somebody pressed against a wall)
##   lead           > 0: it does not wait for a stop: as soon as he stands on its floor within its range it falls that far ahead of the way he goes
## Honest stone look (BlockVisual.stone): a visible mover, no VTC painter needed. It is TRIGGERED when it drops, AFTER when it lies or is gone.

const OVER := 12.0
const PRIORITY := LifeRecorder.PRIORITY + 1     ## after Nib, the ghost and the recorder

@export var rect := Rect2(60, 240, 72, 48)
@export var range_x := Vector2(96, 528)
@export var follow_speed := 220.0
@export var still_time := 0.25
@export var fall_gravity := 1600.0
@export var land_y := 576.0
@export var hunts: NodePath
@export var shatters_on_ghost := true
@export var waits_for_lying := true
@export var over := OVER
@export var lead := 0.0

var body: AnimatableBody2D
var shape: CollisionShape2D
var vis: BlockVisual
var cx := 0.0                 ## centre x now
var dropping := false
var lying := false
var gone := false
var still_frames := 0
var _vy := 0.0


func _build() -> void:
	def_id = &"hunting_slab"
	process_physics_priority = PRIORITY
	body = AnimatableBody2D.new()
	body.name = "Body"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	body.sync_to_physics = false
	add_child(body)
	shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = rect.size
	shape.shape = s
	shape.position = rect.position + rect.size / 2.0
	body.add_child(shape)
	vis = BlockVisual.new()
	vis.rect = rect
	vis.stone = true
	vis.bleed_bottom = 0.0
	vis.bleed_moving = false
	body.add_child(vis)


func _restore() -> void:
	cx = rect.get_center().x
	dropping = false
	lying = false
	gone = false
	still_frames = 0
	_vy = 0.0
	body.position = Vector2.ZERO
	body.visible = true
	shape.set_deferred("disabled", false)


func current_rect() -> Rect2:
	return Rect2(rect.position + body.position, rect.size)


func _ghost() -> Ghost:
	return get_node_or_null(hunts) as Ghost if not hunts.is_empty() else null


## What it goes for now: [x of the target, it stands still, it is the ghost]; [] = nobody.
func _target() -> Array:
	var g := _ghost()
	if g and g.hunted and g.pending():
		if not g.is_showing():                 # due but not yet in the room (the lag), or fading: nobody to hunt this frame
			return []
		return [g.feet.x, g.grounded and not g.moved, true]
	var p := stage_player()
	if p == null or not p.is_active():
		return []
	var still := p.is_on_floor() and absf(p.velocity.x) < 30.0 and p.get_platform_velocity() == Vector2.ZERO
	return [p.global_position.x, still, false]


func _physics_process(delta: float) -> void:
	if gone or lying:
		return
	if dropping:
		_fall(delta)
		return
	if lead > 0.0:
		var p := stage_player()
		if p and p.is_active():
			cx = move_toward(cx, clampf(p.global_position.x + lead, range_x.x, range_x.y), follow_speed * delta)
			body.position.x = cx - rect.get_center().x
			if p.is_on_floor() and absf(p.global_position.y - land_y) < 6.0 and p.global_position.x > range_x.x - lead and absf(cx - p.global_position.x - lead) <= over:
				fire(p)
		return
	var t := _target()
	if t.is_empty():
		still_frames = 0
		return
	var tx: float = t[0]
	var inside := tx >= range_x.x - over * float(over > OVER) and tx <= range_x.y + over * float(over > OVER)
	cx = move_toward(cx, clampf(tx, range_x.x, range_x.y), follow_speed * delta)
	body.position.x = cx - rect.get_center().x
	still_frames = still_frames + 1 if (t[1] and inside) else 0
	if still_frames >= int(round(still_time * 60.0)) and absf(cx - tx) <= over and not (waits_for_lying and _lying_under(tx)):
		fire(null)


## Another slab lies, or is still falling, over that spot: this one waits (two slabs never land on one place).
func _lying_under(x: float) -> bool:
	var st := get_parent()
	for c in st.get_children() if st else []:
		if c != self and c is HuntingSlab and ((c as HuntingSlab).lying or (c as HuntingSlab).dropping):
			var r := (c as HuntingSlab).current_rect()
			if x >= r.position.x - 12.0 and x <= r.end.x + 12.0:
				return true
	return false


func _on_trigger(_player: Player) -> void:
	dropping = true
	_vy = 0.0
	_cue("trap")


func _fall(delta: float) -> void:
	_vy += fall_gravity * delta
	var stop := land_y - rect.end.y
	body.position.y = minf(body.position.y + _vy * delta, stop)
	var p := stage_player()
	if p and p.is_active():
		var cs := p.tuning.collider_size * p.body_scale
		var pr := Rect2(p.global_position - Vector2(cs.x / 2.0, cs.y), cs).grow(-1.0)
		if pr.intersects(Rect2(global_position + current_rect().position, rect.size)):
			p.die(&"crush")
	if body.position.y >= stop:
		dropping = false
		var g := _ghost()
		# the ghost is under it (still replaying, or fading out exactly there: a life that ended under a slab ends when the slab lands)
		if shatters_on_ghost and g and g.phase in [Ghost.Phase.SHOW, Ghost.Phase.FADE] and absf(g.feet.x - cx) <= rect.size.x / 2.0 + 10.0 and absf(g.feet.y - land_y) <= 40.0:
			gone = true
			body.visible = false
			shape.set_deferred("disabled", true)
			_cue("creak")
		else:
			lying = true
			Audio.play("land")
		_set_state(State.AFTER)


## For the difficulty estimate: it follows him (a pursuer) and answers his stop (a player-reading trigger).
func pursues() -> bool:
	return true


func reads_a_stop() -> bool:
	return lead <= 0.0


func solid_rects() -> Array[Rect2]:
	return [Rect2(rect.position + position, rect.size)]


func dynamic_reach() -> bool:
	return true


func _draw() -> void:
	super()
	if Game.debug_overlay:
		draw_line(Vector2(range_x.x, rect.end.y + 4), Vector2(range_x.y, rect.end.y + 4), Color(1, 0.6, 0.2, 0.6), 2.0)
