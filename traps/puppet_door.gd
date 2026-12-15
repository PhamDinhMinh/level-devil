class_name PuppetDoor
extends TrapBase
## Phase 4.2 (reference L10 S5 "the door copies your input"): the exit door is a body of its own that
## moves with the player's Left / Right / Jump, with the player's run speed, jump and gravity (P-S2),
## its own collision against terrain (L1) and its own deaths:
##   - touching a Hazard (L3) or falling below kill_y breaks it: the player dies (cause &"door");
##   - Nib enters it like any exit (ExitDoor child: grounded, feet within 15 pt x / 6 pt y).
## It copies input only while TRIGGERED: from the start when `start_active`, else once fired (a
## trigger_rect zone, a chain with fire_with, or a FirstInput). `mirror_x` inverts its left/right (an
## ADDED variant; the reference door copies, it does not mirror). The door body never blocks Nib.

const SIZE := Vector2(30, 48)

@export var door_feet := Vector2(1000, 288)        ## Bottom-centre, stage-local.
@export var trigger_rect := Rect2()
@export var start_active := true
@export var mirror_x := false
@export var kill_y := 420.0
@export var speed_k := 1.0                          ## × the player's run speed.
## Phase 4.2 (010·5): x lines (stage-local) the door's feet cross; each emits passed(self, i) once per
## life, the first time the door crosses it (either way), so other traps can chain on the door's place
## (fire_with this door, fire_signal "passed", fire_count = the order of the crossing).
@export var marks: Array[float] = []

signal broken(trap: PuppetDoor, cause: StringName)
signal passed(trap: PuppetDoor, index: int)

var body: CharacterBody2D
var door: ExitDoor
var hurt: Area2D
var broken_count := 0
var _jump_held := false
var _air_frames := 0
var _marks_hit: Array[bool] = []


func _build() -> void:
	def_id = &"puppet_door"
	body = CharacterBody2D.new()
	body.name = "DoorBody"
	body.collision_layer = 0                # never blocks Nib
	body.collision_mask = 1 << 0            # terrain and solid traps
	body.floor_snap_length = 4.0
	add_child(body)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = SIZE - Vector2(2, 0)
	cs.shape = r
	cs.position = Vector2(0, -SIZE.y / 2.0)
	body.add_child(cs)
	hurt = Area2D.new()
	hurt.name = "DoorHurt"
	hurt.collision_layer = 0
	hurt.collision_mask = 1 << 2            # L3 Hazard
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = SIZE - Vector2(8, 6)
	hs.shape = hr
	hs.position = Vector2(0, -SIZE.y / 2.0 - 1.5)
	hurt.add_child(hs)
	body.add_child(hurt)
	door = ExitDoor.new()
	door.name = "Door"
	body.add_child(door)
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)


func _restore() -> void:
	body.position = door_feet
	body.velocity = Vector2.ZERO
	door.position = Vector2.ZERO
	door.enabled = true
	_jump_held = false
	_air_frames = 0
	_marks_hit.resize(marks.size())
	_marks_hit.fill(false)
	body.visible = true


func reset() -> void:
	super()
	body.reset_physics_interpolation()


func _on_trigger(_p: Player) -> void:
	_cue("trap")


## Door feet now (stage-local).
func feet() -> Vector2:
	return body.position


func _physics_process(delta: float) -> void:
	# start_active: copying from the start, but the trap stays BEFORE (a clean reset) until the first
	# input that moves the door, which fires it.
	var copying := state == State.TRIGGERED or (start_active and state == State.BEFORE)
	if not copying or not enabled:
		return
	var p := stage_player()
	if p == null:
		return
	var t := p.tuning
	var live := p.is_active() and p.input_enabled
	var axis := Input.get_axis("move_left", "move_right") if live else 0.0
	if state == State.BEFORE and live and (axis != 0.0 or Input.is_action_pressed("jump")):
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
	if mirror_x:
		axis = -axis
	body.velocity.x = axis * t.run_speed * speed_k
	var on_floor := body.is_on_floor()
	_air_frames = 0 if on_floor else _air_frames + 1
	var jump := live and Input.is_action_pressed("jump")
	if jump and not _jump_held and _air_frames <= t.coyote_frames:
		body.velocity.y = t.jump_velocity
		_air_frames = t.coyote_frames + 1
	if not jump and body.velocity.y < 0.0 and _jump_held:
		body.velocity.y *= t.jump_cut            # same variable height as Nib
	_jump_held = jump
	body.velocity.y = minf(body.velocity.y + t.gravity * delta, t.max_fall_speed)
	var x0 := body.position.x
	body.move_and_slide()
	_check_marks(x0, body.position.x)
	if body.is_on_floor() and body.velocity.y > 0.0:
		body.velocity.y = 0.0
	if not p.is_active():
		return
	if body.position.y > kill_y:
		_break(p, &"door_fall")
		return
	for a in hurt.get_overlapping_areas():
		if a is Hazard and a.active:
			_break(p, &"door_hazard")
			return


func _check_marks(x0: float, x1: float) -> void:
	for i in marks.size():
		if _marks_hit[i]:
			continue
		var m := marks[i]
		if (x0 > m and x1 <= m) or (x0 < m and x1 >= m):
			_marks_hit[i] = true
			passed.emit(self, i)


func _break(p: Player, cause: StringName) -> void:
	broken_count += 1
	door.enabled = false
	body.visible = false
	broken.emit(self, cause)
	_set_state(State.AFTER)
	p.die(&"door")


func can_hurt() -> bool:
	return true      # a broken door kills the run


func trigger_rects() -> Array[Rect2]:
	if trigger_rect.size == Vector2.ZERO:
		return []
	return [Rect2(trigger_rect.position + position, trigger_rect.size)]
