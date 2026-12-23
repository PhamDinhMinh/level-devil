# Level 038 · All at Once (D7). Batch 09 — built without a stop at the design gate (owner, 2026-12-23; built 2026-12-24), not in production.
# Research: docs/research/batch09_l38_measured.md (authoritative). The level's idea: ONE long stage in five parts, everything of Level 033-037 behind each other.
# The way goes to the right as in the reference (a long room), the distances are ours. Speeds, times and trigger distances are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "All at Once",
    "reference": "reference L38",
    "goal": "Everything he knows by now, in one go.",
    "tags": ["combination", "memory", "bait", "controls"],
    "world": 2,
}

KILL_Y = 760.0
ROOM = 4512.0        # width of the room; everything below is written in the coordinates of the whole room
# The parts A B C D E meet at x 960, 1440, 2208, 3168; the ground there: 120, 432, 144, 288.
V = 300.0            # pt/s: nearly everything that opens, rises or shuts in this level
D = 240.0            # depth of the ground's pieces (480 → the bottom of the picture)
OPEN = 48 / V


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


def tile(name, x, to, w=48, y=480, **kw):
    """A piece of the ground that slides `to` pt aside under its neighbour and is gone: a shaft. It does not carry him."""
    return block(name, r(x, y, w, 720 - y), carry_x=False, steps=[{"to": v(to, 0), "speed": V, "hide": True}], **kw)


def rising(name, x, y, dy, **kw):
    """A block of 48 that comes up out of the ground."""
    return block(name, r(x, y, 48, 48), start_hidden=True, steps=[{"to": v(0, -dy), "speed": V}], **kw)


def false_door(name, x, floor, **kw):
    """Looks like every other door; it kills him who goes in (a touch of its edge does nothing)."""
    return trap(name, "fake_exit", dict({"door_pos": v(x, floor), "trigger_rect": r(x - 6, floor - 32, 12, 32), "kills": True}, **kw))


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


def forbidden(name, *actions, **kw):
    """Pressing one of these buttons (move_left, move_right, jump) kills him at once; being moved does not."""
    return trap(name, "first_input", dict({"kills": True, "actions": Raw("PackedStringArray(%s)" % ", ".join('"%s"' % a for a in actions))}, **kw))


# ---- part A (x 0-960) ----
A_T = 432.0                      # the floor
A_FOOT, A_HEAD, A_TOP = 528.0, 840.0, 120.0      # the ramp, 45 degrees, and the flat top with the flag
A_REST, A_STOP = 492.0, 384.0    # the middle of the front row: at the start, where it stops
A_BALL = 478.0                   # the ball's line
A_BITE = 696.0                   # the line of the teeth on the slope
A_R = 0.7071                      # 45 degrees


def A_on(x, h=6.0):
    """A point h above the ramp's surface at x, square to it."""
    return v(x - h * A_R, A_T - (x - A_FOOT) - h * A_R)


def A_row(name, x, **kw):
    return trap(name, "spike_runner", dict({"start": v(x, A_T - 6), "count": 2, "behind_terrain": True}, **kw))


A_OVER = f("dir r|to 348|jump 20")                       # over the front row
A_LOW = A_OVER + f("to 620|dir 0|grounded")              # on the lower half of the ramp, the ball passes over him
A_SOLUTION = A_LOW + f("wait 65|dir r|to 728|dir 0|wait 55|to 870")

PART_A = {
    "spawn": v(120, A_T),
    "solids": [r(0, A_T, A_FOOT, 288), r(A_HEAD, A_TOP, 120, 600), r(0, 0, 672, 48), r(816, 0, 144, 48)],
    "slopes": [ramp(A_FOOT, A_T, A_HEAD, A_TOP)],
    "nodes": [
        A_row("AFront", A_REST, trigger_rect=right_of(124, 48, 384), steps=[{"to": v(A_STOP, A_T - 6), "speed": 75.0}]),
        A_row("ABehind", 72.0, steps=[{"to": v(A_FOOT + 60, A_T - 6), "speed": 578.0}, {"out": False, "time": 0.02, "quiet": True}], **follow("AFront", 1.3)),
        trap("ABall", "bouncing_ball", {"start": v(804, -140), "velocity": v(-35, 0), "radius": 48.0, "gravity": 240.0, "bounce": 0.68, "max_speed": 720.0,
                                        "surface": [v(-400, A_T), v(A_FOOT, A_T), v(A_HEAD, A_TOP), v(1100, A_TOP)], "trigger_rect": right_of(A_BALL, 48, 384)}),
        trap("ATeeth", "spike_runner", {"start": A_on(805), "count": 3, "start_hidden": True, "behind_terrain": True, "hold_triggers": [right_of(A_BITE, 48, 384, 60)],
                                        "steps": [{"angle": -45.0, "time": 0.02, "quiet": True}, {"wait": 1.6, "time": 0.02, "quiet": True},
                                                  {"hold": 0, "out": True, "time": 0.07}, {"wait": 1.0, "out": False, "time": 0.1, "quiet": True}], **dict(follow("ABall"))}),
    ],
    "solution": A_SOLUTION,
    "map": [
        ("R1", "R38-P1-1: with his first step to the right the teeth in front of him come towards him, 75 pt/s, and stop in his way", ["AFront"], "RETAINED"),
        ("R2", "R38-P1-2: 1.3 s later the teeth behind him shoot after him, 578 pt/s, along the floor to the foot of the ramp and into it", ["ABehind"], "RETAINED"),
        ("R3", "R38-P1-3: 50 pt in front of the ramp he crosses a line and a big ball drops through the hole in the ceiling, bounces off the ramp near its top and flies down close over it; "
               "who stands on the lower half of the ramp has it pass over his head", ["ABall"], "RETAINED"),
        ("R4", "R38-P1-5, -6: no wall on the left, out of the picture is death; one ramp of 45 degrees, its flat top is quiet", ["@terrain"], "RETAINED"),
        ("A1", "A38-2: once the ball has been, a step further up the slope brings three teeth out of it 70 pt in front of him, for one second, once a life", ["ATeeth"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", f("dir r|wait 300"), ["AFront"]),
        ("jump over the teeth much too early", f("dir r|to 300|jump 20|wait 200"), ["AFront"]),
        ("wait for the teeth in front to stop, then stand behind them", f("dir r|to 250|dir 0|wait 20|to 338|jump 20|dir 0|wait 200"), ["ABehind"]),
        ("up the ramp without a stop", A_OVER + f("dir r|wait 300"), ["ABall"]),
        ("stop too high on the ramp", A_OVER + f("to 725|dir 0|wait 300"), ["ABall"]),
        ("go on while the ball is still above him", A_LOW + f("wait 25|dir r|wait 200"), ["ABall"]),
        ("go on up as soon as the ball is gone", A_LOW + f("wait 65|dir r|wait 200"), ["ATeeth"]),
        ("hop up after the ball", A_LOW + f("wait 65|dir r|hop|hop|hop|hop|hop|hop"), ["ATeeth"]),
        ("out of the picture on the left", f("dir l|to 112|jump 20|wait 200"), []),
    ],
    "why": "In the reference the ramp is his once the ball has gone by. Ours takes back the relief behind the ball with one more thing to look out for.",
    "decisions": [
        "UNKNOWN: whether the front teeth start with the button or on a line -> a line one step right of the start (x 124): a step or a jump to the right starts them, Left and standing do not; and nothing here wakes up for him who comes back to life at the flag",
        "UNKNOWN: whether the teeth behind have a timer of their own -> after the others, 1.3 s instead of the measured 1.05: with 1.05 nobody who had stopped for a third of a second in front of the first teeth got through",
        "UNKNOWN: the ball's line -> x 478, let go at rest 140 above the picture, gravity 240, 0.68 of the speed into the ground is kept: the measured path",
        "The ball is the lethal ball of Level 037, the cog in the terrain colour",
        "The front teeth go 108 pt (reference 98): they still come towards him while he is over them, that leaves 14 frames for the jump, 11 to 14 after a stop of up to 0.5 s",
        "Tried and dropped: a jerk of the front teeth when he is over them. It left 7 frames for the very first jump of a stage of many lives",
        "The teeth on the slope are three: two could be jumped, and they come only after the ball, so that one death has one cause",
    ],
}


# ---- part B (x 960-1440) ----
# A shaft with a ring of saws, a floor with teeth, and a stair to the right. What looks deadly carries him; what looks safe does not.
B_FLOOR, B_ONE, B_TWO, B_LAST = 576.0, 528.0, 480.0, 432.0        # the pit's floor and the three steps, each 84 wide: 48 of teeth, 36 bare
B_X1, B_X2, B_X3 = 1176, 1260, 1344
B_C = v(1080, 300)               # the ring: in the middle of the shaft (960-1200)
B_R, B_SAW = 96.0, 20.0
B_GHOST, B_OUT = 28.0, 88.0      # what is in the gaps, and how far from the middle
B_REST, B_SINK = 0.5, 0.35       # the last step: so long it holds him, so long it goes down slowly


def B_teeth(name, x, y, **kw):
    """Teeth that look like all the others and carry him (as in Level 034)."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, y - 15), "count": 2, "tall": True, "visual_hazard": True, "up_time": -1.0,
                                             "up_at_start": True, "harmless": True}, **kw))


B_LOOK = f("to 930|dir 0")                                                     # his first step has started the ring; he watches it from the edge
B_PIT = B_LOOK + f("wait 225|to 962|dir r|to 1090|dir 0|grounded")             # over the edge while the gaps stand left and right and the real saw is on its way up
B_ON1 = B_PIT + f("wait 10|to 1140|jump 2|dir r|to 1188|dir 0|grounded")
B_ON2 = B_ON1 + f("wait 10|to 1200|jump 2|dir r|to 1256|dir 0|grounded")
B_ON3 = B_ON2 + f("wait 10|to 1284|jump 2|dir r|to 1352|dir 0|grounded")
B_SOLUTION = B_ON3 + f("wait 6|jump 2|dir r")

PART_B = {
    "solids": [r(960, 0, 480, 48), r(1200, 48, 48, 360), r(1104, B_FLOOR, 72, 144), r(B_X1, B_ONE, 84, 192), r(B_X2, B_TWO, 84, 240),
               r(B_X3 + 84, B_LAST, 12, 288)], "slopes": [],
    "nodes": [
        trap("BRing", "ball_ring", {"center": B_C, "radius": B_R, "ball_radius": B_SAW, "saws": True, "spin": 0.0, "trigger_rect": r(918, -60, 60, 180),
                                    "slots": [0.0, 45.0, 135.0, 180.0, 225.0, 315.0, 90.0, 270.0], "harmless_balls": [0, 1, 2, 4, 5], "own_spin": 9.0,
                                    "ghosts": [6, 7], "ghost_radius": B_GHOST, "ghost_distance": B_OUT, "changes": [{"spin": -30.0}]}),
        block("Switch1B", r(960, B_FLOOR - 36, 12, 24), solid=False, nub=True, nub_base=v(-1, 0), trigger_rect=r(960, B_FLOOR - 48, 36, 48),
              steps=[{"to": v(-6, 0), "time": 0.05}]),
        block("BFloor", r(960, B_FLOOR, 144, 144), carry_x=False, steps=[{"to": v(-72, 0), "size": v(1, 144), "time": 0.24, "hide": True}], **follow("Switch1B")),
        B_teeth("BTeeth0", 1104, B_FLOOR, count=3),
        B_teeth("BTeeth1", B_X1, B_ONE),
        B_teeth("BTeeth2", B_X2, B_TWO),
        trap("BBare", "cursed_ground", {"strips": [r(B_X1 + 48, B_ONE, 36, 8), r(B_X2 + 48, B_TWO, 36, 8)]}),
        block("BLast", r(B_X3, B_LAST, 84, 288), trigger_rect=r(B_X3, B_LAST - 40, 84, 40), zone_require="grounded",
              steps=[{"wait": B_REST, "to": v(0, 10), "time": B_SINK}, {"to": v(0, 340), "speed": 500.0, "hide": True}]),
        B_teeth("BTeeth3", B_X3, B_LAST, rides_on=Path("../BLast")),
        trap("BBareLast", "cursed_ground", {"strips": [r(B_X3 + 48, B_LAST, 36, 8)], "rides_on": Path("../BLast")}),
    ],
    "solution": B_SOLUTION,
    "map": [
        ("R1", "R38-P2-1, -2: with his first step after the flag a ring of six saws begins to turn, 30 degrees a second, from the same place in every life", ["BRing"], "RETAINED"),
        ("R2", "R38-P2-3, -4: the saws do nothing; the two gaps between them kill", ["BRing"], "RETAINED"),
        ("R3", "R38-P2-5: the switch low on the left wall is a trap: when he comes near it the floor opens towards it, 600 pt/s", ["Switch1B", "BFloor"], "RETAINED"),
        ("R4", "R38-P2-6: the teeth on the pit's floor and on every step carry him", ["BTeeth0", "BTeeth1", "BTeeth2", "BTeeth3"], "RETAINED"),
        ("R5", "R38-P2-7: the bare piece right behind the teeth of a step kills", ["BBare", "BBareLast"], "RETAINED"),
        ("A1", "A38-P2-1: the last step goes down half a second after he has landed on it", ["BLast"], "ADDED"),
        ("A2", "A38-P2-2: one of the six saws is a real one; it is the only one that turns on itself", ["BRing"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", f("dir r|wait 200"), ["BRing"]),
        ("wait until a gap is on top and drop into it", B_LOOK + f("wait 360|to 962|dir r|to 1080|dir 0|wait 60"), ["BRing"]),
        ("down the middle while the saw that turns is below", B_LOOK + f("wait 150|to 962|dir r|to 1080|dir 0|wait 60"), ["BRing"]),
        ("to the switch", B_PIT + f("dir l|wait 90"), ["Switch1B", "BFloor"]),
        ("off the teeth of the first step", B_ON1 + f("dir r|wait 40"), []),
        ("rest on the last step", B_ON3 + f("wait 150"), ["BLast"]),
    ],
    "why": "In the reference the saws are all alike and all harmless, so once he knows it only the gaps count, and the stair lets him rest on every row of teeth. "
           "Ours keeps one real saw among the false ones, which he can tell by looking, and takes the last step away from him who rests on it.",
    "decisions": [
        "Part B, UNKNOWN: whether the ring starts by place or by button → by place, the first step to the right of the flag; the same in every life, also when he comes from part A without a death",
        "Part B, UNKNOWN: what the killer in a gap is → a disc in the middle of the gap (radius 28, 88 from the ring's centre; theirs fits 35 at 120), so nobody slips through a gap by luck. It is not drawn; in the moment it kills him it shows itself as a saw, "
        "is still there when he comes back, and goes with his next step: one death tells him what the gap is",
        "Part B, UNKNOWN: whether the drawn saws turn on themselves → ours do not, except the real one: a saw that turns is a saw",
        "Part B, UNKNOWN: what sets off the switch → a place in front of it, 36 pt wide and 48 high; he need not touch it",
        "Part B, UNKNOWN: the kind of the deadly tiles → a strip of 5 pt on them that ends 3 pt short of both ends, as in Level 034",
        "Part B: 480 wide, the reference's about 870: the ring is two thirds of theirs (radius 96, saws 40 across), one pair of teeth and one bare piece less on top, no overhang on the left",
        "Part B: the bare pieces are 36 wide, not 48: with 48 the take-offs on the stair were 5 frames wide",
        "Part B: the shaft has a right wall, the reference's is open there: every drop goes through the ring, also a long jump, which would otherwise come down beside it on the first step",
    ],
}


# ---- part C (x 1440-2208) ----
C_T, C_UP = 432.0, 144.0         # the ground on top of the stairs, the upper corridor
C_SLAB, C_WALL = 1824.0, 2160.0  # the block between the pit and the wall of the corridor
C_ROOF = 102.0                   # low enough for the teeth to reach him on the raised slab, high enough to stand under it without them (42 of room)
C_LIFT = 2000.0                  # his centre: a step past the middle of the block, as measured
C_DOCK = 1.0 + (C_T - C_UP - 150.0) / V + 0.06      # the slab is up, since a moment
C_OUT, C_IN = 1.1, 1.98          # the ceiling's teeth, from the start of the lift
C_STAY = 0.8                     # after they have gone in, the first tile stays so long


def C_soft(name, x, w, **kw):
    """Teeth that look like all the others and carry him."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, C_T - 15), "count": w // 24, "tall": True, "visual_hazard": True, "up_time": -1.0,
                                             "up_at_start": True, "harmless": True}, **kw))


C_SINK = {"to": v(0, 480), "speed": 600.0, "hide": True}

C_ROW2 = f("to 1512|dir 0|grounded|wait 10|jump 2|dir r|to 1594|dir 0|grounded|wait 10")
C_LAST = C_ROW2 + f("to 1652|dir 0|grounded|wait 10|jump 2|dir r|to 1738|dir 0|grounded|wait 10")
C_BLOCK = C_LAST + f("jump 2|dir r|to 1844|dir 0|grounded|wait 10")
C_RIDE = C_BLOCK + f("to 2002|wait 15|to 1856|dir 0")
C_SOLUTION = C_RIDE + f("wait 75|dir r|to 2200")

PART_C = {
    "solids": [r(1440, C_T, 144, 288), r(C_WALL, C_UP, 48, 576), r(C_SLAB, 0, C_WALL - C_SLAB, C_ROOF)], "slopes": [],
    "nodes": [
        C_soft("CRow1", 1488, 48),
        trap("CGround", "cursed_ground", {"strips": [r(1536, C_T, 48, 8)]}),
        C_soft("CRow2", 1584, 48, rides_on=Path("../CTop")),
        C_soft("CRow3", 1680, 48, harmless=False, rides_on=Path("../CTop")),
        block("CSlab", r(C_SLAB, C_T, C_WALL - C_SLAB, 48), trigger_rect=right_of(C_LIFT, C_ROOF, C_T - C_ROOF),
              steps=[{"to": v(0, -150), "time": 1.0}, {"to": v(0, C_UP - C_T), "speed": V}, {"wait": 0.2, "to": v(0, C_UP - C_T), "time": 0.02, "hide": True}]),
        # Up there the slab becomes two pieces in the same place: a neighbour that rises beside him at 300 would be a wall for him (he is carried a frame later)
        block("CFirst", r(C_SLAB, C_UP, 48, 48), start_hidden=True,
              steps=[{"to": v(0, 0), "time": 0.02}, {"wait": C_IN + C_STAY - C_DOCK - 0.02, "to": v(0, 640), "speed": 600.0, "hide": True}], **follow("CSlab", C_DOCK)),
        block("CRest", r(C_SLAB + 48, C_UP, C_WALL - C_SLAB - 48, 48), start_hidden=True, steps=[{"to": v(0, 0), "time": 0.02}], **follow("CSlab", C_DOCK)),
        trap("CTeeth", "hidden_spikes", dict({"spikes_pos": v(C_SLAB + 48, C_ROOF), "count": 12, "ceiling": True, "tall": True, "visual_hazard": True,
                                              "pop_time": 0.07, "up_time": C_IN - C_OUT - 0.07, "retract_time": 0.07}, **follow("CSlab", C_OUT))),
        block("CStub", r(1728, C_T, 48, 288), steps=[C_SINK], **follow("CSlab", 1.2)),
        block("CTop", r(1584, C_T, 144, 288), steps=[C_SINK], **follow("CSlab", 1.9)),
        block("CFoot", r(C_SLAB, C_T + 48, 48, 240), steps=[C_SINK], **follow("CSlab", 0.3)),
        block("CCellar", r(C_SLAB + 48, C_T + 48, C_WALL - C_SLAB - 48, 240), trigger_rect=r(C_SLAB + 48, 440, C_WALL - C_SLAB - 48, 40), zone_require="grounded", trigger_delay=0.3,
              steps=[{"to": v(0, 480), "speed": 300.0, "hide": True}]),
    ],
    "solution": C_SOLUTION,
    "map": [
        ("R1", "R38-P3-1: on the top step the teeth carry him, and the bare tile behind them kills; nothing shows it", ["CRow1", "CGround", "CRow2"], "RETAINED"),
        ("R2", "R38-P3-9: the pit in front of the block kills", ["@terrain"], "RETAINED"),
        ("R3", "R38-P3-3, -4, -5: once he is past the middle of the block, its top layer goes up with him, 150 pt/s for a second, then 300, and stays up", ["CSlab", "CRest"], "RETAINED"),
        ("R4", "R38-P3-6, -7, -8: just after it gets faster, teeth come out of the whole ceiling for 0.9 s, except over the first tile: he has to go back at once", ["CTeeth"], "RETAINED"),
        ("R5", "R38-P3-10: the way under the slab leads nowhere; ours gives way under him", ["CCellar", "CFoot", "CStub", "CTop"], "RETAINED"),
        ("A1", "A38-C-1: the last row before the pit is turned round: the bare tile in front of it is safe, the teeth are real", ["CRow3"], "ADDED"),
        ("A2", "A38-C-2: 0.8 s after the teeth have gone in, the first tile falls, with him if he is still on it", ["CFirst"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", f("dir r|wait 200"), []),
        ("over the first teeth, onto the bare tile", f("to 1476|jump 2|to 1552|dir 0|wait 60"), []),
        ("from teeth to teeth once more", C_ROW2 + f("to 1622|jump 2|to 1702|dir 0|wait 60"), []),
        ("ride up standing", C_BLOCK + f("to 2002|dir 0|wait 200"), ["CTeeth"]),
        ("turn round only when the teeth are out", C_BLOCK + f("to 2002|dir 0|wait 66|dir l|wait 120"), ["CTeeth"]),
        ("turn round and run off the left end of the slab", C_BLOCK + f("to 2002|dir l|wait 240"), ["CSlab"]),
        ("walk on as soon as the slab has stopped", C_RIDE + f("wait 20|dir r|wait 200"), ["CTeeth"]),
        ("off the left end and in under the slab", C_BLOCK + f("to 2002|dir l|to 1806|dir r|wait 300"), ["CCellar"]),
        ("stay on the first tile", C_RIDE + f("wait 300"), ["CFirst"]),
    ],
    "why": "Reference: from tile to tile over the bare ones, then back against the way he wants to go, and wait. Ours turns the lesson of the stairs round once, just where it has become a habit, "
           "and the safe place under the ceiling is only lent.",
    "decisions": [
        "UNKNOWN: whether the teeth of the ceiling come by the slab's height or by a clock → by the clock, 1.1 s after the start; both fall together",
        "UNKNOWN: whether the lift needs him to stand → no: whoever passes the line in a jump starts it too, so it cannot be skipped",
        "UNKNOWN: whether the last tile of the stairs is safe by design → yes, it is; in front of it stands our row of real teeth",
        "UNKNOWN: whether he can get into the corridor from the right end of the slab → no: the slab ends at the wall, and the teeth reach as far",
        "The teeth of A1 look like the others, as everywhere since Level 034; what gives them away is their place: the last row, at the end of the stairs, every time",
        "The slab is seven tiles long, not eight: the row of A1 takes the room; the way back to the first tile is as long as in the reference (128 instead of 138)",
        "The ceiling hangs at 102, not at 96: Nib is hurt 31 above his feet, and teeth of 15 would end above that",
        "What he has left behind goes down once the slab has gone up (the foot of the first tile, the last tile, the last piece of the stairs), and the ground under the slab goes down with him: nobody is left alive where no way leads on",
    ],
}


# ---- part D (x 2208-3168) ----
# Three corridors one above the other: to the right on top, back to the left in the middle, to the right again below, then a ladder.
D_U, D_M, D_L, D_P = 144.0, 336.0, 528.0, 288.0      # the ground of the three corridors, the pillar's top
D_B = 2304.0           # the hanging wall, 48 wide; it rests 48 above its place
D_S1 = 2616.0          # the floor switch before the barrier
D_E = 2880.0           # end of the upper floor; the shaft is 48 wide
D_X = 2256.0           # the left wall's face: the notch is D_X … +48
D_V = 300.0            # pt/s, the wall below
D_STOP = 3072.0        # its face when it stands still: the ladder's shaft begins here
D_SAW = 2688.0         # centre of the half saw
D_TEETH = 2880.0       # left end of the teeth behind it
D_REST = 0.5           # s he may stand on the third plank


def D_front(x):
    """Seconds after the switch in the notch until the wall's face is at x."""
    return (x - D_X) / D_V


def D_plank(n, **kw):
    return trap("DPlank%d" % n, "hidden_platform", dict({"platform_rect": r(D_STOP, D_L - 48 * n, 48, 6), "one_way": True, "line_look": True, "reveal": 2}, **kw))


def D_gone(**kw):
    return dict({"action": 1, "blink_count": 0}, **kw)


D_STAND = f("dir r|to 2650|dir 0")                       # just past the switch, then no button until he lies at the bottom of the shaft
D_DOWN = D_STAND + f("wait 140|grounded|wait 10")
D_FALL = D_DOWN + f("to 2282|dir 0|grounded")            # through the picture, past the switch, on the lower ground
D_JUMP1 = D_FALL + f("wait 66|jump 2|grounded")          # the half saw
D_JUMP2 = D_JUMP1 + f("wait 12|jump 2|grounded")         # the teeth
D_FOOT = D_JUMP2 + f("wait 45")
D_STEP = f("jump 2|wait 4|grounded|wait 10")
D_SOLUTION = D_FOOT + D_STEP * 5 + f("dir r|to 3138")

PART_D = {
    "solids": [r(2208, D_U, 672, 96), r(2208, 240, 48, 480), r(2640, 0, 48, 48), r(2928, 0, 144, 432), r(2304, D_M, 624, 96), r(2256, D_L, 912, 192), r(3120, D_P, 48, 240)],
    "slopes": [],
    "nodes": [
        forbidden("DNoRight", "move_right", start_with=Path("../DWall"), start_signal=Sn("step_started"), start_count=2, grace=0.0, stop_with=Path("../Switch5D")),
        forbidden("DNoJump", "jump", start_with=Path("../Switch2D"), stop_with=Path("../Switch4D")),
        # the upper corridor
        block("Switch1D", r(D_S1 - 12, D_U - 12, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=r(D_S1 - 12, 40, 36, 104), steps=[{"to": v(0, 6), "time": 0.05}]),
        block("DBarrier", r(2640, 48, 48, 96), steps=[{"to": v(0, 96), "speed": 600.0, "hide": True}], **follow("Switch1D")),
        trap("DWallTeeth", "hidden_spikes", dict({"spikes_pos": v(D_B + 48, 0), "count": 4, "wall_dir": 1, "reach": 14.0, "up_time": -1.0, "pop_time": 0.05, "harmless": True,
                                                  "rides_on": Path("../DWall")}, **follow("Switch1D", 0.15))),
        block("DWall", r(D_B, 0, 48, 96), push_gap=5.0, steps=[{"to": v(0, 0), "time": 0.5}, {"to": v(0, 48), "time": 0.1}, {"wait": 0.13, "to": v(D_E - 48 - D_B, 48), "speed": 450.0}],
              **follow("Switch1D")),
        # the shaft and the way back
        block("Switch2D", r(D_E + 36, 276, 12, 24), solid=False, nub=True, nub_base=v(1, 0), trigger_rect=r(D_E, 276, 48, 24), steps=[{"to": v(6, 0), "time": 0.05}]),
        block("Switch3D", r(2388, 240, 24, 12), solid=False, nub=True, nub_base=v(0, -1), trigger_rect=r(2388, 240, 24, 13), steps=[{"to": v(0, -6), "time": 0.05}]),
        trap("DTile", "fake_floor", {"tile_rect": r(D_X, D_M, 48, 48), "reveal_after_first": False}),
        # the lower corridor
        block("Switch4D", r(D_X, 468, 12, 24), solid=False, nub=True, nub_base=v(-1, 0), trigger_rect=r(D_X, 472, 48, 20), steps=[{"to": v(-6, 0), "time": 0.05}]),
        block("DPush", r(D_X - 48, 432, 48, 96), start_hidden=True, steps=[{"to": v(D_STOP - D_X, 0), "speed": D_V}], **follow("Switch4D")),
        saw("DSaw", v(D_SAW, D_L), 30, start_hidden=True, behind_terrain=True, steps=[{"rise": 0.1, "z": 0}], **follow("Switch4D", 0.6)),
        trap("DTeeth", "hidden_spikes", dict({"spikes_pos": v(D_TEETH, D_L - 15), "count": 2, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.08},
                                             **follow("Switch4D", D_front(D_SAW + 24)))),
        # the ladder
        block("Switch5D", r(3084, D_L - 12, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=r(3076, 440, 44, 88), steps=[{"to": v(0, 6), "time": 0.05}]),
        D_plank(1, **D_gone(**follow("DPlank3", D_REST))), D_plank(2, **D_gone(**follow("DPlank3", D_REST))),
        D_plank(3, **D_gone(trigger_rect=r(D_STOP, 372, 48, 12), zone_require="grounded", trigger_delay=D_REST)),
        D_plank(4), D_plank(5),
        trap("DFootTeeth", "hidden_spikes", dict({"spikes_pos": v(D_STOP, D_L - 15), "count": 2, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.08}, **follow("DPlank3", D_REST))),
    ],
    "solution": D_SOLUTION,
    "map": [
        ("R1", "R38-P4-1: a switch in the floor opens the barrier right behind it", ["Switch1D", "DBarrier"], "RETAINED"),
        ("R2", "R38-P4-2, -3, -4, -5: the piece of wall he has walked under gets teeth, drops behind him after 0.5 s and runs at 450 pt/s; its teeth do nothing, it pushes him, standing, "
               "to the end of the floor and into the shaft", ["DWall", "DWallTeeth"], "RETAINED"),
        ("R3", "R38-P4-6, -7, R38-P5-8: from half a second after that switch Right kills, pressed or still held, in all three corridors", ["DNoRight"], "RETAINED"),
        ("R4", "R38-P4-9, -10: he falls past a switch in the shaft, and from then on Jump kills too; only Left is free", ["Switch2D", "DNoJump"], "RETAINED"),
        ("R5", "R38-P4-11: the switch on the ceiling is bait: only the jump that kills could reach it", ["Switch3D"], "RETAINED"),
        ("R6", "R38-P4-12, R38-P5-1: the last tile of the middle floor is only a picture", ["DTile"], "RETAINED"),
        ("R7", "R38-P5-2, -3, -4, -9: he falls past a switch; Jump is free again, and a wall as high as the corridor pushes him right at 300 pt/s to the ladder and shuts the way back",
         ["Switch4D", "DPush"], "RETAINED"),
        ("R8", "R38-P5-5, -6, -7: half a saw comes up in his way, 0.6 s after the switch; one jump clears it, neither early nor late", ["DSaw"], "RETAINED"),
        ("R9", "R38-P5-10, -11: a ladder of five thin planks up to the pillar", ["DPlank4", "DPlank5"], "RETAINED"),
        ("A1", "A38-D-1: teeth come up behind the saw while he is over it and the wall still pushes; two jumps at once end in them", ["DTeeth"], "ADDED"),
        ("A2", "A38-D-2: the third plank gives way half a second after he has landed on it, the two below go with it, and teeth wait at the foot", ["DPlank3", "DPlank1", "DPlank2", "DFootTeeth"], "ADDED"),
        ("A3", "A38-D-3: a last switch at the foot of the ladder, which the wall pushes him onto, makes Right free again", ["Switch5D"], "ADDED"),
    ],
    "wrong": [
        ("hold Right through the barrier", ["dir r", "wait 300"], ["DNoRight"]),
        ("walk on after the wall has dropped", D_STAND + f("wait 45|dir r|wait 20"), ["DNoRight"]),
        ("jump for the switch on the ceiling", D_DOWN + f("to 2400|dir 0|wait 15|jump 2|wait 30"), ["DNoJump"]),
        ("turn round in the middle corridor", D_DOWN + f("to 2500|dir r|wait 20"), ["DNoRight"]),
        ("let the wall do it all", D_FALL + ["wait 200"], ["DSaw", "DPush"]),
        ("jump too early", D_FALL + f("wait 48|jump 2|wait 100"), ["DSaw", "DPush"]),
        ("two jumps at once", D_FALL + f("wait 66|jump 2|grounded|jump 2|wait 100"), ["DTeeth", "DPush"]),
        ("one jump and rest", D_JUMP1 + ["wait 150"], ["DTeeth", "DPush"]),
        ("rest on the third plank", D_FOOT + D_STEP * 3 + ["wait 120"], ["DFootTeeth", "DPlank3"]),
    ],
    "decisions": [
        "UNKNOWN: since when Jump kills → since the switch in the shaft; before it Jump is free, also while the toothed wall pushes him",
        "UNKNOWN: whether a held Jump is spared after that switch → yes, for half a second, as Right is after the first one",
        "UNKNOWN: whether a new press of Right in the first half second kills → no: until the wall drops the button is free, pressed or held",
        "UNKNOWN: what the switch on the ceiling does → it goes in like any other and does nothing; no living Nib can reach it",
        "UNKNOWN: whether the teeth of the pushing wall kill in some other way → never",
        "UNKNOWN: when Right becomes free again → with a switch at the foot of the ladder: here every change of the buttons has its switch",
        "UNKNOWN: whether he may stand at the bottom of the shaft for ever → yes, Left is free there and nothing is lost",
        "The half saw is 30 high instead of 26: with our smaller Nib the measured one would be an easier jump than in the reference",
        "The third plank takes the two below it along: whoever fell back onto them could never climb past the gap",
    ],
    "why": "In the reference the lower corridor asks for one jump and the ladder is a rest. Ours asks for a second jump, with its own rhythm, while the wall still pushes, "
           "and one of the planks is no place to stand.",
}


# ---- part E (x 3168-4512) ----
E_IN, E_OUT = 3312.0, 4080.0      # the tunnel: from the first room to the last one, one tile high
E_HOLE, E_BED = 4152.0, 4200.0    # the last room: a ledge of 72, the hole of 48, eight teeth, the door
E_DOOR = 4416.0
E_ROOF, E_FLOOR = 384.0, 432.0
E_LINE = 3424.0                   # past this line the tunnel begins to shut behind him
E_NOTCH = 24.0                    # so much of its mouth stays open: whoever stops there is out of the tunnel
E_LATE = 0.43                     # the hole after the teeth (measured)
E_STAY = 1.39                     # how long the teeth stay out (measured)
E_PAUSE = 0.35                    # then they are gone for so long ...
E_AGAIN = 0.50                    # ... and come once more, for the last time


def E_shut(i):
    """One of eight pieces that come up out of the tunnel's floor behind him, one after the other from the left, 0.35 s after he has passed the line."""
    return block("EShut%d" % i, r(E_IN + 96 * i, E_FLOOR, 96.0 - (E_NOTCH if i == 7 else 0.0), 48), start_hidden=True, crush=True, trigger_rect=right_of(E_LINE, E_ROOF + 2, 44),
                 steps=[{"wait": 0.35 + 0.41 * i, "to": v(0, -48), "speed": V, "tremble": 2.0, "transient": True}])


E_SHUT = ["EShut%d" % i for i in range(8)]
E_START = f("dir 0|grounded")
E_OVER = E_START + f("to 3158|dir r|jump 20|grounded")          # over the false door into the mouth of the tunnel
E_THERE = E_OVER + f("dir r|to 4102|dir 0")                       # through it, and a stop before the hole
E_LAST = f("dir r|to 4144|jump 20")

PART_E = {
    "solids": [r(3168, E_FLOOR, E_HOLE - 3168, 288), r(E_IN, 0, E_OUT - E_IN, E_ROOF), r(E_BED, E_FLOOR, 4512 - E_BED, 288), r(4464, 0, 48, E_FLOOR)], "slopes": [],
    "nodes": [
        false_door("EDoor", 3240, E_FLOOR),
        block("ETunnel", r(E_IN, E_ROOF, E_OUT - E_IN, 48), trigger_rect=r(3190, 272, 114, 154), steps=[{"to": v(0, 48), "speed": V, "hide": True}]),
    ] + [E_shut(i) for i in range(8)] + [
        trap("ETeeth", "hidden_spikes", {"spikes_pos": v(E_BED, E_FLOOR - 15), "count": 8, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.05, "retract_time": 0.07,
                                         "trigger_rect": right_of(E_OUT - 7, E_ROOF + 2, 44), "retract_with": Path("../EHole"), "retract_signal": Sn("step_started"), "retract_count": 3}),
        block("EHole", r(E_HOLE, E_FLOOR, 48, 288), carry_x=False,
              steps=[{"to": v(-48, 0), "speed": V, "hide": True}, {"wait": E_STAY - E_LATE - OPEN, "to": v(-48, 0), "snap": True}, {"to": v(-48, 0), "snap": True}], **follow("ETeeth", E_LATE)),
        trap("ETeethAgain", "hidden_spikes", dict({"spikes_pos": v(E_BED, E_FLOOR - 15), "count": 8, "tall": True, "visual_hazard": True, "up_time": E_AGAIN, "pop_time": 0.05,
                                                   "retract_time": 0.07}, **follow("EHole", E_PAUSE, "step_started", 3))),
        ("exit", "Exit", {"position": v(E_DOOR, E_FLOOR)}),
    ],
    "solution": E_THERE + f("wait 125") + E_LAST + f("clear 200"),
    "map": [
        ("R1", "R38-P6-2, -3: the door below the pillar looks like the end of the level and kills him who goes in; he has to go over it", ["EDoor"], "RETAINED"),
        ("R2", "R38-P6-1: while he comes down behind the pillar the foot of the wall sinks away over its whole length and leaves a tunnel one tile high", ["ETunnel"], "RETAINED"),
        ("R3", "R38-P6-5, -7: as he comes out of the tunnel the teeth rise in front of the second door, for 1.39 s", ["ETeeth"], "RETAINED"),
        ("R4", "R38-P6-6: 0.43 s after the teeth the floor in front of them slides away for good, wherever he is", ["EHole"], "RETAINED"),
        ("R5", "R38-P6-8: the second door is the real one", ["@exit"], "RETAINED"),
        ("A1", "A38-E-1: the tunnel shuts again behind him, piece by piece from the left, a little slower than he runs; the reference's run is quiet", E_SHUT, "ADDED"),
        ("A2", "A38-E-2: the teeth go in, and after 0.35 s they come once more, for 0.5 s; then they are gone for good", ["ETeethAgain"], "ADDED"),
    ],
    "wrong": [
        ("off the pillar and into the door", E_START + f("dir r|wait 200"), ["EDoor"]),
        ("have a look at the tunnel first", E_OVER + f("dir r|to 3700|dir 0|wait 200"), ["EShut4"]),
        ("turn round in the tunnel", E_OVER + f("dir r|to 3436|dir l|wait 200"), ["EShut0"]),
        ("run on", E_OVER + f("dir r|wait 400"), ["ETeeth"]),
        ("over the hole, never mind the teeth", E_THERE + f("wait 20") + E_LAST + f("wait 200"), ["ETeeth"]),
        ("go when the teeth go in", E_THERE + f("wait 70") + E_LAST + f("wait 200"), ["ETeethAgain"]),
        ("wait for the teeth and walk", E_THERE + f("wait 125|dir r|wait 200"), ["EHole"]),
    ],
    "why": "In the reference the way through the tunnel is a rest, and once the teeth are in, the door is his. Ours closes the tunnel behind him, so that he comes into the last room at a run and has to stop there at once, "
           "and the teeth come a second time for him who was only waiting for them to go.",
    "decisions": [
        "UNKNOWN: whether the first door kills or the button → the door; nothing is forbidden in part E",
        "UNKNOWN: whether he may land in front of the first door and jump it from there → yes, from beside the pillar",
        "UNKNOWN: whether the teeth come again when he crosses the line again → no: once, a second time by the clock (ours), then never",
        "UNKNOWN: whether a jump from the tunnel's mouth goes over hole and teeth together → not here: eight teeth, too long for one jump, and for two",
        "The tunnel starts to shut when he is 112 into it, not before: whoever steps in and out again can never be left in the first room with a shut tunnel",
        "The last 24 of the tunnel stay open: a stop in its very mouth, as in the reference, is a good one",
        "The door does not hop: over the hole he cannot do anything about it any more, and behind the teeth it would only be a longer walk",
    ],
}


# ---- the one stage ----------------------------------------------------------------------------------------------------------------
# A flag stands where two parts meet. A death after it starts at the flag; every part starts with the ordinary controls and its own beginning.
PARTS = [("A", PART_A), ("B", PART_B), ("C", PART_C), ("D", PART_D), ("E", PART_E)]
FLAGS = {"B": (900, 120, 0), "C": (1464, 432, 960), "D": (2232, 144, 1440), "E": (3144, 288, 2208)}      # feet x, y, and where the picture may begin from then on


def flag(p):
    x, y, left = FLAGS[p]
    return trap("F" + p, "checkpoint", {"trigger_rect": r(x - 12, y - 72, 24, 72), "feet": v(x, y), "part_left": float(left)})


def join():
    solids, slopes, nodes, rows, wrong, why, dec, sol, seen = [], [], [], [], [], [], [], [], {"R": 0, "A": 0}
    for p, q in PARTS:
        solids += q["solids"]
        slopes += q["slopes"]
        if p != "A":
            nodes.append(flag(p))
            sol += ["flag F" + p]
        nodes += q["nodes"]
        sol += q["solution"]
        for i, text, names, status in q["map"]:      # numbered through: R1 ... and A1 ...
            seen[i[0]] += 1
            rows.append(("%s%d" % (i[0], seen[i[0]]), "part %s: %s" % (p, text), names, status))
        wrong += [("part %s: %s" % (p, a), ([] if p == "A" else ["from F" + p]) + b, c) for a, b, c in q["wrong"]]
        why.append(q["why"])
        for t in q["decisions"]:
            t = t[len("Part %s" % p):].lstrip(",: ") if t.startswith("Part %s" % p) else t
            dec.append("part %s: %s" % (p, t))
    rows.append(("A%d" % (seen["A"] + 1), "a flag where two parts meet; the reference has none", ["F" + p for p in FLAGS], "ADDED"))
    out = {"spawn": PART_A["spawn"], "kill_y": KILL_Y, "props": props(432, room_width=ROOM, open_sides=True), "solids": solids, "nodes": nodes,
           "def": d(mechanic="checkpoint", solution=sol, par=75.0, deaths=(40, 150), difficulty=7,
                    goal="One long way. Nothing in it is new, and nothing in it is where he left it.", tags=["combination", "memory", "bait", "controls", "timing"]),
           "name": "All at Once", "map": rows, "wrong": wrong, "why": " ".join(why),
           "decisions": ["One long stage as in the reference, with a real flag where two parts meet, as the owner wanted it for Level 030; the reference has none"] + dec}
    if slopes:
        out["slopes"] = slopes
    out["views"] = cards()
    return out


# The cards: the room cut into views of one screen (part, left edge, two moments of the run in frames, what the view shows). See pencil_export.py, "parts".
CARDS = [("A", 0, 196, 262, "the ramp"), ("B", 560, 600, 775, "the ring and the stairs"), ("C", 1200, 1068, 1175, "the lift"),
         ("D", 2040, 1370, 1776, "three corridors"), ("D", 2040, 1450, 1946, "shaft and ladder"), ("E", 3216, 2117, 2257, "the tunnel"), ("E", 3216, 2350, 2425, "the last room")]


def cards():
    why = dict(PARTS)
    return {"notes": ["The cards draw five stage pips as for every level; in the game they are the five parts of this one stage."],
            "parts": [{"left": x, "name": "part %s: %s" % (p, n), "frames": [a, b], "match": "part %s" % p, "why": why[p]["why"]} for p, x, a, b, n in CARDS]}


STAGES = [join()]
