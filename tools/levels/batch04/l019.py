# Level 019 · Mind the Lift (D5). Phase 4.4 Batch 04 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch04_l19_measured.md (authoritative; corrected by batch04_unknown_triage.md), design
# input: docs/BATCH_04_RESEARCH_REPORT.md §7. World x = reference play px + 8, y 1:1. Helpers injected by
# build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Mind the Lift",
    "reference": "reference L19",
    "goal": "Floors that lift, sink and slide: know which one to ride and when to get off.",
    "tags": ["carry", "timing", "patience", "bait"],
}

KILL_Y = 780.0


def right_at(x, y, h, w=8):
    """A line that a Nib walking right reaches when his centre is at x (his front edge is 12 pt ahead)."""
    return r(x + 12, y, w, h)


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


def block(name, rect, **kw):
    """A terrain-look MovingBlock that comes out of / goes into the terrain behind it."""
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


def d(**kw):
    return dict({"difficulty": 5, "naive_dies": True}, **kw)


# ---- 019·1 Filler: two corridors, two pits whose fillers rise, slide and sink --------------------------------------
S1_U, S1_L, S1_PIT = 240.0, 528.0, 620.0
S1_MID = 149.0     # reference: 149 px/s, and it starts as Nib's feet pass below the edge of the shaft (l19s1_a1, 3.50 s)
S1_SOLUTION = ["dir l", "to 250", "dir r", "clear 400"]

# ---- 019·2 Going Up: floor pieces that rise into shafts ------------------------------------------------------------
S2_F, S2_C, S2_H = 480.0, 336.0, 240.0


def piece(name, x, w, at, speed, **kw):
    return block(name, r(x, S2_F, w, S2_H), behind_terrain=False, trigger_rect=right_at(at - 12, 0, S2_F),
                 steps=[{"to": v(0, -760), "speed": speed, "hide": True, "transient": True}], **kw)


S2_P4 = {"fire_with": Path("../Piece4")}
S2_A = ["dir r", "to 262", "jump 30", "grounded", "to 438", "dir l", "to 380", "dir 0", "wait 84", "dir r", "to 426", "jump 30"]
S2_B = S2_A + ["to 940", "dir l", "to 850", "dir 0"]

# ---- 019·3 Bait: five platforms ------------------------------------------------------------------------------------
S3_T = 384.0
S3_UP = {"to": v(0, -94), "time": 0.12, "transient": True}
S3_DOWN = {"to": v(0, 0), "wait": 0.4, "time": 0.15}


def column(name, x, gap_x, **kw):
    """One-shot column at the far (left) edge of a gap: rises when Nib is in the air over that gap."""
    p = {"start_hidden": True, "trigger_rect": r(gap_x, 200, 36, 184), "zone_require": "airborne", "steps": [S3_UP, S3_DOWN]}
    p.update(kw)
    return block(name, r(x, S3_T, 48, 96), **p)


def bait(x):
    """Jump at the edge and steer back."""
    return ["dir l", "to %d" % x, "jump 8", "dir r", "grounded", "dir 0"]


S3_TO3 = bait(1024) + ["wait 45", "dir r", "to 1060", "dir l", "to 1020", "jump 30", "grounded"]
S3_TO2 = (S3_TO3 + bait(784) + ["wait 45", "dir r", "to 820"] + bait(784) + ["wait 45", "dir r", "to 820", "dir l", "to 780", "jump 30", "grounded"])
S3_SOLUTION = (S3_TO2 + bait(544) + ["dir l", "to 540", "jump 30", "grounded", "to 300", "jump 30", "clear 160"])

# ---- 019·4 Five Shafts ---------------------------------------------------------------------------------------------
S4_T, S4_B = 192.0, 576.0
S4_X = [240, 432, 624, 816, 1008]
S4_LIFT = 170.0


def button(i, big=False, **kw):
    w, h = (40, 16) if big else (24, 12)
    c = S4_X[i - 1] + 24
    p = {"solid": False, "crush": False, "nub": True, "nub_base": v(0, 1),
         "trigger_rect": r(c - w / 2.0, S4_B - 30, w, 30), "zone_require": "grounded", "steps": [{"to": v(0, h), "time": 0.08, "hide": True}]}
    p.update(kw)
    return block("Btn%d" % i, r(c - w / 2.0, S4_B - h, w, h), **p)


def lift(i, rise):
    return block("Lift%d" % i, r(S4_X[i - 1], S4_B, 48, 384), fire_with=Path("../Btn%d" % i), chain_delay=0.45,
                 steps=[{"to": v(0, -rise), "speed": S4_LIFT}, {"to": v(0, -rise), "time": 0.02}])


S4_SOLUTION = ["dir r", "to 264", "dir 0", "wait 240", "dir r", "to 418", "jump 30", "to 648", "dir 0", "wait 235",
               "dir r", "to 800", "jump 30", "to 1032", "dir 0", "wait 100", "dir r", "clear 200"]

# ---- 019·5 The Slow Lift -------------------------------------------------------------------------------------------
S5_F, S5_LOW, S5_TOP = 576.0, 528.0, 96.0
S5_UP, S5_DOWN = 43.0, 44.0
S5_SOLUTION = ["dir r", "to 470", "dir 0", "wait 662", "dir r", "to 800", "dir 0", "wait 270", "dir r", "jump 30", "wait 30",
               "dir 0", "wait 130", "dir l", "to 850", "dir r", "clear 360"]
S5_BLOCK = {"fire_with": Path("../Sink")}

STAGES = [
    {
        "spawn": v(1078, S1_U), "kill_y": KILL_Y, "props": ref_props(S1_L),
        "solids": walls() + [r(48, 0, 1200, 96), r(48, 96, 144, 624), r(288, S1_U, 288, 192), r(576, 330, 144, 102),
                             r(720, S1_U, 96, 192), r(960, S1_U, 288, 192), r(1104, 432, 144, 96), r(192, S1_PIT, 96, 100),
                             ground(288, 528, S1_L), r(816, S1_PIT, 144, 100), ground(960, 288, S1_L)],
        "nodes": [
            spikes_up("UpperPit", 576, 330, 6), spikes_up("ShaftPit", 192, S1_PIT, 4), spikes_up("LowerPit", 816, S1_PIT, 6),
            trap("FirstInput", "first_input", {}),
            block("Filler", r(576, 332, 144, 90), start_hidden=True, crush=False, fire_with=Path("../FirstInput"),
                  hold_triggers=[r(576, 180, 144, 60)], hold_in_turn=True,
                  steps=[{"to": v(0, -92), "time": 1.1}, {"hold": 0, "to": v(0, -140), "time": 0.25},
                         {"to": v(528, -140), "wait": 0.7, "speed": 650.0}]),
            block("Mid", r(816, S1_U, 144, 192), trigger_rect=r(192, 290, 96, 20), hold_triggers=[r(816, 490, 144, 38)],
                  hold_in_turn=True, steps=[{"to": v(0, 288), "speed": S1_MID},
                                            {"hold": 0, "to": v(0, 400), "wait": 0.68, "speed": 500.0, "hide": True}]),
            block("Landing", r(192, S1_L, 96, 92), trigger_rect=r(192, 490, 96, 38), zone_require="landed", trigger_delay=0.8,
                  steps=[{"to": v(0, 100), "speed": 300.0, "hide": True}]),
            ("exit", "Exit", {"position": v(1032, S1_L)}),
        ],
        "def": d(difficulty=4, mechanic="moving_block", solution=S1_SOLUTION, par=12.0, deaths=(3, 8),
                 goal="Ride the filler, do not stand still where you land, then run over the second one before it sinks.",
                 tags=["carry", "size", "timing", "patience", "spikes", "drop"]),
        "name": "Filler",
        "views": {"frames": [165, 420]},
        "map": [
            ("R1", "R19-1-1: the upper pit fills from below within 1.1 s of the start", ["FirstInput", "Filler", "UpperPit"], "RETAINED"),
            ("R2", "R19-1-2: as Nib reaches it the filler rises 48 pt with him, then slides right and leaves the pit open",
             ["Filler"], "RETAINED"),
            ("R3", "R19-1-3: a piece of the wall between the corridors comes down through the lower one and fills its pit",
             ["Mid", "LowerPit"], "RETAINED"),
            ("R4", "R19-1-4: that filler sinks under Nib; only a full run gets across", ["Mid"], "RETAINED"),
            ("A1", "A19-1-1: the floor under the left shaft sinks 0.8 s after Nib lands on it", ["Landing", "ShaftPit"], "ADDED"),
        ],
        "wrong": [
            ("wait where the shaft ends", ["dir l", "to 250", "dir 0", "wait 200"], ["Filler", "Landing"]),
            ("turn back for the corridor above", ["dir l", "to 300", "dir r", "wait 220"], ["Filler"]),
            ("watch the wall come down from the landing", ["dir l", "to 250", "dir 0", "grounded", "wait 60", "dir r", "wait 200"], ["Landing"]),
            ("stop on the second filler", S1_SOLUTION[:-1] + ["to 880", "dir 0", "wait 150"], ["Mid"]),
        ],
        "why": "The reference lets Nib watch the wall come down from the foot of the shaft; ours sends him on towards it.",
        "decisions": ["The middle piece keeps the reference's clock: it starts as Nib drops past the edge of the shaft and comes "
                      "down at 149 pt/s (measured again on l19s1_a1, 2026-12-18). As in the reference, a Nib who runs on "
                      "finds the pit filled in time; the draft's 2.6 s delay is gone",
                      "UNKNOWN: the sliding filler → it pushes Nib along the corridor and does not kill",
                      "UNKNOWN: the lower filler → it sinks on a timer, 0.68 s after Nib's first touch (a full run needs 0.59 s)"],
    },
    {
        "spawn": v(168, S2_F), "kill_y": KILL_Y, "props": dict(ref_props(S2_F), kill_top_y=30.0),
        "solids": walls() + [r(48, 0, 240, S2_C), r(336, 0, 96, S2_C), r(528, 0, 144, S2_C), r(816, 0, 48, S2_C), r(1106, 0, 142, S2_C),
                             ground(48, 240, S2_F), ground(336, 96, S2_F), ground(528, 144, S2_F), ground(816, 48, S2_F),
                             ground(1106, 142, S2_F)],
        "nodes": [
            piece("Piece1", 288, 48, 300, 170.0),
            piece("Piece2", 432, 96, 443, 170.0),
            block("Stopper", r(528, S2_F, 48, 144), start_hidden=True, fire_with=Path("../Piece2"),
                  steps=[{"to": v(0, -144), "speed": 500.0}, {"to": v(0, 0), "wait": 0.8, "speed": 500.0, "hide": True}]),
            piece("Piece3", 672, 144, 690, 150.0),
            piece("Piece4", 914, 192, 945, 230.0),
            block("Roof4", r(914, 0, 192, S2_C), behind_terrain=False, steps=[{"to": v(0, -400), "speed": 400.0, "hide": True}], **S2_P4),
            block("Strip", r(864, S2_F, 50, S2_H), behind_terrain=False, armed_by=Path("../Piece4"),
                  trigger_rect=r(872, S2_F - 20, 34, 20), zone_require="grounded",
                  steps=[{"to": v(0, -760), "speed": 230.0, "hide": True, "transient": True}]),
            block("RoofStrip", r(864, 0, 50, S2_C), behind_terrain=False, fire_with=Path("../Strip"),
                  steps=[{"to": v(0, -400), "speed": 400.0, "hide": True}]),
            block("Refill", r(1106, S2_F, 242, S2_H), start_hidden=True, chain_delay=1.4,
                  steps=[{"to": v(-242, 0), "speed": 165.0}], **S2_P4),
            ("exit", "Exit", {"position": v(1128, S2_F)}),
        ],
        "def": d(mechanic="moving_block", solution=S2_B + ["wait 170", "dir r", "clear 200"], par=14.0, deaths=(5, 12),
                 goal="Every floor here leaves for the sky: send each one up without you.",
                 tags=["carry", "drop", "bait", "patience", "backtrack", "precision_jump"]),
        "name": "Going Up",
        "map": [
            ("R1", "R19-2-1: piece 1 rises out of the screen once Nib is over it and leaves a hole", ["Piece1"], "RETAINED"),
            ("R2", "R19-2-2: piece 2 rises with a faster stopper beside it that keeps Nib on it", ["Piece2", "Stopper"], "RETAINED"),
            ("R3", "R19-2-3: piece 3 rises without a stopper and can be run across", ["Piece3"], "RETAINED"),
            ("R4", "R19-2-4: piece 4 opens its own shaft in the ceiling; the wall on the door's side holds Nib back",
             ["Piece4", "Roof4"], "RETAINED"),
            ("R5", "R19-2-5: then a block slides in from under the door and refills the floor", ["Refill"], "RETAINED"),
            ("A1", "A19-2-1 (changed): once piece 4 has gone off, the strip behind it also lifts whoever stands on it",
             ["Strip", "RoofStrip"], "ADDED"),
        ],
        "wrong": [
            ("keep running", ["dir r", "wait 400"], ["Piece1", "Piece2", "Stopper"]),
            ("run onto piece 4", S2_A + ["wait 300"], ["Piece2", "Piece3", "Piece4"]),
            ("step back only a little from piece 4", S2_A + ["to 940", "dir l", "to 906", "dir 0", "wait 260"],
             ["Piece4", "Strip"]),
        ],
        "why": "In the reference one step back from piece 4 is safe; ours makes the first place you step back to leave as well.",
        "decisions": ["A19-2-1 was a piece with a stopper right after piece 3. Nib always lands there when he runs off the rising "
                      "piece 3, so it could not be avoided; it became the strip he steps back to from piece 4",
                      "Piece 3 rises at 150 pt/s (reference 170): our wider Nib would otherwise meet the ceiling edge",
                      "UNKNOWN: piece 3 → it has no stopper"],
    },
    {
        "spawn": v(1223, S3_T), "kill_y": KILL_Y, "props": ref_props(S3_T),
        "solids": walls() + [r(48, S3_T, 192, 96), r(336, S3_T, 144, 96), r(528, S3_T, 192, 96), r(768, S3_T, 192, 96),
                             r(1008, S3_T, 240, 96)],
        "nodes": [
            column("Col4", 912, 960),
            column("Col3", 672, 720, hold_triggers=[r(720, 200, 36, 184)], hold_require="airborne", hold_in_turn=True,
                   steps=[S3_UP, S3_DOWN, dict(S3_UP, hold=0), S3_DOWN]),
            column("Col2", 432, 480),
            block("Pusher", r(624, S3_T, 48, 96), start_hidden=True, crush=False, fire_with=Path("../Col2"), chain_delay=0.6,
                  steps=[{"to": v(0, -94), "time": 0.15, "transient": True}, {"to": v(-96, -94), "speed": 240.0, "transient": True},
                         {"to": v(-96, 0), "wait": 0.6, "time": 0.15, "hide": True}]),
            trap("Edge", "collapsing_floor", {"segment_rect": r(288, S3_T, 48, 96), "trigger_rect": r(240, 200, 42, 184),
                                              "zone_require": "airborne", "shake_time": 0.0}),
            ("exit", "Exit", {"position": v(76, S3_T)}),
        ],
        "def": d(mechanic="moving_block", solution=S3_SOLUTION, par=22.0, deaths=(6, 14),
                 goal="Trick the columns into rising early. Then find out how often each gap can be tricked.",
                 tags=["bait", "timing", "precision_jump", "push", "drop", "reading"]),
        "name": "Bait",
        "map": [
            ("R1", "R19-3-1: a column rises at the far edge when Nib is in the air over gap 4", ["Col4"], "RETAINED"),
            ("R2", "R19-3-2: only once: jump, steer back, then jump for real", ["Col4"], "RETAINED"),
            ("R3", "R19-3-3: the same at gap 3", ["Col3"], "RETAINED"),
            ("R4", "R19-3-4: the bait at gap 2 also sends a pusher along the platform behind Nib", ["Col2", "Pusher"], "RETAINED"),
            ("R5", "R19-3-5: no column at gap 1: the edge behind Nib drops as he jumps", ["Edge"], "RETAINED"),
            ("A1", "A19-3-1: the column at gap 3 rises a second time, for the second jump", ["Col3"], "ADDED"),
        ],
        "wrong": [
            ("jump straight", ["dir l", "to 1020", "jump 30", "wait 120"], ["Col4"]),
            ("bait gap 3 only once", S3_TO3 + bait(784) + ["wait 45", "dir r", "to 820", "dir l", "to 780", "jump 30", "wait 120"],
             ["Col4", "Col3"]),
            ("rest after the bait at gap 2", S3_TO2 + bait(544) + ["wait 200"], ["Col2", "Pusher"]),
            ("bait gap 1 as well", S3_TO2 + bait(544) + ["dir l", "to 540", "jump 30", "grounded"] + bait(304)[:-2] + ["wait 120"],
             ["Edge"]),
        ],
        "why": "One bait per gap is a rule the player can learn; ours asks for one, two, one and none.",
        "decisions": ["The second rise is the same column again, so nothing new can be seen at gap 3",
                      "The pusher comes only after the bait (video re-check, batch04_unknown_triage.md row 42)"],
    },
    {
        "spawn": v(118, S4_T), "kill_y": KILL_Y, "props": dict(ref_props(S4_T), kill_top_y=30.0),
        "solids": walls() + [r(48, 0, 960, 96), r(1056, 0, 192, 96), ground(48, 192, S4_T), ground(288, 144, S4_T), ground(480, 144, S4_T),
                             ground(672, 144, S4_T), ground(864, 144, S4_T), ground(1056, 96, S4_T), ground(1200, 48, S4_T),
                             ground(240, 48, S4_B), ground(624, 48, S4_B), ground(816, 48, S4_B), ground(1008, 48, S4_B)],
        "nodes": [
            button(1), button(3), button(4), button(5, big=True),
            button(2, trigger_rect=r(0, 0, 0, 0), fire_with=Path("../Trapdoor"),
                   steps=[{"to": v(0, 400), "time": 0.55, "hide": True, "transient": True}]),
            lift(1, 384), lift(3, 384),
            block("Lift5", r(1008, S4_B, 48, 384), fire_with=Path("../Btn5"), chain_delay=0.45,
                  steps=[{"to": v(0, -1000), "speed": S4_LIFT, "hide": True}]),
            block("Roof5", r(1008, 0, 48, 96), behind_terrain=False, fire_with=Path("../Lift5"), chain_delay=1.8,
                  steps=[{"to": v(0, -120), "time": 0.3, "hide": True}]),
            trap("Trapdoor", "collapsing_floor", {"segment_rect": r(432, S4_B, 48, 144), "trigger_rect": r(432, 230, 48, 20),
                                                  "shake_time": 0.25}),
            saw("ShaftSaw", v(840, 130), 22, start_hidden=True, behind_terrain=True, fire_with=Path("../Btn4"), chain_delay=2.2,
                steps=[{"to": v(840, 552), "speed": 270.0}]),
            saw("DropSaw", v(648, 60), 24, start_hidden=True, behind_terrain=True, fire_with=Path("../Lift3"),
                fire_signal=Sn("step_started"), fire_count=2, chain_delay=0.6,
                steps=[{"to": v(648, 166), "speed": 600.0}, {"to": v(648, 60), "wait": 0.15, "speed": 300.0, "hide": True}]),
            trap("Exit", "moving_exit", {"anchors": [v(1176, 439), v(1176, 391), v(1176, 343), v(1176, 192)], "hop_linear": True,
                                         "hop_times": [0.28, 0.28, 0.3], "zones_any_order": True, "zone_require": "grounded",
                                         "triggers": [r(252, 546, 24, 30), r(636, 546, 24, 30), r(1012, 546, 40, 30)],
                                         "pedestal": v(48, 600), "door_enter_airborne": True}),
            *[trap(n, "hidden_spikes", {"spikes_pos": v(x, 192), "count": 2, "wall_dir": w, "reach": 18.0, "up_at_start": True,
                                        "retract_with": Path("../Exit"), "retract_signal": Sn("hop_started"), "retract_count": 3})
              for n, x, w in (("TeethL", 1152, 1), ("TeethR", 1182, -1))],
        ],
        "def": d(mechanic="moving_block", solution=S4_SOLUTION, par=26.0, deaths=(5, 12),
                 goal="Three of the five buttons lift the door. Two shafts lie, and the last lift does not stop.",
                 tags=["switch", "carry", "saw", "drop", "exit", "reading", "disguise"]),
        "name": "Five Shafts",
        "map": [
            ("R1", "R19-4-1: buttons 1 and 3 raise the door 48 pt each, then their floor lifts Nib back up",
             ["Btn1", "Lift1", "Btn3", "Lift3", "Exit"], "RETAINED"),
            ("R2", "R19-4-2: the floor of shaft 2 falls away while Nib falls", ["Trapdoor", "Btn2"], "RETAINED"),
            ("R3", "R19-4-3: in shaft 4 nothing happens, then a saw comes down", ["Btn4", "ShaftSaw"], "RETAINED"),
            ("R4", "R19-4-4: the big button brings the door to the corridor and takes the teeth away",
             ["Btn5", "Exit", "TeethL", "TeethR"], "RETAINED"),
            ("R5", "R19-4-5: the last lift does not stop: the ceiling opens and it carries Nib out", ["Lift5", "Roof5"],
             "RETAINED"),
            ("A1", "A19-4-1: 0.6 s after lift 3 arrives a saw drops through the corridor there and goes back up", ["DropSaw"],
             "ADDED"),
        ],
        "wrong": [
            ("drop into shaft 2", S4_SOLUTION[:5] + ["to 456", "dir 0", "wait 160"], ["Btn1", "Lift1", "Trapdoor"]),
            ("rest on lift 3", S4_SOLUTION[:9] + ["wait 330"], ["Btn3", "Lift3", "DropSaw"]),
            ("drop into shaft 4", S4_SOLUTION[:11] + ["to 840", "dir 0", "wait 330"], ["Btn4", "ShaftSaw"]),
            ("ride lift 5 to the top", S4_SOLUTION[:-2] + ["wait 300"], ["Btn5", "Lift5", "Roof5"]),
            ("jump over every shaft", ["dir r", "to 226", "jump 30", "to 418", "jump 30", "to 610", "jump 30", "to 802", "jump 30",
                                       "to 994", "jump 30", "wait 160"], []),
        ],
        "why": "In the reference both lifts are a rest; ours makes the second one a place to leave at once.",
        "decisions": ["UNKNOWN: shaft 5 alone → the door needs all three real buttons, in any order. (The triage chose \"shaft 5 alone "
                      "is enough\"; that would let Nib skip shafts 1 and 3.)",
                      "UNKNOWN: the zig-zag teeth → lethal, and narrower than Nib"],
    },
    {
        "spawn": v(168, S5_F), "kill_y": KILL_Y, "props": ref_props(S5_F),
        "solids": walls() + [r(48, 0, 336, S5_LOW), ground(48, 336, S5_F), r(528, 96, 146, 624), r(674, 96, 46, 46),
                             r(674, 240, 46, 480), r(864, 0, 384, 191), r(913, 191, 335, 97), r(864, 288, 384, 240), ground(864, 384, S5_F)],
        "nodes": [
            trap("FirstInput", "first_input", {}),
            saw("Roller", v(48, S5_F), 40, start_hidden=True, behind_terrain=True, regrow_from=4.0, fire_with=Path("../FirstInput"),
                steps=[{"radius": 40, "time": 0.3}, {"to": v(440, S5_F), "speed": 200.0}, {"radius": 0.0, "time": 0.1}]),
            block("Lift", r(384, S5_F, 144, 480), trigger_rect=r(384, S5_LOW, 8, 48), steps=[{"to": v(0, -480), "speed": S5_UP, "transient": True}]),
            saw("WallSaw", v(413, -40), 29, start_hidden=True, fire_with=Path("../Lift"), chain_delay=4.5,
                steps=[{"to": v(413, 300), "speed": 200.0}, {"radius": 0.0, "time": 0.1}]),
            *[trap(n, "hidden_spikes", {"spikes_pos": v(x, 174), "count": 3, "wall_dir": w, "reach": 15.0, "up_time": -1.0,
                                        "fire_with": Path("../Lift"), "chain_delay": 6.65}) for n, x, w in (("TeethL", 384, 1), ("TeethR", 513, -1))],
            block("Sink", r(720, S5_TOP, 144, 144), behind_terrain=False, trigger_rect=r(740, 40, 8, 56),
                  steps=[{"to": v(0, 480), "speed": S5_DOWN, "transient": True},
                         {"to": v(0, 640), "speed": S5_DOWN, "hide": True, "transient": True}]),
            saw("RiserSaw", v(792, 800), 66, start_hidden=True, chain_delay=4.0, steps=[{"to": v(792, -80), "speed": 230.0, "hide": True}], **S5_BLOCK),
            block("NicheL", r(674, 142, 46, 98), crush=False, chain_delay=3.1,
                  steps=[{"to": v(-46, 0), "time": 0.12}, {"to": v(0, 0), "wait": 1.8, "time": 0.15}], **S5_BLOCK),
            block("NicheR", r(864, 191, 49, 97), crush=False, chain_delay=4.75,
                  steps=[{"to": v(49, 0), "time": 0.12}, {"to": v(0, 0), "wait": 2.75, "time": 0.2}], **S5_BLOCK),
            ("exit", "Exit", {"position": v(1178, S5_F)}),
        ],
        "def": d(mechanic="moving_block", par=32.0, deaths=(6, 14),
                 solution=S5_SOLUTION,
                 goal="A slow ride up and a slow ride down: the walls, the niches and the saws decide where you stand.",
                 tags=["carry", "saw", "spikes", "timing", "patience", "low_ceiling", "finale"]),
        "name": "The Slow Lift",
        "map": [
            ("R1", "R19-5-1: the floor under the left shaft rises slowly (43 pt/s) to the top corridor", ["Lift"], "RETAINED"),
            ("R2", "R19-5-2: 4.5 s later a saw comes down the left wall and is gone at the lift", ["WallSaw"], "RETAINED"),
            ("R3", "R19-5-3: teeth pop out of both shaft walls as the lift gets near; mid-shaft is safe", ["TeethL", "TeethR"],
             "RETAINED"),
            ("R4", "R19-5-4: the block in the right shaft sinks (44 pt/s) once Nib steps on it", ["Sink"], "RETAINED"),
            ("R5", "R19-5-5: a saw comes up the shaft, right through the block", ["RiserSaw"], "RETAINED"),
            ("R6", "R19-5-6: a niche opens on the left and closes too early, one on the right opens in time", ["NicheL", "NicheR"],
             "RETAINED"),
            ("A1", "A19-5-1: at Nib's first input a half saw grows out of the left wall and rolls along the low corridor",
             ["FirstInput", "Roller"], "ADDED"),
        ],
        "wrong": [
            ("dawdle in the corridor", ["dir r", "wait 10", "dir 0", "wait 160"], ["FirstInput", "Roller"]),
            ("ride against the left wall", ["dir r", "to 396", "dir 0", "wait 500"], ["Lift", "WallSaw"]),
            ("ride against the right wall", ["dir r", "wait 560"], ["Lift", "TeethR"]),
            ("ride the block all the way", S5_SOLUTION[:7] + ["wait 500"], ["Sink", "RiserSaw"]),
            ("hide in the left niche", S5_SOLUTION[:5] + ["to 745", "dir 0", "wait 185", "dir l", "jump 30", "wait 260"],
             ["Sink", "NicheL", "RiserSaw"]),
        ],
        "why": "The reference starts with a free walk; ours starts with a saw that never lets Nib rest before the lift.",
        "decisions": ["UNKNOWN: the saw's clock → relative to the block's start",
                      "UNKNOWN: the left niche → it pushes Nib back onto the block, no hidden kill"],
    },
]
