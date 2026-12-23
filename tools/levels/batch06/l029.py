# Level 029 · Small Spike (D6). Phase 4.5 Batch 06 — DRAFT: not approved, not in production.
# Research: docs/research/batch06_l29_measured.md (authoritative). The level's idea: a bare room with one small spike in it, and the spike is
# never just that. Nib moves as always (P-S2); every life starts from nothing.
# World x = reference screen x − 152, y 1:1, snapped to our 48 pt grid; the teeth are ours (24 wide, 12 high), the reference's are 17 × 15.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Small Spike",
    "reference": "reference L29",
    "goal": "An empty room and one small spike. What could it do?",
    "tags": ["chase", "bait", "timing", "memory"],
    "world": 2,
}

KILL_Y = 780.0


def props(floor, **kw):
    return dict(ref_props(floor), open_sides=True, **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def block(name, rect, **kw):
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True, "crush": False}
    p.update(kw)
    return ("trap", name, p)


def switch(name, zone, **kw):
    """A place that starts something and does nothing by itself."""
    return trap(name, "control_rule", dict({"apply_base": False, "show_cue": False, "trigger_rect": zone}, **kw))


def follow(src, delay=0.0, signal=None, count=1):
    p = {"fire_with": Path("../" + src), "chain_delay": float(delay)}
    if signal:
        p["fire_signal"] = Sn(signal)
        p["fire_count"] = count
    return p


def armed(src):
    return {"armed_by": Path("../" + src)}


def right_of(c, y, h, w=40):
    """A zone that a Nib going right enters when his centre passes c."""
    return r(c + 12, y, w, h)


def left_of(c, y, h, w=40):
    return r(c - 12 - w, y, w, h)


def tooth(name, x, floor, n=1, **kw):
    """n of the small spikes on the floor (x = the middle of the row) that can run, hide and come out."""
    return trap(name, "spike_runner", dict({"start": v(x, floor - 6), "count": n, "behind_terrain": True}, **kw))


def teeth(name, x, base, n, **kw):
    """n teeth that come up out of the surface at `base`."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, base - 12), "count": n, "up_time": -1.0, "pop_time": 0.07}, **kw))


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True}, **kw)


# ---- 029·1 Three Small Spikes: they split up and hunt him; a block comes up; then all of them sweep the floor, out and back -------
S1_F = 384.0
Y1 = S1_F - 6
BAND = (S1_F - 160, 160)            # from the floor to above his highest jump: the lines count at any height
T3 = right_of(468, *BAND)

S1_OVER_A = ["dir r", "to 176", "jump 2", "grounded"]
S1_OVER_B = ["to 316", "jump 2", "grounded"]
S1_OVER_C = ["to 440", "jump 2", "grounded"]
S1_BLOCK = ["to 600", "jump 2", "grounded", "dir 0"]
S1_WAIT = ["wait 236"]
S1_DOOR = ["dir r", "to 1096", "jump 2", "grounded", "clear 200"]
S1_SOLUTION = S1_OVER_A + S1_OVER_B + S1_OVER_C + S1_BLOCK + S1_WAIT + S1_DOOR


def sweep_out():
    return {"cut_with": Path("../Block"), "cut_delay": 0.98, "cut_steps": [{"to": v(-60, Y1), "speed": 600.0}, {"out": False, "time": 0.05}]}


STAGE1 = {
    "spawn": v(72, S1_F), "kill_y": KILL_Y, "props": props(S1_F),
    "solids": [r(0, S1_F, 1296, 336)],
    "nodes": [
        tooth("SpikeA", 336, S1_F, trigger_rect=right_of(181, *BAND), hold_triggers=[T3],
              steps=[{"to": v(240, Y1), "speed": 300.0}, {"hold": 0, "wait": 1.745, "to": v(732, Y1), "speed": 455.0}], **sweep_out()),
        tooth("SpikeB", 360, S1_F, trigger_rect=T3, steps=[{"to": v(756, Y1), "speed": 375.0}], **sweep_out()),
        tooth("SpikeC", 384, S1_F, trigger_rect=right_of(342, *BAND), hold_triggers=[T3],
              steps=[{"to": v(480, Y1), "speed": 300.0}, {"hold": 0, "wait": 1.19, "to": v(780, Y1), "speed": 450.0}], **sweep_out()),
        block("Block", r(672, 336, 48, 48), start_hidden=True, trigger_rect=right_of(658, *BAND), steps=[{"to": v(0, 0), "time": 0.02}]),
        tooth("Return", 1330, S1_F, 3, start_hidden=True,
              steps=[{"out": True, "time": 0.02}, {"to": v(-60, Y1), "speed": 528.0}, {"out": False, "time": 0.05}], **follow("Block", 2.63)),
        tooth("Straggler", -40, S1_F, start_hidden=True,
              steps=[{"out": True, "time": 0.02}, {"to": v(1340, Y1), "speed": 400.0}, {"out": False, "time": 0.05}], **follow("Block", 5.7)),
        teeth("Doorstep", 1140, S1_F, 1, trigger_rect=right_of(1040, *BAND), **armed("Block")),
        ("exit", "Exit", {"position": v(1224, S1_F)}),
    ],
    "def": d(mechanic="spike_runner", solution=S1_SOLUTION, par=14.0, deaths=(10, 30),
             goal="Three small spikes on a bare floor. He can jump three small spikes.",
             tags=["chase", "timing", "memory", "bait"]),
    "name": "Three Small Spikes",
    "map": [
        ("R1", "R29-1-1: the first spike runs at him as soon as he comes near", ["SpikeA"], "RETAINED"),
        ("R2", "R29-1-2: while he is over the second one, the third runs ahead to where he wants to land", ["SpikeC"], "RETAINED"),
        ("R3", "R29-1-3: the one he has just jumped comes after him, faster than he can run", ["SpikeB"], "RETAINED"),
        ("R4", "R29-1-4, -5: the other two follow on a clock, and the three stand together again further on", ["SpikeC", "SpikeA"], "RETAINED"),
        ("R5", "R29-1-6: a block is there from one moment to the next, right in front of him; it is the only safe place", ["Block"], "RETAINED"),
        ("R6", "R29-1-7: a second later all three turn, whatever they are doing, and sweep the floor to the left", ["SpikeA", "SpikeB", "SpikeC"], "RETAINED"),
        ("R7", "R29-1-8: and come back from the right, over the whole floor", ["Return"], "RETAINED"),
        ("R8", "R29-1-10, -11, -12: the open edges kill; each line works once in a life; every life starts from nothing", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A29-1-1: one of them comes a third time, from behind, for whoever thinks it is over and takes his time", ["Straggler"], "ADDED"),
        ("A2", "A29-1-2: the doorstep grows a tooth when he comes near", ["Doorstep"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 200"], ["SpikeA"]),
        ("leave on the left", ["dir l", "wait 100"], []),
        ("land and run on", S1_OVER_A + S1_OVER_B + ["dir r", "wait 100"], ["SpikeC"]),
        ("stop after the third", S1_OVER_A + S1_OVER_B + S1_OVER_C + ["dir 0", "wait 200"], ["SpikeB"]),
        ("stay on the floor beside the block", S1_OVER_A + S1_OVER_B + S1_OVER_C + ["to 570", "jump 2", "dir 0", "grounded", "dir r", "wait 200"], ["SpikeC", "Block"]),
        ("go on before they are back", S1_SOLUTION[:-6] + ["wait 60", "dir r", "to 900", "dir 0", "wait 200"], ["Return"]),
        ("take his time on the last stretch", S1_OVER_A + S1_OVER_B + S1_OVER_C + S1_BLOCK + S1_WAIT + ["dir r", "to 960", "dir 0", "wait 400"], ["Straggler"]),
        ("walk into the door", S1_OVER_A + S1_OVER_B + S1_OVER_C + S1_BLOCK + S1_WAIT + ["dir r", "wait 200"], ["Doorstep"]),
    ],
    "why": "In the reference nothing happens any more once the row has gone by; its owner took five seconds for the last stretch. Ours comes once more, and the doorstep bites.",
    "decisions": [
        "UNKNOWN: whether the second and third line also count for a Nib on the floor → yes, at any height",
        "UNKNOWN: what the block does to a Nib who stands in its place → he cannot: its line is in front of it",
        "UNKNOWN: the right edge → it kills, as the left one",
        "UNKNOWN: whether they come back after the return → ours do, once (A1)",
        "The spikes are ours (24 wide), so the three stand 24 apart and end 12 pt further right, clear of the block",
    ],
}

# ---- 029·2 The Tip: the small spike is the top of a pyramid ----------------------------------------------------------------------
S2_F = 384.0
AXIS = 648
HOVER, DOWN = -384.0, -294.0        # underside 96 over the floor, then half of its teeth in the floor: a first step of 54 pt
Y2 = (S2_F - 340, 340)
UNDER = left_of(765, 300, 84, 60)
ROWS = [(k, 24 + 48 * k) for k in range(6)]          # k = 0 the top step; half its width
COLS = [648 + 48 * i for i in range(5, -6, -1)]      # the eleven step tops, right to left


STEP_TEETH = ["StepTooth%d" % (i + 1) for i in range(10)]


def step_top(x):
    return 384.0 + 48.0 * abs(x - AXIS) / 48.0


def rides(**kw):
    return dict({"rides_on": Path("../Step1")}, **kw)


S2_LURE = ["dir l", "to 826", "dir r", "to 980", "dir 0", "wait 130", "dir l", "to 772", "dir 0", "wait 6"]
S2_OUT = ["dir r", "to 1010", "dir 0", "wait 170"]
S2_CLIMB = ["dir l", "to 930", "jump 2", "grounded"] + ["jump 2", "grounded"] * 5
S2_SOLUTION = S2_LURE + S2_OUT + S2_CLIMB + ["dir l", "clear 300"]

STAGE2 = {
    "spawn": v(1180, S2_F), "kill_y": KILL_Y, "props": props(S2_F),
    "solids": [r(0, S2_F, 1296, 336)],
    "nodes": [
        tooth("Tip", AXIS, S2_F, steps=[{"wait": 2.47, "out": False, "time": 0.05}], **rides(**follow("Step1", 0.0, "step_started", 2))),
    ] + [
        tooth("StepTooth%d" % (i + 1), x, step_top(x), steps=[{"wait": 2.47, "out": False, "time": 0.05}],
              **rides(**follow("Step1", 0.0, "step_started", 2))) for i, x in enumerate(c for c in COLS if c != AXIS)
    ] + [
        tooth("Wave%d" % (i + 1), x, step_top(x), start_hidden=True, steps=[{"out": True, "time": 0.05}],
              **rides(**follow("Past", 0.107 * i))) for i, x in enumerate(COLS)
    ] + [
        teeth("Under", 384, 672 + 12, 22, ceiling=True, **rides(**follow("Step1", 0.0, "step_started", 2))),
    ] + [
        block("Step%d" % (6 - k), r(AXIS - half, 384 + 48 * k, 2 * half, 288 - 48 * k), start_hidden=True,
              trigger_rect=left_of(826, *Y2), hold_triggers=[UNDER], hold_in_turn=True,
              steps=[dict({"to": v(0, HOVER), "speed": 150.0}, **({"tremble": 1.5} if k == 5 else {})),
                     {"hold": 0, "to": v(0, HOVER), "time": 0.02}, {"wait": 1.05, "to": v(0, DOWN), "speed": 300.0}])
        for k, half in reversed(ROWS)
    ] + [
        teeth("FootRight", 912, S2_F, 2, up_time=1.1, **follow("Step1", 1.35, "step_started", 2)),
        teeth("FootLeft", 336, S2_F, 2, up_time=1.1, **follow("Step1", 1.35, "step_started", 2)),
        switch("Past", left_of(420, *Y2), **armed("Under")),
        teeth("WaveOn", 168, S2_F, 7, sweep_speed=450.0, sweep_dir=-1, **follow("Past", 1.2)),
        ("exit", "Exit", {"position": v(120, S2_F)}),
    ],
    "def": d(mechanic="moving_block", solution=S2_SOLUTION, par=16.0, deaths=(5, 16),
             goal="One small spike in the middle of the floor. That is all there is to see of it.",
             tags=["bait", "reading", "timing", "keep_moving"]),
    "name": "The Tip",
    "map": [
        ("R1", "R29-2-1, -2: the spike is the tip of a pyramid eleven cells wide: it rises out of the floor when he comes near, the room trembling, and hangs in the air", ["Tip", "Step1", "Step2", "Step3", "Step4", "Step5", "Step6"], "RETAINED"),
        ("R2", "R29-2-3: every step has a spike of its own; the pyramid itself is solid and carries him", STEP_TEETH, "RETAINED"),
        ("R3", "R29-2-4: under it the whole underside grows teeth: no more jumping there", ["Under"], "RETAINED"),
        ("R4", "R29-2-5: a second later it comes down, wherever he is, faster than he can run through", ["Step1"], "RETAINED"),
        ("R5", "R29-2-6: once it stands, the spikes on its steps go in and the way is over the top", STEP_TEETH, "RETAINED"),
        ("R6", "R29-2-7: they come back behind him, step by step, while he runs down the other side", ["Past"] + ["Wave%d" % (i + 1) for i in range(11)], "RETAINED"),
        ("R7", "R29-2-8, -9: the open edges kill, and every life starts from nothing", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A29-2-1: where it comes down the floor beside it grows teeth for a second: standing at its edge is too close", ["FootRight", "FootLeft"], "ADDED"),
        ("A2", "A29-2-2: the wave does not end at the foot: it runs on along the floor to the door", ["WaveOn"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 300"], ["Step1"]),
        ("jump on as it rises", ["dir l", "to 800", "jump 2", "wait 100"], ["Step1"]),
        ("leave on the right", ["dir r", "wait 100"], []),
        ("jump under it", S2_LURE + ["jump 2", "wait 60"], ["Under"]),
        ("run through under it", S2_LURE[:-3] + ["dir l", "wait 150"], ["Under", "Step1"]),
        ("wait at its edge", S2_LURE + ["dir r", "to 930", "dir 0", "wait 120"], ["FootRight"]),
        ("climb at once", S2_LURE + ["dir r", "to 1010", "dir 0", "wait 45", "dir l", "to 930", "jump 2", "wait 90"], ["Step1"]),
        ("rest on the last steps", S2_LURE + S2_OUT + S2_CLIMB + ["dir l", "to 420", "dir 0", "wait 120"], ["Past"]),
        ("rest at the foot", S2_LURE + S2_OUT + S2_CLIMB + ["dir l", "to 330", "dir 0", "wait 120"], ["WaveOn"]),
    ],
    "why": "In the reference he may stand right beside the falling pyramid, and once he is down on the far side nothing follows him; its owner stopped there for half a second.",
    "decisions": [
        "UNKNOWN: what starts the wave (place, the landing on the step, or a clock) → the place: his way down the far side; a slow climb is not punished",
        "UNKNOWN: whether the lines count for a Nib in the air → yes",
        "UNKNOWN: whether the underside hurts without its teeth → no",
        "The first step is 60 pt high in the reference, more than its own free jump; ours stands with half its teeth in the floor: 54 pt",
        "The trembling is 1.5 pt, as the owner chose for 027·4 and 027·5 (the reference shakes by about 6)",
    ],
}

# ---- 029·3 It Comes Back: the spike comes at him, sinks and comes back from behind; there is a ceiling nobody can see ------------
S3_F = 480.0
Y3 = S3_F - 6
CELLS = list(range(96, 1200, 48))

S3_TRIGGER = ["dir r", "to 500"]
S3_BACK = ["dir l", "to 120", "dir r", "to 150", "dir 0"]
S3_WAIT = ["wait 84"]
S3_RUN = ["dir r", "clear 300"]
S3_SOLUTION = S3_TRIGGER + S3_BACK + S3_WAIT + S3_RUN

STAGE3 = {
    "spawn": v(72, S3_F), "kill_y": KILL_Y, "props": props(S3_F),
    "solids": [r(0, S3_F, 1296, 48)],
    "nodes": [
        tooth("Spike", 648, S3_F, trigger_rect=r(453, 380, 820, 100), zone_require="grounded",
              steps=[{"to": v(216, Y3), "speed": 150.0}, {"out": False, "time": 0.2}]),
        tooth("Again", -40, S3_F, start_hidden=True,
              steps=[{"out": True, "time": 0.02}, {"to": v(1340, Y3), "speed": 371.0}, {"out": False, "time": 0.05}], **follow("Spike", 4.53)),
    ] + [
        trap("Lid%d" % (i + 1), "hidden_platform", dict({"platform_rect": r(x, 384, 48, 48), "reveal": 3, "action": 3, "blink_count": 0,
                                                         "audio_cue": Sn("none")}, **follow("Spike"))) for i, x in enumerate(CELLS)
    ] + [
        teeth("Corner", 8, S3_F, 3, trigger_rect=r(8, 440, 60, 40), zone_require="grounded", trigger_delay=0.7, **armed("Spike")),
        tooth("Peek", 216, S3_F, start_hidden=True, steps=[{"out": True, "time": 0.05}, {"wait": 0.08, "out": False, "time": 0.05}], **follow("Spike", 3.15)),
        ("exit", "Exit", {"position": v(1224, S3_F)}),
    ],
    "def": d(mechanic="spike_runner", solution=S3_SOLUTION, par=10.0, deaths=(6, 20),
             goal="One spike comes along the floor, slowly. He has jumped a hundred of them.",
             tags=["chase", "bait", "timing", "memory"]),
    "name": "It Comes Back",
    "map": [
        ("R1", "R29-3-1: the spike comes at him, always along the same way, whatever he does", ["Spike"], "RETAINED"),
        ("R2", "R29-3-4, -5: from then on there is a ceiling over the whole way that shows itself only where his head has hit it: no jump gets over the spike", ["Lid%d" % (i + 1) for i in range(len(CELLS))], "RETAINED"),
        ("R3", "R29-3-2: it stops short of the end and sinks", ["Spike"], "RETAINED"),
        ("R4", "R29-3-3: it comes back from behind, much faster than he runs, over the whole floor", ["Again"], "RETAINED"),
        ("R5", "R29-3-7, -8: the open edges kill, and every life starts from nothing", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A29-3-1: the far corner, where he would wait for it to go, grows teeth when he rests there", ["Corner"], "ADDED"),
        ("A2", "A29-3-2: a moment after it has sunk it puts its head out once more, in the same place: whoever runs at once meets it", ["Peek"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 200"], ["Spike"]),
        ("jump over it", S3_TRIGGER + ["jump 2", "grounded", "to 560", "jump 2", "wait 60"], ["Spike", "Lid1"]),
        ("stand and wait", S3_TRIGGER + ["dir 0", "wait 200"], ["Spike"]),
        ("leave on the left", ["dir l", "wait 100"], []),
        ("wait in the corner", S3_TRIGGER + ["dir l", "to 50", "dir 0", "wait 200"], ["Corner"]),
        ("take his time", S3_TRIGGER + S3_BACK + S3_WAIT + ["wait 90", "dir r", "wait 300"], ["Again"]),
        ("run as soon as it is gone", S3_TRIGGER + S3_BACK + ["wait 64", "dir r", "wait 60"], ["Peek"]),
        ("stop on the way", S3_TRIGGER + S3_BACK + S3_WAIT + ["dir r", "to 900", "dir 0", "wait 200"], ["Again"]),
    ],
    "why": "The reference lets him rest in the corner and run the moment the spike has sunk; ours takes the corner away, and the spike looks out once more.",
    "decisions": [
        "UNKNOWN: whether the ceiling is a row of cells or made over him → a fixed row on the 48 pt grid, there as soon as the spike moves",
        "UNKNOWN: whether the line counts in the air → no, at the next landing: a cell must not appear around his head",
        "UNKNOWN: the cells the owner never touched → they are there too",
        "UNKNOWN: whether the spike comes a third time → no",
        "From where he waits (48 pt beside the place where it sinks) the moment to run is about 0.4 s long (25 frames)",
    ],
}

# ---- 029·4 Five Floors: down through five floors, a saw on every one of them behind him ------------------------------------------------
S4_F = [144.0, 240.0, 336.0, 432.0, 576.0]
WALL_L, WALL_R = 48.0, 1248.0
H_RIGHT, H_LEFT, H_END = 912, 336, 1200       # the left edges of the holes (48 wide)
SAW_R = 50.0
NUB_L, NUB_H, OUT = 24, 12, 6                 # the one switch size (021·5; owner, 2026-12-23)


def wheel(name, floor, way, speed, **kw):
    """The saw of one floor: out of one wall, along the floor, into the other one."""
    a, b = WALL_L - SAW_R, WALL_R + SAW_R
    x0, x1 = (a, b) if way > 0 else (b, a)
    return saw(name, v(x0, floor - 24), SAW_R, start_hidden=True, behind_terrain=True, hazard_inset=8.0,
               steps=[{"to": v(x1, floor - 24), "speed": float(speed), "hide": True}], **kw)


def drop(name, x, floor):
    """He has fallen into the hole at x."""
    return switch(name, r(x + 4, floor + 12, 40, 30))


def riser(name, x, up, **kw):
    return block(name, r(x, 576, 48, 48), start_hidden=True, trigger_rect=left_of(x + 24 + 182, 480, 96), steps=[{"to": v(0, -up), "speed": 300.0}], **kw)


S4_1 = ["dir r", "to 930", "wait 8"]
S4_2A = ["dir l", "to 700", "dir 0"]
S4_2B = ["wait 34"]
S4_2C = ["dir l", "to 366", "wait 8"]
S4_3 = ["dir r", "to 930", "wait 8"]
S4_4 = ["dir r", "to 1222", "wait 30", "grounded"]
S4_5 = ["dir l", "to 922", "jump 2", "grounded", "to 682", "jump 2", "grounded"]
S4_6 = ["to 262", "jump 2", "grounded", "clear 200"]
S4_SOLUTION = S4_1 + S4_2A + S4_2B + S4_2C + S4_3 + S4_4 + S4_5 + S4_6

STAGE4 = {
    "spawn": v(216, S4_F[0]), "kill_y": KILL_Y, "props": ref_props(576.0),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720),
               r(48, 144, 864, 48), r(960, 144, 288, 48), r(48, 240, 288, 48), r(384, 240, 864, 48),
               r(48, 336, 864, 48), r(960, 336, 288, 48), r(48, 432, 288, 48), r(384, 432, 816, 48), r(48, 576, 1200, 144)],
    "nodes": [
        trap("FakeHole", "hidden_platform", {"platform_rect": r(H_LEFT, 432, 48, 48), "reveal": 0, "blink_count": 0}),
        block("Trapdoor", r(H_END, 432, 48, 48), steps=[{"to": v(48, 0), "speed": 300.0}], **follow("Button", 0.0, "step_started", 2)),
        drop("Drop1", H_RIGHT, 144), drop("Drop2", H_LEFT, 240), drop("Drop3", H_RIGHT, 336),
        block("Button", r(1248, 396, NUB_H, NUB_L), solid=False, nub=True, nub_base=v(1, 0), start_hidden=True, hold_in_turn=True,
              hold_triggers=[r(1220, 384, 28, 48)],
              steps=[{"to": v(-NUB_H, 0), "time": 0.04}, {"hold": 0, "to": v(OUT - NUB_H, 0), "time": 0.05}], **follow("Drop3", 0.70)),
        teeth("Pause", 608, 240, 1, trigger_rect=left_of(740, 192, 48), up_time=0.75),
        riser("Block1", 816, 48), riser("Block2", 576, 48), riser("Block3", 336, 96),
        wheel("Saw1", 144, 1, 600, trigger_rect=right_of(428, 0, 144), trigger_delay=0.865),
        wheel("Saw2", 240, -1, 600, **follow("Drop1", 2.21)),
        wheel("Saw3", 336, 1, 600, **follow("Drop2", 2.19)),
        wheel("Saw4", 432, -1, 900, **follow("Drop3", 2.13)),
        wheel("Saw5", 576, -1, 300, **follow("Block1", 2.22)),
        tooth("Doorman", 72, 576.0, start_hidden=True, trigger_rect=left_of(400, 480, 96),
              steps=[{"out": True, "time": 0.06}, {"to": v(480, 570), "speed": 170.0}, {"out": False, "time": 0.06}]),
        ("exit", "Exit", {"position": v(120, 576)}),
    ],
    "def": d(mechanic="saw_blade", naive_dies=False, solution=S4_SOLUTION,   # towards the door = into the left wall of the first floor
             par=20.0, deaths=(6, 18),
             goal="Down, down, down. Do not stop, and do not always take the hole he can see.",
             tags=["chase", "disguise", "switch", "keep_moving", "memory"]),
    "name": "Five Floors",
    "map": [
        ("R1", "R29-4-1, -6: he is on his way when a saw as high as a floor comes out of the wall behind him, more than twice as fast as he runs", ["Saw1"], "RETAINED"),
        ("R2", "R29-4-2, -3: every floor has its own saw; it comes a good two seconds after he has dropped in", ["Drop1", "Saw2", "Drop2", "Saw3"], "RETAINED"),
        ("R3", "R29-4-7: the hole in the fourth floor is only drawn: he walks across it", ["FakeHole"], "RETAINED"),
        ("R4", "R29-4-8, -9: the way on is at the other end: a button that comes out of the wall behind his back opens the floor", ["Drop3", "Button", "Trapdoor"], "RETAINED"),
        ("R5", "R29-4-4: and the saw of that floor is the fastest: there is no time to see both ends", ["Saw4"], "RETAINED"),
        ("R6", "R29-4-10, -11: on the last floor blocks shoot up right in front of him", ["Block1", "Block2"], "RETAINED"),
        ("R7", "R29-4-12: the third one does not stop, it sticks to the ceiling: whoever jumps it as the others hits it with his head", ["Block3"], "RETAINED"),
        ("R8", "R29-4-5: the last saw is slow and runs through everything", ["Saw5"], "RETAINED"),
        ("A1", "A29-4-1: on the second floor one small spike comes up in front of him for a moment: here he has to stop, with the saw on its way", ["Pause"], "ADDED"),
        ("A2", "A29-4-2: under the last block he thinks he is through: one small spike comes at him from the door", ["Doorman"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 400"], ["Saw2"]),
        ("stop on the first floor", ["dir r", "to 600", "dir 0", "wait 200"], ["Saw1"]),
        ("run through the second floor", S4_1 + ["dir l", "wait 200"], ["Pause"]),
        ("wait too long for the small spike", S4_1 + S4_2A + ["wait 160"], ["Saw2"]),
        ("rest on the third floor", S4_1 + S4_2A + S4_2B + S4_2C + ["dir r", "to 500", "dir 0", "wait 200"], ["Saw3"]),
        ("go for the hole he can see", S4_1 + S4_2A + S4_2B + S4_2C + S4_3 + ["dir l", "wait 300"], ["Saw4"]),
        ("go back to the button", S4_1 + S4_2A + S4_2B + S4_2C + S4_3 + ["dir l", "to 700", "dir r", "wait 200"], ["Saw4"]),
        ("stop in front of the blocks", S4_1 + S4_2A + S4_2B + S4_2C + S4_3 + S4_4 + ["dir l", "to 1000", "dir 0", "wait 300"], ["Block1", "Saw5"]),
        ("jump the third block too", S4_SOLUTION[:-4] + ["to 442", "jump 2", "wait 20", "dir 0", "wait 300"], ["Block3", "Saw5"]),
        ("walk to the door", S4_SOLUTION[:-4] + ["dir l", "wait 200"], ["Doorman"]),
    ],
    "why": "In the reference a player who keeps running never meets anything on the first three floors, and after the third block the way to the door is free.",
    "decisions": [
        "UNKNOWN: what starts the second, third and fourth saw → his fall through the hole (the measured times fit within 0.02 s)",
        "UNKNOWN: what happens when he stops on a floor → its saw comes all the same",
        "UNKNOWN: whether the fourth hole is only drawn from the start → yes, from the start",
        "UNKNOWN: whether a rising block hurts → no",
        "UNKNOWN: whether the door can be entered from the right → yes, as every door of this game",
        "The saw kills with a radius of 42 of its 50 (the reference about 38)",
    ],
}

# ---- 029·5 The Wall Turns: five squares, one after the other, and a wall of spikes that turns round at every one of them ------------------
SQ = 40                                       # the one square of 016·3 and 021·4 (owner, 2026-12-22), 4 pt over its line
FLY = 0.65
SQUARES = ["Square%d" % (i + 1) for i in range(5)]


def line(name, x, y, w):
    return ("oneway", name, {"rect": r(x, y, w, 12)})


def tile(name, x, y, **kw):
    """One piece of a line that gives way: drawn like the rest."""
    return trap(name, "hidden_platform", dict({"platform_rect": r(x, y, 48, 12), "one_way": True, "reveal": 2, "line_look": True,
                                               "action": 1, "blink_count": 0}, **kw))


def square(name, cx, cy, feet, **kw):
    return trap(name, "teleporter", dict({"tile_rect": r(cx - SQ / 2, cy - SQ / 2, SQ, SQ), "block_look": True, "travel_time": FLY, "exit_feet": v(*feet)}, **kw))


S5_1 = ["dir r", "to 1118", "jump 2", "wait 20", "dir 0", "wait 30", "grounded"]
S5_2 = ["dir l", "to 170", "wait 14"]
S5_3 = ["dir r", "wait 40", "to 970", "wait 58"]
S5_4 = ["to 228", "jump 2", "grounded", "wait 24", "dir 0", "wait 40", "grounded"]        # over the gap, up to the small line
S5_DODGE = ["wait 30", "dir r", "to 1069", "dir 0", "wait 18", "dir l", "wait 26", "dir r", "wait 45"]     # the last square dodges; down into the third
S5_LEFT = ["dir l", "to 994", "dir 0", "wait 60", "grounded"]
S5_FAST = ["dir r", "to 1069", "dir 0", "wait 6", "dir l", "wait 36", "dir 0", "wait 34", "grounded"]   # caught while it slides
S5_6 = ["dir l", "to 285", "jump 2", "grounded", "clear 200"]
S5_SOLUTION = S5_1 + S5_2 + S5_3 + S5_4 + S5_DODGE + S5_4 + S5_LEFT + S5_6

STAGE5 = {
    "spawn": v(888, 576), "kill_y": KILL_Y, "props": props(576.0),
    "solids": [r(0, 144, 144, 48), r(0, 576, 144, 144), r(1152, 576, 144, 144)],
    "nodes": [
        line("TopLeftA", 144, 144, 96), tile("LastGap", 240, 144, trigger_rect=left_of(332, 100, 44)), line("TopLeftB", 288, 144, 192),
        line("MidLeftA", 96, 336, 192), tile("Gap", 288, 336, **follow("Square3", FLY, "used")), line("MidLeftB", 336, 336, 96),
        line("LowLeft", 144, 576, 288), line("TopRight", 1008, 144, 48), line("MidRight", 768, 432, 288), line("LowRight", 864, 576, 288),
        square("Square1", 1176, 552, (408, 522), uses_to_fire=0, approach_rect=right_of(1104, 480, 96), steps=[{"on": "approach", "to": v(0, -48), "time": 0.08}]),
        square("Square2", 120, 552, (792, 138)),
        square("Square3", 1032, 408, (120, 234)),
        square("Square4", 408, 312, (1032, 90)),
        square("Square5", 1080, 264, (360, 90), uses_to_fire=0, approach_rect=r(1062, 180, 48, 40), steps=[{"on": "approach", "to": v(-96, 0), "time": 0.16}]),
        trap("Base", "control_rule", {"show_cue": False}),
        trap("Slow", "control_rule", dict({"apply_base": False, "show_cue": False, "fire_reverse": 2, "fire_run_speed": 105.0}, **follow("Square5", 0.73, "used"))),
        ("exit", "Exit", {"position": v(120, 144)}),
        trap("Wall", "spike_wall", {"center_x": 648.0, "speed": 144.0, "trigger_rect": right_of(904, 400, 176), "turn_with": [Path("../" + s) for s in SQUARES]}),
    ],
    "def": d(mechanic="spike_wall", solution=S5_SOLUTION, par=20.0, deaths=(8, 26),
             goal="Five squares, each takes him to the next line. Something else is on its way too, and it turns when he does.",
             tags=["chase", "reading", "reverse", "keep_moving", "memory"]),
    "name": "The Wall Turns",
    "map": [
        ("R1", "R29-5-1, -3: a wall of spikes as high as the room starts with his first step to the right; nothing shelters from it", ["Wall"], "RETAINED"),
        ("R2", "R29-5-4, -5: five squares, one after the other, take him to pieces and put him together over the next line", SQUARES, "RETAINED"),
        ("R3", "R29-5-2: every square turns the wall round: he goes on, and it comes from the other side", ["Wall"], "RETAINED"),
        ("R4", "R29-5-6: a piece of the third line is gone the moment he arrives", ["Gap"], "RETAINED"),
        ("R5", "R29-5-7: the last square dodges when he drops down beside it, to where he would have been on the other side", ["Square5"], "RETAINED"),
        ("R6", "R29-5-8: on the last line Left is Right, and he is slow", ["Base", "Slow"], "RETAINED"),
        ("R7", "R29-5-9, -10: below there is nothing, the sides kill, and every life starts from nothing", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A29-5-1: the first square jumps up when he comes: whoever runs into it runs under it and out of the room", ["Square1"], "ADDED"),
        ("A2", "A29-5-2: the last line loses a piece too, in front of his feet: a jump with the buttons the wrong way round", ["LastGap"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 200"], ["Square1"]),
        ("leave on the left", ["dir l", "wait 100"], []),
        ("think about it on the first line", ["dir r", "to 960", "dir 0", "wait 200"], ["Wall"]),
        ("stand where the first square puts him", S5_1 + ["wait 200"], ["Wall"]),
        ("keep running to the right", S5_1 + ["dir r", "wait 100"], ["Square1"]),
        ("stand where the second square puts him", S5_1 + S5_2 + ["wait 40", "dir 0", "wait 120"], ["Square2", "Wall"]),
        ("run on along the third line", S5_1 + S5_2 + S5_3 + ["dir r", "wait 200"], ["Gap"]),
        ("wait for the last square to come back", S5_1 + S5_2 + S5_3 + S5_4 + ["dir r", "to 1069", "dir 0", "wait 10", "dir l", "grounded", "dir 0", "wait 240"], ["Square5", "Wall"]),
        ("rest on the small line", S5_1 + S5_2 + S5_3 + S5_4 + ["wait 400"], ["Wall"]),
        ("press Left on the last line", S5_SOLUTION[:-5] + ["press l", "wait 300"], ["Slow"]),
        ("walk to the door without a jump", S5_SOLUTION[:-5] + ["dir l", "wait 300"], ["LastGap"]),
    ],
    "why": "The reference's first square stands still and its last line is whole.",
    "decisions": [
        "UNKNOWN: what the wall does at the sides of the room → it goes on, out of the room and back at the next square",
        "UNKNOWN: whether he can jump up through the lines → yes, as through every dashed line of this game",
        "UNKNOWN: whether Jump works on the last line → yes, as always",
        "UNKNOWN: whether the buttons stay the wrong way round if he falls off the last line → yes, until the life ends",
        "UNKNOWN: the right side → it kills, as the left one",
        "The squares are the common ones (40 × 40, as in 016·3 and 021·4; owner, 2026-12-22), the size of the reference's",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
