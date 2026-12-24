extends TrapBase
## Batch 14 (reference L44 S3 and S4, docs/research/batch14_l44_measured.md): Nib is a ship (Player.ride). Left / Right turn him as long as they
## are held, Jump pushes him the way his head points, and nothing else moves him. He glides on when the push ends. A stage has one of these and no
## other movement rule. No class_name (that would need an import): `const ShipRide := preload("res://traps/ship_ride.gd")`. It is there from the start of every life; it is never seen itself.
##
##   turn_speed     deg/s while Left / Right is held, at once and with no turning on afterwards
##   thrust         pt/s² while Jump is held, towards his head; top_speed 0 = none
##   drag           pt/s² by which he slows down by himself (a steady brake: from 180 pt/s he stands after 3 s); 0 = never
##   sink           pt/s downwards at which the drag lets him end, instead of standing still (S4: he sinks slowly). Needs drag > 0
##   gravity        pt/s² downwards, a true pull (he gets faster and faster), for a stage that wants it; 0 = none
##   start_angle    deg, 0 = upright, + = leaning to the right (clockwise)
##   field          the edges join: his middle leaving this rect through one side comes in at the other, speed and angle kept. No area = off
##   joins          ±: which edges join: "all" (default), "sides" (left and right only), "ends" (top and bottom only). An edge that does not
##                  join stops him: his middle stays inside (with edge_kills he dies there)
##   solid          the terrain is hard for him (off = he flies through everything that is not a hazard)
##   land_speed     a floor met faster than this (pt/s towards it) kills him; 0 = any touch, −1 = never
##   land_tilt      a floor met leaning more than this (deg) kills him; −1 = never
##   bump_speed     the same as land_speed for walls and undersides; what does not kill him only stops the part of his speed that goes into it
##   rights_itself  standing on a floor he comes upright by himself unless a turn button is held
## Standing on a floor he is still until Jump pushes him off (Player.is_on_floor() is true there, so an ordinary door takes him). In the air only a
## door with enter_airborne does.
##
## Signals: triggered = his first button of the life (so other traps can say fire_with = this one); thrusted at the start of every push, turned at
## the start of every turn (left or right), wrapped(ride, side) with every joined edge he crosses, landed and lifted.

signal thrusted(ride: TrapBase)
signal turned(ride: TrapBase)
signal wrapped(ride: TrapBase, side: Vector2)
signal landed(ride: TrapBase)
signal lifted(ride: TrapBase)

const BODY := Vector2(0, -18)            ## His middle, from his feet; he turns round it.
const FLOOR_N := -0.7                    ## A surface whose normal points up more than this is a floor.
const RIGHTING := 360.0                  ## deg/s
const FLAKE_LIFE := 0.32

@export var turn_speed := 133.0
@export var thrust := 215.0
@export var top_speed := 0.0
@export var drag := 60.0
@export var sink := 0.0
@export var gravity := 0.0
@export var start_angle := 0.0
@export var field := Rect2()
@export_enum("all", "sides", "ends") var joins := "all"
@export var edge_kills := false
@export var solid := false
@export var land_speed := 90.0
@export var land_tilt := 35.0
@export var bump_speed := 90.0
@export var rights_itself := true

var angle := 0.0             ## deg, not wrapped to 360.
var speed := Vector2.ZERO    ## pt/s
var pushing := false
var standing := false
var turning := 0
var pushes := 0              ## Pushes of this life.
var laps := 0                ## Joined edges crossed in this life.
var nib: Player
var _twin: Sprite2D          ## field: his other half on the other side of an edge.
var _flakes: Array[Dictionary] = []
var _n := 0


func _build() -> void:
	def_id = &"ship_ride"
	z_index = 2
	_take.call_deferred()


func _take() -> void:
	nib = stage_player()
	if nib and enabled:
		nib.ride = self
		nib.velocity = Vector2.ZERO
		nib.global_position = stage_node().to_global(stage_node().start_point())      # a frame of falling may already lie behind him
		if field.has_area():        # he goes under the frame of the field, and out of it on the other side
			nib.z_index = 0
			z_index = 0
			_twin = Sprite2D.new()
			_twin.name = "OtherHalf"
			_twin.centered = false
			_twin.scale = nib.sprite.scale
			add_child(_twin)
		ride_reset(nib)


func _restore() -> void:
	_flakes.clear()


## Where his middle is.
func middle() -> Vector2:
	return nib.global_position + BODY if nib else Vector2.ZERO


## The way his head points.
func heading() -> Vector2:
	return Vector2.UP.rotated(deg_to_rad(angle))


func ride_reset(p: Player) -> void:
	nib = p
	angle = start_angle
	speed = Vector2.ZERO
	pushing = false
	standing = solid
	turning = 0
	pushes = 0
	laps = 0
	_flakes.clear()
	_show_nib()


func ride_step(p: Player, delta: float) -> void:
	nib = p
	var on := p.input_enabled
	var side := int(signf(Input.get_axis("move_left", "move_right"))) if on else 0
	if p.reverse_x:
		side = -side
	var push := on and Input.is_action_pressed("jump")
	if (side != 0 or push) and state == State.BEFORE:
		fire(p)
	if side != 0 and side != turning:
		turned.emit(self)
	turning = side
	if push and not pushing:
		pushes += 1
		p.last_jump_press_frame = Engine.get_physics_frames()
		thrusted.emit(self)
	pushing = push
	var was := angle
	angle += turn_speed * side * delta
	if standing and side == 0 and rights_itself:
		angle = move_toward(angle, roundf(angle / 360.0) * 360.0, RIGHTING * delta)
	if standing:
		_stand(was, delta)
	else:
		_fly(delta)
	if not p.is_active():
		return
	_edges()
	p.velocity = speed
	_puff(delta)
	_show_nib()


## Half the height of his turned body.
func _half_height(a: float) -> float:
	var s := nib.tuning.collider_size / 2.0
	var r := deg_to_rad(a)
	return absf(cos(r)) * s.y + absf(sin(r)) * s.x


func _stand(was: float, delta: float) -> void:
	speed = Vector2.ZERO
	if pushing and heading().y < -0.1:
		standing = false
		lifted.emit(self)
		_fly(delta)
		return
	_turn_shapes()
	nib.global_position.y -= _half_height(angle) - _half_height(was) + 1.0
	nib.velocity = Vector2(0, 240)
	nib.move_and_slide()                  # is_on_floor() for the door and for whatever asks
	if not nib.is_on_floor():
		standing = false
		speed = Vector2(0, maxf(0.0, nib.velocity.y)) if gravity > 0.0 else Vector2.ZERO
		lifted.emit(self)


func _fly(delta: float) -> void:
	if pushing:
		speed += heading() * thrust * delta
	speed.y += gravity * delta
	if drag > 0.0:
		speed = speed.move_toward(Vector2(0, sink), drag * delta)
	if top_speed > 0.0:
		speed = speed.limit_length(top_speed)
	if not solid:
		nib.global_position += speed * delta
		return
	_turn_shapes()
	var way := speed * delta
	for i in 3:
		var hit := nib.move_and_collide(way, false, 0.08, true)
		if hit == null:
			return
		var n := hit.get_normal()
		var into := -speed.dot(n)
		if n.y < FLOOR_N:
			if into <= 0.0:               # he is just leaving it
				way = hit.get_remainder()
				continue
			var lean := absf(wrapf(angle, -180.0, 180.0))
			if (land_speed >= 0.0 and into >= land_speed) or (land_tilt >= 0.0 and lean > land_tilt):
				nib.die(&"hazard")
				return
			standing = true
			speed = Vector2.ZERO
			landed.emit(self)
			return
		if bump_speed >= 0.0 and into >= bump_speed:
			nib.die(&"hazard")
			return
		if into > 0.0:
			speed += n * into
		way = hit.get_remainder().slide(n)


func _edges() -> void:
	if not field.has_area():
		return
	var m := middle()
	var off := Vector2.ZERO
	if m.x < field.position.x:
		off.x = -1.0
	elif m.x > field.end.x:
		off.x = 1.0
	if m.y < field.position.y:
		off.y = -1.0
	elif m.y > field.end.y:
		off.y = 1.0
	if off == Vector2.ZERO:
		return
	var through := Vector2(off.x if joins != "ends" else 0.0, off.y if joins != "sides" else 0.0)
	if through != off:
		if edge_kills:
			nib.die(&"hazard")
			return
		var stay := m.clamp(field.position, field.end)
		if through.x != off.x:
			nib.global_position.x = stay.x
			speed.x = 0.0
		if through.y != off.y:
			nib.global_position.y = stay.y - BODY.y
			speed.y = 0.0
	if through != Vector2.ZERO:
		nib.global_position -= through * field.size
		nib._hurt_stale = maxi(nib._hurt_stale, 1)       # what he touched on the other side is no longer there
		laps += 1
		wrapped.emit(self, through)


func _turn_shapes() -> void:
	var r := deg_to_rad(angle)
	for c: CollisionShape2D in [nib.shape, nib.hurt_shape]:
		c.position = BODY
		c.rotation = r


func _show_nib() -> void:
	if nib == null:
		return
	_turn_shapes()
	var s := nib.sprite
	s.position = BODY
	s.offset = -Vector2(6, 8)
	s.rotation = deg_to_rad(angle)
	s.flip_h = false
	if nib.is_active():
		var a := "idle" if standing or not pushing else "jump"
		if s.animation != a:
			s.play(a)
	if _twin:
		var m := middle()
		var off := Vector2.ZERO
		if joins != "ends":
			off.x = field.size.x if m.x < field.position.x + 20.0 else (-field.size.x if m.x > field.end.x - 20.0 else 0.0)
		if off.x == 0.0 and joins != "sides":
			off.y = field.size.y if m.y < field.position.y + 20.0 else (-field.size.y if m.y > field.end.y - 20.0 else 0.0)
		_twin.visible = off != Vector2.ZERO and nib.is_active()
		if _twin.visible:
			_twin.texture = s.sprite_frames.get_frame_texture(s.animation, s.frame)
			_twin.global_position = m + off
			_twin.offset = s.offset
			_twin.rotation = s.rotation


func _puff(delta: float) -> void:
	if pushing:
		_n += 1
		if _n % 2 == 0:
			var side := float((_n / 2 * 7) % 9 - 4)
			var back := -heading()
			_flakes.append({"p": to_local(middle()) + back * 18.0 + back.orthogonal() * side * 1.5, "v": back * 150.0 + back.orthogonal() * side * 9.0,
				"t": 0.0, "s": 6.0 if (_n / 2) % 3 == 0 else 3.0})
	if _flakes.is_empty():
		return
	for f in _flakes:
		f.t += delta
		f.p += f.v * delta
	_flakes = _flakes.filter(func(f: Dictionary) -> bool: return f.t < FLAKE_LIFE)
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if nib and nib.state == Player.State.DOOR and nib.sprite.rotation != 0.0:
		nib.sprite.rotation = 0.0         # the door takes him upright
	if _twin and nib and not nib.is_active():
		_twin.visible = false
	if nib and not nib.is_active() and not _flakes.is_empty():
		_flakes.clear()
		queue_redraw()


func _on_trigger(_p: Player) -> void:
	_set_state(State.AFTER)


## ---- What a player does to get somewhere (SolutionBot: ship, hang, turn) ----------------------------------------------------------------
## The buttons for this frame, (turn −1 / 0 / +1, push 0 / 1), to come to `to` (his middle, stage coords) at `cruise` pt/s at most, `stop` = and
## to come to rest there. A place outside a joined field means: over that edge.
func pilot(to: Vector2, cruise: float, stop: bool) -> Vector2i:
	var way := to - middle()
	var dist := way.length()
	var brake := maxf(20.0, thrust * 0.4 + drag)
	var want := way.normalized() * (minf(cruise, sqrt(2.0 * brake * maxf(0.0, dist - 4.0)) * 0.8) if stop else cruise)
	var miss := want - speed
	if gravity == 0.0:
		miss.y -= (sink if drag > 0.0 else 0.0) * 0.5
		if miss.length() < (12.0 if standing or stop else 22.0):
			return Vector2i.ZERO
	var off := wrapf(rad_to_deg(Vector2.UP.angle_to(miss * 1.5 + Vector2.UP * gravity)) - angle, -180.0, 180.0)      # against a pull he keeps his head up
	var step := turn_speed / Engine.physics_ticks_per_second
	var turn := 0 if absf(off) <= step * 2.0 else int(signf(off))
	return Vector2i(turn, 1 if absf(off) < 16.0 and miss.dot(heading()) > 0.0 else 0)


## Buttons that bring him to that angle: −1 / 0 / +1.
func turn_to(deg: float) -> int:
	var off := wrapf(deg - angle, -180.0, 180.0)
	return 0 if absf(off) <= turn_speed / Engine.physics_ticks_per_second * 0.6 else int(signf(off))


func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return false


func _draw() -> void:
	super()
	for f in _flakes:
		var s: float = f.s if f.t < FLAKE_LIFE * 0.6 else 3.0
		draw_rect(Rect2((f.p as Vector2 - Vector2(s, s) / 2.0).snapped(Vector2(1.5, 1.5)), Vector2(s, s)), SunsetMint.INK)
	if Game.debug_overlay and field.has_area():
		draw_rect(field, UiTheme.C.gold, false, 1.0)
