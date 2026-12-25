# Level 047 · Nice Weather (D5–D7). Batch 18, rework of 2026-12-25: our own design (no reference). The first version ("Dust Devil", wind) was not accepted by
# the owner ("no surprise at all"). Idea: docs/BATCH_17_20_REWORK_PROPOSAL.md §4, build brief docs/BATCH_17_20_REWORK_BUILD.md. For 46 levels the sun, the clouds
# and the hills were only painted. Here the picture wakes up, and it answers what he does. Stage 1 is the trial stage the owner approved.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Nice Weather",
    "reference": "our own design (Batch 18)",
    "goal": "What a lovely picture.",
    "tags": ["reading", "chase"],
    "world": 3,
    "own_design": True,
}

KILL_Y = 760.0
F = 528.0


def props(**kw):
    return dict(ref_props(F), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True, "par": 20.0, "deaths": (6, 12)}, **kw)


def f(s):
    return s.split("|")


SHELL = [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672)]


# ---- 047·1 Nice Weather --------------------------------------------------------------------------------------------------------------------------
STAGE1 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(),
    "solids": SHELL + [r(48, F, 552, 192), r(600, 624, 192, 96), r(792, F, 96, 192), r(888, F + 48, 72, 144), r(960, F, 288, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1176, F)}),
        spikes_up("PitTeeth", 600, 624, 8),
        ("oneway", "Line1", {"rect": r(936, 480, 72, 12)}),
        ("oneway", "Line2", {"rect": r(1020, 432, 72, 12)}),
        trap("Sun", "falling_sun", {"floor_y": F, "planks": [r(600 + 48 * i, F, 48, 12) for i in range(4)]}),
    ],
    "def": d(difficulty=5, mechanic="falling_sun", tags=["first_contact", "reading", "chase"], par=16.0, deaths=(6, 12), solution=f("dir r|to 302|dir l|to 296|dir 0|wait 28|dir r|to 915|dir 0|grounded|wait 330|dir r|jump 22|grounded|to 996|dir 0|wait 90|dir r|clear 400"), goal="What a lovely day."),
    "name": "Nice Weather",
    "map": [("O1", "the sun of the picture falls, hops at him, rolls after him, burns the bridge, sets in the pit and rises before the door", ["Sun"], "OWN")],
    "why": "The one thing in the picture nobody has ever looked at falls on him, and everything it does afterwards answers where he stands.",
    "decisions": ["The owner's trial stage 051·2, played by hand and approved on 2026-12-25; geometry and numbers unchanged"],
    "wrong": [("hold right", f("dir r|clear 300"), ["Sun"])],
}


# ---- 047·2 Cloud Nine ----------------------------------------------------------------------------------------------------------------------------
# A pit of 672 and clouds in it, painted like those of every backdrop. Low way: A, B, C and off its right swing onto the bank; high way: B, D, E, the wall.
STAGE2 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(),
    "solids": SHELL + [r(48, F, 240, 192), r(288, 684, 672, 36), r(960, F, 288, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1200, F), "enter_airborne": True}),
        spikes_up("PitTeeth", 288, 684, 28),
        trap("Clouds", "cloud_ride", {"clouds": [r(336, 492, 112, 18), r(520, 456, 112, 18), r(728, 486, 112, 18), r(676, 418, 112, 18), r(858, 378, 112, 18)],
                                      "painted": [r(872, 474, 84, 18)], "storm": True, "wall": r(1080, 336, 48, 192), "door": Path("../Exit"), "door_x": 1090.0,
                                      "roam": v(760, 906), "roam_y": 480.0, "floor_y": F, "pit_y": 684.0}),
    ],
    "def": d(difficulty=5, mechanic="cloud_ride", tags=["reading", "keep_moving", "repeat"], par=20.0, deaths=(6, 12), goal="They look so soft.",
             solution=f("dir r|wait 40|jump 1|wait 43|jump 1|wait 18|dir 0|wait 4|dir r|wait 17|dir 0|wait 28|dir r|jump 1|wait 46|jump 1|dir 0|wait 33|dir r|wait 6|jump 1|wait 56|dir 0|wait 56|dir l|wait 15|dir 0|wait 9|dir r|wait 24|dir l|wait 28|dir 0|wait 56|dir r|wait 9|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 6|dir 0|wait 43|dir r|wait 9|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 1|dir r|wait 1|dir l|wait 11|jump 1|wait 28|clear 200")),
    "name": "Cloud Nine",
    "map": [
        ("O1", "the clouds of the picture hold him; each rains itself away 0.8 s after he has landed on it and forms again 2 s later; the one cloud that does not drift is only painted", ["Clouds", "PitTeeth"], "OWN"),
        ("O2", "the first cloud he leaves grows dark, comes after him and strikes where he stands still; its lightning breaks the wall before the door", ["Clouds"], "OWN"),
        ("O3", "a cloud under the door takes it up as he comes near and carries it past him, back over the pit, where it swings to the bank and away", ["Clouds", "@exit"], "OWN"),
    ],
    "why": "What saves him goes away, what he leaves behind hunts him, and what hunts him is the only key to the wall.",
    "decisions": ["The clouds begin to drift with his first step: at rest they are the painted ones"],
    "wrong": [("hold right", f("dir r|clear 300"), [])],
}


# ---- 047·3 Sundown -------------------------------------------------------------------------------------------------------------------------------
# Time runs with his feet. By day the bridge, by night the stars, the teeth and the door.
STAGE3 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(),
    "solids": SHELL + [r(48, F, 528, 192), r(576, 684, 264, 36), r(840, F, 408, 192), r(432, 480, 48, 48), r(1056, 480, 48, 48)],
    "nodes": [
        ("exit", "Exit", {"position": v(1176, F)}),
        spikes_up("PitTeeth", 576, 684, 11),
        trap("Day", "day_clock", {"bridge": r(576, F, 264, 12), "stars": [r(648, 486, 48, 8), r(744, 504, 48, 8)], "night_len": 800.0, "teeth": [r(408, F, 24, 15), r(960, F, 48, 15)],
                                  "late_teeth": [r(1104, F, 24, 15)], "door": Path("../Exit")}),
    ],
    "def": d(mechanic="day_clock", tags=["reading", "patience", "timing"], par=20.0, deaths=(6, 12), goal="Do not hurry the evening.",
             solution=f("dir l|wait 84|dir r|wait 80|jump 1|wait 137|jump 1|wait 26|jump 1|wait 39|dir l|wait 58|jump 1|wait 12|dir r|wait 32|clear 200")),
    "name": "Sundown",
    "map": [
        ("O1", "right is later, left is earlier, and pushing against a wall counts too: the sun goes down under his feet on the bridge, which is there by day only", ["Day", "PitTeeth"], "OWN"),
        ("O2", "by night stars stand over the pit, teeth are awake (one row at the foot of the stone he waits at), and only then there is a door", ["Day", "@exit"], "OWN"),
        ("O3", "one step from the door the sun jumps up again and from now on goes the other way: left is later", ["Day", "@terrain"], "OWN"),
    ],
    "why": "Every step he takes changes the room he is walking through, and at the door the rule he has just learnt turns round.",
    "decisions": ["The day is a circle: whoever pushes the wrong way after the cheat comes to the night before, slowly and without teeth"],
    "wrong": [("hold right", f("dir r|clear 300"), ["Day"])],
}


# ---- 047·4 Change of Scenery ---------------------------------------------------------------------------------------------------------------------
STAGE4 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(),
    "solids": SHELL + [r(48, F, 216, 192), r(984, F, 264, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1176, F), "enter_airborne": True}),
        trap("Scene", "scene_change", {"ground": v(264, 984), "gap": v(744, 840), "door": Path("../Exit")}),
    ],
    "def": d(mechanic="scene_change", tags=["reading", "timing", "combination"], par=20.0, deaths=(8, 14), goal="Admire the hills.",
             solution=f("dir r|wait 71|jump 1|wait 69|jump 1|wait 47|jump 1|wait 47|dir l|jump 1|wait 27|dir 0|jump 1|wait 24|dir l|wait 12|dir 0|jump 1|wait 22|dir l|wait 12|dir 0|jump 1|wait 22|dir l|wait 11|dir 0|jump 1|wait 22|dir l|wait 11|dir 0|jump 1|wait 22|dir l|wait 11|dir 0|jump 1|wait 22|dir l|wait 12|dir 0|jump 1|wait 22|dir l|wait 11|dir 0|jump 1|wait 22|dir l|wait 6|dir r|wait 21|dir 0|jump 1|wait 32|dir r|jump 1|wait 54|clear 200")),
    "name": "Change of Scenery",
    "map": [
        ("O1", "half-way the floor turns to paint and the painted hills are ground; they run at him like waves, with teeth in their troughs", ["Scene"], "OWN"),
        ("O2", "his first jump makes the floor ground again, with a hole in it; from then on every jump of his changes the two over", ["Scene"], "OWN"),
        ("O3", "the door turns to paint before him; the real one rides away on the hills", ["Scene", "@exit"], "OWN"),
    ],
    "why": "Whatever he does to save himself, a jump, changes what he is going to land on.",
    "decisions": ["What is not ground is always seen in the picture behind it, so a landing can be read before it is jumped"],
    "wrong": [("hold right", f("dir r|clear 300"), ["Scene"])],
}


# ---- 047·5 Catch the Sun -------------------------------------------------------------------------------------------------------------------------
STAGE5 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(),
    "solids": SHELL + [r(48, F, 552, 192), r(600, 600, 96, 120), r(696, F, 552, 192)],
    "nodes": [
        spikes_up("PitTeeth", 600, 600, 4),
        ("exit", "Exit", {"position": v(453.6, 136), "enter_airborne": True}),
        trap("Clouds", "cloud_ride", {"clouds": [r(110, 480, 112, 18), r(230, 432, 112, 18), r(120, 384, 112, 18), r(236, 336, 112, 18), r(330, 288, 96, 18)], "drift": 12.0,
                                      "rain_time": 1.0, "fire_with": Path("../Sun"), "fire_signal": Sn("clouds_come")}),
        trap("Sun", "sun_door", {"planks": [r(600, F, 48, 12), r(648, F, 48, 12)], "door": Path("../Exit"),
                                 "night_teeth": [r(240, F, 48, 15), r(432, F, 48, 15), r(816, F, 48, 15), r(1008, F, 48, 15)]}),
    ],
    "def": d(difficulty=7, mechanic="sun_door", tags=["finale", "chase", "reading"], par=35.0, deaths=(12, 20), goal="There is no door in this room.",
             solution=f("dir r|wait 113|jump 1|wait 78|dir 0|wait 18|dir r|wait 35|dir l|wait 3|dir r|wait 1|dir l|wait 80|jump 1|wait 51|dir 0|wait 10|dir r|wait 8|dir 0|wait 173|dir l|wait 6|dir 0|wait 73|dir r|wait 4|dir 0|wait 152|dir l|wait 18|dir 0|wait 90|dir l|wait 55|jump 1|wait 11|dir 0|wait 8|dir r|wait 8|jump 1|wait 19|dir l|wait 7|jump 1|wait 19|dir r|wait 5|jump 1|wait 24|jump 1|wait 22|jump 1|wait 27|clear 200")),
    "name": "Catch the Sun",
    "map": [
        ("O1", "the sun goes along over him, burns the bridge under him and comes down when he stops or turns round, the answer of the first stage", ["Sun", "PitTeeth"], "OWN"),
        ("O2", "the door is in the sun; in the pit it sticks and shows it, and sets as he comes near: night, teeth, and it comes up in front of him", ["Sun", "@exit"], "OWN"),
        ("O3", "the second time it is tired: called down and led into the pit it stays there a while, or the clouds carry him up to it", ["Sun", "Clouds"], "OWN"),
    ],
    "why": "There is nothing to walk to. He has to be hunted by the door, and to know everything the four stages before have told him.",
    "decisions": ["The first capture is always lost, so nobody clears it by the rule of the first stage alone"],
    "wrong": [("hold right", f("dir r|clear 300"), ["Sun"])],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
