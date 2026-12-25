class_name Stage
extends Node2D
## A single-screen stage (840×384 world, 24 pt tiles). Owns the player, camera, death/respawn
## sequence and reset of every node in group "stage_resettable". The scene is never reloaded
## on death: reset() restores traps/interactables in place.
##
## Death timeline (PLAYER_SPECIFICATION.md): 0.00 hit → flash 0.05 → burst 0.12 → scatter 0.2
## → 0.37 respawn (3 × 0.06 materialise) → control at ≈0.55 s. Measured per death in
## respawn_times_ms.

signal cleared(stage: Stage)
signal player_died(stage: Stage, cause: StringName)
signal respawned(stage: Stage, ms: float)
signal awaiting_retry(stage: Stage)          ## Auto Retry OFF: death screen is waiting for a tap.
signal part_changed(part: int)               ## Level 030: he came into the next part of a long room, or a life started in one.

const PLAYER_SCENE := preload("res://player/player.tscn")
const FLASH_TIME := 0.05
const BURST_AND_SCATTER := 0.32
## Batch 10 (R40-4-2): the other Nibs burst this long after the first one, and one after the other.
const ECHO_BURST := 0.25
const ECHO_NEXT := 0.035
const WORLD := Vector2(840, 384)
## R1.3: the approved official physics baseline for all 200 levels (P-S2, approved 2026-12-14;
## docs/PHYSICS_TUNING.md). A stage uses it once it is normalised to the 48 pt module
## (baseline_physics = true); older layouts keep the legacy production tuning until R2/R3
## redesigns them (no mass application to non-normalised layouts).
const BASELINE_TUNING := preload("res://player/player_tuning_ps2.tres")

@export var stage_id: StringName = &""
@export var spawn_point := Vector2(63, 288)    ## Feet position.
@export var kill_y := 420.0
@export var baseline_physics := false          ## true = BASELINE_TUNING (P-S2), false = legacy.
## Phase 4.2 (reference L6 S2, verified 2026-12-15): in the reference a jump off a moving platform
## keeps none of the platform's speed. false = Nib leaves a carrier with no platform velocity
## (CharacterBody2D.PLATFORM_ON_LEAVE_DO_NOTHING). true = the engine default, which Level 001–005 use.
@export var air_keeps_platform_speed := true
## R2.0 reference camera: a fixed view of this rect (stage coords), scaled to fit the screen and
## centred, with flat bars outside it. The reference never scrolls: one room per stage. Empty =
## the legacy camera (centred on WORLD at zoom 1).
@export var view_rect := Rect2()
## R3: the art style this stage is drawn in (&"" = leave Game.art_style as it is). World 01's
## redesigned stages use &"sunset_mint" (Visual Polish Gate). Applied in _enter_tree, before any
## child draws, so terrain, blocks and background all read the same style.
@export var art_style: StringName = &""
## Main floor top (pt): the background ridges sit on it. Legacy stages: 288 (840 × 384 world).
@export var main_floor_y := 288.0
## Phase 4.3 (reference L12, no side walls): true = the terrain adds no invisible side walls and Nib dies
## (cause fall) when his feet point leaves the playable bounds (world_rect) through the left or right
## edge. Default false keeps every stage walled as before.
@export var open_sides := false
## Phase 4.3 (reference L13, open top): Nib dies (cause fall) once his whole body is above this y (a gravity
## flip under an open sky). -INF (default) = off.
@export var kill_top_y := -INF
## Phase 4.3 (reference L15, wrap-around room): true = no side walls, and Nib leaving the room (world_rect) through a
## side comes in on the other side, through the bottom in at the top (and top → bottom), speed kept; kill_y is
## then off (an endless fall is not a death).
@export var wrap_room := false
## Phase 4.3 (reference L11 S5, owner playtest 2026-12-17): the reference Nib (a 14 px wide body, measured) slips off a
## ledge once his centre is ≈ 7 px past its edge; ours (P-S2 collider 24 wide) would stand up to 12 pt past it.
## edge_footing > 0: while Nib stands on still terrain with nothing solid under his feet within ±edge_footing of his
## centre, he slides off toward the open side at edge_slip_speed until he falls. Carriers (moving platforms, saw caps)
## are left alone. 0 (default) = off: the P-S2 collider and its footing are unchanged everywhere else.
@export var edge_footing := 0.0
@export var edge_slip_speed := 120.0
## Phase 4.3 (013·4, owner 2026-12-18): a stage whose terrain reaches under the HUD's stage-progress chip (the
## sliding ceiling pieces of reference L13 S4) shows that terrain through the chip's 35 % white fill. true = the
## Sunset Mint HUD fills the chip with the same colour opaque (HUD_FILL over the sky, what it shows on an open sky),
## so the chip reads as UI in front of the terrain. Look only: geometry, collision and play are unchanged.
@export var hud_solid_progress := false

## Batch 06 (reference L26 "Invert", docs/research/batch06_l26_measured.md): the whole level has its gravity pointing up, and the
## measurements are those of the ordinary movement mirrored top to bottom. true = the room is built and played as every
## other room and only SHOWN upside down (the camera looks at it mirrored): Nib hangs under ceilings, Jump pushes him down the
## screen, a pit is a hole above him. Physics, traps, bot and validators work in the unmirrored room (screen y = 720 − y).
## The HUD and the buttons are not mirrored, the hills stay upright and a dead Nib's pieces fall down the screen.
@export var view_flipped := false

## Batch 06 (reference L28 S5, docs/research/batch06_l28_measured.md): a room taller than the screen. room_top < 0 = the room goes on
## above the start screen up to this y (y 0–720 stays the start screen, so every number below keeps its meaning); the camera then
## follows Nib up and down, his middle in the middle of the view, and stops at the room's top and at its bottom. The HUD, the
## buttons and the light walls beside the room stand still. 0 (default) = one screen that never scrolls.
@export var room_top := 0.0

## Batch 06 (Level 030, our own design): a room wider than the screen. room_width > ROOM.x = the room goes on to the right up to this x;
## the camera then follows Nib sideways as room_top does up and down, and stops at both ends. 0 (default) = one screen wide.
@export var room_width := 0.0

## Batch 13 (reference L43, docs/research/batch13_l43_measured.md): how the picture of a tall room (room_top) follows a Nib who sinks or rises
## for a long time. Both 0 (default) = he is in its middle, as before.
##   view_ahead   pt he is off the middle, so that more of what comes is seen: above it while he sinks, below it while he rises
##                (Player.rise_accel, a pull or a flip). When he turns over, it glides across at VIEW_GLIDE pt/s; it does not swing with a jump
##   view_drive   pt/s, negative = up, positive = down: once the picture has begun to move with him, it goes on by itself at least that fast
##                and never back, up to the end of the room. Whoever it leaves behind, out of the picture, dies (cause fall). It stops as soon as
##                gravity turns him the other way (ControlRule.fire_rise), and the picture follows him again
@export var view_ahead := 0.0
@export var view_drive := 0.0

## R3 reference room (27 × 15 modules); with view_rect = REF_VIEW the camera shows its central 1280 pt.
const ROOM := Vector2(1296, 720)
const REF_VIEW := Rect2(8, 0, 1280, 720)

var player: Player
var echoes: Array[EchoNib] = []      ## Batch 10: further Nibs on the same buttons (reference L40); none in every other stage.
var recorder: LifeRecorder           ## Batch 20 (Level 049): his last lives, for the ghosts; made only when a Ghost trap is in the stage.
var camera: Camera2D
var respawn_times_ms: Array[float] = []   ## Wall-clock, hit → control returned.
var respawn_frames: Array[int] = []        ## Same span in physics frames (game time = frames / 60).
var waiting_for_retry := false
var view_mask: ViewMask
var view_lock := Rect2()             ## Prototype 048·1 (FalseClear): a long room shows only this part of it, wherever he is. Empty = off.
var _hills: BackgroundHills
var deaths := 0      ## Deaths in this stage visit (a Restart does not clear it; rule cues read it).
var _seq := 0
var _clearing := false
var _shake_t := 0.0
var _shake_amp := 0.0
var _tremble_t := 0.0
var _tremble_amp := 0.0
var _part_x := 0.0          ## The screen shows nothing to the left of this x (Checkpoint.part_left); it glides there in PART_GLIDE s.
var _part_to := 0.0
var _part_speed := 0.0
const PART_GLIDE := 0.5
const VIEW_GLIDE := 300.0
const LOOK_SNAP := 4        ## The first frames of a life: view_ahead is there at once (the rules of the stage have just been set).
var _look := 0.0            ## view_ahead now, with its sign.
var _look_snap := LOOK_SNAP
var _driving := false       ## view_drive has begun in this life.
var _drive_y := 0.0         ## Middle of the picture it has reached.


func _enter_tree() -> void:
	if art_style != &"":
		Game.art_style = art_style
	# R3: the terrain's invisible world walls and edge bleed follow the reference room, not the
	# legacy 840 × 384 world (its wall at x 840 would block a deck above y 384).
	if view_rect.has_area():
		for c in get_children():
			if c is RectTerrain:
				(c as RectTerrain).world_size = Vector2(width(), ROOM.y)
				(c as RectTerrain).world_top = room_top
	if open_sides or wrap_room:
		for c in get_children():
			if c is RectTerrain:
				(c as RectTerrain).side_walls = false


## Playable bounds in stage coords: the reference room for a fixed-view stage, else the legacy world.
func world_rect() -> Rect2:
	return Rect2(0.0, room_top, width(), ROOM.y - room_top) if view_rect.has_area() else Rect2(Vector2.ZERO, WORLD)


## A long room in parts (Level 030): one more than its flags with part_left; 1 for every other stage.
func parts() -> int:
	return 1 + _part_flags().size()


## The part he is in (1-based): it counts the flags of that kind he has reached.
func part() -> int:
	return 1 + _part_flags().filter(func(c: Checkpoint) -> bool: return c.reached).size()


func _part_flags() -> Array[Checkpoint]:
	var out: Array[Checkpoint] = []
	for t in traps():
		if t is Checkpoint and (t as Checkpoint).part_left >= 0.0 and not (t as Checkpoint).fake:
			out.append(t)
	return out


## Starts a life at that flag, as if he had reached it and all before it (tests and QA routes: the bot command `from`).
func start_from(cp: Checkpoint) -> void:
	for t in traps():
		t.forget_memory()
	for t in traps():
		if t is Checkpoint and not (t as Checkpoint).fake:
			(t as Checkpoint).reached = true
			if t == cp:
				break
	reset_stage()
	player.reset_to(start_point())
	for e in echoes:
		e.nib.reset_to(e.feet)


## Width of the reference room (room_width, or one screen).
func width() -> float:
	return maxf(ROOM.x, room_width)


## The room of the stage `n` belongs to, in stage coords (also for a stage that is not in the tree); without one, the reference room.
static func room_of(n: Node) -> Rect2:
	while n and not n is Stage:
		n = n.get_parent()
	return Rect2(0.0, (n as Stage).room_top, (n as Stage).width(), ROOM.y - (n as Stage).room_top) if n else Rect2(Vector2.ZERO, ROOM)


func scrolls() -> bool:
	return (room_top < 0.0 or room_width > ROOM.x) and view_rect.has_area()


## The part of the room on the screen while Nib's feet are at height `y` and at `x` (a room that scrolls; else view_rect).
func view_at(y: float, x := 0.0) -> Rect2:
	if not scrolls():
		return view_rect
	if view_lock.has_area():
		return view_lock
	var half := view_rect.size.y / 2.0
	var left := clampf(x - view_rect.size.x / 2.0, view_rect.position.x, view_rect.position.x + width() - ROOM.x)
	left = maxf(left, _part_x)
	var mid := clampf(y - 18.0 + (_look if player else view_ahead), room_top + half, view_rect.end.y - half)
	if _driving:
		mid = minf(mid, _drive_y) if view_drive < 0.0 else maxf(mid, _drive_y)
	return Rect2(left, mid - half, view_rect.size.x, view_rect.size.y)


## Which way he goes without touching anything: +1 down, −1 up.
func _drift() -> float:
	return -1.0 if player.rise_accel > 0.0 or player.pull_accel > 0.0 or player.is_flipped() else 1.0


func _move_view(delta: float) -> void:
	var drift := _drift()
	var to := view_ahead * drift
	_look = to if _look_snap > 0 else move_toward(_look, to, VIEW_GLIDE * delta)
	_look_snap = maxi(0, _look_snap - 1)
	if view_drive == 0.0 or not player.is_active():
		return
	var at := player.global_position.y
	if drift * view_drive < 0.0:
		if _driving:                 # he goes the other way now: the picture follows him again, gliding over to him
			_look = _drive_y - at + 18.0
			_driving = false
		return
	if not _driving:
		var mid := view_at(at).get_center().y
		if _look_snap <= 0 and (mid - view_at(start_point().y).get_center().y) * view_drive > 0.0:
			_drive_y = mid
			_driving = true
		return
	var half := view_rect.size.y / 2.0
	_drive_y = clampf(_drive_y + view_drive * delta, room_top + half, view_rect.end.y - half)
	var v := view_at(at)
	_drive_y = v.get_center().y
	var body := player.feet_rect()
	if body.position.y > v.end.y or body.end.y < v.position.y:
		player.die(&"fall")


func _ready() -> void:
	var bg := ColorRect.new()
	bg.name = "Background"
	bg.color = SunsetMint.SKY if SunsetMint.active() else UiTheme.C.gp_bg
	bg.position = Vector2(-1600, -1600 + room_top)
	bg.size = Vector2(4040 + width() - ROOM.x, 3600 - room_top)
	bg.z_index = -10
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	move_child(bg, 0)
	var hills := BackgroundHills.new().setup(String(stage_id) if stage_id != &"" else scene_file_path,
		ROOM.x if view_rect.has_area() else BackgroundHills.WORLD.x, main_floor_y - 288.0)
	if view_flipped:
		hills.scale.y = -1.0
		hills.position.y = view_rect.position.y + view_rect.end.y
	add_child(hills)
	move_child(hills, 1)
	_hills = hills
	camera = Camera2D.new()
	camera.name = "Camera"
	camera.position = WORLD / 2.0
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(camera)
	camera.make_current()
	view_mask = ViewMask.new()
	view_mask.name = "ViewMask"
	add_child(view_mask)
	get_viewport().size_changed.connect(_apply_view)
	_apply_view()
	player = PLAYER_SCENE.instantiate()
	player.add_to_group(&"player")
	_add_nib(player, spawn_point)
	for t in traps():
		if t is EchoNib and t.enabled:
			var e := t as EchoNib
			e.nib = PLAYER_SCENE.instantiate()
			echoes.append(e)
			_add_nib(e.nib, e.feet)
			e.follow()
	if scrolls():
		_follow()
	# Batch 20 (Level 049): a stage with a ghost records his lives; `keep` = the oldest life any ghost asks for.
	for t in traps():
		if t is Ghost and t.enabled:
			if recorder == null:
				recorder = LifeRecorder.new()
				recorder.name = "LifeRecorder"
				recorder.stage = self
				add_child(recorder)
			recorder.keep = maxi(recorder.keep, 8 if (t as Ghost).pick.has_area() else (t as Ghost).life)
	for d in exits():
		d.reached.connect(_on_exit_reached)
	Game.debug_overlay_changed.connect(func(_on: bool) -> void: queue_redraw())
	# Visual Trap Consistency: terrain-look trap pieces are drawn as part of the terrain at rest.
	BlockVisual.link_stage(self)


func _add_nib(p: Player, feet: Vector2) -> void:
	if baseline_physics:
		p.tuning = BASELINE_TUNING
	p.kill_y = kill_y
	p.kill_top_y = kill_top_y
	if wrap_room:
		p.wrap_rect = world_rect()
		p.kill_y = INF
	if open_sides:
		p.kill_x = Vector2(world_rect().position.x, world_rect().end.x)
	if not air_keeps_platform_speed:
		p.platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_DO_NOTHING
	if get_tree().get_nodes_in_group(RectTerrain.SLOPES).any(is_ancestor_of):
		p.allow_slopes()
	add_child(p)
	p.global_position = feet
	p.z_index = 2
	p.died.connect(_on_player_died.bind(p))


## Every Nib of the stage, the first one first.
func nibs() -> Array[Player]:
	var out: Array[Player] = [player]
	for e in echoes:
		out.append(e.nib)
	return out


## All ExitDoor nodes in the stage (including the one inside MovingExit). Fake doors are not ExitDoors.
func exits() -> Array[ExitDoor]:
	var out: Array[ExitDoor] = []
	_collect(self, out)
	return out


func _collect(n: Node, out: Array[ExitDoor]) -> void:
	for c in n.get_children():
		if c is ExitDoor:
			out.append(c)
		_collect(c, out)


func traps() -> Array[TrapBase]:
	var out: Array[TrapBase] = []
	for n in get_tree().get_nodes_in_group(&"stage_resettable"):
		if n is TrapBase and is_ancestor_of(n):
			out.append(n)
	return out


## Embers the stage starts with (COLLECT pickups in BEFORE); the HUD shows n / this.
func pickups_total() -> int:
	var n := 0
	for t in traps():
		if t is Pickup and (t as Pickup).kind == Pickup.Kind.COLLECT:
			n += 1
	return n


## Pickups collected in the current life (no currency yet; HUD / validators may read it).
func pickups_collected() -> int:
	var n := 0
	for t in traps():
		if t is Pickup and (t as Pickup).is_collected:
			n += 1
	return n


func reset_stage() -> void:
	_seq += 1
	_clearing = false
	waiting_for_retry = false
	_shake_t = 0.0
	_tremble_t = 0.0
	_look_snap = LOOK_SNAP
	_driving = false
	camera.offset = Vector2.ZERO
	for c in get_children():
		if c is DeathBurst:   # restart during the burst: no particles left flying
			c.queue_free()
	for n in get_tree().get_nodes_in_group(&"stage_resettable"):
		if is_ancestor_of(n):
			n.reset()
	var cp := checkpoint()
	if cp:
		cp.resume()       # after every reset: what follows the checkpoint starts again with it
	set_part_edge(false)
	_sync_moved_bodies(self)


## The left end of the part he is in: at once at the start of a life, gliding when he has just come into it.
func set_part_edge(glide: bool) -> void:
	var to := 0.0
	for c in _part_flags():
		if c.reached:
			to = maxf(to, c.part_left + view_rect.position.x)
	var now := maxf(_part_x, view_at(player.global_position.y, player.global_position.x).position.x) if glide else to
	if to > now:
		_part_x = now
		_part_speed = (to - now) / PART_GLIDE
	else:
		_part_x = to
	_part_to = to
	part_changed.emit(part())


## The checkpoint reached last in this visit (null = none). A Restart forgets it.
func checkpoint() -> Checkpoint:
	var last: Checkpoint = null
	for t in traps():
		if t is Checkpoint and (t as Checkpoint).reached:
			last = t
	return last


## Where the next life starts.
func start_point() -> Vector2:
	var cp := checkpoint()
	return cp.feet if cp else spawn_point


## Phase 4.3 (restart mid-motion): the physics server applies a moved kinematic body's new transform only
## at its next step, so right after a reset a block caught mid-motion would still stand where it was for one
## frame: a Restart puts Nib on the spawn at once and that stale box pushes him (012·2's rising pillar). Every
## kinematic body the reset moved is placed home in the server now (no motion, so it carries or pushes nobody).
## Bodies already in place are left alone, so a reset with nothing moving changes nothing.
func _sync_moved_bodies(n: Node) -> void:
	for c in n.get_children():
		if c is PhysicsBody2D and c.is_inside_tree():
			var rid: RID = (c as PhysicsBody2D).get_rid()
			if PhysicsServer2D.body_get_mode(rid) == PhysicsServer2D.BODY_MODE_KINEMATIC:
				var want: Transform2D = (c as PhysicsBody2D).global_transform
				var now: Transform2D = PhysicsServer2D.body_get_state(rid, PhysicsServer2D.BODY_STATE_TRANSFORM)
				if not now.is_equal_approx(want):
					# a kinematic body takes a transform at once only on its first kinematic frame (mode change)
					PhysicsServer2D.body_set_mode(rid, PhysicsServer2D.BODY_MODE_STATIC)
					PhysicsServer2D.body_set_mode(rid, PhysicsServer2D.BODY_MODE_KINEMATIC)
					PhysicsServer2D.body_set_state(rid, PhysicsServer2D.BODY_STATE_TRANSFORM, want)
		if not (c is Player):
			_sync_moved_bodies(c)


## HUD / pause Restart Stage: instant stage reset, no death counted. An ACTIVE restart also
## clears every memory mark (a death does not).
func restart() -> void:
	for t in traps():
		t.forget_memory()
	if recorder:
		recorder.forget()       # Batch 20: Restart forgets the ghosts, a death does not
	reset_stage()
	player.reset_to(spawn_point)
	for e in echoes:
		e.nib.reset_to(e.feet)
	Game.release_all_inputs()


## `who` is the Nib it happened to. Of several (reference L40) the others stop at once where they are and burst a moment later.
func _on_player_died(cause: StringName, who: Player) -> void:
	var others := nibs().filter(func(p: Player) -> bool: return p != who)
	for p: Player in others:
		p.halt()
	var seq := _seq
	var t0 := Time.get_ticks_usec()
	var f0 := Engine.get_physics_frames()
	deaths += 1
	player_died.emit(self, cause)
	Audio.play("death")
	Game.vibrate(40)
	who.show_death_flash(Settings.get_value("gameplay/flash_effects"))
	await get_tree().create_timer(FLASH_TIME, false, true).timeout
	if seq != _seq:
		return
	_burst(who)
	for i in others.size():
		get_tree().create_timer(ECHO_BURST + i * ECHO_NEXT, false, true).timeout.connect(func() -> void:
			if seq == _seq:
				_burst(others[i]))
	# R2.0: the reference shakes the whole frame ~0.6 s at up to ~6 px of its 720 px view (measured).
	if view_rect.has_area():
		shake(REF_SHAKE_AMP, REF_SHAKE_TIME)
	else:
		shake(4.0, 0.12)
	await get_tree().create_timer(BURST_AND_SCATTER + (0.0 if others.is_empty() else ECHO_BURST + (others.size() - 1) * ECHO_NEXT), false, true).timeout
	if seq != _seq:
		return
	if not Settings.get_value("gameplay/auto_retry"):
		waiting_for_retry = true
		awaiting_retry.emit(self)
		while waiting_for_retry and seq == _seq:
			await get_tree().physics_frame
		if seq != _seq:
			return
	var shake_left := _shake_t if view_rect.has_area() else 0.0
	reset_stage()
	if shake_left > 0.0:   # R2.0: the reference shake runs on through the respawn
		_shake_t = shake_left
	var my := _seq
	# Callback instead of awaiting control_returned: a cancelled respawn (restart, scene change)
	# leaves no coroutine waiting forever on the player.
	player.respawn_at(start_point(), func() -> void:
		if my != _seq:
			return
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		respawn_times_ms.append(ms)
		respawn_frames.append(Engine.get_physics_frames() - f0)
		respawned.emit(self, ms))
	for e in echoes:
		e.nib.respawn_at(e.feet)
	Audio.play("respawn")


func _burst(p: Player) -> void:
	var burst := DeathBurst.new()
	burst.setup(Player.frame_texture(_frame_name()), p.facing, Settings.get_value("gameplay/reduced_motion"))
	burst.position = p.position + Vector2(0, 18) + Vector2(0, -18).rotated(p.rotation)      # turned over (045·1) his middle is under his feet
	if view_flipped:
		burst.fall = -burst.fall
	add_child(burst)
	p.hide_body()


func _frame_name() -> String:
	return "idle1"


## Auto Retry OFF: called by the level on tap / jump.
func confirm_retry() -> void:
	waiting_for_retry = false


func _unhandled_input(event: InputEvent) -> void:
	if waiting_for_retry and (event.is_action_pressed("jump") or (event is InputEventScreenTouch and event.pressed)):
		confirm_retry()


func _on_exit_reached(door: ExitDoor) -> void:
	var who := door.visitor if door.visitor else player
	if _clearing or not who.is_active():
		return
	for p in nibs():
		if p != who:
			p.halt()
	_clearing = true
	var seq := _seq
	door.set_open(true)
	Audio.play("door")
	who.enter_door(door.global_position, func() -> void:
		if seq == _seq:
			cleared.emit(self))


func is_shaking() -> bool:
	return _shake_t > 0.0


func shake(amp: float, dur: float) -> void:
	# SETTINGS_SPECIFICATION: Reduced Motion forces shake off.
	if not Settings.get_value("gameplay/screen_shake") or Settings.get_value("gameplay/reduced_motion"):
		return
	_shake_amp = amp
	_shake_t = dur


## Batch 06: the room trembles for a moment as a sign of the game (Beat). Not the Screen Shake effect: the settings do not touch
## it. A death's or a blast's own shake is stronger and hides it.
func tremble(amp: float, dur: float) -> void:
	_tremble_amp = amp
	_tremble_t = dur


func is_trembling() -> bool:
	return _tremble_t > 0.0


## Fixed reference framing (R2.0). Call with an empty rect to go back to the caller's camera.
func set_view(r: Rect2) -> void:
	view_rect = r
	_apply_view()


## Lowest floor top a reference-framed stage may use (the reference's lowest, L7 S1 = 12 modules).
## Under it is ground only, so the touch buttons go there.
const CONTROL_LINE := 576.0
const REF_SHAKE_AMP := 6.0
const REF_SHAKE_TIME := 0.6


## Canvas y of CONTROL_LINE (+4 pt margin) for `view` on `canvas`: TouchControls.max_top.
static func control_top(view: Rect2, canvas: Vector2) -> float:
	var f := fit_view(view, canvas)
	return (f.screen as Rect2).position.y + (CONTROL_LINE + 4.0 - view.position.y) * float(f.zoom)


## Zoom that fits `view` inside `canvas` (both in their own units) and the screen-space rect the
## view then covers (centred). Pure math: tests use it for every aspect ratio.
static func fit_view(view: Rect2, canvas: Vector2) -> Dictionary:
	var z := minf(canvas.x / view.size.x, canvas.y / view.size.y)
	var shown := view.size * z
	return {"zoom": z, "screen": Rect2((canvas - shown) / 2.0, shown)}


func _apply_view() -> void:
	if view_mask:
		view_mask.set_view(view_rect)
	if not view_rect.has_area() or camera == null:
		return
	var f := fit_view(view_rect, get_viewport_rect().size)
	camera.zoom = Vector2(1.0, -1.0 if view_flipped else 1.0) * float(f.zoom)
	_follow()
	camera.limit_left = -10000000
	camera.limit_top = -10000000
	camera.limit_right = 10000000
	camera.limit_bottom = 10000000
	camera.position_smoothing_enabled = false
	camera.reset_smoothing()


const HILLS_FOLLOW := 0.8       ## A scrolling room: the hills move with the view at this share, so they sink away slowly.
const HILLS_DRIFT := 300.0      ## Sideways they fall behind by this many pt at most over the whole room: they are only drawn a little past the screen.


## Puts the camera (and what stands still on the screen) where Nib is.
func _follow() -> void:
	var at := player.global_position if player and scrolls() else spawn_point
	var v := view_at(at.y, at.x)
	camera.position = v.get_center()
	if scrolls():
		var d := v.position - view_rect.position
		view_mask.position = d
		if _hills:
			var wide := width() - ROOM.x
			_hills.position = Vector2(d.x * maxf(HILLS_FOLLOW, 1.0 - HILLS_DRIFT / wide if wide > 0.0 else 0.0), d.y * HILLS_FOLLOW)
			if view_lock.has_area():
				_hills.position = d


func _physics_process(delta: float) -> void:
	if scrolls():
		if view_ahead != 0.0 or view_drive != 0.0:
			_move_view(delta)
		_part_x = move_toward(_part_x, _part_to, _part_speed * delta)
		_follow()
	if _shake_t > 0.0 or _tremble_t > 0.0:
		_shake_t -= delta
		_tremble_t -= delta
		var amp := _shake_amp if _shake_t > 0.0 else (_tremble_amp if _tremble_t > 0.0 else 0.0)
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * amp
	if edge_footing > 0.0:
		_edge_slip(delta)


## edge_footing: slide a Nib standing on a ledge edge only by his collider's outer part off it (see the export).
func _edge_slip(delta: float) -> void:
	var p := player
	if p == null or not p.is_active() or not p.is_on_floor() or p.grav_sign < 0:
		return
	if p.get_platform_velocity() != Vector2.ZERO:
		return
	var feet := p.global_position
	for dx in [0.0, -edge_footing, edge_footing]:
		if _support_at(feet + Vector2(dx, 2.0)) != 0:
			return
	var half: float = (p.shape.shape as RectangleShape2D).size.x / 2.0 - 0.05
	var l := 0
	var r := 0
	var d := edge_footing + 1.0
	while d <= half + 0.99:              # the outer part of the collider, 1 pt apart, out to its edge
		var dd := minf(d, half)
		l = maxi(l, _support_at(feet + Vector2(-dd, 2.0)))
		r = maxi(r, _support_at(feet + Vector2(dd, 2.0)))
		d += 1.0
	if l == 2 or r == 2 or (l == 0) == (r == 0):
		return                     # a carrier, a crack narrower than the footing, or no floor found
	p.global_position.x += (1.0 if l != 0 else -1.0) * edge_slip_speed * delta


## 0 nothing solid at `pt`, 1 still terrain (L1 World / L6 one-way), 2 a carrier (an AnimatableBody2D).
func _support_at(pt: Vector2) -> int:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = pt
	q.collision_mask = (1 << 0) | (1 << 5)
	q.collide_with_bodies = true
	var hits := get_world_2d().direct_space_state.intersect_point(q, 4)
	var out := 0
	for h in hits:
		if h.collider is AnimatableBody2D:
			return 2
		out = 1
	return out


func _draw() -> void:
	if Game.debug_overlay:
		draw_rect(Rect2(Vector2.ZERO, WORLD), UiTheme.C.tech_camera, false, 2.0)
		draw_rect(Rect2(spawn_point - Vector2(15, 39), Vector2(30, 39)), UiTheme.C.tech_spawn, false, 1.5)
