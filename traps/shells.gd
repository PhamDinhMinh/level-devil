class_name Shells
extends TrapBase
## Shells (Batch 05 engine component; reference L22 "Bombs", docs/research/batch05_l22_measured.md; L23 "Bullets" uses the
## same part): a set of terrain-coloured bombs or bullets that start out of sight, fly, and go off in a blast on the first
## solid they meet or on Nib. One node = one row / volley: every shell shares the motion below, each has its own start.
##   origins       start centres (stage coords), outside the view or inside a cannon: hidden until launched
##   delays        per shell: seconds after the fire before it starts (missing = index × stagger)
##   dir, speed, accel, max_speed   straight flight: from speed (pt/s) by accel (pt/s²) up to max_speed (0 = no cap)
##   drift, drift_at, drift_time, drift_shells   sideways move while it flies: drift (pt, a vector) in drift_time s, from
##                 drift_at s after its launch; drift_shells = the indices that do it (empty = all) (R22-2-4, R22-3-5)
##   home_x        the shell starts over Nib and copies his x on the way down, at most home_speed pt/s, its centre inside
##                 home_range (x from, to; ZERO = no limit) (R22-5-2)
##   duds          indices that do not explode: they land, stay as a solid step and never kill (R22-2-2). Landing on a
##                 Nib near the side pushes him out; squarely on him it shuts him in when `cage` (owner's decision
##                 2026-12-20: R22-2-3 stays as in the reference: only Restart helps), else he is pushed to the open side.
##   fuse, fuse_shells   the duds with these indices go off fuse s after Nib first stands on them (0 = never): our own
##                 addition (L022·2 A1), a step that is no place to rest
##   rocket        index of the shell that does not explode when it lands (−1 = none): it lies on its side, waits
##                 rocket_wait s and flies rocket_dir × rocket_speed just above the floor (R22-3-8)
##   blast         width × height of the blast; it stands on the surface hit from above, else it is centred on the shell.
##                 It kills for blast_kill s and is drawn for blast_time s. A solid between its centre and Nib shields him
##                 (the plank of R22-5-1). Blasts do not harm terrain or other shells.
##   dirs          per shell: its own direction instead of dir (the four corridors of L23 S3)
##   loop_time     > 0: every shell is fired again loop_time s after its last start (the steady cannon of L23 S1: 4 shells,
##                 stagger 1.5, loop 6), until the trap stop_with fires: from then on nothing more starts
##   chase_shells  shells that turn into a homing missile after flying chase_dist pt (R23-4-4, R23-5-5): they hang for chase_wait s,
##                 then fly straight at Nib at chase_speed (+ chase_accel pt/s² up to chase_max; + chase_boost each time a
##                 trap of boost_with fires), turned to their course; chase_ghost = through terrain, else a solid sets them off
##   shake         camera shake (pt) of a blast (0 = none)
## The clock runs on after Nib's death until the stage resets, as measured. All motion is stepped here (no tweens).
## Signals: launched(trap, i), landed(trap, i) for a dud or the rocket, burst(trap, i). Chains: fire_with + fire_signal.

signal launched(trap: Shells, index: int)
signal landed(trap: Shells, index: int)
signal burst(trap: Shells, index: int)

enum Look { BOMB, BULLET }
enum Phase { WAIT, FLY, DUD, LYING, ROCKET, HANG, CHASE, BLAST, GONE }

const CONTACT_INSET := 4.0      ## The shell's kill box is this much smaller than its picture on every side.
const WALL := 3.0               ## Thickness of the cage's sides.
const OUT := 120.0              ## A shell this far outside the room is gone.

@export var origins: Array[Vector2] = [Vector2(400, -40)]
@export var delays: Array[float] = []
@export var stagger := 0.0
@export var size := Vector2(36, 48)          ## Upright (bomb); a sideways shell is turned with its flight.
@export var look := Look.BOMB
@export var dir := Vector2.DOWN
@export var speed := 150.0
@export var accel := 0.0
@export var max_speed := 0.0
@export var drift := Vector2.ZERO
@export var drift_at := 0.0
@export var drift_time := 0.5
@export var drift_shells: Array[int] = []
@export var home_x := false
@export var home_speed := 400.0
@export var home_range := Vector2.ZERO
@export var duds: Array[int] = []
@export var fuse := 0.0
@export var fuse_shells: Array[int] = []
@export var cage := true
@export var rocket := -1
@export var rocket_wait := 0.5
@export var rocket_speed := 430.0
@export var rocket_dir := -1
@export var dirs: Array[Vector2] = []
@export var loop_time := 0.0
@export var stop_with: NodePath
@export var chase_shells: Array[int] = []
@export var chase_dist := 0.0
@export var chase_wait := 0.12
@export var chase_speed := 150.0
@export var chase_accel := 0.0
@export var chase_max := 0.0
@export var chase_boost := 0.0
@export var boost_with: Array[NodePath] = []
@export var chase_ghost := true
@export var chase_hits: Array[Rect2] = []     ## chase_ghost: solids (stage coords) that set it off all the same (R23-5-8).
@export var blast := Vector2(116, 108)
@export var blast_time := 0.45
@export var blast_kill := 0.2
@export var shake := 5.0
@export var behind_terrain := false
@export var trigger_rect := Rect2()
@export var extra_triggers: Array[Rect2] = []

var shells: Array[Dictionary] = []   ## {pos, t, v, drifted, phase, bt, landed_on, art, box}
var kills := 0                       ## Nib deaths by this trap this life (tests).
var caged := -1                      ## Index of the dud Nib is shut in (−1 = none).
var _clock := 0.0
var _sounded := false
var _stopped := false            ## stop_with has fired this life.
var _boosts := 0                 ## boost_with firings this life.
var _query: PhysicsShapeQueryParameters2D


## One shell: the flat-capped round bomb in the terrain colours, then its blast (squares of the terrain material).
class ShellArt extends Node2D:
	var size := Vector2(36, 48)
	var blast_rect := Rect2()        ## Local; no area = the shell itself.
	var blast_k := 0.0               ## 0 → 1 over the blast's picture time.
	var seed_i := 0
	var look := 0                    ## Look: 0 a bomb, 1 a bullet.

	func _draw() -> void:
		if blast_rect.has_area():
			_draw_blast()
			return
		var r := size.x / 2.0
		var c := Vector2(0, size.y / 2.0 - r)
		if look == Look.BULLET:                 # flat tail, round nose
			draw_rect(Rect2(-r, -size.y / 2.0, size.x, size.y - r), SunsetMint.EDGE)
			draw_circle(c, r, SunsetMint.EDGE)
			draw_rect(Rect2(-r + 3, -size.y / 2.0 + 3, size.x - 6, size.y - r - 3), SunsetMint.BODY)
			draw_circle(c, r - 3.0, SunsetMint.BODY)
			return
		draw_rect(Rect2(-r * 0.62, -size.y / 2.0, r * 1.24, 9), SunsetMint.EDGE)
		draw_rect(Rect2(-r * 0.4, -size.y / 2.0 + 6, r * 0.8, 12), SunsetMint.EDGE)
		draw_circle(c, r, SunsetMint.EDGE)
		draw_circle(c, r - 3.0, SunsetMint.BODY)
		draw_rect(Rect2(-r * 0.62 + 3, -size.y / 2.0 + 3, r * 1.24 - 6, 3), SunsetMint.BODY)

	func _draw_blast() -> void:
		var grow := clampf(blast_k / 0.18, 0.0, 1.0) if blast_k < 0.4 else clampf(1.0 - (blast_k - 0.4) / 0.6, 0.0, 1.0)
		for i in 5 * 4:
			var cell := Vector2(blast_rect.size.x / 5.0, blast_rect.size.y / 4.0)
			var h := SunsetMint.hash2(seed_i * 31 + i, 17)
			var mid := blast_rect.position + Vector2((i % 5 + 0.5) * cell.x, (floorf(i / 5.0) + 0.5) * cell.y)
			var s := maxf(cell.x, cell.y) * (0.85 + 0.07 * (h % 5)) * grow
			if s < 2.0:
				continue
			draw_rect(Rect2(mid - Vector2(s, s) / 2.0, Vector2(s, s)), SunsetMint.EDGE if h % 3 == 0 else SunsetMint.BODY)


func _build() -> void:
	def_id = &"shells"
	_query = PhysicsShapeQueryParameters2D.new()
	_query.shape = RectangleShape2D.new()
	_query.collision_mask = 1 << 0
	for i in origins.size():
		var art := ShellArt.new()
		art.name = "Shell%d" % (i + 1)
		art.size = size
		art.seed_i = i + 1
		art.look = look
		art.z_index = 0 if behind_terrain else 2
		add_child(art)
		shells.append({"art": art, "box": _build_dud(i) if i in duds else null})
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	for i in extra_triggers.size():
		_add_zone(extra_triggers[i], "Trigger%d" % (i + 2))


func _connect_chain() -> void:
	super()
	var st := get_node_or_null(stop_with) as TrapBase if not stop_with.is_empty() else null
	if st:
		st.triggered.connect(func(_t: TrapBase) -> void: _stopped = true)
	for path in boost_with:
		var b := get_node_or_null(path) as TrapBase
		if b:
			b.triggered.connect(func(_t: TrapBase) -> void: _boosts += 1)


## A dud's solid (its full box) and its cage (two sides and a lid), all off until it has landed.
func _build_dud(i: int) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.name = "Dud%d" % (i + 1)
	b.collision_layer = 1 << 0
	b.collision_mask = 0
	add_child(b)
	var h := size / 2.0
	for r: Rect2 in [Rect2(-h, size), Rect2(-h, Vector2(WALL, size.y)), Rect2(h.x - WALL, -h.y, WALL, size.y), Rect2(-h, Vector2(size.x, WALL))]:
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = r.size
		cs.shape = s
		cs.position = r.get_center()
		cs.disabled = true
		b.add_child(cs)
	return b


func _dud_solid(s: Dictionary, full: bool, walls: bool) -> void:
	var b := s.box as StaticBody2D
	if b == null:
		return
	for k in b.get_child_count():
		(b.get_child(k) as CollisionShape2D).set_deferred("disabled", not (full if k == 0 else walls))


func _restore() -> void:
	_clock = 0.0
	_sounded = false
	_stopped = false
	_boosts = 0
	kills = 0
	caged = -1
	for i in shells.size():
		var s := shells[i]
		s.pos = origins[i]
		s.t = 0.0
		s.v = speed
		s.drifted = 0.0
		s.phase = Phase.WAIT
		s.bt = 0.0
		s.landed_on = false
		s.hang = false
		s.n = 0
		s.head = dir_of(i)
		(s.art as ShellArt).visible = false
		_aim_art(i, s)
		_dud_solid(s, false, false)
	set_physics_process(false)


## The bomb art points down (its round nose); a shell is turned so that its nose leads.
func _turn(d: Vector2) -> float:
	return d.angle() - PI / 2.0


func dir_of(i: int) -> Vector2:
	return dirs[i] if i < dirs.size() else dir


## The picture at the shell's start.
func _aim_art(i: int, s: Dictionary) -> void:
	var art := s.art as ShellArt
	art.blast_rect = Rect2()
	art.rotation = _turn(dir_of(i))
	art.position = s.pos
	art.z_index = 0 if behind_terrain else 2
	art.queue_redraw()


## loop_time: the shell is ready to be fired again.
func _reload(i: int, s: Dictionary) -> void:
	s.n += 1
	s.pos = origins[i]
	s.t = 0.0
	s.v = speed
	s.drifted = 0.0
	s.landed_on = false
	s.hang = false
	s.phase = Phase.WAIT
	_aim_art(i, s)


func delay_of(i: int) -> float:
	return delays[i] if i < delays.size() else i * stagger


func _on_trigger(_player: Player) -> void:
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if state == State.BEFORE:
		return
	_clock += delta
	var p := stage_player()
	if p and not p.is_active():
		p = null
	var live := false
	for i in shells.size():
		var s := shells[i]
		match s.phase:
			Phase.WAIT:
				if _stopped:
					s.phase = Phase.GONE
				elif _clock >= delay_of(i) + int(s.n) * loop_time:
					s.phase = Phase.FLY
					if home_x and p:
						s.pos.x = _home(p)
						(s.art as ShellArt).position = s.pos
					(s.art as ShellArt).visible = true
					if not _sounded or loop_time > 0.0:      # one cue per volley, with the first motion (VTC)
						_sounded = true
						_cue("trap")
					launched.emit(self, i)
			Phase.FLY: _fly(i, s, delta, p)
			Phase.LYING:
				s.bt += delta
				if not _contact(i, s, p) and s.bt >= rocket_wait:
					s.phase = Phase.ROCKET
			Phase.ROCKET: _rocket(i, s, delta, p)
			Phase.HANG:
				s.bt += delta
				if not _contact(i, s, p) and s.bt >= chase_wait:
					s.phase = Phase.CHASE
					s.v = chase_speed
					(s.art as ShellArt).z_index = 2
			Phase.CHASE: _chase(i, s, delta, p)
			Phase.BLAST: _blast_step(s, delta, p)
			Phase.DUD: _fuse_step(i, s, delta, p)
		if s.phase == Phase.GONE and loop_time > 0.0 and not _stopped:
			_reload(i, s)
		if s.phase != Phase.GONE and (s.phase != Phase.DUD or (fuse > 0.0 and i in fuse_shells)):
			live = true
	if not live:
		if state != State.AFTER:
			_set_state(State.AFTER)
		set_physics_process(false)


func _fly(i: int, s: Dictionary, delta: float, p: Player) -> void:
	s.t += delta
	s.v += accel * delta
	if max_speed > 0.0:
		s.v = minf(s.v, max_speed)
	var d: Vector2 = dir_of(i) * float(s.v) * delta
	if drift != Vector2.ZERO and s.t > drift_at and s.drifted < 1.0 and (drift_shells.is_empty() or i in drift_shells):
		var k := minf(1.0, (s.t - drift_at) / maxf(0.01, drift_time))
		d += drift * (k - float(s.drifted))
		s.drifted = k
	if home_x and p:
		d.x += move_toward(s.pos.x, _home(p), home_speed * delta) - float(s.pos.x)
	if i in chase_shells and (s.pos + d - origins[i]).length() >= chase_dist:
		s.pos = origins[i] + dir_of(i) * chase_dist
		(s.art as Node2D).position = s.pos
		s.phase = Phase.HANG
		s.bt = 0.0
		_contact(i, s, p)
		return
	_move(i, s, d, p)


## Pure pursuit: straight at Nib's middle, no turn limit (R23-4-5, R23-5-6). After his death it flies on.
func _chase(i: int, s: Dictionary, delta: float, p: Player) -> void:
	s.v += chase_accel * delta
	if chase_max > 0.0:
		s.v = minf(s.v, chase_max)
	if p:
		var to: Vector2 = to_local(hurt_rect(p).get_center()) - s.pos
		if to.length() > 1.0:
			s.head = to.normalized()
	(s.art as Node2D).rotation = _turn(s.head)
	var d: Vector2 = s.head * (float(s.v) + _boosts * chase_boost) * delta
	var nose: Vector2 = s.pos + d
	if (not chase_ghost and _solid_at(nose, s)) or chase_hits.any(func(r: Rect2) -> bool: return r.grow(size.x / 2.0).has_point(nose)):
		if not _contact(i, s, p):
			s.landed_on = false
			_explode(i, s, p)
		return
	s.pos += d
	(s.art as Node2D).position = s.pos
	_contact(i, s, p)


func _home(p: Player) -> float:
	var x := to_local(p.global_position).x
	return clampf(x, home_range.x, home_range.y) if home_range != Vector2.ZERO else x


## A fused dud: once Nib has stood on its top the fuse burns, whether he stays or not.
func _fuse_step(i: int, s: Dictionary, delta: float, p: Player) -> void:
	if fuse <= 0.0 or not i in fuse_shells:
		return
	if s.bt == 0.0 and p and p.is_on_floor():
		var f := p.feet_rect()
		var top: float = to_global(s.pos).y - size.y / 2.0
		if absf(f.end.y - top) > 3.0 or absf(f.get_center().x - to_global(s.pos).x) > (size.x + f.size.x) / 2.0:
			return
	elif s.bt == 0.0:
		return
	s.bt += delta
	if s.bt >= fuse:
		_dud_solid(s, false, false)
		s.landed_on = true
		_explode(i, s, p)


func _rocket(i: int, s: Dictionary, delta: float, p: Player) -> void:
	_move(i, s, Vector2(rocket_dir * rocket_speed * delta, 0.0), p)


## One frame of flight: up to the first solid (1 pt steps on the last frame), then Nib.
func _move(i: int, s: Dictionary, d: Vector2, p: Player) -> void:
	var hit := _solid_at(s.pos + d, s)
	if hit:
		var n := ceili(d.length())
		for k in n:
			var step: Vector2 = d / float(n)
			if _solid_at(s.pos + step, s):
				break
			s.pos += step
	else:
		s.pos += d
	(s.art as Node2D).position = s.pos
	if _contact(i, s, p):
		return
	if hit:
		s.landed_on = d.y > 0.0 and _solid_at(s.pos + Vector2(0, 2), s)
		if i in duds:
			_land_dud(i, s, p)
		elif i == rocket and s.phase == Phase.FLY:
			_lie_down(i, s)
		else:
			_explode(i, s, p)
	elif not Rect2(Vector2.ZERO, Stage.ROOM).grow(OUT).has_point(s.pos) and s.t > 0.5:
		_gone(s)


func _box(s: Dictionary) -> Vector2:
	if s.phase == Phase.CHASE:
		return Vector2.ONE * size.x          # against solids: its thickness, whatever its course
	var side: bool = s.phase == Phase.LYING or s.phase == Phase.ROCKET or absf((s.head as Vector2).x) > absf((s.head as Vector2).y)
	return Vector2(size.y, size.x) if side else size


func _solid_at(at: Vector2, s: Dictionary) -> bool:
	(_query.shape as RectangleShape2D).size = _box(s) - Vector2(4, 0.5)
	_query.transform = Transform2D(0.0, to_global(at))
	return not get_world_2d().direct_space_state.intersect_shape(_query, 1).is_empty()


func _solid_point(at: Vector2) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = to_global(at)
	q.collision_mask = 1 << 0
	return not get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()


## Nib's hurtbox now (stage-global).
static func hurt_rect(p: Player) -> Rect2:
	var sz := (p.hurt_shape.shape as RectangleShape2D).size
	return Rect2(p.hurt_shape.global_position - sz / 2.0, sz)


func _contact(i: int, s: Dictionary, p: Player) -> bool:
	if p == null or i in duds:
		return false
	if s.phase == Phase.CHASE:
		if not _turned_box_hits(s, hurt_rect(p)):
			return false
	else:
		var b := _box(s) - Vector2.ONE * CONTACT_INSET * 2.0
		if not Rect2(to_global(s.pos) - b / 2.0, b).intersects(hurt_rect(p)):
			return false
	s.landed_on = false
	_explode(i, s, null)
	kills += 1
	p.die(&"hazard")
	return true


func _turned_box_hits(s: Dictionary, h: Rect2) -> bool:
	var half := (size - Vector2.ONE * CONTACT_INSET * 2.0) / 2.0
	var xf := Transform2D(_turn(s.head), to_global(s.pos))
	var a: PackedVector2Array = []
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		a.append(xf * (c * half))
	var b := PackedVector2Array([h.position, Vector2(h.end.x, h.position.y), h.end, Vector2(h.position.x, h.end.y)])
	return not Geometry2D.intersect_polygons(a, b).is_empty()


func _explode(i: int, s: Dictionary, p: Player) -> void:
	s.phase = Phase.BLAST
	s.bt = 0.0
	s.hang = s.landed_on and not _solid_point(s.pos + Vector2(0, _box(s).y / 2.0 + 6.0))
	var art := s.art as ShellArt
	art.rotation = 0.0
	art.z_index = 2
	art.blast_rect = _blast_rect(s)
	art.blast_k = 0.0
	art.queue_redraw()
	var st := stage_node()
	if st and shake > 0.0:
		st.shake(shake, 0.35)
	burst.emit(self, i)
	_blast_kill(s, p)


## Local to the shell: standing on the surface it landed on, else centred on it. When the shell's middle hangs past the edge
## of what it landed on (the end of a plank), the blast also reaches down beside it (R22-5-3: Nib beside the plank's end dies).
func _blast_rect(s: Dictionary) -> Rect2:
	if s.hang:
		return Rect2(-blast.x / 2.0, -blast.x / 2.0, blast.x, blast.x / 2.0 + blast.y)
	if s.landed_on:
		return Rect2(-blast.x / 2.0, _box(s).y / 2.0 - blast.y, blast.x, blast.y)
	return Rect2(-blast.x / 2.0, -blast.x / 2.0, blast.x, blast.x)


func _blast_step(s: Dictionary, delta: float, p: Player) -> void:
	s.bt += delta
	var art := s.art as ShellArt
	art.blast_k = s.bt / maxf(0.01, blast_time)
	art.queue_redraw()
	if s.bt <= blast_kill:
		_blast_kill(s, p)
	if s.bt >= blast_time:
		_gone(s)


func _blast_kill(s: Dictionary, p: Player) -> void:
	if p == null or not p.is_active():
		return
	var h := hurt_rect(p)
	var r := _blast_rect(s)
	r.position += to_global(s.pos)
	if not r.intersects(h):
		return
	var c := to_global(s.pos)
	for y in [h.position.y + 4.0, h.get_center().y, h.end.y - 4.0]:
		var ray := PhysicsRayQueryParameters2D.create(c, Vector2(h.get_center().x, y), 1 << 0)
		if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			kills += 1
			p.die(&"hazard")
			return


func _lie_down(i: int, s: Dictionary) -> void:
	s.phase = Phase.LYING
	s.bt = 0.0
	s.pos.y += size.y / 2.0 - size.x / 2.0 - 5.0      # on its side, 5 pt over the floor
	var art := s.art as ShellArt
	art.position = s.pos
	art.rotation = _turn(Vector2(rocket_dir, 0))
	landed.emit(self, i)


func _land_dud(i: int, s: Dictionary, p: Player) -> void:
	s.phase = Phase.DUD
	s.bt = 0.0
	(s.box as StaticBody2D).position = s.pos
	landed.emit(self, i)
	if p:
		var f := p.feet_rect()
		var r := Rect2(to_global(s.pos) - size / 2.0, size)
		if r.grow(-0.5).intersects(f):
			var side := 1.0 if f.get_center().x >= r.get_center().x else -1.0
			var push := Vector2((r.end.x - f.position.x) if side > 0.0 else (r.position.x - f.end.x), 0.0)
			var near_edge := absf(f.get_center().x - r.get_center().x) >= size.x * 0.28
			if (near_edge or not cage) and not p.test_move(p.global_transform, push):
				p.global_position += push
			elif not cage and not p.test_move(p.global_transform, Vector2(-side * (size.x + f.size.x), 0.0)):
				p.global_position.x += (r.position.x - f.end.x) if side > 0.0 else (r.end.x - f.position.x)
			else:
				caged = i
				p.global_position.x = clampf(p.global_position.x, r.position.x + WALL + f.size.x / 2.0 + 0.1, r.end.x - WALL - f.size.x / 2.0 - 0.1)
				_dud_solid(s, false, true)
				return
	_dud_solid(s, true, false)


func _gone(s: Dictionary) -> void:
	s.phase = Phase.GONE
	var art := s.art as ShellArt
	art.visible = false
	art.blast_rect = Rect2()


## A dud becomes a step and the rest fly: the static reachability estimate has no model of it.
func dynamic_reach() -> bool:
	return true
