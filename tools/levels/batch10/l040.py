# Level 040 · All Together Now (D7). Batch 10 — built without a stop at the design gate (owner, 2026-12-23; built 2026-12-24), not in production.
# Research: docs/research/batch10_l40_measured.md (authoritative). The level's idea: several Nibs on one set of buttons; one dies = all die, one in the door is enough.
# Rooms are mirrored left to right. Speeds, times and trigger distances are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "All Together Now",
    "reference": "reference L40",
    "goal": "Look after yourself. All of yourself.",
    "tags": ["copies", "controls", "timing", "reading"],
    "world": 2,
}

KILL_Y = 760.0
V = 300.0            # pt/s: tiles and slabs that run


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


def right_of(c, y, h, w=40):
    """A zone that a Nib going right enters when his centre passes c."""
    return r(c + 12, y, w, h)


def left_of(c, y, h, w=40):
    return r(c - 12 - w, y, w, h)


def d(**kw):
    return dict({"difficulty": 7, "naive_dies": True, "mechanic": "echo_nib"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


def echo(name, x, y, **kw):
    """One more Nib on the same buttons."""
    return trap(name, "echo_nib", dict({"feet": v(x, y)}, **kw))


def painted(name, rect):
    """A wall that is only painted, in front of whoever stands in it."""
    return block(name, rect, solid=False, behind_terrain=False, in_front=True, steps=[])


def row(name, x, y, n=2, down=False, **kw):
    """n teeth on a floor y (or under a ceiling y) from x on, hidden in it; they come out when it fires."""
    out = {"out": True, "time": 0.05}
    p = {"start": v(x + 12 * n, y + 6 if down else y - 6), "count": n, "start_hidden": True, "behind_terrain": True, "steps": [out]}
    if down:
        p["steps"] = [{"angle": 180.0, "time": 0.01, "quiet": True}, out]
    p.update(kw)
    return trap(name, "spike_runner", p)


# ---- 040·1 Four of a Kind ---------------------------------------------------------------------------------------------------------------
C1, C2, C3, C4 = 96.0, 240.0, 384.0, 528.0         # the floors of the four corridors, 96 high, slabs of 48
S1_SPAWN = 1177.0
S1_A, S1_B, S1_D = 768.0, 480.0, 200.0
S1_BLOCK = 624.0
S1_HANG = {"start": v(S1_B + 24, 150), "count": 2, "start_hidden": True, "behind_terrain": True}


def S1_saw(i, floor, **kw):
    return saw("Saw%d" % i, v(1448 - 1400, floor + 24), 50, start_hidden=True, behind_terrain=True,
               steps=[{"to": v(552, floor + 24), "speed": 225.0}, {"wait": 1.15, "to": v(48, floor + 24), "speed": 450.0, "hide": True}], **kw)


S1_OVER = f("dir l|to 838|jump 10|to 563|dir r|to 600|dir 0|wait 65")                      # over the first row, over the line of the hanging ones and back
S1_SAWS = S1_OVER + f("dir l|to 546|jump 10|to 322|dir r")                                 # over the second row, the saws set off
S1_BACK = S1_SAWS + f("to 455|jump 10|to 640|jump 10|to 720|dir 0|wait 110")               # back over it, the fourth one over the block, the saws go home
S1_LAST = S1_BACK + f("dir l|to 702|jump 10|to 546|jump 10")

STAGE1 = {
    "spawn": v(S1_SPAWN, C3), "kill_y": KILL_Y, "props": props(C4),
    "solids": [r(0, 0, 96, 720), r(1200, 0, 96, 720), r(96, C1, 1104, 48), r(96, C2, 1104, 48), r(96, C3, 1104, 48), r(96, C4, 1104, 192)],
    "nodes": [
        echo("Nib1", S1_SPAWN, C1), echo("Nib2", S1_SPAWN, C2), echo("Nib4", S1_SPAWN, C4),
        painted("Wall1", r(1152, 0, 48, 96)), painted("Wall2", r(1152, 144, 48, 96)), painted("Wall4", r(1152, 432, 48, 96)),
        row("TeethA", S1_A, C3, trigger_rect=left_of(918, 288, 96), hold_triggers=[left_of(682, 288, 96)],
            steps=[{"out": True, "time": 0.05}, {"hold": 0, "out": False, "time": 0.05}]),
        row("TeethB", S1_B, C3, **follow("TeethA", 0.0, "step_started", 2)),
        row("TeethC", S1_B, 144, down=True, trigger_rect=left_of(567, 288, 96),
            steps=[{"angle": 180.0, "time": 0.01, "quiet": True}, {"out": True, "time": 0.05}, {"wait": 0.95, "out": False, "time": 0.05}]),
        S1_saw(1, C1, trigger_rect=left_of(328, 288, 96)), S1_saw(2, C2, **follow("Saw1")), S1_saw(3, C3, **follow("Saw1")), S1_saw(4, C4, **follow("Saw1")),
        block("Block", r(S1_BLOCK, C4, 48, 48), start_hidden=True, steps=[{"to": v(0, -48), "time": 0.1}], **follow("Saw1", 1.3)),
        row("Behind", 816, C3, trigger_rect=right_of(676, 288, 96), armed_by=Path("../Saw1")),
        row("TeethE", S1_BLOCK, C1, **follow("Saw1", 0.0, "step_started", 2)),
        row("TeethD", S1_D, C4, trigger_rect=left_of(270, 432, 96)),
        ("exit", "Exit", {"position": v(120, C3)}),
    ],
    "def": d(solution=S1_LAST + f("to 268|jump 10|clear 100"), par=13.5, deaths=(8, 20), goal="Mind your step. And his, and his, and his.",
             tags=["copies", "timing", "backtrack", "reading"]),
    "name": "Four of a Kind",
    "map": [
        ("R1", "R40-1-1: four Nibs on one set of buttons, one in each corridor; three of them stand in the wall at the start and come out of it with his first steps", ["Nib1", "Nib2", "Nib4", "Wall1", "Wall2", "Wall4"], "RETAINED"),
        ("R2", "R40-1-2, -10: one dies, all die; only the one in the third corridor has a door, and he is enough", ["@exit"], "RETAINED"),
        ("R3", "R40-1-3, -4: teeth come up in front of him; once he is over them they go and come up again 288 pt further", ["TeethA", "TeethB"], "RETAINED"),
        ("R4", "R40-1-5: just where he wants to jump those, teeth hang down in the corridor above for one second, once", ["TeethC"], "RETAINED"),
        ("R5", "R40-1-6: near the end four saws come out of the wall in the slabs, 225 pt/s, drive everybody back 504 pt, stand 1.15 s and go home at 450", ["Saw1", "Saw2", "Saw3", "Saw4"], "RETAINED"),
        ("R6", "R40-1-7: 1.4 s after them a block rises in the lowest corridor behind the fourth Nib: he is held there and gets out of step", ["Block"], "RETAINED"),
        ("R7", "R40-1-8: the last teeth are the fourth Nib's own", ["TeethD"], "RETAINED"),
        ("A1", "A40-1-1: fleeing from the saws he may not go too far: teeth come up behind him in his own corridor", ["Behind"], "ADDED"),
        ("A2", "A40-1-2: when the saws go home, teeth stand in the uppermost corridor right above the block: the first and the fourth Nib have to jump together", ["TeethE"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", f("dir l|wait 300"), ["TeethA"]),
        ("over the first teeth and on", f("dir l|to 838|jump 10|wait 200"), ["TeethB"]),
        ("jump the second row at once", f("dir l|to 838|jump 10|to 546|jump 10|wait 200"), ["TeethC"]),
        ("wait for the saws behind the second row", S1_SAWS + f("to 430|dir 0|wait 300"), ["Saw1"]),
        ("flee too far", S1_SAWS + f("to 455|jump 10|to 640|jump 10|to 830|dir 0|wait 100"), ["Behind"]),
        ("stop short of the block", S1_SAWS + f("to 455|jump 10|to 560|dir 0|wait 250"), ["Saw1"]),
        ("after the saws without a jump", S1_BACK + f("dir l|wait 200"), ["TeethE"]),
        ("run for the door", S1_LAST + f("wait 200"), ["TeethD"]),
    ],
    "why": "In the reference the uppermost corridor is quiet and the way back from the saws is open. Ours gives each of the four a danger of his own, and the retreat an end.",
    "decisions": [
        "UNKNOWN: which of the four sets off the teeth and the saws -> the one with the door, as he sees himself; only the last teeth are the fourth one's",
        "The block comes 1.3 s after the saws (reference 1.4): with 1.4 a runner who jumped over its place got through without ever being held",
        "Who jumps just when the block rises has it under him: the fourth one then stands on it and walks down, nobody is hurt",
        "The teeth above the block stay: held at the block, the fourth waits until the first has come up to them, so that one jump does for both",
        "The teeth behind him come only once the saws are on their way, 116 pt further than he has to flee",
    ],
}

# ---- 040·2 Single File ------------------------------------------------------------------------------------------------------------------
S2_GAP = 96.0
S2_X = 409.0
S2_CUT = 480.0
S2_PIT = 816.0

S2_DOWN = f("dir r|to 838|jump 8|to 924|dir 0|wait 25|jump 2|dir r|to 1018|dir 0|wait 25|jump 2|dir r|to 1114|dir 0|wait 25",
            "jump 2|dir r|to 1180|dir 0|wait 40|dir l|wait 4|dir 0|wait 30")                                  # along the blocks, all four into the four holes
S2_ROWS = S2_DOWN + f("jump 2|dir l|to 1080|dir 0|grounded|wait 12|jump 2|dir l|to 982|dir 0|grounded|wait 12|jump 2|dir l|to 385|dir 0|wait 40")
S2_EDGE = S2_ROWS + f("dir r|to 730|dir 0|wait 20|to 795|dir 0|wait 12")                                      # on the lowest floor, up to the pit
S2_TWO = S2_EDGE + f("jump 2|dir r|to 902|dir 0|grounded|wait 20|jump 2|dir r|to 994|dir 0|grounded|wait 20")   # two of them are over

STAGE2 = {
    "spawn": v(S2_X, 96), "kill_y": KILL_Y, "props": props(384),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 96, 816, 48), r(912, 96, 48, 48), r(1008, 96, 48, 48), r(1104, 96, 48, 48),
               r(S2_CUT, 240, 1248 - S2_CUT, 48), r(48, 384, S2_PIT - 48, 336), r(S2_PIT, 432, 72, 288), r(S2_PIT + 72, 384, 1248 - S2_PIT - 72, 336)],
    "nodes": [
        echo("Second", S2_X - S2_GAP, 96), echo("Third", S2_X - 2 * S2_GAP, 96), echo("Fourth", S2_X - 3 * S2_GAP, 96),
        painted("Wall", r(48, 0, 336, 96)),
        row("Behind", 432, 96, trigger_rect=right_of(808, 0, 96)),
        spikes_up("Row1", 912, 240, 2), spikes_up("Row2", 1008, 240, 2), spikes_up("Row3", 1104, 240, 2), spikes_up("Row4", 1200, 240, 2),
        block("Switch", r(72, 228, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=r(72, 228, 20, 12), steps=[{"to": v(0, 6), "time": 0.05}]),
        block("Floor", r(48, 240, S2_CUT - 48, 48), carry_x=False, steps=[{"to": v(48 - S2_CUT, 0), "speed": 1200.0, "hide": True}], **follow("Switch")),
        row("PitTeeth", S2_PIT, 432, trigger_rect=right_of(705, 288, 96)),
        block("Pit", r(S2_PIT, 384, 48, 48), carry_x=False, steps=[{"to": v(0, 48), "speed": V, "hide": True}], **follow("PitTeeth")),
        row("WideTooth", S2_PIT + 48, 432, 1, trigger_rect=right_of(985, 288, 96), armed_by=Path("../PitTeeth")),
        block("Wide", r(S2_PIT + 48, 384, 24, 48), carry_x=False, steps=[{"to": v(0, 48), "speed": V, "hide": True}], **follow("WideTooth")),
        saw("Wheel", v(-24, 384), 70, start_hidden=True, behind_terrain=True, steps=[{"to": v(743, 384), "speed": 150.0}],
            boost_with=Path("../WideTooth"), boost_speed=200.0, **follow("Switch", 2.0)),
        ("exit", "Exit", {"position": v(1212, 384), "enter_airborne": True}),
    ],
    "def": d(solution=S2_TWO + f("jump 2|dir r|to 1090|dir 0|grounded|wait 20|jump 2|dir r|clear 60"), par=17.0, deaths=(8, 20), goal="Keep your distance. It is all you have.",
             tags=["copies", "precision_jump", "switch", "pit", "pressure"]),
    "name": "Single File",
    "map": [
        ("R1", "R40-2-1, -2: four Nibs in a row, 96 pt apart; three of them stand in a wall that is only painted", ["Second", "Third", "Fourth", "Wall"], "RETAINED"),
        ("R2", "R40-2-3: teeth come up behind the last of them: no way back", ["Behind"], "RETAINED"),
        ("R3", "R40-2-9: blocks, holes and rows of teeth repeat every 96 pt, so all four are always over the same thing", ["Row1", "Row2", "Row3", "Row4", "@terrain"], "RETAINED"),
        ("R4", "R40-2-4, -5: the switch at the far end is reached by the fourth one first; it tears the floor away under all of them, 1200 pt/s", ["Switch", "Floor"], "RETAINED"),
        ("R5", "R40-2-6: a tile sinks in front of the first one: a pit with teeth, to be jumped once for each of the four", ["Pit", "PitTeeth"], "RETAINED"),
        ("R6", "R40-2-7: 2.0 s after the switch a big wheel comes out of the wall behind them, 150 pt/s", ["Wheel"], "RETAINED"),
        ("R7", "R40-2-8, -10: one dies, all die; the first in the door wins for all", ["@exit"], "RETAINED"),
        ("A1", "A40-2-1: with two of them over the pit it gets half as wide again", ["Wide", "WideTooth"], "ADDED"),
        ("A2", "A40-2-2: and the wheel gets quicker with it, 200 pt/s: it reaches the last one if he takes his time", ["Wheel"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", f("dir r|wait 400"), ["Behind"]),
        ("a hop too short", S2_DOWN + f("jump 2|dir l|to 1125|dir 0|wait 100"), ["Behind"]),
        ("run on along the lowest floor", S2_ROWS + f("dir r|wait 200"), ["Pit"]),
        ("one jump for all four", S2_EDGE + f("jump 2|dir r|wait 200"), ["Pit"]),
        ("rest before the pit", S2_EDGE + f("wait 500"), ["Wheel"]),
        ("two over, then a hop as short as the pit was", S2_TWO + f("jump 2|dir r|to 1050|dir 0|wait 100"), ["Wide"]),
        ("three over, then run for the door", S2_TWO + f("jump 2|dir r|to 1090|dir 0|grounded|dir r|wait 200"), ["Pit"]),
        ("two over, then a rest", S2_TWO + f("wait 400"), ["Wheel", "Wide"]),
    ],
    "why": "In the reference the pit is the same four times and the wheel stays a hundred pt behind. Ours changes both in the middle: the third hop is no longer the second one again.",
    "decisions": [
        "The tiles, the blocks and the distance of the Nibs are the reference's 96: with any other number the room does not work",
        "UNKNOWN: whether the wheel kills -> it does, and it stops at the pit as in the reference",
        "UNKNOWN: whether the lines belong to the first or the last of them -> to the first; the switch to whoever comes to it, that is the fourth",
        "The pit gets wider on the far side only (24 pt): the place to jump from stays the same, the place to come down moves",
        "At the owner's own pace in the reference (one hop a second) the quicker wheel leaves about a sixth of a second at the end",
        "The door stands 36 pt further than in the reference, at the wall: from its place a run after the third hop won the race against the fourth one's fall",
        "The painted wall is drawn over whoever stands in it, also over the first one if he walks back into it, as in the reference",
    ],
}

# ---- 040·3 Mirror, Mirror ---------------------------------------------------------------------------------------------------------------
S3_LEFT = [r(0, 0, 96, 720), r(192, 96, 288, 48), r(432, 144, 192, 48), r(576, 0, 72, 96), r(624, 96, 24, 48), r(576, 192, 72, 240), r(96, 240, 384, 48),
           r(144, 336, 432, 48), r(528, 384, 48, 96), r(96, 432, 384, 48), r(624, 480, 24, 48), r(0, 528, 648, 192)]


def flip(q):
    return r(1296 - q[0] - q[2], q[1], q[2], q[3])


def S3_saw1(name, side, **kw):
    x = lambda a: 1296 - a if side > 0 else a
    return saw(name, v(x(168), 336), 30, start_hidden=True, behind_terrain=True,
               steps=[{"rise": 0.07, "z": 0}, {"wait": 0.61, "to": v(x(408), 336), "speed": 300.0}, {"wait": 0.24, "to": v(x(408), 372), "time": 0.05, "hide": True}], **kw)


def S3_saw2(name, side, **kw):
    x = lambda a: 1296 - a if side > 0 else a
    return saw(name, v(x(62), 528), 30, start_hidden=True, behind_terrain=True, steps=[{"to": v(x(620), 528), "speed": 150.0}], **kw)


def S3_block(name, side, **kw):
    s = 1.0 if side > 0 else -1.0
    q = r(576, 480, 48, 48)                                                      # flush with the door's block: no gap to be seen at rest
    return block(name, q if side < 0 else flip(q), steps=[{"to": v(s * 478, 0), "speed": 83.9}, {"to": v(s * 54, 0), "speed": 83.9}], **kw)


S3_UP = f("dir r|to 790|jump 2|to 1010|jump 2")                                            # up the step, over his own teeth
S3_IN = S3_UP + f("to 1121|dir 0|grounded")                                                # down the first shaft, not at the wall
S3_OVER = S3_IN + f("dir l|to 1002|jump 2")                                                # over the other one's teeth
S3_SAWS = S3_OVER + f("to 780|dir r|to 804|dir 0")                                         # third ledge, between the saw and the corner
S3_LOW = S3_SAWS + f("wait 100|dir r|to 1172|dir l")

STAGE3 = {
    "spawn": v(697, 144), "kill_y": KILL_Y, "props": props(528),
    "solids": S3_LEFT + [flip(q) for q in S3_LEFT],
    "nodes": [
        trap("Steer", "control_rule", {"show_cue": False, "reverse_x": True}),
        echo("Other", 599, 144, mirror=True),
        painted("Front", r(576, 96, 48, 48)),
        S3_block("BlockR", 1, trigger_rect=right_of(706, 96, 48)), S3_block("BlockL", -1, **follow("BlockR")),
        row("Teeth1", 1056, 96, trigger_rect=right_of(951, 0, 96)),
        row("Foot", 96, 240, trigger_rect=r(96, 160, 96, 20)),
        row("Teeth2", 336, 240, trigger_rect=right_of(234, 144, 96)),
        S3_saw1("SawL", -1, trigger_rect=r(480, 262, 96, 20)), S3_saw1("SawR", 1, **follow("SawL")),
        row("Corner", 720, 336, **follow("SawL", 0.7)),
        block("SlabL", r(528, 432, 48, 48), trigger_rect=r(480, 512, 48, 16), extra_triggers=[r(768, 512, 48, 16)], steps=[{"to": v(-48, 0), "speed": V}]),
        block("SlabR", r(720, 432, 48, 48), steps=[{"to": v(48, 0), "speed": V}], **follow("SlabL")),
        S3_saw2("Late1", -1, **follow("SlabL")), S3_saw2("Late2", 1, **follow("SlabL")),
        ("exit", "Exit", {"position": v(648, 480), "enter_airborne": True}),
    ],
    "def": d(naive_dies=False, solution=S3_LOW + f("to 700|jump 2|dir l|clear 60"), par=10.5, deaths=(8, 20), goal="He does everything you do. The other way round.",
             tags=["copies", "direction_reversal", "timing", "pressure"]),
    "name": "Mirror, Mirror",
    "map": [
        ("R1", "R40-3-1, -2, -3: two Nibs, the one to be seen walks the opposite way of the buttons, the hidden one the right way", ["Steer", "Other", "Front"], "RETAINED"),
        ("R2", "R40-3-4, -5: two blocks walk along the lowest corridor to the walls and back, 84 pt/s, and lock the door for good after 10.7 s", ["BlockL", "BlockR"], "RETAINED"),
        ("R3", "R40-3-6: teeth on the first ledge, on his side only", ["Teeth1"], "RETAINED"),
        ("R4", "R40-3-7: teeth on the second ledge, on the other one's side only", ["Teeth2"], "RETAINED"),
        ("R5", "R40-3-8: on the third ledge a saw comes at each of them from outside, 0.61 s after it has come up, and stops short of the column", ["SawL", "SawR"], "RETAINED"),
        ("R6", "R40-3-9, -10: whoever lands in the corridor shuts the shaft behind him, and a slow saw sets off from each wall", ["SlabL", "SlabR", "Late1", "Late2"], "RETAINED"),
        ("R7", "R40-3-12, -13: one dies, both die; one in the door is enough", ["@exit"], "RETAINED"),
        ("A1", "A40-3-1: at the foot of the first shaft, beside the wall, teeth wait for the other one", ["Foot"], "ADDED"),
        ("A2", "A40-3-2: the corner at the column is not safe: teeth come up there on his side while the saws roll", ["Corner"], "ADDED"),
    ],
    "wrong": [
        ("no jump for his own teeth", f("dir r|to 790|jump 2|wait 200"), ["Teeth1"]),
        ("far into the first shaft", S3_UP + f("wait 100"), ["Foot"]),
        ("no jump for the other one's teeth", S3_IN + f("dir l|wait 150"), ["Teeth2"]),
        ("into the corner", S3_OVER + f("wait 250"), ["Corner"]),
        ("out to meet the saws", S3_OVER + f("to 780|dir r|wait 150"), ["SawL", "SawR"]),
        ("a rest on the third ledge: the blocks are home first", S3_SAWS + f("wait 260|dir r|to 1172|dir l|wait 150|dir r|wait 300"), ["Late1", "Late2"]),
        ("wait below the door", S3_LOW + f("wait 400"), ["Late1", "Late2"]),
    ],
    "why": "In the reference he waits at the column until the saws are gone, and the first shaft may be fallen through anyhow. Ours has something in both places, each time on one side only.",
    "decisions": [
        "The one to be seen walks against the buttons, as in the reference; ours stands on the right",
        "UNKNOWN: which of the two sets off the blocks and the saws -> the seen one the blocks, whoever falls first the saws",
        "UNKNOWN: whether the first saws kill -> they do",
        "UNKNOWN: whether the slab can crush -> it does not; it pushes him aside",
        "The teeth at the foot of the shaft come when he has fallen 60 pt: he has to have let go of the button before, 30 pt of the floor are safe for the other one",
        "The strip between the saw and the corner is 72 pt wide, he slides 11",
        "Holding the button towards the door does nothing at the start (a wall): the naive player is not killed, he does not get anywhere",
    ],
}

# ---- 040·4 Six of One -------------------------------------------------------------------------------------------------------------------
S4_UP, S4_LOW = 192.0, 432.0
S4_SPAWN = v(1177, S4_UP)
G = 2350.0


def six(name, run, stop, **kw):
    return echo(name, S4_SPAWN[0], S4_SPAWN[1], run_speed=float(run), stop_time=stop, **kw)


S4_TOP = f("dir l|wait 120|jump 13|dir 0|wait 430")                                        # all six on the first pillar, the saw goes by below
S4_FAST = S4_TOP + f("dir l|wait 25|dir 0|wait 110|who Sprinter|dir l|to 560|jump 8|to 440|dir 0|wait 60|who Runner|dir l|to 540|jump 8|to 420|dir 0|wait 60")
S4_PAIR = S4_FAST + f("who 0|dir l|to 552|jump 8|to 470|dir 0|wait 70|dir l|jump 8|wait 16|dir 0|wait 60")
S4_SLOW = S4_PAIR + f("who Jumper|dir l|to 540|jump 8|to 480|dir 0|wait 60|dir l|jump 8|wait 18|dir 0|wait 60|dir l|jump 8|wait 26|dir 0|wait 30")
S4_BLOCK = S4_SLOW + f("who Walker|dir l|to 130|wait 60|dir r|to 658|wait 10|dir 0")       # all six at the block
S4_BAIT = S4_BLOCK + f("jump 8|wait 62")

STAGE4 = {
    "spawn": S4_SPAWN, "kill_y": 620.0, "props": props(S4_LOW),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(144, S4_UP, 1104, 48), r(864, 144, 96, 144), r(432, 144, 48, 144), r(816, 0, 192, 48), r(384, 0, 144, 48),
               r(48, S4_LOW, 960, 288), r(1104, S4_LOW, 144, 288), r(672, 384, 48, 48)],
    "nodes": [
        six("Sprinter", 488, 0.232, max_fall=450.0), six("Runner", 366, 0.174, max_fall=360.0),
        six("Feather", 244, 0.116, max_fall=120.0, gravity=G, jump_velocity=-665.0),
        six("Jumper", 183, 0.087, max_fall=530.0, gravity=G, jump_velocity=-870.0),
        six("Walker", 152, 0.072, max_fall=268.0, gravity=G, jump_velocity=-775.0),
        saw("Parked", v(480, S4_UP), 24, behind_terrain=True),
        saw("Slow", v(1248, S4_UP), 24, behind_terrain=True, trigger_rect=r(967, 100, 40, 92), steps=[{"to": v(432, S4_UP), "speed": 71.0}]),
        saw("Fast", v(1032, S4_LOW), 24, start_hidden=True, behind_terrain=True, trigger_rect=r(640, 392, 28, 28), zone_require="airborne",
            steps=[{"rise": 0.05, "z": 0}, {"wait": 0.44, "to": v(720, S4_LOW), "speed": 930.0}, {"wait": 0.15, "to": v(720, 460), "time": 0.05, "hide": True}]),
        row("Crown", 672, 384, steps=[{"out": True, "time": 0.05}, {"wait": 1.2, "out": False, "time": 0.05}], **follow("Fast", 2.5)),
        block("Shaft", r(1056, S4_LOW, 48, 288), carry_x=False, trigger_rect=r(1007, 300, 40, 132), steps=[{"to": v(48, 0), "speed": V, "hide": True}]),
        block("Near", r(1008, S4_LOW, 48, 288), carry_x=False, trigger_rect=r(950, 300, 40, 132), steps=[{"to": v(-48, 0), "speed": V, "hide": True}]),
        ("exit", "Exit", {"position": v(1176, S4_LOW), "enter_airborne": True}),
    ],
    "def": d(solution=S4_BAIT + f("who Sprinter|dir r|jump 8|to 950|jump 8|clear 60"), par=33.0, deaths=(12, 32), goal="Six of one, half a dozen of the other.",
             tags=["copies", "patience", "saw", "chase", "pit"]),
    "name": "Six of One",
    "map": [
        ("R1", "R40-4-1: six Nibs on one spot, each with his own speed, jump and fall", ["Sprinter", "Runner", "Feather", "Jumper", "Walker"], "RETAINED"),
        ("R2", "R40-4-3: a saw stands at the second pillar from the start: whoever walks up to it is gone", ["Parked"], "RETAINED"),
        ("R3", "R40-4-4: a slow one comes out of the wall behind them, 71 pt/s, through the pillars, and stops at the second one", ["Slow"], "RETAINED"),
        ("R4", "R40-4-5, -6: the jump at the block brings a fast saw out of the floor; it runs up to the block and is gone after a second, once", ["Fast"], "RETAINED"),
        ("R5", "R40-4-7: the floor before the door opens under the first who comes", ["Shaft"], "RETAINED"),
        ("R6", "R40-4-2, -8: one dies, all die; the first in the door is enough", ["@exit"], "RETAINED"),
        ("A1", "A40-4-1: 2.5 s after that jump teeth come out of the block: nobody may rest on it", ["Crown"], "ADDED"),
        ("A2", "A40-4-2: the tile before the shaft goes too, one cell earlier: two cells, and only the two fastest get over", ["Near"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", f("dir l|wait 300"), ["Slow"]),
        ("over the first pillar without a stop", f("dir l|wait 120|jump 22|wait 200"), ["Slow"]),
        ("walk on after the saw", S4_TOP + f("dir l|wait 200"), ["Slow"]),
        ("over the block at once", S4_BLOCK + f("dir r|jump 8|wait 100"), ["Fast"]),
        ("rest on the block", S4_BAIT + f("dir r|jump 8|wait 9|dir 0|wait 200"), ["Crown"]),
        ("walk to the door", S4_BAIT + f("dir r|jump 8|wait 200"), ["Shaft"]),
        ("jump as late as over one cell", S4_BAIT + f("who Sprinter|dir r|jump 8|to 1036|jump 8|wait 100"), ["Near"]),
    ],
    "why": "The reference is the longest fight of the level and stays as it is. Ours takes away the rest on the block, and the late jump at the end.",
    "decisions": [
        "The six have the measured speeds, jumps, falls and stops (jumps in the reference's gravity); the plain one is the first Nib",
        "The first pillar is two cells wide (reference one): against a wall our Nib loses his speed, the reference's keeps it. On one cell the press that brings all six onto it had 3 frames, now 8",
        "Two additions only, both on the last stretch: the owner needed 32 lives here",
        "The teeth on the block sink again after 1.2 s: else those who were still in front of it could neither win nor die",
        "UNKNOWN: how far from the block a jump brings the fast saw -> within 20 pt of its near side, in the air",
        "Who falls into the shaft dies at y 620, still in the picture: with the usual line below it the second fastest could reach the door while the fastest was falling",
        "Nothing else is hurried: he may wait on the first pillar as long as he likes",
    ],
}

# ---- 040·5 Same Floor, Please -----------------------------------------------------------------------------------------------------------
S5_L = [96.0, 336.0, 576.0, 816.0, 1056.0]         # left walls of the five shafts, 144 wide, 48-480; the first one has the door
S5_D = S5_L[0]


def S5_shaft(i, x):
    first = i == 0
    chain = {} if first else follow("Ledge1")
    low = {"trigger_rect": r(S5_D, 351, 144, 8)} if first else follow("Low1")
    n = str(i + 1)
    return [
        block("Ledge" + n, r(x, 144, 48, 48), steps=[{"to": v(-48, 0), "time": 0.1, "hide": True}], **(dict(trigger_rect=r(S5_D, 105, 144, 12)) if first else chain)),
        trap("LedgeTeeth" + n, "spike_runner", {"start": v(x + 24, 138), "count": 2, "behind_terrain": True, "rides_on": Path("../Ledge" + n),
                                                "steps": [{"wait": 0.1, "out": False, "time": 0.01, "quiet": True}], **follow("Ledge" + n)}),
        block("Swap" + n, r(x + 144, 144, 48, 48), steps=[{"to": v(-48, 0), "time": 0.1}], **follow("Ledge1")),
        trap("SwapTeeth" + n, "spike_runner", {"start": v(x + 168, 138), "count": 2, "behind_terrain": True, "rides_on": Path("../Swap" + n)}),
        block("Low" + n, r(x - 48, 384, 48, 48), steps=[{"to": v(48, 0), "time": 0.1}], switch_with=Path("../Button"), switch_signal=Sn("step_started"),
              switch_signal_count=2, switch_steps=[{"wait": 1.5, "to": v(96, 0), "time": 0.1}], **low),
        trap("Spike" + n, "spike_runner", {"start": v(x - 24, 378), "count": 1, "start_hidden": True, "behind_terrain": True, "rides_on": Path("../Low" + n),
                                           "steps": [{"out": True, "time": 0.05}], **follow("Button", 2.1, "step_started", 2)}),
    ]


def S5_names(*stems):
    return ["%s%d" % (s, i + 1) for s in stems for i in range(5)]


def S5_floor(name, x, n, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, 468), "count": n, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.05}, **kw))


S5_OFF = f("dir l|to 112|dir 0|wait 20|dir r|to 160|dir 0|wait 40|to 200|dir 0|wait 45")     # off the block on the side of the teeth, past the saw
S5_LOW = S5_OFF + f("dir l|to 110|dir 0|grounded|wait 50")                                 # on the lower block
S5_HIT = S5_LOW + f("jump 2|dir r|to 160|wait 8|dir 0")                                    # his head on the switch

STAGE5 = {
    "spawn": v(S5_D + 74, 96), "kill_y": KILL_Y, "props": props(480),
    "solids": [r(0, 0, 1296, 48), r(0, 48, 96, 432), r(240, 48, 96, 432), r(480, 48, 96, 432), r(720, 48, 96, 432), r(960, 48, 96, 432), r(1200, 48, 96, 432),
               r(0, 480, S5_D + 48, 240), r(S5_D + 48, 528, 48, 192), r(S5_D + 96, 480, 1296 - S5_D - 96, 240)] + [r(x + 48, 96, 48, 48) for x in S5_L],
    "nodes": [
        trap("Air", "control_rule", {"show_cue": False, "phys_max_fall": 90.0, "phys_jump_velocity": -983.0}),
        echo("Nib2", S5_L[1] + 74, 96), echo("Nib3", S5_L[2] + 74, 96), echo("Nib4", S5_L[3] + 74, 96), echo("Nib5", S5_L[4] + 74, 96),
    ] + [n for i, x in enumerate(S5_L) for n in S5_shaft(i, x)] + [
        block("Button", r(S5_D + 60, 132, 24, 12), solid=False, nub=True, nub_base=v(0, -1), trigger_rect=r(S5_D, 237, 144, 8), hold_in_turn=True,
              hold_triggers=[r(S5_D + 50, 150, 44, 22)], steps=[{"to": v(0, 12), "time": 0.05}, {"hold": 0, "to": v(0, 6), "time": 0.03}]),
        saw("Saw", v(S5_L[3] - 26, 264), 24, start_hidden=True, behind_terrain=True,
            steps=[{"to": v(S5_L[3], 264), "time": 0.1}, {"wait": 0.37, "to": v(S5_L[3] - 26, 264), "time": 0.1, "hide": True}], **follow("Button")),
        S5_floor("Bed", S5_L[4], 6, retract_with=Path("../Button"), retract_signal=Sn("step_started"), retract_count=2, **follow("Low1", 0.77)),
        S5_floor("Side", S5_L[1], 2, **follow("Button", 1.5, "step_started", 2)),
        S5_floor("Late", S5_L[2], 6, **follow("Button", 4.0, "step_started", 2)),
        ("exit", "Exit", {"position": v(S5_D + 72, 528), "enter_airborne": True}),
    ],
    "def": d(solution=S5_HIT + f("wait 60|to 226|dir 0|wait 125|dir l|to 200|clear 100"), par=9.5, deaths=(6, 18), goal="Five lifts, one passenger.",
             tags=["copies", "vertical", "switch", "reading", "memory"]),
    "name": "Same Floor, Please",
    "map": [
        ("R1", "R40-5-0: five Nibs, five equal shafts, all alike to the frame", ["Nib2", "Nib3", "Nib4", "Nib5"], "RETAINED"),
        ("R2", "R40-5-1: they float down, 90 pt/s, and jump three times as high as usual", ["Air"], "RETAINED"),
        ("R3", "R40-5-2: as soon as he has stepped off, the ledge with teeth changes sides", S5_names("Ledge", "LedgeTeeth", "Swap", "SwapTeeth"), "RETAINED"),
        ("R4", "R40-5-3, -7: under the start block of the door's shaft a switch grows out behind his back; his head presses it from below, and the teeth of the last shaft are gone", ["Button"], "RETAINED"),
        ("R5", "R40-5-4: in one shaft only a saw looks out of the wall, once", ["Saw"], "RETAINED"),
        ("R6", "R40-5-5, -8: a block comes out of the wall under him; 1.5 s after the switch it slides to the middle", S5_names("Low"), "RETAINED"),
        ("R7", "R40-5-9: half a second later it has a spike", S5_names("Spike"), "RETAINED"),
        ("R8", "R40-5-6: 0.77 s after the block teeth cover the whole floor of the last shaft", ["Bed"], "RETAINED"),
        ("R9", "R40-5-11: only the first shaft has a door, in a pit in its floor, and it is enough", ["@exit", "@terrain"], "RETAINED"),
        ("A1", "A40-5-1: the side the block came from is shut in the second shaft: teeth on the floor there, when it slides", ["Side"], "ADDED"),
        ("A2", "A40-5-2: 4.0 s after the switch teeth cover the floor of the third shaft: no second try", ["Late"], "ADDED"),
    ],
    "wrong": [
        ("step off on the free side", f("dir r|wait 200"), ["Ledge1"]),
        ("down along the wall", f("dir l|wait 200"), ["Saw"]),
        ("past the block and down", S5_OFF + f("wait 400"), ["Bed"]),
        ("after the switch down where the block was", S5_HIT + f("dir l|to 110|dir 0|wait 300"), ["Side"]),
        ("after the switch onto the block", S5_HIT + f("wait 300"), ["Spike1"]),
        ("down on the right side, then a rest", S5_HIT + f("wait 60|to 226|dir 0|wait 300"), ["Late"]),
    ],
    "why": "In the reference both sides of the last block are free once the switch is pressed, and there is all the time in the world. Ours leaves one side and about three quarters of a second.",
    "decisions": [
        "One Nib five times: the lines are those of the first shaft, all five are in the same place",
        "UNKNOWN: whether the block's slide and the spike go by the clock or by his place -> by the clock, 1.5 and 0.5 s",
        "UNKNOWN: whether the ledge's teeth kill before they have changed sides -> they do, but he cannot get there in time",
        "He presses the switch with his head from below; on his first way down it is not out yet. It is the switch of all levels",
        "The teeth on the floor of the second shaft come when the block slides, about a second before he is down there: from the switch he has time to cross over",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
