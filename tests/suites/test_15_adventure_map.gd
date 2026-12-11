extends TestSuite
## Phase 3 Adventure Map runtime (docs/ADVENTURE_MAP_RUNTIME.md): data integrity (10 × 20 nodes,
## 200 unique levels), node states from the save, camera bounds / overscroll, every node
## reachable inside the safe area at 6 aspect ratios, HUD arrows never over the gate / boss,
## Level Card placement, input (tap / drag / wheel / keys), progression, cleanup.

const ASPECTS := {
	"4:3": Vector2(844, 633), "16:10": Vector2(844, 528), "16:9": Vector2(844, 475),
	"19.5:9": Vector2(844, 390), "21:9": Vector2(910, 390), "22:9": Vector2(954, 390),
}


func _map(order: int, vp := Vector2.ZERO, focus := 0) -> AdventureMap:
	Nav.params = {"world": order, "focus_level": focus}
	Nav.current = &"adventure_map"
	var m: AdventureMap = (load("res://scenes/map/adventure_map.tscn") as PackedScene).instantiate()
	m.viewport_override = vp
	world.add_child(m)
	await frames(2)
	return m


func _complete(level: int) -> void:
	var e: Dictionary = SaveService._entry(level)
	e["completed"] = true
	e["stages_done"] = 5
	SaveService.data["current_level"] = maxi(SaveService.current_level(), level + 1)


## ---- data --------------------------------------------------------------------------------

func test_map_json_has_10_worlds_200_unique_levels() -> void:
	var d := WorldRegistry.map_data()
	check(d.ok, "map data parsed", d.get("errors"))
	eq(d.worlds.size(), 10, "10 worlds")
	var seen := {}
	for o in d.worlds:
		var w: Dictionary = d.worlds[o]
		var wd := WorldRegistry.world_by_order(o)
		eq(w.nodes.size(), 20, "world %d has 20 nodes" % o)
		eq(w.first_level, wd.first_level, "world %d first level matches WorldDef" % o)
		for n in w.nodes:
			check(not seen.has(n.level), "level %d appears once" % n.level)
			seen[n.level] = true
			check(Rect2(Vector2.ZERO, AdventureMap.MAP_SIZE).has_point(n.pos), "L%d inside the map canvas" % n.level)
			check(wd.contains_level(n.level), "L%d belongs to world %d" % [n.level, o])
		eq(w.nodes[-1].type, "boss", "world %d: level 20 is the boss" % o)
		check(w.path.size() > 10, "world %d path sampled" % o)
		eq(w.chests.size(), 3, "world %d has 3 chests" % o)
		check(w.gate != Vector2.ZERO, "world %d has a gate" % o)
	eq(seen.size(), 200, "200 unique level ids")
	for lv in range(1, 201):
		if not seen.has(lv):
			check(false, "level %d missing" % lv)


func test_no_overlapping_hit_areas() -> void:
	var d := WorldRegistry.map_data()
	var min_gap := INF
	for o in d.worlds:
		var ns: Array = d.worlds[o].nodes
		for i in ns.size():
			for j in range(i + 1, ns.size()):
				var ri := 34.0 if ns[i].type == "boss" else 28.0
				var rj := 34.0 if ns[j].type == "boss" else 28.0
				var gap: float = ns[i].pos.distance_to(ns[j].pos) - ri - rj
				min_gap = minf(min_gap, gap)
				if gap < 0:
					check(false, "W%d L%d / L%d hit areas overlap" % [o, ns[i].level, ns[j].level], gap)
	metric("min_node_hit_gap_pt", min_gap)
	check(min_gap >= 0.0, "no two node hit areas overlap", min_gap)


## ---- states ------------------------------------------------------------------------------

func test_node_states_from_save() -> void:
	eq(NodeState.of(1), "current", "fresh: L1 current")
	eq(NodeState.of(2), "locked", "fresh: L2 locked")
	eq(NodeState.of(20, true), "boss_locked", "fresh: W01 boss locked")
	eq(NodeState.of(21), "locked", "fresh: W02 L21 locked")
	eq(NodeState.of(999), "unavailable", "L999 not in any world → unavailable")
	SaveService.complete_stage(1, 2, 5)
	eq(NodeState.of(1), "in_progress", "2 stages done → in progress")
	for i in range(3, 6):
		SaveService.complete_stage(1, i, 5)
	eq(NodeState.of(1), "completed", "L1 completed")
	eq(NodeState.of(2), "current", "L2 unlocked with content → current")
	var g := guard_level()
	complete_levels_before(g)
	eq(NodeState.of(g), "coming_soon", "guard level unlocked but no content → coming soon")
	check(not NodeState.playable("coming_soon"), "coming soon not playable")
	check(NodeState.opens_card("coming_soon"), "coming soon opens the card")
	check(not NodeState.opens_card("locked"), "locked does not open the card")
	for s in NodeState.ALL:
		check(s in ["unavailable", "locked", "boss_locked", "coming_soon", "completed", "in_progress", "current", "boss", "unlocked"], "known state " + s)


func test_map_nodes_render_every_state() -> void:
	var m := await _map(1)
	eq(m.nodes.size(), 20, "20 nodes built")
	eq(m.node_of(1).state, "current", "L1 current on the map")
	eq(m.node_of(20).state, "boss_locked", "boss locked")
	check(m.node_of(20).is_boss and m.node_of(20).radius() > m.node_of(1).radius(), "boss badge larger")
	for n in m.nodes:
		check(n.state in NodeState.ALL, "L%d has a valid state" % n.level)
	eq(m.markers.gate_state, "locked", "gate locked")
	for lv in m.markers.chests:
		eq(m.markers.chest_states[lv], "locked", "chest %d locked" % lv)


func test_world_unlock_rule_and_locked_overlay() -> void:
	var m := await _map(9)
	eq(m.world_state, "locked", "W09 locked on a fresh save")
	check(m.lock_panel != null, "locked overlay shown")
	var lr := Rect2(m.lock_panel.position, m.lock_panel.size)
	check(m.safe_rect().encloses(lr), "W09 locked notice inside the safe area", lr)
	check(not lr.intersects(m.clear_rect()), "W09 locked notice stays out of the node area (bottom HUD band)", lr)
	check(not lr.intersects(Rect2(m.worlds_btn.position, m.worlds_btn.size)), "notice clear of WORLDS")
	check(not m.play_btn.visible, "no PLAY on a locked world")
	check((m.lock_panel.find_child("Reason", true, false) as Label).text.contains("08"), "reason names World 08")


## ---- camera ------------------------------------------------------------------------------

func test_overscroll_never_reveals_empty_background() -> void:
	for o in range(1, 11):
		var m := await _map(o, Vector2(844, 390))
		var lim := m.cam_limits()
		var vp := m.vp_size()
		var view_min := Rect2(lim.position, vp)
		var view_max := Rect2(lim.end, vp)
		check(m.art_rect.encloses(view_min), "W%02d top-left limit inside the art" % o, [m.art_rect, view_min])
		check(m.art_rect.encloses(view_max), "W%02d bottom-right limit inside the art" % o, [m.art_rect, view_max])
		check(m.overscroll.x <= 64 and m.overscroll.y <= 64, "W%02d overscroll ≤ 64 pt" % o, m.overscroll)
		m.set_cam(Vector2(-10000, -10000))
		eq(m.cam, lim.position, "W%02d camera clamps low" % o)
		m.set_cam(Vector2(10000, 10000))
		eq(m.cam, lim.end, "W%02d camera clamps high" % o)
		m.queue_free()
		await frames(1)


func test_every_node_reachable_in_safe_area_all_aspects() -> void:
	var worst := {}
	for a in ASPECTS:
		for o in range(1, 11):
			var m := await _map(o, ASPECTS[a])
			var sr := m.safe_rect()
			var area := Rect2(sr.position.x, sr.position.y + AdventureMap.HUD_TOP, sr.size.x,
				sr.size.y - AdventureMap.HUD_TOP - AdventureMap.HUD_BOTTOM)
			for n in m.nodes:
				m.set_cam(m.cam_for(n.position))
				var r := m.map_to_screen_rect(n.bounds())
				if not area.encloses(r):
					check(false, "%s W%02d L%d visible clear of the HUD" % [a, o, n.level], [r, area])
			# first & last node specifically
			for lv in [m.nodes[0].level, m.nodes[-1].level]:
				var n := m.node_of(lv)
				m.set_cam(m.cam_for(n.position))
				check(area.encloses(m.map_to_screen_rect(n.bounds())), "%s W%02d first/last node L%d in safe area" % [a, o, lv])
			m.queue_free()
			await frames(1)
		worst[a] = true
	metric("aspects_checked", worst.keys())


func test_w05_boss_inside_right_inset() -> void:
	var m := await _map(5)
	var boss := m.node_of(100)
	m.set_cam(m.cam_for(boss.position))
	var r := m.map_to_screen_rect(boss.bounds())
	check(r.end.x <= m.safe_rect().end.x, "W05 boss inside the right inset", [r.end.x, m.safe_rect().end.x])
	m.set_cam(Vector2(10000, m.cam.y))
	r = m.map_to_screen_rect(boss.bounds())
	check(r.end.x <= m.safe_rect().end.x, "W05 boss inside the right inset at max scroll", r.end.x)


func test_next_arrow_never_covers_gate_or_boss() -> void:
	for o in [3, 5, 10, 1, 8]:
		var m := await _map(o)
		var targets: Array[Rect2] = [m.markers.gate_rect(), m.nodes[-1].bounds()]
		var xs := [m.cam_limits().position.x, m.cam_limits().end.x, (m.cam_limits().position.x + m.cam_limits().end.x) / 2.0]
		var ys := [m.cam_limits().position.y, m.cam_limits().end.y, (m.cam_limits().position.y + m.cam_limits().end.y) / 2.0]
		for x in xs:
			for y in ys:
				m.set_cam(Vector2(x, y))
				for b in [m.next_btn, m.prev_btn]:
					if not b.visible:
						continue
					var br := Rect2(b.position, b.size)
					for t in targets:
						check(not br.intersects(m.map_to_screen_rect(t)), "W%02d arrow %s clear of gate/boss at %s" % [o, b.name, Vector2(x, y)])
					for n in m.nodes:
						check(not br.intersects(m.map_to_screen_rect(n.bounds())), "W%02d arrow %s clear of L%d" % [o, b.name, n.level])
		check(not m.prev_btn.visible if o == 1 else true, "W01 has no Prev arrow")
		check(not m.next_btn.visible if o == 10 else true, "W10 has no Next arrow")
		m.queue_free()
		await frames(1)


func test_auto_focus_current_level_and_recenter() -> void:
	SaveService.complete_stage(1, 2, 5)
	var m := await _map(1)
	var cur := m.node_of(1)
	check(m.clear_rect().grow(1).encloses(m.map_to_screen_rect(cur.bounds())) or m.cam == m.clamp_cam(m.cam_for(cur.position)),
		"camera starts on the current level")
	eq(m.cam, m.cam_for(cur.position), "focused on L1")
	m.set_cam(Vector2(10000, 10000))
	Settings.set_value("gameplay/reduced_motion", true, false)
	m.recenter()
	eq(m.cam, m.cam_for(cur.position), "recenter returns to the current level")
	Settings.set_value("gameplay/reduced_motion", false, false)
	m.set_cam(Vector2(10000, 10000))
	m.recenter()
	await until(func() -> bool: return not m.has_target, 240)
	check(m.cam.distance_to(m.cam_for(cur.position)) < 1.0, "animated recenter arrives")


## ---- input -------------------------------------------------------------------------------

func test_drag_pans_and_tap_selects() -> void:
	var m := await _map(1, Vector2(844, 390))
	m.set_cam(Vector2(0, 100))
	var c0 := m.cam
	touch(0, Vector2(500, 200), true)
	for i in range(1, 11):
		drag(0, Vector2(500 - i * 20, 200))
		await frames(1)
	near(m.cam.x, c0.x + 200, 1.0, "drag 200 pt left → camera +200")
	touch(0, Vector2(300, 200), false)
	await frames(1)
	check(m.velocity.x > 0.0 and m.velocity.length() <= AdventureMap.MAX_FLING, "release keeps a capped fling", m.velocity)
	await frames(90)
	check(m.velocity == Vector2.ZERO, "inertia decays to a stop", m.velocity)
	check(m.cam.x > c0.x + 200 and m.cam.x <= m.cam_limits().end.x, "fling moved further, within limits", m.cam.x)
	check(m.card == null, "a drag never selects")
	m.velocity = Vector2.ZERO
	var n := m.node_of(1)
	m.set_cam(m.cam_for(n.position))
	var sp := m.map_to_screen(n.position)
	touch(0, sp, true)
	await frames(1)
	# A second finger while the first is down is ignored (no pinch, no extra tap).
	touch(1, Vector2(420, 380), true)
	touch(1, Vector2(420, 380), false)
	await frames(1)
	touch(0, sp + Vector2(3, 2), false)
	await frames(2)
	check(m.selected == n, "tap selects L1 (second finger ignored)")
	check(m.card != null and m.card.visible, "Level Card open")


func test_wheel_and_keyboard() -> void:
	var m := await _map(1)
	m.set_cam(Vector2(200, 100))
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_DOWN
	e.pressed = true
	e.shift_pressed = true
	e.position = Vector2(400, 200)
	Input.parse_input_event(e)
	await frames(2)
	near(m.cam.x, 260, 0.5, "shift+wheel pans horizontally")
	m.deselect()
	send_action("ui_right", true)
	send_action("ui_right", false)
	await frames(2)
	check(m.selected != null, "keyboard selects a node")
	eq(m.selected.level, 1, "first selectable node = L1 (others locked)")


func test_locked_node_tap_shakes_and_toasts() -> void:
	var m := await _map(1)
	m.select(m.node_of(5))
	await frames(2)
	check(m.card == null, "locked node opens no card")
	check(m._toast != null and m._toast.text().length() > 0, "toast explains why")


func test_chest_and_gate_are_visual_only() -> void:
	var m := await _map(1)
	var before: String = JSON.stringify(SaveService.data)
	m._on_chest(5)
	m._on_gate()
	await frames(2)
	eq(JSON.stringify(SaveService.data), before, "chest / gate taps change no progress")
	_complete(5)
	m.refresh_states()
	eq(m.markers.chest_states[5], "claimable", "chest shows claimable after its level")
	m._on_chest(5)
	eq(JSON.stringify(SaveService.data).contains("\"chests\":[]"), true, "chest not claimed (unreleased feature)")


## ---- Level Card --------------------------------------------------------------------------

func test_level_card_placement_never_covers_node_or_hud() -> void:
	for a in ["19.5:9", "16:9", "21:9", "4:3"]:
		for o in [1, 8]:
			# Unlock the world's levels so every node opens a card (fixture, not real progress).
			for lv in range(1, o * 20):
				_complete(lv)
			var m := await _map(o, ASPECTS[a])
			Settings.set_value("gameplay/reduced_motion", true, false)
			for n in m.nodes:
				if not NodeState.opens_card(n.state):
					continue
				m.set_cam(m.cam_for(n.position))
				m.select(n)
				await frames(1)
				if m.card == null or not m.card.visible:
					check(false, "%s W%02d L%d card visible" % [a, o, n.level])
					continue
				var cr := m.card_rect()
				check(m.safe_rect().encloses(cr), "%s W%02d L%d card inside safe area" % [a, o, n.level], cr)
				check(not cr.intersects(m.map_to_screen_rect(n.bounds())), "%s W%02d L%d card does not cover the node" % [a, o, n.level])
				check(not m._hits_hud(cr), "%s W%02d L%d card clear of HUD" % [a, o, n.level])
				m.deselect()
			Settings.set_value("gameplay/reduced_motion", false, false)
			m.queue_free()
			await frames(1)
			SaveService.reset_progress()


## Phase 3 known issue (roadmap): on dense paths the card could cover the player marker or a
## neighbour node. Placement now prefers a spot clear of both and may cover one only when no
## spot beside the node is clear. Counts every case over 4 aspects × 2 worlds.
func test_level_card_avoids_neighbours_and_marker() -> void:
	var total := 0
	var covered := 0
	var where: Array = []
	for a in ["19.5:9", "16:9", "21:9", "4:3"]:
		for o in [1, 8]:
			for lv in range(1, o * 20):
				_complete(lv)
			var m := await _map(o, ASPECTS[a])
			Settings.set_value("gameplay/reduced_motion", true, false)
			for n in m.nodes:
				if not NodeState.opens_card(n.state):
					continue
				m.set_cam(m.cam_for(n.position))
				m.select(n)
				await frames(1)
				if m.card == null or not m.card.visible:
					continue
				total += 1
				var cr := m.card_rect()
				for r in m.card_soft_obstacles(n):
					if cr.intersects(r):
						covered += 1
						where.append("%s W%02d L%d" % [a, o, n.level])
						break
				m.deselect()
			Settings.set_value("gameplay/reduced_motion", false, false)
			m.queue_free()
			await frames(1)
			SaveService.reset_progress()
	metric("card_cases", total)
	metric("card_covers_neighbour_or_marker", covered)
	metric("card_cover_cases", where)
	check(total > 100, "enough card placements measured", total)
	# Phase 3 placement covered a neighbour or the marker in 157 / 160 cases. On 4:3 a clear spot
	# always exists now; on 19.5:9 / 21:9 (≈ 390 pt tall) the 157 pt card often has no clear spot
	# beside the node (Phase 4.1: compact card for short screens).
	check(covered * 2 < total, "card covers a neighbour or the marker in under half the cases", "%d / %d" % [covered, total])
	check(not where.any(func(w: String) -> bool: return w.begins_with("4:3")), "4:3 never covers a neighbour or the marker", where)


func test_level_card_content_is_real() -> void:
	SaveService.complete_stage(1, 2, 5)
	SaveService.record_death(1)
	var m := await _map(1)
	m.select(m.node_of(1))
	await frames(2)
	var c := m.card
	check(c != null, "card")
	check((c.find_child("Title", true, false) as Label).text.contains("001"), "level number")
	var bars := c.find_child("StageBars", true, false)
	eq((bars.get_child(0) as ColorRect).color, UiTheme.C.green, "stage 1 done")
	eq((bars.get_child(2) as ColorRect).color, UiTheme.C.gold, "stage 3 next")
	check(c.action_btn.get_meta("label_text").contains("3"), "CONTINUE · STAGE 3")
	check(not c.action_btn.disabled, "playable")
	var txt := ""
	for l in c.find_children("*", "Label", true, false):
		txt += (l as Label).text + " "
	check(not txt.to_lower().contains("star") and not txt.to_lower().contains("coin"), "no stars / currency")
	m.deselect()
	eq(m.card, null, "close")


func test_back_closes_card_before_leaving_map() -> void:
	var m := await _map(1)
	m.select(m.node_of(1))
	await frames(1)
	m.on_back()
	check(m.card == null, "Back closes the card")
	check(not Nav.busy, "and does not navigate yet")


## ---- progression & completion ------------------------------------------------------------

func test_just_completed_focuses_next_and_toasts() -> void:
	for i in range(1, 6):
		SaveService.complete_stage(1, i, 5)
	Nav.params = {"world": 1, "focus_level": 1, "just_completed": 1}
	Nav.current = &"adventure_map"
	var m: AdventureMap = (load("res://scenes/map/adventure_map.tscn") as PackedScene).instantiate()
	world.add_child(m)
	await frames(3)
	eq(m.cam, m.cam_for(m.node_of(2).position), "focus moves to the unlocked Level 002")
	check(m._toast != null and m._toast.text().contains("002"), "unlock toast names Level 002")
	eq(m.node_of(1).state, "completed", "L1 completed")
	eq(m.node_of(2).state, "current", "L2 current (has content)")


func test_world_complete_screen_fixture() -> void:
	# Fixture only: never produced by real play in Phase 3 (W01 boss has no content).
	for lv in range(1, 21):
		_complete(lv)
	SaveService.data["levels"]["7"]["deaths"] = 4
	var m := await _map(1)
	var wc := m.show_world_complete()
	await frames(2)
	check(wc != null and m.top_modal() is WorldComplete, "World Complete modal")
	check((wc.find_child("Stats", true, false) as Label).text.contains("20 / 20"), "20 / 20 levels")
	check((wc.find_child("Stats", true, false) as Label).text.contains("4"), "world deaths")
	check((wc.find_child("Next", true, false) as Label).text.contains("02"), "names World 02")
	wc.continue_btn.pressed.emit()
	await frames(2)
	eq(m.modal_count(), 0, "Continue closes it")
	await until(func() -> bool: return not Nav.busy, 120)
	SaveService.reset_progress()


func test_level_complete_offers_map_and_coming_soon_next() -> void:
	var lc := LevelComplete.new().setup(1, 3, 61000, 2)
	world.add_child(lc)
	await frames(1)
	check(lc.find_child("BackToMap", true, false) != null, "Back to Map button")
	check(lc.next_btn.text == tr("card.coming_soon"), "Next shows Coming Soon when Level 002 has no content")


## ---- animation & cleanup -----------------------------------------------------------------

func test_animations_respect_reduced_motion_and_clean_up() -> void:
	var m := await _map(1)
	var n := m.node_of(1)
	m.select(n)
	check(n.pop_tween != null and n.pop_tween.is_valid(), "selection pop tween runs")
	await frames(20)
	check(not n.pop_tween.is_valid() or not n.pop_tween.is_running(), "pop tween finished (no infinite tween)")
	m.deselect()
	Settings.set_value("gameplay/reduced_motion", true, false)
	m.select(n)
	check(n.pop_tween == null or not n.pop_tween.is_valid(), "no tween with Reduced Motion")
	check(not NibMascot.motion_allowed(), "Nib idle off with Reduced Motion")
	Settings.set_value("gameplay/reduced_motion", false, false)
	Settings.set_value("graphics/map_animation", false, false)
	check(not NibMascot.motion_allowed(), "Map Animation OFF stops idle / pulse")
	Settings.set_value("graphics/map_animation", true, false)
	var tw := get_tree().get_processed_tweens().size()
	check(tw <= 1, "no tweens left running", tw)


func test_map_open_close_cycles_do_not_leak() -> void:
	var m := await _map(1)
	m.queue_free()
	await frames(3)
	var o0 := Performance.get_monitor(Performance.OBJECT_COUNT)
	for i in 20:
		var mm := await _map(1 + i % 10)
		mm.select(mm.node_of(mm.nodes[0].level))
		mm.queue_free()
		await frames(2)
	await frames(5)
	var o1 := Performance.get_monitor(Performance.OBJECT_COUNT)
	metric("map_cycle_objects_delta", o1 - o0)
	check(o1 - o0 <= 30, "20 map builds leave no objects behind", o1 - o0)


func test_locale_switch_rebuilds_hud_live() -> void:
	var m := await _map(1)
	var en_txt: String = m.worlds_btn.get_meta("label_text")
	Settings.set_value("language/locale", "vi", false)
	await frames(2)
	check(is_instance_valid(m) and m.worlds_btn.get_meta("label_text") != en_txt, "HUD switched to Vietnamese without reload")
	eq(m.nodes.size(), 20, "map kept")
	Settings.set_value("language/locale", "en", false)


func test_resize_keeps_view_centre_and_focus_loss_drops_touch() -> void:
	var m := await _map(1, Vector2(844, 390))
	m.set_cam(Vector2(400, 200))
	var centre := m.cam + Vector2(422, 195)
	# A transient portrait size (seen on Android when resuming) must not lose the position.
	m.viewport_override = Vector2(390, 844)
	m._on_resized()
	m.viewport_override = Vector2(844, 390)
	m._on_resized()
	eq(m.cam, Vector2(400, 200), "camera back where it was after a transient resize")
	check(m.map_to_screen(centre).distance_to(Vector2(422, 195)) < 1.0, "same map point centred")
	touch(0, Vector2(500, 200), true)
	await frames(1)
	m._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	eq(m._touch_index, -1, "focus loss drops the touch in progress")
	drag(0, Vector2(300, 200))
	await frames(1)
	eq(m.cam, Vector2(400, 200), "a stale drag after focus loss does not move the map")


## Found on device: an arrow hidden because it overlapped a node stranded the player on that map.
## Arrows now slide along their edge to a free spot; at the opening camera position every world
## must offer its Prev / Next arrows, and the locked banner must show its whole reason.
func test_world_arrows_available_and_banner_untrimmed() -> void:
	var hidden := 0
	for o in range(1, 11):
		var m := await _map(o, Vector2(866, 390))
		if o > 1:
			var fp := m.map_to_screen(m.data.start_flag)
			var sr := m.safe_rect()
			check(fp.y - 22.0 >= sr.position.y + AdventureMap.HUD_TOP and fp.y + 22.0 <= sr.end.y - AdventureMap.HUD_BOTTOM,
				"W%02d start flag opens clear of the HUD bands" % o, fp)
		if o < 10:
			check(m.next_btn.visible, "W%02d: Next arrow available at the opening position" % o)
		if o > 1:
			check(m.prev_btn.visible, "W%02d: Prev arrow available at the opening position" % o)
		var l := m.cam_limits()
		for k in 9:
			m.set_cam(l.position + l.size * Vector2(float(k % 3) / 2.0, float(k / 3) / 2.0))
			if o < 10 and not m.next_btn.visible:
				hidden += 1
		if m.lock_panel:
			var reason := m.lock_panel.find_child("Reason", true, false) as Label
			var natural := reason.get_theme_font("font").get_string_size(reason.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
				reason.get_theme_font_size("font_size")).x
			check(reason.size.x >= natural, "W%02d locked reason not trimmed" % o, [reason.size.x, natural])
		m.queue_free()
		await frames(1)
	metric("next_arrow_hidden_positions_of_81", hidden)


## Board 43 (Phase 4.1 M6): screens under 400 pt tall get the 272 × 64 compact card with real data,
## a flat 48 × 48 action tile and no close button; it sits 12 pt above the node (or below) and
## never covers it. Taller screens keep the full card.
func test_compact_level_card_on_short_screens() -> void:
	SaveService.complete_stage(1, 2, 5)
	var m := await _map(1, Vector2(844, 390))
	m.select(m.node_of(1))
	await frames(2)
	var c := m.card
	check(c != null and c.compact, "844 × 390 uses the compact card")
	eq(c.size, LevelCard.COMPACT_SIZE, "compact card is 272 × 64")
	check(c.close_btn == null, "no close button (tap outside closes)")
	eq((c.find_child("Title", true, false) as Label).text, "001", "level badge")
	eq((c.find_child("Status", true, false) as Label).text, tr("card.compact.progress") % [2, 3], "2/5 · resume S3")
	var bars := c.find_child("StageBars", true, false)
	eq(bars.get_child_count(), 5, "5 pips")
	eq((bars.get_child(0) as ColorRect).custom_minimum_size, Vector2(16, 6), "pips are 16 × 6")
	eq((bars.get_child(2) as ColorRect).color, UiTheme.C.gold, "stage 3 next")
	eq(c.action_btn.custom_minimum_size, Vector2(48, 48), "48 × 48 play tile")
	check(c.action_btn.get_meta("label_text").contains("3"), "action keeps the full wording (CONTINUE · STAGE 3)")
	var sb := c.action_btn.get_theme_stylebox("normal") as StyleBoxFlat
	check(sb.border_width_bottom == 0 and sb.shadow_size == 0, "flat play tile: no border, no shadow")
	var nb := m.map_to_screen_rect(m.node_of(1).bounds())
	check(not m.card_rect().intersects(nb), "compact card never covers its node")
	check(m.safe_rect().encloses(m.card_rect()), "compact card inside the safe area")
	m.deselect()
	m.queue_free()
	await frames(1)
	var big := await _map(1, Vector2(1024, 768))
	big.select(big.node_of(1))
	await frames(2)
	check(big.card != null and not big.card.compact, "1024 × 768 keeps the full card")
