extends TestSuite
## Batch 09, Level 038 part B: the ball ring as a ring of saws (BallRing.saws, harmless_balls, own_spin, ghosts), and the part itself.


func after_each() -> void:
	release_all()
	await super()


func _stage(nodes: Array, spawn := Vector2(200, 576)) -> Stage:
	var s := Stage.new()
	s.spawn_point = spawn
	s.kill_y = 780.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 576, 1296, 144)] as Array[Rect2]
	s.add_child(t)
	for n in nodes:
		s.add_child(n)
	world.add_child(s)
	await frames(4)
	return s


## Four balls: right (real), left (harmless), top and bottom (ghosts). It rests until it fires.
func _ring(center: Vector2) -> BallRing:
	var r := BallRing.new()
	r.name = "Wheel"
	r.center = center
	r.radius = 96.0
	r.ball_radius = 20.0
	r.spin = 0.0
	r.saws = true
	r.slots = [0.0, 180.0, 270.0, 90.0] as Array[float]
	r.harmless_balls = [1] as Array[int]
	r.ghosts = [2, 3] as Array[int]
	r.ghost_radius = 28.0
	r.ghost_distance = 88.0
	r.own_spin = 9.0
	var c: Array[Dictionary] = [{"spin": -30.0}]
	r.changes = c
	return r


func _back(s: Stage) -> void:
	await until(func() -> bool: return not s.player.is_active(), 10)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled and not s.player.has_running_sequence(), 300)


func test_options_are_off_by_default() -> void:
	var r := BallRing.new()
	r.center = Vector2(900, 240)
	await _stage([r])
	check(r.balls.all(func(b: SawDisc) -> bool: return b.visible and b.art.cog and not b.harmless and b.hazard.active), "eight cogs, all seen, all deadly")
	await frames(10)
	near(r.balls[0].art.rotation, 0.0, 0.0001, "they do not turn on themselves")


func test_harmless_ball_does_nothing_and_stands_still() -> void:
	var r := _ring(Vector2(320, 558))      # its left ball is at x 224
	var s := await _stage([r])
	check(not r.balls[1].art.cog and r.balls[1].visible, "it looks like a saw")
	hold_dir(1)
	await until(func() -> bool: return s.player.global_position.x > 280.0, 60)
	check(s.player.is_active() and s.player.global_position.x > 280.0, "he walks through it")
	near(r.balls[1].art.rotation, 0.0, 0.0001, "it does not turn on itself")
	check(absf(r.balls[0].art.rotation) > 1.0, "the real one does")
	await until(func() -> bool: return not s.player.is_active(), 120)
	check(not s.player.is_active() and s.player.global_position.x > 370.0, "and the real one kills him (x %.0f)" % s.player.global_position.x)
	eq(r.told, -1, "a death on a saw he can see tells nothing more")


func test_ghost_shows_itself_when_it_has_killed_until_the_ring_starts() -> void:
	var r := _ring(Vector2(320, 470))      # its lower ghost is at (320, 558)
	var s := await _stage([r])
	check(not r.balls[2].visible and not r.balls[3].visible and r.balls[3].hazard.active, "ghosts are not seen, and kill")
	near(r.ball_at(3).distance_to(r.center), 88.0, 0.01, "at their own distance")
	hold_dir(1)
	await until(func() -> bool: return not s.player.is_active(), 60)
	check(not s.player.is_active(), "he dies of what he cannot see")
	release_all()
	await frames(1)
	check(r.balls[3].visible and not r.balls[2].visible, "the one that did it is seen, the other is not")
	await _back(s)
	check(r.balls[3].visible, "it is still there when he comes back")
	r.fire(null)
	check(not r.balls[3].visible and r.balls[3].hazard.active, "it goes when the ring starts, and still kills")
	await frames(30)
	near(r.angle, -15.0, 1.1, "the ring turns, 30 degrees a second to the left")


func test_restart_forgets_the_ghost() -> void:
	var r := _ring(Vector2(320, 470))
	var s := await _stage([r])
	hold_dir(1)
	await until(func() -> bool: return not s.player.is_active(), 60)
	release_all()
	await _back(s)
	check(r.balls[3].visible, "seen after the death")
	s.restart()
	await frames(4)
	check(not r.balls[3].visible, "gone after a Restart")


func test_another_death_does_not_show_a_ghost() -> void:
	var r := _ring(Vector2(900, 240))
	var s := await _stage([r])
	s.player.die(&"hazard")
	await frames(2)
	eq(r.told, -1, "nothing near him")
	check(not r.balls[2].visible and not r.balls[3].visible, "nothing shown")


## Part B of the stage itself: in every life his first step off the flat top starts the ring, from the same place. The stage has no flags (owner,
## 2026-12-24): each death sends him back to the very beginning; the test puts him on the flat top again.
func test_ring_of_part_b_starts_the_same_in_every_life() -> void:
	var s := (load("res://scenes/stages/l038/s01.tscn") as PackedScene).instantiate() as Stage
	world.add_child(s)
	await frames(4)
	var ring := s.get_node("BRing") as BallRing
	check(s.traps().all(func(t: TrapBase) -> bool: return not t is Checkpoint), "no flag anywhere")
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	for life in 2:
		s.player.global_position = Vector2(900, 119)
		await frames(20)
		near(ring.angle, 0.0, 0.001, "life %d: it rests while he stands on the flat top" % (life + 1))
		hold_dir(1)
		await until(func() -> bool: return ring.angle != 0.0, 30)
		check(s.player.global_position.x < 924.0, "life %d: and starts with his first step (x %.0f)" % [life + 1, s.player.global_position.x])
		await until(func() -> bool: return not s.player.is_active(), 120)
		check(not s.player.is_active() and s.player.global_position.y < 400.0, "life %d: straight on he dies in the gap (y %.0f)" % [life + 1, s.player.global_position.y])
		check(ring.told in ring.ghosts, "life %d: which shows itself" % (life + 1))
		release_all()
		await _back(s)
		near(s.player.global_position.x, s.spawn_point.x, 1.0, "he comes back at the very beginning")
