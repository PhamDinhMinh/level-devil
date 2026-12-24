# Level 044 · Insert Coin (D7). Batch 14 — built without a stop at the design gate (owner, 2026-12-23; built 2026-12-24), not in production.
# Research: docs/research/batch14_l44_measured.md (authoritative). The level's idea: every stage is another old arcade machine, and Nib is a part of it: in each
# the same three buttons do something else (Player.ride). Owner, 2026-12-24: some stages of the reference are only learnt by heart; ours leave a choice.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Insert Coin",
    "reference": "reference L44",
    "goal": "Three buttons. Find out what they do today.",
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


# ---- 044·1 ----
# Nib is the ball. Left / Right move both paddles against each other (the button's own side goes down); where he meets a paddle decides where he goes.
S1_SERVE = "press r|wait 4|press 0"
S1_SOLUTION = f(S1_SERVE, "meet 6|meet -48|meet 48|meet -10", "meet -38", "meet -48 641|meet 48")      # the door is on the left now: feint up, meet it below
STAGE1 = {
    "spawn": v(648, 342), "kill_y": KILL_Y, "props": props(576),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 0, 1200, 72), r(48, 576, 1200, 144)],
    "nodes": [
        ("exit", "Exit", {"position": v(1104, 348), "enabled": False, "enter_airborne": True}),
        ("spikes", "TeethL", {"position": v(48, 72), "count": 21, "direction": "r"}),
        ("spikes", "TeethR", {"position": v(1236, 72), "count": 21, "direction": "l"}),
        trap("PaddleL", "pong_paddle", {"side": -1, "middle_x": 144.0}),
        trap("PaddleR", "pong_paddle", {"side": 1, "middle_x": 1152.0}),
        trap("MidSaw", "pong_saw", {"line_x": 648.0, "radius": 28.0}),
        trap("LyingDoor", "pong_door", {"exit_path": Path("../Exit")}),
        trap("Ball", "pong_ride", {"paddle_l": Path("../PaddleL"), "paddle_r": Path("../PaddleR"), "saw": Path("../MidSaw"),
                                   "door": Path("../LyingDoor"), "field": r(48, 72, 1200, 504),
                                   "speeds": [220.0, 240.0, 260.0, 280.0, 300.0, 320.0]}),
    ],
    "def": d(mechanic="pong_ride", solution=S1_SOLUTION, par=26.0, deaths=(10, 22), tags=["reading", "timing", "controls", "reactive"],
             goal="Keep the ball in play. You are the ball."),
    "name": "Two Paddles",
    "map": [
        ("R1", "R44-1-1: he hangs in the middle of the field until the first button, then he is the ball", ["Ball"], "RETAINED"),
        ("R2", "R44-1-2: Left and Right move both paddles, one up and the other down, at 200 pt/s; Jump does nothing", ["PaddleL", "PaddleR"], "RETAINED"),
        ("R3", "R44-1-3, -9: straight lines, floor, ceiling and the fronts of the paddles throw him back; whoever gets past a paddle ends in the teeth of the wall",
         ["Ball", "TeethL", "TeethR", "@terrain"], "RETAINED"),
        ("R4", "R44-1-6: on his way to the second hit both paddles lose a quarter of their length", ["PaddleL", "PaddleR"], "RETAINED"),
        ("R5", "R44-1-7: a third of a paddle grows teeth", ["PaddleL", "PaddleR"], "RETAINED"),
        ("R6", "R44-1-8, -10: in the end the door lies sideways on the front of a paddle and goes up and down with it", ["LyingDoor", "@exit"], "RETAINED"),
        ("A1", "The spot decides the way: the upper third of a paddle sends him up, the lower third down, the middle straight on; the first button decides the side of the "
               "serve. In the reference every life flies the same path (R44-1-4)", ["Ball"], "ADDED"),
        ("A2", "The teeth come out on both paddles, exactly where he touched them last: never the same third twice running", ["PaddleL", "PaddleR"], "ADDED"),
        ("A3", "From the second hit on a saw sits in the middle of the field at the height at which he last came through: over it or under it, but not the same way again",
         ["MidSaw"], "ADDED"),
        ("A4", "The door hangs where he touched last, on whichever side that was. As he comes through the middle towards it, it slides to the end he is not aiming at, once, and "
               "his teeth are back where it hung. It only goes where it can still be met", ["LyingDoor"], "ADDED"),
        ("A5", "Every hit makes him faster, 220 to 320 pt/s across", ["Ball"], "ADDED"),
    ],
    "wrong": [
        ("serve and wait", ["press r", "wait 4", "press 0", "wait 900"], ["Ball"]),
        ("hold one button", ["press l", "wait 1200"], ["Ball"]),
        ("the way of the reference: any place on the paddle will do", f(S1_SERVE, "meet 0|meet 0|meet 0|meet 0"), ["PaddleR"]),
        ("the end of the paddle that is about to go", f(S1_SERVE, "meet 0|meet -90|wait 200"), ["Ball"]),
        ("back through the middle the way he came", f(S1_SERVE, "meet 0|meet 36|meet -48|wait 200"), ["MidSaw"]),
        ("straight at the door", S1_SOLUTION[:-2] + ["meet 0"], ["LyingDoor"]),
        ("late for the door, on the teeth", S1_SOLUTION[:-1] + ["meet 0"], ["LyingDoor"]),
    ],
    "why": "In the reference he flies the same path in every life, so six heights learnt by heart are enough. In ours he steers himself: every touch is a choice of three, less the one he "
           "took last there, and paddle, saw and door answer that choice.",
    "decisions": [
        "Two ways on purpose (owner, 2026-12-24: not learnt by heart, let them go left or right): the serve to either side, over or under the saw, two thirds of a paddle at every "
        "hit, and the door now or a round later (meet the free third beside it). All played by tests: suite 55, 55_batch14_s1",
        "The paddles go 48 pt into ceiling and floor, so that at least two thirds of them can be brought to every height; only one has teeth, so there is always a way",
        "His height decides nothing about the speed: he always needs the same time from paddle to paddle (3.9 to 2.9 s), more than the longest way of a paddle (2.3 s)",
        "The door: whoever aims at it until it slides has about 1 s to follow (tried: 0.3 to 1.0 s), and whoever is too late and meets the free third only plays another round. "
        "Whoever aims at the other end first makes it stay or come to him",
        "UNKNOWN in the reference: what its paddle teeth do (nobody touched them). Ours kill",
        "UNKNOWN in the reference: whether a held Jump does anything. Ours: nothing",
        "The end of a paddle throws him up or down behind its front (R44-1-5); he is lost then, as there",
    ],
}


# ---- 044·2 Centre of Attention --------------------------------------------------------------------------------------------------------------------
# He runs round a ring, his feet to the middle (rim_ride.gd). Angles: 0 = the top, + = clockwise. The room is an octagon round the same middle.
S2_X, S2_Y = 648.0, 352.0
S2_R = 228.0                                                                                       # of the circle of his middle
S2_A = 300.0                                                                                       # from the middle to a wall of the octagon
S2_C = S2_A * (2 ** 0.5 - 1)                                                                       # half a wall


def S2_corner(sx, sy):
    """The ground that cuts off one corner of the room."""
    x, y = S2_X + sx * S2_A, S2_Y + sy * S2_A
    return [(x, y), (x - sx * (S2_A - S2_C), y), (x, y - sy * (S2_A - S2_C))]


def S2_throw(name, aim, count, gap, speed, radius, src, delay, **kw):
    return trap(name, "rim_thrower", dict({"ride": Path("../Ring"), "aim": Sn(aim), "count": count, "gap": gap, "speed": speed, "ball_radius": radius},
                                          **dict(follow(src, delay), **kw)))


S2_DANCE = f(
    "press {0}|wait 235|press 0",                                                                  # he runs from what aims at him, and stops when the first one aims ahead
    "wait 40|press {0}|wait 38|press 0|wait 39|press {0}|wait 39|press 0",                         # go, stop, go, stop: every time the other thing
    "wait 109|press {0}|wait 40|press 0|wait 56|press {0}|wait 40|press 0|wait 56|press {0}|wait 38|press 0",      # forks: stand, then go
    "wait 40|press {0}|wait 20|press 0|wait 37|press {0}|wait 20|press 0|wait 37|press {0}|wait 20|press 0|wait 37|press {0}|wait 30|press 0")   # the wheels: always a step on


def S2_way(side):
    return [x.format(side) for x in S2_DANCE]


S2_SOLUTION = S2_way("r") + f("wait 123|press l|rim 30|press 0|wait 54|press l|rim 353|press r|rim 135|press 0|clear 200")      # behind the wheels to the door, and back to where it has gone
S2_LEFT = S2_way("l") + f("wait 80|press l|rim 174|press r|rim 315|press 0|clear 200")                                         # the other way round: the door is free at once


STAGE2 = {
    "spawn": v(S2_X, S2_Y - S2_R + 18), "kill_y": KILL_Y, "props": props(S2_Y + S2_A),
    "solids": [r(0, 0, S2_X - S2_A, 720), r(S2_X + S2_A, 0, 1296 - S2_X - S2_A, 720), r(S2_X - S2_A, 0, 2 * S2_A, S2_Y - S2_A),
               r(S2_X - S2_A, S2_Y + S2_A, 2 * S2_A, 720 - S2_Y - S2_A)],
    "slopes": [S2_corner(-1, -1), S2_corner(1, -1), S2_corner(-1, 1), S2_corner(1, 1)],
    "nodes": [
        trap("Ring", "rim_ride", {"center": v(S2_X, S2_Y), "radius": S2_R, "turn_speed": 90.0}),
        S2_throw("Chasers", "at", 6, 0.3, 425.0, 12.0, "Ring", 1.2),
        S2_throw("Leaders", "lead", 5, 0.65, 380.0, 20.0, "Ring", 3.7, look=Sn("cog"), grow=0.3),
        S2_throw("Forks", "fork", 3, 1.6, 380.0, 20.0, "Ring", 7.6, look=Sn("cog"), grow=0.3),
        S2_throw("After", "at", 3, 1.6, 425.0, 12.0, "Ring", 8.1),
        S2_throw("Wheels", "at", 4, 0.95, 150.0, 48.0, "Ring", 12.6, look=Sn("claws"), grow=0.6, stay_at=258.0, roll_speed=26.0, roll_after=0.2),
        S2_throw("Hurry", "at", 0, 1.3, 425.0, 12.0, "Wheels", 0.6, fire_signal=Sn("rolling")),
        trap("Exit", "moving_exit", {"anchors": [v(S2_X, S2_Y)], "triggers": [], "door_enter_airborne": True}),
        trap("Door", "rim_door", dict({"ride": Path("../Ring"), "exit": Path("../Exit"), "places": [315.0, 135.0]}, **follow("Wheels", 0.0, "rolling"))),
    ],
    "def": d(mechanic="rim_ride", solution=S2_SOLUTION, par=28.0, deaths=(12, 25), goal="Whatever you are doing, stop doing it.",
             tags=["reactive", "timing", "reading", "saw"]),
    "name": "Centre of Attention",
    "map": [
        ("R1", "R44-2-1, -2, -3: he runs round a ring nobody has explained, his feet to the middle, one round in 4 s; Left is anticlockwise everywhere, he "
               "stands at once, Jump does nothing, and nothing begins before he runs", ["Ring", "@terrain", "@spawn"], "RETAINED"),
        ("R2", "R44-2-4, -5: small ones fly out of the middle to the place where he is at that moment: whoever runs on is gone when they come", ["Chasers"], "RETAINED"),
        ("R3", "R44-2-6: big wheels come slowly and stay at the rim, in his way (there: at four fixed places; ours: see A3)", ["Wheels"], "RETAINED"),
        ("R4", "R44-2-9: at the end the door comes out of the middle and stands on his ring", ["Exit", "Door"], "RETAINED"),
        ("A1", "the cogs think ahead: they fly to where he will be if he goes on as he does. Running round and round, which clears the whole reference up to the "
               "wheels, runs into the first one; standing still does not help either, then it flies to where he stands. Every time he has to change his mind", ["Leaders"], "ADDED"),
        ("A2", "two cogs at once, to both sides of him: now standing still is right, and half a second later a small one comes for whoever still stands. Left "
               "or right, both are free", ["Forks", "After"], "ADDED"),
        ("A3", "the wheels fly to where he is, not to fixed places: he puts up his own walls. Always a step on in one direction and they stand in a heap; "
               "a round in between and he sits in a cell. Then they roll, against the way he ran last, and small ones fly at whoever waits", ["Wheels", "Hurry"], "ADDED"),
        ("A4", "two holders, and the door goes to the one he is farther away from; when he comes near it leaves once more, through the middle, to the other side",
         ["Door"], "ADDED"),
    ],
    "wrong": [
        ("one step, then he looks what happens", f("press r|wait 6|press 0|wait 300"), ["Chasers"]),
        ("round and round: the way that clears the reference", f("press r|wait 900"), ["Leaders"]),
        ("he sets off as the two come", S2_way("r")[:11] + f("wait 50|press r|wait 200"), ["Forks"]),
        ("he stays where the two have spared him", S2_way("r")[:11] + f("wait 400"), ["After"]),
        ("a whole round while the wheels come", S2_way("r")[:23] + f("wait 40|press r|wait 600"), ["Wheels"]),
        ("he goes on into his own heap", S2_way("r") + f("wait 123|press r|wait 400"), ["Wheels", "Door"]),
        ("he waits at a holder until the door comes to him", S2_way("r") + f("wait 60|press r|rim 135|press 0|wait 400"), ["Door", "Hurry"]),
    ],
    "why": "In the reference one finger on Right is enough for everything that flies, and the one thing to know (stand at the top right when the wheels come) is learnt "
           "by dying there. Ours has no place and no direction that is right: each kind has one rule, and he has to read which kind it is.",
    "decisions": [
        "Owner, 2026-12-24 (not a stage to learn by heart): nothing is on a list. Every throw asks where he is and how he runs in that moment; the same inputs give the same stage",
        "Both ways lead through, on purpose: the whole stage can be played clockwise or anticlockwise, after every fork he may go to either side, and the door can be reached "
        "round either side of the wheels (solution and, in suite 55, the anticlockwise way, which is a different end)",
        "\"Ahead\" is his average over the last 0.3 s, so trembling on the spot counts as standing and does not fool the cogs",
        "0 of 180 blind tapping rhythms (8 to 40 frames on, 4 to 40 off) clear the stage; a player who only reacts (up to 22 frames after a thing has come out) does, both ways round",
        "A small saw = where you are, a cog = where you will be, two cogs = both sides, a wheel = a wall: four looks, four rules, all existing pieces",
        "The ring is drawn as a thin line (there nothing shows it): with the walls farther out he would seem to run on nothing",
        "UNKNOWN in the reference: how far the wheels roll back after they have met at the left, ours roll round for good. Jump was pressed four times there and did nothing; the same here",
        "Nothing runs before he first runs; whoever waits at the end is not stuck: the wheels roll on and bring every place past him",
    ],
}


# ---- 044·3 ----
S3_F = (240, 104, 816, 480)          # the field; the terrain is the frame round it
# Three ways through, all played by the bot. The solution: over the left edge, then the long way round. S3_B: never over an edge, the door is
# driven into the right side. S3_C: after the door over the right edge, the short way (tests/suites/test_55_batch14_s3.gd plays B and C).
S3_A = f("ship 775 189 30 150|hang 845 366 60|ship -460 288 30 150|ship 317 179 30 240|hang 641 242 60|ship 936 203 30 190|ship 752 282 30 190|clear 300")
S3_B = f("ship 521 537 30 110|ship 288 261 30 110|ship 940 317 30 240|ship 453 395 30 110|clear 300")
S3_C = f("ship 560 540 30 110|ship 1608 417 30 190|ship 955 449 30 240|ship 936 520 30 190|clear 300")


def s3_teeth(name, x, y, n, sig, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, y), "count": n, "up_time": -1.0, "visual_hazard": True}, **follow("Field", signal=sig), **kw))


STAGE3 = {
    "spawn": v(648, 362), "kill_y": KILL_Y, "props": props(584),
    "solids": [r(0, 0, 1296, 104), r(0, 584, 1296, 136), r(0, 104, 240, 480), r(1056, 104, 240, 480)],
    "nodes": [
        trap("Ship", "ship_ride", {"field": r(*S3_F)}),
        trap("Field", "cog_field", {
            "ship": Path("../Ship"), "door": Path("../Exit"), "field": r(*S3_F),
            "cogs": [{"at": v(960, 170), "vel": v(45, -47), "r": 18.0}, {"at": v(330, 180), "vel": v(0, -22), "r": 18.0},
                     {"at": v(960, 520), "vel": v(-62, -44), "r": 18.0}, {"at": v(330, 520), "vel": v(-20, 40), "r": 18.0}],
            "ears": 1, "hunt_speed": 70.0, "silence": 3.0,
            "big": 0, "big_r": 50.0, "grow_after": 3.0, "grow_time": 1.0, "big_speed": 48.0, "big_turn": 60.0,
            "pieces": 2, "piece_speed": 85.0, "spread": 90.0,
            "door_out": 180.0, "door_speed": 62.0, "door_fear": 190.0, "door_hops": 1, "hop_near": 80.0}),
        s3_teeth("TeethLeft", 240, 104, 20, "shut_sides", wall_dir=1),
        s3_teeth("TeethRight", 1044, 104, 20, "shut_sides", wall_dir=-1),
        s3_teeth("TeethTop", 240, 104, 34, "shut_ends", ceiling=True),
        s3_teeth("TeethBottom", 240, 572, 34, "shut_ends"),
        ("exit", "Exit", {"position": v(960, 194), "enter_airborne": True}),
    ],
    "def": d(mechanic="ship_ride", solution=S3_A, par=29.0, deaths=(12, 30), tags=["controls", "momentum", "reactive", "exit", "chase", "bait"],
        goal="Push, and be gone: somebody always hears the engine."),
    "name": "Loud Engine",
    "map": [
        ("R1", "R44-3-1…4: he is a ship: Left / Right turn him, Jump pushes him the way his head points, he brakes slowly by himself, the edges join", ["Ship"], "RETAINED"),
        ("R2", "R44-3-5…7: four cogs near the corners drift off with his first button; after some seconds one of them grows large", ["Field"], "RETAINED"),
        ("R3", "R44-3-8: a small door flies about in the field, turning, and takes him out of the air", ["Field", "@exit"], "RETAINED"),
        ("A1", "Every push is heard: the nearest small cog turns to the place he pushed at. Three seconds of silence, and it comes to look", ["Field"], "ADDED"),
        ("A2", "The door does not come by itself: it is in the large cog, which follows him. He has to lead it into a small one, and that breaks both", ["Field"], "ADDED"),
        ("A3", "An edge lets him through once: when he is through, teeth close it and the one opposite", ["TeethLeft", "TeethRight", "TeethTop", "TeethBottom"], "ADDED"),
        ("A4", "The door runs from him, along the edges into a corner; the first time he is on it, it dashes out over the nearest edge and in on the other side", ["Field", "@exit"], "ADDED"),
    ],
    "wrong": [
        ("hang still at the left and let the door come (this clears the reference)", f("hang 325 282 1200"), ["Field"]),
        ("turn on the spot and look round", f("press r|wait 1200"), ["Field"]),
        ("straight up over the edge, and again", f("ship 700 -100 30 240|ship 700 -400 30 240"), ["TeethTop"]),
        ("after the door over the right edge, and later out there again", f("ship 560 540 30 110|ship 1608 417 30 190|ship 800 417 30 190|ship 1300 449 30 240"), ["TeethRight"]),
        ("rest in front of the large cog", f("ship 400 300 30 190|ship 400 420 30 110|hang 330 344 600"), ["Field"]),
        ("break it, then wait for the door on the other side", f("ship 560 540 30 110|ship 940 417 30 190|hang 1000 417 600"), ["Field"]),
    ],
    "views": {"frames": [600, 900], "dev_on": 2},
    "why": "In the reference the cogs run off a list and the door comes after 12.5 s to whoever hangs still. Here the cogs listen to him, the door has to be freed by "
           "leading one cog into another, and then it runs; and every edge he uses is gone.",
    "decisions": [
        "Owner's remark on Level 44 (no stage learnt by heart): nothing runs on a list. Before his first button nothing moves; after it every turn of a cog answers a push of his.",
        "Two ways are meant at two places. The large cog can be led into any of the three small ones. The door can be driven into a side or corner without ever using an edge (safe, longer), "
        "or he goes after it over the edge it dashed through (short, but that pair of edges is closed afterwards).",
        "Only the nearest small cog hears a push. With all of them hearing, a model player with the owner's reaction hardly got past four seconds.",
        "The two pieces of a broken cog hear nothing and fly off to the sides: right after the break he is close to them.",
        "An edge also closes 1.5 s after he used it if he stays on it: otherwise he could go to and fro over it for ever.",
        "Nobody gets into the door while it dashes: it would hit him by luck.",
        "The cogs and the door do not look over an edge (they turn to him straight across the picture); only he can use that.",
        "His middle decides about an edge. He goes under the frame there and his other half is seen on the other side; that half cannot be hurt.",
        "UNKNOWN in the reference: a top speed (none seen up to 263 pt/s), and what the door does after more than 20 s.",
    ],
}


# ---- 044·4 ----
# Two switches, crosswise: the low one opens the roof of the door's shaft, the high one the gate in its side.
S4_ROCK = [
    r(0, -192, 1296, 240), r(0, 48, 48, 672), r(1248, 48, 48, 672), ground(48, 1200, 528),
    r(48, 192, 60, 48), r(228, 192, 120, 48),          # roof of the door's shaft, the hatch between them
    r(300, 240, 48, 168),                              # its wall, the gate under it
    r(348, 352, 132, 48), r(660, 352, 144, 48),        # ceiling of the chamber, open from 480 to 660
    r(852, 352, 96, 176), r(804, 352, 48, 48), r(948, 432, 48, 96), r(996, 480, 48, 48),      # the rock between the chamber and the start, its steps
    r(858, 178, 84, 44),                               # the island between the two passes
]


def s4_tooth(name, x, y, way):
    return ("spikes", name, {"position": v(x, y), "count": 1, "direction": way, "visual_hazard": True})


# The pieces of the way, for the solution, the second way and the wrong routes. ship / hang: his middle.
S4_UP = f("wait 30|ship 1060 330 40 120")                                                      # round the shelf
S4_HIGH = f("hang 1012 286 70|ship 1030 140 40 100|ship 780 120 40")                           # shows himself low, goes high
S4_LOW = f("ship 1020 130 20 100|hang 1050 230 60|ship 980 286 30|ship 780 285 40 110")        # the other way about
S4_PRESS = f("hang 570 250 90|hang 570 440 150|hang 680 470 80|wait 80")                       # into the chamber, down on the switch
S4_OUT = f("hang 560 440 50|ship 545 320 40 130")
S4_POCKET = f("hang 450 250 60|hang 392 226 70|ship 330 120 30 120")                           # under the edge of the roof, then over it
S4_HATCH = f("hang 170 120 60|ship 168 260 30 80|hang 220 440 100|hang 250 470 60|wait 100")
S4_SHELF = f("ship 1060 220 30 100|hang 1180 215 80|turn 0|wait 25|ship 1050 210 30 110")
S4_IN = f("hang 570 270 90|ship 570 390 24 90|ship 540 450 30 90")
S4_GATE = f("ship 330 455 40|ship 265 470 30 90|ship 200 480 14 70|hang 252 480 120|wait 100")
S4_WAY_LOW = S4_UP + S4_HIGH + S4_PRESS + S4_OUT + S4_POCKET + S4_HATCH                         # low switch, hatch
S4_WAY_HIGH = S4_UP + S4_SHELF + S4_HIGH + S4_IN + S4_GATE                                      # high switch, gate (suite 55, s4)

STAGE4 = {
    "spawn": v(1190, 528), "kill_y": KILL_Y, "props": props(528), "solids": S4_ROCK,
    "nodes": [
        trap("Ship", "ship_ride", {"solid": True, "sink": 25.0, "land_speed": -1.0, "land_tilt": -1.0, "bump_speed": -1.0}),
        # the two passes beside the island: the one he comes to first closes
        block("PassHigh", r(876, -82, 48, 130), trigger_rect=r(942, 48, 54, 128), cancel_with=Path("../PassLow"), steps=[{"to": v(0, 130), "time": 0.3}]),
        block("PassLow", r(876, 352, 48, 130), trigger_rect=r(942, 222, 54, 130), cancel_with=Path("../PassHigh"), steps=[{"to": v(0, -130), "time": 0.3}]),
        # the chamber: the switch steps aside; pressed, it opens the hatch and narrows the way out, and the wall starts when he takes off
        block("SwitchLow", r(558, 516, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=r(480, 372, 180, 30),
              hold_triggers=[r(676, 512, 48, 16)], hold_in_turn=True,
              steps=[{"to": v(130, 0), "speed": 150.0}, {"hold": 0, "to": v(130, 6), "time": 0.03}]),
        block("Hatch", r(108, 192, 120, 48), steps=[{"to": v(120, 0), "time": 0.35}], **follow("SwitchLow", 0.0, "step_started", 2)),
        block("Plug", r(660, 352, 60, 48), steps=[{"to": v(-60, 0), "time": 0.25}], **follow("SwitchLow", 1.0, "step_started", 2)),
        block("Wall", r(804, 400, 48, 128), crush=True, hold_triggers=[r(348, 400, 456, 84)], hold_in_turn=True,
              steps=[{"hold": 0, "to": v(-432, 0), "speed": 90.0}], **follow("SwitchLow", 0.0, "step_started", 2)),
        # the shelf over the start: its switch opens the gate, then the shelf takes him up under the ceiling
        block("Shelf", r(1104, 264, 144, 48), behind_terrain=False, crush=True, steps=[{"to": v(0, -216), "speed": 90.0}], **follow("SwitchHigh", 0.9)),
        trap("ShelfTeeth", "hidden_spikes", {"spikes_pos": v(1166, 312), "count": 2, "ceiling": True, "up_at_start": True, "rides_on": Path("../Shelf")}),
        block("SwitchHigh", r(1172, 252, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=r(1160, 248, 48, 16),
              steps=[{"to": v(0, 6), "time": 0.03}], carrier=Path("../Shelf")),
        # the gate sinks; once he is in the mouth of the chamber it comes up again, slowly
        block("Gate", r(300, 408, 48, 120), crush=True, steps=[{"to": v(0, 120), "time": 0.5}, {"hold": 0, "wait": 2.2, "to": v(0, 0), "speed": 30.0}],
              hold_triggers=[r(480, 372, 180, 60)], hold_in_turn=True, **follow("SwitchHigh")),
        trap("GateTeeth", "hidden_spikes", {"spikes_pos": v(348, 408), "count": 5, "wall_dir": 1, "up_at_start": True, "rides_on": Path("../Gate")}),
        trap("Gun", "tracking_gun", {"wall_x": 48.0, "dir": 1, "heights": v(74, 164), "rest_y": 120.0, "zone": r(48, 40, 780, 160)}),
        # the shaft: the door stands where one drops through the hatch, until he is nearly there
        trap("Exit", "moving_exit", {"anchors": [v(104, 528), v(252, 528)], "triggers": [r(48, 340, 162, 188)], "hop_time": 0.4, "arc_height": 0.0, "door_enter_airborne": True}),
        trap("DoorTeeth", "hidden_spikes", dict({"spikes_pos": v(56, 516), "count": 5, "up_time": -1.0, "visual_hazard": True}, **follow("Exit", 0.4))),
        s4_tooth("ToothIsland", 942, 188, "r"), s4_tooth("ToothSlab", 420, 340, "u"), s4_tooth("ToothSlab2", 732, 340, "u"),
        s4_tooth("ToothRoof", 300, 180, "u"), s4_tooth("ToothPocket", 348, 262, "r"), s4_tooth("ToothRock", 960, 420, "u"), s4_tooth("ToothCeiling", 420, 48, "d"),
        s4_tooth("ToothShaftLeft", 48, 270, "r"), s4_tooth("ToothShaftRight", 288, 318, "l"),
    ],
    "def": d(mechanic="ship_ride", solution=S4_WAY_LOW, naive_dies=False, par=40.0, deaths=(20, 40),
             goal="Two switches. Each one opens the other one's way.", tags=["controls", "momentum", "chase", "reactive", "exit", "relocate", "crush"]),
    "name": "One Small Step",
    "map": [
        ("R1", "R44-4-1 to -4: he is a lander. Left / Right turn him, Jump pushes him towards his head, left alone he sinks slowly. Rock never hurts him, however he meets it; single teeth do",
         ["Ship", "@terrain", "ToothIsland", "ToothSlab", "ToothSlab2", "ToothRoof", "ToothPocket", "ToothRock", "ToothCeiling", "ToothShaftLeft", "ToothShaftRight"], "RETAINED"),
        ("R2", "R44-4-5, -6: the switch on the floor of the chamber steps aside when he comes down to it; pressed, it opens the roof of the door's shaft", ["SwitchLow", "Hatch"], "RETAINED"),
        ("R3", "R44-4-7: a second later the way out of the chamber is only half as wide", ["Plug"], "RETAINED"),
        ("R4", "R44-4-8: a wall crosses the chamber and shoves him into a column of teeth (reference: 3 s after the press; ours: as soon as he takes off)", ["Wall", "GateTeeth"], "RETAINED"),
        ("R5", "R44-4-9: high on the side of the start a slab lifts him out of the room (reference: whoever flies there; ours: the shelf with the second switch)", ["Shelf"], "RETAINED"),
        ("A1", "A44-4-1: a second switch on the shelf over the start opens a gate at the foot of the shaft: over the top or through the chamber, both lead to the door", ["SwitchHigh", "Gate"], "ADDED"),
        ("A2", "A44-4-2: above and below the island there is a pass; the one he comes to first closes, the other one stays open", ["PassHigh", "PassLow"], "ADDED"),
        ("A3", "A44-4-3: a cannon on the far wall slides after him and fires at the height he is going to have. Under the edge of the roof it cannot see him", ["Gun"], "ADDED"),
        ("A4", "A44-4-4: the door steps to the other side of its shaft just before he is there, and teeth come up where it stood, whichever way he came in", ["Exit", "DoorTeeth"], "ADDED"),
        ("A5", "A44-4-5: straight up from the start hang two teeth under the shelf", ["ShelfTeeth"], "ADDED"),
    ],
    "wrong": [
        ("straight up into the teeth under the shelf", f("wait 5|jump 200|wait 100"), []),
        ("stay on the shelf after the switch", S4_UP + f("ship 1060 220 30 100|hang 1180 215 80|turn 0|wait 300"), ["Shelf"]),
        ("take off from the switch and hang there", S4_UP + S4_HIGH + S4_PRESS + f("hang 690 440 400"), ["Wall"]),
        ("fly steadily along the roof", S4_UP + S4_HIGH + S4_PRESS + S4_OUT + f("ship 545 130 30 100|ship 170 120 30|wait 100"), ["Gun"]),
        ("the way that clears the reference: over the top, then straight down on the door", S4_WAY_LOW[:-4] + f("hang 170 120 60|ship 150 500 14 200|wait 200"), ["DoorTeeth"]),
        ("through the gate, but too late", S4_UP + S4_SHELF + S4_HIGH + f("hang 570 250 90|hang 570 440 330|ship 330 455 40|wait 200"), ["Gate"]),
        ("through the gate and straight on to the door", S4_UP + S4_SHELF + S4_HIGH + S4_IN + f("ship 330 455 40|ship 110 480 20 170|wait 200"), ["DoorTeeth"]),
    ],
    "why": "The reference has one switch and one way, and whoever knows the chain once flies it. Ours has two switches, each opens the way the other one does not lead to, "
           "and nothing runs off a tape: the pass, the wall, the cannon and the door wait for what he does.",
    "decisions": [
        "naive_dies is off: holding one direction only turns him on the spot. Holding Jump alone dies",
        "Two ways are meant: low switch and hatch (the solution), high switch and gate (S4_WAY_HIGH, suite 55 s4). Whoever is too late at the gate can still press the low switch: no dead end",
        "The first pass he shows himself at closes for good. Showing oneself at one and taking the other is the lesson, not a bypass",
        "Rock never kills, as in the reference (met at up to about 210 pt/s with any side): on a phone the flying is hard enough. Nothing is narrower than 120, only the gate while it closes",
        "The wall waits as long as he stays on the switch: time to plan. After take-off he has about 1.3 s to spare",
        "The cannon does not fire at anyone nearer than 300, so the bullet always takes a second or more; 2.4 s to the next one",
        "UNKNOWN: whether anything faster than 210 pt/s kills in the reference -> it never does in ours",
        "UNKNOWN: whether the slab of R44-4-9 kills by lifting him out or against something above the picture -> ours crushes him under the ceiling, seen",
        "The door takes him in the air as well: landing beside it is luck with this ship, not a question",
    ],
}


# ---- 044·5 ----
# A game with bricks: Nib is the ball. Where he meets the paddle says which way he goes; each row of the wall answers in its own way, and WHERE it answers is his doing.
S5_X0, S5_X1, S5_TOP, S5_FLOOR = 240, 1056, 72, 576
S5_FIELD = r(S5_X0, S5_TOP, S5_X1 - S5_X0, S5_FLOOR - S5_TOP)


def s5_row(name, y, count, gives, **kw):
    p = {"ride": Path("../Ball"), "area": r(S5_X0, y, S5_X1 - S5_X0, 40), "count": count, "gives": gives}
    p.update(kw)
    return trap(name, "brick_row", p)


S5_SERVE = "press r|wait 4|press 0"
S5_RIGHT = S5_SERVE + "|meet 45|meet -50|meet 45|meet 20|meet 40|meet 40|meet -35|meet -35"       # the right half opens first, then the left one
S5_LEFT = S5_SERVE + "|meet 45|meet -50|meet 45|meet 5|meet -30|meet -35|meet -30"                # the same start, then the left half first

STAGE5 = {
    "spawn": v(648, 492), "kill_y": KILL_Y, "props": props(S5_FLOOR),
    "solids": [r(0, 0, S5_X0, 720), r(S5_X1, 0, 1296 - S5_X1, 720), r(S5_X0, 0, S5_X1 - S5_X0, S5_TOP), r(S5_X0, S5_FLOOR, S5_X1 - S5_X0, 720 - S5_FLOOR)],
    "nodes": [
        ("exit", "Exit", {"position": v(648, S5_TOP + 48), "enabled": False, "enter_airborne": True}),
        spikes_up("Teeth", S5_X0, S5_FLOOR, 34),
        s5_row("RowTop", 132, 4, 2),
        s5_row("RowMid", 172, 5, 1, shrinks=True),
        s5_row("RowLow", 212, 6, 0),
        trap("Pad", "pong_paddle", {"lies": True, "middle_x": 648.0, "rest_y": 504.0, "long": 144.0, "short": 108.0}),
        trap("Runaway", "brick_door", {"exit_path": Path("../Exit"), "row": Path("../RowTop")}),
        trap("Ball", "ball_ride", {"paddle": Path("../Pad"), "field": S5_FIELD, "blocks": paths("RowTop", "RowMid", "RowLow"),
                                   "speeds": [340.0], "serve_angle": 40.0, "max_angle": 55.0, "paddle_speed": 330.0}),
    ],
    "def": d(mechanic="ball_ride", solution=f(S5_RIGHT, "clear 300"), par=23.0, deaths=(20, 45),
             goal="Something is behind the wall. Something is also in it.", tags=["controls", "reactive", "reading", "timing"]),
    "name": "Break Out",
    "map": [
        ("R1", "R44-5-1, -2: he stands on a flat paddle over teeth; the first Left or Right sends him off, then the two buttons move the paddle", ["Ball", "Pad", "Teeth", "@terrain"], "RETAINED"),
        ("R2", "R44-5-5, -9: three rows of bricks, a brick he touches is out of the wall and throws him back; the door hangs upside down on the ceiling behind it", ["RowTop", "RowMid", "RowLow", "@exit"], "RETAINED"),
        ("R3", "R44-5-6: with the first brick of the middle row the paddle gets a quarter shorter", ["RowMid", "Pad"], "RETAINED"),
        ("A1", "He can aim: the spot on the paddle decides his way (straight up from its middle, 55 degrees from its ends), and the first button says to which side he starts. In the reference his path is the same in every life (R44-5-1, -4)", ["Ball", "Pad"], "ADDED"),
        ("A2", "Lowest row: a brick that is hit is not gone, it comes down slowly. Hit it again, or it breaks a piece off the paddle", ["RowLow", "Pad"], "ADDED"),
        ("A3", "Middle row: a saw comes out of the hole after him and goes to where he comes down, 0.7 s behind him. Who sends him back the way he came sends him into it; a paddle that stays loses a piece", ["RowMid"], "ADDED"),
        ("A4", "Top row: the door runs from the hole. The first one sends it to the end of the other side, and teeth stay where it hung; a hole on that side too sends it back to the middle, where it stays", ["RowTop", "Runaway"], "ADDED"),
    ],
    "wrong": [
        ("the way of the reference: just be under him, with the middle of the paddle", f(S5_SERVE, "meet 0|meet 0|meet 0|meet 0|meet 0|meet 0|wait 300"), ["RowMid"]),
        ("starts him and looks on", f(S5_SERVE, "wait 400"), ["Ball"]),
        ("keeps the first button held", f("press r|wait 700"), ["Ball"]),
        ("sends him back up the way he came, into the saw", f(S5_SERVE, "meet 45|meet -50|meet 45|meet -30|wait 300"), ["RowLow", "RowMid"]),
        ("the left half is open: over the wall straight to where the door hung", f(S5_SERVE, "meet 45|meet -50|meet 45|meet 5|meet -10|meet -25|meet -40|wait 300"), ["RowTop", "Runaway"]),
        ("the right half is open, and back into the last saw", f(S5_SERVE, "meet 45|meet -50|meet 45|meet 20|meet 40|meet 40|meet 40|meet 0|wait 400"), ["RowMid", "Runaway"]),
        ("always to the same side", f(S5_SERVE, "meet 45|meet 45|meet 45|meet 45|meet 45|meet 45|wait 300"), ["RowMid"]),
    ],
    "views": {"frames": [425, 780]},
    "why": "The reference is a tape: one path, learnt by heart, and at the end a long wait until it crosses the last brick. Here he chooses with every touch where the next hole is, "
           "and what comes out of the wall comes at the place he chose.",
    "decisions": [
        "Two ways are meant, and both are tested: the right half of the wall first or the left half first (from the same start; the first button also mirrors the whole stage). The last step has two ways again: over the wall from a hole at the side, or through the middle.",
        "Bricks hold when he touches them from above (8 times): over the wall he rolls along to the door. The ninth touch lets a slow one fall through, so nobody can hang up there for ever.",
        "The paddle can lose three pieces and always keeps 36 pt; it never kills. What kills are the teeth below, the saws and the teeth where the door hung.",
        "While the door runs it hears no hole: two bricks hit at the joint in the middle count as one side.",
        "UNKNOWN in the reference, chosen here: the very end of the paddle still throws him back up to 10 pt beyond it; a brick hit from the side is out too.",
        "Jump does nothing, as in the reference.",
        "The dullest part of the reference (few bricks left, the same long loop) cannot come up: he aims, and the door never hides behind more than three bricks.",
    ],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
