extends TestSuite
## Batch 19, Level 048 "Seeing Things" (docs/research/batch17_l048_design.md): the mirage pieces (traps/mirage.gd) on a fixture, and stage 048·1
## "Keep Your Distance" on the real stage: the three FAR lies, the second way over every pit, and that the door is reached from every floor.

const Mir := preload("res://traps/mirage.gd")
const SCENE := "res://scenes/stages/l048/s01.tscn"


func after_each() -> void:
	release_all()
	await super()


## A floor with one piece of each kind (true rects), a FAR door, and Nib far from all of them.
func _fixture() -> Stage:
	var s := Stage.new()
	s.spawn_point = Vector2(100, 576)
	s.kill_y = 760.0
	s.baseline_physics = true
	s.view_rect = Rect2(8, 0, 1280, 720)
	s.art_style = &"sunset_mint"
	var t := RectTerrain.new()
	t.name = "Terrain"
	t.solids = [Rect2(0, 576, 1296, 144)] as Array[Rect2]
	t.world_size = Vector2(1296, 720)
	s.add_child(t)
	var far := Mir.new()
	far.name = "Far"
	far.kind = Mir.Kind.FAR
	far.pieces = [Rect2(600, 480, 48, 96)] as Array[Rect2]
	s.add_child(far)
	var near_p := Mir.new()
	near_p.name = "Near"
	near_p.kind = Mir.Kind.NEAR
	near_p.pieces = [Rect2(760, 528, 48, 48)] as Array[Rect2]
	s.add_child(near_p)
	var sl := Mir.new()
	sl.name = "Slide"
	sl.kind = Mir.Kind.SLIDE
	sl.pieces = [Rect2(1040, 528, 48, 48)] as Array[Rect2]
	sl.offset = Vector2(96, 0)
	s.add_child(sl)
	var teeth := Mir.new()
	teeth.name = "Teeth"
	teeth.kind = Mir.Kind.NEAR
	teeth.look = Mir.Look.TEETH
	teeth.pieces = [Rect2(900, 561, 48, 15)] as Array[Rect2]
	s.add_child(teeth)
	var door := ExitDoor.new()
	door.name = "D"
	door.position = Vector2(1220, 576)
	s.add_child(door)
	var md := Mir.new()
	md.name = "FarDoor"
	md.kind = Mir.Kind.FAR
	md.door = NodePath("../D")
	s.add_child(md)
	world.add_child(s)
	await frames(3)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return s


## Puts Nib's feet at x on the floor and lets one physics frame run.
func _at(s: Stage, x: float) -> void:
	s.player.global_position = Vector2(x, 576)
	s.player.velocity = Vector2.ZERO
	await frames(2)


func test_far_piece_is_there_from_afar_and_gone_within_48_one_frame() -> void:
	var s := await _fixture()
	var m := s.get_node("Far") as Mir
	var shape := m.get_node("Piece0").get_child(0) as CollisionShape2D
	check(m.present[0] and not shape.disabled, "far away: the wall is there and solid")
	eq(m.state, TrapBase.State.BEFORE, "nothing has changed yet: BEFORE")
	await _at(s, 540.0)       # middle 540 → distance 60
	check(m.present[0], "at 60 pt it is still there")
	await _at(s, 552.0)       # distance 48: within the radius
	check(not m.present[0] and shape.disabled and not m.get_node("Piece0").visible, "at 48 pt it is gone: not drawn, not solid")
	eq(m.state, TrapBase.State.TRIGGERED, "the first change of the life is the trap's trigger")
	eq(m.trigger_count, 1, "counted once")
	await _at(s, 545.0)       # 55: within the hysteresis band
	check(not m.present[0], "at 55 pt it stays gone (hysteresis 12)")
	await _at(s, 540.0)       # exactly 60
	check(m.present[0] and not shape.disabled, "back at 60 pt")
	eq(m.trigger_count, 1, "coming back is no new trigger")
	s.queue_free()


func test_near_piece_is_there_only_within_96_and_stays_to_108() -> void:
	var s := await _fixture()
	var m := s.get_node("Near") as Mir
	check(not m.present[0], "far away: the stone is not there")
	await _at(s, 650.0)       # middle 650 → distance 110
	check(not m.present[0], "at 110 pt: still not there")
	await _at(s, 664.0)       # 96
	check(m.present[0] and m.get_node("Piece0").visible, "at 96 pt it is there, drawn and solid")
	await _at(s, 655.0)       # 105: in the band
	check(m.present[0], "at 105 pt it stays (hysteresis)")
	await _at(s, 650.0)       # 110 > 108
	check(not m.present[0], "gone again past 108")
	s.queue_free()


func test_slide_picture_moves_from_288_to_96_and_the_body_never_moves() -> void:
	var s := await _fixture()
	var m := s.get_node("Slide") as Mir
	var vis := m.get_node("Piece0").get_child(1) as BlockVisual
	var body := m.get_node("Piece0") as StaticBody2D
	await _at(s, 700.0)       # distance to 1040–1088: 340 → k 1
	near(vis.position.x, 96.0, 0.01, "from 288 pt on the picture stands 96 away")
	check(vis.is_at_rest(), "at k = 1 the picture is at its rest place (joined to the terrain)")
	await _at(s, 848.0)       # 192 → k 0.5
	near(vis.position.x, 48.0, 0.5, "half way at 192 pt")
	check(not vis.is_at_rest(), "on the way the picture is its own block")
	await _at(s, 950.0)       # 90 → k 0
	near(vis.position.x, 0.0, 0.01, "true from 96 pt on")
	eq(body.position, Vector2.ZERO, "the solid body never moved")
	eq(m.state, TrapBase.State.TRIGGERED, "the first motion of the picture is the trigger")
	s.queue_free()


func test_near_teeth_bite_only_while_there() -> void:
	var s := await _fixture()
	var m := s.get_node("Teeth") as Mir
	var hz := m.get_node("Teeth0").get_child(2) as Hazard
	check(not hz.active and not m.get_node("Teeth0").visible, "far away: no teeth, no hazard")
	await _at(s, 806.0)       # 94 from 900
	check(hz.active and m.get_node("Teeth0").visible, "within 96: teeth, and they bite")
	hold_dir(1)
	await until(func() -> bool: return not s.player.is_active(), 90)
	check(not s.player.is_active(), "walking into them kills")
	release_all()
	s.queue_free()


func test_far_door_is_gone_within_48_and_back_at_60() -> void:
	var s := await _fixture()
	var d := s.get_node("D") as ExitDoor
	var m := s.get_node("FarDoor") as Mir
	check(d.visible and d.enabled and m.door_present, "far away: a door in every respect")
	await _at(s, 1157.0)      # door rect 1205–1235: distance 48
	check(not d.visible and not d.enabled and d.mirage_hidden, "within 48: not drawn, takes nobody")
	await _at(s, 1160.0)
	hold_dir(1)
	await frames(16)
	release_all()
	await frames(2)
	check(not d.enabled and s.player.is_active() and s.player.global_position.x > 1205.0, "standing where the door was: nothing happens, no clear", s.player.global_position)
	await _at(s, 1140.0)      # 65 away
	check(d.visible and d.enabled, "back once he is 60 away")
	s.queue_free()


## Walking toward a NEAR piece, and away from a FAR piece: at the frame a piece becomes solid, Nib's collider is clear of it.
func test_a_piece_never_becomes_solid_inside_nib() -> void:
	var s := await _fixture()
	var nm := s.get_node("Near") as Mir
	var fm := s.get_node("Far") as Mir
	var p := s.player
	await _at(s, 560.0)
	hold_dir(1)
	var ok := true
	var was := nm.present[0]
	for k in 120:
		await frames(1)
		if nm.present[0] and not was:
			ok = ok and not p.feet_rect().grow(2.0).intersects(nm.pieces[0])
		was = nm.present[0]
		if p.global_position.x > 720.0:
			break
	check(ok and nm.present[0], "the NEAR stone appears while he is still at least 90 pt away")
	release_all()
	await _at(s, 560.0)       # the FAR wall is gone (40 away); walk left until it returns
	check(not fm.present[0], "the wall is gone this close")
	hold_dir(-1)
	was = false
	ok = true
	for k in 60:
		await frames(1)
		if fm.present[0] and not was:
			ok = ok and not p.feet_rect().grow(2.0).intersects(fm.pieces[0])
		was = fm.present[0]
	check(ok and fm.present[0], "the wall comes back behind him with room to spare")
	release_all()
	s.queue_free()


func test_reset_puts_every_piece_back_to_the_rest_state_at_the_spawn() -> void:
	var s := await _fixture()
	var fm := s.get_node("Far") as Mir
	var nm := s.get_node("Near") as Mir
	var sl := s.get_node("Slide") as Mir
	await _at(s, 552.0)
	check(not fm.present[0], "the wall went")
	await _at(s, 700.0)
	check(nm.present[0], "the stone is there")
	s.reset_stage()
	s.player.global_position = s.spawn_point       # what the respawn does next
	await frames(2)
	check(fm.present[0] and not nm.present[0] and is_equal_approx(sl.k, 1.0), "after the reset: the picture of the spawn point")
	for m: TrapBase in [fm, nm, sl]:
		eq(m.state, TrapBase.State.BEFORE, "%s BEFORE after the reset" % m.name)
		eq(m.live_tween_count(), 0, "%s has no tween" % m.name)
	s.queue_free()


func test_check_syntax_knows_shown_and_gone() -> void:
	eq(SolutionBot.check_syntax(PackedStringArray(["shown N1", "gone F2"])).size(), 0, "shown NAME / gone NAME parse")
	eq(SolutionBot.check_syntax(PackedStringArray(["shown", "gone a b"])).size(), 2, "they need exactly one name")


## ---- 048·1 on the real stage ----

func _stage() -> Array:
	var s := await add_stage(SCENE)
	await until(func() -> bool: return s.player.is_active() and s.player.input_enabled, 120)
	return [s, SolutionBot.new(get_tree(), s)]


func _sol() -> PackedStringArray:
	return QaSpec.solution(WorldRegistry.level_def(48).stages[0])


func _lines(txt: String) -> PackedStringArray:
	return PackedStringArray(txt.split("|"))


func test_048_1_the_second_way_over_the_wall_the_step_and_onto_its_top() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var w1 := s.get_node("W1") as Mir
	# up the step S1, a jump at the wall's top: it goes under him, he comes down on the floor behind it
	var r := await bot.run(_lines("dir r|to 320|jump 2|grounded|dir 0|wait 6|jump 2|dir r|grounded|dir 0|wait 2"))
	check(r.failed_at < 0 and bot.deaths == 0, "the hop from the step does not kill", r)
	check(not w1.present[0] and s.player.global_position.x > 440.0 and s.player.is_on_floor(), "he comes down behind where the wall was (on the floor or the first rung)", s.player.global_position)
	var again := SolutionBot.new(get_tree(), s)
	var sol := _sol()
	r = await again.run(sol.slice(sol.find("to 658")))
	check(r.ok, "and the rest of the stage clears from there", r)


func test_048_1_the_slabs_are_the_second_way_over_each_pit() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var u2 := s.get_node("U2") as Mir
	# pit 1 over the slab U1 from the two rungs, drop at its end onto the middle floor; pit 2 over the slab U2 from the next two rungs: its FAR part
	# goes 48 before his feet, and the way on is a jump down from the real part's edge onto the far floor
	var r := await bot.run(_lines("dir r|to 290|jump 2|grounded|to 484|dir 0|wait 3|jump 2|wait 20|grounded|jump 2|dir r|wait 12|dir 0|grounded|to 556|jump 2|grounded|"
		+ "dir r|grounded|wait 4|to 772|dir 0|wait 3|jump 2|wait 20|grounded|jump 2|dir r|wait 12|dir 0|grounded|to 844|jump 2|grounded|to 992|jump 2|grounded|to 1196|dir 0|clear"))
	check(r.ok and bot.deaths == 0, "over both slabs to the door", r)
	check(u2.trigger_count > 0, "the second slab's FAR part went on the way")


func test_048_1_from_every_floor_the_door_is_reached() -> void:
	var sol := _sol()
	for start: Array in [["floor A", "to 658"], ["floor B", "to 1018"], ["floor C", "to 1196"]]:
		var pair := await _stage()
		var s: Stage = pair[0]
		var bot: SolutionBot = pair[1]
		var head := sol.slice(0, sol.find(start[1]))
		if not head.is_empty():
			await bot.run(head + PackedStringArray(["dir 0", "wait 20"]))
		check(bot.deaths == 0, "%s: reached alive" % start[0])
		var r := await SolutionBot.new(get_tree(), s).run(sol.slice(sol.find(start[1])))
		check(r.ok, "%s: from here the door is reached" % start[0], r)
		s.queue_free()
		await frames(2)


func test_048_1_a_far_floor_lie_goes_48_before_the_edge_on_his_side() -> void:
	var pair := await _stage()
	var s: Stage = pair[0]
	var bot: SolutionBot = pair[1]
	var f1 := s.get_node("F1") as Mir
	await bot.run(_lines("dir r|to 290|jump 2|grounded|to 616|dir 0|wait 4"))
	check(f1.present[0], "at 616 the lie is still a floor")
	await bot.run(_lines("to 628|dir 0|wait 2"))
	check(not f1.present[0] and s.player.is_active() and s.player.is_on_floor(), "at 628 it is gone and he stands on real floor, 44 pt from the edge")
	metric("048_1_f1_goes_at_x", 624)
