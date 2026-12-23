# Level 031 · Round and Round (D6). Batch 07 — design approved and G14 approved for now by the owner 2026-12-23, not in production.
# Research: docs/research/batch07_l31_measured.md (authoritative). The level's idea: spiked balls on a circle nobody sees. The motion is one
# plain formula, the same in every life; one step of Nib changes a number in it (radius, speed, way round, or what rides on the circle).
# Rooms are ours: mirrored and wider than the reference's (stages 1-4), other ball places in stage 5. Speeds and times are the measured ones.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.
# Angles (ball_ring): degrees, 0 = right, growing = clockwise on the screen; ball k starts at slots[k].

LEVEL = {
    "name": "Round and Round",
    "reference": "reference L31",
    "goal": "Balls that go round, always the same way, always at the same speed. Until he takes one step too many.",
    "tags": ["timing", "reading", "memory", "keep_moving"],
    "world": 2,
}

KILL_Y = 780.0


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


def ring(name, center, radius, spin, **kw):
    return trap(name, "ball_ring", dict({"center": center, "radius": float(radius), "spin": float(spin)}, **kw))


def ball(name, x, y, **kw):
    """One spiked ball that belongs to no circle."""
    return saw(name, v(x, y), 24, cog=True, **kw)


def teeth(name, x, base, n, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, base - 12), "count": n, "up_time": -1.0, "pop_time": 0.07}, **kw))


def button(name, x, floor, zone, **kw):
    """The one switch of the game (24 x 12, look of 021·5, half of it stays out when pressed; owner, 2026-12-23)."""
    return block(name, r(x - 12, floor - 12, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=zone,
                 steps=[{"to": v(0, 6), "time": 0.05}], **kw)


def step(name, x, y, w=48):
    return ("oneway", name, {"rect": r(x, y, w, 6)})


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


# ---- 031·1 Three Storeys: one wheel turns through all of them --------------------------------------------------------------------
S1_G = 576.0
S1_C = v(648, 384)
GROUND1 = (440, 136)

S1_TOP = f("wait 6|to 772|jump 2|grounded|to 620|jump 2|grounded|to 112")
S1_MID = f("dir r|to 410|jump 2|grounded|to 708|dir 0|wait 46|to 936|jump 2|grounded|to 1184|dir l|wait 20|grounded")
S1_LOW = f("to 1012|dir 0|wait 50|to 760|jump 2|grounded|to 624|jump 2|grounded|dir l|clear 300")
S1_SOLUTION = S1_TOP + S1_MID + S1_LOW

STAGE1 = {
    "spawn": v(1128, 192), "kill_y": KILL_Y, "props": props(S1_G),
    "solids": [r(0, 0, 96, 720), r(1200, 0, 96, 720), r(144, 192, 1056, 48), r(96, 384, 1056, 48), r(96, 576, 1104, 144)],
    "nodes": [
        ring("Wheel", S1_C, 192, 30,
             change_zones=[right_of(516, 290, 94), left_of(968, *GROUND1), left_of(488, *GROUND1), left_of(420, *GROUND1)],
             changes=[
                 {"zone": 0, "balls": [2, 6], "radius": 96.0, "time": 0.5},
                 {"zone": 1, "turn": True},
                 {"zone": 2, "needs": 1, "spin": -70.0, "balls": [2, 6], "radius": 453.0, "time": 0.744},
                 {"zone": 3, "needs": 2, "turn": True, "balls": [0, 4], "radius": 453.0, "time": 0.544},
             ]),
        teeth("Landing", 1056, S1_G, 6, trigger_rect=r(1056, 540, 144, 36), zone_require="grounded", trigger_delay=0.5),
        ("exit", "Exit", {"position": v(168, S1_G)}),
    ],
    "def": d(mechanic="ball_ring", solution=S1_SOLUTION, par=16.0, deaths=(10, 30),
             goal="A wheel of eight balls turns through three storeys. It turns so evenly that he can count with it.",
             tags=["timing", "reading", "vertical", "direction_reversal"]),
    "name": "Three Storeys",
    "map": [
        ("R1", "R31-1-1, -6, -8: eight balls on one circle, through all three storeys, always 30° a second; they kill by touch", ["Wheel"], "RETAINED"),
        ("R2", "R31-1-2: on the middle floor two of them step inward, half-way to the centre", ["Wheel"], "RETAINED"),
        ("R3", "R31-1-3: on the ground the wheel turns round: the balls come at him again", ["Wheel"], "RETAINED"),
        ("R4", "R31-1-4: past the middle of the ground it races, more than twice as fast, and the two balls swing far out, as far as the door", ["Wheel"], "RETAINED"),
        ("R5", "R31-1-5, -7: each change works once in a life, and every life starts from nothing", ["Wheel"], "RETAINED"),
        ("A1", "A31-1-1: the place where he lands on the ground grows teeth: he cannot stand there and study the wheel", ["Landing"], "ADDED"),
        ("A2", "A31-1-2: a moment after it has begun to race the wheel turns round once more, and two more balls swing out: the one he has just let by comes back", ["Wheel"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 300"], []),
        ("stand where he lands", S1_TOP + S1_MID + ["dir 0", "wait 200"], ["Landing"]),
        ("walk on along the ground", S1_TOP + S1_MID + ["dir l", "wait 300"], ["Wheel"]),
    ],
    "why": "In the reference a plain run over the last stretch outruns the two balls at every moment of the wheel (24 of 24 tried); in ours it lives at 11 of 24, and there is a way at every one.",
    "decisions": [
        "The two balls swing out in 0.74 s instead of 1.28 s: with the reference's time he is at the door before they are",
        "UNKNOWN: whether a ball inside a floor kills through it → it kills where it touches him, seen or not",
    ],
}

# ---- 031·2 Inside: get into the ring, then stay in it ---------------------------------------------------------------------------------
S2_S, S2_G = 192.0, 480.0
T_LEFT, T_DOWN, T_BACK = 1.0, 1.0 + 792 / 199.0 + 1.0, 1.0 + 792 / 199.0 + 1.0 + 2.4 + 0.1

S2_IN = f("dir l|wait 10|to 128|dir 0|wait 19|to 302|dir 0|wait 9|to 374|dir 0|wait 29|to 402|dir 0|wait 29")
S2_SHELF = f("to 698|jump 2|grounded|to 917|dir 0|wait 27|to 1042|dir 0|wait 89")
S2_DOWN = f("to 1178|to 1130|to 1156|dir 0|wait 87|to 1122|to 1180")
S2_SOLUTION = S2_IN + S2_SHELF + S2_DOWN + f("to 968|dir 0|wait 5|to 700|jump 2|grounded|dir l|clear 300")

STAGE2 = {
    "spawn": v(116, S2_S), "kill_y": KILL_Y, "props": props(S2_G),
    "solids": [r(0, 0, 96, 720), r(1200, 0, 96, 720), r(96, 192, 1056, 48), r(1056, 240, 48, 192), r(96, 480, 1104, 240)],
    "nodes": [
        step("Step1", 1152, 288), step("Step2", 1104, 336), step("Step3", 1152, 384), step("Step4", 1104, 432),
        ring("Ring", v(360, 168), 192, 20, change_zones=[right_of(322, 60, 132)],
             changes=[
                 {"zone": 0, "spin": 180.0, "radius": 144.0, "time": 0.25},
                 {"after": [0, T_LEFT], "center": v(1152, 168), "time": 792 / 199.0},
                 {"after": [0, T_DOWN], "center": v(1152, 456), "time": 2.4},
                 {"after": [0, T_BACK], "center": v(168, 456), "time": 984 / 222.0},
                 {"after": [0, 11.6], "radius": 104.0, "time": 0.25},
             ]),
        block("ShelfBlock", r(744, 192, 48, 48), start_hidden=True, steps=[{"to": v(0, -48), "time": 0.4}], **follow("Ring", 2.16)),
        block("Block", r(600, 480, 48, 48), start_hidden=True, steps=[{"to": v(0, -48), "time": 0.4}], **follow("Ring", 10.0)),
        ("exit", "Exit", {"position": v(168, S2_G)}),
    ],
    "def": d(mechanic="ball_ring", solution=S2_SOLUTION, par=17.0, deaths=(8, 25),
             goal="A ring of balls in his way, turning slowly. It would be good to be on the other side of it.",
             tags=["timing", "keep_moving", "pressure", "momentum"]),
    "name": "Inside",
    "map": [
        ("R1", "R31-2-1: a slow ring of eight balls bars the shelf; he has to walk in through a gap", ["Ring"], "RETAINED"),
        ("R2", "R31-2-2: as soon as he is near its middle it shuts round him and spins nine times as fast", ["Ring"], "RETAINED"),
        ("R3", "R31-2-3, -4, -5: then it travels, by the clock and not by him: along the shelf, a rest, down the shaft, along the ground to the door", ["Ring"], "RETAINED"),
        ("R4", "R31-2-6: a block comes up out of the ground in the middle of the last leg", ["Block"], "RETAINED"),
        ("R5", "R31-2-7, -8: the balls pass through shelf, walls, steps and block, and kill", ["Ring"], "RETAINED"),
        ("R6", "R31-2-9, -10: after a death the leg that has begun runs on, no new one begins; every life starts from nothing", ["Ring"], "RETAINED"),
        ("A1", "A31-2-1: a block comes up on the shelf too, on the ring's very first leg", ["ShelfBlock"], "ADDED"),
        ("A2", "A31-2-2: after the block on the ground the ring shrinks once more: less room for the last stretch", ["Ring"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 300"], []),
        ("stand still inside", S2_IN + ["wait 300"], ["Ring"]),
        ("run on ahead of it", S2_IN[:7] + ["dir r", "wait 300"], ["Ring"]),
        ("forget the block on the ground", S2_IN + S2_SHELF + S2_DOWN + ["dir l", "wait 400"], ["Block"]),
    ],
    "why": "The reference makes him jump inside the moving ring once, near the end, and leaves him the same room all the way; ours asks for the jump at once, and the room gets smaller.",
    "decisions": [
        "UNKNOWN: whether his place or the clock brings up the block → the clock, like everything the ring does (owner, 2026-12-23); the ring has not reached its place then",
    ],
}

# ---- 031·3 The Door Goes Too: two rings against each other, and the door joins one ----------------------------------------------------
S3_F = 360.0
S3_C = v(648, 360)
S3_T = 167.14 / 50.0                  # the door has turned from its place to 10° above the floor on the right
S3_LINE = left_of(586, 200, 160)

S3_OUT = f("dir 0|wait 28|to 1028|jump 2|grounded|to 904|dir 0|wait 26|to 790|jump 2|grounded")
S3_IN = f("to 636|dir 0|wait 34|to 430|jump 2|grounded")
S3_SOLUTION = S3_OUT + S3_IN + f("to 356|dir 0|wait 278|to 232|dir 0|clear 300")


def edge_teeth(name, x, zone_x):
    return teeth(name, x, S3_F, 7, trigger_rect=r(zone_x, 320, 160, 40), zone_require="grounded", zone_max_speed=20.0, trigger_delay=0.5,
                 armed_by=Path("../Inner"))


STAGE3 = {
    "spawn": v(1080, S3_F), "kill_y": KILL_Y, "props": props(S3_F, open_sides=True),
    "solids": [r(0, S3_F, 1296, 48)],
    "nodes": [
        ring("Inner", S3_C, 192, 30, change_zones=[S3_LINE], changes=[{"zone": 0, "spin": 30.0}]),
        ring("Outer", S3_C, 360, -30, slots=[0.0, 90.0, 180.0, 270.0], change_zones=[S3_LINE],
             changes=[{"zone": 0, "spin": -50.0, "radius": 432.0, "time": 0.75}, {"after": [0, S3_T], "turn": True}]),
        ring("Ride", S3_C, 480.6, 0, slots=[182.86], carries=Path("../Exit"), change_zones=[S3_LINE],
             changes=[{"zone": 0, "spin": 50.0, "radius": 432.0, "time": 0.5}, {"after": [0, S3_T], "turn": True}]),
        edge_teeth("EdgeLeft", 24, 24),
        edge_teeth("EdgeRight", 1104, 1112),
        trap("Exit", "moving_exit", {"anchors": [v(168, S3_F)], "triggers": []}),
    ],
    "def": d(mechanic="ball_ring", solution=S3_SOLUTION, par=14.0, deaths=(6, 20),
             goal="Two rings that turn against each other, and the door on the other side of both. The door stands still. So far.",
             tags=["timing", "exit", "relocate", "patience", "backtrack"]),
    "name": "The Door Goes Too",
    "map": [
        ("R1", "R31-3-1, -5: an inner ring of eight balls turns through the floor, 30° a second, and never changes", ["Inner"], "RETAINED"),
        ("R2", "R31-3-2: an outer ring of four turns the other way", ["Outer"], "RETAINED"),
        ("R3", "R31-3-3: when he is past the middle the door leaves its place and rides on a circle of its own, over the top to the other side", ["Ride", "Exit"], "RETAINED"),
        ("R4", "R31-3-4: at the same moment the outer ring grows onto the door's circle and gets faster", ["Outer"], "RETAINED"),
        ("R5", "R31-3-7, -8: he gets into the door only where it comes through the floor, standing there", ["Ride", "Exit"], "RETAINED"),
        ("R6", "R31-3-6, -9, -10: the balls kill; the line works once in a life; every life starts from nothing", ["Inner", "Outer"], "RETAINED"),
        ("A1", "A31-3-1: the first time the door comes down to him it stops over his head and turns round, and the outer ring with it: it goes back over the top to the side it came from", ["Ride", "Outer"], "ADDED"),
        ("A2", "A31-3-2: outside the rings, where the reference lets him wait in peace, teeth come up under a Nib who stands still", ["EdgeLeft", "EdgeRight"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 300"], []),
        ("wait outside the rings", S3_OUT + S3_IN + ["to 356", "dir 0", "wait 60", "to 110", "dir 0", "wait 200"], ["EdgeLeft"]),
        ("wait in the middle", S3_OUT + ["to 456", "dir 0", "wait 400"], []),
    ],
    "views": {"frames": [231, 405], "captions": ["1 · Player view at rest (frame 0): the door stands on the floor at the far side",
        "2 · 3.85 s (frame 231): past the middle the door has left its place and rides over the top; the outer ring grows",
        "3 · 6.75 s (frame 405): it has come down to him and turns round, and the outer ring with it"]},
    "why": "In the reference the door comes round for ever and he may wait beside its way for as long as he likes; ours turns back over his head, and beside its way there are teeth.",
    "decisions": [
        "UNKNOWN: whether he can get in while the door comes up through the floor → yes, at the floor, on both sides",
        "UNKNOWN: whether he can get in in the air → no: he has to stand where it lands",
    ],
}

# ---- 031·4 Let Them Fall: two wheels over the way, and a button for each ---------------------------------------------------------------
S4_L, S4_G = 192.0, 576.0
S4_PH = 105.0
NEAR, FAR = v(384, 168), v(912, 168)
ISLANDS = [r(360, 198, 48, 48), r(888, 198, 48, 48), r(816, 576, 240, 48), r(624, 576, 96, 48), r(240, 576, 288, 48)]
B1_X, B2_X = 852, 384
# Button 1: 66 high, just more than he can jump, so nobody skips the first wheel. Button 2 has to be touched: only it brings the last ledge.
B1_ZONE, B2_ZONE = r(B1_X - 12, 510, 24, 66), r(B2_X - 12, 552, 24, 24)

S4_LINE = f("wait 98|to 238|dir 0|wait 12|to 604|dir 0|wait 10|to 1180|dir l|wait 12|grounded")
S4_FIRST = f("to 876|dir 0|wait 44|to 822|jump 2|grounded")
S4_SOLUTION = S4_LINE + S4_FIRST + f("to 646|jump 2|grounded|to 436|dir 0|wait 20|dir l|clear 300")



def slots4(first):
    return [round((a + first + S4_PH) % 360, 4) for a in (0.0, 33.75, 67.5, 180.0, 213.75, 247.5)]


STAGE4 = {
    "spawn": v(120, S4_L), "kill_y": KILL_Y, "props": props(S4_G),
    "solids": [r(0, 0, 96, 720), r(1200, 0, 96, 720), r(360, 198, 48, 48), r(888, 198, 48, 48), r(816, 576, 240, 48), r(240, 576, 288, 48), r(96, 576, 48, 48)],
    "nodes": [
        step("Line", 96, S4_L, 1056),
        ring("WheelNear", NEAR, 180, 40, slots=slots4(191.25), change_with=[Path("../Button2")], changes=[{"with": 0, "fall": 1900.0}],
             floors=ISLANDS, slope=[v(314.8, 480.9), v(145.1, 311.2)], slope_with=Path("../Button2"), slope_delay=0.2),
        ring("WheelFar", FAR, 180, 40, slots=slots4(281.25), change_with=[Path("../Button1")],
             changes=[{"with": 0, "fall": 1900.0}, {"after": [0, 1.0], "roll": -260.0}], floors=ISLANDS),
        button("Button1", B1_X, S4_G, B1_ZONE),
        button("Button2", B2_X, S4_G, B2_ZONE),
        trap("Middle", "collapsing_floor", {"segment_rect": r(624, 576, 96, 48), "trigger_rect": r(624, 540, 96, 36), "zone_require": "grounded",
                                            "shake_time": 0.5}),
        block("Ledge", r(48, 576, 96, 48), steps=[{"to": v(96, 0), "speed": 300.0}], **follow("Button2")),
        trap("Roof", "rotating_body", dict({"rect": r(-147, 389, 240, 48), "pivot": v(-27, 413), "tilt": 45.0, "behind_terrain": True,
                                            "steps": [{"to": v(240, 0), "speed": 750.0}]}, **follow("Button2"))),
        ("exit", "Exit", {"position": v(120, S4_G)}),
    ],
    "def": d(mechanic="ball_ring", solution=S4_SOLUTION, naive_dies=False, par=14.0,   # the door is right under the spawn: a held run to it stops at the wall
             deaths=(6, 20),
             goal="Two wheels over the way, and two buttons. Perhaps the buttons do something about the wheels.",
             tags=["timing", "reading", "drop", "switch", "vertical"]),
    "name": "Let Them Fall",
    "map": [
        ("R1", "R31-4-1, -2: two wheels of six balls turn through the thin line, two groups of three with a hole between them, by the clock only", ["WheelNear", "WheelFar"], "RETAINED"),
        ("R2", "R31-4-3, -10: the way down is the slot at the far wall, and he must steer back in the air: under the islands there is nothing", ["@terrain"], "RETAINED"),
        ("R3", "R31-4-4, -5: the first button lets the wheel over him go: all six fall straight down from where they are; those that meet floor lie there", ["Button1", "WheelFar"], "RETAINED"),
        ("R4", "R31-4-6: the second button does the same with the other wheel", ["Button2", "WheelNear"], "RETAINED"),
        ("R5", "R31-4-7: and closes the last gap in front of the door", ["Ledge"], "RETAINED"),
        ("R6", "R31-4-8, -9: and pushes a slanted roof out of the wall: what falls on it rolls down behind him", ["Roof", "WheelNear"], "RETAINED"),
        ("A1", "A31-4-1: the balls that lie on the first island do not stay there: a second later they roll after him", ["WheelFar"], "ADDED"),
        ("A2", "A31-4-2: the island in the middle goes down half a second after he has landed on it", ["Middle"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 400"], []),
        ("stay on the island in the middle", S4_LINE + S4_FIRST + ["dir 0", "wait 200"], ["Middle"]),
        ("stay under the first wheel", S4_LINE + ["to 866", "dir 0", "wait 200"], ["Button1"]),
    ],
    "why": "In the reference nothing on the islands is in a hurry: he may stand on the middle one and wait for a good moment for the second button. Ours sinks, and what lay still behind him rolls.",
    "decisions": [
        "Where the balls come down depends on the moment of the press, as in the reference; every moment of one turn was tried for both buttons (30 of 30): there is always a way out",
        "UNKNOWN: whether a ball that lies still kills → yes, like every spiked ball",
        "UNKNOWN: whether a button can be jumped over → the first one no: its zone is a little higher than his jump. The second one yes, but without it there is no last ledge",
        "Switches (owner, 2026-12-23): look of 021·5; the first one stands 24 pt from the end of its island (it was 8), and none goes down long before he is there",
    ],
}

# ---- 031·5 Moon: no floor; he circles round a ring and can only slide the ring --------------------------------------------------------------
S5_Y = 312.0
ROW = [216, 480, 624, 840, 1032]
FRAME = [72 + 144 * k for k in range(9)]

S5_SOLUTION = f("dir l|wait 18|dir 0|wait 6|dir r|wait 72|dir 0|wait 36|dir r|wait 144|dir l|wait 12|dir 0|wait 78|dir r|wait 228|dir l|wait 102|dir r|clear 200")

STAGE5 = {
    "spawn": v(120, 336), "kill_y": KILL_Y, "props": props(336.0, open_sides=True),
    "solids": [r(96, 336, 48, 48)],
    "nodes": [
        trap("Moon", "orbit_ring", {"center": v(264, S5_Y), "radius": 144.0, "spin": 100.0, "slide_speed": 130.0, "turn_lines": [704.0, 1104.0]}),
    ] + [ball("Ball%d" % (i + 1), x, S5_Y, **({"patrol_a": v(792, S5_Y), "patrol_b": v(888, S5_Y), "patrol_dir": 1, "patrol_speed": 60.0,
                                              "start_on_control": True} if x == 840 else {})) for i, x in enumerate(ROW)
    ] + [ball("Top%d" % (i + 1), x, 72) for i, x in enumerate(FRAME)
    ] + [ball("Low%d" % (i + 1), x, 552) for i, x in enumerate(FRAME)
    ] + [
        ("exit", "Exit", {"position": v(1176, 336), "enter_airborne": True}),
    ],
    "def": d(mechanic="orbit_ring", solution=S5_SOLUTION, par=16.0, deaths=(8, 25),
             goal="One block, no floor, and the door far away. He takes a step.",
             tags=["controls", "timing", "inversion", "reading"]),
    "name": "Moon",
    "map": [
        ("R1", "R31-5-1, -2: his first press binds him to a ring that was not there; from then on he circles round it, always at one speed", ["Moon"], "RETAINED"),
        ("R2", "R31-5-3, -4: Left and Right slide the ring, and him with it; Jump does nothing", ["Moon"], "RETAINED"),
        ("R3", "R31-5-5: half-way the circling turns round, once, without a sign", ["Moon"], "RETAINED"),
        ("R4", "R31-5-6: balls on the ring's own line: he crosses it twice in every turn", ["Ball%d" % (i + 1) for i in range(5)], "RETAINED"),
        ("R5", "R31-5-7: two more rows above and below, only a frame", ["Top%d" % (i + 1) for i in range(9)] + ["Low%d" % (i + 1) for i in range(9)], "RETAINED"),
        ("R6", "R31-5-8, -9: he gets into the door in flight; every life starts from nothing", ["@exit", "Moon"], "RETAINED"),
        ("A1", "A31-5-1: the circling turns round a second time, just before the door", ["Moon"], "ADDED"),
        ("A2", "A31-5-2: one ball slides to and fro in its gap, so that crossing depends on the time as well as on the place", ["Ball4"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 900"], ["Moon"]),
        ("wait, then hold Right", ["jump 2", "wait 60", "dir r", "wait 900"], ["Moon"]),
        ("hold Left", ["dir l", "wait 300"], ["Moon"]),
    ],
    "views": {"frames": [150, 560], "captions": ["1 · Player view at rest (frame 0): a ledge, three rows of balls and the door; no ring to be seen",
        "2 · 2.50 s (frame 150): his first press has bound him to the ring; he circles, Left / Right slide it",
        "3 · 9.33 s (frame 560): the last ball before the door; the circling turns round here once more"]},
    "why": "With the reference's spacing one press at the right moment, held to the end, gets him to the door (5 of 36 moments tried); in ours no single press does.",
    "decisions": [
        "The balls stand at our own places, chosen so that no single held button wins",
        "UNKNOWN: what the ring does after a death → it stays where it is until the new life",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
