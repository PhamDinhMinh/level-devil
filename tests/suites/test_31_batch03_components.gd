extends TestSuite
## Phase 4.3 batch 3 engine components (reference L11–L12), as fixtures: the saw blade built to the
## measured L11 behaviour (docs/research/batch03_l11_measured.md: kill circle, rideable top, base patrol
## that restarts from its spec point, regrow, step sequences — wait / grow / roll / fall / rush / swap /
## climb / shrink away / pop-up / hold —, jump-over at the leading edge, patrol-turn decision, chains,
## stage reset), the flight movement mode (ControlRule.flight: the measured L12 auto-run flapper,
## docs/research/batch03_l12_measured.md §A), turnaround bumpers as triggers, and Stage.open_sides.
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
