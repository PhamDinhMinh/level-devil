# Level 051 · PROTOTYPE, not a level of the game. Four trial stages for the owner's hand (docs/BATCH_17_20_REWORK_PROPOSAL.md §7, approved 2026-12-25):
# the first stage of the new 046, 047 and 048 and the second of the new 049, one after the other. Branch proto/surprise-046-049 only; it is taken out again when
# the owner has judged them. Stage 4 needs several lives (that is its idea), so its `solution` is only the way to the first wall.

LEVEL = {
    "name": "Prototype",
    "own_design": True,
    "goal": "Four ideas. Do any of them surprise you?",
    "tags": ["reading"],
    "world": 3,
}

KILL_Y = 760.0
F = 528.0


def props(**kw):
    return dict(ref_props(F), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def d(**kw):
    return dict({"difficulty": 7, "naive_dies": True, "mechanic": "control_rule", "tags": ["reading"], "par": 20.0, "deaths": (5, 20)}, **kw)


def f(s):
    return s.split("|")


SHELL = [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672)]

STAGE1 = {
    "spawn": v(96, F), "kill_y": KILL_Y, "props": props(),
    "solids": SHELL + [r(48, F, 96, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1152, F)}),
        trap("Worm", "sand_worm", {"sand": r(144, F, 1104, 192), "stone": r(912, F - 48, 96, 48), "bait_x": 720.0, "door": Path("../Exit"), "door_to": 1152.0, "door_back": 240.0, "carry_speed": 400.0}),
    ],
    "def": d(solution=f("dir r|to 655|jump 22|grounded|to 868|jump 22|dir r|to 950|dir 0|grounded|wait 6|grounded|wait 40|dir r|grounded|to 1060|dir 0|wait 40|dir l|wait 45|grounded|jump 22|dir l|to 670|dir 0|wait 50|dir l|wait 46|dir 0|wait 48|dir l|clear 500"), goal="The door is right there."),
    "name": "Bait",
    "map": [("O1", "the door stands on the tongue of something in the sand; it hears landings; the boulder makes it spit the real door out", ["Worm", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Worm"])],
}

STAGE2 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(),
    "solids": SHELL + [r(48, F, 552, 192), r(600, 624, 192, 96), r(792, F, 96, 192), r(888, F + 48, 72, 144), r(960, F, 288, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1176, F)}),
        spikes_up("PitTeeth", 600, 624, 8),
        ("oneway", "Line1", {"rect": r(936, 480, 72, 12)}),
        ("oneway", "Line2", {"rect": r(1020, 432, 72, 12)}),
        trap("Sun", "falling_sun", {"floor_y": F, "planks": [r(600 + 48 * i, F, 48, 12) for i in range(4)]}),
    ],
    "def": d(solution=f("dir r|to 302|dir l|to 296|dir 0|wait 28|dir r|to 915|dir 0|grounded|wait 330|dir r|jump 22|grounded|to 996|dir 0|wait 90|dir r|clear 400"), goal="What a lovely day."),
    "name": "Nice Weather",
    "map": [("O1", "the sun of the picture falls, hops at him, rolls after him, burns the bridge, sets in the pit and rises before the door", ["Sun"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Sun"])],
}


def stones_room(dx=0.0):
    """The ground of stage 4; stage 3 shows the same room as the stage that is not there."""
    return [r(dx, 0, 1296, 48), r(dx, 48, 48, 672), r(dx + 1248, 48, 48, 672), r(dx + 48, F, 552, 192), r(dx + 432, 432, 48, 96),
            r(dx + 600, F + 48, 192, 144), r(dx + 792, F, 456, 192), r(dx + 1056, 432, 192, 96)]


STAGE3 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(room_width=2592.0),
    "solids": SHELL + [r(48, F, 288, 192), r(336, 624, 96, 96), r(432, F, 168, 192), r(696, F, 552, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1176, F)}),
        spikes_up("PitTeeth", 336, 624, 4),
        trap("Tile", "collapsing_floor", {"segment_rect": r(600, F, 96, 192), "trigger_rect": r(570, 432, 24, 96), "shake_time": 0.0}),
        trap("Clear", "false_clear", {"door": Path("../Exit"), "next_solids": stones_room(1296.0), "next_spawn": v(1416, F), "next_door": v(2484, 432), "next_teeth": r(1896, F + 48, 192, 15),
                                      "breaks_at": 1590.0, "lands_at": v(800, 100), "dark_x": 930.0}),
        trap("DarkTeeth", "hidden_spikes", {"spikes_pos": v(1056, F - 12), "count": 2, "up_time": -1.0, "visual_hazard": True, "fire_with": Path("../Clear"),
                                            "fire_signal": Sn("went_dark"), "chain_delay": 0.3}),
    ],
    "def": d(solution=f("dir r|to 324|jump 22|grounded|to 584|jump 22|grounded|to 1130|wait 70|to 1500|wait 60|grounded|dir r|to 935|dir 0|wait 40|dir r|to 1014|jump 22|clear 400"), goal="Well done."),
    "name": "Stage Clear!",
    "map": [("O1", "the first clear is a lie: the next stage falls apart under him and he comes out of the ceiling of this one", ["Clear", "@exit"], "OWN"),
            ("O2", "a tile of the floor goes in front of him", ["Tile"], "OWN"),
            ("O3", "before the real door the screen goes dark by itself, and teeth come up in the dark", ["DarkTeeth"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), [])],
}

STAGE4 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(),
    "solids": stones_room(),
    "nodes": [
        ("exit", "Exit", {"position": v(1188, 432)}),
        spikes_up("PitTeeth", 600, F + 48, 8),
        trap("FootTeeth", "hidden_spikes", {"spikes_pos": v(384, F - 12), "count": 2, "trigger_rect": r(406, F - 30, 26, 30), "trigger_delay": 0.35, "up_time": -1.0, "visual_hazard": True}),
        trap("Stones", "stone_lives", {"wake_x": 840.0, "ledges": [r(432, 340, 48, 93), r(1040, 340, 208, 93)]}),
    ],
    "def": d(solution=f("dir r|to 380|clear"), goal="Nothing is wasted here."),
    "name": "Stepping Stones",
    "map": [("O1", "every death leaves a stone Nib: a step up the wall, a stone in the pit; past the pit they wake and leap after him, and one of them is the step to the door", ["Stones"], "OWN"),
            ("O2", "teeth at the foot of the wall for whoever stands there", ["FootTeeth"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["FootTeeth"])],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4]
