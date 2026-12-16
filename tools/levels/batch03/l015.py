# Level 015 · Wrap Room (D5). Phase 4.3 Batch 03. DRAFT (pre Design Gate): not for production; every stage waits
# for the owner's review, the phone checks (§E) and the open items listed in "decisions".
# Reference: reference L15, measured in docs/research/batch03_l15_measured.md (movement §B, stages §C, UNKNOWN §E).
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2 (baseline_physics), Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.
#
# The level's verb is the WRAP-AROUND ROOM (§B): no side walls where the reference has none; Nib leaving through a
# side comes in at the other side, through the bottom in at the top (speed kept); an endless fall is not a death.
# Normal run and jump: measured walk 243 pt/s, jump ≈ 63 high, fall cap 600 = ours P-S2 244 / ≈ 60 / 600 (no
# per-stage physics, LEVEL_PRODUCTION_GUIDE §0). Speeds that race Nib keep the measured value × WALK_K (≈ 1).
# Engine used (Phase 4.3, done for L15):
#   gap 1  Stage.wrap_room (props(wrap_room=True)): sides and bottom ↔ top wrap, kill_y off. Hazards do NOT wrap
#          (UNKNOWN §E1 in the reference too).
#   gap 2  saw_blade "roll" with "wrap_x": the 015·4 saw belt (a never-ending conveyor at the measured pitch).
#   gap 3  a wrap is not a trigger: thin zones near the edges stand in for "after a wrap" (015·2 bottom band).
#   gap 4  saw_blade "roll": 0 = roll toward Nib (015·5 C3 half saw).
#   one-way lines: core/stage/one_way_platform.gd placed with the generator's "oneway" node kind (015·5 holes).
# Engine gaps left: none blocking. Approximations are listed per stage (decisions, "ENGINE GAP").
# Engine finding (not fixed here): a start_hidden saw whose first step is "rise" is live at its full place for one
# frame before the rise offset applies (it killed Nib over the 015·4 belt); every pop-up here uses a short "to"
# move from below the surface instead (behind the terrain), which has no such frame.

LEVEL = {
    "name": "Wrap Room",
    "reference": "reference L15",
    "goal": "The room has no edges: leave through one side to come in at the other, and fall to arrive from above.",
    "tags": ["wrap", "relocate", "saw", "chase", "hidden", "spikes"],
}

WALK_K = 244.0 / 243.0          # our walk (P-S2 run 244) / the reference walk (§B 243): races keep the measured speed
NO_KILL = 2000.0                  # kill_y is off in a wrap room anyway (Stage.wrap_room); kept far below


def props(**kw):
    p = ref_props(576.0)
    p["wrap_room"] = True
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
    """A hidden 15 pt row flush under the surface `base`; it stays up once fired (appears in 1 frame)."""
    p = {"script": "hidden_spikes", "spikes_pos": v(x, base - 15.0), "count": n, "tall": True,
         "visual_hazard": True, "up_time": -1.0, "reveal_on_fire": True, "pop_time": 0.017}
    p.update(kw)
    return ("trap", name, p)


def oneway(name, x, y, w):
    """A dashed one-way line (jump up through it, stand on it): core/stage/one_way_platform.gd."""
    return ("oneway", name, {"rect": r(x, y, w, 12)})


# ================================================================================================
# 015·1 Pillar Swap — R1 a full-height pillar splits the room; a ledge crosses it; the door is on the left part,
# the spawn on the right: the left half is reached only by wrapping through a side; R2 Nib in the left half past
# x 432 sends the door sliding right behind the pillar (0.30 s) to the right part, next to the spawn; R3 0.10 s
# after the door starts, teeth appear in 1 frame where the door was. A1 when the door arrives, teeth appear on the
# right part beyond its new place: only a fall straight into the door (entered in the air) is safe.
# ================================================================================================
S1_SOLUTION = ["dir r", "to 1290", "wait 6", "to 440", "dir 0", "wait 20", "dir l", "to 10", "wait 4", "to 708", "dir 0", "clear 300"]
S1 = {
    "spawn": v(780, 336), "kill_y": NO_KILL, "props": props(),
    "solids": [r(624, 0, 48, 720), r(528, 336, 96, 48), r(672, 336, 144, 48)],
    "nodes": [
        ("trap", "Door", {"script": "moving_exit", "anchors": [v(576, 336), v(708, 336)],
                          "triggers": [r(432, 0, 192, 720)], "hop_arcs": [0.0], "hop_times": [0.3],
                          "door_enter_airborne": True}),
        pop_spikes("OldTeeth", 528, 336, 4, fire_with=Path("../Door"), chain_delay=0.1),
        pop_spikes("NewTeeth", 744, 336, 3, fire_with=Path("../Door"), chain_delay=0.3),
    ],
    "def": {
        "difficulty": 3,
        "goal": "Walk off the edge to come back from the other side; the door runs from you, so fall into it.",
        "mechanic": "moving_exit",
        "tags": ["wrap", "first_contact", "relocate", "hidden", "spikes"],
        "par": 12.0, "deaths": (2, 6), "naive_dies": False,
        "solution": S1_SOLUTION,
    },
    "name": "Pillar Swap",
    "map": [
        ("R1", "Full-height pillar, a ledge across it, door on the left part, spawn on the right; no floor, no "
               "walls: the left half is reached only by wrapping through a side", ["@terrain", "@stage.wrap_room"],
         "RETAINED"),
        ("R2", "Nib in the left half past x 432 sends the door sliding right behind the pillar in 0.30 s (≈ 440 "
               "pt/s) to the right part", ["Door"], "RETAINED"),
        ("R3", "0.10 s after the door starts, teeth appear in 1 frame where the door was", ["OldTeeth"], "RETAINED"),
        ("A1", "When the door arrives, teeth appear on the right part beyond it: land in the door, not beside it",
         ["NewTeeth"], "ADDED"),
    ],
    "wrong": [
        ("fall onto the old door place", ["dir r", "to 1290", "wait 6", "to 576", "dir 0", "wait 240"],
         ["Door", "OldTeeth"]),
        ("land beside the moved door", ["dir r", "to 1290", "wait 6", "to 440", "dir 0", "wait 20", "dir l",
                                        "to 10", "wait 4", "to 790", "dir 0", "wait 240"], ["Door", "NewTeeth"]),
    ],
    "why": "Same pillar, swapping door and teeth in its old place; the door's new side bites too, so only a fall "
           "straight into it is safe.",
    "views": {"frames": [242, 300]},
    "decisions": [
        "naive_dies off: holding right walks off the ledge and wraps forever (an endless fall is not a death); "
        "D3 declared (the reference S1 cost the owner 0 deaths; the estimator reads D1): the A1 teeth make it harder",
        "UNKNOWN (phone check §E2): what moves the door (an x line in the left half or getting near it); ours an x "
        "line at 432 (measured fire at play x ≈ 450, earlier passes at ≤ 410 did not fire), any height",
        "UNKNOWN (phone check §E1): does leaving through the top wrap to the bottom; ours yes (engine), never needed",
        "Door slide 0.30 s as measured (our distance 132 pt vs ≈ 103): the measured time is kept",
        "Ours: pillar 48, ledge 528–816 (left part 96, right 144), door 576 → 708; spawn on the right part",
    ],
}

# ================================================================================================
# 015·2 Saw Row Shift — R1 a C shelter on the right wall (roof, left arm, spawn shelf; a 48 slot between arm and
# shelf), the door on a ledge at the left edge, no floor, no ceiling, no left wall; R2 falling below the shelter
# raises teeth on the roof (a wrap down onto it lands on them); R3 falling on the right side to the row's height
# raises 5 saws (Ø 48, gaps 96) from the bottom edge in 0.45 s; R4 the first pass through a gap: when Nib leaves
# the bottom after it, the whole row slides right 96 pt at 135 pt/s (the gap he used is now a saw).
# A1 the door ledge grows teeth on both sides of the door as Nib comes down over it: only the door is safe.
# ================================================================================================
S2_X = [24.0, 168.0, 312.0, 456.0, 600.0]


def row_saw(i, x):
    return saw("Row%d" % (i + 1), v(x, 760), 24.0, start_hidden=True,
               steps=[{"to": v(x, 600), "time": 0.45}, {"hold": 0, "to": v(x + 96.0, 600), "speed": 135.0}],
               trigger_rect=r(648, 576, 600, 72), zone_require="airborne", hold_triggers=[r(0, 690, 576, 30)])


S2_SOLUTION = ["dir l", "to 380", "dir 0", "wait 40", "dir l", "to 72", "dir 0", "clear 300"]
S2 = {
    "spawn": v(1200, 288), "kill_y": NO_KILL, "props": props(),
    "solids": [r(1248, 0, 48, 720), r(1008, 144, 240, 48), r(1008, 192, 48, 144), r(1104, 288, 144, 48),
               r(0, 480, 144, 48)],
    "nodes": [
        pop_spikes("RoofTeeth", 1008, 144, 10, trigger_rect=r(1008, 360, 240, 120), zone_require="airborne",
                   pop_time=0.1),
    ] + [row_saw(i, x) for i, x in enumerate(S2_X)] + [
        pop_spikes("LedgeTeethL", 0, 480, 2, trigger_rect=r(0, 336, 144, 120), zone_require="airborne",
                   trigger_delay=0.1),
        pop_spikes("LedgeTeethR", 96, 480, 2, fire_with=Path("../LedgeTeethL")),
        ("exit", "Exit", {"position": v(72, 480), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Fall through the saw row's gaps, but never twice in the same place: the row moves after you.",
        "mechanic": "saw_blade",
        "tags": ["wrap", "saw", "relocate", "hidden", "spikes", "timing"],
        "par": 14.0, "deaths": (5, 10), "naive_dies": False,
        "solution": S2_SOLUTION,
    },
    "name": "Saw Row Shift",
    "map": [
        ("R1", "C shelter on the right wall (roof, arm, spawn shelf, a slot to drop through), door on a ledge at "
               "the left edge; no floor, no ceiling, no left wall", ["@terrain", "@stage.wrap_room", "@exit"],
         "RETAINED"),
        ("R2", "Falling below the shelter raises teeth on its roof (≈ 0.1 s): a wrap down onto it lands on them",
         ["RoofTeeth"], "RETAINED"),
        ("R3", "Falling on the right side to the row's height raises 5 saws (Ø 48, gaps 96) from the bottom edge "
               "in 0.45 s", ["Row1", "Row2", "Row3", "Row4", "Row5"], "RETAINED"),
        ("R4", "After the first pass through a gap, leaving the bottom slides the row right 96 pt at 135 pt/s: "
               "falling straight again hits a saw", ["Row1", "Row2", "Row3", "Row4", "Row5"], "RETAINED"),
        ("A1", "Teeth grow on the door ledge on both sides of the door as Nib comes down over it",
         ["LedgeTeethL", "LedgeTeethR"], "ADDED"),
    ],
    "wrong": [
        ("drop out of the shelter straight down", ["dir l", "to 1080", "dir 0", "wait 240"], ["RoofTeeth"]),
        ("fall through the same gap twice", ["dir l", "to 412", "dir 0", "wait 300"], ["Row3"]),
        ("land on the ledge beside the door", ["dir l", "to 380", "dir 0", "wait 40", "dir l", "to 120", "dir 0",
                                               "wait 240"],
         ["LedgeTeethL", "LedgeTeethR"]),
    ],
    "why": "Same shelter, roof teeth, rising and shifting saw row; the door ledge bites beside the door.",
    "decisions": [
        "UNKNOWN (phone check §E3): does the row shift a second time after a second pass; ours once",
        "Shift +96 as measured (+94): the left 48 pt of the used gap stays open (the reference keeps ≈ 45); a fall "
        "in its right half dies",
        "UNKNOWN (phone check §E3): do the roof teeth kill (never touched); ours kill",
        "Rise trigger: falling anywhere right of the row (x 648–1248) through the row's height (measured: 10/10 "
        "lives at play x 951–1051); ENGINE GAP 3: the shift waits for a zone in the bottom band under the unshifted row's gaps (x 0–576), the "
        "stand-in for 'left the bottom after the pass'",
        "The left edge wraps into the right wall's side (as in the reference, which has the same wall); the door "
        "ledge covers the left edge where the route ends",
        "naive_dies off: holding right on the shelf does nothing (wall); every fall route is in the wrong routes",
    ],
}

# ================================================================================================
# 015·3 Closed Niche — R1 spawn in a niche at the left edge, the door right behind a plug that closes the niche:
# the only way out is the side tunnel (wraps left ↔ right) onto block 4; blocks 1–4 with 144 gaps (wider than a
# jump) over an open bottom; R2 moving left in the air over block 1's right end sinks the plug (86 pt/s): the
# niche is open; R3 0.1 s later teeth appear on blocks 2, 3 and the left third of block 4; R4 falling into gap 1
# below the floor line raises a spiked bar from the bottom edge (0.22 s) under gap 1 and the floor ends.
# A1 once the plug has sunk, landing on block 4's safe part grows teeth there after 0.3 s: walk on at once.
# ================================================================================================
S3_TO_B1 = ["dir l", "to 10", "wait 4", "to 1160", "wait 60", "to 520", "grounded", "dir 0", "wait 6"]
S3_TO_B4 = S3_TO_B1 + ["dir r", "to 600", "dir 0", "wait 18", "dir r", "to 1230", "dir 0", "grounded"]
S3_SOLUTION = S3_TO_B4 + ["dir r", "to 1290", "wait 8", "to 192", "dir 0", "clear 240"]
S3 = {
    "spawn": v(48, 480), "kill_y": NO_KILL, "props": props(),
    "solids": [r(0, 0, 48, 384), r(0, 528, 48, 192), r(0, 384, 288, 48), r(240, 432, 48, 48), r(0, 480, 288, 48),
               r(1248, 0, 48, 432), r(1248, 528, 48, 192),
               r(432, 480, 96, 48), r(672, 480, 96, 48), r(912, 480, 96, 48), r(1152, 480, 144, 48)],
    "nodes": [
        block("Plug", r(96, 432, 48, 48), [{"to": v(0, 48), "time": 0.57}], trigger_rect=r(504, 48, 24, 432),
              zone_require="airborne", zone_dir=-1, behind_terrain=True),
        pop_spikes("B2Teeth", 672, 480, 4, fire_with=Path("../Plug"), chain_delay=0.1),
        pop_spikes("B3Teeth", 912, 480, 4, fire_with=Path("../Plug"), chain_delay=0.1),
        pop_spikes("B4Teeth", 1152, 480, 2, fire_with=Path("../Plug"), chain_delay=0.1),
        block("Bar", r(240, 732, 288, 48), [{"to": v(0, -156), "time": 0.22}], trigger_rect=r(288, 528, 144, 192),
              spiked=True, stone=True, crush=True),
        pop_spikes("SafeTeeth", 1200, 480, 2, trigger_rect=r(1152, 432, 144, 48), zone_require="landed",
                   trigger_delay=0.3, armed_by=Path("../Plug")),
        ("exit", "Exit", {"position": v(192, 480)}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "The door is behind the wall next to you: go out the other way, open it from afar and come back around.",
        "mechanic": "moving_block",
        "tags": ["wrap", "relocate", "hidden", "spikes", "bait", "timing"],
        "par": 16.0, "deaths": (4, 9), "naive_dies": False,
        "solution": S3_SOLUTION,
    },
    "name": "Closed Niche",
    "map": [
        ("R1", "Spawn in a niche, the door behind a plug; out through the side tunnel (wraps) onto block 4; blocks "
               "with 144 gaps (wider than a jump) over an open bottom", ["@terrain", "@stage.wrap_room", "@spawn"],
         "RETAINED"),
        ("R2", "Moving left in the air over block 1's right end sinks the plug (48 pt in 0.57 s): the niche opens",
         ["Plug"], "RETAINED"),
        ("R3", "0.1 s later teeth appear in 1 frame on blocks 2, 3 and the left third of block 4",
         ["B2Teeth", "B3Teeth", "B4Teeth"], "RETAINED"),
        ("R4", "Falling into gap 1 below the floor line raises a spiked bar from the bottom edge in 0.22 s under "
               "gap 1 and the floor ends", ["Bar"], "RETAINED"),
        ("A1", "After the plug sank, a landing on block 4's safe part grows teeth there 0.3 s later",
         ["SafeTeeth"], "ADDED"),
    ],
    "wrong": [
        ("jump from block 1 toward the door", S3_TO_B1 + ["dir l", "to 470", "jump 30", "wait 120"], ["Plug", "Bar"]),
        ("fall back onto block 2", S3_TO_B1 + ["dir r", "to 600", "dir 0", "wait 45", "dir r", "to 720", "dir 0",
                                               "wait 120"], ["Plug", "B2Teeth"]),
        ("stop on block 4", S3_TO_B4 + ["wait 60"], ["Plug", "SafeTeeth"]),
    ],
    "why": "Same niche, plug, spiking blocks and rising bar; block 4's safe end bites too if Nib stops there.",
    "decisions": [
        "UNKNOWN (phone check §E4): does the bar rise under gaps 2–4 too; ours under gap 1 only (as seen)",
        "UNKNOWN (phone check §E4): the plug trigger (an x line or a zone over block 1); ours a 24 pt line at "
        "block 1's right end, moving left in the air, any height above the blocks",
        "Ours: the door sits under the niche roof with a lip on its right (the reference door is open from above: a "
        "fall from the top onto it would skip the plug; the lip closes that)",
        "Bar: a spiked moving block 288 wide, hidden with its teeth below the bottom edge (block top 732, teeth from 720: nothing shows before it fires, VTC), top at 576 when up in the measured 0.22 s (≈ 709 pt/s)",
        "naive_dies off: holding right in the niche stops at the plug and lives; the routes are in the wrong list",
    ],
}

# ================================================================================================
# 015·4 Trunk Switches — R1 four full-height trunks split the room into columns (walls at both sides, no floor,
# no ceiling: falls wrap); branches at three heights; the door on a ledge right of T4 over a slit; R2 standing on a
# bump opens a trunk door (the segment 432–576 retracts up into the trunk in 0.47 s, the stub below stays):
# A → T1, B → T2, D → T3, C → T4; R3 falling out of the bottom in column 3 raises a saw belt (0.3 s) that rolls
# right for good at 123 pt/s, pitch 96: no more wrapping down, except down the slit between two saws.
# A1 the T3 stub (the only foothold under column 4) sinks 0.4 s after Nib lands on it.
# ================================================================================================
S4_T = [288.0, 576.0, 864.0, 1152.0]
S4_BELT = [48.0 + 96.0 * k for k in range(12)]


def bump(name, x, top, **kw):
    """A switch bump (stone look, an honest object): walking onto it flattens it and fires its trunk. Not solid: the
    reference bump (17 pt) under a 49 pt branch gap could not be stood on by a 40 pt Nib, so it is soft."""
    return block(name, r(x, top - 12, 36, 12), stone=True, crush=False, solid=False,
                 switch_rect=r(x + 6, top - 30, 24, 28),
                 switch_steps=[{"to": v(0, 8), "time": 0.1}], **kw)


def trunk_door(name, x, bump_name):
    return block(name, r(x, 432, 48, 144), [{"to": v(0, -144), "time": 0.47}], fire_with=Path("../" + bump_name),
                 fire_signal=Sn("switched"), behind_terrain=True, crush=False)


def belt_saw(i, x):
    kw = {"trigger_rect": r(624, 672, 240, 48)} if i == 0 else {"fire_with": Path("../Belt01")}
    return saw("Belt%02d" % (i + 1), v(x, 814), 47.0, start_hidden=True, behind_terrain=True,
               steps=[{"to": v(x, 720), "time": 0.3}, {"roll": 1, "speed": 123.0 * WALK_K, "wrap_x": [48.0, 1200.0]}], **kw)


S4_TO_STUB = ("dir r|to 200|wait 20|dir l|to 110|dir 0|grounded|wait 30|dir r|to 350|wait 60|grounded|dir l|to 498|"
              "dir 0|wait 30|dir l|to 420|dir 0|grounded|dir r|to 700|grounded|to 840|wait 10|grounded|dir l|to 660|"
              "dir 0|grounded|dir r|to 750|dir 0|wait 30|dir r|to 900|dir 0|grounded").split("|")   # A, B, belt, D, T3 stub
S4_TO_T4 = S4_TO_STUB + ["dir r", "jump 30", "grounded", "to 1176", "dir 0", "grounded"]          # C, the T4 stub
S4_SOLUTION = S4_TO_T4 + ["wait 22", "dir r", "clear 200"]
S4 = {
    "spawn": v(96, 288), "kill_y": NO_KILL, "props": props(),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720)]
    + [r(x, 0, 48, 432) for x in S4_T] + [r(x, 576, 48, 144) for x in S4_T if x != 864.0]
    + [r(48, 144, 144, 48), r(48, 288, 144, 48),
       r(336, 48, 192, 48), r(336, 240, 96, 48), r(432, 144, 144, 48),
       r(624, 48, 192, 48), r(624, 240, 192, 48), r(672, 144, 192, 48),
       r(912, 48, 192, 48), r(960, 528, 192, 48),
       r(1200, 384, 48, 48)],
    "nodes": [
        bump("BumpA", 96, 144), bump("BumpB", 480, 144), bump("BumpD", 732, 240), bump("BumpC", 1056, 528),
        trunk_door("T1Door", 288, "BumpA"), trunk_door("T2Door", 576, "BumpB"),
        trunk_door("T3Door", 864, "BumpD"), trunk_door("T4Door", 1152, "BumpC"),
    ] + [belt_saw(i, x) for i, x in enumerate(S4_BELT)] + [
        block("T3Stub", r(864, 576, 48, 144), [{"to": v(0, 144), "time": 0.3, "hide": True}],
              trigger_rect=r(864, 552, 48, 24), zone_require="landed", trigger_delay=0.4, crush=False),
        ("exit", "Exit", {"position": v(1224, 384), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Open the trunks one by one from above, then drop down the slit between two saws to reach the door from the top.",
        "mechanic": "moving_block",
        "tags": ["wrap", "switch", "saw", "chase", "timing", "relocate"],
        "par": 30.0, "deaths": (2, 6), "naive_dies": False,
        "solution": S4_SOLUTION,
    },
    "name": "Trunk Switches",
    "map": [
        ("R1", "Four full-height trunks make five columns; branches at three heights; the door on a ledge right of "
               "T4 over a slit; no floor, no ceiling: falls wrap", ["@terrain", "@stage.wrap_room", "@exit"],
         "RETAINED"),
        ("R2", "Standing on a bump opens a trunk door (its lower segment retracts up in 0.47 s; the stub stays): "
               "A → T1, B → T2, D → T3, C → T4",
         ["BumpA", "BumpB", "BumpD", "BumpC", "T1Door", "T2Door", "T3Door", "T4Door"], "RETAINED"),
        ("R3", "Falling out of the bottom in column 3 raises a saw belt (0.3 s) rolling right for good at 123 pt/s, "
               "pitch 96: wrapping down now kills, except down the slit between two saws",
         ["Belt%02d" % (i + 1) for i in range(12)], "RETAINED"),
        ("A1", "The T3 stub sinks 0.4 s after Nib lands on it: jump on to C's branch at once", ["T3Stub"], "ADDED"),
    ],
    "wrong": [
        ("wait on the T3 stub", S4_TO_STUB + ["wait 90"], ["BumpA", "BumpB", "BumpD", "Belt01", "T3Stub"]),
        ("walk off the T3 stub", S4_TO_STUB + ["dir r", "to 945", "dir 0", "wait 90"], ["Belt01"]),
        ("drop down the slit onto a saw", S4_TO_T4 + ["wait 10", "dir r", "wait 100"], ["BumpC", "Belt01"]),
    ],
    "why": "Same trunks, bumps and rising saw belt; the last foothold before C sinks under Nib.",
    "decisions": [
        "UNKNOWN (phone check §E5): the belt trigger (column 3 or the first bottom exit after B); ours column 3",
        "Feasibility probe: bypass=3 are run-ons that skip the 'wait 22' before the slit drop and clear only "
        "when the belt phase lines up (timing alignment, no trap skipped); stuck=1 is a script desync (traced, "
        "clears)",
        "UNKNOWN (phone check §E5): how the owner reached C (on a high branch) after the belt closed the bottom; "
        "ours puts C's branch one jump up from the T3 stub (960–1152 at 528)",
        "UNKNOWN (phone check §E1): do the belt saws wrap; ours a conveyor (wrap_x 48 → 1200, under the walls)",
        "Ours: right wall full height (the reference's right edge above the door ledge is not measured)",
        "UNKNOWN (phone check §E5): do the bumps kill; ours are plain switches (stone look, never kill)",
        "Bumps are soft (not solid): the reference bump (17 pt) sits under a 49 pt branch gap that a 40 pt Nib "
        "could not stand in on top of it; walking onto it flattens it (switch)",
        "Belt rise as a 0.3 s move from below the bottom edge (see the header's engine finding); the slit is clear "
        "about 2/3 of each 0.78 s period (wrap at centre x 1200)",
    ],
}

# ================================================================================================
# 015·5 Five Bands — R1 five full-width bands, holes with one-way lines at their top and bottom edges (jump up
# through, stand on), sides wrap; climb C4 → C0 through H4, H3, H2, H1; R2 C3: a half saw pops out of B4 under H3
# when Nib is within ≈ 270 of it, waits 0.4 s and rolls toward Nib at 215 pt/s; R3 C4: walking right, teeth pop
# 20 pt ahead (not from the right); R4 C2: entering through H3 pops a ball between H3 and H2; 0.6 s later a ball
# rolls in through the left edge at 385 pt/s; R5 C1: entering through H2 raises ball A at the right; it rolls left
# (320) and stops over H2 for 1.7 s, then right again; ball B enters at the left edge 2.5 s after A (315, right);
# R6 C0: walking left on B1 past x 720 sends a giant saw (r 150, fills C0) in through the left edge at 430 pt/s.
# A1 C0: walking right toward the right edge, teeth pop at the edge; they also send the giant saw.
# ================================================================================================
BANDS = [144.0, 240.0, 336.0, 432.0, 528.0]                         # B1..B5 tops (48 thick)
HOLES = [(960.0, 1104.0), (576.0, 720.0), (288.0, 432.0), (864.0, 1008.0), (576.0, 720.0)]


def band_solids():
    out = []
    for y, (a, b) in zip(BANDS, HOLES):
        out += [r(0, y, a, 48), r(b, y, 1296 - b, 48)]
    return out


def hole_lines():
    out = []
    for i, (y, (a, b)) in enumerate(zip(BANDS, HOLES)):
        out.append(oneway("H%dTop" % (i + 1), a, y, b - a))
        if i < 4:
            out.append(oneway("H%dBot" % (i + 1), a, y + 48.0, b - a))
    return out


S5_C3 = ["hop", "dir l", "to 10", "wait 4", "to 936", "dir 0", "hop", "hop"]        # C4 → wrap left → H4 → C3
S5_C2 = S5_C3 + ["dir l", "to 630", "dir r", "to 1290", "wait 4", "to 360", "dir 0", "hop", "hop"]   # outrun, H3
S5_C1 = S5_C2 + ["dir r", "to 648", "dir 0", "hop", "wait 20", "hop"]      # H2 (the ball rolls under), C1
S5_C0 = S5_C1 + ["dir l", "to 540", "dir 0", "wait 145", "dir r", "to 1030", "dir 0", "hop", "hop"]  # wait A, H1
S5_SOLUTION = S5_C0 + ["dir l", "to 730", "dir r", "to 1200", "jump 30", "wait 30", "to 304", "dir 0", "clear 200"]
S5 = {
    "spawn": v(648, 576), "kill_y": NO_KILL, "props": props(),
    "solids": band_solids() + [r(576, 576, 144, 96)],
    "nodes": hole_lines() + [
        saw("C3Saw", v(360, 472), 20.0, start_hidden=True, behind_terrain=True,
            steps=[{"to": v(360, 432), "time": 0.1}, {"wait": 0.4}, {"roll": 0, "speed": 215.0 * WALK_K, "fall": False}],
            trigger_rect=r(96, 384, 528, 48)),
        pop_spikes("C4Teeth", 792, 528, 3, trigger_rect=r(770, 480, 8, 48), zone_dir=1),
        saw("C2Ball", v(540, 354), 18.0, start_hidden=True, behind_terrain=True,
            steps=[{"to": v(540, 318), "time": 0.1, "z": 1}, {"wait": 0.5}, {"to": v(-20, 318), "time": 0.0},
                   {"roll": 1, "speed": 385.0 * WALK_K, "fall": False}],
            trigger_rect=r(288, 288, 144, 32)),
        saw("C1BallA", v(1176, 260), 20.0, start_hidden=True, behind_terrain=True,
            steps=[{"to": v(1176, 220), "time": 0.1, "z": 1}, {"roll": -1, "speed": 320.0 * WALK_K, "until_x": 648.0, "fall": False},
                   {"wait": 1.7}, {"roll": 1, "speed": 320.0 * WALK_K, "fall": False}],
            trigger_rect=r(576, 192, 144, 32)),
        saw("C1BallB", v(-24, 220), 20.0, start_hidden=True, fire_with=Path("../C1BallA"), chain_delay=2.5,
            steps=[{"roll": 1, "speed": 315.0 * WALK_K, "fall": False}]),
        saw("GiantSaw", v(-170, -8), 150.0, start_hidden=True, trigger_rect=r(696, 96, 48, 48), zone_dir=-1,
            fire_with=Path("../EdgeTeeth"), steps=[{"to": v(1480, -8), "speed": 430.0 * WALK_K, "hide": True}]),
        pop_spikes("EdgeTeeth", 1248, 144, 2, trigger_rect=r(1216, 96, 8, 48), zone_dir=1),
        ("exit", "Exit", {"position": v(304, 144)}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Climb five bands through one-way holes; every corridor sends something, and the edges are your escape.",
        "mechanic": "saw_blade",
        "tags": ["wrap", "saw", "chase", "hidden", "spikes", "timing", "finale"],
        "par": 30.0, "deaths": (6, 12), "naive_dies": False,
        "solution": S5_SOLUTION,
    },
    "name": "Five Bands",
    "map": [
        ("R1", "Five full-width bands; holes with one-way lines at both edges (jump up through, stand on); sides "
               "wrap; climb C4 → C0 through H4, H3, H2, H1",
         ["@terrain", "@stage.wrap_room"] + [n[1] for n in hole_lines()], "RETAINED"),
        ("R2", "C3: within ≈ 270 of it a half saw pops out of B4 under H3, waits 0.4 s, rolls toward Nib at "
               "215 pt/s", ["C3Saw"], "RETAINED"),
        ("R3", "C4: walking right, teeth pop 20 pt ahead (not when coming from the right)", ["C4Teeth"], "RETAINED"),
        ("R4", "C2: entering through H3 pops a ball between H3 and H2; 0.6 s later a ball rolls in through the left "
               "edge at 385 pt/s", ["C2Ball"], "RETAINED"),
        ("R5", "C1: entering through H2 raises ball A at the right: left at 320, stops over H2 1.7 s, right "
               "again; ball B in through the left edge 2.5 s after A at 315", ["C1BallA", "C1BallB"], "RETAINED"),
        ("R6", "C0: walking left on B1 past x 720 sends a giant saw (r 150, fills C0) in through the left edge "
               "at 430 pt/s", ["GiantSaw"], "RETAINED"),
        ("A1", "C0: walking right to the right edge pops teeth at the edge and also sends the giant saw",
         ["EdgeTeeth", "GiantSaw"], "ADDED"),
    ],
    "wrong": [
        ("walk right in C4", ["hop", "dir r", "to 900", "wait 30"], ["C4Teeth"]),
        ("walk straight to H3 in C3", S5_C3 + ["dir l", "to 380", "dir 0", "wait 90"], ["C3Saw"]),
        ("wait on H3 in C2", S5_C2 + ["wait 90"], ["C2Ball"]),
        ("stay on H2 in C1", S5_C1 + ["wait 120"], ["C1BallA"]),
        ("walk left to the door on B1", S5_C0 + ["dir l", "to 304", "dir 0", "wait 120"], ["GiantSaw"]),
        ("go right from H1 and wrap", S5_C0 + ["dir r", "to 1200", "jump 30", "wait 30", "to 304", "dir 0",
                                              "wait 120"], ["EdgeTeeth", "GiantSaw"]),
    ],
    "why": "The full measured climb; the right-hand way to the door, untouched in the reference, now bites and "
           "sends the saw too.",
    "decisions": [
        "UNKNOWN (phone check §E1): do the half saw and the balls wrap; ours do not (they leave the room)",
        "UNKNOWN (phone check §E6): is the C2 left-edge ball the same as the popped one; ours one ball that pops, "
        "then re-enters at the left edge 0.6 s after the pop",
        "UNKNOWN (phone check §E6): can Nib drop down through a dashed line; ours cannot (one-way up)",
        "UNKNOWN (phone check §E6): C4 teeth from the right; ours fire only walking right (zone_dir +1)",
        "A1 closes a skip: going right from H1 and wrapping to the door never crossed the R6 line",
        "Corridors are 48 tall (Nib 36): no jump over a ball; dodge by holes and timing, as the owner did",
        "Pop-ups as short moves from below the band (header: engine finding). Entry zones sit inside the corridor "
        "(Nib's body above the hole's top line), so a hop onto a bottom line does not fire the next corridor",
    ],
}

STAGES = [S1, S2, S3, S4, S5]
