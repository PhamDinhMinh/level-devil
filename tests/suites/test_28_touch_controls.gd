extends TestSuite
## Phase 4.1.1 Final Touch Controls Review (docs/WORLD_01_TOUCH_CONTROLS_REVIEW.md).
## The Sunset Mint touch buttons and their touch zones follow the reference game, measured on the
## OPPO: buttons 174 × 72 pt, 60 pt in from the play edges, Left–Right gap 60, bottoms 30 pt above
## the play bottom; each button owns a full-height band (Left / Right split in the middle of their
## gap, Right / Jump split 208 pt past the Right button). Checked here with real screen-touch
## events: placement on every common aspect ratio, safe area, HUD buttons kept out of the zones,
## multi-touch, slides, restart and focus loss, and Level 005 stages 2 and 5 (W01-002 flip lines)
## cleared by the solution routes played on the touch buttons. Physics is not touched.

const ASPECTS := {"4:3": 4.0 / 3.0, "16:10": 1.6, "16:9": 16.0 / 9.0, "18:9": 2.0, "19.5:9": 19.5 / 9.0,
	"20:9": 20.0 / 9.0, "21:9": 21.0 / 9.0}
## Reference buttons in play pt (OPPO 1600 × 720: play area x 160–1440 = 1280 pt at 1 px per pt).
const REF_LEFT := Rect2(59, 618, 174, 72)
const REF_RIGHT := Rect2(293, 618, 174, 72)
const REF_JUMP := Rect2(1046, 618, 174, 72)
const REF_SPLIT_LR := 263.0      ## measured 264–268 px − 160 (± 2)
const REF_SPLIT_RJ := 675.0      ## measured 830 Right, 840 Jump (± 5)


static func canvas_for(aspect: float) -> Vector2:
	var base := Vector2(844, 390)
	return Vector2(390.0 * aspect, 390.0) if aspect >= base.x / base.y else Vector2(844.0, 844.0 / aspect)


## A TouchControls laid out like the HUD does for a REF stage on `canvas`.
func _controls(canvas: Vector2, safe := Rect2()) -> TouchControls:
	var tc := TouchControls.new()
	world.add_child(tc)
	await frames(1)
	tc.size = canvas
	tc.safe = safe
	var f := Stage.fit_view(Stage.REF_VIEW, canvas)
	tc.set_sunset(true, f.screen, float(f.zoom))
	return tc


## Canvas rect -> play pt (the 1280 × 720 view).
func _pt(r: Rect2, tc: TouchControls) -> Rect2:
	return Rect2((r.position - tc.play.position) / tc.play_k, r.size / tc.play_k)


func test_layout_matches_the_reference_on_the_oppo() -> void:
	var tc := await _controls(canvas_for(1600.0 / 720.0))
	var got := {}
	for a in ["move_left", "move_right", "jump"]:
		got[a] = _pt(tc.buttons[a], tc)
	var ref := {"move_left": REF_LEFT, "move_right": REF_RIGHT, "jump": REF_JUMP}
	for a in ref:
		var g: Rect2 = got[a]
		var r: Rect2 = ref[a]
		check(absf(g.position.x - r.position.x) <= 1.5 and absf(g.position.y - r.position.y) <= 1.5, "%s at the reference position (±1 pt)" % a, [g, r])
		check(g.size.is_equal_approx(r.size), "%s has the reference size 174 × 72" % a, g)
	var l: Rect2 = got.move_left
	var r2: Rect2 = got.move_right
	near(r2.position.x - l.end.x, 60.0, 1.5, "Left–Right gap 60 pt")
	near(720.0 - l.end.y, 30.0, 0.5, "bottom margin 30 pt")
	near(1280.0 - (got.jump as Rect2).end.x, 60.0, 1.5, "Jump 60 pt from the play edge (± 1)")
	check(l.position.y >= 580.0, "buttons stay under the control line", l)
	# Zones: full height, side by side, the whole canvas width, reference splits.
	var zl: Rect2 = tc.zones.move_left
	var zr: Rect2 = tc.zones.move_right
	var zj: Rect2 = tc.zones.jump
	for z in [zl, zr, zj]:
		check(is_equal_approx(z.position.y, 0.0) and is_equal_approx(z.size.y, tc.size.y), "a zone runs the full screen height", z)
	check(is_equal_approx(zl.position.x, 0.0) and is_equal_approx(zj.end.x, tc.size.x), "zones reach both screen edges")
	check(is_equal_approx(zl.end.x, zr.position.x) and is_equal_approx(zr.end.x, zj.position.x), "zones touch without overlap or holes")
	near((zr.position.x - tc.play.position.x) / tc.play_k, REF_SPLIT_LR, 2.0, "Left / Right split as measured")
	near((zj.position.x - tc.play.position.x) / tc.play_k, REF_SPLIT_RJ, 5.0, "Right / Jump split as measured")
	metric("oppo_layout_pt", {"buttons": got, "split_lr": (zr.position.x - tc.play.position.x) / tc.play_k, "split_rj": (zj.position.x - tc.play.position.x) / tc.play_k})


func test_layout_on_common_aspects() -> void:
	var rows := {}
	for k in ASPECTS:
		var cv := canvas_for(ASPECTS[k])
		var tc := await _controls(cv)
		var f := Stage.fit_view(Stage.REF_VIEW, cv)
		var row := {}
		for a in tc.buttons:
			var r: Rect2 = tc.buttons[a]
			var p := _pt(r, tc)
			row[a] = p
			check(Rect2(Vector2.ZERO, cv).encloses(r), "%s: %s is on screen" % [k, a], r)
			check(p.position.y >= 580.0 - 0.01, "%s: %s stays under the control line (never over Nib, the door or a floor)" % [k, a], p)
			check((tc.zones[a] as Rect2).encloses(r), "%s: %s lies inside its own zone" % [k, a])
			near(cv.y - r.end.y, 30.0 * tc.play_k, 0.01, "%s: %s 30 pt above the screen bottom" % [k, a])
		# Side distance: 60 pt in from the play edge like the reference, but never further from the
		# screen edge than on the reference phone (219 / 720 of the height): the brick margins of
		# very wide screens do not push the buttons inwards.
		var edge := 219.0 / 720.0 * cv.y
		var lx := (tc.buttons.move_left as Rect2).position.x
		var jx := cv.x - (tc.buttons.jump as Rect2).end.x
		near(lx, minf((f.screen as Rect2).position.x + 60.0 * tc.play_k, edge), 0.01, "%s: Left side distance" % k)
		near(jx, lx, 0.01, "%s: Jump mirrors Left" % k)
		check(lx <= edge + 0.01, "%s: not pushed in further than on the OPPO" % k, [lx, edge])
		var w := 0.0
		for a in tc.zones:
			w += (tc.zones[a] as Rect2).size.x
		near(w, cv.x, 0.01, "%s: the zones cover the screen width once" % k)
		row["left_edge_share_of_width"] = snappedf(lx / cv.x, 0.001)
		row["left_edge_share_of_height"] = snappedf(lx / cv.y, 0.001)
		row["bottom_share_of_height"] = snappedf((cv.y - (tc.buttons.move_left as Rect2).end.y) / cv.y, 0.001)
		rows[k] = row
		tc.queue_free()
	metric("aspects_pt", rows)


func test_safe_area_and_handedness() -> void:
	var cv := canvas_for(1600.0 / 720.0)
	# A cutout deeper than the play margin plus 60 pt pushes the cluster in; the reference phone's
	# 56 px cutout (30 canvas units) does not.
	var tc := await _controls(cv, Rect2(30, 0, 0, 0))
	near(_pt(tc.buttons.move_left, tc).position.x, REF_LEFT.position.x, 0.5, "OPPO cutout (56 px) does not move the buttons")
	tc.queue_free()
	var deep := Rect2(200, 0, 200, 0)
	tc = await _controls(cv, deep)
	check((tc.buttons.move_left as Rect2).position.x >= deep.position.x - 0.01, "Left is kept out of a deep cutout", tc.buttons.move_left)
	check((tc.buttons.jump as Rect2).end.x <= cv.x - deep.size.x + 0.01, "Jump is kept out of a deep cutout", tc.buttons.jump)
	tc.queue_free()
	Settings.set_value("controls/handedness", "left", false)
	tc = await _controls(cv)
	var j := _pt(tc.buttons.jump, tc)
	var l := _pt(tc.buttons.move_left, tc)
	var r := _pt(tc.buttons.move_right, tc)
	near(j.position.x, 60.0, 1.5, "left-handed: Jump 60 pt from the left play edge (± 1)")
	near(r.end.x, 1220.0, 1.5, "left-handed: Right 60 pt from the right play edge (± 1)")
	check(l.end.x < r.position.x, "left-handed: Left stays left of Right")
	check((tc.zones.jump as Rect2).position.x == 0.0 and (tc.zones.move_right as Rect2).end.x == cv.x, "left-handed: zones mirrored")
	tc.queue_free()
	Settings.set_value("controls/handedness", "right", false)
	for pct in [80, 130]:
		Settings.set_value("controls/button_size", pct, false)
		tc = await _controls(cv)
		var p := _pt(tc.buttons.move_left, tc)
		check(p.position.y >= 580.0 - 0.01 and p.end.y <= 720.0 - 30.0 + 0.01, "size %d %%: under the control line, 30 pt bottom margin" % pct, p)
		check((tc.zones.move_right as Rect2).end.x <= (tc.buttons.jump as Rect2).position.x + 0.01, "size %d %%: Right zone ends before the Jump button" % pct)
		tc.queue_free()
	Settings.set_value("controls/button_size", 100, false)


func _state() -> Array:
	return [Input.is_action_pressed("move_left"), Input.is_action_pressed("move_right"), Input.is_action_pressed("jump")]


func test_multitouch_slides_and_edges() -> void:
	var tc := await _controls(canvas_for(1600.0 / 720.0))
	var L := (tc.buttons.move_left as Rect2).get_center()
	var R := (tc.buttons.move_right as Rect2).get_center()
	var J := (tc.buttons.jump as Rect2).get_center()
	# Hold Right, tap Jump with a second thumb, release Jump: Right stays held.
	touch(0, R, true)
	touch(1, J, true)
	eq(_state(), [false, true, true], "Right held + Jump pressed together")
	touch(1, J, false)
	eq(_state(), [false, true, false], "releasing Jump keeps Right")
	# Slide Right -> Left without lifting.
	drag(0, L)
	eq(_state(), [true, false, false], "a thumb sliding from Right to Left switches direction")
	# Slide off the button upward and past the screen edge: still the same band.
	drag(0, Vector2(L.x, 40.0))
	eq(_state(), [true, false, false], "sliding up out of the button keeps Left")
	drag(0, Vector2(-30.0, L.y))
	eq(_state(), [true, false, false], "sliding past the screen edge keeps Left")
	# Slide into the Jump band: movement stops, no jump; back into Right: moves again.
	drag(0, J)
	eq(_state(), [false, false, false], "a move thumb sliding into the Jump band stops and does not jump")
	drag(0, R)
	eq(_state(), [false, true, false], "sliding back into Right moves again")
	# Second thumb on the opposite direction, then lift one: the other stays.
	touch(1, L, true)
	eq(_state(), [true, true, false], "both directions held (the player stands still)")
	touch(0, R, false)
	eq(_state(), [true, false, false], "lifting Right keeps the other thumb's Left")
	touch(1, L, false)
	eq(_state(), [false, false, false], "all thumbs lifted: nothing held")
	# A Jump thumb never turns into movement.
	touch(2, J, true)
	drag(2, R)
	eq(_state(), [false, false, true], "a Jump thumb sliding onto Right stays Jump")
	touch(2, R, false)
	# Edges: just inside the zone boundaries, and far from the drawn buttons.
	var zr: Rect2 = tc.zones.move_right
	for c in [[Vector2(zr.position.x - 1.0, 300), [true, false, false], "1 unit left of the Left/Right split"],
			[Vector2(zr.position.x + 1.0, 300), [false, true, false], "1 unit right of the Left/Right split"],
			[Vector2(zr.end.x - 1.0, 700.0 * tc.play_k), [false, true, false], "just before the Right/Jump split"],
			[Vector2(zr.end.x + 1.0, 5), [false, false, true], "just past the Right/Jump split, top of the screen"],
			[Vector2(2, tc.size.y - 1), [true, false, false], "bottom-left screen corner"],
			[Vector2(tc.size.x - 2, tc.size.y - 1), [false, false, true], "bottom-right screen corner"]]:
		touch(3, c[0], true)
		eq(_state(), c[1], "touch %s" % c[2])
		touch(3, c[0], false)
	# Quick tap: pressed then released, nothing left behind.
	touch(4, R, true)
	touch(4, R, false)
	eq(_state(), [false, false, false], "a quick tap leaves nothing held")
	tc.queue_free()


func test_hud_buttons_keep_their_touches_and_retry_counts() -> void:
	var r := await add_runner(1, 1)
	await frames(3)
	var tc := r.hud.touch
	check(tc.sunset and not tc.zones.is_empty(), "REF stage: zone layout active")
	for b: Control in [r.hud.pause_btn, r.hud.restart_btn]:
		var c := b.get_global_rect().get_center()
		touch(0, c, true)
		eq(_state(), [false, false, false], "%s: the zones leave the HUD button alone" % b.name)
		touch(0, c, false)
		await frames(1)
	get_tree().paused = false
	for m in r._modals.duplicate():
		r._close_modal(m)
	await frames(2)
	# Tap to retry (Auto Retry off) also from a move zone.
	r.stage.waiting_for_retry = true
	touch(0, (tc.buttons.move_left as Rect2).get_center(), true)
	check(not r.stage.waiting_for_retry, "a touch on the controls confirms Tap to Retry")
	touch(0, Vector2.ZERO, false)


func test_restart_keeps_a_held_direction_and_focus_loss_drops_touches() -> void:
	var r := await add_runner(1, 1)
	await frames(3)
	var tc := r.hud.touch
	var R := (tc.buttons.move_right as Rect2).get_center()
	var J := (tc.buttons.jump as Rect2).get_center()
	touch(0, R, true)
	touch(1, J, true)
	await frames(2)
	r.restart_stage()
	await frames(1)
	eq(_state(), [false, true, false], "after Restart Stage a held Right still moves; a held Jump does not re-fire")
	var x0 := r.stage.player.global_position.x
	await frames(20)
	check(r.stage.player.global_position.x > x0 + 5.0, "Nib walks right after the restart while the thumb stays down")
	touch(1, J, false)
	touch(0, R, false)
	eq(_state(), [false, false, false], "lifting both thumbs releases everything")
	touch(0, R, true)
	tc.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	Game.release_all_inputs()
	eq(_state(), [false, false, false], "focus loss: nothing stays held")
	check(tc.pressed_actions().is_empty(), "focus loss: the controls forget the touch (its release never arrives)")
	touch(0, R, false)


## Plays a stage's solution on the touch controls: one thumb for movement (slides between Left
## and Right, lifts for none), another for Jump. Same commands and timing as SolutionBot.
class TouchBot extends SolutionBot:
	var suite: TestSuite
	var tc: TouchControls
	var _move := 0
	var _jump := false
	var slides := 0

	func _set_buttons(b: int) -> void:
		if b == _move:
			return
		var pos: Vector2 = (tc.buttons.move_right if b > 0 else tc.buttons.move_left).get_center() if b != 0 else Vector2.ZERO
		if b == 0:
			suite.touch(0, Vector2.ZERO, false)
		elif _move == 0:
			suite.touch(0, pos, true)
		else:
			suite.drag(0, pos)
			slides += 1
		_move = b

	func _press_jump(on: bool) -> void:
		if on == _jump:
			return
		suite.touch(1, (tc.buttons.jump as Rect2).get_center(), on)
		_jump = on


func test_w01002_level_005_flip_stages_clear_on_touch() -> void:
	var out := {}
	complete_levels_before(5)
	for i in [2, 5]:
		var r := await add_runner(5, i)
		await frames(3)
		var sd: StageDef = WorldRegistry.level_def(5).stages[i - 1]
		var bot := TouchBot.new(get_tree(), r.stage)
		bot.suite = self
		bot.tc = r.hud.touch
		var rule := r.stage.find_children("*", "ControlRule", true, false)
		check(not rule.is_empty() and (rule[0] as ControlRule).flip_velocity, "005·%d: flip lines in force" % i)
		var res: Dictionary = await bot.run(sd.solution)
		check(res.ok, "005·%d: the solution clears on the touch buttons (flip lines, reversed controls)" % i, res)
		check(bot.slides >= 1, "005·%d: the route slides the move thumb across at least one flip" % i, bot.slides)
		out["005_%d" % i] = {"ok": res.ok, "frames": res.frames, "thumb_slides": bot.slides}
		r.queue_free()
		await frames(2)
	metric("w01002_touch", out)
