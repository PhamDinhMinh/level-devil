class_name TrapCatalog
extends RefCounted
## Every implemented trap type: script, library number (docs/TRAP_LIBRARY.md, 0 = variant),
## gameplay tags (docs/LEVEL_SCHEMA.md §Tags) and the minimum difficulty tier it should appear at
## (docs/DIFFICULTY_SYSTEM.md). Validators and the similarity checker read this table; the
## human-readable version is docs/TRAP_CATALOG.md. Adding a trap = add its script + one entry.

const TRAPS := {
	&"nervous_floor": {"script": "res://traps/nervous_floor.gd", "library": 0, "min_tier": 1,
		"tags": ["floor", "fake_danger", "tutorial"]},
	&"collapsing_floor": {"script": "res://traps/collapsing_floor.gd", "library": 5, "min_tier": 1,
		"tags": ["floor", "drop", "proximity"]},
	&"hidden_spikes": {"script": "res://traps/hidden_spikes.gd", "library": 1, "min_tier": 2,
		"tags": ["spikes", "hidden", "proximity"]},
	&"moving_exit": {"script": "res://traps/moving_exit.gd", "library": 15, "min_tier": 2,
		"tags": ["exit", "relocate"]},
	&"fake_exit": {"script": "res://traps/fake_exit.gd", "library": 14, "min_tier": 3,
		"tags": ["exit", "fake", "chain"]},
	&"sliding_hazard": {"script": "res://traps/sliding_hazard.gd", "library": 4, "min_tier": 2,
		"tags": ["spikes", "relocate", "reactive"]},
	&"shifting_gap": {"script": "res://traps/shifting_gap.gd", "library": 0, "min_tier": 2,
		"tags": ["floor", "pit", "relocate", "proximity"]},
	# Default min tier stays D3. Conditional exception (Design Gate 2026-12-10, L001 s04 only):
	# D2 is allowed when the stage carries the tag "tier_exception", the wave is slower than the
	# run (WAVE_SPEED) and the stage has an honest rest tile. Never lowers the default.
	&"collapse_wave": {"script": "res://traps/collapse_wave.gd", "library": 23, "min_tier": 3,
		"exception_tier": 2, "tags": ["floor", "drop", "chase", "pressure"]},
	&"fake_floor": {"script": "res://traps/fake_floor.gd", "library": 6, "min_tier": 2,
		"tags": ["floor", "fake", "hidden"]},
	&"falling_block": {"script": "res://traps/falling_block.gd", "library": 9, "min_tier": 2,
		"tags": ["ceiling", "drop", "bait"]},
	&"falling_spikes": {"script": "res://traps/falling_block.gd", "library": 3, "min_tier": 3,
		"tags": ["ceiling", "spikes", "drop", "bait"]},
	&"disappearing_platform": {"script": "res://traps/disappearing_platform.gd", "library": 11, "min_tier": 2,
		"tags": ["platform", "timed", "tell"]},
	# Batch 1 engine foundation (Phase 4.1).
	&"moving_block": {"script": "res://traps/moving_block.gd", "library": 0, "min_tier": 2,
		"tags": ["block", "push", "carry", "crush", "sequence", "relocate"]},
	&"hidden_platform": {"script": "res://traps/hidden_platform.gd", "library": 0, "min_tier": 2,
		"tags": ["platform", "hidden", "reveal"]},
	&"pickup": {"script": "res://traps/pickup.gd", "library": 0, "min_tier": 1,
		"tags": ["pickup", "bait", "meaning"]},
	&"control_rule": {"script": "res://traps/control_rule.gd", "library": 0, "min_tier": 3,
		"tags": ["controls", "reverse", "remap", "jump_strength"]},
	# Batch 2 engine components (Phase 4.2, user brief 2026-12-15 §5).
	&"first_input": {"script": "res://traps/first_input.gd", "library": 0, "min_tier": 2,
		"tags": ["chain", "start", "timed"]},
	&"spring_trap": {"script": "res://traps/spring_trap.gd", "library": 0, "min_tier": 2,
		"tags": ["spring", "launch", "relocate", "sequence", "fake"]},
	&"teleporter": {"script": "res://traps/teleporter.gd", "library": 0, "min_tier": 2,
		"tags": ["teleport", "relocate", "sequence"]},
	&"body_dome": {"script": "res://traps/body_dome.gd", "library": 0, "min_tier": 3,
		"tags": ["body", "size", "timed"]},
	&"puppet_door": {"script": "res://traps/puppet_door.gd", "library": 0, "min_tier": 3,
		"tags": ["exit", "controls", "puppet"]},
	# Batch 3 engine components (Phase 4.3, reference L11–L12). Flight is a ControlRule mode.
	&"saw_blade": {"script": "res://traps/saw_blade.gd", "library": 0, "min_tier": 2,
		"tags": ["saw", "chase", "relocate", "size", "hidden", "carry", "reactive"]},
	&"bumper": {"script": "res://traps/bumper.gd", "library": 0, "min_tier": 2,
		"tags": ["bumper", "controls", "chain", "harmless"]},
	# Batch 4 engine components (Phase 4.4, reference L17, L18, L20).
	&"ball_body": {"script": "res://traps/ball_body.gd", "library": 0, "min_tier": 3,
		"tags": ["ball", "crush", "carry", "timed", "chase"]},
	&"push_block": {"script": "res://traps/push_block.gd", "library": 0, "min_tier": 3,
		"tags": ["pushable", "crush", "relocate", "chain"]},
	&"rotating_body": {"script": "res://traps/rotating_body.gd", "library": 0, "min_tier": 4,
		"tags": ["rotation", "crush", "carry", "sequence"]},
	# Batch 5 engine components (Phase 4.5, reference L21).
	&"puppet_blocks": {"script": "res://traps/puppet_blocks.gd", "library": 0, "min_tier": 4,
		"tags": ["controls", "puppet", "block", "crush"]},
	&"launch_pad": {"script": "res://traps/launch_pad.gd", "library": 0, "min_tier": 2,
		"tags": ["spring", "launch", "vertical", "harmless"]},
	&"shells": {"script": "res://traps/shells.gd", "library": 0, "min_tier": 3,
		"tags": ["ceiling", "drop", "chase", "timed", "bait"]},
	&"echo_nib": {"script": "res://traps/echo_nib.gd", "library": 0, "min_tier": 3,
		"tags": ["controls", "copies"]},
	# Batch 11 engine components (reference L41). The runner himself is a ControlRule mode.
	&"claw_wall": {"script": "res://traps/claw_wall.gd", "library": 0, "min_tier": 3,
		"tags": ["claws", "wall", "chain"]},
	&"lap_line": {"script": "res://traps/lap_line.gd", "library": 0, "min_tier": 2,
		"tags": ["trigger", "chain", "harmless"]},
	# Batch 12 engine component (reference L42).
	&"walker": {"script": "res://traps/walker.gd", "library": 0, "min_tier": 2,
		"tags": ["block", "carry", "pushable", "chain", "harmless"]},
	# Batch 16 engine components (Level 050 (built as 046) stage 3): springs that know each other, a door niche that turns away.
	&"fly_spring": {"script": "res://traps/fly_spring.gd", "library": 0, "min_tier": 2,
		"tags": ["spring", "launch", "vertical", "sequence", "harmless"]},
	&"turning_niche": {"script": "res://traps/turning_niche.gd", "library": 0, "min_tier": 3,
		"tags": ["exit", "relocate", "reactive", "timed"]},
	# Batch 13 engine components (reference L43 S2): rows of saws, the height that sets them off, the room that is a loop.
	&"saw_row": {"script": "res://traps/saw_row.gd", "library": 0, "min_tier": 3,
		"tags": ["saw", "rhythm", "timed", "chain"]},
	&"fall_line": {"script": "res://traps/fall_line.gd", "library": 0, "min_tier": 2,
		"tags": ["trigger", "chain", "harmless"]},
	&"room_loop": {"script": "res://traps/room_loop.gd", "library": 0, "min_tier": 2,
		"tags": ["vertical", "harmless"]},
	# Batch 15 engine component (reference L45 S5): what leaps a second ahead with every press of a button.
	&"skip_piece": {"script": "res://traps/skip_piece.gd", "library": 0, "min_tier": 3,
		"tags": ["saw", "reactive", "controls", "timing", "reading"]},
	# Batch 16 engine components (reference L46 S2): lines that answer what he does, a pillar that pushes and carries.
	&"rungs": {"script": "res://traps/rungs.gd", "library": 0, "min_tier": 3,
		"tags": ["platform", "reactive", "vertical", "harmless"]},
	&"pusher": {"script": "res://traps/pusher.gd", "library": 0, "min_tier": 3,
		"tags": ["push", "carry", "reactive", "timed"]},
	# Batch 16 engine components (reference L46 S4): squares that go round a tower, a side that pushes, rungs that come and go, its springs and its door.
	&"square_loop": {"script": "res://traps/square_loop.gd", "library": 0, "min_tier": 3,
		"tags": ["teleport", "vertical", "timed", "reading"]},
	&"square_over": {"script": "res://traps/square_over.gd", "library": 0, "min_tier": 3,
		"tags": ["teleport", "chase", "reactive"]},
	&"tower_side": {"script": "res://traps/tower_side.gd", "library": 0, "min_tier": 3,
		"tags": ["push", "reactive", "timed", "keep_moving"]},
	&"side_rungs": {"script": "res://traps/side_rungs.gd", "library": 0, "min_tier": 2,
		"tags": ["platform", "reactive", "vertical", "harmless"]},
	&"side_spring": {"script": "res://traps/side_spring.gd", "library": 0, "min_tier": 2,
		"tags": ["spring", "launch", "vertical", "harmless"]},
	&"shy_slab": {"script": "res://traps/shy_slab.gd", "library": 0, "min_tier": 3,
		"tags": ["exit", "relocate", "reactive"]},
	# Batch 16 engine component (reference L46 S1): a floor whose gap goes to where he is going to land, or runs a small programme.
	&"answering_floor": {"script": "res://traps/answering_floor.gd", "library": 0, "min_tier": 3,
		"tags": ["floor", "pit", "relocate", "reactive"]},
	&"spike_runner": {"script": "res://traps/spike_runner.gd", "library": 0, "min_tier": 3,
		"tags": ["spikes", "sequence", "chase", "timed"]},
	# Batch 6 engine components (Phase 4.5, reference L27): a clock and the pieces that move with it.
	&"beat": {"script": "res://traps/beat.gd", "library": 0, "min_tier": 2,
		"tags": ["rhythm", "timed", "harmless"]},
	&"beat_spikes": {"script": "res://traps/beat_spikes.gd", "library": 0, "min_tier": 2,
		"tags": ["spikes", "rhythm", "timed"]},
	&"beat_block": {"script": "res://traps/beat_block.gd", "library": 0, "min_tier": 2,
		"tags": ["block", "rhythm", "timed"]},
	# Batch 6, reference L29: the wall that turns round at every teleport.
	&"spike_wall": {"script": "res://traps/spike_wall.gd", "library": 0, "min_tier": 3,
		"tags": ["spikes", "chase", "timed", "keep_moving"]},
	# Batch 6, Level 030 (our own design): the flag half-way through a long room.
	&"checkpoint": {"script": "res://traps/checkpoint.gd", "library": 0, "min_tier": 1,
		"tags": ["harmless"]},
	# Batch 7, reference L31: balls on a circle, and the circle that carries Nib.
	&"ball_ring": {"script": "res://traps/ball_ring.gd", "library": 0, "min_tier": 3,
		"tags": ["reactive", "saw", "timed", "timing", "reading"]},
	&"orbit_ring": {"script": "res://traps/orbit_ring.gd", "library": 0, "min_tier": 3,
		"tags": ["controls", "timing", "harmless"]},
	# Batch 15, reference L45 S1: the buttons change hands.
	&"takeover": {"script": "res://traps/takeover.gd", "library": 0, "min_tier": 4,
		"tags": ["controls", "puppet", "spikes", "exit", "sequence"]},
	# Batch 8, reference L33 S3: ground that is only an outline.
	&"hollow_ground": {"script": "res://traps/hollow_ground.gd", "library": 0, "min_tier": 3,
		"tags": ["controls", "floor", "reading", "harmless"]},
	# Batch 8, reference L34 S1: bare ground that kills, beside thorns that carry.
	&"cursed_ground": {"script": "res://traps/cursed_ground.gd", "library": 0, "min_tier": 3,
		"tags": ["floor", "hidden", "reading", "bait"]},
	# Batch 9, reference L37 S1: balls that bounce down a ramp.
	&"bouncing_ball": {"script": "res://traps/bouncing_ball.gd", "library": 0, "min_tier": 2,
		"tags": ["reactive", "momentum", "timing", "reading"]},
	# Batch 14, reference L44 S1: Nib is the ball of a two-paddle game (Player.ride), with its paddles, its saw and its door.
	&"pong_ride": {"script": "res://traps/pong_ride.gd", "library": 0, "min_tier": 4,
		"tags": ["controls", "reactive", "timing", "reading"]},
	&"ball_ride": {"script": "res://traps/ball_ride.gd", "library": 0, "min_tier": 4,
		"tags": ["controls", "reactive", "timing", "reading"]},
	# Level 044 S5: the wall of bricks over ball_ride, and the door that runs from every hole in it.
	&"brick_row": {"script": "res://traps/brick_row.gd", "library": 0, "min_tier": 4,
		"tags": ["saw", "reactive", "drop", "reading"]},
	&"brick_door": {"script": "res://traps/brick_door.gd", "library": 0, "min_tier": 4,
		"tags": ["exit", "relocate", "reactive", "spikes"]},
	&"pong_paddle": {"script": "res://traps/pong_paddle.gd", "library": 0, "min_tier": 4,
		"tags": ["spikes", "reactive", "size"]},
	&"pong_saw": {"script": "res://traps/pong_saw.gd", "library": 0, "min_tier": 4,
		"tags": ["saw", "reactive", "relocate"]},
	&"pong_door": {"script": "res://traps/pong_door.gd", "library": 0, "min_tier": 4,
		"tags": ["exit", "relocate", "reactive"]},
	# Batch 14, reference L44 S2: the ring he runs round, what flies out of its middle, and its door.
	&"rim_ride": {"script": "res://traps/rim_ride.gd", "library": 0, "min_tier": 3,
		"tags": ["controls", "timing", "harmless"]},
	&"rim_thrower": {"script": "res://traps/rim_thrower.gd", "library": 0, "min_tier": 3,
		"tags": ["reactive", "saw", "timed", "reading"]},
	&"rim_door": {"script": "res://traps/rim_door.gd", "library": 0, "min_tier": 3,
		"tags": ["exit", "relocate", "reactive"]},
	# Batch 14, reference L44 S3 and S4: Nib is a ship.
	&"ship_ride": {"script": "res://traps/ship_ride.gd", "library": 0, "min_tier": 3,
		"tags": ["controls", "momentum", "harmless"]},
	&"cog_field": {"script": "res://traps/cog_field.gd", "library": 0, "min_tier": 4,
		"tags": ["reactive", "exit", "relocate", "chase", "reading"]},
	# Batch 14, 044·4 (ours): a cannon that follows him along its wall.
	&"tracking_gun": {"script": "res://traps/tracking_gun.gd", "library": 0, "min_tier": 3,
		"tags": ["reactive", "chase", "timing"]},
	# Batch 15, Level 045·2 (reference L45 S2): places are traded.
	&"trading_places": {"script": "res://traps/trading_places.gd", "library": 0, "min_tier": 4,
		"tags": ["reactive", "relocate", "reading", "harmless"]},
	&"placed_danger": {"script": "res://traps/placed_danger.gd", "library": 0, "min_tier": 3,
		"tags": ["spikes", "saw", "chase", "relocate"]},
	# Batch 15, reference L45 S3: the room is seen only while he stands still.
	&"dark_room": {"script": "res://traps/dark_room.gd", "library": 0, "min_tier": 3,
		"tags": ["hidden", "reading", "chain", "harmless"]},
	# Batch 15, reference L45 S4: the way he goes is the shape he has.
	&"size_rule": {"script": "res://traps/size_rule.gd", "library": 0, "min_tier": 4,
		"tags": ["controls", "harmless", "reading"]},
	# Batch 17 (Level 046 "Sinking Feeling", our own design): quicksand, a stream of sand, a door that stands on sand.
	&"sand_worm": {"script": "res://traps/sand_worm.gd", "library": 0, "min_tier": 3,
		"tags": ["fake", "exit", "chase", "reactive"]},
	&"worm_ferry": {"script": "res://traps/worm_ferry.gd", "library": 0, "min_tier": 3,
		"tags": ["pit", "relocate", "reactive"]},
	&"worm_pair": {"script": "res://traps/worm_pair.gd", "library": 0, "min_tier": 3,
		"tags": ["chase", "exit", "fake", "reactive"]},
	&"worm_swallow": {"script": "res://traps/worm_swallow.gd", "library": 0, "min_tier": 3,
		"tags": ["exit", "fake", "relocate", "chase", "reactive"]},
	&"worm_floor": {"script": "res://traps/worm_floor.gd", "library": 0, "min_tier": 3,
		"tags": ["floor", "drop", "relocate", "reactive"]},
	&"falling_sun": {"script": "res://traps/falling_sun.gd", "library": 0, "min_tier": 3,
		"tags": ["falling", "chase", "reactive"]},
	&"cloud_ride": {"script": "res://traps/cloud_ride.gd", "library": 0, "min_tier": 3,
		"tags": ["floor", "timed", "reactive", "chase"]},
	&"day_clock": {"script": "res://traps/day_clock.gd", "library": 0, "min_tier": 3,
		"tags": ["timed", "reactive", "relocate"]},
	&"scene_change": {"script": "res://traps/scene_change.gd", "library": 0, "min_tier": 3,
		"tags": ["floor", "fake", "reactive", "relocate"]},
	&"sun_door": {"script": "res://traps/sun_door.gd", "library": 0, "min_tier": 4,
		"tags": ["exit", "falling", "chase", "reactive"]},
	&"false_clear": {"script": "res://traps/false_clear.gd", "library": 0, "min_tier": 3,
		"tags": ["fake", "exit", "relocate"]},
	&"two_halves": {"script": "res://traps/two_halves.gd", "library": 0, "min_tier": 3,
		"tags": ["fake", "reactive", "relocate"]},
	&"still_waters": {"script": "res://traps/still_waters.gd", "library": 0, "min_tier": 3,
		"tags": ["fake", "exit", "relocate", "reactive"]},
	&"five_doors": {"script": "res://traps/five_doors.gd", "library": 0, "min_tier": 4,
		"tags": ["exit", "fake", "chase", "reactive", "relocate"]},
	&"the_end": {"script": "res://traps/the_end.gd", "library": 0, "min_tier": 4,
		"tags": ["exit", "fake", "chase", "reactive", "falling"]},
	&"stone_lives": {"script": "res://traps/stone_lives.gd", "library": 0, "min_tier": 3,
		"tags": ["chase", "reactive"]},
	&"family_door": {"script": "res://traps/family_door.gd", "library": 0, "min_tier": 4,
		"tags": ["exit", "relocate", "chase", "reactive", "switch"]},
	&"held_piece": {"script": "res://traps/held_piece.gd", "library": 0, "min_tier": 3,
		"tags": ["floor", "relocate", "reactive", "switch"]},
	&"sand_bed": {"script": "res://traps/sand_bed.gd", "library": 0, "min_tier": 3,
		"tags": ["floor", "pressure", "reactive", "keep_moving", "timed", "hidden"]},
	&"spout": {"script": "res://traps/spout.gd", "library": 0, "min_tier": 2,
		"tags": ["timed", "pressure"]},
	&"sand_door": {"script": "res://traps/sand_door.gd", "library": 0, "min_tier": 3,
		"tags": ["exit", "relocate", "hidden", "harmless"]},
	# Batch 20 (Level 049 "Déjà Vu", our own design): the ghost of his last life, and the slab that hunts it.
	&"ghost": {"script": "res://traps/ghost.gd", "library": 0, "min_tier": 4,
		"tags": ["copies", "chase", "reactive", "memory", "timing"]},
	&"hunting_slab": {"script": "res://traps/hunting_slab.gd", "library": 0, "min_tier": 4,
		"tags": ["ceiling", "drop", "crush", "chase", "reactive", "stop_and_look"]},
	# Batch 18 (Level 047 "Dust Devil", our own design): moving air, and a wall of dust that crosses the room.
	&"wind": {"script": "res://traps/wind.gd", "library": 0, "min_tier": 3,
		"tags": ["wind", "pressure", "timed", "environmental"]},
	&"sand_front": {"script": "res://traps/sand_front.gd", "library": 0, "min_tier": 4,
		"tags": ["wind", "chase", "pressure", "hidden", "timed", "environmental"]},
	# Batch 19 (Level 048, our own design): what is there depends on how far away he is, and the water that shows the truth.
	&"mirage": {"script": "res://traps/mirage.gd", "library": 0, "min_tier": 3,
		"tags": ["hidden", "proximity", "reactive", "reading", "fake"]},
	&"mirage_pool": {"script": "res://traps/mirage_pool.gd", "library": 0, "min_tier": 2,
		"tags": ["pit", "reading"]},
}

## Engine features that implement library entries without their own script.
const FEATURES := {
	24: "TrapBase.trigger_delay (Delayed Trap)",
	25: "TrapBase.fire_with / armed_by (Chain Reaction)",
}


static func has(id: StringName) -> bool:
	return TRAPS.has(id)


static func entry(id: StringName) -> Dictionary:
	return TRAPS.get(id, {})


static func tags_of(id: StringName) -> Array:
	return TRAPS.get(id, {}).get("tags", [])


## Library numbers covered by a script or an engine feature.
static func covered_library_numbers() -> Array[int]:
	var out: Array[int] = []
	for id in TRAPS:
		var n: int = TRAPS[id]["library"]
		if n > 0 and n not in out:
			out.append(n)
	for n in FEATURES:
		if n not in out:
			out.append(n)
	out.sort()
	return out


## Catalogue id of a trap node, also before _ready (def_id is only set in _build()): matched by
## script path; FallingBlock reports block or spikes from its style.
static func id_of(t: TrapBase) -> StringName:
	if t.def_id != &"":
		return t.def_id
	var path: String = (t.get_script() as Script).resource_path if t.get_script() else ""
	if t is FallingBlock:
		return &"falling_spikes" if (t as FallingBlock).style == FallingBlock.Style.SPIKES else &"falling_block"
	for id in TRAPS:
		if TRAPS[id]["script"] == path:
			return id
	return &""
