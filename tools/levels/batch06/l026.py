# Level 026 · Invert (D5–D6). Phase 4.5 Batch 06 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch06_l26_measured.md (authoritative). The level's rule: gravity points up, and everything measured is the
# ordinary movement mirrored top to bottom. So the rooms are built as ordinary rooms and SHOWN upside down (Stage.view_flipped):
# world x = reference screen x − 152, world y = 720 − reference screen y, snapped to our 48 pt grid. P-S2 is untouched.
# Below, "floor", "up" and "falls" are meant in the room; on the screen they are "ceiling", "down" and "flies up".
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Invert",
    "reference": "reference L26",
    "goal": "Down is up. The rooms know every trick you know, the other way round.",
    "tags": ["inversion", "momentum", "timing", "disguise"],
    "world": 2,
}

KILL_Y = 780.0


def props(floor, **kw):
    return dict(ref_props(floor), view_flipped=True, **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def block(name, rect, **kw):
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True, "crush": False}
    p.update(kw)
    return ("trap", name, p)


def follow(src, delay=0.0, signal=None, count=1):
    p = {"fire_with": Path("../" + src), "chain_delay": float(delay)}
    if signal:
        p["fire_signal"] = Sn(signal)
        p["fire_count"] = count
    return p


def armed(src):
    return {"armed_by": Path("../" + src)}


def right_of(c, y, h, w=40):
    """A zone that a Nib running right enters when his centre passes c."""
    return r(c + 12, y, w, h)


def left_of(c, y, h, w=40):
    return r(c - 12 - w, y, w, h)


def runner(name, x, floor, **kw):
    """A group of two teeth (48 pt) hidden in its floor, that pops out and moves; x = its centre."""
    return trap(name, "spike_runner", dict({"start": v(x, floor - 6), "count": 2, "start_hidden": True, "behind_terrain": True}, **kw))


def half_saw(name, x, floor, rad=24, **kw):
    return saw(name, v(x, floor), rad, behind_terrain=True, **kw)


def d(**kw):
    return dict({"difficulty": 5, "naive_dies": True}, **kw)


# ---- 026·1 The Ceiling Has Holes: the same slab twice, shafts that open in it, a door that goes round the screen -----------
S1_F = 288.0
SLAB = 144.0


def piece(name, x, w=48, **kw):
    return block(name, r(x, S1_F, w, SLAB), **kw)


S1_OUT = ["dir r", "to 262", "jump 2", "grounded", "to 640", "dir 0", "wait 12", "to 662", "jump 2", "dir r", "grounded", "to 1060"]
S1_BACK = ["dir l", "to 940", "dir 0", "wait 12", "to 916", "jump 2", "dir l", "to 826", "dir 0", "grounded"]
S1_WIDE = ["to 774", "jump 2", "dir l", "grounded"]
S1_LAST = ["to 330", "dir 0", "wait 12", "to 294", "jump 2", "to 196", "dir 0", "grounded"]
S1_SOLUTION = S1_OUT + S1_BACK + S1_WIDE + S1_LAST + ["wait 6", "to 156", "jump 2", "to 72", "dir 0", "clear 300"]

STAGE1 = {
    "spawn": v(124, S1_F), "kill_y": KILL_Y, "props": props(S1_F, open_sides=True),
    "solids": [r(0, S1_F, 96, SLAB), r(144, S1_F, 96, SLAB), r(336, S1_F, 336, SLAB), r(912, S1_F, 384, SLAB)],
    "nodes": [
        piece("Shaft1", 288, trigger_rect=right_of(215, 120, 168), steps=[{"to": v(48, 0), "speed": 600.0}]),
        piece("Shaft2", 672, trigger_rect=right_of(518, 120, 168), steps=[{"to": v(-48, 0), "speed": 600.0}]),
        piece("Shaft2Wide", 720, trigger_rect=right_of(668, 120, 168), steps=[{"to": v(48, 0), "speed": 600.0, "hide": True}]),
        piece("Island", 768, 96, trigger_rect=r(768, 252, 96, 36), zone_require="grounded", trigger_delay=0.6,
              steps=[{"to": v(0, 480), "speed": 600.0, "hide": True}], **armed("Shaft3")),
        piece("Shaft3", 864, trigger_rect=left_of(973, 120, 168), zone_dir=-1, steps=[{"to": v(48, 0), "speed": 600.0}], **armed("Door")),
        piece("Shaft1Back", 240, trigger_rect=left_of(376, 120, 168), zone_dir=-1, steps=[{"to": v(48, 0), "speed": 600.0}], **armed("Door")),
        piece("Birthplace", 96, trigger_rect=left_of(230, 120, 168), zone_dir=-1, steps=[{"to": v(48, 0), "speed": 600.0}], **armed("Door")),
        trap("Door", "moving_exit", {"anchors": [v(1176, S1_F), v(72, S1_F)], "triggers": [right_of(1046, 120, 168)], "hop_times": [3.98],
                                     "hop_wrap": [True], "wrap_x": v(-180, 1521), "hop_linear": True}),
    ],
    "def": d(mechanic="moving_block", solution=S1_SOLUTION, par=22.0, deaths=(5, 14),
             goal="Everything he knows is upside down, and the way is walked twice.",
             tags=["inversion", "backtrack", "momentum"]),
    "name": "The Ceiling Has Holes",
    "map": [
        ("R1", "R26-1-1: a shaft opens in front of him; it leads up and out of the screen", ["Shaft1"], "RETAINED"),
        ("R2", "R26-1-2: a second shaft opens", ["Shaft2"], "RETAINED"),
        ("R3", "R26-1-3: the second shaft gets twice as wide under the jump", ["Shaft2Wide"], "RETAINED"),
        ("R4", "R26-1-4, -5, -9: the door runs off to the right, cannot be caught, and comes back in from the left, behind the spawn", ["Door"], "RETAINED"),
        ("R5", "R26-1-6: the slab goes on to the screen's edge, and the edge kills", ["@stage.open_sides"], "RETAINED"),
        ("R6", "R26-1-7: on the way back a third shaft opens", ["Shaft3"], "RETAINED"),
        ("R7", "R26-1-8: the first shaft steps over to where he wants to land", ["Shaft1Back"], "RETAINED"),
        ("A1", "A26-1-1: the island between the two shafts does not wait: it goes 0.6 s after he has landed on it", ["Island"], "ADDED"),
        ("A2", "A26-1-2: the place where he was born opens just before he reaches the door beside it", ["Birthplace"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 200"], ["Shaft1"]),
        ("go left at the start", ["dir l", "wait 60"], []),
        ("run on after the first shaft", S1_OUT[:4] + ["dir r", "wait 150"], ["Shaft2"]),
        ("jump the second shaft too early", S1_OUT[:4] + ["to 630", "jump 2", "dir r", "wait 60"], ["Shaft2Wide"]),
        ("follow the door", S1_OUT + ["dir r", "wait 120"], ["Door"]),
        ("run back", S1_OUT + ["dir l", "wait 150"], ["Shaft3"]),
        ("rest on the island", S1_OUT + S1_BACK + ["wait 90"], ["Island"]),
        ("run on after the wide shaft", S1_OUT + S1_BACK + S1_WIDE + ["dir l", "wait 200"], ["Shaft1Back"]),
        ("run into the door", S1_OUT + S1_BACK + S1_WIDE + S1_LAST + ["dir l", "wait 90"], ["Birthplace"]),
    ],
    "why": "In the reference he may rest anywhere on the way back and the last steps to the door are safe; ours hurries him off the island and opens the floor "
           "he was born on.",
    "decisions": [
        "UNKNOWN: whether the third shaft needs the door to have left → yes, it is armed by the door (it never fired before that)",
        "UNKNOWN: whether the first shaft also steps when he jumps over the line → yes, at any height",
        "UNKNOWN: whether the running door can be entered → no",
        "UNKNOWN: the bottom edge of the screen → out of reach, nothing there",
    ],
}

# ---- 026·2 The Closed Row Is Open: an S-shaped room; every landing place grows teeth that chase, hide and come back ----------
S2_1, S2_2, S2_3 = 240.0, 384.0, 576.0
S2_LANE1 = ["dir r", "jump 2", "grounded", "to 806", "dir 0"]
S2_DROP = ["wait 12", "to 834", "to 862", "dir 0", "grounded"]
S2_LANE2 = ["dir l", "to 838", "jump 2", "to 744", "dir 0", "grounded", "dir l", "to 530", "dir 0", "jump 2", "dir l", "to 460", "dir 0", "grounded"]
S2_LANE3 = ["dir r", "to 540", "dir 0", "wait 10", "jump 2", "to 644", "dir 0", "grounded", "to 650", "dir 0", "wait 6"]
S2_POCKET = ["jump 2", "to 736", "dir 0", "grounded"]
S2_SOLUTION = S2_LANE1 + S2_DROP + S2_LANE2 + S2_LANE3 + S2_POCKET + ["aim 744", "wait 92", "jump 2", "wait 2", "dir r", "to 888", "clear 200"]
LANE3 = 440.0

STAGE2 = {
    "spawn": v(456, S2_1), "kill_y": KILL_Y, "props": props(S2_3),
    "solids": [r(0, 0, 384, 720), r(960, 0, 336, 720), r(384, 0, 576, 96), r(384, S2_3, 576, 144),
               r(384, S2_1, 432, 48), r(528, S2_2, 432, 48)],
    "nodes": [
        runner("Row1", 504, S2_1, trigger_rect=right_of(466, 100, 140), hold_triggers=[right_of(600, 100, 140)],
               steps=[{"out": True, "time": 0.05}, {"hold": 0, "to": v(792, S2_1 - 6), "speed": 150.0}]),
        runner("Row2", 792, S2_2, hold_triggers=[right_of(811, 150, 90, 80), r(820, 243, 136, 40), left_of(640, 300, 84, 80)],
               steps=[{"out": True, "time": 0.05}, {"hold": 0, "to": v(840, S2_2 - 6), "speed": 300.0},
                      {"hold": 1, "to": v(792, S2_2 - 6), "speed": 300.0}, {"hold": 2, "to": v(552, S2_2 - 6), "speed": 117.0}], **follow("Row1")),
        runner("Row2Wall", 936, S2_2, hold_triggers=[right_of(811, 150, 90, 80), r(820, 243, 136, 40)],
               steps=[{"out": True, "time": 0.05}, {"hold": 0, "to": v(888, S2_2 - 6), "speed": 300.0},
                      {"hold": 1, "to": v(936, S2_2 - 6), "speed": 300.0}], **follow("Row1")),
        runner("Row3", 600, S2_3, hold_triggers=[right_of(508, LANE3, 136), right_of(628, LANE3, 136)],
               steps=[{"out": True, "time": 0.05}, {"hold": 0, "out": False, "time": 0.05}, {"hold": 1, "out": True, "time": 0.05}], **follow("Row1")),
        runner("Row3b", 696, S2_3, trigger_rect=right_of(628, LANE3, 136), steps=[{"out": True, "time": 0.05}]),
        runner("Row3c", 792, S2_3, steps=[{"out": True, "time": 0.05}], **follow("Row3b")),
        runner("Sweep", 984, S2_3, start_hidden=False, steps=[{"to": v(340, S2_3 - 6), "speed": 300.0}], **follow("Row3b", 1.95)),
        trap("Landing", "hidden_spikes", {"spikes_pos": v(384, S2_3 - 12), "count": 4, "up_time": -1.0, "pop_time": 0.07,
                                          "trigger_rect": r(384, 540, 130, 36), "zone_require": "grounded", "trigger_delay": 0.6}),
        ("exit", "Exit", {"position": v(888, S2_3)}),
    ],
    "def": d(mechanic="spike_runner", solution=S2_SOLUTION, par=24.0, deaths=(6, 16),
             goal="A closed row opens for whoever dares, an open one does not stay open.",
             tags=["inversion", "reading", "timing", "chase"]),
    "name": "The Closed Row Is Open",
    "map": [
        ("R1", "R26-2-1: four groups of teeth pop out at once, one of them right in front of him", ["Row1", "Row2", "Row2Wall", "Row3"], "RETAINED"),
        ("R2", "R26-2-2, -3: two groups close over the landing place; they open again for whoever goes up to them", ["Row2", "Row2Wall"], "RETAINED"),
        ("R3", "R26-2-4: the group he has jumped over comes after him along the second lane", ["Row2"], "RETAINED"),
        ("R4", "R26-2-5, -6: a group hides as he comes and is back behind him, with two more in front", ["Row3", "Row3b", "Row3c"], "RETAINED"),
        ("R5", "R26-2-7: only the pockets between the groups are safe", ["@terrain"], "RETAINED"),
        ("R6", "R26-2-8: 1.95 s later a group sweeps the whole lane from the door's side", ["Sweep"], "RETAINED"),
        ("A1", "A26-2-1: the very first group follows too, to the end of its lane: no waiting in front of the closed row", ["Row1"], "ADDED"),
        ("A2", "A26-2-2: the first landing place of the last lane grows teeth 0.6 s after he has come down on it", ["Landing"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 100"], ["Row1"]),
        ("wait for the row to open", S2_LANE1 + ["wait 200"], ["Row1"]),
        ("stop in the second lane", S2_LANE1 + S2_DROP + ["dir l", "to 838", "jump 2", "to 744", "dir 0", "grounded", "to 560", "dir 0", "wait 200"], ["Row2"]),
        ("rest after the second fall", S2_LANE1 + S2_DROP + S2_LANE2 + ["wait 90"], ["Landing"]),
        ("jump on to the door", S2_LANE1 + S2_DROP + S2_LANE2 + S2_LANE3 + ["jump 2", "dir r", "wait 90"], ["Row3b"]),
        ("stay in the pocket", S2_LANE1 + S2_DROP + S2_LANE2 + S2_LANE3 + S2_POCKET + ["wait 200"], ["Sweep"]),
    ],
    "why": "In the reference he may wait before the closed row and after the second fall for as long as he likes; ours drives him on from both places.",
    "decisions": [
        "UNKNOWN: whether every group kills → yes, all look the same",
        "UNKNOWN: whether the closed row opens near the right wall too → yes, over the whole opening",
        "UNKNOWN: whether the room's far side kills → no, it is a wall like the others",
        "UNKNOWN: whether the chasing group goes on if he turns back → yes, once it runs it runs to its end",
    ],
}

# ---- 026·3 Upstairs, Downstairs: a staircase with a saw on every step, a saw that grows and rolls, one that is thrown ---------
S3_F, S3_T = 576.0, 384.0
S3_UP = ["jump 2", "to 110", "dir 0", "grounded", "jump 2", "to 158", "dir 0", "grounded", "jump 2", "to 206", "dir 0", "grounded",
         "jump 2", "to 256", "dir r", "grounded"]
S3_SAW = ["to 505"]
S3_MID = ["dir r", "to 1016", "dir 0", "wait 14"]
S3_END = ["to 1036", "jump 2", "dir r", "to 1230", "dir 0", "grounded"]
S3_SOLUTION = S3_UP + S3_SAW + ["jump 2", "dir r", "grounded"] + S3_MID + S3_END + ["dir l", "to 1062", "jump 2", "dir l", "to 888", "clear 200"]
STAIRS = [(72, 576, 0.13), (120, 528, 0.63), (168, 480, 1.13), (216, 432, 1.63)]

STAGE3 = {
    "spawn": v(82, S3_F), "kill_y": KILL_Y, "props": props(S3_F, open_sides=True),
    "solids": [r(0, S3_F, 432, 144), r(96, 528, 48, 48), r(144, 480, 48, 48), r(192, 432, 960, 48), r(240, S3_T, 912, 48), r(864, S3_F, 432, 144)],
    "nodes": [
        half_saw("Stair1", 72, 576, start_hidden=True, trigger_rect=r(30, 430, 150, 140), zone_require="airborne", trigger_delay=0.13,
                 steps=[{"rise": 0.1, "z": 0}]),
    ] + [half_saw("Stair%d" % (i + 2), x, y, start_hidden=True, steps=[{"rise": 0.1, "z": 0}], **follow("Stair1", t)) for i, (x, y, t) in enumerate(STAIRS[1:])] + [
        half_saw("Stair5", 264, S3_T, start_hidden=True, steps=[{"rise": 0.1, "z": 0}], **follow("Stair1", 2.13)),
        half_saw("Patrol", 455, S3_T, patrol_a=v(446, S3_T), patrol_b=v(815, S3_T), patrol_speed=243.0, jump_over=True, start_on_control=True,
                 steps=[{"wait": 0.55, "radius": 74.0, "radius_time": 0.95, "time": 0.95}, {"by": v(192, 0), "speed": 295.0}]),
        half_saw("Bump", 1080, S3_T, 22, start_hidden=True, trigger_rect=right_of(1003, 260, 124), steps=[{"rise": 0.1, "z": 0}]),
        block("Pole", r(637, 772, 22, 170), solid=False, steps=[{"to": v(0, -220), "speed": 48.0}], **follow("Stair1", 1.33)),
        saw("Thrown", v(648, 772), 50, hold_triggers=[r(1152, 540, 136, 36)], hold_require="grounded",
            steps=[{"to": v(648, 552), "speed": 48.0}, {"hold": 0, "wait": 1.4, "to": v(1400, 552), "speed": 450.0, "hide": True}], **follow("Stair1", 1.33)),
        trap("Tooth", "hidden_spikes", {"spikes_pos": v(1000, S3_F - 12), "count": 1, "up_time": -1.0, "pop_time": 0.07,
                                        "trigger_rect": left_of(1110, 490, 86), "zone_dir": -1}),
        ("exit", "Exit", {"position": v(888, S3_F)}),
    ],
    "def": d(mechanic="saw_blade", difficulty=6, naive_dies=False, solution=S3_SOLUTION, par=16.0, deaths=(7, 18),
             goal="The stairs say hurry, the saw says keep running, and the last floor says do not rest.",
             tags=["inversion", "saw", "timing", "chase"]),
    "name": "Upstairs, Downstairs",
    "map": [
        ("R1", "R26-3-2: a saw comes out of every step, one each half second from his first jump", ["Stair1", "Stair2", "Stair3", "Stair4"], "RETAINED"),
        ("R2", "R26-3-3, -4: a saw patrols the long floor and stops dead when he jumps over it", ["Patrol"], "RETAINED"),
        ("R3", "R26-3-5, -6: half a second later it grows to three times its size and rolls after him", ["Patrol"], "RETAINED"),
        ("R4", "R26-3-7: a small saw comes out right in front of the runner", ["Bump"], "RETAINED"),
        ("R5", "R26-3-8, -9: a big saw comes in slowly on a pole, looks harmless, and is thrown at the door 1.4 s after he has reached the last floor",
         ["Thrown", "Pole"], "RETAINED"),
        ("R6", "R26-3-1: the pit and the edges kill", ["@terrain", "@stage.open_sides"], "RETAINED"),
        ("A1", "A26-3-1: the row of stair saws goes on: a fifth one on the long floor itself", ["Stair5"], "ADDED"),
        ("A2", "A26-3-2: a tooth comes up on the last run to the door, with the thrown saw behind him", ["Tooth"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 60", "dir 0", "jump 2", "wait 200"], ["Stair1"]),
        ("rest on the stairs", S3_UP[:8] + ["wait 120"], ["Stair2"]),
        ("rest at the top of the stairs", S3_UP + ["dir 0", "wait 120"], ["Stair5"]),
        ("run into the patrol", S3_UP + ["dir r", "wait 200"], []),
        ("keep running", S3_UP + S3_SAW + ["jump 2", "dir r", "wait 250"], ["Bump"]),
        ("rest on the last floor", S3_UP + S3_SAW + ["jump 2", "dir r", "grounded"] + S3_MID + S3_END + ["dir l", "to 1130", "dir 0", "wait 200"], ["Thrown"]),
        ("run to the door", S3_UP + S3_SAW + ["jump 2", "dir r", "grounded"] + S3_MID + S3_END + ["dir l", "wait 100"], ["Tooth"]),
    ],
    "why": "The reference lets him breathe at the top of the stairs and run the last stretch without a jump; ours does neither.",
    "decisions": [
        "The big saw comes in at 48 pt/s instead of ≈ 30, so that it always hangs at its final height when it is thrown (in the reference it is thrown from "
        "wherever it is, 21 px apart in the two cases seen); the throw keeps its 1.4 s",
        "UNKNOWN: whether the grown saw kills → yes",
        "UNKNOWN: whether the first stair saw needs a jump or a place → a jump",
        "UNKNOWN: whether the hole over the stairs' far side kills → yes, like every way out of the room",
    ],
}

# ---- 026·4 In No Hurry: a Nib at a quarter of his speed, a door that keeps moving on, and a saw for every flight --------------
S4_F = 384.0
S4_DOOR = [888, 744, 600, 408, 360]
S4_SOLUTION = ["dir l", "to 973", "wait 72", "jump 2", "grounded", "wait 24", "jump 2", "to 829", "wait 44", "jump 2", "to 685", "wait 86", "jump 2", "grounded",
               "to 493", "dir r", "wait 58", "jump 2", "grounded", "dir 0", "wait 106", "jump 2", "grounded", "dir l", "clear 400"]


def door_saw(name, left, count, delay, steps, **kw):
    return half_saw(name, 24 if left else 1272, S4_F, steps=steps, **follow("Door", delay, "hop_started", count), **kw)


GO_R, GO_L = {"to": v(1272, S4_F), "speed": 600.0}, {"to": v(24, S4_F), "speed": 600.0}

STAGE4 = {
    "spawn": v(1035, S4_F), "kill_y": KILL_Y, "props": props(S4_F, open_sides=True),
    "solids": [r(0, S4_F, 1296, 48), r(0, 336, 48, 48), r(1248, 336, 48, 48)],
    "nodes": [
        trap("Slow", "control_rule", {"phys_run_speed": 61.0, "show_cue": False}),
        trap("Door", "moving_exit", {"anchors": [v(x, S4_F) for x in S4_DOOR], "triggers": [left_of(x + 85, 300, 84, 90) for x in S4_DOOR[:4]],
                                     "hop_times": [0.24, 0.24, 0.32, 0.08], "hop_linear": True, "zones_in_turn": True}),
        door_saw("Saw1", True, 1, 0.1, [GO_R]),
        door_saw("Saw1b", True, 1, 0.95, [GO_R]),
        door_saw("Saw2", False, 2, 0.1, [GO_L]),
        door_saw("Saw3", True, 3, 0.1, [{"to": v(503, S4_F), "speed": 600.0}, dict(GO_R, wait=0.63)]),
        door_saw("Saw4", False, 4, 0.1, [GO_L, dict(GO_R, wait=0.4)]),
        block("Lid", r(384, 280, 96, 48), start_hidden=True, trigger_rect=r(385, 350, 94, 34), zone_require="jump", steps=[{"to": v(0, 0), "time": 0.01}]),
    ],
    "def": d(mechanic="moving_exit", difficulty=6, solution=S4_SOLUTION, par=34.0, deaths=(6, 16),
             goal="He walks as if there were all the time in the world. The saws do not.",
             tags=["inversion", "saw", "timing", "patience"]),
    "name": "In No Hurry",
    "map": [
        ("R1", "R26-4-1: he walks at a quarter of his speed; his jump is the usual one", ["Slow"], "RETAINED"),
        ("R2", "R26-4-4: the door runs on whenever he is almost there, four times", ["Door"], "RETAINED"),
        ("R3", "R26-4-5: the first flight sends a saw from the front", ["Saw1"], "RETAINED"),
        ("R4", "R26-4-6: the second one sends it from behind", ["Saw2"], "RETAINED"),
        ("R5", "R26-4-7: the third saw stops in front of him, waits, and comes", ["Saw3"], "RETAINED"),
        ("R6", "R26-4-8: the fourth comes from behind again", ["Saw4"], "RETAINED"),
        ("R7", "R26-4-9: over the last piece of the way a jump hits a block that was not there: he has to step back first", ["Lid"], "RETAINED"),
        ("R8", "R26-4-10: the edges behind the end walls kill", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A26-4-1: a second saw follows the first one 0.85 s later", ["Saw1b"], "ADDED"),
        ("A2", "A26-4-2: the last saw turns round at the wall and comes back", ["Saw4"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 300"], ["Saw1"]),
        ("one jump for two saws", ["dir l", "to 973", "wait 72", "jump 2", "wait 120"], ["Saw1b"]),
        ("look only ahead", S4_SOLUTION[:8] + ["wait 90"], ["Saw2"]),
        ("jump while the saw stands", S4_SOLUTION[:11] + ["wait 60", "jump 2", "grounded", "dir 0", "wait 60"], ["Saw3"]),
        ("jump where he stands", S4_SOLUTION[:15] + ["dir 0", "wait 78", "jump 2", "wait 60"], ["Saw4", "Lid"]),
        ("walk on after the last saw", S4_SOLUTION[:19] + ["dir 0", "wait 200"], ["Saw4"]),
    ],
    "why": "One jump answered every saw in the reference; ours sends the first one twice and the last one back again, both times when he thinks it is over.",
    "decisions": [
        "UNKNOWN: whether the door reacts to the distance or to fixed places → to the distance, 85 pt on the side he comes from",
        "UNKNOWN: how far the lid reaches → wherever his body is under it (left of x ≈ 491)",
        "UNKNOWN: whether a standing saw kills → yes",
        "The jump is not buffered, as everywhere under P-S2",
    ],
}

# ---- 026·5 Stepping Stones: pillars that move as soon as he has jumped, and squares that take him to pieces and further ------
S5_HI, S5_LO = 288.0, 576.0
P2, P3 = "Pillar2", "Pillar3"
S5_LEG1 = ["dir r", "to 128", "jump 2", "to 282", "dir 0", "grounded", "to 308", "dir 0", "wait 45", "jump 2", "to 216", "dir 0", "wait 40", "grounded"]
S5_LEG2 = ["wait 10", "to 474", "jump 2", "to 640", "dir 0", "grounded", "to 644", "dir 0", "wait 120", "jump 2", "to 552", "dir 0", "wait 40", "grounded"]
S5_LEG3 = ["wait 10", "to 810", "jump 2", "dir r", "to 976", "dir 0", "grounded", "to 984", "dir 0"]
S5_WAIT3 = ["wait 190", "jump 2", "to 1078", "dir 0", "wait 40", "grounded"]
S5_SOLUTION = S5_LEG1 + S5_LEG2 + S5_LEG3 + S5_WAIT3 + ["wait 10", "to 1142", "jump 2", "to 1194", "dir 0", "wait 16", "dir l", "to 1130", "dir 0", "clear 200"]


def square(name, rect, **kw):
    return trap(name, "teleporter", dict({"tile_rect": rect, "block_look": True, "travel_time": 0.7}, **kw))


def on(src, wait, x, time):
    return {"on": "signal", "source": Path("../" + src), "signal": "triggered", "wait": wait, "to": v(x, 0), "time": time}


STAGE5 = {
    "spawn": v(124, S5_HI), "kill_y": KILL_Y, "props": props(S5_LO, open_sides=True),
    "solids": [r(0, S5_HI, 144, 432), r(384, S5_HI, 96, 48), r(720, S5_HI, 96, 48), r(1056, S5_HI, 96, 48), r(1248, S5_LO, 48, 144)],
    "nodes": [
        block("Pillar1", r(336, S5_LO, 48, 144), trigger_rect=r(148, 332, 236, 40), steps=[{"to": v(-48, 0), "speed": 300.0}]),
        block(P2, r(624, S5_LO, 48, 144), trigger_rect=r(484, 291, 200, 40), steps=[{"to": v(-48, 0), "speed": 300.0}, {"wait": 0.14, "to": v(0, 0), "speed": 320.0}]),
        block(P3, r(912, S5_LO, 48, 144), trigger_rect=r(820, 291, 200, 40),
              steps=[{"to": v(48, 0), "speed": 300.0}, {"wait": 4.6, "to": v(48, 160), "speed": 300.0, "hide": True}]),
        square("Square", r(100, 584, 36, 36), exit_points=[v(412, S5_HI), v(746, S5_HI)], uses_max=2, **dict(follow("Pillar1"), steps=[
            {"wait": 1.2, "to": v(98, 0), "time": 0.33}, on(P2, 1.23, 435, 1.12), on(P3, 1.23, 720, 0.95)])),
        square("SquareUp", r(1060, 584, 36, 36), exit_feet=v(1081, S5_HI), start_hidden=True, **dict(follow(P3), steps=[
            {"to": v(0, 146), "time": 0.01, "show": True}, {"wait": 3.1, "to": v(0, 0), "time": 0.4}])),
        trap("Door", "moving_exit", {"anchors": [v(1224, S5_LO), v(1128, S5_LO)], "triggers": [r(1156, 299, 132, 40)], "hop_times": [0.31], "hop_linear": True,
                                     "pedestal": v(48, 144)}),
    ],
    "def": d(mechanic="teleporter", solution=S5_SOLUTION, par=34.0, deaths=(10, 26),
             goal="The thing that takes him to pieces is the only way on. Twice.",
             tags=["inversion", "disguise", "bait", "patience"]),
    "name": "Stepping Stones",
    "map": [
        ("R1", "R26-5-1: the first pillar slips away to the left as soon as he has jumped", ["Pillar1"], "RETAINED"),
        ("R2", "R26-5-2, -3, -4: a square comes out of the wall; it takes him apart and puts him together on the next block", ["Square"], "RETAINED"),
        ("R3", "R26-5-5: the second pillar dodges and comes back: a bluff", ["Pillar2"], "RETAINED"),
        ("R4", "R26-5-6: the same square travels on to the second pillar", ["Square"], "RETAINED"),
        ("R5", "R26-5-7: it moves on to the third one and does nothing there", ["Square"], "RETAINED"),
        ("R6", "R26-5-8: the real one comes in late, on the other side", ["SquareUp"], "RETAINED"),
        ("R7", "R26-5-9: the door and its pillar run away to the left under him", ["Door"], "RETAINED"),
        ("A1", "A26-5-1: the third pillar moves too, and it does not come back: the bluff was the second one", ["Pillar3"], "ADDED"),
        ("A2", "A26-5-2: the third pillar does not wait for ever: it leaves about a second after the real square has come", ["Pillar3"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 200"], ["Pillar1"]),
        ("jump for the first pillar where it is", ["dir r", "to 128", "jump 2", "to 354", "dir 0", "wait 150"], ["Pillar1"]),
        ("jump for the square too early", S5_LEG1[:6] + ["wait 2", "jump 2", "to 216", "dir 0", "wait 90"], []),
        ("follow the second pillar", S5_LEG1 + S5_LEG2[:3] + ["to 590", "dir 0", "wait 120"], ["Pillar2"]),
        ("trust the third pillar", S5_LEG1 + S5_LEG2 + ["wait 10", "to 810", "jump 2", "to 926", "dir 0", "wait 120"], ["Pillar3"]),
        ("take the left square again", S5_LEG1 + S5_LEG2 + S5_LEG3 + ["wait 150", "jump 2", "to 842", "dir 0", "wait 90"], []),
        ("wait on the third pillar", S5_LEG1 + S5_LEG2 + S5_LEG3 + ["wait 400"], ["Pillar3"]),
        ("jump for the door where it is", S5_SOLUTION[:-8] + ["jump 2", "dir r", "to 1214", "dir 0", "wait 90"], ["Door"]),
    ],
    "why": "Our third pillar uses the bluff against him, and the free waiting of the reference ends there.",
    "decisions": [
        "UNKNOWN: whether the first square works again later → not reachable, it has moved on",
        "UNKNOWN: whether the left square at the third pillar wakes up once the real one has come → no",
        "UNKNOWN: the side edges → they kill, as in 026·1",
        "The real square rests one cell further right than in the reference, because the third pillar does (A1)",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
