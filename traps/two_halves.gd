class_name TwoHalves
extends TrapBase
## Level 048·2 "The One Below" (docs/BATCH_17_20_REWORK_BUILD.md §3): a bank and its picture in the water, with a Nib in each. The one in the water is the real
## one: what stands in his half kills and carries, what stands in the other half is only a picture. Where neither half has ground he falls through the surface,
## meets himself and comes up as the other one: the water goes over to that half. Past `line_x` the two change over once more by themselves (each crossing).
## The room is built upright: `lower` is written as if it stood above the surface too, and is shown mirrored.
##   upper / lower              the ground of each half (its underside on `surface`)
##   upper_teeth / lower_teeth  tooth rows: x, the ground they stand on, width
##   door                       the stage's ExitDoor; it stands in the lower half and takes only the lower one

signal changed(below: bool)

const WATER := Color("#6FCBE4")
const LIGHT := Color("#A9E2F0")
const THROW := 600.0          ## the speed he comes up with

@export var surface := 360.0
@export var upper: Array[Rect2] = []
@export var lower: Array[Rect2] = []
@export var upper_teeth: Array[Rect2] = []
@export var lower_teeth: Array[Rect2] = []
@export var line_x := 0.0
@export var door: NodePath

var below := true             ## the lower one is the real one
var changes := 0
var _past := false
var _bodies: Array[StaticBody2D] = []      ## [upper, lower]
var _hazards: Array[Array] = [[], []]
var _water: Node2D
var _other: AnimatedSprite2D
var _door_pic: Sprite2D
var _bursts: Node2D


func _build() -> void:
	def_id = &"two_halves"
	process_physics_priority = 60
	_water = Node2D.new()
	_water.z_index = -2
	_water.draw.connect(func() -> void: paint_card(_water))
	add_child(_water)
	for half in 2:
		var root := Node2D.new()
		root.name = "Upper" if half == 0 else "Lower"
		if half == 1:
			root.transform = _mirror()
		add_child(root)
		var ground := RectTerrain.new()
		ground.solids = upper if half == 0 else lower
		ground.world_size = Stage.ROOM
		ground.side_walls = false
		root.add_child(ground)
		(ground.get_node("Body") as StaticBody2D).collision_layer = 0
		var body := StaticBody2D.new()
		body.collision_mask = 0
		add_child(body)
		_bodies.append(body)
		for r in ground.solids:
			var cs := CollisionShape2D.new()
			var sh := RectangleShape2D.new()
			sh.size = r.size
			cs.shape = sh
			cs.position = r.get_center()
			body.add_child(cs)
		for t: Rect2 in (upper_teeth if half == 0 else lower_teeth):
			var n := int(t.size.x / 24.0)
			for i in n:
				var s := Sprite2D.new()
				s.texture = Spikes.TEX_TALL
				s.centered = false
				s.scale = Vector2(3, 3)
				s.position = t.position + Vector2(i * 24.0, -15.0)
				root.add_child(s)
			var hz := Hazard.new()
			var rs := Spikes.tooth_rects(n, true)
			for i in rs.size():
				rs[i].position += t.position - Vector2(0, 15)
			hz.rect = rs[0]
			hz.extra = rs.slice(1)
			add_child(hz)
			_hazards[half].append(hz)
		if half == 1:
			_door_pic = Sprite2D.new()
			_door_pic.centered = false
			_door_pic.scale = Vector2(3, 3)
			_door_pic.texture = ExitDoor.TEX
			root.add_child(_door_pic)
			_other = AnimatedSprite2D.new()
			_other.z_index = 2
			_other.visible = false
			add_child(_other)
			_bursts = Node2D.new()
			_bursts.transform = _mirror()
			_bursts.z_index = 2
			add_child(_bursts)
	_meet.call_deferred()


func _meet() -> void:
	var st := stage_node()
	if st == null:
		return
	st.player_died.connect(func(_s: Stage, _c: StringName) -> void: _after(Stage.FLASH_TIME, _burst))
	var d := _door()
	if d:
		_door_pic.position = d.position + Vector2(-15, -48)
		d.sprite.visible = false


func _mirror() -> Transform2D:
	return Transform2D(Vector2(1, 0), Vector2(0, -1), Vector2(0, 2.0 * surface))


func _door() -> ExitDoor:
	return get_node_or_null(door) as ExitDoor


func _restore() -> void:
	below = true
	changes = 0
	_past = false
	for b in _bursts.get_children():
		b.queue_free()
	_sync()


func _sync() -> void:
	for half in 2:
		var on := (half == 1) == below
		_bodies[half].collision_layer = 1 if on else 0
		for h: Hazard in _hazards[half]:
			h.active = on
	var d := _door()
	if d:
		d.enabled = below
	_water.queue_redraw()


## The two change over.
func change(p: Player) -> void:
	below = not below
	changes += 1
	_sync()
	_cue("trap")
	if state == State.BEFORE:
		fire(p)
	var st := stage_node()
	if st:
		st.tremble(2.0, 0.15)
	changed.emit(below)


static func has_ground(rs: Array[Rect2], x: float) -> bool:
	return rs.any(func(r: Rect2) -> bool: return x >= r.position.x and x <= r.end.x)


func _physics_process(_d: float) -> void:
	var p := stage_player()
	if p == null:
		return
	if p.is_active():
		var at := p.global_position
		if (at.x > line_x) != _past and line_x > 0.0:
			_past = not _past
			change(p)
		if at.y >= surface:
			if has_ground(upper if below else lower, at.x):
				p.die(&"fall")                       # against the ground of the other one
			else:
				p.global_position.y = surface - 1.0
				p.velocity.y = -THROW
				change(p)
	_follow(p)


## The other one: his picture mirrored about the surface.
func _follow(p: Player) -> void:
	var s := p.sprite
	if _other.sprite_frames != s.sprite_frames:
		_other.sprite_frames = s.sprite_frames
	_other.animation = s.animation
	_other.frame = s.frame
	_other.flip_h = s.flip_h
	_other.centered = s.centered
	_other.offset = s.offset
	_other.visible = s.visible and p.visible
	_other.self_modulate = s.self_modulate
	_other.modulate = s.modulate
	_other.material = s.material
	_other.transform = _mirror() * (p.transform * s.transform)
	var d := _door()
	if d:
		_door_pic.texture = d.sprite.texture


func _burst() -> void:
	var p := stage_player()
	if p == null:
		return
	var b := DeathBurst.new()
	b.setup(Player.frame_texture("idle1"), p.facing, Settings.get_value("gameplay/reduced_motion"))
	b.position = p.position
	_bursts.add_child(b)


func paint_card(ci: Object) -> void:
	var dir := 1.0 if below else -1.0
	ci.draw_rect(Rect2(-1200, surface if below else surface - 1200.0, 3696, 1200), WATER)
	for i in 14:                # light on the water
		var h := SunsetMint.hash2(i, 48)
		ci.draw_rect(Rect2(60.0 + i * 88.0 + h % 40, surface + dir * (72.0 + (h / 7) % 200), 24 + h % 30, 3), LIGHT)


func solid_rects() -> Array[Rect2]:
	return lower


func dynamic_reach() -> bool:
	return true


## What he meets depends on which of the two he is, and that on how he went into the gap.
func reads_him() -> bool:
	return true
