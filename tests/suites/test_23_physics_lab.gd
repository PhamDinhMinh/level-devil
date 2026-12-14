extends TestSuite
## Phase 4.1.1 R1.2: P-S physics prototype and the Physics Test Playground.
## Measures the P-S set at the 60 Hz physics tick with real input (not only from the formulas),
## checks the production set is untouched, sweeps real input windows over spikes and pits,
## and checks the lab's live switching, camera options and cleanup.
## Reference values: docs/WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md §2.

const CUR: PlayerTuning = preload("res://player/player_tuning.tres")
const PS: PlayerTuning = preload("res://player/player_tuning_ps.tres")
const FY := 288.0
const FLOOR: Array[Rect2] = [Rect2(0, 288, 2400, 96)]


func _ps(buffer := 0) -> PlayerTuning:
	var t: PlayerTuning = PS.duplicate()
	t.buffer_frames = buffer
	return t


## Stage from rects plus extra nodes, the player switched to tuning t at spawn.
func _stage(solids: Array[Rect2], t: PlayerTuning, spawn := Vector2(63, FY), extra: Array = []) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 2000.0
	var ter := RectTerrain.new()
	ter.solids = solids
	ter.world_size = Vector2(2400, 384)
	s.add_child(ter)
	for n in extra:
		s.add_child(n)
	world.add_child(s)
	await frames(2)
	s.player.apply_tuning(t)
	s.player.reset_to(spawn)
	await frames(2)
	return s


func _free(s: Stage) -> void:
	release_all()
	if is_instance_valid(s):
		s.queue_free()
	await frames(2)


func test_production_tuning_unchanged() -> void:
	eq(CUR.run_speed, 165.0, "current run speed")
	eq(CUR.accel_time, 0.06, "current accel")
	eq(CUR.decel_time, 0.04, "current decel")
	eq(CUR.jump_velocity, -420.0, "current jump velocity")
	eq(CUR.gravity, 1130.0, "current gravity")
	eq(CUR.coyote_time, 0.08, "current coyote")
	eq(CUR.jump_buffer, 0.10, "current buffer")
	eq(CUR.jump_cut, 0.45, "current jump cut")
	eq(CUR.collider_size, Vector2(18, 33), "current collider")
	eq(CUR.hurtbox_size, Vector2(12, 27), "current hurtbox")
	check(not CUR.instant_turn and CUR.coyote_frames == -1 and CUR.buffer_frames == -1, "current keeps the legacy grace and turn")
	var sp := Spikes.new()
	sp.count = 2
	eq(sp.hazard_rect(), Rect2(3, 4, 42, 8), "production spike hazard unchanged")
	eq(sp.size(), Vector2(48, 12), "production spike size unchanged")
	sp.free()


func test_ps_run_accel_decel_turn() -> void:
	var s := await _stage(FLOOR, _ps())
	var p := s.player
	hold_dir(1)
	var f_acc := await until(func() -> bool: return p.velocity.x >= PS.run_speed - 0.01, 30)
	await frames(10)
	near(p.velocity.x, 244.0, 0.01, "P-S top speed 244 pt/s")
	check(f_acc >= 0 and f_acc <= 2, "full speed on the first input frame (≤ 1 frame + input tick)", f_acc)
	var x0 := p.global_position.x
	await frames(60)
	near(p.global_position.x - x0, 244.0, 1.0, "travels 244 pt in 60 frames")
	hold_dir(0)
	var xr := p.global_position.x
	var f_dec := await until(func() -> bool: return is_zero_approx(p.velocity.x), 30)
	var slide := p.global_position.x - xr
	check(f_dec >= 5 and f_dec <= 7, "release slide lasts ≈ 0.09 s (5–7 frames)", f_dec)
	check(slide >= 8.0 and slide <= 14.0, "slide ≈ 11 pt (reference 10–15 px)", slide)
	metric("ps_accel_frames", f_acc)
	metric("ps_decel_frames", f_dec)
	metric("ps_slide_pt", snappedf(slide, 0.1))
	hold_dir(1)
	await frames(20)
	hold_dir(-1)
	var f_turn := await until(func() -> bool: return p.velocity.x <= -PS.run_speed + 0.01, 30)
	check(f_turn >= 0 and f_turn <= 2, "turnaround is instant (≤ 1 frame + input tick)", f_turn)
	metric("ps_turn_frames", f_turn)
	# Air control: reversing in the air is just as instant.
	hold_dir(1)
	await frames(10)
	press("jump")
	await frames(6)
	hold_dir(-1)
	var f_air := await until(func() -> bool: return p.velocity.x <= -PS.run_speed + 0.01, 30)
	check(f_air >= 0 and f_air <= 2 and not p.is_on_floor(), "mid-air reversal is instant (full air control)", f_air)
	await _free(s)


## Standing / running jump measured at 60 Hz; returns [apex, air_frames, distance].
## air_frames = physics steps from the takeoff step to the landing step, inclusive.
func _measure_jump(t: PlayerTuning, run: bool, hold_frames: int) -> Array:
	var s := await _stage(FLOOR, t)
	var p := s.player
	if run:
		hold_dir(1)
		await frames(20)
	var y0 := p.global_position.y
	var x0 := [p.global_position.x]
	var min_y := y0
	var took := [false]
	p.jumped.connect(func() -> void:
		took[0] = true
		x0[0] = p.global_position.x)          # takeoff position (before the takeoff step's move)
	press("jump")             # injected input is seen on the next physics step
	await until(func() -> bool: return took[0], 5)   # resumes right after the takeoff step
	var air := 1
	while not p.is_on_floor() and air < 200:
		min_y = minf(min_y, p.global_position.y)
		if air >= hold_frames:
			release("jump")
		await frames(1)
		air += 1
	release("jump")
	var out := [y0 - min_y, air, p.global_position.x - x0[0]]
	await _free(s)
	return out


func test_ps_jump_arc() -> void:
	var stand := await _measure_jump(_ps(), false, 1)
	near(stand[0], 64.0, 1.0, "P-S standing apex ≈ 64 pt (reference 63–64 px)")
	check(stand[1] >= 26 and stand[1] <= 28, "P-S air time ≈ 0.45 s = 27 frames (reference 0.45–0.46 s)", stand[1])
	var held := await _measure_jump(_ps(), false, 40)
	near(held[0], stand[0], 0.01, "no jump cut: a 1-frame tap and a 40-frame hold reach the same apex")
	var run := await _measure_jump(_ps(), true, 1)
	near(run[2], 244.0 * run[1] / 60.0, 0.5, "running distance = run speed × air time")
	check(run[2] >= 106.0 and run[2] <= 114.0, "P-S running jump ≈ 110 pt (reference ≈ 110 px)", run[2])
	metric("ps_apex_pt", snappedf(stand[0], 0.01))
	metric("ps_air_frames", stand[1])
	metric("ps_air_s", snappedf(stand[1] / FPS, 0.001))
	metric("ps_run_jump_pt", snappedf(run[2], 0.1))
	var cur := await _measure_jump(CUR, true, 40)
	metric("current_apex_pt", snappedf(cur[0], 0.01))
	metric("current_air_frames", cur[1])
	metric("current_run_jump_pt", snappedf(cur[2], 0.1))


func test_ps_no_auto_rejump_and_fall_cap() -> void:
	var s := await _stage(FLOOR, _ps(2))
	var p := s.player
	var n := [0]
	p.jumped.connect(func() -> void: n[0] += 1)
	press("jump")
	await frames(90)
	release("jump")
	eq(n[0], 1, "holding jump never re-jumps on landing (also with a 2-frame buffer)")
	await _free(s)
	var drop: Array[Rect2] = [Rect2(0, 0, 120, 40), Rect2(0, 2000, 2400, 96)]
	s = await _stage(drop, _ps(), Vector2(60, 40))
	p = s.player
	s.kill_y = 5000.0
	p.kill_y = 5000.0
	hold_dir(1)
	await frames(30)
	hold_dir(0)
	var vmax := 0.0
	for i in 90:
		vmax = maxf(vmax, p.velocity.y)
		await frames(1)
	near(vmax, 600.0, 0.01, "fall speed caps at 600 pt/s (reference ≈ 600 px/s)")
	await _free(s)


## Walk off a ledge; the press is seen on airborne frame `seen` (1 = first step without floor).
## True if it jumped. Injected input is seen one step after the press, so the press is issued at
## the start of the step before.
func _coyote_try(t: PlayerTuning, seen: int) -> bool:
	var ledge: Array[Rect2] = [Rect2(0, FY, 300, 96)]
	var s := await _stage(ledge, t)
	var p := s.player
	hold_dir(1)
	var n := await until(func() -> bool: return not p.is_on_floor(), 300)   # resumes at airborne step 1
	await _free(s)
	s = await _stage(ledge, t)
	p = s.player
	hold_dir(1)
	await frames(n - 2 + seen)
	press("jump")
	await frames(3)
	var ok := p.velocity.y < -100.0
	await _free(s)
	return ok


func test_ps_coyote_frames() -> void:
	var res := {}
	var n := 0
	for seen in range(1, 6):
		res[seen] = await _coyote_try(_ps(), seen)
		n += 1 if res[seen] else 0
	check(res[1] and res[2] and not res[3] and not res[4], "P-S coyote: airborne frames 1–2 still jump, frame 3 does not", res)
	eq(n, 2, "P-S coyote window = 2 frames (reference ≈ 1–2)")
	metric("ps_coyote_by_airborne_frame", res)
	var cur := {}
	for seen in range(1, 8):
		cur[seen] = await _coyote_try(CUR, seen)
	metric("current_coyote_by_airborne_frame", cur)


## Drop from a ledge; tap jump (1 frame) `k` frames before the frame the player is first grounded.
func _buffer_try(t: PlayerTuning, k: int) -> bool:
	var geo: Array[Rect2] = [Rect2(0, 200, 120, 184), Rect2(120, FY, 1200, 96)]
	var s := await _stage(geo, t, Vector2(100, 200))
	var p := s.player
	hold_dir(1)
	await until(func() -> bool: return not p.is_on_floor(), 120)
	hold_dir(0)
	var fall := await until(func() -> bool: return p.is_on_floor(), 120)
	await _free(s)
	s = await _stage(geo, t, Vector2(100, 200))
	p = s.player
	hold_dir(1)
	await until(func() -> bool: return not p.is_on_floor(), 120)
	hold_dir(0)
	await frames(fall - k)
	press("jump")
	await frames(1)
	release("jump")
	var jumped := await until(func() -> bool: return p.velocity.y < -100.0, k + 4) >= 0
	await _free(s)
	return jumped


func test_ps_jump_buffer_0_and_2() -> void:
	var b0 := {}
	var b2 := {}
	for k in range(0, 5):
		b0[k] = await _buffer_try(_ps(0), k)
		b2[k] = await _buffer_try(_ps(2), k)
	var n0 := 0
	var n2 := 0
	for k in range(0, 5):
		n0 += 1 if b0[k] else 0
		n2 += 1 if b2[k] else 0
	# k = frames early; with one step of input latency, k = 1 is seen on the first grounded step.
	check(b0[0] and b0[1], "buffer 0: a press seen on the first grounded step jumps", b0)
	check(not b0[2] and not b0[3], "buffer 0: a press seen while still airborne is dropped (reference: no buffer)", b0)
	check(b2[2] and b2[3] and not b2[4], "buffer 2: presses seen 1–2 steps before landing still jump", b2)
	eq(n2 - n0, 2, "buffer 2 accepts exactly 2 more early frames than buffer 0")
	metric("ps_buffer0_by_frames_early", b0)
	metric("ps_buffer2_by_frames_early", b2)


## Walk off a ledge edge at full speed. Returns [sprite, collider] trailing-edge overhang (pt past
## the floor edge; negative = still over the floor) at the LAST step that still had floor support,
## and the same at the first step without it.
func _ledge(t: PlayerTuning, dir: int) -> Array:
	var geo: Array[Rect2] = [Rect2(600, FY, 600, 96)]
	var spawn := Vector2(1100, FY) if dir > 0 else Vector2(700, FY)
	var edge := 1200.0 if dir > 0 else 600.0
	var s := await _stage(geo, t, spawn)
	var p := s.player
	hold_dir(dir)
	var last := p.global_position.x
	var first := NAN
	for i in 120:
		await frames(1)
		if not p.is_on_floor():
			first = p.global_position.x
			break
		last = p.global_position.x
	var hc := t.collider_size.x / 2.0
	var out := [(last - dir * 15.0 - edge) * dir, (last - dir * hc - edge) * dir,
		(first - dir * 15.0 - edge) * dir, (first - dir * hc - edge) * dir]
	await _free(s)
	return out


func test_hole02_edge_support_measured() -> void:
	for dir in [1, -1]:
		var ps := await _ledge(_ps(), dir)
		check(ps[1] >= -0.01 and ps[1] <= 244.0 / 60.0 + 0.5, "P-S: the last supported step has the collider at most one step of travel past the edge (dir %d)" % dir, ps)
		check(ps[0] <= 1.5, "P-S: never supported with the sprite visibly past the edge (dir %d)" % dir, ps)
		check(ps[2] > 0.0 and ps[2] < 6.0, "P-S: the fall starts as the sprite's trailing edge passes the edge (reference ±2 px) (dir %d)" % dir, ps)
		metric("ps_edge_dir%d" % dir, ps.map(func(v: float) -> float: return snappedf(v, 0.01)))
		var cur := await _ledge(CUR, dir)
		metric("current_edge_dir%d" % dir, cur.map(func(v: float) -> float: return snappedf(v, 0.01)))
		check(cur[2] < ps[2], "current: the fall starts with more of the sprite still over the floor (narrow collider)", [cur, ps])


## Walks at full speed over a hole of width w (no jump): did Nib fall in?
func _falls_into(t: PlayerTuning, w: float, from_left := 400.0) -> bool:
	var geo: Array[Rect2] = [Rect2(0, FY, from_left, 96), Rect2(from_left + w, FY, 2400, 96)]
	var s := await _stage(geo, t)
	var p := s.player
	hold_dir(1)
	await until(func() -> bool: return p.global_position.x > from_left + w + 60.0 or p.global_position.y > FY + 20.0, 300)
	var fell := p.global_position.y > FY + 20.0
	await _free(s)
	return fell


## R1.2 finding: a collider as wide as a one-tile hole walks over it. Trap holes must be ≥ one module.
func test_hole_width_vs_collider() -> void:
	var r := {}
	for t in [CUR, _ps()]:
		for w in [24.0, 36.0, 48.0]:
			r["%s_%d" % [t.label, int(w)]] = await _falls_into(t, w)
	metric("walk_falls_into_hole", r)
	check(r["P-S_48"] and r["current_48"], "a one-module (48 pt) hole always swallows a running Nib", r)
	check(not r["P-S_24"], "P-S (24 pt collider) runs over a 24 pt hole: trap holes must be ≥ 48 pt", r)


## Highest step climbable from flat ground by a running jump (any takeoff distance).
func _climbs(t: PlayerTuning, h: float) -> bool:
	for gap in [8.0, 24.0, 40.0, 56.0, 72.0]:
		var geo: Array[Rect2] = [Rect2(0, FY, 2400, 96), Rect2(400, FY - h, 400, h)]
		var s := await _stage(geo, t)
		var p := s.player
		hold_dir(1)
		await until(func() -> bool: return p.global_position.x + t.collider_size.x / 2.0 >= 400.0 - gap, 300)
		press("jump")
		await frames(40)
		release_all()
		var top := p.global_position.y <= FY - h + 0.5 and p.global_position.x > 400.0
		await _free(s)
		if top:
			return true
	return false


func test_steps() -> void:
	check(await _climbs(_ps(), 24.0), "P-S climbs a 24 pt step")
	check(await _climbs(_ps(), 48.0), "P-S climbs a 48 pt step (standard module)")
	check(not await _climbs(_ps(), 72.0), "P-S cannot climb a 72 pt step (wall, as in the reference)")
	check(await _climbs(CUR, 72.0), "current physics climbs 72 pt (why 72 pt steps change meaning)")


## Real input window: frames of takeoff that clear an obstacle starting at x = 600 while running.
## kind "spikes" (count, tall) or "pit" (width). Returns the number of successful takeoff frames.
func _window(t: PlayerTuning, kind: String, a: float, tall := false, visual := true) -> int:
	var ok_frames := 0
	var seen_ok := false
	var end_x := 600.0 + (a * 24.0 if kind == "spikes" else a)
	var f0 := maxi(0, int((300.0 - t.run_speed * t.air_time()) / t.run_speed * FPS) - 6)
	for f in range(f0, f0 + 90):
		var geo: Array[Rect2] = []
		var extra := []
		if kind == "pit":
			geo = [Rect2(0, FY, 600, 96), Rect2(600 + a, FY, 1800 - a, 96)]
		else:
			geo = [Rect2(0, FY, 2400, 96)]
			var sp := Spikes.new()
			sp.count = int(a)
			sp.tall = tall
			sp.visual_hazard = visual
			sp.position = Vector2(600, FY - (15.0 if tall else 12.0))
			extra = [sp]
		var s := await _stage(geo, t, Vector2(300, FY), extra)
		var p := s.player
		var died := [false]
		p.died.connect(func(_c: StringName) -> void: died[0] = true)
		hold_dir(1)
		await frames(f)
		if died[0] or p.global_position.x - t.collider_size.x / 2.0 > end_x:
			await _free(s)
			break
		for k in 30:           # a full jump on both sets (Current has a jump cut)
			press("jump")
			await frames(1)
			if died[0]:
				break
		release("jump")
		await until(func() -> bool: return died[0] or (p.is_on_floor() and p.global_position.x > end_x + 20.0), 90)
		var ok: bool = not died[0] and p.is_on_floor() and p.global_position.y <= FY + 0.5 and p.global_position.x > end_x
		await _free(s)
		if ok:
			if f == f0:
				printerr("    window sweep started inside the window (%s %s)" % [kind, a])
			ok_frames += 1
			seen_ok = true
		elif seen_ok:
			break
	return ok_frames


func test_spike_windows() -> void:
	runner.timeout_frames = 60 * 60 * 20
	var w15 := await _window(_ps(), "spikes", 2, true)
	var w12 := await _window(_ps(), "spikes", 2, false)
	var w96 := await _window(_ps(), "spikes", 4, true)
	check(w15 >= 6 and w15 <= 14, "P-S over a 48 pt set of 15 pt spikes: window close to the reference ≈ 8 frames", w15)
	check(w12 >= w15, "12 pt spikes are at least as easy as 15 pt", [w12, w15])
	eq(w96, 0, "P-S cannot clear a 96 pt spike set from flat ground (as in the reference)")
	var wc := await _window(CUR, "spikes", 2, false, false)
	check(wc > w15 * 2, "current physics with the production hazard is far more lenient", [wc, w15])
	metric("window_frames", {"ps_48x15": w15, "ps_48x12": w12, "ps_96x15": w96, "current_48x12_prod": wc})


func test_pit_windows() -> void:
	runner.timeout_frames = 60 * 60 * 20
	var res := {}
	for w in [48.0, 96.0, 120.0, 144.0]:
		res["ps_%d" % int(w)] = await _window(_ps(), "pit", w)
	for w in [48.0, 144.0]:
		res["current_%d" % int(w)] = await _window(CUR, "pit", w)
	check(res.ps_48 >= 18 and res.ps_48 <= 28, "P-S 48 pt pit window ≈ 20–23 frames (reference ≈ 20)", res)
	check(res.ps_96 >= 7 and res.ps_96 <= 14, "P-S 96 pt pit window ≈ 9–11 frames (reference ≈ 9)", res)
	check(res.ps_120 > 0 and res.ps_120 < res.ps_96, "P-S 120 pt pit is possible but tighter", res)
	eq(res.ps_144, 0, "P-S cannot clear a 144 pt pit")
	check(res.current_144 > 0, "current physics clears even 144 pt", res)
	metric("pit_window_frames", res)


# ---- R1.2.1 arc variants -------------------------------------------------------------------------

const VARIANT_TARGETS := {   # apex pt, air frames (60 Hz), running-jump distance pt (244 × air)
	"ps": [64.0, 27, 109.8], "ps2": [60.0, 26, 105.7], "ps3": [56.0, 24, 97.6], "ps4": [52.0, 23, 93.5],
}


func _variant(key: String, buffer := 0) -> PlayerTuning:
	var t: PlayerTuning = (PhysicsLab.VARIANTS[key] as PlayerTuning).duplicate()
	t.buffer_frames = buffer
	return t


## Fair comparison: the variants differ from P-S only in gravity, jump velocity, spring and label.
func test_variants_differ_only_in_the_arc() -> void:
	var same := ["run_speed", "accel_time", "decel_time", "max_fall_speed", "coyote_time", "jump_buffer",
		"jump_cut", "collider_size", "hurtbox_size", "land_anim_time", "instant_turn", "coyote_frames",
		"buffer_frames"]
	for key in ["ps2", "ps3", "ps4"]:
		var t: PlayerTuning = PhysicsLab.VARIANTS[key]
		for prop in same:
			eq(t.get(prop), PS.get(prop), "%s keeps P-S %s" % [key, prop])
		# The spring still lifts Nib to the same height (181 pt) so spring geometry stays fair.
		near(t.spring_velocity * t.spring_velocity / (2.0 * t.gravity),
				PS.spring_velocity * PS.spring_velocity / (2.0 * PS.gravity), 1.0, "%s spring height = P-S" % key)


func test_variant_arcs_measured() -> void:
	var res := {}
	for key in VARIANT_TARGETS:
		var tg: Array = VARIANT_TARGETS[key]
		var st := await _measure_jump(_variant(key), false, 1)
		var rn := await _measure_jump(_variant(key), true, 1)
		near(st[0], tg[0], 0.5, "%s standing apex ≈ %d pt" % [key, int(tg[0])])
		eq(st[1], tg[1], "%s air frames" % key)
		near(rn[2], tg[2], 1.5, "%s running jump ≈ %.1f pt" % [key, tg[2]])
		near(rn[0], st[0], 0.2, "%s: running and standing jumps have the same height (±0.2 pt sampling phase)" % key)
		res[key] = {"apex": snappedf(st[0], 0.01), "air_frames": st[1], "air_s": snappedf(st[1] / 60.0, 0.001),
			"run_jump": snappedf(rn[2], 0.1)}
	metric("variant_arcs", res)


## Steps, spikes and pits for every variant (fixed-step sweeps; real-time is not repeated per variant).
## One test per variant keeps each inside its own frame budget; results feed the comparison test.
var _var_obstacles := {}


func _variant_obstacles(key: String) -> void:
	runner.timeout_frames = 60 * 60 * 60
	var t := _variant(key)
	var r := {}
	for h in [24.0, 48.0, 72.0]:
		r["step_%d" % int(h)] = await _climbs(t, h)
	r["spike_48x15"] = await _window(t, "spikes", 2, true)
	r["spike_48x12"] = await _window(t, "spikes", 2, false)
	r["spike_96x15"] = await _window(t, "spikes", 4, true)
	for w in [48.0, 96.0, 120.0, 144.0]:
		r["pit_%d" % int(w)] = await _window(t, "pit", w)
	check(r.step_24 and r.step_48 and not r.step_72, "%s: climbs 24 and 48, not 72 (D6)" % key, r)
	check(r.spike_48x15 > 0, "%s clears a one-module spike set" % key, r)
	eq(r.spike_96x15, 0, "%s cannot clear a two-module spike set" % key)
	check(r.pit_48 > 0 and r.pit_96 > 0, "%s clears 48 and 96 pt pits" % key, r)
	eq(r.pit_144, 0, "%s cannot clear a 144 pt pit" % key)
	_var_obstacles[key] = r
	metric("variant_obstacles_%s" % key, r)


func test_variant_obstacles_ps() -> void:
	await _variant_obstacles("ps")


func test_variant_obstacles_ps2() -> void:
	await _variant_obstacles("ps2")


func test_variant_obstacles_ps3() -> void:
	await _variant_obstacles("ps3")


func test_variant_obstacles_ps4() -> void:
	await _variant_obstacles("ps4")


## Lower, shorter arcs must never be more lenient than P-S.
func test_variant_windows_not_wider_than_ps() -> void:
	if not _var_obstacles.has("ps"):
		check(false, "needs the variant obstacle tests to run first (run the whole variant group)")
		return
	for key in ["ps2", "ps3", "ps4"]:
		if not _var_obstacles.has(key):
			continue
		var r: Dictionary = _var_obstacles[key]
		var b: Dictionary = _var_obstacles.ps
		check(r.pit_96 <= b.pit_96 and r.pit_48 <= b.pit_48 and r.spike_48x15 <= b.spike_48x15,
				"%s windows are not wider than P-S" % key, [r, b])


func test_slots_and_ceilings() -> void:
	# 48 pt slot: walk through with the 36 pt collider.
	var geo: Array[Rect2] = [Rect2(0, FY, 2400, 96), Rect2(400, 0, 300, FY - 48)]
	var s := await _stage(geo, _ps())
	var p := s.player
	check(await run_to(p, 760.0, 240), "P-S walks through a 48 pt slot")
	await _free(s)
	for c in [96.0, 144.0]:
		geo = [Rect2(0, FY, 2400, 96), Rect2(0, 0, 2400, FY - c)]
		s = await _stage(geo, _ps())
		p = s.player
		var y0 := p.global_position.y
		var min_y := y0
		press("jump")
		for i in 40:
			await frames(1)
			min_y = minf(min_y, p.global_position.y)
		release("jump")
		var apex := y0 - min_y
		if c < 100.0:
			near(apex, c - 36.0, 0.6, "P-S head bonks a 96 pt ceiling (apex = clearance − collider)")
		else:
			near(apex, 64.0, 1.0, "P-S jumps freely under a 144 pt ceiling")
		await _free(s)


func test_visual_spike_hazard_inside_the_art() -> void:
	for tall in [false, true]:
		var rs := Spikes.tooth_rects(2, tall)
		var h := 15.0 if tall else 12.0
		var inside := true
		var area := 0.0
		for r in rs:
			var tooth := int(r.position.x / 24.0)
			var local := r.position.x - tooth * 24.0
			inside = inside and r.position.y >= 0.0 and r.end.y <= h + 0.01 and local >= 0.0 and local + r.size.x <= 24.01
			area += r.get_area()
		check(inside, "visual hazard rects stay inside the teeth (tall=%s)" % tall)
		var rows: Array = Spikes.ROWS_TALL if tall else Spikes.ROWS
		var art := 0.0
		for w in rows:
			art += w * 3.0 * 3.0
		near(area, 2.0 * (art - 6.0 * Spikes.TIP_INSET), 0.01, "hazard area = art area minus the 1 pt tip inset (tall=%s)" % tall)


func _lab() -> PhysicsLab:
	PhysicsLab.cfg = {"physics": "ps", "camera": "M", "buffer": 0, "spike": 15, "zone": 1}
	var lab: PhysicsLab = (load("res://scenes/debug/physics_lab.tscn") as PackedScene).instantiate()
	world.add_child(lab)
	await frames(3)
	return lab


func test_lab_switching_and_cleanup() -> void:
	var lab := await _lab()
	var p := lab.stage.player
	eq(p.tuning.label, "P-S buf0", "lab opens with P-S, buffer 0")
	eq(p.tuning.collider_size, Vector2(24, 36), "P-S collider in the lab")
	hold_dir(1)
	await frames(30)
	release_all()
	lab.set_option("physics", "current")
	await frames(2)
	p = lab.stage.player
	eq(p.tuning, CUR, "switch to Current uses the production resource")
	check(p.velocity.length() < 0.01, "switching clears velocity", p.velocity)
	check(p.global_position.distance_to(lab.stage.spawn_point) < 0.01, "switching puts Nib back at the spawn", p.global_position)
	eq(lab.get_tree().get_nodes_in_group(&"player").size(), 1, "exactly one player after switching")
	lab.set_option("physics", "ps")
	lab.set_option("buffer", 2)
	await frames(2)
	eq(lab.stage.player.tuning.buffer_frames, 2, "buffer toggle reaches the player")
	# R1.2.1 variants: each switch reaches the player, keeps the buffer choice and resets safely.
	for key in ["ps2", "ps3", "ps4", "ps"]:
		hold_dir(1)
		await frames(10)
		release_all()
		lab.set_option("physics", key)
		await frames(2)
		var pv := lab.stage.player
		var src: PlayerTuning = PhysicsLab.VARIANTS[key]
		eq(pv.tuning.gravity, src.gravity, "%s gravity reaches the player" % key)
		eq(pv.tuning.jump_velocity, src.jump_velocity, "%s jump velocity reaches the player" % key)
		eq(pv.tuning.buffer_frames, 2, "%s keeps the buffer option" % key)
		check(pv.velocity.length() < 0.01 and pv.global_position.distance_to(lab.stage.spawn_point) < 0.01,
				"%s switch resets Nib at the spawn" % key, pv.global_position)
		eq(lab.get_tree().get_nodes_in_group(&"player").size(), 1, "%s: exactly one player" % key)
		check(lab.physics_name() == src.label, "%s name shown in the readout" % key, lab.physics_name())
	lab.set_option("buffer", 0)
	# Camera options change only the view.
	var apex := {}
	for cam in ["K", "R"]:
		lab.set_option("camera", cam)
		await frames(3)
		near(lab.stage.camera.zoom.x, PhysicsLab.ZOOMS[cam], 0.001, "camera %s zoom" % cam)
		var pl := lab.stage.player
		var y0 := pl.global_position.y
		var mn := y0
		press("jump")
		for i in 40:
			await frames(1)
			mn = minf(mn, pl.global_position.y)
		release("jump")
		apex[cam] = y0 - mn
	near(apex.K, apex.R, 0.001, "camera zoom does not change the jump")
	# R1.3 control band: where the main floor top sits on screen (fraction of the view height).
	var frac := {}
	var vp := lab.get_viewport().get_visible_rect().size
	var btn_top: float = (lab.hud.touch.buttons.move_left as Rect2).position.y / vp.y
	frac.buttons_top = btn_top
	frac.viewport = vp
	for z in [1, 14]:
		lab.set_option("zone", z)
		for cam in ["M", "R", "RB"]:
			lab.set_option("camera", cam)
			await frames(3)
			var c := lab.stage.camera
			var vh := vp.y / c.zoom.y
			var top := c.get_screen_center_position().y - vh / 2.0
			frac["z%d_%s" % [z, cam]] = (LabZones.FY - top) / vh
		near(frac["z%d_RB" % z], PhysicsLab.FLOOR_FRAC, 0.01, "zone %d R+BAND: floor top pinned at 70 %% of the screen" % z)
		check(frac["z%d_RB" % z] < btn_top - 0.03, "zone %d R+BAND: floor top above the touch buttons" % z, frac)
	metric("camera_floor_frac", frac)
	# Spikes option.
	lab.set_option("zone", 5)
	await frames(2)
	var tall_ok := true
	for n in lab.stage.get_children():
		if n is Spikes:
			tall_ok = tall_ok and n.tall
	check(tall_ok, "spike option 15 pt reaches the zone's spikes")
	lab.set_option("spike", 12)
	await frames(2)
	for n in lab.stage.get_children():
		if n is Spikes:
			check(not n.tall and n.visual_hazard, "12 pt option with P-S: 12 pt art and the visual hazard")
			break
	await frames(2)
	lab.queue_free()
	await frames(2)
	check(not get_tree().paused, "tree not paused after the lab is freed")


func test_lab_all_zones_build_and_death_respawn() -> void:
	var lab := await _lab()
	for z in range(1, LabZones.count() + 1):
		lab.set_option("zone", z)
		await frames(3)
		check(lab.stage.player.is_active() and lab.stage.player.is_on_floor(), "zone %d builds with Nib standing at the spawn" % z)
	# Death and respawn in the pit zone (walk into the first pit).
	lab.set_option("zone", 6)
	await frames(2)
	var died := [0]
	lab.stage.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] += 1)
	var respawned := [false]
	lab.stage.respawned.connect(func(_s: Stage, _ms: float) -> void: respawned[0] = true)
	hold_dir(1)
	await until(func() -> bool: return died[0] > 0, 300)
	release_all()
	await until(func() -> bool: return respawned[0], 120)
	eq(died[0], 1, "walking into the 48 pt pit kills once")
	eq(lab.deaths, 1, "lab counts the death")
	eq(lab.hud.deaths_label.text, "1", "HUD death chip shows the lab death")
	check(respawned[0] and lab.stage.player.is_active(), "Nib respawns in the lab")
	# Pause panel pauses and resumes.
	lab.open_panel()
	await frames(1)
	check(get_tree().paused and lab.panel != null, "panel pauses the lab")
	# The zone arrows keep their place whatever the zone name length (a long name once shrank ◀).
	var arrows := func() -> Array:
		var out := []
		for n in lab.panel.find_children("*", "Button", true, false):
			if (n as Button).text in ["◀", "▶"]:
				out.append((n as Button).get_global_rect())
		return out
	await frames(2)
	var a1: Array = arrows.call()
	var z0 := int(PhysicsLab.cfg.zone)
	lab.set_option("zone", 14)
	await frames(2)
	var a14: Array = arrows.call()
	check(a1.size() == 2 and a14.size() == 2 and a1[0] == a14[0] and a1[1] == a14[1],
			"zone arrows keep the same rect for zone 1 and zone 14", [a1, a14])
	lab.set_option("zone", z0)
	await frames(1)
	lab.close_panel()
	await frames(1)
	check(not get_tree().paused and lab.panel == null, "resume unpauses")
	# Restart button rebuilds the zone.
	var b := lab.builds
	lab.hud.restart_pressed.emit()
	await frames(2)
	eq(lab.builds, b + 1, "HUD restart rebuilds the zone")
	lab.queue_free()
	await frames(2)


func test_lab_readout_matches_measurement() -> void:
	var lab := await _lab()
	lab.set_option("zone", 2)
	await frames(2)
	hold_dir(1)
	await frames(15)
	press("jump")
	await frames(1)
	release("jump")
	await until(func() -> bool: return not is_nan(lab.m.air), 90)
	release_all()
	near(lab.m.apex, 64.0, 1.0, "lab readout apex ≈ 64")
	near(lab.m.air, 0.45, 0.02, "lab readout air ≈ 0.45 s")
	near(lab.m.dist, 110.0, 4.0, "lab readout distance ≈ 110 pt")
	eq(int(lab.m.jumps), 1, "lab counts one jump")
	# Slide counts from the last position before the release step (same as test_ps_run_accel_decel_turn).
	await frames(10)
	hold_dir(1)
	await frames(30)
	hold_dir(0)
	await until(func() -> bool: return not is_nan(lab.m.slide), 30)
	near(lab.m.slide, 9.0, 1.0, "lab readout slide ≈ 9 pt (from release)")
	metric("lab_readout", {"apex": lab.m.apex, "air": lab.m.air, "dist": lab.m.dist, "slide": lab.m.slide})
	lab.queue_free()
	await frames(2)
