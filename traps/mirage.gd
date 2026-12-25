class_name Mirage
extends TrapBase
## Batch 19 (Level 048 "Seeing Things", our own design, docs/research/batch17_l048_design.md §1.1): pieces whose being there depends on how far away
## Nib is. One rule per kind, the same numbers in the whole level, no clock and nothing random: the state is a pure function of where his middle is,
## worked out every physics frame before he moves, and again at the spawn point on every reset (so the rest picture is defined with him there).
##   FAR     the mirage: there (drawn and solid, teeth lethal) while his middle is more than `radius` (48) from the piece; gone, in one frame, when he
##           is within it; back only once he is `hysteresis` (12) further away again. A FAR piece can never hold him (standing on it means distance 0).
##   NEAR    the oasis: there only while he is within `radius` (96); gone beyond `radius` + `hysteresis`.
##   SLIDE   the heat haze: always solid at its true place; drawn at true + `offset` × k, k = clamp((d − near) / (far − near), 0, 1): fully displaced from
##           `far` (288) on, true from `near` (96) on. The picture at rest (k = 1) is one more piece of the terrain, joined to its neighbours.
##   look    TERRAIN / SLAB: a terrain-look block (BlockVisual, suite 27 paints it as terrain); TEETH: a 15 pt tooth row that kills while it is there,
##           never solid. `pieces` are the true rects in stage coords (a TEETH rect is the row's bounding box: x, floor − 15, n × 24, 15).
##   door    an ExitDoor of the stage: it is the piece (its 30 × 48 picture), hidden and taking nobody while "gone" (ExitDoor.set_mirage_hidden).
## The trap fires (TRIGGERED, `triggered`) at the first change of a life; nothing waits, nothing is told before (VTC: the change is the whole effect).
## Signals `shown(i)` / `gone(i)` / `changed` for the pool and the bot (`shown NAME` / `gone NAME`).

enum Kind { FAR, NEAR, SLIDE }
enum Look { TERRAIN, SLAB, TEETH }

signal shown(i: int)
signal gone(i: int)
signal changed

@export var kind: Kind = Kind.FAR
@export var pieces: Array[Rect2] = []
@export var radius := 0.0           ## 0 = the kind's default: FAR 48, NEAR 96.
@export var hysteresis := 12.0
@export var offset := Vector2.ZERO  ## SLIDE: where the picture stands when he is far (added to the true place).
@export var far := 288.0
@export var near := 96.0
@export var look: Look = Look.TERRAIN
@export var door: NodePath

const MIDDLE := Vector2(0, -18)     ## Nib's middle from his feet (collider 24 × 36).
const DOOR_SIZE := Vector2(30, 48)

var present: Array[bool] = []       ## Per piece: there now.
var door_present := true
var k := 1.0                        ## SLIDE: how far the picture is from the truth (1 = fully displaced).
var _bodies: Array[StaticBody2D] = []
var _shapes: Array[CollisionShape2D] = []
var _visuals: Array[Node2D] = []    ## BlockVisual (TERRAIN / SLAB) or the tooth holder (TEETH).
var _hazards: Array[Hazard] = []
var _door: ExitDoor
var _fired := false


func _build() -> void:
	def_id = &"mirage"
	for i in pieces.size():
		var r := pieces[i]
		if look == Look.TEETH:
			var holder := Node2D.new()
			holder.name = "Teeth%d" % i
			holder.z_index = 1
			add_child(holder)
			var n := maxi(1, int(round(r.size.x / 24.0)))
			for t in n:
				var s := Sprite2D.new()
				s.texture = Spikes.TEX_TALL
				s.centered = false
				s.scale = Vector2(3, 3)
				s.position = r.position + Vector2(t * 24, 0)
				holder.add_child(s)
			var hz := Hazard.new()
			var rs := Spikes.tooth_rects(n, true)
			for q in rs.size():
				rs[q].position += r.position
			hz.rect = rs[0]
			hz.extra = rs.slice(1)
			holder.add_child(hz)
			_hazards.append(hz)
			_visuals.append(holder)
			_bodies.append(null)
			_shapes.append(null)
		else:
			var body := StaticBody2D.new()
			body.name = "Piece%d" % i
			body.collision_layer = 1 << 0
			body.collision_mask = 0
			add_child(body)
			var cs := CollisionShape2D.new()
			var sh := RectangleShape2D.new()
			sh.size = r.size
			cs.shape = sh
			cs.position = r.get_center()
			body.add_child(cs)
			var vis := BlockVisual.new()
			vis.rect = r
			vis.bleed_bottom = 0.0
			if kind == Kind.SLIDE:
				vis.position = offset      # its rest place is the displaced one: joined to the terrain there (BlockVisual.link_stage)
			body.add_child(vis)
			_bodies.append(body)
			_shapes.append(cs)
			_visuals.append(vis)
			_hazards.append(null)
		present.append(true)


func _restore() -> void:
	_fired = false
	k = 1.0
	if not door.is_empty() and _door == null:
		_door = get_node_or_null(door) as ExitDoor
	var st := stage_node()
	_eval((st.spawn_point if st else Vector2(-100000, 0)) + MIDDLE, true)


## Every physics frame before Nib moves (the traps come before him in the stage): the pieces follow his middle.
func _physics_process(_d: float) -> void:
	var p := stage_player()
	if p == null or not p.is_active():
		return
	_eval(p.feet_rect().get_center(), false)


func active_radius() -> float:
	return radius if radius > 0.0 else (48.0 if kind == Kind.FAR else 96.0)


## Distance from a point to the nearest point of a rect.
static func distance_to_rect(p: Vector2, r: Rect2) -> float:
	return p.distance_to(Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y)))


func door_rect() -> Rect2:
	return Rect2(_door.position - Vector2(DOOR_SIZE.x / 2.0, DOOR_SIZE.y), DOOR_SIZE) if _door else Rect2()


## `force`: the rest state at a reset (no signals, no trigger).
func _eval(mid: Vector2, force: bool) -> void:
	if kind == Kind.SLIDE:
		var span := maxf(far - near, 1.0)
		var kk := 1.0
		for r in pieces:
			kk = minf(kk, clampf((distance_to_rect(mid, r) - near) / span, 0.0, 1.0))
		if force or not is_equal_approx(kk, k):
			k = kk
			for v in _visuals:
				if v is BlockVisual:
					v.position = offset * k
			if not force:
				_first_change()
		return
	var r0 := active_radius()
	for i in pieces.size():
		var d := distance_to_rect(mid, pieces[i])
		var want := _wants(d, r0, present[i])
		if force or want != present[i]:
			_set_present(i, want, force)
	if _door:
		var d := distance_to_rect(mid, door_rect())
		var want := _wants(d, r0, door_present)
		if force or want != door_present:
			door_present = want
			_door.set_mirage_hidden(not want)
			if not force:
				_first_change()
				changed.emit()


func _wants(d: float, r0: float, now: bool) -> bool:
	if kind == Kind.FAR:
		return d > r0 if now else d >= r0 + hysteresis       # there while far; once gone, back only past r0 + hysteresis
	return d <= r0 + hysteresis if now else d <= r0      # NEAR: there while near; once there, goes only past r0 + hysteresis


func _set_present(i: int, on: bool, force: bool) -> void:
	present[i] = on
	if _bodies[i]:
		_bodies[i].visible = on
		_shapes[i].disabled = not on
	else:
		_visuals[i].visible = on
		_hazards[i].active = on
	if force:
		return
	_first_change()
	if on:
		shown.emit(i)
	else:
		gone.emit(i)
	changed.emit()


## The trap's one trigger: the first change of a life (nothing waits, nothing is told before).
func _first_change() -> void:
	if _fired:
		return
	_fired = true
	fire(null)


## ---- the bot (`shown NAME` / `gone NAME`) and the tests ----

func all_shown() -> bool:
	return present.all(func(b: bool) -> bool: return b) and (_door == null or door_present)


func none_shown() -> bool:
	return not present.any(func(b: bool) -> bool: return b) and (_door == null or not door_present)


## The rect of piece i as drawn now (SLIDE: displaced by k), stage coords.
func drawn_rect(i: int) -> Rect2:
	return Rect2(pieces[i].position + position + (offset * k if kind == Kind.SLIDE else Vector2.ZERO), pieces[i].size)


## ---- validator (static picture) ----

## What the static route estimate may stand on: NEAR and SLIDE pieces at their true places; nothing for FAR (it is never under his feet).
func solid_rects() -> Array[Rect2]:
	if kind == Kind.FAR or look == Look.TEETH:
		return []
	var out: Array[Rect2] = []
	for r in pieces:
		out.append(Rect2(r.position + position, r.size))
	return out


## The pool reflects these as he will find them there: NEAR and SLIDE pieces present, FAR absent. [[Rect2, teeth: bool], ...]
func true_pieces() -> Array:
	var out := []
	if kind == Kind.FAR:
		return out
	for r in pieces:
		out.append([Rect2(r.position + position, r.size), look == Look.TEETH])
	return out


## The picture depends on where he is: the bot proves the way (EXIT_UNREACHABLE is reported as bot-verified).
func dynamic_reach() -> bool:
	return true


## Teeth kill; a FAR floor or wall drops him; a FAR door, a NEAR stone or a slid picture hurt nobody by themselves.
func can_hurt() -> bool:
	return super() and (look == Look.TEETH or (kind == Kind.FAR and door.is_empty()))


func _draw() -> void:
	super()
	if Game.debug_overlay:
		for i in pieces.size():
			draw_rect(pieces[i], UiTheme.C.tech_collision, false, 1.0)
			if kind == Kind.SLIDE:
				draw_rect(drawn_rect(i), UiTheme.C.tech_trigger, false, 1.0)
