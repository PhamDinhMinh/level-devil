class_name FalseClear
extends TrapBase
## Prototype (docs/BATCH_17_20_REWORK_PROPOSAL.md §5, 048·1 "Stage Clear!"): the lie is about the game itself. The first door of a visit takes him, the screen
## goes dark, STAGE n CLEAR, one more mark is lit and the next stage begins. A few steps into it the ground comes apart, and he falls out of the ceiling of the
## stage he has never left. From then on the door is the real one, but before it the screen goes dark once more, by itself: whoever runs on in the dark runs
## into the teeth that come up in it. The room has to be `room_width` 2592: the second screen is the stage that is not there.
##   door         the stage's ExitDoor; shut until he has been fooled once (a death keeps that, Restart forgets it)
##   next_solids  the terrain of the false stage (stage coords, second screen); next_spawn = where he stands in it; next_door = the door painted there
##   next_surface > 0: the false stage is a copy of the start of 048·2 (TwoHalves): water below that height, `next_lower` and `next_lower_teeth` mirrored in it, the
##                door too, and the other Nib. All of it is only drawn. next_rows = tooth rows on the upper ground
##   breaks_at    past this x it comes apart, from behind him forwards
##   lands_at     where he falls out of the ceiling
##   dark_x       past this x the screen goes dark for the second time; teeth (`HiddenSpikes`) hang on this trap's `went_dark` signal

signal went_dark(t: TrapBase)

enum Act { FIRST, LEAVING, AWAY, FALLING, SECOND }

const SECOND_SCREEN := Rect2(1304, 0, 1280, 720)
const OUT := 0.2
const HOLD := 0.4
const IN := 0.2

@export var door: NodePath
@export var next_solids: Array[Rect2] = []
@export var next_spawn := Vector2(1416, 528)
@export var next_door := Vector2(2472, 432)
@export var next_teeth := Rect2()        ## a row of teeth painted there: left end, base, width
@export var next_surface := 0.0
@export var next_lower: Array[Rect2] = []
@export var next_rows: Array[Rect2] = []
@export var next_lower_teeth: Array[Rect2] = []
@export var breaks_at := 1600.0
@export var lands_at := Vector2(624, 100)
@export var dark_x := 900.0

var act := Act.FIRST
var fooled := false
var dark_done := false
var f := 0
var _terrain: RectTerrain
var _next_door: Sprite2D
var _teeth: Node2D
var _halves: Node2D
var _other: AnimatedSprite2D
var _bits: Node2D
var _pieces: Array[Dictionary] = []
var _layer: CanvasLayer
var _fade: ColorRect
var _banner: Label


func _build() -> void:
	def_id = &"false_clear"
	process_physics_priority = 60
	_make_next()
	_bits = Node2D.new()
	_bits.z_index = 1
	_bits.draw.connect(_draw_bits)
	add_child(_bits)
	_layer = CanvasLayer.new()
	_layer.layer = 30
	add_child(_layer)
	_fade = ColorRect.new()
	_fade.color = Color(UiTheme.C.ui_bg, 0.0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_fade)
	_banner = Kit.label("", "HeroLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_banner.add_theme_color_override("font_color", UiTheme.C.green)
	_banner.visible = false
	_layer.add_child(_banner)


func _make_next() -> void:
	_terrain = RectTerrain.new()
	_terrain.name = "NextStage"
	_terrain.solids = next_solids
	_terrain.world_size = Vector2(2592, 720)
	_terrain.side_walls = false
	add_child(_terrain)
	_terrain.z_index = 1
	_next_door = Sprite2D.new()
	_next_door.texture = ExitDoor.TEX
	_next_door.centered = false
	_next_door.scale = Vector2(3, 3)
	_next_door.position = next_door + Vector2(-15, -48)
	add_child(_next_door)
	_teeth = Node2D.new()
	add_child(_teeth)
	for row: Rect2 in [next_teeth] + next_rows:
		_add_row(_teeth, row)
	if next_surface > 0.0:
		_make_halves()


func _add_row(to: Node2D, row: Rect2) -> void:
	for i in int(row.size.x / 24.0):
		var s := Sprite2D.new()
		s.texture = Spikes.TEX_TALL
		s.centered = false
		s.scale = Vector2(3, 3)
		s.position = row.position + Vector2(i * 24.0, -15.0)
		to.add_child(s)


func _mirror() -> Transform2D:
	return Transform2D(Vector2(1, 0), Vector2(0, -1), Vector2(0, 2.0 * next_surface))


## The lower half of 048·2, as a picture.
func _make_halves() -> void:
	_halves = Node2D.new()
	add_child(_halves)
	var water := Node2D.new()
	water.z_index = -2
	water.draw.connect(func() -> void:
		water.draw_rect(Rect2(SECOND_SCREEN.position.x - 8.0, next_surface, 2496, 1200), TwoHalves.WATER))
	_halves.add_child(water)
	var low := Node2D.new()
	low.transform = _mirror()
	_halves.add_child(low)
	var ground := RectTerrain.new()
	ground.solids = next_lower
	ground.world_size = Vector2(2592, 720)
	ground.side_walls = false
	low.add_child(ground)
	(ground.get_node("Body") as StaticBody2D).collision_layer = 0
	for row in next_lower_teeth:
		_add_row(low, row)
	_next_door.reparent(low, false)
	_other = AnimatedSprite2D.new()
	_other.z_index = 2
	add_child(_other)


func _show_other(p: Player) -> void:
	_other.visible = act == Act.AWAY and p.sprite.visible and p.visible
	if _other.visible:
		_other.sprite_frames = p.sprite.sprite_frames
		_other.animation = p.sprite.animation
		_other.frame = p.sprite.frame
		_other.flip_h = p.sprite.flip_h
		_other.centered = p.sprite.centered
		_other.offset = p.sprite.offset
		_other.transform = _mirror() * (p.transform * p.sprite.transform)


func _door() -> ExitDoor:
	return get_node_or_null(door) as ExitDoor


func _runner() -> LevelRunner:
	return get_tree().current_scene as LevelRunner if is_inside_tree() else null


func _restore() -> void:
	act = Act.SECOND if fooled else Act.FIRST
	dark_done = false
	f = 0
	_pieces.clear()
	_whole(true)
	if _fade:
		_fade.color.a = 0.0
		_banner.visible = false
	var d := _door()
	if d:
		d.enabled = fooled
	_look(Rect2(8, 0, 1280, 720))
	_marks(false)


func forget_memory() -> void:
	super()
	fooled = false


func _look(r: Rect2) -> void:
	var st := stage_node()
	if st:
		st.view_lock = r


## The marks at the top of the screen: one further than the truth while he is away.
func _marks(further: bool) -> void:
	var run := _runner()
	if run and run.stage == stage_node() and run.def:
		var i := run.stage_index + (1 if further else 0)
		run.hud.set_stage(mini(i, run.def.stage_count()), run.def.stage_count(), i - 1)


func _controls(on: bool) -> void:
	var run := _runner()
	if run:
		run.hud.set_controls_visible(on)
		if not on:
			run.hud.touch.release_all()


func _whole(on: bool) -> void:
	_terrain.visible = on
	_next_door.visible = on
	_teeth.visible = on
	if _halves:
		_halves.visible = on
	for cs in _terrain.get_node("Body").get_children():
		cs.set_deferred("disabled", not on)


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null:
		return
	f += 1
	if _other:
		_show_other(p)
	match act:
		Act.FIRST:
			var d := _door()
			if d and p.is_active() and p.is_on_floor() and d.overlaps(p):
				fire(p)
				act = Act.LEAVING
				d.set_open(true)
				Audio.play("door")
				p.enter_door(d.global_position, _dark.bind(_arrive.bind(p), true))
		Act.AWAY:
			if p.global_position.x > breaks_at and p.is_on_floor():
				act = Act.FALLING
				f = 0
				_break(p)
		Act.FALLING:
			for b in _pieces:
				if f >= int(b.at):
					b.v += Vector2(0, 1500.0 * delta)
					b.pos += b.v * delta
					b.rot += b.w * delta
			_bits.queue_redraw()
			if p.is_active() and p.global_position.y > 690.0:
				_drop_back(p)
		Act.SECOND:
			if not dark_done and p.is_active() and p.global_position.x > dark_x:
				dark_done = true
				if state == State.BEFORE:
					fire(p)
				went_dark.emit(self)
				_dark(Callable(), false)


## The transition between two stages, as LevelRunner makes it (same times, same text). `taken`: the buttons go away with it, as they always do.
func _dark(in_the_dark: Callable, taken: bool) -> void:
	var run := _runner()
	_banner.text = tr("transition.stage_clear") % (run.stage_index if run else 1)
	_banner.reset_size()
	var size := _fade.get_viewport_rect().size
	_banner.position = size / 2.0 - _banner.size / 2.0
	if taken:
		_controls(false)
	var t := _tween()
	t.tween_property(_fade, "color:a", 1.0, OUT)
	t.tween_callback(func() -> void: _banner.visible = true)
	t.tween_interval(HOLD)
	t.tween_callback(func() -> void:
		_banner.visible = false
		if in_the_dark.is_valid():
			in_the_dark.call())
	t.tween_property(_fade, "color:a", 0.0, IN)
	if taken:
		t.tween_callback(func() -> void:
			var p := stage_player()
			if p:
				p.input_enabled = true
			_controls(true))


func _arrive(p: Player) -> void:
	act = Act.AWAY
	f = 0
	p.reset_to(next_spawn)
	p.input_enabled = false
	_look(SECOND_SCREEN)
	_marks(true)
	var d := _door()
	if d:
		d.set_open(false)


## The false stage comes apart in tiles of 48, from the left, faster than he runs.
func _break(p: Player) -> void:
	_cue("trap")
	var st := stage_node()
	if st:
		st.shake(5.0, 0.6)
	_whole(false)
	_pieces.clear()
	var all := next_solids.duplicate()
	for q in next_lower:
		all.append(Rect2(q.position.x, 2.0 * next_surface - q.end.y, q.size.x, q.size.y))
	for r: Rect2 in all:
		var y := r.position.y
		while y < r.end.y - 1.0:
			var x := r.position.x
			while x < r.end.x - 1.0:
				var part := Rect2(x, y, minf(48.0, r.end.x - x), minf(48.0, r.end.y - y))
				var h := SunsetMint.hash2(int(x), int(y))
				_pieces.append({"r": part, "top": is_equal_approx(y, r.position.y) and y > 1.0, "pos": part.get_center(), "rot": 0.0,
					"v": Vector2(float(h % 160) - 80.0, -float(h % 90)), "w": float(h % 50) / 10.0 - 2.5,
					"at": 1 + int(absf(part.get_center().x - p.global_position.x) / 48.0) + h % 6})
				x += 48.0
			y += 48.0


func _drop_back(p: Player) -> void:
	act = Act.SECOND
	fooled = true
	var fall := minf(p.velocity.y, 700.0)
	_pieces.clear()
	_bits.queue_redraw()
	p.reset_to(lands_at)
	p.velocity = Vector2(0, fall)
	p.play_surprise()
	_look(Rect2(8, 0, 1280, 720))
	_marks(false)
	var d := _door()
	if d:
		d.enabled = true
	_whole(true)


func _draw_bits() -> void:
	for b in _pieces:
		var r: Rect2 = b.r
		_bits.draw_set_transform(b.pos, b.rot)
		var at := Rect2(-r.size / 2.0, r.size)
		_bits.draw_rect(at, SunsetMint.BODY)
		if b.top:
			_bits.draw_rect(Rect2(at.position, Vector2(at.size.x, 9)), SunsetMint.SURFACE)
			_bits.draw_rect(Rect2(at.position + Vector2(0, 9), Vector2(at.size.x, 3)), SunsetMint.EDGE)
	_bits.draw_set_transform(Vector2.ZERO)


func dynamic_reach() -> bool:
	return true
