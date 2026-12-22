# Level 027 · Rhythm (D5–D7). Phase 4.5 Batch 06 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch06_l27_measured.md (authoritative). The level's rule: a clock (traps/beat.gd) ticks 1.28 s after Nib
# has control and then every 1.20 s, starting again with every life, and every stage turns something else over with it.
# World x = reference screen x − 152, y 1:1, snapped to our 48 pt grid. Movement is P-S2; the changes in S2 and S5 are the stage's rule.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Rhythm",
    "reference": "reference L27",
    "goal": "Something turns over 50 times a minute, and it never waits for him.",
    "tags": ["timing", "memory", "keep_moving"],
    "world": 2,
}

KILL_Y = 780.0
FIRST, PERIOD = 1.28, 1.2


def props(floor, **kw):
    return dict(ref_props(floor), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def clock(**kw):
    return trap("Clock", "beat", dict({"first": FIRST, "period": PERIOD}, **kw))


def teeth(name, x, floor, n, phase, **kw):
    """A row of n teeth (24 pt each) on the floor that goes with the clock: phase 0 = up at the start, 1 = up after the odd ticks."""
    return trap(name, "beat_spikes", dict({"beat": Path("../Clock"), "spikes_pos": v(x, floor - 12), "count": n, "phase": phase}, **kw))


def cell(name, x, y, **kw):
    """One 48 pt cell of a floor that slides under its left neighbour after every odd tick and comes back after every even one."""
    return trap(name, "beat_block", dict({"beat": Path("../Clock"), "block_rect": r(x, y, 48, 48), "stone": False, "behind_terrain": True,
                                          "crush": False, "carry_x": False}, **kw))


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


def right_of(c, y, h, w=40):
    """A zone that a Nib running right enters when his centre passes c."""
    return r(c + 12, y, w, h)


def left_of(c, y, h, w=40):
    return r(c - 12 - w, y, w, h)


def d(**kw):
    return dict({"difficulty": 5, "naive_dies": True}, **kw)


# ---- 027·1 Two Sets of Teeth: two corridors, two sets that change places on every tick, a saw for whoever takes his time ------
U, L = 336.0, 528.0
S1_SOLUTION = ["tick 2", "dir l", "to 268", "dir 0", "grounded", "to 690", "jump 2", "dir r", "grounded", "to 880", "jump 2", "dir r", "grounded", "to 1024", "dir 0", "grounded",
               "to 902", "jump 2", "dir l", "grounded", "to 795", "jump 2", "dir l", "grounded", "to 610", "jump 2", "dir l", "grounded", "jump 2", "to 408",
               "dir 0", "grounded", "dir l", "clear 120"]

STAGE1 = {
    "spawn": v(312, 192), "kill_y": KILL_Y, "props": props(L),
    "solids": [r(0, 0, 1296, 144), r(0, 144, 240, 576), r(1056, 144, 240, 576), r(336, 144, 720, 96), r(288, 192, 48, 48), r(240, U, 768, 48), r(240, L, 816, 192)],
    "nodes": [
        clock(),
        teeth("UpperB1", 528, U, 2, 0), teeth("UpperB2", 912, U, 2, 0), teeth("LowerB1", 528, L, 2, 0), teeth("LowerB2", 720, L, 2, 0),
        teeth("UpperA1", 336, U, 2, 1), teeth("UpperA2", 720, U, 2, 1), teeth("LowerA1", 432, L, 2, 1), teeth("LowerA2", 624, L, 2, 1), teeth("LowerA3", 816, L, 2, 1),
        teeth("Landing", 240, U, 2, 1), teeth("Doorstep", 336, L, 2, 0),
        saw("Saw", v(1096, 456), 40, start_hidden=True, behind_terrain=True, trigger_rect=r(1008, 346, 48, 60), trigger_delay=6.0,
            steps=[{"to": v(140, 456), "speed": 121.0, "radius": 100.0, "radius_time": 2.0}]),
        ("exit", "Exit", {"position": v(312, L)}),
    ],
    "def": d(mechanic="beat_spikes", solution=S1_SOLUTION, par=10.0, deaths=(6, 18),
             goal="The floor is never safe, only for now.",
             tags=["timing", "memory", "keep_moving", "saw"]),
    "name": "Two Sets of Teeth",
    "map": [
        ("R1", "R27-1-1, -2: two sets of teeth change places every 1.20 s; a life always starts with the same set up",
         ["Clock", "UpperB1", "UpperB2", "LowerB1", "LowerB2", "UpperA1", "UpperA2", "LowerA1", "LowerA2", "LowerA3"], "RETAINED"),
        ("R2", "R27-1-3, -4: one set sinks, the floor is bare for a tenth of a second, the other one rises; the picture trembles with it", ["Clock"], "RETAINED"),
        ("R3", "R27-1-7, -8: 6 s after he has left the upper corridor a saw comes out of the wall and grows until nothing gets past it", ["Saw"], "RETAINED"),
        ("A1", "A27-1-1: the place where he comes down from the alcove belongs to a set too: no waiting there", ["Landing"], "ADDED"),
        ("A2", "A27-1-2: so does the doorstep: the last run needs its moment as well", ["Doorstep"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 100", "dir l", "to 268", "dir 0", "grounded", "dir r", "wait 200"], []),
        ("wait where he lands", ["dir l", "to 268", "dir 0", "wait 120"], ["Landing"]),
        ("run through the upper corridor", ["dir l", "to 268", "dir 0", "grounded", "dir r", "wait 200"], ["UpperA2"]),
        ("stand on a bare place", ["dir l", "to 268", "dir 0", "grounded", "to 744", "dir 0", "wait 120"], ["UpperA2"]),
        ("run through the lower corridor", S1_SOLUTION[:16] + ["dir l", "wait 200"], ["LowerA3"]),
        ("take his time below", S1_SOLUTION[:16] + ["to 1036", "dir 0", "wait 700"], ["Saw"]),
        ("run on to the door", S1_SOLUTION[:28] + ["dir l", "wait 60"], []),
    ],
    "why": "The reference has a quiet place under the alcove and another one before the door; ours puts both of them on the clock.",
    "decisions": [
        "UNKNOWN: whether the saw kills → yes",
        "UNKNOWN: whether the saw stops at the door → no, it goes on into the left wall",
        "UNKNOWN: whether the saw needs the fall or the edge → the fall through the hole",
        "The teeth are ours (24 pt wide, two for 48 pt) instead of three narrow ones; the rows keep their places and widths",
    ],
}

# ---- 027·2 Fast, Slow: every tick changes how fast he runs ------------------------------------------------------------------
F1, F2, F3, F4 = 144.0, 288.0, 432.0, 576.0
S2_FLOOR1 = ["dir r", "to 742", "jump 2", "dir r", "grounded", "dir 0", "tick 4", "to 1100", "dir 0", "tick 6", "to 1120", "dir 0", "grounded"]
S2_FLOOR2 = ["dir l", "to 742", "jump 2", "dir l", "grounded", "to 260", "dir 0", "tick 10", "to 172", "dir 0", "grounded"]
S2_FLOOR3 = ["dir r", "to 650", "jump 2", "dir r", "grounded", "dir 0", "tick 13", "to 1000", "dir 0", "tick 14", "to 1118", "dir 0", "grounded"]
S2_FLOOR4 = ["tick 15", "to 870", "jump 2", "dir l", "grounded", "dir 0", "tick 17", "to 446", "jump 2", "dir l", "clear 200"]
S2_SOLUTION = S2_FLOOR1 + S2_FLOOR2 + S2_FLOOR3 + S2_FLOOR4

STAGE2 = {
    "spawn": v(120, F1), "kill_y": KILL_Y, "props": props(F4, open_sides=True),
    "solids": [r(0, F1, 1104, 48), r(1200, F1, 96, 48), r(0, F2, 96, 48), r(192, F2, 1104, 48), r(0, F3, 720, 48), r(816, F3, 288, 48), r(1200, F3, 96, 48),
               r(0, F4, 624, 144), r(816, F4, 288, 144)],
    "nodes": [
        clock(),
        trap("Pace", "control_rule", {"show_cue": False, "beat_with": Path("../Clock"), "beat_speeds": [605.0, 105.0], "beat_stops": [0.19, 0.03]}),
        spikes_up("Teeth", 912, F1, 2),
        saw("Patrol", v(551, F2), 22, behind_terrain=True, start_hidden=True, trigger_rect=r(1104, 162, 96, 60), patrol_a=v(528, F2), patrol_b=v(816, F2),
            patrol_dir=-1, patrol_speed=330.0, patrol_on_fire=True),
        block("HoleL", r(720, F3, 48, 48), trigger_rect=right_of(614, 340, 92), zone_dir=1, steps=[{"to": v(-48, 0), "speed": 315.0}]),
        block("HoleR", r(768, F3, 48, 48), steps=[{"to": v(48, 0), "speed": 315.0}], **follow("HoleL")),
        trap("Step", "hidden_spikes", {"spikes_pos": v(336, F4 - 15), "count": 2, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.07, "trigger_rect": left_of(480, 490, 86), "zone_dir": -1}),
        block("Pier", r(1104, F4, 192, 144), trigger_rect=r(1104, 540, 192, 36), zone_require="grounded", trigger_delay=2.0, steps=[{"to": v(0, 300), "speed": 600.0, "hide": True}]),
        ("exit", "Exit", {"position": v(120, F4)}),
    ],
    "def": d(mechanic="control_rule", difficulty=6, solution=S2_SOLUTION, par=26.0, deaths=(6, 18),
             goal="Fast is for the long jumps, slow is for the edges. He does not choose which one it is.",
             tags=["timing", "speed", "patience", "saw"]),
    "name": "Fast, Slow",
    "map": [
        ("R1", "R27-2-1, -2: after the first tick he runs two and a half times as fast, after the next one at less than half his speed, and so on, in the air too",
         ["Clock", "Pace"], "RETAINED"),
        ("R2", "R27-2-3, -4: he slides far when he lets go of the fast one; the height of the jump never changes", ["Pace"], "RETAINED"),
        ("R3", "R27-2-5: a row of teeth that a slow jump cannot clear", ["Teeth"], "RETAINED"),
        ("R4", "R27-2-6: a saw comes out of the second floor as he falls to it, and patrols", ["Patrol"], "RETAINED"),
        ("R5", "R27-2-7: a hole opens in the third floor, right over the pit", ["HoleL", "HoleR"], "RETAINED"),
        ("R6", "R27-2-8: a pit that only a fast jump clears", ["@terrain"], "RETAINED"),
        ("R7", "R27-2-9: both edges of the screen kill", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A27-2-1: teeth come up on the last stretch, right where the fast jump over the pit runs out", ["Step"], "ADDED"),
        ("A2", "A27-2-2: the pier at the right edge, where he would wait for the fast beat, goes down 2 s after he has landed on it", ["Pier"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 300"], []),
        ("jump the teeth in the slow beat", ["dir r", "to 760", "dir 0", "wait 40", "dir r", "to 885", "jump 2", "dir r", "wait 120"], []),
        ("hold on to the right edge", S2_FLOOR1 + ["dir r", "wait 200"], []),
        ("run back on the second floor", S2_FLOOR1 + ["dir l", "wait 200"], ["Patrol"]),
        ("run along the third floor", S2_FLOOR1 + S2_FLOOR2 + ["dir r", "wait 200"], ["HoleL"]),
        ("jump the pit in the slow beat", S2_FLOOR1 + S2_FLOOR2 + S2_FLOOR3 + ["tick 15", "to 950", "dir 0", "tick 16", "to 830", "jump 2", "dir l", "wait 150"], []),
        ("wait for the next fast beat at the edge", S2_FLOOR1 + S2_FLOOR2 + S2_FLOOR3 + ["wait 240"], ["Pier"]),
        ("run home from the pit", S2_FLOOR1 + S2_FLOOR2 + S2_FLOOR3 + ["tick 15", "to 870", "jump 2", "dir l", "wait 200"], ["Step"]),
    ],
    "why": "The reference let the owner wait at the right edge for as many beats as needed and run home from the pit; ours takes the pier away and "
           "asks for one more stop.",
    "decisions": [
        "UNKNOWN: whether the hole opens for a Nib who comes back from the right → no, only going right",
        "UNKNOWN: whether falling through the hole with Left held reaches the door's side → not in our room (the feasibility probe finds no way)",
        "The slide is made with a longer stopping time in the fast beat (0.19 s) and a shorter one in the slow beat; Nib's own values stay as they are",
    ],
}

# ---- 027·3 Every Other Floor: floors that come apart into cells and close again -------------------------------------------------
S3_FLOOR1 = ["to 258", "dir 0", "tick 2", "wait 12", "to 352", "jump 2", "to 404", "dir 0", "grounded", "jump 2", "to 450", "dir 0", "grounded"]
S3_FLOOR2 = ["tick 4", "wait 12", "to 642", "dir 0", "tick 6", "wait 12", "to 738", "dir 0"]
S3_STONE = ["tick 8", "wait 12", "jump 2", "to 786", "dir 0", "grounded"]
S3_FLOOR3 = ["jump 2", "to 834", "dir 0", "grounded", "tick 10", "wait 12", "to 930", "dir 0", "tick 12", "wait 8", "to 950", "wait 20"]
S3_ROOF = ["jump 2", "to 1026", "dir 0", "grounded", "jump 2", "to 1074", "dir 0", "grounded"]
S3_STEP = ["to 1122", "dir 0", "grounded", "jump 2", "to 1170", "dir 0", "grounded"]
S3_DOOR = ["jump 2", "to 1218", "dir 0", "clear 200"]
S3_SOLUTION = S3_FLOOR1 + S3_FLOOR2 + S3_STONE + S3_FLOOR3 + S3_ROOF + S3_STEP + S3_DOOR

STAGE3 = {
    "spawn": v(72, 528), "kill_y": KILL_Y, "props": props(528),
    "solids": [r(0, 528, 96, 48), r(144, 528, 48, 48), r(240, 528, 48, 48), r(336, 528, 48, 48), r(96, 432, 240, 48), r(384, 480, 48, 48),
               r(432, 432, 48, 48), r(528, 432, 48, 48), r(624, 432, 48, 48), r(720, 432, 48, 48), r(480, 336, 240, 48),
               r(816, 336, 48, 48), r(912, 336, 48, 48), r(1008, 336, 48, 48), r(1104, 336, 48, 48), r(816, 240, 144, 48), r(1200, 240, 96, 48)],
    "nodes": [
        clock(),
        cell("F1a", 96, 528), cell("F1b", 192, 528), cell("F1c", 288, 528),
        cell("F2a", 480, 432), cell("F2b", 576, 432), cell("F2c", 672, 432),
        cell("F3a", 864, 336), cell("F3b", 960, 336), cell("F3c", 1056, 336),
        switch("Trust", right_of(698, 384, 48)),
        cell("Stone", 768, 384, beat_to=v(48, 0), from_with=Path("../Trust")),
        block("RoofSlides", r(960, 240, 48, 48), trigger_rect=right_of(959, 288, 48), steps=[{"to": v(-48, 0), "speed": 300.0}]),
        block("RoofDrops", r(1008, 240, 48, 48), steps=[{"to": v(0, 48), "speed": 300.0}], **follow("RoofSlides")),
        trap("Rest", "hidden_spikes", {"spikes_pos": v(624, 420), "count": 2, "up_time": -1.0, "pop_time": 0.07, "trigger_rect": r(636, 396, 24, 36),
                                       "zone_require": "grounded", "trigger_delay": 2.65}),
        block("RoofEnd", r(1056, 240, 48, 48), trigger_rect=r(1057, 204, 46, 36), zone_require="grounded", trigger_delay=0.6, steps=[{"to": v(0, 480), "speed": 600.0, "hide": True}]),
        block("LastStep", r(1152, 288, 48, 48), trigger_rect=r(1153, 252, 46, 36), zone_require="grounded", trigger_delay=0.5, steps=[{"to": v(0, 480), "speed": 600.0, "hide": True}]),
        ("exit", "Exit", {"position": v(1224, 240)}),
    ],
    "def": d(mechanic="beat_block", naive_dies=False, solution=S3_SOLUTION, par=30.0, deaths=(5, 14),
             goal="One hole for every breath of the floor. Then it stops keeping its word.",
             tags=["timing", "patience", "memory"]),
    "name": "Every Other Floor",
    "map": [
        ("R1", "R27-3-1, -2: every second cell of all three floors slides away for 1.2 s and comes back for 1.2 s; a life starts with whole floors",
         ["Clock", "F1a", "F1b", "F1c", "F2a", "F2b", "F2c", "F3a", "F3b", "F3c"], "RETAINED"),
        ("R2", "R27-3-3: the second step was safe until he has nearly reached it; from then on it goes with the floors", ["Stone", "Trust"], "RETAINED"),
        ("R3", "R27-3-4: a piece of the roof drops as a wall in front of him while the piece beside it opens: the way on is over it", ["RoofDrops", "RoofSlides"], "RETAINED"),
        ("R4", "R27-3-5: whoever stands on a hole falls out of the room", ["@terrain"], "RETAINED"),
        ("R5", "R27-3-6: the picture trembles with every change", ["Clock"], "RETAINED"),
        ("A1", "A27-3-1: one of the safe cells grows teeth when he has rested there for more than one breath", ["Rest"], "ADDED"),
        ("A2", "A27-3-2: the last two resting places, the end of the roof and the last step, give way about half a second after he has landed on them", ["RoofEnd", "LastStep"], "ADDED"),
    ],
    "wrong": [
        ("rest on the wrong cell", ["to 210", "dir 0", "wait 200"], ["F1b"]),
        ("walk on without the beat", ["to 258", "dir 0", "wait 45", "to 306", "dir 0", "wait 120"], []),
        ("rest on the good cell", S3_FLOOR1 + S3_FLOOR2[:4] + ["wait 300"], ["Rest"]),
        ("trust the second step", S3_FLOOR1 + S3_FLOOR2 + S3_STONE + ["wait 200"], ["Stone"]),
        ("stop at the wall", S3_FLOOR1 + S3_FLOOR2 + S3_STONE + S3_FLOOR3 + ["dir 0", "wait 150"], ["RoofDrops"]),
        ("rest on the roof", S3_FLOOR1 + S3_FLOOR2 + S3_STONE + S3_FLOOR3 + S3_ROOF + ["wait 200"], ["RoofEnd"]),
        ("rest on the last step", S3_FLOOR1 + S3_FLOOR2 + S3_STONE + S3_FLOOR3 + S3_ROOF + S3_STEP + ["wait 200"], ["LastStep"]),
    ],
    "why": "In the reference every cell that stays is safe for ever and the last step is a place to breathe; ours takes one of the cells back and hurries him over the end.",
    "decisions": [
        "UNKNOWN: the line at which the second step joins in (between 812 and 892 there) → our x 698, just before the end of the floor",
        "UNKNOWN: what a cell does to a Nib who stands on it → it slides away under him, as in the one case seen",
        "UNKNOWN: whether the roof piece can crush him → no, it stops him or pushes him",
        "UNKNOWN: the side edges → walls of the screen as usual",
    ],
}

# ---- 027·4 Pits and Pillars: every pit grows teeth on the clock; pillars are safe, until they are not ---------------------------
UP, UP_F, LO, LO_F = 192.0, 240.0, 432.0, 480.0
S4_PILLARS = ["tick 2", "wait 8", "to 1040", "jump 2", "to 936", "dir 0", "grounded", "tick 4", "wait 8", "to 840", "jump 2", "to 748", "dir 0", "grounded"]
S4_LEFT = ["tick 6", "wait 8", "to 600", "jump 2", "to 510", "dir 0", "grounded", "tick 8", "wait 8", "to 480", "jump 2", "dir l", "grounded", "to 128", "dir 0", "grounded", "to 210", "dir 0"]
S4_PIT_E = ["tick 10", "wait 8", "to 372", "jump 2", "to 446", "dir 0", "grounded"]
S4_SWAP = ["tick 12", "wait 8", "to 576", "dir 0", "tick 14", "wait 8", "to 625", "jump 2", "dir r", "to 745", "grounded", "jump 2", "to 808", "dir 0", "grounded"]
S4_PIT_G = ["tick 16", "wait 8", "to 830", "jump 2", "to 930", "dir 0", "grounded"]
S4_DOOR = ["tick 18", "wait 8", "dir r", "to 1040", "jump 2", "dir r", "clear 200"]
S4_SOLUTION = S4_PILLARS + S4_LEFT + S4_PIT_E + S4_SWAP + S4_PIT_G + S4_DOOR

STAGE4 = {
    "spawn": v(1226, UP), "kill_y": KILL_Y, "props": props(LO_F),
    "solids": [r(0, UP, 96, 96), r(144, UP, 240, 96), r(384, UP_F, 912, 48), r(720, UP, 48, 48), r(912, UP, 48, 48), r(1104, UP, 192, 48),
               r(0, LO, 240, 96), r(240, LO_F, 816, 48), r(432, LO, 48, 48), r(672, LO, 48, 48), r(912, LO, 48, 48), r(1104, LO, 192, 96)],
    "nodes": [
        # the teeth come up 0.1 s after an odd tick and are down 0.04 s after an even one: trembling from 0.17 s before they rise
        # until 0.1 s into it, and for 0.2 s after they have sunk (R27-4-2)
        # 1.5 pt, was 3 (owner, 2026-12-22: "the trembling feels a bit strong, too easy to notice"); the reference moves ≈ 2 px
        clock(shake=1.5, shake_windows=[v(-0.07, 0.27), v(0.04, 0.2)]),
        teeth("PitA", 960, UP_F, 6, 1), teeth("PitB", 768, UP_F, 6, 1), teeth("PitC", 528, UP_F, 8, 1), teeth("PitD", 384, UP_F, 6, 1),
        block("PillarC", r(528, UP, 48, 48), trigger_rect=left_of(614, 130, 110), zone_dir=-1, steps=[{"to": v(-48, 0), "speed": 290.0}]),
        switch("OnB", r(721, 156, 46, 36), zone_require="grounded"),
        teeth("PillarB", 720, UP, 2, 1, from_with=Path("../OnB"), from_rises=2),
        teeth("PitE", 240, LO_F, 8, 1),
        switch("Past", right_of(480, 380, 100), zone_dir=1),
        teeth("PitF", 480, LO_F, 8, 1, until_with=Path("../Past")),
        teeth("PillarF", 672, LO, 2, 1, from_with=Path("../Past")),
        teeth("PitG", 720, LO_F, 8, 1), teeth("PitH", 960, LO_F, 4, 1), teeth("HoleTeeth", 1056, LO_F, 2, 1, until_with=Path("../Hole"), until_gone=True),
        block("PillarG", r(792, LO_F, 48, 48), start_hidden=True, hold_triggers=[r(793, 396, 46, 36)], hold_require="grounded",
              steps=[{"to": v(0, -48), "time": 0.1}, {"hold": 0, "wait": 2.2, "to": v(0, 0), "time": 0.1}], **follow("PillarF", 0.5)),
        block("Hole", r(1056, LO_F, 48, 48), trigger_rect=right_of(957, 340, 140), zone_dir=1, steps=[{"to": v(48, 0), "speed": 290.0}]),
        ("exit", "Exit", {"position": v(1224, LO)}),
    ],
    "def": d(mechanic="beat_spikes", difficulty=6, solution=S4_SOLUTION, par=32.0, deaths=(7, 18),
             goal="Pits kill, pillars save. Once he believes it, it is turned round.",
             tags=["timing", "patience", "memory", "bait"]),
    "name": "Pits and Pillars",
    "map": [
        ("R1", "R27-4-1, -2: every pit grows teeth for one beat and is bare for the next; the picture trembles with it",
         ["Clock", "PitA", "PitB", "PitC", "PitD", "PitE", "PitF", "PitG", "PitH", "HoleTeeth"], "RETAINED"),
        ("R2", "R27-4-3: the third pillar slides away from under the jump", ["PillarC"], "RETAINED"),
        ("R3", "R27-4-4: a pit and the pillar behind it change roles once he is on his way: the pit is safe, the pillar has the teeth", ["PillarF", "PitF", "Past"], "RETAINED"),
        ("R4", "R27-4-5: half a second later a pillar rises in the widest pit", ["PillarG"], "RETAINED"),
        ("R5", "R27-4-6: the end of the last pit opens in front of the door", ["Hole"], "RETAINED"),
        ("A1", "A27-4-1: the second pillar is safe for one beat only: the next time the teeth come up, they come up there too", ["PillarB", "OnB"], "ADDED"),
        ("A2", "A27-4-2: the pillar that came to help goes down again 2.2 s after he has landed on it", ["PillarG"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 200"], ["PitA"]),
        ("rest on the second pillar", S4_PILLARS + ["wait 300"], ["PillarB"]),
        ("jump for the third pillar where it is", S4_PILLARS + ["tick 6", "wait 8", "to 650", "jump 2", "to 580", "dir 0", "wait 150"], ["PillarC"]),
        ("rest on the pillar after the pit", S4_PILLARS + S4_LEFT + S4_PIT_E + ["tick 12", "wait 8", "to 625", "jump 2", "to 690", "dir 0", "wait 150"], ["PillarF"]),
        ("rest on the pillar that came to help", S4_PILLARS + S4_LEFT + S4_PIT_E + S4_SWAP + ["wait 300"], ["PillarG"]),
        ("run to the door", S4_PILLARS + S4_LEFT + S4_PIT_E + S4_SWAP + S4_PIT_G + ["tick 18", "wait 8", "dir r", "wait 120"], ["Hole"]),
    ],
    "why": "The reference changes the roles once and warns him with nothing else; ours lets two more pillars run out while he counts.",
    "decisions": [
        "The picture trembles 0.17 s BEFORE the teeth come up, as in the reference (0.15–0.2 s): the owner's exception to VTC for this stage, 2026-12-21",
        "UNKNOWN: the exact line of the change of roles → the moment he leaves the fifth pillar to the right",
        "UNKNOWN: what happens if he goes back after it → nothing changes back",
        "UNKNOWN: whether the slid pillar can crush → no",
    ],
}

# ---- 027·5 Left Is Right: every tick swaps the two buttons; the bombs forbid waiting ---------------------------------------------
B = 384.0
S5_TO2 = ["to 176", "jump 2", "to 270", "dir 0", "grounded"]
S5_TO3 = ["tick 1", "wait 4", "to 320", "jump 2", "to 416", "dir 0", "grounded"]
S5_TO4 = ["tick 2", "wait 4", "to 464", "jump 2", "to 560", "dir 0", "grounded"]
S5_TO5 = ["tick 3", "wait 4", "to 608", "jump 2", "to 704", "dir 0", "grounded"]
S5_TO6 = ["tick 4", "wait 4", "to 752", "jump 2", "to 848", "dir 0", "grounded"]
S5_TO7 = ["tick 5", "wait 4", "to 896", "jump 2", "to 992", "dir 0", "grounded"]
S5_TO8 = ["tick 6", "wait 4", "to 1040", "jump 2", "dir r", "clear 200"]
S5_SOLUTION = S5_TO2 + S5_TO3 + S5_TO4 + S5_TO5 + S5_TO6 + S5_TO7 + S5_TO8
BOMBS = [168, 263, 313, 408, 457, 552, 600, 697, 743, 840, 891, 985, 1034]

STAGE5 = {
    "spawn": v(75, B), "kill_y": KILL_Y, "props": props(B, open_sides=True),
    "solids": [r(0, B, 192, 96), r(240, B, 96, 96), r(528, B, 96, 96), r(672, B, 96, 96), r(816, B, 96, 96), r(960, B, 96, 96), r(1104, B, 192, 96)],
    "nodes": [
        clock(shake=1.5),        # was 3: as in 027·4
        trap("Swap", "control_rule", {"show_cue": False, "beat_with": Path("../Clock"), "beat_reverse": True}),
        block("Third", r(384, B, 96, 96), trigger_rect=r(385, 348, 94, 36), zone_require="grounded", trigger_delay=2.5, steps=[{"to": v(0, 480), "speed": 600.0, "hide": True}]),
        trap("Bombs", "shells", {"origins": [v(x, -24) for x in BOMBS], "delays": [round(0.213 + 0.333 * i, 3) for i in range(13)], "speed": 144.0, "size": v(36, 48),
                                 "trigger_rect": r(673, 348, 94, 36), "zone_require": "grounded"}),
        trap("Door", "moving_exit", {"anchors": [v(1176, B), v(1248, B)], "triggers": [r(1105, 348, 180, 36)], "zone_require": "grounded", "hop_times": [0.24], "hop_linear": True}),
    ],
    "def": d(mechanic="control_rule", difficulty=7, naive_dies=False, solution=S5_SOLUTION, par=14.0, deaths=(10, 30),
             goal="His thumbs learn it before he does.",
             tags=["timing", "inversion", "memory", "keep_moving"]),
    "name": "Left Is Right",
    "map": [
        ("R1", "R27-5-1, -3: Left and Right swap on every tick, at once, for a held button and in the air too; the jump is never touched", ["Clock", "Swap"], "RETAINED"),
        ("R2", "R27-5-2: the only sign: the things in the room tremble a little, the buttons do not", ["Clock"], "RETAINED"),
        ("R3", "R27-5-5: the edge of the screen kills", ["@stage.open_sides"], "RETAINED"),
        ("R4", "R27-5-6: seven gaps, each good for one jump that no tick may cut in two", ["@terrain"], "RETAINED"),
        ("R5", "R27-5-7, -8, -9, -10: his landing on the fifth block starts thirteen bombs that sweep the way from left to right", ["Bombs"], "RETAINED"),
        ("A1", "A27-5-1: the third block goes down 2.5 s after he has landed on it: two ticks to understand, not more", ["Third"], "ADDED"),
        ("A2", "A27-5-2: the door steps aside, toward the deadly edge, when he lands on the last block", ["Door"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["press r", "wait 200"], []),
        ("hold Right over the first tick", ["wait 60", "press r", "wait 150"], []),
        ("jump just before a tick", S5_TO2 + ["tick 1", "wait 50", "press l", "wait 8", "jump 2", "press l", "wait 150"], []),
        ("rest on the third block", S5_TO2 + S5_TO3 + ["wait 250"], ["Third"]),
        ("rest on the fifth block", S5_TO2 + S5_TO3 + S5_TO4 + S5_TO5 + ["wait 420"], ["Bombs"]),
        ("the right button one tick too late", S5_TO2 + S5_TO3 + S5_TO4 + S5_TO5 + S5_TO6 + S5_TO7 + S5_TO8[:4] + ["to 1150", "dir 0", "tick 7", "press r", "wait 60"], ["Door"]),
    ],
    "why": "The reference let him stand on the first four blocks for as long as he liked, and its last jump could slide into the door; ours keeps the "
           "clock in his neck from the third block on and asks for one more run at the end, with the right button.",
    "decisions": [
        "UNKNOWN: whether the right edge kills → yes, like the left one",
        "UNKNOWN: whether a blast on the ground kills → yes, as every blast in our game",
        "UNKNOWN: whether the bombs can be started twice → no",
        "The trembling is a sign of the game, not the Screen Shake effect: it stays when Screen Shake is off or Reduced Motion is on (owner, 2026-12-21)",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
