class_name ControlRule
extends TrapBase
## Control Rules (batch 1 engine foundation). Changes what the player's INPUT does in one stage,
## never the global physics (PlayerTuning is untouched; see Player.set_controls).
##   reverse_x          left/right swapped from the start of the life
##   jump_mode          NORMAL · DISABLED (jump does nothing) · REMAP (jump fires remap_targets
##                      instead: each target's pulse() if it has one, else fire())
##   jump_scale         jump strength multiplier for this stage (1 = normal)
##   move_mode          Batch 05 (reference L21 S5, docs/research/batch05_l21_measured.md R21-5-1): what Left / Right do,
##                      like jump_mode: NORMAL (walk, default) · DISABLED (Nib never walks) · REMAP (Nib never walks;
##                      each PRESS of Left / Right calls pulse_move(dir) on every remap_target that has it, dir −1 / +1).
##                      With jump_mode REMAP too, the buttons drive something else (traps/puppet_blocks.gd).
##   toggle_on_landing  every landing swaps reverse_x
##   toggle_triggers    one-shot lines: crossing each swaps reverse_x once per life
##   toggle_require     TriggerZone requirement of the toggle lines (R3: GROUNDED, so a flip never
##                      throws a Nib back in mid-air over a shaft; any landing past the line fires it)
##   flip_velocity      a swap also reverses the current horizontal speed; the reversed speed is
##                      held for flip_lock_frames (default 8) so held input cannot cancel it (W01-002)
##   on fire (trigger_rect / chains): fire_reverse (KEEP, SET_NORMAL, SET_REVERSED, TOGGLE),
##                      fire_jump_mode (-1 keep), fire_jump_scale (0 keep)
##   show_cue           a state badge above Nib (ControlCue). R1.3 HINT-01: the touch arrows never
##                      swap (GameplayPolicy.touch_arrow_swap). R2.0 (user decision): the badge is
##                      never shown by default (cue_after_deaths = -1), not even after a death; a
##                      stage may set N ≥ 0 to show it after N deaths, with a reason on its board.
##   apply_base         this instance owns the base rule and the cue (default). Extra rules in the
##                      same stage (one per trigger line) set it false so they only fire.
##   line_color         draws each trigger / toggle line as a fixed vertical band (alpha 0 = none);
##                      the lines are part of the level, so they stay drawn after use.
##   lines_after_deaths the lines are never drawn by default (-1, R2.0 user decision); N ≥ 0 draws
##                      them after N deaths in this stage visit.
##   line_style         SOLID · DASHED · BEADS: the line's pattern, so colour is never the only cue
##                      (colour-blind players). Every style has a 1 pt ink edge (gp_hazard) for
##                      contrast on sky, hills and terrain. The patterns are abstract on purpose:
##                      no arrow or chevron hints at what the line does.
##   flight             Batch 03 (reference L12, docs/research/batch03_l12_measured.md §A) movement mode
##                      "flap" (Player.set_flight): each jump PRESS in the air sets vy = flap_velocity
##                      (pt/s, negative = up; unlimited, no cooldown by default). flight_gravity /
##                      flight_max_fall (> 0) replace the gravity / max fall speed while flying.
##                      flight_speed > 0 = auto-run: the first flap starts a constant run (flight_start_dir:
##                      0 = Nib's facing, ±1 forced); flight_air_steer lets L / R turn it in the air (default
##                      off). Bumpers (traps/bumper.gd) reverse it. flap_max (per airtime, 0 = unlimited),
##                      flap_cooldown (s). Off by default. flight_ground_start (default off): the first L / R
##                      press on the ground also starts the run (start direction, not the pressed one); a
##                      ground hold moves Nib that way only while held, a release never stops the run.
##                      fire_flight on fire: -1 keep, 0 off, 1 on (with this rule's numbers).
##   gravity_flip       Batch 03 (reference L13, docs/research/batch03_l13_measured.md §B) movement mode
##                      "flip" (Player.set_gravity_flip): every jump PRESS flips the gravity sign instead of
##                      jumping (flip_in_air: also in the air); flip_gravity / flip_max_fall (> 0) replace the
##                      gravity / max fall speed; flip_jump keeps a normal ground jump and flips only in the
##                      air. fire_gravity_flip on fire: -1 keep, 0 off, 1 on (with this rule's numbers).
##   phys_run_speed / phys_gravity / phys_max_fall / phys_jump_velocity  Phase 4.3 (reference L14 §B) per-stage
##                      physics: absolute values that replace the P-S2 ones for this stage (0 = keep;
##                      jump velocity < 0 = up). fire_run_speed > 0 sets the run speed on fire (a floor button,
##                      L14 S3); fire_gravity / fire_max_fall likewise (0 = keep).
##   phys_auto_run      Phase 4.3 (reference L14 S1, docs/research/batch03_l14_measured.md §B): once L or R has been
##                      pressed in a life, Nib keeps running that way with no button held (Player.rule_auto_run).
##                      Off by default.
##   bump_run_scale     Batch 05 (024·5, owner 2026-12-21): after a bump of the head Nib steers at this share of his run speed until he
##                      lands, so one jump under a ceiling reaches the next floor and not the one after it (Player.rule_bump_run).
##                      1 = off, the default.
##   cell_hop           Batch 05 (reference L21, owner's decision 2026-12-20: Level 021 only): Jump climbs exactly one 48 pt
##                      cell straight up, or bumps when there is none (Player.cell_hop). With phys_run_speed 137 this is
##                      L21's measured movement. Off by default.
##   auto_jump          Batch 05 (reference L24, docs/research/batch05_l24_measured.md): Nib jumps by himself on a clock that ticks
##                      every auto_jump s (Player.auto_period; 0 = off, the default). Use with jump_mode DISABLED.
##   auto_rises         heights of that jump (pt): a life starts with the first; each trap of auto_step_with moves one on when it
##                      triggers (the buttons of L24 S2 / S3). Height 0 = no jump.
##   auto_stop_with     a trap that ends the jumping (height 0) when it triggers (S3's sixth button)
##   auto_grow_with / auto_grow   when that trap triggers, the height follows the curve [Vector2(seconds after it, height)]
##                      (straight lines between the points, the last height stays): S3's bounce that comes back
##   thrust             Batch 06 (reference L28, docs/research/batch06_l28_measured.md): Jump is a jet pack (Player.thrust_accel): held, it
##                      pushes Nib up at this many pt/s², up to thrust_rise pt/s; there is no jump. phys_gravity / phys_max_fall are the
##                      way down, thrust_glide the seconds he glides on in the air once Left / Right is let go. 0 = off, the default.
##   fire_slow          > 0: on fire Nib moves at this share of every speed until the life ends (L28 S4, the third button). 0 = off.
##   fire_thrust        Batch 06 (Level 030): on fire -1 keep, 1 the jet pack comes on with this rule's thrust* and phys_* numbers, 0 it goes off
##                      and he runs and jumps as always (phys_* of this rule, 0 = the P-S2 ones). -1 is the default.
##   beat_with          Batch 06 (reference L27, docs/research/batch06_l27_measured.md): a Beat whose ticks change the rule, on the
##                      ground and in the air, for a held button too (it does not have to be pressed again)
##   beat_reverse       every tick swaps Left and Right (S5); a life starts with them the right way round
##   beat_speeds        [run speed after every odd tick, after every even one] (S2); before the first tick the base rule holds
##   beat_stops         the same for the time he needs to stop once the button is let go (s): the long slide of the fast beat
##   beat_pull          Batch 10 (reference L39, docs/research/batch10_l39_measured.md): every odd tick turns gravity over, every even one
##                      turns it back: Nib is pulled up at beat_pull pt/s² (Player.pull_accel). 0 = off, the default. beat_pull_air = the
##                      share of his run speed in the air after a turn
##   phys_stop_time     Batch 13 (reference L43, docs/research/batch13_l43_measured.md): how long he glides on once Left / Right is let go (s, from a
##                      full run to standing, on the ground and in the air). 0 = off (P-S2: 0.09)
##   phys_rise          Batch 13 (reference L43 S5): he goes up instead of down, at this many pt/s² (Player.rise_accel). 0 = off, the default.
##                      phys_rise_max = his top speed up (pt/s, 0 = none); rise_holds: he stands until he lets go with Jump or walks over an edge
##   fire_rise          on fire -1 keep (the default), 1 he goes up from now on with this rule's phys_rise numbers, 0 he sinks again (with the
##                      phys_* of the base rule, or fire_gravity / fire_max_fall of this one). His speed is not touched by the turn
##   fire_stop_time     > 0: phys_stop_time from now on
## Every life starts from the base rule: reset() re-applies it.

enum FireReverse { KEEP, SET_NORMAL, SET_REVERSED, TOGGLE }
enum LineStyle { SOLID, DASHED, BEADS }

const LINE_DASH := 6.0      ## DASHED: colour segment length (ink gap LINE_GAP between segments)
const LINE_GAP := 3.0
const BEAD_STEP := 12.0     ## BEADS: one 6 × 6 bead every BEAD_STEP pt on a 2 pt ink string
const CAP_H := 5.0          ## end caps: 12 × 5 ink frame with a 10 × 3 colour bar

@export var reverse_x := false
@export var jump_mode: Player.JumpMode = Player.JumpMode.NORMAL
@export var jump_scale := 1.0
@export var move_mode: Player.JumpMode = Player.JumpMode.NORMAL
@export var toggle_on_landing := false
@export var toggle_triggers: Array[Rect2] = []
@export var toggle_require: TriggerZone.Require = TriggerZone.Require.ANY
@export var flip_velocity := false
@export var flip_lock_frames := 8
@export var remap_targets: Array[NodePath] = []
@export var trigger_rect := Rect2()
@export var fire_reverse: FireReverse = FireReverse.KEEP
@export var fire_jump_mode := -1
@export var fire_jump_scale := 0.0
@export var show_cue := true
@export var apply_base := true
@export var line_color := Color(0, 0, 0, 0)
@export var line_style: LineStyle = LineStyle.SOLID
@export var cue_after_deaths := -1
@export var lines_after_deaths := -1
@export var flight := false
@export var flap_velocity := -566.0
@export var flight_gravity := 2980.0
@export var flight_max_fall := 0.0
@export var flight_speed := 194.0
@export var flight_air_steer := false
@export_range(-1, 1) var flight_start_dir := 0
@export var flight_ground_start := false
## D16 (L12 phone check 2026-12-17), all off by default: flight_press_step ≥ 0 = a ground L / R press steps that
## many pt, then the run goes on (no move while held); flight_turn_* > 0 = the second flight regime from the first
## bumper turn of a life (Player.set_flight_extra).
@export var flight_press_step := -1.0
@export var flight_turn_gravity := 0.0
@export var flight_turn_flap := 0.0
@export var flight_turn_max_fall := 0.0
@export var flap_max := 0
@export var flap_cooldown := 0.0
@export var fire_flight := -1
@export var gravity_flip := false
@export var flip_gravity := 0.0
@export var flip_max_fall := 0.0
@export var flip_in_air := true
@export var flip_jump := false
## Batch 03 D12 (reference L13 replay §A): with flip_in_air off, a flip from a surface or at most this many
## physics frames after leaving one (Player.flip_grace_frames). −1 (default) = the coyote rule, as before.
@export var flip_grace_frames := -1
@export var fire_gravity_flip := -1
@export var phys_run_speed := 0.0
@export var phys_gravity := 0.0
@export var phys_max_fall := 0.0
@export var phys_jump_velocity := 0.0
@export var phys_auto_run := false
@export var bump_run_scale := 1.0
@export var cell_hop := false
@export var auto_jump := 0.0
@export var auto_rises: Array[float] = []
@export var auto_step_with: Array[NodePath] = []
@export var auto_stop_with: NodePath
@export var auto_grow_with: NodePath
@export var auto_grow: Array[Vector2] = []
@export var fire_run_speed := 0.0
@export var fire_run_scale := 0.0     ## Phase 4.4 (reference L16 S5): × the run speed Nib has now, on fire (0 = off).
@export var fire_gravity := 0.0
@export var fire_max_fall := 0.0
@export var thrust := 0.0
@export var thrust_rise := 300.0
@export var thrust_glide := 0.0
@export var fire_slow := 0.0
@export var fire_thrust := -1
@export var fire_shake := 0.0          ## Room shake (pt, 0.45 s) with the fire (L28 S4). 0 = none.
@export var beat_with: NodePath
@export var beat_reverse := false
@export var beat_speeds: Array[float] = []
@export var beat_stops: Array[float] = []
@export var beat_pull := 0.0
@export var beat_pull_air := 0.8
## Batch 11 (reference L41: Nib runs by himself, docs/research/batch11_l41_measured.md): Player.runner and its numbers. Off ("") by default.
@export var runner := &""                 ## What Jump does: "jump", "turn", "swap" (see Player.runner).
@export_range(-1, 1) var runner_start := 1
@export var runner_spot := false
@export var runner_ends := Vector2.ZERO
@export var runner_slab := Vector2.ZERO
@export var runner_hop := 0.0

## Batch 13 (reference L43: Nib hardly weighs anything). All off by default.
@export var phys_stop_time := 0.0
@export var phys_rise := 0.0
@export var phys_rise_max := 0.0
@export var rise_holds := true
@export_range(-1, 1) var fire_rise := -1
@export var fire_stop_time := 0.0

var toggle_count := 0
var remap_count := 0
var move_remap_count := 0    ## Batch 05: Left / Right presses routed to remap_targets (tests).
var auto_step := 0           ## Batch 05: how many auto_step_with traps have triggered this life.
var _grow_t := -1.0          ## Seconds since auto_grow_with triggered (−1 = not yet).
var cue: ControlCue
var _player_ref: Player
var _stage_ref: Stage


func _build() -> void:
	def_id = &"control_rule"
	if trigger_rect.size != Vector2.ZERO:
		_add_zone(trigger_rect)
	for i in toggle_triggers.size():
		var z := TriggerZone.new()
		z.name = "Toggle%d" % i
		z.rect = toggle_triggers[i]
		z.require = toggle_require
		add_child(z)
		z.player_entered.connect(func(_p: Player) -> void: toggle())
	_attach.call_deferred()     # the Stage creates its player after its children are ready


func _attach() -> void:
	var p := stage_player()
	if p == null or p == _player_ref:
		return
	_player_ref = p
	_stage_ref = stage_node()
	if _stage_ref and not _stage_ref.player_died.is_connected(_on_stage_death):
		_stage_ref.player_died.connect(_on_stage_death)
	if not p.landed.is_connected(_on_landed):
		p.landed.connect(_on_landed)
	if not p.jump_remapped.is_connected(_on_remapped):
		p.jump_remapped.connect(_on_remapped)
	if move_mode != Player.JumpMode.NORMAL and not p.move_remapped.is_connected(_on_move_remapped):
		p.move_remapped.connect(_on_move_remapped)
	if not p.controls_changed.is_connected(_publish):
		p.controls_changed.connect(_publish)
	if show_cue and apply_base and cue == null:
		cue = ControlCue.new()
		cue.name = "ControlCue"
		p.add_child(cue)
	_apply_base()


func _restore() -> void:
	toggle_count = 0
	auto_step = 0
	_grow_t = -1.0
	if _player_ref:
		_apply_base()


func _apply_base() -> void:
	if not apply_base:
		return
	_player_ref.set_controls(reverse_x, jump_mode, jump_scale)
	if move_mode != Player.JumpMode.NORMAL or _player_ref.move_mode != Player.JumpMode.NORMAL:
		_player_ref.set_move_mode(move_mode)
	if flight or _player_ref.flight:
		_set_flight(flight)
	if gravity_flip or _player_ref.gravity_flip:
		_set_gravity_flip(gravity_flip)
	_player_ref.set_physics_rule(phys_run_speed, phys_gravity, phys_max_fall, phys_jump_velocity)
	if not beat_stops.is_empty() or phys_stop_time > 0.0 or _player_ref.rule_stop_time > 0.0:
		_player_ref.set_stop_time(phys_stop_time)
	if phys_rise > 0.0 or _player_ref.rise_accel > 0.0:
		_player_ref.clear_pull()
		_player_ref.set_rise(phys_rise, phys_rise_max, rise_holds)
	if phys_auto_run or _player_ref.rule_auto_run:
		_player_ref.set_auto_run(phys_auto_run)
	_player_ref.rule_bump_run = bump_run_scale
	if runner != &"" or _player_ref.runner != &"":
		_player_ref.set_runner(runner, runner_start, runner_spot, runner_ends, runner_slab, runner_hop)
	if beat_pull > 0.0:
		_player_ref.clear_pull()
	if thrust > 0.0 or _player_ref.thrust_accel > 0.0:
		_player_ref.set_thrust(thrust, thrust_rise, thrust_glide)
	if _player_ref.rule_slow != 1.0:
		_player_ref.set_slow(1.0)
	if cell_hop or _player_ref.cell_hop:
		_player_ref.set_cell_hop(cell_hop)
	if auto_jump > 0.0 or _player_ref.auto_period > 0.0:
		_set_rise(auto_rises[0] if not auto_rises.is_empty() else 0.0)
	_publish()


func _set_rise(h: float) -> void:
	if _player_ref:
		_player_ref.set_auto_jump(auto_jump, h)


func _connect_chain() -> void:
	super()
	for np in auto_step_with:
		var src := get_node_or_null(np) as TrapBase
		if src and not src.triggered.is_connected(_on_auto_step):
			src.triggered.connect(_on_auto_step)
	var stop := get_node_or_null(auto_stop_with) as TrapBase if not auto_stop_with.is_empty() else null
	if stop and not stop.triggered.is_connected(_on_auto_stop):
		stop.triggered.connect(_on_auto_stop)
	var grow := get_node_or_null(auto_grow_with) as TrapBase if not auto_grow_with.is_empty() else null
	if grow and not grow.triggered.is_connected(_on_auto_grow):
		grow.triggered.connect(_on_auto_grow)
	var b := get_node_or_null(beat_with) as Beat if not beat_with.is_empty() else null
	if b and not b.tick.is_connected(_on_beat):
		b.tick.connect(_on_beat)


func _on_beat(_b: Beat, n: int) -> void:
	if not enabled or _player_ref == null:
		return
	if beat_reverse:
		toggle()
	var i := (n + 1) % 2          # 0 = odd tick
	if i < beat_speeds.size():
		var pr := _player_ref
		pr.set_physics_rule(beat_speeds[i], pr.rule_gravity, pr.rule_max_fall, pr.rule_jump_velocity)
	if i < beat_stops.size():
		_player_ref.set_stop_time(beat_stops[i])
	if beat_pull > 0.0 and _player_ref.is_active():
		_player_ref.set_pull(beat_pull if i == 0 else 0.0, beat_pull_air)


func _on_auto_step(_t: TrapBase) -> void:
	auto_step += 1
	_set_rise(auto_rises[mini(auto_step, auto_rises.size() - 1)])


func _on_auto_stop(_t: TrapBase) -> void:
	_set_rise(0.0)


func _on_auto_grow(_t: TrapBase) -> void:
	_grow_t = 0.0
	_set_rise(grow_height(0.0))


## The height of the auto_grow curve `t` s after its trigger.
func grow_height(t: float) -> float:
	for i in range(1, auto_grow.size()):
		if t <= auto_grow[i].x:
			return lerpf(auto_grow[i - 1].y, auto_grow[i].y, clampf(inverse_lerp(auto_grow[i - 1].x, auto_grow[i].x, t), 0.0, 1.0))
	return auto_grow[-1].y if not auto_grow.is_empty() else 0.0


func _physics_process(delta: float) -> void:
	if _grow_t >= 0.0:
		_grow_t += delta
		_set_rise(grow_height(_grow_t))


func _set_flight(on: bool) -> void:
	_player_ref.set_flight(on, flap_velocity, flight_gravity, flight_max_fall, flight_speed, flight_air_steer,
		flap_max, flap_cooldown, flight_start_dir, flight_ground_start)
	_player_ref.set_flight_extra(flight_press_step, flight_turn_gravity, flight_turn_flap, flight_turn_max_fall)


func _set_gravity_flip(on: bool) -> void:
	_player_ref.set_gravity_flip(on, flip_gravity, flip_max_fall, flip_in_air, flip_jump, flip_grace_frames)


func _publish() -> void:
	if _player_ref == null or not apply_base:
		return
	if cue:
		cue.set_state(_player_ref.reverse_x, _player_ref.jump_mode, _player_ref.jump_scale)
		cue.visible = cue.visible and cue_shown()
	if show_cue:
		Game.set_controls_reversed(_player_ref.reverse_x)


## Flight or gravity flip (base rule on, or switched on by a fire): the static reachability estimate has no
## flap or flip model.
func dynamic_reach() -> bool:
	return move_mode != Player.JumpMode.NORMAL or flight or fire_flight == 1 or gravity_flip or fire_gravity_flip == 1 or _changes_physics()


func _changes_physics() -> bool:
	return runner != &"" or phys_rise > 0.0 or fire_rise >= 0 or beat_pull > 0.0 or thrust > 0.0 or fire_thrust >= 0 or fire_slow > 0.0 or not beat_speeds.is_empty() or cell_hop or auto_jump > 0.0 or phys_auto_run or phys_run_speed > 0.0 or phys_gravity > 0.0 or phys_max_fall > 0.0 or phys_jump_velocity < 0.0 \
		or fire_run_speed > 0.0 or fire_run_scale > 0.0 or fire_gravity > 0.0 or fire_max_fall > 0.0


func toggle() -> void:
	if not enabled or _player_ref == null or not _player_ref.is_active():
		return
	toggle_count += 1
	_player_ref.set_controls(not _player_ref.reverse_x, _player_ref.jump_mode, _player_ref.jump_scale)
	if flip_velocity:
		_player_ref.push_x(-_player_ref.velocity.x, flip_lock_frames)


func _stage_deaths() -> int:
	return _stage_ref.deaths if _stage_ref else 0


## HINT-01: never by default (-1); N ≥ 0 = after N deaths in this stage visit.
func cue_shown() -> bool:
	return show_cue and cue_after_deaths >= 0 and _stage_deaths() >= cue_after_deaths


## HINT-01: same rule for the drawn trigger / toggle lines.
func lines_shown() -> bool:
	return line_color.a > 0.0 and lines_after_deaths >= 0 and _stage_deaths() >= lines_after_deaths


func _on_stage_death(_s: Stage, _cause: StringName) -> void:
	queue_redraw()
	_publish()


func _on_landed() -> void:
	if toggle_on_landing:
		toggle()


func _on_remapped() -> void:
	if not enabled:
		return
	remap_count += 1
	for np in remap_targets:
		var t := get_node_or_null(np)
		if t == null:
			continue
		if t.has_method("pulse"):
			t.pulse()
		elif t is TrapBase:
			(t as TrapBase).fire(null)


## Batch 05: a Left / Right press under move_mode REMAP goes to every target's pulse_move(dir).
func _on_move_remapped(dir: int) -> void:
	if not enabled:
		return
	move_remap_count += 1
	for np in remap_targets:
		var t := get_node_or_null(np)
		if t and t.has_method("pulse_move"):
			t.pulse_move(dir)


func _on_trigger(_player: Player) -> void:
	if _player_ref == null:
		return
	var rev := _player_ref.reverse_x
	match fire_reverse:
		FireReverse.SET_NORMAL: rev = false
		FireReverse.SET_REVERSED: rev = true
		FireReverse.TOGGLE: rev = not rev
	var mode: Player.JumpMode = _player_ref.jump_mode if fire_jump_mode < 0 else fire_jump_mode as Player.JumpMode
	var sc := _player_ref.jump_scale if fire_jump_scale <= 0.0 else fire_jump_scale
	_player_ref.set_controls(rev, mode, sc)
	if fire_flight >= 0:
		_set_flight(fire_flight == 1)
	if fire_gravity_flip >= 0:
		_set_gravity_flip(fire_gravity_flip == 1)
	if fire_thrust >= 0:
		_player_ref.set_thrust(thrust if fire_thrust == 1 else 0.0, thrust_rise, thrust_glide)
		_player_ref.set_physics_rule(phys_run_speed, phys_gravity, phys_max_fall, phys_jump_velocity)
	if fire_rise >= 0:
		_player_ref.set_rise(phys_rise if fire_rise == 1 else 0.0, phys_rise_max, rise_holds)
	if fire_stop_time > 0.0:
		_player_ref.set_stop_time(fire_stop_time)
	if fire_slow > 0.0:
		_player_ref.set_slow(fire_slow)
	if fire_shake > 0.0 and _stage_ref:
		_stage_ref.shake(fire_shake, 0.45)
	if fire_run_scale > 0.0:
		var pl := _player_ref
		var now := pl.rule_run_speed if pl.rule_run_speed > 0.0 else pl.tuning.run_speed
		pl.set_physics_rule(now * fire_run_scale, pl.rule_gravity, pl.rule_max_fall, pl.rule_jump_velocity)
	if fire_run_speed > 0.0 or fire_gravity > 0.0 or fire_max_fall > 0.0:
		var pr := _player_ref
		pr.set_physics_rule(fire_run_speed if fire_run_speed > 0.0 else pr.rule_run_speed,
			fire_gravity if fire_gravity > 0.0 else pr.rule_gravity,
			fire_max_fall if fire_max_fall > 0.0 else pr.rule_max_fall, pr.rule_jump_velocity)
	_set_state(State.AFTER)


func _exit_tree() -> void:
	if show_cue and apply_base:
		Game.set_controls_reversed(false)


func trigger_rects() -> Array[Rect2]:
	var out := super()
	for r in toggle_triggers:
		out.append(Rect2(r.position + position, r.size))
	return out


func _draw() -> void:
	super()
	if not lines_shown():
		return
	var rects: Array[Rect2] = toggle_triggers.duplicate()
	if trigger_rect.size != Vector2.ZERO:
		rects.append(trigger_rect)
	for r in rects:
		_draw_line(r)


## One rule line: soft halo, ink-edged pattern, ink-framed end caps. Integer pixel positions only.
func _draw_line(r: Rect2) -> void:
	var ink: Color = UiTheme.C.gp_hazard
	var x := floorf(r.position.x + r.size.x / 2.0)
	var y0 := r.position.y
	var y1 := r.end.y
	draw_rect(Rect2(x - 4, y0, 8, y1 - y0), Color(line_color, 0.28))
	match line_style:
		LineStyle.BEADS:
			draw_rect(Rect2(x - 1, y0, 2, y1 - y0), ink)
			var y := y0 + CAP_H + 3.0
			while y + 6.0 <= y1 - CAP_H - 2.0:
				draw_rect(Rect2(x - 3, y, 6, 6), ink)
				draw_rect(Rect2(x - 2, y + 1, 4, 4), line_color)
				y += BEAD_STEP
		LineStyle.DASHED:
			draw_rect(Rect2(x - 2, y0, 4, y1 - y0), ink)
			var y := y0 + CAP_H + 1.0
			while y < y1 - CAP_H - 1.0:
				draw_rect(Rect2(x - 1, y, 2, minf(LINE_DASH, y1 - CAP_H - 1.0 - y)), line_color)
				y += LINE_DASH + LINE_GAP
		_:
			draw_rect(Rect2(x - 2, y0, 4, y1 - y0), ink)
			draw_rect(Rect2(x - 1, y0 + 1, 2, y1 - y0 - 2), line_color)
	for cy in [y0, y1 - CAP_H]:
		draw_rect(Rect2(x - 6, cy, 12, CAP_H), ink)
		draw_rect(Rect2(x - 5, cy + 1, 10, CAP_H - 2), line_color)
