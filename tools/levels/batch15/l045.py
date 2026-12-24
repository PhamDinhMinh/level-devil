# Level 045 · Out of Order (D7). Batch 15 — built without a stop at the design gate (owner, 2026-12-23; built 2026-12-24), not in production.
# Research: docs/research/batch15_l45_measured.md (authoritative). The level's idea: the game itself is broken. In every stage another thing that has always
# been so is not so any more: who obeys the buttons, where things stand, what can be seen, how big he is. Ours never asks for learning by heart (owner, 2026-12-24).
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Out of Order",
    "reference": "reference L45",
    "goal": "Something is broken here. It may be you.",
    "tags": ["timing", "reading"],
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


# ---- 045·1 ----
S1_FLOOR, S1_HOME = 480, 200


def s1_edge(name, x, w, side, speed, **kw):
    """A piece of the floor round the pit that is eaten away: side = +1 its right end goes left, -1 its left end goes right."""
    return goes(name, (x, S1_FLOOR, w, 240), side, speed, **kw)


S1_A = f("dir r|to 512|jump 6|to 726|jump 6|wait 20|press 0|wait 40")                                     # over the pit, over the teeth: thrown to the ceiling
S1_B = S1_A + f("press l|led 620|jump 6|led 252|jump 6|led 168|press 0|wait 20")                         # the teeth: over the pit and over the switch, so that they are behind it
S1_C = S1_B + f("press r|wait 6|led 518|jump 6|led 990|press 0|wait 10")                                  # the switch: over the pit to the door
S1_D = S1_C + f("press l|led 660|press 0|wait 190|press l|led 612|jump 6|led 340|jump 6")                 # the door: waits for the teeth, over them, onto the switch
S1_LEFT = S1_D + f("led 144|press 0|grounded 200|wait 55|press r|to 610|jump 6|clear 200")               # Nib comes over the pit
S1_RIGHT = S1_D + f("grounded 200|wait 115|press r|led 240|jump 6|led 518|jump 6|clear 200")             # both to the walls first: the door comes over the pit
STAGE1 = {
    "spawn": v(S1_HOME, S1_FLOOR), "kill_y": KILL_Y, "props": props(S1_FLOOR),
    "solids": [r(0, 0, 1296, 240), r(0, 240, 96, 480), r(1248, 240, 48, 480), r(96, S1_FLOOR, 418, 240), r(610, S1_FLOOR, 638, 240)],
    "nodes": [
        trap("Baton", "takeover", {"trigger_rect": r(480, 240, 768, 240), "teeth_feet": v(800, S1_FLOOR), "teeth": 2, "switch_feet": v(S1_HOME, S1_FLOOR),
                                   "door": Path("../Exit"), "ceiling_y": 240.0, "floor_y": float(S1_FLOOR), "pit_x": 562.0,
                                   "pace": 96.0, "pace_left": v(124, 486), "pace_right": v(634, 1224)}),
        s1_edge("Pit", 538, 48, -1, 360.0, **follow("Baton")),
        s1_edge("EdgeL", 514, 24, 1, 240.0, **follow("Baton", 0.0, "crossed_right")),
        s1_edge("EdgeR", 586, 24, -1, 240.0, **follow("Baton", 0.0, "crossed_left")),
        ("exit", "Exit", {"position": v(1020, S1_FLOOR)}),
    ],
    "def": d(mechanic="takeover", solution=S1_LEFT, par=26.0, deaths=(12, 25), goal="Everybody here does what you say. That is not the same as helping.",
             tags=["controls", "puppet", "reading", "timing"]),
    "name": "Stand-In",
    "map": [
        ("R1", "R45-1-1: the plain room; a pit opens in front of him and a row of teeth comes up behind it", ["Baton", "Pit", "@exit"], "RETAINED"),
        ("R2", "R45-1-2: over the teeth he is thrown against the ceiling and hangs there; the buttons move the teeth", ["Baton"], "RETAINED"),
        ("R3", "R45-1-3: a switch turns up where he began; what obeys hands the buttons to what it touches: teeth, switch, door", ["Baton"], "RETAINED"),
        ("R4", "R45-1-5: the door on the switch brings him down, and it is still the door that obeys", ["Baton"], "RETAINED"),
        ("A1", "A45-1-1: teeth that nobody leads go on by themselves, up and down between the wall and the pit (the reference takes them away): the switch has to get away from them, the door over them, twice", ["Baton"], "ADDED"),
        ("A2", "A45-1-2: once he is down he obeys again as well, the other way round: the door and he run towards each other over the same pit, with one Jump for both", ["Baton"], "ADDED"),
        ("A3", "A45-1-3: the edge of the pit breaks off behind whoever jumps from it: 48 wide for him, 72 for the teeth, 96 for all the others", ["EdgeL", "EdgeR"], "ADDED"),
        ("A4", "A45-1-4: teeth and door: the door breaks and that is the end (in the reference the teeth walk through it)", ["Baton"], "ADDED"),
    ],
    "wrong": [
        ("run right", f("dir r|wait 200"), ["Pit"]),
        ("stop short of the teeth", f("dir r|to 512|jump 6|wait 200"), ["Baton"]),
        ("the way of the reference: the teeth to the switch, then to the right", S1_A + f("press l|led 620|jump 6|led 236|wait 6|press r|led 518|jump 6|wait 200"), ["EdgeL"]),
        ("the teeth to the door, it is so near", S1_A + f("press r|wait 100"), ["Baton"]),
        ("the teeth into the pit", S1_A + f("press l|wait 200"), ["Baton"]),
        ("the door back to the switch without looking", S1_C + f("press l|led 612|jump 6|wait 200"), ["EdgeR"]),
        ("fetch him with the door, as in the reference", S1_D + f("led 144|press 0|grounded 200|wait 55|press r|wait 200"), ["EdgeR"]),
    ],
    "views": {"frames": [330, 1100]},
    "why": "In the reference the relay is a walk: teeth and switch vanish when they are done, and the door only has to come back over one narrow pit. Here the teeth stay and pace, the pit grows, and at the end one pair of buttons moves two who run into each other's traps.",
    "decisions": [
        "UNKNOWN: what the door does over the pit in the reference (it never fell) -> as the teeth: he dies",
        "UNKNOWN: whether the teeth can take over the door in the reference (they walked through it with nothing to be seen) -> here they break it",
        "Not mirrored: the level opens every stage with the same room, Nib left and door right; the distances are ours",
        "Two ways in the middle: over the switch with the teeth, so that they pace behind it, or touch it from the right, wait until they come back and jump them",
        "Two ways at the end, and the player chooses with the place of the door when he lands: near the wall they meet left of the pit (he jumps it), with both sent to their walls first they meet right of it (the door jumps it)",
        "A pit that has grown to 96 stays so: it can always be jumped, nothing is lost for good",
        "The teeth start back when they hand over, so that two who touch come apart; without it the buttons could not change hands twice",
        "The switch is a body of the trap (it walks), not a MovingBlock: same look and size as every other switch, 24 x 12, half of it stays out when pressed",
    ],
}


# ---- 045·2 ----
# Places are not kept in this room, they are traded. Jump = he and the next thing in front of him, danger or door, change places. The door trades too:
# it lets nobody in who has a danger behind his back, but changes places with that danger. So the door has to become the last thing on its side.
S2_STOP = "traded|wait 3|dir 0|wait 14|"                                      # the door is gone: he sees it and lets go
S2_ROW = "jump 6|grounded|wait 4|" * 4                                         # through all three dangers and the door, on the spot
S2_FIRST = f("to 460|jump 6")                                                  # the teeth come up at 590, too high to jump over
S2_RUN = S2_FIRST + f("to 680|dir 0|wait 12|jump 6|wait 20|dir l", S2_STOP + "dir r|jump 6|dir 0|wait 16|dir l", S2_STOP + "dir r|jump 6|dir 0|wait 16|dir l",
                      S2_STOP + S2_ROW + "dir r|clear")
S2_LEFT = S2_FIRST + f(S2_STOP + "dir l|jump 6|dir 0|wait 16|dir r", S2_STOP + "dir l|jump 6|dir 0|wait 16|dir r", S2_STOP + "dir l|jump 6|dir 0|wait 16|dir r",
                       S2_STOP + S2_ROW + "dir l|clear")                       # the other way round the first door; suite 56 plays it


def S2_danger(name, **kw):
    return trap(name, "placed_danger", dict({"position": v(-200, 480)}, **kw))


STAGE2 = {
    "spawn": v(200, 480), "kill_y": KILL_Y, "props": props(480),
    "solids": [r(0, 0, 1296, 288), r(0, 288, 48, 192), r(1248, 288, 48, 192), r(0, 480, 1296, 240)],
    "nodes": [
        ("exit", "Exit", {"position": v(940, 480)}),
        S2_danger("Teeth", comes=0, speed=60.0, near=570.0, ahead=220.0),
        S2_danger("MoreTeeth", comes=1, speed=60.0, ahead=170.0),
        S2_danger("Saw", look=1, comes=2, speed=130.0),
        trap("Places", "trading_places", {"door": Path("../Exit"), "dangers": paths("Teeth", "MoreTeeth", "Saw")}),
    ],
    "def": d(mechanic="trading_places", solution=S2_RUN, par=14.0, deaths=(12, 25), goal="Nothing stands in your way that could not stand in your place.",
             tags=["reading", "reactive", "chase"]),
    "name": "Change Places",
    "map": [
        ("R1", "R45-2-7, -8: the plain room, Nib at the left, the door at the right; nothing can be seen before it comes, and every life begins like this", ["@terrain", "@exit"], "RETAINED"),
        ("R2", "R45-2-1, -2: he is suddenly where the door was and the door is where he came from. His speed goes on", ["Places"], "RETAINED"),
        ("R3", "R45-2-1, -6: a danger stands where he arrives, in the direction he is running", ["MoreTeeth", "Saw"], "RETAINED"),
        ("R4", "R45-2-3, -4: teeth too high to jump over, and they come after him", ["Teeth", "MoreTeeth"], "RETAINED"),
        ("R5", "R45-2-5: right before the door places change once more, and the teeth stand where it stood", ["Places", "Teeth"], "RETAINED"),
        ("A1", "A45-2-1: no line in the floor does it, he does: Jump changes him with the next thing in front of him. It is the only way past the teeth, and it leaves them behind him", ["Places", "Teeth"], "ADDED"),
        ("A2", "A45-2-2: the door does not let him in with a danger behind his back, it changes places with that danger. The way out is to change places with the door, from the left or from the right", ["Places", "MoreTeeth"], "ADDED"),
        ("A3", "A45-2-3: when the way is free for the first time a saw rolls out of the wall behind him, twice as fast as the teeth", ["Saw"], "ADDED"),
        ("A4", "A45-2-4: when it is free the second time the door changes with the farthest danger: all three stand between them, and he has to go through the row", ["Places"], "ADDED"),
    ],
    "wrong": [
        ("run to the door", f("dir r|wait 120"), ["Teeth"]),
        ("past the teeth and on to the door", S2_FIRST + f("wait 100"), ["Teeth", "Places"]),
        ("in the door's place he runs on", S2_FIRST + f("to 680|jump 6|wait 60"), ["MoreTeeth", "Places"]),
        ("the way that clears the reference: stop there, turn, walk back to the door", S2_FIRST + f("to 680|dir 0|wait 12|jump 6|wait 20|dir l|wait 90"), ["MoreTeeth", "Places"]),
        ("free for the first time, and he stands and looks", upto(S2_RUN, "jump 6", 3) + f("dir 0|wait 200"), ["Saw"]),
        ("the second time the door goes he runs on", upto(S2_RUN, "traded", 2) + f("wait 60"), ["Saw"]),
        ("the last time the door goes he runs on", upto(S2_RUN, "traded", 3) + f("wait 60"), ["Saw", "Places"]),
    ],
    "views": {"frames": [130, 352], "captions": ["1 · Player view at rest (frame 0): the plain room. Nothing can be seen of the three dangers",
                                                 "2 · 2.2 s: he has changed with the teeth and with the door. He is in its place, more teeth before him",
                                                 "3 · 5.9 s: the last trade of the door: all three dangers stand between it and him"]},
    "why": "In the reference five lines in the floor change the places, always in the same order: it is learned by heart. Ours has no line. He does it himself with every jump and the door "
           "answers what stands behind him, so every life is another row of the same four things, and only who has understood the two rules can put it in order.",
    "decisions": [
        "The room is not mirrored: the idea of the level is that every stage begins with the same plain room, Nib at the left and the door at the right",
        "UNKNOWN in the reference: what the tall teeth do when they reach the door -> ours stop before it, so it can always be used",
        "UNKNOWN: whether its lines work a second time -> no lines at all, both trades work as often as he likes",
        "Places are only changed along the floor; if two things would stand too close after a trade they are moved apart, the new danger never comes nearer than 140",
        "For a quarter of a second a bow shows who went where, so that he can tell afterwards what happened. Nothing is shown before",
        "Clean run 9 s for the bot, about 11 to 15 s for a player who has understood it: shorter than planned, because a wrong thought costs the whole way",
    ],
}


# ---- 045·3 ----
S3_C = 96.0          # both belts, pt/s
S3_SAW = 150.0        # the saws, pt/s
S3_LOOPS = [("BeltA%d" % (i + 1), 1.0 + 1.75 * i) for i in range(3)]
S3_LOOPS2 = [("BeltB%d" % (i + 1), 0.5 + 1.25 * i) for i in range(4)]
S3_FIRST = ["First%d" % (i + 1) for i in range(5)]
S3_SAWS = ["Saw%d" % (i + 1) for i in range(6)]
S3_ROOM = ["LongSlab"] + [n for n, _ in S3_LOOPS] + S3_FIRST + [n for n, _ in S3_LOOPS2] + ["StepLow", "StepHigh", "RoadA", "RoadB", "TeethA", "TeethB", "LastSlab"]


S3_WAY = f("to 236|dir 0|wait 57|dir r|wait 69|jump 3|grounded|dir 0|wait 57|dir r|wait 5|jump 3|grounded|dir 0|wait 57|dir r|wait 17|jump 3|grounded|wait 9|jump 3|grounded|dir 0|wait 50|dir r")
S3_STAIRS = f("to 164|jump 3|dir 0|grounded|jump 3|dir l|grounded|jump 3|dir 0|grounded|dir r|to 80")
S3_BELTS = ["LongSlab"] + [n for n, _ in S3_LOOPS] + S3_FIRST + [n for n, _ in S3_LOOPS2]


def s3_piece(name, rect, steps, delay=0.0, **kw):
    return block(name, r(*rect), steps=steps, carry_x=False, **dict(follow("Dark", delay), **kw))


STAGE3 = {
    "spawn": v(200, 480), "kill_y": KILL_Y, "props": props(480),
    "solids": [r(0, 480, 264, 240), r(264, 576, 336, 144), r(600, 480, 84, 240), r(684, 576, 324, 144), r(1008, 480, 84, 240), r(1092, 576, 96, 144), r(1188, 480, 108, 240)],
    "nodes": [
        spikes_up("PitA", 264, 576, 14), spikes_up("PitB", 684, 576, 13), spikes_up("PitC", 1092, 576, 4),
        trap("Dark", "dark_room", {"still": 0.2, "dark_movers": paths(*S3_ROOM), "light_movers": paths(*S3_SAWS), "belts": paths(*S3_BELTS), "lie_x": 1020.0, "lie": [r(0, 480, 1296, 240)]}),
        s3_piece("LongSlab", (264, 480, 336, 96), [{"to": v(-336, 0), "speed": S3_C, "hide": True}]),
    ] + [s3_piece(n, (600, 480, 72, 96), [{"to": v(-504, 0), "speed": S3_C}, {"to": v(0, 0), "snap": True}], wait, loop=True) for n, wait in S3_LOOPS] + [
        s3_piece(n, (682 + 72 * i, 480, min(72, 324 - 72 * i) + 2, 96), [{"to": v(324 - 72 * i, 0), "speed": S3_C, "hide": True}]) for i, n in enumerate(S3_FIRST)] + [
        s3_piece(n, (612, 480, 72, 96), [{"to": v(396, 0), "speed": S3_C}, {"to": v(0, 0), "snap": True, "wait": 84 / S3_C}], wait, loop=True) for n, wait in S3_LOOPS2] + [
        s3_piece("StepHigh", (0, 480, 96, 108), [{"to": v(0, -96), "time": 1.0}]),
        s3_piece("StepLow", (96, 480, 48, 60), [{"to": v(0, -48), "time": 1.0}]),
        s3_piece("RoadA", (150, -60, 168, 24), [{"to": v(0, 402), "time": 1.2}]),
        s3_piece("RoadB", (402, -60, 168, 24), [{"to": v(0, 402), "time": 1.2}]),
        teeth("TeethA", 214, -60, 2, tall=True, spikes_pos=v(214, -75), rides_on=Path("../RoadA"), **follow("Dark")),
        teeth("TeethB", 486, -60, 2, tall=True, spikes_pos=v(486, -75), rides_on=Path("../RoadB"), **follow("Dark")),
        s3_piece("LastSlab", (1092, 480, 96, 96), [{"to": v(0, 96), "time": 1.0, "hide": True}]),
    ] + [saw(n, v(-62, 36 + 96 * i), 50, behind_terrain=True, steps=[{"to": v(1400, 36 + 96 * i), "speed": S3_SAW}], **follow("Dark")) for i, n in enumerate(S3_SAWS)] + [
        ("exit", "Exit", {"position": v(1242, 480)}),
    ],
    "def": d(mechanic="dark_room", solution=S3_WAY + f("to 1080|jump 3|clear 200"), par=12.0, deaths=(12, 28),
             goal="Stand still and you can see the room. So can the saws.", tags=["hidden", "reading", "timing", "chase"]),
    "name": "Lights Out",
    "map": [
        ("R1", "R45-3-1: the plain room is shown until his first step, then only Nib and the door are left", ["Dark"], "RETAINED"),
        ("R2", "R45-3-2: the flat floor of the picture is not there: a pit with teeth right of the start", ["@terrain", "LongSlab"], "RETAINED"),
        ("R3", "the way that leads to the left first, up over steps and along a roof with a gap in it", ["StepLow", "StepHigh", "RoadA", "RoadB", "TeethA", "TeethB"], "RETAINED"),
        ("A1", "whenever he stands still for 0.2 s the room can be seen again, and it is true; what moves in it moves only while he cannot see it: a belt that comes towards him",
         [n for n, _ in S3_LOOPS], "ADDED"),
        ("A2", "looking has a price: a wall of saws comes from the left, and only while it is light. The first look of a life is free", S3_SAWS, "ADDED"),
        ("A3", "the second belt runs with him: his jumps are short on it", S3_FIRST + [n for n, _ in S3_LOOPS2], "ADDED"),
        ("A4", "before the door the light comes back although he runs, and it shows the plain floor of the beginning: the last pit is not in that picture", ["LastSlab"], "ADDED"),
    ],
    "wrong": [
        ("trust the first picture: hold right", f("dir r|wait 200"), ["LongSlab"]),
        ("look for as long as he likes", f("to 236|dir 0|wait 200"), ["Saw5"]),
        ("the way of the reference, blind: left, up the steps, then hold right", S3_STAIRS + f("jump 3|grounded|wait 200"), ["RoadA", "TeethA"]),
        ("off the first belt too late", upto(S3_WAY, "wait 69")[:-1] + f("wait 90"), ["LongSlab"]),
        ("the second belt with the timing of the first: one jump and on", upto(S3_WAY, "wait 17") + f("jump 3|grounded|wait 60"), ["BeltB1"]),
        ("trust the light that comes by itself", S3_WAY + f("wait 200"), ["LastSlab"]),
        ("three long looks on the way", f("to 236|dir 0|wait 90|dir r|wait 69|jump 3|grounded|dir 0|wait 200"), ["Saw5"]),
    ],
    "views": {"frames": [170, 260]},
    "why": "In the reference the room is dark from the first step to the last and can only be learnt by heart, 16 deaths long; nothing in it moves. Ours can be looked at whenever he stands still, "
           "but the picture grows old as soon as he runs, every look brings the saws nearer, and the last picture is a lie that gives itself away.",
    "decisions": [
        "Owner, 2026-12-24: no learning by heart -> the room can be read at any time, at a price; where the belts are depends on how long he has been moving, so no two runs look the same",
        "The rule he can find: light = the room stands, dark = it moves. The lie breaks the other half of it: light without standing still is not the light",
        "Two ways over the first pit: the belt (reading, saws far behind) or the steps and the road above it (nothing moves, but it begins where the saws come from, so without a look)",
        "What kills him is shown at the moment of death, and everything stands then",
        "Hopping on the spot keeps it dark: time for the belts, none for the saws. Meant so: it costs him the picture",
        "UNKNOWN: what lies in the pits of the reference (teeth or a fall) -> teeth on a floor 96 pt down, so that he sees what he fell on",
        "UNKNOWN: whether its roof has more gaps -> ours has one, and two pairs of teeth",
    ],
}


# ---- 045·4 ----
# The way he goes is the shape he has: left = tall and thin (12 x 108), right = flat and wide (96 x 12). Everything in the room fits one of the two.
S4_ON, S4_B = 300.0, 556.0           # the two lines: the ceiling, the floor
S4_CHIMNEY = (84, 132)               # gap in the teeth, over the place he comes from
S4_PIT = (396, 516)                  # the low place, 20 deep
S4_CRACKS = [616, 736, 844]          # 48 wide each
S4_ROWS = [(820, 0.2), (700, 2.1), (912, 4.7)]     # middle of the gap, s after the second line
S4_FALL = 170.0                      # the rows, pt/s
S4_STEP = (986, 170)                # the piece of floor that goes up under the door
S4_DOOR, S4_GUARD = 1030, 372


def S4_row(n):
    gap, wait = S4_ROWS[n - 1]
    xs = [gap + 48 * k for k in range(-20, 21) if k and 24 <= gap + 48 * k <= 972]
    return [saw("Row%d_%d" % (n, i + 1), v(x, 92), 24, behind_terrain=True, steps=[{"to": v(x, 540), "speed": S4_FALL, "hide": True}], **follow("Second", wait))
            for i, x in enumerate(xs)]


def S4_names(n):
    return [x[1] for x in S4_row(n)]


def S4_slab(name, x, w):
    """A piece of the ceiling that comes down to a hand's breadth over the floor and goes back."""
    return block(name, r(x, -280, w, 400), steps=[{"wait": 1.6, "to": v(0, 346), "time": 0.3, "transient": True}, {"wait": 0.5, "to": v(0, 0), "time": 0.5}], **follow("First"))


S4_CLAWS = [saw("Claw%d" % (i + 1), v(80 + 86 * i, 480), 46, behind_terrain=True, start_hidden=True, steps=[{"rise": 0.25, "z": 0}], **follow("Second", 7.1 + 0.13 * i))
            for i in range(11)]
# Every shape is made by a short touch: "dir l|wait 5|dir 0" = one step to the left, and he stands there tall.
S4_PRESS = f("dir r|wait 200")          # flat in the low place until the teeth are gone and it comes up again
S4_CORNER = f("to 310|dir l|to 120|dir 0|wait 145|dir r")   # the other way: tall under the gap, back where he came from
S4_GAP1 = f("to 842|dir l|wait 5|dir 0|wait 96")
S4_GAP2 = f("to 798|jump 13|to 716|dir 0|grounded|wait 82")
S4_GAP3 = f("to 932|wait 8|dir l|wait 5|dir 0|wait 95")
S4_UNDER = f("dir r|to 1185|wait 20|dir l|wait 5|dir 0")
S4_LAST = f("wait 130|dir l|jump 13|to 1084|dir r|wait 4|dir 0|wait 95|dir l|clear 120")
S4_ROWS_RUN = S4_GAP1 + S4_GAP2 + S4_GAP3
S4_SOLUTION = S4_PRESS + S4_ROWS_RUN + S4_UNDER + S4_LAST
S4_TEETH = {"count": 1, "ceiling": True, "up_at_start": True, "up_time": -1.0, "visual_hazard": True}

STAGE4 = {
    "spawn": v(200, 480), "kill_y": KILL_Y, "props": props(480),
    "solids": [r(0, 0, 1296, 120), r(0, 120, 48, 600), r(1248, 120, 48, 600), r(48, 480, 348, 240), r(396, 500, 120, 220), r(516, 480, 100, 240), r(616, 576, 48, 144),
               r(664, 480, 72, 240), r(736, 576, 48, 144), r(784, 480, 60, 240), r(844, 576, 48, 144), r(892, 480, 356, 240)],
    "nodes": [
        line("First", S4_ON, 1),
        trap("Size", "size_rule", follow("First")),
        block("Ceiling", r(48, 120, 1200, 168), steps=[{"to": v(0, -168), "time": 0.06, "hide": True}], **follow("First")),
        block("PitLid", r(396, 480, 120, 20), steps=[{"to": v(0, 20), "time": 0.1}, {"wait": 2.6, "to": v(0, 0), "time": 0.2}], **follow("First")),
        S4_slab("SlabLeft", 48, 36), S4_slab("SlabRight", 132, 854),
        trap("TeethLeft", "hidden_spikes", dict(S4_TEETH, spikes_pos=v(54, 120), rides_on=Path("../SlabLeft"))),
        trap("TeethRight", "hidden_spikes", dict(S4_TEETH, spikes_pos=v(139, 120), count=35, rides_on=Path("../SlabRight"))),
        line("SlabGone", -900, 0, **follow("First", 2.6)),
        line("Second", S4_B, 1, armed_by=Path("../SlabGone")),
    ] + [block("Crack%d" % (i + 1), r(x, 480, 48, 96), steps=[{"to": v(0, 96), "time": 0.2, "hide": True}], **follow("Second")) for i, x in enumerate(S4_CRACKS)] + [
        spikes_up("CrackTeeth%d" % (i + 1), x, 576, 2) for i, x in enumerate(S4_CRACKS)] + [
        block("Curtain", r(986, -192, 24, 312), steps=[{"to": v(0, 312), "time": 0.25}], **follow("Second")),
        block("Step", r(S4_STEP[0], 480, S4_STEP[1], 32), steps=[{"to": v(0, -48), "time": 0.25}], **follow("Second")),
        block("Slit", r(S4_STEP[0], 480, S4_STEP[1], 16), steps=[{"to": v(0, -16), "time": 0.08}, {"wait": 6.8, "to": v(0, 0), "time": 0.2, "hide": True}], **follow("Second")),
        saw("Guard", v(S4_DOOR, 60), 16, behind_terrain=True, patrol_a=v(S4_DOOR, S4_GUARD), patrol_b=v(1136, S4_GUARD), patrol_speed=90.0, patrol_pause=0.4, patrol_on_fire=True, **follow("Second")),
    ] + S4_row(1) + S4_row(2) + S4_row(3) + S4_CLAWS + [
        trap("Exit", "moving_exit", dict({"anchors": [v(S4_DOOR, 480), v(S4_DOOR, 432)], "triggers": [], "hop_linear": True, "hop_time": 0.25}, **follow("Second"))),
    ],
    "def": d(mechanic="size_rule", solution=S4_SOLUTION, naive_dies=True, par=23.0, deaths=(15, 30),
             goal="You are the right size. You are only going the wrong way.", tags=["reading", "timing", "controls"]),
    "name": "Your Size", "map": [
        ("R1", "R45-4-1, -2, -3: the plain room; the ceiling jumps up and has teeth, he is drawn out tall and needs the one gap in them", ["@terrain", "First", "Ceiling", "TeethLeft", "TeethRight"], "RETAINED"),
        ("R2", "R45-4-4: flat and wide; the floor opens and only some of it is left", ["Second"] + ["Crack%d" % i for i in (1, 2, 3)] + ["CrackTeeth%d" % i for i in (1, 2, 3)], "RETAINED"),
        ("R3", "R45-4-5, -6: shut in between two walls, thin, and rows of discs with one gap come down", ["Curtain"] + S4_names(1) + S4_names(2) + S4_names(3), "RETAINED"),
        ("R4", "R45-4-7, -8: small, through a slit to the door, and claws grow out of the floor behind him", ["Slit"] + ["Claw%d" % (i + 1) for i in range(11)], "RETAINED"),
        ("A1", "A45-4-1: nobody changes his shape for him: to the left he is tall and thin, to the right flat and wide, and he keeps the shape of his last step", ["Size"], "ADDED"),
        ("A2", "A45-4-2: the ceiling comes down, and there are two ways out: tall under the gap over the corner he came from, or flat in the low place on the right", ["SlabLeft", "SlabRight", "PitLid", "SlabGone"], "ADDED"),
        ("A3", "A45-4-3: three rows, and the way between their gaps goes over holes: to the right he lies across them, to the left he is thin and has to jump", S4_names(3), "ADDED"),
        ("A4", "A45-4-4: the floor under the door goes up, and the door can only be reached from behind: under it flat, back over it tall", ["Step", "Exit"], "ADDED"),
        ("A5", "A45-4-5: a saw goes to and fro at the height of a tall man's chest, over the last few steps: lie down in front of the door, let it pass, get up behind it", ["Guard"], "ADDED"),
    ],
    "wrong": [
        ("over the low place and on", f("dir r|to 440|jump 30|wait 200"), ["SlabRight"]),
        ("tall in the open", f("to 310|dir l|to 230|dir 0|wait 200"), ["SlabRight"]),
        ("lie flat under the first row", S4_PRESS + f("to 822|dir 0|wait 200"), ["Second"]),
        ("reference: walk from one gap to the next", S4_PRESS + S4_GAP1 + f("dir l|wait 200"), ["Second"]),
        ("stay where the first gap was", S4_PRESS + S4_GAP1 + f("wait 200"), ["Second"]),
        ("rest after the third row", S4_PRESS + S4_ROWS_RUN + f("wait 200"), ["Claw10"]),
        ("walk straight to the door", S4_PRESS + S4_ROWS_RUN + S4_UNDER + f("wait 130|dir l|jump 13|wait 90"), ["Guard"]),
    ],
    "views": {"frames": [150, 455]},
    "why": "In the reference the shapes come at fixed places and he only has to know them. Here the shape is his own doing: every danger asks for one of the two, and the way he must go asks for the other.",
    "decisions": [
        "Not mirrored: the plain room with Nib at the left and the door at the right is the common opening of all five stages",
        "The jumps back of the reference (R45-4-1, -4, -5) are left out: swapped places are the theme of stage 2",
        "Tall 12 x 108, flat 96 x 12 (reference about 20 x 270 and 240 x 40), 0.15 s from one to the other; what gets smaller goes first, what gets larger only as far as there is room. In the slit a step to the left makes him small, not tall",
        "One step to the left is about 25 long: the gaps are 48 wide and he 9 (what can be hurt), so he may be 21 off",
        "UNKNOWN: whether the claws of the reference kill by their picture -> half saws, which kill as they look",
    ],
}


# ---- 045·5 ----
S5_FLOOR = 600.0
S5_DOOR = 552.0
S5_PLACES = [864.0, 576.0, 864.0, 1152.0]     # the door stands at the next one after every press


def s5_row(name, line_y, y, speed, holes=(), second=False, **kw):
    """A row of saws from wall to wall: up out of the floor or down out of the ceiling once he has sunk to `line_y`. `second`: the back row of a
    wall, half a saw to the side, so that nobody fits between the two."""
    p = {"line_y": float(line_y), "first": v(96 if second else 72, y), "count": 24 if second else 25, "holes": list(holes), "move": v(0, speed), "gone": 860.0}
    p.update(kw)
    return trap(name, "skip_piece", p)


def s5_fly(name, line_y, x, speed, **kw):
    """One saw out of a side wall, always as high as he is."""
    return trap(name, "skip_piece", dict({"line_y": float(line_y), "first": v(x, line_y - 18), "count": 1, "move": v(speed, 0), "gone": 1400.0, "level": 60.0}, **kw))


S5_GAP = f("dir r|to 650|dir 0|close First -52")                                               # the first row through its gap ...
S5_LEAP = f("dir r|to 316|dir 0|close First 65|jump 3|close WallB -60")                        # ... or over him with a press; he already hangs over a gap of the wall
S5_RIGHT = S5_GAP + f("dir r|to 938|dir 0|close FromRight 90|jump 3|close FromLeft 90|jump 3")  # the wall through its right gap, two single ones, a press for each
S5_BIG = S5_RIGHT + f("close Fourth 80|jump 3|close Fourth -80")                               # big: the fourth row has no gap
S5_OVER = S5_BIG + f("dir l|to 888|dir 0")                                                     # the last wall's gap over the middle place of the door
S5_SOLUTION = S5_OVER + f("close Late 90|jump 3|close Later 90|jump 3|clear 400")              # both presses count for the door too

STAGE5 = {
    "spawn": v(76, 130), "kill_y": KILL_Y, "props": props(S5_FLOOR),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 130, 56, 30), r(48, S5_FLOOR, 1200, 120)],
    "nodes": [
        spikes_up("Teeth", 48, S5_FLOOR, 50),
        trap("Light", "control_rule", {"show_cue": False, "phys_run_speed": 260.0, "phys_gravity": 640.0, "phys_max_fall": 25.0, "phys_jump_velocity": -250.0, "phys_stop_time": 0.17}),
        s5_row("First", 138, 628, -120, (12, 13)),
        s5_row("WallA", 215, 628, -120, (5, 6, 18, 19)),
        s5_row("WallB", 215, 688, -120, (4, 5, 6, 17, 18, 19), second=True),
        s5_fly("FromLeft", 275, 20, 200),
        s5_fly("FromRight", 275, 1276, -200),
        trap("Deep", "skip_piece", {"line_y": 332.0, "support_only": True}),
        trap("Big", "body_dome", dict({"dome_rect": r(60, 600, 0, 0), "custom_scale": v(2, 2), "delay": 0.0, "grow_time": 0.4, "revert_after": 3.0, "rearm_on_exit": False}, **follow("Deep"))),
        s5_row("Fourth", 345, -30, 160),
        s5_row("LastA", 375, -30, 120, (10, 11, 16, 17)),
        s5_row("LastB", 375, -90, 120, (9, 10, 11, 15, 16, 17), second=True),
        s5_fly("Late", 425, 1276, -260),
        s5_fly("Later", 425, 20, 200),
        ("trap", "Exit", {"script": "moving_exit", "anchors": [v(S5_PLACES[0], S5_DOOR)], "triggers": [], "door_enter_airborne": True}),
        trap("Hop", "skip_piece", {"carries": Path("../Exit"), "places": [v(x, S5_DOOR) for x in S5_PLACES], "pillar": v(48, 48), "support_only": True}),
    ],
    "def": d(mechanic="skip_piece", solution=S5_SOLUTION, par=20.0, deaths=(20, 45),
             goal="The game drops a second whenever you touch it. You will want to touch it.", tags=["saw", "controls", "timing", "reading", "exit"]),
    "name": "Dropped Frames",
    "map": [
        ("R1", "R45-5-1: a tall open room, a small ledge high up, the door low at the other side on a pillar; he hardly weighs anything, Jump does nothing in the air", ["Light", "Exit", "@terrain"], "RETAINED"),
        ("R2", "R45-5-2, -3: a row of round things rises through the whole room and stands somewhere else all of a sudden", ["First"], "RETAINED"),
        ("R3", "R45-5-4: a single one comes across, and it too stands somewhere else all of a sudden", ["FromRight"], "RETAINED"),
        ("R4", "R45-5-5: the door and its pillar are suddenly somewhere else, and back again; who comes down beside it dies", ["Hop", "@exit"], "RETAINED"),
        ("A1", "A45-5-1: the game does not skip by the clock but whenever he presses a button: everything except him is a second further on, the door at its next place. "
               "The first row goes past through its gap, or a press takes it over him", ["First", "Hop"], "ADDED"),
        ("A2", "A45-5-2: a wall of two rows is thicker than one second: a press leaves him in it. It has two gaps, and every press on the way there brings it a second nearer", ["WallA", "WallB"], "ADDED"),
        ("A3", "A45-5-3: one from each side, always as high as he is, so there is no sinking out of their way: a press each, or one for both in the middle", ["FromLeft", "FromRight"], "ADDED"),
        ("A4", "A45-5-4, out of stage 4 for three seconds: he is twice his size, just as a row without a gap comes from above: the press has to be later than the others", ["Deep", "Big", "Fourth"], "ADDED"),
        ("A5", "A45-5-5: the last wall has its gaps over two of the door's places, and while he waits in one two more come that ask for a press. The door goes on with every one of them: "
               "count, or put it right with quick presses", ["LastA", "LastB", "Late", "Later"], "ADDED"),
    ],
    "wrong": [
        ("straight to the far wall and down along it, as in the reference", ["dir r", "wait 1200"], ["First"]),
        ("a press for the wall, as for the first row", f("dir r|to 480|dir 0|close First 65|jump 3|close WallA 80|jump 3|wait 400"), ["First", "WallA"]),
        ("through the wall and then no press at all", S5_GAP + f("dir r|to 938|dir 0|wait 600"), ["WallA", "FromRight"]),
        ("the big one presses as early as the small one", S5_RIGHT + f("close Fourth 130|jump 3|wait 300"), ["Big", "Fourth"]),
        ("stay where the first wall was open", S5_BIG + ["wait 600"], ["LastA"]),
        ("hang over the door and touch nothing", S5_OVER + ["wait 600"], ["Late"]),
        ("a press too many in front of the door", S5_OVER + f("close Late 90|jump 3|wait 10|jump 3|wait 400"), ["Late", "Later"]),
    ],
    "views": {"frames": [300, 760]},
    "why": "In the reference things jump by the clock and none of it was seen to kill: its owner cleared it in the second life. Ours makes the fault his own doing: every press is a step for him and a second for everything else, "
           "so steering has a price, and the button that does nothing in the air becomes the best one he has.",
    "decisions": [
        "Mirrored: he starts high at the left; the door's first place is right of the middle",
        "He sinks at 25 (reference 35.6), steers at 260 (reference 243), glides on for 22 pt",
        "UNKNOWN: whether the row and the single one kill in the reference (he never touched them) → saws, they do",
        "UNKNOWN: whether the reference's jumps go by time or by height (both lives sank alike) → ours go by neither, but by the buttons",
        "Holding and letting go do not count, only pressing; a button held since the last life does not count either",
        "Nothing shows before a skip; what has skipped leaves a fading picture where it was, so the leap can be read",
        "Ways through: the first row by its gap or by a press; the wall by its left or its right gap; the last wall over the place in the middle (two presses later the door is there again) or over the left one",
        "He may land on the pillar beside the door: the press that takes him to it takes the pillar away, the next but one brings it back (tested: not stuck, 16 frames of landing window)",
        "The ledge is safe for as long as he likes: the rows wait for his height. There he can try the buttons and see the door go",
        "Teeth on the floor instead of an open bottom: sinking out of the picture would take ten seconds",
    ],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
