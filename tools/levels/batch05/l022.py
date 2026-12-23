# Level 022 · Bombs Away (D5–D6). Phase 4.5 Batch 05 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch05_l22_measured.md (authoritative). World x = reference screen x − 152, y 1:1, both snapped to
# our 48 pt grid where the reference is within a few px of it. Bombs = traps/shells.gd.
# Owner's decisions 2026-12-20: 022·2 keeps the cage (R22-2-3); 022·5 keeps its full difficulty; harder than the reference.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Bombs Away",
    "reference": "reference L22",
    "goal": "Bombs fall, and the safe place means something else in every room.",
    "tags": ["bait", "timing", "reading", "combination"],
    "world": 2,
}

KILL_Y = 780.0


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


def block(name, rect, **kw):
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


def shells(name, xs, y0=-24.0, **kw):
    """A row of bombs whose centres start at (x, y0), one per x: y0 −24 = the bottom edge on the room's top edge."""
    return trap(name, "shells", dict({"origins": [v(x, y0) for x in xs]}, **kw))


def follow(src, delay=0.0, signal=None, count=1):
    """fire_with another trap of the stage, `delay` s after it."""
    p = {"fire_with": Path("../" + src), "chain_delay": float(delay)}
    if signal:
        p["fire_signal"] = Sn(signal)
        p["fire_count"] = count
    return p


def d(**kw):
    return dict({"difficulty": 5, "naive_dies": True}, **kw)


# ---- 022·1 One Full Row: eleven bombs, no gap, a shelter that opens over whoever hides under it ------------------------
S1_F = 480.0
S1_X = [168 + 96 * k for k in range(11)]
S1_P = 360                                  # the platform's centre = bomb 3
S1_TRIG = 438
S1_UP = v(0, -132)                          # 480 → 348
S1_BACK = ["dir r", "to 540", "dir l", "to 60", "dir 0"]
S1_SOLUTION = S1_BACK + ["wait 30", "dir r", "to 950", "dir 0", "wait 65", "dir r", "clear 200"]


def s1_half(name, x, dx, **kw):
    return block(name, r(x, S1_F, 48, 24), crush=False, start_hidden=True, hold_in_turn=True,
                 hold_triggers=[r(332, 372, 56, 108)],
                 steps=[{"wait": 0.33, "to": S1_UP, "speed": 150.0}, {"wait": 0.75, "to": S1_UP, "time": 0.01},
                        {"hold": 0, "to": v(dx, -132), "time": 0.25}], **kw)


STAGE1 = {
    "spawn": v(120, S1_F), "kill_y": KILL_Y, "props": dict(ref_props(S1_F), open_sides=True),
    "solids": [r(144, S1_F, 1152, 240)],
    "nodes": [
        trap("StripFloor", "collapsing_floor", dict({"segment_rect": r(0, S1_F, 144, 240), "trigger_rect": r(0, 0, 0, 0),
                                                     "shake_time": 0.0}, **follow("Row", 1.05, "burst", 2))),
        shells("Row", S1_X, speed=75.0, accel=88.0, trigger_rect=r(S1_TRIG + 12, 300, 24, 180), zone_dir=1),
        s1_half("ShelterL", 312, -75, **follow("Row")),
        s1_half("ShelterR", 360, 75, **follow("Row")),
        shells("DoorBombs", [1080, 1176], speed=460.0, accel=400.0, trigger_rect=r(912, 300, 24, 180), zone_dir=1,
               armed_by=Path("../StripFloor"), trigger_delay=0.15),
        ("exit", "Exit", {"position": v(1176, S1_F)}),
    ],
    "def": d(mechanic="shells", solution=S1_SOLUTION, par=16.0, deaths=(5, 14),
             goal="Every bomb leaves a hole in your plan: find the one place no blast reaches, and do not stay there.",
             tags=["bait", "timing", "reading", "keep_moving", "drop"]),
    "name": "One Full Row",
    "map": [
        ("R1", "R22-1-1: eleven bombs in one level row fall when Nib passes the middle-left going right; no gap", ["Row"],
         "RETAINED"),
        ("R2", "R22-1-2: each bomb goes off on the floor; neighbouring blasts join, nowhere between two bombs is safe", ["Row"],
         "RETAINED"),
        ("R3", "R22-1-3: a platform rises out of the floor under the third bomb and stops it", ["ShelterL", "ShelterR"],
         "RETAINED"),
        ("R4", "R22-1-4: from 2.0 s on the platform splits in two over whoever is under it, and the bomb falls through",
         ["ShelterL", "ShelterR"], "RETAINED"),
        ("R5", "R22-1-5: a falling bomb goes off on Nib", ["Row"], "RETAINED"),
        ("R6", "R22-1-6: the left edge of the room is open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A22-1-1: the only safe strip does not last: its floor drops 1.05 s after the bombs land", ["StripFloor"],
         "ADDED"),
        ("A2", "A22-1-2: two late bombs land right before the door as Nib runs up to it", ["DoorBombs"], "ADDED"),
    ],
    "wrong": [
        ("run for the door", ["dir r", "wait 260"], ["Row"]),
        ("wait between two bombs", ["dir r", "to 690", "dir 0", "wait 200"], ["Row"]),
        ("hide under the platform", ["dir r", "to 450", "dir l", "to 360", "dir 0", "wait 200"], ["Row", "ShelterL", "ShelterR"]),
        ("run out on the left", ["dir r", "to 450", "dir l", "wait 200"], ["Row"]),
        ("stay on the safe strip", S1_BACK + ["wait 200"], ["Row", "StripFloor"]),
        ("run on to the door after the wave", S1_BACK + ["wait 30", "dir r", "wait 400"], ["DoorBombs"]),
    ],
    "why": "The reference's strip is safe for good and the walk to the door is free; ours drops the strip as soon as the blasts "
           "are gone and drops two more bombs in front of the door.",
    "decisions": [
        "UNKNOWN: the blast's kill shape → a box 116 wide × 108 high on the surface hit (killed at 54, spared at 69 px in the "
        "reference), deadly for the first 0.2 s; a solid between the bomb and Nib shields him",
        "UNKNOWN: whether the split is armed by time or height → by time, 2.0 s after the row starts, as measured",
        "UNKNOWN: whether the platform carries Nib → it is a normal moving block (it carries him)",
        "The second reference solution (stand beside the platform until its bomb has gone off, then step under) still works",
        "The left strip of 144 pt is a floor piece that looks like the rest until it drops",
    ],
}

# ---- 022·2 The Wrong One: pairs of look-alikes, one bomb, one step -----------------------------------------------------
# Steps of 96 pt; a jump lifts 60: no step can be climbed without the bomb that does not go off.
S2_TOP1, S2_TOP2, S2_TOP3, S2_PIT = 192.0, 288.0, 384.0, 480.0
VASE = {"speed": 145.0, "accel": 52.0, "max_speed": 250.0, "trigger_delay": 0.5}
S2_A = ["dir l", "to 1108", "dir 0", "wait 158"]
S2_A_UP = ["dir l", "to 1078", "jump 20", "to 1036", "dir 0", "grounded", "wait 8", "dir l", "jump 20", "to 975", "grounded"]
S2_B = ["dir l", "to 960", "dir r", "to 990", "dir 0", "wait 150"]
S2_B_JUMP = ["dir l", "to 838", "jump 20", "to 748", "dir 0", "grounded", "wait 6", "dir l", "jump 20", "to 655", "grounded"]
S2_C = ["dir l", "to 600", "dir r", "to 545", "dir 0", "wait 100"]
S2_C_UP = ["dir l", "to 494", "jump 20", "to 458", "dir 0", "grounded", "wait 8", "dir l", "jump 20", "to 420", "grounded"]
S2_D = ["dir r", "to 400", "dir 0", "wait 150"]
S2_D_UP = ["dir l", "to 302", "jump 20", "to 266", "dir 0", "grounded", "wait 8", "dir l", "jump 20", "clear 200"]
S2_SOLUTION = S2_A + S2_A_UP + S2_B + S2_B_JUMP + S2_C + S2_C_UP + S2_D + S2_D_UP

STAGE2 = {
    "spawn": v(1178, S2_PIT), "kill_y": KILL_Y, "props": ref_props(S2_PIT),
    "solids": [r(0, 0, 48, 720), ground(48, 192, S2_TOP1), ground(240, 192, S2_TOP2), ground(432, 240, S2_TOP3),
               ground(672, 144, S2_PIT), ground(816, 192, S2_TOP3), ground(1008, 192, S2_PIT), ground(1200, 96, S2_TOP3)],
    "nodes": [
        spikes_up("Pit", 672, S2_PIT, 6),
        shells("PairA", [1176, 1032], duds=[1], trigger_rect=r(1120, 380, 36, 100), zone_dir=-1, **VASE),
        shells("BombB", [984], drift=v(-144, 0), drift_at=0.55, drift_time=0.8, trigger_rect=r(926, 284, 36, 100), zone_dir=-1,
               **VASE),
        shells("StepB", [744], duds=[0], fuse=0.8, fuse_shells=[0], **dict(VASE, trigger_delay=0.0), **follow("BombB", 0.5)),
        shells("PairC", [648, 456], duds=[1], trigger_rect=r(592, 284, 36, 100), zone_dir=-1, **VASE),
        shells("BetweenC", [545], **dict(VASE, trigger_delay=0.0), **follow("PairC", 1.5)),
        shells("BombD", [264], trigger_rect=r(402, 180, 32, 156), zone_dir=-1, **VASE),
        shells("StepD", [264], duds=[0], speed=200.0, **follow("BombD", 1.6)),
        shells("DoorBomb", [120], trigger_rect=r(240, 90, 32, 150), zone_dir=-1, **VASE),
        ("exit", "Exit", {"position": v(78, S2_TOP1)}),
    ],
    "def": d(mechanic="shells", naive_dies=False, solution=S2_SOLUTION, par=26.0, deaths=(6, 14),
             goal="Two bombs that look the same: one goes off, the other is your step. Which one changes.",
             tags=["bait", "timing", "reading", "patience", "vertical", "spikes", "precision_jump"]),
    "name": "The Wrong One",
    "map": [
        ("R1", "R22-2-1: pair A falls on Nib's first steps left; the right one is a bomb", ["PairA"], "RETAINED"),
        ("R2", "R22-2-2: the left one of pair A does not go off: it lands and is the step out of the start pit", ["PairA"],
         "RETAINED"),
        ("R3", "R22-2-3: standing in the corner under the step, Nib is shut in it (owner 2026-12-20: kept as it is)", ["PairA"],
         "RETAINED"),
        ("R4", "R22-2-4: pair B's bomb falls behind Nib, slides left in the air and lands on the block's edge", ["BombB"],
         "RETAINED"),
        ("R5", "R22-2-5: pair B's step lands in the middle of the spikes", ["StepB"], "RETAINED"),
        ("R6", "R22-2-6: a pit of spikes, always visible", ["Pit"], "RETAINED"),
        ("R7", "R22-2-7: pair C's right one is a bomb, behind Nib", ["PairC"], "RETAINED"),
        ("R8", "R22-2-8: pair C's left one is the step", ["PairC"], "RETAINED"),
        ("R9", "R22-2-9: two in one column: the first is the bomb, the second, 1.1 s later, the step", ["BombD", "StepD"],
         "RETAINED"),
        ("R10", "R22-2-10: a single bomb before the door: whoever stops is hit", ["DoorBomb"], "RETAINED"),
        ("A1", "A22-2-1: the step in the spikes has a slow fuse: it goes off 0.8 s after Nib stands on it", ["StepB"], "ADDED"),
        ("A2", "A22-2-2: at pair C a third bomb falls between the two, where the first pair taught Nib to stand", ["BetweenC"],
         "ADDED"),
    ],
    "wrong": [
        ("stay under the right one", ["dir l", "to 1150", "dir r", "to 1176", "dir 0", "wait 220"], ["PairA"]),
        ("wait at the block's edge", S2_A + S2_A_UP + ["dir l", "to 840", "dir 0", "wait 200"], ["BombB"]),
        ("jump into the spikes", S2_A + S2_A_UP + ["dir l", "to 838", "jump 20", "wait 120"], ["PairA"]),
        ("rest on the step in the spikes", S2_A + S2_A_UP + S2_B + S2_B_JUMP[:7] + ["wait 120"], ["StepB"]),
        ("stay between pair C", S2_A + S2_A_UP + S2_B + S2_B_JUMP + S2_C + ["wait 120"], ["PairC", "BetweenC"]),
        ("stop before the door", S2_A + S2_A_UP + S2_B + S2_B_JUMP + S2_C + S2_C_UP + S2_D + S2_D_UP[:8] +
         ["dir l", "jump 20", "to 160", "to 130", "dir 0", "wait 120"], ["DoorBomb"]),
    ],
    "why": "The reference's steps are safe once they have landed and the place between a pair is always safe; ours puts a "
           "fuse on the step in the spikes and a third bomb between the third pair.",
    "decisions": [
        "Owner 2026-12-20: the cage (R3) stays: a Nib squarely under the step is shut in it and must press Restart; near its "
        "edge he is pushed out, as measured",
        "UNKNOWN: why the reference's cage once let Nib out → ours never does",
        "UNKNOWN: pair A's trigger → walking left past x 1168 (the reference cannot tell it from the first step)",
        "Holding Left from the start does not kill: it ends in the cage (R3), the reference's own punishment for it",
        "UNKNOWN: whether a step hurts when it lands on Nib → no, on any pair",
        "Second bomb of D: 1.1 s after the first, 200 pt/s, at rest ≈ 0.75 s after the first one's blast, as measured",
    ],
}

# ---- 022·3 Mind the Gap: four rows with a gap, the second one cheats, the last bomb is a rocket ------------------------
S3_F = 432.0
S3_ROW1 = [72, 168, 264, 360, 600, 696, 792, 888, 984, 1080, 1176]
S3_ROW2 = [24, 120, 216, 312, 408, 504, 600, 840, 936, 1032, 1128]
S3_ROW4 = [120, 216, 312, 408, 504, 600, 696, 792, 1032, 1128]
S3_GAP1 = ["dir r", "to 505", "dir 0", "wait 192"]
S3_GAP3 = ["dir r", "to 710", "dir 0", "wait 66"]
S3_GAP4 = ["dir r", "to 900", "dir 0", "wait 72"]
S3_SOLUTION = S3_GAP1 + S3_GAP3 + S3_GAP4 + ["hop 20", "wait 10", "hop 20", "dir r", "clear 300"]

STAGE3 = {
    "spawn": v(72, S3_F), "kill_y": KILL_Y, "props": dict(ref_props(S3_F), open_sides=True),
    "solids": [r(0, S3_F, 1296, 288)],
    "nodes": [
        shells("Row1", S3_ROW1, speed=75.0, accel=117.0, max_speed=215.0, trigger_rect=r(121, 330, 24, 102), zone_dir=1),
        shells("Straggler", [432], speed=215.0, **follow("Row1", 1.45)),
        shells("Row2", S3_ROW2, speed=215.0, drift=v(144, 0), drift_at=0.9, drift_time=0.5, drift_shells=[5, 6],
               **follow("Row1", 2.5)),
        shells("Row3", S3_ROW2, speed=215.0, **follow("Row1", 4.5)),
        shells("Row4", S3_ROW4, speed=205.0, rocket=9, **follow("Row1", 6.3)),
        shells("Row4Left", [24], speed=205.0, rocket=0, rocket_dir=1, rocket_wait=0.9, **follow("Row1", 6.3)),
        ("exit", "Exit", {"position": v(1224, S3_F)}),
    ],
    "def": d(mechanic="shells", solution=S3_SOLUTION, par=20.0, deaths=(6, 14),
             goal="Stand in the gap. Then find out which gap is lying.",
             tags=["timing", "reading", "bait", "patience", "chase", "multi_trap"]),
    "name": "Mind the Gap",
    "map": [
        ("R1", "R22-3-1: the first row of bombs starts when Nib walks right; it has one gap", ["Row1"], "RETAINED"),
        ("R2", "R22-3-2: the left edge of the room is open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("R3", "R22-3-3: a bomb still in the air goes off on Nib, alone", ["Row1", "Row2", "Row3", "Row4"], "RETAINED"),
        ("R4", "R22-3-4: every bomb of a row goes off on the floor; only the 240 pt gap is safe", ["Row1", "Row2", "Row3", "Row4"],
         "RETAINED"),
        ("R5", "R22-3-5: row 2 shows a gap, then two bombs slide and the real gap is elsewhere", ["Row2"], "RETAINED"),
        ("R6", "R22-3-6: row 3 looks the same and does not slide", ["Row3"], "RETAINED"),
        ("R7", "R22-3-7: row 4 comes 0.25 s before row 3 has landed", ["Row4", "Row4Left"], "RETAINED"),
        ("R8", "R22-3-8: the last bomb of row 4 does not go off: it lies down, waits 0.5 s and flies along the floor", ["Row4"],
         "RETAINED"),
        ("A1", "A22-3-1: a straggler falls into the left half of the first gap before row 2 has shown its real one", ["Straggler"],
         "ADDED"),
        ("A2", "A22-3-2: the first bomb of row 4 is a rocket too: a second one comes from behind", ["Row4Left"], "ADDED"),
    ],
    "wrong": [
        ("walk out on the left", ["dir l", "wait 120"], []),
        ("stay in the first gap", ["dir r", "to 450", "dir 0", "wait 400"], ["Row1", "Straggler"]),
        ("trust the gap row 2 shows", ["dir r", "to 478", "dir 0", "wait 100", "dir r", "to 730", "dir 0", "wait 200"], ["Row2"]),
        ("expect row 3 to slide too", S3_GAP1 + ["wait 300"], ["Row3"]),
        ("stand still after row 4", S3_GAP1 + S3_GAP3 + S3_GAP4 + ["wait 300"], ["Row4"]),
        ("jump only the first rocket", S3_GAP1 + S3_GAP3 + S3_GAP4 + ["hop 20", "wait 300"], ["Row4", "Row4Left"]),
    ],
    "why": "The reference gives the first gap to rest in and one rocket; ours drops a straggler into that gap and sends a "
           "second rocket from behind right after the first.",
    "decisions": [
        "UNKNOWN: whether the rows run on one timer → one timer from row 1 (2.5 / 4.5 / 6.3 s), also after Nib's death",
        "UNKNOWN: whether the rocket can be stood on → no, it goes off on Nib from every side",
        "UNKNOWN: whether the right edge kills → yes, like the left",
        "The door is right of row 4's gap: nobody can reach it before the rocket has started",
    ],
}

# ---- 022·4 Left Is Right: rows on a clock while a button turns and slows the controls ----------------------------------
S4_F = 528.0
S4_FALL = 144.0
S4_ROWS = [
    [264, 360, 456, 552, 648, 888, 984, 1080, 1176],
    [120, 216, 312, 408, 648, 744, 840, 936, 1032, 1128, 1224],
    [120, 216, 312, 408, 504, 600, 840, 936, 1032, 1128, 1224],
    [72, 168, 264, 360, 456, 552, 648, 984, 1080, 1176],
]
S4_AT = [0.0, 2.33, 4.99, 7.65]                 # row starts (s) after row 1
S4_WAVE_AT = 9.65
S4_WAVE = [1176 - 96 * k for k in range(12)]
S4_SOLUTION = ["dir l", "to 960", "wait 14", "to 756", "dir 0", "wait 45", "to 580", "dir 0", "wait 20", "to 722", "dir 0", "wait 36",
               "to 852", "dir l", "to 826", "dir 0", "wait 80", "dir l", "to 556", "jump 20", "to 236", "jump 20", "clear 200"]


def button(name, x, **kw):
    """A floor button of the one switch size (24 × 12, look of 021·5; owner, 2026-12-23), half of it stays out when pressed. x = its middle."""
    p = {"solid": False, "crush": False, "nub": True, "nub_base": v(0, 1)}
    p.update(kw)
    return block(name, r(x - 12, S4_F - 12, 24, 12), **p)


STAGE4 = {
    "spawn": v(1200, S4_F), "kill_y": KILL_Y, "props": dict(ref_props(S4_F), open_sides=True),
    "solids": [r(0, S4_F, 432, 192), r(528, S4_F, 720, 192)],
    "nodes": [
        trap("Base", "control_rule", {"show_cue": False}),
        shells("Row1", S4_ROWS[0], speed=S4_FALL, trigger_rect=r(1150, 420, 36, 108), zone_dir=-1),
        shells("Row2", S4_ROWS[1], speed=S4_FALL, **follow("Row1", S4_AT[1])),
        shells("Row3", S4_ROWS[2], speed=S4_FALL, **follow("Row1", S4_AT[2])),
        shells("Row4", S4_ROWS[3], speed=S4_FALL, **follow("Row1", S4_AT[3])),
        shells("Wave", S4_WAVE, speed=S4_FALL, stagger=0.167, **follow("Row1", S4_WAVE_AT)),
        button("Button1", 937, trigger_rect=r(922, 420, 30, 108), hold_triggers=[],
               steps=[{"to": v(0, 6), "snap": True}, {"wait": 4.4, "to": v(0, 14), "time": 0.1, "hide": True}]),
        trap("Slow", "control_rule", dict({"apply_base": False, "show_cue": False, "fire_reverse": 2, "fire_run_speed": 90.0},
                                          **follow("Button1"))),
        button("Button2", 889, start_hidden=True, **follow("Row3", 2.45),
               hold_triggers=[r(858, 420, 30, 108)], hold_in_turn=True,
               steps=[{"to": v(0, 14), "snap": True}, {"to": v(0, 0), "time": 0.07},
                      {"hold": 0, "to": v(0, 14), "time": 0.07}, {"to": v(-84, 14), "snap": True},
                      {"to": v(-84, 0), "time": 0.07}]),
        trap("Fast", "control_rule", {"apply_base": False, "show_cue": False, "fire_reverse": 1, "fire_run_speed": 356.0,
                                      "trigger_rect": r(790, 420, 30, 108), "armed_by": Path("../Button2Out")}),
        block("Button2Out", r(796, 620, 12, 12), solid=False, crush=False, **follow("Button2", 0.0, "step_started", 5),
              steps=[{"to": v(0, 1), "time": 0.01}]),
        trap("Hole", "collapsing_floor", {"segment_rect": r(432, S4_F, 96, 192), "trigger_rect": r(600, 420, 24, 108),
                                          "zone_dir": -1, "shake_time": 0.0, "armed_by": Path("../Fast")}),
        block("Wall", r(144, S4_F, 48, 48), trigger_rect=r(270, 380, 36, 148), zone_dir=-1, armed_by=Path("../Fast"),
              start_hidden=True, steps=[{"to": v(0, -48), "time": 0.17}]),
        ("exit", "Exit", {"position": v(72, S4_F)}),
    ],
    "def": d(mechanic="control_rule", difficulty=6, solution=S4_SOLUTION, par=20.0, deaths=(6, 16),
             goal="One button turns your legs around while the bombs keep their clock; the other gives you one fast run.",
             tags=["controls", "reverse", "timing", "reading", "switch", "chase", "multi_trap", "drop"]),
    "name": "Left Is Right",
    "map": [
        ("R1", "R22-4-1: four rows of bombs with one gap each, on a clock started by Nib's first walk left",
         ["Row1", "Row2", "Row3", "Row4"], "RETAINED"),
        ("R2", "R22-4-2: a bomb goes off on the floor or on Nib", ["Row1", "Row2", "Row3", "Row4", "Wave"], "RETAINED"),
        ("R3", "R22-4-3: button 1 swaps Left and Right and slows Nib to 90; jumping over it does not help", ["Base", "Button1", "Slow"],
         "RETAINED"),
        ("R4", "R22-4-4: on the clock button 1 sinks and button 2 comes up in row 4's gap, behind Nib", ["Button1", "Button2"],
         "RETAINED"),
        ("R5", "R22-4-5: button 2 puts Left and Right back and makes Nib fast (356)", ["Button2", "Fast"], "RETAINED"),
        ("R6", "R22-4-6: a diagonal wave of twelve bombs without a gap sweeps left behind Nib: the door is the only way out",
         ["Wave"], "RETAINED"),
        ("R7", "R22-4-7: a block comes up before the door; a jump clears it", ["Wall"], "RETAINED"),
        ("R8", "R22-4-8: the right edge is open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A22-4-1: button 2 ducks as Nib reaches it and comes up 84 pt behind him, still in the gap: he has to turn back "
               "once more with his legs swapped", ["Button2", "Button2Out", "Fast"], "ADDED"),
        ("A2", "A22-4-2: on the fast run a piece of the floor drops: one jump at full speed", ["Hole"], "ADDED"),
    ],
    "wrong": [
        ("walk right off the floor", ["dir r", "wait 60"], []),
        ("keep Left held", ["press l", "wait 400"], ["Button1", "Slow"]),
        ("stand still after button 1", ["dir l", "to 930", "dir 0", "wait 400"], ["Row1", "Button1"]),
        ("stay in the first gap", ["dir l", "to 960", "wait 14", "to 756", "dir 0", "wait 300"], ["Row2"]),
        ("rest after the last row", S4_SOLUTION[:-6] + ["wait 400"], ["Wave"]),
        ("run on without a jump", S4_SOLUTION[:-4] + ["wait 300"], ["Fast", "Hole"]),
    ],
    "why": "The reference's second button waits for Nib and the last run needs one jump; ours ducks away once, and the "
           "floor opens on the fast run, with the same wave behind.",
    "decisions": [
        "UNKNOWN: row 1's trigger → walking left past x 1198 (the reference cannot tell a line from the first step)",
        "UNKNOWN: whether the block before the door follows place or clock → place",
        "Button look (owner, 2026-12-21: 'look at the switches of the earlier levels and do the same'): 32 × 12 (24 × 12 and without the mint cap since 2026-12-23, as the nub of 021·5) and half sunk when pressed, as in "
        "014–019; the reference's are 18 high. The zones that press it are unchanged",
        "UNKNOWN: whether button 1 can be pressed twice → no, it stays down until it sinks away",
        "UNKNOWN: whether button 2 can be missed → no, its zone is taller than a jump, as button 1's",
    ],
}

# ---- 022·5 Under the Plank: five corridors, one homing bomb in each, the ceiling's remnant is the shelter ---------------
S5_L, S5_R = 192, 1104
S5_RANGE = v(214, 1082)


def slab(y, x0=None, x1=None):
    return r(S5_L if x0 is None else x0, y, (S5_R if x1 is None else x1) - (S5_L if x0 is None else x0), 48)


def retract(name, rect, c, w, t, trig, after=(), **kw):
    """A ceiling slab whose two ends run in to a plank of width w centred on c in t s, then `after` steps."""
    cx = rect[0] + rect[2] / 2.0
    p = {"behind_terrain": False, "crush": False, "steps": [dict({"to": v(c - cx, 0), "time": t, "size": v(w, 48)}, **({"hide": True} if w <= 2 else {}))] + list(after)}
    p.update(trig)
    p.update(kw)
    return block(name, rect, **p)


def plank(name, x, y, w, src, at, grow, gone, hold):
    """A plank that grows from a point (x) to width w, stays, and shrinks away again."""
    return block(name, r(x[0], y, 2, 48), behind_terrain=False, crush=False, start_hidden=True, **follow(src, at),
                 steps=[{"to": v(x[1] - x[0] - 1, 0), "time": grow, "size": v(w, 48)},
                        {"wait": hold, "to": v(x[1] - x[0] - 1, 0), "time": gone, "size": v(2, 48), "hide": True}])


def hole(name, x, y, side, src, at):
    """A 48 pt piece of the slab at the wall that slides into it: the way down."""
    return block(name, r(x, y, 48, 48), crush=False, **follow(src, at), steps=[{"to": v(side * 48, 0), "time": 0.2, "hide": True}])


def homing(name, speed, src, at):
    return shells(name, [648], home_x=True, home_range=S5_RANGE, speed=speed, **follow(src, at))


S5_SOLUTION = [
    "dir r", "to 660", "dir l", "to 648", "dir 0", "wait 170", "dir l", "to 218", "wait 20", "grounded",
    "dir r", "to 696", "dir 0", "wait 200", "to 1082", "wait 20", "grounded",
    "dir l", "to 640", "dir r", "to 670", "dir 0", "wait 42", "to 506", "dir 0", "wait 100", "dir l", "to 218", "wait 20", "grounded",
    "dir r", "to 700", "dir l", "to 506", "dir 0", "wait 190", "dir r", "to 1000", "dir 0", "wait 20", "to 1082", "wait 20", "grounded",
    "dir l", "to 700", "dir r", "to 793", "dir 0", "wait 190", "dir l", "clear 400"]

STAGE5 = {
    "spawn": v(650, 144), "kill_y": KILL_Y, "props": ref_props(528.0),
    "solids": [r(0, 0, 96, 720), r(96, 0, 96, 480), r(1104, 0, 192, 720), r(96, 528, 1008, 192)],
    "nodes": [
        trap("FirstMove", "first_input", {}),
        retract("SlabA", slab(48), 648, 142, 1.04, follow("FirstMove"),
                after=[{"wait": 1.96, "to": v(0, 0), "time": 0.3, "size": v(2, 48), "hide": True}]),
        homing("Bomb1", 107.0, "FirstMove", 1.34),
        hole("HoleB", 192, 144, -1, "FirstMove", 3.0),
        retract("SlabB", slab(144, x0=240), 696, 142, 1.04, {"trigger_rect": r(530, 192, 24, 48), "zone_dir": 1},
                after=[{"wait": 0.96, "to": v(24, 0), "time": 0.25, "size": v(72, 48)},
                       {"wait": 1.75, "to": v(24, 0), "time": 0.3, "size": v(2, 48), "hide": True}]),
        homing("Bomb2", 126.0, "SlabB", 1.15),
        hole("HoleC", 1056, 240, 1, "SlabB", 4.0),
        retract("SlabC", slab(240, x1=1056), 600, 142, 1.04, {"trigger_rect": r(746, 288, 24, 48), "zone_dir": -1},
                after=[{"wait": 0.96, "to": v(-118, 0), "speed": 148.0},
                       {"wait": 1.9, "to": v(-118, 0), "time": 0.3, "size": v(2, 48), "hide": True}]),
        homing("Bomb3", 144.0, "SlabC", 1.01),
        homing("Bomb3b", 144.0, "SlabC", 1.95),
        hole("HoleD", 192, 336, -1, "SlabC", 4.0),
        retract("SlabD", slab(336, x0=240), 696, 2, 2.0, {"trigger_rect": r(529, 384, 24, 48), "zone_dir": 1}),
        homing("Bomb4", 162.0, "SlabD", 0.90),
        plank("PlankD", (504, 506), 336, 142, "SlabD", 2.2, 0.5, 0.3, 2.3),
        hole("HoleE", 1056, 432, 1, "SlabD", 5.0),
        shells("HoleBomb", [1080], speed=300.0, **follow("SlabD", 4.35)),
        retract("SlabE", slab(432, x1=1056), 600, 2, 2.0, {"trigger_rect": r(984, 480, 24, 48), "zone_dir": -1}),
        homing("Bomb5", 206.0, "SlabE", 0.71),
        plank("Decoy", (407, 408), 432, 46, "SlabE", 2.13, 0.22, 0.12, 0.03),
        plank("PlankE", (793, 792), 432, 192, "SlabE", 2.73, 0.27, 0.25, 2.5),
        block("LeftWall", r(96, 480, 96, 48), crush=False, **follow("SlabE", 2.5), steps=[{"to": v(-96, 0), "time": 0.6, "hide": True}]),
        trap("Door", "moving_exit", dict({"anchors": [v(264, 528), v(168, 528)], "triggers": [], "hop_linear": True, "hop_time": 0.6},
                                         **follow("SlabE", 2.5))),
    ],
    "def": d(mechanic="shells", difficulty=6, solution=S5_SOLUTION, par=36.0, deaths=(6, 18),
             goal="The bomb follows you everywhere: go to the one plank that is left, not away from it.",
             tags=["chase", "timing", "reading", "low_ceiling", "patience", "memory", "multi_trap"]),
    "name": "Under the Plank",
    "map": [
        ("R1", "R22-5-1: the ceiling of each corridor runs in from both ends and leaves one plank: the shelter",
         ["FirstMove", "SlabA", "SlabB", "SlabC", "SlabD", "SlabE"], "RETAINED"),
        ("R2", "R22-5-2: one bomb per corridor falls at a constant speed (107 … 206) and copies Nib's x all the way",
         ["Bomb1", "Bomb2", "Bomb3", "Bomb4", "Bomb5"], "RETAINED"),
        ("R3", "R22-5-3: it goes off on the plank or on Nib; beside the plank's end the blast reaches him",
         ["Bomb1", "Bomb2", "Bomb3", "Bomb4", "Bomb5"], "RETAINED"),
        ("R4", "R22-5-4: corridor 2's plank shrinks to 72 just before its bomb arrives", ["SlabB"], "RETAINED"),
        ("R5", "R22-5-5: corridor 3's plank slides 94 left: follow it", ["SlabC"], "RETAINED"),
        ("R6", "R22-5-6: corridor 4's plank closes to nothing and a new one grows 190 to the left; corridor 5 shows a decoy first",
         ["SlabD", "PlankD", "SlabE", "Decoy", "PlankE"], "RETAINED"),
        ("R7", "R22-5-7: the hole down opens at the far end on the corridor's clock", ["HoleB", "HoleC", "HoleD", "HoleE"],
         "RETAINED"),
        ("R8", "R22-5-8: in corridor 5 the left wall gives way and the door slides 96 on", ["LeftWall", "Door"], "RETAINED"),
        ("R9", "R22-5-9: the last plank vanishes in the end", ["PlankE"], "RETAINED"),
        ("A1", "A22-5-1: in corridor 3 a second homing bomb comes 0.94 s behind the first: do not leave the plank after one blast",
         ["Bomb3b"], "ADDED"),
        ("A2", "A22-5-2: a plain bomb drops through corridor 4's hole just after it has opened: the first one through meets it",
         ["HoleBomb"], "ADDED"),
    ],
    "wrong": [
        ("run away from the bomb", ["dir r", "wait 300"], ["Bomb1"]),
        ("stand beside the plank", ["dir r", "to 740", "dir 0", "wait 300"], ["Bomb1"]),
        ("stay under corridor 3's old place", S5_SOLUTION[:17] + ["dir l", "to 640", "dir 0", "wait 300"], ["SlabC", "Bomb3"]),
        ("leave the plank after the first blast", S5_SOLUTION[:24] + ["wait 50", "dir l", "wait 100"], ["Bomb3", "Bomb3b"]),
        ("take the hole as soon as it opens", S5_SOLUTION[:35] + ["wait 100", "dir r", "to 1082", "wait 120"], ["HoleBomb"]),
        ("trust the decoy", S5_SOLUTION[:43] + ["dir l", "to 408", "dir 0", "wait 300"], ["SlabE", "Bomb5"]),
    ],
    "why": "All five shelters keep the reference's timing (owner 2026-12-20: not eased); ours sends a second bomb into the "
           "corridor with the sliding plank and one down the last hole.",
    "decisions": [
        "Owner 2026-12-20: the ≈ 0.3 s margin of the last corridor and the restart from corridor 1 stay",
        "UNKNOWN: what a homing bomb does on the floor → it goes off there like every other bomb",
        "UNKNOWN: whether a plank's moving end can push Nib → no: it hangs above him and never crushes",
        "UNKNOWN: whether the decoy stops the bomb → it would, but it is gone before the bomb is there",
        "UNKNOWN: whether the door can be entered while it slides → no, as every moving door",
        "A plank shields: a solid between the bomb and Nib stops the blast",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
