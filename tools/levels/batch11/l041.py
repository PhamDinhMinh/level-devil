# Level 041 · No Brakes (D7). Batch 11 — built without a stop at the design gate (owner, 2026-12-23; built 2026-12-24), not in production.
# Research: docs/research/batch11_l41_measured.md (authoritative). The level's idea: Nib runs by himself; one button is left, and it means something else in
# every stage (Player.runner). Rooms are mirrored left to right (x = 1448 − screen x). Speeds, times and lines are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "No Brakes",
    "reference": "reference L41",
    "goal": "He runs. You have one button.",
    "tags": ["auto_run", "timing", "rhythm", "reading"],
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


def runner(press, start, **kw):
    """Nib runs by himself (Player.runner); press = what Jump does."""
    return trap("Runner", "control_rule", dict({"show_cue": False, "support_only": True, "runner": Sn(press), "runner_start": start}, **kw))


def line(name, x, way=0, lap=-1, **kw):
    """Fires when he passes x on his run number `lap`."""
    return trap(name, "lap_line", dict({"line": float(x), "dir": way, "lap": lap, "support_only": True}, **kw))


def row(name, x, y, n=2, down=False, **kw):
    """n teeth on a floor y (or under a ceiling y) from x on, hidden in it; they come out when it fires."""
    out = {"out": True, "time": 0.05}
    p = {"start": v(x + 12 * n, y + 6 if down else y - 6), "count": n, "start_hidden": True, "behind_terrain": True, "steps": [out]}
    if down:
        p["steps"] = [{"angle": 180.0, "time": 0.01, "quiet": True}, out]
    p.update(kw)
    return trap(name, "spike_runner", p)


GONE = [{"out": False, "time": 0.05, "quiet": True}]


def until(src, **kw):
    """The row sinks when that trap fires."""
    return dict({"cut_with": Path("../" + src), "cut_steps": GONE}, **kw)


def presses(*at):
    """Jump at these frames after the first button (which is Jump too, at frame 0), each held for 3 frames."""
    out, now = f("jump 3"), 3
    for t in at:
        out += f("wait %d|jump 3" % (t - now))
        now = t + 3
    return out


# ---- 041·1 Here Comes the Road ----------------------------------------------------------------------------------------------------------
# He stands at 1031 and runs on the spot; everything starts with its front edge at -127, T + 0, 2, 4 … s, and comes from the left.
S1_X, S1_Y = 1031.0, 336.0
S1_FRONT = -127.0
S1_GO = 450.0
S1_WAY = 1540.0
S1_45 = 48.0 * 2 ** 0.5 / (48.0 / S1_GO)          # a step up or down of 48 while it goes on at 450: a line of 45 degrees


def S1_to(front):
    """The offset at which a thing has its front edge there."""
    return front - S1_FRONT


def S1_block(name, at, *steps, **kw):
    return block(name, r(S1_FRONT - 48, S1_Y - 48, 48, 48), carry_x=False, behind_terrain=False, audio_cue=Sn("none"),
                 steps=list(steps) + [{"to": v(S1_WAY, steps[-1]["to"][1] if steps else 0), "speed": S1_GO, "hide": True}], **dict(follow("Start", at), **kw))


def S1_teeth(name, at, n, *steps, **kw):
    return trap(name, "spike_runner", dict({"start": v(S1_FRONT - 12 * n, S1_Y - 6), "count": n, "audio_cue": Sn("none"), "steps": list(steps)},
                                           **dict(follow("Start", at), **kw)))


S1_DOOR = [{"to": v(S1_to(758), 0), "speed": S1_GO}, {"to": v(S1_to(758) + 48, -48), "speed": S1_45}]
S1_RUN = (140, 390, 478, 643, 729, 832)                                                      # O1, O3, the teeth, the saw, the tooth, the tooth from behind

STAGE1 = {
    "spawn": v(S1_X, S1_Y), "kill_y": KILL_Y, "props": props(S1_Y),
    "solids": [r(0, S1_Y, 1296, 48)],
    "nodes": [
        runner("jump", -1, runner_spot=True),
        trap("Start", "first_input", {"support_only": True}),
        S1_block("Block1", 0.0),
        S1_block("Block2", 2.0, {"to": v(S1_to(865), 0), "speed": S1_GO}, {"to": v(S1_to(865) + 48, -48), "speed": S1_45}),
        S1_block("Block3", 4.0, {"to": v(S1_to(642), 0), "speed": S1_GO}, {"to": v(S1_to(642) + 48, -48), "speed": S1_45},
                 {"to": v(S1_to(868), -48), "speed": S1_GO}, {"to": v(S1_to(868) + 48, 0), "speed": S1_45}),
        S1_teeth("Teeth", 6.0, 2, {"to": v(532 - 24, S1_Y - 6), "speed": S1_GO, "quiet": True}, {"to": v(1420, S1_Y - 6), "speed": 750.0}),
        saw("Saw", v(S1_FRONT - 24, S1_Y - 2), 24, behind_terrain=True, audio_cue=Sn("none"),
            steps=[{"to": v(817 - 24, S1_Y - 2), "speed": 525.0}, {"wait": 0.58, "to": v(1420, S1_Y - 2), "speed": 525.0, "hide": True}], **follow("Start", 8.0)),
        S1_teeth("Tooth", 11.0, 1, {"to": v(1400, S1_Y - 6), "speed": 900.0, "quiet": True}, {"wait": 0.79, "to": v(-60, S1_Y - 6), "speed": 750.0}),
        trap("Claws", "claw_wall", dict({"rect": r(1164, 192, 132, 252), "step_in": 40.0}, **follow("Start", 9.0))),
        block("FalseCart", r(S1_FRONT - 48, S1_Y + 4, 48, 40), solid=False, audio_cue=Sn("none"), steps=[{"to": v(S1_WAY, 0), "speed": S1_GO, "hide": True}],
              **follow("Start", 13.1)),
        trap("FalseDoor", "fake_exit", {"door_pos": v(S1_FRONT - 24, S1_Y), "trigger_rect": r(S1_FRONT - 39, S1_Y - 40, 30, 40), "kills": True,
                                        "rides_on": Path("../FalseCart")}),
        block("DoorBlock", r(S1_FRONT - 48, S1_Y, 48, 48), carry_x=False, audio_cue=Sn("none"),
              steps=S1_DOOR + [{"to": v(S1_WAY, -48), "speed": S1_GO, "hide": True}], **follow("Start", 15.0)),
        trap("Exit", "moving_exit", {"anchors": [v(S1_FRONT - 24, S1_Y)], "triggers": [], "door_enter_airborne": True, "rides_on": Path("../DoorBlock")}),
    ],
    "def": d(solution=presses(*S1_RUN, 932, 1041) + f("clear 100"), par=19.0, deaths=(8, 20), goal="The road does the running.",
             tags=["auto_run", "timing", "memory", "fake_exit"]),
    "name": "Here Comes the Road",
    "map": [
        ("R1", "R41-1-1, -2: nothing happens before the first button; then he runs on the spot, the world comes to him, and only Jump does anything", ["Runner", "Start"], "RETAINED"),
        ("R2", "R41-1-4, -11: an honest block, 450 pt/s. Blocks do not kill, they shove him back, and lost ground stays lost", ["Block1"], "RETAINED"),
        ("R3", "R41-1-5: the same block, but it lifts just before him: who jumps hits it", ["Block2"], "RETAINED"),
        ("R4", "R41-1-6: this one lifts early and comes down again before him: now he has to jump", ["Block3"], "RETAINED"),
        ("R5", "R41-1-7: the teeth suddenly go faster", ["Teeth"], "RETAINED"),
        ("R6", "R41-1-8: the half saw stops in front of him for 0.58 s and then comes on", ["Saw"], "RETAINED"),
        ("R7", "R41-1-9: the tooth goes by at double speed and comes back from behind", ["Tooth"], "RETAINED"),
        ("R8", "R41-1-10: the door comes on the road, and a block grows under it at the last moment", ["DoorBlock", "Exit"], "RETAINED"),
        ("R9", "R41-1-12: claws wait behind him", ["Claws"], "RETAINED"),
        ("A1", "A41-1-1: two seconds before the door another one comes that looks the same: it kills. Over it, and into the next", ["FalseDoor", "FalseCart"], "ADDED"),
        ("A2", "A41-1-2: half-way the claws take a step of 40 pt towards him: a mistake costs more from then on", ["Claws"], "ADDED"),
    ],
    "wrong": [
        ("jump at every block", presses(140, 262) + f("wait 200|jump 3|wait 400"), ["Block2"]),
        ("no button after the second block", presses(140) + f("wait 500"), ["Block3"]),
        ("late for the teeth", presses(*S1_RUN[:2]) + f("wait 200"), ["Teeth"]),
        ("jump when the saw stops", presses(*S1_RUN[:3], 590) + f("wait 200"), ["Saw"]),
        ("forget the tooth", presses(*S1_RUN[:5]) + f("wait 300"), ["Tooth"]),
        ("wait for the door", presses(*S1_RUN) + f("wait 300"), ["FalseDoor"]),
        ("over the first door and wait for the second", presses(*S1_RUN, 932) + f("wait 300"), ["DoorBlock"]),
    ],
    "views": {"frames": [504, 870]},
    "why": "In the reference the last three seconds are quiet and the door may be believed. Ours sends a false one first and brings the claws nearer half-way.",
    "decisions": [
        "UNKNOWN: whether the changes go by place or by time -> both are the same at these speeds; ours are places on the way of each thing",
        "The false door kills 40 of its 48 pt, so that a jump over it has 7 frames of room",
        "Claws, wheel and saws are ours, in the ink of everything that kills",
    ],
}

# ---- 041·2 Upside, Downside -------------------------------------------------------------------------------------------------------------
# A corridor 240–432 at 750 pt/s. Every block starts with its front edge at -180, T + 0, 1, 2 … s; it is at him 1.61 s later.
S2_X, S2_TOP, S2_LOW = 1032.0, 240.0, 432.0
S2_FRONT = -180.0
S2_GO = 750.0
S2_WAY = 1640.0


def S2_to(front):
    return front - S2_FRONT


def S2_block(n, h, up, *steps, **kw):
    """Block number n: h high, on the ceiling (up) or on the floor; steps = offsets on its way."""
    last = steps[-1]["to"][1] if steps else 0
    return block(kw.pop("name", "Block%d" % n), r(S2_FRONT - 48, S2_TOP if up else S2_LOW - h, 48, h), carry_x=False, behind_terrain=False, audio_cue=Sn("none"),
                 steps=list(steps) + [{"to": v(S2_WAY, last), "speed": S2_GO, "hide": True}], **dict(follow("Start", n - 1.0), **kw))


def S2_move(front, x_way, dy, was=0.0):
    """On at 750 to `front`, then up or down by dy while it goes x_way further."""
    a, t = S2_to(front), x_way / S2_GO
    return [{"to": v(a, was), "speed": S2_GO}, {"to": v(a + x_way, was + dy), "time": t}]


S2_FLIPS = (76, 134, 194, 254, 314, 494, 554, 614, 674, 734)                                  # 1 … 5, stay for 6 and 7, 8 … 12
S2_ALL = S2_FLIPS + (842, 960, 1012)                                                          # 14 up; down for the hanging teeth, and up again

STAGE2 = {
    "spawn": v(S2_X, S2_LOW), "kill_y": KILL_Y, "props": props(S2_LOW),
    "solids": [r(0, 0, 1296, S2_TOP), r(0, S2_LOW, 1296, 720 - S2_LOW)],
    "nodes": [
        runner("jump", -1, runner_spot=True, runner_hop=14.0, gravity_flip=True, flip_gravity=3000.0, flip_max_fall=600.0, flip_in_air=False, flip_grace_frames=3),
        trap("Start", "first_input", {"support_only": True}),
        trap("Claws", "claw_wall", {"rect": r(1207, S2_TOP, 89, S2_LOW - S2_TOP), "count": 4}),
    ] + [S2_block(n, 48, n % 2 == 0) for n in (1, 2, 3, 4, 5)] + [
        S2_block(6, 48, True, *S2_move(422, 144, 144)),
    ] + [S2_block(n, 96, n % 2 == 0) for n in (7, 8, 9, 10, 11)] + [
        S2_block(12, 96, True, *(S2_move(233, 96, 96) + S2_move(606, 96, -96, 96))),
        S2_block(14, 96, True, *S2_move(233, 96, 96)),
        S2_block(15, 48, False),
        block("Ghost", r(S2_FRONT - 48, S2_TOP - 48, 48, 48), solid=False, audio_cue=Sn("none"),
              steps=S2_move(422, 120, 48) + [{"to": v(S2_WAY, 48), "speed": S2_GO, "hide": True}], **follow("Start", 14.0)),
        trap("Hanging", "spike_runner", dict({"start": v(S2_FRONT - 24, S2_TOP + 6), "count": 2, "audio_cue": Sn("none"),
                                              "steps": [{"angle": 180.0, "time": 0.01, "quiet": True}, {"to": v(1440, S2_TOP + 6), "speed": S2_GO, "quiet": True}]},
                                             **follow("Start", 15.0))),
        trap("Exit", "moving_exit", dict({"anchors": [v(-152, S2_LOW), v(334, S2_LOW), v(519, S2_TOP), v(1224, S2_TOP)], "triggers": [], "hop_linear": True,
                                          "hop_times": [486 / 680.0, 185 / 680.0, 705 / 680.0], "hop_after": [0.0, 0.0], "hop_open": [True, False, True],
                                          "hop_flip": [False, True, False], "audio_cue": Sn("none")}, **follow("Start", 16.07))),
        saw("Wheel", v(1366, S2_LOW), 78, claws=True, idle_spin=-6.0, behind_terrain=True, start_hidden=True,
            steps=[{"to": v(971, S2_LOW), "speed": 450.0}], **follow("Start", 16.81)),
    ],
    "def": d(solution=presses(*S2_ALL) + f("clear 200"), par=19.0, deaths=(6, 18), goal="Up is down, once a second.",
             tags=["auto_run", "inversion", "rhythm", "reading"]),
    "name": "Upside, Downside",
    "map": [
        ("R1", "R41-2-1, -2, -3: the first Jump is only a small hop and starts a film that never changes; he runs on the spot and everything comes at 750 pt/s, once a second", ["Runner", "Start"], "RETAINED"),
        ("R2", "R41-2-4: Jump turns gravity over", ["Runner"], "RETAINED"),
        ("R3", "R41-2-5: blocks from the floor and from the ceiling in turn; they shove him back and do not kill", ["Block1", "Block2", "Block3", "Block4", "Block5"], "RETAINED"),
        ("R4", "R41-2-7: the sixth comes on the ceiling and slides down to the floor: stay where you are", ["Block6"], "RETAINED"),
        ("R5", "R41-2-6: claws behind him", ["Claws"], "RETAINED"),
        ("R6", "the next ones are twice as high", ["Block7", "Block8", "Block9", "Block10", "Block11"], "RETAINED"),
        ("R7", "R41-2-8: the twelfth goes down to the floor and up again: turn as usual, do not believe it", ["Block12"], "RETAINED"),
        ("R8", "R41-2-9: the fifteenth grows a second block on the ceiling, a ghost: he goes through it", ["Block15", "Ghost"], "RETAINED"),
        ("R9", "R41-2-10, -12: the door comes on the floor and turns over to the ceiling half-way", ["Exit"], "RETAINED"),
        ("R10", "R41-2-11: a claw wheel comes out from behind along the floor", ["Wheel"], "RETAINED"),
        ("A1", "A41-2-1: in the pause a fourteenth: it does what the twelfth did, but it stays down", ["Block14"], "ADDED"),
        ("A2", "A41-2-2: between the ghost and the door teeth hang from the ceiling: down once more, and up again before the wheel is there", ["Hanging"], "ADDED"),
    ],
    "wrong": [
        ("keep the beat", presses(76, 134, 194, 254, 314, 374, 434, 494, 554, 614, 674, 734) + f("wait 500"), ["Block6", "Block7"]),
        ("believe the twelfth", presses(*S2_FLIPS[:-1]) + f("wait 300"), ["Block12"]),
        ("the fourteenth goes up again too", presses(*S2_FLIPS) + f("wait 300"), ["Block14"]),
        ("stay up for the door", presses(*S2_ALL[:-2]) + f("wait 300"), ["Hanging"]),
        ("meet the door on the floor", presses(*S2_ALL[:-1]) + f("wait 300"), ["Wheel"]),
    ],
    "views": {"frames": [720, 1032]},
    "why": "In the reference the three seconds after the twelfth block are a rest and the ceiling is safe to the end. Ours uses the rest to turn the lesson of the twelfth round, and takes the ceiling away for a moment.",
    "decisions": [
        "UNKNOWN: whether he can turn over in the air -> no, only from where he runs",
        "UNKNOWN: whether the floor half of the fifteenth is solid -> it is, like every other block",
        "UNKNOWN: whether door and wheel go by the clock -> they do",
        "The hop of the first button is 14 pt, as measured",
    ],
}

# ---- 041·3 Turn! Turn! ------------------------------------------------------------------------------------------------------------------
# A corridor of 13 cells of 48, one cell high. Jump turns him round.
S3_L, S3_R, S3_T, S3_Y = 336.0, 960.0, 240.0, 288.0
S3_CELL = 48.0


def S3_cell(name, i, on, off, src="Line1", **kw):
    """The teeth of cell i (0 = the first one at the left) from `on` to `off` seconds after `src`."""
    return row(name, S3_L + S3_CELL * i, S3_Y, steps=[{"at": on, "out": True, "time": 0.05}, {"at": off, "out": False, "time": 0.05, "quiet": True}], **dict(follow(src), **kw))


def S3_names(p, n):
    return ["%s%d" % (p, i) for i in range(1, n + 1)]


S3_END = f("jump 3|to 528|jump 3|to 886|jump 3")                                               # to the line, back, and round again before the switch
S3_MID = S3_END + f("to 655|jump 3|to 690|jump 3") * 12 + f("to 655|jump 3")                    # to and fro on the two free cells
S3_DOOR = S3_MID + f("to 900|jump 3|to 430|jump 3")                                            # out of the middle, and the door runs away
S3_FREE = S3_DOOR + f("to 769|jump 3|to 378|jump 3")                                           # away from the teeth, on the switch, back

STAGE3 = {
    "spawn": v(934, S3_Y), "kill_y": KILL_Y, "props": props(S3_Y),
    "solids": [r(0, 0, 1296, S3_T), r(0, S3_T, S3_L, S3_Y - S3_T), r(S3_R, S3_T, 1296 - S3_R, S3_Y - S3_T), r(0, S3_Y, 1296, 720 - S3_Y)],
    "nodes": [
        runner("turn", -1),
        line("Line1", 531, -1),
    ] + [S3_cell("Near%d" % (i + 1), 1 + i, 0.03 + 0.25 * i, 1.95) for i in range(6)] + [
        block("BadSwitch", r(924, 288, 24, 12), solid=False, nub=True, nub_base=v(0, 1), start_hidden=True, hold_in_turn=True, hold_triggers=[r(927, 270, 21, 16)],
              steps=[{"to": v(0, -12), "time": 0.05}, {"hold": 0, "to": v(0, -6), "time": 0.03}],
              switch_with=Path("../Near1"), switch_signal=Sn("step_started"), switch_signal_count=2, switch_steps=[{"to": v(0, 0), "time": 0.05, "hide": True}],
              **follow("Line1", 1.22)),
        line("Over", -999, **follow("Line1", 1.93)),
        block("Slab", r(S3_L + 48, S3_T - 16, 576, 16), steps=[{"to": v(0, 8), "time": 0.05}], **follow("Ceiling", 0.06)),
        row("Ceiling", S3_L + 48, S3_T + 8, 24, down=True, trigger_rect=r(927, 270, 21, 16), armed_by=Path("../BadSwitch"), cancel_with=Path("../Over"), trigger_delay=0.1),
    ] + [S3_cell("Left%d" % (i + 1), 1 + i, 2.52 + i, 7.35 - 0.1 * i) for i in range(5)] \
      + [S3_cell("Right%d" % (i + 1), 12 - i, 2.52 + i, 7.35 - 0.1 * i) for i in range(5)] + [
        row("Middle", 624, S3_Y, 4, steps=[{"out": True, "time": 0.05}, {"wait": 0.5, "out": False, "time": 0.05, "quiet": True}], **follow("Line1", 7.8)),
        line("DoorLine", 443, -1, armed_by=Path("../Middle")),
        trap("Exit", "moving_exit", dict({"anchors": [v(360, S3_Y), v(936, S3_Y)], "triggers": [], "hop_wrap": [True], "wrap_x": v(312, 984), "hop_times": [0.8]}, **follow("DoorLine"))),
        line("Line2", 767, 1, armed_by=Path("../DoorLine")),
    ] + [S3_cell("Far%d" % (i + 1), 11 - i, 0.03 + 0.25 * i, 60.0, "Line2", **until("Pressed")) for i in range(11)] + [
        block("GoodSwitch", r(348, 288, 24, 12), solid=False, nub=True, nub_base=v(0, 1), start_hidden=True, hold_in_turn=True, hold_triggers=[r(348, 270, 24, 16)],
              steps=[{"to": v(0, -12), "time": 0.05}, {"hold": 0, "to": v(0, -6), "time": 0.03}], **follow("Line2", 0.7)),
        line("Pressed", -999, **follow("GoodSwitch", 0.0, "step_started", 2)),
        saw("Saw", v(363, S3_Y + 40), 36, behind_terrain=True, start_hidden=True,
            steps=[{"to": v(363, S3_Y), "time": 0.4}, {"to": v(888, S3_Y), "speed": 300.0}], **follow("GoodSwitch", 1.0, "step_started", 2)),
        line("Line3", 718, 1, armed_by=Path("../Saw")),
        row("Last", 816, S3_Y, steps=[{"out": True, "time": 0.05}, {"wait": 0.45, "out": False, "time": 0.05, "quiet": True}], **follow("Line3")),
    ],
    "def": d(solution=S3_FREE + f("to 720|jump 3|to 670|jump 3|clear 200"), par=22.0, deaths=(10, 25), goal="One button, two ways.", tags=["auto_run", "direction_reversal", "timing", "switch"]),
    "name": "Turn! Turn!",
    "map": [
        ("R1", "R41-3-1, -2, -3: he runs by himself and never stops except at a wall; Jump turns him round, there is no jumping", ["Runner"], "RETAINED"),
        ("R2", "R41-3-4: just before the door teeth come up, and one more cell towards him every quarter of a second", ["Line1"] + S3_names("Near", 6), "RETAINED"),
        ("R3", "R41-3-5: at the other end a switch comes out: a trap. Who steps on it has teeth from the whole ceiling", ["BadSwitch", "Ceiling", "Slab", "Over"], "RETAINED"),
        ("R4", "R41-3-6: then teeth from both ends, one cell a second, until only two cells in the middle are free", S3_names("Left", 5) + S3_names("Right", 5), "RETAINED"),
        ("R5", "R41-3-8: the next time he gets near it the door slides into the wall and comes out at the other end", ["DoorLine", "Exit"], "RETAINED"),
        ("R6", "R41-3-9: on the way there teeth come out of that end and do not stop", ["Line2"] + S3_names("Far", 11), "RETAINED"),
        ("R7", "R41-3-10: this time the switch at the end is the way out: all teeth are gone", ["GoodSwitch", "Pressed"], "RETAINED"),
        ("R8", "R41-3-11: a half saw comes up behind him, a little faster than he is", ["Saw"], "RETAINED"),
        ("A1", "A41-3-1: when the teeth have gone back, the middle, which was the only safe place, is the only dangerous one", ["Middle"], "ADDED"),
        ("A2", "A41-3-2: on the last run teeth come up once more before the door and go again: turn away from them, towards the saw, and back", ["Line3", "Last"], "ADDED"),
    ],
    "wrong": [
        ("run for the door", f("jump 3|wait 200"), ["Near2"]),
        ("back to the switch", f("jump 3|to 528|jump 3|wait 200"), ["Ceiling"]),
        ("round again too early", f("jump 3|to 528|jump 3|to 760|jump 3|wait 200"), ["Near6"]),
        ("stop turning in the middle", S3_END + f("to 655|jump 3|to 690|jump 3") * 9 + f("wait 100"), ["Left5", "Right5"]),
        ("stay in the middle", S3_MID + f("to 690|jump 3") + f("to 655|jump 3|to 690|jump 3") * 4 + f("wait 100"), ["Middle"]),
        ("after the door", S3_DOOR + f("wait 200"), ["Far2"]),
        ("away from the teeth and round again", S3_DOOR + f("to 769|jump 3|to 480|jump 3|wait 200"), ["Far5"]),
        ("straight to the door", S3_FREE + f("wait 200"), ["Last"]),
        ("wait for the last teeth too long", S3_FREE + f("to 720|jump 3|to 560|wait 200"), ["Saw"]),
    ],
    "views": {"frames": [530, 870]},
    "why": "In the reference nothing happens any more once the teeth have gone back, and the last run is a straight one. Ours takes the resting place away and asks for two turns with the saw behind him.",
    "decisions": [
        "UNKNOWN: what sets off the saw -> 1.0 s after the switch, so who turns at once has the longer lead",
        "UNKNOWN: whether the door would also run off during the first teeth -> its line counts only after the teeth in the middle",
        "Not copied: in three lives of the reference the button stopped working after two turns, a fault of its input",
        "Both switches are the switch of all levels (24 × 12, half of it stays out when pressed)",
    ],
}

# ---- 041·4 Both Sides of It -------------------------------------------------------------------------------------------------------------
# A slab across the room; Jump puts him on its other side. He turns at 1053 and 243. T = on top, B = underneath.
S4_L, S4_R, S4_T, S4_B = 192.0, 1104.0, 288.0, 336.0
S4_ENDS = v(243, 1053)


def S4_teeth(name, c, n, low, src, gone, **kw):
    """n teeth of 24 around c, on top of the slab or (low) underneath."""
    p = follow(src) if src else {}
    p.update(until(gone))
    if src is None:
        p.update(start_hidden=False, steps=[])
    p.update(kw)
    return row(name, c - 12 * n, S4_B if low else S4_T, n, down=low, **p)


S4_ONE = f("dir r|wait 2|dir 0|to 500|jump 3|to 1040|wait 9")                                  # under the first tooth, round
S4_TWO = S4_ONE + f("to 780|jump 3|to 520|jump 3|to 256|wait 9")
S4_THREE = S4_TWO + f("to 520|jump 3|to 1040|wait 9")                                          # and stay up: the last teeth have changed sides
S4_SAWS = S4_THREE + f("jump 3|to 560|jump 3")
S4_FOUR = S4_SAWS + f("to 460|jump 3|to 256|wait 9")

STAGE4 = {
    "spawn": v(264, S4_T), "kill_y": KILL_Y, "props": props(S4_B),
    "solids": [r(0, 0, S4_L, 720), r(S4_R, 0, 1296 - S4_R, 720), r(S4_L, S4_T, S4_R - S4_L, S4_B - S4_T)],
    "nodes": [
        runner("swap", 1, runner_ends=S4_ENDS, runner_slab=v(S4_T, S4_B)),
        line("Turn1", 1049, -1, 1), line("Turn2", 247, 1, 2), line("Turn3", 1049, -1, 3), line("Turn4", 247, 1, 4),
        S4_teeth("One", 648, 1, False, None, "Turn1"),
        S4_teeth("Two1", 888, 1, False, "Turn1", "Turn2"), S4_teeth("Two2", 648, 1, True, "Turn1", "Turn2"), S4_teeth("Two3", 408, 1, False, "Turn1", "Turn2"),
        S4_teeth("Three1", 408, 2, False, "Turn2", "Turn3"), S4_teeth("Three2", 648, 2, True, "Turn2", "Turn3"),
        line("Change", 701, 1, 2),
        S4_teeth("Three3", 888, 2, False, "Turn2", "Change"), S4_teeth("Three4", 888, 2, True, "Change", "Turn3"),
        saw("Saw1", v(168, S4_T - 3), 25, behind_terrain=True, start_hidden=True,
            steps=[{"to": v(430, S4_T - 3), "speed": 178.0}, {"to": v(1140, S4_T - 3), "speed": 479.0, "hide": True}], **follow("Turn3")),
        saw("Saw2", v(168, S4_B), 25, behind_terrain=True, start_hidden=True,
            steps=[{"to": v(190, S4_B), "speed": 178.0}, {"to": v(1140, S4_B), "speed": 479.0, "hide": True}], **follow("Turn3", 1.348)),
        line("Late", 480, -1, 3),
        S4_teeth("Four", 360, 2, False, "Late", "Turn4"),
        trap("Exit", "moving_exit", dict({"anchors": [v(456, S4_B), v(456, S4_T), v(690, S4_T), v(726, S4_B), v(1140, S4_B)], "triggers": [], "hop_linear": True,
                                          "hop_times": [0.13, 1.3, 0.2, 2.3], "hop_after": [0.09, 0.0, 0.0], "hop_open": [False, True, False, True],
                                          "hop_flip": [False, False, True, False]}, **follow("Turn4"))),
        S4_teeth("Under", 516, 1, True, "Turn4", "Fetch1"),
        saw("Fetch1", v(1130, S4_T - 3), 25, behind_terrain=True, start_hidden=True, steps=[{"to": v(150, S4_T - 3), "speed": 465.0, "hide": True}], **follow("Turn4", 3.6)),
        saw("Fetch2", v(1130, S4_B), 25, behind_terrain=True, start_hidden=True, steps=[{"to": v(150, S4_B), "speed": 465.0, "hide": True}], **follow("Turn4", 3.6)),
    ],
    "def": d(solution=S4_FOUR + f("to 290|jump 3|to 700|jump 3|clear 200"), par=17.0, deaths=(8, 20), goal="Every floor has two sides.", tags=["auto_run", "inversion", "memory", "reading"]),
    "name": "Both Sides of It",
    "map": [
        ("R1", "R41-4-1, -2: Left or Right sets him off; he runs to and fro by himself and turns near the walls", ["Runner"], "RETAINED"),
        ("R2", "R41-4-3: Jump puts him on the other side of the slab", ["Runner", "@terrain"], "RETAINED"),
        ("R3", "R41-4-4: first run, one tooth on top", ["One"], "RETAINED"),
        ("R4", "R41-4-5, -6: everything changes whenever he turns; second run, top, underneath, top", ["Turn1", "Two1", "Two2", "Two3"], "RETAINED"),
        ("R5", "R41-4-7, -8: third run, the same places with more teeth, and the last ones change sides just before he is there", ["Turn2", "Three1", "Three2", "Change", "Three3", "Three4"], "RETAINED"),
        ("R6", "R41-4-9, -10, -11: fourth run, two saws come towards him, one on top, one underneath 240 pt behind it, and suddenly speed up", ["Turn3", "Saw1", "Saw2"], "RETAINED"),
        ("R7", "R41-4-12, -13, -14: fifth run, the door rises and runs away from him, slower than he is", ["Turn4", "Exit"], "RETAINED"),
        ("R8", "R41-4-15: a third saw sweeps the slab at the end", ["Fetch1", "Fetch2"], "RETAINED"),
        ("A1", "A41-4-1: past the saws the side that saved him has teeth: down once more", ["Late", "Four"], "ADDED"),
        ("A2", "A41-4-2: a tooth underneath keeps him on top while the door runs; then the door changes sides itself, and he has to follow it", ["Under", "Exit"], "ADDED"),
    ],
    "wrong": [
        ("no button", f("dir r|wait 2|dir 0|wait 300"), []),
        ("stay up on the second run", f("dir r|wait 2|dir 0|to 500|jump 3|to 1040|jump 3|wait 300"), ["Two1"]),
        ("stay underneath on the second run", S4_ONE + f("wait 300"), ["Two2"]),
        ("the same rhythm again", S4_TWO + f("to 520|jump 3|to 780|jump 3|wait 200"), ["Three4"]),
        ("on top for the saws", S4_THREE + f("wait 300"), ["Saw1"]),
        ("underneath for the saws", S4_THREE + f("jump 3|wait 300"), ["Saw2"]),
        ("stay up after the saws", S4_SAWS + f("wait 200"), ["Four"]),
        ("stay underneath for the door", S4_FOUR + f("wait 200"), ["Under"]),
        ("stay on top for the door", S4_FOUR + f("to 290|jump 3|wait 500"), ["Fetch1"]),
    ],
    "views": {"frames": [560, 720]},
    "why": "In the reference the fourth run is over once the saws are past, and the door stays on its side. Ours has one more pair of teeth and a door that has learnt his trick.",
    "decisions": [
        "UNKNOWN: whether the last row of the third run always goes underneath or to the side where he is not -> always underneath",
        "UNKNOWN: what happens to him who misses the door -> it runs into the wall, and a saw on each side comes for him",
        "Both halves of a change of side count: 4 frames he is still here, 4 frames already there; a press during it counts right after it",
        "Not copied: a turn that falls into a change of side is made twice in the reference",
    ],
}

# ---- 041·5 Seven Runs -------------------------------------------------------------------------------------------------------------------
# One room, he turns at the walls (205, 1091), every run has another trap. Run 0 goes left, run 1 right …
S5_L, S5_R, S5_Y = 192.0, 1104.0, 336.0
S5_ENDS = v(205, 1091)


def S5_left(c):
    """The zone he enters when his middle passes c going left, also in a jump."""
    return r(c - 52, 120, 40, 216)


def S5_right(c):
    return r(c + 12, 120, 40, 216)


def S5_teeth(name, c, src, gone, n=1, **kw):
    return row(name, c - 12 * n, S5_Y, n, **dict(dict(follow(src), **until(gone)), **kw))


def S5_saw(name, x, *steps, **kw):
    return saw(name, v(x, S5_Y + 28), 26, behind_terrain=True, start_hidden=True, steps=[{"to": v(x, S5_Y), "time": 0.08}] + list(steps),
               vanish_with=Path("../End4"), vanish_signal=Sn("triggered"), **dict(follow("Run4"), **kw))


def S5_block(name, x):
    return block(name, r(x, S5_Y, 48, 48), start_hidden=True, steps=[{"to": v(0, -48), "time": 0.1}], switch_with=Path("../End5"), switch_signal=Sn("triggered"),
                 switch_steps=[{"to": v(0, 0), "time": 0.1, "hide": True}], **follow("Run5"))


S5_ONE = f("dir l|wait 2|dir 0|to 700|jump 3|to 520|jump 3|to 215|wait 9")                     # over the tooth, and over it again as it comes after him
S5_TWO = S5_ONE + f("to 450|jump 3|to 785|jump 3|to 1080|wait 9")
S5_THREE = S5_TWO + f("to 930|jump 3|to 670|jump 3|to 215|wait 9")
S5_FOUR = S5_THREE + f("to 405|jump 3|to 783|jump 3|to 1080|wait 9")
S5_FIVE = S5_FOUR + f("to 846|jump 3|grounded|wait 3|jump 3|grounded|wait 2|jump 3|grounded|to 215|wait 9")
S5_SIX = S5_FIVE + f("to 910|jump 3|to 1080|wait 9")

STAGE5 = {
    "spawn": v(1032, S5_Y), "kill_y": KILL_Y, "props": props(S5_Y),
    "solids": [r(0, 0, S5_L, 720), r(S5_R, 0, 1296 - S5_R, 720), r(S5_L, S5_Y, S5_R - S5_L, 720 - S5_Y)],
    "nodes": [
        runner("jump", -1, runner_ends=S5_ENDS),
        line("Run1", 948, -1, 0), line("End1", 215, -1, 0),
        S5_teeth("Tooth1", 648, "Run1", "End1", steps=[{"out": True, "time": 0.05}, {"hold": 0, "to": v(180, S5_Y - 6), "speed": 448.0}], hold_triggers=[S5_left(568)]),
        line("Run2", 277, 1, 1), line("End2", 1080, 1, 1),
        S5_teeth("Tooth2a", 504, "Run2", "End2"), S5_teeth("Tooth2b", 792, "Run2", "End2", steps=[{"out": True, "time": 0.05}, {"hold": 0, "to": v(840, S5_Y - 6), "speed": 450.0}], hold_triggers=[S5_right(670)]),
        line("Run3", 1017, -1, 2), line("End3", 215, -1, 2),
        S5_teeth("Tooth3a", 888, "Run3", "End3"), S5_teeth("Tooth3b", 408, "Run3", "End3", steps=[{"out": True, "time": 0.05}, {"hold": 0, "to": v(840, S5_Y - 6), "speed": 448.0}], hold_triggers=[S5_left(745)]),
        line("Run4", 279, 1, 3), line("End4", 1080, 1, 3),
        S5_saw("Saw1", 456), S5_saw("Saw2", 648, {"wait": 0.92, "to": v(648, S5_Y - 72), "time": 0.16}), S5_saw("Saw3", 840),
        line("Run5", 1002, -1, 4), line("End5", 215, -1, 4),
        S5_block("Block1", 720), S5_block("Block2", 624), S5_block("Block3", 528),
        S5_teeth("Gap1", 696, "Run5", "End5", 2), S5_teeth("Gap2", 600, "Run5", "End5", 2),
        line("Run6", 328, 1, 5), line("Rise", 551, 1, 5), line("Fly", 800, 1, 5), line("End6", 1080, 1, 5),
        trap("Board1", "launch_pad", {"pads": [v(696, S5_Y - 9)], "launch": 1000.0, "rise_with": Path("../Run6"), "sink_with": Path("../End6")}),
        saw("Wheel", v(782, S5_Y + 80), 73, claws=True, idle_spin=6.0, behind_terrain=True, start_hidden=True, steps=[{"to": v(782, S5_Y), "time": 0.2}],
            vanish_with=Path("../End6"), vanish_signal=Sn("triggered"), vanish_time=0.2, **follow("Rise")),
        S5_teeth("Landing", 975, "Fly", "End6"),
        line("Run7", 988, -1, 6), line("Near", 553, -1, 6),
        trap("Exit", "moving_exit", dict({"anchors": [v(313, S5_Y + 50), v(313, S5_Y)], "triggers": [], "hop_linear": True, "hop_times": [0.13]}, **follow("Run7"))),
        trap("Board2", "launch_pad", {"pads": [v(408, S5_Y - 9)], "launch": 1000.0, "rise_with": Path("../Near")}),
        row("Behind", 192, S5_Y, 4, **follow("Near")),
    ],
    "def": d(solution=S5_SIX + f("to 466|jump 3|clear 200"), par=26.0, deaths=(20, 45), goal="Seven runs, and the wall is not the end.",
             tags=["auto_run", "memory", "timing", "spring"]),
    "name": "Seven Runs",
    "map": [
        ("R1", "R41-5-1, -2, -3: he runs by himself and the walls turn him round; Left and Right do nothing", ["Runner"], "RETAINED"),
        ("R2", "R41-5-5, -6: one tooth; every set goes away just before the wall", ["Run1", "Tooth1", "End1"], "RETAINED"),
        ("R3", "R41-5-7, -8: two teeth, and the second slips 48 pt away just when he wants to jump it", ["Run2", "Tooth2a", "Tooth2b", "End2"], "RETAINED"),
        ("R4", "R41-5-9, -10: two teeth, and the second rushes at him", ["Run3", "Tooth3a", "Tooth3b", "End3"], "RETAINED"),
        ("R5", "R41-5-11, -12: three half saws, and the middle one leaps into the air: run under it, do not jump", ["Run4", "Saw1", "Saw2", "Saw3", "End4"], "RETAINED"),
        ("R6", "R41-5-4, -13: three blocks with teeth between them; a block stops him, he runs on the spot", ["Run5", "Block1", "Block2", "Block3", "Gap1", "Gap2", "End5"], "RETAINED"),
        ("R7", "R41-5-14, -15, -16: a spring board, and a claw wheel behind it, far too big for a jump: the board throws him over", ["Run6", "Board1", "Rise", "Wheel", "End6"], "RETAINED"),
        ("R8", "R41-5-17, -18, -19: at last the door, with a board in front and teeth behind: this board throws him too far, he has to jump over it", ["Run7", "Exit", "Near", "Board2", "Behind"], "RETAINED"),
        ("A1", "A41-5-1: the first tooth does not stay behind: once he is over it, it comes after him, faster than he is", ["Tooth1"], "ADDED"),
        ("A2", "A41-5-2: where the board throws him down a tooth comes up while he is in the air", ["Fly", "Landing"], "ADDED"),
    ],
    "wrong": [
        ("no button", f("dir l|wait 2|dir 0|wait 300"), ["Tooth1"]),
        ("one jump on the first run", f("dir l|wait 2|dir 0|to 700|jump 3|wait 300"), ["Tooth1"]),
        ("jump where the second tooth was", S5_ONE + f("to 450|jump 3|to 735|jump 3|wait 200"), ["Tooth2b"]),
        ("wait for the far tooth", S5_TWO + f("to 930|jump 3|wait 200"), ["Tooth3b"]),
        ("jump the middle saw", S5_THREE + f("to 405|jump 3|to 595|jump 3|wait 200"), ["Saw2"]),
        ("run into the block", S5_FOUR + f("wait 60|jump 3|wait 200"), ["Block1", "Gap1"]),
        ("rest on the block", S5_FOUR + f("to 846|jump 3|grounded|wait 14|jump 3|wait 200"), ["Gap2"]),
        ("jump over the board", S5_FIVE + f("to 640|jump 3|wait 200"), ["Wheel"]),
        ("no button after the flight", S5_FIVE + f("wait 300"), ["Landing"]),
        ("trust the second board", S5_SIX + f("wait 300"), ["Behind"]),
    ],
    "views": {"frames": [950, 1215]},
    "why": "In the reference the first run is over with one jump and the flight over the wheel ends in peace. Ours has a tooth that bites after him and one more where he comes down.",
    "decisions": [
        "UNKNOWN: whether the lines are places or times -> places, each on its own run",
        "The spring board is the one of Level 023",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
