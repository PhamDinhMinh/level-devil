# Level 013 · Gravity Flip (D4–D5). Phase 4.3 Batch 03. DRAFT (pre Design Gate): not for production; every
# stage waits for the owner's review of the reworked cards.
# Reference: reference L13, measured in docs/research/batch03_l13_measured.md (movement §B, S5) and rebuilt for
# S1–S4 from the 2026-12-17 landscape replay, docs/research/batch03_l13_replay.md (decision D12, approved by the
# owner 2026-12-17: reference-first rebuild of S1–S4, then A rows; S5 floor half saws grow and kill).
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2 (baseline_physics), Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.
#
# Engine: the reference verb is a GRAVITY FLIP: a Jump press flips gravity, Nib falls to the ceiling, walks upside
# down on any underside, the next press flips him back; no normal jump. Measured: vertical accel ≈ 3 900 pt/s²
# (3 700–4 100) to a cap of 746 pt/s, the walk keeps its speed through a flip, steering in the air works.
# Replay §A (D12): NO flip in the air: a press flips only from a surface or within a short grace after leaving it
# (honoured 0.03–0.07 s, refused 0.18 s); presses in flight are ignored. Built as:
#   gap 1  ControlRule gravity_flip / flip_gravity / flip_max_fall, flip_in_air false + flip_grace_frames 5
#          (0.083 s, inside the measured 0.07–0.18 s window; Player.set_gravity_flip); bot routes are written as
#          flips ("jump 2" = one press);
#   gap 2  Stage kill_top_y: an open TOP kills: Nib's body above it = death (cause fall);
#   gap 3  moving_block follow_gravity / gravity_speed / gravity_accel / rest_* + spiked (+ spiked_sides, D12);
#   gap 4  zone_require FLOOR / CEILING ("standing on a floor" / "on an underside"); GROUNDED = either;
#   D12    moving_block side_gravity_dir (013·3 sideways gravity under I4), moving_exit hop_linear (013·3 rising
#          door), moving_block spiked_sides (013·4 lethal block sides).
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
GRACE_F = 5                       # D12: flip grace 5 f = 0.083 s (reference: honoured ≤ 0.07 s, refused 0.18 s)
FLIP_RULE = {"script": "control_rule", "gravity_flip": True, "flip_gravity": 3900.0, "flip_max_fall": 746.0,
             "flip_in_air": False, "flip_grace_frames": GRACE_F, "show_cue": False}
NO_ZONE = r(0, 0, 0, 0)


def FLIP():
    """Gap 1: the base gravity-flip rule (no air flip, a 5 f grace after leaving a surface)."""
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


def half_saw(name, x, y, **kw):
    """A small half saw on a surface (centre on it, behind the terrain), as the reference corridors (§C S5)."""
    return saw(name, v(x, y), 24.0, behind_terrain=True, **kw)


def col(x, w=48.0, y=48.0, h=672.0):
    return r(x, y, w, h)


def drop(name, rect, delay, speed=480.0, **kw):
    """A ledge that falls out of the room `delay` s after Nib stands on it (013·1 L2, replay: 480 pt/s linear)."""
    x, y, w, h = rect
    return block(name, rect, [{"to": v(0, 780.0 - y), "speed": speed, "hide": True}],
                 trigger_rect=r(x, y - 48.0, w, 48.0), zone_require="floor", trigger_delay=delay, **kw)


# ================================================================================================
# 013·1 Ceiling Hop (replay c02@155.2–199.6) — R1 Jump flips gravity (no jump, no flip in the air, a 5 f grace);
# no floor under the five ledges: falling out of the bottom kills; R2 the top over the start ledge is open (only
# C1 right of it): a flip there leaves the room; four ceilings with gaps, a flip under a gap leaves the room;
# R3 ledge L2 falls 0.08 s after Nib lands on it (480 pt/s): flip up at once; R4 a stub under the last ceiling,
# the door on the last ledge (static, ≈ 1167).
# A1 ledge L3 falls too, 0.3 s after a landing; A2 the last 96 pt of C2 retract as Nib walks under them;
# A3 (owner playtest 2026-12-17: "easier than the reference") teeth come down under C3 0.25 s after Nib lands on
# it upside down: from the falling L2 to C3, L3 and the stub there is no place to rest.
# ================================================================================================
S1_TO_L1 = ["grounded", "dir r", "to 110", "jump 2", "wait 30", "dir 0", "grounded", "dir r", "to 320", "dir 0",
            "wait 4", "jump 2", "grounded"]                       # start → C1 → L1
S1_TO_C2 = S1_TO_L1 + ["dir r", "to 410", "dir 0", "wait 4", "jump 2", "grounded", "dir r", "to 480"]
S1_TO_L3 = S1_TO_C2 + ["jump 2", "grounded", "jump 2", "wait 30", "dir 0", "grounded", "wait 4", "dir r", "jump 2",
                       "wait 25", "dir 0", "grounded"]
S1_TO_C3 = S1_TO_C2 + ["jump 2", "grounded", "jump 2", "wait 30", "dir 0", "grounded"]
S1_SOLUTION = S1_TO_L3 + ["dir r", "jump 2", "grounded", "wait 4", "jump 2", "grounded", "dir l", "to 1170",
                          "clear 240"]
S1 = {
    "spawn": v(72, 480), "kill_y": KILL_Y, "props": props(main_floor_y=480.0),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 480, 144, 48),
               r(192, 0, 144, 48), r(384, 0, 144, 48), r(672, 0, 240, 48), r(960, 0, 288, 48),
               r(1104, 48, 48, 48),
               r(288, 480, 144, 48), r(1104, 480, 144, 48)],          # L2, L3 and C2's end are nodes
    "nodes": [
        FLIP(),
        drop("L2", r(576, 480, 144, 48), 0.08),
        drop("L3", r(864, 480, 144, 48), 0.3),
        block("C2End", r(528, 0, 96, 48), [{"to": v(0, -96), "time": 0.12, "hide": True}],
              trigger_rect=r(528, 48, 96, 48), zone_require="ceiling"),
        ("trap", "C3Teeth", {"script": "sliding_hazard", "spikes_pos": v(672, 48), "count": 10, "ceiling": True,
                             "start_hidden": True, "offset": v(0, 0), "rise_time": 0.05,
                             "trigger_rect": r(672, 48, 240, 48), "zone_require": "ceiling",
                             "trigger_delay": 0.25}),
        ("exit", "Exit", {"position": v(1170, 480)}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Find the flip: from the ledge to the ceilings and back; a ledge gives way under you, so flip at once.",
        "mechanic": "control_rule",
        "tags": ["controls", "first_contact", "inversion", "ceiling", "drop", "hidden", "timing"],
        "par": 11.0, "deaths": (4, 9), "naive_dies": True,
        "solution": S1_SOLUTION,
    },
    "name": "Ceiling Hop",
    "map": [
        ("R1", "Jump flips gravity (no jump; no flip in the air, only on a surface or just after leaving it); no "
               "floor under the ledges: falling out of the bottom kills", ["Flip", "@terrain"], "RETAINED"),
        ("R2", "Open top over the start ledge and at the ceiling gaps: a flip there leaves the room",
         ["@stage.kill_top_y"], "RETAINED"),
        ("R3", "Ledge L2 falls 0.08 s after Nib lands on it, at 480 pt/s: flip up at once", ["L2"], "RETAINED"),
        ("R4", "A stub under the last ceiling; the door on the last ledge, there from the start", ["@terrain", "@exit"],
         "RETAINED"),
        ("A1", "Ledge L3 falls too, 0.3 s after a landing", ["L3"], "ADDED"),
        ("A2", "C2's last 96 pt retract as Nib walks under them upside down: he falls up out of the room",
         ["C2End"], "ADDED"),
        ("A3", "Teeth come down under C3 0.25 s after Nib lands on it upside down: flip down to L3 at once",
         ["C3Teeth"], "ADDED"),
    ],
    "wrong": [
        ("flip up from the start ledge", ["grounded", "wait 4", "jump 2", "wait 90"], []),
        ("walk off the start ledge", ["dir r", "to 300", "wait 60"], []),
        ("late flip after walking off L1 (no air flip)", S1_TO_L1 + ["dir r", "to 445", "wait 10", "jump 2",
                                                                    "wait 90"], []),
        ("land on C2's end", S1_TO_L1 + ["dir r", "to 400", "jump 2", "wait 34", "dir 0", "wait 90"], ["C2End"]),
        ("stand on L2", S1_TO_C2 + ["jump 2", "grounded", "dir 0", "wait 90"], ["L2"]),
        ("stand on L3", S1_TO_L3 + ["wait 60"], ["L3"]),
        ("rest on C3", S1_TO_C3 + ["wait 60"], ["L2", "C3Teeth"]),
    ],
    "why": "The reference room and its falling ledge; a second ledge gives way too and the second ceiling ends under your feet.",
    "decisions": [
        "D12 (owner 2026-12-17): rebuilt from the replay: 5 ledges (top 480 as the reference), 4 ceilings, open top "
        "over the start, L2 drop, stub, door on the last ledge ≈ 1170 (ref ≈ 1167)",
        "Flip grace 5 f (0.083 s): inside the measured window (honoured 0.07 s, refused 0.18 s); the exact grace is "
        "UNKNOWN (deferred, owner-approved 2026-12-17)",
        "L2 drop: trigger = standing on L2, 0.08 s (measured 0.07–0.10 s), then 480 pt/s linear out of the room",
        "UNKNOWN (deferred, owner-approved 2026-12-17): whether L1 / L4 fall after a longer stand (the owner stood "
        "0.8 s on L1); ours: they stay (A1 makes L3 fall)",
        "A1 L3 0.3 s: the owner stood 0.24 s on L3 and it did not move, so 0.3 s keeps his route possible",
        "Owner playtest 2026-12-17 (\"easier than the reference\"): re-measured against the replay, ours already "
        "matches it (ceilings 192–336 / 384–624 / 672–912 / 960–1248 vs ref 186–329 / 377–614 / 666–903 / 951–1240, "
        "ledges, stub, door 1170 vs 1167, ledge top 480, L2 0.08 s / 480 pt/s vs 0.07–0.10 s / 480, flip 3 900 / 746, "
        "grace 5 f inside 0.07–0.18 s): nothing to tighten, so A3 is added. In the reference the owner flipped down "
        "from C3 1.2 s after leaving L2 (c02@194.19 → 195.39, ≈ 0.6 s after landing); ours gives 0.25 s (15 f) on "
        "C3, then L3 0.3 s and the stub. Tier D4 → D5 (suite 19 estimate D6; narrowest window 11 f ≥ the D5 "
        "floor 6 f)",
    ],
}

# ================================================================================================
# 013·2 Sliding Sky (replay c02@202.0 → c03@22.5) — R1 floor with 5 pillars (48 × 96) and 4 hanging islands;
# flips hop the pillars via the islands; R2 at the first flip under I1 the sky ceiling slides right (171 pt/s,
# linear) to the right wall and is gone: the top is open; R3 rising under I2's left part shrinks it to a 48 pt
# piece in 0.23 s (aimed at the old island, Nib leaves through the top); R4 the door is on the floor between P5
# and the right wall from the start: P5 is passed by riding the sky's underside before it leaves, then a flip
# down beyond P5. A1 I3 shrinks the same way when Nib rises under it; A2 teeth come down under I4 0.3 s after
# Nib stands on it.
# ================================================================================================
S2_TO_I4 = ["grounded", "dir r", "to 80"] + ["jump 2", "grounded"] * 7     # I1, floor, I2, floor, I3, floor, I4
S2_SOLUTION = S2_TO_I4 + ["to 1212", "dir 0", "wait 4", "jump 2", "grounded", "dir l", "to 1212", "clear 240"]
#            off I4's right end upside down onto the sliding sky, over P5 on it, flip down onto the door
S2_PIL = [168.0, 408.0, 648.0, 888.0, 1128.0]
# Owner playtest 2026-12-17 ("easier than the reference"): the sky's left edge must reach P5's right edge as late
# after its start as in the reference: ref 163 → P5 end 1140 = 977 pt (5.71 s at 171 pt/s); ours P5 ends at 1176, so
# the sky starts at 1176 − 977 ≈ 198 (it started at 144: 1032 pt, 0.30 s more). It then reaches the right wall
# 6.1 s after it starts, as measured (U8; from 144 it took 6.4 s).
S2_SKY_X = 198.0
S2 = {
    "spawn": v(72, 480), "kill_y": KILL_Y, "props": props(),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 480, 1200, 240),
               r(96, 48, 144, 48), r(816, 48, 144, 48)] + [r(x, 384, 48, 96) for x in S2_PIL],
    "nodes": [
        FLIP(),
        block("Sky", r(S2_SKY_X, 0, 1248 - S2_SKY_X, 48), [{"to": v(1248 - S2_SKY_X, 0), "speed": 171.0 * WALK_K,
                                                           "hide": True}],
              trigger_rect=r(96, 96, 144, 288), zone_require="airborne", trigger_delay=0.2, behind_terrain=True),
        block("I2", r(336, 48, 144, 48), [{"to": v(48, 0), "time": 0.23, "size": v(48, 48)}],
              trigger_rect=r(312, 192, 72, 192), zone_require="airborne"),
        block("I3", r(576, 48, 144, 48), [{"to": v(48, 0), "time": 0.23, "size": v(48, 48)}],
              trigger_rect=r(552, 192, 72, 192), zone_require="airborne"),
        ("trap", "I4Teeth", {"script": "sliding_hazard", "spikes_pos": v(816, 96), "count": 6, "ceiling": True,
                             "start_hidden": True, "offset": v(0, 0), "rise_time": 0.05,
                             "trigger_rect": r(816, 96, 144, 48), "zone_require": "ceiling",
                             "trigger_delay": 0.3}),
        ("exit", "Exit", {"position": v(1212, 480), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Hop the pillars by flipping to the islands, then ride the sliding sky over the last pillar before it is gone.",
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
        ("R4", "The door is on the floor between P5 and the right wall from the start: pass P5 on the sky's "
               "underside before the sky has gone, flip down beyond it", ["@exit", "Sky"], "RETAINED"),
        ("A1", "I3 shrinks the same way when Nib rises under it", ["I3"], "ADDED"),
        ("A2", "Teeth come down under I4 0.3 s after Nib stands on it: flip down at once", ["I4Teeth"], "ADDED"),
    ],
    "wrong": [
        ("flip under I2's left edge", ["grounded", "dir r", "to 100", "dir 0", "wait 6", "jump 2", "grounded",
                                       "dir r", "to 228", "jump 2", "grounded", "dir l", "to 350", "dir 0",
                                       "wait 8", "jump 2", "wait 90"], ["Sky", "I2"]),
        ("stand on I4", S2_TO_I4 + ["dir l", "wait 6", "dir 0", "wait 60"], ["I4Teeth"]),
        ("too late for the sky over P5", S2_TO_I4 + ["dir l", "wait 6", "dir 0", "wait 4", "jump 2", "grounded",
                                                     "dir r", "to 1040", "dir 0", "wait 300", "jump 2", "wait 90"],
         ["Sky"]),
    ],
    "why": "The reference sky race over the last pillar, with a second island that shrinks and teeth under the last one.",
    "decisions": [
        "D12 (owner 2026-12-17): door on the floor between P5 and the right wall (ref ≈ 1174–1217; ours 1197–1227), "
        "present from the start; reached by riding the sky's underside over P5 (the owner's route)",
        "I3 / I4 are static in the reference (replay U7): A1 (I3 shrink) and A2 (I4 teeth) are ADDED only",
        "naive_dies off: a Nib who only holds right stops at P1 (no jump in this level) and lives; every flip route "
        "is tested by the wrong routes",
        "Sky speed 171 pt/s as measured (our walk 244 = the reference 243), slides to the right wall and is gone "
        "(U8 confirmed). Sky trigger: 0.2 s after Nib is airborne under I1 (measured 0.17–0.43 s)",
        "Proportions: pillars 48 × 96 (ref 46 × 94), islands 144 → 48 (ref 140 → 46), on the 48 pt module",
    ],
}

# ================================================================================================
# 013·3 Elevator Door (replay c03@44.0–73.8) — R1 start ledge, no floor and no ceiling: low platforms and high
# islands alternate, each reached by a flip; R2 walking off without a flip falls out of the bottom; a flip under
# the open sky leaves the room; R3 the right side is open (leaving it kills); R4 on reaching the last island I4's
# underside, I4 sinks (121 pt/s) and the door on its pedestal rises (83 pt/s); R5 Jump under I4 turns gravity
# sideways: Nib falls right at a fixed height and enters the door in that fall once it has risen to his height
# (too early: over the door and out of the right side). A1 platform P2 falls 0.35 s after Nib lands on it;
# A2 island I3 slides 96 pt right as Nib rises toward it.
# ================================================================================================
S3_I4 = 960.0
S3_TO_P2 = ["grounded", "dir r", "to 100", "dir 0", "wait 4", "jump 2", "grounded", "dir r", "to 180", "dir 0",
            "wait 2", "jump 2", "wait 10", "dir r", "wait 16", "dir 0", "grounded", "dir r", "jump 2", "wait 40",
            "dir 0", "grounded", "dir r", "jump 2", "grounded"]      # ledge → I1 → P1 → I2 → P2
S3_TO_P3 = S3_TO_P2 + ["jump 2", "wait 40", "dir 0", "grounded", "dir r", "jump 2", "wait 10", "dir 0", "grounded"]
S3_TO_I4 = S3_TO_P3 + ["dir r", "to 900", "jump 2", "wait 40", "dir 0", "grounded"]
S3_SOLUTION = S3_TO_I4 + ["wait 100", "jump 2", "clear 240"]
S3 = {
    "spawn": v(72, 528), "kill_y": KILL_Y, "props": props(open_sides=True),
    "solids": [r(0, 0, 48, 720), r(48, 528, 96, 48), r(240, 576, 144, 48), r(96, 48, 144, 48),
               r(384, 48, 144, 48), r(816, 576, 144, 48)],              # P2, I3, I4 and the pedestal are nodes
    "nodes": [
        FLIP(),
        ("trap", "P2", {"script": "collapsing_floor", "segment_rect": r(528, 576, 144, 48),
                        "trigger_rect": r(528, 552, 144, 24), "shake_time": 0.35}),
        block("I3", r(672, 48, 144, 48), [{"to": v(96, 0), "time": 0.3}],
              trigger_rect=r(624, 192, 48, 384), zone_require="airborne"),
        block("I4", r(S3_I4, 48, 144, 48), [{"to": v(0, 760), "speed": 121.0, "hide": True}], side_gravity_dir=1,
              trigger_rect=r(S3_I4, 96, 144, 48), zone_require="ceiling"),
        block("Pedestal", r(1152, 528, 48, 48), [{"to": v(0, -620), "speed": 83.0, "hide": True}],
              fire_with=Path("../I4")),
        ("trap", "Door", {"script": "moving_exit", "anchors": [v(1176, 528), v(1176, -92)], "triggers": [],
                          "hop_arcs": [0.0], "hop_times": [620.0 / 83.0], "hop_open": [True], "hop_linear": True,
                          "door_enter_airborne": True, "fire_with": Path("../I4")}),
    ],
    "def": {
        "difficulty": 4,
        "goal": "Flip from platform to island across the open room; ride the last island down and turn gravity sideways into the rising door.",
        "mechanic": "control_rule",
        "tags": ["controls", "inversion", "ceiling", "relocate", "timing", "exit", "drop"],
        "par": 14.0, "deaths": (3, 8), "naive_dies": True,
        "solution": S3_SOLUTION,
    },
    "name": "Elevator Door",
    "views": {"frames": [236, 290]},
    "map": [
        ("R1", "No floor, no ceiling: platforms and islands alternate, each reached by a flip; a flip under the "
               "open sky leaves the room", ["Flip", "@terrain", "@stage.kill_top_y"], "RETAINED"),
        ("R2", "Walking off the start ledge without a flip falls out of the bottom", ["@terrain"], "RETAINED"),
        ("R3", "The right side is open: leaving it kills", ["@stage.open_sides"], "RETAINED"),
        ("R4", "Reaching I4's underside makes I4 sink (121 pt/s) and the door rise on its pedestal (83 pt/s)",
         ["I4", "Pedestal", "Door"], "RETAINED"),
        ("R5", "Jump under I4 turns gravity sideways: Nib falls right at his height and enters the door in that "
               "fall once it has risen to him; too early he flies over it and out of the right side",
         ["I4", "Door", "@stage.open_sides"], "RETAINED"),
        ("A1", "Platform P2 falls 0.35 s after Nib lands on it: flip up at once", ["P2"], "ADDED"),
        ("A2", "Island I3 slides 96 pt right as Nib rises toward it", ["I3"], "ADDED"),
    ],
    "wrong": [
        ("walk off the start ledge", ["dir r", "to 300"], []),
        ("stand on platform P2", S3_TO_P2 + ["dir 0", "wait 90"], ["P2"]),
        ("rise straight under I3's old place", S3_TO_P2 + ["dir 0", "wait 2", "jump 2", "wait 120"], ["I3"]),
        ("jump under I4 at once (door still low)", S3_TO_I4 + ["wait 8", "jump 2", "wait 90"], ["I4", "Door"]),
        ("ride I4 down to the end", S3_TO_I4 + ["wait 480"], ["I4"]),
        ("jump under I4 too late (under the door)", S3_TO_I4 + ["wait 125", "jump 2", "wait 240"],
         ["I4", "Pedestal"]),
    ],
    "why": "The reference elevator and sideways fall into the rising door, after a platform that gives way and an island that moves.",
    "decisions": [
        "D12 (owner 2026-12-17): rebuilt from the replay: open right side, I4 elevator (121 pt/s) + rising door on "
        "a pedestal (83 pt/s), sideways gravity on Jump under I4 (engine: moving_block side_gravity_dir, "
        "moving_exit hop_linear)",
        "UNKNOWN (deferred, owner-approved 2026-12-17): whether Jump turns gravity sideways elsewhere than under I4; "
        "ours: only under I4 (any other press flips)",
        "UNKNOWN: where I4 and the door stop. Ours: I4 sinks out of the bottom and the door rises out of the top, so a "
        "Nib who waits is carried out of the room (natural death, softlock rule) and a late jump hits the pedestal, "
        "which rises past him, and he falls out of the right side",
        "Layout on the reference positions (P1 240, I2 384, P2 528, I3 672, P3 816, I4 960, pedestal 1152; ref 231, "
        "377, 520, 666, 809, 951, 1146)",
    ],
}

# ================================================================================================
# 013·4 Flip Block (replay c03@76.8–180.3) — R1 only ceiling C1 at the start, open top elsewhere; left and right
# ledges, two bars over an open bottom; spawn in the tunnel between the bars (x ≈ 640); door on the right ledge
# from the start; R2 a block in a vertical lane under C1's right part falls with the gravity like a body
# (accelerates to ≈ 900 pt/s, a flip slows and reverses it): out of the bottom after a flip down, up to its dock
# under C1 after a flip up; it kills on every face (teeth top / bottom and jagged sides); R3 the wall nub retracts
# when Nib comes within ≈ 29 pt and three ceiling pieces slide in (0–96, 624–672 with a bump, 912–1056): the
# right piece is the only way to the door. A1 teeth pop on the upper bar's right end 0.25 s after Nib walks onto
# it: flip up to the right piece before them (the flip point narrows to ≈ 12 f).
# ================================================================================================
S4_ACC = 3900.0                     # U13: the block's gravity = Nib's flip gravity (step growth 1.5–2 cap/frame²)
S4_CAP = 900.0                      # U13: cap 10.5 cap/frame ≈ 315 cap/s ≈ 900 pt/s
S4_RAMP = S4_CAP * S4_CAP / (2.0 * S4_ACC)      # 103.8 pt to reach the cap from a rest


def s4_depth(t):
    """Top of a rest below the room (y 720) from which the accelerating block enters the room t s after a flip up."""
    return 720.0 + S4_RAMP + S4_CAP * (t - S4_CAP / S4_ACC)


S4_RESET = round(s4_depth(0.5))     # FlipBlock reset rest (1066): in the room 0.5 s after the first flip up
S4_FALL = round(s4_depth(0.8))      # FlipBlock post-fall rest: in the room 0.8 s after a flip up (replay 0.80 s)
S4_TO_C1 = ["grounded", "dir l", "to 445", "jump 2", "wait 40", "dir 0", "grounded"]   # tunnel → off the lower
#            bar's left end, flip at once, across the lane before the block comes → C1
S4_TO_LEDGE = S4_TO_C1 + ["dir l", "wait 8", "jump 2", "wait 12", "dir 0", "grounded"]
S4_NUB = ["dir l", "to 66", "dir 0", "wait 4", "jump 2", "grounded", "wait 4", "jump 2", "grounded"]
S4_C1_BAR = ["dir r", "to 200", "jump 2", "wait 20", "dir 0", "grounded", "dir r", "jump 2", "wait 30", "dir 0",
             "grounded"]                                   # up to C1, down over the lane at once
S4_TO_BAR = S4_TO_LEDGE + S4_NUB + S4_C1_BAR
S4_SOLUTION = S4_TO_BAR + ["dir r", "to 752", "jump 2", "wait 42", "dir 0", "grounded", "dir r", "to 1030",
                           "jump 2", "wait 10", "dir 0", "grounded", "dir r", "to 1164", "clear 240"]
S4 = {
    # hud_solid_progress (owner 2026-12-18, look only): the centre piece + bump (x 624–672, down to y 66) slide in
    # under the HUD stage-progress chip (x ≈ 556–740, y ≈ 34–56) as in the reference, and showed through its 35 %
    # fill; the chip is drawn opaque here, the pieces are unchanged.
    "spawn": v(640, 672), "kill_y": KILL_Y, "props": props(main_floor_y=672.0, hud_solid_progress=True),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(192, 0, 144, 48), r(48, 528, 192, 48),
               r(1056, 528, 192, 48), r(432, 576, 384, 48), r(432, 672, 384, 48)],
    "nodes": [
        FLIP(),
        block("FlipBlock", r(288, 48, 48, 48), behind_terrain=False, crush=True, spiked=True, spiked_sides=True,
              spiked_silhouette=True, stone=True, follow_gravity=True, gravity_speed=S4_CAP, gravity_accel=S4_ACC,
              rest_top=r(288, 48, 48, 48), rest_bottom=r(288, S4_RESET, 48, 48), rest_fall=r(288, S4_FALL, 48, 48)),
        block("Nub", r(48, 250, 18, 24), [{"to": v(-18, 0), "snap": True, "hide": True}], behind_terrain=True,
              trigger_rect=r(48, 221, 47, 82)),
        block("PieceL", r(48, -48, 48, 48), [{"to": v(0, 48), "time": 0.13}], start_hidden=True,
              fire_with=Path("../Nub")),
        block("PieceC", r(624, -48, 48, 48), [{"to": v(0, 48), "time": 0.13}], start_hidden=True,
              fire_with=Path("../Nub")),
        block("PieceBump", r(630, -18, 36, 18), [{"to": v(0, 66), "time": 0.13}], start_hidden=True,
              fire_with=Path("../Nub")),
        block("PieceR", r(912, -48, 144, 48), [{"to": v(0, 48), "time": 0.13}], start_hidden=True,
              fire_with=Path("../Nub")),
        pop_spikes("BarTeeth", 720, 576, 4, trigger_rect=r(720, 528, 96, 48), zone_require="floor",
                   trigger_delay=0.25),
        ("exit", "Exit", {"position": v(1164, 528), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Every flip moves the toothed block too; find what the wall nub does, then cross over the lane before the block comes.",
        "mechanic": "moving_block",
        "tags": ["controls", "inversion", "ceiling", "crush", "timing", "spikes", "hidden", "switch"],
        "par": 16.0, "deaths": (5, 12), "naive_dies": True,
        "solution": S4_SOLUTION,
    },
    "name": "Flip Block",
    "views": {"frames": [110, 240]},
    "map": [
        ("R1", "Only C1 at the start, open top elsewhere; ledges and bars over an open bottom; spawn in the tunnel "
               "between the bars; the door on the right ledge from the start",
         ["Flip", "@terrain", "@stage.kill_top_y", "@spawn", "@exit"], "RETAINED"),
        ("R2", "A block in a lane under C1 falls with the gravity like a body (accelerates to ≈ 900 pt/s, a flip "
               "slows and reverses it): out of the bottom after a flip down, up to its dock after a flip up; in the "
               "room 0.5 s after the life's first flip up, 0.8 s after a later one; it kills on every face",
         ["FlipBlock"], "RETAINED"),
        ("R3", "The wall nub retracts when Nib comes within ≈ 29 pt and three ceiling pieces slide in (they last the "
               "life): the right piece is the only way to the door", ["Nub", "PieceL", "PieceC", "PieceBump",
                                                                       "PieceR"], "RETAINED"),
        ("A1", "Teeth pop on the upper bar's right end 0.25 s after Nib walks onto it: flip up to the right piece "
               "before them", ["BarTeeth"], "ADDED"),
    ],
    "wrong": [
        ("walk off the lower bar", ["dir l", "to 380", "wait 60"], []),
        ("walk on C1 into the docked block", S4_TO_C1 + ["dir r", "wait 90"], ["FlipBlock"]),
        ("stand under the dock", S4_TO_LEDGE + ["dir r", "to 200", "jump 2", "wait 20", "dir 0", "grounded",
                                                 "wait 120"], ["FlipBlock"]),
        ("go for the door before the nub", S4_TO_LEDGE + ["dir r", "to 200", "jump 2", "wait 20", "dir 0",
                                                          "grounded", "dir r", "jump 2", "wait 30", "dir 0",
                                                          "grounded", "dir r", "to 752", "jump 2", "wait 90"],
         ["FlipBlock"]),
        ("stop on the upper bar's end", S4_TO_BAR + ["dir r", "to 790", "dir 0", "wait 60"], ["Nub", "BarTeeth"]),
        ("flip up too early for the right piece", S4_TO_BAR + ["dir r", "to 700", "jump 2", "wait 90"], ["Nub"]),
        ("flip up under the centre piece's place before the nub", S4_TO_LEDGE + S4_C1_BAR + ["dir r", "to 640",
                                                                                            "dir 0", "wait 2",
                                                                                            "jump 2", "wait 90"],
         ["FlipBlock"]),
    ],
    "why": "The reference flip block (now deadly on every face), the nub that brings the ceilings, and teeth that shorten the last flip point.",
    "decisions": [
        "D12 (owner 2026-12-17): rebuilt from the replay: spawn x 640 feet 672 in the tunnel (U16), door on the "
        "right ledge from the start ≈ 1164 (U10), only C1 at the start, nub trigger + three ceiling pieces "
        "(U14 / U15), the block kills on its sides (U11: engine moving_block spiked_sides, the reference block's "
        "jagged sides drawn as side teeth: every lethal face looks lethal, VTC)",
        "U13: FlipBlock keeps the falling-body model (accel 3 900, cap 900); reset rest: in the room 0.5 s after "
        "the life's first flip up; post-fall rest: 0.8 s after a later flip up (replay 0.80 s, the old run "
        "0.97–1.30 s: the tighter end)",
        "Nub: proximity trigger, zone = the nub + 29 pt (≈ 10 cap), any state (4/4 incl. a falling pass); it goes "
        "into the wall at once (one frame); pieces slide in from above the room in 0.13 s and reset at a death",
        "Owner playtest 2026-12-17 (bug: walking right on the upper bar, one flip up near the top did not kill): "
        "the three ceiling pieces waited above the room (y −48–0) SOLID before the nub, so a flip up under the "
        "centre piece's place (Nib x 600–682, probe from the upper bar every 6–12 pt) stood him on an invisible "
        "ceiling at the top edge (feet y 0); the right piece's place did the same (912–1056). Reference: at the life "
        "start only C1 is there, everything else is open top (replay S4 room table, c03@78.0). Fix: the pieces are "
        "start_hidden (no collision, not drawn) until the nub fires them; probe after the fix: every flip up from "
        "the upper bar before the nub leaves the room; after the nub, ≈ 606–660 lands on the centre piece as before. "
        "Wrong route 'flip up under the centre piece's place before the nub'",
        "Owner playtest 2026-12-17 (the block's look was ugly, 'like the reference is fine'): the reference block is "
        "one dark silhouette in the terrain / spike colour, a 48 pt body with three stepped teeth on top and three "
        "under it, straight sides (frames c03@170–172). Ours: moving_block spiked_silhouette: body and 16 pt teeth "
        "(12 pt tall, as before) drawn as one silhouette in the spike ink (our hazard colour, so every face reads as "
        "lethal, VTC), no stone face or side teeth; its sides kill on contact (4 pt strip: the 3 pt collider / "
        "hurtbox gap + 1, U11) instead of 12 pt side teeth. Top / bottom teeth hazard keeps its 12 pt height",
        "Owner 2026-12-18 (look only): the centre piece's bump reaches y 66 under the HUD stage-progress chip and showed "
        "through its 35 % fill (the reference draws its stage squares over the same piece) → Stage.hud_solid_progress: the "
        "chip is filled opaque (HUD_FILL over the sky, the colour it has on an open sky); pieces, collision and play unchanged",
        "UNKNOWN (deferred, owner-approved 2026-12-17): touching the nub (it always retracts first) and the centre "
        "piece's contact behaviour; ours: plain terrain",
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
S5_GROW = 42.0                      # D12: a floor half saw grows to r 42 (from 24) when Nib walks into it


def s5_grow(x):
    """Owner statement 2026-12-17: walking into a floor half saw makes it grow and kill. Zone: standing on the
    floor within 12 pt of the disc (r 24); it grows to S5_GROW in 0.08 s."""
    return {"trigger_rect": r(x - 36.0, 480.0, 72.0, 48.0), "zone_require": "floor",
            "steps": [{"radius": S5_GROW, "radius_time": 0.08}]}


S5 = {
    "spawn": v(96, 528), "kill_y": KILL_Y, "props": props(),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 0, 1056, 96), r(48, 528, 1200, 192),
               r(48, 240, 96, 144), r(144, 336, 96, 48), r(240, 240, 864, 144),
               r(432, 96, 48, 48), r(720, 96, 48, 48), r(1008, 96, 48, 48),
               r(288, 192, 48, 48), r(864, 192, 48, 48)],
    "nodes": [FLIP()] + [half_saw("Low" + n, x, y, **(s5_grow(x) if n[0] == "F" else {}))
                         for n, x, y in S5_LOW_SAWS] + [
        block("Roof", r(1104, 0, 144, 96), [{"to": v(0, -96), "time": 0.03, "hide": True}],
              trigger_rect=r(1104, 288, 144, 96), zone_require="airborne"),
        saw("ShaftSaw", v(1176, 528), 24.0, start_hidden=True, behind_terrain=True, steps=[{"rise": 0.07, "z": 0}],
            trigger_rect=r(1104, 480, 144, 48), zone_require="grounded", trigger_delay=0.3),
        saw("Chase", v(1368, 168), 72.0, start_hidden=True,
            steps=[{"to": v(192, 168), "speed": 280.0 * WALK_K}, {"to": v(192, 312), "time": 0.3, "z": 0}],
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
        ("R6", "A floor half saw grows and kills when Nib walks into it (owner statement 2026-12-17)",
         ["Low" + n for n, _, _ in S5_LOW_SAWS if n[0] == "F"], "RETAINED"),
        ("A1", "A half saw pops out of the shaft floor 0.3 s after Nib lands there: flip at once", ["ShaftSaw"],
         "ADDED"),
        ("A2", "The second upper floor block slides 48 pt right as Nib flips over it", ["B2"], "ADDED"),
    ],
    "wrong": [
        ("walk into the first floor saw", ["dir r", "to 400", "wait 30"], ["LowF1"]),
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
        "Replay U17: the ceiling half saw kills. D12 (owner statement 2026-12-17): walking into the floor half saw "
        "makes it grow and kill: each floor half saw grows to r 42 in 0.08 s when Nib stands within 12 pt of it",
        "UNKNOWN (deferred, owner-approved 2026-12-17): saw start on landing or an x line (U18), the pit for a "
        "floor walker (U19); ours keep the draft's hardest reading",
        "D12: no flip in the air (5 f grace); every route flips from a surface",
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
        "Owner playtest 2026-12-17 (a saw showed its whole disc): the shaft pop-up (A1) rose behind the floor and "
        "then came in front of it, a full disc on the shaft floor; it now rises with z 0 and stays a half disc behind "
        "the floor, as the corridor half saws (the 011 pop-up fix). The chasing saw's last step (into the pit) is z 0 "
        "too, so it sinks into the pit instead of being drawn over the terrain around it (measured: it rolled into "
        "the pit). Kill circles unchanged: the hidden halves are inside terrain, out of Nib's reach",
    ],
}

STAGES = [S1, S2, S3, S4, S5]
