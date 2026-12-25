class_name Ghost
extends TrapBase
## Batch 20 (Level 049 "Déjà Vu", docs/research/batch17_l049_design.md R49-0): the ghost of one of his last lives. After his first death
## in a stage a transparent Nib (the official sprite, `alpha`, no tint) appears at the spawn `lag` s after control returns and replays that
## life frame by frame, from the Stage's LifeRecorder. It is a replay, not a body with physics: it ignores terrain and traps.
##   life       1 = the last life, 2 = the one before it (049·5 has both)
##   lag        s after control returns before it appears (the recording's frame 0 is Nib at the spawn)
##   speed      replay speed (2.0: "the dead know the way")
##   reverse    it appears where he died and runs the life backwards to the spawn (a fall is a rise)
##   touch      NONE (it passes through him) · KILLS (its 20 × 32 hurt box kills him on touch) · SOLID (a 24 × 36 body he can stand on)
##   presses    every TriggerZone takes it for a Nib (GhostBody on the player layer)
##   hunted     a HuntingSlab with `hunts` = this goes for it while it is in the room
##   end        VANISH (gone after the fade) · STAY (keeps standing where the recording ends; does nothing)
##   max_time   s of the recording that are replayed at most (a longer life gives a ghost that ends there)
##   fade       s of fading at the end; during the fade it does nothing (no kill, no press, not hunted)
## Rework of 2026-12-25 (docs/BATCH_17_20_REWORK_BUILD.md §3), all off by default: it does not stay obedient.
##   after      what it does when his old life is over:
##              TURN   it stands `turn_wait` s where he died, turns and runs his old way back at `back_speed`, deadly; at the spawn it turns again and
##                     comes along the steps of his present life at `trail_speed`, deadly: it leaves out every rest, so it gets nearer whenever he stops
##              FOLLOW it gets up, runs and leaps to him and stands `beside` pt from him, wherever he goes (harmless; a slab that hunts it comes along)
##              WAIT   it leaps to `post` and waits there; once he is in `lure` it steps to `post_to` (onto a switch), stands there `post_time` s and is gone
##              WAIT without a `lure`: it stays at `post` until somebody (traps/family_door.gd) calls hunt(), hide_in() or come_out(). A life that ended with
##              his feet in `stay` stays there instead: it goes on holding what he held
##   cut_x      WAIT: it leaves his old life at once when he stands on the ground past this x
##   pick       of the lives the room remembers it takes the one in which he stood longest in this rect (empty = the `life`-th last one)
##   skip_rest  s: a rest in the recording longer than this is cut down to it (0 = off)
## Its trap state stays BEFORE for ever (suite 19's trap-state check after a death holds); a life with no recording has no ghost.
## Restart (Stage.restart → LifeRecorder.forget) forgets every ghost; a death does not. Deterministic: the recorded positions, nothing else.

signal appeared(g: Ghost)
signal ended(g: Ghost)
signal woke(g: Ghost)                ## `after`: his old life is over and it does something of its own

enum Touch { NONE, KILLS, SOLID }
enum End { VANISH, STAY }
enum Phase { WAIT, SHOW, FADE, DONE, TURN, BACK, TRAIL, COME, POST, PRESS, AWAY, HUNT }
enum After { NOTHING, TURN, FOLLOW, WAIT }
const MOVING := [Phase.SHOW, Phase.TURN, Phase.BACK, Phase.TRAIL, Phase.COME, Phase.POST, Phase.PRESS, Phase.HUNT]

const HURT := Vector2(20, 32)        ## 2 pt inside Nib's 24 × 36
const SPAWN_FRAMES := 4              ## frames per spawn picture before the replay

@export var life := 1
@export var lag := 0.5
@export var speed := 1.0
@export var reverse := false
@export var touch: Touch = Touch.NONE
@export var presses := false
@export var hunted := false
@export var end: End = End.VANISH
@export var max_time := 60.0
@export var fade := 0.2
@export var alpha := 0.45
@export var after: After = After.NOTHING
@export var turn_wait := 0.35
@export var back_speed := 1.4
@export var trail_speed := 1.15
@export var beside := 34.0
@export var post := Vector2.ZERO
@export var post_to := Vector2.ZERO
@export var lure := Rect2()
@export var post_time := 1.2
@export var stay := Rect2()
@export var cut_x := INF
@export var pick := Rect2()
@export var skip_rest := 0.0
@export var awake_alpha := 0.8        ## `after`: it is seen better from the moment it stops being a memory

var art: Sprite2D
var body: GhostBody
var solid: AnimatableBody2D
var solid_shape: CollisionShape2D
var feet := Vector2.ZERO             ## Where it stands now (stage coords), the recording's point
var grounded := false
var moved := false                   ## Its feet moved in this frame
var phase: Phase = Phase.DONE
var rec: Dictionary = {}
var kills := 0                       ## Nibs it has killed in this stage visit (tests)
var _at := 0.0                       ## place in the recording it is walking along (BACK, TRAIL)
var _wait := 0.0
var _vy := 0.0                       ## a leap (COME, POST)
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _leap := -1.0                    ## < 0 = no leap
var going := 0                       ## which way it went in the last frame (TriggerZone.require_dir)
var _was := Vector2.ZERO
var stays := false                   ## WAIT: it stays where his life ended (`stay`)
var _way := 0.0                      ## HUNT: the way it runs, 0 = it makes up its mind
var _near := false                   ## COME: it has caught up with him; it follows again when he is more than a few steps away
var _run := 0                        ## frame of its own walk
var _t := 0                          ## Frames since control came back in this life
var _fade_left := 0.0
static var _frames: Array[AtlasTexture] = []


func _build() -> void:
	def_id = &"ghost"
	process_physics_priority = LifeRecorder.PRIORITY - 1      # after Nib, before the recorder
	if _frames.is_empty():
		for f in Player.FRAMES:
			_frames.append(Player.frame_texture(f))
	art = Sprite2D.new()
	art.name = "Art"
	art.texture = _frames[0]
	art.centered = false
	art.offset = -Player.FEET
	art.scale = Vector2.ONE * Player.ART_SCALE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.z_index = 1
	art.visible = false
	add_child(art)
	body = GhostBody.new()
	body.name = "Body"
	body.ghost = self
	body.collision_layer = 0
	body.collision_mask = 0
	body.sync_to_physics = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(24, 36)
	cs.shape = r
	cs.position = Vector2(0, -18)
	body.add_child(cs)
	add_child(body)
	solid = AnimatableBody2D.new()
	solid.name = "Solid"
	solid.collision_layer = 1 << 0
	solid.collision_mask = 0
	solid.sync_to_physics = false
	solid_shape = CollisionShape2D.new()
	var r2 := RectangleShape2D.new()
	r2.size = Vector2(24, 36)
	solid_shape.shape = r2
	solid_shape.position = Vector2(0, -18)
	solid_shape.disabled = true
	solid.add_child(solid_shape)
	add_child(solid)


func _restore() -> void:
	phase = Phase.WAIT
	rec = {}
	_t = 0
	_fade_left = 0.0
	_at = 0.0
	_wait = 0.0
	_leap = -1.0
	_run = 0
	_near = false
	_way = 0.0
	stays = false
	moved = false
	grounded = false
	art.visible = false
	art.modulate = Color(1, 1, 1, alpha)
	body.collision_layer = 0
	solid_shape.set_deferred("disabled", true)


func _recorder() -> LifeRecorder:
	var st := stage_node()
	return st.recorder if st else null


## True while it is replaying (it kills, presses, is hunted; the door of 049·5 counts it).
func is_showing() -> bool:
	return phase in MOVING


## What it is doing, for traces and tests.
func moment() -> String:
	return String(Phase.keys()[phase])


func is_pressing() -> bool:
	return presses and phase in MOVING


## True while there is (or will be) a ghost in the room this life: it has a recording and has not faded out yet.
func pending() -> bool:
	if phase == Phase.DONE:
		return false
	if phase == Phase.WAIT and rec.is_empty():
		var r := _recorder()
		return r != null and not _choose(r).is_empty()
	return true


func _frames_n() -> int:
	return mini(int(rec.n), int(max_time * 60.0))


func _physics_process(delta: float) -> void:
	moved = false
	going = int(signf(feet.x - _was.x))
	_was = feet
	if phase == Phase.DONE:
		return
	var p := stage_player()
	if p == null or not p.is_active():
		return
	if _t == 0:
		var r := _recorder()
		rec = _short(_choose(r)) if r else {}
		if rec.is_empty() or int(rec.n) <= 0:
			phase = Phase.DONE
			return
	_t += 1
	var lag_f := int(round(lag * 60.0))
	var n := _frames_n()
	match phase:
		Phase.WAIT:
			var pre := lag_f - _t
			if pre < 2 * SPAWN_FRAMES and pre >= 0:
				_place(n - 1 if reverse else 0, true)
				art.texture = _frames[Player.FRAMES.find("spawn1" if pre >= SPAWN_FRAMES else "spawn2")]
				art.visible = true
			if _t >= lag_f:
				phase = Phase.SHOW
				_set_body(true)
				appeared.emit(self)
				_step(p, n, 0)
		Phase.SHOW:
			var k := int(floor((_t - lag_f) * speed))
			if after == After.WAIT and p.is_on_floor() and p.global_position.x > cut_x:
				_wake(Phase.POST)
			elif k >= n:
				match after:
					After.TURN:
						_wake(Phase.TURN)
						_wait = turn_wait
					After.FOLLOW:
						_wake(Phase.COME)
						_wait = turn_wait
					After.WAIT:
						stays = stay.has_point(feet - Vector2(0, 1))
						_wake(Phase.POST)
					_:
						_begin_fade()
			else:
				_step(p, n, k)
		Phase.FADE:
			_fade_left -= delta
			art.modulate.a = alpha * clampf(_fade_left / maxf(fade, 0.001), 0.0, 1.0)
			if _fade_left <= 0.0:
				_finish()


		Phase.TURN:
			_stand(p)
			_wait -= delta
			if _wait <= 0.0:
				phase = Phase.BACK
				_at = n - 1
		Phase.BACK:
			_at -= back_speed
			while _at > 1.0 and _rests(rec.x, rec.y, int(_at)):
				_at -= 1.0
			if _at <= 0.0:
				phase = Phase.TRAIL
				_at = 0.0
			else:
				_place(int(_at), false)
				art.flip_h = not art.flip_h
				_bite(p)
		Phase.TRAIL:
			var r := _recorder()
			var last := r._x.size() - 1
			_at += trail_speed
			while _at < last and _rests(r._x, r._y, int(_at)):
				_at += 1.0
			var i := clampi(int(_at), 0, last)
			_show_at(Vector2(r._x[i], r._y[i]), r._f[i])
			_bite(p)
		Phase.COME:
			_wait -= delta
			if _wait > 0.0:
				_stand(p)
			elif _near and absf(feet.x - p.global_position.x) <= beside + 26.0 and absf(feet.y - p.global_position.y) < 6.0:
				_stand(p)                                    # near enough: he can walk past it
			else:
				var side := -1.0 if feet.x <= p.global_position.x else 1.0
				if _travel(Vector2(p.global_position.x + side * beside, p.global_position.y), delta, p.is_on_floor()):
					_stand(p)
					_near = true
				else:
					_near = false
		Phase.POST:
			if stays or _travel(post, delta):
				_stand(p)
				if lure.has_point(p.global_position - Vector2(0, 1)):
					phase = Phase.PRESS
					_wait = post_time
		Phase.PRESS:
			if _travel(post_to, delta):
				_stand(p)
				_wait -= delta
				if _wait <= 0.0:
					_begin_fade()


		Phase.HUNT:
			_wait -= delta
			if _wait > 0.0:
				_stand(p)
			else:
				_chase(p, delta)
			_bite(p)


## `traps/family_door.gd`: it waits at its post, ready to be called.
func is_waiting() -> bool:
	return phase == Phase.POST and not stays and feet.distance_to(post) < 8.0


## It has stood there long enough: after `wait` s it runs at him, deadly. It runs on past him and needs a moment to turn.
func hunt(wait := 0.35) -> void:
	phase = Phase.HUNT
	_wait = wait
	_way = 0.0


## It goes into a door: not in the room until come_out().
func hide_in() -> void:
	phase = Phase.AWAY
	art.visible = false
	_set_body(false)


func come_out(at: Vector2, wait := 0.35) -> void:
	feet = at
	_leap = -1.0
	_put()
	art.visible = true
	_set_body(true)
	hunt(wait)


func _chase(p: Player, delta: float) -> void:
	if _leap >= 0.0:
		_travel(_to, delta)
		return
	var dx := p.global_position.x - feet.x
	if _way == 0.0:
		_way = signf(dx) if dx != 0.0 else 1.0
	elif dx * _way < -90.0:                      # past him: it stops and turns
		_way = 0.0
		_wait = 0.4
		return
	var goal := feet + Vector2(_way * 40.0, 0)
	if feet.x + _way * 14.0 < 66.0 or feet.x + _way * 14.0 > 1230.0:      # the wall of the room
		_way = 0.0
		_wait = 0.4
	elif absf(_ground(goal.x - _way * 26.0) - feet.y) < 3.0:
		_travel(goal, delta)
	else:                                        # a hole: over it, as far as he can
		for k in range(4, 9):
			var x := feet.x + _way * 24.0 * k
			if absf(_ground(x) - feet.y) < 3.0:
				_from = feet
				_to = Vector2(x + _way * 12.0, feet.y)
				_leap = 0.0
				break


## The life it runs: the `life`-th last one, or the one in which he stood longest in `pick`.
func _choose(r: LifeRecorder) -> Dictionary:
	if not pick.has_area():
		return r.life(life)
	var best := {}
	var most := -1
	for l in r.lives:
		var n := 0
		for i in int(l.n):
			if pick.has_point(Vector2(l.x[i], l.y[i] - 1.0)):
				n += 1
		if n > most:
			most = n
			best = l
	return best


## The same life with every long rest cut down to `skip_rest`.
func _short(l: Dictionary) -> Dictionary:
	if skip_rest <= 0.0 or l.is_empty():
		return l
	var x := PackedFloat32Array()
	var y := PackedFloat32Array()
	var f := PackedByteArray()
	var still := 0
	for i in int(l.n):
		still = still + 1 if _rests(l.x, l.y, i) else 0
		if still <= int(skip_rest * 60.0):
			x.append(l.x[i])
			y.append(l.y[i])
			f.append(l.f[i])
	return {"x": x, "y": y, "f": f, "n": x.size()}


## His old life is over (or it has had enough of it).
func _wake(to: Phase) -> void:
	phase = to
	art.modulate.a = awake_alpha
	woke.emit(self)


func _rests(x: PackedFloat32Array, y: PackedFloat32Array, i: int) -> bool:
	return i > 0 and i < x.size() and x[i] == x[i - 1] and y[i] == y[i - 1]


func _bite(p: Player) -> void:
	if p.is_active() and _hurt_rect().intersects(_nib_hurt(p)):
		kills += 1
		p.die(&"ghost")


## It stands and looks at him.
func _stand(p: Player) -> void:
	moved = false
	grounded = true
	art.texture = _frames[Player.FRAMES.find("idle1")]
	art.flip_h = p.global_position.x < feet.x


func _show_at(at: Vector2, f: int) -> void:
	moved = at != feet
	feet = at
	grounded = (f & LifeRecorder.F_GROUND) != 0
	art.texture = _frames[f & LifeRecorder.F_FRAME]
	art.flip_h = (f & LifeRecorder.F_LEFT) != 0
	art.position = feet
	body.position = feet
	solid.position = feet


## On its own feet now: it runs along a floor as fast as Nib and leaps where the ground goes up, down or away. True = it is there.
const LEAP_TIME := 0.45
const REACH := 200.0
func _travel(goal: Vector2, delta: float, steady := true) -> bool:
	if _leap >= 0.0:
		_leap = minf(_leap + delta / LEAP_TIME, 1.0)
		feet = _from.lerp(_to, _leap) + Vector2(0, -72.0 * 4.0 * _leap * (1.0 - _leap))
		art.texture = _frames[Player.FRAMES.find("jump")]
		grounded = false
		if _leap >= 1.0:
			_leap = -1.0
			feet = _to
			grounded = true
		_put()
		return false
	var dx := goal.x - feet.x
	if absf(dx) < 5.0 and absf(goal.y - feet.y) < 6.0:
		return true
	if not steady:                       # he is in the air: it looks where he comes down
		return true
	var way := signf(dx)
	var floor_ahead := _ground(feet.x + way * 14.0)
	var far := after == After.WAIT and absf(dx) > REACH
	if not far and absf(dx) > 5.0 and absf(floor_ahead - feet.y) < 3.0:
		feet.x += clampf(dx, -260.0 * delta, 260.0 * delta)
		_run += 1
		art.texture = _frames[Player.FRAMES.find("run%d" % (1 + _run / 6 % 2))]
		art.flip_h = way < 0.0
		grounded = true
		_put()
		return false
	var to := goal
	if absf(dx) > REACH and after != After.WAIT:      # WAIT: all the way in one go
		var x := feet.x + way * REACH
		to = Vector2(x, _ground(x))
		if to.y == INF:                  # nothing there: right across to him
			to = goal
	_from = feet
	_to = to
	_leap = 0.0
	art.flip_h = way < 0.0
	return false


## The first floor under x from a little above its head.
func _ground(x: float) -> float:
	var q := PhysicsRayQueryParameters2D.create(to_global(Vector2(x, feet.y - 60.0)), to_global(Vector2(x, 740)), 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	return to_local(hit.position).y if hit else INF


func _put() -> void:
	moved = true
	art.position = feet
	body.position = feet
	solid.position = feet


func _step(p: Player, n: int, k: int) -> void:
	_place(n - 1 - k if reverse else k, false)
	art.visible = true
	if touch == Touch.KILLS and p.is_active() and _hurt_rect().intersects(_nib_hurt(p)):
		kills += 1
		art.modulate.a = 0.9                         # the cause shows: a Nib forms on him
		p.die(&"ghost")


func _place(i: int, still: bool) -> void:
	var at := Vector2(rec.x[i], rec.y[i])
	moved = not still and at != feet
	feet = at
	var f: int = rec.f[i]
	grounded = (f & LifeRecorder.F_GROUND) != 0
	art.texture = _frames[f & LifeRecorder.F_FRAME]
	art.flip_h = (f & LifeRecorder.F_LEFT) != 0
	var flipped := (f & LifeRecorder.F_FLIP) != 0
	art.flip_v = flipped
	art.offset = -Player.FEET if not flipped else Vector2(-Player.FEET.x, -(Player.CELL.y - Player.FEET.y))
	art.position = feet
	body.position = feet
	solid.position = feet


func _set_body(on: bool) -> void:
	body.collision_layer = (1 << 1) if on and presses else 0
	solid_shape.set_deferred("disabled", not (on and touch == Touch.SOLID))


func _begin_fade() -> void:
	phase = Phase.FADE
	_set_body(false)
	_fade_left = maxf(fade, 0.0)
	if _fade_left <= 0.0:
		_finish()


func _finish() -> void:
	phase = Phase.DONE
	if end == End.VANISH:
		art.visible = false
	else:
		art.modulate.a = alpha
	ended.emit(self)


func _hurt_rect() -> Rect2:
	return Rect2(feet - Vector2(HURT.x / 2.0, HURT.y + 1.0), HURT)


func _nib_hurt(p: Player) -> Rect2:
	var hs := p.tuning.hurtbox_size * p.body_scale
	var top := p.global_position.y - hs.y - 1.5 if not p.is_flipped() else p.global_position.y + 1.5
	return Rect2(Vector2(p.global_position.x - hs.x / 2.0, top), hs)


func can_hurt() -> bool:
	return touch == Touch.KILLS or after in [After.TURN, After.WAIT]      # WAIT: it takes the floor from under him, or comes for him


func pursues() -> bool:
	return after == After.TURN


func dynamic_reach() -> bool:
	return touch == Touch.SOLID or after != After.NOTHING


func _draw() -> void:
	super()
	if Game.debug_overlay and phase == Phase.SHOW:
		draw_rect(_hurt_rect(), Color(0.6, 0.2, 1.0, 0.35))
