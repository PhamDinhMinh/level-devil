class_name StoneLives
extends TrapBase
## Prototype (docs/BATCH_17_20_REWORK_PROPOSAL.md §6, 049·2 "Stepping Stones"): every death leaves a Nib of stone where it happened, solid, 48 high. It stays
## until Restart: a step up a wall that is too high, a stone in a pit that is too wide. Once he is past `wake_x` they come alive: they leap after him, crush whoever
## they come down on and whoever they touch from the side, and are still what they were: a step, for whoever is on their head when they land.
##   wake_x     he stands on the ground past this x: they wake (for this life; the next one finds them where they died, stone again)
##   ledges     tops of walls (stage coords) where no stone stays, it would make the wall too high for ever: it stands at the foot on the left instead
##   wakers     only the first so many wake (the ones that brought him here); whoever dies beyond them gets a step that stays one
##   keep       at most so many; of the others the oldest crumbles

const SIZE := Vector2(36, 48)
const SHADER := "shader_type canvas_item;
uniform vec4 dark : source_color; uniform vec4 light : source_color;
void fragment() { vec4 t = texture(TEXTURE, UV); COLOR = vec4(mix(dark.rgb, light.rgb, dot(t.rgb, vec3(0.33))), t.a); }"

@export var wake_x := 860.0
@export var ledges: Array[Rect2] = []
@export var wakers := 2
@export var keep := 6
@export var leap := 176.0            ## pt it covers in one leap at most
@export var leap_time := 0.5
@export var leap_height := 104.0
@export var rest := 0.5

class Stone:
	var home := Vector2.ZERO
	var feet := Vector2.ZERO
	var from := Vector2.ZERO
	var to := Vector2.ZERO
	var t := -1.0             ## < 0 = it stands
	var wait := 0.0
	var side := 1
	var body: AnimatableBody2D
	var shape: CollisionShape2D
	var art: Sprite2D

var stones: Array[Stone] = []
var awake := false
var _mat: ShaderMaterial


func _build() -> void:
	def_id = &"stone_lives"
	process_physics_priority = 60
	z_index = 2
	_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = SHADER
	_mat.shader = sh
	_mat.set_shader_parameter("dark", Color("#6E7F86"))
	_mat.set_shader_parameter("light", Color("#DDE8E6"))
	_listen.call_deferred()


func _listen() -> void:
	var p := stage_player()
	if p:
		p.died.connect(func(_c: StringName) -> void: _leave(p))


func _restore() -> void:
	awake = false
	for s in stones:
		s.feet = s.home
		s.t = -1.0
		s.wait = 0.0
		_put(s)


func forget_memory() -> void:
	super()
	for s in stones:
		s.body.queue_free()
	stones.clear()


## The ground under x, looking down from y: terrain, planks, other stones (not `me`).
func ground(x: float, y: float, me: Array[RID] = [], half := 14.0) -> float:
	var best := INF
	for dx: float in [-half, 0.0, half]:
		var q := PhysicsRayQueryParameters2D.create(to_global(Vector2(x + dx, y)), to_global(Vector2(x + dx, 760)), 1, me)
		q.hit_from_inside = false
		var hit := get_world_2d().direct_space_state.intersect_ray(q)
		if hit:
			best = minf(best, to_local(hit.position).y)
	return best


func _leave(p: Player) -> void:
	var x := roundf(p.global_position.x)
	for side: float in [-1.0, 1.0]:              # beside a wall, not in it
		var q := PhysicsRayQueryParameters2D.create(to_global(Vector2(x, p.global_position.y - 18.0)), to_global(Vector2(x + side * 19.0, p.global_position.y - 18.0)), 1)
		var hit := get_world_2d().direct_space_state.intersect_ray(q)
		if hit:
			x = to_local(hit.position).x - side * 18.0
	var from_y := p.global_position.y - 20.0
	for l in ledges:
		if l.has_point(Vector2(x, p.global_position.y - 1.0)):
			x = l.position.x - 19.0
			from_y = l.position.y
	var moving: Array[RID] = []                  # not on the head of one that is up and about
	for i in mini(wakers, stones.size()) if awake else 0:
		moving.append(stones[i].body.get_rid())
	var y := ground(x, from_y, moving)
	if y == INF:
		return
	for side: float in [-1.0, 1.0]:              # with both feet on it, not over an edge
		if ground(x + side * 17.0, y - 20.0, moving, 0.0) > y + 6.0:
			var step := 0.0
			while step < 36.0 and ground(x + side * 17.0 - side * step, y - 20.0, moving, 0.0) > y + 6.0:
				step += 3.0
			x -= side * step
			break
	for i in moving.size():                      # nor in the place one of them goes back to: on top of it
		if absf(stones[i].home.x - x) < SIZE.x and absf(stones[i].home.y - y) < SIZE.y:
			y = stones[i].home.y - SIZE.y
	var s := Stone.new()
	s.home = Vector2(x, y)
	s.feet = s.home
	s.side = p.facing
	s.body = AnimatableBody2D.new()
	s.body.collision_layer = 1 << 0
	s.body.collision_mask = 0
	s.body.sync_to_physics = false
	s.shape = CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = SIZE
	s.shape.shape = rs
	s.shape.position = Vector2(0, -SIZE.y / 2.0)
	s.shape.disabled = true
	s.body.add_child(s.shape)
	s.art = Sprite2D.new()
	s.art.texture = Player.frame_texture("idle1")
	s.art.centered = false
	s.art.scale = Vector2(3, 3)
	s.art.position = Vector2(-18, -48)
	s.art.flip_h = s.side < 0
	s.art.material = _mat
	s.body.add_child(s.art)
	var foot := Polygon2D.new()                # a low plinth in the same stone: he stands 12 pt up
	foot.polygon = PackedVector2Array([Vector2(-18, -6), Vector2(18, -6), Vector2(18, 0), Vector2(-18, 0)])
	foot.color = Color("#6E7F86")
	s.body.add_child(foot)
	s.body.visible = false
	add_child(s.body)
	stones.append(s)
	_put(s)
	_after_burst(s)
	while stones.size() > keep:
		var old: Stone = stones.pop_at(wakers)
		old.body.queue_free()


## It is there when the burst has scattered, solid from the next life on.
func _after_burst(s: Stone) -> void:
	await get_tree().create_timer(0.2, false, true).timeout
	if is_instance_valid(s.body):
		s.body.visible = true
		s.shape.set_deferred("disabled", false)


func _put(s: Stone) -> void:
	s.body.position = s.feet


func _physics_process(delta: float) -> void:
	var p := stage_player()
	if p == null or not p.is_active():
		return
	if not awake:
		if p.is_on_floor() and p.global_position.x > wake_x and not stones.is_empty():
			awake = true
			fire(p)
			_cue("trap")
			for i in stones.size():
				stones[i].wait = 0.15 + 0.3 * i
		return
	for i in mini(wakers, stones.size()):
		_step(stones[i], p, delta)


func _step(s: Stone, p: Player, delta: float) -> void:
	var on_top := p.is_on_floor() and absf(p.global_position.x - s.feet.x) < SIZE.x / 2.0 + 12.0 and absf(p.global_position.y - (s.feet.y - SIZE.y)) < 6.0
	if s.t < 0.0:
		s.wait -= delta
		if s.wait <= 0.0:
			_leap(s, p)
	else:
		s.t = minf(s.t + delta / leap_time, 1.0)
		s.feet = s.from.lerp(s.to, s.t) + Vector2(0, -leap_height * 4.0 * s.t * (1.0 - s.t))
		if s.t >= 1.0:
			s.feet = s.to
			s.t = -1.0
			s.wait = rest
			Audio.play("land")
			var st := stage_node()
			if st:
				st.tremble(3.0, 0.12)
		_put(s)
		if not on_top:
			var me := Rect2(s.feet - Vector2(SIZE.x / 2.0, SIZE.y), SIZE).grow(-3.0)
			if me.intersects(p.feet_rect()):
				p.die(&"crush")


func _leap(s: Stone, p: Player) -> void:
	var dx := clampf(p.global_position.x - s.feet.x, -leap, leap)
	for o in stones:                             # not into another one: a little short of it
		if o != s and absf(o.feet.x - (s.feet.x + dx)) < SIZE.x and o.t < 0.0:
			dx -= signf(dx) * SIZE.x
	var x := s.feet.x + dx
	var y := ground(x, s.feet.y - 150.0 if s.feet.y > 480.0 else 300.0, [s.body.get_rid()] as Array[RID], 16.0)
	if y == INF or y < 200.0:
		s.wait = rest
		return
	s.from = s.feet
	s.to = Vector2(x, y)
	s.t = 0.0
	s.art.flip_h = dx < 0.0


func dynamic_reach() -> bool:
	return true
