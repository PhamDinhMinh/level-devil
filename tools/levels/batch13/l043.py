# Level 043 · Soft Landing (D7). Batch 13 — built without a stop at the design gate (owner, 2026-12-23; built 2026-12-24), not in production.
# Research: docs/research/batch13_l43_measured.md (authoritative). The level's idea: Nib hardly weighs anything. He sinks slowly and steers in the air through rooms
# taller than the screen; in the fifth he goes up. Owner, 2026-12-24: the reference is too easy, ours is clearly harder. Rooms are mirrored left to right.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Soft Landing",
    "reference": "reference L43",
    "goal": "Falling is easy. It only takes longer than you think.",
    "tags": ["vertical", "timing", "reading"],
    "world": 3,
}

KILL_Y = 760.0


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


def d(**kw):
    return dict({"difficulty": 7, "naive_dies": True, "mechanic": "control_rule"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


def paths(*names):
    return [Path("../" + n) for n in names]


def line(name, x, way=0, band=None, **kw):
    """Fires when Nib passes x (with his feet between the two heights of `band`)."""
    p = {"line": float(x), "dir": way, "support_only": True}
    if band:
        p["band"] = v(*band)
    return trap(name, "lap_line", dict(p, **kw))


def on_floor(name, x, y, zone, **kw):
    """The switch of the game on a floor y, its middle at x; whoever comes into `zone` presses it."""
    return block(name, r(x - 12, y - 12, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=zone, steps=[{"to": v(0, 6), "time": 0.03}], **kw)


def on_wall(name, x, y, zone, **kw):
    """The same on a right-hand wall x, its middle at height y."""
    return block(name, r(x - 12, y - 12, 12, 24), solid=False, nub=True, nub_base=v(1, 0), trigger_rect=zone, steps=[{"to": v(6, 0), "time": 0.03}], **kw)


def teeth(name, x, floor, n, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, floor - 12), "count": n, "up_time": -1.0, "visual_hazard": True}, **kw))


def goes(name, rect, side, speed, **kw):
    """A piece of floor that is taken away from one end: side = +1: its right end goes to the left until nothing is left."""
    x, y, w, h = rect
    step = {"to": v(-side * (w / 2 - 1), 0), "size": v(2, h), "time": w / speed, "hide": True}
    step.update(kw.pop("step", {}))
    return block(name, r(x, y, w, h), carry_x=False, behind_terrain=False, steps=[step], **kw)


def upto(run, cmd, count=1):
    """The way up to and with the count-th `cmd`."""
    at = -1
    for _ in range(count):
        at = run.index(cmd, at + 1)
    return run[:at + 1]


# ---- 043·1 ----
S1_TOP = -1224.0          # the room is 1944 high; y = S1_TOP + depth


def s1_y(depth):
    return S1_TOP + depth


S1_FLOOR = s1_y(744)      # floor 1, the one that wanders
S1_TWO = s1_y(912)        # slab 2
S1_THREE = s1_y(1344)     # slab 3
S1_LEDGE = s1_y(1224)     # the ledge with the switch
S1_LOW = s1_y(1800)       # the small block and the door as it is first seen
S1_HIGH = s1_y(1536)      # where the door goes


def s1_stairs():
    """Both sides of the funnel, one column for each step."""
    out = []
    for i, bottom in enumerate((792, 792, 792, 624, 624, 576)):
        top = 240 + 48 * i
        out += [r(48 + 48 * i, s1_y(top), 48, bottom - top), r(1200 - 48 * i, s1_y(top), 48, bottom - top)]
    return out


def s1_treads():
    """Every step of the stairs: teeth 0.5 s after he has come down on it."""
    out = []
    for i in range(6):
        y = s1_y(240 + 48 * i)
        for side, x in (("L", 48 + 48 * i), ("R", 1200 - 48 * i)):
            out.append(teeth("Tread%s%d" % (side, i + 1), x, y, 2, trigger_rect=r(x, y - 6, 48, 8), zone_require="grounded", trigger_delay=0.5))
    return out


def s1_ceiling(name, x, y, n, **kw):
    """Teeth that come out of an underside y."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, y), "count": n, "ceiling": True, "up_time": -1.0, "visual_hazard": True}, **kw))


def s1_spring(name, x, y, **kw):
    return trap(name, "spring_trap", dict({"pad_pos": v(x, y), "launch": S1_THROW, "scoop": True, "stand_slop": 5.0}, **kw))


S1_THROW = -940.0

S1_A = f("glide 470|down %g|to 396|glide 640" % s1_y(645))
S1_B = f("down %g|glide 1170|down %g" % (s1_y(845), s1_y(1115)))
S1_C = f("glide 660|grounded 300|glide 312")
S1_D = f("down %g|to 1050|glide 846" % s1_y(1560))
S1_E = f("launched|dir r|wait 7|dir 0|wait 40|glide 1222|clear 600")
S1_RUN = S1_A + S1_B + S1_C + S1_D + S1_E

STAGE1 = {
    "spawn": v(648, s1_y(216)), "kill_y": KILL_Y, "props": props(576, room_top=S1_TOP, view_ahead=60.0),
    "solids": [r(0, S1_TOP, 48, 720 - S1_TOP), r(1248, S1_TOP, 48, 720 - S1_TOP), r(48, S1_TOP, 1200, 72), r(624, s1_y(216), 48, 48)] + s1_stairs() + [
        r(192, S1_TWO, 48, 1032), r(240, S1_TWO, 816, 48), r(1056, S1_TWO, 48, 144), r(48, s1_y(1296), 144, 648),
        r(600, S1_LEDGE, 96, 24),
        r(384, S1_THREE, 48, 144), r(432, S1_THREE, 816, 48)],
    "nodes": [
        trap("Light", "control_rule", {"phys_run_speed": 600.0, "phys_gravity": 640.0, "phys_max_fall": 108.0, "phys_jump_velocity": -554.0, "phys_stop_time": 0.33, "show_cue": False}),
        spikes_down("Top", 48, s1_y(72), 50),
    ] + s1_treads() + [
        # the floor that wanders
        block("Left", r(192, S1_FLOOR, 384, 48), crush=True, trigger_rect=r(48, s1_y(500), 1200, 8), steps=[{"to": v(144, 0), "speed": 300.0}, {"hold": 0, "to": v(0, 0), "speed": 300.0}],
              hold_triggers=[r(48, s1_y(500), 352, 240)], hold_in_turn=True),
        teeth("LeftTeeth", 192, S1_FLOOR, 16, up_at_start=True, rides_on=Path("../Left")),
        block("Lid", r(720, S1_FLOOR, 528, 48), crush=True, steps=[{"to": v(-144, 0), "speed": 200.0}], **follow("Left", 1.8, "step_started", 2)),
        teeth("LidTeeth", 720, S1_FLOOR, 22, up_at_start=True, rides_on=Path("../Lid")),
        s1_ceiling("Under", 192, s1_y(792), 16, reveal_on_fire=True, trigger_rect=r(624, s1_y(886), 48, 6), **follow("Lid", 1.07)),
        s1_ceiling("UnderLid", 720, s1_y(792), 22, reveal_on_fire=True, rides_on=Path("../Lid"), **follow("Under")),
        # slab 2
        s1_spring("SpringA", 648, S1_TWO, steps=[{"to": v(432, 0), "time": 0.72}], **follow("Under", 0.6)),
        teeth("TwoTeeth", 240, S1_TWO, 34, **follow("Under", 1.2)), teeth("TwoTeethL", 192, S1_TWO, 2, **follow("Under", 1.2)),
        teeth("Claws", 48, s1_y(1296), 6, up_at_start=True),
        spikes_down("Fringe", 1056, s1_y(1056), 2),
        spikes_down("TwoL", 240, s1_y(960), 8), spikes_down("TwoR", 672, s1_y(960), 10),
        # the ledge, the way down, slab 3
        on_floor("Switch", 648, S1_LEDGE, r(600, S1_LEDGE - 6, 96, 8), zone_require="grounded"),
        teeth("OnlyOnce", 600, S1_LEDGE, 4, **follow("Switch", 0.6)),
        block("Hatch", r(240, S1_THREE, 144, 48), crush=True, steps=[{"to": v(144, 0), "time": 0.25}, {"wait": 2.3, "to": v(0, 0), "time": 0.25}], **follow("Switch")),
        teeth("ThreeTeeth", 432, S1_THREE, 34, trigger_rect=r(240, S1_THREE - 6, 1008, 8), zone_require="grounded", trigger_delay=2.8, **follow("Switch")),
        teeth("ThreeTeethL", 384, S1_THREE, 2, **follow("ThreeTeeth", 2.8)),
        teeth("HatchTeeth", 240, S1_THREE, 6, rides_on=Path("../Hatch"), **follow("ThreeTeeth", 2.8)),
        s1_spring("SpringB", 408, S1_THREE, approach_rect=r(48, s1_y(1130), 852, 200),
                  steps=[{"to": v(792, 0), "time": 3.0}, {"to": v(0, 0), "time": 3.0}, {"to": v(792, 0), "time": 3.0}, {"to": v(0, 0), "time": 3.0}]),
        # the last room
        block("Block", r(816, S1_LOW, 48, 48), trigger_rect=r(816, S1_LOW - 21, 48, 4), steps=[{"wait": 0.12, "to": v(0, 144), "time": 0.35, "hide": True}]),
        s1_spring("SpringC1", 828, S1_LOW, ride=Path("../Block"), steps=[{"wait": 0.12, "hide": True}], **follow("Block")),
        s1_spring("SpringC2", 852, S1_LOW, ride=Path("../Block"), steps=[{"wait": 0.12, "hide": True}], **follow("Block")),
        s1_ceiling("ThreeL", 432, s1_y(1392), 20, **follow("Block")),
        s1_ceiling("ThreeR", 1080, s1_y(1392), 7, **follow("Block")),
        trap("Exit", "moving_exit", {"anchors": [v(1224, S1_LOW), v(1224, S1_HIGH)], "triggers": [r(1040, s1_y(1590), 208, 230)], "hop_times": [0.35], "hop_linear": True}),
        block("Shelf", r(1200, S1_LOW, 48, 48), steps=[{"to": v(48, 0), "time": 0.2, "hide": True}], **follow("Exit")),
        block("Shelf2", r(1248, S1_HIGH, 48, 48), start_hidden=True, steps=[{"to": v(-48, 0), "time": 0.2}], **follow("Exit")),
    ],
    "def": d(mechanic="moving_block", solution=S1_RUN, par=23.0, deaths=(12, 25),
             goal="Every way down is open until you take it.", tags=["bait", "timing", "vertical", "reading"]),
    "name": "The Way Down",
    "map": [
        ("R1", "R43-1-1: a jump is 240 high; from the start block it ends at the top of the room (the reference: out of the picture, dead)", ["Top", "Light"], "RETAINED"),
        ("R2", "R43-1-2: below the neck the floor slides and the gap stands at the other end", ["Left", "LeftTeeth"], "RETAINED"),
        ("R3", "R43-1-3, -4: the floor is whole again above him, and 1.07 s later its underside has teeth", ["Lid", "LidTeeth", "Under", "UnderLid"], "RETAINED"),
        ("R4", "R43-1-5, -7: a spring under the gap throws him into those teeth, and then slides to the end where he goes down", ["SpringA"], "RETAINED"),
        ("R5", "R43-1-6: a second one comes towards him over slab 3; the teeth of slab 2 hang over it", ["SpringB", "TwoL", "TwoR", "Fringe"], "RETAINED"),
        ("R6", "the shaft on the other side is a dead end", ["Claws"], "RETAINED"),
        ("R7", "R43-1-9: the spring on the small block brings teeth out of the underside of slab 3, all but one place", ["Block", "SpringC1", "SpringC2", "ThreeL", "ThreeR"], "RETAINED"),
        ("A1", "A43-1-1: the new gap wanders back as soon as he comes for it (Left, hold 0), and begins to shut for good 1.8 s later, slowly: he has to call it, not too early and not too late", ["@stage.solution"], "ADDED"),
        ("A4", "A43-1-4: whatever he can stand on holds one landing: a step of the stairs has teeth after 0.5 s, slab 2 1.2 s after its ceiling, slab 3 after 2.8 s",
         ["Tread%s%d" % (s, i) for s in "LR" for i in range(1, 7)] + ["TwoTeeth", "TwoTeethL"], "ADDED"),
        ("A2", "A43-1-2: slab 3 has no way down; the switch on the ledge opens one for 2.5 s, the ledge is good for one landing, and then all of slab 3 has teeth", ["Switch", "OnlyOnce", "Hatch", "ThreeTeeth", "ThreeTeethL", "HatchTeeth"], "ADDED"),
        ("A3", "A43-1-3: the door and its shelf leave when he comes, and stand 264 higher: only the spring that killed him in the reference brings him there, and its block holds once", ["Exit", "Shelf", "Shelf2"], "ADDED"),
    ],
    "wrong": [
        ("run right", f("dir r|wait 200"), ["TreadR3"]),
        ("the way of the reference: to the new gap and down", f("glide 470|down %g|glide 264|wait 300" % s1_y(510)), ["Left"]),
        ("call it back too early", f("glide 470|down %g|to 396|glide 640|wait 300" % s1_y(560)), ["Lid"]),
        ("straight on down", S1_A + ["wait 400"], ["SpringA", "Under"]),
        ("rest on the ledge", S1_RUN[:S1_RUN.index("grounded 300") + 1] + ["wait 200"], ["OnlyOnce"]),
        ("straight to the door", S1_RUN[:S1_RUN.index("glide 312") + 2] + f("glide 1222|wait 400"), ["Exit"]),
        ("hold right from the spring", S1_RUN[:S1_RUN.index("launched") + 1] + f("dir r|wait 300"), ["ThreeR"]),
    ],
    "views": {"frames": [262, 925]},
    "why": "The reference lets every opening stand still once it has moved, and its springs only kill. Here an opening has to be called and caught, a ledge holds one landing, and the spring is the way to the door.",
    "decisions": [
        "UNKNOWN: whether the line above the picture or an edge kills in the reference (R43-1-1) -> visible teeth under the ceiling",
        "UNKNOWN: whether the teeth of R43-1-8 move without a throw (one life) -> left out, the teeth of slab 2 stand still",
        "The gap comes back once and only for 1.8 s, then it takes 0.7 s to shut (owner after his hand play, 2026-12-24: shut more slowly; it was 1.3 s and 0.5 s): with a gap that stayed open the feint could be done at any time, and the trap would be one death long",
        "The dead-end shaft is 384 deep instead of 860: the same answer without eight seconds of waiting for it",
        "Springs are the game's own pads, 24 wide; the small block carries two, so that it is hit as easily as the reference's plate of 48",
        "Slab 3 with the hatch shut is no trap to be stuck in: he has 2.8 s to jump back to the ledge (240 high), then the teeth come",
    ],
}


# ---- 043·2 ----
# The reference's room mirrored: four rows of saws, every second one the other way, a door that runs away at the bottom, and a room that is a loop:
# he sinks out of it and comes in at the top again. Ours: every row has a habit, and gives it up when he is in it.
S2_TOP, S2_START = -1120, -980
S2_Y = {1: -760, 2: -510, 3: -190, 4: 80}
S2_DOOR = 560
S2_SMALL, S2_LARGE = 24.0, 48.0
S2_PITCH = 228


def S2_line(name, y, laps=(1, 0), again=False, **kw):
    """Fires when his feet sink past the height y on these laps through the room (0 = on every later one)."""
    p = {"line": float(y), "loop": Path("../Loop"), "from_lap": laps[0], "to_lap": laps[1], "support_only": True}
    if again:
        p["rearm_with"] = Path("../Loop")
    return trap(name, "fall_line", dict(p, **kw))


def S2_row(k, first, speed, rules, **kw):
    """Row k: rules = [(name of the trap that sets it off, what changes), ...]."""
    srcs = []
    for src, _ in rules:
        if src not in srcs:
            srcs.append(src)
    p = {"y": float(S2_Y.get(k, S2_DOOR - 24)), "first": float(first), "pitch": float(S2_PITCH), "count": 6, "left": -36.0, "radius": S2_SMALL, "speed": float(speed),
         "change_with": paths(*srcs), "changes": [dict({"with": srcs.index(src)}, **c) for src, c in rules]}
    return trap("Row%d" % k, "saw_row", dict(p, **kw))


S2_GROW = ("DoorLine", {"radius": S2_LARGE, "time": 0.5, "quiet": True})
# 32.6 s. Every line is "at this height, glide over there": no command has to be right to less than 10 frames either way.
S2_SOLUTION = f("wait 30|glide 116|down -738|glide 236|down -489|glide 363|down -243|glide 543|down -134|glide 1076|down 87|glide 1016",
                "down 130|glide 940|up -1000|down -752|glide 1008|down -715|glide 1090|down -642|glide 753|down -536|glide 693|down -485",
                "glide 753|down -433|glide 880|down -321|glide 956|down -262|glide 1030|down -208|glide 1106|down 9|glide 1030|down 41",
                "glide 956|down 88|glide 896|down 132|glide 820|down 264|glide 588|down 350|glide 528|clear 900")
# Falls that trust the beat: each is right up to the row that breaks it.
S2_W_TURN2 = f("wait 30|glide 1046|down -524|glide 828|wait 200")
S2_W_FILL3 = f("wait 30|glide 558|down -747|glide 693|down -487|glide 836|down 7|wait 200")
S2_W_GO1 = f("wait 30|glide 116|down -738|glide 236|down -489|glide 363|down -243|glide 543|down -134|glide 1076|down 87|glide 1016",
             "down 130|glide 940|up -1000|down -606|wait 200")
S2_W_TURN2B = f("wait 30|glide 116|down -738|glide 236|down -489|glide 363|down -243|glide 543|down -134|glide 1076|down 87|glide 1016",
                "down 130|glide 940|up -1000|down -752|glide 1008|down -715|glide 1083|down -583|glide 948|down -517|glide 888|down -474",
                "glide 828|wait 200")
S2_W_RISE3 = f("wait 30|glide 558|down -747|glide 693|down -487|glide 836|down -391|glide 273|down -166|glide 393|down 86|glide 333",
               "down 128|glide 266|up -1000|down -749|glide 333|down -709|glide 416|down -588|glide 318|down -549|glide 243|down -481",
               "glide 303|down -426|glide 798|wait 200")
S2_W_CHASE4 = f("wait 30|glide 138|down -710|glide 978|down -139|glide 1060|down 107|glide 963|up -1000|down -733|glide 1090|down -631",
                "glide 708|down -463|glide 828|down -344|glide 948|down -256|glide 1068|down 33|glide 956|down 98|glide 880|down 437",
                "wait 200")


STAGE2 = {
    "spawn": v(648, S2_START), "kill_y": KILL_Y, "props": props(S2_DOOR, room_top=float(S2_TOP), view_ahead=60.0),
    "solids": [r(0, S2_TOP, 48, 720 - S2_TOP), r(1248, S2_TOP, 48, 720 - S2_TOP)],
    "nodes": [
        trap("Light", "control_rule", {"phys_run_speed": 450.0, "phys_gravity": 640.0, "phys_max_fall": 107.0, "phys_jump_velocity": -554.0, "phys_stop_time": 0.25, "show_cue": False}),
        trap("Loop", "room_loop", {"bottom": 752.0, "top": float(S2_TOP), "support_only": True}),
        block("Start", r(624, S2_START, 48, 48), behind_terrain=False, steps=[{"to": v(0, 0), "time": 0.02, "hide": True}], **follow("DoorLine")),
        S2_line("Turn2", S2_Y[2] - 70, (1, 1)), S2_line("Fill3", S2_Y[3] - 75, (1, 1)), S2_line("Grow4", S2_Y[4] - 40, (1, 1)),
        S2_line("DoorLine", S2_Y[4] + 170, (1, 1)),
        S2_line("Stop1", S2_Y[1] - 150, (2, 0), True), S2_line("Go1", S2_Y[1], (2, 0), True),
        S2_line("Turn2b", S2_Y[2] + 10, (2, 0), True),
        S2_line("Rise3", S2_Y[2] + 100, (2, 0), True),
        S2_line("Chase4", S2_Y[4] + 170, (2, 0), True),
        S2_line("Turn5", S2_DOOR - 100, (2, 0), True),
        S2_row(1, 60, 150, [S2_GROW, ("Loop", {"quiet": True, "speed": 150.0}), ("Stop1", {"speed": 0.0}), ("Go1", {"speed": 190.0})]),
        S2_row(2, 0, -150, [S2_GROW, ("Turn2", {"turn": True}), ("Loop", {"quiet": True, "speed": -150.0}), ("Turn2b", {"turn": True})]),
        S2_row(3, 100, 150, [S2_GROW, ("Fill3", {"fill": 1, "time": 0.25}), ("Fill3", {"fill": 4, "time": 0.25}), ("Loop", {"quiet": True, "y": float(S2_Y[3])}), ("Rise3", {"y": float(S2_Y[3] - 190), "rate": 200.0}), ("Rise3", {"after": 0.95, "y": float(S2_Y[3] - 60), "rate": 107.0})],
               holes=Raw("Array[int]([1, 4])")),
        S2_row(4, 30, -150, [S2_GROW, ("Grow4", {"radius": S2_LARGE, "time": 0.5}), ("Loop", {"quiet": True, "y": float(S2_Y[4])}), ("Chase4", {"y": 900.0, "rate": 260.0})]),
        S2_row(5, 0, 150, [("Loop", {"quiet": True, "show": True, "x": 760.0, "speed": 150.0}), ("Turn5", {"speed": -220.0})], radius=S2_LARGE, start_hidden=True, carries=Path("../Exit"), door_at=2),
        # into the wall and out of sight; from the second lap on Row5 carries it (the third place is where he meets it, no hop leads there)
        trap("Exit", "moving_exit", dict({"anchors": [v(1104, S2_DOOR), v(-60, S2_DOOR), v(648, S2_DOOR)], "triggers": [], "hop_linear": True, "hop_times": [1164 / 750.0], "pedestal": v(48, 48),
                                          "door_enter_airborne": True}, **follow("DoorLine"))),
    ],
    "def": d(mechanic="saw_blade", solution=S2_SOLUTION, par=42.0, deaths=(12, 25), goal="Four rows, one beat. Learn it, they are counting on that.",
             tags=["saw", "rhythm", "vertical", "timing", "combination"]),
    "name": "The Rhythm Section",
    "map": [
        ("R1", "R43-2-1, -2: rows of saws that slide, every second one the other way; he sinks through them from a small block at the top", ["Row1", "Row2", "Row3", "Row4", "Light", "Start", "@terrain"], "RETAINED"),
        ("R2", "R43-2-3: the door runs off to the other wall as he comes down to it, too fast to be caught", ["DoorLine", "Exit"], "RETAINED"),
        ("R3", "R43-2-4: in that moment all saws grow to twice their size", ["DoorLine", "Row1", "Row2", "Row3"], "RETAINED"),
        ("R4", "R43-2-5: the room is a loop: out at the bottom, in at the top, the same life", ["Loop"], "RETAINED"),
        ("A1", "A43-2-1: the second row turns round half a second before he is in it", ["Turn2", "Row2"], "ADDED"),
        ("A2", "A43-2-2: two wide gaps in the third row, and a saw grows in each of them as he comes near", ["Fill3", "Row3"], "ADDED"),
        ("A3", "A43-2-3: the fourth row does not wait for the door: it grows while he is between its saws", ["Grow4", "Row4"], "ADDED"),
        ("A4", "A43-2-4: second lap: the first row stops for him and goes on, quicker, when he is in it", ["Stop1", "Go1", "Row1"], "ADDED"),
        ("A5", "A43-2-5: second lap: the second row keeps its direction this time until he is half through, and turns then", ["Turn2b", "Row2"], "ADDED"),
        ("A6", "A43-2-6: second lap: the third row comes up to meet him and sinks along with him for a while", ["Rise3", "Row3"], "ADDED"),
        ("A7", "A43-2-7: second lap: the fourth row, already passed, comes down after him and overtakes him", ["Chase4", "Row4"], "ADDED"),
        ("A8", "A43-2-8: the door does not wait at the wall: it is one of a fifth row, saws on both sides, and turns round just before he is down", ["Turn5", "Row5"], "ADDED"),
    ],
    "wrong": [
        ("the reference's way: pick a gap, hang still, trust the row", S2_W_TURN2, ["Turn2"]),
        ("through the wide gap", S2_W_FILL3, ["Fill3"]),
        ("close beside a saw of the fourth row", S2_SOLUTION[:S2_SOLUTION.index("down -134") + 1] + f("glide 360|wait 300"), ["Grow4"]),
        ("under the first row while it stands", S2_W_GO1, ["Go1"]),
        ("along with the second row as before", S2_W_TURN2B, ["Turn2b"]),
        ("wait for the third row where it was", S2_W_RISE3, ["Rise3"]),
        ("through the last row and take a rest", S2_W_CHASE4, ["Chase4"]),
    ],
    "views": {"frames": [1150, 1921]},
    "why": "In the reference the rows never change: who has seen one has seen them all, and the second lap is the first with bigger saws. Ours lets him learn the beat and breaks it once per row, each time in another way.",
    "decisions": [
        "He sinks at the same speed whatever he does, so every height is also a moment: all changes hang on his height (FallLine), none on a clock",
        "The changes are the same in every life and on every later lap. Knowing one is enough to get through; none asks for quick fingers",
        "On the first lap the door runs into the wall and is gone: waiting for it at the other side is no way round the second lap",
        "A door that is missed on the second lap is no death: he falls through and flies a third one, with the same rules",
        "The start block goes with the door: nothing to rest on when he comes in at the top again",
        "Hugging a wall does not help: the saws go in and out behind both walls. No fall without steering gets as far as the second lap (every place, 21 starting times)",
        "Small saws 48 across, large 96, 228 apart: gaps of 180 and 132 (reference 51 and 102, 252 apart: 201 and 150)",
        "UNKNOWN: whether the reference's door could be caught on the first lap by waiting at the far wall -> ours cannot",
        "UNKNOWN: whether Jump does anything in the reference's stage 2 -> ours jumps from the start block like in stage 1; it only costs time",
        "UNKNOWN: whether he can stand on the start block on the reference's second lap -> ours is gone",
    ],
}


# ---- 043·3 ----
S3_TOP = -116.0
S3_LINE = 144.0                               # the height (his feet) that sets the column off
S3_DISCS = [55.0, 109.0, 163.0, 217.0, 271.0]
S3_WALLS = (72.0, 1224.0)                    # where the hunter rests: the disc touches the wall
S3_DOOR = 608.0
S3_LOW = 104.0                               # how far below him the second hunter flies
# The hunter, shot by shot: how long it looks for his height, and how fast it shoots across. From the second shot on there are two.
S3_SHOTS = [(1.0, 370.0), (1.0, 370.0), (1.0, 1000.0), (2.3, 900.0), (1.0, 900.0)]


def s3_disc(i, steps, **kw):
    """One disc of the column: out of the left wall when he has sunk to S3_LINE, back once "Back" has fired."""
    y = S3_DISCS[i]
    p = {"start_hidden": True, "behind_terrain": True, "trigger_rect": r(48, S3_LINE, 1200, 12), "hold_traps": paths("Back", "Wake"),
         "steps": [{"to": v(1184, y), "speed": 370.0}] + steps}
    p.update(kw)
    return saw("Disc%d" % (i + 1), v(24, y), 24, **p)


def s3_hunt(off=0.0, show=True):
    """From the middle to the right wall, then again and again: level with him, and straight across."""
    out = [{"after": 0, "to": v(560, S3_DISCS[3]), "speed": 300.0}, {"after": 1, "to": v(S3_WALLS[1], S3_DISCS[3]), "speed": 420.0}]
    way = -1
    for k, (look, speed) in enumerate(S3_SHOTS):
        two = k > 0
        out.append({"level": look, "level_speed": 360.0, "level_off": off if two else 0.0})
        out.append({"by": v(way * (S3_WALLS[1] - S3_WALLS[0]), 0), "speed": speed})
        way = -way
    if not show:
        for st in out[:4]:
            st["show"] = False
    return out


S3_RUN = f("glide 800|down 144|wait 12|dir r|wait 140|launched|up 8")                          # the column comes: back to the right wall, the spring, over it
S3_DOOR1 = S3_RUN + f("glide 900|down 72|dir l|wait 260|dir 0")                                # low enough for the hole, left wall, into the first door
S3_SOLUTION = S3_DOOR1 + f("wait 180|glide 560|down 320|glide 300|down 472|dir r|clear 400")   # under one, between two, far away from two quick ones, the door

STAGE3 = {
    "spawn": v(1224, 24), "kill_y": KILL_Y, "props": props(S3_DOOR, room_top=S3_TOP, view_ahead=60.0),
    "solids": [r(0, S3_TOP, 48, 720 - S3_TOP), r(1248, S3_TOP, 48, 720 - S3_TOP)],
    "nodes": [
        trap("Light", "control_rule", {"show_cue": False, "phys_run_speed": 300.0, "phys_gravity": 640.0, "phys_max_fall": 40.0, "phys_jump_velocity": -300.0, "phys_stop_time": 0.17}),
    ] + [s3_disc(i, [{"after": 0, "to": v(12, S3_DISCS[i]), "speed": 300.0, "hide": True}]) for i in (0, 1, 2, 4)] + [
        s3_disc(3, s3_hunt()),
        saw("Twin", v(24, S3_DISCS[3]), 24, start_hidden=True, behind_terrain=True, trigger_rect=r(48, S3_LINE, 1200, 12), hold_traps=paths("Back", "Wake"),
            steps=[{"to": v(1184, S3_DISCS[3]), "speed": 370.0, "show": False}] + s3_hunt(S3_LOW, show=False)),
        block("Ledge", r(1248, 293, 48, 48), steps=[{"to": v(-48, 0), "time": 0.13}], switch_with=Path("../PadDown"), switch_signal=Sn("triggered"), switch_steps=[{"to": v(0, 0), "time": 0.13}], **follow("Disc1", 2.83)),
        line("PadUp", -900, **follow("Disc1", 2.96)),
        line("PadDown", -900, **follow("Spring", 1.3)),
        block("Start", r(1200, 24, 48, 48), steps=[{"to": v(48, 0), "time": 0.15}], **follow("Disc1", 0.3)),
        trap("Spring", "launch_pad", {"pads": [v(1224, 284)], "launch": 610.0, "rise_with": Path("../PadUp"), "sink_with": Path("../PadDown"), "jump_cancels": False}),
        line("Back", 830, way=-1, armed_by=Path("../Spring"), **follow("Spring", 4.0)),
        trap("Wake", "control_rule", dict({"apply_base": False, "show_cue": False, "trigger_rect": r(48, 336, 1200, 12)}, **follow("Exit"))),
        block("Step1", r(48, 314, 48, 48), steps=[{"to": v(-48, 0), "time": 0.15}], **follow("Exit")),
        block("Step2", r(1248, S3_DOOR, 48, 48), steps=[{"to": v(-48, 0), "time": 0.15}], **follow("Exit", 0.25)),
        ("trap", "Exit", {"script": "moving_exit", "anchors": [v(72, 314), v(1224, S3_DOOR)], "triggers": [r(48, 258, 48, 46)], "door_enter_airborne": True,
                          "hop_vanish": Raw("Array[Vector3]([Vector3(0.1, 0.3, 0.2)])"), "hop_throw": [535.0]}),
    ],
    "def": d(mechanic="saw_blade", solution=S3_SOLUTION, par=38.0, deaths=(12, 30),
             goal="It only wants to be where he is. So does the door, until he gets there.", tags=["saw", "chase", "vertical", "timing", "reading"]),
    "name": "The Hunter",
    "map": [
        ("R1", "R43-3-0: he hardly weighs anything: he sinks slowly and steers in the air; the ledge he starts from is gone once the column comes", ["Light", "Start", "@terrain"], "RETAINED"),
        ("R2", "R43-3-1, -2: at a certain height a column of discs comes out of the far wall, quicker than he is, and stops just in front of the near wall", ["Disc1", "Disc2", "Disc3", "Disc4", "Disc5"], "RETAINED"),
        ("R3", "R43-3-3, -4, -5: a ledge with a spring comes out of the wall under him, throws him over the column and goes back", ["Ledge", "PadUp", "Spring", "PadDown"], "RETAINED"),
        ("R4", "R43-3-6: the column follows him at his own speed as soon as he goes for the door, or after four seconds", ["Back"], "RETAINED"),
        ("A1", "A43-3-1: another disc stays behind than the reference's: the hole is one lower, and he has to sink in front of the line until he is as low as it. Straight back is too high, waiting for the column too low",
         ["Back", "Disc4"], "ADDED"),
        ("A2", "A43-3-2: the first door throws him out and goes: it stands again low at the other side, its block with it", ["Exit", "Step1", "Step2"], "ADDED"),
        ("A3", "A43-3-3: the disc that stayed behind becomes a hunter: at a wall it looks for his height, then it shoots straight across. In the time it takes he sinks out of its way, if he is far enough from it", ["Wake", "Disc4"], "ADDED"),
        ("A4", "A43-3-4: from its second shot on there are two, one below the other: near them he is still too high, far from them already too low. The third shot is nearly three times as quick: now only far away is right", ["Twin"], "ADDED"),
    ],
    "wrong": [
        ("straight back over the column, as in the reference", S3_RUN + ["dir l", "wait 400"], ["Spring", "Back"]),
        ("stay in the middle when the column comes", ["glide 800", "down 144", "wait 300"], ["Disc4"]),
        ("wait until the column moves by itself", S3_RUN + ["glide 900", "wait 170", "dir l", "wait 400"], ["Back"]),
        ("off to the new door at once", S3_DOOR1 + ["wait 20", "dir r", "wait 400"], ["Exit", "Wake"]),
        ("hug the left wall", S3_DOOR1 + ["wait 500"], ["Exit", "Wake"]),
        ("wait for the two at the far wall", S3_DOOR1 + ["wait 170", "dir r", "wait 500"], ["Twin"]),
        ("rest in the middle, where two shots went past", S3_DOOR1 + ["wait 180", "glide 560", "wait 500"], ["Twin"]),
    ],
    "views": {"frames": [765, 1335]},
    "why": "In the reference the column is over in one go and its owner needed three lives. Ours lets the disc that stays behind go on: every shot asks for another distance, so no place in the room is good twice.",
    "decisions": [
        "Mirrored: he starts high at the right, the column comes out of the left wall, the first door stands low at the left and the second lower still at the right",
        "He sinks at 40 (reference 36.2), steers at 300 (as the reference), the column comes at 370 and goes back at 300 (as the reference)",
        "UNKNOWN: what sends the column back, his place or the time after the bounce → both: past x 830, or 4 s after the spring",
        "UNKNOWN: what takes the ledge with the spring back → 1.3 s after the bounce, so nobody can bounce there for ever",
        "UNKNOWN: whether the disc that stays behind kills → yes, all of them do",
        "The hunter also wakes when he has sunk past the first door: who missed it does not have to sink for ten seconds alone",
        "The hunter is never hidden once it is out: it stands at the wall for a second, level with him, before every shot",
        "No spikes and no floor: whoever sinks past the last door falls out of the room",
    ],
}


# ---- 043·4 ----
# Rows of 48 from the top down: (first open cell, first closed cell); the room is written down here once, the ground and the teeth follow from it.
S4_CELL = 48
S4_SLAB = 240                                    # the floor he lands on
S4_DOORS = 576                                   # the row of doors


def S4_corridor():
    rows = [(1, 26)] * 4
    rows += [(1 + k, 26 - k) for k in range(1, 9)] + [(10, 17)]                      # the funnel
    rows += [(10 - k, 17 - k) for k in range(1, 10)] + [(1, 8)] * 3                  # 1: to the left, 7 cells wide
    rows += [(1 + k, 8 + k) for k in range(1, 11)] + [(11 + k, 18) for k in range(1, 3)]      # 2: to the right; the hanging side stands still for two rows
    rows += [(13 + k, 18 + k) for k in range(1, 9)] + [(21, 26)] * 3                 # and goes on, 5 cells wide
    rows += [(21 - k, 26 - k) for k in range(1, 18)]                                 # 3: to the left, 5 cells wide
    rows += [(3, 8), (2, 8), (1, 8)]
    S4_AT["fork"] = len(rows)
    rows += [(1, 8)] * 6                                                             # the island stands in here
    rows += [(1 + k // 2, 6 + k // 2) for k in range(2, 20)]                         # 4: to the right, half as steep, 5 cells wide until the squeeze
    S4_AT["shaft"] = len(rows)
    rows += [(10, 17)] * 8
    return rows


S4_AT = {}
S4_ROWS = S4_corridor()
S4_TOP = S4_SLAB - S4_CELL * len(S4_ROWS)


def S4_y(row):
    return S4_TOP + S4_CELL * row


def S4_ground():
    """The two sides of the corridor, each a stack of blocks (rows of the same width are one block)."""
    out = []
    n = len(S4_ROWS)
    for side in (0, 1):
        k = 0
        while k < n:
            j = k
            while j < n and S4_ROWS[j][side] == S4_ROWS[k][side]:
                j += 1
            c = S4_ROWS[k][side]
            y, h = S4_y(k), S4_CELL * (j - k)
            out.append(r(0, y, 48 * c, h) if side == 0 else r(48 * c, y, 1296 - 48 * c, h))
            k = j
    return out


def S4_teeth(first, last):
    """Two teeth on every step that looks up."""
    out = []
    for k in range(first, last):
        (a, b), (c, e) = S4_ROWS[k - 1], S4_ROWS[k]
        if c > a:
            out.append(spikes_up("StepL%02d" % k, 48 * a, S4_y(k), 2 * (c - a)))
        if e < b:
            out.append(spikes_up("StepR%02d" % k, 48 * e, S4_y(k), 2 * (b - e)))
    return out


def S4_rise(name, x, floor, n, **kw):
    """Teeth of the same size as those on the steps (15) that move or come up."""
    return teeth(name, x, floor, n, spikes_pos=v(x, floor - 15), tall=True, **kw)


def S4_wall(name, face, y, n, way, **kw):
    """n teeth on an upright face: way +1 = they point to the right."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(face if way > 0 else face - 12, y), "count": n, "wall_dir": way, "up_time": -1.0}, **kw))


def S4_span(row, h=24):
    """A zone across the whole corridor at this row."""
    a, b = S4_ROWS[row]
    return r(48 * a, S4_y(row), 48 * (b - a), h)


# The row of doors: seven places. The real door is the one that stands there alone. Every swap: (place, place, which of the two goes over the others)
S4_SWAPS = [(0, 3), (1, 5), (3, 6), (2, 4), (6, 1)]
S4_LAST = (1, 2)
S4_SWAP, S4_PAUSE = 0.4, 0.12
S4_ALONE = 0.8                                   # so long after his landing the right door still stands alone
S4_WATCH = 4.3                                   # so long the floor above bears him: until the last swap is over


def S4_door(at):
    return v(504 + 48 * at, S4_DOORS)


def S4_doorway(start, name, real=False):
    """One door through all the swaps. Hop 0 = it grows (the real one waits as long), hops 1 … = the swaps, then the last step."""
    at, anchors, arcs, times, after = start, [], [], [], []
    anchors = [S4_door(at)] if real else [v(-300, S4_DOORS)]
    anchors.append(S4_door(at))
    arcs.append(0.0), times.append(0.27), after.append(0.45)
    for i, (a, b) in enumerate(S4_SWAPS):
        to = b if at == a else a if at == b else at
        arcs.append(110.0 if to > at else 0.0)
        at = to
        anchors.append(S4_door(at)), times.append(S4_SWAP)
        after.append(S4_PAUSE if i < len(S4_SWAPS) - 1 else -1.0)
    a, b = S4_LAST
    end = b if at == a else a if at == b else at
    p = {"anchors": anchors, "hop_arcs": arcs, "hop_times": times, "hop_after": after, "triggers": [], "door_enter_airborne": True}
    if end != at:
        anchors.append(S4_door(end)), arcs.append(0.0), times.append(0.14)
        p["triggers"] = [r(8, 680, 24, 24)] * (len(S4_SWAPS) + 1) + [r(480, 384, 336, 24)]
    if not real:
        p.update(runs_away=True, hop_vanish=Raw("Array[Vector3]([Vector3(0.01, 0, 0.26)])"))
        anchors.append(anchors[-1])
    p.update(follow("SlabL", S4_ALONE))
    return trap(name, "moving_exit", p)


def S4_squeeze():
    """The hanging side of the fourth leg comes one cell nearer, a step at a time, with teeth on its face."""
    out = []
    for i, k in enumerate(range(S4_F + 10, S4_F + 24, 2)):
        x = 48 * S4_ROWS[k][1]
        fire = {"trigger_rect": S4_span(S4_F + 6)} if i == 0 else follow("Squeeze1", 0.05 * i)
        out.append(block("Squeeze%d" % (i + 1), r(x, S4_y(k), 48, 96), steps=[{"to": v(-48, 0), "time": 0.2}], **fire))
        out.append(S4_wall("SqueezeTeeth%d" % (i + 1), x, S4_y(k), 4, -1, up_at_start=True, rides_on=Path("../Squeeze%d" % (i + 1))))
    return out


S4_F = S4_AT["fork"]
S4_LONE = S4_doorway(0, "Exit", real=True)
S4_FAKES = ["Door%d" % i for i in range(1, 7)]
S4_STEPS = [n[1] for n in S4_teeth(4, S4_AT["shaft"])]
S4_BITES = ["Bite%d" % i for i in range(1, 9)]
S4_SQUEEZES = [n[1] for n in S4_squeeze()]
S4_TO_SLAB = f("to 617|dir 0|down -4000|dir l|down -3450|dir r|down -2420|dir l|down -1110|dir r|wait 12", *["dir 0|wait 20|dir r|wait 6"] * 7, "dir 0|grounded 300")
S4_SOLUTION = S4_TO_SLAB + f("down 372|dir l|clear 300")

STAGE4 = {
    "spawn": v(648, S4_y(3)), "kill_y": KILL_Y, "props": props(S4_DOORS, room_top=S4_TOP, view_ahead=120.0, edge_footing=7.0),
    "solids": S4_ground() + [r(624, S4_y(3), 48, 48), r(144, S4_y(S4_F), 48, 192),
                             r(0, S4_SLAB, 480, 720 - S4_SLAB), r(816, S4_SLAB, 480, 720 - S4_SLAB)],
    "nodes": [trap("Light", "control_rule", {"phys_run_speed": 450.0, "phys_max_fall": 429.0, "phys_stop_time": 0.25, "show_cue": False})] + S4_teeth(4, S4_AT["shaft"]) + [
        S4_wall("Bite1", 48 * S4_ROWS[35][1], S4_y(35), 2, -1, trigger_rect=S4_span(29)),
    ] + [S4_wall("Bite%d" % (k - 34), 48 * S4_ROWS[k][1], S4_y(k), 2, -1, **follow("Bite1")) for k in range(36, 43)] + [
        spikes_up("Island", 144, S4_y(S4_F), 2),
        S4_rise("PocketTeeth", 48, S4_y(S4_F + 2), 4, up_at_start=True, rides_on=Path("../Pocket")),
        block("Pocket", r(48, S4_y(S4_F + 2), 96, 48), trigger_rect=S4_span(S4_F - 7), steps=[{"to": v(-96, 0), "time": 0.3}]),
        block("Lid", r(384, S4_y(S4_F + 1), 192, 48), steps=[{"to": v(-192, 0), "time": 0.3}], **follow("Pocket")),
        S4_rise("LidTeeth", 384, S4_y(S4_F + 1), 8, up_at_start=True, rides_on=Path("../Lid")),
    ] + S4_squeeze() + [
        block("SlabL", r(480, S4_SLAB, 168, 48), carry_x=False, trigger_rect=r(480, S4_SLAB - 40, 336, 40), zone_require="grounded", steps=[{"to": v(-168, 0), "time": 0.25, "wait": S4_WATCH}]),
        block("SlabR", r(648, S4_SLAB, 168, 48), carry_x=False, steps=[{"to": v(168, 0), "time": 0.25, "wait": S4_WATCH}], **follow("SlabL")),
        S4_rise("Welcome", 480, S4_SLAB, 7, trigger_rect=S4_span(S4_AT["shaft"]), rides_on=Path("../SlabL")),
        block("Ground", r(480, S4_DOORS, 336, 48), solid=False),
        S4_LONE,
    ] + [S4_doorway(i, "Door%d" % i) for i in range(1, 7)],
    "def": d(solution=S4_SOLUTION, par=22.0, deaths=(15, 30), goal="Seven doors, and he has been shown the right one. Once.",
             tags=["controls", "reading", "bait", "timing", "vertical"]),
    "name": "The Zigzag",
    "map": [
        ("R1", "R43-4-1 and the measured fall: he falls at 429, steers at 450 and glides on for a quarter of a second; the corridor falls as fast as he does", ["Light", "@terrain", "@spawn"], "RETAINED"),
        ("R2", "R43-4-2: every step that looks up carries teeth", S4_STEPS, "RETAINED"),
        ("R3", "R43-4-3: the island at the end of the third leg, a shaft on one side of it, a pocket with a toothed floor on the other", ["Island", "Pocket", "PocketTeeth"], "RETAINED"),
        ("R4", "R43-4-4, -5, -7: one door stands there from the beginning, six more grow beside it; one is real, and it takes him in the air", ["Exit"] + S4_FAKES, "RETAINED"),
        ("R5", "R43-4-6: the others are air, and so is the ground under the row", ["Ground"], "RETAINED"),
        ("A1", "A43-4-1: the bare side of the corridor, the one to lean on, grows teeth on eight steps of the second leg", S4_BITES, "ADDED"),
        ("A2", "A43-4-2: at the island the two ways change parts in front of him: a toothed lid shuts the shaft, the floor of the pocket slides away", ["Lid", "LidTeeth"], "ADDED"),
        ("A3", "A43-4-3: the fourth leg falls twice as steep as the others, and while he is in it, it comes one cell nearer with teeth: neither side is left to lean on", S4_SQUEEZES, "ADDED"),
        ("A4", "A43-4-4: a floor at last, and the half he comes down on grows teeth", ["Welcome"], "ADDED"),
        ("A5", "A43-4-5: the seven doors change places five times under his feet; then the floor opens and he has to know where the first one is", ["SlabL", "SlabR"], "ADDED"),
        ("A6", "A43-4-6: when he is nearly there the right door changes places once more, with its neighbour", ["Exit", "Door6"], "ADDED"),
    ],
    "wrong": [
        ("the first direction, held", ["dir l", "clear 900"], []),
        ("lean on the bare side", S4_SOLUTION[:4] + ["down -3500", "dir r", "clear 900"], ["Bite1"]),
        ("the shaft beside the island, the way of the reference", S4_SOLUTION[:8] + ["down -1700", "glide 300", "clear 900"], ["Lid"]),
        ("hold on through the fourth leg", S4_SOLUTION[:10] + ["clear 900"], ["Squeeze1"]),
        ("straight down onto the floor", S4_TO_SLAB[:-4] + ["down -200", "glide 560", "clear 900"], ["Welcome"]),
        ("the last door, the real one in the reference", S4_TO_SLAB + ["dir r", "clear 900"], ["SlabL"]),
        ("the place where the first door stood", S4_TO_SLAB + ["down 250", "glide 504", "clear 900"], ["SlabL"]),
        ("the right door, as it was before its last step", S4_TO_SLAB + ["down 250", "glide 550", "clear 900"], ["Exit"]),
    ],
    "views": {"frames": [425, 733]},
    "why": "In the reference one held button per leg is enough: the bare side of the corridor carries him. Ours takes that side away, first with teeth, then by coming nearer, and asks for the way in the middle. "
           "The row of doors is a guess in the reference; here it is a question he can answer, because he sees the right door before the others are there and can follow it.",
    "decisions": [
        "Mirrored left to right, own distances: legs 7, 5, 5 and 5 (4) cells wide; no leg of the reference is half as steep, ours is",
        "UNKNOWN: whether doors 2 to 5 and 7 are air as well: yes, all but one",
        "UNKNOWN: whether anything tells the real door: in ours it is the one that stands there alone; the order of the swaps is the same in every life",
        "UNKNOWN: what kills him under the row: the open bottom",
        "UNKNOWN: whether the hanging side kills: bare it does not, only its teeth do",
        "The floor above the doors holds him for 4.3 s: the right door stands alone for the first 0.8 (and 0.3 while he comes down), then come the others and the swaps, so nobody drops into the row while it still moves, and nobody can wait on it",
        "The picture shows 120 more of what comes than of what is behind him (view_ahead), about 460 below his feet: 1.1 s, as in the reference",
    ],
}


# ---- 043·5 The Way Down Is Up -----------------------------------------------------------------------------------------------------------
# y grows downwards; "under" = the underside of a slab, "top" = its upper face. He starts at the bottom, rises to the door, comes back and has to turn once more.
S5_TOP = -2592.0
S5_FLOOR, S5_BLOCK = 648.0, 504.0
S5_COMB, S5_TIPS = 96.0, 336.0             # comb: top of its roof (48 thick), lower ends of its teeth
S5_SHELF = -288.0                          # tops of the slabs, 48 thick
S5_D, S5_DH = -912.0, 288.0                # the thick block
S5_E = -1296.0
S5_SAWS = -1512.0
S5_F = -1776.0
S5_DISC = -2040.0
S5_DISC2 = -72.0
S5_TURN = -2112.0                          # his feet, when gravity turns over under the door
S5_DOOR = -2352.0                          # the underside the door hangs from
S5_V = 300.0


def s5_rise(feet, x=48, w=1200):
    """A zone that a rising Nib enters when his feet are at this height (his head is 36 higher)."""
    return r(x, feet - 60, w, 24)


def s5_sink(feet, x=48, w=1200):
    return r(x, feet, w, 24)


def s5_place(name, zone, **kw):
    """A height that starts something and does nothing by itself."""
    return trap(name, "control_rule", dict({"apply_base": False, "show_cue": False, "trigger_rect": zone, "support_only": True}, **kw))


def s5_slab(name, x0, x1, y, up=None, back=None, h=48, **kw):
    """A slab that goes to one side when its `up` zone is touched and to another when the place `back` = (name, shift, speed) is passed on the way down."""
    p = {"crush": True}
    if up:
        zone, shift, speed = up
        p.update({"trigger_rect": zone, "steps": [{"to": v(shift, 0), "speed": speed}]})
    if back:
        src, shift, speed = back
        p.update({"switch_with": Path("../" + src), "switch_signal": Sn("triggered"), "switch_steps": [{"to": v(shift, 0), "speed": speed}]})
    p.update(kw)
    return block(name, r(x0, y, x1 - x0, h), **p)


def s5_thorns(name, x0, x1, top, on=None, **kw):
    """Teeth on the upper face of a slab: there from the start, harmless to him who comes from below."""
    n = int((x1 - x0) // 24)
    p = {"up_at_start": True}
    if on:
        p["rides_on"] = Path("../" + on)
    return teeth(name, x0 + (x1 - x0 - 24 * n) / 2, top, n, **dict(p, **kw))


def s5_barbs(name, face, y, n, way, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(face if way > 0 else face - 12, y), "count": n, "wall_dir": way, "up_time": -1.0, "pop_time": 0.07, "visual_hazard": True}, **kw))


S5_ZE, S5_ZF, S5_ZS, S5_ZD = s5_rise(S5_E + 48 + 290), s5_rise(S5_F + 48 + 330), s5_rise(S5_SHELF + 48 + 190), s5_rise(S5_D + S5_DH + 160)

S5_UP = f("glide 1194|up 70|glide 1062|up -290|glide 588|up -915|glide 120|up -1300|glide 270|up -1530|glide 432|up -1790")       # comb, shelves, block, long slab, saws, swap
S5_BACK = S5_UP + f("glide 900|down -1700|glide 1100|down -1215|glide 624")                                                        # gravity turns; swap, saws, long slab, block
S5_LOW = S5_BACK + f("down -300|glide 700|down -10|glide 680|down 400|glide 1032|up 200")                                          # shelves, disc, comb, up into the pocket: the switch
S5_RUN = S5_LOW + f("wait 30|glide 760|down 565|glide 648|clear 200")

STAGE5 = {
    "spawn": v(648, S5_BLOCK), "kill_y": KILL_Y, "props": props(S5_FLOOR, room_top=S5_TOP, view_ahead=60.0, view_drive=-245.0),
    "solids": [r(0, S5_TOP, 48, 720 - S5_TOP), r(1248, S5_TOP, 48, 720 - S5_TOP), r(48, S5_TOP, 1200, 48), r(48, S5_FLOOR, 1200, 72), r(624, S5_BLOCK, 48, 48),
               r(144, S5_COMB, 432, 48), r(720, S5_COMB, 432, 48)] + [r(x, S5_COMB + 48, 48, S5_TIPS - S5_COMB - 48) for x in (144, 336, 528, 720, 912, 1104)] + [
               r(48, S5_F, 288, 48), r(624, S5_TOP + 48, 48, S5_DOOR - S5_TOP - 48)],
    "nodes": [
        trap("Light", "control_rule", {"phys_run_speed": 520.0, "phys_gravity": 270.0, "phys_max_fall": 255.0, "phys_stop_time": 0.29, "phys_rise": 270.0, "phys_rise_max": 255.0,
                                       "show_cue": False}),
        trap("Start", "first_input", {"support_only": True}),
        # the comb: the middle shuts, the walls bite; on the way back the sides are shut
        block("LidL", r(528, S5_COMB, 48, 48), crush=True, trigger_rect=r(588, 190, 120, 60), cancel_with=Path("../Over"), steps=[{"to": v(36, 0), "size": v(120, 48), "time": 0.17}]),
        block("LidR", r(720, S5_COMB, 48, 48), crush=True, steps=[{"to": v(-36, 0), "size": v(120, 48), "time": 0.17}], **follow("LidL")),
        s5_barbs("BarbsL", 48, S5_COMB, 10, 1, trigger_rect=s5_rise(400, 48, 96)),
        s5_barbs("BarbsR", 1248, S5_COMB, 10, -1, trigger_rect=s5_rise(400, 1152, 96)),
        s5_thorns("CombTopL", 144, 576, S5_COMB), s5_thorns("CombTopR", 720, 1152, S5_COMB),
        block("SideL", r(-48, S5_COMB, 96, 48), crush=True, steps=[{"to": v(96, 0), "speed": S5_V}], **follow("Over")),
        block("SideR", r(1248, S5_COMB, 96, 48), crush=True, steps=[{"to": v(-96, 0), "speed": S5_V}], **follow("Over")),
        s5_thorns("SideTopL", -48, 48, S5_COMB, "SideL"), s5_thorns("SideTopR", 1248, 1344, S5_COMB, "SideR"),
        # the shelves
        s5_slab("ShelfL", 48, 432, S5_SHELF, (S5_ZS, 216, 600.0), ("ShelvesBack", 0, 600.0)),
        s5_slab("ShelfR", 864, 1248, S5_SHELF, (S5_ZS, -216, 600.0), ("ShelvesBack", 0, 600.0)),
        s5_thorns("ShelfTopL", 48, 432, S5_SHELF, "ShelfL"), s5_thorns("ShelfTopR", 864, 1248, S5_SHELF, "ShelfR"),
        s5_place("ShelvesBack", s5_sink(S5_SHELF - 190), armed_by=Path("../Over")),
        saw("Disc2", v(648, S5_DISC2), 4, start_hidden=True, steps=[{"radius": 36.0, "radius_time": 0.3}], **follow("ShelvesBack", 0.45)),
        # the thick block, its hole steps aside
        s5_slab("ThickL", -360, 600, S5_D, (S5_ZD, -72, 310.0), ("ThickBack", 0, 310.0), h=S5_DH),
        s5_slab("ThickR", 720, 1680, S5_D, (S5_ZD, -72, 310.0), ("ThickBack", 0, 310.0), h=S5_DH),
        s5_thorns("ThickTopL", 0, 600, S5_D, "ThickL"), s5_thorns("ThickTopR", 720, 1320, S5_D, "ThickR"),
        s5_place("ThickBack", s5_sink(S5_D - 150), armed_by=Path("../Over")),
        # the slab that grows after him, and comes back open at the other end
        s5_slab("Long", 536, 1592, S5_E, (S5_ZE, -344, 330.0), ("LongBack", -536, 330.0)),
        s5_thorns("LongTop", 536, 1592, S5_E, "Long"),
        s5_place("LongBack", s5_sink(S5_E - 360), armed_by=Path("../Over")),
        s5_barbs("BarbsE", 1248, S5_E - 72, 8, -1, **follow("LongBack", 0.7)),
    ] + [saw("Belt%d" % (k + 1), v(150 + 254.4 * k, S5_SAWS), 26, steps=[{"roll": 1, "speed": 120.0, "fall": False, "wrap_x": [12.0, 1284.0]}], **follow("Start")) for k in range(5)] + [
        # the slab whose hole changes ends
        s5_slab("Swap", 96, 816, S5_F, (S5_ZF, 432, 330.0), ("SwapBack", 0, 480.0)),
        s5_thorns("SwapTop", 96, 816, S5_F, "Swap"), s5_thorns("SwapEnd", 48, 336, S5_F),
        s5_place("SwapBack", s5_sink(S5_F - 280), armed_by=Path("../Over")),
        # the top
        saw("Disc", v(648, S5_DISC), 4, start_hidden=True, trigger_rect=s5_rise(S5_DISC + 200), steps=[{"radius": 36.0, "radius_time": 0.3}]),
        trap("Over", "control_rule", {"apply_base": False, "show_cue": False, "trigger_rect": s5_rise(S5_TURN), "fire_rise": 0, "fire_shake": 3.0}),
        trap("Exit", "moving_exit", dict({"anchors": [v(648, S5_DOOR), v(648, S5_FLOOR)], "triggers": [], "hop_linear": True, "hop_times": [1.6], "hop_flip": [True], "turned": True,
                                          "door_enter_airborne": True}, **follow("Over"))),
        # the last change of mind
        trap("Again", "control_rule", {"apply_base": False, "show_cue": False, "trigger_rect": s5_sink(360), "armed_by": Path("../Over"), "fire_rise": 1, "phys_rise": 270.0, "phys_rise_max": 255.0,
                                       "rise_holds": False, "fire_shake": 3.0}),
        block("ShutL", r(528, S5_COMB, 48, 48), crush=True, steps=[{"to": v(36, 0), "size": v(120, 48), "time": 0.17}], **follow("Again", 0.3)),
        block("ShutR", r(720, S5_COMB, 48, 48), crush=True, steps=[{"to": v(-36, 0), "size": v(120, 48), "time": 0.17}], **follow("Again", 0.3)),
        block("Switch", r(1020, S5_COMB + 36, 24, 12), solid=False, nub=True, nub_base=v(0, -1), steps=[{"to": v(0, 12), "time": 0.12}, {"hold": 0, "to": v(0, 6), "time": 0.03}], hold_triggers=[r(1008, 140, 48, 26)], hold_in_turn=True, **follow("Again")),
        trap("Down", "control_rule", dict({"apply_base": False, "show_cue": False, "fire_rise": 0, "fire_shake": 3.0}, **follow("Switch", 0.0, "step_started", 2))),
        teeth("FloorL", 48, S5_FLOOR, 23, **follow("Down")), teeth("FloorR", 696, S5_FLOOR, 23, **follow("Down")),
        s5_barbs("BlockL", 624, S5_BLOCK, 2, -1, **follow("Down")), s5_barbs("BlockR", 672, S5_BLOCK, 2, 1, **follow("Down")),
    ],
    "def": d(solution=S5_RUN, par=36.0, deaths=(20, 45), goal="The way out is up. Then the way out changes its mind.", tags=["vertical", "timing", "reading", "backtrack", "combination"]),
    "name": "Second Thoughts",
    "views": {"frames": [636, 1527]},
    "map": [
        ("R1", "R43-5-1: one button, or the edge of his block, and he rises, by himself and all the way", ["Light", "Start", "@spawn"], "RETAINED"),
        ("R2", "R43-5-2: the picture goes on without him: whoever hangs under something for most of a second is left below it and dead", ["@stage.view_drive"], "RETAINED"),
        ("R3", "R43-5-3: the straight way through the comb shuts when he is in it", ["LidL", "LidR"], "RETAINED"),
        ("R4", "R43-5-4: the shelves leave the middle open until he is near, then they change places: the sides are open", ["ShelfL", "ShelfR"], "RETAINED"),
        ("R5", "R43-5-6: the hole of the thick block steps aside, 72 pt (48 in the reference)", ["ThickL", "ThickR"], "RETAINED"),
        ("R6", "R43-5-7: the long slab grows after him and leaves only the far end open", ["Long"], "RETAINED"),
        ("R7", "R43-5-8: the next slab shuts one end and opens a hole at the other", ["Swap"], "RETAINED"),
        ("R8", "R43-5-9: a disc grows in front of the door that hangs at the top", ["Disc"], "RETAINED"),
        ("A1", "A43-5-1: the walls beside the comb grow teeth: the reference's safe habit, hugging the wall, ends here; on the way back the wall beside the long slab does the same",
         ["BarbsL", "BarbsR", "BarbsE"], "ADDED"),
        ("A2", "A43-5-2: a hand before the door gravity turns over, and the door lets go and falls past him to where he came from", ["Over", "Exit"], "ADDED"),
        ("A3", "A43-5-3: every slab has carried teeth on its back from the start; on the way up they were none of his business",
         ["CombTopL", "CombTopR", "ShelfTopL", "ShelfTopR", "ThickTopL", "ThickTopR", "LongTop", "SwapTop", "SwapEnd"], "ADDED"),
        ("A4", "A43-5-4: on the way back every opening is somewhere else: the slabs move once more when he comes from above, the shelves back out of the middle, and the sides of the comb are shut",
         ["ShelvesBack", "ThickBack", "LongBack", "SwapBack", "SideL", "SideR", "SideTopL", "SideTopR"], "ADDED"),
        ("A5", "A43-5-5: a row of saws that never stops, to be passed upwards and once more downwards (a quotation of stage 2)", ["Belt%d" % k for k in range(1, 6)], "ADDED"),
        ("A6", "A43-5-6: who has learned to keep still in the middle on the way down meets the disc again, over the mouth of the comb", ["Disc2"], "ADDED"),
        ("A7", "A43-5-7: over the door gravity changes its mind once more, the way back up is shut, and the way out is a pocket of the comb, the place of his very first death: there a switch has come out",
         ["Again", "ShutL", "ShutR", "Switch", "Down"], "ADDED"),
        ("A8", "A43-5-8: the switch also brings teeth out of the floor and out of his old block: the door has to be sailed into, under the block", ["FloorL", "FloorR", "BlockL", "BlockR"], "ADDED"),
    ],
    "wrong": [
        ("let go of the block and wait", f("jump 4|wait 400"), ["LidL"]),
        ("hug the wall beside the comb", f("dir r|wait 200"), ["BarbsR"]),
        ("keep to the open middle", S5_UP[:2] + f("glide 648|wait 400"), ["ShelfL"]),
        ("the way that clears the reference: round the disc and in at the door", S5_UP + f("glide 800|up -2060|glide 648|wait 400"), ["Disc", "Over"]),
        ("back through the hole he came by", S5_UP + f("wait 60|down -1900|wait 200"), ["SwapBack"]),
        ("straight down the middle", S5_BACK + f("wait 400"), ["Disc2"]),
        ("wait for it to turn again", S5_LOW[:-2] + f("wait 400"), ["Again"]),
        ("hold left to the door", S5_LOW + f("dir l|wait 300"), ["Down", "BlockR"]),
    ],
    "why": "In the reference he only ever goes up, the wall is always safe and the door at the top is the end. Here the wall bites, the door leaves, and he comes back through the same room with its teeth towards him and its holes in other places.",
    "decisions": [
        "The door falls to the floor right under his first block: he sees it hang on the way up, sees it pass him, and knows where to go",
        "Gravity turns 240 pt under the door, he glides on for 120: his head stops 32 short of it, wherever he is in the room",
        "Up and down have the same numbers (270 pt/s², 255 pt/s), so that what he has learned going up is true going down",
        "The picture drives at 245, he rises at 255: half a second under a slab is survived, about 0.8 s is the end. On the way down it follows him and does not drive (engine: a turn against it switches it off); the teeth on the slabs do its work",
        "All slabs crush: one that shuts on him kills instead of holding him",
        "Both sides are open past the comb and past the shelves; the way behind them leans to the left, so the right side is the longer one",
        "The switch is the shared one, 24 × 12, and comes out of the roof only with the last turn: no way to press it on the first way up",
        "UNKNOWN: whether the reference's shelves kill between them -> ours do (crush); whether its disc comes with his height or with the picture -> with his height",
        "UNKNOWN: whether Jump does anything under a slab -> nothing",
    ],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
