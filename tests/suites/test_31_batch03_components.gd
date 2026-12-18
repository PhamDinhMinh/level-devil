extends TestSuite
## Phase 4.3 batch 3 engine components (reference L11–L12), as fixtures: the saw blade built to the
## measured L11 behaviour (docs/research/batch03_l11_measured.md: kill circle, rideable top, base patrol
## that restarts from its spec point, regrow, step sequences — wait / grow / roll / fall / rush / swap /
## climb / shrink away / pop-up / hold —, jump-over at the leading edge, patrol-turn decision, chains,
## stage reset), the flight movement mode (ControlRule.flight: the measured L12 auto-run flapper,
## docs/research/batch03_l12_measured.md §A), turnaround bumpers as triggers, Stage.open_sides, and the gravity
## flip of reference L13 (docs/research/batch03_l13_measured.md §B: ControlRule.gravity_flip, Stage.kill_top_y,
## MovingBlock.follow_gravity + spiked, TriggerZone FLOOR / CEILING), the per-stage physics of reference L14
## (ControlRule phys_* / fire_run_speed, MovingBlock.solid) and the wrap-around room of reference L15
## (Stage.wrap_room, saw roll toward Nib / conveyor wrap_x).
## Real input where Nib is involved, P-S2 physics (baseline_physics), the shared reset contract, and
## global physics untouched. Every number here is a fixture value; the reference numbers are measured
## separately (docs/research), the components only take them as spec parameters.

const FLOOR: Array[Rect2] = [Rect2(0, 288, 1296, 96)]


func after_each() -> void:
	release_all()


func _stage(traps: Array, solids: Array[Rect2] = FLOOR, spawn := Vector2(63, 288)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 600.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	for tr in traps:
		s.add_child(tr)
	world.add_child(s)
	await frames(3)
	return s


func _saw(name: String, c: Vector2, r: float) -> SawBlade:
	var w := SawBlade.new()
	w.name = name
	w.center = c
	w.radius = r
	return w


func _free(s: Stage) -> void:
	release_all()
	s.queue_free()
	await frames(2)


## Records Nib's death causes in this stage (connect before the action).
func _watch(s: Stage) -> Array:
	var causes := []
	s.player_died.connect(func(_st: Stage, c: StringName) -> void: causes.append(String(c)))
	return causes


## The first death cause recorded by _watch (waits up to max_frames); "" = still alive.
func _death(causes: Array, max_frames := 300) -> String:
	await until(func() -> bool: return not causes.is_empty(), max_frames)
	return causes[0] if not causes.is_empty() else ""


## One jump press (just-pressed edge), held `hold` frames.
func _tap(hold := 2) -> void:
	for i in hold:
		press("jump")
		await frames(1)
	release("jump")
	await frames(1)


## Reset contract shared by every component (as suite 30): reset mid-effect kills every tween, then
## 120 fire / reset cycles keep tweens and nodes bounded.
func _contract(s: Stage, t: TrapBase, mid: float, label: String) -> void:
	s.restart()
	await frames(3)
	t.fire(null)
	await seconds(mid)
	s.reset_stage()
	eq(t.live_tween_count(), 0, "%s: reset kills every tween" % label)
	await seconds(0.5)
	var nodes0 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var max_tw := 0
	for i in 120:
		t.fire(null)
		await frames(2)
		max_tw = maxi(max_tw, t._tweens.size())
		s.reset_stage()
		await frames(1)
	await frames(3)
	var nodes1 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	check(max_tw <= 40, "%s: tracked tweens bounded" % label, max_tw)
	check(absi(nodes1 - nodes0) <= 2, "%s: node count flat over 120 cycles" % label, "%d → %d" % [nodes0, nodes1])


## ---- Saw: kill shape, rideable top ---------------------------------------------------------------

func _steps(a: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d in a:
		out.append(d)
	return out


func test_saw_kills_on_side_contact_walking_and_when_it_patrols_into_nib() -> void:
	var a := _saw("Idle", Vector2(300, 288), 20)      # a half disc: centre on the floor surface
	var s := await _stage([a])
	var died := _watch(s)
	await wait_grounded(s.player)
	check(not await run_to(s.player, 400), "walking into a resting saw stops Nib")
	eq(await _death(died, 30), "hazard", "the disc's side kills (cause hazard)")
	near(s.player.global_position.x, 300 - 18 - 9, 6.0, "killed at the disc's edge (kill circle − inset, not a box)")
	await _free(s)
	var b := _saw("Patrol", Vector2(600, 288), 25)
	b.patrol_a = Vector2(250, 288)
	b.patrol_b = Vector2(899, 288)
	b.patrol_dir = -1
	b.patrol_speed = 220.0
	b.jump_over = true
	var s2 := await _stage([b], FLOOR, Vector2(230, 288))
	var died2 := _watch(s2)
	await wait_grounded(s2.player)
	eq(await _death(died2, 240), "hazard", "a patrolling saw that reaches a standing Nib kills him")
	eq(b.jump_overs, 0, "meeting it on the ground is no jump-over (no stop)")
	await _free(s2)


func test_saw_rideable_top_carries_and_a_plain_top_kills() -> void:
	var w := _saw("Ride", Vector2(300, 200), 24)
	w.rideable = true
	w.ride_arc = 60.0
	w.steps = _steps([{"to": Vector2(480, 200), "speed": 120.0}])
	var s := await _stage([w], FLOOR, Vector2(300, 120))
	check(await wait_grounded(s.player), "Nib lands on the rideable top and lives")
	near(s.player.global_position.y, 176.0, 1.0, "standing on the cap (disc top = centre − radius)")
	near(SawDisc.cap_width(24, 60), 24.0, 0.01, "a 60° cap is one radius wide")
	w.fire(null)
	await seconds(1.0)
	check(s.player.is_active(), "carried, not killed")
	near(w.disc_center().x, 420, 4.0, "the saw moved 120 pt in 1 s")
	near(s.player.global_position.x, w.disc_center().x, 3.0, "Nib rode along with it")
	await seconds(1.0)
	near(w.disc_center().x, 480, 0.01, "it parks at its target")
	eq(w.state, TrapBase.State.AFTER, "sequence done")
	await _free(s)
	var x := _saw("Plain", Vector2(300, 200), 24)
	var s2 := await _stage([x], FLOOR, Vector2(300, 120))
	eq(await _death(_watch(s2), 120), "hazard", "without rideable, landing on the top kills")
	await _free(s2)


## ---- Saw: base patrol, regrow -----------------------------------------------------------------------

func test_saw_patrol_starts_at_its_spec_point_and_direction_every_life() -> void:
	var w := _saw("Patrol", Vector2(688, 100), 25)
	w.patrol_a = Vector2(375, 100)
	w.patrol_b = Vector2(899, 100)
	w.patrol_dir = 1
	w.patrol_speed = 220.0
	var p := _saw("Paused", Vector2(200, 40), 10)
	p.patrol_a = Vector2(200, 40)
	p.patrol_b = Vector2(300, 40)
	p.patrol_speed = 200.0
	p.patrol_pause = 0.2
	var s := await _stage([w, p])
	for k in 2:
		s.reset_stage()
		var xs: Array[float] = []
		var ps: Array[float] = []
		for i in 240:
			await frames(1)
			xs.append(w.disc_center().x)
			ps.append(p.disc_center().x)
		near(xs[0], 688 + 220.0 / 60.0, 0.5, "life %d: starts at its spec point, moving toward b" % k)
		near(xs[29] - xs[0], 220.0 * 29 / 60.0, 1.5, "life %d: patrol_speed 220 pt/s" % k)
		near(xs.max(), 899, 0.01, "life %d: turns exactly at b" % k)
		check(xs.min() >= 375.0 and xs[239] < 899.0, "life %d: then back toward a, never past an end" % k, [xs.min(), xs[239]])
		var first := ps.find(300.0)
		var run := 0
		while first >= 0 and first + run < ps.size() and is_equal_approx(ps[first + run], 300.0):
			run += 1
		near(run, 0.2 * 60 + 1, 2.0, "life %d: patrol_pause holds it at the turn" % k)
		eq(w.state, TrapBase.State.BEFORE, "patrolling is the rest state")
	await _free(s)


func test_saw_regrows_after_every_restart() -> void:
	var w := _saw("Regrow", Vector2(640, 100), 83)
	w.regrow_from = 23
	w.regrow_time = 1.0
	var s := await _stage([w])
	for k in 2:
		s.reset_stage()
		await frames(1)
		near(w.radius_now, 23 + 60.0 / 60.0, 1.5, "life %d: starts small" % k)
		await seconds(0.5)
		near(w.radius_now, 53, 2.0, "life %d: half-way after half the time" % k)
		await seconds(0.6)
		near(w.radius_now, 83, 0.01, "life %d: rest radius after regrow_time" % k)
		near(w.disc.hazard.circle.radius, 81, 0.01, "the kill circle follows")
	await _free(s)


## ---- Saw: step sequence ------------------------------------------------------------------------------

func test_saw_steps_stop_grow_roll_fall_into_the_pit_and_go() -> void:
	# L11 S1 shape: stop, 0.5 s, grow 25 → 50 in 0.4 s, roll right at 410 pt/s regardless, fall into the pit.
	var w := _saw("Big", Vector2(700, 288), 25)
	w.steps = _steps([{"wait": 0.5}, {"radius": 50.0, "time": 0.4}, {"wait": 0.1}, {"roll": 1, "speed": 410.0}])
	var starts: Array = []
	w.step_started.connect(func(_w: SawBlade, i: int) -> void: starts.append([i, Engine.get_physics_frames()]))
	var s := await _stage([w], [Rect2(0, 288, 1000, 96)] as Array[Rect2])
	s.player.input_enabled = false
	var f0 := Engine.get_physics_frames()
	w.fire(null)
	await seconds(0.45)
	near(w.radius_now, 25, 0.01, "waits 0.5 s before growing")
	await seconds(0.25)
	near(w.radius_now, 37.5, 2.0, "half grown 0.2 s into the growth")
	await seconds(0.25)
	near(w.radius_now, 50, 0.01, "grown")
	near(w.disc_center().x, 700, 0.01, "in place until the roll")
	await seconds(0.5)
	check(w.disc_center().x > 700 + 410 * 0.35 and w.disc_center().x < 700 + 410 * 0.55, "rolling right at 410 pt/s", w.disc_center().x)
	near(w.disc_center().y, 288, 0.01, "on the floor")
	await until(func() -> bool: return w.disc_center().x > 1010, 120)
	await frames(10)
	check(w.disc_center().y > 288.5, "past the floor's end it falls into the pit", w.disc_center().y)
	await until(func() -> bool: return w.removed, 240)
	check(w.removed and not w.disc.visible and not w.disc.hazard.active, "gone below despawn_y (hidden, harmless)")
	eq(w.state, TrapBase.State.AFTER, "sequence finished")
	eq(starts.map(func(e: Array) -> int: return e[0]), [0, 1, 2, 3], "step_started for every step, in order")
	near(starts[3][1] - f0, 60, 2.0, "the roll starts 1.0 s after the trigger")
	await _free(s)


func test_saw_rush_park_swap_climb_vanish_and_shrink_away() -> void:
	var rush := _saw("Rush", Vector2(430, 100), 24)
	rush.steps = _steps([{"wait": 1.0}, {"to": Vector2(925, 100), "speed": 637.0}])
	var swap := _saw("Swap", Vector2(183, 455), 37)
	swap.steps = _steps([{"to": Vector2(280, 190), "time": 0.1}])
	var climb := _saw("Climb", Vector2(760, 250), 37)
	climb.steps = _steps([{"to": Vector2(760, 100), "speed": 150.0, "hide": true}])
	var giant := _saw("Giant", Vector2(925, 200), 23)
	giant.steps = _steps([{"radius": 137.0, "time": 1.5}, {"wait": 0.3}, {"roll": -1, "speed": 390.0, "fall": false, "until_x": 500.0},
		{"roll": -1, "speed": 390.0, "fall": false, "radius": 0.0, "radius_time": 0.5}])
	var s := await _stage([rush, swap, climb, giant])
	s.player.input_enabled = false
	for t: SawBlade in [rush, swap, climb, giant]:
		t.fire(null)
	await seconds(0.1)
	await frames(1)
	near(swap.disc_center().x, 280, 0.01, "wall swap in 0.1 s")
	near(swap.disc_center().y, 190, 0.01, "to the other anchor")
	await seconds(1.0)
	near(rush.disc_center().x, 430 + 637 * 0.1, 12.0, "rush: 1.0 s wait, then 637 pt/s")
	await seconds(1.0)
	near(rush.disc_center().x, 925, 0.01, "then parks")
	check(rush.disc.visible and rush.disc.hazard.active, "a parked saw stays deadly")
	await until(func() -> bool: return climb.removed, 120)
	near(climb.disc_center().y, 100, 0.01, "climbs to its target at 150 pt/s (1 s)")
	check(not climb.disc.visible, "then vanishes into the wall")
	near(giant.radius_now, 137, 0.01, "giant grown in 1.5 s")
	await until(func() -> bool: return giant.removed, 180)
	check(giant.removed and giant.radius_now <= 0.5, "rolls left while shrinking to nothing, then gone")
	check(giant.disc_center().x < 500 - 390 * 0.4, "it kept rolling while it shrank", giant.disc_center().x)
	await _free(s)


## ---- Saw: pop-up, triggers ---------------------------------------------------------------------

func _look(n: Node) -> Array:
	var out := []
	for c in [n] + n.find_children("*", "", true, false):
		if c is CanvasItem:
			out.append([str(n.get_path_to(c)), (c as CanvasItem).is_visible_in_tree(), (c as CanvasItem).modulate,
				((c as Node2D).global_position if c is Node2D else Vector2.ZERO)])
		if c is Hazard:
			out.append([str(n.get_path_to(c)), (c as Hazard).active])
		if c is CollisionShape2D:
			out.append([str(n.get_path_to(c)), (c as CollisionShape2D).disabled])
	return out


func test_saw_popup_is_invisible_then_rises_in_70_ms_and_stays() -> void:
	var w := _saw("Pop", Vector2(1000, 288), 25)
	w.start_hidden = true
	w.rideable = true
	w.trigger_delay = 0.3
	w.steps = _steps([{"rise": 0.07}])
	var s := await _stage([w])
	s.player.input_enabled = false
	await frames(2)
	var d := w.disc
	check(not d.is_visible_in_tree() and not d.hazard.active and d.top.get_child(0).disabled, "waits fully hidden, harmless, not standable")
	eq(w.floor_only_rects().size(), 0, "a hidden saw offers no floor to the validators")
	var look0 := _look(w)
	w.fire(null)
	await seconds(0.15)
	check(_look(w) == look0, "VTC: half-way through its delay nothing shows or changes")
	await until(func() -> bool: return d.visible, 30)
	check(d.hazard.active and d.position.y > 288.0, "appears below its place, deadly", d.position.y)
	eq(d.z_index, 0, "drawn behind the terrain while it rises")
	var n := await until(func() -> bool: return is_equal_approx(d.position.y, 288.0), 30)
	check(n >= 0 and n <= 5, "risen within 70 ms (+1 frame)", n)
	await frames(1)
	eq(d.z_index, 1, "in front once out")
	await seconds(1.3)
	near(d.position.y, 288, 0.01, "it stays put")
	eq(w.state, TrapBase.State.AFTER, "done")
	s.reset_stage()
	await frames(2)
	check(not d.is_visible_in_tree() and not d.hazard.active, "reset hides it again")
	await _free(s)


func test_saw_jump_over_fires_when_its_leading_edge_reaches_airborne_nib() -> void:
	# L11 S1: the saw moves left toward Nib; Nib jumps; it stops when its leading edge reaches his centre x.
	var w := _saw("Jump", Vector2(800, 288), 25)
	w.patrol_a = Vector2(375, 288)
	w.patrol_b = Vector2(899, 288)
	w.patrol_dir = -1
	w.patrol_speed = 220.0
	w.jump_over = true
	w.jump_over_dir = -1
	w.steps = _steps([{"wait": 0.5}, {"radius": 50.0, "time": 0.4}])
	var s := await _stage([w], FLOOR, Vector2(196, 288))
	await wait_grounded(s.player)
	var p := s.player
	await until(func() -> bool:
		hold_dir(1)
		return w.disc_center().x - 25 - p.global_position.x <= 75.0, 300)
	var at := []
	w.triggered.connect(func(_t: TrapBase) -> void: at.append([p.global_position.x, w.disc_center().x, p.is_on_floor()]))
	press("jump")
	await until(func() -> bool: return not at.is_empty() or not p.is_active(), 60)
	release("jump")
	check(not at.is_empty(), "the saw fired while Nib was over it")
	if at.is_empty():
		await _free(s)
		return
	check(not at[0][2], "Nib was airborne")
	near(at[0][1] - 25, at[0][0], 8.0, "on the frame its leading edge reached Nib's centre x")
	var x0 := w.disc_center().x
	await seconds(0.3)
	near(w.disc_center().x, x0, 0.01, "it stopped right there")
	eq(w.jump_overs, 1, "one jump-over")
	hold_dir(0)
	await _free(s)
	# the same jump with jump_over_dir +1 (only while moving right): no fire, it keeps patrolling
	var v := _saw("Right", Vector2(800, 288), 25)
	v.patrol_a = Vector2(375, 288)
	v.patrol_b = Vector2(899, 288)
	v.patrol_dir = -1
	v.patrol_speed = 220.0
	v.jump_over = true
	v.jump_over_dir = 1
	var s2 := await _stage([v], FLOOR, Vector2(196, 288))
	await wait_grounded(s2.player)
	await until(func() -> bool:
		hold_dir(1)
		return v.disc_center().x - 25 - s2.player.global_position.x <= 75.0, 300)
	press("jump")
	await frames(20)
	release("jump")
	eq(v.state, TrapBase.State.BEFORE, "jump_over_dir +1: a left-moving saw does not fire")
	check(v.patrolling, "and keeps patrolling")
	hold_dir(0)
	await _free(s2)


func test_saw_turn_decision_runs_its_steps_or_keeps_patrolling() -> void:
	var mk := func() -> SawBlade:
		var w := _saw("Turn", Vector2(447, 100), 24)
		w.patrol_a = Vector2(427, 100)
		w.patrol_b = Vector2(565, 100)
		w.patrol_dir = 1
		w.patrol_speed = 210.0
		w.turn_end = -1
		w.turn_x = 455.0
		w.turn_side = 1
		w.steps = _steps([{"wait": 1.0}, {"to": Vector2(925, 100), "speed": 637.0}])
		return w
	var a: SawBlade = mk.call()
	var s := await _stage([a])
	await seconds(3.0)
	check(a.turn_checks >= 2, "it turned at end a several times", a.turn_checks)
	eq(a.state, TrapBase.State.BEFORE, "Nib short of turn_x (x 63): it keeps patrolling")
	await run_to(s.player, 600)
	hold_dir(0)
	await until(func() -> bool: return a.state != TrapBase.State.BEFORE, 120)
	eq(a.state, TrapBase.State.TRIGGERED, "Nib beyond turn_x when it turns at a: it fires")
	near(a.disc_center().x, 427, 0.01, "it stays at the turn")
	await seconds(0.9)
	near(a.disc_center().x, 427, 0.01, "for its 1.0 s wait")
	await seconds(1.0)
	near(a.disc_center().x, 925, 0.01, "then rushes and parks")
	s.restart()
	await frames(2)
	check(a.patrolling and a.state == TrapBase.State.BEFORE, "restart: patrolling again")
	near(a.disc_center().x, 447 + 210.0 / 60.0 * 2, 1.0, "from its spec point")
	await _free(s)


func test_saw_chains_first_move_delay_and_another_saws_step() -> void:
	var fi := FirstInput.new()
	fi.name = "First"
	var a := _saw("A", Vector2(1240, 216), 50)
	a.behind_terrain = true
	a.fire_with = NodePath("../First")
	a.chain_delay = 0.35
	a.steps = _steps([{"to": Vector2(1000, 216), "speed": 165.0}, {"to": Vector2(1240, 216), "speed": 188.0}])
	var b := _saw("B", Vector2(1240, 100), 30)
	b.start_hidden = true
	b.fire_with = NodePath("../A")
	b.fire_signal = &"step_started"
	b.fire_count = 2
	b.steps = _steps([{"to": Vector2(900, 100), "speed": 280.0}])
	var s := await _stage([fi, a, b])
	await wait_grounded(s.player)
	await seconds(0.5)
	eq(a.state, TrapBase.State.BEFORE, "no input: the saw waits")
	press("move_right")
	await frames(2)
	release("move_right")
	var n := await until(func() -> bool: return a.state != TrapBase.State.BEFORE, 60)
	near(n, 0.35 * 60 - 2, 2.0, "it starts 0.35 s after Nib first moves")
	await seconds(1.0)
	eq(b.state, TrapBase.State.BEFORE, "B waits for A's second step")
	near(a.disc_center().x, 1240 - 165, 4.0, "A flies out at 165 pt/s")
	await until(func() -> bool: return b.state != TrapBase.State.BEFORE, 240)
	near(a.disc_center().x, 1000, 4.0, "A bounced at its turn point")
	check(b.disc.visible, "B fired with A's return leg (step 2)")
	await seconds(0.5)
	check(a.disc_center().x > 1000 + 188 * 0.4, "A flies back at 188 pt/s", a.disc_center().x)
	await _free(s)


## ---- Saw: reset ----------------------------------------------------------------------------------

func test_saw_stage_reset_restores_everything() -> void:
	var w := _saw("All", Vector2(688, 288), 25)
	w.patrol_a = Vector2(375, 288)
	w.patrol_b = Vector2(899, 288)
	w.patrol_speed = 220.0
	w.regrow_from = 10.0
	w.regrow_time = 0.5
	w.steps = _steps([{"radius": 60.0, "time": 0.2}, {"roll": -1, "speed": 500.0}])
	w.trigger_rect = Rect2(300, 200, 24, 88)
	var p := _saw("Pop", Vector2(1100, 288), 25)
	p.start_hidden = true
	p.fire_with = NodePath("../All")
	p.steps = _steps([{"rise": 0.07}])
	var s := await _stage([w, p])
	var died := _watch(s)
	await wait_grounded(s.player)
	var look_p := _look(p)
	await run_to(s.player, 330)
	hold_dir(0)
	eq(w.state, TrapBase.State.TRIGGERED, "the x line fired it")
	eq(await _death(died, 300), "hazard", "the grown saw rolls over Nib")
	await until(func() -> bool: return s.player.is_active(), 240)
	eq(w.state, TrapBase.State.BEFORE, "after the death: BEFORE again")
	check(w.patrolling and w.step_index == -1 and not w.removed, "patrolling again, no step running")
	check(w.radius_now < 25.0, "regrowing from regrow_from", w.radius_now)
	check(absf(w.disc_center().x - 688) < 220.0 * 0.5, "back on its patrol from the spec point", w.disc_center().x)
	check(_look(p) == look_p, "the chained pop-up is hidden again exactly as at rest")
	await _contract(s, w, 0.4, "saw_blade")
	await _contract(s, p, 0.03, "saw_blade popup")
	await _free(s)


## ---- Flight -------------------------------------------------------------------------------------

## Feet y per frame for a full jump with `presses` extra jump presses in the air at the given frames.
func _jump_trace(s: Stage, n: int, air_presses: Array = []) -> Array[float]:
	var ys: Array[float] = []
	press("jump")
	for i in n:
		if i == 2:
			release("jump")
		if i in air_presses:
			press("jump")
		elif i - 2 in air_presses:
			release("jump")
		await frames(1)
		ys.append(s.player.global_position.y)
	release("jump")
	return ys


func _flight(on := true) -> ControlRule:
	var c := ControlRule.new()
	c.name = "Flight"
	c.flight = on
	c.flap_velocity = -566.0
	c.flight_gravity = 2980.0
	c.flight_speed = 194.0
	return c


func test_flight_is_off_by_default_and_jump_physics_are_unchanged() -> void:
	var s := await _stage([])
	await wait_grounded(s.player)
	check(not s.player.flight, "no rule: flight off")
	var base := await _jump_trace(s, 40, [12, 16, 20])
	var t := s.player.tuning
	near(288.0 - base.min(), t.apex_height(), 1.5, "P-S2 apex (v²/2g) as before")
	eq(s.player.flap_count, 0, "presses in the air do nothing without the rule")
	eq(s.player.flight_dir, 0, "no auto-run")
	await _free(s)
	var c := _flight(false)
	c.reverse_x = false
	var s2 := await _stage([c])
	await wait_grounded(s2.player)
	var same := await _jump_trace(s2, 40, [12, 16, 20])
	eq(same, base, "a stage with a rule but flight off: frame-identical jump")
	await _free(s2)
	var s3 := await _stage([_flight(true)])
	await wait_grounded(s3.player)
	s3.player.set_flight(false)
	var off := await _jump_trace(s3, 40, [12, 16, 20])
	eq(off, base, "flight switched off: frame-identical jump")
	await _free(s3)
	eq((load("res://player/player_tuning_ps2.tres") as PlayerTuning).jump_velocity, -558.1, "P-S2 tuning untouched")
	eq((load("res://player/player_tuning.tres") as PlayerTuning).jump_velocity, -420.0, "default tuning untouched")


func test_flight_auto_run_flapper_matches_the_measured_model() -> void:
	var c := _flight()
	c.flight_max_fall = 515.0
	var s := await _stage([c], [Rect2(0, 288, 1296, 96)] as Array[Rect2], Vector2(200, 288))
	var p := s.player
	await wait_grounded(p)
	check(p.flight, "the rule turns flight on")
	hold_dir(1)
	await seconds(0.3)
	near(p.velocity.x, p.tuning.run_speed, 0.5, "before the first flap Nib walks normally")
	hold_dir(0)
	await frames(10)
	near(p.velocity.x, 0.0, 0.5, "and stops when released")
	eq(p.flight_dir, 0, "no run yet")
	press("jump")
	await frames(2)
	release("jump")
	eq(p.flight_dir, 1, "the first jump press starts the auto-run (facing right)")
	near(p.velocity.x, 194.0, 0.01, "at flight_speed")
	var flap := -566.0 + 2980.0 / 60.0
	await until(func() -> bool: return p.velocity.y > 200.0, 60)
	var vys: Array[float] = []
	press("jump")
	for i in 22:                        # holding gives nothing more
		await frames(1)
		vys.append(p.velocity.y)
	release("jump")
	eq(p.flap_count, 1, "one flap per press, holding adds nothing")
	check(vys.slice(0, 3).any(func(v: float) -> bool: return absf(v - flap) < 1.0), "from a fast fall the press SETS vy = flap_velocity (then gravity 2980)", vys.slice(0, 3))
	await until(func() -> bool: return p.velocity.y > 0.0 and not p.is_on_floor(), 60)
	vys.clear()
	press("jump")
	for i in 3:
		await frames(1)
		vys.append(p.velocity.y)
	release("jump")
	check(vys.any(func(v: float) -> bool: return absf(v - flap) < 1.0), "the same from a slow fall (sets, does not add)", vys)
	hold_dir(-1)
	await frames(3)
	check(not p.is_on_floor(), "still in the air")
	near(p.velocity.x, 194.0, 0.01, "L in the air does not steer (flight_air_steer off)")
	hold_dir(0)
	var presses := [0]
	var count_jump := func() -> void: presses[0] += 1
	p.jumped.connect(count_jump)
	var f0 := p.flap_count
	for i in 10:
		await _tap()
		await frames(5)
	p.jumped.disconnect(count_jump)
	eq(p.flap_count - f0 + presses[0], 10, "every press flaps (or jumps from the floor): unlimited, no cooldown")
	check(p.flap_count - f0 >= 8, "most of them in the air", p.flap_count - f0)
	await until(func() -> bool: return p.velocity.y >= 515.0 or p.is_on_floor(), 120)
	await until(func() -> bool: return p.is_on_floor(), 120)
	near(p.velocity.x, 194.0, 0.01, "the run keeps going on the ground")
	hold_dir(-1)
	await frames(2)
	eq(p.flight_dir, -1, "on the ground L / R steer the run")
	hold_dir(0)
	s.restart()
	await frames(2)
	eq(p.flight_dir, 0, "restart: no run")
	await _free(s)
	# fall cap and air steer as parameters
	var c2 := _flight()
	c2.flight_max_fall = 515.0
	c2.flight_air_steer = true
	c2.flight_start_dir = -1
	var s2 := await _stage([c2], [Rect2(0, 600, 1296, 40)] as Array[Rect2], Vector2(600, 100))
	var p2 := s2.player
	await seconds(0.6)
	near(p2.velocity.y, 515.0, 0.01, "flight_max_fall caps the fall")
	await _tap()
	eq(p2.flight_dir, -1, "flight_start_dir forces the first direction")
	hold_dir(1)
	await frames(2)
	eq(p2.flight_dir, 1, "flight_air_steer: R turns the run in the air")
	hold_dir(0)
	await _free(s2)


func test_flight_max_flaps_cooldown_and_reset() -> void:
	var c := _flight()
	c.flight_speed = 0.0
	c.flight_gravity = 600.0              # long airtimes for the timing checks
	c.flap_max = 2
	var s := await _stage([c], [Rect2(0, 288, 1296, 96), Rect2(0, -40, 1296, 20)] as Array[Rect2])
	var p := s.player
	await wait_grounded(p)
	await _tap()
	await frames(6)
	for i in 3:
		await _tap()
		await frames(4)
	eq(p.flaps_used, 2, "flap_max 2: the third press in the air does nothing")
	await wait_grounded(p)
	await frames(1)
	eq(p.flaps_used, 0, "a landing gives the flaps back")
	c.flap_max = 0
	c.flap_cooldown = 0.5
	s.restart()
	await wait_grounded(p)
	eq(p.flap_cooldown, 0.5, "restart re-applies the rule's numbers")
	await _tap()
	await frames(4)
	await _tap()
	eq(p.flap_count, 1, "first flap")
	await seconds(0.15)
	await _tap()
	eq(p.flap_count, 1, "a press inside the cooldown is ignored")
	await seconds(0.4)
	await _tap()
	eq(p.flap_count, 2, "after the cooldown it flaps again")
	var off := ControlRule.new()
	off.name = "Off"
	off.apply_base = false
	off.fire_flight = 0
	s.add_child(off)
	await frames(3)
	await wait_grounded(p)
	off.fire(null)
	check(not p.flight, "fire_flight 0 turns it off")
	s.reset_stage()
	await frames(2)
	check(p.flight, "the stage reset re-applies the base rule (flight on)")
	await _free(s)


## ---- Bumpers, open sides -------------------------------------------------------------------------

func _bumper(n: String, r: Rect2) -> Bumper:
	var b := Bumper.new()
	b.name = n
	b.rect = r
	return b


## Starts the flight auto-run with one jump press and waits for the landing.
func _start_run(p: Player) -> void:
	await wait_grounded(p)
	await _tap()
	await wait_grounded(p)


func test_bumpers_turn_the_run_and_their_turns_are_triggers() -> void:
	var stub := Rect2(600, 240, 24, 48)
	var wall := Rect2(100, 240, 24, 48)
	var right := _bumper("Right", stub)
	var left := _bumper("Left", wall)
	left.margin = 15.0
	var first := MovingBlock.new()
	first.name = "OnFirst"
	first.block_rect = Rect2(900, 100, 48, 24)
	first.steps = [{"to": Vector2(0, -48), "time": 0.1}] as Array[Dictionary]
	first.fire_with = NodePath("../Right")
	var second := MovingBlock.new()
	second.name = "OnSecond"
	second.block_rect = Rect2(1000, 100, 48, 24)
	second.steps = [{"to": Vector2(0, -48), "time": 0.1}] as Array[Dictionary]
	second.fire_with = NodePath("../Right")
	second.fire_signal = &"bumped"
	second.fire_count = 2
	var solids: Array[Rect2] = [Rect2(0, 288, 1296, 96), stub, wall]
	var s := await _stage([_flight(), right, left, first, second], solids, Vector2(300, 288))
	var p := s.player
	await _start_run(p)
	var xs := []
	right.bumped.connect(func(_b: Bumper, n: int) -> void: xs.append(["R", n, p.global_position.x]))
	left.bumped.connect(func(_b: Bumper, n: int) -> void: xs.append(["L", n, p.global_position.x]))
	await until(func() -> bool: return xs.size() >= 3, 600)
	eq(xs.map(func(e: Array) -> String: return e[0]), ["R", "L", "R"], "turned at the stub, the wall stub, the stub again")
	near(xs[0][2], 600 - 12 - 9, 4.0, "turns ≈ margin (9) before the stub face")
	near(xs[1][2], 124 + 12 + 15, 4.0, "left: its own margin (15)")
	eq(p.turnarounds, 3, "three turnarounds")
	check(p.is_active(), "never touched the faces")
	check(first.state != TrapBase.State.BEFORE, "the first turn fires the chained block (triggered)")
	check(second.state != TrapBase.State.BEFORE, "fire_signal bumped + fire_count 2: the second turn of Right fires the other")
	s.restart()
	await frames(2)
	eq(right.turns, 0, "restart: turns reset")
	await _free(s)


func test_retracted_stubs_and_plain_pillars_do_not_turn_nib() -> void:
	var stub := MovingBlock.new()
	stub.name = "Stub"
	stub.block_rect = Rect2(600, 240, 24, 48)
	stub.start_hidden = true                  # retracted: no collision, not drawn
	stub.steps = [{"to": Vector2.ZERO, "time": 0.01}] as Array[Dictionary]
	var b := _bumper("OnStub", Rect2(600, 240, 24, 48))
	b.attach_to = NodePath("../Stub")
	var pillar := Rect2(900, 0, 48, 288)
	var s := await _stage([_flight(), stub, b], [Rect2(0, 288, 1296, 96), pillar] as Array[Rect2], Vector2(300, 288))
	var p := s.player
	await _start_run(p)
	await until(func() -> bool: return p.global_position.x > 700, 240)
	eq(b.turns, 0, "a retracted stub does not turn Nib")
	check(p.global_position.x > 700, "he runs on through its place")
	await seconds(2.0)
	near(p.global_position.x, 900 - 12, 1.0, "a plain pillar just blocks")
	eq(p.flight_dir, 1, "and does not turn him")
	s.restart()
	await frames(2)
	stub.fire(null)
	await frames(3)
	await _start_run(p)
	await until(func() -> bool: return b.turns > 0, 240)
	eq(b.turns, 1, "the extended stub (block shown) turns him")
	await _free(s)


func test_open_sides_kill_when_nib_leaves_the_room_sideways() -> void:
	var s := Stage.new()
	s.spawn_point = Vector2(100, 288)
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Rect2(8, 0, 1280, 720)
	s.open_sides = true
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 288, 1296, 96)] as Array[Rect2]
	s.add_child(t)
	world.add_child(s)
	await frames(3)
	var died := _watch(s)
	await wait_grounded(s.player)
	hold_dir(-1)
	eq(await _death(died, 120), "fall", "open sides: leaving through the left edge kills")
	hold_dir(0)
	await _free(s)
	var s2 := await _stage([])
	await wait_grounded(s2.player)
	hold_dir(-1)
	await seconds(0.8)
	hold_dir(0)
	check(s2.player.is_active() and s2.player.global_position.x >= 11.0, "default: the side wall holds Nib", s2.player.global_position.x)
	await _free(s2)


## ---- Restart, door, patrol start, contact bumper (Phase 4.3 engine fixes) ---------------------------

func test_restart_mid_motion_puts_blocks_home_before_nib_moves() -> void:
	var b := MovingBlock.new()
	b.name = "Slider"
	b.block_rect = Rect2(500, 240, 48, 48)
	b.crush = false
	b.steps = [{"to": Vector2(-300, 0), "time": 1.5}] as Array[Dictionary]   # passes over the spawn (x 308–332)
	var s := await _stage([b], FLOOR, Vector2(320, 288))
	var p := s.player
	await wait_grounded(p)
	await run_to(p, 700)
	hold_dir(0)
	b.fire(null)
	await until(func() -> bool: return b.offset.x <= -190.0, 120)
	check(b.current_rect().intersects(Rect2(308, 252, 24, 36)), "mid-motion the block covers the spawn", b.current_rect())
	s.restart()
	var xs: Array[float] = []
	for i in 6:
		await frames(1)
		xs.append(p.global_position.x)
	var srv: Transform2D = PhysicsServer2D.body_get_state(b.body.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM)
	near(srv.origin.x, 0.0, 0.01, "the physics server has the block home at once")
	check(xs.all(func(x: float) -> bool: return absf(x - 320.0) < 0.01), "Nib stays on the spawn (no stale box pushes him)", xs)
	check(p.is_active() and p.is_on_floor(), "standing, alive")
	await _free(s)


func test_restart_during_a_hazard_death_does_not_kill_again() -> void:
	var w := _saw("Wall", Vector2(400, 288), 24)
	var h := Hazard.new()
	h.name = "Moved"
	h.rect = Rect2(-12, -24, 24, 24)
	h.position = Vector2(900, 288)
	var s := await _stage([w, h], FLOOR, Vector2(200, 288))
	var died := _watch(s)
	await wait_grounded(s.player)
	await run_to(s.player, 500)
	hold_dir(0)
	eq(await _death(died, 60), "hazard", "Nib dies on the saw")
	s.restart()          # inside the death sequence: the hurtbox still lists the saw
	await frames(10)
	eq(died.size(), 1, "the restart does not kill him again on the spawn")
	check(s.player.is_active() and absf(s.player.global_position.x - 200.0) < 0.01, "alive at the spawn")
	s.restart()
	h.position = Vector2(200, 288)       # a hazard that really is on the spawn still kills at once
	await frames(3)
	eq(died.size(), 2, "a real overlap right after the restart still kills")
	await _free(s)


func test_exit_door_enter_airborne_option() -> void:
	for airborne in [false, true]:
		var d := ExitDoor.new()
		d.name = "Exit"
		d.position = Vector2(500, 240)             # 48 pt above the floor: reached only in the air
		d.enter_airborne = airborne
		var s := await _stage([d], FLOOR, Vector2(500, 288))
		var cleared := [false]
		s.cleared.connect(func(_s: Stage) -> void: cleared[0] = true)
		await wait_grounded(s.player)
		await frames(10)
		check(not cleared[0], "airborne %s: standing under the door does not enter" % airborne)
		press("jump")
		await frames(40)
		release("jump")
		await frames(30)
		eq(cleared[0], airborne, "airborne %s: a jump through the door enters only with enter_airborne" % airborne)
		await _free(s)
	var d2 := ExitDoor.new()
	d2.name = "Exit"
	d2.position = Vector2(400, 288)
	d2.enter_airborne = true
	var s2 := await _stage([d2], FLOOR, Vector2(200, 288))
	var done := [false]
	s2.cleared.connect(func(_s: Stage) -> void: done[0] = true)
	await wait_grounded(s2.player)
	await run_to(s2.player, 450, 120)
	hold_dir(0)
	await until(func() -> bool: return done[0], 60)
	check(done[0], "enter_airborne still enters on foot")
	await _free(s2)
	var m := MovingExit.new()
	check(not ExitDoor.new().enter_airborne, "ExitDoor default: grounded only")
	eq(m.apply_params({"door_enter_airborne": true, "anchors": [Vector2(1, 2)] as Array[Vector2], "triggers": [] as Array[Rect2]}).size(), 0, "moving_exit param applies")
	var s3 := await _stage([m])
	check(m.door.enter_airborne, "MovingExit passes door_enter_airborne to its door")
	await _free(s3)


func test_saw_start_on_control_waits_for_nib_every_life() -> void:
	var on := _saw("OnControl", Vector2(700, 100), 20)
	on.patrol_a = Vector2(600, 100)
	on.patrol_b = Vector2(1000, 100)
	on.patrol_speed = 200.0
	on.start_on_control = true
	on.regrow_from = 5.0
	var off := _saw("FromReset", Vector2(700, 160), 20)
	off.patrol_a = Vector2(600, 160)
	off.patrol_b = Vector2(1000, 160)
	off.patrol_speed = 200.0
	var s := await _stage([on, off])
	var p := s.player
	check(on.disc_center().x > 700.0, "first life: Nib has control from the start, the patrol runs", on.disc_center().x)
	var lives: Array[float] = []
	for k in 2:
		p.die(&"test")
		await until(func() -> bool: return not p.is_active(), 10)
		await until(func() -> bool: return on.step_index == -1 and on.disc_center().x == 700.0, 60)
		var off_at := [0.0]
		await until(func() -> bool:
			off_at[0] = off.disc_center().x
			return p.is_active() and p.input_enabled, 120)
		near(on.disc_center().x, 700.0, 0.01, "life %d: held at its start through the respawn" % k)
		near(on.radius_now, 5.0, 0.01, "life %d: the regrow waits too" % k)
		check(off_at[0] > 720.0, "life %d: default: the patrol already ran during the respawn" % k, off_at[0])
		await frames(30)
		lives.append(on.disc_center().x)
	near(lives[0], lives[1], 0.01, "the same phase after control in every life")
	check(lives[0] > 780.0, "then it patrols", lives[0])
	s.restart()
	p.input_enabled = false
	await frames(10)
	near(on.disc_center().x, 700.0, 0.01, "input off (a transition): still waiting")
	p.input_enabled = true
	await frames(10)
	check(on.disc_center().x > 700.0, "input back: it starts")
	await _free(s)


func test_bumper_margin_zero_turns_on_contact() -> void:
	var stub := Rect2(600, 240, 24, 48)
	var b := _bumper("Contact", stub)
	b.margin = 0.0
	var nine := _bumper("Nine", Rect2(200, 240, 24, 48))
	var s := await _stage([_flight(), b, nine], [Rect2(0, 288, 1296, 96), stub, Rect2(200, 240, 24, 48)] as Array[Rect2],
		Vector2(400, 288))
	var p := s.player
	var xs := []
	b.bumped.connect(func(_b: Bumper, _n: int) -> void: xs.append(p.global_position.x))
	nine.bumped.connect(func(_b: Bumper, _n: int) -> void: xs.append(p.global_position.x))
	await _start_run(p)
	await until(func() -> bool: return xs.size() >= 2, 600)
	eq(b.turns, 1, "margin 0: the face turns Nib on contact")
	near(xs[0], 600 - 12, 0.6, "turned touching the face")
	near(xs[1], 224 + 12 + 9, 4.0, "a nonzero margin (9) is unchanged")
	await _free(s)


## ---- Catalogue and generator --------------------------------------------------------------------

func test_catalog_and_params_for_the_new_components() -> void:
	check(TrapCatalog.has(&"saw_blade"), "catalogue has saw_blade")
	var w := SawBlade.new()
	eq(TrapCatalog.id_of(w), &"saw_blade", "id_of before _ready")
	var errs := w.apply_params({"patrol_a": Vector2(1, 2), "radius": 30, "patrol_dir": -1, "turn_end": 1,
		"steps": [{"wait": 0.5}] as Array[Dictionary], "hold_triggers": [Rect2(0, 0, 4, 4)] as Array[Rect2], "ride_arc": 90.0})
	eq(errs.size(), 0, "spec params apply (%s)" % [errs])
	eq(w.patrol_dir, -1, "int params as the generator writes them")
	check(w.apply_params({"nope": 1}).size() == 1, "unknown params are reported")
	w.free()
	var c := ControlRule.new()
	eq(c.apply_params({"flight": true, "flap_velocity": -494, "flight_gravity": 2350, "flight_max_fall": 560,
		"flight_speed": 194, "flight_air_steer": true, "flight_start_dir": -1, "flap_max": 3, "fire_flight": 1}).size(), 0,
		"flight params apply")
	c.free()
	check(TrapCatalog.has(&"bumper"), "catalogue has bumper")
	var b := Bumper.new()
	eq(TrapCatalog.id_of(b), &"bumper", "bumper id_of before _ready")
	eq(b.apply_params({"rect": Rect2(1, 2, 3, 4), "margin": 15, "side": 1, "attach_to": NodePath("../X")}).size(), 0, "bumper params apply")
	check(not b.can_hurt(), "a bumper never hurts")
	b.free()


## ---- Gravity flip (reference L13, batch03_l13_measured.md §B) -------------------------------------

## Floor top 288, ceiling underside 144 (a 144 pt corridor, as the reference S5 corridors).
const CORRIDOR: Array[Rect2] = [Rect2(0, 288, 1296, 96), Rect2(0, 96, 1296, 48)]


func _flip_rule(on := true) -> ControlRule:
	var c := ControlRule.new()
	c.name = "Flip"
	c.gravity_flip = on
	c.flip_gravity = 3900.0
	c.flip_max_fall = 746.0
	c.flip_in_air = true
	c.show_cue = false
	return c


func test_gravity_flip_rule_flips_on_each_press_and_every_life_starts_upright() -> void:
	var s := await _stage([], CORRIDOR)
	await wait_grounded(s.player)
	await _tap()
	await frames(20)
	eq(s.player.grav_sign, 1, "no rule: a press never flips")
	await _free(s)
	var s2 := await _stage([_flip_rule()], CORRIDOR)
	var p := s2.player
	await wait_grounded(p)
	check(p.gravity_flip and p.grav_sign == 1, "the rule turns the mode on, gravity starts down")
	await _tap()
	eq(p.grav_sign, -1, "a press flips the gravity")
	await until(func() -> bool: return p.on_ceiling(), 60)
	check(p.on_ceiling(), "Nib falls up and stands on the underside", p.global_position)
	near(p.global_position.y, 144.0, 1.0, "flipped, the origin is the top of the body, on the underside")
	check(p.is_on_floor() and p.is_flipped(), "on_floor = standing on the underside while flipped")
	hold_dir(1)
	await seconds(0.25)
	hold_dir(0)
	check(p.on_ceiling() and p.global_position.x > 100.0, "he walks upside down", p.global_position)
	await _tap()
	await until(func() -> bool: return p.is_on_floor() and not p.is_flipped(), 60)
	near(p.global_position.y, 288.0, 1.0, "the next press flips him back onto the floor")
	eq(p.flip_count, 2, "two presses, two flips")
	await _tap()
	await frames(8)
	s2.restart()
	await until(func() -> bool: return p.is_active(), 120)
	eq(p.grav_sign, 1, "a restart puts gravity back down")
	check(p.gravity_flip, "and the rule is still on")
	await _free(s2)


func test_gravity_flip_motion_matches_the_measured_accel_and_cap() -> void:
	var s := await _stage([_flip_rule()], [Rect2(0, 600, 1296, 96)] as Array[Rect2], Vector2(63, 600))
	var p := s.player
	await wait_grounded(p)
	press("jump")
	await frames(1)
	release("jump")
	var vys: Array[float] = []
	for i in 20:
		await frames(1)
		vys.append(p.velocity.y)
	near(vys[5] - vys[4], -3900.0 / 60.0, 1.0, "accel 3 900 pt/s² up")
	near(vys[19], -746.0, 0.5, "cap 746 pt/s")
	check(not p.is_on_floor(), "in the air")
	await _free(s)


func test_gravity_flip_in_the_air_and_at_an_inner_corner() -> void:
	# A floor with a pillar: Nib pressed into the pillar face, flipped, must rise along it (no wall-as-floor stick).
	var solids: Array[Rect2] = [Rect2(0, 288, 1296, 96), Rect2(0, 0, 1296, 48), Rect2(300, 192, 48, 96)]
	var s := await _stage([_flip_rule()], solids, Vector2(200, 288))
	var p := s.player
	await wait_grounded(p)
	hold_dir(1)
	await until(func() -> bool: return p.global_position.x >= 287.0, 60)
	await frames(4)
	await _tap()
	await frames(14)
	check(not p.is_on_floor(), "flipped beside a wall: the wall is not a floor", p.get_floor_normal())
	check(p.global_position.y < 200.0, "he rises along the face", p.global_position)
	await until(func() -> bool: return p.on_ceiling(), 60)
	check(p.on_ceiling() and p.global_position.x > 300.0, "over the pillar, up to the ceiling", p.global_position)
	hold_dir(0)
	await _free(s)
	# Walking off a ledge and flipping in the air (measured S1 26.84 s).
	var s2 := await _stage([_flip_rule()], [Rect2(0, 288, 200, 96), Rect2(0, 0, 1296, 48)] as Array[Rect2])
	var p2 := s2.player
	await wait_grounded(p2)
	hold_dir(1)
	await until(func() -> bool: return not p2.is_on_floor(), 120)
	await frames(3)
	await _tap()
	await until(func() -> bool: return p2.on_ceiling(), 90)
	check(p2.on_ceiling(), "a flip in the air carries him up to the ceiling", p2.global_position)
	hold_dir(0)
	await _free(s2)


func test_kill_top_y_kills_a_flip_under_the_open_sky() -> void:
	var s := Stage.new()
	s.spawn_point = Vector2(100, 288)
	s.kill_y = 800.0
	s.kill_top_y = -60.0
	s.baseline_physics = true
	var t := RectTerrain.new()
	t.solids = [Rect2(0, 288, 1296, 96)] as Array[Rect2]
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	s.add_child(_flip_rule())
	world.add_child(s)
	await frames(3)
	var died := _watch(s)
	await wait_grounded(s.player)
	await _tap()
	eq(await _death(died, 120), "fall", "open top: a flip with no ceiling leaves the room (death)")
	eq(s.player.grav_sign if s.player.is_active() else 1, 1, "and the next life is upright")
	await _free(s)


func test_follow_gravity_block_moves_with_each_flip_and_its_teeth_kill() -> void:
	var b := MovingBlock.new()
	b.name = "FlipBlock"
	b.block_rect = Rect2(600, 144, 48, 48)
	b.stone = false
	b.follow_gravity = true
	b.gravity_speed = 900.0
	b.rest_top = Rect2(600, 144, 48, 48)
	b.rest_bottom = Rect2(600, 900, 48, 48)
	b.spiked = true
	var solids: Array[Rect2] = [Rect2(0, 288, 560, 96), Rect2(688, 288, 608, 96), Rect2(0, 96, 1296, 48)]
	var s := await _stage([_flip_rule(), b], solids)
	var p := s.player
	await wait_grounded(p)
	near(b.offset.y, 756.0, 0.5, "a life starts with normal gravity: the block is at its bottom rest")
	eq(b.state, TrapBase.State.BEFORE, "not triggered before the first flip")
	eq(b.live_tween_count(), 0, "no motion at a life start")
	await _tap()
	check(b.state != TrapBase.State.BEFORE, "the first flip triggers it")
	await seconds(0.2)
	var y0 := b.offset.y
	await seconds(0.3)
	near(y0 - b.offset.y, 900.0 * 0.3, 8.0, "it rises at 900 pt/s after a flip up")
	await until(func() -> bool: return is_zero_approx(b.offset.y), 60)
	near(b.offset.y, 0.0, 0.5, "and docks at rest_top")
	await _tap()
	await seconds(0.2)
	check(b.offset.y > 150.0, "a flip down sends it down at once", b.offset.y)
	check(b.teeth_hazard != null and b.teeth_hazard.get_child_count() == 16, "spiked: 2 teeth × 4 art rows × 2 faces")
	await _free(s)
	# The teeth kill (crush off, so only the teeth can): flipped under an open sky, Nib rises slower (746 pt/s)
	# than the block coming up his lane (900 pt/s): its top teeth catch him.
	var b2 := MovingBlock.new()
	b2.name = "FlipBlock"
	b2.block_rect = Rect2(40, 0, 48, 48)
	b2.crush = false
	b2.follow_gravity = true
	b2.rest_top = Rect2(40, -400, 48, 48)
	b2.rest_bottom = Rect2(40, 400, 48, 48)
	b2.spiked = true
	var s2 := await _stage([_flip_rule(), b2], [Rect2(0, 288, 1296, 96)] as Array[Rect2])
	var died := _watch(s2)
	await wait_grounded(s2.player)
	await _tap()
	eq(await _death(died, 120), "hazard", "its teeth kill")
	await _free(s2)


func test_zone_require_floor_and_ceiling() -> void:
	var zf := TriggerZone.new()
	zf.name = "OnFloor"
	zf.rect = Rect2(0, 96, 1296, 288)
	zf.require = TriggerZone.Require.FLOOR
	zf.one_shot = false
	var zc := TriggerZone.new()
	zc.name = "OnCeiling"
	zc.rect = Rect2(0, 96, 1296, 288)
	zc.require = TriggerZone.Require.CEILING
	zc.one_shot = false
	var s := await _stage([_flip_rule()], CORRIDOR)
	s.add_child(zf)
	s.add_child(zc)
	var p := s.player
	await wait_grounded(p)
	check(zf.conditions_met(p) and not zc.conditions_met(p), "standing on the floor: FLOOR, not CEILING")
	await _tap()
	await frames(2)
	check(not zf.conditions_met(p) and not zc.conditions_met(p), "in the air: neither")
	await until(func() -> bool: return p.on_ceiling(), 60)
	check(zc.conditions_met(p) and not zf.conditions_met(p), "on the underside: CEILING, not FLOOR")
	await _free(s)


func test_catalog_params_for_the_gravity_flip() -> void:
	var c := ControlRule.new()
	eq(c.apply_params({"gravity_flip": true, "flip_gravity": 3900, "flip_max_fall": 746, "flip_in_air": true,
		"flip_jump": false, "fire_gravity_flip": 0}).size(), 0, "gravity flip params apply")
	check(c.dynamic_reach(), "a flip stage has no static reach model")
	c.free()
	var b := MovingBlock.new()
	eq(b.apply_params({"follow_gravity": true, "gravity_speed": 900, "rest_top": Rect2(0, 0, 48, 48),
		"rest_bottom": Rect2(0, 900, 48, 48), "spiked": true}).size(), 0, "follow_gravity params apply")
	b.free()
	var s := Stage.new()
	check(s.kill_top_y == -INF, "kill_top_y off by default")
	s.free()


## ---- D12 (reference L13 replay, docs/research/batch03_l13_replay.md): flip grace, sideways gravity, lethal
## block sides, a door that rises in a straight line -------------------------------------------------------

func _grace_rule() -> ControlRule:
	var c := _flip_rule()
	c.flip_in_air = false
	c.flip_grace_frames = 5
	return c


func test_flip_grace_allows_a_late_press_just_off_a_ledge_and_never_in_flight() -> void:
	var ledge: Array[Rect2] = [Rect2(0, 288, 200, 96), Rect2(0, 0, 1296, 48)]
	var s := await _stage([_grace_rule()], ledge)
	var p := s.player
	await wait_grounded(p)
	eq(p.flip_grace_frames, 5, "the rule sets the grace")
	hold_dir(1)
	await until(func() -> bool: return not p.is_on_floor(), 120)
	await frames(2)
	await _tap()
	check(p.is_flipped(), "a press 3–4 f after leaving the ledge flips (inside the 5 f grace)")
	hold_dir(0)
	await until(func() -> bool: return p.on_ceiling(), 90)
	await _free(s)
	var s2 := await _stage([_grace_rule()], ledge)
	var died := _watch(s2)
	var p2 := s2.player
	await wait_grounded(p2)
	hold_dir(1)
	await until(func() -> bool: return not p2.is_on_floor(), 120)
	hold_dir(0)
	await frames(10)
	await _tap()
	check(not p2.is_flipped() and p2.flip_count == 0, "a press 11 f after leaving is refused (replay: 0.18 s refused)")
	eq(await _death(died, 120), "fall", "and he falls out of the bottom")
	await _free(s2)
	var s3 := await _stage([_grace_rule()], CORRIDOR)
	var p3 := s3.player
	await wait_grounded(p3)
	await _tap()
	await frames(6)
	await _tap()
	eq(p3.flip_count, 1, "no second flip in flight")
	await until(func() -> bool: return p3.on_ceiling(), 60)
	await _tap()
	eq(p3.flip_count, 2, "a press on the underside flips back")
	await _free(s3)
	var c := ControlRule.new()
	eq(c.flip_grace_frames, -1, "default: the coyote rule, as before")
	c.free()


func test_side_gravity_under_a_block_turns_nib_sideways() -> void:
	var b := MovingBlock.new()
	b.name = "I4"
	b.block_rect = Rect2(0, 96, 240, 48)
	b.stone = false
	b.side_gravity_dir = 1
	var s := await _stage([_grace_rule(), b], FLOOR, Vector2(100, 288))
	var p := s.player
	await wait_grounded(p)
	eq(b.side_turn_dir(p), 0, "standing on the floor: no side turn")
	await _tap()
	await until(func() -> bool: return p.on_ceiling(), 60)
	eq(b.side_turn_dir(p), 1, "on the block's underside: the press turns right")
	var y0 := p.global_position.y
	await _tap()
	eq(p.side_dir, 1, "Jump under the block turns gravity sideways")
	await frames(10)
	check(p.global_position.x > 130.0 and absf(p.velocity.x) > 300.0, "he falls right, speeding up",
		[p.global_position, p.velocity])
	near(p.global_position.y, y0, 0.5, "at a fixed height")
	hold_dir(-1)
	await frames(3)
	check(p.velocity.x > 0.0, "L / R do nothing")
	hold_dir(0)
	await frames(30)
	near(p.velocity.x, 746.0, 0.5, "capped at the flip cap")
	s.restart()
	await until(func() -> bool: return p.is_active(), 120)
	eq(p.side_dir, 0, "a restart turns the side gravity off")
	near(p.sprite.rotation, 0.0, 0.001, "and the sprite upright")
	await _free(s)
	var m := MovingBlock.new()
	eq(m.side_gravity_dir, 0, "off by default")
	m.free()


func test_spiked_sides_make_every_face_of_the_block_lethal() -> void:
	var b := MovingBlock.new()
	b.name = "Toothed"
	b.block_rect = Rect2(400, 240, 48, 48)
	b.crush = false
	b.spiked = true
	b.spiked_sides = true
	var s := await _stage([b])
	var died := _watch(s)
	eq(b.teeth_hazard.get_child_count(), 32, "2 teeth × 4 rows on each of the 4 faces")
	await wait_grounded(s.player)
	hold_dir(1)
	eq(await _death(died, 180), "hazard", "walking into its side kills")
	hold_dir(0)
	await _free(s)
	var plain := MovingBlock.new()
	plain.name = "Plain"
	plain.block_rect = Rect2(400, 240, 48, 48)
	plain.spiked = true
	var s2 := await _stage([plain])
	eq(plain.teeth_hazard.get_child_count(), 16, "spiked_sides off: top and bottom only, as before")
	await _free(s2)


func test_spiked_silhouette_draws_one_ink_block_whose_sides_kill_on_contact() -> void:
	var b := MovingBlock.new()
	b.name = "Silhouette"
	b.block_rect = Rect2(400, 240, 48, 48)
	b.crush = false
	b.spiked = true
	b.spiked_sides = true
	b.spiked_silhouette = true
	var s := await _stage([b])
	var died := _watch(s)
	eq(b.teeth_hazard.get_child_count(), 26, "3 teeth × 4 rows on the top and the bottom + 2 side strips")
	check(not b._vis.visible, "no stone face: the silhouette draws the body")
	var tip := MovingBlock.silhouette_tooth_rects(3)
	eq(tip.size(), 12, "3 teeth × 4 stepped rows")
	near(tip[3].size.x, 16.0, 0.01, "a tooth's base row is 16 pt wide")
	await wait_grounded(s.player)
	hold_dir(1)
	eq(await _death(died, 180), "hazard", "walking into its plain side kills (contact)")
	hold_dir(0)
	await _free(s)
	var c := MovingBlock.new()
	check(not c.spiked_silhouette, "off by default")
	eq(c.apply_params({"spiked_silhouette": true}).size(), 0, "spiked_silhouette applies")
	c.free()


func test_moving_exit_hop_linear_rises_at_a_constant_speed() -> void:
	var d := MovingExit.new()
	d.name = "Door"
	d.anchors = [Vector2(600, 288), Vector2(600, 88)] as Array[Vector2]
	d.triggers = [] as Array[Rect2]
	d.hop_arcs = [0.0] as Array[float]
	d.hop_times = [1.0] as Array[float]
	d.hop_open = [true] as Array[bool]
	d.hop_linear = true
	var s := await _stage([d])
	d.fire(null)
	await seconds(0.25)
	near(d.door.position.y, 238.0, 6.0, "a quarter of the way after a quarter of the time")
	await seconds(0.25)
	near(d.door.position.y, 188.0, 6.0, "half way at half time")
	check(d.door.enabled, "hop_open: it can be entered while it moves")
	await _free(s)
	var e := MovingExit.new()
	check(not e.hop_linear, "off by default")
	e.free()


func test_catalog_params_for_d12_options() -> void:
	var c := ControlRule.new()
	eq(c.apply_params({"flip_grace_frames": 5}).size(), 0, "flip_grace_frames applies")
	c.free()
	var b := MovingBlock.new()
	eq(b.apply_params({"spiked_sides": true, "side_gravity_dir": 1}).size(), 0, "spiked_sides / side_gravity_dir apply")
	b.free()
	var d := MovingExit.new()
	eq(d.apply_params({"hop_linear": true}).size(), 0, "hop_linear applies")
	d.free()


## ---- Per-stage physics (reference L14 §B) and the wrap room (reference L15 §B) -------------------

func test_physics_rule_sets_stage_physics_and_a_button_changes_the_run() -> void:
	var c := ControlRule.new()
	c.name = "Phys"
	c.show_cue = false
	c.phys_gravity = 400.0
	c.phys_max_fall = 150.0
	c.phys_run_speed = 243.0
	var btn := ControlRule.new()
	btn.name = "Button"
	btn.apply_base = false
	btn.show_cue = false
	btn.trigger_rect = Rect2(400, 240, 48, 48)
	btn.fire_run_speed = 500.0
	var s := await _stage([c, btn])
	var p := s.player
	await wait_grounded(p)
	await _tap()
	var vys: Array[float] = []
	for i in 6:
		await frames(1)
		vys.append(p.velocity.y)
	near(vys[3] - vys[2], 400.0 / 60.0, 0.5, "phys_gravity replaces the P-S2 gravity")
	await wait_grounded(p)
	hold_dir(1)
	await frames(10)
	near(absf(p.velocity.x), 243.0, 0.5, "phys_run_speed")
	await until(func() -> bool: return p.global_position.x > 460.0, 120)
	await frames(3)
	near(absf(p.velocity.x), 500.0, 0.5, "the button (a zone) sets the run to 500")
	hold_dir(0)
	s.restart()
	await until(func() -> bool: return p.is_active(), 120)
	near(p.rule_run_speed, 243.0, 0.01, "a new life starts from the base rule")
	eq((load("res://player/player_tuning_ps2.tres") as PlayerTuning).gravity, 2596.0, "P-S2 tuning untouched")
	await _free(s)
	# a slow constant fall (L14 S4): huge gravity, low cap
	var c2 := ControlRule.new()
	c2.name = "Phys"
	c2.show_cue = false
	c2.phys_gravity = 20000.0
	c2.phys_max_fall = 54.0
	var s2 := await _stage([c2], [Rect2(0, 288, 200, 96)] as Array[Rect2])
	await wait_grounded(s2.player)
	hold_dir(1)
	await until(func() -> bool: return not s2.player.is_on_floor(), 120)
	await frames(4)
	near(s2.player.velocity.y, 54.0, 0.5, "falls at a constant 54 pt/s")
	hold_dir(0)
	await _free(s2)


## Reference L14 S1 auto-run (owner playtest 2026-12-17): after the first L / R press Nib runs on with no button.
func test_physics_rule_auto_run_keeps_the_last_direction_with_no_button() -> void:
	var c := ControlRule.new()
	c.name = "Phys"
	c.show_cue = false
	check(not c.phys_auto_run, "off by default")
	c.phys_auto_run = true
	var s := await _stage([c])
	var p := s.player
	await wait_grounded(p)
	await frames(20)
	near(p.velocity.x, 0.0, 0.01, "a life starts standing")
	hold_dir(1)
	await frames(3)
	hold_dir(0)
	await frames(30)
	near(p.velocity.x, p.tuning.run_speed, 0.5, "runs on right at the full speed with no button")
	hold_dir(-1)
	await frames(3)
	hold_dir(0)
	await frames(30)
	near(p.velocity.x, -p.tuning.run_speed, 0.5, "only the other button turns him")
	s.restart()
	await until(func() -> bool: return p.is_active(), 120)
	await frames(20)
	near(p.velocity.x, 0.0, 0.01, "a new life starts standing again")
	await _free(s)


func test_non_solid_block_is_drawn_but_never_holds_nib() -> void:
	var b := MovingBlock.new()
	b.name = "PlateD"
	b.block_rect = Rect2(48, 200, 144, 24)
	b.stone = false
	b.solid = false
	var s := await _stage([b], [Rect2(0, 288, 1296, 96)] as Array[Rect2], Vector2(100, 150))
	await wait_grounded(s.player)
	near(s.player.global_position.y, 288.0, 1.0, "Nib falls through the plate onto the floor")
	check(b.body.visible, "the plate is drawn")
	eq(b.solid_rects().size(), 0, "no solid for the static checks")
	await _free(s)


func _wrap_stage(solids: Array[Rect2], spawn: Vector2) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 800.0
	s.baseline_physics = true
	s.view_rect = Rect2(8, 0, 1280, 720)
	s.wrap_room = true
	var t := RectTerrain.new()
	t.solids = solids
	s.add_child(t)
	world.add_child(s)
	await frames(3)
	return s


func test_wrap_room_sides_and_bottom_bring_nib_back_in() -> void:
	var s := await _wrap_stage([Rect2(0, 288, 1296, 96)] as Array[Rect2], Vector2(1200, 288))
	var p := s.player
	await wait_grounded(p)
	hold_dir(1)
	await until(func() -> bool: return p.wrap_count > 0, 120)
	await frames(2)
	check(p.is_active() and p.global_position.x < 100.0, "out through the right side, in at the left", p.global_position)
	hold_dir(0)
	await _free(s)
	var died := []
	var s2 := await _wrap_stage([Rect2(0, 288, 300, 96)] as Array[Rect2], Vector2(250, 288))
	s2.player_died.connect(func(_st: Stage, c: StringName) -> void: died.append(c))
	var p2 := s2.player
	await wait_grounded(p2)
	hold_dir(1)
	await until(func() -> bool: return not p2.is_on_floor(), 60)
	hold_dir(0)
	await until(func() -> bool: return p2.wrap_count > 0, 180)
	var vy := p2.velocity.y
	await frames(1)
	check(p2.global_position.y < 100.0, "out through the bottom, in at the top", p2.global_position)
	check(p2.velocity.y >= vy - 1.0, "the fall speed is kept")
	await seconds(2.0)
	check(died.is_empty() and p2.is_active(), "an endless fall is not a death")
	await _free(s2)


func test_saw_rolls_toward_nib_and_a_conveyor_wraps() -> void:
	var w := _saw("Roller", Vector2(600, 288), 20.0)
	w.steps = _steps([{"roll": 0, "speed": 215.0, "fall": false}])
	var s := await _stage([w])
	await wait_grounded(s.player)
	w.fire(null)
	await seconds(0.5)
	check(w.pos.x < 600.0 - 90.0, "Nib on the left: it rolls left", w.pos)
	await _free(s)
	var w2 := _saw("Roller", Vector2(600, 288), 20.0)
	w2.steps = _steps([{"roll": 0, "speed": 215.0, "fall": false}])
	var s2 := await _stage([w2], FLOOR, Vector2(900, 288))
	await wait_grounded(s2.player)
	w2.fire(null)
	await seconds(0.5)
	check(w2.pos.x > 600.0 + 90.0, "Nib on the right: it rolls right", w2.pos)
	await _free(s2)
	var belt := _saw("Belt", Vector2(1200, 300), 47.0)
	belt.steps = _steps([{"roll": 1, "speed": 123.0, "fall": false, "wrap_x": [-50.0, 1300.0]}])
	var s3 := await _stage([belt])
	belt.fire(null)
	await seconds(1.5)
	check(belt.pos.x < 300.0 and not belt.removed, "past the right end it comes back in at the left", belt.pos)
	check(belt.state != TrapBase.State.AFTER, "a conveyor never ends")
	await _free(s3)


func test_catalog_params_for_physics_and_wrap() -> void:
	var c := ControlRule.new()
	eq(c.apply_params({"phys_run_speed": 594, "phys_gravity": 4800, "phys_max_fall": 900, "phys_jump_velocity": -300,
		"fire_run_speed": 500, "fire_gravity": 400, "fire_max_fall": 150}).size(), 0, "physics params apply")
	check(c.dynamic_reach(), "a physics stage has no static reach model")
	c.free()
	var b := MovingBlock.new()
	eq(b.apply_params({"solid": false}).size(), 0, "solid applies")
	b.free()
	var s := Stage.new()
	check(not s.wrap_room, "wrap_room off by default")
	s.free()


func test_hidden_saw_rise_is_never_live_at_full_height_on_its_first_frame() -> void:
	# Found by the 015·4 draft: a hidden saw whose first step is a rise killed for one frame at its full height.
	var w := _saw("Pop", Vector2(200, 270), 24.0)
	w.start_hidden = true
	w.behind_terrain = true
	w.steps = _steps([{"rise": 1.0}])
	var s := await _stage([w], FLOOR, Vector2(200, 288))
	var died := _watch(s)
	await wait_grounded(s.player)
	w.fire(null)
	await frames(4)
	check(died.is_empty() and s.player.is_active(), "no kill while the disc is still below its place")
	check(w.disc.live, "live from the frame after the step starts")
	eq(await _death(died, 120), "hazard", "the risen saw kills")
	await _free(s)


## ---- Flight ground start (reference L12 012-1 / 012-9, batch03_unknowns_l11_l12.md) ----------------

func test_flight_ground_start_off_by_default_keeps_the_free_pre_flap_walk() -> void:
	var c := _flight()
	check(not c.flight_ground_start, "ControlRule.flight_ground_start off by default")
	var s := await _stage([c], FLOOR, Vector2(300, 288))
	var p := s.player
	await wait_grounded(p)
	check(not p.flight_ground_start, "Player: off")
	hold_dir(-1)
	await frames(20)
	hold_dir(0)
	await frames(30)
	eq(p.flight_dir, 0, "off: a ground L walk does not start the run")
	check(p.global_position.x < 290.0, "he walked left (normal walk)")
	var x := p.global_position.x
	await frames(20)
	near(p.global_position.x, x, 0.5, "off: the release stops him")
	await _free(s)


func test_flight_ground_start_first_press_starts_the_run_and_a_release_never_stops_it() -> void:
	var c := _flight()
	c.flight_ground_start = true
	var wall := Rect2(100, 0, 24, 288)
	var s := await _stage([c], [Rect2(0, 288, 1296, 96), wall] as Array[Rect2], Vector2(300, 288))
	var p := s.player
	await wait_grounded(p)
	await frames(30)
	eq(p.flight_dir, 0, "no input: he stands (no run yet)")
	near(p.global_position.x, 300.0, 0.5, "standing still before any input")
	# A short L tap (3 frames): a few pt left, then the run goes RIGHT (the start direction, not the pressed one).
	hold_dir(-1)
	await frames(3)
	eq(p.flight_dir, 1, "the first ground L press starts the run in the start direction (facing right)")
	check(p.global_position.x < 300.0, "while L is held he moves left")
	hold_dir(0)
	await frames(30)
	eq(p.flight_dir, 1, "the release does not stop or turn the run")
	near(p.velocity.x, 194.0, 0.5, "he runs right at flight_speed after the release")
	eq(p.flap_count, 0, "no flap needed")
	# A long L hold on the ground: he walks left at flight_speed into the wall; no stop / turn rule.
	hold_dir(-1)
	await frames(2)
	near(p.velocity.x, -194.0, 0.5, "held L: that way at flight_speed")
	await frames(120)
	near(p.global_position.x, 124.0 + 12.0, 1.0, "the wall just blocks him")
	eq(p.flight_dir, 1, "a ground hold never turns the run")
	hold_dir(0)
	await frames(20)
	check(p.global_position.x > 150.0 and p.velocity.x > 0.0, "released at the wall: runs right again")
	# A life starts with no run again.
	s.restart()
	await wait_grounded(p)
	await frames(10)
	eq(p.flight_dir, 0, "restart: no run until the first press")
	hold_dir(1)
	await frames(2)
	hold_dir(0)
	await frames(10)
	eq(p.flight_dir, 1, "an R press starts it too")
	near(p.velocity.x, 194.0, 0.5, "and it goes on after the release")
	await _free(s)


func test_flight_ground_start_uses_the_forced_start_direction() -> void:
	var c := _flight()
	c.flight_ground_start = true
	c.flight_start_dir = -1
	var s := await _stage([c], FLOOR, Vector2(600, 288))
	var p := s.player
	await wait_grounded(p)
	hold_dir(1)
	await frames(6)
	eq(p.flight_dir, -1, "an R press starts the run in flight_start_dir (left)")
	check(p.global_position.x > 600.0, "while R is held he moves right")
	hold_dir(0)
	await frames(10)
	near(p.velocity.x, -194.0, 0.5, "released: the run goes left")
	eq(ControlRule.new().apply_params({"flight_ground_start": true}).size(), 0, "flight_ground_start applies as a param")
	await _free(s)


## Owner playtest 2026-12-17 (012·1): a HELD L (thumb down before Nib lands at the spawn or the respawn, and kept
## down) must give the D16 step left, then the run in the start direction, never a run to the left. The first
## frame after a (re)spawn is airborne, so a pre-run walk there used to turn Nib left and start the run left.
func test_flight_held_press_from_the_spawn_steps_then_runs_the_start_direction() -> void:
	var c := _flight()
	c.flight_ground_start = true
	c.flight_press_step = 9.0
	c.flight_start_dir = 1                # as every L12 stage that runs right
	var wall := Rect2(0, 0, 24, 288)
	hold_dir(-1)                          # held before the stage exists
	var s := await _stage([c], [Rect2(0, 288, 1296, 96), wall] as Array[Rect2], Vector2(300, 288))
	var p := s.player
	var min_x := p.global_position.x
	for i in 60:
		await frames(1)
		min_x = minf(min_x, p.global_position.x)
	eq(p.flight_dir, 1, "held L from the spawn: the run starts right (the start direction)")
	check(min_x > 300.0 - 9.0 - 13.0, "only the one step left (≈ 9 pt), no walk", min_x)
	check(p.global_position.x > 330.0 and p.velocity.x > 0.0, "then he runs right while L is still held",
		p.global_position.x)
	eq(p.facing, 1, "facing the run")
	# The same through a respawn, L held all along.
	p.die(&"test")
	await until(func() -> bool: return p.is_active(), 240)
	min_x = 300.0
	for i in 60:
		await frames(1)
		min_x = minf(min_x, p.global_position.x)
	eq(p.flight_dir, 1, "held L through the respawn: the run starts right again")
	check(min_x > 300.0 - 9.0 - 13.0, "respawn: one step, no walk left", min_x)
	check(p.velocity.x > 0.0, "respawn: running right with L held")
	hold_dir(0)
	await _free(s)
	# The real 012·1 (the playtest case): L held from before the stage loads, kept down 1.5 s.
	hold_dir(-1)
	var r1 := await add_stage("res://scenes/stages/l012/s01.tscn")
	var p1 := r1.player
	var x0 := p1.global_position.x
	min_x = x0
	for i in 40:
		await frames(1)
		min_x = minf(min_x, p1.global_position.x)
	eq(p1.flight_dir, 1, "012·1, L held from the load: the run goes right")
	check(min_x > x0 - 9.0 - 13.0, "012·1: one step left at most, no walk to the wall", min_x)
	check(p1.global_position.x > x0, "012·1: right of the spawn with L still held", p1.global_position.x)
	hold_dir(0)
	r1.queue_free()
	await frames(2)
	# Forced start direction (012·3): Nib stands facing it before any input, every life.
	var c2 := _flight()
	c2.flight_ground_start = true
	c2.flight_press_step = 0.0
	c2.flight_start_dir = -1
	var s2 := await _stage([c2], FLOOR, Vector2(600, 288))
	var p2 := s2.player
	await wait_grounded(p2)
	await frames(10)
	check(p2.facing == -1 and p2.sprite.flip_h, "flight_start_dir −1: he stands facing left before any input")
	hold_dir(1)
	await frames(20)
	hold_dir(0)
	eq(p2.flight_dir, -1, "a held R starts the run left (no step)")
	check(p2.global_position.x < 600.0, "and he moves left", p2.global_position.x)
	s2.restart()
	await frames(3)
	check(p2.facing == -1 and p2.sprite.flip_h, "restart: facing left again")
	await _free(s2)


func test_stub_snapped_in_hidden_turns_nobody_and_turns_again_when_snapped_out() -> void:
	# 012-17 pattern: a stub retracts (snap + hide) and is re-armed later (snap + show) on a hold zone.
	var stub := MovingBlock.new()
	stub.name = "Stub"
	stub.block_rect = Rect2(600, 240, 24, 48)
	stub.stone = false
	stub.crush = false
	stub.steps = _steps([{"to": Vector2(0, -4), "time": 0.033}, {"to": Vector2(24, 0), "snap": true, "hide": true},
		{"hold": 0, "to": Vector2.ZERO, "snap": true, "show": true}])
	stub.hold_triggers = [Rect2(800, 200, 30, 88)] as Array[Rect2]
	var b := _bumper("OnStub", Rect2(600, 240, 24, 48))
	b.attach_to = NodePath("../Stub")
	var far := _bumper("Far", Rect2(1000, 240, 24, 48))
	var s := await _stage([_flight(), stub, b, far], [Rect2(0, 288, 1296, 96), Rect2(1000, 240, 24, 48)] as Array[Rect2],
		Vector2(300, 288))
	var p := s.player
	await wait_grounded(p)
	stub.fire(null)
	await frames(6)
	await _start_run(p)
	await until(func() -> bool: return p.global_position.x > 700, 240)
	eq(b.turns, 0, "snapped in and hidden: the stub turns nobody")
	check(p.is_active() and p.global_position.x > 700, "he runs on through its place")
	await until(func() -> bool: return far.turns > 0, 240)
	await until(func() -> bool: return b.turns > 0 or p.global_position.x < 560, 240)
	eq(b.turns, 1, "snapped out again (show) after the hold zone: it turns him")
	check(p.global_position.x > 624, "turned before its face")
	await _free(s)


func test_follow_gravity_accelerating_block_and_post_fall_rest() -> void:
	# 013·4 U13: gravity_accel > 0 moves the block like a falling body (accelerates to the cap, a flip slows,
	# stops and reverses it, it stops dead at a rest); rest_fall is the rest after a flip down, rest_bottom the
	# reset place. Defaults (0 / empty) keep the linear block of every older level.
	var d := MovingBlock.new()
	check(d.gravity_accel == 0.0 and d.rest_fall.size == Vector2.ZERO, "defaults: linear, no post-fall rest")
	eq(d.apply_params({"gravity_accel": 3900, "rest_fall": Rect2(0, 1500, 48, 48)}).size(), 0, "params apply")
	d.free()
	var b := MovingBlock.new()
	b.name = "FlipBlock"
	b.block_rect = Rect2(600, 144, 48, 48)
	b.stone = false
	b.follow_gravity = true
	b.gravity_speed = 900.0
	b.gravity_accel = 3900.0
	b.rest_top = Rect2(600, 144, 48, 48)
	b.rest_bottom = Rect2(600, 900, 48, 48)
	b.rest_fall = Rect2(600, 1400, 48, 48)
	var solids: Array[Rect2] = [Rect2(0, 288, 560, 96), Rect2(688, 288, 608, 96), Rect2(0, 96, 1296, 48)]
	var s := await _stage([_flip_rule(), b], solids)
	var p := s.player
	await wait_grounded(p)
	near(b.offset.y, 756.0, 0.5, "a life starts at rest_bottom (the reset rest)")
	await _tap()
	await frames(3)
	var v1 := -b.gravity_vel.y
	check(v1 > 100.0 and v1 < 500.0, "it starts slowly after a flip up (≈ 3 900 pt/s² from rest)", v1)
	await seconds(0.1)
	var v2 := -b.gravity_vel.y
	check(v2 > v1 + 250.0, "and accelerates", [v1, v2])
	await seconds(0.25)
	near(-b.gravity_vel.y, 900.0, 0.5, "to the 900 pt/s cap")
	await _tap()                      # flip down while it rises at the cap
	await frames(6)
	check(b.gravity_vel.y < 0.0, "a flip does not turn it at once: it still rises, slower", b.gravity_vel.y)
	var top := b.offset.y
	await until(func() -> bool: return b.gravity_vel.y > 0.0, 60)
	check(b.offset.y < top, "it slowed, stopped and now falls", [top, b.offset.y])
	await until(func() -> bool: return not b._g_active, 180)
	near(b.offset.y, 1256.0, 0.5, "a fall rests at rest_fall (deeper than the reset rest)")
	eq(b.gravity_vel, Vector2.ZERO, "and stops dead there")
	s.restart()
	await frames(3)
	near(b.offset.y, 756.0, 0.5, "a new life puts it back at rest_bottom")
	eq(b.gravity_vel, Vector2.ZERO, "at rest")
	await _free(s)


## ---- L011 review fixes (2026-12-16): turn_once, timer trigger, kill band, duck, comes again ----------------

func test_saw_new_l011_options_default_to_the_old_behaviour() -> void:
	var w := _saw("Plain", Vector2(400, 200), 30.0)
	check(not w.turn_once and w.kill_band == 1.0 and w.again_rect.size == Vector2.ZERO
		and w.timer_trigger_rect.size == Vector2.ZERO, "turn_once off, kill_band 1, no again / timer rect")
	var s := await _stage([w])
	check(w.disc.hazard.cs.shape is CircleShape2D, "default kill shape is the full circle")
	check(w.get_node_or_null("Timer") == null, "no timer zone by default")
	await _free(s)


func test_saw_turn_once_decides_at_the_first_turn_with_nib_past_its_centre() -> void:
	# A saw patrolling in the air (y 100: it never touches Nib on the floor) decides on x only.
	var mk := func() -> SawBlade:
		var w := _saw("Once", Vector2(447, 100), 24)
		w.patrol_a = Vector2(427, 100)
		w.patrol_b = Vector2(565, 100)
		w.patrol_speed = 210.0
		w.turn_end = -1
		w.turn_x = 455.0
		w.turn_side = 1
		w.turn_once = true
		w.steps = _steps([{"wait": 5.0}])
		return w
	var a: SawBlade = mk.call()
	var s := await _stage([a])
	await seconds(3.0)
	check(a.turn_checks >= 2 and a.state == TrapBase.State.BEFORE, "Nib left of its centre: turns do not decide", a.turn_checks)
	await run_to(s.player, 600)
	hold_dir(0)
	await until(func() -> bool: return a.state != TrapBase.State.BEFORE, 120)
	eq(a.state, TrapBase.State.TRIGGERED, "first turn with Nib past it and beyond turn_x: it fires")
	await _free(s)
	var b: SawBlade = mk.call()
	var s2 := await _stage([b], FLOOR, Vector2(440, 288))
	await seconds(1.5)
	check(b.turn_checks >= 1 and b.state == TrapBase.State.BEFORE, "Nib over it (427 ≤ x < 455) at the turn: no chase")
	await run_to(s2.player, 600)
	hold_dir(0)
	var n0 := b.turn_checks
	await seconds(2.0)
	eq(b.state, TrapBase.State.BEFORE, "decided once: later turns with Nib far past do not chase")
	eq(b.turn_checks, n0, "no more decisions this life")
	s2.restart()
	await frames(3)
	await run_to(s2.player, 600)
	hold_dir(0)
	await until(func() -> bool: return b.state != TrapBase.State.BEFORE, 120)
	eq(b.state, TrapBase.State.TRIGGERED, "a new life decides again")
	await _free(s2)


func test_saw_timer_trigger_fires_after_its_delay_from_a_landing() -> void:
	var w := _saw("Timed", Vector2(900, 100), 24)
	w.start_hidden = true
	w.timer_trigger_rect = Rect2(0, 200, 300, 88)
	w.timer_require = TriggerZone.Require.LANDED
	w.timer_delay = 0.5
	w.steps = _steps([{"wait": 5.0}])
	var s := await _stage([w])
	await wait_grounded(s.player)
	await seconds(0.6)
	eq(w.state, TrapBase.State.BEFORE, "standing (no landing): no fire")
	await _tap(4)
	await until(func() -> bool: return not s.player.is_on_floor(), 30)
	await wait_grounded(s.player)
	await seconds(0.3)
	eq(w.state, TrapBase.State.BEFORE, "0.3 s after the landing: still waiting")
	await seconds(0.35)
	eq(w.state, TrapBase.State.TRIGGERED, "0.5 s after the landing: it fires")
	s.restart()
	await frames(3)
	eq(w.state, TrapBase.State.BEFORE, "reset cancels it")
	await _free(s)


func test_saw_kill_band_makes_the_sides_safe() -> void:
	for band in [1.0, 0.5]:
		var w := _saw("Band", Vector2(400, 250), 50.0)
		w.kill_band = band
		var s := await _stage([w])
		var died := _watch(s)
		await wait_grounded(s.player)
		await run_to(s.player, 350)
		hold_dir(0)
		await frames(6)
		if band == 1.0:
			eq(died.size(), 1, "band 1 (default): the side kills")
		else:
			check(died.is_empty() and s.player.is_active(), "band 0.5: overlapping the side is safe", s.player.global_position)
			await run_to(s.player, 400)
			eq(await _death(died, 60), "hazard", "band 0.5: the middle still kills")
		await _free(s)


func test_saw_duck_sinks_under_an_airborne_nib_and_re_emerges() -> void:
	var w := _saw("Ducker", Vector2(700, 288), 24.0)
	w.behind_terrain = true
	w.steps = _steps([{"to": Vector2(20, 288), "speed": 300.0, "duck": 11.5}, {"wait": 5.0}])
	var s := await _stage([w], FLOOR, Vector2(150, 288))
	var died := _watch(s)
	await wait_grounded(s.player)
	w.fire(null)
	await until(func() -> bool: return w.pos.x - 24.0 - s.player.global_position.x < 40.0, 240)
	var low := 99.0
	for i in 12:
		press("jump")
		await frames(1)
		low = minf(low, w.radius_now)
	release("jump")
	for i in 30:
		await frames(1)
		low = minf(low, w.radius_now)
	check(low <= 11.6, "it sank to the bump under the airborne Nib", low)
	check(died.is_empty(), "Nib passed over it")
	await until(func() -> bool: return w.step_index == 1, 120)
	near(w.radius_now, 24.0, 0.01, "re-emerged to r 24 before its next step")
	near(w.pos.x, 20.0, 0.01, "at the end of its move")
	await _free(s)


func test_saw_comes_again_while_nib_stays_in_its_rect() -> void:
	var w := _saw("Again", Vector2(600, 150), 24.0)
	w.start_hidden = true
	w.again_rect = Rect2(0, 270, 300, 30)
	w.again_delay = 0.2
	w.steps = _steps([{"to": Vector2(700, 150), "speed": 1000.0, "hide": true}])
	var s := await _stage([w])
	await seconds(1.0)
	check(w.state == TrapBase.State.BEFORE and w.again_count == 0, "never before its first run")
	w.fire(null)
	await until(func() -> bool: return w.state == TrapBase.State.AFTER, 60)
	await seconds(0.3)
	check(w.again_count >= 1, "Nib in the rect: it came again", w.again_count)
	await seconds(1.0)
	check(w.again_count >= 3, "as often as he stays", w.again_count)
	await run_to(s.player, 500)
	hold_dir(0)
	await until(func() -> bool: return w.state == TrapBase.State.AFTER, 60)
	var n := w.again_count
	await seconds(0.6)
	eq(w.again_count, n, "Nib out of the rect: it stays gone")
	check(not w.disc.live, "hidden")
	s.restart()
	await frames(3)
	check(w.state == TrapBase.State.BEFORE and w.again_count == 0, "reset: back to BEFORE, count 0")
	await _free(s)


## 015·3 no dead end (l015.py S3_SAFE_UP): after the plug, a Nib who jumps off block 4's safe part comes back once
## the A1 teeth sink and still reaches the door through the tunnel (first draft: the teeth stayed up, 33 pt left
## under the wall for a 36 pt Nib, the door was out of reach for good).
func test_l015_s03_jump_off_block_4_and_back_still_clears() -> void:
	var sd: StageDef = WorldRegistry.level_def(15).stages[2]
	var s := await add_stage(sd.scene)
	var route := PackedStringArray(("dir l|to 10|wait 4|to 1160|wait 60|to 520|grounded|dir 0|wait 6|dir r|to 600|dir 0|"
		+ "wait 18|dir r|to 1230|dir 0|grounded|dir l|jump 30|wait 12|dir 0|wait 90|dir r|to 1224|dir 0|grounded|"
		+ "dir r|to 1290|wait 8|to 192|dir 0|clear 240").split("|"))
	var r := await SolutionBot.new(get_tree(), s).run(route)
	check(r.ok, "off block 4 and back: the door is still reachable", r)
	await _free(s)


## ---- Owner playtest 011 (2026-12-17): entry size, half-disc pop-ups, edge footing ------------------------

func test_saw_regrow_first_off_starts_big_and_regrows_only_after_a_reset() -> void:
	var w := _saw("RegrowEntry", Vector2(640, 100), 83)
	w.regrow_from = 23
	w.regrow_time = 1.0
	w.regrow_first = false
	var s := await _stage([w])
	near(w.radius_now, 83, 0.01, "first life of the visit: full radius on entry")
	for k in 2:
		s.reset_stage()
		await frames(1)
		check(w.radius_now < 30.0, "after reset %d it starts small" % k, w.radius_now)
		await seconds(1.1)
		near(w.radius_now, 83, 0.01, "and regrows to its radius")
	await _free(s)


func test_saw_popup_rise_with_z0_stays_a_half_disc_behind_the_terrain() -> void:
	var w := _saw("PopHalf", Vector2(1000, 288), 25)
	w.start_hidden = true
	w.behind_terrain = true
	w.steps = _steps([{"rise": 0.07, "z": 0}])
	var s := await _stage([w])
	s.player.input_enabled = false
	w.fire(null)
	var d := w.disc
	var n := await until(func() -> bool: return d.visible and is_equal_approx(d.position.y, 288.0), 30)
	check(n >= 0, "risen to its place", d.position.y)
	await frames(2)
	eq(d.z_index, 0, "z 0: still behind the terrain once out (only the half above the surface shows)")
	check(d.hazard.active, "deadly")
	await _free(s)


func _ledge_stage(solids: Array[Rect2], spawn: Vector2, footing: float) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 600.0
	s.baseline_physics = true
	s.edge_footing = footing
	var t := RectTerrain.new()
	t.solids = solids
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	world.add_child(s)
	await frames(3)
	return s


func test_stage_edge_footing_slides_nib_off_a_ledge_edge() -> void:
	var right: Array[Rect2] = [Rect2(0, 288, 400, 96)]
	var left: Array[Rect2] = [Rect2(400, 288, 896, 96)]
	# [solids, Nib's centre x, edge_footing, stays]: the ledge edge is x 400; the P-S2 collider is 24 wide
	var cases := [[right, 409.0, 0.0, true], [right, 406.0, 7.0, true], [right, 409.0, 7.0, false],
			[left, 391.0, 7.0, false], [left, 394.0, 7.0, true]]
	for c in cases:
		var s := await _ledge_stage(c[0], Vector2(c[1], 288), c[2])
		await seconds(0.6)
		var p := s.player
		var stood: bool = p.is_active() and p.is_on_floor() and absf(p.global_position.y - 288.0) < 1.0
		eq(stood, c[3], "footing %.0f, centre %.0f pt from the edge: %s" % [c[2], absf(c[1] - 400.0),
				"stands" if c[3] else "slips off"])
		if stood:
			near(p.global_position.x, c[1], 0.01, "a Nib who stands is not moved")
		await _free(s)


## ---- 012·3 pedestal regression (owner decision 2026-12-18) -------------------------------------------------
## The door (fire_with StubTurn, chain 6.9 s) and the pedestal (Block: hold zone S3_HOLD in front of the stub,
## then wait 6.9 s) are started by two different triggers, so they only slide together if the hold zone is
## entered on the frame of the stub turn. 6e97b3e shrank that zone to a 1 pt tip strip: a turn on the stub's
## bottom edge missed it, the door slid off a pedestal that stayed put, and every bot still cleared. These
## tests watch the slide itself.

const L12S3 := "res://scenes/stages/l012/s03.tscn"
const L12S3_STUB := Rect2(39, 324, 18, 24)        # l012.py S3_STUB
const L12S3_SLIDE := 6.9 + 1.47                   # turn → slide end (R5)


## Samples the pedestal (Block) and the door every physics frame: [frame, block rect, door x].
func _l12s3_sampler(s: Stage, out: Array) -> Callable:
	var block := s.get_node("Block") as MovingBlock
	var door := s.get_node("Door") as MovingExit
	var f := [0]
	var cb := func() -> void:
		f[0] += 1
		if is_instance_valid(block) and is_instance_valid(door):
			out.append([f[0], block.current_rect(), door.door.global_position.x])
	get_tree().physics_frame.connect(cb)
	return cb


## Checks one slide in the samples: both start on the same frame (± 1), end 48 pt right, the pedestal 36 wide
## under the door, and the door stays over the pedestal's centre all the way.
func _l12s3_check_slide(samples: Array, label: String) -> void:
	var block_start := -1
	var door_start := -1
	var max_off := 0.0
	var b0: Rect2 = samples[0][1]
	for smp in samples:
		var br: Rect2 = smp[1]
		var dx: float = smp[2]
		if door_start < 0 and dx > 1080.5:
			door_start = smp[0]
		if block_start < 0 and br.get_center().x > 1080.5:
			block_start = smp[0]
		if door_start >= 0 or block_start >= 0:
			max_off = maxf(max_off, absf(dx - br.get_center().x))
	check(door_start >= 0, "%s: the door slides" % label)
	check(block_start >= 0, "%s: the pedestal slides" % label, b0)
	check(absi(block_start - door_start) <= 1, "%s: door and pedestal start together" % label,
		"door f%d, pedestal f%d" % [door_start, block_start])
	var last: Array = samples[samples.size() - 1]
	var br_end: Rect2 = last[1]
	near(float(last[2]), 1128.0, 0.5, "%s: the door ends at its second anchor" % label)
	near(br_end.get_center().x, 1128.0, 0.5, "%s: the pedestal ends 48 pt right, under the door" % label)
	near(br_end.size.x, 36.0, 0.5, "%s: the pedestal thins to 36 (A2)" % label)
	check(max_off <= 3.0, "%s: the door stays over the pedestal while they slide" % label, max_off)


func test_l012_s03_pedestal_slides_with_the_door_on_the_solution_route() -> void:
	var s := await add_stage(L12S3)
	var sd: StageDef = WorldRegistry.level_def(12).stages[2]
	var samples := []
	var cb := _l12s3_sampler(s, samples)
	var turn := s.get_node("StubTurn") as Bumper
	var r := await SolutionBot.new(get_tree(), s).run(sd.solution)
	get_tree().physics_frame.disconnect(cb)
	check(r.ok, "012·3 solution clears with no death", r)
	check(turn.turns >= 1, "the stub turned Nib", turn.turns)
	_l12s3_check_slide(samples, "012·3 solution")
	s.queue_free()
	await frames(2)


func test_l012_s03_a_turn_anywhere_on_the_stub_starts_the_pedestal_with_the_door() -> void:
	# Nib's collider (24 × 36, feet at y) touching the stub's top edge, its middle and its bottom edge (3 pt overlap),
	# and grazing a corner (≈ 0.6 pt on the contact frame, 5 pt / frame) while he falls or rises fast:
	# [feet y, vertical speed, label]. The solution
	# route itself turns on a bottom-edge graze (collider top ≈ 348.0 at the turn).
	var cases := [[L12S3_STUB.position.y + 3.0, 0.0, "top edge"], [L12S3_STUB.get_center().y + 18.0, 0.0, "middle"],
			[L12S3_STUB.end.y - 3.0 + 36.0, 0.0, "bottom edge"],
			[L12S3_STUB.end.y - 0.6 - 5.0 + 36.0, 300.0, "bottom graze, falling"],
			[L12S3_STUB.position.y + 0.6 + 5.0, -300.0, "top graze, rising"]]
	# (The solution route's own slip under the tip, the 6e97b3e case, is covered by the solution test above.)
	for c in cases:
		var s := await add_stage(L12S3)
		var p := s.player
		var block := s.get_node("Block") as MovingBlock
		var turn := s.get_node("StubTurn") as Bumper
		await wait_grounded(p)
		await _tap()
		await until(func() -> bool: return p.flight_dir == -1, 60)
		eq(p.flight_dir, -1, "%s: the run starts left" % c[2])
		# Flap on until the pedestal has shrunk (1.45 s) and waits for its hold zone, as on a real flight to
		# the stub (≈ 4 s): a turn before that would only start the slide after the shrink.
		for i in 12:
			if block._waiting_hold == 0:
				break
			await _tap()
			await frames(18)
		eq(block._waiting_hold, 0, "%s: the pedestal has shrunk and waits for the stub" % c[2])
		var samples := []
		var cb := _l12s3_sampler(s, samples)
		p.global_position = Vector2(L12S3_STUB.end.x + 12.0 + 1.5, float(c[0]))
		p.velocity.y = float(c[1])
		var n := await until(func() -> bool: return turn.turns > 0, 20)
		check(n >= 0, "%s: the stub turns Nib" % c[2], p.feet_rect())
		var turn_frame: int = samples.size()
		await until(func() -> bool: return block._hold_hit[0], 4)
		check(block._hold_hit[0], "%s: the pedestal's hold zone is entered with the turn" % c[2],
			"%d frames after the turn" % (samples.size() - turn_frame))
		# Freeze Nib where he is (no death, no reset) and watch the slide to its end.
		p.process_mode = Node.PROCESS_MODE_DISABLED
		await seconds(L12S3_SLIDE + 0.3)
		get_tree().physics_frame.disconnect(cb)
		_l12s3_check_slide(samples, "012·3 %s" % c[2])
		p.process_mode = Node.PROCESS_MODE_INHERIT
		s.queue_free()
		await frames(2)


## ---- 013·4 HUD chip over the sliding ceiling pieces (owner 2026-12-18, look only) -----------------------------
## Stage.hud_solid_progress: the Sunset Mint stage-progress chip is filled opaque with the colour it shows on an open
## sky, so the centre piece + bump that slide in under it (as in the reference) no longer show through. Only 013·4 sets
## it; every other stage keeps the 35 % fill; the stage itself is untouched.
func test_l013_s04_hud_progress_chip_is_opaque_and_only_there() -> void:
	complete_levels_before(13)
	var solid := SunsetMint.SKY.blend(SunsetMint.HUD_FILL)
	for idx in [2, 3]:                    # 013·3 (default) and 013·4 (opaque), the real runner
		Game.pending_level = 13
		Game.pending_stage = idx + 1      # 1-based (0 = resume from the save)
		var r: LevelRunner = (load("res://scenes/level/level_runner.tscn") as PackedScene).instantiate()
		world.add_child(r)
		await until(func() -> bool: return r.stage != null and r.hud.sunset, 120)
		await frames(3)
		var sb := r.hud.progress_box.get_theme_stylebox("panel") as StyleBoxFlat
		check(sb != null, "013·%d: the chip has a flat Sunset style" % (idx + 1))
		if idx == 3:
			check(r.stage.hud_solid_progress, "013·4 asks for the opaque chip")
			check(sb.bg_color.is_equal_approx(solid) and is_equal_approx(sb.bg_color.a, 1.0),
				"013·4: the chip is opaque, the open-sky colour", sb.bg_color)
		else:
			check(sb.bg_color.is_equal_approx(SunsetMint.HUD_FILL), "013·3: the chip keeps the 35 % fill", sb.bg_color)
		r.queue_free()
		await frames(3)
	# The option is look only: no stage but 013·4 sets it (the generated scenes).
	for lv in range(1, 16):
		var ld: LevelDef = WorldRegistry.level_def(lv)
		for sd: StageDef in ld.stages:
			var txt := FileAccess.get_file_as_string(sd.scene)
			eq("hud_solid_progress = true" in txt, sd.scene.ends_with("l013/s04.tscn"), "%s: hud_solid_progress" % sd.scene)
