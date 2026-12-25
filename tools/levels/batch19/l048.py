# Level 048 · Seeing Things. Batch 19, the rework of 2026-12-25 (docs/BATCH_17_20_REWORK_BUILD.md §2, §3): not a piece of the room is a lie, the game itself is:
# a clear that is none, a reflection that is him, water that tells the truth, a door behind his back, an end that falls down. Our own design, no reference.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Seeing Things",
    "reference": "our own design (no reference)",
    "goal": "Do not believe the clear, the door, the picture or the end.",
    "tags": ["reading"],
    "world": 3,
    "own_design": True,
}

KILL_Y = 760.0


def props(floor, **kw):
    return dict(ref_props(floor), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True, "mechanic": "false_clear"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


# ---- 048·1 Stage Clear! (the lie is about the game itself; the trial stage the owner approved on 2026-12-25) ---------------------------------------
SHELL = [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672)]


# The ground of 048·2, upper and lower half; 048·1 shows its start as the stage that is not there.
HALVES_UP = [r(48, 312, 384, 48), r(648, 312, 240, 48), r(972, 312, 276, 48)]
HALVES_DOWN = [r(48, 312, 288, 48), r(420, 312, 60, 48), r(648, 312, 240, 48), r(972, 312, 276, 48)]


def there(rects):
    """The same on the second screen."""
    return [r(q[0] + 1296, *q[1:]) for q in rects]


STAGE1 = {
    "spawn": v(120, 528), "kill_y": KILL_Y, "props": props(528, room_width=2592.0),
    "solids": SHELL + [r(48, 528, 288, 192), r(336, 624, 96, 96), r(432, 528, 168, 192), r(696, 528, 552, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1176, 528)}),
        spikes_up("PitTeeth", 336, 624, 4),
        trap("Tile", "collapsing_floor", {"segment_rect": r(600, 528, 96, 192), "trigger_rect": r(570, 432, 24, 96), "shake_time": 0.0}),
        trap("Clear", "false_clear", {"door": Path("../Exit"), "next_solids": there(SHELL + [r(48, 672, 1200, 48)] + HALVES_UP), "next_spawn": v(1392, 312), "next_door": v(2496, 312),
                                      "next_surface": 360.0, "next_lower": there(HALVES_DOWN), "next_rows": there([r(312, 312, 72, 15), r(756, 312, 48, 15), r(1116, 312, 48, 15)]),
                                      "next_lower_teeth": there([r(192, 312, 48, 15), r(780, 312, 48, 15)]), "breaks_at": 1554.0, "lands_at": v(800, 100), "dark_x": 930.0}),
        trap("DarkTeeth", "hidden_spikes", {"spikes_pos": v(1056, 513), "count": 2, "tall": True, "up_time": -1.0, "visual_hazard": True, "fire_with": Path("../Clear"),
                                            "fire_signal": Sn("went_dark"), "chain_delay": 0.3}),
    ],
    "def": d(tags=["reading", "fake_exit"], mechanic="false_clear", par=20.0, deaths=(6, 12), solution=f("dir r|to 324|jump 22|grounded|to 584|jump 22|grounded|to 1130|wait 70|to 1500|wait 60|grounded|dir r|to 935|dir 0|wait 40|dir r|to 1014|jump 22|clear 400"), goal="Well done."),
    "name": "Stage Clear!",
    "map": [("O1", "the first clear is a lie: the next stage falls apart under him and he comes out of the ceiling of this one", ["Clear", "@exit"], "OWN"),
            ("O2", "a tile of the floor goes in front of him", ["Tile"], "OWN"),
            ("O3", "before the real door the screen goes dark by itself, and teeth come up in the dark", ["DarkTeeth"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), [])],
}


# ---- 048·2 The One Below (he is the one in the water) ---------------------------------------------------------------------------------------------
STAGE2 = {
    "spawn": v(96, 312), "kill_y": KILL_Y, "props": props(312),
    "solids": SHELL + [r(48, 672, 1200, 48)],
    "nodes": [
        ("exit", "Exit", {"position": v(1200, 312)}),
        trap("Halves", "two_halves", {"surface": 360.0, "upper": HALVES_UP, "lower": HALVES_DOWN, "upper_teeth": [r(312, 312, 72, 15), r(756, 312, 48, 15), r(1116, 312, 48, 15)],
                                      "lower_teeth": [r(192, 312, 48, 15), r(780, 312, 48, 15)], "line_x": 1056.0, "door": Path("../Exit")}),
    ],
    "def": d(tags=["reading", "inversion"], mechanic="two_halves", par=15.0, deaths=(6, 12), goal="The door is down there. So are you.",
             solution=f("dir r|to 176|jump 2|grounded|to 326|jump 2|grounded|to 470|jump 2|grounded|to 738|jump 2|grounded|to 872|jump 2|grounded|to 1190|clear")),
    "name": "The One Below",
    "map": [("O1", "the one in the water is real, the one on the bank is his picture; a gap in both halves changes the two over instead of killing; before the door they change over by "
                   "themselves, so he has to come there as the wrong one", ["Halves", "@exit"], "OWN")],
    "wrong": [("hold right: teeth that stand only in the water", f("dir r|clear 300"), []),
              ("hop the teeth of the bank: into the hole of the water", f("dir r|to 176|jump 2|grounded|to 290|jump 2|clear 120"), []),
              ("come to the line as the real one", f("dir r|to 176|jump 2|grounded|to 326|jump 2|grounded|dir r|clear 400"), ["Halves"])],
}


# ---- 048·3 Still Waters (the pool shows what holds; what he has used is a lie) --------------------------------------------------------------------
S3_OUT = f("dir r|to 284|jump 2|grounded|to 420|jump 2|grounded|to 564|jump 2|grounded|to 708|jump 2|grounded|to 852|jump 2|grounded|to 990|jump 2|grounded|wait 2|jump 2|grounded|wait 2|jump 2|grounded|to 1160")
S3_HIGH = f("to 1138|jump 2|grounded|to 996|jump 2|grounded|to 856|jump 2|grounded|to 622|dir 0|clear")
S3_LOW = f("to 1012|jump 2|grounded|to 868|jump 2|grounded|to 726|jump 2|to 622|dir 0|clear")

STAGE3 = {
    "spawn": v(96, 432), "kill_y": KILL_Y, "props": props(432),
    "solids": SHELL + [r(48, 432, 240, 288), r(288, 672, 732, 48), r(1020, 432, 228, 288), r(1092, 384, 48, 48), r(1140, 336, 108, 96)],
    "nodes": [
        trap("Waters", "still_waters", {"pool": r(288, 480, 732, 192), "stones": [r(300 + 72 * i, 432, 48, 48) for i in range(10)] + [r(1000, 312, 60, 12), r(860, 312, 60, 12), r(716, 312, 60, 12)],
                                        "unseen": [1, 7, 11], "lies": [0, 2, 4], "door": Path("../Exit"), "door_x": 1148.0, "door_y": 336.0, "sinks_to": v(612, 672)}),
        ("exit", "Exit", {"position": v(1200, 336)}),
    ],
    "def": d(tags=["reading", "backtrack"], mechanic="still_waters", par=20.0, deaths=(6, 12), goal="The water does not lie.", solution=S3_OUT + S3_HIGH),
    "name": "Still Waters",
    "map": [("O1", "a stone without a picture in the water holds nothing, a picture without a stone holds; what he has used is a lie from then on; the door leaps into the pool, and where it "
                   "stands there is no water", ["Waters", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), []),
              ("back over the stones he has used", S3_OUT + f("to 1012|jump 2|dir l|clear 200"), ["Waters"]),
              ("into the water beside the door", S3_OUT + S3_HIGH[:-3] + f("to 735|dir 0|wait 5|jump 2|dir r|clear 200"), ["Waters"])],
}


# ---- 048·4 Pick a Door (five doors, five answers, and the real one behind his back) -----------------------------------------------------------------
STAGE4 = {
    "spawn": v(120, 528), "kill_y": KILL_Y, "props": props(528),
    "solids": SHELL + [r(48, 528, 804, 192), r(948, 528, 300, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1200, 528)}),
        trap("Doors", "five_doors", {"door": Path("../Exit")}),
    ],
    "def": d(tags=["reading", "fake_exit", "backtrack"], mechanic="five_doors", par=25.0, deaths=(8, 12), goal="One of them is real. It is not one of them.",
             solution=f("dir r|to 236|jump 2|grounded|to 372|dir 0|wait 55|to 520|jump 2|grounded|to 848|jump 2|grounded|to 1000|dir l|to 952|jump 2|grounded|to 600|dir 0|clear 600")),
    "name": "Pick a Door",
    "map": [("O1", "each door turns into another danger as he comes to it, and the answer to one is wrong for the next; the real one comes up behind his back, is gone when he turns to it "
                   "and walks up to him while he stands with his back to it", ["Doors", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Doors"]),
              ("jump at the second as at the first", f("dir r|to 236|jump 2|grounded|to 380|jump 2|clear 120"), ["Doors"]),
              ("stop at the third as at the second", f("dir r|to 236|jump 2|grounded|to 372|dir 0|wait 55|to 520|dir 0|clear 200"), ["Doors"]),
              ("run after the fourth", f("dir r|to 236|jump 2|grounded|to 372|dir 0|wait 55|to 520|jump 2|grounded|dir r|clear 300"), ["Doors"])],
}


# ---- 048·5 The End (the letters come down into the room) --------------------------------------------------------------------------------------------
S5_SOLUTION = f("dir r|to 425|dir 0|wait 60",                                              # THE END
                "to 462|to 330|dir 0|wait 19|to 410|dir 0|wait 35",                          # the E, the T
                "to 486|dir 0|wait 560",                                                       # the D, behind the step
                "to 400|dir 0|wait 60|to 310|dir 0|wait 60|to 400|dir 0|wait 60",             # the N
                "wait 70|to 320|dir 0|wait 40|dir r|clear 200")                                      # the H, the question mark

STAGE5 = {
    "spawn": v(120, 528), "kill_y": KILL_Y, "props": props(528),
    "solids": SHELL + [r(48, 528, 1200, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(432, 528)}),
        trap("Letters", "the_end", {"door": Path("../Exit")}),
    ],
    "def": d(difficulty=5, tags=["reading", "finale", "chase"], mechanic="the_end", par=40.0, deaths=(12, 20), goal="Thank you for playing.",
             solution=S5_SOLUTION),
    "name": "The End",
    "map": [("O1", "the first door ends the game; the letters of THE END come down into the room: a step, a stamp, a roller, a tooth, and the H with the door under its bar, which he has to let "
                   "fall round him; then THE END? once more", ["Letters", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Letters"])],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
