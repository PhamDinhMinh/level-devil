# Level 013 · Gravity Flip (D4–D5). Phase 4.3 Batch 03. DRAFT (pre Design Gate): not for production; every
# stage waits for the owner's review, the phone checks and the engine work listed in "decisions".
# Reference: reference L13, measured in docs/research/batch03_l13_measured.md (movement §B, stages §C).
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2 (baseline_physics), Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.
#
# ENGINE GAP 1 (blocking): the reference verb is a GRAVITY FLIP: every Jump press flips gravity (also in the air,
# §B), Nib falls to the ceiling, walks upside down on any underside, the next press flips him back; no normal jump.
# Measured: vertical accel ≈ 3 900 pt/s² (3 700–4 100) to a cap of 746 pt/s, the walk keeps its speed through a
# flip, steering in the air works. The engine has no gravity sign (TRAP_CATALOG #17 ⏳). Every stage carries the
# rule node FLIP() with the PROPOSED ControlRule fields below; until they exist Godot ignores them and Nib jumps
# normally, so the bot routes (written as flips: "jump 2" = one press) cannot pass suite 19 yet.
# ENGINE GAP 2: an open TOP kills (§B: 11 deaths); Stage has open_sides and kill_y only → proposed prop
# "kill_top_y" (Nib's body above it = death, cause fall), written in props.
# ENGINE GAP 3 (013·4): a hazard block that falls with the current gravity sign (§C S4) → proposed moving_block
# field "follow_gravity" (+ "gravity_speed", rest rects), written on the node.
# ENGINE GAP 4: zone_require has GROUNDED / AIRBORNE only; "standing on a ceiling" / "a flip" are not trigger
# conditions. Triggers below use GROUNDED (to be read as "standing on floor OR ceiling") or AIRBORNE.
# Walk speed: the reference walks at 243 pt/s (§B); ours stays on the P-S2 baseline (165): never re-tuned per
# level (LEVEL_PRODUCTION_GUIDE §0). Horizontal speeds that RACE Nib's walk (the S2 sky, the S5 saw) keep the
# measured ratio to the walk (x WALK_K = 165 / 243), so the race is exactly as tight as the reference; all other
# speeds and timings are the measured ones.

LEVEL = {
    "name": "Gravity Flip",
    "reference": "reference L13",
    "goal": "Jump no longer jumps: it flips gravity. Ceilings are floors, and the sky is a pit.",
    "tags": ["controls", "inversion", "ceiling", "chase", "saw"],
}

KILL_Y = 780.0
WALK_K = 165.0 / 243.0          # our walk / the reference walk (§B)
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
        "solution": ["grounded", "dir r", "to 200", "jump 2", "wait 30", "to 470", "jump 2", "wait 30",
                     "to 560", "jump 2", "wait 30", "to 760", "jump 2", "to 1152", "clear 240"],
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
        ("ride the second ceiling to its end", ["grounded", "dir r", "to 200", "jump 2", "wait 30", "to 470",
                                                 "jump 2", "wait 30", "to 560", "jump 2", "wait 30", "to 900"],
         ["C2End"]),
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
# islands; R2 at the first flip under I1 the sky ceiling slides right (171 pt/s x WALK_K, linear) and leaves: the top is
# open; R3 rising under I2's left part shrinks it to its middle 48 pt in 0.23 s (aimed at the old island, Nib
# leaves through the top). Door UNKNOWN (never seen: the owner skipped) → ours on the floor at the far right.
# A1 I3 shrinks the same way when Nib rises under it; A2 P5 rises 48 pt as Nib drops toward the floor before it.
# ================================================================================================
S2_ISL = [96.0, 336.0, 576.0, 816.0]
S2_PIL = [168.0, 408.0, 648.0, 888.0, 1128.0]
S2 = {
    "spawn": v(72, 480), "kill_y": KILL_Y, "props": props(),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 480, 1200, 240),
               r(96, 48, 144, 48), r(816, 48, 144, 48)] + [r(x, 384, 48, 96) for x in S2_PIL[:4]],
    "nodes": [
        FLIP(),
        block("Sky", r(144, 0, 1104, 48), [{"to": v(1104, 0), "speed": 171.0 * WALK_K, "hide": True}],
              trigger_rect=r(96, 96, 144, 288), zone_require="airborne", trigger_delay=0.2, behind_terrain=True),
        block("I2", r(336, 48, 144, 48), [{"to": v(48, 0), "time": 0.23, "size": v(48, 48)}],
              trigger_rect=r(312, 192, 72, 192), zone_require="airborne"),
        block("I3", r(576, 48, 144, 48), [{"to": v(48, 0), "time": 0.23, "size": v(48, 48)}],
              trigger_rect=r(600, 192, 96, 192), zone_require="airborne"),
        block("P5", r(1128, 384, 48, 96), [{"to": v(0, -48), "time": 0.2}],
              trigger_rect=r(984, 96, 120, 288), zone_require="airborne", zone_dir=1),
        ("exit", "Exit", {"position": v(1212, 480), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Hop the pillars by flipping to the islands while the sky slides away; aim for the middle of each island.",
        "mechanic": "moving_block",
        "tags": ["controls", "inversion", "ceiling", "relocate", "size", "bait", "timing"],
        "par": 14.0, "deaths": (4, 9), "naive_dies": True,
        "solution": ["grounded", "dir r", "to 140", "jump 2", "wait 30", "to 250", "jump 2", "wait 30",
                     "to 400", "jump 2", "wait 30", "to 500", "jump 2", "wait 30", "to 640", "jump 2", "wait 30",
                     "to 740", "jump 2", "wait 30", "to 860", "jump 2", "wait 30", "to 980", "jump 2", "wait 30",
                     "to 1212", "clear 240"],
    },
    "name": "Sliding Sky",
    "map": [
        ("R1", "Floor with five pillars; hanging islands: flip up to an island to pass a pillar, flip down after it",
         ["Flip", "@terrain"], "RETAINED"),
        ("R2", "The first flip under I1 starts the sky ceiling sliding right (116 pt/s = 171 x WALK_K) until it is gone: the top "
               "is open", ["Sky", "@stage.kill_top_y"], "RETAINED"),
        ("R3", "Rising under I2's left part shrinks it to its middle 48 pt in 0.23 s: miss it and leave through "
               "the top", ["I2"], "RETAINED"),
        ("A1", "I3 shrinks the same way when Nib rises under it", ["I3"], "ADDED"),
        ("A2", "P5 rises 48 pt as Nib comes down before it (a taller last pillar)", ["P5"], "ADDED"),
    ],
    "wrong": [
        ("walk right into P1", ["dir r", "to 160", "wait 60"], []),
        ("flip under I2's left edge", ["grounded", "dir r", "to 140", "jump 2", "wait 30", "to 250", "jump 2",
                                       "wait 30", "to 350", "jump 2", "wait 90"], ["Sky", "I2"]),
    ],
    "why": "Same sliding sky and shrinking island, a second island that shrinks too and a last pillar that grows.",
    "decisions": [
        "ENGINE GAP 1, 2: see the header",
        "UNKNOWN (phone check §E1): the door was never seen (the owner skipped S2) → ours on the floor, far right",
        "UNKNOWN (phone check §E5): do I3 / I4 shrink, how far the sky slides; ours slides out of the room",
        "Sky speed 116 pt/s = measured 171 x 165/243 (same race against the walk). Sky trigger: 0.2 s after Nib is airborne under I1 (measured 0.17–0.43 s after leaving the floor)",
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
               r(384, 48, 144, 48), r(1056, 576, 192, 48), r(1248, 0, 48, 720)],
    "nodes": [
        FLIP(),
        ("trap", "P2", {"script": "collapsing_floor", "segment_rect": r(576, 576, 144, 48),
                        "trigger_rect": r(576, 552, 144, 24), "shake_time": 0.35}),
        block("I3", r(816, 48, 144, 48), [{"to": v(96, 0), "time": 0.3}],
              trigger_rect=r(720, 192, 96, 384), zone_require="airborne"),
        ("exit", "Exit", {"position": v(1176, 576), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 4,
        "goal": "Flip from platform to island and back without a floor under you or a roof over you.",
        "mechanic": "control_rule",
        "tags": ["controls", "inversion", "ceiling", "relocate", "timing"],
        "par": 12.0, "deaths": (3, 7), "naive_dies": True,
        "solution": ["grounded", "dir r", "to 150", "jump 2", "wait 30", "to 280", "jump 2", "wait 30",
                     "to 430", "jump 2", "wait 30", "to 500", "jump 2", "wait 30", "to 620", "jump 2", "wait 30",
                     "to 960", "jump 2", "wait 30", "to 1176", "clear 240"],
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
    ],
    "why": "Same open room of flips; a platform gives way and an island moves.",
    "decisions": [
        "ENGINE GAP 1, 2: see the header",
        "UNKNOWN (phone check §E1): the reference right half (traps, door) was not captured; ours from x 576",
    ],
}

# ================================================================================================
# 013·4 Flip Block — R1 ceiling blocks with open gaps (a flip under a gap leaves the room); left / right ledges,
# middle bars, open bottom; spawn low on the lower bar (the reference uses the full height); R2 a spiked block in
# a vertical lane falls with the gravity: down after a flip down, back up (docking under ceiling block 2) after a
# flip up, ≈ 900 pt/s, entering from below 0.5–0.9 s after the flip. Door UNKNOWN (the owner skipped) → ours
# on the right ledge. A1 a second lane block (right of the bars) that does the same.
# ================================================================================================
S4 = {
    "spawn": v(384, 672), "kill_y": KILL_Y, "props": props(main_floor_y=672.0),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 0, 48, 48), r(192, 0, 144, 48),
               r(912, 0, 144, 48), r(48, 528, 192, 48), r(1056, 528, 192, 48), r(432, 576, 384, 48),
               r(336, 672, 480, 48)],
    "nodes": [
        FLIP(),
        block("FlipBlock", r(288, 48, 48, 48), behind_terrain=False, crush=True,
              follow_gravity=True, gravity_speed=900.0, rest_top=r(288, 48, 48, 48),
              rest_bottom=r(288, 900, 48, 48)),
        block("FlipBlock2", r(864, 48, 48, 48), crush=True,
              follow_gravity=True, gravity_speed=900.0, rest_top=r(864, 48, 48, 48),
              rest_bottom=r(864, 900, 48, 48)),
        ("exit", "Exit", {"position": v(1176, 528), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Every flip moves the spiked block too: cross its lane only while it is at the other end.",
        "mechanic": "moving_block",
        "tags": ["controls", "inversion", "ceiling", "crush", "timing", "memory"],
        "par": 16.0, "deaths": (5, 12), "naive_dies": True,
        "solution": ["grounded", "dir l", "to 360", "jump 2", "wait 40", "dir l", "to 220", "jump 2", "wait 40",
                     "dir r", "to 450", "jump 2", "wait 40", "to 940", "jump 2", "wait 40", "to 1176",
                     "clear 300"],
    },
    "name": "Flip Block",
    "map": [
        ("R1", "Ceiling blocks with open gaps (a flip under a gap leaves the room), ledges, bars, open bottom; "
               "spawn low on the lower bar", ["Flip", "@terrain", "@stage.kill_top_y", "@spawn"], "RETAINED"),
        ("R2", "A spiked block in a vertical lane falls with the gravity (≈ 900 pt/s): down after a flip down, "
               "up to its dock under ceiling block 2 after a flip up", ["FlipBlock"], "RETAINED"),
        ("A1", "A second lane block right of the bars does the same", ["FlipBlock2"], "ADDED"),
    ],
    "wrong": [
        ("walk left off the bar", ["dir l", "to 300", "wait 60"], []),
    ],
    "why": "Same gravity-bound block and open sky, plus a second lane on the way to the door.",
    "decisions": [
        "ENGINE GAP 3: the block follows the gravity sign (proposed moving_block follow_gravity / gravity_speed / "
        "rest_top / rest_bottom); today it is a still block (not faithful)",
        "UNKNOWN (phone check §E1): door and right half (the owner skipped S4) → ours on the right ledge",
        "UNKNOWN (phone check §E4): does the block kill on its sides, its state at a life start, the wall nub",
        "Full-height room (spawn feet 672) as the reference (spawn feet ≈ 669): main_floor_y 672, noted",
        "Draft quality: S4 is the least measured stage; layout and route are placeholders for the Design Gate",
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
            steps=[{"to": v(-120, 168), "speed": 280.0 * WALK_K, "hide": True}],
            trigger_rect=r(912, 192, 192, 48), zone_require="grounded"),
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
        "solution": ["grounded", "dir r", "to 300", "jump 2", "wait 20", "to 440", "jump 2", "wait 20",
                     "to 590", "jump 2", "wait 20", "to 730", "jump 2", "wait 20", "to 880", "jump 2", "wait 20",
                     "to 1020", "jump 2", "wait 20", "to 1150", "jump 2", "wait 6", "dir l", "wait 20",
                     "to 1060", "jump 2", "wait 20", "to 920", "jump 2", "wait 20", "to 760", "jump 2", "wait 20",
                     "to 620", "jump 2", "wait 20", "to 470", "jump 2", "wait 20", "to 330", "jump 2", "wait 20",
                     "to 200", "jump 2", "to 120", "clear 240"],
    },
    "name": "Saw Chase",
    "map": [
        ("R1", "S of corridors (lower → shaft → upper, door upper left); half saws alternate floor / ceiling below, "
               "blocks alternate above: flip before each", ["Flip", "@terrain"] + ["Low" + n for n, _, _ in
                                                                                   S5_LOW_SAWS], "RETAINED"),
        ("R2", "The shaft roof opens as Nib rises in the shaft: a straight flip leaves the room; steer left onto "
               "the corridor ceiling", ["Roof", "@stage.kill_top_y"], "RETAINED"),
        ("R3", "Landing on the upper corridor floor starts a saw (Ø 144, fills the corridor) through the right "
               "wall at 1.15 x Nib's walk (190 pt/s; measured 280 vs 243)", ["Chase"], "RETAINED"),
        ("R4", "Passing x 264 heading left opens the floor right of the door into a pit", ["Pit"], "RETAINED"),
        ("R5", "The door is entered in the air (during the last flip down)", ["@exit"], "RETAINED"),
        ("A1", "A half saw pops out of the shaft floor 0.3 s after Nib lands there: flip at once", ["ShaftSaw"],
         "ADDED"),
        ("A2", "The second upper floor block slides 48 pt right as Nib flips over it", ["B2"], "ADDED"),
    ],
    "wrong": [
        ("walk into the first floor saw", ["dir r", "to 400", "wait 30"], []),
        ("wait in the shaft", ["grounded", "dir r", "to 1150", "wait 90"], ["ShaftSaw"]),
    ],
    "why": "The full measured chase room; the shaft floor bites and an upper block moves under the flip.",
    "decisions": [
        "ENGINE GAP 1, 2, 4: see the header. Saw trigger: GROUNDED in the zone = 'lands on the floor' (a ceiling "
        "walker must not start it: gap 4)",
        "UNKNOWN (phone check §E3): do the small half saws kill (never touched)? Ours kill (saw_blade)",
        "UNKNOWN (phone check §E3): saw start on landing or an x line (≈ 1026 pt); pit for a floor walker",
        "Saw speed 190 pt/s = measured 280 x 165/243: the same 1.15 x walk race on our baseline walk (owner call at "
        "the Design Gate: 280 flat would be unwinnable over 1 000 pt). Ø 144 in a 144 corridor, roof 144, pit 96 in 0.27 s",
        "Door: enter_airborne (the owner entered it while flipping down)",
    ],
}

STAGES = [S1, S2, S3, S4, S5]
