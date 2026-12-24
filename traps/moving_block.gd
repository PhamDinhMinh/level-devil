class_name MovingBlock
extends TrapBase
## Moving Solid Block (batch 1 engine foundation, docs/TRAP_CATALOG.md). A solid block that runs a
## SEQUENCE of moves when triggered. One script covers rise, slide, sink, push, carry and crush:
##   rise / sink   a step whose "to" offset moves the block up / down. start_hidden keeps it
##                 invisible and not solid until its first step starts (a pillar inside the floor);
##                 a step with "hide": true removes it after that move (sinks away for good).
##   push          a player in the block's way is moved with it (manual, frame by frame).
##   carry         a player standing on top moves with it (engine platform velocity); a wall
##                 stops the rider (no crush); lifted into a ceiling = crush.
##   crush         if a push would drive the player into another solid, the player dies
##                 (cause &"crush") when `crush` is on; otherwise the block stops pushing.
##   sequence      `steps` run in order. Step keys (all optional except "to"):
##                   "to": Vector2   target offset from the BEFORE position
##                   "time": float   seconds for the move (default 0.4)
##                   "wait": float   pause before the step
##                   "shake": float  telegraph wobble before the move (our fairness rule)
##                   "hold": int     wait until hold zone N (hold_triggers[N]) has been entered
##                   "lethal": bool  R3: touching the block's side during this move kills (a charge)
##                   "transient": bool  R3: a stop the block only passes (see after_rects())
##                   "hide": bool    disappear (no collision) after the move
##                   "snap": bool    Phase 4.2: jump to "to" at once (a block that wraps through a wall
##                                   while hidden); never pushes or carries
##                   "size": Vector2 Phase 4.2: tween the block's size to this over the step's time
##                                   (top edge and horizontal centre stay; a block that widens)
##                   "show": bool    Phase 4.2: a "snap" step leaves a hidden block hidden (it wraps behind a
##                                   wall); "show": true makes it visible again after the snap
##                   "speed": float  Phase 4.2: the move's time is its distance / speed (pt/s), so a block
##                                   switched anywhere on its rail keeps one speed (006·2's row)
##                   "center": bool  Batch 06: this and the later "size" tweens keep the block's centre, not its top edge
##                                   (a block that shrinks away to nothing, reference L28 S2)
##                   "size_time": float  Phase 4.2: the "size" tween's own time (default the move's)
##                   "by": Vector2   Batch 08 (036·1): instead of "to": this far from wherever the block is when the step begins
##                                   (switch_steps of a block that is stopped somewhere on its way and falls there)
##                   "tremble": float  Batch 06 (reference L29 S2): the room trembles by this many pt while the step moves
##                   "quiver": float Batch 08 (036·3): so many seconds the picture trembles before the move, whatever the policy on tells says:
##                                   for a stage whose question is which warning is a real one. Collision and carrying go on unchanged
##                   "leave": bool   Batch 08 (036·3): with `carrier`: from the start of this move on the carrier does not take the block along
##                 every step emits step_started(block, i) when it starts (after its hold), so other
##                 traps can follow one stop of the sequence (sliding_hazard.return_with_step).
##                 loop = true repeats the sequence forever (the trap then never reaches AFTER);
##                 each new lap clears and re-arms the hold zones, so a "hold" step waits for a
##                 rider again (a lift that only runs while someone stands on it).

@export var block_rect := Rect2(384, 240, 48, 48)   ## BEFORE rect (stage coords).
@export var trigger_rect := Rect2()
@export var steps: Array[Dictionary] = []
@export var hold_triggers: Array[Rect2] = []
@export var hold_require: TriggerZone.Require = TriggerZone.Require.ANY   ## e.g. GROUNDED = a rider.
## Phase 4.4 (reference L16 S4: a button that only works once it has come out): true = a hold zone entered before its
## step waits for it does not count. Default false = it counts from the start of the life, as before.
@export var hold_in_turn := false
@export var start_hidden := false
@export var crush := true
@export var loop := false
## Batch 08 (reference L35 S2: once Nib has passed a place, the clock goes the other way), off by default: with loop, no new lap starts once
## that trap has triggered; the lap that is running ends as usual, then the block is done (AFTER). Put the lap's pause at its end.
@export var loop_until: NodePath
## Batch 08 (reference L35 S2: he hangs over the gap and falls at once): the space left between the pushing side and Nib. 0.1 (default) = as
## before. A block that stops flush with the edge of a floor leaves him touching that edge; if he holds the way back, the floor snap then lets
## him slide down its side, still "standing". A little more than one frame of his walk (5) sets him free of it: he falls like from any edge.
@export var push_gap := 0.1
@export var stone := true            ## Honest stone look (gp-block); false = looks like terrain.
## Phase 4.2 moving platform (reference L6 S2): when the player enters switch_rect (switch_require,
## default GROUNDED = riding), the running sequence stops where it is and switch_steps run instead,
## for good (switch_loop repeats them). switch_with: another MovingBlock whose switch also switches
## this one (a row of blocks that reverses together). The switch happens once per life.
@export var switch_rect := Rect2()
@export var switch_require: TriggerZone.Require = TriggerZone.Require.GROUNDED
@export var switch_steps: Array[Dictionary] = []
@export var switch_loop := false
@export var switch_with: NodePath
## Batch 07 (reference L32 S5: a button that comes out and is pressed brings the pillars back): the signal of switch_with that switches this
## block, at its n-th emission in a life. switch_with may then be any trap. Default = its `switched`, as before.
@export var switch_signal := &"switched"
@export var switch_signal_count := 1
## Phase 4.2 (010·2 A1): standing on the block (riding its top) for stand_time s without a break
## switches it (switch_steps, as if switch_rect were entered); stepping off resets the timer. 0 = off.
@export var stand_time := 0.0
## Phase 4.2: draw the block behind the terrain (z 0), so it slides into a wall or a ledge and out of it
## (006·2's wrapping row, 006·3's layers that come out of the shaft walls).
@export var behind_terrain := false
## Phase 4.3 (reference L13 S4, docs/research/batch03_l13_measured.md §C S4): follow_gravity = the block falls with
## the player's gravity sign (Player.gravity_flipped): after a flip up it moves at gravity_speed (pt/s, linear) to
## rest_top, after a flip down to rest_bottom (either may lie outside the room). A life starts with normal
## gravity, so reset puts the block at rest_bottom (block_rect is its drawn / top place). The first flip is the trigger.
## spiked = a row of teeth on its top face and one under its bottom face (Spikes art; touching a tooth kills).
@export var follow_gravity := false
@export var gravity_speed := 900.0
@export var rest_top := Rect2()
@export var rest_bottom := Rect2()
@export var spiked := false
## Phase 4.3 (reference L13 S4, U13 in docs/research/batch03_unknowns_l13.md): gravity_accel > 0 = the block moves
## like a falling body instead of at a constant speed: toward its rest it accelerates at gravity_accel (pt/s²) up
## to gravity_speed; a flip while it moves the other way slows it, stops it and reverses it (no instant turn); it
## stops dead at the rest. 0 (default) = the linear tween at gravity_speed, as before.
## rest_fall = the rest after a flip down when set (a deeper post-fall rest); rest_bottom stays the place a life
## starts at (the reset rest). Empty (default) = rest_bottom for both, as before. The rests should lie on one line.
@export var gravity_accel := 0.0
@export var rest_fall := Rect2()
## Batch 03 D12 (reference L13 S4 replay, U11): spiked_sides = teeth on the left and right faces too (Spikes art
## turned to point outward, the reference block's jagged sides): the whole block kills (VTC: every lethal face
## looks lethal). Needs spiked. Default false = top and bottom teeth only, as before.
@export var spiked_sides := false
## Batch 03 (013·4 owner playtest 2026-12-17, "the block looks ugly, make it like the reference"): spiked_silhouette
## = the reference L13 block look: body and teeth are ONE silhouette in the spike ink (SunsetMint.INK, the colour
## of every Spikes tooth), stepped teeth of 16 pt (12 pt tall, 3 on a 48 pt block) on the top and under the
## bottom, plain straight sides, no stone face, no rivets. With spiked_sides the side faces kill on contact (a
## 4 pt strip outside each face: the 3 pt collider / hurtbox gap + 1, so touching the face kills, as U11) instead
## of side teeth; the whole object is drawn in the hazard ink, so every lethal face looks lethal (VTC). Needs
## spiked. Default false = the Spikes-art teeth on the stone block, as before.
@export var spiked_silhouette := false
## Batch 03 D12 (reference L13 S3, sideways gravity): side_gravity_dir ±1 = a Jump press by a gravity-flip Nib
## who stands on this block's underside turns his gravity sideways, right
## (+1) or left (−1), instead of flipping (Player.turn_sideways). Default 0 = off.
@export var side_gravity_dir := 0
## Phase 4.3 (reference L14 S2 plate D): solid = false draws the block but never collides (a plate Nib falls through).
@export var solid := true
## Batch 03 (owner playtest 2026-12-17): nub = the one look of the small pieces that stick out of the terrain, the
## 014·3 / 014·4 buttons, the 015·4 switch bumps and the L012 turn stubs (SunsetMint.draw_nub: a rounded little
## piece of the terrain material, teal body, mint top, dark-teal edges) instead of the terrain-linked or stone
## look. Drawn behind the terrain, so a press that sinks it into its floor, or a stub that retracts into its face,
## leaves only what is still out. nub_base: the side touching the terrain ((0, 0) = auto, BlockVisual.base_side).
## Look only: collision, zones and steps are unchanged.
@export var nub := false
@export var nub_base := Vector2.ZERO
## Batch 05 (reference L21 S5, docs/research/batch05_l21_measured.md R21-5-5: the block lifts Nib but slides away from
## under him): carry_x = false = the block never carries its rider sideways. Its body is then a plain StaticBody2D (no
## platform velocity): the block lifts / lowers a rider itself (a lift into a ceiling crushes him when `crush`), and a
## sideways move leaves him where he stands (he falls once it has slid from under him). Push is unchanged. Default true
## = the engine carry (AnimatableBody2D platform velocity), as before.
@export var carry_x := true
## Batch 05 (reference L21 S3: both blinking cells shut when Nib enters either shaft): extra_triggers = more trigger
## zones beside trigger_rect, with the same zone_require / zone_dir; whichever Nib enters first fires the block (one
## trap, so no fire_with loop is needed for "either side"). Default empty = trigger_rect only, as before.
@export var extra_triggers: Array[Rect2] = []

## Batch 05 (reference L23): cannon ±1 = the cannon look, facing right / left (scenery: use with solid = false), drawn
## behind the terrain so it can sink into the floor. Look only. 0 (default) = off.
@export_range(-1, 1) var cannon := 0
## Batch 08 (reference L35 S4: a ceiling that every switch sets to another speed): pace_with[i] = a trap whose pace_signal, at its
## pace_count-th emission in a life, sets the running and every later "speed" move to pace_speeds[i] pt/s. The last switch counts. The
## block goes on from where it is, with no stop; waits and "time" moves keep their length. Empty (default) = off.
@export var pace_with: Array[NodePath] = []
@export var pace_speeds: Array[float] = []
@export var pace_signal := &"step_started"
@export var pace_count := 2          ## Default 2: a switch's press (its first step is the rise).

## Batch 08 (036·5: toothed pillars that a plank runs through at the height of their tops), off by default: the solid box is this much
## narrower than the picture at the left and at the right, so that nobody stands on the rim of a pillar beside its teeth.
@export var solid_inset := 0.0

## Batch 08 (reference L36 S3: a plank of six tiles that travels all the time and loses them one by one), off by default: carrier = another
## MovingBlock whose offset is added to this block's own. The steps are written as if the carrier stood still ("to" and "speed" are relative
## to it), and all blocks of one carrier stay together to the frame however many steps each of them has run. Unlike rides_on it is for solid
## blocks: they carry and push Nib. A step with "leave" ends the common way for the rest of the life.
@export var carrier: NodePath

## Batch 09 (reference L37: hills that slide, grow and sink, a mountain that comes apart, ceilings that follow the ground), off by default:
## the block is made of these convex polygons (BEFORE place, stage coords) instead of block_rect, which then becomes their box. They move as one
## body and are drawn as one mass with each other and with the ground they touch, at rest and on the way. Nib is
##   carried    standing on it he goes along (carry_x = false: only up and down; a hill then passes under him), or he is lifted by a face that
##              rises or comes sideways under him, his x unchanged;
##   pushed     down by an underside, aside by an upright face; crushed if there is no room (crush), also by a slanted face.
## Step key "polys": the shape changes to these polygons (same pieces, same number of points, BEFORE place; every point goes in a straight
## line), within the step's "time", or with "speed" at that speed of its fastest point when the block itself stays. Not for polygons: size, pop_in, spiked,
## follow_gravity, solid_inset, behind_terrain (never needed: what sinks into the ground is gone).
@export var polys: Array[PackedVector2Array] = []

## Batch 10 (reference L40 S2, S3: a wall that is only painted, with more Nibs standing in it), off by default: drawn in front of everything, Nib
## too. Use it with solid = false.
@export var in_front := false

signal switched(block: MovingBlock)
signal moved(offset: Vector2)      ## Batch 06: the block's offset has changed (TrapBase.rides_on).
signal step_started(block: MovingBlock, index: int)

var _cue_pending := false    ## VTC: the trigger's sound waits for the first motion.
var body: StaticBody2D               ## An AnimatableBody2D, or a StaticBody2D with carry_x off.
var shape: CollisionShape2D
var offset := Vector2.ZERO:         ## Current offset from BEFORE (tweened; applied at once).
	set = _set_offset
var _own := Vector2.ZERO:            ## carrier: the block's own part of the offset (tweened by the steps).
	set(v):
		_own = v
		offset = _ride + _own
var _ride := Vector2.ZERO           ## carrier: the part that comes from the carrier.
var _left := false                  ## carrier: a "leave" step has begun.
var crushed_count := 0
var _vis: BlockVisual
var _hold_hit: Array[bool] = []
var _hold_zones: Array[TriggerZone] = []
var _waiting_hold := -1
var _step := -1
var _hidden := false
var _seq_steps: Array[Dictionary] = []
var _seq_loop := false
var is_switched := false
var _snapping := false
var switch_count := 0
var _switch_hits := 0               ## Emissions of switch_signal in this life.
var stood := 0.0                    ## Seconds Nib has stood on the block without a break.
var teeth_hazard: Hazard            ## spiked: the teeth's hazard (rides on the body).
var size_now := Vector2.ZERO:       ## Current size (tweened by "size" steps).
	set = _set_size
var gravity_vel := Vector2.ZERO     ## gravity_accel mode: the block's velocity now (pt/s).
var _g_dest := Vector2.ZERO         ## gravity_accel mode: the offset of the rest it moves to.
var _g_active := false              ## gravity_accel mode: moving (stepped in _physics_process).
var pace := 0.0                     ## pace_with: the speed set last in this life (0 = the steps' own).
var _pace_hits: Array[int] = []
var _mover: Tween                   ## The tween of the "speed" move that runs now, and the speed it was made with.
var _mover_speed := 0.0
var polys_now: Array[PackedVector2Array] = []   ## polys: the shape now, without the offset.
var _poly_shapes: Array[CollisionShape2D] = []
var _grow_center := false           ## Batch 05 pop_in(): the size tween keeps the block's centre, not its top edge.


func _build() -> void:
	def_id = &"moving_block"
	if not polys.is_empty():
		var box := RectTerrain.poly_box(polys[0])
		for q in polys:
			box = box.merge(RectTerrain.poly_box(q))
		block_rect = box
	if carry_x and polys.is_empty():
		var ab := AnimatableBody2D.new()
		ab.sync_to_physics = false   # moved by the offset setter; the engine still carries riders
		body = ab
	else:
		body = StaticBody2D.new()    # Batch 05: no platform velocity, so no sideways carry (see carry_x)
	body.name = "Block"
	body.collision_layer = 1 << 0
	body.collision_mask = 0
	add_child(body)
	shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = _solid_size(block_rect.size)
	shape.shape = s
	shape.position = block_rect.position + block_rect.size / 2.0
	shape.disabled = not solid      # at once: a wall that is only painted must not push whoever stands in it in the first frame
	if polys.is_empty():
		body.add_child(shape)
	else:
		shape.free()
		shape = null
		for q in polys:
			var cs := CollisionShape2D.new()
			cs.shape = ConvexPolygonShape2D.new()
			cs.disabled = not solid
			body.add_child(cs)
			_poly_shapes.append(cs)
		add_to_group(RectTerrain.SLOPES)
	_vis = BlockVisual.new()
	_vis.rect = block_rect
	_vis.polys = polys
	_vis.bleed_bottom = 0.0
	_vis.stone = stone
	_vis.nub = nub
	_vis.switch = nub and not solid
	_vis.nub_base = nub_base
	if cannon != 0:
		_vis.look = BlockVisual.Look.CANNON
		_vis.facing = cannon
	body.add_child(_vis)
	if (behind_terrain or nub or cannon != 0) and polys.is_empty():
		_vis.z_index = 0        # after add_child: BlockVisual._ready sets z 1
	if in_front:
		_vis.z_index = 3
	if spiked:
		_build_teeth()
	if side_gravity_dir != 0:
		add_to_group(&"side_gravity")
	if follow_gravity:
		_attach_gravity.call_deferred()      # the Stage creates its player after its children are ready
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	for i in extra_triggers.size():
		_add_zone(extra_triggers[i], "Trigger%d" % (i + 2))
	if switch_rect.size != Vector2.ZERO:
		var sz := TriggerZone.new()
		sz.name = "Switch"
		sz.rect = switch_rect
		sz.require = switch_require
		add_child(sz)
		sz.player_entered.connect(func(_p: Player) -> void: switch_now())
	for i in hold_triggers.size():
		var z := TriggerZone.new()
		z.name = "Hold%d" % i
		z.rect = hold_triggers[i]
		z.require = hold_require
		add_child(z)
		_hold_zones.append(z)
		z.player_entered.connect(_on_hold.bind(i))


func _restore() -> void:
	_cue_pending = false
	_left = false
	_ride = Vector2.ZERO
	_own = Vector2.ZERO
	offset = Vector2.ZERO        # the setter moves the body; reset never pushes (player respawns)
	_vis.position = Vector2.ZERO
	_step = -1
	_waiting_hold = -1
	_hold_hit.resize(hold_triggers.size())
	_hold_hit.fill(false)
	_set_hidden(start_hidden)
	_seq_steps = steps
	_seq_loop = loop
	is_switched = false
	_switch_hits = 0
	pace = 0.0
	_pace_hits.resize(pace_with.size())
	_pace_hits.fill(0)
	_mover = null
	_grow_center = false
	size_now = block_rect.size
	if not polys.is_empty():
		_shape_polys(polys)
	stood = 0.0
	gravity_vel = Vector2.ZERO
	_g_active = false
	if follow_gravity and rest_bottom.size != Vector2.ZERO:
		offset = rest_bottom.position - block_rect.position   # a life starts upright: the block at its bottom rest


## Memory: the rail the block rides, through its centre at every stop, drawn behind the block.
func memory_shapes() -> Array[Dictionary]:
	memory_z = 0
	var c := block_rect.get_center()
	var pts: Array[Vector2] = [c]
	for st in steps:
		var to: Vector2 = st.get("to", Vector2.ZERO)
		if not (c + to).is_equal_approx(pts[-1]):
			pts.append(c + to)
	var out: Array[Dictionary] = []
	if pts.size() >= 2:
		out.append({"path": pts})
	return out


func _set_hidden(h: bool) -> void:
	_hidden = h
	body.visible = not h
	for cs: CollisionShape2D in ([shape] if shape else _poly_shapes):
		cs.set_deferred("disabled", h or not solid)


func _on_trigger(_player: Player) -> void:
	if tells():
		_cue("trap")
	else:
		_cue_pending = true    # VTC: the sound comes when the block first moves, not during a wait
	_run(0)


func _on_hold(_p: Player, i: int) -> void:
	if hold_in_turn and _waiting_hold != i:
		return
	_hold_hit[i] = true
	if _waiting_hold == i:
		_waiting_hold = -1
		_continue(_step)


func _physics_process(delta: float) -> void:
	if _g_active:
		_gravity_step(delta)
	if stand_time <= 0.0 or is_switched or not enabled or _hidden or body == null:
		return
	var p := _player()
	if p and _is_riding(p):
		stood += delta
		if stood >= stand_time - 0.0001:
			switch_now()
	else:
		stood = 0.0


## Phase 4.2: stop the running sequence where the block is and run switch_steps (once per life).
func switch_now() -> void:
	if is_switched or switch_steps.is_empty() or not enabled:
		return
	is_switched = true
	switch_count += 1
	_gen += 1
	for t in _tweens:
		if t and t.is_valid():
			t.kill()
	_tweens.clear()
	_waiting_hold = -1
	_seq_steps = switch_steps
	_seq_loop = switch_loop
	if state == State.BEFORE:
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
	switched.emit(self)
	_run(0)


func _connect_chain() -> void:
	super()
	var c := get_node_or_null(carrier) as MovingBlock if not carrier.is_empty() else null
	if c and not c.moved.is_connected(_on_carrier_moved.bind(c)):
		c.moved.connect(_on_carrier_moved.bind(c))
	var src := get_node_or_null(switch_with) as TrapBase if not switch_with.is_empty() else null
	if src and src.has_signal(switch_signal) and not src.is_connected(switch_signal, _on_switch_source):
		src.connect(switch_signal, _on_switch_source)
	for i in mini(pace_with.size(), pace_speeds.size()):
		var by := get_node_or_null(pace_with[i])
		if by == null or not by.has_signal(pace_signal):
			continue
		var argc := 0
		for d in by.get_signal_list():
			if d.name == pace_signal:
				argc = (d.args as Array).size()
		var to := _on_pace_source.bind(i)
		by.connect(pace_signal, to.unbind(argc) if argc > 0 else to)


## pace_with: from now on this speed, also in the middle of a move.
func _on_pace_source(i: int) -> void:
	_pace_hits[i] += 1
	if _pace_hits[i] != pace_count:
		return
	pace = pace_speeds[i]
	if _mover and _mover.is_valid():
		_mover.set_speed_scale(pace / _mover_speed)


## The carrier has moved: this block goes with it (a reset of the carrier takes nobody along).
func _on_carrier_moved(off: Vector2, c: MovingBlock) -> void:
	if _left:
		return
	_ride = off
	_snapping = c.state == State.BEFORE
	offset = _ride + _own
	_snapping = false


func _on_switch_source(_b = null, _n = null) -> void:
	_switch_hits += 1
	if _switch_hits == switch_signal_count:
		switch_now()


## loop_until: that trap has triggered in this life.
func _loop_over() -> bool:
	var t := get_node_or_null(loop_until) as TrapBase if not loop_until.is_empty() else null
	return t != null and t.state != State.BEFORE


func _run(i: int) -> void:
	var seq := _seq_steps
	if i >= seq.size():
		if _seq_loop and seq.size() > 0 and not _loop_over():
			_hold_hit.fill(false)
			for z in _hold_zones:
				z.rearm()
			_after(0.0, func() -> void: _run(0))
		else:
			_set_state(State.AFTER)
		return
	_step = i
	var st: Dictionary = seq[i]
	var h: int = int(st.get("hold", -1))
	if h >= 0 and h < _hold_hit.size() and not _hold_hit[h]:
		_waiting_hold = h
		if hold_in_turn:
			_hold_zones[h].rearm()      # an entry before this step did not count
		return
	_continue(i)


func _continue(i: int) -> void:
	var st: Dictionary = _seq_steps[i]
	step_started.emit(self, i)
	var t := _tween()
	var wait: float = float(st.get("wait", 0.0))
	if wait > 0.0:
		t.tween_interval(wait)
	var shake: float = float(st.get("shake", 0.0))
	if shake > 0.0:
		_wobble_or_wait(t, _vis, shake)   # VTC: tells off → the same wait, the block stays still
	var quiver: float = float(st.get("quiver", 0.0))
	if quiver > 0.0:
		_quiver(t, quiver)
	if _cue_pending:
		_cue_pending = false
		if wait > 0.0 or shake > 0.0:
			t.tween_callback(func() -> void: _cue("trap"))
		else:
			_cue("trap")
	var g := _gen
	var snap: bool = st.get("snap", false)
	if not snap:
		t.tween_callback(func() -> void:
			if g == _gen and _hidden:
				_set_hidden(false))
	if st.get("leave", false):
		t.tween_callback(func() -> void:
			if g == _gen:
				_left = true)
	var prop := "offset" if carrier.is_empty() else "_own"
	var from: Vector2 = get(prop)
	var to: Vector2 = from + st["by"] if st.has("by") else st.get("to", from)
	if snap:
		t.tween_callback(func() -> void:
			if g == _gen:
				_snap_to(to)
				if st.get("show", false) and _hidden:
					_set_hidden(false))
	else:
		var dur := maxf(0.01, float(st.get("time", 0.4)))
		if st.has("speed"):
			# the block is still while it waits or shakes, so its distance is known now
			var speed := maxf(1.0, float(st["speed"]))
			dur = maxf(0.01, from.distance_to(to) / speed)
			if st.has("polys") and from.is_equal_approx(to):
				dur = maxf(0.01, _farthest(polys_now, st["polys"]) / speed)
			if not pace_with.is_empty():
				t.tween_callback(func() -> void:
					if g != _gen:
						return
					_mover = t
					_mover_speed = speed
					if pace > 0.0:
						t.set_speed_scale(pace / speed))
		if st.has("tremble") and stage_node():
			t.tween_callback(stage_node().tremble.bind(float(st["tremble"]), dur))
		t.tween_property(self, prop, to, dur)
		if st.has("polys"):
			var was := polys_now.duplicate()
			t.parallel().tween_method(func(k: float) -> void: _morph(was, st["polys"], k), 0.0, 1.0, dur)
		if st.get("center", false):
			_grow_center = true
		if st.has("size"):
			t.parallel().tween_property(self, "size_now", st["size"], float(st.get("size_time", dur)))
	t.tween_callback(func() -> void:
		if g != _gen:
			return
		_mover = null
		if st.get("hide", false):
			_set_hidden(true)
		_run(i + 1))


const QUIVER := 2.0          ## "quiver": the picture goes so far to either side (pt) …
const QUIVER_BEAT := 0.04    ## … and changes sides so often (s).

func _quiver(t: Tween, time: float) -> void:
	t.tween_callback(func() -> void: Audio.play("creak"))
	var n := maxi(1, int(round(time / QUIVER_BEAT)))
	for i in n:
		t.tween_callback(func() -> void: _vis.position.x = QUIVER if i % 2 == 0 else -QUIVER)
		t.tween_interval(time / n)
	t.tween_callback(func() -> void: _vis.position.x = 0.0)


## A jump with no push or carry (the block is hidden, e.g. wrapping through a wall).
func _snap_to(v: Vector2) -> void:
	_snapping = true
	if carrier.is_empty():
		offset = v
	else:
		_own = v
	_snapping = false


func _set_size(v: Vector2) -> void:
	size_now = v
	if shape == null:
		return
	(shape.shape as RectangleShape2D).size = _solid_size(v)
	var r := _sized(v)
	shape.position = r.get_center()
	_vis.rect = r
	_vis.queue_redraw()


## solid_inset: the size of the solid box of a block drawn at size v.
func _solid_size(v: Vector2) -> Vector2:
	return v if solid_inset <= 0.0 else Vector2(maxf(1.0, v.x - 2.0 * solid_inset), v.y)


## The block's rect (BEFORE place, no offset) at size v: top edge and horizontal centre kept, or (pop_in) the centre.
func _sized(v: Vector2) -> Rect2:
	if _grow_center:
		return Rect2(block_rect.get_center() - v / 2.0, v)
	var top_mid := Vector2(block_rect.get_center().x, block_rect.position.y)
	return Rect2(top_mid - Vector2(v.x / 2.0, 0), v)


## Batch 05 (reference L21 S5 R21-5-3, the second block that pops in beside Nib): a hidden block appears at its
## BEFORE place plus its current offset and grows from its centre to its full size in `time` s. It is solid from the
## first frame (its growing box). Reset hides it again (start_hidden) and puts the size back.
func pop_in(time: float) -> void:
	if not _hidden:
		return
	_grow_center = true
	size_now = Vector2(2, 2)
	_set_hidden(false)
	_tween().tween_property(self, "size_now", block_rect.size, maxf(0.01, time))


## Batch 05 (traps/puppet_blocks.gd): one move to the offset `to` in `time` s (linear), outside the step sequence. The
## first one fires the block (TRIGGERED), so it pushes, carries and crushes like a sequence step.
func slide_to(to: Vector2, time: float) -> void:
	if state == State.BEFORE:
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
	_tween().tween_property(self, "offset", to, maxf(0.01, time))


func _set_offset(v: Vector2) -> void:
	var d := v - offset
	if not polys.is_empty():
		var rider := _poly_player()
		var stands := rider != null and _is_riding(rider)
		offset = v
		moved.emit(v)
		_place_polys()
		if rider and d != Vector2.ZERO:
			_press_polys(rider, d, stands)
		return
	var near: Array[Player] = _players() if body and d != Vector2.ZERO and (state != State.BEFORE or _ride != Vector2.ZERO) and not _snapping else ([] as Array[Player])
	var riders := near.filter(func(p: Player) -> bool: return not _hidden and _is_riding(p))
	offset = v
	moved.emit(v)
	if body == null:
		return
	body.position = v
	if not carry_x and body.is_inside_tree():
		# carry_x off: the static body takes its place in the physics server at once (a node's transform reaches the
		# server only at the next transform flush), so a reset or a step never leaves a stale box under a respawned Nib
		PhysicsServer2D.body_set_state(body.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, body.global_transform)
	if _hidden or not solid:
		return                      # a non-solid block never pushes, carries or crushes
	for p in near:
		if not p.is_active():
			return                  # one of several has just been crushed: they are all done
		if p in riders:
			_carry(p, d)
		else:
			_push(p, d)


## ---- polygons (Batch 09) ----------------------------------------------------------------------------------------------------

## The polygons now, global coords.
func current_polys() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for q in polys_now:
		out.append(Transform2D(0.0, global_position + offset) * q)
	return out


## As RectTerrain.slopes_under (Player._slope_run).
func slopes_under(box: Rect2) -> Array[Vector2]:
	if _hidden or not solid:
		return []
	return RectTerrain.slopes_in(current_polys(), box)


func _poly_player() -> Player:
	return _player() if body and solid and not _hidden and not _snapping and (state != State.BEFORE or _ride != Vector2.ZERO) else null


static func _farthest(a: Array, b: Array) -> float:
	var far := 0.0
	for i in mini(a.size(), b.size()):
		for k in mini(a[i].size(), b[i].size()):
			far = maxf(far, a[i][k].distance_to(b[i][k]))
	return far


func _morph(from: Array, to: Array, k: float) -> void:
	var v: Array[PackedVector2Array] = []
	for i in from.size():
		var q := PackedVector2Array()
		for n in from[i].size():
			q.append(from[i][n].lerp(to[i][n], k))
		v.append(q)
	var p := _poly_player()
	_shape_polys(v)
	if p:
		_press_polys(p, Vector2.ZERO, false)


func _shape_polys(v: Array[PackedVector2Array]) -> void:
	polys_now = v.duplicate()
	for i in _poly_shapes.size():
		(_poly_shapes[i].shape as ConvexPolygonShape2D).points = v[i]
	_vis.set_polys(polys_now)
	_place_polys()


## The physics server gets the place at once (see carry_x in _set_offset).
func _place_polys() -> void:
	if body == null:
		return
	body.position = offset
	if body.is_inside_tree():
		PhysicsServer2D.body_set_state(body.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, body.global_transform)


## The block has moved by d (or changed its shape) with Nib on it or in its way.
func _press_polys(p: Player, d: Vector2, riding: bool) -> void:
	if riding:
		var go := Vector2(d.x if carry_x else 0.0, d.y)
		if go.y != 0.0 and not _shift_player(p, Vector2(0.0, go.y), go.y < 0.0) and not p.is_active():
			return
		if go.x != 0.0:
			_shift_player(p, Vector2(go.x, 0.0), false)      # a wall stops him, the block goes on under him
	var now := current_polys()
	var f := p.feet_rect()
	var box := RectTerrain.rect_poly(f.grow(-0.15))
	if not now.any(func(q: PackedVector2Array) -> bool:
			return Geometry2D.intersect_polygons(q, box).any(func(c: PackedVector2Array) -> bool: return SunsetMint.area(c) > 0.02)):
		return
	if _step >= 0 and _step < _seq_steps.size() and bool(_seq_steps[_step].get("lethal", false)):
		crushed_count += 1
		p.die(&"crush")
		return
	# the shortest way out: up over its top, down from its underside, or aside before an upright face
	var mass := _mass_at(now, f)
	var up := f.end.y - RectTerrain.span_y(mass, f.position.x, f.end.x, true)
	var down := RectTerrain.span_y(mass, f.position.x, f.end.x, false) - f.position.y
	var push := Vector2(0.0, -up - 0.1) if up <= down else Vector2(0.0, down + 0.1)
	if d.x != 0.0:
		var strip := RectTerrain.rect_poly(Rect2(f.position.x - 2000.0, f.position.y + 0.5, 4000.0 + f.size.x, f.size.y - 1.0))
		var x := -INF if d.x > 0.0 else INF
		for q in now:
			for c in Geometry2D.intersect_polygons(q, strip):
				var b := RectTerrain.poly_box(c)
				x = maxf(x, b.end.x) if d.x > 0.0 else minf(x, b.position.x)
		var side := x - f.position.x + push_gap if d.x > 0.0 else f.end.x - x + push_gap
		if side > 0.0 and side < 0.5 * absf(push.y):      # no face of it on his height (only his soles touch): ±INF, never a way out
			push = Vector2(signf(d.x) * side, 0.0)
	if _shift_player(p, push, true) and push.x != 0.0:
		p.velocity.x = 0.0


## The pieces he is in, with all that lie on or under them without a gap over his width: a piece of the same block apart from them (a roof
## over a hill) is no part of the way out.
static func _mass_at(now: Array[PackedVector2Array], f: Rect2) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var rest := now.filter(func(q: PackedVector2Array) -> bool: return not is_nan(RectTerrain.span_y([q], f.position.x, f.end.x)))
	var from := f.position.y + 0.15
	var to := f.end.y - 0.15
	var grown := true
	while grown:
		grown = false
		for q: PackedVector2Array in rest.duplicate():
			var a := RectTerrain.span_y([q], f.position.x, f.end.x, true)
			var b := RectTerrain.span_y([q], f.position.x, f.end.x, false)
			if out.is_empty() and Geometry2D.intersect_polygons(q, RectTerrain.rect_poly(f.grow(-0.15))).is_empty():
				continue
			if not out.is_empty() and (a > to + 0.5 or b < from - 0.5):
				continue
			from = a if out.is_empty() else minf(from, a)
			to = b if out.is_empty() else maxf(to, b)
			out.append(q)
			rest.erase(q)
			grown = true
	return out


## Moves Nib by `by`; something in the way kills him (crush, if `deadly`) or stops him there. false = he did not get all the way.
func _shift_player(p: Player, by: Vector2, deadly: bool) -> bool:
	p.add_collision_exception_with(body)
	var col := p.move_and_collide(by, true)
	p.remove_collision_exception_with(body)
	if col == null:
		p.global_position += by
		return true
	if deadly and crush:
		crushed_count += 1
		p.die(&"crush")
		return false
	p.global_position += col.get_travel()
	return not deadly


## Validator (not in the tree): the polygons before it fires, and every place where they can lie after a step.
func solid_polys() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	if solid and not start_hidden:
		for q in polys:
			out.append(Transform2D(0.0, position) * q)
	return out


func after_polys() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	if polys.is_empty() or not solid:
		return out
	var off := Vector2.ZERO
	var now: Array = polys
	for st in steps + switch_steps:
		off = off + st["by"] if st.has("by") else st.get("to", off)
		now = st.get("polys", now)
		if not st.get("hide", false):
			for q: PackedVector2Array in now:
				out.append(Transform2D(0.0, position + off) * q)
	return out


## Teeth: Spikes art (24 pt per tooth, 12 pt tall) along the top (pointing up) and under the bottom (pointing
## down), with the stepped hazard rects of interactables/spikes.gd. They ride on the body.
func _build_teeth() -> void:
	if spiked_silhouette:
		_build_silhouette()
		return
	var n := maxi(1, int(round(block_rect.size.x / 24.0)))
	var x0 := block_rect.position.x + (block_rect.size.x - n * 24.0) / 2.0
	var holder := Node2D.new()
	holder.name = "Teeth"
	holder.z_index = 1
	body.add_child(holder)
	var hz := Hazard.new()
	hz.name = "TeethHazard"
	var rects: Array[Rect2] = []
	for down in [false, true]:
		var y0 := block_rect.end.y if down else block_rect.position.y - 12.0
		for i in n:
			var sp := Sprite2D.new()
			sp.texture = Spikes.TEX
			sp.centered = false
			sp.flip_v = down
			sp.scale = Vector2(3, 3)
			sp.position = Vector2(x0 + i * 24.0, y0)
			holder.add_child(sp)
		for t in Spikes.tooth_rects(n, false):
			if down:
				t.position.y = 12.0 - t.end.y
			t.position += Vector2(x0, y0)
			rects.append(t)
	if spiked_sides:
		rects.append_array(_build_side_teeth(holder))
	hz.rect = rects[0]
	hz.extra = rects.slice(1)
	holder.add_child(hz)
	teeth_hazard = hz


const SIL_TOOTH := 16.0                  ## spiked_silhouette: one tooth's width (pt).
const SIL_ROWS := [4.0, 8.0, 12.0, 16.0]  ## Its stepped rows (tip first), 3 pt each: 12 pt tall, as Spikes.
const SIL_SIDE := 4.0                    ## spiked_sides strip outside each face (collider / hurtbox gap 3 + 1).


## Stepped rects of n silhouette teeth pointing up, local (top-left of the row = origin, tips at y 0); the tip
## row loses Spikes.TIP_INSET as a Spikes tooth.
static func silhouette_tooth_rects(n: int) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for i in n:
		for r in SIL_ROWS.size():
			var w: float = SIL_ROWS[r]
			var top := Spikes.TIP_INSET if r == 0 else 0.0
			out.append(Rect2(i * SIL_TOOTH + (SIL_TOOTH - w) / 2.0, r * 3.0 + top, w, 3.0 - top))
	return out


## spiked_silhouette: the body (the BlockVisual is hidden) and the teeth drawn as one ink silhouette that rides
## on the body; hazard = the stepped teeth (+ the side strips with spiked_sides).
func _build_silhouette() -> void:
	_vis.visible = false
	var n := maxi(1, int(round(block_rect.size.x / SIL_TOOTH)))
	var x0 := block_rect.position.x + (block_rect.size.x - n * SIL_TOOTH) / 2.0
	var shapes: Array[Rect2] = [block_rect]
	var rects: Array[Rect2] = []
	for down in [false, true]:
		var y0 := block_rect.end.y if down else block_rect.position.y - 12.0
		for i in n:
			for r in SIL_ROWS.size():
				var w: float = SIL_ROWS[r]
				var y: float = y0 + (12.0 - (r + 1) * 3.0 if down else r * 3.0)
				shapes.append(Rect2(x0 + i * SIL_TOOTH + (SIL_TOOTH - w) / 2.0, y, w, 3.0))
		for t in silhouette_tooth_rects(n):
			if down:
				t.position.y = 12.0 - t.end.y
			t.position += Vector2(x0, y0)
			rects.append(t)
	if spiked_sides:
		rects.append(Rect2(block_rect.position.x - SIL_SIDE, block_rect.position.y, SIL_SIDE, block_rect.size.y))
		rects.append(Rect2(block_rect.end.x, block_rect.position.y, SIL_SIDE, block_rect.size.y))
	var holder := Node2D.new()
	holder.name = "Teeth"
	holder.z_index = 1
	holder.draw.connect(func() -> void:
		for q in shapes:
			holder.draw_rect(q, SunsetMint.INK))
	body.add_child(holder)
	var hz := Hazard.new()
	hz.name = "TeethHazard"
	hz.rect = rects[0]
	hz.extra = rects.slice(1)
	holder.add_child(hz)
	teeth_hazard = hz


## spiked_sides: Spikes art turned to point left / right along the side faces (one tooth per 24 pt of height),
## with the stepped hazard rects of the turned teeth. Returns the hazard rects (holder coordinates).
func _build_side_teeth(holder: Node2D) -> Array[Rect2]:
	var n := maxi(1, int(round(block_rect.size.y / 24.0)))
	var y0 := block_rect.position.y + (block_rect.size.y - n * 24.0) / 2.0
	var out: Array[Rect2] = []
	for right in [false, true]:
		var x0 := block_rect.end.x if right else block_rect.position.x - 12.0
		for i in n:
			var sp := Sprite2D.new()
			sp.texture = Spikes.TEX
			sp.centered = true
			sp.rotation_degrees = 90.0 if right else -90.0
			sp.scale = Vector2(3, 3)
			sp.position = Vector2(x0 + 6.0, y0 + i * 24.0 + 12.0)
			holder.add_child(sp)
		for t in Spikes.tooth_rects(n, false):
			# an up tooth (x along the row, tip at y 0) turned: tip at x 0 (left) or x 12 (right)
			var q := Rect2(t.position.y, t.position.x, t.size.y, t.size.x)
			if right:
				q.position.x = 12.0 - q.end.x
			q.position += Vector2(x0, y0)
			out.append(q)
	return out


## side_gravity_dir: the side this press turns Nib's gravity to (0 = not standing on the underside).
func side_turn_dir(p: Player) -> int:
	if side_gravity_dir == 0 or not enabled or _hidden or p == null or not p.is_flipped():
		return 0
	var r := current_rect()
	var f := p.feet_rect()
	if absf(f.position.y - r.end.y) > 2.0 or f.end.x <= r.position.x + 1.0 or f.position.x >= r.end.x - 1.0:
		return 0
	return side_gravity_dir


func _attach_gravity() -> void:
	var p := stage_player()
	if p and not p.gravity_flipped.is_connected(_on_gravity_flipped):
		p.gravity_flipped.connect(_on_gravity_flipped)


func _on_gravity_flipped(sign: int) -> void:
	if not enabled:
		return
	if state == State.BEFORE:
		trigger_count += 1
		_set_state(State.TRIGGERED)
		triggered.emit(self)
	_follow(sign)


## Move to the rest of gravity `sign` (−1 up → rest_top, +1 down → rest_fall if set, else rest_bottom) at
## gravity_speed (linear), or as a falling body when gravity_accel > 0.
func _follow(sign: int) -> void:
	var dest := rest_top if sign < 0 else (rest_fall if rest_fall.size != Vector2.ZERO else rest_bottom)
	if dest.size == Vector2.ZERO:
		return
	_gen += 1
	for t in _tweens:
		if t and t.is_valid():
			t.kill()
	_tweens.clear()
	var to := dest.position - block_rect.position
	if gravity_accel > 0.0:
		_g_dest = to                 # keeps gravity_vel: a reversal slows down first
		_g_active = not (offset.is_equal_approx(to) and gravity_vel == Vector2.ZERO)
		return
	if offset.is_equal_approx(to):
		return
	var t := _tween()
	t.tween_property(self, "offset", to, maxf(0.01, offset.distance_to(to) / maxf(1.0, gravity_speed)))


## gravity_accel mode, one physics frame: accelerate toward the rest (capped at gravity_speed), stop dead on it.
func _gravity_step(delta: float) -> void:
	var rel := _g_dest - offset
	var dist := rel.length()
	if dist < 0.001 and gravity_vel == Vector2.ZERO:
		_g_active = false
		return
	if dist >= 0.001:
		gravity_vel += rel / dist * gravity_accel * delta
	gravity_vel = gravity_vel.limit_length(gravity_speed)
	var step := gravity_vel * delta
	if step.dot(rel) > 0.0 and step.length() >= dist:
		gravity_vel = Vector2.ZERO
		_g_active = false
		offset = _g_dest
		return
	offset += step


func _player() -> Player:
	var p := stage_player()
	return p if p and p.is_active() else null


## Every Nib of the stage that is alive (Batch 10: there may be several).
func _players() -> Array[Player]:
	var st := stage_node()
	return st.nibs().filter(func(p: Player) -> bool: return p and p.is_active()) if st else ([] as Array[Player])


## Rect of the block's solid box now (stage-local; the trap node sits at the stage origin in our scenes).
func current_rect() -> Rect2:
	if not polys_now.is_empty():
		var b := RectTerrain.poly_box(polys_now[0])
		for q in polys_now:
			b = b.merge(RectTerrain.poly_box(q))
		return Rect2(global_position + offset + b.position, b.size)
	var sz := size_now if size_now != Vector2.ZERO else block_rect.size
	var r := _sized(sz)
	if solid_inset > 0.0:
		r = Rect2(r.position + Vector2(solid_inset, 0.0), _solid_size(sz))
	return Rect2(global_position + r.position + offset, r.size)


func _is_riding(p: Player) -> bool:
	if not polys.is_empty():
		var feet := p.feet_rect()
		return p.is_on_floor() and current_polys().any(func(q: PackedVector2Array) -> bool:      # each by itself: he may stand below a piece of it
			return absf(feet.end.y - RectTerrain.span_y([q], feet.position.x + 1.0, feet.end.x - 1.0)) <= 2.0)
	var r := current_rect()
	var f := p.feet_rect()
	return p.is_on_floor() and absf(f.end.y - r.position.y) <= 2.0 and f.end.x > r.position.x + 1.0 and f.position.x < r.end.x - 1.0


## The physics engine already carries a rider (platform velocity of the moved body), including
## stopping at walls; here we only detect a rider lifted into a ceiling.
## carry_x off (Batch 05): no engine carry; the block moves the rider up / down itself, never sideways.
func _carry(p: Player, d: Vector2) -> void:
	if not carry_x:
		_carry_y(p, d.y)
		return
	if d.y >= 0.0:
		return
	p.add_collision_exception_with(body)
	var col := p.move_and_collide(d, true)
	p.remove_collision_exception_with(body)
	if col and absf(col.get_normal().y) > 0.5:
		if crush:
			crushed_count += 1
			p.die(&"crush")
		else:
			p.global_position += col.get_travel()


## carry_x off: the rider follows the block's vertical move; a lift into a ceiling crushes him (crush), or he stops.
func _carry_y(p: Player, dy: float) -> void:
	if dy == 0.0:
		return
	p.add_collision_exception_with(body)
	var col := p.move_and_collide(Vector2(0.0, dy), true)
	p.remove_collision_exception_with(body)
	if col == null:
		p.global_position.y += dy
	elif dy < 0.0 and crush:
		crushed_count += 1
		p.die(&"crush")
	else:
		p.global_position += col.get_travel()


func _push(p: Player, d: Vector2) -> void:
	var r := current_rect()
	var f := p.feet_rect()
	var reach := r
	if push_gap > 0.1 and d.x != 0.0:      # push_gap: he is pushed as soon as he is nearer than that
		reach = r.grow_side(SIDE_RIGHT if d.x > 0.0 else SIDE_LEFT, push_gap)
	if not reach.intersects(f):
		return
	# R3: a step with "lethal": true is a hit, not a push (003·3's charge: contact kills)
	if _step >= 0 and _step < _seq_steps.size() and bool(_seq_steps[_step].get("lethal", false)) and d.x != 0.0:
		crushed_count += 1
		p.die(&"crush")
		return
	var push := Vector2.ZERO
	if d.x > 0.0:
		push.x = r.end.x - f.position.x + push_gap
	elif d.x < 0.0:
		push.x = r.position.x - f.end.x - push_gap
	if d.y < 0.0:
		push.y = r.position.y - f.end.y - 0.1      # rising into the player lifts them
	elif d.y > 0.0 and push.x == 0.0:
		push.y = r.end.y - f.position.y + 0.1      # sinking onto the player's head
	if push == Vector2.ZERO:
		return
	p.add_collision_exception_with(body)
	var col := p.move_and_collide(push, true)
	p.remove_collision_exception_with(body)
	if col == null:
		p.global_position += push
		if push.x != 0.0:
			p.velocity.x = 0.0
	elif crush:
		crushed_count += 1
		p.die(&"crush")
	else:
		p.global_position += col.get_travel()


func solid_rects() -> Array[Rect2]:
	if start_hidden or not solid or not polys.is_empty():
		return []
	var r := Rect2(block_rect.position + position, block_rect.size)
	if not r.intersects(Stage.room_of(self)):
		return []          # Phase 4.3: a block that starts outside the room only enters it later (a lift from below)
	return [r]


## R3: a step with "transient": true is a stop the block only passes (a pillar that rises, pushes and
## sinks): not a solid left after the trap, so the static reachability does not stand on it or
## treat the floor under it as covered. It still counts as a carry stop (a ride's waypoints).
## Batch 05: a block with cancel_with leaves no after rect (the static estimate cannot know which of the pair fires).
func after_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not carrier.is_empty():
		return out     # Batch 08 (036·3): where a carried block's steps leave it depends on where its carrier is by then
	if not solid or not cancel_with.is_empty() or not polys.is_empty():
		return out     # Batch 05 (021·3): with cancel_with the block may never fire in a life (one of two door shafts)
	var off := Vector2.ZERO
	var sz := block_rect.size
	for st in steps:
		off = off + st["by"] if st.has("by") else st.get("to", off)
		sz = st.get("size", sz)
		if not st.get("hide", false) and not st.get("transient", false):
			out.append(_rect_at(off, sz))
	return out


## Phase 4.2: the block's rect at an offset with a size ("size" steps keep the top edge and centre).
func _rect_at(off: Vector2, sz: Vector2) -> Rect2:
	var top_mid := Vector2(block_rect.get_center().x, block_rect.position.y)
	return Rect2(top_mid - Vector2(sz.x / 2.0, 0) + off + position, sz)


func _stop_rects(seq: Array[Dictionary]) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var off := Vector2.ZERO
	var sz := block_rect.size
	for st in seq:
		off = off + st["by"] if st.has("by") else st.get("to", off)
		sz = st.get("size", sz)
		if not st.get("hide", false) and not st.get("snap", false):
			out.append(_rect_at(off, sz))
	return out


## Static reach: the rail of the sequence, then (Phase 4.2) the switched rail from each stop of the
## first one (a row that turns wherever the rider crosses the line).
func carry_stops() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not solid or not polys.is_empty():
		return out
	if not start_hidden:
		out.append(Rect2(block_rect.position + position, block_rect.size))
	var c := get_node_or_null(carrier) as MovingBlock if not carrier.is_empty() else null
	if c:
		for q in c._stop_rects(c.steps):      # Batch 08: at its own place on the carrier, wherever that stops
			out.append(Rect2(q.position - c.block_rect.position + block_rect.position, block_rect.size))
		return out
	out.append_array(_stop_rects(steps))
	if loop and out.size() >= 2:
		out.append(out[0])
	if not switch_steps.is_empty():
		out.append_array(_stop_rects(switch_steps))
	return out


func trigger_rects() -> Array[Rect2]:
	var out := super()
	for r in hold_triggers + extra_triggers:
		out.append(Rect2(r.position + position, r.size))
	return out


func _draw() -> void:
	super()
	if Game.debug_overlay:
		for st in steps:
			var to: Vector2 = st.get("to", Vector2.ZERO)
			draw_rect(Rect2(block_rect.position + to, block_rect.size), UiTheme.C.red, false, 1.0)

