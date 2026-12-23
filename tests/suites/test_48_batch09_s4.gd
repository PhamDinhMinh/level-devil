extends TestSuite
## Batch 09, Level 037·4: a hill (MovingBlock.polys) that runs into Nib when only his soles touch it, and the row of teeth that a hill pulls along.


func after_each() -> void:
	release_all()
	Game.art_style = &"bright_hills"
	await super()


## Before the fix the way out "aside" was minus infinity here, and Nib was put at (nan, nan).
func test_soles_only() -> void:
	var b := MovingBlock.new()
	b.name = "Low"
	b.polys = [PackedVector2Array([Vector2(600, 480), Vector2(640, 440), Vector2(760, 440), Vector2(800, 480)])] as Array[PackedVector2Array]
	b.crush = false
	b.carry_x = false
	var s := Stage.new()
	s.spawn_point = Vector2(120, 480)
	s.kill_y = 900.0
	s.baseline_physics = true
	s.view_rect = Stage.REF_VIEW
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 480, 1296, 240)] as Array[Rect2]
	s.add_child(t)
	s.add_child(b)
	world.add_child(s)
	await frames(6)
	for dx: float in [5.0, -5.0]:
		s.player.global_position = Vector2(700, 440.4)
		b._press_polys(s.player, Vector2(dx, 0), false)
		var at := s.player.global_position
		check(at.is_finite(), "dx %d: he is somewhere (%s)" % [dx, at])
		near(at.x, 700.0, 0.5, "dx %d: not pushed aside" % dx)
		near(at.y, 440.0, 0.3, "dx %d: set on its top" % dx)


## The row waits under the second hill's old place, comes back at the heel of the third hill and is gone at the end.
func test_teeth_at_the_heel() -> void:
	var s: Stage = (load("res://scenes/stages/l037/s04.tscn") as PackedScene).instantiate()
	world.add_child(s)
	await frames(6)
	var hill := s.get_node("HillC") as MovingBlock
	var teeth := s.get_node("TeethB") as HiddenSpikes
	var heel := s.get_node("Heel") as MovingBlock
	hill._hold_hit[0] = true
	hill.fire(null)
	var worst := 0.0
	var n := 0
	for i in 400:
		await get_tree().physics_frame
		if heel.state == TrapBase.State.TRIGGERED and heel.offset.y == 0.0 and heel.offset.x > 6.0 and heel.offset.x < 290.0:
			var foot := hill.current_rect().position.x
			worst = maxf(worst, absf(foot - (teeth.global_position.x + teeth.spikes_pos.x + 96.0)))
			n += 1
		if heel.state == TrapBase.State.AFTER:
			break
	check(n > 40, "the row is pulled for %d frames" % n)
	check(worst <= 6.0, "it keeps to the hill's foot (worst %.1f)" % worst)
	near(teeth.position.y, 16.0, 0.1, "at the end it is under the floor")
	s.restart()
	await frames(3)
	near(teeth.position.x, 0.0, 0.1, "and back in its place in the next life")
	check(teeth.hazard.active, "with its teeth out")
