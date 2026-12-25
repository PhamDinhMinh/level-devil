extends Node
## Debug trace of a bot solution on one stage (fixed 60 fps, real input via SolutionBot):
##   godot --headless --path . res://tools/levels/trace_solution.tscn --fixed-fps 60 -- \
##     --stage=1,5 [--solution="to 50|hop|to 125"] [--every=10] [--inputs=1] [--pause_at=F]
## --inputs prints the bot's real input changes as a QaPlay script (device replay of the route), ending
## with a wait up to the frame the run ended, so the replay holds its last inputs until the exit.
## Prints the player's feet position every N frames (--every, default 10) and the result; "flipped" marks a
## reversed gravity (then the position is the top of the body); --dbg=1 adds the velocity and the floor normal;
## --events=1 prints every trap that fires and every shell that launches, lands or goes off, with its frame and place.
## --walkers=1 adds every Walker's place (and size). --saws=1 adds each visible saw blade's centre and radius. --sand=1 adds every bed of sand (Batch 17).
## Without --solution the StageDef's own solution is used.

var _embers := 0   ## Embers collected in the current life.


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1]
	var ls := String(args.get("stage", "1,1")).split(",")
	var def := WorldRegistry.level_def(int(ls[0]))
	var sd: StageDef = def.stages[int(ls[1]) - 1]
	var lines := PackedStringArray(String(args.solution).split("|")) if args.has("solution") else sd.solution
	Settings.set_value("gameplay/auto_retry", true, false)
	var s: Stage = (load(sd.scene) as PackedScene).instantiate()
	add_child(s)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var every := int(args.get("every", "10"))
	if every > 0:
		_tick(s, every)
	if args.has("inputs"):
		_inputs()
	if args.has("pause_at"):
		_pause_at(s, int(args.pause_at), float(args.get("pause_s", "0.6")))
	s.player.died.connect(func(c: StringName) -> void:
		print("DIED cause=%s f%d at (%.1f, %.1f)" % [c, Engine.get_physics_frames(), s.player.global_position.x, s.player.global_position.y]))
	if args.has("events"):
		_events(s)
	for t in s.traps():
		if t is Pickup:
			(t as Pickup).collected.connect(func(_p: Pickup) -> void: _embers += 1)
	s.respawned.connect(func(_s: Stage, _ms: float) -> void: _embers = 0)
	var bot := SolutionBot.new(get_tree(), s)
	var r := await bot.run(lines)
	if args.has("inputs"):
		# Final line: hold the last inputs until the frame the run ended (a single "press right"
		# route would otherwise be released by the replay tail long before the exit).
		var tail := Engine.get_physics_frames() - _in_last
		print("INPUTS ", "|".join(_in_out + (PackedStringArray(["wait %.3f" % (tail / 60.0)]) if tail > 0 else PackedStringArray())))
	var p := s.player
	print("RESULT ok=%s cleared=%s deaths=%d failed_at=%d (%s) reason=%s frames=%d feet=(%.1f, %.1f) embers=%d/%d" % [r.ok, r.cleared,
		bot.deaths, r.failed_at, lines[r.failed_at] if r.failed_at >= 0 else "-", r.reason, r.frames, p.global_position.x, p.global_position.y,
		_embers, s.pickups_total()])
	get_tree().quit()


func _events(s: Stage) -> void:
	for t in s.traps():
		t.triggered.connect(func(x: TrapBase) -> void:
			print("      f%d %s fires, Nib (%.0f, %.0f)" % [Engine.get_physics_frames(), x.name, s.player.global_position.x, s.player.global_position.y]))
		if t is Shells:
			for sig: StringName in [&"launched", &"landed", &"burst"]:
				t.connect(sig, func(x: Shells, i: int) -> void:
					print("      f%d %s[%d] %s (%.0f, %.0f)" % [Engine.get_physics_frames(), x.name, i, sig, x.shells[i].pos.x, x.shells[i].pos.y]))


func _tick(s: Stage, every: int) -> void:
	while true:
		for k in every:
			await get_tree().physics_frame
		var p := s.player
		var extra := ""
		for d in s.find_children("*", "PuppetDoor", true, false):
			extra += " door=(%.1f, %.1f)" % [(d as PuppetDoor).feet().x, (d as PuppetDoor).feet().y]
		if p.grav_sign < 0:
			extra += " flipped"
		if OS.get_cmdline_user_args().has("--saws=1"):
			for sb in s.find_children("*", "SawBlade", true, false):
				var b := sb as SawBlade
				if b.disc.visible:
					extra += " %s=(%.0f, %.0f r%.0f)" % [b.name, b.disc_center().x, b.disc_center().y, b.radius_now]
		if OS.get_cmdline_user_args().has("--walkers=1"):
			for w: Walker in s.find_children("*", "Walker", true, false):
				if not w.gone and absf(w.at.x - p.global_position.x) < 260.0:
					extra += " %s=(%.0f, %.0f%s)" % [w.name, w.at.x, w.at.y + w._lift, "" if w.size == w.rect.size else ", %.0f" % w.size.y]
		for sh in s.find_children("*", "Shells", true, false):      # homing missiles: always worth seeing
			for one in (sh as Shells).shells:
				if one.phase == Shells.Phase.CHASE or one.phase == Shells.Phase.HANG:
					extra += " %s=(%.0f, %.0f)" % [sh.name, one.pos.x, one.pos.y]
		if OS.get_cmdline_user_args().has("--sand=1"):      # Batch 17 (Level 046): every bed of sand: surface, is he in it, how deep, is its floor on
			for sb in s.find_children("*", "SandBed", true, false):
				var b := sb as SandBed
				extra += " %s=(lv %.0f%s d%.1f%s)" % [b.name, b.level, " IN" if b.inside else "", b.depth, "" if b.support.collision_layer != 0 else " off"]
		if OS.get_cmdline_user_args().has("--dead=1"):      # Batch 20 (Level 049): the ghosts and the stone Nibs
			for t in s.traps():
				if t is Ghost and (t as Ghost).art.visible:
					extra += " %s=(%.0f, %.0f %s)" % [t.name, (t as Ghost).feet.x, (t as Ghost).feet.y, (t as Ghost).moment()]
				if t is StoneLives:
					for q in (t as StoneLives).stones:
						extra += " stone=(%.0f, %.0f%s)" % [q.feet.x, q.feet.y, "" if q.t < 0.0 else " to %.0f" % q.to.x]
		if OS.get_cmdline_user_args().has("--dbg=1"):
			extra += " v=(%.0f, %.0f) up=(%.0f, %.0f) rot=%.2f" % [p.velocity.x, p.velocity.y, p.up_direction.x, p.up_direction.y, p.global_rotation]
			if p.is_on_floor():
				extra += " fn=(%.2f, %.2f)" % [p.get_floor_normal().x, p.get_floor_normal().y]
		print("   f%-5d (%.1f, %.1f) floor=%s%s%s" % [Engine.get_physics_frames(), p.global_position.x, p.global_position.y, p.is_on_floor(), "" if p.body_scale == Vector2.ONE else " s=(%.2f,%.2f)" % [p.body_scale.x, p.body_scale.y], extra])


var _in_out := PackedStringArray()
var _in_last := 0


func _inputs() -> void:
	var names := {"move_left": "left", "move_right": "right", "jump": "space"}
	var held := {}
	var out := _in_out
	_in_last = Engine.get_physics_frames()
	while true:
		await get_tree().physics_frame
		for a in names:
			var on := Input.is_action_pressed(a)
			if on == held.get(a, false):
				continue
			held[a] = on
			var f := Engine.get_physics_frames()
			if f > _in_last:
				out.append("wait %.3f" % ((f - _in_last) / 60.0))
				_in_last = f
			out.append(("press " if on else "release ") + String(names[a]))
		print("INPUTS ", "|".join(out))


## Pauses the tree at physics frame F for pause_s seconds (pause/resume regression probe).
func _pause_at(s: Stage, f: int, sec: float) -> void:
	s.process_mode = Node.PROCESS_MODE_PAUSABLE
	while Engine.get_physics_frames() < f:
		await get_tree().physics_frame
	print("PAUSE f%d at (%.1f, %.1f)" % [Engine.get_physics_frames(), s.player.global_position.x, s.player.global_position.y])
	get_tree().paused = true
	await get_tree().create_timer(sec, true, false, true).timeout
	get_tree().paused = false
	print("RESUME at (%.1f, %.1f)" % [s.player.global_position.x, s.player.global_position.y])
