extends TrapBase
## Batch 15 (reference L45 S1, docs/research/batch15_l45_measured.md): the buttons change hands. Nib runs and jumps as always until he jumps over a
## row of teeth: that throws him against the ceiling, where he hangs, and from then on Left, Right and Jump move something else, with his own run,
## jump and gravity: first the TEETH, then the SWITCH, then the DOOR. No class_name (that would need an import):
## `const Takeover := preload("res://traps/takeover.gd")`. One per stage.
##
## Who obeys: whoever obeys hands the buttons to what he touches.
##   Nib over the teeth        the teeth obey, and go on with his jump from the height where he was
##   teeth touch the switch    the switch obeys. The teeth start back a little, as sharp as before, and with `pace` they go on by themselves: up and
##                             down between the wall and the pit, on the side of the pit where they are
##   switch touches the teeth  the teeth obey again (the switch starts back)
##   switch touches the door   the door obeys. The switch goes home: it slides out of the ground at switch_feet again after `again` s
##   teeth and the door        break the door, whichever of the two came: he dies (cause door)
##   door touches the switch   it is pressed: Nib falls from the ceiling, and from then on the door AND Nib obey, Nib the other way round
##   anything in the pit       he dies (cause fall)
## Two that touch when the buttons change hands have to come apart before their touch counts again.
##
##   teeth_feet    middle of the row on the floor; `teeth` = number of teeth. They come out when the trap fires (trigger_rect or fire_with)
##   switch_feet   home of the switch, `first` s after the throw. If the teeth stand there, it comes out beside them
##   door          the stage's ExitDoor, which the trap moves
##   ceiling_y     underside he hangs from; floor_y the floor he falls to in fall_time s, turning over once
##   pace          pt/s of teeth that nobody leads any more (0 = they stand still); pace_left / pace_right: from where to where their middle goes
##   pit_x         middle of the pit. Whoever obeys and passes it in the air: crossed_right / crossed_left (a pit edge can break off behind him)
## Signals for fire_with + fire_signal (fire_count = the n-th): thrown, handed (every change), pressed, dropped, crossed_right, crossed_left.

signal thrown(trap: TrapBase)
signal handed(trap: TrapBase)
signal pressed(trap: TrapBase)
signal dropped(trap: TrapBase)
signal crossed_right(trap: TrapBase)
signal crossed_left(trap: TrapBase)

enum Who { NIB, TEETH, SWITCH, DOOR, BOTH }

const MIDDLE := Vector2(0, -18)      ## His middle from his feet: he turns over round it.
const SWITCH := Vector2(24, 12)
const SUNK := 6.0                    ## A pressed switch keeps half of itself out.
const POP := 0.1
const START_BACK := 10.0             ## Room between two after the buttons have changed hands (pt), at BACK_SPEED.
const BACK_SPEED := 300.0
const OUT := 40.0                    ## This far under the room something that fell is lost.


## One thing that can obey: a body with Nib's movement, its picture, and the box that touches others (narrower than the picture).
class Thing extends CharacterBody2D:
	var box := Vector2.ONE
	var touch_w := 1.0
	var art: Node2D
	var back := 0.0                  ## Way it still starts back.
	var _air := 0
	var _jumped := false

	## stands_w: width of what it stands on (the teeth would else run over a pit that is no wider than they are).
	func setup(nam: String, size: Vector2, touch: float, picture: Node2D, stands_w := 0.0) -> void:
		name = nam
		box = size
		touch_w = touch
		collision_layer = 0          # nobody stands on it or is stopped by it
		collision_mask = 1
		floor_snap_length = 4.0
		var cs := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(stands_w if stands_w > 0.0 else size.x, size.y)
		cs.shape = r
		cs.position = Vector2(0, -size.y / 2.0)
		add_child(cs)
		art = picture
		add_child(art)

	func put(feet: Vector2) -> void:
		position = feet
		velocity = Vector2.ZERO
		back = 0.0
		_air = 0
		_jumped = false

	func area() -> Rect2:
		return Rect2(position.x - touch_w / 2.0, position.y - box.y, touch_w, box.y)

	## One frame of Nib's movement (Player with the P-S2 numbers of the stage).
	func step(axis: float, jump: bool, t: PlayerTuning, delta: float, run := 0.0) -> void:
		if back != 0.0:
			var way := move_toward(back, 0.0, BACK_SPEED * delta)
			velocity.x = (back - way) / delta
			back = way
		elif axis != 0.0:
			velocity.x = signf(axis) * (run if run > 0.0 else t.run_speed)
		else:
			velocity.x = move_toward(velocity.x, 0.0, t.run_speed / t.decel_time * delta)
		if is_on_floor():
			_air = 0
			_jumped = false
		else:
			_air += 1
		if jump and not _jumped and _air <= t.coyote_frames:
			velocity.y = t.jump_velocity
			_jumped = true
		velocity.y = minf(velocity.y + t.gravity * delta * 0.5, t.max_fall_speed)
		move_and_slide()
		velocity.y = minf(velocity.y + t.gravity * delta * 0.5, t.max_fall_speed)


@export var trigger_rect := Rect2()
@export var teeth_feet := Vector2(780, 480)
@export var teeth := 2
@export var switch_feet := Vector2(200, 480)
@export var door: NodePath
@export var ceiling_y := 240.0
@export var floor_y := 480.0
@export var pit_x := 0.0
@export var first := 0.8
@export var again := 1.0
@export var fall_time := 1.0
@export var pace := 0.0
@export var pace_left := Vector2.ZERO
@export var pace_right := Vector2.ZERO

var who := Who.NIB
var hand_overs := 0                  ## Changes of this life.
var t_body: Thing
var s_body: Thing
var d_body: Thing
var exit: ExitDoor
var _door_home := Vector2.ZERO
var _switch_out := false             ## It is out of the ground and not pressed yet.
var _apart := true                   ## false: the last two still touch since the buttons changed hands.
var _jump_held := false
var _fall := -1.0                    ## Seconds he has been falling; -1 = he is not.
var _hang := Vector2.ZERO
var _way := 0.0                      ## The way the teeth walk by themselves; 0 = they are led.


func _build() -> void:
	def_id = &"takeover"
	z_index = 0                      # behind the terrain: teeth and switch come out of it
	var row := Spikes.new()
	row.name = "Row"
	row.count = teeth
	row.visual_hazard = true
	row.position = Vector2(-teeth * 12.0, -12.0)
	var holder := Node2D.new()
	holder.add_child(row)
	t_body = Thing.new()
	t_body.setup("Teeth", Vector2(teeth * 24.0, 12), teeth * 24.0 - 6.0, holder, teeth * 24.0 - 18.0)
	add_child(t_body)
	var nub := BlockVisual.new()
	nub.name = "Nub"
	nub.rect = Rect2(-SWITCH.x / 2.0, -SWITCH.y, SWITCH.x, SWITCH.y)
	nub.nub = true
	nub.switch = true
	nub.nub_base = Vector2(0, 1)
	s_body = Thing.new()
	s_body.setup("SwitchBody", SWITCH, SWITCH.x - 4.0, nub)
	add_child(s_body)
	nub.z_index = 0                  # after add_child: BlockVisual._ready sets z 1
	d_body = Thing.new()
	d_body.setup("DoorBody", Vector2(28, 48), 28.0, Node2D.new())
	add_child(d_body)
	exit = get_node_or_null(door) as ExitDoor
	if exit:
		_door_home = exit.position
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _restore() -> void:
	who = Who.NIB
	hand_overs = 0
	_switch_out = false
	_apart = true
	_jump_held = false
	_fall = -1.0
	_way = 0.0
	t_body.put(teeth_feet)
	t_body.art.position = Vector2(0, 12)
	_bite(false)
	s_body.put(switch_feet)
	s_body.art.position = Vector2(0, SWITCH.y)
	s_body.visible = false
	d_body.put(_door_home)
	if exit:
		exit.position = _door_home
		exit.visible = true
	var p := stage_player() if is_inside_tree() else null
	if p:
		_let_go(p)


## Nib is himself again: no ride, upright, his buttons the right way round.
func _let_go(p: Player) -> void:
	if p.ride == self:
		p.ride = null
	p.rotation = 0.0
	if p.reverse_x:
		p.set_controls(false, p.jump_mode, p.jump_scale)


func ride_reset(p: Player) -> void:
	_let_go(p)


func _bite(on: bool) -> void:
	for h in t_body.find_children("*", "Hazard", true, false):
		(h as Hazard).active = on


func _on_trigger(_p: Player) -> void:
	_cue("trap")
	_tween().tween_property(t_body.art, "position", Vector2.ZERO, POP)
	_after(POP * 0.5, func() -> void: _bite(true))


## ---- one frame ----------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not enabled or not p.is_active() or state == State.BEFORE:
		return
	if who == Who.NIB:
		if (p.global_position.x - t_body.global_position.x) * signf(teeth_feet.x - pit_x) >= 0.0 and not p.is_on_floor():
			_throw(p)
		return
	var t := p.tuning
	var axis := Input.get_axis("move_left", "move_right") if p.input_enabled else 0.0
	var held := p.input_enabled and Input.is_action_pressed("jump")
	var jump := held and not _jump_held
	_jump_held = held
	var led := leader()
	for b: Thing in [t_body, s_body, d_body]:
		var x := b.position.x
		if b == t_body and b != led and _way != 0.0 and b.back == 0.0:
			_pace(t, delta)
		else:
			b.step(axis if b == led else 0.0, jump and b == led, t, delta)
		if b == led:
			_cross(x, b)
		if b.position.y > Stage.ROOM.y + OUT:
			p.die(&"fall")
			return
	if exit:
		exit.position = d_body.position
	_meet(p)


## The teeth on their own: up and down on their side of the pit.
func _pace(t: PlayerTuning, delta: float) -> void:
	var ends := pace_left if t_body.position.x < pit_x else pace_right
	if (t_body.position.x - (ends.y if _way > 0.0 else ends.x)) * _way >= 0.0:
		_way = -_way
	t_body.step(_way, false, t, delta, pace)


## The thing the buttons move now (null = Nib alone).
func leader() -> Thing:
	match who:
		Who.TEETH: return t_body
		Who.SWITCH: return s_body
		Who.DOOR, Who.BOTH: return d_body
	return null


## Its place, for the bot (`led X`).
func led_x() -> float:
	var b := leader()
	if b:
		return b.position.x
	var p := stage_player()
	return p.position.x if p else 0.0


func _cross(from: float, b: Thing) -> void:
	if pit_x == 0.0 or b.position.y > floor_y:
		return
	if from < pit_x and b.position.x >= pit_x:
		crossed_right.emit(self)
	elif from > pit_x and b.position.x <= pit_x:
		crossed_left.emit(self)


func _throw(p: Player) -> void:
	who = Who.TEETH
	hand_overs += 1
	_jump_held = true                # a Jump still held is his own, not the teeth's
	_hang = Vector2(p.position.x, ceiling_y)
	t_body.position.y = p.position.y          # they go on with his jump: as high as he was, as fast as he was
	t_body.velocity = p.velocity
	t_body._jumped = true
	p.ride = self
	p.velocity = Vector2.ZERO
	p.position = _hang
	p.rotation = PI
	Audio.play("jump")
	thrown.emit(self)
	handed.emit(self)
	_after(first, _come_out)


func _come_out() -> void:
	var feet := switch_feet
	var room := (t_body.box.x + SWITCH.x) / 2.0 + START_BACK
	if absf(t_body.position.x - feet.x) < room and absf(t_body.position.y - feet.y) < 60.0:
		var side := 1.0 if feet.x >= t_body.position.x else -1.0
		feet.x = t_body.position.x + side * room
	s_body.put(feet)
	s_body.visible = true
	s_body.art.position = Vector2(0, SWITCH.y)
	var tw := _tween()
	tw.tween_property(s_body.art, "position", Vector2.ZERO, POP)
	tw.tween_callback(func() -> void:
		_switch_out = true
		_apart = true)


func _hand_to(next: Who, from: Thing, to: Thing) -> void:
	who = next
	hand_overs += 1
	_apart = false
	var side := 1.0 if from.position.x > to.position.x or (from.position.x == to.position.x and from.velocity.x < 0.0) else -1.0
	var room := (from.box.x + to.box.x) / 2.0 + START_BACK
	from.back = side * maxf(0.0, room - absf(from.position.x - to.position.x))
	from.velocity = Vector2(0, maxf(from.velocity.y, 0.0))
	_way = 0.0 if to == t_body or pace <= 0.0 else (side if from == t_body else _way)
	_cue("trap")
	handed.emit(self)


func _meet(p: Player) -> void:
	if _cut_door():
		_break_door(p)
		return
	if not _switch_out:
		return
	var s := s_body.area()
	if who == Who.TEETH or who == Who.SWITCH:
		var touch := s.intersects(t_body.area())
		if not touch:
			_apart = true
		elif _apart:
			if who == Who.TEETH:
				_hand_to(Who.SWITCH, t_body, s_body)
			else:
				_hand_to(Who.TEETH, s_body, t_body)
			return
	if who == Who.SWITCH and s.intersects(d_body.area()):
		_hand_to(Who.DOOR, s_body, d_body)
		s_body.back = 0.0
		s_body.visible = false
		_switch_out = false
		s_body.put(switch_feet)
		_after(again, _come_out)
	elif who == Who.DOOR and s.intersects(d_body.area()):
		_press(p)


## The teeth as they are drawn against the door, a little narrower than its picture.
func _cut_door() -> bool:
	var leaf := Rect2(d_body.position.x - 11.0, d_body.position.y - 46.0, 22.0, 42.0)
	for q in Spikes.tooth_rects(teeth, false):
		q.position += t_body.position + Vector2(-teeth * 12.0, -12.0)
		if q.intersects(leaf):
			return true
	return false


## The door flies to pieces where it stands, so that it can be seen what has killed him.
func _break_door(p: Player) -> void:
	if exit:
		exit.visible = false
		var tex := AtlasTexture.new()
		tex.atlas = ExitDoor.TEX
		tex.region = Rect2(Vector2.ZERO, ExitDoor.TEX.get_size())
		var burst := DeathBurst.new()
		burst.setup(tex, 1, Settings.get_value("gameplay/reduced_motion"))
		burst.position = d_body.position
		stage_node().add_child(burst)      # the stage clears it away with a new life
	p.die(&"door")


func _press(p: Player) -> void:
	_switch_out = false
	s_body.art.position = Vector2(0, SUNK)
	_fall = 0.0
	p.sprite.play("fall")
	_cue("trap")
	pressed.emit(self)


## Player.ride: he hangs still, or falls and turns over.
func ride_step(p: Player, delta: float) -> void:
	p.velocity = Vector2.ZERO
	if _fall < 0.0:
		p.sprite.play("idle")
		p.position = _hang
		return
	_fall += delta
	var k := minf(1.0, _fall / fall_time)
	var top := _hang - MIDDLE
	var mid := top.lerp(Vector2(_hang.x, floor_y) + MIDDLE, k)
	p.rotation = PI * (1.0 - k)
	p.position = mid - MIDDLE.rotated(p.rotation)
	if k >= 1.0:
		p.ride = null
		p.rotation = 0.0
		p.position = Vector2(_hang.x, floor_y)
		p.set_controls(true, p.jump_mode, p.jump_scale)
		who = Who.BOTH
		hand_overs += 1
		dropped.emit(self)
		handed.emit(self)


## ---- for the validators -------------------------------------------------------------------------

func dynamic_reach() -> bool:
	return true


func can_hurt() -> bool:
	return true


func trigger_rects() -> Array[Rect2]:
	if trigger_rect.size == Vector2.ZERO:
		return []
	return [Rect2(trigger_rect.position + position, trigger_rect.size)]


func _draw() -> void:
	super()
