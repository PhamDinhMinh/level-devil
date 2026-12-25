# Level 046 · Something Down There (D4). Batch 17, the rework of 2026-12-25: our own design (no reference), after docs/BATCH_17_20_REWORK_PROPOSAL.md §3 and
# docs/BATCH_17_20_REWORK_BUILD.md §3. The first version ("Sinking Feeling", quicksand) was not accepted by the owner: no surprise, too easy.
#
# The level's idea: a worm lives in the ground. It is deaf to footsteps and hears every landing, and what it does always answers what he does. Every stage takes the
# rule of the one before and turns it over: a door on its tongue, its back a ferry, two of them, the way through its mouth, and in the end the floor itself.
# Traps: sand_worm (·1), worm_ferry (·2), worm_pair (·3), worm_swallow (·4), worm_floor (·5); one look: core/traps/worm_art.gd. Tests: suites 58_worm_s1 to s5.

LEVEL = {
    "name": "Something Down There",
    "reference": "none (our own design, Batch 17)",
    "goal": "It hears you land.",
    "tags": ["keep_moving", "reading", "timing"],
    "world": 3,
    "own_design": True,
}

KILL_Y = 760.0


def props(floor, **kw):
    return dict(ref_props(floor), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


F = 528.0
SHELL = [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672)]


def w(**kw):
    return dict({"difficulty": 4, "naive_dies": True, "mechanic": "sand_worm", "tags": ["reading", "bait"]}, **kw)


# ---- 046·1 Bait (the trial stage the owner approved, unchanged) ---------------------------------------------------------------------------
STAGE1 = {
    "spawn": v(96, F), "kill_y": KILL_Y, "props": props(F),
    "solids": SHELL + [r(48, F, 96, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1152, F)}),
        trap("Worm", "sand_worm", {"sand": r(144, F, 1104, 192), "stone": r(912, F - 48, 96, 48), "bait_x": 720.0, "door": Path("../Exit"), "door_to": 1152.0, "door_back": 240.0, "carry_speed": 400.0}),
    ],
    "def": w(solution=f("dir r|to 300|jump 22|grounded|dir l|to 200|dir 0|wait 60|dir r|to 868|jump 22|dir r|to 950|dir 0|grounded|wait 6|grounded|wait 40|dir r|grounded|to 1060|dir 0|wait 40|dir l|wait 45|grounded|jump 22|dir l|to 670|dir 0|wait 50|dir l|wait 46|dir 0|wait 48|dir l|clear 500"), par=20.0, deaths=(6, 12), goal="The door is right there."),
    "name": "Bait",
    "why": "The door is the trap, the boulder is the key, and the real door is taken away from him when he reaches for it.",
    "map": [("O1", "the door stands on the tongue of something in the sand; it hears landings; the boulder makes it spit the real door out", ["Worm", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Worm"])],
    "views": {"frames": [470, 560]},
}


# ---- 046·2 Free Ride ------------------------------------------------------------------------------------------------------------------------
STAGE2 = {
    "spawn": v(96, F), "kill_y": KILL_Y, "props": props(F),
    "solids": SHELL + [r(48, F, 288, 192), r(1104, F, 144, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1200, F)}),
        spikes_up("PitTeeth", 336, 624, 32),
        trap("Ferry", "worm_ferry", {"bed": r(336, 624, 768, 96), "top_y": F, "tail": r(960, F, 144, 192)}),
    ],
    "def": w(solution=f("dir r|to 300|jump 23|wait 16|dir l|wait 18|dir r|wait 18|dir l|wait 18|dir r|wait 13|dir 0|wait 3|dir l|wait 2|dir r|wait 19|jump 23|clear 300"), mechanic="worm_ferry", tags=["keep_moving", "reactive"], par=16.0, deaths=(6, 12), goal="Somebody will catch you."),
    "name": "Free Ride",
    "why": "What catches him is alive: no place on its back is good for long, and the bank he has reached is part of it.",
    "map": [("O1", "the pit is far too wide; whoever leaps is caught by the back of the worm: a ferry that dives when he stands still, runs when he walks to its head, bucks when he lands on it and turns "
                   "round before the bank", ["Ferry"], "OWN"),
            ("O2", "the far bank is its other end and swims back over the pit with him", ["Ferry", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), []),
              ("leap and stand still on its back", f("dir r|to 300|jump 23|grounded|dir 0|clear 300"), ["Ferry"]),
              ("leap and run on over its head", f("dir r|to 300|jump 23|grounded|clear 300"), ["Ferry"])],
    "views": {"frames": [110, 205]},
}


# ---- 046·3 Two Mouths -----------------------------------------------------------------------------------------------------------------------
STAGE3 = {
    "spawn": v(84, 480), "kill_y": KILL_Y, "props": props(F),
    "solids": SHELL + [r(48, 480, 96, 240), r(960, 432, 144, 48)],
    "nodes": [
        ("exit", "Exit", {"position": v(1200, 432)}),
        trap("Pair", "worm_pair", {"sand": r(144, F, 960, 192), "perch": r(1104, 432, 144, 288), "ledge": r(960, 432, 144, 48), "door": Path("../Exit")}),
    ],
    "def": w(solution=f("dir r|wait 90|dir l|wait 50|dir 0|wait 200|dir r|to 850|dir 0|jump 23|wait 4|dir l|wait 28|dir 0|wait 35|dir r|wait 2|jump 23|wait 20|jump 23|clear 300"), mechanic="worm_pair", tags=["reading", "timing"], par=20.0, deaths=(6, 12), goal="Let them meet."),
    "name": "Two Mouths",
    "why": "The lesson of stage 1 (call it, then go round it) kills: the second one goes for the way round.",
    "map": [("O1", "two worms hear every landing: the second one goes where he runs to; called half-way between them they ram each other and their heads are the step to the ledge, until one is trodden "
                   "on; every third time one hangs back", ["Pair"], "OWN"),
            ("O2", "the door stands on the lair of the second one: bait while it is at home, a door while it is away or knocked out under the stone", ["Pair", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Pair"]),
              ("step down and stand still", f("dir r|to 160|dir 0|clear 400"), ["Pair"])],
    "views": {"frames": [585, 640]},
}


# ---- 046·4 Swallowed ------------------------------------------------------------------------------------------------------------------------
# Two screens: the bed of sand, and (x 1296 on) its belly.
STAGE4 = {
    "spawn": v(96, F), "kill_y": KILL_Y, "props": props(F, room_width=2592.0),
    "solids": SHELL + [r(48, F, 144, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1416, 576)}),
        trap("Worm", "worm_swallow", {"sand": r(192, F, 1056, 192), "perches": [r(624, 480, 96, 48), r(720, 432, 96, 96)], "gapes": [570.0, 870.0], "bait_x": 480.0, "door": Path("../Exit"),
                                      "meals": [r(1680, 240, 48, 48), r(1968, 240, 48, 48), r(2016, 528, 48, 48), r(1728, 528, 48, 48)]}),
    ],
    "def": w(solution=f("dir r|to 353|dir l|wait 3|dir 0|wait 56|dir r|to 590|jump 23|grounded|dir r|to 676|dir 0|wait 20|dir l|to 658|jump 23|dir 0|wait 45|dir r|to 1650|jump 23|grounded|to 1935|jump 23|grounded|to 2350|dir 0|grounded|dir l|to 2090|jump 23|grounded|to 1800|jump 23|clear 400"), mechanic="worm_swallow", tags=["bait", "keep_moving", "reactive"], par=24.0, deaths=(6, 12), goal="It has your door."),
    "name": "Swallowed",
    "why": "Three stages long its mouth is death; now it is the only way on, from one side only.",
    "map": [("O1", "it eats the door; while he stands on a stone it waits beside him with its mouth open to the sky: from the side it kills, from above it is the way", ["Worm"], "OWN"),
            ("O2", "its belly: every landing makes it gulp and the wall behind him comes nearer; the door is swallowed deeper just before he has it", ["Worm", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Worm"]),
              ("back off, then run into the open mouth", f("dir r|to 353|dir l|wait 3|dir 0|wait 56|dir r|to 590|jump 23|grounded|dir 0|wait 40|dir l|clear 300"), ["Worm"])],
    "views": {"parts": [{"left": 0, "name": "part A: its mouth", "frames": [86, 250]},
                        {"left": 1296, "name": "part B: its belly", "frames": [340, 560]}]},
}


# ---- 046·5 The Floor Wakes ------------------------------------------------------------------------------------------------------------------
STAGE5 = {
    "spawn": v(96, F), "kill_y": KILL_Y, "props": props(F),
    "solids": [r(0, 0, 1296, 96), r(0, 96, 48, 624), r(1248, 96, 48, 624), r(1200, F, 48, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1128, F)}),
        spikes_down("CeilingTeeth", 48, 96, 50),
        trap("Floor", "worm_floor", {"left": 48.0, "tilt_x": 652.0, "top": F, "count": 8, "door": Path("../Exit")}),
    ],
    "def": w(solution=f("dir r|to 408|dir 0|wait 42|dir r|to 735|jump 23|grounded|to 880|jump 23|grounded|to 1024|jump 23|dir l|wait 72|dir 0|wait 40|dir l|to 238|dir 0|wait 100|dir l|to 196|jump 23|to 125|dir 0|clear 300"), mechanic="worm_floor", tags=["reading", "reactive", "combination"], par=30.0, deaths=(12, 20), goal="Solid ground at last."),
    "name": "The Floor Wakes",
    "why": "There is no sand and no worm to be seen, and every rule of the four stages before is in the floor.",
    "map": [("O1", "the whole floor is its back: a mouth opens before him, the block he stands on rises to the teeth, the one he lands on dives, it tilts to stairs", ["Floor"], "OWN"),
            ("O2", "at the door it throws him off and turns round: the door is at the other end, too high for a jump, and only standing still lifts him there", ["Floor", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Floor"]),
              ("stand still before the mouth", f("dir r|to 408|dir 0|wait 60|dir l|wait 20|dir 0|clear 400"), ["Floor"])],
    "views": {"frames": [108, 650]},
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
