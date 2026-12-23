# Level 030 · The Way Back (D7). Phase 4.5 Batch 06 — DRAFT (pre Design Gate): not approved, not in production.
# Our own design (owner, 2026-12-22): ONE long stage in five parts, full of things that are not what they look like, harder than anything before it. No
# layout is taken from a reference level; the pieces are those of Level 021–029 and three new lies: teeth that do nothing, a flag that keeps nothing, a
# step that is not there. The parts are written below one by one, each in its own coordinates (S1 … S5); join() puts them behind each other. At the end
# of a part the door runs away and the wall behind it opens; right after the wall stands a real flag (Stage.parts), and the wall shuts again.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "The Way Back",
    "reference": "none (our own design)",
    "own_design": True,
    "goal": "What he has learned to trust lies to him: teeth, floors, flags, doors, his own hands, and at last the way he came.",
    "tags": ["combination", "memory", "bait", "timing"],
    "world": 2,
}

W, F, KILL_Y = 3456.0, 576.0, 744.0


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def block(name, rect, **kw):
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True, "crush": False}
    p.update(kw)
    return ("trap", name, p)


def rule(name, **kw):
    return trap(name, "control_rule", dict({"apply_base": False, "show_cue": False}, **kw))


def back(**kw):
    """A piece of the way back: nothing sets it off before he has reached the checkpoint."""
    return dict({"armed_by": Path("../Turn")}, **kw)


def turn(delay=0.0):
    return {"fire_with": Path("../Turn"), "chain_delay": float(delay)}


def teeth(name, x, phase):
    """Six teeth (144 pt) that go with the clock: phase 0 = up at the start, 1 = up after the odd ticks."""
    return trap(name, "beat_spikes", {"beat": Path("../Clock"), "spikes_pos": v(x, F - 12), "count": 6, "phase": phase})


def gun(name, first, every, **kw):
    """The cannon's bullets (Level 023), one every `every` s along the floor to the left, until stop_with fires."""
    return trap(name, "shells", dict({"origins": [v(2088, 552)] * 4, "delays": [first + every * k for k in range(4)], "loop_time": every * 4, "dir": v(-1, 0),
                                      "look": 1, "size": v(34, 48), "speed": 430.0, "behind_terrain": True, "blast": v(116, 110)}, **kw))


def march(name, x, n, speed, delay):
    """n small spikes that come out of the floor at x, run at him and sink again at the edge of the room."""
    return trap(name, "spike_runner", {"start": v(x, F - 6), "count": n, "start_hidden": True, "behind_terrain": True, "fire_with": Path("../Marchers"),
                                       "chain_delay": delay, "steps": [{"out": True, "time": 0.1}, {"to": v(2290, F - 6), "speed": speed}, {"out": False, "time": 0.1}]})


def jump(x, way):
    return ["to %d" % x, "jump 2", "dir " + way, "grounded"]


HOP_R, HOP_L = ["jump 2", "dir r", "grounded"], ["jump 2", "dir l", "grounded"]
# There. Each field is entered with a jump just before its teeth sink.
O_STEP = jump(205, "r")
O_CLOCK = ["to 350", "dir 0", "tick 1", "to 480", "dir 0", "wait 28"] + HOP_R + ["to 624", "dir 0", "wait 28"] + HOP_R + ["to 768", "dir 0", "wait 45"] + HOP_R
O_GUN = jump(1066, "r") + jump(1360, "r") + jump(1592, "r") + jump(1827, "r") + jump(2072, "r")
O_SPIKES = jump(2570, "r") + jump(2705, "r") + jump(2830, "r")
OUTWARD = O_STEP + O_CLOCK + O_GUN + O_SPIKES + ["to 3190", "dir 0"]
# Back.
B_FLY = ["wait 60", "fly 3060 420", "fly 2900 560", "fly 2700 630", "fly 2230 500", "dir l", "grounded"]
B_CANNON = HOP_L + ["to 1900", "dir 0"]
B_GUN = B_CANNON + ["to 1690", "dir 0", "wait 25"] + jump(1662, "l") + ["dir 0", "to 1520", "dir 0", "wait 55"] + jump(1462, "l") + ["dir 0", "to 1210", "dir 0", "wait 50"] \
    + jump(1186, "l")
B_CLOCK = ["to 990", "dir 0", "tick +19", "wait 40"] + HOP_L + sum([["to %d" % x, "dir 0", "wait %d" % n] + HOP_L for x, n in ((846, 16), (702, 20), (558, 20))], [])
B_STEP = jump(320, "l")
B_LAST = ["to 170", "dir 0", "wait 60"] + jump(258, "r") + ["dir r"]
SOLUTION = OUTWARD + ["flag Turn"] + B_FLY + B_GUN + B_CLOCK + B_STEP + B_LAST + ["clear 200"]

def teeth_row(name, x, n, **kw):
    """n teeth of 12 pt standing on the floor from the start of the life. All rows look the same; harmless=True does nothing."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, F - 12), "count": n, "up_at_start": True}, **kw))


def pop(name, x, n, zone=None, **kw):
    """n teeth that come out of the floor when he enters `zone` (or with a chain) and go in again."""
    p = {"spikes_pos": v(x, F - 12), "count": n, "pop_time": 0.06, "up_time": 0.9}
    if zone:
        p["trigger_rect"] = zone
    return trap(name, "hidden_spikes", dict(p, **kw))


def lying_door(name, x, n=4, **kw):
    """A door like every other. Whoever touches it stands on teeth."""
    return [trap(name, "fake_exit", dict({"door_pos": v(x, F), "trigger_rect": r(x - 8, F - 32, 16, 32), "spikes_path": Path("../%sTeeth" % name)}, **kw)),
            pop(name + "Teeth", x - 12 * n, n, up_time=-1.0)]


def drop(name, rect, **kw):
    """A piece of the floor that falls away for good."""
    return block(name, rect, steps=[{"to": v(0, 170), "speed": 700.0, "hide": True}], **kw)


# ---- 030·1 ------------------------------------------------------------------------------------------------------------------------
W1 = 2592.0
S1 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": dict(ref_props(F), room_width=W1),
    "solids": [r(0, 0, 48, 720), r(2544, 0, 48, 720), r(48, F, 288, 144), r(480, F, 648, 144), r(1224, F, 888, 144), r(2208, F, 336, 144),
               r(1800, 0, 96, 384), r(1896, 0, 96, 336), r(1992, 0, 552, 384)],
    "nodes": [
        trap("Bridge", "hidden_platform", {"platform_rect": r(336, F, 72, 24), "reveal": 0}),
        trap("Lid", "fake_floor", {"tile_rect": r(408, F, 72, 144), "reveal_after_first": False}),
        teeth_row("Paper", 600, 2, harmless=True),
        pop("Landing", 672, 5, r(600, 440, 78, 118), zone_require="airborne"),
        teeth_row("Real", 912, 2),
        pop("Edge", 1056, 3, r(1050, 440, 78, 136), zone_require="grounded", trigger_delay=0.35),
        trap("Flag", "checkpoint", {"trigger_rect": r(1392, 544, 24, 32), "feet": v(1404, F), "fake": True}),
        pop("FlagTeeth", 1368, 4, None, fire_with=Path("../Flag"), pop_time=0.03),
        *lying_door("Door1", 1668),
        trap("Slab", "falling_block", {"block_rect": r(1896, 336, 96, 48), "land_y": F, "trigger_rect": r(1900, 384, 24, 192), "shake_time": 0.0, "stone": False,
                                       "fall_gravity": 2600.0}),
        trap("Door", "moving_exit", {"anchors": [v(2460, F), v(1848, F), v(3300, F)], "triggers": [r(2340, 440, 40, 136), r(1896, 430, 72, 98)], "hop_time": 1.1,
                                     "hop_times": [1.1, 2.0], "arc_height": 130.0, "zones_in_turn": True, "runs_away": True}),
        drop("Hole", r(2112, F, 96, 144), trigger_rect=r(2216, 440, 24, 136), zone_dir=-1),
        trap("SlabTeeth", "hidden_spikes", {"spikes_pos": v(1896, 516), "count": 4, "pop_time": 0.06, "up_time": 1.3, "reveal_on_fire": True,
                                            "fire_with": Path("../Hole"), "chain_delay": 0.35}),
    ],
}
SOL1 = ["dir r", "to 400", "jump 2", "dir r", "grounded", "to 690"] + jump(885, "r") + jump(1118, "r") + jump(1352, "r") + jump(1616, "r") \
    + ["to 1925", "dir l", "wait 24", "dir 0", "wait 30"] + jump(1862, "r") + ["to 2350", "dir 0", "wait 20"] + jump(2222, "l") + ["to 2040", "dir 0", "wait 60"] + jump(2025, "l") + ["dir 0", "wait 20", "to 2095"] + jump(2100, "r") + ["dir r"]
S1["def"] = {"difficulty": 6, "naive_dies": True, "mechanic": "fake_floor", "solution": SOL1, "par": 20.0, "deaths": (8, 25), "goal": "What looks deadly is safe, and what looks safe is not.", "tags": ["fake", "memory", "bait", "hidden"]}
S1["name"] = "The Opposite"
S1["map"] = [
    ("A1", "a hole he can walk over, and a floor right behind it that is not there", ["Bridge", "Lid"], "ADDED"),
    ("A2", "teeth that do nothing; whoever jumps them comes down on teeth that do. The next row looks the same and is real", ["Paper", "Landing", "Real"], "ADDED"),
    ("A3", "whoever stops to look at the second hole is bitten", ["Edge"], "ADDED"),
    ("A4", "a flag that keeps nothing and bites, a door that is none", ["Flag", "FlagTeeth", "Door1", "Door1Teeth"], "ADDED"),
    ("A5", "a piece of the ceiling comes down in front of him and is a step afterwards", ["Slab"], "ADDED"),
    ("A6", "the real door jumps back behind the step, right beside the wrong one; the floor behind him falls, the step grows teeth for a moment; when he is nearly there it leaps over him and is gone", ["Door", "Hole", "SlabTeeth"], "ADDED"),
]
S1["wrong"] = [
    ("jump over the hole", ["to 325", "jump 2", "dir r", "wait 90"], ["Lid"]),
    ("jump over the first teeth", SOL1[:4] + jump(588, "r") + ["wait 60"], ["Landing"]),
    ("walk through the second teeth too", SOL1[:5] + ["dir r", "wait 90"], []),
    ("stop at the edge", SOL1[:9] + ["to 1080", "dir 0", "wait 90"], ["Edge"]),
    ("take the flag", SOL1[:13] + ["dir r", "wait 90"], ["Flag"]),
    ("take the first door", SOL1[:17] + ["dir r", "wait 90"], ["Door1"]),
    ("run on under the ceiling", SOL1[:21] + ["dir r", "wait 120"], ["Slab"]),
    ("run after the door", SOL1[:SOL1.index("to 2350")] + ["to 2350", "dir 0", "wait 20", "dir l", "wait 120"], ["Hole"]),
    ("climb the block at once", SOL1[:SOL1.index("to 2040")] + jump(2025, "l") + ["wait 30"], ["SlabTeeth"]),
]
S1["why"] = "Every rule he learned in twenty-nine levels is turned round once, and then turned back."


# ---- 030·2 ------------------------------------------------------------------------------------------------------------------------
CHASE = 254.0      # he runs 244


def later_saw(name, wait):
    """The saws after the first two. Whoever runs never sees them; without them he could jump back over the first two at the start and then walk the whole part
    in peace. They come again and again until he has reached the wall, and are gone then."""
    return saw(name, v(0, F), 44, behind_terrain=True, start_hidden=True, fire_with=Path("../Chaser"), vanish_with=Path("../Wall"), vanish_signal=Sn("triggered"),
               again_rect=r(48, 300, 1650, 276), steps=[{"wait": wait, "roll": 1, "speed": CHASE, "until_x": 2124.0, "fall": False}, {"radius": 0.0, "time": 0.12}])


S2 = {
    "spawn": v(168, F), "kill_y": KILL_Y, "props": dict(ref_props(F), room_width=W1),
    "solids": [r(0, 0, 48, 720), r(2544, 0, 48, 720), r(48, F, 512, 144), r(640, F, 480, 144), r(1216, F, 1184, 144), r(2472, F, 72, 144),
               r(1296, 0, 216, 492)],
    "nodes": [
        saw("Chaser", v(0, F), 44, behind_terrain=True, start_hidden=True, trigger_rect=r(196, 440, 20, 136), steps=[
            {"roll": 1, "speed": CHASE, "until_x": 2124.0, "fall": False}, {"radius": 0.0, "time": 0.12}]),
        saw("Second", v(0, F), 44, behind_terrain=True, start_hidden=True, fire_with=Path("../Chaser"), steps=[
            {"wait": 1.0, "roll": 1, "speed": CHASE, "until_x": 2124.0, "fall": False}, {"radius": 0.0, "time": 0.12}]),
        *[later_saw("Later%d" % k, 1.0 + 1.4 * k) for k in range(1, 6)],
        pop("First", 432, 2, r(330, 440, 20, 136), up_time=-1.0),
        block("StepUp", r(960, F, 48, 144), start_hidden=True, trigger_rect=r(850, 440, 20, 136), steps=[{"to": v(0, -48), "speed": 700.0}]),
        spikes_down("Low", 1296, 492.0, 9),
        teeth_row("Paper", 1392, 3, harmless=True),
        *lying_door("Door1", 1668),
        pop("Twin1", 1824, 2, r(1730, 440, 20, 136), up_time=-1.0),
        pop("Twin2", 1960, 2, None, fire_with=Path("../Twin1"), chain_delay=0.45, up_time=-1.0),
        block("Wall", r(2160, F, 48, 144), start_hidden=True, trigger_rect=r(2040, 440, 20, 136), steps=[
            {"to": v(0, -143), "speed": 900.0}, {"wait": 2.3, "to": v(0, 0), "speed": 500.0, "hide": True}]),
        pop("After", 2264, 2, r(2215, 440, 20, 136), up_time=-1.0),
        trap("Lid", "fake_floor", {"tile_rect": r(2400, F, 72, 144), "reveal_after_first": False}),
        trap("Door", "moving_exit", {"anchors": [v(2508, F), v(3300, F)], "triggers": [r(2408, 380, 60, 150)], "hop_time": 1.2, "arc_height": 130.0, "runs_away": True}),
    ],
}
SOL2 = jump(415, "r") + jump(550, "r") + jump(905, "r") + jump(1108, "r") + jump(1620, "r") + jump(1808, "r") + jump(1934, "r") \
    + ["to 2120", "dir 0", "wait 6", "jump 2", "dir l", "grounded", "dir 0", "wait 5", "jump 2", "dir l", "grounded", "dir 0", "wait 80"] \
    + jump(1945, "r") + jump(2246, "r") + jump(2388, "r") + ["dir r"]
S2["def"] = {"difficulty": 7, "naive_dies": True, "mechanic": "saw_blade", "solution": SOL2, "par": 16.0, "deaths": (10, 30), "goal": "Something is behind him the whole way, and there is no time to look at what is in front.", "tags": ["chase", "fake", "memory", "timing"]}
S2["name"] = "No Time to Look"
S2["map"] = [
    ("A1", "a saw comes out of the wall behind him and rolls after him to the far end, a little faster than he runs", ["Chaser"], "ADDED"),
    ("A2", "teeth and a step come out of the floor in front of him", ["First", "StepUp"], "ADDED"),
    ("A3", "teeth under a low ceiling full of teeth: he cannot jump them, and he does not have to", ["Low", "Paper"], "ADDED"),
    ("A4", "a door in the middle of the run that is none", ["Door1", "Door1Teeth"], "ADDED"),
    ("A5", "two rows of teeth with one place to land between them", ["Twin1", "Twin2"], "ADDED"),
    ("A6", "a wall shuts the way: he has to turn round and jump over the saw", ["Wall"], "ADDED"),
    ("A7", "a second saw a second behind the first: whoever rests after the jump is caught, he has to jump again at once", ["Second"], "ADDED"),
    ("A8", "the wall behind him sends more saws until he has reached the end: jumping back over the first two at the start does not end the chase",
     ["Later%d" % k for k in range(1, 6)], "ADDED"),
    ("A9", "the wall is gone and nothing is behind him any more: teeth come up where he runs on, and right after them the last piece of floor is not there", ["After", "Lid", "Door"], "ADDED"),
]
S2["wrong"] = [
    ("stop and look", ["to 400", "dir 0", "wait 150"], ["Chaser"]),
    ("run on into the first teeth", ["dir r", "wait 90"], ["First"]),
    ("stop at the hole", SOL2[:4] + ["to 540", "dir 0", "wait 150"], ["Chaser"]),
    ("jump the teeth under the ceiling", SOL2[:16] + ["to 1375", "jump 2", "dir r", "wait 60"], []),
    ("run into the door", SOL2[:16] + ["dir r", "wait 200"], ["Door1"]),
    ("run on after the first of the two rows", SOL2[:24] + ["dir r", "wait 60"], ["Twin2"]),
    ("wait at the wall", SOL2[:28] + ["to 2120", "dir 0", "wait 120"], ["Chaser", "Wall"]),
    ("jump back over the saws at the start", ["to 280", "dir 0", "wait 20", "jump 2", "dir l", "grounded", "dir 0", "jump 2", "dir l", "grounded", "dir 0", "wait 200"], ["Later1"]),
    ("rest after the jump over the saw", SOL2[:SOL2.index("wait 5")] + ["wait 90"], ["Second"]),
    ("run on when the wall is gone", SOL2[:SOL2.index("to 2246")] + ["dir r", "wait 200"], ["After"]),
    ("run to the door", SOL2[:SOL2.index("to 2388")] + ["dir r", "wait 200"], ["Lid"]),
]
S2["why"] = "The lies are those of the stage before, but now there is no time to test them."


# ---- 030·3 ------------------------------------------------------------------------------------------------------------------------
def ledge(name, x, w=96, **kw):
    """A piece of floor hanging over nothing that looks like the solid ones around it."""
    return trap(name, "hidden_platform", dict({"platform_rect": r(x, F, w, 24), "reveal": 2}, **kw))


S3 = {
    "spawn": v(168, F), "kill_y": KILL_Y, "props": dict(ref_props(F), room_width=W1),
    "solids": [r(0, 0, 48, 720), r(2544, 0, 48, 720), r(48, F, 432, 144), r(560, F, 96, 24), r(1072, F, 96, 24), r(1248, F, 96, 24), r(1424, F, 96, 24),
               r(1776, F, 768, 144), r(2184, 528, 96, 48)],
    "nodes": [
        ledge("Gone", 736, trigger_rect=r(736, 566, 96, 12), action=1, wobble_time=0.3, blink_count=0, zone_require="grounded"),
        trap("Air", "fake_floor", {"tile_rect": r(912, F, 96, 24), "reveal_after_first": False}),
        trap("Net", "hidden_platform", {"platform_rect": r(894, 624, 132, 24), "reveal": 1, "trigger_rect": r(894, 614, 132, 12), "action": 1, "wobble_time": 0.55, "blink_count": 0,
                                        "zone_require": "grounded"}),
        rule("Swap", trigger_rect=r(1072, 440, 96, 136), zone_require="grounded", fire_reverse=2),
        ledge("Dodger", 1600, trigger_rect=r(1524, 440, 40, 130), action=2, move_offset=v(20, 0), move_time=0.12, zone_require="airborne"),
        block("Cannon", r(2208, 480, 48, 48), solid=False, cannon=-1),
        trap("Gun", "shells", {"origins": [v(2232, 504)] * 4, "delays": [0.1 + 1.3 * k for k in range(4)], "loop_time": 5.2, "dir": v(-1, 0), "look": 1, "size": v(34, 48),
                               "speed": 430.0, "behind_terrain": True, "blast": v(116, 110), "fire_with": Path("../Swap"), "stop_with": Path("../@F4")}),
        trap("Flag", "checkpoint", {"trigger_rect": r(1884, 544, 24, 32), "feet": v(1896, F), "fake": True}),
        rule("Back", fire_with=Path("../Flag"), fire_reverse=1),
        trap("Door", "moving_exit", {"anchors": [v(2460, F), v(1812, F), v(3300, F)], "triggers": [r(2350, 440, 40, 136), r(1890, 440, 60, 136)], "hop_time": 1.2,
                                     "hop_times": [1.2, 2.0], "arc_height": 330.0, "hop_arcs": [330.0, 150.0], "zones_in_turn": True, "runs_away": True}),
        pop("Late", 1976, 2, None, fire_with=Path("../Door"), chain_delay=0.4, up_time=-1.0),
        rule("Again", fire_with=Path("../Door"), fire_reverse=2),
    ],
}
SOL3 = """to 470|jump 2|dir r|grounded|to 646|jump 2|dir r|grounded|to 815|jump 2|dir r|grounded|to 1000|jump 2|dir r|grounded|to 1090|dir 0|wait 42|to 1158|jump 2|dir r|grounded|dir 0|wait 48|to 1334|jump 2|dir r|grounded|dir 0|wait 18|to 1516|jump 2|dir r|grounded|dir 0|wait 12|to 1700|jump 2|dir r|grounded|dir 0|to 2130|dir 0|wait 66|to 2156|jump 2|dir r|grounded|to 2300|dir 0|to 2362|dir 0|wait 60|to 2308|jump 2|dir l|grounded|to 2120|dir 0|wait 18|to 2056|jump 2|dir l|grounded|to 1930|dir 0|wait 30|to 1962|jump 2|dir r|grounded|dir 0|wait 20|to 2156|jump 2|dir r|grounded|dir r""".split("|")
S3["def"] = {"difficulty": 7, "naive_dies": True, "mechanic": "control_rule", "solution": SOL3, "par": 18.0, "deaths": (10, 35), "goal": "The floor cannot be trusted, and half-way neither can his own hands.", "tags": ["controls", "fake", "timing", "memory"]}
S3["name"] = "Wrong Way Round"
S3["map"] = [
    ("A1", "a ledge that goes as soon as he stands on it", ["Gone"], "ADDED"),
    ("A2", "a ledge that is not there; under it something holds him, but not for long", ["Air", "Net"], "ADDED"),
    ("A3", "on the next ledge Left and Right change places, without a word", ["Swap"], "ADDED"),
    ("A4", "bullets at the height of his head: safe while he stands, deadly when he jumps at the wrong moment", ["Cannon", "Gun"], "ADDED"),
    ("A5", "the last ledge moves away under his jump", ["Dodger"], "ADDED"),
    ("A6", "a flag that keeps nothing: it gives him his hands back, in the middle of a run", ["Flag", "Back"], "ADDED"),
    ("A7", "the door jumps back to the edge of the hole, his hands change again, and teeth come up between them", ["Door", "Again", "Late"], "ADDED"),
]
S3["wrong"] = [
    ("rest on the second ledge", SOL3[:8] + ["dir 0", "wait 90"], ["Gone"]),
    ("rest where he was caught", SOL3[:12] + ["dir 0", "wait 120"], ["Air", "Net"]),
    ("press right, as always", SOL3[:16] + ["press r", "wait 90"], ["Swap"]),
    ("jump on at once", SOL3[:23] + jump(1334, "r") + ["wait 30"], ["Gun"]),
    ("run back to the door", SOL3[:SOL3.index("to 2308")] + jump(2308, "l") + ["dir l", "wait 150"], ["Late"]),
]
S3["why"] = "A floor that lies, hands that lie, and a gun that punishes the one habit that always helped: jumping."


# ---- 030·4 ------------------------------------------------------------------------------------------------------------------------
JET = dict(thrust=1280.0, thrust_rise=300.0, thrust_glide=0.47, phys_run_speed=183.0, phys_gravity=1280.0, phys_max_fall=300.0)


def gate(name, x, top, gap, shift, speed=520.0, zone=None, **kw):
    """Two pillars with an opening of `gap` pt from y = top, teeth on both lips. When he comes near, the opening goes `shift` pt down (or up)."""
    z = zone or r(x - 150, 0, 30, 720)
    up, low = name + "Up", name + "Low"
    move = lambda d: {"steps": [{"to": v(0, d), "speed": speed}], "trigger_rect": z} if d else {}  # noqa: E731
    a, b = shift if isinstance(shift, tuple) else (shift, shift)
    return [block(up, r(x, top - 700, 48, 700), **dict(move(a), **kw)), block(low, r(x, top + gap, 48, 700), **dict(move(b), **kw)),
            trap(up + "Teeth", "hidden_spikes", {"spikes_pos": v(x, top), "count": 2, "ceiling": True, "up_at_start": True, "rides_on": Path("../" + up)}),
            trap(low + "Teeth", "hidden_spikes", {"spikes_pos": v(x, top + gap - 12), "count": 2, "up_at_start": True, "rides_on": Path("../" + low)})]


S4 = {
    "spawn": v(168, F), "kill_y": KILL_Y, "props": dict(ref_props(F), room_width=W1),
    "solids": [r(0, 0, 48, 720), r(2544, 0, 48, 720), r(48, F, 288, 144), r(1344, F, 240, 144), r(1680, F, 144, 144), r(2352, F, 192, 144), r(48, 0, 2496, 96)],
    "nodes": [
        rule("Jet", fire_with=Path("../Start"), fire_reverse=1, fire_thrust=1, **JET),
        *gate("G1", 552, 230, 150, 160),
        *gate("G2", 840, 400, 150, -190),
        *gate("G3", 1128, 260, 150, 0),
        trap("Flag", "checkpoint", {"trigger_rect": r(1428, 96, 24, 480), "feet": v(1440, F), "fake": True}),
        rule("Out", fire_with=Path("../Flag"), fire_thrust=0),
        pop("Island", 1476, 2, None, fire_with=Path("../Flag"), chain_delay=0.25),
        rule("On", trigger_rect=r(1760, 96, 40, 480), fire_thrust=1, **JET),
        *gate("G4", 2040, 240, 240, (70, -60), speed=130.0),
        saw("Saw", v(2220, 170), 40, start_hidden=False, patrol_a=v(2220, 170), patrol_b=v(2220, 690), patrol_dir=1, patrol_speed=260.0, patrol_on_fire=True, fire_with=Path("../Start")),
        trap("Door", "moving_exit", {"anchors": [v(2496, F), v(1728, F), v(1728, F)], "triggers": [r(2380, 300, 40, 276), r(1740, 690, 12, 12)], "hop_time": 1.4, "arc_height": -200.0, "runs_away": True}),
        pop("DoorTeeth", 1692, 3, r(1690, 500, 76, 76), armed_by=Path("../Door"), up_time=-1.0, pop_time=0.03),
    ],
}
SOL4 = """to 300|fly 420 330|fly 560 480|fly 700 480|fly 860 300|fly 1000 350|fly 1160 350|fly 1300 420|dir r|grounded|to 1458|jump 2|dir r|grounded|to 1574|jump 2|dir r|grounded|to 1735|dir 0|wait 200|to 1790|fly 1950 390|fly 2130 390|fly 2330 420|dir r|grounded|to 2410|dir 0|wait 70|dir r""".split("|")
S4["def"] = {"difficulty": 7, "naive_dies": True, "mechanic": "control_rule", "solution": SOL4, "par": 30.0, "deaths": (10, 35), "goal": "He can fly, but every opening knows that he is coming.", "tags": ["controls", "timing", "memory", "fake"]}
S4["name"] = "Smoke"
S4["map"] = [
    ("A1", "he flies from the first step; every opening has teeth on both lips", ["Jet"], "ADDED"),
    ("A2", "the first opening drops when he comes near, the second one rises, the third one only looks as if it would",
     [g + p for g in ("G1", "G2", "G3") for p in ("Up", "Low", "UpTeeth", "LowTeeth")], "ADDED"),
    ("A3", "a flag that keeps nothing and takes the smoke away; teeth right behind it", ["Flag", "Out", "Island"], "ADDED"),
    ("A4", "the smoke comes back over the next hole; the opening there closes to a slit", ["On", "G4Up", "G4Low", "G4UpTeeth", "G4LowTeeth"], "ADDED"),
    ("A5", "a saw goes up and down behind the slit", ["Saw"], "ADDED"),
    ("A6", "the door sinks and comes up on the other side of all that, as he has learned by now; whoever flies back to it is bitten: this time the way out is the wall, which opens a moment later", ["Door", "DoorTeeth"], "ADDED"),
]
S4["wrong"] = [
    ("fly straight at the first opening", ["to 300", "fly 420 330", "fly 700 432", "wait 90"], ["G1Up"]),
    ("stay at the height that worked", SOL4[:4] + ["fly 1000 356", "wait 90"], ["G2Up"]),
    ("run on past the flag", SOL4[:10] + ["dir r", "wait 60"], ["Island"]),
    ("fly on without looking at the saw", SOL4[:SOL4.index("to 1735")] + ["to 1735", "dir 0", "wait 10"] + SOL4[SOL4.index("to 1790"):SOL4.index("to 2410")] + ["wait 5"], ["G4Up"]),
    ("fly back after the door", SOL4[:-3] + ["dir 0", "wait 100", "dir l", "to 2370", "fly 2150 390", "fly 2000 390", "fly 1850 450", "dir l", "wait 120"], ["Door", "DoorTeeth"]),
]
S4["why"] = "Flying was the easy way out of a trap. Here everything moves because he flies."


STAGE5 = {
    "spawn": v(168, F), "kill_y": KILL_Y, "props": dict(ref_props(F), room_width=W),
    "solids": [r(0, 0, 48, 720), r(3408, 0, 48, 720), r(48, F, 1512, 144), r(1632, F, 432, 144), r(2112, F, 144, 144), r(3120, F, 288, 144),
               r(1104, 528, 48, 48), r(2112, 528, 96, 48), r(2208, 0, 1200, 96)],
    "nodes": [
        rule("Calm", fire_with=Path("../Start"), fire_reverse=1, fire_thrust=0),
        trap("Turn", "checkpoint", {"trigger_rect": r(3180, 440, 40, 136), "feet": v(3240, F)}),
        # the first room: a clock
        trap("Clock", "beat", {"start_with": Path("../Start"), "first": 1.28, "period": 1.2, "quick_with": Path("../Turn"), "quick_period": 0.9}),
        teeth("TeethA", 384, 0), teeth("TeethB", 528, 1), teeth("TeethC", 672, 0), teeth("TeethD", 816, 1),
        # the second room: a cannon
        block("Cannon", r(2064, 528, 48, 48), solid=False, cannon=-1, steps=[{"to": v(0, -48), "speed": 300.0}], **turn()),
        block("Base2", r(2064, F, 48, 200), steps=[{"to": v(0, -48), "speed": 300.0}], **turn()),
        gun("Gun", 0.2, 1.5, trigger_rect=r(1000, 440, 40, 136), stop_with=Path("../Turn"), cancel_with=Path("../Turn")),
        rule("Quiet", **back(trigger_rect=r(1010, 400, 40, 176))),
        gun("GunBack", 0.3, 1.3, origins=[v(2088, 504)] * 4, stop_with=Path("../Quiet"), **back(trigger_rect=r(1960, 400, 60, 176))),
        block("Bridge", r(1560, F, 72, 144), steps=[{"to": v(0, 170), "speed": 700.0, "hide": True}], **turn()),
        # the third room: small spikes, then no floor at all
        rule("Marchers", trigger_rect=r(2290, 440, 40, 136), cancel_with=Path("../Turn")),
        march("March1", 2900, 1, 200.0, 0.0), march("March2", 3100, 1, 200.0, 0.0), march("March3", 3090, 2, 330.0, 1.7),
        block("Floor", r(2256, F, 864, 144), steps=[{"to": v(0, 170), "speed": 700.0, "hide": True}], **turn(0.25)),
        rule("JetOn", fire_thrust=1, thrust=1280.0, thrust_rise=300.0, thrust_glide=0.47, phys_run_speed=183.0, phys_gravity=1280.0, phys_max_fall=300.0, **turn()),
        rule("JetOff", fire_thrust=0, **back(trigger_rect=r(2112, 96, 130, 480))),
        saw("SawLow", v(2976, 790), 44, start_hidden=True, behind_terrain=True, patrol_a=v(2976, 790), patrol_b=v(2976, 170), patrol_dir=1, patrol_speed=300.0,
            patrol_on_fire=True, **turn(0.4)),
        saw("SawHigh", v(2496, 40), 44, start_hidden=True, behind_terrain=True, patrol_a=v(2496, 40), patrol_b=v(2496, 640), patrol_dir=1, patrol_speed=300.0,
            patrol_on_fire=True, **turn(0.4)),
        block("Column", r(2736, -96, 48, 480), steps=[{"to": v(0, 144), "speed": 520.0}], **back(trigger_rect=r(2830, 96, 40, 624), zone_dir=-1)),
        trap("ColumnTeeth", "hidden_spikes", {"spikes_pos": v(2736, 384), "count": 2, "ceiling": True, "up_at_start": True, "rides_on": Path("../Column")}),
        # the start, which is the end
        trap("Door", "moving_exit", dict({"anchors": [v(3324, F), v(96, F), v(342, F)], "triggers": [r(3420, 680, 20, 20), r(150, 440, 30, 136)], "hop_time": 1.5,
                                         "hop_times": [1.5, 0.6], "arc_height": 330.0, "hop_arcs": [330.0, 130.0], "zones_in_turn": True, "door_enter_airborne": True}, **turn())),
        *lying_door("Door1", 1412),
        block("Step", r(240, 528, 48, 48), steps=[{"wait": 0.5, "to": v(0, 60), "speed": 500.0, "hide": True}], fire_with=Path("../Door"), fire_signal=Sn("hop_started"),
              fire_count=2),
        pop("Last", 288, 1, None, fire_with=Path("../Door"), fire_signal=Sn("hop_started"), fire_count=2, chain_delay=0.8, up_time=-1.0),
        trap("StepTeeth", "hidden_spikes", dict({"spikes_pos": v(240, 516), "count": 2, "trigger_rect": r(240, 470, 48, 58), "zone_require": "grounded", "trigger_delay": 0.3,
                                                 "up_time": -1.0, "rides_on": Path("../Step")}, **back())),
    ],
    "def": {"difficulty": 7, "naive_dies": False, "mechanic": "checkpoint", "solution": SOLUTION, "par": 46.0, "deaths": (15, 50),
            "goal": "One long room, there and back. The second time every rule in it is another one.",
            "tags": ["combination", "memory", "bait", "timing", "controls"]},
    "name": "There and Back",
    "map": [
        ("A1", "one room of almost three screens, seen by a camera that goes with him; a flag where he turns round is the only place that is kept", ["@stage.room_width", "Calm", "Turn"], "ADDED"),
        ("A2", "first room: four fields of teeth change places with a clock", ["Clock", "TeethA", "TeethB", "TeethC", "TeethD"], "ADDED"),
        ("A3", "second room: a cannon shoots along the floor; on the way there he meets the bullets and jumps them at a run", ["Cannon", "Gun"], "ADDED"),
        ("A4", "third room: small spikes run at him, the last two faster than the others", ["Marchers", "March1", "March2", "March3"], "ADDED"),
        ("A5", "he is almost at the door when it leaps over his head, back to where he started", ["Door"], "ADDED"),
        ("A6", "the floor of the third room falls away and he has a jet pack until he is across", ["Floor", "JetOn", "JetOff"], "ADDED"),
        ("A7", "two saws cross his way up and down, and the pillar between them drops when he wants to pass under it", ["SawLow", "SawHigh", "Column", "ColumnTeeth"], "ADDED"),
        ("A8", "the cannon has risen: where he had to jump the bullets he now has to stand, and a piece of the floor is gone", ["Base2", "GunBack", "Quiet", "Bridge"], "ADDED"),
        ("A9", "the clock is a quarter faster on the way back", ["Clock"], "ADDED"),
        ("A10", "the harmless step he crossed first of all grows teeth under him", ["StepTeeth"], "ADDED"),
        ("A11", "a door in the second room that is none, in his way both times", ["Door1", "Door1Teeth"], "ADDED"),
        ("A12", "at the last moment the real door leaps over him once more; the step sinks, one tooth comes up where he would run", ["Step", "Last"], "ADDED"),
    ],
    "wrong": [
        ("run on over the step", O_STEP + ["dir r", "wait 200"], []),
        ("stand still in a field", O_STEP + O_CLOCK[:4] + ["to 450", "dir 0", "wait 200"], ["TeethA"]),
        ("run into the bullets", O_STEP + O_CLOCK + jump(1066, "r") + ["dir r", "wait 200"], ["Gun"]),
        ("jump the first spike and run on", O_STEP + O_CLOCK + O_GUN + jump(2570, "r") + ["dir r", "wait 100"], ["March2"]),
        ("take the last spikes for one more", O_STEP + O_CLOCK + O_GUN + jump(2570, "r") + jump(2705, "r") + ["dir r", "wait 100"], ["March3"]),
        ("walk after the door", ["from Turn"] + ["dir l", "wait 200"], ["Floor"]),
        ("fly off at once", ["from Turn"] + ["wait 20"] + B_FLY[1:], ["SawLow"]),
        ("squeeze through under the pillar", ["from Turn"] + B_FLY[:2] + ["fly 2900 570", "fly 2700 560", "wait 60"], ["Column"]),
        ("jump the bullets as before", ["from Turn"] + B_FLY + B_CANNON + ["to 1690", "dir 0", "wait 60"] + jump(1662, "l") + ["wait 20"], ["GunBack"]),
        ("walk where the floor was", ["from Turn"] + B_FLY + B_CANNON + ["dir l", "wait 200"], ["Bridge"]),
        ("take the door of the second room", ["from Turn"] + B_FLY + B_GUN[:B_GUN.index("to 1520")] + ["dir l", "wait 120"], ["Door1"]),
        ("rest on the step", ["from Turn"] + B_FLY + B_GUN + B_CLOCK + B_STEP + ["dir 0", "wait 100"], ["StepTeeth"]),
        ("run back to the door", ["from Turn"] + B_FLY + B_GUN + B_CLOCK + B_STEP + ["to 170", "dir 0", "wait 60", "dir r", "wait 60"], ["Last"]),
    ],
    "why": "Our own stage. Everything he learned on the way there is a habit that kills him on the way back.",
    "decisions": [
        "Owner, 2026-12-22, after the hand play of the one-stage draft: too easy, not surprising enough, more stages and more false traps. Four stages added before this one, this one made harder",
        "A death after the flag starts at the flag; the pause menu's Restart starts from the beginning",
        "The bullets of the way back fly at the height of his head: jumping them on the spot left a window of 4 frames",
    ],
}


# ---- the one stage ----------------------------------------------------------------------------------------------------------------
PARTS = [S1, S2, S3, S4, STAGE5]
ABS = {"block_rect", "trigger_rect", "platform_rect", "tile_rect", "spikes_pos", "door_pos", "feet", "anchors", "triggers", "origins", "center", "patrol_a", "patrol_b",
       "start", "position", "again_rect"}
REL = {"dir", "size", "blast", "move_offset", "to"}


def moved(key, x, dx):
    """A property of a piece with every place in it moved by dx; what is an offset or a size stays."""
    if isinstance(x, list):
        return [moved(key, e, dx) for e in x]
    if isinstance(x, dict):
        return {k: (e + dx if k == "until_x" else moved(k, e, dx)) for k, e in x.items()}
    if isinstance(x, (V2, R2)):
        if key in REL:
            return x
        assert key in ABS, key
        return type(x)((x[0] + dx,) + tuple(x[1:]))
    return x


def named(x, n):
    """Names inside a part are its own: Door of part 2 is Door_2; @F4 is the flag of part 4 seen from another part, Start a part's own flag."""
    x = str(x)
    return x[1:] if x.startswith("@F") else ("F%d" % n if x == "Start" else "%s_%d" % (x, n))


def route(lines, n, dx):
    out = []
    for c in lines:
        op, *a = c.split()
        if op in ("to", "fly", "hover", "aim", "stay"):
            a[0] = "%g" % (float(a[0]) + dx)
        elif op in ("flag", "from"):
            a[0] = named(a[0], n)
        out.append(" ".join([op] + a))
    return out


def join():
    """The five parts behind each other. Between two parts: a wall with a way through at the floor that opens when the door has run away (Gate) and shuts for
    good behind him once he has reached the flag (Shut)."""
    solids, nodes, rows, wrong, solution, x0 = [r(0, 0, 48, 720)], [rule("Base", apply_base=True)], [], [], [], 0.0
    for n, p in enumerate(PARTS, 1):
        width, last = p["props"]["room_width"], n == len(PARTS)
        if n > 1:
            nodes.append(trap("F%d" % n, "checkpoint", {"trigger_rect": r(x0 + 100, 96, 40, 480), "feet": v(x0 + 168, F), "part_left": x0}))
            nodes.append(block("Shut_%d" % n, r(x0 - 48, F, 96, 144), start_hidden=True, fire_with=Path("../F%d" % n), steps=[{"to": v(0, -144), "speed": 1000.0}]))
            solution += ["flag F%d" % n, "dir 0", "wait 8"]
        for s in p["solids"]:
            if s[0] == 0 or (s[0] + s[2] == width and not last):      # the ends of a part: see Gate
                continue
            solids.append(R2((s[0] + x0,) + tuple(s[1:])))
        for kind, name, props in p["nodes"]:
            q = {k: moved(k, x, x0) for k, x in props.items()}
            for k, x in q.items():
                if isinstance(x, Path):
                    q[k] = Path("../" + named(x[3:], n))
            assert not any(isinstance(x, list) and any(isinstance(e, Path) for e in x) for x in q.values()), name
            nodes.append((kind, named(name, n), q))
        if not last:
            solids += [r(x0 + width - 48, 0, 96, 432), r(x0 + width - 48, F, 96, 144)]
            nodes.append(block("Gate_%d" % n, r(x0 + width - 48, 432, 96, 144), steps=[{"to": v(0, 144), "speed": 500.0, "hide": True}],
                               fire_with=Path("../Door_%d" % n), fire_signal=Sn("hop_started"), **p["gate"]))
        for _, text, names, status in p["map"]:
            rows.append(("A%d" % (len(rows) + 1), "part %d: %s" % (n, text), [m if m.startswith("@") else named(m, n) for m in names], status))
        rows.append(("A%d" % (len(rows) + 1), "part %d ends with a door that has run away and a wall that opens; behind it a real flag, and the wall shuts" % n,
                     ["Gate_%d" % n, "F%d" % (n + 1), "Shut_%d" % (n + 1)], "ADDED") if not last else
                    ("A%d" % (len(rows) + 1), "every part starts with the ordinary controls", ["Base"], "ADDED"))
        for label, lines, fired in p["wrong"]:
            start = [] if n == 1 or lines[0].startswith("from ") else ["from Start"]
            wrong.append(("part %d: %s" % (n, label), route(start + lines, n, x0), [named(m, n) for m in fired]))
        solution += route(p["def"]["solution"], n, x0)
        x0 += width
    return {"spawn": S1["spawn"], "kill_y": KILL_Y, "props": dict(ref_props(F), room_width=x0), "solids": solids, "nodes": nodes, "map": rows, "wrong": wrong,
            "name": "The Way Back",
            "def": {"difficulty": 7, "naive_dies": True, "mechanic": "checkpoint", "solution": solution, "par": 130.0, "deaths": (50, 180),
                    "goal": "One long way in five parts. Every part has its own lie, and the last one is the way back.",
                    "tags": ["combination", "memory", "bait", "fake", "timing", "controls"]},
            "why": " ".join(p["why"] for p in PARTS), "views": cards(),
            "decisions": ["Owner, 2026-12-22: the five stages of the second draft are joined to one long stage, with a real flag at every join"] + STAGE5["decisions"]}


# The cards: the room cut into views of one screen (left edge, the two moments of the run, part). See pencil_export.py, "parts".
CARDS = [(0, 93, 251, 1), (1296, 460, 705, 1), (2592, 1101, 1229, 2), (3888, 1446, 1807, 2), (5184, 2048, 2128, 3), (6480, 2341, 2620, 3),
         (7776, 3159, 3253, 4), (9072, 3495, 3978, 4), (10368, 4246, 6351, 5), (11520, 4826, 5491, 5), (12528, 4928, 5216, 5)]


def cards():
    return {"notes": ["The cards draw five stage pips as for every level; the game shows one here (the HUD counts the stages of the level)."],
            "parts": [{"left": x, "name": "part %d (x %d–%d)" % (n, x, x + 1296), "frames": [a, b], "match": "part %d" % n, "why": PARTS[n - 1]["why"]}
                      for x, a, b, n in CARDS]}


S1["gate"], S2["gate"], S3["gate"], S4["gate"] = {"fire_count": 2}, {}, {"fire_count": 2}, {"chain_delay": 1.0}
STAGES = [join()]
