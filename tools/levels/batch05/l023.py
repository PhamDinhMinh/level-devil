# Level 023 · Line of Fire (D5–D6). Phase 4.5 Batch 05 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch05_l23_measured.md (authoritative). World x = reference screen x − 152, y 1:1, snapped to our
# 48 pt grid where the reference is within a few px of it. Bullets and missiles = traps/shells.gd, springs = traps/launch_pad.gd,
# cannons = MovingBlock.cannon (scenery, not solid, as in the reference).
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Line of Fire",
    "reference": "reference L23",
    "goal": "A cannon fires flat bullets, and what sets it off changes in every room.",
    "tags": ["chase", "timing", "reading", "combination"],
    "world": 2,
}

KILL_Y = 780.0
L, R = v(-1, 0), v(1, 0)
BULLET = v(34, 48)                # thickness × length


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


def block(name, rect, **kw):
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


def bullets(name, origins, speed, dirs=None, dir=None, **kw):
    """Bullets of reference L23: 48 long, 34 thick; drawn behind the cannon they come out of."""
    p = {"origins": [v(x, y) for x, y in origins], "speed": float(speed), "size": BULLET, "look": 1, "behind_terrain": True,
         "blast": v(116, 110)}
    if dirs:
        p["dirs"] = dirs
    if dir:
        p["dir"] = dir
    p.update(kw)
    return trap(name, "shells", p)


def cannon(name, x, y, side, **kw):
    """48 × 48 with its foot on y + 48; side ±1 = the way it fires. Nib walks through it."""
    return block(name, r(x, y, 48, 48), solid=False, crush=False, cannon=side, **kw)


def rise(t=0.08, wait=0.0):
    return [{"to": v(0, 48), "snap": True}, {"wait": wait, "to": v(0, 0), "time": t}]


def button(name, x, floor, **kw):
    """A floor button of the one switch size (24 × 12, look of 021·5; owner, 2026-12-23), half of it stays out when pressed. x = its middle."""
    p = {"solid": False, "crush": False, "nub": True, "nub_base": v(0, 1)}
    p.update(kw)
    return block(name, r(x - 12, floor - 12, 24, 12), **p)


def follow(src, delay=0.0, signal=None, count=1):
    """fire_with another trap of the stage, `delay` s after it."""
    p = {"fire_with": Path("../" + src), "chain_delay": float(delay)}
    if signal:
        p["fire_signal"] = Sn(signal)
        p["fire_count"] = count
    return p


def pads(name, places, **kw):
    """Springs: x = middle, y = top of the plate."""
    return trap(name, "launch_pad", dict({"pads": [v(x, y) for x, y in places]}, **kw))


def line(name, x, y, w):
    return ("oneway", name, {"rect": r(x, y, w, 12)})


def weak_line(name, x, y, w, after):
    """A dashed line like the others that is gone `after` s after Nib lands on it."""
    return trap(name, "hidden_platform", {"platform_rect": r(x, y, w, 12), "one_way": True, "reveal": 2, "line_look": True,
                                          "action": 1, "blink_count": 0, "wobble_time": after,
                                          "trigger_rect": r(x, y - 36, w, 36), "zone_require": "grounded"})


def d(**kw):
    return dict({"difficulty": 5, "naive_dies": True}, **kw)


# ---- 023·1 Steady, Steady, Burst: a cannon on the upper floor, a button and three bullets from behind on the lower ------
S1_U, S1_L = 336.0, 480.0
S1_Y = 311.0                                  # bullets on the upper floor: 293.5–328.5
S1_CAN = (1176, S1_Y)
S1_FIRST = ["dir r", "to 588", "jump 22", "grounded"]                      # over the first bullet, across the burst's line
S1_REST = ["dir l", "to 372", "jump 22", "to 300", "dir 0", "grounded", "wait 175"]
S1_BACK = ["dir r", "to 800", "jump 22", "grounded", "to 975", "dir 0", "grounded"]
S1_PRESS = ["dir l", "to 574", "dir r", "to 1100"]
S1_SOLUTION = S1_FIRST + S1_REST + S1_BACK + S1_PRESS + ["jump 16", "clear 200"]

STAGE1 = {
    "spawn": v(72, S1_U), "kill_y": KILL_Y, "props": dict(ref_props(S1_L), open_sides=True),
    "solids": [r(0, S1_U, 960, 48), r(1008, S1_U, 288, 48), r(0, S1_L, 1128, 240), r(1176, S1_L, 120, 240)],
    "nodes": [
        line("Rest", 240, 288, 96),
        bullets("Steady", [S1_CAN] * 4, 240, dir=L, stagger=1.5, loop_time=6.0, stop_with=Path("../Burst"),
                trigger_rect=r(100, 200, 24, 136), zone_dir=1),
        bullets("Burst", [S1_CAN] * 3, 240, dir=L, delays=[0.5, 0.85, 1.19], trigger_rect=r(626, 0, 24, 336), zone_dir=1),
        bullets("LastShot", [S1_CAN], 240, dir=L, armed_by=Path("../Burst"), trigger_delay=0.2,
                trigger_rect=r(492, 0, 24, 336), zone_dir=1),
        cannon("Cannon", 1152, 288, -1),
        button("Button", 552, S1_L, trigger_rect=r(537, 440, 30, 40), steps=[{"to": v(0, 6), "snap": True}]),
        bullets("Behind", [(-24, 455)] * 3, 234, dir=R, delays=[0.64, 1.05, 1.46], **follow("Button")),
        block("WallUp", r(1056, 384, 48, 46), crush=False, **follow("Button", 3.25), steps=[{"to": v(0, -46), "speed": 30.7}]),
        block("WallDown", r(1056, 434, 48, 46), crush=False, **follow("Button", 3.25), steps=[{"to": v(0, 46), "speed": 30.7}]),
        trap("DoorHole", "collapsing_floor", {"segment_rect": r(1128, S1_L, 48, 240), "trigger_rect": r(1092, 386, 24, 94),
                                              "zone_dir": 1, "shake_time": 0.0}),
        ("exit", "Exit", {"position": v(1224, S1_L)}),
    ],
    "def": d(mechanic="shells", solution=S1_SOLUTION, par=26.0, deaths=(6, 14),
             goal="The cannon teaches you to jump its bullets, then fires three at once.",
             tags=["timing", "chase", "switch", "precision_jump", "platform"]),
    "name": "Steady, Steady, Burst",
    "map": [
        ("R1", "R23-1-1: the cannon starts on Nib's first step right and fires one bullet every 1.5 s", ["Steady", "Cannon"], "RETAINED"),
        ("R2", "R23-1-2: past the middle the steady fire stops and three bullets come together, too close to land between", ["Burst"],
         "RETAINED"),
        ("R3", "R23-1-3: the dashed platform is the answer: every bullet passes below it", ["Rest"], "RETAINED"),
        ("R4", "R23-1-4: the button on the lower floor sends three bullets from behind, 0.67 s later", ["Button", "Behind"], "RETAINED"),
        ("R5", "R23-1-5: the wall before the door slides open 3.25 s after the press, slowly", ["WallUp", "WallDown"], "RETAINED"),
        ("R6", "R23-1-6: the bullets follow through the open wall and past the door", ["Behind"], "RETAINED"),
        ("R7", "R23-1-7: both edges of the room are open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A23-1-1: the silence after the burst is a lie: one last bullet as Nib comes back from the platform", ["LastShot"], "ADDED"),
        ("A2", "A23-1-2: the floor before the door drops as Nib gets through the wall, with the bullets half a second behind him",
         ["DoorHole"], "ADDED"),
    ],
    "wrong": [
        ("run on into the first bullet", ["dir r", "wait 300"], ["Steady"]),
        ("walk out on the left", ["dir l", "wait 60"], []),
        ("go on against the burst", S1_FIRST + ["wait 100"], ["Burst"]),
        ("jump the burst's first bullet", S1_FIRST + ["to 890", "jump 22", "wait 60"], ["Burst"]),
        ("walk on after the platform", S1_FIRST + S1_REST + ["dir r", "wait 200"], ["LastShot"]),
        ("walk back to meet the bullets", S1_FIRST + S1_REST + S1_BACK + S1_PRESS[:3] + ["to 800", "dir l", "wait 200"], ["Behind"]),
        ("walk straight to the door", S1_FIRST + S1_REST + S1_BACK + S1_PRESS + ["wait 200"], ["DoorHole"]),
    ],
    "why": "In the reference the way is free once the burst has passed, and an open wall means a safe door; ours fires once more and "
           "opens the floor behind the wall.",
    "decisions": [
        "UNKNOWN: whether the burst can be jumped → it cannot: 83 pt between the bullets is less than a landing needs; the platform "
        "or a place far behind it is the way",
        "Button look (owner, 2026-12-21: 'look at the switches of the earlier levels and do the same'): 32 × 12 (24 × 12 and without the mint cap since 2026-12-23, as the nub of 021·5) and half sunk when pressed, as in "
        "014–019; the reference's are 18 high. The zones that press it are unchanged",
        "UNKNOWN: whether the button reacts to a jump over it → it does: its zone is 40 pt tall",
        "UNKNOWN: whether the wall crushes → no, it only blocks",
        "The 5 pt slit between the halves of the wall is kept (4 pt)",
    ],
}

# ---- 023·2 Dig It Yourself: Nib fires the cannon; every bullet opens one block of the wall ------------------------------
S2_F, S2_TOP = 432.0, 288.0
S2_GUN = (72, 408)
S2_V = 288.0
S2_HIT = [(912 + 48 * k - 24 - 72) / S2_V for k in range(4)]      # press → impact (s)
S2_LAG = [0.0, 0.1, 0.17, 0.24]


def s2_button(k):
    """Button k (1–4): goes down on touch, stays down until its bullet has gone off, then the next one takes its place."""
    x = 360 if k < 4 else 264                                       # A2: the last one comes up nearer the cannon
    down = {"to": v(0, 6), "time": 0.02}
    gone = {"wait": round(S2_HIT[k - 1] + 0.42, 3), "to": v(0, 12), "time": 0.03, "hide": True}
    if k == 1:
        return button("Button1", x, S2_F, trigger_rect=r(x - 24, 380, 48, 52), steps=[down, gone])
    return button("Button%d" % k, x, S2_F, start_hidden=True, hold_triggers=[r(x - 24, 380, 48, 52)], hold_in_turn=True,
                  **follow("Shot%d" % (k - 1), 0.42, "burst"),
                  steps=[{"to": v(0, 12), "snap": True}, {"to": v(0, 0), "time": 0.05}, dict(down, hold=0), gone])


def s2_shot(k):
    src = follow("Button1") if k == 1 else follow("Button%d" % k, 0.0, "step_started", 3)
    return bullets("Shot%d" % k, [S2_GUN], S2_V, dir=R, **src)


def s2_block(k):
    x = 912 + 48 * (k - 1)
    steps = [{"to": v(0, 48), "speed": 85.0}]
    kw = {}
    if k == 4:
        kw = {"hold_triggers": [r(921, 384, 183, 48)], "hold_in_turn": True}
        steps += [{"hold": 0, "to": v(0, 0), "time": 0.5},
                  {"wait": round(S2_HIT[3] - 0.5 + 0.24, 3), "to": v(0, 48), "speed": 85.0}]
    return block("Block%d" % k, r(x, 384, 48, 48), steps=steps, **follow("Shot%d" % k, S2_LAG[k - 1], "burst"), **kw)




def s2_round(after):
    """Press, turn, stand still, jump back over the bullet, wait for the block to sink and the button to come up."""
    return ["dir l", "to 392", "dir r", "to 470", "dir l", "to 452", "dir 0", "wait 22", "dir l", "jump 20", "grounded",
            "dir r", "to 440", "dir 0", "wait %d" % after]


S2_THREE = ["dir l", "to 700"] + s2_round(105) + s2_round(115) + s2_round(125)
S2_FOURTH = ["dir l", "to 300", "dir 0", "wait 16", "dir l", "jump 20", "grounded", "dir r", "to 440", "dir 0", "wait 170"]
S2_OUT = ["dir r", "to 909", "dir l", "to 700", "dir 0", "wait 46", "dir l", "jump 20", "grounded"]
S2_SOLUTION = S2_THREE + S2_FOURTH + S2_OUT + ["wait 2", "jump 20", "grounded", "dir r", "to 1176", "clear 200"]

STAGE2 = {
    "spawn": v(1032, S2_TOP), "kill_y": KILL_Y, "props": dict(ref_props(S2_F), open_sides=True),
    "solids": [r(0, S2_F, 1296, 288), r(720, S2_TOP, 384, 96), r(1104, S2_TOP, 144, 48), r(1248, S2_TOP, 48, 144)],
    "nodes": [s2_shot(k) for k in (1, 2, 3, 4)] + [
        bullets("Fifth", [S2_GUN], S2_V, dir=R, **follow("Block4", 0.03, "step_started", 2)),
        bullets("Sixth", [S2_GUN], S2_V, dir=R, **follow("Block4", 0.93, "step_started", 2)),
        cannon("Cannon", 48, 384, 1)] + [s2_button(k) for k in (1, 2, 3, 4)] + [s2_block(k) for k in (1, 2, 3, 4)] + [
        ("exit", "Exit", {"position": v(1176, S2_F)}),
    ],
    "def": d(mechanic="shells", solution=S2_SOLUTION, par=32.0, deaths=(5, 14),
             goal="Your own bullets dig the way. The last one was not yours.",
             tags=["switch", "timing", "bait", "chase", "low_ceiling", "memory"]),
    "name": "Dig It Yourself",
    "map": [
        ("R1", "R23-2-1: the button fires the cannon and stays down until the bullet has gone off; it is good for four",
         ["Button1", "Button2", "Button3", "Button4"], "RETAINED"),
        ("R2", "R23-2-2: one bullet, faster than Nib, straight at the wall", ["Cannon", "Shot1", "Shot2", "Shot3", "Shot4"], "RETAINED"),
        ("R3", "R23-2-3: each bullet sinks one block of the wall", ["Block1", "Block2", "Block3", "Block4"], "RETAINED"),
        ("R4", "R23-2-4: the blast at the wall", ["Shot1", "Shot2", "Shot3", "Shot4"], "RETAINED"),
        ("R5", "R23-2-5: Nib in the tunnel's mouth: the last block comes up again and a fifth bullet is fired without the button",
         ["Block4", "Fifth"], "RETAINED"),
        ("R6", "R23-2-6: a bullet goes off on Nib", ["Shot1", "Shot2", "Shot3", "Shot4", "Fifth"], "RETAINED"),
        ("R7", "R23-2-7: the right edge of the ledge is open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A23-2-1: a sixth bullet 0.9 s behind the fifth: whoever turns to follow the fifth has to jump again", ["Sixth"], "ADDED"),
        ("A2", "A23-2-2: the fourth time the button comes up 96 pt nearer the cannon: half the time to turn round", ["Button4", "Shot4"],
         "ADDED"),
    ],
    "wrong": [
        ("walk off the ledge on the right", ["dir r", "wait 120"], []),
        ("press and walk away", ["dir l", "to 392", "dir r", "to 640", "dir 0", "wait 300"], ["Button1", "Shot1"]),
        ("hide under the ledge", ["dir l", "to 392", "dir r", "to 890", "dir 0", "wait 300"], ["Button1", "Shot1"]),
        ("turn at the last button as at the others", S2_THREE + ["dir l", "to 300", "dir r", "to 378", "dir l", "to 360", "dir 0", "wait 40"],
         ["Button4", "Shot4"]),
        ("run on through the tunnel", S2_THREE + S2_FOURTH + ["dir r", "wait 400"], ["Block4", "Fifth"]),
        ("run right behind the fourth bullet", S2_THREE + S2_FOURTH[:-4] + ["dir r", "wait 300"], ["Block4", "Fifth"]),
        ("follow the fifth bullet at once", S2_THREE + S2_FOURTH + S2_OUT + ["dir r", "wait 200"], ["Fifth", "Sixth"]),
    ],
    "why": "The reference's button never moves and its trap in the tunnel is one bullet; ours brings the last press close to the "
           "muzzle and sends two.",
    "decisions": [
        "UNKNOWN: whether a blast at the wall kills → yes, like every blast (116 wide), so nobody waits beside the block",
        "UNKNOWN: whether block 4 hurts a Nib standing on it as it comes up → it presses him into the ceiling (crush)",
        "UNKNOWN: whether the fifth bullet can be called with fewer blocks open → no: it is armed by block 4",
        "UNKNOWN: the left edge of the floor → open and deadly, like the ledge's right edge",
    ],
}

# ---- 023·3 Wrong Way Round: five corridors, volleys set off by progress; the gap and the door change sides ---------------
S3_V = 432.0
S3_LEFT, S3_RIGHT = 72, 1224
S3_Y = [72, 168, 264, 360, 456]               # the bullets' height in each corridor
S3_C1 = ["dir l", "to 312", "dir 0", "grounded"]
S3_C2 = ["dir r", "to 1034", "dir 0", "grounded"]
S3_C3 = ["dir l", "to 610", "dir r", "to 984", "dir 0", "grounded"]
S3_C4 = ["dir l", "to 216", "dir 0", "grounded"]
S3_SOLUTION = S3_C1 + S3_C2 + S3_C3 + S3_C4 + ["dir r", "to 640", "dir l", "clear 300"]


def s3_slab(name, x, w, y, dx, **kw):
    """A piece of floor that slides 48 pt and moves the gap; Nib is not carried sideways."""
    return block(name, r(x, y, w, 48), behind_terrain=False, crush=False, carry_x=False, steps=[{"to": v(dx, 0), "time": 0.08}], **kw)


STAGE3 = {
    "spawn": v(984, 96), "kill_y": KILL_Y, "props": dict(ref_props(480.0), open_sides=True),
    "solids": [r(0, 96, 288, 48), r(336, 96, 960, 48),
               r(0, 192, 960, 48), r(1056, 192, 240, 48),
               r(0, 288, 288, 48), r(1008, 288, 288, 48),
               r(0, 384, 192, 48), r(336, 384, 960, 48),
               r(0, 480, 1296, 240)],
    "nodes": [
        bullets("Volley1", [(S3_RIGHT, S3_Y[0]), (S3_LEFT, S3_Y[1]), (S3_RIGHT, S3_Y[2]), (S3_LEFT, S3_Y[3])], S3_V, dirs=[L, R, L, R],
                trigger_rect=r(647, 0, 24, 96), zone_dir=-1),
        bullets("Volley2", [(S3_RIGHT, S3_Y[0]), (S3_LEFT, S3_Y[1]), (S3_RIGHT, S3_Y[2]), (S3_LEFT, S3_Y[3])], S3_V, dirs=[L, R, L, R],
                trigger_rect=r(629, 144, 24, 48), zone_dir=1),
        bullets("Volley3", [(S3_RIGHT, S3_Y[0]), (S3_LEFT, S3_Y[1]), (S3_LEFT, S3_Y[2]), (S3_RIGHT, S3_Y[3])], S3_V, dirs=[L, R, R, L],
                **follow("Gap3", 1.02)),
        bullets("Volley4", [(S3_RIGHT, S3_Y[0]), (S3_LEFT, S3_Y[1]), (S3_LEFT, S3_Y[2]), (S3_RIGHT, S3_Y[3])], S3_V, dirs=[L, R, R, L],
                trigger_rect=r(0, 372, 1296, 12), trigger_delay=1.9),
        bullets("DoorShot", [(S3_RIGHT, S3_Y[4])], S3_V, dir=L, **follow("Exit", 1.02)),
        cannon("Cannon1", 1200, 48, -1),
        cannon("Cannon2", 48, 144, 1),
        cannon("Cannon3R", 1200, 240, -1, **follow("Gap3"), steps=[{"to": v(0, 48), "time": 0.08, "hide": True}]),
        cannon("Cannon3L", 48, 240, 1, start_hidden=True, **follow("Gap3"), steps=rise(wait=0.07)),
        cannon("Cannon4L", 48, 336, 1, **follow("Gap3"), steps=[{"to": v(0, 48), "time": 0.08, "hide": True}]),
        cannon("Cannon4R", 1200, 336, -1, start_hidden=True, **follow("Gap3"), steps=rise(wait=0.07)),
        cannon("Cannon5", 1200, 432, -1, start_hidden=True, **follow("Exit"), steps=rise(t=0.12)),
        s3_slab("Gap2", 1008, 48, 192, -48, trigger_rect=r(892, 144, 24, 48), zone_dir=1),
        s3_slab("Gap3", 336, 672, 288, -48, trigger_rect=r(652, 240, 24, 48), zone_dir=-1),
        s3_slab("Gap4", 192, 96, 384, 48, trigger_rect=r(404, 336, 24, 48), zone_dir=-1),
        trap("Exit", "moving_exit", {"anchors": [v(1224, 480), v(72, 480)], "triggers": [r(620, 432, 24, 48)], "zone_dir": 1,
                                     "hop_times": [0.82], "hop_wrap": [True], "hop_linear": True}),
    ],
    "def": d(mechanic="shells", solution=S3_SOLUTION, par=22.0, deaths=(5, 14),
             goal="Walk and never stop; the way down is where you were not going.",
             tags=["chase", "timing", "reading", "keep_moving", "low_ceiling", "multi_trap"]),
    "name": "Wrong Way Round",
    "map": [
        ("R1", "R23-3-1: flat bullets at 1.8 times Nib's speed; the corridors are too low to jump them",
         ["Volley1", "Volley2", "Volley3", "Volley4", "DoorShot", "Cannon1", "Cannon2"], "RETAINED"),
        ("R2", "R23-3-2: the first volley, one bullet in each of the four corridors, when Nib is past the middle of the first", ["Volley1"],
         "RETAINED"),
        ("R3", "R23-3-3: the second volley past the middle of the second corridor, now from behind", ["Volley2"], "RETAINED"),
        ("R4", "R23-3-4: near the middle of the third corridor the gap moves to the other end and both cannons change sides",
         ["Gap3", "Cannon3R", "Cannon3L", "Cannon4L", "Cannon4R"], "RETAINED"),
        ("R5", "R23-3-5: the third volley 1.02 s later, behind a Nib who has turned", ["Volley3"], "RETAINED"),
        ("R6", "R23-3-6: the fourth volley 1.9 s after he lands in the fourth corridor", ["Volley4"], "RETAINED"),
        ("R7", "R23-3-7: the door runs out on the right and comes in on the left; a cannon takes its place", ["Exit", "Cannon5"], "RETAINED"),
        ("R8", "R23-3-8: that cannon's shot 1.02 s later", ["DoorShot"], "RETAINED"),
        ("R9", "R23-3-9: a bullet goes off on Nib", ["Volley1", "Volley2", "Volley3", "Volley4", "DoorShot"], "RETAINED"),
        ("R10", "R23-3-10: both ends of every corridor are open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A23-3-1: the second floor's gap steps on 48 pt as Nib comes to it: the bullet behind him gains 0.2 s", ["Gap2"], "ADDED"),
        ("A2", "A23-3-2: the fourth floor's gap steps on 96 pt just before Nib is there", ["Gap4"], "ADDED"),
    ],
    "wrong": [
        ("walk out on the right", ["dir r", "wait 120"], []),
        ("stop in the first corridor", ["dir l", "to 600", "dir 0", "wait 200"], ["Volley1"]),
        ("stop at the old gap of the second", S3_C1 + ["dir r", "to 984", "dir 0", "wait 200"], ["Volley2", "Gap2"]),
        ("go on to the third corridor's old gap", S3_C1 + S3_C2 + ["dir l", "to 330", "dir 0", "wait 300"], ["Gap3", "Volley3"]),
        ("rest below the third gap", S3_C1 + S3_C2 + S3_C3 + ["wait 300"], ["Volley4"]),
        ("stop at the fourth corridor's old gap", S3_C1 + S3_C2 + S3_C3 + ["dir l", "to 312", "dir 0", "wait 300"], ["Gap4", "Volley4"]),
        ("run after the door", S3_C1 + S3_C2 + S3_C3 + S3_C4 + ["dir r", "to 1000", "dir l", "wait 300"], ["Exit", "DoorShot"]),
    ],
    "why": "The reference's gaps wait where they are but for one; ours has two more that step on in front of a Nib who already has a "
           "bullet behind him.",
    "decisions": [
        "The research table puts floor 4's gap at x 1111–1160, but its own solution, the margins of C4 (532 px) and attempt 2 (standing at "
        "1109–1160 in C4) only fit a gap at 440–489, so ours is on the left (288–336)",
        "UNKNOWN: whether the trigger lines also work the other way → each fires only in the walking direction it was seen in",
        "UNKNOWN: whether the sliding floor carries or crushes Nib → neither: it slides under him",
        "UNKNOWN: the left edges → open and deadly, like the right one",
    ],
}

# ---- 023·4 The Decoy: a gate that opens by itself, a missile that turns round, springs and lines up to the door -----------
S4_F = 528.0
S4_UP = ["dir r", "to 1070", "launched", "aim 1176", "launched", "aim 1100", "grounded"]
S4_ROWS = ["dir l", "to 870", "jump 22", "aim 690", "grounded", "dir l", "to 592", "jump 22", "to 562", "dir 0", "grounded",
           "jump 22", "grounded", "jump 22", "grounded"]
S4_TOP = ["dir r", "jump 22", "to 590", "dir 0", "grounded", "dir l", "jump 22", "to 562", "dir 0", "grounded",
          "dir l", "to 446", "jump 22", "to 316", "dir 0", "grounded"]
S4_SOLUTION = S4_UP + S4_ROWS + S4_TOP + ["dir l", "to 262", "jump 22", "clear 200"]

STAGE4 = {
    "spawn": v(456, S4_F), "kill_y": KILL_Y, "props": ref_props(S4_F),
    "solids": [r(0, 0, 48, 720), r(48, 0, 48, 480), r(48, S4_F, 1200, 192), r(96, 432, 912, 48), r(1200, 0, 96, 720),
               r(1152, 384, 48, 48), r(96, 144, 144, 48)],
    "nodes": [
        bullets("Missile", [(72, 504)], 600, dir=R, chase_shells=[0], chase_dist=960.0, chase_wait=0.12, chase_speed=150.0,
                chase_accel=8.0, chase_max=200.0, **follow("Cannon", 0.5)),
        cannon("Cannon", 48, 480, 1, start_hidden=True, trigger_rect=r(340, 480, 40, 48), **follow("Gate", 1.0), steps=rise()),
        button("Button", 360, S4_F, trigger_rect=r(340, 480, 40, 48), steps=[{"to": v(0, 6), "snap": True}]),
        block("Gate", r(960, 480, 48, 48), crush=False, trigger_rect=r(910, 480, 24, 48), zone_dir=1,
              steps=[{"to": v(0, 48), "speed": 295.0}]),
        pads("Springs", [(1080, 519), (936, 423), (1176, 375)], launch=1005.0),
        line("L96", 432, 96, 144),
        weak_line("L144a", 576, 144, 96, 0.55), line("L144b", 816, 144, 240),
        weak_line("L192a", 240, 192, 96, 0.35), line("L192b", 528, 192, 96), line("L192c", 768, 192, 48), line("L192d", 864, 192, 288),
        line("L240a", 288, 240, 96), line("L240b", 480, 240, 96), line("L240c", 960, 240, 144),
        line("L288a", 480, 288, 96), line("L288b", 864, 288, 144),
        line("L336", 528, 336, 192),
        ("exit", "Exit", {"position": v(168, 144)}),
    ],
    "def": d(mechanic="shells", difficulty=6, solution=S4_SOLUTION, par=20.0, deaths=(6, 18),
             goal="The gate opens without the button. Then something comes out behind you, and it does not stop.",
             tags=["bait", "chase", "vertical", "timing", "spring", "keep_moving"]),
    "name": "The Decoy",
    "map": [
        ("R1", "R23-4-1: the gate sinks by itself when Nib walks to it", ["Gate"], "RETAINED"),
        ("R2", "R23-4-2: 1.0 s later a cannon comes up at the far end of the tunnel", ["Cannon"], "RETAINED"),
        ("R3", "R23-4-3: the button is a pure trap: it calls the cannon at once and opens nothing", ["Button", "Cannon"], "RETAINED"),
        ("R4", "R23-4-4: the missile fills the tunnel at 600", ["Missile"], "RETAINED"),
        ("R5", "R23-4-5: past the tunnel it stops for a moment, then follows Nib at 150 through terrain and platforms", ["Missile"],
         "RETAINED"),
        ("R6", "R23-4-6: it goes off on Nib", ["Missile"], "RETAINED"),
        ("R7", "R23-4-7: three springs, 180 pt", ["Springs"], "RETAINED"),
        ("R8", "R23-4-8: a Jump press in the same frame cancels the spring", ["Springs"], "RETAINED"),
        ("R9", "R23-4-9: the dashed platforms are one-way", ["L96", "L144b", "L192b", "L192c", "L192d", "L240a", "L240b", "L240c",
                                                       "L288a", "L288b", "L336"], "RETAINED"),
        ("A1", "A23-4-1: two of the last dashed platforms give way after Nib has landed on them", ["L144a", "L192a"], "ADDED"),
        ("A2", "A23-4-2: the missile does not keep its speed: 150, then faster all the time up to 200", ["Missile"], "ADDED"),
    ],
    "wrong": [
        ("press the button", ["dir l", "to 370", "dir 0", "wait 200"], ["Button", "Cannon", "Missile"]),
        ("turn back into the tunnel", ["dir r", "to 1000", "dir l", "wait 200"], ["Gate", "Cannon", "Missile"]),
        ("stand still on the slab", ["dir r", "to 1070", "launched", "aim 960", "grounded", "dir 0", "wait 500"], ["Gate", "Missile"]),
        ("rest on the first row", S4_UP + ["wait 700"], ["Missile"]),
        ("rest below the top", S4_UP + S4_ROWS + ["wait 500"], ["Missile"]),
    ],
    "why": "The reference's missile never gets faster and every platform holds; ours gains on a Nib who rests, and two resting "
           "places near the top do not hold.",
    "decisions": [
        "UNKNOWN: what the missile does at a closed gate → it goes off there",
        "UNKNOWN: whether the gate still opens after the button → yes, the two are independent",
        "UNKNOWN: whether the missile ends → it never does (reference: alive for more than 7.4 s)",
        "Springs lift 195 pt instead of 180: the third spring's top must clear the 192 row on our grid",
        "Only one missile per life, as in the reference",
    ],
}

# ---- 023·5 Three Buttons Up: a room of springs, a cage in three steps, a missile that never gives up ---------------------
S5_F = 576.0
S5_PADS = [(120, 567), (360, 567), (648, 567), (936, 567), (1176, 567),
           (264, 471), (1032, 471), (504, 423), (792, 423), (120, 329), (360, 329), (936, 329), (1176, 329), (552, 231), (744, 231)]
S5_ONE = ["dir l", "to 412", "jump 16", "to 283"]
S5_TWO = ["dir r", "to 316", "jump 16", "to 604", "jump 16", "to 892", "jump 16", "to 1001"]
S5_THREE = ["dir l", "to 980", "jump 16", "to 692", "jump 16", "to 535"]
S5_CLIMB = ["dir r", "to 580", "jump 16", "aim 655", "launched", "aim 792", "launched", "aim 916", "launched", "aim 744", "launched",
            "aim 655", "grounded"]
S5_SOLUTION = S5_ONE + S5_TWO + S5_THREE + S5_CLIMB + ["dir l", "clear 200"]


def s5_missile(name, src):
    return bullets(name, [(72, 168)], 500, dir=R, chase_shells=[0], chase_dist=94.0, chase_wait=0.1, chase_speed=89.0,
                   chase_hits=[r(624, 144, 48, 48)], chase_boost=30.0, boost_with=[Path("../Pressed3")], **src)


def s5_button(k, x):
    """Buttons 2 and 3 come up 1.76 s after the one before them was pressed."""
    src = "Button1" if k == 2 else "Button2"
    how = follow(src, 1.76) if k == 2 else follow(src, 1.76, "step_started", 3)
    return button("Button%d" % k, x, S5_F, start_hidden=True, hold_triggers=[r(x - 19, 540, 38, 36)], hold_in_turn=True, **how,
                  steps=[{"to": v(0, 12), "snap": True}, {"to": v(0, 0), "time": 0.08}, {"hold": 0, "to": v(0, 6), "time": 0.02}])


def s5_cage(name, x):
    """A wall of the cage: one step up per button."""
    return block(name, r(x, 0, 14, 240), behind_terrain=False, crush=False, hold_in_turn=True,
                 hold_triggers=[r(1032 - 19, 540, 38, 36), r(504 - 19, 540, 38, 36)], **follow("Button1"),
                 steps=[{"to": v(0, -48), "speed": 150.0}, {"wait": 1.5, "to": v(0, -48), "time": 0.01},
                        {"hold": 0, "to": v(0, -96), "speed": 150.0}, {"wait": 1.5, "to": v(0, -96), "time": 0.01},
                        {"hold": 1, "to": v(0, -250), "speed": 150.0, "hide": True}])


STAGE5 = {
    "spawn": v(504, S5_F), "kill_y": KILL_Y, "props": dict(ref_props(S5_F), open_sides=True),
    "solids": [r(48, S5_F, 1200, 144), r(0, 192, 96, 48), r(624, 144, 48, 48)],
    "nodes": [
        s5_missile("Missile", follow("Button1")),
        s5_missile("Missile2", follow("Button2", 0.0, "step_started", 3)),
        cannon("Cannon", 48, 144, 1),
        pads("Springs", S5_PADS, bases=list(range(5, 15))),
        button("Button1", 264, S5_F, trigger_rect=r(245, 540, 38, 36), steps=[{"to": v(0, 6), "time": 0.02}]),
        s5_button(2, 1032), s5_button(3, 504),
        block("Pressed3", r(504, 640, 12, 12), solid=False, crush=False, **follow("Button3", 0.0, "step_started", 3),
              steps=[{"to": v(0, 1), "time": 0.01}]),
        s5_cage("CageL", 610), s5_cage("CageR", 672),
        ("exit", "Exit", {"position": v(648, 144)}),
    ],
    "def": d(mechanic="launch_pad", difficulty=6, naive_dies=False, solution=S5_SOLUTION, par=36.0, deaths=(3, 12),
             goal="Three buttons, three corners, and a slow missile that never forgets you.",
             tags=["spring", "vertical", "switch", "chase", "reading", "memory"]),
    "name": "Three Buttons Up",
    "map": [
        ("R1", "R23-5-1: springs that throw Nib up from any touch", ["Springs"], "RETAINED"),
        ("R2", "R23-5-2: a second spring met on the way up starts the throw again", ["Springs"], "RETAINED"),
        ("R3", "R23-5-3: the outer end of a hanging spring's base is a place to stand", ["Springs"], "RETAINED"),
        ("R4", "R23-5-4: button 1 lifts the cage one step", ["Button1", "CageL", "CageR"], "RETAINED"),
        ("R5", "R23-5-5: the same press fires the homing missile", ["Cannon", "Missile"], "RETAINED"),
        ("R6", "R23-5-6: it flies at 89, always straight at Nib", ["Missile"], "RETAINED"),
        ("R7", "R23-5-7: springs do not stop it", ["Missile"], "RETAINED"),
        ("R8", "R23-5-8: the block under the door does", ["Missile"], "RETAINED"),
        ("R9", "R23-5-9: button 2 comes up 1.76 s later where the floor looked empty: the second step", ["Button2", "CageL", "CageR"],
         "RETAINED"),
        ("R10", "R23-5-10: button 3 comes up on the spawn: the cage is gone", ["Button3", "CageL", "CageR"], "RETAINED"),
        ("R11", "R23-5-11: the door stands free in the air on its block", ["Exit"], "RETAINED"),
        ("A1", "A23-5-1: button 2 fires a second missile", ["Missile2"], "ADDED"),
        ("A2", "A23-5-2: button 3 makes every missile a third faster, for the climb to the door", ["Pressed3", "Missile", "Missile2"], "ADDED"),
    ],
    "wrong": [
        ("rest after the first button", S5_ONE + ["dir 0", "wait 400"], ["Button1", "Missile"]),
        ("rest after the second button", S5_ONE + S5_TWO + ["dir 0", "wait 700"], ["Button2", "Missile"]),
        ("rest after the third button", S5_ONE + S5_TWO + S5_THREE + ["dir r", "to 560", "dir 0", "wait 200"], ["Pressed3", "Missile"]),
        ("walk off the floor", ["dir r", "to 604", "jump 16", "to 892", "jump 16", "to 1130", "jump 16", "wait 120"], []),
    ],
    "why": "The owner cleared the reference's room at the first try with one missile at one speed; ours has two of them for the second "
           "half, and they are faster on the way to the door.",
    "decisions": [
        "UNKNOWN: what kills in this room → the missile on contact, as in the reference's fourth stage",
        "UNKNOWN: whether the missile goes off on the floor, the ledge or the cage → no, only on Nib and on the block under the door",
        "UNKNOWN: whether the cage kills → no, it only blocks",
        "UNKNOWN: the gaps at the floor's ends → open and deadly",
        "The door is entered as every door: standing on its block and walking into it",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
