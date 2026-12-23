# Level 028 · Jet Pack (D5–D7). Phase 4.5 Batch 06 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch06_l28_measured.md (authoritative). The level's rule: Jump is a jet pack: held it pushes Nib up, let go he
# falls (ControlRule.thrust); there is no jump at all. Every life starts from nothing.
# World x = reference screen x − 152, y 1:1, snapped to our 48 pt grid; in 028·5 y < 0 is above the start screen (Stage.room_top).
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Jet Pack",
    "reference": "reference L28",
    "goal": "He can fly now. Everything else has been waiting for that.",
    "tags": ["controls", "bait", "memory", "keep_moving"],
    "world": 2,
}

KILL_Y = 744.0          # his head is still on the screen: no way round under a piece that reaches the bottom edge
NUB_L, NUB_H, OUT = 24, 12, 6                 # the one switch size (021·5; owner, 2026-12-23)
TOUCH_L = 32                                  # the touch zone keeps the length it was approved with


def props(floor, **kw):
    return dict(ref_props(floor), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def jet():
    """The measured movement: 1280 pt/s² both ways, 300 pt/s at most, 183 pt/s sideways, a glide of about 0.47 s in the air."""
    return trap("Jet", "control_rule", {"show_cue": False, "thrust": 1280.0, "thrust_rise": 300.0, "thrust_glide": 0.47, "phys_run_speed": 183.0,
                                        "phys_gravity": 1280.0, "phys_max_fall": 300.0})


def block(name, rect, **kw):
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True, "crush": False}
    p.update(kw)
    return ("trap", name, p)


def switch(name, zone, **kw):
    """A place that starts something and does nothing by itself."""
    return trap(name, "control_rule", dict({"apply_base": False, "show_cue": False, "trigger_rect": zone}, **kw))


def follow(src, delay=0.0, signal=None, count=1):
    p = {"fire_with": Path("../" + src), "chain_delay": float(delay)}
    if signal:
        p["fire_signal"] = Sn(signal)
        p["fire_count"] = count
    return p


def pressed(src, delay=0.0):
    """After button `src` (one that came out in its turn) has been pressed."""
    return follow(src, delay, "step_started", 2)


SIDES = {"u": (0, -1), "d": (0, 1), "l": (-1, 0), "r": (1, 0)}      # the way the button sticks out


def nub(name, x, y, side, reach=10, first=False, **kw):
    """A button of the one size (24 along its terrain, 12 out: 021·5; owner, 2026-12-23: the same on a wall, so no two sizes in one room),
    half of it stays out when pressed. (x, y) = the middle of its foot on the face.
    A touch in passing presses it, from `reach` pt away. first = out from the start; else it waits inside until its turn."""
    ox, oy = SIDES[side]
    w, h = (NUB_L, NUB_H) if oy else (NUB_H, NUB_L)
    out = (x - w / 2 if oy else (x if ox > 0 else x - w), (y if oy > 0 else y - h) if oy else y - h / 2)
    more = (TOUCH_L - NUB_L) / 2
    rx, ry = (reach + more, reach) if oy else (reach, reach + more)
    zone = r(out[0] - rx, out[1] - ry, w + 2 * rx, h + 2 * ry)
    p = {"solid": False, "nub": True, "nub_base": v(-ox, -oy)}
    if first:
        p.update(trigger_rect=zone, steps=[{"to": v(-ox * OUT, -oy * OUT), "time": 0.05}])
        at = out
    else:
        at = (out[0] - ox * NUB_H, out[1] - oy * NUB_H)
        p.update(start_hidden=True, hold_triggers=[zone], hold_in_turn=True,
                 steps=[{"to": v(ox * NUB_H, oy * NUB_H), "time": 0.04}, {"hold": 0, "to": v(ox * (NUB_H - OUT), oy * (NUB_H - OUT)), "time": 0.05}])
    p.update(kw)
    return block(name, r(at[0], at[1], w, h), **p)


def teeth(name, x, base, n, **kw):
    """n tall teeth that come up out of the surface at `base` and stay."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, base - 15), "count": n, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.07}, **kw))


def roof_teeth(name, x, under, n, **kw):
    """n teeth that come down out of the underside at `under` and stay."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, under), "count": n, "ceiling": True, "up_time": -1.0, "pop_time": 0.07}, **kw))


def wall_teeth(name, face, y, n, way, **kw):
    """n teeth that come out of a wall face; way +1 = pointing right (a left wall)."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(face if way > 0 else face - 12, y), "count": n, "wall_dir": way, "up_time": -1.0, "pop_time": 0.07}, **kw))


def wall_spikes(name, face, y, n, way):
    return ("spikes", name, {"position": v(face if way > 0 else face - 12, y), "count": n, "direction": "r" if way > 0 else "l", "visual_hazard": True})


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True}, **kw)


# ---- 028·1 Five Buttons: fly to five buttons in turn; the fourth is none ------------------------------------------------------
S1_1 = ["fly 960 146"]
S1_2 = ["fly 230 330", "fly 172 540", "hover 160 522 30"]
S1_3 = ["fly 1060 330", "fly 1122 540", "hover 1130 522 30"]
S1_5 = ["fly 470 260", "fly 330 146"]
S1_DOOR = ["fly 430 260", "fly 1090 330", "fly 1160 396", "dir 0", "grounded", "to 1176", "clear 200"]
S1_SOLUTION = S1_1 + S1_2 + S1_3 + S1_5 + S1_DOOR

STAGE1 = {
    "spawn": v(120, 432), "kill_y": KILL_Y, "props": props(432, open_sides=True),
    "solids": [r(0, 0, 1296, 96), r(0, 432, 144, 288), r(1152, 432, 144, 288)],
    "nodes": [
        jet(),
        nub("B1", 984, 96, "d", first=True),
        nub("B2", 144, 504, "r", **follow("B1", 0.13)),
        nub("B3", 1152, 504, "l", **pressed("B2", 0.13)),
        nub("Fake", 648, 96, "d", hold_triggers=[r(576, 96, 144, 640)],
            steps=[{"to": v(0, 12), "time": 0.04}, {"hold": 0, "to": v(0, 0), "time": 0.07, "hide": True}], **pressed("B3", 0.13)),
        roof_teeth("FakeTeeth", 624, 96, 2, **pressed("Fake", 0.1)),
        nub("B5", 312, 96, "d", **pressed("Fake", 1.07)),
        roof_teeth("WayBack", 432, 96, 3, trigger_rect=r(380, 96, 40, 110), zone_dir=1, armed_by=Path("../B5")),
        teeth("BehindDoor", 1224, 432, 3, trigger_rect=r(1224, 396, 72, 36), zone_require="grounded", armed_by=Path("../B5")),
        trap("Door", "moving_exit", dict({"anchors": [v(1336, 432), v(1176, 432)], "triggers": [], "hop_times": [1.06], "hop_linear": True}, **pressed("B5", 1.45))),
    ],
    "def": d(mechanic="moving_block", difficulty=5, solution=S1_SOLUTION, par=26.0, deaths=(4, 12),
             goal="Fly to the button, touch it, fly to the next. He has learned it by the third one.",
             tags=["controls", "bait", "memory"]),
    "name": "Five Buttons",
    "map": [
        ("R1", "R28-1-1, -2: one button at a time, always in the same order; a touch in passing presses it", ["Jet", "B1", "B2", "B3", "B5"], "RETAINED"),
        ("R2", "R28-1-3, -4: the fourth is a fake: it turns into teeth when he comes near, at any height, and they stay", ["Fake", "FakeTeeth"], "RETAINED"),
        ("R3", "R28-1-5: the fifth comes by itself about a second after the fake has turned", ["B5"], "RETAINED"),
        ("R4", "R28-1-6, -7: the door slides in from the edge of the screen and takes him from the ledge, not from above", ["Door"], "RETAINED"),
        ("R5", "R28-1-8: no floor between the ledges; a death starts everything again", ["@terrain"], "RETAINED"),
        ("A1", "A28-1-1: the ceiling, a good friend so far, grows teeth in front of him on the way back from the last button", ["WayBack"], "ADDED"),
        ("A2", "A28-1-2: whoever flies over the door and comes down behind it finds teeth there", ["BehindDoor"], "ADDED"),
    ],
    "wrong": [
        ("walk off the ledge", ["dir r", "wait 200"], []),
        ("slide along the ceiling into the fourth button", S1_1 + S1_2 + S1_3 + ["fly 900 140", "fly 300 130", "wait 120"], ["FakeTeeth"]),
        ("slide back along the ceiling", S1_1 + S1_2 + S1_3 + S1_5 + ["fly 1100 130", "wait 120"], ["WayBack"]),
        ("come down behind the door", S1_1 + S1_2 + S1_3 + S1_5 + S1_DOOR[:2] + ["fly 1236 330", "dir 0", "wait 200"], ["BehindDoor"]),
        ("leave by the side", ["dir l", "wait 200"], []),
    ],
    "why": "In the reference the ceiling is safe all the way back and the place behind the door is where its owner landed; ours has teeth in both.",
    "decisions": [
        "UNKNOWN: whether the fifth button comes by time or by place → by time, 1.07 s after the fake has moved",
        "UNKNOWN: whether the fake turns for a Nib who comes from the left or from below → yes, distance along x only",
        "UNKNOWN: the side edges above the ledges → they kill, as in 028·3",
        "UNKNOWN: whether the first button is out from the first frame of the first life → yes",
        "Buttons are ours (one size: 24 along the terrain, 12 out, half stays out); a touch 10 pt away counts, as measured",
    ],
}

# ---- 028·2 The Column: a column grows down and closes the room; its buttons open the way ----------------------------------------
S2_SOLUTION = ["dir r", "fly 400 200", "fly 588 190", "hover 596 165 20", "fly 648 330", "fly 716 300", "hover 706 150 60",
               "fly 648 400", "hover 590 380 10", "hover 594 210 70", "fly 648 470", "hover 716 400 20", "hover 698 276 30",
               "hover 752 270 95", "hover 698 300 50", "fly 1010 226", "fly 1130 226", "dir r", "grounded", "clear 200"]

BARS = [1104, 1125, 1146, 1167, 1188]

STAGE2 = {
    "spawn": v(120, 240), "kill_y": KILL_Y, "props": props(576, open_sides=True, kill_top_y=18.0),
    "solids": [r(0, 576, 1296, 144), r(1104, 144, 192, 48), r(1104, 240, 192, 48), r(1248, 192, 48, 48)],
    "nodes": [
        jet(),
        trap("First", "first_input", {}),
        block("StartBlock", r(96, 240, 48, 48), steps=[{"size": v(2, 2), "center": True, "time": 0.5, "hide": True}], **follow("First")),
        nub("B1", 624, 120, "l", rides_on=Path("../Column"), **follow("First", 0.28)),
        nub("B2", 672, 72, "r", rides_on=Path("../Column"), **pressed("B1", 0.08)),
        nub("B3", 624, 24, "l", rides_on=Path("../Column"), **pressed("B2", 0.08)),
        nub("B4", 672, -24, "r", rides_on=Path("../Column"), **pressed("B3", 0.08)),
        nub("B5Left", 624, -70, "l", rides_on=Path("../Column"), hold_triggers=[], steps=[{"to": v(-12, 0), "time": 0.04}, {"wait": 1.43, "to": v(0, 0), "time": 0.07, "hide": True}],
            **pressed("B4", 0.08)),
        nub("B5", 672, -70, "r", rides_on=Path("../Column"), **pressed("B4", 1.85)),
        roof_teeth("EndTeeth", 624, 144, 2, rides_on=Path("../Column"), **pressed("B2", 0.3)),
        wall_teeth("SideTeeth", 672, -6, 2, 1, rides_on=Path("../Column"), **pressed("B4", 0.6)),
        block("Column", r(624, -480, 48, 624), behind_terrain=False, steps=[{"to": v(0, 384), "speed": 30.0}], **follow("First")),
        spikes_up("Floor", 0, 576, 54),
    ] + [block("Bar%d" % (k + 1), r(x, 192, 12, 48), steps=[{"to": v(0, 48), "time": 0.13, "hide": True}],
               **pressed("B%d" % (5 - k))) for k, x in enumerate(BARS)] + [
        teeth("RoofTeeth", 1104, 144, 8, pop_time=0.05, trigger_rect=r(1104, 108, 192, 36), zone_require="grounded"),
        ("exit", "Exit", {"position": v(1224, 240)}),
    ],
    "def": d(mechanic="moving_block", solution=S2_SOLUTION, par=18.0, deaths=(6, 20),
             goal="The only way from side to side is under something that keeps coming down.",
             tags=["controls", "timing", "bait", "keep_moving"]),
    "name": "The Column",
    "map": [
        ("R1", "R28-2-1, -2: nothing runs until his first move; then the block under him shrinks away and the column starts down", ["Jet", "First", "StartBlock"], "RETAINED"),
        ("R2", "R28-2-3, -4: the column comes down at a steady 30 pt/s and closes the room but for a crack; its sides are harmless walls", ["Column"], "RETAINED"),
        ("R3", "R28-2-5, -6: five buttons ride on it, one after the other, left and right in turn", ["B1", "B2", "B3", "B4"], "RETAINED"),
        ("R4", "R28-2-7: every button opens one of the five bars in front of the door", ["Bar1", "Bar2", "Bar3", "Bar4", "Bar5"], "RETAINED"),
        ("R5", "R28-2-8: the last button comes out on the far side, waits a second and a half and comes out on his side instead", ["B5Left", "B5"], "RETAINED"),
        ("R6", "R28-2-9: teeth come up on the whole roof of the door's box as soon as he lands on it", ["RoofTeeth"], "RETAINED"),
        ("R7", "R28-2-10, -11: the open top kills, and so does the floor", ["@stage.kill_top_y", "@terrain"], "RETAINED"),
        ("R8", "R28-2-12: every life starts from nothing", ["@terrain"], "RETAINED"),
        ("A1", "A28-2-1: with the second button the column's end grows teeth: the last two crossings have to go deeper", ["EndTeeth"], "ADDED"),
        ("A2", "A28-2-2: with the fourth button its right side grows teeth too, right where he would lean and wait for the fifth", ["SideTeeth"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 200"], ["StartBlock"]),
        ("hold on to Jump", ["dir r", "jump 200"], []),
        ("wait for the column", ["dir r", "fly 400 250", "hover 420 250 700", "fly 1000 570", "wait 200"], ["Column"]),
        ("slide under the column's end", S2_SOLUTION[:7] + ["hover 712 392 20", "fly 652 392", "hover 648 392 60"], ["EndTeeth"]),
        ("lean on the column and wait", S2_SOLUTION[:13] + ["hover 690 340 200"], ["SideTeeth"]),
        ("land on the box", S2_SOLUTION[:15] + ["fly 1150 90", "dir 0", "wait 120"], ["RoofTeeth"]),
    ],
    "why": "In the reference every side of the column is safe and he may lean on it while he waits; ours takes its end after the second button and its side after the fourth.",
    "decisions": [
        "UNKNOWN: what the end of the column does to a Nib under it → it pushes him down, onto the floor's teeth in the end",
        "UNKNOWN: whether the fifth button can be pressed on the left → no; nobody gets round in 1.4 s",
        "UNKNOWN: the side edges → they kill; and whether a jump on the start block starts the column → yes, any button does",
        "The five bars are thin pieces of the terrain (12 wide, 21 apart); they sink into the floor of the box",
    ],
}

# ---- 028·3 There and Back: the door slips to the other side, and a saw goes round after him -------------------------------------
S3_OUT = ["fly 520 560", "fly 150 560", "hover 110 500 10", "hover 96 150 80", "fly 1130 160", "hover 1190 180 10", "hover 1200 460 60"]
S3_BACK = ["hover 1200 160 70", "fly 200 150", "hover 96 160 20", "hover 96 520 80"]
S3_SOLUTION = S3_OUT + S3_BACK + ["fly 540 530", "dir 0", "grounded", "to 552", "clear 200"]

STAGE3 = {
    "spawn": v(552, 528), "kill_y": KILL_Y, "props": props(528, open_sides=True),
    "solids": [r(0, 0, 1296, 48), r(192, 240, 912, 192), r(576, 432, 144, 288), r(528, 528, 48, 48), r(720, 528, 48, 48)],
    "nodes": [
        jet(),
        spikes_up("Teeth", 192, 240, 38),
        trap("Door", "moving_exit", {"anchors": [v(744, 528), v(552, 528)], "triggers": [r(1104, 440, 192, 300)], "hop_times": [0.4], "hop_linear": True}),
        roof_teeth("Roof", 336, 48, 26, **follow("Door", 1.0)),
        roof_teeth("Under", 216, 432, 6, trigger_rect=r(0, 300, 180, 60), armed_by=Path("../Door")),
        saw("Saw", v(648, 528), 20, start_hidden=True, behind_terrain=True,
            steps=[{"to": v(1222, 528), "time": 1.27, "radius": 120.0, "radius_time": 1.0}, {"wait": 1.45, "to": v(1222, 144), "speed": 300.0},
                   {"wait": 2.47, "to": v(105, 144), "speed": 447.0}, {"to": v(105, 528), "speed": 300.0},
                   {"wait": 1.22, "to": v(552, 528), "speed": 447.0}], **follow("Door", 1.0)),
    ],
    "def": d(mechanic="moving_exit", solution=S3_SOLUTION, par=24.0, deaths=(5, 16),
             goal="The way to the door is only half the way.",
             tags=["controls", "chase", "relocate", "saw"]),
    "name": "There and Back",
    "map": [
        ("R1", "R28-3-1, -2: once he comes down on the far side, the door slides into the stem and out on the other side, where he started", ["Jet", "Door"], "RETAINED"),
        ("R2", "R28-3-3, -4, -5, -6: a second later a saw comes out of the stem, grows until it fills every passage and goes round the block after him", ["Saw"], "RETAINED"),
        ("R3", "R28-3-7: the open edges kill", ["@stage.open_sides"], "RETAINED"),
        ("R4", "R28-3-8: nothing is kept from one life to the next", ["@terrain"], "RETAINED"),
        ("A1", "A28-3-1: on the way back the ceiling has teeth: no more sliding along it", ["Roof"], "ADDED"),
        ("A2", "A28-3-2: the last corner has them under the slab, for whoever cuts it short", ["Under"], "ADDED"),
    ],
    "wrong": [
        ("walk off the ledge", ["dir l", "wait 200"], []),
        ("fly out on the right", S3_OUT[:5] + ["dir r", "wait 200"], []),
        ("go on to the old door", S3_OUT + ["fly 760 530", "dir 0", "wait 200"], ["Door", "Saw"]),
        ("wait on the far side", S3_OUT + ["hover 1200 460 200"], ["Saw"]),
        ("slide back along the ceiling", S3_OUT + ["hover 1200 160 70", "fly 200 70", "wait 60"], ["Roof"]),
        ("cut the last corner", S3_OUT + S3_BACK[:3] + ["hover 96 474 60", "fly 540 465", "wait 60"], ["Under"]),
        ("take his time over the slab", S3_OUT + S3_BACK[:1] + ["fly 700 150", "hover 660 150 500"], ["Saw"]),
    ],
    "why": "The reference let him slide along the ceiling and round the last corner without looking; ours has teeth on both once the saw is out.",
    "decisions": [
        "UNKNOWN: the left edge → it kills like the right one",
        "UNKNOWN: whether the door only slips for a Nib on the right side → yes, on that side and below the slab's underside",
        "UNKNOWN: whether the saw's later waits are times or places → times",
        "UNKNOWN: whether a Nib on the empty right ledge survives → he stands in the saw's first leg: no",
    ],
}

# ---- 028·4 One Too Many: five blocks, five buttons, one of them better left alone; a shell that never gives up -------------------
S4_X = [240, 432, 624, 816, 1008]
S4_12 = ["fly 230 190", "hover 264 268 45", "fly 380 180", "fly 510 180", "hover 508 330 55"]
S4_45 = ["hover 516 460 25", "fly 780 470", "hover 840 420 20", "hover 840 380 40", "fly 960 450", "hover 1096 430 30", "hover 1084 330 40"]
S4_LURE = ["hover 1150 480 185", "hover 1160 120 75"]
S4_HOME = ["fly 560 110", "fly 330 110", "fly 200 130", "hover 150 200 30", "fly 90 250", "dir 0", "grounded", "to 72", "clear 200"]
S4_SOLUTION = S4_12 + S4_45 + S4_LURE + S4_HOME

STAGE4 = {
    "spawn": v(72, 288), "kill_y": KILL_Y, "props": props(576, open_sides=True),
    "solids": [r(0, 0, 1296, 48), r(0, 288, 96, 48), r(1200, 288, 96, 48)] + [r(x, 288, 48, 48) for x in S4_X[1:]],
    "nodes": [
        jet(),
        nub("B1", 264, 288, "u", first=True, rides_on=Path("../Block1")),
        nub("B2", 480, 312, "r", **follow("B1", 0.1)),
        nub("B3", 624, 312, "l", **pressed("B2", 0.1)),
        trap("Slow", "control_rule", dict({"apply_base": False, "show_cue": False, "fire_slow": 0.125, "fire_shake": 3.0}, **pressed("B3"))),
        nub("B4", 840, 336, "d", **pressed("B2", 0.87)),
        nub("B5", 1056, 312, "r", **pressed("B4", 0.1)),
        block("Gun", r(48, 288, 48, 48), solid=False, cannon=1, start_hidden=True,
              steps=[{"to": v(0, -48), "time": 0.27}, {"wait": 0.33, "to": v(0, 0), "time": 0.25, "hide": True}], **pressed("B2", 1.24)),
        trap("Shell", "shells", dict({"origins": [v(72, 264)], "dir": v(1, 0), "look": 1, "size": v(34, 48), "speed": 105.0, "behind_terrain": True,
                                      "chase_shells": [0], "chase_dist": 40.0, "chase_wait": 0.0, "chase_speed": 105.0, "blast": v(116, 110)}, **pressed("B2", 1.57))),
        block("Block1", r(S4_X[0], 288, 48, 48), behind_terrain=False, trigger_rect=r(380, 48, 40, 690), zone_dir=-1, armed_by=Path("../B5"),
              steps=[{"to": v(0, -96), "time": 0.3}]),
        teeth("Rest", 1200, 288, 4, trigger_rect=r(1200, 252, 96, 36), zone_require="grounded", trigger_delay=0.9),
        trap("Door", "moving_exit", dict({"anchors": [v(-40, 288), v(72, 288)], "triggers": [], "hop_times": [0.39], "hop_linear": True}, **pressed("B5", 0.57))),
    ],
    "def": d(mechanic="shells", solution=S4_SOLUTION, par=24.0, deaths=(5, 18),
             goal="Press everything, he thinks. One of them was not for him.",
             tags=["controls", "bait", "chase", "memory"]),
    "name": "One Too Many",
    "map": [
        ("R1", "R28-4-1, -2: the buttons come one after another, but the fourth does not wait for the third", ["Jet", "B1", "B2", "B4", "B5"], "RETAINED"),
        ("R2", "R28-4-3: the third button makes him crawl at an eighth of his speed for the rest of the life", ["B3", "Slow"], "RETAINED"),
        ("R3", "R28-4-4, -5, -6, -7: a gun comes up where he started and fires one shell that flies straight at him, through everything, for ever", ["Gun", "Shell"], "RETAINED"),
        ("R4", "R28-4-8, -9: the door comes in at the far end, where he started, behind the shell", ["Door"], "RETAINED"),
        ("R5", "nothing under the row but the fall", ["@terrain"], "RETAINED"),
        ("A1", "A28-4-1: the block on the right, the place to stand and wait for the shell, has teeth after 0.9 s", ["Rest"], "ADDED"),
        ("A2", "A28-4-2: on the way home the first block steps up into his way", ["Block1"], "ADDED"),
    ],
    "wrong": [
        ("walk off the block", ["dir r", "wait 200"], []),
        ("press the third button too", S4_12 + ["fly 592 330", "hover 598 326 40", "fly 760 200", "wait 600"], ["Slow", "Shell"]),
        ("wait for the shell on the right block", S4_12 + S4_45 + ["hover 1120 180 30", "fly 1230 230", "dir 0", "wait 200"], ["Rest"]),
        ("fly home into the shell", S4_12 + S4_45 + ["hover 1120 180 30", "fly 100 200"], ["Shell"]),
        ("stay where he is", S4_12 + ["hover 540 400 600"], ["Shell"]),
    ],
    "why": "The reference let him stand on the right block until the shell was near and fly straight home; ours gives him less than a second there and a step in the way.",
    "decisions": [
        "UNKNOWN: whether the slowness ends → never in this life",
        "UNKNOWN: whether the fourth and fifth button work after the third → yes",
        "UNKNOWN: left, right and bottom limits → they kill, as in 028·3",
        "UNKNOWN: whether the gun blocks him → no; and a second shell → none",
        "The shell is drawn in front of the blocks it flies through, so he can always see where it is (the reference hides it for up to 0.5 s)",
    ],
}

# ---- 028·5 The Shaft: four screens up, the camera goes with him ------------------------------------------------------------------
TOP = -1968.0
ROW1, ROW2 = 48.0, -288.0
S5_UP = ["dir r", "fly 100 520", "fly 610 480", "hover 648 470 30", "hover 648 200 65"]
S5_ROW1 = ["fly 1090 250", "hover 1158 240 40", "hover 1158 -100 90"]
S5_ROW2 = ["fly 930 -100", "fly 1090 -110", "hover 1150 -110 40", "hover 1150 -430 85"]
S5_B1 = ["fly 740 -600", "hover 648 -590 50", "hover 648 -548 40"]
S5_GUN1 = ["fly 720 -570", "fly 800 -420", "hover 830 -400 190"]
S5_IN = ["fly 1160 -430", "hover 1200 -430 20", "hover 1200 -780 85", "fly 1040 -780", "fly 1160 -780", "hover 1200 -760 15", "hover 1200 -560 170"]
S5_CROSS = ["hover 1200 -780 65", "fly 150 -780", "hover 96 -780 20", "hover 96 -990 60"]
S5_B2 = ["fly 560 -1140", "hover 648 -1130 40", "hover 648 -1076 40"]
S5_CHIMNEY = ["fly 690 -1130", "hover 696 -1160 15", "hover 696 -1420 65", "fly 612 -1430", "hover 600 -1430 10", "hover 600 -1562 40", "fly 650 -1562", "fly 612 -1562",
              "hover 600 -1562 10", "hover 600 -1850 75", "fly 545 -1850", "dir l", "grounded", "to 528", "clear 200"]
S5_SOLUTION = S5_UP + S5_ROW1 + S5_ROW2 + S5_B1 + S5_GUN1 + S5_IN + S5_CROSS + S5_B2 + S5_CHIMNEY


def row(name, n, x0, y, **kw):
    return [saw("%s%d" % (name, k + 1), v(x0 + 96 * k, y), 48, **{a: (b(x0 + 96 * k) if callable(b) else b) for a, b in kw.items()}) for k in range(n)]


def barrel(name, y, src, back):
    """The cannon of Level 023 (48 × 48) that comes out of the left wall, 0.3 s, and goes back in after `back` s."""
    return block(name, r(0, y, 48, 48), solid=False, cannon=1, start_hidden=True, steps=[{"to": v(48, 0), "time": 0.3}, {"wait": back, "to": v(0, 0), "time": 0.3, "hide": True}], **src)


def volley(name, tops, speed, src):
    """One bullet of Level 023 (48 long, 34 thick, blast 116 × 110) out of each cannon whose top is in `tops`."""
    return trap(name, "shells", dict({"origins": [v(72, y + 24) for y in tops], "dir": v(1, 0), "look": 1, "size": v(34, 48), "speed": speed, "behind_terrain": True,
                                      "blast": v(116, 110)}, **src))


# Three cannons one on the other, each standing on the next one's top (42 apart: the 6 pt feet are covered).
GUN1 = [-672, -630, -588]                       # under slab B; there is room below
GUN2 = [-864, -822, -780]                       # from slab C's underside down to the teeth of slab B: no gap a Nib fits through


STAGE5 = {
    "spawn": v(72, 576), "kill_y": KILL_Y, "props": props(576, room_top=TOP),
    "solids": [r(0, TOP, 48, 720 - TOP), r(1248, TOP, 48, 720 - TOP), r(48, 576, 48, 48),
               r(48, 336, 576, 96), r(672, 336, 576, 96), r(624, -528, 48, 48), r(48, -720, 1104, 48), r(144, -912, 1104, 48), r(624, -1056, 48, 48),
               r(48, TOP, 432, 624), r(480, -1824, 96, 480), r(480, TOP, 240, 48), r(720, TOP, 528, 624),
               r(576, -1392, 96, 48), r(624, -1536, 96, 48), r(624, -1824, 96, 48)],
    "nodes": [
        jet(),
        switch("OnSlab", r(48, 300, 1200, 36), zone_require="grounded"),
        teeth("SlabTeethL", 48, 336, 24, trigger_rect=r(600, 200, 96, 58), **follow("OnSlab")),
        teeth("SlabTeethR", 672, 336, 24, **follow("SlabTeethL")),
    ] + row("Low", 9, 264, ROW1) + [
        switch("Middle", r(360, -230, 576, 220)),
    ] + row("HighL", 4, 96, ROW2, steps=lambda x: [{"to": v(x + 216, ROW2), "speed": 300.0}], fire_with=Path("../Middle"))
      + row("HighR", 4, 912, ROW2, steps=lambda x: [{"to": v(x - 216, ROW2), "speed": 300.0}], fire_with=Path("../Middle")) + [
        wall_spikes("WallLow1", 48, 0, 4, 1), wall_spikes("WallLow2", 1248, 0, 4, -1),
        wall_spikes("WallHigh1", 48, -336, 4, 1), wall_spikes("WallHigh2", 1248, -336, 4, -1),
        wall_teeth("RestL", 48, -216, 8, 1, trigger_rect=r(48, -204, 36, 168), trigger_delay=0.9),
        wall_teeth("RestR", 1248, -216, 8, -1, trigger_rect=r(1212, -204, 36, 168), trigger_delay=0.9),
        nub("B1", 648, -528, "u", first=True),
        spikes_up("TeethB", 48, -720, 46),
        teeth("TeethBEnd", 1152, -720, 4, up_at_start=True, rides_on=Path("../SlabBEnd")),
        block("SlabBEnd", r(1152, -720, 96, 48), steps=[{"to": v(96, 0), "time": 0.2}], **follow("B1")),
        spikes_up("TeethC", 144, -912, 46),
        teeth("TeethCEnd", 48, -912, 4, up_at_start=True, rides_on=Path("../SlabCEnd")),
        block("SlabCEnd", r(48, -912, 96, 48), steps=[{"to": v(-96, 0), "time": 0.2}], **follow("B1")),
        volley("Volley1", GUN1, 430.0, follow("B1", 2.15)),
        barrel("Gun1a", GUN1[0], follow("B1", 1.5), 0.8), barrel("Gun1b", GUN1[1], follow("B1", 1.5), 0.8), barrel("Gun1c", GUN1[2], follow("B1", 1.5), 0.8),
        switch("Inside", r(1036, -864, 40, 144), zone_dir=-1, armed_by=Path("../B1")),
        volley("Volley2", GUN2, 550.0, follow("Inside", 1.25)),
        barrel("Gun2a", GUN2[0], follow("Inside"), 1.6), barrel("Gun2b", GUN2[1], follow("Inside"), 1.6), barrel("Gun2c", GUN2[2], follow("Inside"), 1.6),
        nub("B2", 648, -1056, "u", first=True),
        block("Lid", r(672, -1392, 48, 48), steps=[{"to": v(48, 0), "time": 0.17}], **follow("B2")),
        saw("Below", v(648, -1032), 4, start_hidden=True, behind_terrain=True, steps=[{"to": v(648, -2160), "speed": 118.0, "radius": 95.0, "radius_time": 1.6}], **follow("B2", 1.1)),
        block("Ledge", r(576, -1680, 96, 48), trigger_rect=r(648, -1632, 40, 96), zone_dir=1, steps=[{"to": v(48, 0), "time": 0.15}]),
        ("exit", "Exit", {"position": v(528, -1824)}),
    ],
    "def": d(mechanic="saw_blade", difficulty=7, solution=S5_SOLUTION, par=60.0, deaths=(10, 40),
             goal="Everything he has learned, one above the other, and nothing in between to stand on.",
             tags=["controls", "combination", "chase", "bait", "saw"]),
    "name": "The Shaft",
    "map": [
        ("R1", "R28-5-1: teeth rise on the whole slab behind him as he comes out of the hole, or under him if he lands", ["Jet", "OnSlab", "SlabTeethL", "SlabTeethR"], "RETAINED"),
        ("R2", "R28-5-2: a row of saws that never moves: the way past is along the walls", ["Low%d" % k for k in range(1, 10)], "RETAINED"),
        ("R3", "R28-5-3: the row above is open in the middle; once he flies there it closes and opens at the walls instead",
         ["Middle"] + ["HighL%d" % k for k in range(1, 5)] + ["HighR%d" % k for k in range(1, 5)], "RETAINED"),
        ("R4", "R28-5-4: the first button opens two slabs with teeth at opposite ends", ["B1", "SlabBEnd", "SlabCEnd", "TeethBEnd", "TeethCEnd"], "RETAINED"),
        ("R5", "R28-5-5, -6: a second and a half later three barrels come out of the wall and fire over his head", ["Gun1a", "Gun1b", "Gun1c", "Volley1"], "RETAINED"),
        ("R6", "R28-5-7, -8: in the corridor the barrels fill the whole height: the only way out is back", ["Inside", "Gun2a", "Gun2b", "Gun2c", "Volley2"], "RETAINED"),
        ("R7", "R28-5-9: the second button opens a hole in a ceiling that showed none", ["B2", "Lid"], "RETAINED"),
        ("R8", "R28-5-10: a saw grows out of the button's block and follows him up the chimney", ["Below"], "RETAINED"),
        ("R9", "R28-5-11: the third ledge of the chimney changes sides in front of him", ["Ledge"], "RETAINED"),
        ("R10", "R28-5-12, -13: saws, teeth and the open bottom kill; no place on the way is kept", ["@terrain"], "RETAINED"),
        ("A1", "A28-5-1 (owner, 2026-12-22): spikes on the side walls beside both rows of saws: the way past is there, but not along the wall", ["WallLow1", "WallLow2", "WallHigh1", "WallHigh2"], "ADDED"),
        ("A2", "A28-5-2: between the two rows the walls grow teeth 0.9 s after he has come to them to rest", ["RestL", "RestR"], "ADDED"),
    ],
    "wrong": [
        ("fly past the hole and let go", S5_UP[:2] + ["fly 1000 480", "dir 0", "wait 200"], []),
        ("land on the slab", S5_UP[:4] + ["hover 648 296 10", "fly 700 310", "dir r", "wait 100"], ["SlabTeethL"]),
        ("pass the saws along the wall", S5_UP + ["fly 1090 250", "fly 1232 240", "hover 1234 -100 90"], []),
        ("rest at the wall between the rows", S5_UP + S5_ROW1 + ["fly 1230 -100", "hover 1230 -110 200"], ["RestR"]),
        ("up through the middle", S5_UP + S5_ROW1 + ["fly 760 -100", "hover 648 -110 10", "hover 648 -420 120"], ["Middle"]),
        ("into the corridor and on", S5_UP + S5_ROW1 + S5_ROW2 + S5_B1 + S5_GUN1 + S5_IN[:4] + ["fly 150 -780", "wait 60"], ["Volley2"]),
        ("rest in the chimney", S5_UP + S5_ROW1 + S5_ROW2 + S5_B1 + S5_GUN1 + S5_IN + S5_CROSS + S5_B2 + S5_CHIMNEY[:2] + ["dir 0", "wait 400"], ["Below"]),
    ],
    "why": "The reference's walls are bare: hugging them is the safe way past every saw, and its owner rested there for five seconds. Ours has spikes there and wants him in the gap.",
    "decisions": [
        "Owner, 2026-12-22: spikes close to the side walls, to make it harder",
        "Owner, 2026-12-22: cannons and bullets are those of Level 023. The corridor's gun has three of them; the reference has two bigger ones for the same height",
        "UNKNOWN: whether the shells kill → yes; whether the guns fire again → no, once per life",
        "UNKNOWN: whether the row above also closes for a Nib who stays at the wall → no, it has to be set off",
        "UNKNOWN: whether the saw stops at the door → no; it passes the door about six seconds after it has come out",
        "UNKNOWN: whether the first gun runs on time → yes, 1.5 s after the button; the second gun and the ledge on his place",
        "The camera keeps him in the middle of the screen and stops at the top and at the bottom of the shaft",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
