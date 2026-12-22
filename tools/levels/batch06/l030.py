# Level 030 · The Way Back (D7). Phase 4.5 Batch 06 — DRAFT (pre Design Gate): not approved, not in production.
# Our own design (owner, 2026-12-22): the last level of the world is ONE long stage. No layout is taken from a reference level; the pieces are
# those of Level 021–029. He runs through three rooms to a door, the door runs back to where he started, and every room has changed its rule.
# The room is 3456 pt wide (Stage.room_width), the camera goes with him; a checkpoint stands where he turns round.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "The Way Back",
    "reference": "none (our own design)",
    "own_design": True,
    "goal": "The door was never at the end. It is where he started, and nothing on the way back is what it was.",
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
B_GUN = HOP_L + ["to 1850", "dir 0", "wait 30", "jump 2", "grounded"] + jump(1662, "l") + ["to 1306", "dir 0", "wait 4", "jump 2", "grounded", "wait 14"] + jump(1186, "l")
B_CLOCK = ["to 990", "dir 0", "tick +15", "wait 44"] + HOP_L + sum([["to %d" % x, "dir 0", "wait 16"] + HOP_L for x in (846, 702, 558)], [])
B_STEP = jump(320, "l")
SOLUTION = OUTWARD + B_FLY + B_GUN + B_CLOCK + B_STEP + ["clear 200"]

STAGE1 = {
    "spawn": v(168, F), "kill_y": KILL_Y, "props": dict(ref_props(F), room_width=W),
    "solids": [r(0, 0, 48, 720), r(3408, 0, 48, 720), r(48, F, 1512, 144), r(1632, F, 624, 144), r(3120, F, 288, 144),
               r(1104, 528, 48, 48), r(2112, 528, 96, 48), r(2208, 0, 1200, 96)],
    "nodes": [
        rule("Base", apply_base=True),
        trap("Turn", "checkpoint", {"trigger_rect": r(3180, 440, 40, 136), "feet": v(3240, F)}),
        # the first room: a clock
        trap("Clock", "beat", {"first": 1.28, "period": 1.2, "quick_with": Path("../Turn"), "quick_period": 0.9}),
        teeth("TeethA", 384, 0), teeth("TeethB", 528, 1), teeth("TeethC", 672, 0), teeth("TeethD", 816, 1),
        # the second room: a cannon
        block("Cannon", r(2064, 528, 48, 48), solid=False, cannon=-1),
        gun("Gun", 0.2, 1.5, trigger_rect=r(1000, 440, 40, 136), stop_with=Path("../Turn"), cancel_with=Path("../Turn")),
        gun("GunBack", 0.9, 1.4, **back(trigger_rect=r(1960, 400, 60, 176))),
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
        trap("Door", "moving_exit", dict({"anchors": [v(3324, F), v(96, F)], "triggers": [], "hop_time": 1.5, "arc_height": 330.0}, **turn())),
        block("Step", r(240, 528, 48, 48), steps=[{"wait": 0.3, "to": v(-240, 0), "speed": 330.0, "lethal": True, "hide": True}],
              **back(trigger_rect=r(176, 440, 52, 136), zone_dir=-1)),
        trap("StepTeeth", "hidden_spikes", dict({"spikes_pos": v(240, 516), "count": 2, "trigger_rect": r(240, 470, 48, 58), "zone_require": "grounded", "trigger_delay": 0.3,
                                                 "up_time": -1.0, "rides_on": Path("../Step")}, **back())),
    ],
    "def": {"difficulty": 7, "naive_dies": False, "mechanic": "checkpoint", "solution": SOLUTION, "par": 40.0, "deaths": (12, 45),
            "goal": "One long room, there and back. The second time every rule in it is another one.",
            "tags": ["combination", "memory", "bait", "timing", "controls"]},
    "name": "There and Back",
    "map": [
        ("A1", "one room of almost three screens, seen by a camera that goes with him; a flag where he turns round is the only place that is kept", ["@stage.room_width", "Base", "Turn"], "ADDED"),
        ("A2", "first room: four fields of teeth change places with a clock", ["Clock", "TeethA", "TeethB", "TeethC", "TeethD"], "ADDED"),
        ("A3", "second room: a cannon shoots along the floor; on the way there he meets the bullets and jumps them at a run", ["Cannon", "Gun"], "ADDED"),
        ("A4", "third room: small spikes run at him, the last two faster than the others", ["Marchers", "March1", "March2", "March3"], "ADDED"),
        ("A5", "he is almost at the door when it leaps over his head, back to where he started", ["Door"], "ADDED"),
        ("A6", "the floor of the third room falls away and he has a jet pack until he is across", ["Floor", "JetOn", "JetOff"], "ADDED"),
        ("A7", "two saws cross his way up and down, and the pillar between them drops when he wants to pass under it", ["SawLow", "SawHigh", "Column", "ColumnTeeth"], "ADDED"),
        ("A8", "the cannon now shoots at his back: bullets catch up with whoever runs, he has to stand and jump; a piece of the floor is gone", ["GunBack", "Bridge"], "ADDED"),
        ("A9", "the clock is a quarter faster on the way back", ["Clock"], "ADDED"),
        ("A10", "the harmless step he crossed first of all grows teeth under him, then comes after him to the door", ["Step", "StepTeeth"], "ADDED"),
    ],
    "wrong": [
        ("run on over the step", O_STEP + ["dir r", "wait 200"], []),
        ("stand still in a field", O_STEP + O_CLOCK[:4] + ["to 450", "dir 0", "wait 200"], ["TeethA"]),
        ("run into the bullets", O_STEP + O_CLOCK + jump(1066, "r") + ["dir r", "wait 200"], ["Gun"]),
        ("jump the first spike and run on", O_STEP + O_CLOCK + O_GUN + jump(2570, "r") + ["dir r", "wait 100"], ["March2"]),
        ("take the last spikes for one more", O_STEP + O_CLOCK + O_GUN + jump(2570, "r") + jump(2705, "r") + ["dir r", "wait 100"], ["March3"]),
        ("walk after the door", OUTWARD + ["dir l", "wait 200"], ["Floor"]),
        ("fly off at once", OUTWARD + ["wait 20"] + B_FLY[1:], ["SawLow"]),
        ("squeeze through under the pillar", OUTWARD + B_FLY[:2] + ["fly 2900 570", "fly 2700 560", "wait 60"], ["Column"]),
        ("run away from the bullets", OUTWARD + B_FLY + HOP_L + jump(1662, "l") + ["dir l", "wait 300"], ["GunBack"]),
        ("walk where the floor was", OUTWARD + B_FLY + B_GUN[:8] + ["dir l", "wait 200"], ["Bridge"]),
        ("rest on the step", OUTWARD + B_FLY + B_GUN + B_CLOCK + B_STEP + ["dir 0", "wait 100"], ["StepTeeth"]),
        ("stop in front of the door", OUTWARD + B_FLY + B_GUN + B_CLOCK + B_STEP + ["to 200", "dir 0", "wait 100"], ["Step"]),
    ],
    "views": {"notes": ["The cards draw five stage pips as for every level; the game shows one here (the HUD counts the stages of the level)."], "parts": [
        {"left": 0, "name": "first room (x 0–1296)", "frames": [99, 1984], "captions": [
            "1 · Player view at rest (frame 0): a step on the floor and a door that is not in this room",
            "2 · On the way there (1.65 s): the fields of teeth change places with the clock",
            "3 · On the way back (33.1 s): the step has grown teeth and comes after him; the door is at the start"]},
        {"left": 984, "name": "second room (x 984–2280)", "frames": [432, 1500], "captions": [
            "1 · Player view at rest (frame 0): the cannon looks at him from the far end",
            "2 · On the way there (7.2 s): he jumps the bullets at a run",
            "3 · On the way back (25.0 s): the same cannon at his back, and a piece of the floor is gone"]},
        {"left": 2160, "name": "third room (x 2160–3456)", "frames": [781, 1069], "dev_on": 2, "captions": [
            "1 · Player view at rest (frame 0): the door stands at the end of the room",
            "2 · On the way there (13.0 s): small spikes run at him",
            "3 · On the way back (17.8 s): no floor, a jet pack, two saws and the pillar that drops; the door has left"]},
    ]},
    "why": "Our own stage. Everything he learned on the way there is a habit that kills him on the way back.",
    "decisions": [
        "Owner, 2026-12-22: the last level is one long stage, designed by us, with one checkpoint where he turns round",
        "A death after the flag starts at the flag; the pause menu's Restart starts from the beginning",
    ],
}

STAGES = [STAGE1]
