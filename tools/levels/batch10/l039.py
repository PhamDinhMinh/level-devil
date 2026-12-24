# Level 039 · Every Two Seconds (D6). Batch 10 — built without a stop at the design gate (owner, 2026-12-23; built 2026-12-24), not in production.
# Research: docs/research/batch10_l39_measured.md (authoritative). The level's idea: gravity turns over by the clock, two seconds up (weak), two down (as usual).
# Rooms are ours: mirrored, with other distances. Speeds, times and trigger distances are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Every Two Seconds",
    "reference": "reference L39",
    "goal": "What goes up comes down. Two seconds later.",
    "tags": ["timing", "vertical", "reading", "pressure"],
    "world": 2,
}

KILL_Y = 760.0
TURN = 2.0           # s: the first turn, and from one to the next
V = 300.0            # pt/s: roofs, doors and tiles that run


def props(floor, **kw):
    return dict(ref_props(floor), **kw)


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


def right_of(c, y, h, w=40):
    """A zone that a Nib going right enters when his centre passes c."""
    return r(c + 12, y, w, h)


def left_of(c, y, h, w=40):
    return r(c - 12 - w, y, w, h)


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True, "mechanic": "control_rule"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


def clock(pull, air=1.0, **kw):
    """The level's clock and what it does to him: pulled up at `pull` pt/s² from every odd tick to the next even one."""
    return [trap("Clock", "beat", dict({"first": TURN, "period": TURN, "shake": 2.5, "shake_time": 0.2, "shake_delay": 0.05}, **kw)),
            trap("Pull", "control_rule", {"show_cue": False, "beat_with": Path("../Clock"), "beat_pull": float(pull), "beat_pull_air": float(air)})]


def shrink(name, x, w, way, time, **kw):
    """A piece of the ceiling that draws back to its right (way 1) or left (-1) end and is gone."""
    return block(name, r(x, 0, w, 48), steps=[{"to": v(way * w / 2, 0), "size": v(1, 48), "time": time, "hide": True}], **kw)


def step(name, x, y, w=96):
    return ("oneway", name, {"rect": r(x, y, w, 6)})


# ---- 039·1 Hang Time --------------------------------------------------------------------------------------------------------------------
S1_C, S1_U, S1_L = 48.0, 288.0, 528.0      # ceiling, upper and lower floor (slab of 48)
S1_ROW = 504.0                             # the lower row, 10 teeth; the upper one 48 further right
S1_GO = 144.0
S1_LINE = 584.0                            # 40 before the middle of the row
S1_PAST = 800.0                            # the same line once more, for the row at its second place


S1_UP = f("to 830|dir 0|tick 1|wait 20|dir l")
S1_DOWN = S1_UP + f("to 510|dir 0|tick 2|dir l|to 96|dir 0|tick 4|grounded|dir r")          # over the upper row, down the opening
S1_BACK = S1_DOWN + f("to 592|dir l|to 575|dir 0|tick 6|grounded|to 615|dir 0|tick 7")       # the row has gone ahead; he waits at its near end

STAGE1 = {
    "spawn": v(1176, S1_U), "kill_y": KILL_Y, "props": props(S1_L),
    "solids": [r(0, 0, 1296, S1_C), r(0, S1_C, 48, 672), r(1248, S1_C, 48, 672), r(144, S1_U, 1104, 48), r(48, S1_L, 1200, 192)],
    "nodes": clock(219) + [
        spikes_up("Upper", 552, S1_U, 10),
        trap("Barbs", "hidden_spikes", {"spikes_pos": v(312, S1_C), "count": 5, "ceiling": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.06,
                                        "trigger_rect": left_of(492, S1_C, 60)}),
        trap("Lower", "spike_runner", {"start": v(S1_ROW + 120, S1_L - 7.5), "count": 10, "trigger_rect": right_of(S1_LINE, 336, 192, 24),
                                       "hold_triggers": [right_of(S1_PAST, 336, 192, 24)],
                                       "steps": [{"to": v(S1_ROW + 120 + S1_GO, S1_L - 7.5), "speed": 225.0}, {"hold": 0, "to": v(S1_ROW + 120 + S1_GO + 96, S1_L - 7.5), "speed": 225.0}]}),
        ("exit", "Exit", {"position": v(1176, S1_L), "enter_airborne": True}),
    ],
    "def": d(solution=S1_BACK + f("wait 24|dir r|to 1015|dir 0|tick 8|dir r|clear 200"), par=17.5, deaths=(4, 12),
             goal="Teeth too wide to jump. There is another way over them, now and then.", tags=["timing", "vertical", "patience", "backtrack"]),
    "name": "Hang Time",
    "map": [
        ("R1", "R39-1-1, -1a, -1b: 2.0 s after he appears gravity turns over, and every 2.0 s from then on; up is weak (219 pt/s²), down is as always", ["Clock", "Pull"], "RETAINED"),
        ("R2", "R39-1-2: the picture trembles for 0.2 s with every turn, never before it", ["Clock"], "RETAINED"),
        ("R3", "two floors, a row of teeth of 240 on each: twice as wide as a jump, he has to hang under the ceiling and walk over it there", ["Upper", "Lower"], "RETAINED"),
        ("R4", "R39-1-3: downstairs the whole row runs along with him, 144 pt at 225 pt/s, once he passes the line 40 before its middle: he has to turn back and go again", ["Lower"], "RETAINED"),
        ("R5", "R39-1-5, -6: the door is real, straight below the start, also from the air", ["@terrain", "@exit"], "RETAINED"),
        ("A1", "A39-1-1: upstairs teeth come out of the ceiling just behind the row, before him who goes on walking along it: he has to stop as soon as he is over", ["Barbs"], "ADDED"),
        ("A2", "A39-1-2: on the second go the lower row runs once more, 96 pt: who only sets off when he hangs still falls into its end", ["Lower"], "ADDED"),
    ],
    "wrong": [
        ("run on without a stop", f("dir l|wait 200"), []),
        ("jump over the teeth", f("to 812|jump 30|wait 60"), []),
        ("walk on along the ceiling", S1_UP + f("wait 200"), ["Barbs"]),
        ("over the lower row in one go", S1_DOWN + f("wait 300"), ["Lower"]),
        ("hang first, then set off", S1_BACK + f("wait 72|dir r|to 1015|dir 0|wait 120"), ["Lower"]),
    ],
    "why": "In the reference the ceiling is a safe road and the row downstairs moves only once. Here the ceiling ends where he feels safest, and the second go over the row has to be begun while he is still on his way up.",
    "decisions": [
        "The row's two moves: the first at x 584 (40 before its middle), the second at 800 (32 after the middle of its second place), only when the first is over",
        "Second go: he has 2.0 s up and 0.35 s of falling; hanging first (1.2 s) and then 278 pt of row leaves 0.05 s in the reference, with 96 more it is lost. Setting off as soon as his feet are over the teeth has 0.5 s to spare",
        "The teeth in the ceiling are 5 of 24, 0.2 s of walking before him, and end 24 before the row: he can hang in the 110 between and wait",
        "UNKNOWN: whether the lower row also starts for one who walks -> by place only, any height; nobody can stand there",
    ],
}


# ---- 039·2 Mind the Roof ------------------------------------------------------------------------------------------------------------------
S2_F = 432.0                                # the floor; the passage under it is one cell high, the pit with the door two
S2_A, S2_B, S2_CT = 912.0, 576.0, 288.0     # the tile of each part of the ceiling that stays
S2_PIT, S2_DOOR = 264.0, 336.0
S2_END = 408.0                              # the end of the passage


S2_WAY = f("dir l|tick 1|to 606|dir 0|tick 2|dir l|to 318|dir 0|tick 3|tick 4|dir l|to 76|dir 0|grounded")      # tile, tile, into the passage

STAGE2 = {
    "spawn": v(1176, S2_F), "kill_y": KILL_Y, "props": props(S2_F, kill_top_y=28.0),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(1152, 0, 96, 48), r(S2_A, 0, 48, 48),
               r(S2_END, S2_F, 1248 - S2_END, 288), r(96, S2_F, 48, 48), r(48, 528, S2_PIT - 48, 192), r(S2_PIT, 576, S2_END - S2_PIT, 144)],
    "nodes": clock(285, 0.8) + [
        shrink("OpenA1", 960, 192, -1, 1.5, trigger_rect=left_of(1160, 48, 384)),
        shrink("OpenA2", 816, 96, 1, 1.5, **follow("OpenA1")),
        shrink("OpenB1", 624, 192, -1, 1.5, trigger_rect=left_of(874, 48, 384)),
        shrink("OpenB2", 480, 96, 1, 1.5, **follow("OpenB1")),
        shrink("OpenC1", 336, 144, -1, 1.5, trigger_rect=left_of(536, 48, 384)),
        shrink("OpenC2", 48, 240, 1, 1.5, **follow("OpenC1")),
        trap("Bed", "hidden_spikes", {"spikes_pos": v(S2_B - 24, S2_F - 15), "count": 4, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.08,
                                      "trigger_rect": r(S2_B, 48, 48, 24)}),
        block("Roof", r(144, S2_F, S2_END - 144, 48), trigger_rect=right_of(127, 480, 48),
              steps=[{"to": v((S2_END - 144) / 2, 0), "size": v(1, 48), "time": (S2_END - 144) / V, "hide": True}]),
        trap("Barbs", "hidden_spikes", dict({"spikes_pos": v(96, 480), "count": 2, "ceiling": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.06,
                                            "trigger_rect": r(96, 480, 48, 48), "trigger_delay": 0.15})),
        block("Second", r(S2_B, 0, 48, 48), steps=[{"to": v(0, -60), "speed": V, "hide": True}], **follow("Roof")),
        block("Last", r(S2_CT, 0, 48, 48), carry_x=False, steps=[{"to": v(48 - S2_CT, 0), "speed": V}], **follow("Roof", 1.0)),
        ("exit", "Exit", {"position": v(S2_DOOR, 576), "enter_airborne": True}),
    ],
    "def": d(solution=S2_WAY + f("dir r|to 160|dir 0|tick 5|wait 50|dir l|to 76|dir 0|tick 6|wait 45|dir r|clear 120"),
             par=14.0, deaths=(5, 14),
             goal="A roof over your head is a good thing to have. Every other two seconds.", tags=["timing", "vertical", "platform", "backtrack", "pressure"]),
    "name": "A Roof Over Your Head",
    "map": [
        ("R1", "R39-2-1, -2, -8: the clock again, stronger (285 pt/s²); the top is open wherever the ceiling is: who has nothing over his head is gone", ["Clock", "Pull"], "RETAINED"),
        ("R2", "R39-2-3, -4, -5: the ceiling opens in three parts, each when he comes near it, in 1.5 s; one tile of each stays, and only that can hold him", ["OpenA1", "OpenA2", "OpenB1", "OpenB2", "OpenC1", "OpenC2"], "RETAINED"),
        ("R3", "R39-2-6: down in the passage, on the way to the door, its roof runs away before him, 300 pt/s, just when it goes up again", ["Roof"], "RETAINED"),
        ("R4", "R39-2-7: a second after that the last tile slides into the corner over the gap; he has to go up after it (ours: the second tile goes with the roof)", ["Last", "Second"], "RETAINED"),
        ("R5", "R39-2-11: from the corner to the door in one single 'down', with 0.3 s to spare", ["@terrain", "@exit"], "RETAINED"),
        ("A1", "A39-2-1: while he hangs under the second tile, teeth come up on the floor below him: he has to drop to the side", ["Bed"], "ADDED"),
        ("A2", "A39-2-2: the one piece of the passage's roof that stays grows teeth underneath once he has walked below it: waiting there, or fleeing back, is death", ["Barbs"], "ADDED"),
    ],
    "wrong": [
        ("stand still in the open", f("to 800|dir 0|wait 300"), ["OpenA1"]),
        ("let go under the second tile", f("dir l|tick 1|to 606|dir 0|tick 2|wait 100"), ["Bed"]),
        ("run for the door through the passage", S2_WAY + f("dir r|wait 200"), ["Roof", "Last"]),
        ("drop through the gap already running", f("dir l|tick 1|to 606|dir 0|tick 2|dir l|to 300|dir 0|tick 3|tick 4|dir l|to 82|dir r|wait 260"), ["Roof", "Last"]),
        ("wait below the piece that stays", S2_WAY + f("dir r|to 112|dir 0|wait 200"), ["Barbs"]),
        ("the roof runs: back below the piece that stays", S2_WAY + f("dir r|to 140|dir l|to 118|dir 0|wait 200"), ["Barbs", "Roof"]),
    ],
    "why": "In the reference the tile that stays over the passage would hold him in peace until it goes down again. Ours bites, so the open sky is the only way; and what holds him in the middle of the room has a bed of teeth under it.",
    "decisions": [
        "UNKNOWN: whether the piece over the passage holds him in the reference -> it would have to (its underside is 48 over the floor), which makes waiting there the easy way out. Ours grows teeth there once he has walked below it; walking under them does nothing",
        "The door is 216 + 48 from the gap (reference 302), where the owner had 0.01 and 0.06 s to spare: here about 0.3 s. One place nearer and who ran straight through the passage was in the door 0.4 s after it had turned, without ever going up",
        "The pull is 285 and not 275, and he dies when his head is out: who is caught beside the door, a place deeper than the passage, would else live through that turn by a hair and could come back to the door from above",
        "The second tile leaves with the roof: with luck one could drift from the pit to its edge, live, and come back to the door over the open passage, past the whole last part",
        "The first tile is a decoy as in the reference: who walks on without a stop is lifted beside the second",
        "Who lets go in the corner without a step at once has lost nothing but time: he stands below the tile, goes up to it again and gets another try",
        "The bed under the second tile is 96 wide and comes up when he is 24 below it: 0.3 s before he drops, 0.7 s of falling to get 60 aside",
    ],
}


# ---- 039·3 Going Down? --------------------------------------------------------------------------------------------------------------------
S3_L, S3_R, S3_F = 240.0, 1056.0, 528.0     # 17 cells, open at the top
S3_PIT = 576.0
S3_P = S3_PIT + 24 - 120                    # the platform, 240 wide, over the pit
S3_V = 121.0
S3_Y = 348.0                                # the middle of the switches on the walls


def S3_switch(name, x, y, w, h, base, zone, **kw):
    """Comes out of its wall or floor (step 1) and is pressed by whoever comes within 48 of it (step 2)."""
    out = v(-12 * base[0], -12 * base[1])
    half = v(-6 * base[0], -6 * base[1])
    return block(name, r(x, y, w, h), solid=False, nub=True, nub_base=v(*base), start_hidden=True, hold_in_turn=True, hold_triggers=[zone],
                 steps=[{"to": out, "time": 0.07}, {"hold": 0, "to": half, "time": 0.05}], **kw)


def S3_bar(n, src):
    return block("Bar%d" % n, r(S3_PIT, S3_F + 12 * (n - 1), 48, 6), steps=[{"to": v(0, 0), "time": 0.02, "hide": True}], **follow(src, 0.10, "step_started", 2))


S3_ONE = f("wait 20|dir l|to 258|dir 0|tick 1|wait 58|dir r|tick 2")                         # first switch, under the platform, down
S3_TWO = S3_ONE + f("dir r|to 1036|dir 0|tick 3|wait 52|dir l")                              # second switch
S3_THREE = S3_TWO + f("to 350|dir 0|tick 5")
S3_FOUR = S3_THREE + f("wait 40|dir r|to 370|dir 0|tick 6|dir r|to 890|dir 0|tick 7")
S3_SOLUTION = S3_FOUR + f("wait 10|dir l|to 720|dir 0|tick 8|wait 4|dir l|to 612|dir 0|clear 200")

STAGE3 = {
    "spawn": v(S3_PIT + 24, S3_F), "kill_y": KILL_Y, "props": props(S3_F, kill_top_y=40.0),
    "solids": [r(0, 0, S3_L, 720), r(S3_R, 0, 1296 - S3_R, 720), r(S3_L, S3_F, S3_PIT - S3_L, 192), r(S3_PIT + 48, S3_F, S3_R - S3_PIT - 48, 192), r(S3_PIT, 624, 48, 96)],
    "nodes": clock(262) + [
        trap("First", "first_input", {"actions": Raw('PackedStringArray("move_left", "move_right")')}),
        block("Platform", r(S3_P, 48, 240, 48), carry_x=False, loop=True, behind_terrain=False,
              pace_with=[Path("../Switch3")], pace_speeds=Raw("Array[float]([200.0])"),
              steps=[{"to": v(S3_L - S3_P, 0), "speed": S3_V}, {"to": v(S3_R - 240 - S3_P, 0), "speed": S3_V}, {"to": v(72, 0), "speed": S3_V},
                     {"to": v(132, 0), "speed": S3_V}], **follow("First")),
        trap("Barbs", "hidden_spikes", dict({"spikes_pos": v(S3_P + 168, 96), "count": 3, "ceiling": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.08,
                                             "rides_on": Path("../Platform")}, **follow("Switch2", 0.1, "step_started", 2))),
        S3_switch("Switch1", S3_L - 12, S3_Y - 12, 12, 24, (-1, 0), r(S3_L, S3_Y - 24, 48, 48), **follow("First", 0.25)),
        S3_switch("Switch2", S3_R, S3_Y - 12, 12, 24, (1, 0), r(S3_R - 48, S3_Y - 24, 48, 48), **follow("Switch1", 0.27, "step_started", 2)),
        S3_switch("Switch3", 336 - 12, S3_F, 24, 12, (0, 1), r(336 - 24, S3_F - 48, 48, 48), **follow("Switch2", 0.27, "step_started", 2)),
        S3_switch("Switch4", 912 - 12, S3_F, 24, 12, (0, 1), r(912 - 24, S3_F - 48, 48, 48), **follow("Switch3", 0.27, "step_started", 2)),
        S3_bar(4, "Switch1"), S3_bar(3, "Switch2"), S3_bar(2, "Switch3"), S3_bar(1, "Switch4"),
        ("exit", "Exit", {"position": v(S3_PIT + 24, 624), "enter_airborne": True}),
    ],
    "def": d(solution=S3_SOLUTION, par=19.0, deaths=(5, 14),
             goal="Four switches, four bars, one lift that does not wait.", tags=["timing", "vertical", "reading", "platform"]),
    "name": "Going Down?",
    "map": [
        ("R1", "R39-3-1, -2, -3: the clock, 262 pt/s²; no ceiling: who floats up from the floor is out of the top just before it turns back", ["Clock", "Pull"], "RETAINED"),
        ("R2", "R39-3-4, -5, -6: the only thing up there is a sliding platform, 240 wide, 121 pt/s from wall to wall, doubling back once a lap; it starts with his first step", ["First", "Platform"], "RETAINED"),
        ("R3", "R39-3-7, -8, -10: four switches, one after the other: wall, other wall, floor, floor; each comes out when the one before is pressed", ["Switch1", "Switch2", "Switch3", "Switch4"], "RETAINED"),
        ("R4", "R39-3-9: each takes one bar off the door's shaft, the lowest first", ["Bar1", "Bar2", "Bar3", "Bar4"], "RETAINED"),
        ("R5", "R39-3-11: the door at the bottom of the shaft is real", ["@terrain", "@exit"], "RETAINED"),
        ("A1", "A39-3-1: with the second switch teeth grow under the near end of the platform, for good", ["Barbs"], "ADDED"),
        ("A2", "A39-3-2: with the third switch the platform gets faster, 200 pt/s", ["Platform"], "ADDED"),
    ],
    "wrong": [
        ("press the first switch and stay at the wall", f("wait 20|dir l|to 258|dir 0|tick 1|wait 200"), ["Switch1"]),
        ("run to the pit first", f("wait 20|dir l|to 300|dir r|to 590|dir 0|wait 400"), ["First"]),
        ("leave the second switch too late", S3_ONE + f("dir r|to 1036|dir 0|tick 3|wait 62|dir l|wait 120"), ["Switch2", "Barbs"]),
        ("after the third switch straight on to the fourth", S3_THREE + f("dir r|wait 200"), ["Switch3"]),
    ],
    "why": "In the reference the platform is the same from the first switch to the last. Ours loses a third of its underside and then its patience.",
    "decisions": [
        "UNKNOWN: what makes the platform double back (seen once, 8.9 s after its start) -> it is part of its lap: wall, wall, a third of the way back, 60 pt the other way, on. The same in every life, so it can be learnt",
        "The pull is 262 and not 256, and he dies when his head is out: from the floor he leaves the picture 0.07 s before it turns (reference 0.03 s)",
        "The wall switches sit 36 pt lower than in the reference: the platform must still be in reach for one who set off at once",
        "The teeth take the last 72 of 240, on the side of the second switch: he has to be 80 pt further in than before, and the platform then carries them after him",
        "Faster from the third switch on: it comes over him by itself if he waits, but the bare part passes in 0.8 s",
        "He falls out of the last 'up' straight into the shaft if he steers; with the top bar gone the others are gone too, by the order of the switches",
    ],
}


# ---- 039·4 After You ----------------------------------------------------------------------------------------------------------------------
S4_L, S4_R, S4_T, S4_U, S4_F = 336.0, 960.0, 240.0, 336.0, 528.0     # 13 cells, two thick
S4_P = 480.0                                # the pillar's cell, and gap B
S4_D1, S4_D2, S4_D3 = 360.0, 936.0, 816.0


S4_RUN = f("dir r|to 990|dir 0|wait 15|dir l|to 504|dir 0|tick 2|wait 12|dir l|to 280|dir 0|tick 3|wait 62|dir r|tick 4")      # down, gap B, up beside the door: it runs
S4_BACK = S4_RUN + f("grounded|dir l|to 290|dir r|to 496|dir 0|tick 6|wait 12|dir r|to 928|dir 0|tick 8|wait 12|dir r|to 984|dir 0")      # down again, gap B, gap A, out

STAGE4 = {
    "spawn": v(S4_R - 24, S4_T), "kill_y": KILL_Y, "props": props(S4_F, kill_top_y=18.0),
    "solids": walls() + [r(S4_L, S4_T, S4_R - S4_L, S4_U - S4_T), r(48, S4_F, 1200, 192)],
    "nodes": clock(210, 0.88, quick_with=Path("../Gear"), quick_period=1.7) + [
        trap("First", "first_input", {"actions": Raw('PackedStringArray("move_left", "move_right")')}),
        block("Slab", r(S4_L, -96, S4_R - S4_L, 240), steps=[{"to": v(0, -240), "speed": V, "hide": True}], **follow("First")),
        block("Pillar", r(S4_P, S4_T, 48, 96), start_hidden=True, trigger_rect=r(S4_P - 36, 0, 120, S4_T - 4),
              steps=[{"to": v(0, -96), "speed": 420.0}, {"wait": 1.52, "to": v(0, 0), "speed": 420.0, "hide": True}]),
        block("Shift", r(696, 264, 48, 48), solid=False, trigger_rect=left_of(634, S4_U + 4, 188), zone_dir=-1, armed_by=Path("../TeethL"),
              steps=[{"to": v(48, 0), "time": 0.1}], switch_with=Path("../Back"), switch_signal=Sn("triggered"), switch_steps=[{"to": v(0, 0), "time": 0.1}]),
        block("Back", r(696, 264, 48, 48), solid=False, trigger_rect=right_of(538, S4_U + 4, 188), zone_dir=1, armed_by=Path("../Shift"), steps=[{"to": v(0, 0), "time": 0.02}]),
        trap("TeethL", "hidden_spikes", {"spikes_pos": v(S4_L, S4_U), "count": 6, "ceiling": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.07,
                                         "trigger_rect": left_of(S4_R, S4_U + 4, 188)}),
        trap("TeethR", "hidden_spikes", dict({"spikes_pos": v(S4_P, S4_U), "count": 18, "ceiling": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.07,
                                              "rides_on": Path("../Shift")}, **follow("TeethL"))),
        block("Gear", r(600, 264, 48, 48), solid=False, trigger_rect=r(48, 0, 1200, S4_F), zone_require="grounded", armed_by=Path("../Exit"), steps=[{"to": v(0, 0), "time": 0.02}]),
        trap("Stubs", "hidden_spikes", {"spikes_pos": v(S4_R - 48, S4_T - 15), "count": 2, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.08,
                                        "trigger_rect": r(S4_R, 60, 100, 150), "armed_by": Path("../Exit")}),
        trap("Exit", "moving_exit", {"anchors": [v(S4_D1, S4_T), v(S4_D2, S4_T), v(S4_D3, S4_T)], "triggers": [r(160, 0, 272, 292), r(S4_R, 60, 100, 150)],
                                     "zones_in_turn": True, "hop_linear": True, "hop_arcs": Raw("Array[float]([0.0, 0.0])"), "hop_times": Raw("Array[float]([1.92, 0.3])"),
                                     "door_enter_airborne": True}),
    ],
    "def": d(solution=S4_BACK + f("wait 60|jump 20|tick +5|wait 62|dir l|clear 200"), par=20.0, deaths=(6, 16),
             goal="The door is at the other end. It would rather not be.", tags=["timing", "vertical", "exit", "backtrack", "patience"]),
    "name": "After You",
    "map": [
        ("R1", "R39-4-2, -3: the clock, 210 pt/s²; on top of the platform every 'up' ends out of the picture, from the floor below it does not", ["Clock", "Pull"], "RETAINED"),
        ("R2", "R39-4-1: the slab over the platform leaves with his first step", ["First", "Slab"], "RETAINED"),
        ("R3", "R39-4-4: a pillar comes up out of the platform one cell before him and goes down again 1.75 s later", ["Pillar"], "RETAINED"),
        ("R4", "R39-4-5: teeth grow under the whole platform when he goes below it, all but one gap", ["TeethL", "TeethR"], "RETAINED"),
        ("R5", "R39-4-6, -7: the gap jumps from one end to the other and back, always to the end he is walking to", ["Shift", "Back"], "RETAINED"),
        ("R6", "R39-4-8, -9: when he comes up beside the door it runs to the other end, 300 pt/s, faster than he can", ["Exit"], "RETAINED"),
        ("A1", "A39-4-1: once the door has run the clock gets quicker, 1.7 s: from the floor he only just comes up to the platform, a jump at the turn helps", ["Clock", "Gear"], "ADDED"),
        ("A2", "A39-4-2: when he comes up beside it again it takes five more steps, and teeth stand where it stood", ["Exit", "Stubs"], "ADDED"),
    ],
    "wrong": [
        ("straight to the door", f("dir l|wait 300"), ["Pillar"]),
        ("after the door along the platform", S4_RUN + f("grounded|wait 60|dir r|wait 200"), ["Exit", "Gear"]),
        ("up under the teeth", f("dir r|to 990|dir 0|wait 15|dir l|to 700|dir 0|wait 200"), ["TeethL"]),
        ("up beside the door without a jump", S4_BACK + f("tick +5|wait 75|dir l|wait 200"), ["Stubs"]),
    ],
    "why": "In the reference the second way up is the first one again, with the door standing still at the end of it. Here the clock has got quicker meanwhile, so that he reaches the edge with nothing left, and the door has not finished running.",
    "decisions": [
        "UNKNOWN: whether the door also runs from one who comes along the platform -> yes, from the same distance; the pillar and the clock leave him no time for it anyway",
        "UNKNOWN: whether the gap goes to and fro for ever -> once each way; who needs it again waits beside the platform, where nothing is over him",
        "UNKNOWN: whether the teeth kill -> they do",
        "The quicker clock starts with his next landing after the door has run, not at once: that 'up' and the 'down' after it have their full time, else he would be carried out of the picture",
        "1.7 s from the floor is 303 pt, 15 above the platform: he lands on the teeth. A jump that is under way when it turns keeps its speed; landing a little early or late still helps, 10 frames of the press do. Too close to the turn it carries him out of the picture",
        "The teeth where the door stood come up beside him, not under him: they start with the door's hop, when his feet are above the platform",
        "Side walls where the reference shows none: he has no business there",
    ],
}


# ---- 039·5 Nothing Below --------------------------------------------------------------------------------------------------------------------
S5_BLOCK = 1200.0


def S5_give(name, x, y):
    """A thin step like the others that gives way a moment after he has landed on it."""
    return trap(name, "hidden_platform", {"platform_rect": r(x, y, 96, 6), "one_way": True, "line_look": True, "reveal": 2,
                                          "trigger_rect": r(x, y - 12, 96, 12), "zone_require": "grounded", "action": 1, "blink_count": 0, "trigger_delay": 0.45})


S5_UP = right_of(1148, 96, 234, 100)
S5_SIDE = r(1224, 96, 80, 154)

S5_FAR = f("tick 1|wait 52|dir r|tick 2|to 368|wait 6|dir 0|tick 3|wait 30|dir r")          # off the roof, past the pillar, up over the near steps
S5_DOOR = S5_FAR + f("tick 4|to 984|dir 0|tick 5|wait 8|dir r")                            # down the far steps, up below the second pillar

STAGE5 = {
    "spawn": v(69, 288), "kill_y": KILL_Y, "props": props(288, kill_top_y=24.0, open_sides=True),
    "solids": [r(0, 288, 96, 48), r(0, 144, 96, 48), r(336, 0, 48, 384), r(672, 0, 48, 96), r(1008, 0, 48, 384)],
    "nodes": clock(210) + [
        step("Low", 0, 528),
        step("R480", 336, 480), step("R432", 384, 432), step("R384", 432, 384), step("R336", 480, 336), step("R288", 528, 288),
        S5_give("L288", 768, 288), S5_give("L336", 816, 336), S5_give("L384", 864, 384), S5_give("L432", 912, 432), step("L480", 960, 480),
        step("Porch", 1152, 336),
        block("Square", r(672, 336, 48, 48), solid=False, behind_terrain=False, steps=[]),
        block("Stub", r(192, 48, 48, 48), solid=False, behind_terrain=False, steps=[]),
        block("Shelf", r(S5_BLOCK, 144, 48, 48), carry_x=False, trigger_rect=S5_UP, hold_triggers=[S5_SIDE], hold_in_turn=True,
              steps=[{"to": v(-48, 0), "time": 0.08}, {"hold": 0, "to": v(0, 0), "time": 0.08}]),
        trap("Exit", "moving_exit", {"anchors": [v(S5_BLOCK + 24, 144), v(S5_BLOCK - 24, 144), v(S5_BLOCK + 24, 144)], "triggers": [S5_UP, S5_SIDE], "zones_in_turn": True, "hop_linear": True,
                                     "hop_arcs": Raw("Array[float]([0.0, 0.0])"), "hop_times": Raw("Array[float]([0.08, 0.08])"), "door_enter_airborne": True}),
    ],
    "def": d(solution=S5_DOOR + f("to 1190|dir 0|tick 6|grounded|to 1230|dir 0|tick 8|grounded|dir l|to 1178|dir 0|tick 9|wait 75|dir r|clear 100"), par=20.0, deaths=(8, 22),
             goal="No floor today. You will hardly miss it.", tags=["timing", "vertical", "platform", "momentum", "exit"]),
    "name": "Nothing Below",
    "map": [
        ("R1", "R39-5-1, -6: the clock, 210 pt/s²; no floor and no ceiling: out of the picture is out, at the top, the bottom and the sides", ["Clock", "Pull"], "RETAINED"),
        ("R2", "R39-5-2: the square in the middle is only painted", ["Square"], "RETAINED"),
        ("R3", "R39-5-3: so is the stub beside the start", ["Stub"], "RETAINED"),
        ("R4", "R39-5-7: thin steps, open from below: he rises through them and lands on them", ["Low", "R480", "R432", "R384", "R336", "R288", "L480", "Porch"], "RETAINED"),
        ("R5", "R39-5-4: when he rises to the door its shelf slides one place over, onto his head", ["Shelf", "Exit"], "RETAINED"),
        ("A1", "A39-5-1: the steps behind the middle give way half a second after he has landed: no resting there", ["L288", "L336", "L384", "L432"], "ADDED"),
        ("A2", "A39-5-2: when he comes up on the free side of the shelf it slides back over him, once", ["Shelf", "Exit"], "ADDED"),
    ],
    "wrong": [
        ("run off", f("dir r|wait 200"), []),
        ("out before he has touched the roof", f("tick 1|dir r|wait 300"), []),
        ("trust the square in the middle", S5_FAR + f("to 690|dir 0|wait 200"), []),
        ("rest on the far steps", S5_FAR + f("tick 4|to 868|dir 0|wait 200"), ["L288"]),
        ("past the shelf on its far side", S5_DOOR + f("to 1152|dir l|to 1140|dir 0|wait 15|dir r|wait 120"), ["Shelf", "Exit"]),
    ],
    "why": "In the reference the far steps are where he gets his breath back, and once the shelf has moved the way up beside it is free. Ours does not let him stand there, and the shelf has one more move in it.",
    "decisions": [
        "The distances are nearly the reference's: the rise of one turn is 420 pt, whatever is changed in the room changes which step is too high to float from",
        "UNKNOWN: what sets the shelf off -> his place, 1148 going right, at any height below it",
        "UNKNOWN: whether the left edge kills in the reference -> both sides do",
        "The far steps give way 0.45 s after he has landed: enough for the next step, not for the next turn. The last one, below the pillar, stays",
        "The shelf slides back when he comes up on its free side, in front of him: he hangs below it, falls on the step again and has to go round to the other side",
    ],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
