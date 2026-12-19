extends TestSuite
## Phase 4.4 batch 4: wrong, random and idle play against the new solid pieces (BallBody, PushBlock, RotatingBody).
## Not a difficulty measure. The contract checked on every frame while Nib is alive:
##   he is never left inside a solid (more than DEEP pt for more than STUCK frames),
##   he never leaves the room alive, and his speed stays finite;
## and at every Restart, whatever was moving: every body, every trap state and Nib are back as at the first one.
## Seeds are fixed, so a failure names a stage, an episode and a frame that can be played again.
## --monkey=N sets the episodes per stage (default 4).

const DEEP := 5.0
const STUCK := 3
const FLOOR: Array[Rect2] = [Rect2(0, 600, 1296, 96)]


## The spec solution, cut off at any frame: the random player then takes over from a place a real player reaches.
class CutBot extends SolutionBot:
	var stopped := false

	func _frame() -> void:
		if stopped:
			return
		await super()

	func _set_buttons(b: int) -> void:
		if not stopped:
			super(b)

	func _press_jump(on: bool) -> void:
		if not stopped:
			super(on)

	func stop() -> void:
		release_all()
		stopped = true
		cleared = true


func after_each() -> void:
	release_all()


func _episodes() -> int:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--monkey="):
			return int(a.trim_prefix("--monkey="))
	return 4


## How deep Nib is inside a solid: 0 = not more than DEEP (the physics world, so every kind of solid counts).
func _inside(s: Stage) -> String:
	var p := s.player
	var f := p.feet_rect().grow(-DEEP)
	var q := PhysicsShapeQueryParameters2D.new()
	var box := RectangleShape2D.new()
	box.size = f.size
	q.shape = box
	q.transform = Transform2D(0.0, f.get_center())
	q.collision_mask = 1 << 0
	var ex: Array[RID] = [p.get_rid()]
	for b in p.get_collision_exceptions():
		ex.append((b as PhysicsBody2D).get_rid())
	q.exclude = ex
	var hit := s.get_world_2d().direct_space_state.intersect_shape(q, 1)
	if hit.is_empty():
		return ""
	var c: Node = hit[0].collider
	return "%s/%s" % [c.get_parent().name, c.name]


func _bodies(n: Node, out: Array) -> Array:
	for c in n.get_children():
		if c is PhysicsBody2D and not c is Player:
			out.append(c)
		_bodies(c, out)
	return out


## CollapsingFloor (an old trap, Level 001-015) goes home one physics step after the reset: sync_to_physics. Left out.
func _signature(s: Stage) -> Dictionary:
	var out := {}
	for b: PhysicsBody2D in _bodies(s, []):
		if b is AnimatableBody2D and b.sync_to_physics:
			continue
		out[str(s.get_path_to(b))] = [b.global_position.snapped(Vector2(0.01, 0.01)), snappedf(b.global_rotation, 0.0001), b.visible]
	for t in s.traps():
		out["%s.state" % s.get_path_to(t)] = [t.state, t.live_tween_count()]
	out["nib"] = [s.player.global_position.snapped(Vector2(0.01, 0.01)), s.player.velocity]
	out["nib.controls"] = _controls(s.player)
	return out


## Nib's control state that ControlRules change (2026-12-19: 016·5 kept the bumps' slow walk after a death).
func _controls(p: Player) -> Array:
	return [p.rule_run_speed, p.rule_gravity, p.rule_max_fall, p.rule_jump_velocity, p.rule_auto_run, p.reverse_x,
		p.jump_mode, p.jump_scale, p.flight, p.gravity_flip]


func _diff(a: Dictionary, b: Dictionary) -> String:
	for k in a:
		if a[k] != b.get(k):
			return "%s: %s, at first %s" % [k, b.get(k), a[k]]
	return ""


## One frame of the contract; returns what broke.
func _watch_frame(s: Stage, deep: Array) -> String:
	var p := s.player
	if not p.is_active():
		deep[0] = 0
		return ""
	if not p.global_position.is_finite() or not p.velocity.is_finite() or p.velocity.length() > 3000.0:
		return "Nib's motion is not sane: %s %s" % [p.global_position, p.velocity]
	if p.global_position.y > s.kill_y + 60.0 or p.global_position.x < -80.0 or p.global_position.x > 1376.0:
		return "alive outside the room at %s" % p.global_position
	var where := _inside(s)
	deep[0] = deep[0] + 1 if where != "" else 0
	if deep[0] > STUCK:
		return "alive inside %s at %s" % [where, p.global_position]
	return ""


func test_random_play_never_leaves_nib_inside_a_solid_and_every_restart_is_clean() -> void:
	runner.timeout_frames = maxi(60 * 60 * 60, _episodes() * 25 * 2200)
	var n := _episodes()
	var total := 0
	var restarts := 0
	var deaths := 0
	for lv in range(16, 21):
		if not runner.filter.level_ok(lv):
			continue
		for sd: StageDef in WorldRegistry.level_def(lv).stages:
			var s: Stage = (load(sd.scene) as PackedScene).instantiate()
			world.add_child(s)
			await frames(2)
			s.restart()
			var home := _signature(s)
			await frames(3)
			var nib3 := s.player.global_position
			var count := [0, 0]
			s.player_died.connect(func(_s: Stage, _c: StringName) -> void: count[0] += 1)
			s.cleared.connect(func(_s: Stage) -> void: count[1] += 1)
			var lines := QaSpec.solution(sd)
			for ep in n:
				var rng := RandomNumberGenerator.new()
				rng.seed = lv * 10000 + sd.index * 1000 + ep
				await frames(2)      # a jump pressed on the very frame of a restart is a press in the new life: no defect
				s.restart()
				var bad := _diff(home, _signature(s))
				check(bad == "", "%s ep %d: a restart puts everything back" % [sd.id, ep], bad)
				await frames(3)
				check(s.player.global_position.distance_to(nib3) < 0.6, "%s ep %d: and Nib on the start" % [sd.id, ep], s.player.global_position)
				restarts += 1
				var bot := CutBot.new(get_tree(), s)
				var deep := [0]
				var cut := rng.randi_range(0, 900) if ep > 0 else 0
				if cut > 0:
					bot.run(lines)
				var left := 0
				var broke := ""
				for k in cut + 900:
					if count[1] > 0:
						break
					if k == cut:
						bot.stop()
					if k >= cut:
						if left <= 0:
							left = rng.randi_range(4, 70)
							hold_dir(rng.randi_range(-1, 1))
						left -= 1
						if rng.randf() < 0.04:
							press("jump")
						elif rng.randf() < 0.08:
							release("jump")
						if rng.randf() < 0.002:
							s.restart()
							restarts += 1
							bad = _diff(home, _signature(s))
							check(bad == "", "%s ep %d frame %d: a restart in the middle puts everything back" % [sd.id, ep, k], bad)
					await frames(1)
					total += 1
					broke = _watch_frame(s, deep)
					if broke != "":
						broke = "frame %d (cut %d): %s" % [k, cut, broke]
						break
				bot.stop()
				release_all()
				check(broke == "", "%s ep %d" % [sd.id, ep], broke)
				deaths += count[0]
				count[0] = 0
				count[1] = 0
			s.queue_free()
			await frames(2)
	metric("frames", total)
	metric("restarts", restarts)
	metric("deaths", deaths)


## Every ControlRule of every stage fired, then Restart: Nib's speed, gravity, jump and direction rules are back
## as at the first load. Found by the owner on the OPPO (2026-12-19): 016·5 has only fired rules (no base rule), so
## after a death Nib kept the slow walk of the bumps and the stage could no longer be cleared.
func test_restart_resets_nib_controls_after_every_control_rule_fired() -> void:
	var stages := 0
	var rules := 0
	for lv in range(1, 21):
		if not runner.filter.level_ok(lv):
			continue
		for sd: StageDef in WorldRegistry.level_def(lv).stages:
			var s: Stage = (load(sd.scene) as PackedScene).instantiate()
			world.add_child(s)
			await frames(2)
			s.restart()
			await frames(2)
			var home := _controls(s.player)
			var fired := 0
			for t in s.traps():
				if t is ControlRule:
					t.fire(s.player)
					fired += 1
			if fired > 0:
				await frames(int(ceil(60.0 * 2.0)))     # trigger delays
				s.restart()
				await frames(2)
				check(_controls(s.player) == home, "%s: Restart after its %d control rules fired" % [sd.id, fired],
					"%s, at first %s" % [_controls(s.player), home])
				stages += 1
				rules += fired
			s.queue_free()
			await frames(2)
	metric("stages", stages)
	metric("rules", rules)


## ---- Fixtures: the turning box, the ball and the block by themselves -----------------------------------------------

func _room(traps: Array, spawn := Vector2(63, 600), solids: Array[Rect2] = FLOOR) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 900.0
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


func _rot(r: Rect2, steps: Array) -> RotatingBody:
	var b := RotatingBody.new()
	b.name = "R"
	b.rect = r
	b.pivot = r.get_center()
	for d in steps:
		b.steps.append(d)
	return b


func _put(s: Stage, at: Vector2) -> void:
	s.player.global_position = at
	s.player.velocity = Vector2.ZERO


## Dropped on a box that stands or turns at any angle, on its middle, its ends and its corners.
func test_landing_on_a_box_at_every_angle_still_and_turning() -> void:
	runner.timeout_frames = 60 * 60 * 60
	var late := []
	var bad := []
	for w: float in [0.0, 10.0, 24.5, -24.5, 54.5, -54.5]:
		for a in range(-90, 91, 15):
			for size: Vector2 in [Vector2(336, 46), Vector2(330, 330), Vector2(334, 23)]:
				for part: float in [-0.98, -0.6, 0.0, 0.6, 0.98]:
					var b := _rot(Rect2(Vector2(648, 330) - size / 2.0, size), [{"angle": float(a), "time": 0.0}, {"omega": w, "time": 3.0}])
					var s := await _room([b], Vector2(63, 600))
					b.fire(null)
					await frames(2)
					var c := b.corners()
					var lo := minf(minf(c[0].x, c[1].x), minf(c[2].x, c[3].x))
					var hi := maxf(maxf(c[0].x, c[1].x), maxf(c[2].x, c[3].x))
					var top := minf(minf(c[0].y, c[1].y), minf(c[2].y, c[3].y))
					_put(s, Vector2(lerpf(lo, hi, (part + 1.0) / 2.0), top - 30.0))
					var deep := [0]
					var where := "w %s a %d size %s part %s" % [w, a, size, part]
					var falling := 0         # frames in contact with the top while still falling: never landing
					var worst := 0
					for k in 90:
						await frames(1)
						var broke := _watch_frame(s, deep)
						if broke != "":
							bad.append("%s frame %d: %s" % [where, k, broke])
							break
						var push := b.overlap_push(s.player.feet_rect().grow(1.0))
						var flat := push != Vector2.ZERO and push.normalized().y <= -0.75
						falling = falling + 1 if flat and s.player.is_active() and not s.player.is_on_floor() and s.player.velocity.y > 60.0 else 0
						worst = maxi(worst, falling)
					if worst > 3:
						late.append("%s: %d frames" % [where, worst])
					s.free()
	check(bad.is_empty(), "never inside, never flung", "%d: %s" % [bad.size(), bad.slice(0, 6)])
	check(late.is_empty(), "a top that can be stood on is landed on at once", "%d: %s" % [late.size(), late.slice(0, 6)])


## A jump from the middle and from near both ends while the box turns: it comes out, and at its full height.
func test_jump_off_a_turning_box() -> void:
	var bad := []
	for w: float in [0.0, 11.9, -11.9, 24.5, -24.5, 44.0, -44.0]:
		for part: float in [-0.8, 0.0, 0.8]:
			var b := _rot(Rect2(480, 400, 336, 46), [{"omega": w, "time": 0.6}])
			var s := await _room([b], Vector2(648 + part * 168.0, 400))
			await wait_grounded(s.player)
			b.fire(null)
			await frames(20)
			var where := "w %s part %s" % [w, part]
			var y0 := s.player.global_position.y
			if not s.player.has_footing():
				bad.append(where + ": lost his footing while standing")
			var at := s.player.global_position - b.pivot
			var lift := -deg_to_rad(w) * at.x           # upward speed of the floor under him, pt/s
			press("jump")
			var top := y0
			for k in 30:
				await frames(1)
				top = minf(top, s.player.global_position.y)
			release_all()
			# he takes the floor's speed along (the approved platform rule): h = (v + lift)² / 2g, v²/2g = 60 pt
			var want := pow(sqrt(2.0 * 2530.0 * 60.0) + lift, 2.0) / (2.0 * 2530.0)
			# on a floor that outruns the snap he is held, not carried: his own full jump is then enough
			if y0 - top > want + 12.0 or y0 - top < minf(want, 60.0) - 12.0:
				bad.append("%s: rose %.1f, expected about %.1f" % [where, y0 - top, want])
			s.free()
	check(bad.is_empty(), "a jump counts and is neither eaten nor thrown", bad)


## A panel that flips without collision closes around a Nib at any height: he ends above it, below it or crushed, with
## no speed from the flip (020·4: he was thrown out of the room at 28 000 pt/s).
func test_panel_closing_around_nib_at_any_height() -> void:
	runner.timeout_frames = 60 * 60 * 30
	var bad := []
	var ends := {"above": 0, "below": 0, "crushed": 0}
	for part: float in [-0.95, -0.5, 0.0, 0.5, 0.95]:
		for h in range(-60, 100, 4):          # his feet, from the panel's top, as it closes
			var b := _rot(Rect2(480, 400, 336, 45), [{"angle": 180.0, "time": 0.2, "solid": false, "snap": true}])
			var s := await _room([b])
			var died := [0]
			s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] += 1)
			b.fire(null)
			await frames(11)
			_put(s, Vector2(648 + part * 168.0, 400.0 + h - 4.0))
			s.player.velocity.y = 240.0
			var deep := [0]
			for k in 60:
				await frames(1)
				var broke := _watch_frame(s, deep)
				if broke == "" and died[0] == 0 and (s.player.velocity.length() > 700.0 or s.player.global_position.y < 400.0 + h - 60.0):
					broke = "thrown: %s %s" % [s.player.global_position, s.player.velocity]
				if broke != "":
					bad.append("part %s height %d: %s" % [part, h, broke])
					break
			ends["crushed" if died[0] > 0 else ("above" if s.player.global_position.y <= 401.0 else "below")] += 1
			s.free()
	metric("panel_ends", ends)
	check(bad.is_empty(), "out of it, or crushed, never inside or thrown", "%d: %s" % [bad.size(), bad.slice(0, 5)])


## Two boxes that turn towards each other with Nib between, above and below them.
func test_nib_between_two_turning_boxes() -> void:
	runner.timeout_frames = 60 * 60 * 30
	var bad := []
	var deaths := 0
	for w: float in [20.0, 45.0, 90.0]:
		for x in range(560, 740, 12):
			var l := _rot(Rect2(440, 420, 200, 40), [{"omega": w, "time": 4.0}])
			var r := _rot(Rect2(656, 420, 200, 40), [{"omega": -w, "time": 4.0}])
			r.name = "R2"
			var s := await _room([l, r], Vector2(63, 600))
			var died := [0]
			s.player_died.connect(func(_s: Stage, _c: StringName) -> void: died[0] += 1)
			_put(s, Vector2(x, 400))
			l.fire(null)
			r.fire(null)
			var deep := [0]
			for k in 240:
				await frames(1)
				var broke := _watch_frame(s, deep)
				if broke != "":
					bad.append("w %s x %d frame %d: %s" % [w, x, k, broke])
					break
			deaths += died[0]
			s.free()
	metric("between_deaths", deaths)
	check(bad.is_empty(), "pushed out or crushed, never left inside", "%d: %s" % [bad.size(), bad.slice(0, 5)])


## A ball that rises, falls or goes sideways meets Nib from every side.
func test_ball_meets_nib_from_every_side() -> void:
	runner.timeout_frames = 60 * 60 * 30
	var bad := []
	var late := []
	for radius: float in [24.0, 48.0, 96.0]:
		for phase: float in [0.0, 0.15, 0.35, 0.5, 0.65, 0.85]:
			for dx: float in [-1.1, -0.8, -0.4, 0.0, 0.4, 0.8, 1.1]:
				for high: bool in [true, false]:
					var b := BallBody.new()
					b.name = "B"
					b.mode = BallBody.Mode.BOUNCE
					b.center = Vector2(648, 300)
					b.radius = radius
					b.floor_y = 600.0
					b.apex_y = 300.0
					b.period = 1.5
					b.phase = phase
					b.vx = 120.0
					b.range_x = Vector2(300, 1000)
					b.start_on_control = false
					var s := await _room([b])
					_put(s, Vector2(b.pos.x + dx * radius, (b.pos.y - radius - 20.0) if high else 600.0))
					var deep := [0]
					var where := "r %s phase %s dx %s %s" % [radius, phase, dx, "above" if high else "floor"]
					var falling := 0
					for k in 150:
						await frames(1)
						var broke := _watch_frame(s, deep)
						if broke != "":
							bad.append("%s frame %d: %s" % [where, k, broke])
							break
						var f := s.player.feet_rect()
						var on_top := absf(s.player.global_position.x - b.pos.x) < radius * 0.5 and absf(f.end.y - (b.pos.y - radius)) < 4.0
						falling = falling + 1 if on_top and s.player.is_active() and not s.player.has_footing() and s.player.velocity.y - b.velocity.y > 60.0 else 0
						if falling > 4:
							late.append("%s frame %d" % [where, k])
							break
					s.free()
	check(bad.is_empty(), "never left inside the ball", "%d: %s" % [bad.size(), bad.slice(0, 5)])
	check(late.is_empty(), "a ball's top is landed on at once", "%d: %s" % [late.size(), late.slice(0, 5)])


## A Nib who pushes a block off a ledge, jumps at it, stands under it, and Restarts at every moment of it.
func test_push_block_under_random_hands() -> void:
	runner.timeout_frames = 60 * 60 * 30
	var bad := []
	var two: Array[Rect2] = [Rect2(0, 400, 600, 320), Rect2(600, 600, 696, 120)]
	for kind in 4:
		for ep in 12:
			var rng := RandomNumberGenerator.new()
			rng.seed = kind * 100 + ep
			var b := PushBlock.new()
			b.name = "P"
			b.block_rect = Rect2(400, 352, 48, 48)
			b.slide_decel = [0.0, 300.0, 0.0, 0.0][kind]
			b.fall_slide = [0.0, 0.0, 120.0, 0.0][kind]
			b.creep_back = [0.0, 0.0, 0.0, 60.0][kind]
			var b2 := PushBlock.new()
			b2.name = "P2"
			b2.block_rect = Rect2(500, 352, 48, 48)
			var s := await _room([b, b2], Vector2(300, 400), two)
			var deep := [0]
			var left := 0
			for k in 900:
				if left <= 0:
					left = rng.randi_range(5, 60)
					hold_dir(1 if rng.randf() < 0.65 else -1)
				left -= 1
				if rng.randf() < 0.05:
					press("jump")
				elif rng.randf() < 0.1:
					release("jump")
				if rng.randf() < 0.004:
					s.restart()
					if b.offset != Vector2.ZERO or b.body.position != Vector2.ZERO or b.falling or b2.offset != Vector2.ZERO:
						bad.append("kind %d ep %d frame %d: not home after a restart" % [kind, ep, k])
					if not s.player.get_collision_exceptions().is_empty():
						bad.append("kind %d ep %d frame %d: Nib still passes through a block after a restart" % [kind, ep, k])
				await frames(1)
				var broke := _watch_frame(s, deep)
				if broke != "":
					bad.append("kind %d ep %d frame %d: %s" % [kind, ep, k, broke])
					break
			release_all()
			s.free()
			await frames(1)
	check(bad.is_empty(), "the block and Nib stay apart, and a restart puts both back", "%d: %s" % [bad.size(), bad.slice(0, 5)])


## VTC at rest: a blade that waits in a wall shows no point of itself, and a door that a piece covers is drawn behind it
## (016·4 showed six points of saw 2 and the door through the closed niche). Blades in plain sight are a choice (020·5).
func test_nothing_hidden_shows_at_rest() -> void:
	for lv in range(16, 21):
		if not runner.filter.level_ok(lv):
			continue
		for sd: StageDef in WorldRegistry.level_def(lv).stages:
			var s: Stage = (load(sd.scene) as PackedScene).instantiate()
			world.add_child(s)
			await frames(4)
			var solid: Array[Rect2] = []
			for t: RectTerrain in s.find_children("*", "RectTerrain", true, false):
				for r in t.solids:
					solid.append(t.global_transform * r)
			var pieces: Array = s.find_children("*", "BlockVisual", true, false).filter(
					func(n: BlockVisual) -> bool: return n.is_visible_in_tree())
			for b: BlockVisual in pieces:
				solid.append(b.global_transform * b.rect)
			for w: SawBlade in s.find_children("*", "SawBlade", true, false):
				if not w.behind_terrain or not w.disc.visible:
					continue
				var out := 0
				for a in 72:
					var q := w.disc_center() + Vector2.from_angle(a * TAU / 72.0) * (w.radius_now - 0.5)
					if Rect2(0, 0, 1296, 720).has_point(q) and not solid.any(func(r: Rect2) -> bool: return r.has_point(q)):
						out += 1
				eq(out, 0, "%s %s: no part of a waiting blade shows" % [sd.scene.get_file(), w.name])
			for d: ExitDoor in s.find_children("*", "ExitDoor", true, false):
				var box := Rect2(d.global_position + Vector2(-15, -48), Vector2(30, 48))
				for b: BlockVisual in pieces:
					if d.is_visible_in_tree() and (b.global_transform * b.rect).encloses(box):
						check(b.z_index > d.z_index, "%s: the covered door is drawn behind the piece" % sd.scene.get_file())
			s.queue_free()
			await frames(2)
