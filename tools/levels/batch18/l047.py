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
    "solids": SHELL + [r(48, F, 240, 192), r(960, F, 288, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1200, F), "enter_airborne": True}),
        spikes_up("PitTeeth", 288, 684, 28),
        trap("Clouds", "cloud_ride", {"clouds": [r(336, 492, 112, 18), r(520, 456, 112, 18), r(728, 486, 112, 18), r(676, 418, 112, 18), r(858, 378, 112, 18)],
                                      "painted": [r(872, 474, 84, 18)], "storm": True, "wall": r(1080, 336, 48, 192), "door": Path("../Exit"), "door_x": 1090.0,
                                      "roam": v(760, 906), "roam_y": 480.0, "floor_y": F, "pit_y": 684.0}),
    ],
    "def": d(difficulty=5, mechanic="cloud_ride", tags=["reading", "keep_moving", "repeat"], par=20.0, deaths=(6, 12), goal="They look so soft.",
             solution=f("dir r|to 284|jump 22|grounded|to 460|jump 22|grounded|clear")),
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


STAGES = [STAGE1, STAGE2]
