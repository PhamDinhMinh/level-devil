# Level 047 · Dust Devil (D6–D7). Batch 18 — our own design (no reference: the original game ends at its Level 46), approved by the owner on
# 2026-12-25 and built the same day without a stop at the design gate. Not in production.
# Design: docs/research/batch17_l047_design.md (authoritative), docs/BATCH_17_DESIGN_GATE_REPORT.md. The level's idea: air is the only thing here that
# moves by itself. It is never seen before it blows; once it blows it is shown exactly (grains). Nib's jumps are no longer his own length, the places
# where he can stand still are decided by the walls, and what he does with his feet decides where the wind goes next.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Dust Devil",
    "reference": "our own design (Batch 17/18)",
    "goal": "You will not see the wind coming. You will see it going.",
    "tags": ["timing", "reading", "keep_moving", "wind"],
    "world": 3,
    "own_design": True,
}

KILL_Y = 760.0
ON, ZONE, FIRED = 0, 1, 2        # traps/wind.gd Start


def props(floor, **kw):
    return dict(ref_props(floor), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True, "mechanic": "wind"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


def wind(name, rect, drift, **kw):
    """Moving air (traps/wind.gd): drift pt/s added to Nib (whole in the air, 0.4 on the ground), grains while it blows, lees behind `shadows`."""
    return trap(name, "wind", dict({"rect": rect, "drift": float(drift)}, **kw))


def column(name, x, top, bottom, lift=1800.0, **kw):
    """A column of air 96 wide from `top` to `bottom`: an updraft (lift > 0) or a downdraft (lift < 0)."""
    return wind(name, r(x, top, 96, bottom - top), 0, lift=float(lift), **kw)


def gust(name, zone, drift, seconds, require="any", **kw):
    """A wind over the whole room that starts when Nib comes into `zone` and blows `seconds` (ramped at both ends)."""
    return wind(name, r(48, 96, 1200, 480), drift, start=ZONE, trigger_rect=zone, duration=float(seconds), zone_require=require, **kw)


def ball(name, x, floor, surface, **kw):
    """The lethal cog that stands on the floor and rolls with the wind (traps/bouncing_ball.gd, shown_at_start + wind_push)."""
    return trap(name, "bouncing_ball", dict({"start": v(x, floor - 24), "velocity": v(0, 0), "radius": 24.0, "gravity": 480.0, "max_speed": 360.0,
                                             "bounce": 0.0, "surface": surface, "shown_at_start": True, "wind_push": True}, **kw))


ROOM = r(48, 144, 1200, 432)      # the air of a one-screen room under a ceiling of 144


# ---- 047·1 Tailwind (introduce, D6) ------------------------------------------------------------------------------------------------------------
# One steady wind from the first frame, to the right. Three jump lengths that are not his (a run carries 145, a stand 39, a stand on the ground slides),
# and the first lee: the still air behind the one wall.
S1_W1 = r(720, 480, 48, 96)
S1_START = f("dir r|to 338|jump 2|dir 0|grounded")                                 # pit A with a jump let go at once: the run would land on the teeth
S1_TEETH = f("dir r|to 452|jump 8|grounded")                                       # over the teeth with the wind
S1_WALL = f("to 650|jump 8|grounded|to 706|dir 0|wait 3|jump 10|dir r|grounded")   # onto the step; up the wall's face, the wind sets him on its top
S1_LEE = f("to 1040|jump 2|dir 0|grounded|dir r|to 1130|clear")                    # through the lee, pit D with a short jump (the run would reach the slit)
S1_SOLUTION = S1_START + S1_TEETH + S1_WALL + S1_LEE

STAGE1 = {
    "spawn": v(120, 576), "kill_y": KILL_Y, "props": props(576),
    "solids": [r(0, 0, 1296, 144), r(0, 144, 48, 576), r(1248, 144, 48, 576),
               ground(48, 288), ground(384, 192), ground(576, 144), r(672, 528, 48, 48), r(720, 480, 48, 240), ground(768, 288), ground(1104, 72)],
    "nodes": [
        wind("Wind", ROOM, 90, shadows=[S1_W1]),
        spikes_up("Teeth", 480, 576, 4),
        ("exit", "Exit", {"position": v(1140, 576)}),
    ],
    "def": d(solution=S1_SOLUTION, par=7.0, deaths=(8, 16), goal="The air is going somewhere. So are you.",
             tags=["first_contact", "timing", "reading", "wind"]),
    "name": "Tailwind",
    "map": [
        ("O1", "R47-1-1, -2: one wind over the whole room from the first frame, to the right, with its grains from the first frame; in the air it is added whole to "
               "his speed (a run carries 145, a stand 39), on the ground a Nib who holds nothing slides at 36 pt/s", ["Wind"], "OWN"),
        ("O2", "R47-1-3: the wall casts a lee of twice its height: no grains, no slide, plain jumps; the grains begin again where it ends", ["Wind", "@terrain"], "OWN"),
        ("O3", "R47-1-4: two pits of one module, a tooth row of two and a slit at the right wall; the wind decides which jump fits which", ["Teeth", "@terrain"], "OWN"),
    ],
    "wrong": [
        ("a running jump at the first pit", f("dir r|to 338|jump 8|grounded|wait 40"), []),
        ("stands at the edge of the first pit and holds nothing", f("dir r|to 300|dir 0|wait 150"), []),
        ("a running jump at the last pit, as at the teeth", S1_START + S1_TEETH + S1_WALL + f("to 1040|jump 8|grounded|wait 60"), []),
        ("a stand at the edge of the last pit", S1_START + S1_TEETH + S1_WALL + f("to 1030|dir 0|wait 150"), []),
    ],
    "why": "Nothing is hidden and nothing starts; the whole stage is three jump lengths that are not his, one of them while he does nothing at all. Every death "
           "shows a jump that went where the grains were going.",
    "decisions": [
        "Our own design: no reference stage. The wind is on from frame 0, so there is no before and no tell; the grains are the one reading layer",
        "Ground share 0.4 (owner's question 4, taken as proposed): a Nib who holds nothing slides at 36 pt/s, the ground is not his either",
        "The wall is passed by a jump from the step up its face: the wind carries him onto its top. A running jump from the step does not clear it (he reaches the face "
        "before he has risen 48); the design's 'feet at 108' counted the apex, not the moment at the wall. Measured with the bot, kept: the rule is seen, not learnt",
        "Island E is 72 wide (the design: 96) so that a running jump at pit D reaches the slit and only the short jump lands",
        "No wind loop sound yet: the audio kit has no loop (backlog); the gust cue 'trap' comes with the first grains of a started wind, a wind from frame 0 is silent",
    ],
}


# ---- 047·2 Hold On (repeat, D6) ------------------------------------------------------------------------------------------------------------------
# Three identical ledge edges start three gusts of one second: against him, with him, with him and short. The right answer is wait, either, never wait.
# The low way looks like the coward's way and has the only hazard that moves: a ball the fourth gust rolls.
S2_AIR = r(48, 96, 1200, 480)
S2_UP = f("dir r|to 318|dir 0|wait 72|dir r|to 326|jump 8|grounded")               # G1: let it press him back, wait it out, jump in still air
S2_RIDE = f("to 566|jump 8|grounded|to 800|jump 8|grounded|to 1050|clear")          # G2: ride it; G3: run on into it and jump at once
S2_SOLUTION = S2_UP + S2_RIDE

STAGE2 = {
    "spawn": v(168, 432), "kill_y": KILL_Y, "props": props(576),
    "solids": [r(0, 0, 1296, 96), r(0, 96, 48, 624), r(1248, 96, 48, 624), ground(48, 1200),
               r(96, 432, 240, 24), r(432, 432, 144, 24), r(672, 432, 144, 24), r(960, 432, 144, 24),
               r(840, 528, 48, 48), r(1104, 528, 48, 48), r(1152, 480, 96, 96)],
    "nodes": [
        gust("Gust1", r(312, 288, 24, 144), -150, 1.0),
        gust("Gust2", r(552, 288, 24, 144), 150, 1.0),
        gust("Gust3", r(792, 288, 24, 144), 150, 0.5),
        gust("Gust4", r(672, 528, 384, 48), -180, 1.4, require="grounded", shadows=[r(840, 528, 48, 48)]),
        ball("Ball", 1080, 576, [v(1104, 400), v(1104, 576), v(888, 576), v(888, 528)]),
        spikes_up("Teeth1", 360, 576, 2),
        spikes_up("Teeth2", 600, 576, 2),
        ("exit", "Exit", {"position": v(1056, 432)}),
    ],
    "def": d(solution=S2_SOLUTION, par=7.0, deaths=(10, 20), goal="Three edges, three gusts. Only one of them wants you to wait.",
             tags=["repeat", "timing", "reading", "patience", "wind"]),
    "name": "Hold On",
    "map": [
        ("O1", "R47-2-1: the last module of each ledge starts a gust of one second over the whole room, once a life: against him on the first ledge, with him on the "
               "second, with him and only half a second on the third; nothing is drawn or heard before it blows", ["Gust1", "Gust2", "Gust3"], "OWN"),
        ("O2", "R47-2-3, -4: gaps of 96, 96 and 144 with a tooth strip of 48 under each of the first two; in still air a plain jump crosses 96 and never 144", ["Teeth1", "Teeth2", "@terrain"], "OWN"),
        ("O3", "R47-2-2: the low way: down the shaft, two tooth strips in still air; whoever lands on the clean ground east of the teeth starts a gust against him that "
               "rolls the ball at him; a stone in the way stops the ball and casts the one lee of the gust; two stairs lead back up to the door's ledge", ["Gust4", "Ball", "@terrain"], "OWN"),
    ],
    "wrong": [
        ("jumps at the first edge into the gust", f("dir r|to 328|jump 8|grounded|wait 60"), ["Gust1"]),
        ("holds right while the first gust presses him back", f("dir r|to 328|wait 120"), ["Gust1"]),
        ("holds his place through the third gust and jumps the 144 in still air: the ground, and the ball", S2_UP + f("to 566|jump 8|grounded|to 790|stay 790 70|dir r|to 812|jump 8|grounded|dir 0|wait 200"),
         ["Gust3", "Gust4"]),
        ("the low way, and on past the stone onto the resting ball", f("dir l|to 72|grounded|dir r|to 324|jump 8|grounded|to 564|jump 8|grounded|to 800|dir 0|wait 100|dir l|to 752|dir r|wait 5|jump 8|grounded|to 1000|dir 0|wait 120"), ["Gust4"]),
    ],
    "why": "Three identical edges, three gusts of one second, and the correct answer is wait, either, never wait. The low way looks like the coward's way and has "
           "the only hazard that moves.",
    "decisions": [
        "The zones are 144 high: a jump from before the line starts the gust just as a step does, so the first lesson cannot be skipped by jumping early",
        "Each gust fires once a life (the stage never loops); the room is still and silent between gusts",
        "Gusts that overlap add up (the second is still blowing when the third starts): 047·2 is designed with that, he lands further along the fourth ledge",
        "The ball: the cog of every lethal ball, at rest from frame 0; it moves only with grains (wind_push), rolls out at 300 pt/s² in still air and stops against the stone",
        "The stone (not in the design): a hop over a ball that rolls at him was a window of 4 frames in the probe; now he waits in the stone's lee, the ball stops at the stone, "
        "and he hops over it from the stone's top. The gust still pushes a stander east of the stone onto the ball",
    ],
}


# ---- 047·3 Hot Air (disguise, D7) ----------------------------------------------------------------------------------------------------------------
# Three columns of the same grains: one lifts, one presses down over the bait gap, one is quiet until he enters it and then breathes 1.5 s up, 1.0 s down
# for the rest of the life. The bait ledge is the first thing the honest column hands him.
S3_TOP = -480.0
S3_LOW = f("dir r|to 620|jump 8|grounded|to 812|jump 8|wait 13|dir 0|up 336|dir l|to 820|dir 0|grounded")     # under the downdraft, a jump into B, out onto P2 at ledge height
S3_WAIT = f("wait 64")                                                                           # the breath: in again at the start of the next up-phase
S3_UP = f("dir r|to 870|dir 0|up 90|dir r|to 984|dir 0|grounded|to 1000|jump 4|grounded|dir r|to 1190|clear")
S3_SOLUTION = S3_LOW + S3_WAIT + S3_UP

STAGE3 = {
    "spawn": v(120, 576), "kill_y": KILL_Y, "props": props(576, room_top=S3_TOP),
    "solids": [r(0, S3_TOP, 48, 1200), r(1248, S3_TOP, 48, 1200), r(48, S3_TOP, 1200, 48), ground(48, 1200),
               r(336, 336, 192, 24), r(384, 144, 144, 24), r(624, 336, 240, 24), r(960, 0, 48, 24), r(1056, 48, 192, 24)],
    "nodes": [
        column("ColA", 240, -192, 576),
        column("ColD", 528, 144, 432, lift=-2600.0, fall_max=2000.0),
        wind("ColB", r(840, -192, 120, 768), 0, lift=1800.0, start=ZONE, trigger_rect=r(816, -192, 144, 768), cycle_up=1.5, cycle_down=1.0),
        spikes_up("TeethD", 648, 576, 2),
        spikes_up("TeethB", 840, 576, 5),
        ("exit", "Exit", {"position": v(1200, 48)}),
    ],
    "def": d(difficulty=7, solution=S3_SOLUTION, par=12.0, deaths=(12, 24), goal="Hot air rises. Not all of it.",
             tags=["disguise", "vertical", "timing", "reading", "wind"]),
    "name": "Hot Air",
    "map": [
        ("O1", "R47-3-1: a column of rising grains lifts him at 1800 pt/s² to 300 pt/s; he steers out sideways at any height and bobs at its top", ["ColA"], "OWN"),
        ("O2", "R47-3-2: the column over the bait gap presses down: a jump in it is 30 high and 52 long and the fall is a slam (cap 2000) onto the two teeth where it comes down; under its foot the air is still and the teeth are jumped from the right place", ["ColD", "TeethD"], "OWN"),
        ("O3", "R47-3-3: the last column does nothing until he is inside it for the first time; then it breathes, 1.5 s up and 1.0 s down, for ever in that life, "
               "over its own teeth: it is entered by a jump, a walker meets the teeth", ["ColB", "TeethB"], "OWN"),
        ("O4", "R47-3-5: the door at the top is entered on the ground only, from the step the column puts him on", ["@exit", "@terrain"], "OWN"),
    ],
    "wrong": [
        ("the bait ledge, and a jump to the next one through the downdraft", f("dir r|to 290|dir 0|up 300|dir r|to 400|dir 0|grounded|to 520|jump 8|grounded|dir 0|wait 60"), []),
        ("walks into the last column", f("dir r|to 620|jump 8|grounded|to 880|wait 60"), ["ColB"]),
        ("a jump into the last column, and no steering", f("dir r|to 620|jump 8|grounded|to 812|jump 8|wait 13|dir 0|wait 300"), ["ColB"]),
        ("into the last column too late in its breath", S3_LOW + f("wait 120|dir r|to 870|dir 0|wait 200"), ["ColB"]),
    ],
    "why": "Three columns of the same grains, one honest, one that falls, one that changes its mind on a clock he started himself. The bait ledge is the first "
           "thing the honest column hands him.",
    "decisions": [
        "The breathing column is quiet until entered (the designer's proposal): its first motion is the moment it starts lifting him, no tell before it",
        "Up-grains and down-grains are the same line; only the motion differs",
        "The high way (ride the first column, leave it onto the high ledge, over the downdraft's head onto the second ledge) is the second way and is played in suite 59",
        "The breath never restarts: the wait on the second ledge is read off the grains, not learnt; the bot waits a fixed count because the clock is fixed",
    ],
}


# ---- 047·4 Don't Stop (invert, D7) ---------------------------------------------------------------------------------------------------------------
# Every lesson so far was "stand and wait: the lee is safe, the gust passes". Here the wind turns round whenever he stands 0.3 s without Left or Right;
# the lee changes sides and the resting ball rolls over whoever stopped.
S4_W1 = r(624, 504, 48, 72)
S4_RUN = f("dir r|to 270|jump 8|grounded|to 500|jump 8|grounded|dir 0|wait 2|jump 8|dir r|grounded")   # pit 1 with the wind; into the wall's face, onto the step, over it and past the ball
S4_BALL = f("to 900|jump 8|grounded|to 1190|clear")                                                    # out of the lee, pit 2 with the wind
S4_SOLUTION = S4_RUN + S4_BALL

STAGE4 = {
    "spawn": v(120, 576), "kill_y": KILL_Y, "props": props(576),
    "solids": [r(0, 0, 1296, 144), r(0, 144, 48, 576), r(1248, 144, 48, 576),
               ground(48, 240), ground(384, 240), r(576, 528, 48, 48), r(624, 504, 48, 216), ground(672, 240), ground(1056, 192), r(1104, 432, 144, 48)],
    "nodes": [
        wind("Wind", ROOM, 150, shadows=[S4_W1], turn_on_still=0.3),
        ball("Ball", 696, 576, [v(672, 504), v(672, 576), v(912, 576), v(912, 760)]),
        ("exit", "Exit", {"position": v(1200, 576)}),
    ],
    "def": d(difficulty=7, solution=S4_SOLUTION, par=6.0, deaths=(12, 28), goal="Whenever you stop, the weather changes its mind.",
             tags=["inversion", "keep_moving", "timing", "reading", "wind"]),
    "name": "Don't Stop",
    "map": [
        ("O1", "R47-4-1: whenever Nib is on the ground with neither Left nor Right pressed for 0.3 s, the wind turns round; every time, not once; a jump on the spot "
               "is standing too", ["Wind"], "OWN"),
        ("O2", "R47-4-2: the lee of the one wall is on its downwind side and moves with every turn; the ball rolls with the wind where there is wind and rests in the "
               "lee or against the wall", ["Wind", "Ball"], "OWN"),
        ("O3", "R47-4-3, -4: a pit of 96 that a stand does not cross, a pit of 144 that needs the tailwind, a wall of 72 passed from the step, a niche over the door", ["@terrain"], "OWN"),
    ],
    "wrong": [
        ("a standing jump at the first pit", f("dir r|to 262|dir 0|wait 3|jump 8|grounded|wait 60"), []),
        ("stops in the lee behind the ball and holds nothing", S4_RUN + f("to 760|dir 0|wait 150"), []),
        ("stops before the last pit and jumps it against the turned wind", S4_RUN + f("to 860|dir 0|wait 24|dir r|to 900|jump 8|grounded|wait 60"), []),
    ],
    "why": "Every lesson of the two stages before was 'stand and wait'. Here standing is the lever that moves the whole weather, and the first time it is pulled "
           "by accident. The grains show the turn as it happens, and both ways are open in every life.",
    "decisions": [
        "0.3 s of standing turns the wind (the proposal); a change of direction (a release of one to three frames) never does: measured in suite 59",
        "The second way: stop on the step (the wind turns, the step is in the lee now), stop again (it turns back), then the same jump over the wall and pit 2 with the "
        "tailwind; played in suite 59. A stop anywhere else costs the same two stops, or the turned wind",
        "The step is reached through the wall's face: a running jump with the wind flies into the wall and drops him onto the step; from there a jump up the face clears it and "
        "the wind carries him past the ball",
        "The ball rests against the wall in the lee (the design had it in the open lee, 96 further: a hop over a ball of 48 in still air has a window of a few pt, so the ball "
        "is what a stander in the lee is pushed onto when the wind turns, not a thing to hop). It never goes right: the pit beyond is for Nib alone",
    ],
}


# ---- 047·5 Dust to Dust (combine, D7, the spike) -------------------------------------------------------------------------------------------------
# A room half as wide again, one steady tailwind, and two walls of dust released by his own place: each crosses the room at 150 pt/s, 180 wide, and
# inside it the wind is against him and the picture is gone for 1.2 s. The lee of the one wall is the honest shelter; a column lifts him to the door.
S5_ROOM = 1944.0
S5_W = r(912, 504, 48, 72)
S5_DIP = f("dir r|to 492|grounded|dir 0|wait 2|jump 8|dir r|grounded")                              # off the edge onto the dip's step at a run, up its face
S5_WALL = f("to 850|dir r|wait 1|jump 8|grounded|dir 0|wait 2|jump 8|dir r|grounded")                 # onto the step through the wall's face, up the wall
S5_LEE = f("to 850|dir 0|wait 440") + S5_WALL                                                        # the lee before the step: the first front passes without a push; then the wall
S5_PIT = f("dir r|to 1270|jump 8|grounded|to 1590|stay 1590 160")                                   # the pit with the wind; the second front passes at the column's foot
S5_UP = f("dir r|to 1656|stay 1656 46|dir r|to 1720|grounded|to 1840|clear")                        # up the column, out onto the ledge, door
S5_SOLUTION = S5_DIP + S5_LEE + S5_PIT + S5_UP


def s5_front(name, line_x):
    return trap(name, "sand_front", {"trigger_rect": r(line_x, 144, 12, 576), "enter_x": S5_ROOM, "dir": -1, "speed": 150.0, "width": 180.0,
                                    "drift": -150.0, "lee_from": Path("../Wind"), "exit_x": 0.0})


STAGE5 = {
    "spawn": v(120, 576), "kill_y": KILL_Y, "props": props(576, room_width=S5_ROOM),
    "solids": [r(0, 0, S5_ROOM, 144), r(0, 144, 48, 576), r(1896, 144, 48, 576),
               ground(48, 432), r(480, 672, 144, 48), r(552, 624, 72, 48), ground(624, 288), r(864, 528, 48, 48), r(912, 504, 48, 216),
               ground(960, 336), ground(1392, 504), r(1680, 384, 216, 24)],
    "nodes": [
        wind("Wind", r(48, 144, 1584, 432), 120, shadows=[S5_W]),
        wind("ColC", r(1632, 192, 48, 384), 0, lift=1800.0),
        s5_front("Front1", 480),
        s5_front("Front2", 1200),
        spikes_up("DipTeeth", 480, 672, 3),
        spikes_up("Teeth", 1680, 576, 9),
        ("exit", "Exit", {"position": v(1848, 384)}),
    ],
    "def": d(difficulty=7, solution=S5_SOLUTION, par=24.0, deaths=(20, 40), goal="Two walls of dust, and you let them both loose.",
             tags=["combination", "finale", "timing", "reading", "keep_moving", "wind"], mechanic="sand_front", naive_dies=False),
    "name": "Dust to Dust",
    "map": [
        ("O1", "part A: R47-5-1: a steady tailwind over a room half as wide again: the 144 of the dip is jumped with it, or the dip is taken by its steps", ["Wind", "DipTeeth", "@terrain"], "OWN"),
        ("O2", "part A: R47-5-2, -4: a wall of dust released by his place at 480 comes in at the far wall and crosses the room at 150 pt/s, 180 wide: inside it the wind is "
               "against him and the picture is hidden, only he is drawn; the lee of the wall holds against it too", ["Front1", "Wind", "@terrain"], "OWN"),
        ("O3", "part B: R47-5-3: a second front, released at 1200, the same again", ["Front2"], "OWN"),
        ("O4", "part B: R47-5-5: a column lifts him to the door's ledge; inside a front he is pushed out of it unless he holds against the push, blind", ["ColC", "Teeth", "@exit"], "OWN"),
        ("O5", "part B: R47-5-6: a death inside a band shows the room", ["Front1", "Front2"], "OWN"),
    ],
    "wrong": [
        ("stands at the dip's edge and holds nothing", f("dir r|to 470|dir 0|wait 90"), []),
        ("lets go of the buttons over the dip", f("dir r|to 492|dir 0|wait 60"), []),
        ("runs on and jumps the pit as the first front arrives", S5_DIP + S5_WALL + f("to 1270|jump 8|grounded|wait 60"), ["Front1"]),
        ("over the dip and the pit before the dust, then stands blind and holds nothing", f("dir r|to 464|jump 8|grounded") + S5_WALL + f("to 1270|jump 8|grounded|dir 0|wait 240"), ["Front1"]),
        ("rides the column into the second front without holding", S5_DIP + S5_LEE + f("dir r|to 1270|jump 8|grounded|to 1656|stay 1656 50|dir 0|wait 70|dir l|to 1500|dir 0"), ["Front2"], "falls"),
        ("leaves the column too low, onto the teeth", S5_DIP + S5_LEE + S5_PIT + f("dir r|to 1656|stay 1656 20|dir r|wait 60"), []),
    ],
    "why": "It is the first stage again with two clocks he started himself and cannot see: each front is released by his own place and meets him where his own "
           "speed takes him, and for 1.2 s takes away both his jump length and his eyes. The lee is the one honest shelter, and most players have stopped trusting "
           "shelters after the stage before.",
    "decisions": [
        "The blind band stays (owner's question 3, taken as proposed): short and moving, near 045·3 and not the same. 150 pt/s and 180 wide (the design: 200 and 240, the "
        "same 1.2 s of blindness): with the step and the wall in the way a runner was never first at the pit, so the first way (jump before the dust) did not exist",
        "The fronts are released by place (480 and 1200), the same for everyone: a runner meets the first at the pit, a dip-taker at the lee, a waiter where he waits",
        "The expert's way: jump the 144 with the tailwind (about 6 frames: the stage's one precise action), be at the pit before the first front and ride the column "
        "through the second holding against it; played in suite 59. The bot solution takes the dip and the lee",
        "The dip: a runner off the edge lands on its step and climbs out (the slow way); whoever stands at the edge and holds nothing slides in onto the teeth. The "
        "naive run (hold Right) ends pressed against the step's face in the dip, alive: naive_dies is false, the troll is that the room does not let him run",
        "The steady wind ends at the column: over the column, the teeth and the door's ledge the air is still, so a rider is not blown off the column onto the teeth "
        "(the fronts blow there all the same)",
    ],
    "views": {"parts": [{"left": 0, "name": "part A: start, dip, the wall and its lee", "match": "part A"},
                        {"left": 648, "name": "part B: the pit, the column, the door", "match": "part B"}]},
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
