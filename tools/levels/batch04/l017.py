# Level 017 · Bouncers (D5). Phase 4.4 Batch 04 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch04_l17_measured.md (authoritative), design input: docs/BATCH_04_RESEARCH_REPORT.md §7.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint; world x = reference play px + 8,
# y 1:1. Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Bouncers",
    "reference": "reference L17",
    "goal": "Balls that follow, fall, stamp and bounce: learn their clock, then use them as steps.",
    "tags": ["timing", "crush", "patience", "carry"],
}

KILL_Y = 780.0
STILL, FOLLOW, PISTON, BOUNCE, DROP = range(5)


def right_at(x, y, h, w=8):
    """A line that a Nib walking right reaches when his centre is at x (his front edge is 12 pt ahead)."""
    return r(x + 12, y, w, h)


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


def ball(name, mode, center, radius, **kw):
    return trap(name, "ball_body", dict({"mode": mode, "center": center, "radius": float(radius)}, **kw))


def block(name, rect, **kw):
    """A terrain-look MovingBlock that comes out of / goes into the terrain behind it."""
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


def pop(name, x, base, n=1, **kw):
    """A hidden 15 pt row that pops in 2 frames and stays up."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, base - 15.0), "count": n, "tall": True, "up_time": -1.0}, **kw))


# ---- 017·1 The Follower: a bar under the ceiling holds a ball that tracks Nib; pressing button 1 takes the bar away ---
S1_F = 528.0
S1_BAR_T = 6.0                     # s the bar takes to thin out and vanish (measured)
S1_SECOND = {"fire_with": Path("../Btn2"), "fire_signal": Sn("step_started"), "fire_count": 3}
S1_SOLUTION = ["dir l", "to 216", "dir r", "to 1080", "dir l", "clear 300"]

# ---- 017·2 Wrecking Ball ------------------------------------------------------------------------------------------
S2_F, S2_R = 528.0, 596.0
S2_POP = 948.0
S2_WAIT = ["dir r", "to 384", "dir 0"]

# ---- 017·3 Pistons: seven columns, group A (x 361, 552, 744, 935) and B (455, 648, 841) half a period apart -------
S3_F, S3_T = 576.0, 3.005


def piston(i, x, phase):
    return ball("Piston%d" % i, PISTON, v(x, 300), 47, floor_y=S3_F, apex_y=169.0, period=S3_T, phase=phase)


def slide_tile(name, x, edge_x):
    """A 48 pt floor tile that slides open in 0.13 s once Nib's right edge is at edge_x (also in the air)."""
    return block(name, r(x, S3_F, 48, 144), trigger_rect=r(edge_x, 48, 8, 528),
                 steps=[{"to": v(0, 0), "size": v(4, 144), "time": 0.13, "hide": True}])


# ---- 017·4 Three Bouncers: balls that cross the room, an alcove none of them fits into, a door that joins them -----
S4_F, S4_T, S4_V = 528.0, 2.52, 107.0


def bouncer(i, x):
    return ball("Ball%d" % i, BOUNCE, v(x, 211), 47, floor_y=S4_F, apex_y=258.0, period=S4_T, phase=0.5, vx=S4_V,
                range_x=v(48, 1248))


# ---- 017·5 Stepping Balls ------------------------------------------------------------------------------------------
S5_L, S5_T = 240.0, 3.07


def stepper(name, x, phase):
    return ball(name, PISTON, v(x, 300), 47, floor_y=603.0, apex_y=195.0, period=S5_T, phase=phase)


S5_A1 = ["dir r", "to 316", "dir 0", "wait 20", "dir r", "jump 20", "dir 0", "grounded"]
S5_RIDE = ["wait 80"] + ["dir r", "jump 27", "dir 0", "wait 65"] * 4
S3_SOLUTION = ["wait 38", "dir r", "to 400", "jump 30", "to 640", "dir 0", "wait 18", "dir r", "to 814", "jump 30", "clear 200"]
S4_DASH = ["wait 56", "dir r", "to 560", "jump 30", "to 755", "jump 30", "to 940", "jump 30"]

STAGES = [
    {
        "spawn": v(1080, S1_F), "kill_y": KILL_Y, "props": ref_props(S1_F),
        "solids": walls() + [r(48, 0, 1200, 96), ground(48, 1200, S1_F)],
        "nodes": [
            block("Bar", r(97, 311, 1102, 98), behind_terrain=False, fire_with=Path("../Btn1"),
                  steps=[{"to": v(0, 0), "size": v(1102, 4), "time": S1_BAR_T, "hide": True}]),
            ball("Follower", FOLLOW, v(218, 188), 47, floor_y=S1_F, range_x=v(48, 1248), follow_speed=230.0, bob_height=72.0,
                 bob_period=2.0, still_time=0.35, fire_with=Path("../Btn1"), chain_delay=S1_BAR_T),
            block("Btn1", r(205, S1_F - 12, 24, 12), solid=False, crush=False, nub=True, nub_base=v(0, 1),
                  trigger_rect=r(205, S1_F - 30, 24, 30), steps=[{"to": v(0, 12), "time": 0.08, "hide": True}]),
            block("Btn2", r(1162, S1_F - 12, 24, 12), solid=False, crush=False, nub=True, nub_base=v(0, 1), start_hidden=True,
                  fire_with=Path("../Btn1"), hold_triggers=[r(1068, S1_F - 30, 24, 30)], hold_require="floor",
                  hold_in_turn=True, steps=[{"to": v(0, 0), "time": 0.02}, {"to": v(-94, 0), "speed": 100.0},
                                            {"hold": 0, "to": v(-94, 12), "time": 0.08, "hide": True}]),
            trap("Exit", "moving_exit", {"anchors": [v(-40, S1_F), v(408, S1_F)], "triggers": [], "hop_linear": True,
                                         "hop_time": 448.0 / 270.0, "hop_open": [True], **S1_SECOND}),
            ball("Second", FOLLOW, v(1100, 200), 47, floor_y=S1_F, range_x=v(48, 1248), follow_speed=230.0, follow_lag=0.5,
                 bob_height=48.0, still_time=0.35, start_hidden=True, enter_from=v(1100, -50), rise_speed=300.0,
                 behind_terrain=True, **S1_SECOND),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Two buttons, one door, and a ball that stays over your head: once its bar is gone, never stand still.",
            "mechanic": "ball_body", "tags": ["chase", "crush", "switch", "backtrack", "keep_moving", "exit"],
            "par": 16.0, "deaths": (3, 8),
            "naive_dies": True, "solution": S1_SOLUTION,
        },
        "name": "The Follower",
        "map": [
            ("R1", "R17-1-1: a ball tracks Nib's x on a bar under the ceiling; once the bar is gone it drops on a Nib who "
                   "stands still", ["Follower"], "RETAINED"),
            ("R2", "R17-1-2: button 1 thins the bar out over 6 s; button 2 comes out of the right wall and slides 94 pt left",
             ["Btn1", "Bar", "Btn2"], "RETAINED"),
            ("R3", "R17-1-3: button 2 sends the door in from the left wall at 270 pt/s", ["Exit"], "RETAINED"),
            ("A1", "A17-1-1: button 2 also brings a second ball down from above; it follows Nib 0.5 s late", ["Second"],
             "ADDED"),
        ],
        "wrong": [
            ("wait in the left corner", ["dir l", "wait 700"], ["Btn1", "Bar", "Follower"]),
            ("rest on button 2", ["dir l", "to 216", "dir r", "to 1080", "dir 0", "wait 400"], ["Btn2", "Second"]),
            ("stop on the way to the door", ["dir l", "to 216", "dir r", "to 1080", "dir l", "to 700", "dir 0", "wait 200"],
             ["Btn2", "Follower"]),
        ],
        "why": "The reference has one follower; the second one, half a second late, waits where Nib has just been.",
        "decisions": [
            "UNKNOWN: whether a falling ball can be dodged sideways → yes, it falls straight down",
            "UNKNOWN: button 2 before the bar is gone → it works as soon as it stands in its place",
        ],
    },
    {
        "spawn": v(121, S2_F), "kill_y": KILL_Y, "props": ref_props(S2_F),
        "solids": walls() + [ground(48, 1200, S2_F)],
        "nodes": [
            ball("Giant", DROP, v(650, -10 - S2_R), S2_R, floor_y=S2_F, apex_y=286.0, period=2.14, gravity=575.0,
                 trigger_rect=right_at(376, 0, 528)),
            pop("Pop", S2_POP, S2_F, trigger_rect=r(S2_POP - 40, 400, 8, 128), armed_by=Path("../Giant")),
            ("exit", "Exit", {"position": v(1176, S2_F)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Wake the giant, wait out its first landing, then run under it while it is up.",
            "mechanic": "ball_body", "tags": ["crush", "timing", "bait", "spikes", "patience"],
            "par": 10.0, "deaths": (3, 8),
            "naive_dies": True, "solution": S2_WAIT + ["wait 84", "dir r", "to 912", "jump 30", "clear 200"],
        },
        "name": "Wrecking Ball",
        "views": {"frames": [125, 298]},
        "map": [
            ("R1", "R17-2-1: a giant ball falls from above the room when Nib is a quarter of the way across, lands 1.37 s "
                   "later and bounces there for ever, every 2.14 s", ["Giant"], "RETAINED"),
            ("A1", "A17-2-1: a spike pops out of the floor just past the ball, 40 pt ahead of Nib", ["Pop"], "ADDED"),
        ],
        "wrong": [
            ("walk straight to the door", ["dir r", "wait 300"], ["Giant"]),
            ("run right after the fall, do not jump", S2_WAIT + ["wait 84", "dir r", "wait 200"], ["Giant", "Pop"]),
            ("start too late", S2_WAIT + ["wait 130", "dir r", "wait 120"], ["Giant"]),
        ],
        "why": "The reference run under the ball ends on an empty floor; ours ends with one spike to jump.",
        "decisions": [
            "The spike stands at x 948, not 900: at 900 the jump over it meets the falling side of the ball (probe)",
            "The ball falls with 575 pt/s² from just above the room, so it lands 1.37 s after the trigger as measured",
            "UNKNOWN: whether the ball ever stops → it bounces for ever; its side pushes, only its underside kills",
        ],
    },
    {
        "spawn": v(167, S3_F), "kill_y": KILL_Y, "props": ref_props(S3_F),
        "solids": walls() + [r(48, 0, 1200, 48), ground(48, 383, S3_F), ground(479, 387, S3_F), ground(914, 334, S3_F)],
        "nodes": [
            *[piston(i + 1, x, 0.0865) for i, x in enumerate((361, 552, 744, 935))],
            *[piston(i + 5, x, 0.5865) for i, x in enumerate((455, 648, 841))],
            slide_tile("TileB1", 431, 401),
            slide_tile("Pit", 866, 842),
            ("exit", "Exit", {"position": v(1128, S3_F)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Seven stamps on one clock: read it, cross in two runs, and mind the floor.",
            "mechanic": "ball_body", "tags": ["crush", "timing", "patience", "drop", "hidden"],
            "par": 12.0, "deaths": (4, 10),
            "naive_dies": True, "solution": S3_SOLUTION,
        },
        "name": "Pistons",
        "map": [
            ("R1", "R17-3-1: seven balls fall and bounce on a 3.005 s clock, in two groups half a period apart; each one is "
                   "low enough to hit Nib for about 0.15 s", ["Piston%d" % i for i in range(1, 8)], "RETAINED"),
            ("R2", "R17-3-2: a floor tile slides open right after the last column when Nib is 24 pt before it", ["Pit"],
             "RETAINED"),
            ("A1", "A17-3-1: a second tile does the same under column 2, inside the row", ["TileB1"], "ADDED"),
        ],
        "wrong": [
            ("walk straight through", ["dir r", "wait 200"], []),
            ("walk onto the first tile", ["wait 38", "dir r", "wait 140"], ["TileB1"]),
            ("walk onto the last tile", S3_SOLUTION[:8] + ["wait 120"], ["TileB1", "Pit"]),
            ("run through without the stop", ["wait 15", "dir r", "to 400", "jump 30", "to 814", "jump 30", "wait 120"], []),
        ],
        "why": "The reference crossing has one pit, after the balls; ours adds one between them, so a jump has to fit the clock.",
        "decisions": [
            "The clock starts when Nib gets control, so it is the same in every life (reference: from the stage start)",
            "UNKNOWN: whether the pit closes again → it stays open",
        ],
    },
    {
        "spawn": v(72, S4_F), "kill_y": KILL_Y, "props": ref_props(S4_F),
        "solids": walls() + [r(48, 0, 48, 480), ground(48, 1200, S4_F)],
        "nodes": [
            *[bouncer(i + 1, x) for i, x in enumerate((168, 619, 1099))],
            pop("PopBack", 204, S4_F, trigger_rect=right_at(382, 0, 528)),
            pop("PopAhead", 588, S4_F, trigger_rect=right_at(382, 0, 528)),
            trap("Exit", "moving_exit", {"anchors": [v(984, S4_F)], "triggers": [], "door_enter_airborne": True}),
            ball("DoorBall", BOUNCE, v(984, S4_F - 24), 24, floor_y=S4_F, apex_y=254.0, period=S4_T, phase=0.0, vx=S4_V,
                 range_x=v(48, 1248), start_on_fire=True, solid=False, exit_path=Path("../Exit"),
                 trigger_rect=right_at(662, 0, 528)),
            pop("PopA", 788, S4_F, fire_with=Path("../DoorBall")),
            pop("PopDoor", 972, S4_F, fire_with=Path("../DoorBall")),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Leave the alcove between two bounces, clear three spikes, and be there when the door comes down.",
            "mechanic": "ball_body", "tags": ["crush", "timing", "exit", "spikes", "hidden", "multi_trap"],
            "par": 18.0, "deaths": (5, 12),
            "naive_dies": True, "solution": S4_DASH + ["to 1185", "dir 0", "clear 300"],
        },
        "name": "Three Bouncers",
        "map": [
            ("R1", "R17-4-1: three balls bounce across the room at 107 pt/s and off its walls, through each other; only the "
                   "alcove at the spawn is too low for them", ["Ball1", "Ball2", "Ball3"], "RETAINED"),
            ("R2", "R17-4-2: two spikes pop as Nib gets a quarter of the way: one behind him, one ahead", ["PopBack",
                                                                                                         "PopAhead"],
             "RETAINED"),
            ("R3", "R17-4-3: half way the door jumps up and bounces round the room like the balls; it can be caught at any "
                   "landing", ["DoorBall", "Exit"], "RETAINED"),
            ("R4", "R17-4-4: a spike stood under the door", ["PopDoor"], "RETAINED"),
            ("A1", "A17-4-1: the door's launch also pops a third spike on the way", ["PopA"], "ADDED"),
        ],
        "wrong": [
            ("run from the start", ["dir r", "wait 300"], ["PopAhead"]),
            ("jump the first spike and run on", S4_DASH[:4] + ["wait 120"], ["DoorBall", "PopA"]),
            ("run on to where the door stood", S4_DASH[:6] + ["wait 120"], ["DoorBall", "PopDoor"]),
            ("leave the alcove under a ball", ["wait 18", "dir r", "to 560", "jump 30", "wait 60"], []),
        ],
        "why": "The reference dash has two spikes to jump; ours has three, in the same dash, between the same balls.",
        "decisions": [
            "The balls start at the top at x 168, 619 and 1099 in every life and pass through each other (video re-check, "
            "batch04_unknown_triage.md rows 21, 22; this replaces the first notes)",
            "UNKNOWN: catching the door at a later landing → allowed",
        ],
    },
    {
        "spawn": v(167, S5_L), "kill_y": KILL_Y, "props": dict(ref_props(S5_L), open_sides=True),
        "solids": [r(0, S5_L, 336, 480), r(336, 622, 624, 98), r(1008, S5_L, 288, 480)],
        "nodes": [
            spikes_up("Floor", 336, 622, 26),
            stepper("A1", 421, 0.5), stepper("B1", 541, 0.0), stepper("A2", 661, 0.5), stepper("B2", 781, 0.0),
            stepper("A3", 901, 0.5),
            block("Lip", r(960, S5_L, 48, 480), behind_terrain=False, trigger_rect=r(960, S5_L - 32, 48, 32), zone_require="landed",
                  steps=[{"to": v(0, 600), "time": 0.35, "hide": True, "transient": True}]),
            ("exit", "Exit", {"position": v(1080, S5_L)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "The balls that crushed you are the only bridge: ride each one up and hop at the top.",
            "mechanic": "ball_body", "tags": ["carry", "timing", "precision_jump", "spikes", "drop", "finale"],
            "par": 20.0, "deaths": (5, 12),
            "naive_dies": True, "solution": S5_A1 + S5_RIDE + ["dir r", "jump 30", "clear 160"],
        },
        "name": "Stepping Balls",
        "views": {"frames": [300, 582]},
        "map": [
            ("R1", "R17-5-1: five balls bounce over the gap on a 3.07 s clock, neighbours in opposite phase; their tops and "
                   "sides are solid and carry Nib", ["A1", "B1", "A2", "B2", "A3"], "RETAINED"),
            ("R2", "The gap has a floor of spikes; the open sides of the room kill", ["Floor", "@stage.open_sides"], "RETAINED"),
            ("A1", "A17-5-1: the front 48 pt of the far ledge fall away as soon as Nib lands on them", ["Lip"], "ADDED"),
        ],
        "wrong": [
            ("walk off the ledge", ["dir r", "wait 200"], []),
            ("jump off the ledge at once", ["dir r", "to 316", "jump 30", "wait 100"], []),
            ("a short last hop", S5_A1 + S5_RIDE + ["dir r", "jump 18", "dir 0", "wait 90"], ["Lip"]),
            ("stay on the first ball and walk off", S5_A1 + ["wait 80", "dir r", "wait 100"], []),
        ],
        "why": "In the reference the last hop may land anywhere on the far ledge; ours must be a full one.",
        "decisions": [
            "A jump press counts all the way up on a rising ball (Player.hold_footing): the engine's floor snap loses a ball "
            "that rises faster than it, and the press would be lost",
            "Owner's Manual QA (2026-12-19): the lip moved before Nib touched it (it fired on a Nib in the air passing "
            "x 925). It now fires only on a landing on its own top, so a full hop that lands past it never sees it move",
            "UNKNOWN: the screen edges → they kill, as in 016·5; a ball that rises into Nib lifts him, it does not kill",
        ],
    },
]
