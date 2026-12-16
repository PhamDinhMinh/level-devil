# Level 013 · Gravity Flip (D4–D5). Phase 4.3 Batch 03. DRAFT (pre Design Gate): not for production; every
# stage waits for the owner's review, the phone checks and the engine work listed in "decisions".
# Reference: reference L13, measured in docs/research/batch03_l13_measured.md (movement §B, stages §C).
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2 (baseline_physics), Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.
#
# Engine (Phase 4.3, done): the reference verb is a GRAVITY FLIP: every Jump press flips gravity (also in the
# air, §B), Nib falls to the ceiling, walks upside down on any underside, the next press flips him back; no normal
# jump. Measured: vertical accel ≈ 3 900 pt/s² (3 700–4 100) to a cap of 746 pt/s, the walk keeps its speed
# through a flip, steering in the air works. Built as:
#   gap 1  ControlRule gravity_flip / flip_gravity / flip_max_fall / flip_in_air (Player.set_gravity_flip);
#          bot routes are written as flips ("jump 2" = one press);
#   gap 2  Stage kill_top_y: an open TOP kills (§B: 11 deaths): Nib's body above it = death (cause fall);
#   gap 3  moving_block follow_gravity / gravity_speed / rest_top / rest_bottom + spiked (013·4 flip block);
#   gap 4  zone_require FLOOR / CEILING ("standing on a floor" / "on an underside"); GROUNDED = either.
# Walk speed: the reference walks at 243 pt/s (§B); ours is the P-S2 run, 244 pt/s (never re-tuned per level,
# LEVEL_PRODUCTION_GUIDE §0). Speeds that RACE the walk (the S2 sky, the S5 saw) are the measured ones
# (x WALK_K = 244 / 243 ≈ 1), so every race is as tight as the reference.

LEVEL = {
    "name": "Gravity Flip",
    "reference": "reference L13",
    "goal": "Jump no longer jumps: it flips gravity. Ceilings are floors, and the sky is a pit.",
    "tags": ["controls", "inversion", "ceiling", "chase", "saw"],
}

KILL_Y = 780.0
WALK_K = 244.0 / 243.0          # our walk (P-S2 run 244) / the reference walk (§B 243): races keep the measured speed
KILL_TOP = -60.0                  # gap 2: above this a flipped Nib has left the room
FLIP_RULE = {"script": "control_rule", "gravity_flip": True, "flip_gravity": 3900.0, "flip_max_fall": 746.0,
             "flip_in_air": True, "show_cue": False}
NO_ZONE = r(0, 0, 0, 0)


def FLIP():
    """Gap 1: the base gravity-flip rule (proposed ControlRule fields)."""
    return ("trap", "Flip", dict(FLIP_RULE))


def props(**kw):
    p = ref_props(576.0)
    p["kill_top_y"] = KILL_TOP    # gap 2 (open top)
    p.update(kw)
    return p


def block(name, rect, steps=None, **kw):
    """A terrain-look moving block (VTC: drawn as terrain at rest)."""
    p = {"script": "moving_block", "block_rect": rect, "stone": False}
    if steps:
        p["steps"] = steps
    p.update(kw)
    return ("trap", name, p)


def pop_spikes(name, x, base, n, **kw):
    """A hidden 15 pt row flush under the surface `base`; it stays up once fired."""
    p = {"script": "hidden_spikes", "spikes_pos": v(x, base - 15.0), "count": n, "tall": True,
         "visual_hazard": True, "up_time": -1.0, "reveal_on_fire": True, "pop_time": 0.05}
    p.update(kw)
    return ("trap", name, p)


def half_saw(name, x, y):
    """A small half saw on a surface (centre on it, behind the terrain), as the reference corridors (§C S5)."""
    return saw(name, v(x, y), 24.0, behind_terrain=True)


def col(x, w=48.0, y=48.0, h=672.0):
    return r(x, y, w, h)


# ================================================================================================
# 013·1 Ceiling Hop — R1 Jump flips gravity, no floor under the ledges (falling out kills); R2 walking off the
# start ledge, the flip in the air carries Nib up to a ceiling block; R3 the ceiling has a gap: flipping under it
# leaves the room (open top). Right half of the reference UNKNOWN (not captured) → our own door ledge.
# A1 the last 96 pt of the second ceiling retract upward as Nib walks under them (he must flip down before);
# A2 teeth pop on the door ledge's front half 0.25 s after he lands there.
# ================================================================================================
S1 = {
    "spawn": v(96, 528), "kill_y": KILL_Y, "props": props(),
    "solids": [r(0, 0, 48, 720), r(48, 528, 144, 48), r(240, 0, 192, 48), r(432, 528, 144, 48),
               r(528, 0, 288, 48), r(912, 528, 288, 48), r(1200, 0, 96, 720)],
    "nodes": [
        FLIP(),
        block("C2End", r(816, 0, 96, 48), [{"to": v(0, -96), "time": 0.12, "hide": True}],
              trigger_rect=r(816, 48, 96, 48)),
        pop_spikes("LandTeeth", 912, 528, 4, trigger_rect=r(912, 480, 288, 48), zone_require="grounded",
                   trigger_delay=0.25),
        ("exit", "Exit", {"position": v(1152, 528), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 4,
        "goal": "Find the flip: off the ledge, up to the ceiling, down to the next ledge, and down again before the ceiling ends.",
        "mechanic": "control_rule",
        "tags": ["controls", "first_contact", "inversion", "ceiling", "hidden", "spikes"],
        "par": 9.0, "deaths": (3, 7), "naive_dies": True,
        "solution": ["grounded", "dir r", "to 200", "jump 2", "grounded", "dir 0", "wait 8", "jump 2", "dir r",
                     "wait 28", "dir 0", "grounded", "wait 8", "jump 2", "dir r", "grounded", "to 780", "jump 2",
                     "grounded", "to 1152", "clear 240"],
    },
    "name": "Ceiling Hop",
    "map": [
        ("R1", "Jump flips gravity (no jump); no floor under the ledges: falling out of the bottom kills",
         ["Flip", "@terrain"], "RETAINED"),
        ("R2", "Walk off the start ledge and flip in the air: Nib falls up onto the first ceiling block",
         ["Flip", "@terrain"], "RETAINED"),
        ("R3", "Gap in the ceiling: a flip under it leaves the room through the top", ["@stage.kill_top_y"],
         "RETAINED"),
        ("A1", "The second ceiling's last 96 pt retract as Nib walks under them: flip down before its end",
         ["C2End"], "ADDED"),
        ("A2", "Teeth pop on the door ledge's front 0.25 s after a landing there: walk on to the door",
         ["LandTeeth"], "ADDED"),
    ],
    "wrong": [
        ("walk off the start ledge", ["dir r", "to 300"], []),
        ("ride the second ceiling to its end", ["grounded", "dir r", "to 200", "jump 2", "grounded", "dir 0",
                                                 "wait 8", "jump 2", "dir r", "wait 28", "dir 0", "grounded",
                                                 "wait 8", "jump 2", "dir r", "grounded", "to 900", "wait 60"],
         ["C2End"]),
        ("walk off the first ceiling block", ["grounded", "dir r", "to 200", "jump 2", "grounded", "to 470",
                                              "wait 60"], []),
    ],
    "why": "Same flip-off-the-ledge opening and open sky; the ceiling then ends under your feet and the landing bites.",
    "decisions": [
        "ENGINE GAP 1 (gravity flip) and 2 (open top): see the file header; the stage cannot be played before them",
        "UNKNOWN (phone check §E1): the reference right half (traps, door) was not captured; ours is our own "
        "continuation (door ledge 912–1200)",
        "UNKNOWN (phone check §E2): repeated flips in the air; the route uses one flip per surface",
    ],
}

# ================================================================================================
# 013·2 Sliding Sky — R1 floor with 5 pillars (48 × 96) and 4 hanging islands; flips hop the pillars via the
# islands; R2 at the first flip under I1 the sky ceiling slides right (171 pt/s, linear) and leaves: the top is
# open; R3 rising under I2's left part shrinks it to a 48 pt piece at its right end in 0.23 s (aimed at the old
# island, Nib leaves through the top). Door UNKNOWN (never seen: the owner skipped) → ours on the floor between
# P4 and P5 (no flip can carry Nib over P5 from I4: P5 stays a plain pillar by the right wall).
# A1 I3 shrinks the same way when Nib rises under it; A2 teeth come down under I4 0.3 s after Nib stands on it.
# ================================================================================================
S2_TO_I4 = "grounded|dir r|to 100|dir 0|wait 6|jump 2|grounded|dir r|to 228|jump 2|grounded|wait 8|jump 2|wait 26|dir 0|grounded|wait 4|dir r|jump 2|wait 30|dir 0|grounded|wait 8|dir r|jump 2|wait 24|dir 0|grounded|wait 4|dir r|jump 2|grounded|dir 0|wait 8|jump 2|grounded".split("|")   # the route up to standing on I4
S2_SOLUTION = S2_TO_I4 + ["wait 8", "dir r", "jump 2", "grounded", "to 1056", "clear 240"]
S2_ISL = [96.0, 336.0, 576.0, 816.0]
S2_PIL = [168.0, 408.0, 648.0, 888.0, 1128.0]
S2 = {
    "spawn": v(72, 480), "kill_y": KILL_Y, "props": props(),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 480, 1200, 240),
               r(96, 48, 144, 48), r(816, 48, 144, 48)] + [r(x, 384, 48, 96) for x in S2_PIL],
    "nodes": [
        FLIP(),
        block("Sky", r(144, 0, 1104, 48), [{"to": v(1104, 0), "speed": 171.0 * WALK_K, "hide": True}],
              trigger_rect=r(96, 96, 144, 288), zone_require="airborne", trigger_delay=0.2, behind_terrain=True),
        block("I2", r(336, 48, 144, 48), [{"to": v(48, 0), "time": 0.23, "size": v(48, 48)}],
              trigger_rect=r(312, 192, 72, 192), zone_require="airborne"),
        block("I3", r(576, 48, 144, 48), [{"to": v(48, 0), "time": 0.23, "size": v(48, 48)}],
              trigger_rect=r(552, 192, 72, 192), zone_require="airborne"),
        ("trap", "I4Teeth", {"script": "sliding_hazard", "spikes_pos": v(816, 96), "count": 6, "ceiling": True,
                             "start_hidden": True, "offset": v(0, 0), "rise_time": 0.05,
                             "trigger_rect": r(816, 96, 144, 48), "zone_require": "ceiling",
                             "trigger_delay": 0.3}),
        ("exit", "Exit", {"position": v(1056, 480), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Hop the pillars by flipping to the islands while the sky slides away; aim for the right end of each island.",
        "mechanic": "moving_block",
        "tags": ["controls", "inversion", "ceiling", "relocate", "size", "bait", "timing", "spikes"],
        "par": 14.0, "deaths": (4, 9), "naive_dies": False,
        "solution": S2_SOLUTION,
    },
    "name": "Sliding Sky",
    "map": [
        ("R1", "Floor with five pillars; hanging islands: flip up to an island to pass a pillar, flip down after it",
         ["Flip", "@terrain"], "RETAINED"),
        ("R2", "The first flip under I1 starts the sky ceiling sliding right (171 pt/s) until it is gone: the top "
               "is open", ["Sky", "@stage.kill_top_y"], "RETAINED"),
        ("R3", "Rising under I2's left part shrinks it to a 48 pt piece at its right end in 0.23 s: miss it and "
               "leave through the top", ["I2"], "RETAINED"),
        ("A1", "I3 shrinks the same way when Nib rises under it", ["I3"], "ADDED"),
        ("A2", "Teeth come down under I4 0.3 s after Nib stands on it: flip down at once", ["I4Teeth"], "ADDED"),
    ],
    "wrong": [
        ("flip under I2's left edge", ["grounded", "dir r", "to 100", "dir 0", "wait 6", "jump 2", "grounded",
                                       "dir r", "to 228", "jump 2", "grounded", "dir l", "to 350", "dir 0",
                                       "wait 8", "jump 2", "wait 90"], ["Sky", "I2"]),
        ("stand on I4", S2_TO_I4 + ["wait 60"], ["I4Teeth"]),
    ],
    "why": "Same sliding sky and shrinking island, a second island that shrinks too and teeth under the last one.",
    "decisions": [
        "ENGINE GAP 1, 2: see the header",
        "UNKNOWN (phone check §E1): the door was never seen (the owner skipped S2) → ours on the floor between P4 "
        "and P5; P5 kept as a plain pillar (no flip from I4 clears it)",
        "UNKNOWN (phone check §E5): do I3 / I4 shrink, how far the sky slides; ours slides out of the room",
        "naive_dies off: a Nib who only holds right stops at P1 (no jump in this level) and lives; every flip route "
        "is tested by the wrong routes",
        "Sky speed 171 pt/s as measured (our walk 244 = the reference 243). Sky trigger: 0.2 s after Nib is "
        "airborne under I1 (measured 0.17–0.43 s after leaving the floor)",
        "Proportions: pillars 48 × 96 (ref 46 × 94), islands 144 → 48 (ref 140 → 46), on the 48 pt module",
    ],
}

# ================================================================================================
# 013·3 Stepping Islands — R1 start ledge, no floor and no ceiling: low platforms and high islands alternate,
# each reached by a flip; R2 walking off without a flip falls out of the bottom; R3 a flip under the open sky
# leaves the room. Right half UNKNOWN (no terrain change seen in the left half) → ours.
# A1 platform 2 falls 0.35 s after Nib lands on it; A2 island 3 slides 96 pt right as Nib rises toward it.
# ================================================================================================
S3 = {
    "spawn": v(72, 528), "kill_y": KILL_Y, "props": props(),
    "solids": [r(0, 0, 48, 720), r(48, 528, 96, 48), r(240, 576, 144, 48), r(96, 48, 144, 48),
               r(384, 48, 144, 48), r(1056, 576, 192, 48), r(1248, 0, 48, 720)],   # I3 is a node
    "nodes": [
        FLIP(),
        ("trap", "P2", {"script": "collapsing_floor", "segment_rect": r(576, 576, 144, 48),
                        "trigger_rect": r(576, 552, 144, 24), "shake_time": 0.35}),
        block("I3", r(768, 48, 144, 48), [{"to": v(96, 0), "time": 0.3}],
              trigger_rect=r(720, 192, 48, 384), zone_require="airborne"),
        ("exit", "Exit", {"position": v(1176, 576), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 4,
        "goal": "Flip from platform to island and back without a floor under you or a roof over you.",
        "mechanic": "control_rule",
        "tags": ["controls", "inversion", "ceiling", "relocate", "timing"],
        "par": 12.0, "deaths": (3, 7), "naive_dies": True,
        "solution": ["grounded", "dir r", "to 100", "dir 0", "wait 4", "jump 2", "grounded", "dir r", "to 200",
                     "jump 2", "wait 28", "dir 0", "grounded", "wait 4", "dir r", "jump 2", "wait 36", "dir 0",
                     "grounded", "wait 4", "dir r", "to 528", "jump 2", "grounded", "wait 1", "jump 2", "grounded",
                     "to 960", "jump 2", "grounded", "to 1176", "clear 240"],
    },
    "name": "Stepping Islands",
    "map": [
        ("R1", "No floor, no ceiling: platforms and islands alternate, each reached by a flip",
         ["Flip", "@terrain", "@stage.kill_top_y"], "RETAINED"),
        ("R2", "Walking off the start ledge without a flip falls out of the bottom", ["@terrain"], "RETAINED"),
        ("A1", "Platform 2 falls 0.35 s after Nib lands on it: flip up at once", ["P2"], "ADDED"),
        ("A2", "Island 3 slides 96 pt right as Nib rises toward it", ["I3"], "ADDED"),
    ],
    "wrong": [
        ("walk off the start ledge", ["dir r", "to 300"], []),
        ("stand on platform 2", ["grounded", "dir r", "to 100", "dir 0", "wait 4", "jump 2", "grounded", "dir r",
                                 "to 200", "jump 2", "wait 28", "dir 0", "grounded", "wait 4", "dir r", "jump 2",
                                 "wait 36", "dir 0", "grounded", "wait 4", "dir r", "to 528", "jump 2", "grounded",
                                 "dir 0", "wait 90"], ["P2"]),
        ("aim at island 3's first place", ["grounded", "dir r", "to 100", "dir 0", "wait 4", "jump 2", "grounded",
                                           "dir r", "to 200", "jump 2", "wait 28", "dir 0", "grounded", "wait 4",
                                           "dir r", "jump 2", "wait 36", "dir 0", "grounded", "wait 4", "dir r",
                                           "to 528", "jump 2", "grounded", "wait 1", "jump 2", "wait 14", "dir 0",
                                           "wait 90"], ["I3"]),
    ],
    "why": "Same open room of flips; a platform gives way and an island moves.",
    "views": {"frames": [236, 290]},
    "decisions": [
        "ENGINE GAP 1, 2: see the header",
        "UNKNOWN (phone check §E1): the reference right half (traps, door) was not captured; ours from x 576",
    ],
}

# ================================================================================================
# 013·4 Flip Block — R1 ceiling blocks with open gaps (a flip under a gap leaves the room), bars over an open
# bottom, spawn low on the lower bar (the reference uses the full height); R2 a spiked block (teeth on top and
# under it) in a vertical lane falls with the gravity like a body (U13, measured: accelerates to ≈ 900 pt/s, a
# flip while it moves slows, stops and reverses it): down out of the room after a flip down, back up to its dock
# under a ceiling block after a flip up. It rests at two depths: at a life start it enters the room 0.5 s after the
# first flip up (measured 0.45–0.74 s), after a fall from the dock 1.0 s after a flip up (measured 0.97–1.30 s).
# The lane is a hole in the bars: Nib crosses it in the air, right after a flip up, before the block arrives.
# Door UNKNOWN (the owner skipped) → ours on the lower right bar. A1 a second lane and block on the way to the
# door; A2 that block moves OUT OF STEP with the reference one (linear, one shallow rest: 0.5 s after any flip up).
# ================================================================================================
S4_ACC = 3900.0                     # U13: the block's gravity = Nib's flip gravity (step growth 1.5–2 cap/frame²)
S4_CAP = 900.0                      # U13: cap 10.5 cap/frame ≈ 315 cap/s ≈ 900 pt/s
S4_RAMP = S4_CAP * S4_CAP / (2.0 * S4_ACC)      # 103.8 pt to reach the cap from a rest


def s4_depth(t):
    """Top of a rest below the room (y 720) from which the accelerating block enters the room t s after a flip up."""
    return 720.0 + S4_RAMP + S4_CAP * (t - S4_CAP / S4_ACC)


S4_SOLUTION = ["grounded", "dir r", "to 372", "jump 2", "grounded", "to 560", "dir 0", "wait 4", "jump 2", "grounded",
               "dir r", "to 756", "jump 2", "grounded", "to 1000", "jump 2", "grounded", "to 1176", "clear 240"]
S4_DEEP = 720.0 + 0.5 * 900.0       # FlipBlock2 (linear, A2): rest top, in the room 0.5 s after any flip up
S4_RESET = round(s4_depth(0.5))     # FlipBlock reset rest (1066): in the room 0.5 s after the first flip up
S4_FALL = round(s4_depth(1.0))      # FlipBlock post-fall rest (1516): in the room 1.0 s after a flip up
S4 = {
    "spawn": v(96, 672), "kill_y": KILL_Y, "props": props(main_floor_y=672.0),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 672, 336, 48), r(432, 672, 336, 48),
               r(816, 672, 432, 48), r(336, 0, 336, 48), r(720, 0, 336, 48)],
    "nodes": [
        FLIP(),
        block("FlipBlock", r(384, 48, 48, 48), behind_terrain=False, crush=True, spiked=True, stone=True,
              follow_gravity=True, gravity_speed=S4_CAP, gravity_accel=S4_ACC, rest_top=r(384, 48, 48, 48),
              rest_bottom=r(384, S4_RESET, 48, 48), rest_fall=r(384, S4_FALL, 48, 48)),
        block("FlipBlock2", r(768, 48, 48, 48), behind_terrain=False, crush=True, spiked=True, stone=True,
              follow_gravity=True, gravity_speed=900.0, rest_top=r(768, 48, 48, 48),
              rest_bottom=r(768, S4_DEEP, 48, 48)),
        ("exit", "Exit", {"position": v(1176, 672), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Every flip moves the spiked block too: cross its lane in the air, right after a flip up, before it comes.",
        "mechanic": "moving_block",
        "tags": ["controls", "inversion", "ceiling", "crush", "timing", "spikes"],
        "par": 12.0, "deaths": (5, 12), "naive_dies": True,
        "solution": S4_SOLUTION,
    },
    "name": "Flip Block",
    "map": [
        ("R1", "Ceiling blocks with open gaps (a flip under a gap leaves the room), bars over an open bottom; "
               "spawn low on the lower bar", ["Flip", "@terrain", "@stage.kill_top_y", "@spawn"], "RETAINED"),
        ("R2", "A spiked block in a vertical lane falls with the gravity like a body (accelerates to ≈ 900 pt/s, a "
               "flip slows and reverses it): out of the bottom after a flip down, up to its dock under a ceiling "
               "block after a flip up; in the room 0.5 s after the first flip up of a life, 1.0 s after a later one",
         ["FlipBlock"], "RETAINED"),
        ("A1", "A second lane and spiked block on the way to the door", ["FlipBlock2"], "ADDED"),
        ("A2", "The second block moves out of step with the first: linear 900 pt/s with one shallow rest, so it is "
               "in the room 0.5 s after every flip up (the first block, learned in lane 1, takes 1.0 s mid-life)",
         ["FlipBlock2"], "ADDED"),
    ],
    "wrong": [
        ("walk into the lane", ["dir r", "to 420", "wait 60"], []),
        ("flip up under the open sky", ["grounded", "dir r", "to 200", "jump 2", "wait 90"], []),
        ("cross the lane late, under the dock", ["grounded", "dir r", "to 360", "dir 0", "wait 4", "jump 2",
                                                 "grounded", "dir r", "wait 60"], ["FlipBlock"]),
    ],
    "why": "Same gravity-bound spiked block and open sky, plus a second lane on the way to the door.",
    "views": {"frames": [110, 240]},
    "decisions": [
        "ENGINE (gap 3 done): moving_block follow_gravity / gravity_speed / rest_top / rest_bottom + spiked teeth",
        "U13 (video CLEAR, contradictions review): moving_block gravity_accel (falling-body motion, default 0 = "
        "linear) + rest_fall (post-fall rest, default empty = rest_bottom). FlipBlock: accel 3 900 pt/s² (= Nib's "
        "flip gravity; measured step growth 1.5–2 cap/frame²), cap 900; reset rest y 1066 (entry 0.5 s, the lower "
        "end of the measured 0.45–0.74 s, as before), post-fall rest y 1516 (entry 1.0 s, the lower end of the "
        "measured 0.97–1.30 s)",
        "A2 (out of step, rules §1 'falling blocks out of step'): following U13 opens lane 1 mid-life 0.5 s longer "
        "(equal to the reference); our route crosses lane 1 at the life's first flip (unchanged 0.5 s) and lane 2 "
        "mid-life, where FlipBlock2 keeps the linear 0.5 s model, so the route's two crossings keep today's windows "
        "(suite 19: 18 / 14 / 14 f, as before; Godot: lane 1 entry 0.517 s at a life start, 1.017 s after a fall, "
        "lane 2 0.517 s). A two-step lane 1 (flip up left of the lane, down, up again) gets the 1.0 s, equal to "
        "the reference",
        "Pending (not changed): U11 block sides (NOT ENOUGH evidence, phone N3 in step 17); U16 spawn on the middle "
        "bar (blocked by U10, the door, phone step 17); U14, U15",
        "UNKNOWN (phone check §E1): door and right half (the owner skipped S4) → ours on the lower right bar",
        "UNKNOWN (phone check §E4): does the block kill on its sides (ours: solid sides, teeth top and bottom), "
        "its state at a life start (ours: falls to its bottom rest), the wall nub (not built)",
        "Full-height room (spawn feet 672) as the reference (spawn feet ≈ 669): main_floor_y 672",
    ],
}

# ================================================================================================
# 013·5 Saw Chase — R1 an S of corridors (lower → right shaft → upper, door at the upper left); half saws
# alternate floor / ceiling in the lower corridor and blocks alternate in the upper one: flip before each;
# R2 the shaft roof opens as Nib rises in the shaft (a straight flip leaves the room; steer left onto the
# corridor ceiling); R3 landing on the upper corridor floor after the first flip down there starts a saw
# (Ø 144, fills the corridor) through the right wall at 1.15 x Nib's walk (measured 280 vs 243); R4 passing x 264 the floor
# right of the door opens into a pit (a floor walker drops in); R5 the door is entered in the air.
# A1 a half saw pops out of the shaft floor 0.3 s after Nib lands there; A2 the second upper floor block slides
# 48 pt right as Nib flips over it.
# ================================================================================================
S5_LOW = ["grounded", "dir r", "to 280", "jump 2", "to 424", "jump 2", "to 568", "jump 2", "to 712", "jump 2",
          "to 856", "jump 2", "to 1000", "jump 2", "grounded"]          # lower corridor: flip before each half saw
S5_SHAFT = ["to 1116", "dir 0", "jump 2", "wait 27", "dir l", "grounded", "jump 2"]   # up the shaft, steer left
S5_DIP = S5_LOW + S5_SHAFT[:-1] + ["jump 2", "wait 8", "jump 2", "grounded"]   # flip down, back up at once:
#        Nib lands on the 1008 block's underside and never stands on the corridor floor (013·5 bypass, card review)
S5_UP = ["to 960", "jump 2", "to 815", "jump 2", "to 672", "jump 2", "to 527", "jump 2", "to 384", "jump 2"]
S5_LOW_SAWS = [("F1", 336.0, 528.0), ("C1", 480.0, 384.0), ("F2", 624.0, 528.0), ("C2", 768.0, 384.0),
               ("F3", 912.0, 528.0), ("C3", 1056.0, 384.0)]
S5 = {
    "spawn": v(96, 528), "kill_y": KILL_Y, "props": props(),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 0, 1056, 96), r(48, 528, 1200, 192),
               r(48, 240, 96, 144), r(144, 336, 96, 48), r(240, 240, 864, 144),
               r(432, 96, 48, 48), r(720, 96, 48, 48), r(1008, 96, 48, 48),
               r(288, 192, 48, 48), r(864, 192, 48, 48)],
    "nodes": [FLIP()] + [half_saw("Low" + n, x, y) for n, x, y in S5_LOW_SAWS] + [
        block("Roof", r(1104, 0, 144, 96), [{"to": v(0, -96), "time": 0.03, "hide": True}],
              trigger_rect=r(1104, 288, 144, 96), zone_require="airborne"),
        saw("ShaftSaw", v(1176, 528), 24.0, start_hidden=True, behind_terrain=True, steps=[{"rise": 0.07}],
            trigger_rect=r(1104, 480, 144, 48), zone_require="grounded", trigger_delay=0.3),
        saw("Chase", v(1368, 168), 72.0, start_hidden=True,
            steps=[{"to": v(192, 168), "speed": 280.0 * WALK_K}, {"to": v(192, 312), "time": 0.3}],
            trigger_rect=r(912, 192, 192, 48), zone_require="floor", fire_with=Path("../ChaseLine")),
        block("ChaseLine", r(1008, 144, 28, 96), start_hidden=True, trigger_rect=r(1008, 144, 28, 96)),
        block("Pit", r(144, 240, 96, 96), [{"to": v(0, 0), "time": 0.27, "hide": True}],
              trigger_rect=col(240, 24, 96, 144), zone_dir=-1),
        block("B2", r(576, 192, 48, 48), [{"to": v(48, 0), "time": 0.15}],
              trigger_rect=r(624, 96, 48, 96), zone_require="airborne", zone_dir=-1),
        ("exit", "Exit", {"position": v(120, 240), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Flip past every saw and block, up the shaft without leaving the roof, and outrun the saw to the door.",
        "mechanic": "saw_blade",
        "tags": ["controls", "inversion", "ceiling", "saw", "chase", "hidden", "relocate", "finale"],
        "par": 18.0, "deaths": (4, 9), "naive_dies": True,
        "solution": S5_LOW + S5_SHAFT + S5_UP + ["to 180", "jump 2", "clear 240"],
    },
    "name": "Saw Chase",
    "map": [
        ("R1", "S of corridors (lower → shaft → upper, door upper left); half saws alternate floor / ceiling below, "
               "blocks alternate above: flip before each", ["Flip", "@terrain"] + ["Low" + n for n, _, _ in
                                                                                   S5_LOW_SAWS], "RETAINED"),
        ("R2", "The shaft roof opens as Nib rises in the shaft: a straight flip leaves the room; steer left onto "
               "the corridor ceiling", ["Roof", "@stage.kill_top_y"], "RETAINED"),
        ("R3", "Landing on the upper corridor floor starts a saw (Ø 144, fills the corridor) through the right "
               "wall at 1.15 x Nib's walk (281 pt/s; measured 280 vs 243); a Nib who comes down under the first "
               "ceiling block without landing starts it there, at the x a lander does (any state)",
         ["Chase", "ChaseLine"], "RETAINED"),
        ("R4", "Passing x 264 heading left opens the floor right of the door into a pit; the saw ends its run in "
               "it (measured: it rolled into the pit 103–104 s)", ["Pit", "Chase"], "RETAINED"),
        ("R5", "The door is entered in the air (during the last flip down)", ["@exit"], "RETAINED"),
        ("A1", "A half saw pops out of the shaft floor 0.3 s after Nib lands there: flip at once", ["ShaftSaw"],
         "ADDED"),
        ("A2", "The second upper floor block slides 48 pt right as Nib flips over it", ["B2"], "ADDED"),
    ],
    "wrong": [
        ("walk into the first floor saw", ["dir r", "to 400", "wait 30"], []),
        ("wait in the shaft", S5_LOW + ["to 1176", "dir 0", "wait 90"], ["ShaftSaw"]),
        ("flip straight up the shaft", S5_LOW + ["to 1128", "dir 0", "jump 2", "wait 90"], ["Roof"]),
        ("stop in the upper corridor", S5_LOW + S5_SHAFT + ["grounded", "dir 0", "wait 120"], ["Chase"]),
        ("dip under the first ceiling block without landing, stop on the ceiling", S5_DIP + ["to 800", "dir 0",
                                                                                         "wait 150"],
         ["ChaseLine", "Chase"]),
        ("walk to the door on the floor", S5_LOW + S5_SHAFT + S5_UP + ["to 330", "jump 2", "grounded", "to 120",
                                                                    "wait 120"], ["Pit", "Chase"]),
    ],
    "why": "The full measured chase room; the shaft floor bites and an upper block moves under the flip.",
    "decisions": [
        "ENGINE GAP 1, 2, 4 done. Saw trigger: zone_require FLOOR (standing on the upper corridor floor; a ceiling "
        "walker does not start it)",
        "UNKNOWN (phone check §E3): do the small half saws kill (never touched)? Ours kill (saw_blade)",
        "UNKNOWN (phone check §E3): saw start on landing or an x line (≈ 1026 pt); pit for a floor walker",
        "BYPASS FIX (card review, Godot-verified): flipping down and back up at once under the 1008 ceiling block "
        "lands Nib on its underside; on the ceiling and the block undersides he reached the door with no floor "
        "landing in 912–1104 and the chase never started (cleared, 0 deaths). ChaseLine (a hidden, stepless block "
        "used as a trigger) fires the saw too (fire_with): column x 1008–1036 under the block (y 144–240), any "
        "state; a Nib's body (24 wide) enters it when his centre passes x 1048, where our route's lander starts "
        "the saw, so the dip gains no time. A ceiling walker cannot reach it without dropping (the block fills "
        "y 96–144), so 'a ceiling crossing does not start it' (U18 evidence) holds. A floor lander right of x 1048 "
        "is unchanged; one who comes down left of it starts the saw at most a few frames before his landing. "
        "Regression: wrong route 'dip under the first ceiling block ...'. The whole ceiling route (dip under "
        "each ceiling block, flip down to the door) now starts the saw on the same frame as our route and clears "
        "(564 f vs 569 f): a legitimate alternative, it races the saw like the reference owner (who walked the "
        "ceiling) and fires Pit and B2",
        "Saw speed 281 pt/s = the measured 280 (our walk 244 = the reference 243: the same 1.15 x race). "
        "Ø 144 in a 144 corridor, roof 144, pit 96 in 0.27 s",
        "Door: enter_airborne (the owner entered it while flipping down)",
    ],
}

STAGES = [S1, S2, S3, S4, S5]
