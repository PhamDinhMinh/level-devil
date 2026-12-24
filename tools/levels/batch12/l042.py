# Level 042 · Good Company (D7). Batch 12 — built without a stop at the design gate (owner, 2026-12-23; built 2026-12-24), not in production.
# Research: docs/research/batch12_l42_measured.md (authoritative). The level's idea: a small block with eyes walks through the room (Walker). For four
# stages it is a step, a clock and a presser of buttons; in the fifth it kills. Rooms are mirrored left to right (x = 1288 − play x).
# Speeds, times and lines are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Good Company",
    "reference": "reference L42",
    "goal": "Somebody small is coming along. He means no harm.",
    "tags": ["companion", "switch", "timing", "reading"],
    "world": 3,
}

KILL_Y = 760.0
SMALL = 42.0            # the walker, as wide as high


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
    return dict({"difficulty": 7, "naive_dies": True, "mechanic": "walker"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


def paths(*names):
    return [Path("../" + n) for n in names]


def walker(name, x, y, **kw):
    """The small one, its middle at x, its feet at y."""
    return trap(name, "walker", dict({"rect": r(x - SMALL / 2, y - SMALL, SMALL, SMALL)}, **kw))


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


# The bot's ways to the door (the wrong ways below start with parts of them).
S1_RUN = f("to 118|dir 0|wait 10|jump 12|grounded|dir r|jump 14|to 1128|jump 14|to 1180|dir l|wait 4|jump 14|to 355|dir 0|jump 14|grounded",
      "wait 60|dir l|clear")

S2_RUN = f("wait 5|jump 14|grounded|jump 14|grounded|jump 14|grounded|jump 14|grounded|to 230|to 500|grounded|to 835|jump 14|to 975|dir l",
      "wait 2|grounded|to 463|dir 0|jump 14|grounded|jump 14|grounded|jump 14|grounded|jump 14|grounded|jump 14|grounded|jump 14",
      "grounded|to 230|to 463|dir 0|wait 20|jump 14|grounded|jump 14|grounded|to 500|dir 0|grounded|dir l|jump 14|to 408|dir 0",
      "wait 25|dir l|clear")

S3_RUN = f("to 1060|jump 14|aim 956|dir l|jump 14|aim 890|dir l|jump 14|aim 832|dir l|jump 14|aim 775|dir l|jump 14|aim 715|dir l|jump 14",
      "grounded|wait 4|jump 14|grounded|to 469|dir 0|wait 85|dir l|jump 14|clear")

S4_RUN = f("to 720|jump 14|grounded|dir 0|see Lift 470 l|dir l|jump 14|grounded|to 372|to 418|dir 0|see Lift 500 r|dir r|jump 14|aim 540",
      "dir 0|see Lift 765 r|to 828|dir 0|jump 14|grounded|jump 14|dir r|grounded|to 922|to 880|dir 0|see Lift 745 l|to 780|grounded",
      "dir 0|see Lift 535 l|to 462|dir 0|jump 14|grounded|dir l|jump 14|to 374|to 420|dir 0|see Lift 550 r|to 460|grounded|dir 0",
      "see Lift 740 r|to 836|dir 0|jump 14|grounded|jump 14|dir r|grounded|to 922|to 880|dir 0|see Lift 640 r|see Lift 730 l|dir l",
      "wait 25|grounded|dir 0|see Lift 620 l|to 462|dir 0|jump 14|grounded|dir l|jump 14|to 374|to 500|grounded|dir 0|see Lift 640 r",
      "to 834|dir 0|jump 14|grounded|dir r|jump 14|grounded|to 922|to 470|jump 14|grounded|jump 14|dir l|clear")

S5_RUN = f("to 540|jump 6|to 690|jump 14|grounded|to 1165|dir 0|grounded|dir r|wait 6|dir 0|wait 326|to 1125|jump 14|grounded|to 125|dir 0",
      "grounded|to 420|dir 0|wait 70|jump 4|to 124|dir 0|wait 3|jump 4|dir r|wait 14|grounded|to 1118|dir 0|grounded|dir r|clear")


def upto(run, cmd, count=1):
    """The way up to and with the count-th `cmd`."""
    at = -1
    for _ in range(count):
        at = run.index(cmd, at + 1)
    return run[:at + 1]


# ---- 042·1 After You ----------------------------------------------------------------------------------------------------------------------
# Three corridors in a zigzag. The step up is 96: only from the walker's head. The walker in turn wants the button at the right end.
STAGE1 = {
    "spawn": v(741, 480), "kill_y": KILL_Y, "props": props(480),
    "solids": [r(0, 0, 624, 144), r(672, 0, 624, 144), r(624, 0, 48, 48), r(0, 144, 240, 192), r(240, 288, 48, 48), r(1248, 144, 48, 192),
               r(1152, 336, 144, 384), r(144, 384, 1008, 48), r(1008, 432, 144, 48), r(0, 336, 48, 144), r(0, 480, 1152, 240)],
    "nodes": [
        trap("Go", "first_input", {"support_only": True}),
        line("Run1", 373, 1, (330, 390)),
        line("Run2", 969, -1, (140, 292)),
        on_wall("Low", 1008, 456, r(990, 434, 18, 44)),
        on_wall("High", 1248, 312, r(1232, 290, 16, 44)),
        walker("One", 363, 480, dir=1, speed=96.0, push_along=188.0, carry=False, shove=0.0, pace_with=paths("Run1"), pace_speeds=[225.0], presses=paths("Low"),
               **follow("Go")),
        teeth("MidTeeth", 144, 384, 42, **follow("Low", 0.03)),
        teeth("LowTeeth", 48, 480, 40, **follow("Low", 0.1)),
        block("Hatch", r(624, 96, 48, 48), steps=[{"to": v(48, 0), "time": 0.07}], **follow("Low")),
        walker("Two", 648, 96, dir=1, speed=96.0, push_against=115.0, carry=False, shove=12.0, pace_with=paths("Run2"), pace_speeds=[255.0], presses=paths("High"),
               **follow("Low", 0.1)),
        goes("SlabR", (720, 288, 384, 48), 1, 195.0, **follow("High")),
        goes("SlabL", (288, 288, 384, 48), -1, 195.0, **follow("High")),
        block("SlabMid", r(672, 288, 48, 48), carry_x=False, behind_terrain=False, steps=[{"wait": 2.97, "to": v(0, 0), "size": v(2, 2), "center": True, "time": 0.45, "hide": True}], **follow("High")),
        teeth("PocketTeeth", 1152, 336, 4, **follow("Low", 1.3)),
        teeth("DoorTeeth", 288, 288, 2, up_time=1.1, trigger_rect=r(240, 150, 400, 96), zone_require="airborne", armed_by=Path("../Run2"), trigger_delay=0.15),
        ("exit", "Exit", {"position": v(264, 288)}),
    ],
    "def": d(naive_dies=False, solution=S1_RUN, par=22.0, deaths=(8, 20), goal="He is a step. He also has plans.", tags=["companion", "switch", "timing", "pushable"]),
    "name": "After You",
    "map": [
        ("R1", "R42-1-1, -2: the small one sets off with his first step. The step up is 96, a jump is 60: only from its head, and only in the shaft", ["Go", "One"], "RETAINED"),
        ("R2", "R42-1-3: it begins to run when he has got past the middle of the corridor above it", ["Run1"], "RETAINED"),
        ("R3", "R42-1-4, -5: whoever presses the lower button, both floors grow teeth for good. Now he has to be in the pocket", ["Low", "MidTeeth", "LowTeeth"], "RETAINED"),
        ("R4", "R42-1-6, -7: a second one drops out of its niche and starts to run as soon as he comes near", ["Hatch", "Two", "Run2"], "RETAINED"),
        ("R5", "R42-1-8, -9: it wants the upper button, and that takes the floor away from both ends", ["High", "SlabL", "SlabMid", "SlabR"], "RETAINED"),
        ("R6", "R42-1-10: the door", ["Exit"], "RETAINED"),
        ("A1", "A42-1-1: the pocket saves him for a second only, then it has teeth too", ["PocketTeeth"], "ADDED"),
        ("A2", "A42-1-2: who jumps over the second one near the door finds teeth before the door for a second: wait, then go", ["DoorTeeth"], "ADDED"),
    ],
    "wrong": [
        ("run to the right and press the button himself", f("dir r|wait 200"), ["LowTeeth"]),
        ("wait in the middle corridor", upto(S1_RUN, "jump 14") + f("to 1090|dir 0|wait 200"), ["MidTeeth"]),
        ("rest in the pocket", upto(S1_RUN, "to 1180") + f("dir 0|wait 200"), ["PocketTeeth"]),
        ("jump over the second one and run for the door", upto(S1_RUN, "jump 14", 3) + f("to 420|jump 14|dir l|wait 60"), ["DoorTeeth"]),
        ("let the second one go by too early", upto(S1_RUN, "jump 14", 3) + f("to 880|jump 14|to 860|dir 0|wait 400"), ["SlabL"]),
    ],
    "views": {"frames": [440, 700]},
    "why": "In the reference the pocket is a safe place and nothing happens any more once the second one is past. Ours gives him a second in the pocket and one more thing to wait for before the door.",
    "decisions": [
        "UNKNOWN: whether the second one runs because of his place or of the distance -> his place (one life only)",
        "The second one can be let go anywhere left of about x 650; the reference shows one case, right in front of the door",
    ],
}

# ---- 042·2 Slowly, Slowly -----------------------------------------------------------------------------------------------------------------
# The walker is the clock. Every button of his makes it quicker.
S2_STEP = [472, 432, 384, 336]


def S2_step(name, y, src):
    return trap(name, "hidden_platform", dict({"platform_rect": r(432, y, 48, 12), "one_way": True, "reveal": 2, "line_look": True, "action": 3, "blink_count": 0,
                                               "carry": False, "audio_cue": Sn("none")}, **follow(src, 0.94)))


def S2_gate(n, x, src, **kw):
    return block("Gate%d" % n, r(x, 432, 24, 96), steps=[{"to": v(0, -96), "speed": 150.0}], **dict(follow(src), **kw))


STAGE2 = {
    "spawn": v(455, 528), "kill_y": KILL_Y, "props": props(528),
    "solids": [r(0, 0, 192, 720), r(1104, 0, 192, 720), r(192, 144, 240, 48), r(192, 240, 240, 48), r(192, 336, 240, 48), r(336, 384, 96, 48), r(192, 528, 336, 192)],
    "nodes": [("oneway", "Step%d" % (i + 1), {"rect": r(432, y, 48, 12)}) for i, y in enumerate(S2_STEP)] + [
        on_floor("First", 216, 336, r(192, 300, 48, 36)),
        S2_gate(1, 408, "First"),
        S2_step("Step5", 284, "First"), S2_step("Step6", 240, "First"),
        on_floor("Second", 216, 240, r(192, 204, 48, 36)),
        S2_gate(2, 372, "Second"),
        S2_step("Step7", 186, "Second"), S2_step("Step8", 144, "Second"),
        on_floor("Third", 216, 144, r(192, 108, 48, 36)),
        on_floor("End", 1080, 528, r(1055, 480, 48, 48), **follow("Third")),
        walker("Clock", 554, 528, dir=1, speed=57.0, push_along=172.0, max_fall=90.0, pace_with=paths("First", "Second", "Stop"), pace_speeds=[75.0, 93.0, 0.0],
               pace_push=[168.0, 168.0, 168.0], pace_hop=14.0, presses=paths("End"), trigger_rect=r(431, 480, 48, 48), zone_on_exit=True),
        goes("Floor", (528, 528, 576, 192), 1, 600.0, **follow("End")),
        block("Wall", r(144, 0, 48, 528), steps=[{"to": v(336, 0), "speed": 364.0}], **follow("End")),
        block("Real", r(396, 528, 24, 12), solid=False, nub=True, nub_base=v(0, 1), start_hidden=True, hold_in_turn=True, hold_triggers=[r(396, 496, 30, 32)],
              trigger_rect=r(396, 40, 110, 56), steps=[{"to": v(0, -12), "time": 0.07}, {"hold": 0, "to": v(0, -6), "time": 0.03}]),
        line("Stop", -999, **follow("Real", 0.0, "step_started", 2)),
        block("Gate3", r(336, 432, 24, 96), crush=True, loop=True, steps=[{"to": v(0, -96), "speed": 150.0}, {"wait": 0.25, "to": v(0, 0), "speed": 600.0}, {"wait": 0.8, "to": v(0, 0), "time": 0.01}],
              **follow("Stop")),
        teeth("FootTeeth", 432, 528, 2, **follow("Real", 0.4)),
        ("exit", "Exit", {"position": v(264, 528)}),
    ],
    "def": d(naive_dies=False, solution=S2_RUN, par=20.0, deaths=(8, 20), goal="He is in no hurry. You are.", tags=["companion", "switch", "timing", "vertical"]),
    "name": "Slowly, Slowly",
    "map": [
        ("R1", "R42-2-1, -5, -6: the small one sets off when he leaves his place. It can be pushed back and jumped over", ["Clock"], "RETAINED"),
        ("R2", "R42-2-2, -3, -4, -7: a button opens a gate, brings two more steps after 0.94 s, and makes the small one quicker", ["First", "Second", "Gate1", "Gate2", "Step5", "Step6", "Step7", "Step8"], "RETAINED"),
        ("R3", "R42-2-9: the third button is false", ["Third"], "RETAINED"),
        ("R4", "R42-2-10, -11, -12: the button at the end, his foot or the small one's: the floor goes and a wall comes", ["End", "Floor", "Wall"], "RETAINED"),
        ("R5", "R42-2-8, -13: the real third button comes out down in the gateway when he looks over the top ledge; it opens the last gate and stops the small one", ["Real", "Stop", "Gate3"], "RETAINED"),
        ("R6", "The door behind the gates", ["Exit"], "RETAINED"),
        ("A1", "A42-2-1: with the real button teeth come out at the foot of the steps: he has to land beyond them and jump back in", ["FootTeeth"], "ADDED"),
        ("A2", "A42-2-2: the last gate falls again a quarter of a second after it is up, and goes on so: under it only when it has just opened", ["Gate3"], "ADDED"),
    ],
    "wrong": [
        ("up and up, never mind the small one", f("wait 5|jump 14|grounded|jump 14|grounded|jump 14|grounded|jump 14|grounded|to 230|to 463|dir 0|wait 25|jump 14|grounded|jump 14|grounded|to 230|to 463|dir 0|wait 400"), ["Floor", "Wall"]),
        ("the third button", upto(S2_RUN, "wait 20") + f("jump 14|grounded|jump 14|grounded|to 230|wait 400"), ["Third"]),
        ("down and straight back to the gates", upto(S2_RUN, "wait 20") + f("jump 14|grounded|jump 14|grounded|to 500|dir 0|grounded|dir l|wait 60"), ["FootTeeth"]),
        ("too long under the last gate", S2_RUN[:-3] + f("wait 60|dir l|wait 60"), ["Gate3"]),
    ],
    "views": {"frames": [470, 905]},
    "why": "In the reference the way from the hidden button to the door is safe. Ours puts teeth where he would land and gives the last gate a will of its own.",
    "decisions": [
        "The last gate opens and falls for ever (0.64 s up, 0.25 s open, 0.8 s down), so nobody is ever shut in",
        "The floor is one piece that is taken away from the right, as in the reference; the wall pushes, it does not kill",
    ],
}

# ---- 042·3 Mind Your Head -----------------------------------------------------------------------------------------------------------------
# A whole row of them, 92 apart, on a slab that leaves as soon as he touches it.
S3_N = 17
S3_GRID = 92            # the reference has 96: over the hollow one a jump would then have to start within 4 frames
S3_HOLLOW = 9


def S3_one(m):
    return walker("W%d" % (m + 1), 1274 - S3_GRID * m, 288, dir=1, speed=66.0, push_against=-1.0, hollow=m == S3_HOLLOW, pace_with=paths("Fast", "Home"), pace_speeds=[126.0, -126.0],
                  **follow("Start"))


STAGE3 = {
    "spawn": v(1175, 192), "kill_y": KILL_Y, "props": props(288, open_sides=True),
    "solids": [r(0, 0, 96, 192), r(0, 192, 240, 48), r(1200, 0, 96, 192), r(1056, 192, 240, 48), r(0, 288, 144, 48), r(0, 336, 96, 384), r(1200, 336, 96, 384)],
    "nodes": [
        line("Start", 1111, -1),
        line("Fast", 681, -1),
        line("Home", 470, -1),
    ] + [S3_one(m) for m in range(S3_N)] + [
        goes("Slab", (144, 288, 1152, 48), 1, 300.0, step={"wait": 0.49}, trigger_rect=r(150, 276, 1140, 12), zone_require="grounded"),
        trap("Exit", "moving_exit", {"anchors": [v(216, 192)], "triggers": [], "door_enter_airborne": True}),
    ],
    "def": d(solution=S3_RUN, par=8.0, deaths=(8, 25), goal="Step on them. They do not mind.", tags=["companion", "precision_jump", "timing", "chase"]),
    "name": "Mind Your Head",
    "map": [
        ("R1", "R42-3-1, -3: a whole row of small ones, 92 apart, sets off when he leaves the ledge", ["Start"] + ["W%d" % (m + 1) for m in range(S3_N) if m != S3_HOLLOW], "RETAINED"),
        ("R2", "R42-3-2: half-way they are twice as quick", ["Fast"], "RETAINED"),
        ("R3", "R42-3-4, -5, -6: his first step on the slab, and half a second later it runs away under him", ["Slab"], "RETAINED"),
        ("R4", "R42-3-12: the door ledge is only reached from a head", ["Exit"], "RETAINED"),
        ("A1", "A42-3-1: one of the row is hollow: he falls through it", ["W%d" % (S3_HOLLOW + 1)], "ADDED"),
        ("A2", "A42-3-2: before the door the whole row turns round while he is in the air: the next head is not where it was going to be", ["Home"], "ADDED"),
    ],
    "wrong": [
        ("down onto the slab and run", f("to 1060|dir l|wait 400"), ["Slab"]),
        ("jump on as if the row went on", upto(S3_RUN, "wait 4") + f("jump 14|grounded|jump 14|grounded|dir 0|wait 300"), ["Home", "Slab"]),
        ("onto the hollow one", upto(S3_RUN, "aim 715") + f("dir l|jump 14|aim 672|dir 0|wait 300"), ["W10"]),
        ("rest on a head", upto(S3_RUN, "aim 956") + f("dir 0|wait 500"), ["Slab"]),
    ],
    "views": {"frames": [150, 262]},
    "why": "In the reference every head carries and the row never changes its mind. Ours has one that does not, and turns round when he counts on it.",
    "decisions": [
        "Seventeen of them, 92 apart; the reference shows 13 to 15 on a grid of 96, which leaves only 4 frames for the jump over the hollow one",
        "The hollow one is the tenth: there they are quick, and one long jump carries over it with 6 frames of room",
        "After the turn they walk home and carry him to the ledge: the last jump is his own",
    ],
}

# ---- 042·4 They Grow Up So Fast -----------------------------------------------------------------------------------------------------------
# A tower. The walker is the lift: one size bigger with every button. At the last one it is Nib who grows.
S4_SIZE = [104, 148, 196, 244, 292, 340]
S4_FLOOR = [480, 384, 336, 288, 240, 192]                     # the ledges with the buttons: left, right, left …
S4_NUBS = ["Nub%d" % n for n in range(1, 7)]


def S4_nub(n):
    y = S4_FLOOR[n - 1]
    x = 360 if n % 2 else 936
    return on_floor("Nub%d" % n, x, y, r(x - 18, y - 36, 36, 36))


def S4_step(n):
    """The step to the next ledge comes out of its slab when button n goes down, and goes back with the next button."""
    top = (S4_FLOOR + [144])[n] + 36
    x, way = (864, -48) if n % 2 else (384, 48)
    p = {"platform_rect": r(x, top, 48, 12), "one_way": True, "reveal": 2, "line_look": True, "behind": True, "action": 2, "linear": True, "carry": False,
         "move_offset": v(way, 0), "move_time": 0.3, "audio_cue": Sn("none")}
    if n < 6:
        p["back_with"] = Path("../Nub%d" % (n + 1))
    return trap("Out%d" % n, "hidden_platform", dict(p, **follow("Nub%d" % n)))


STAGE4 = {
    "spawn": v(932, 528), "kill_y": KILL_Y, "props": props(576),
    "solids": [r(0, 0, 48, 720), r(48, 144, 144, 576), r(240, 144, 48, 576), r(288, 144, 144, 48), r(288, 240, 144, 48), r(288, 336, 144, 48), r(288, 480, 144, 240),
               r(1008, 0, 288, 720), r(864, 192, 144, 48), r(864, 288, 144, 48), r(864, 384, 144, 48), r(864, 528, 144, 192), r(432, 576, 432, 144)],
    "nodes": [
        trap("Go", "first_input", {"support_only": True}),
        walker("Lift", 743, 576, dir=-1, speed=72.0, turns=True, push_against=-1.0, size_with=paths(*S4_NUBS), sizes=[v(s, s) for s in S4_SIZE], **follow("Go")),
    ] + [S4_nub(n) for n in range(1, 7)] + [S4_step(n) for n in range(1, 7)] + [
        teeth("FloorTeeth", 432, 576, 18, **follow("Nub1", 1.0)),
        teeth("LedgeTeeth", 288, 240, 6, **follow("Nub5", 1.0)),
        trap("Growing", "body_dome", dict({"dome_rect": r(60, 600, 0, 0), "custom_scale": v(5.4, 5.4), "delay": 0.0, "grow_time": 7.03}, **follow("Nub6"))),
        block("Ceiling", r(48, 0, 960, 48), behind_terrain=False, steps=[{"to": v(0, -48), "time": 0.27, "hide": True}], **follow("Nub6", 0.97)),
        block("Bar", r(48, 0, 960, 12), solid=False, behind_terrain=False, steps=[]),      # what the teeth hang from; not solid: big as he is, the teeth reach him first
        trap("CeilingTeeth", "hidden_spikes", {"spikes_pos": v(48, 12), "count": 40, "ceiling": True, "up_at_start": True, "up_time": -1.0, "visual_hazard": True, "rides_on": Path("../Bar")}),
        line("Edge", 330, -1, (130, 150), armed_by=Path("../Nub6")),
        block("Gap", r(192, 144, 48, 576), carry_x=False, steps=[{"to": v(0, 580), "time": 0.3, "hide": True}], **follow("Edge")),
        ("exit", "Exit", {"position": v(96, 144)}),
    ],
    "def": d(naive_dies=False, solution=S4_RUN, par=40.0, deaths=(15, 35), goal="He grows with every button. So does the trouble.", tags=["companion", "switch", "vertical", "body"]),
    "name": "They Grow Up So Fast",
    "map": [
        ("R1", "R42-4-1, -2, -3, -4: the small one goes to and fro and carries him", ["Go", "Lift"], "RETAINED"),
        ("R2", "R42-4-5, -6: every button makes it one size bigger and brings the step to the next ledge out; the last step goes back", S4_NUBS + ["Out%d" % n for n in range(1, 7)], "RETAINED"),
        ("R3", "R42-4-7: a second after the first button the floor is all teeth", ["FloorTeeth"], "RETAINED"),
        ("R4", "R42-4-8, -10: at the last button it is he who grows, and does not stop", ["Growing"], "RETAINED"),
        ("R5", "R42-4-9: the ceiling goes up and shows its teeth", ["Ceiling", "CeilingTeeth", "Bar"], "RETAINED"),
        ("R6", "R42-4-11: the door takes him in, big as he is", ["Exit"], "RETAINED"),
        ("A1", "A42-4-1: a second after the fifth button that ledge has teeth: press it only when the big one is near", ["LedgeTeeth"], "ADDED"),
        ("A2", "A42-4-2: a gap opens before him in the last corridor. He is so big that he can walk over it; who jumps meets the ceiling", ["Edge", "Gap"], "ADDED"),
    ],
    "wrong": [
        ("down to the floor after the first button", upto(S4_RUN, "to 372") + f("to 420|dir 0|wait 20|dir r|wait 10|jump 14|grounded|dir 0|wait 100"), ["FloorTeeth"]),
        ("rest beside the fifth button", upto(S4_RUN, "to 374", 2) + f("dir 0|wait 200"), ["LedgeTeeth"]),
        ("jump over the gap", S4_RUN[:-1] + f("to 290|jump 14|wait 60"), ["Gap"]),
        ("too late off the last ledge", upto(S4_RUN, "to 922", 3) + f("dir 0|wait 60|dir l|wait 150|jump 14|wait 60|jump 14|wait 60"), ["Growing"]),
        ("stop in the last corridor", S4_RUN[:-1] + f("to 235|dir 0|wait 200"), ["Growing"]),
    ],
    "views": {"frames": [1470, 1838]},
    "why": "In the reference every ledge is a place to wait and the last corridor is only a matter of time. Ours takes one of the ledges away and tempts him to jump where he must not.",
    "decisions": [
        "The door stands at x 96 instead of 72: he is up to 80 pt wide when he gets there and must be able to stand in it",
        "He goes on growing until he is 194 tall: who has missed the last corridor dies with his next jump, nobody is shut in",
        "The teeth reach him 4.4 s after the last button in the corridor (reference 3.85 s); a clean way takes 3.9 s with our gravity",
    ],
}

# ---- 042·5 Not That One -------------------------------------------------------------------------------------------------------------------
# Three floors, and here they kill. Nothing about them looks different.
S5_GO = 144.0


def S5_cover(name, rect):
    """A wall that is only painted."""
    return block(name, rect, solid=False, behind_terrain=False, in_front=True, steps=[])


STAGE5 = {
    "spawn": v(121, 144), "kill_y": KILL_Y, "props": props(528, open_sides=True),
    "solids": [r(0, 0, 96, 96), r(96, 48, 432, 48), r(1248, 0, 48, 288), r(1248, 336, 48, 192), r(0, 144, 48, 336), r(48, 144, 1104, 48), r(144, 336, 1104, 48), r(0, 528, 1296, 192)],
    "nodes": [
        line("Start1", 134, 1, (90, 150)),
        walker("Upper", 1130, 144, dir=-1, speed=S5_GO, kills=True, **follow("Start1")),
        block("Lid", r(528, 48, 720, 48), behind_terrain=False, trigger_rect=r(530, 96, 622, 48), zone_require="jump", steps=[{"to": v(0, -200), "speed": 600.0, "hide": True}]),
        walker("Middle", 171, 336, dir=1, speed=S5_GO, kills=True, copies=True, copy_until=1001.0, trigger_rect=r(144, 306, 1104, 30), zone_require="grounded",
               pace_with=paths("Past"), pace_speeds=[-200.0]),
        line("Past", 900, -1, (190, 340)),
        walker("Lower", 1083, 528, dir=-1, speed=72.0, kills=True, trigger_rect=r(48, 498, 1200, 30), zone_require="grounded"),
        walker("Late", -24, 528, dir=1, speed=S5_GO, kills=True, pace_with=paths("Knock"), pace_speeds=[-240.0], **follow("Lower", 1.07)),
        block("Plank", r(144, 372, 960, 12), crush=True, hold_in_turn=True, hold_triggers=[r(150, 440, 950, 32)], hold_require="grounded",
              steps=[{"to": v(0, 102), "speed": 160.0}, {"hold": 0, "to": v(0, 6), "speed": 10.5}], **follow("Lower", 1.6)),
        trap("Knock", "control_rule", {"apply_base": False, "show_cue": False, "support_only": True, "trigger_rect": r(156, 484, 936, 44), "zone_require": "jump", "armed_by": Path("../Plank")}),
        S5_cover("CoverA", r(0, 96, 96, 48)), S5_cover("CoverB", r(1248, 288, 48, 48)), S5_cover("CoverC", r(0, 480, 48, 48)),
        ("exit", "Exit", {"position": v(1175, 528)}),
    ],
    "def": d(solution=S5_RUN, par=35.0, deaths=(20, 45), goal="You know him by now.", tags=["companion", "visible_hazard", "timing", "reading"]),
    "name": "Not That One",
    "map": [
        ("R1", "R42-5-1, -2, -4: the small one comes towards him, and here it kills", ["Start1", "Upper"], "RETAINED"),
        ("R2", "R42-5-3: no room to jump, until he knocks the ceiling away with his head", ["Lid"], "RETAINED"),
        ("R3", "R42-5-5, -6, -7: the second one copies every jump of his, up to a line near the end of the floor", ["Middle"], "RETAINED"),
        ("R4", "R42-5-8, -9: on the lowest floor one walks away from the door, one comes from behind, and a plank sinks out of the ceiling", ["Lower", "Late", "Plank"], "RETAINED"),
        ("R5", "R42-5-10: a hop under the plank, and the one behind him turns and runs", ["Knock"], "RETAINED"),
        ("R6", "R42-5-11, -12: the walls they come out of are only painted, and outside he is lost", ["CoverA", "CoverB", "CoverC"], "RETAINED"),
        ("R7", "the door on the lowest floor", ["Exit"], "RETAINED"),
        ("A1", "A42-5-1: the second one turns round behind him and hunts him down the shaft", ["Past"], "ADDED"),
        ("A2", "A42-5-2: the plank rises again as soon as he stands on it: no waiting up there", ["Plank"], "ADDED"),
    ],
    "wrong": [
        ("run into the first one", f("dir r|wait 200"), ["Upper"]),
        ("jump when the first one is there", f("to 706|jump 14|wait 60"), ["Upper"]),
        ("jump over the second one too early", upto(S5_RUN, "dir 0", 2) + f("wait 200|to 1120|jump 14|dir l|wait 100"), ["Middle"]),
        ("out through the painted wall", upto(S5_RUN, "jump 14") + f("dir r|wait 400"), ["Middle"]),
        ("take a rest at the foot of the shaft", upto(S5_RUN, "to 125") + f("dir 0|grounded|wait 200"), ["Past"]),
        ("wait for the one from behind", upto(S5_RUN, "to 420") + f("dir 0|wait 200"), ["Late"]),
        ("wait on the plank", S5_RUN[:-5] + f("dir 0|wait 500"), ["Plank"]),
    ],
    "views": {"frames": [138, 1200]},
    "why": "In the reference the second one is done with once he is over it, and the plank is a safe road. Ours follows him down, and gives the road a clock.",
    "decisions": [
        "UNKNOWN: what makes the one from behind turn round (one life) -> his first hop under the plank",
        "The plank stops 54 above the floor (reference 66): his jump is 60",
        "Before the line at x 1001 the second one cannot be passed: it is always as high as he is",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
