class_name SandBed
extends TrapBase
## Batch 17 (Level 046 "Sinking Feeling", docs/research/batch17_l046_design.md R46-0, our own design): quicksand. A rect of sand whose top is
## its surface. Whatever stands still in it goes under; walking slows the sinking, a jump gets him out, and what the sand hides (its depth,
## a bottom, teeth, a hole, a door, a post) is never shown until the sand is gone. One look for every piece: a flat ochre fill with sparse
## darker grains, flush with the stone beside it, no edge line.
##   rect          the sand at rest: its top is the surface, its bottom the end of the sand (a stone bottom or the room's bottom)
##   look_to       y the sand is painted down to (−1 = the rect's bottom): a bed with a bottom or teeth is painted down over the stone
##                 under it, so nothing shows where it ends (R46-0-1), until it has drained empty. Picture only
##   cap           depth (pt under the surface) of a stone bottom under the sand: he stops there, alive, stuck (−1 = none)
##   teeth_at      depth of the tips of a row of teeth standing in the sand (−1 = none): his feet reaching them = death. Drawn under the sand,
##                 bare once the surface is below them
##   through       a shelf: at a depth of its thickness he falls out underneath, onto whatever is below
##   holes         x ranges (from, to) of the bed with no bottom (046·5: the neck under the spout, the second hole): where the sand over them is
##                 no thicker than his depth he falls through; an empty bed is no floor at all
##   sink_still / sink_walk / land_depth / jump_depth / bury_depth / climb_speed   the level's rule R46-0-2…6 (36, 12, 6, 24, 36 pt; 200 pt/s)
##   flow          pt/s the sand carries his feet sideways (+ = right), from the first frame; its grains drift at that speed (honest)
##   flow_center   ≥ 0: the flow runs toward this x from both sides (046·3, to the hole in the bottom), or away from it with a negative flow
##                 (046·5, away from the stream); −1 = one direction over the whole bed
##   flow_to       the flow after its turn; the turn comes flow_delay s after his first landing on the bed (flow_on_enter), or when the trap
##                 is fired by a chain (fire_with, flow_turn_on_fire); it ramps over flow_ramp s and stays for the life
## The trap fires (TRIGGERED → AFTER, `triggered`) the first time he stands in it in a life, so chains can follow his first step into the sand
## and the QA routes can name the bed; a bed with fire_with is fired by its chain instead (the turn of its flow).
##   level_rate    pt/s of the surface from the moment he has control (+ = it drains, the surface goes down; − = it fills, the sand rises),
##                 after level_delay s, until level_end (y). A Nib in it keeps his depth: a rising surface lifts him, a falling one lowers him.
##                 level_with: a trap whose `triggered` starts the motion instead of the clock
##   stream        x range (from, to) of a falling stream of sand (a Spout sets it while it pours): a Nib standing in it in the sand sinks
##                 stream_sink pt/s faster
## Signals: entered, left, fell_through, buried. The state stays BEFORE unless the flow turn is fired by a chain or a zone; every number is the
## same in every life. Nothing here has a tell: a bed does nothing until he stands on it, a flow is seen because it flows, a level because it moves.
## Wading out: pushing against a face whose top is at the surface (a flush edge) lifts him out at climb_speed; a face that stands higher than the
## surface holds him, and he sinks (R46-0-6) or jumps. Stone under the surface (a ledge the sand rises over) carries him at its own height; he is
## buried there once bury_depth of sand stands over his feet.

signal entered(bed: SandBed)
signal left(bed: SandBed)
signal fell_through(bed: SandBed)
signal buried(bed: SandBed)

const SAND := Color("#D9A441")
const GRAIN := Color("#B07D2A")
const EDGE_REACH := 14.0            ## pt beside his feet point where a flush edge counts as a way out

@export var rect := Rect2(240, 480, 192, 240)
@export var look_to := -1.0
@export var cap := -1.0
@export var teeth_at := -1.0
@export var through := false
@export var holes: Array[Vector2] = []
@export var sink_still := 36.0
@export var sink_walk := 12.0
@export var land_depth := 6.0
@export var jump_depth := 24.0
@export var bury_depth := 36.0
@export var climb_speed := 200.0
@export var flow := 0.0
@export var flow_center := -1.0
@export var flow_to := 0.0
@export var flow_on_enter := false
@export var flow_turn_on_fire := false
@export var flow_delay := 0.25
@export var flow_ramp := 0.2
@export var level_rate := 0.0
@export var level_delay := 0.0
@export var level_end := 0.0
@export var level_with: NodePath
@export var stream := Vector2.ZERO
@export var stream_sink := 60.0
@export var grain_seed := 0

var level := 0.0                    ## y of the surface now
var depth := 0.0                    ## pt of his feet under the surface (0 = nobody in it)
var inside := false                 ## he stands in the sand
var flow_now := 0.0
var clock := 0.0                    ## s since he has had control this life (the level's clock)
var _flow_target := 0.0
var _turning := false               ## the turn's delay runs
var _turn_t := 0.0
var _turned := false
var _started := false
var _level_go := false              ## level_with has fired (or there is none)
var _fell := false                  ## he has fallen out and has not left the rect yet
var _grain_shift := 0.0
var _last_level := 0.0
var support: StaticBody2D
var _mask: Node2D
var _teeth: Node2D
var _hazard: Hazard                 ## the teeth row: kills whoever lands on the bare teeth of an empty bed too


func _build() -> void:
	def_id = &"sand_bed"
	process_physics_priority = 1          # after Nib's own step: it reads where his move ended
	z_index = 1                            # the sand covers what is in it (teeth, a post, a door), like terrain
	support = StaticBody2D.new()
	support.name = "Support"
	support.collision_layer = 1 << 0
	support.collision_mask = 0
	var cs := CollisionShape2D.new()
	var shp := RectangleShape2D.new()
	var h := clampf(rect.size.y, 8.0, 48.0)           # no thicker than the sand: a thin shelf leaves the room under it free
	shp.size = Vector2(rect.size.x, h)
	cs.shape = shp
	cs.position = Vector2(rect.size.x / 2.0, h / 2.0)
	support.add_child(cs)
	add_child(support)
	if teeth_at >= 0.0:
		_teeth = Node2D.new()
		_teeth.name = "Teeth"
		_teeth.z_as_relative = false
		_teeth.z_index = 0                     # behind the sand fill (z 1) until the surface is below them
		add_child(_teeth)
		for i in int(rect.size.x / 24.0):
			var s := Sprite2D.new()
			s.texture = Spikes.TEX_TALL
			s.scale = Vector2(3, 3)
			s.centered = false
			s.position = Vector2(rect.position.x + i * 24.0, rect.position.y + teeth_at)
			_teeth.add_child(s)
		_hazard = Hazard.new()
		_hazard.name = "TeethHazard"
		_hazard.rect = Rect2(rect.position.x + 3.0, rect.position.y + teeth_at + 2.0, rect.size.x - 6.0, 11.0)
		add_child(_hazard)
	_mask = Node2D.new()
	_mask.name = "Mask"
	_mask.z_as_relative = false
	_mask.z_index = 3                          # over Nib (z 2): the sand closes over his sunk part
	_mask.draw.connect(_draw_mask)
	add_child(_mask)


func _restore() -> void:
	var p := stage_player()
	if p:
		p.set_sand(0.0, 1.0, true)
		p.sand_falls = 0
	inside = false
	depth = 0.0
	level = rect.position.y
	_last_level = level
	flow_now = flow
	_flow_target = flow
	_turning = false
	_turn_t = 0.0
	_turned = false
	clock = 0.0
	_started = false
	_level_go = level_with.is_empty()
	_fell = false
	_grain_shift = 0.0
	_place_support(level)
	_sync_support()
	queue_redraw()
	if _mask:
		_mask.queue_redraw()
	_connect_level.call_deferred()


func _connect_level() -> void:
	var src := get_node_or_null(level_with) as TrapBase if not level_with.is_empty() else null
	if src and not src.triggered.is_connected(_on_level_source):
		src.triggered.connect(_on_level_source)


func _on_level_source(_t: TrapBase) -> void:
	_level_go = true
	clock = 0.0                        # level_delay counts from the trigger


func is_empty() -> bool:
	return level >= rect.end.y - 0.01


func over_hole(x: float) -> bool:
	for h in holes:
		if x >= h.x and x <= h.y:
			return true
	return false


## The depth at which the sand under his feet ends at x, and what is there: [depth, "hole" | "cap" | "none"].
func bottom_at(x: float) -> Array:
	if over_hole(x) or through:
		return [rect.end.y - level, "hole"]
	if cap >= 0.0:
		return [rect.position.y + cap - level, "cap"]       # the stone bottom stays where it is while the surface moves
	return [INF, "none"]


## The surface is a floor only while there is sand under it (an empty bed is a hole in the ground).
func _sync_support() -> void:
	support.collision_layer = 0 if is_empty() or _fell else (1 << 0)


func _place_support(top_y: float) -> void:
	support.position = Vector2(rect.position.x, top_y)
	if support.is_inside_tree():
		PhysicsServer2D.body_set_state(support.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, support.global_transform)


## The trap fires: by his first step into the sand (nothing happens but the signal), or by its chain (the flow turns).
func _on_trigger(_p: Player) -> void:
	if flow_turn_on_fire:
		_start_turn(0.0)
	_set_state(State.AFTER)


func _start_turn(delay: float) -> void:
	if _turned or _turning:
		return
	_turning = true
	_turn_t = delay


func _physics_process(delta: float) -> void:
	if not enabled:
		return
	var p := stage_player()
	if p == null:
		return
	var active := p.is_active() and p.input_enabled
	if active:
		_started = true
	var moved := false
	# the clock, the level and the flow's turn run only while he has control (the same in every life)
	if _started and active:
		clock += delta
		if _level_go and level_rate != 0.0 and clock >= level_delay:
			var nl := move_toward(level, level_end, absf(level_rate) * delta)
			if nl != level:
				level = nl
				moved = true
		if _turning:
			_turn_t -= delta
			if _turn_t <= 0.0:
				_turning = false
				_turned = true
				_flow_target = flow_to
				_cue("trap")
		if flow_now != _flow_target:
			flow_now = move_toward(flow_now, _flow_target, absf(flow_to - flow) / maxf(flow_ramp, 0.01) * delta)
			moved = true
	if flow_now != 0.0 and active:
		_grain_shift = fposmod(_grain_shift + flow_now * delta, 48.0)
		moved = true
	_sync_support()
	if not p.is_active():
		if inside:
			_leave(p)
		if moved:
			queue_redraw()
		return
	var feet := to_local(p.global_position)
	var in_x := feet.x >= rect.position.x and feet.x <= rect.end.x
	if _fell and (not in_x or feet.y > rect.end.y + 60.0 or feet.y < level - 2.0):
		_fell = false                   # well out of the bed: the surface is a floor again
		_place_support(level)
		_sync_support()
	if inside:
		_step_inside(p, feet, in_x, delta)
		queue_redraw()
		_mask.queue_redraw()
	else:
		if in_x and not _fell and not is_empty() and p.is_on_floor() and absf(feet.y - level) <= 2.0 and _on_my_support(p):
			_enter(p, feet, delta)
			queue_redraw()
			_mask.queue_redraw()
		elif in_x and not _fell and not is_empty() and feet.y > level + 2.0 and feet.y <= rect.end.y + 0.5:
			_step_on_stone(p, feet, delta)
		elif not in_x or feet.y <= level:
			_place_support(level)
		if moved or _last_level != level:
			queue_redraw()
	_last_level = level


## Standing on the sand and on nothing else (stone flush with the surface carries him, a post in the basin too). At the bed's own stone
## bottom (cap) the stone under the sand is the bed's, not a way out.
func _on_my_support(p: Player) -> bool:
	if inside and cap >= 0.0 and depth >= rect.position.y + cap - level - 2.0:
		return true
	var q := PhysicsPointQueryParameters2D.new()
	q.position = p.global_position + Vector2(0, 2.0)
	q.collision_mask = (1 << 0) | (1 << 5)
	q.collide_with_bodies = true
	q.exclude = [support.get_rid(), p.get_rid()]
	return get_world_2d().direct_space_state.intersect_point(q, 4).is_empty()


## Under the surface with stone under his feet (a ledge or a post the sand has risen over): the stone carries him, the sand does not lift him,
## and bury_depth of sand over his feet buries him there too. A step off the stone puts him into the sand at the depth he has.
func _step_on_stone(p: Player, feet: Vector2, delta: float) -> void:
	if not p.is_on_floor():
		return
	_place_support(feet.y)
	var d := feet.y - level
	if _on_my_support(p):
		_enter(p, feet, delta, d)
		queue_redraw()
		_mask.queue_redraw()
	elif d >= bury_depth:
		buried.emit(self)
		p.die(&"buried")


func _enter(p: Player, feet: Vector2, delta: float, at := -1.0) -> void:
	inside = true
	depth = at if at >= 0.0 else (land_depth if Engine.get_physics_frames() - p.last_land_frame <= 1 else 0.0)
	entered.emit(self)
	if fire_with.is_empty() and state == State.BEFORE:
		fire(p)
	if flow_on_enter:
		_start_turn(flow_delay)
	_apply(p, feet, delta, true)


func _leave(p: Player) -> void:
	inside = false
	depth = 0.0
	p.set_sand(0.0, 1.0, true)
	left.emit(self)
	_mask.queue_redraw()


func _step_inside(p: Player, feet: Vector2, in_x: bool, delta: float) -> void:
	# out of the sand: off the side onto stone (or onto a post), or up in the air above the surface
	if not in_x or not _on_my_support(p):
		_leave(p)
		_place_support(maxf(level, feet.y) if in_x else level)       # onto stone under the surface: the sand must not push him up
		return
	if not p.is_on_floor():
		if feet.y <= level + 0.5:
			_leave(p)
			_place_support(level)
		return                                  # a jump: the support stays where it was until he is out above
	var axis := Input.get_axis("move_left", "move_right") if p.input_enabled else 0.0
	var walking := absf(p.velocity.x) > 5.0
	var rate := sink_walk if walking else sink_still
	if stream != Vector2.ZERO and feet.x >= stream.x and feet.x <= stream.y:
		rate += stream_sink
	if axis != 0.0 and p.is_on_wall() and depth > 0.0 and _flush_edge(p, signf(axis)):
		depth = maxf(0.0, depth - climb_speed * delta)       # wading out over a flush edge
	else:
		depth += rate * delta
	var b := bottom_at(feet.x)
	if b[1] == "hole" and depth >= b[0] - 0.01:
		_fall_out(p)
		return
	if b[1] == "cap":
		depth = minf(depth, b[0])
	if depth >= bury_depth:
		depth = bury_depth
		_apply(p, feet, delta, false)
		if p.is_active():
			buried.emit(self)
			p.die(&"buried")
		return
	_apply(p, feet, delta, false)


## A solid beside him at surface height whose top is not above the surface: a flush edge he can wade out over.
func _flush_edge(p: Player, dir: float) -> bool:
	var space := get_world_2d().direct_space_state
	var q := PhysicsPointQueryParameters2D.new()
	q.collision_mask = 1 << 0
	q.collide_with_bodies = true
	q.exclude = [support.get_rid(), p.get_rid()]
	var x := p.global_position.x + dir * EDGE_REACH
	var surface_y := to_global(Vector2(0, level)).y
	q.position = Vector2(x, surface_y + 2.0)
	if space.intersect_point(q, 2).is_empty():
		return false
	q.position = Vector2(x, surface_y - 3.0)
	return space.intersect_point(q, 2).is_empty()


func _fall_out(p: Player) -> void:
	_fell = true
	inside = false
	depth = 0.0
	p.set_sand(0.0, 1.0, true)
	p.sand_falls += 1
	_sync_support()
	fell_through.emit(self)
	left.emit(self)
	_mask.queue_redraw()


## Puts his feet at the surface plus his depth, carries him with the flow, and hands the rule to him for his next frame.
func _apply(p: Player, feet: Vector2, delta: float, just_in: bool) -> void:
	var dy := level + depth - feet.y
	if dy > 0.001:
		_place_support(level + depth)          # the floor goes down first, then he follows it
		p.move_and_collide(Vector2(0, dy))
	elif dy < -0.001:
		var hit := p.move_and_collide(Vector2(0, dy))
		if hit and absf(hit.get_remainder().y) > 0.5:
			p.die(&"crush")                    # the rising sand presses him into a ceiling
			return
	if flow_now != 0.0 and not just_in:
		p.move_and_collide(Vector2(flow_at(to_local(p.global_position).x) * delta, 0))
	p.velocity.y = 0.0
	_place_support(to_local(p.global_position).y)
	p.set_sand(depth, maxf(0.0, 1.0 - depth / 48.0), depth <= jump_depth)
	if teeth_at >= 0.0 and to_local(p.global_position).y >= rect.position.y + teeth_at - 2.0:
		p.die(&"hazard")


## The carry at x (pt/s, + = right).
func flow_at(x: float) -> float:
	if flow_center < 0.0:
		return flow_now
	return flow_now * signf(flow_center - x) if absf(flow_center - x) > 1.0 else 0.0


## ---- look -----------------------------------------------------------------------------------------------------------------------------

func _draw() -> void:
	super()
	paint(self)
	if Game.debug_overlay:
		draw_rect(rect, UiTheme.C.tech_trigger, false, 1.0)
		for h in holes:
			draw_rect(Rect2(h.x, rect.end.y - 6.0, h.y - h.x, 6.0), UiTheme.C.gold, false, 1.0)


## The sand as it is now, on `ci` (this node, or a DrawRecorder for the cards and the visual tests).
func paint(ci: Object) -> void:
	var end := maxf(rect.end.y, look_to) if rect.end.y - level > 0.5 else rect.end.y
	var body := Rect2(rect.position.x, level, rect.size.x, end - level)
	if body.size.y > 0.5:
		ci.draw_rect(body, SAND)
		for g in _grains(body):
			ci.draw_rect(g, GRAIN)


## Sparse 3 × 3 grains, one per 48 × 48 cell at a fixed place, drifting with the flow.
func _grains(body: Rect2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var x0 := floori(body.position.x / 48.0) - 1
	var x1 := ceili(body.end.x / 48.0) + 1
	var y0 := floori(body.position.y / 48.0)
	var y1 := ceili(body.end.y / 48.0)
	for cy in range(y0, y1 + 1):
		for cx in range(x0, x1 + 1):
			var h := SunsetMint.hash2(cx * 7 + grain_seed, cy * 13 + grain_seed)
			var gx := cx * 48.0 + float(h % 40) + 4.0
			var shift := _grain_shift if flow_center < 0.0 or gx < flow_center else -_grain_shift
			var g := Rect2(gx + shift, cy * 48.0 + float((h / 40) % 40) + 4.0, 3.0, 3.0).intersection(body)
			if g.has_area() and g.size.x >= 2.0 and g.size.y >= 2.0:
				out.append(g)
	return out


## The sand over his sunk part.
func _draw_mask() -> void:
	if not inside or depth <= 0.0:
		return
	var p := stage_player()
	if p == null:
		return
	var feet := _mask.to_local(p.global_position)
	var band := Rect2(feet.x - 21.0, level, 42.0, depth).intersection(Rect2(rect.position.x - 6.0, level, rect.size.x + 12.0, 200.0))
	if band.has_area():
		_mask.draw_rect(band, SAND)


## ---- validators -----------------------------------------------------------------------------------------------------------------------

## The surface at rest carries him in the static model; a bed that drains, fills or lets him through is for the bot.
func solid_rects() -> Array[Rect2]:
	if rect.size.y < 0.5:
		return []
	return [Rect2(rect.position.x, rect.position.y, rect.size.x, 12.0)]


func dynamic_reach() -> bool:
	return true


## The estimator (suite 19): the sand answers what he does with his feet (a stand, a walk, a landing), not where he is.
func reads_him() -> bool:
	return true
