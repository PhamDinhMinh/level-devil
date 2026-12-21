# Level 025 · Updown (D5–D6). Phase 4.5 Batch 05 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch05_l25_measured.md (authoritative). World x = reference screen x − 152, y 1:1, snapped to our 48 pt
# grid (the reference's own rows are 46–49 px apart). Movement: P-S2, no level rule.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Updown",
    "reference": "reference L25",
    "goal": "Up one side, down the other. Some of the steps are only drawn.",
    "tags": ["vertical", "disguise", "platform", "reading"],
    "world": 2,
}

KILL_Y = 780.0


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


def block(name, rect, **kw):
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


def follow(src, delay=0.0, signal=None, count=1):
    p = {"fire_with": Path("../" + src), "chain_delay": float(delay)}
    if signal:
        p["fire_signal"] = Sn(signal)
        p["fire_count"] = count
    return p


def line(name, x, y, w):
    return ("oneway", name, {"rect": r(x, y, w, 12)})


def step(name, x, y, w, **kw):
    """A dashed platform that looks like every other one and can act (or is not there at all: fake)."""
    return trap(name, "hidden_platform", dict({"platform_rect": r(x, y, w, 12), "one_way": True, "reveal": 2, "line_look": True}, **kw))


def slides(dx, dy, speed, **kw):
    """The line runs away at a constant speed; it does not take Nib along."""
    return dict({"action": 2, "carry": False, "linear": True, "move_offset": v(dx, dy),
                 "move_time": round((abs(dx) + abs(dy)) / float(speed), 3)}, **kw)


def gives_way(x, y, w, after):
    """The line is gone `after` s after the first landing on it."""
    return {"action": 1, "blink_count": 0, "wobble_time": float(after), "trigger_rect": r(x, y - 36, w, 36), "zone_require": "grounded"}


def teeth(name, x, y, n, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, y - 12), "count": n, "up_time": -1.0, "pop_time": 0.07}, **kw))


def signal_box(name, **kw):
    """An invisible helper: its trigger marks one moment for others to follow."""
    return block(name, r(24, 690, 12, 12), solid=False, crush=False, start_hidden=True, steps=[{"to": v(0, 1), "snap": True}], **kw)


def up(x=None):
    """One jump onto the next row, steering to x."""
    return ["jump 2"] + (["to %g" % x, "dir 0"] if x is not None else []) + ["grounded"]


def d(**kw):
    return dict({"difficulty": 5, "naive_dies": True}, **kw)


# ---- 025·1 Mirror Image: up the right ladder, over a beam that opens, down the left one ----------------------------------
S1_F, S1_T = 480.0, 96.0
S1_CLIMB = ["to 1110", "dir 0", "wait 6"] + up(1062) + up(988) + up(1030) + up(988) + up(1030) + up(988) + up(1030) + up(988)
S1_BEAM = ["to 706", "dir 0", "wait 20", "to 676", "jump 2", "to 580", "dir 0", "grounded"]
S1_BEAM2 = ["to 514", "dir 0", "wait 20", "to 484", "jump 2", "to 390", "dir 0", "grounded"]
S1_DOWN = ["dir l", "to 262", "dir 0", "grounded", "to 302", "dir 0", "grounded", "to 274", "dir 0", "grounded", "to 302", "dir 0",
           "grounded", "to 274", "dir 0", "grounded"]
S1_SOLUTION = S1_CLIMB + S1_BEAM + S1_BEAM2 + S1_DOWN + ["to 302", "wait 2", "to 240", "to 120", "clear 200"]
S1_RIGHT = [(1008, 144), (912, 192), (1008, 240), (912, 288), (1008, 336), (912, 384), (1008, 432)]
S1_LEFT = [(192, 144), (288, 192), (192, 240), (192, 336)]

STAGE1 = {
    "spawn": v(1176, S1_F), "kill_y": KILL_Y, "props": dict(ref_props(S1_F), open_sides=True),
    "solids": [r(0, S1_T, 192, 288), r(1104, S1_T, 192, 288), r(1008, S1_F, 288, 240), r(0, S1_F, 272, 240),
               r(336, S1_T, 96, 48), r(480, S1_T, 144, 48), r(672, S1_T, 288, 48)],
    "nodes": [line("Right%d" % (i + 1), x, y, 96) for i, (x, y) in enumerate(S1_RIGHT)] + [line("RightTop", 960, S1_T, 48)]
        + [line("Left%d" % (i + 1), x, y, 96) for i, (x, y) in enumerate(S1_LEFT)] + [line("LeftTop", 288, S1_T, 48)] + [
        step("LastInner", 288, 288, 96, **gives_way(288, 288, 96, 0.5)),
        step("Fake", 288, 384, 96, fake=True),
        block("Gap", r(624, S1_T, 48, 48), crush=False, trigger_rect=r(600, 40, 96, 56), zone_dir=-1, steps=[{"to": v(-48, 0), "speed": 300.0}]),
        block("Gap2", r(432, S1_T, 48, 48), crush=False, trigger_rect=r(408, 40, 96, 56), zone_dir=-1, steps=[{"to": v(-48, 0), "speed": 300.0}]),
        teeth("BlockR", 1104, S1_T, 8, pop_time=0.05, trigger_rect=r(1225, 40, 71, 56)),
        teeth("BlockL", 0, S1_T, 6, pop_time=0.05, **follow("BlockR")),
        trap("Face", "hidden_spikes", {"spikes_pos": v(192, S1_T), "count": 12, "wall_dir": 1, "reach": 17.0, "up_time": -1.0, "pop_time": 0.1,
                                       "trigger_rect": r(192, 102, 84, 30)}),
        ("exit", "Exit", {"position": v(120, S1_F)}),
    ],
    "def": d(mechanic="hidden_platform", solution=S1_SOLUTION, par=22.0, deaths=(4, 12),
             goal="The left side is the mirror of the right side. Nearly.",
             tags=["platform", "memory", "disguise", "momentum"]),
    "name": "Mirror Image",
    "map": [
        ("R1", "R25-1-1: the right edge beside the spawn is open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("R2", "R25-1-2: teeth cover the tops of both side blocks as soon as he walks out on the right one", ["BlockR", "BlockL"], "RETAINED"),
        ("R3", "R25-1-3: the beam opens one cell, from right to left, just before he gets there", ["Gap"], "RETAINED"),
        ("R4", "R25-1-4: teeth grow out of the whole inner face of the left block as he drops off the top", ["Face"], "RETAINED"),
        ("R5", "R25-1-5: the last inner step on the left is only drawn; its mirror image on the right is real", ["Fake"], "RETAINED"),
        ("R6", "R25-1-6: the pit kills", ["@terrain"], "RETAINED"),
        ("A1", "A25-1-1: the beam opens a second time, right after the landing", ["Gap2"], "ADDED"),
        ("A2", "A25-1-2: the last real inner step on the left gives way half a second after he lands", ["LastInner"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 200"], []),
        ("walk out on the right", ["dir r", "wait 60"], []),
        ("go right at the top", S1_CLIMB + ["to 1000", "jump 2", "dir r", "wait 90"], ["BlockR"]),
        ("run over the beam", S1_CLIMB + ["dir l", "wait 200"], ["Gap"]),
        ("run on after the first gap", S1_CLIMB + S1_BEAM[:-2] + ["dir l", "wait 200"], ["Gap2"]),
        ("hold on to the face", S1_CLIMB + S1_BEAM + S1_BEAM2 + ["dir l", "wait 100"], ["Face"]),
        ("trust the last step", S1_CLIMB + S1_BEAM + S1_BEAM2 + S1_DOWN + ["to 330", "dir 0", "wait 100"], []),
        ("rest on the last inner step", S1_CLIMB + S1_BEAM + S1_BEAM2 + S1_DOWN[:-3] + ["wait 120"], ["LastInner"]),
    ],
    "why": "In the reference every step but the fake one waits for ever; ours opens the beam twice and has one real step that does not wait.",
    "decisions": [
        "UNKNOWN: whether the teeth on the left face kill → they do, like all others",
        "UNKNOWN: whether the left block's top has its own trigger → no, it follows the right one; beyond it is the open edge",
        "UNKNOWN: whether the beam opens for a Nib in the air → yes, anywhere up to one jump above it, when he moves left",
        "UNKNOWN: the left edge → open and deadly like the right one",
        "The left floor ends at x 272 (reference 271): the landing after the fake step keeps its tight margin",
    ],
}

# ---- 025·2 Four Towers: a bluff, a spike that waits under the next shaft, and an arrow up the last ladder ----------------
S2_F, S2_T, S2_C = 576.0, 144.0, 532.0
S2_LADDERS = [96, 384, 672, 960]
S2_ROWS = [144, 192, 240, 288, 336, 384, 432, 480, 528]
S2_NINE = up() * 9
S2_ONE = S2_NINE + ["dir r", "to 252", "wait 20", "grounded", "to 402", "dir 0", "wait 12"]
S2_TWO = S2_NINE + ["to 506", "dir 0", "wait 20"]
S2_BAIT = ["jump 2", "to 540", "to 506", "dir 0", "grounded", "wait 40"]
S2_JUMP = ["to 520", "jump 2", "to 612", "dir 0", "grounded"]
S2_THREE = ["dir r", "to 838", "dir 0", "grounded", "to 978", "dir 0"]
S2_ALL = S2_ONE + S2_TWO + S2_BAIT + S2_JUMP + S2_THREE
S2_SOLUTION = S2_ALL + S2_NINE + ["dir r", "to 1176", "clear 200"]


def rungs():
    out = []
    for k, x in enumerate(S2_LADDERS):
        for i, y in enumerate(S2_ROWS):
            if (k, y) != (3, 336):                            # A1: this one can give way
                out.append(line("L%d_%d" % (k + 1, i + 1), x, y, 48))
    return out


STAGE2 = {
    "spawn": v(120, S2_F), "kill_y": KILL_Y, "props": ref_props(S2_F),
    "solids": [r(0, 0, 96, S2_C), r(0, S2_C, 48, 188), r(48, S2_F, 1248, 144), r(1152, 0, 144, 480), r(1248, 480, 48, 96)]
        + [r(x, S2_T, 96, S2_C - S2_T) for x in (144, 288, 432, 576, 720, 864, 1008)],
    "nodes": rungs() + [
        step("Rung", 960, 336, 48, **gives_way(960, 336, 48, 0.35)),
        teeth("Teeth2", 288, S2_T, 4, trigger_rect=r(258, 60, 30, 516), trigger_delay=0.15),
        teeth("Teeth3", 576, S2_T, 4, trigger_rect=r(515, 60, 13, 84), retract_with=Path("../Edge"), retract_time=0.06),
        signal_box("Edge", trigger_rect=r(542, 40, 34, 300)),
        teeth("Teeth4", 864, S2_T, 4, trigger_rect=r(846, 60, 18, 130)),
        block("Lid", r(1104, S2_F, 48, 24), trigger_rect=r(915, 540, 90, 36),
              steps=[{"to": v(0, -20), "time": 0.12}, {"wait": 0.88, "to": v(-96, -20), "speed": 78.0}]),
        trap("Runner", "spike_runner", {
            "start": v(168, S2_F - 6), "trigger_rect": r(258, 60, 30, 516),
            "hold_triggers": [r(542, 40, 34, 300), r(915, 540, 90, 36)],
            "steps": [{"to": v(457, S2_F - 6), "speed": 300.0},
                      {"hold": 0, "wait": 0.18, "to": v(552, S2_F - 6), "speed": 300.0},
                      {"hold": 1, "wait": 0.05, "to": v(535, 552), "time": 0.5, "angle": 90.0},
                      {"wait": 0.53, "to": v(966, 552), "speed": 215.0},
                      {"wait": 0.55, "to": v(984, S2_F - 6), "time": 0.45, "angle": 0.0},
                      {"wait": 0.09, "to": v(984, S2_T - 6), "speed": 390.0}]}),
        teeth("Teeth", 816, S2_F, 2, trigger_rect=r(816, 540, 48, 36), zone_require="grounded", trigger_delay=0.3),
        ("exit", "Exit", {"position": v(1176, S2_F)}),
    ],
    "def": d(mechanic="spike_runner", difficulty=6, solution=S2_SOLUTION, par=34.0, deaths=(5, 16),
             goal="Something small travels along below you. It is in no hurry yet.",
             tags=["chase", "bait", "vertical", "keep_moving"]),
    "name": "Four Towers",
    "map": [
        ("R1", "R25-2-1: the corridor is too low to jump in", ["@terrain"], "RETAINED"),
        ("R2", "R25-2-2: four ladders of nine one-way rungs", ["Rung"] + ["L%d_%d" % (k + 1, i + 1) for k in range(4) for i in range(9) if (k, i) != (3, 4)],
         "RETAINED"),
        ("R3", "R25-2-3: the top of the second tower grows teeth as he steps into the first shaft, and the floor spike runs ahead of him",
         ["Teeth2", "Runner"], "RETAINED"),
        ("R4", "R25-2-4: teeth on the third tower as he comes near: a bluff", ["Teeth3"], "RETAINED"),
        ("R5", "R25-2-5: they sink when he leaves the edge, and the floor spike moves right under that shaft", ["Teeth3", "Edge", "Runner"], "RETAINED"),
        ("R6", "R25-2-6: the fourth tower grows teeth as he steps into the third shaft", ["Teeth4"], "RETAINED"),
        ("R7", "R25-2-7: a block closes the corridor to the door", ["Lid"], "RETAINED"),
        ("R8", "R25-2-8: the floor spike turns into an arrow and flies along the corridor", ["Runner"], "RETAINED"),
        ("R9", "R25-2-9: then it shoots up the last ladder", ["Runner"], "RETAINED"),
        ("A1", "A25-2-1: teeth come up at the bottom of the third shaft a moment after the landing: no stop there", ["Teeth"], "ADDED"),
        ("A2", "A25-2-2: the fifth rung of the last ladder holds for a third of a second: a missed jump there costs the climb", ["Rung"], "ADDED"),
    ],
    "wrong": [
        ("walk right", ["dir r", "wait 60"], []),
        ("jump to the second tower", S2_NINE + ["to 230", "jump 2", "dir r", "wait 60"], ["Teeth2"]),
        ("drop down the second shaft", S2_ONE + S2_TWO + ["dir r", "to 548", "dir 0", "wait 100"], ["Runner"]),
        ("jump to the fourth tower", S2_ONE + S2_TWO + S2_BAIT + S2_JUMP + ["to 808", "jump 2", "dir r", "wait 60"], ["Teeth4"]),
        ("rest at the bottom of the third shaft", S2_ONE + S2_TWO + S2_BAIT + S2_JUMP + ["dir r", "to 838", "dir 0", "wait 120"], ["Teeth"]),
        ("try the corridor first", S2_ALL + ["to 1060", "wait 60", "to 984", "dir 0"] + S2_NINE + ["wait 100"], ["Runner"]),
        ("rest on the ladder", S2_ALL + up() * 4 + ["wait 200"], ["Runner"]),
    ],
    "why": "The reference leaves about a second on the last ladder and all the time in the world before it; ours starts the race the moment he "
           "lands and has one rung that does not wait.",
    "decisions": [
        "The corridor is 44 pt high (reference 48 for a 40 px Nib): our Nib is 36, so the jump there stays as useless as in the reference",
        "UNKNOWN: whether the triggers also fire in the corridor → the first one (both ways are inside the shaft), not the others",
        "UNKNOWN: whether the tower teeth and the flying arrow kill → they do",
        "UNKNOWN: what the closing block does to a Nib beside it → it pushes him back to the ladder",
        "UNKNOWN: the exact zone of the fourth tower's teeth → stepping off the edge up there, not in the shaft below",
    ],
}

# ---- 025·3 The Pit Below: a pit that is always under Nib, and dashes that lie --------------------------------------------
S3_L, S3_F = 384.0, 480.0
S3_START = ["to 92", "jump 2", "to 206", "dir 0", "grounded"] + up(212)
S3_CLIMB = up(212) + up(212) + up(214) + ["to 262", "dir 0", "wait 8"]
S3_P1 = ["jump 2", "to 314", "dir 0", "grounded", "to 368", "dir 0", "wait 20"]
S3_BAIT = ["jump 2", "to 396", "to 366", "dir 0", "grounded", "wait 45"]
S3_M = ["to 384", "jump 2", "to 556", "dir 0", "grounded", "to 590", "dir 0"] + up(600) + ["wait 4"] + up(650)
S3_P3 = ["to 706", "dir 0", "wait 10", "to 716", "jump 2", "to 800", "dir 0", "grounded", "wait 30"]
S3_ALL = S3_START + S3_CLIMB + S3_P1 + S3_BAIT + S3_M + S3_P3
S3_SOLUTION = S3_ALL + ["dir r", "to 940", "grounded", "to 1000", "jump 2", "dir r", "to 1224", "clear 200"]

STAGE3 = {
    "spawn": v(72, S3_L), "kill_y": KILL_Y, "props": dict(ref_props(S3_L), open_sides=True),
    "solids": [r(0, S3_L, 96, 48), r(0, 432, 48, 288), r(1200, S3_L, 96, 48), r(1248, 432, 48, 288)],
    "nodes": [
        trap("Pit", "shifting_gap", {"strip_rect": r(48, S3_F, 1200, 240), "gap_width": 48.0, "gap_from": 48.0, "gap_to": 48.0, "follow": True}),
        step("False0", 96, S3_L, 48, fake=True), line("P0", 144, S3_L, 96),
        line("L1", 192, 336, 96), line("L2", 192, 288, 96), line("L3", 144, 240, 96), line("L4", 192, 192, 96),
        step("False1", 240, 144, 48, fake=True), line("P1", 288, 144, 96),
        step("P2", 432, 144, 96, trigger_rect=r(405, 60, 60, 110), **slides(192, 0, 300)),
        step("FalseM", 480, 240, 48, fake=True), line("M1", 528, 240, 96), line("M2", 576, 192, 48),
        line("P3a", 768, 144, 48), step("Drop", 816, 144, 48, trigger_rect=r(854, 60, 60, 84), zone_dir=1, **slides(0, 640, 910)), line("P3c", 864, 144, 48),
        step("R1", 912, 192, 96, **gives_way(912, 192, 96, 0.6)),
        step("Helper", 1200, S3_L, 48, behind=True, trigger_rect=r(1122, 170, 60, 220), zone_require="airborne", **slides(-48, 0, 300)),
        ("exit", "Exit", {"position": v(1224, S3_L)}),
    ],
    "def": d(mechanic="hidden_platform", difficulty=6, solution=S3_SOLUTION, par=26.0, deaths=(8, 22),
             goal="The floor has only one hole. Guess where.",
             tags=["disguise", "precision_jump", "bait", "commit_late"]),
    "name": "The Pit Below",
    "map": [
        ("R1", "R25-3-1: the lower floor has one pit, and it is always exactly under Nib", ["Pit"], "RETAINED"),
        ("R2", "R25-3-2: the first tile of the first platform is only drawn", ["False0"], "RETAINED"),
        ("R3", "R25-3-3: so is the first tile at the top of the climb", ["False1"], "RETAINED"),
        ("R4", "R25-3-4: the next platform slides away as soon as he jumps for it", ["P2"], "RETAINED"),
        ("R5", "R25-3-5: the middle tile drops when he walks over it", ["Drop"], "RETAINED"),
        ("R6", "R25-3-6: a step slides out of the door's ledge to catch him: it helps", ["Helper"], "RETAINED"),
        ("R7", "R25-3-7: the left edge is open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A25-3-1: the first tile of the platform that catches him is only drawn too", ["FalseM"], "ADDED"),
        ("A2", "A25-3-2: the last platform before the door gives way after 0.6 s: the jump to a door that looks too far has to come at once", ["R1"],
         "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 120"], []),
        ("jump out on the left", ["dir l", "jump 2", "wait 60"], []),
        ("jump to the running platform", S3_START + S3_CLIMB + S3_P1 + ["to 384", "jump 2", "dir r", "to 470", "dir 0", "wait 120"], ["P2"]),
        ("fall straight after it left", S3_START + S3_CLIMB + S3_P1 + S3_BAIT + ["dir r", "to 480", "dir 0", "wait 120"], []),
        ("stop on the last tile but one", S3_ALL + ["to 838", "dir 0", "wait 120"], ["Drop"]),
        ("wait for the door to come nearer", S3_ALL + ["dir r", "to 940", "dir 0", "wait 200"], ["R1"]),
    ],
    "why": "The reference's catcher is honest and its last platform waits for ever; ours has a third false tile and no time before the last jump.",
    "decisions": [
        "UNKNOWN: the middle tile of the first platform (nobody came down on it) → solid",
        "UNKNOWN: whether the dropping tile falls for a place or for his touch → for the place, also in the air",
        "UNKNOWN: whether the running platform reacts to a Nib far below → no, only at its own height",
        "The pit is exact and has no speed limit in the reference (up to 242 px/s); ours is the same at any speed",
        "ShiftingGap.follow is the only pit that follows Nib: it is this room's floor, seen from the first frame",
    ],
}

# ---- 025·4 The Door Comes to You: two spiked walls, a door that runs to the middle, a floor that splits ------------------
S4_T, S4_F = 144.0, 528.0
S4_ROWS = [144, 192, 240, 288, 336, 384, 432, 480]
S4_LEFT = ["to 100", "jump 2", "to 190", "dir 0", "grounded"] + up() * 7
S4_OVER = ["to 230", "jump 2", "dir r", "to 600", "wait 42", "dir 0", "grounded", "to 690", "dir 0", "wait 200"]
S4_RIGHT = ["to 716", "jump 2", "to 800", "dir 0", "grounded"] + up() * 7 + ["to 852", "jump 2", "to 930", "dir 0", "grounded"]
S4_ALL = S4_LEFT + S4_OVER + S4_RIGHT
S4_BACK = ["dir r", "to 1140", "dir 0", "wait 30", "to 1072", "jump 2", "to 1042", "dir 0", "grounded", "to 1006", "jump 2"]
S4_SOLUTION = S4_ALL + S4_BACK + ["to 846", "dir 0", "grounded", "dir l", "to 750", "wait 10", "to 706", "dir 0", "wait 12", "dir l", "clear 200"]


def rows(side, x):
    return [line("%s%d" % (side, i + 1), x, y, 96) for i, y in enumerate(S4_ROWS)]


def spiked_wall(name, x, **kw):
    """Full height, solid, teeth 12 pt out of both faces; the room's top and bottom hide its other teeth."""
    return block(name, r(x, -48, 624, 816), behind_terrain=False, crush=False, spiked=True, spiked_sides=True, **kw)


STAGE4 = {
    "spawn": v(72, S4_F), "kill_y": KILL_Y, "props": dict(ref_props(S4_F), open_sides=True),
    "solids": [r(48, S4_F, 48, 48), r(288, S4_T, 288, 48), r(624, 0, 48, 438), r(576, S4_F, 96, 48), r(912, S4_T, 288, 48)],
    "nodes": rows("Left", 144) + rows("Right", 768) + [
        spiked_wall("WallL", -636, trigger_rect=r(120, 150, 120, 100), steps=[{"to": v(588, 0), "speed": 90.0, "transient": True}]),
        spiked_wall("WallR", 1308, steps=[{"to": v(-672, 0), "speed": 120.0, "transient": True}], **follow("Step", 0.51)),
        trap("Exit", "moving_exit", {"anchors": [v(1224, S4_F), v(648, S4_F)], "triggers": [r(1150, 60, 50, 84)], "hop_time": 2.4,
                                     "hop_linear": True, "pedestal": v(48, 48), "door_enter_airborne": True}),
        block("Step", r(1008, S4_T, 48, 48), armed_by=Path("../Exit"), trigger_rect=r(1056, 40, 52, 104), zone_dir=-1,
              steps=[{"to": v(0, -46), "speed": 290.0}]),
        block("Split", r(672, S4_F, 48, 48), crush=False, armed_by=Path("../Exit"), trigger_rect=r(684, 325, 72, 60), zone_require="airborne",
              steps=[{"to": v(48, 0), "speed": 295.0}]),
        teeth("Shaft", 576, S4_F, 2, trigger_rect=r(576, 300, 48, 40)),
        teeth("BeamEnd", 912, S4_T, 2, armed_by=Path("../Step"), trigger_rect=r(912, 40, 76, 104), zone_dir=-1),
    ],
    "def": d(mechanic="moving_exit", difficulty=6, solution=S4_SOLUTION, par=34.0, deaths=(5, 16),
             goal="You came a long way for that door. So did the door.",
             tags=["chase", "direction_reversal", "vertical", "commit_late"]),
    "name": "The Door Comes to You",
    "map": [
        ("R1", "R25-4-1: a spiked wall comes in from the left at 90 pt/s and stops at the shaft", ["WallL"], "RETAINED"),
        ("R2", "R25-4-2: the door and its block run to the middle as he comes near", ["Exit"], "RETAINED"),
        ("R3", "R25-4-3: a step rises out of the beam when he turns back", ["Step"], "RETAINED"),
        ("R4", "R25-4-4: half a second later a faster wall comes in from the right", ["WallR"], "RETAINED"),
        ("R5", "R25-4-5: the floor beside the door splits while he falls towards it", ["Split"], "RETAINED"),
        ("R6", "R25-4-6: the dashed rows are one-way and never move", ["Left%d" % (i + 1) for i in range(8)] + ["Right%d" % (i + 1) for i in range(8)],
         "RETAINED"),
        ("A1", "A25-4-1: teeth come up under the first shaft as he falls: only a fall along the column is safe, the same move the end asks for", ["Shaft"],
         "ADDED"),
        ("A2", "A25-4-2: on the way back the near end of the beam grows teeth: the run has to end in a jump", ["BeamEnd"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 90"], []),
        ("wait on the first ladder", S4_LEFT + ["wait 300"], ["WallL"]),
        ("fall straight down the shaft", S4_LEFT + ["to 230", "jump 2", "dir r", "to 590", "dir 0", "wait 100"], ["Shaft"]),
        ("wait at the end of the beam", S4_ALL + ["dir r", "to 1140", "dir 0", "wait 30", "to 1072", "dir 0", "wait 300"], ["WallR"]),
        ("run back over the beam", S4_ALL + S4_BACK[:-2] + ["dir l", "wait 60"], ["BeamEnd"]),
        ("fall straight beside the column", S4_ALL + S4_BACK + ["to 846", "dir 0", "grounded", "dir l", "to 750", "wait 10", "to 706", "dir 0", "wait 120"],
         ["Split"]),
    ],
    "why": "The owner cleared the reference on the second try; ours also punishes the first fall and the way back, with the same two moves the end needs.",
    "decisions": [
        "Every trigger of this stage was seen once in the reference; ours are the readings that fit that run",
        "UNKNOWN: whether the walls kill → they do",
        "UNKNOWN: where the right wall stops → it goes on until it covers the door: the way back has a limit, as measured about 5 s",
        "UNKNOWN: whether the running door can be entered → not while it runs",
        "UNKNOWN: whether the split needs the door → it needs the door to have left, so an early fall there stays harmless",
    ],
}

# ---- 025·5 No Floor: a ring of platforms around a block; two are not there, one leaves, a bridge comes and goes ----------
S5_START = ["to 634", "jump 2", "to 604", "dir 0", "grounded"]
S5_LEFT = ["to 588", "jump 2", "to 505", "grounded", "jump 2", "wait 1"]
S5_CENTRE = ["to 480", "dir 0", "grounded"] + up() + ["to 516", "jump 2", "to 600", "dir 0", "grounded"]
S5_BOX = ["to 700", "jump 2", "to 790", "dir 0", "grounded"]
S5_UP = ["to 830", "jump 2", "to 850", "dir 0", "grounded"] + up() + ["to 836", "jump 2", "to 796", "dir 0", "grounded"]
S5_SAW = ["dir l", "to 700", "dir 0", "grounded"]
S5_ALL = S5_START + S5_LEFT + S5_CENTRE + S5_BOX + S5_UP + S5_SAW
S5_SOLUTION = S5_ALL + ["to 708", "jump 2", "to 790", "dir 0", "grounded", "to 830", "jump 2", "to 850", "dir 0", "grounded"] + up() + [
    "to 696", "dir 0", "wait 6"] + up() + ["jump 2", "to 655", "clear 200"]



def door_saw(name, wait, **kw):
    """Out from behind the door's block to the right, along the last row."""
    return trap(name, "saw_blade", dict({"center": v(648, 168), "radius": 23.0, "start_hidden": True, "behind_terrain": True,
                                         "steps": [{"wait": wait, "to": v(1400, 168), "speed": 450.0, "hide": True}]}, **kw))


STAGE5 = {
    "spawn": v(648, S4_F), "kill_y": KILL_Y, "props": dict(ref_props(S4_F), open_sides=True),
    "solids": [r(624, S4_F, 48, 48), r(576, 336, 144, 48), r(624, 144, 48, 48)],
    "nodes": [
        line("LowL", 576, 480, 48), step("FakeLow", 672, 480, 96, fake=True), block("GhostR", r(768, 480, 48, 48), solid=False),
        block("LowBlock", r(480, 480, 48, 48), crush=False, steps=[{"to": v(0, 22), "time": 0.45, "size": v(4, 4), "hide": True}], **follow("Half")),
        line("Row432", 432, 432, 48), step("Half", 480, 432, 48, trigger_rect=r(432, 370, 64, 62), zone_dir=-1, **slides(-600, 0, 150)),
        line("Left384", 432, 384, 96), line("Left336", 432, 336, 96), step("Fake288", 384, 288, 96, fake=True), line("Left240", 384, 240, 96),
        line("Left192", 480, 192, 48), line("DoorL", 576, 192, 48),
        line("Right432", 768, 432, 96), line("Right384", 768, 384, 96), line("Right336", 768, 336, 96), line("Right288", 816, 288, 96),
        line("Right240", 816, 240, 96), line("Right192", 774, 192, 42),
        step("DoorR", 672, 192, 48, **gives_way(672, 192, 48, 0.4)),
        block("Box", r(624, 336, 48, 48), trigger_rect=r(702, 280, 40, 56), zone_dir=1,
              steps=[{"to": v(0, -48), "speed": 150.0}, {"wait": 0.16, "to": v(48, -48), "speed": 310.0}, {"wait": 0.1, "to": v(48, 0), "speed": 310.0, "hide": True}]),
        door_saw("Saw", 0.0, trigger_rect=r(690, 90, 46, 100), zone_dir=-1), door_saw("Saw2", 0.28, **follow("Saw")),
        signal_box("Landing", trigger_rect=r(768, 156, 48, 36), zone_require="grounded"),
    ] + [step("Bridge%d" % (i + 1), 768 - 48 * i, 240, 48, action=3, stay_time=5.0, **follow("Landing", round(1.3 + 0.15 * i, 2))) for i in range(6)] + [
        ("exit", "Exit", {"position": v(648, 144), "enter_airborne": True}),
    ],
    "def": d(mechanic="hidden_platform", difficulty=6, naive_dies=False, solution=S5_SOLUTION, par=34.0, deaths=(9, 24),
             goal="Both ways up are wrong. One of them is less wrong.",
             tags=["disguise", "backtrack", "timing", "precision_jump"]),
    "name": "No Floor",
    "map": [
        ("R1", "R25-5-1: the inner half of the first left platform slides away as he walks onto it", ["Half"], "RETAINED"),
        ("R2", "R25-5-2: the block below it shrinks away at the same moment", ["LowBlock"], "RETAINED"),
        ("R3", "R25-5-3: two platforms are only drawn: low on the right and high on the left", ["FakeLow", "Fake288", "GhostR"], "RETAINED"),
        ("R4", "R25-5-4: a box rises behind him on the centre block and sweeps to its right edge", ["Box"], "RETAINED"),
        ("R5", "R25-5-5: a saw flies out from under the door along the last row", ["Saw"], "RETAINED"),
        ("R6", "R25-5-6: a bridge fills in from the right 1.3 s after he reached the last row: it helps", ["Landing", "Bridge1", "Bridge2", "Bridge3", "Bridge4",
         "Bridge5", "Bridge6"], "RETAINED"),
        ("R7", "R25-5-7: there is no floor", ["@terrain"], "RETAINED"),
        ("A1", "A25-5-1: the bridge does not stay: five seconds, then it leaves the way it came", ["Bridge1", "Bridge2", "Bridge3", "Bridge4", "Bridge5",
         "Bridge6"], "ADDED"),
        ("A2", "A25-5-2: the last step beside the door gives way after 0.4 s", ["DoorR"], "ADDED"),
        ("A3", "A25-5-3: a second saw follows a quarter of a second behind the first: whoever jumps over that one comes down on this one", ["Saw2"], "ADDED"),
    ],
    "wrong": [
        ("go right first", ["to 660", "jump 2", "dir r", "wait 90"], []),
        ("rest on the first left platform", S5_START + ["to 588", "jump 2", "to 505", "dir 0", "wait 100"], ["Half", "LowBlock"]),
        ("stay on the centre block", S5_START + S5_LEFT + S5_CENTRE + ["to 700", "dir 0", "wait 100"], ["Box"]),
        ("climb the left side", S5_START + S5_LEFT + ["to 480", "dir 0", "grounded"] + up() + ["to 460", "jump 2", "to 420", "dir 0", "wait 200"], []),
        ("jump straight for the door", S5_ALL[:-4] + ["dir l", "to 782", "jump 2", "wait 60"], ["Saw"]),
        ("rest beside the door", S5_SOLUTION[:-3] + ["wait 60", "dir r", "wait 100"], ["DoorR"]),
    ],
    "why": "The reference's bridge stays for ever and every step near the door is safe; ours gives him one timed run, two saws and one quick last jump.",
    "decisions": [
        "UNKNOWN: whether the low block on the right is real → a ghost: the near right side is a lie as a whole, otherwise it would skip the left side",
        "UNKNOWN: whether the box pushes or crushes → it pushes",
        "UNKNOWN: whether the bridge starts with the landing or the place → with the landing on the last row",
        "UNKNOWN: whether the saw comes for a Nib on another row → no, only on the last row",
        "UNKNOWN: whether a jump can clear the saw → a jump from the very edge can, so a second one follows it; dropping under both is the way, "
        "as the owner did",
        "The other small platforms nobody stood on in the reference are real; the last one on the right has the reference's exact width (42), so that a jump "
        "from it straight onto the door's block works only within two or three frames",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
