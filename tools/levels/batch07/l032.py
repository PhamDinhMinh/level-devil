# Level 032 · Solid Ground (D6). Batch 07 — design approved and G14 approved for now by the owner 2026-12-23, not in production.
# Research: docs/research/batch07_l32_measured.md (authoritative). The level's idea: the ground is never what it was a moment ago. Pieces
# of one tile open, hop, sink, rise or wear away, set off by Nib's place, once a life; what looks like help is as often a lie.
# Rooms are ours: mirrored, with other distances. Speeds, times and trigger distances are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Solid Ground",
    "reference": "reference L32",
    "goal": "Flat floors, short ways, a door at the end of each. Nothing here can go wrong but the floor.",
    "tags": ["bait", "memory", "relocate", "reading"],
    "world": 2,
}

KILL_Y = 760.0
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


# ---- 032·1 Three Doors -------------------------------------------------------------------------------------------------------------
G = 480.0
S1_BAND = (260, 220)

S1_LEFT = f("to 468|jump 2|to 372|dir 0|grounded")
S1_BACK = f("wait 20|to 366|jump 2|grounded|to 832|jump 2|to 922|dir 0|grounded")
S1_SOLUTION = S1_LEFT + S1_BACK + f("wait 110|to 924|jump 2|grounded|to 756|jump 2|grounded|to 648|dir 0|clear 200")

STAGE1 = {
    "spawn": v(936, G), "kill_y": KILL_Y, "props": props(G),
    "solids": [r(0, 0, 1296, 240), r(0, 240, 96, 480), r(1200, 240, 96, 480), r(96, G, 192, D), r(336, G, 48, D), r(432, G, 240, D), r(720, G, 144, D), r(1008, G, 192, D)],
    "nodes": [
        tile("Shaft1", 384, -48, trigger_rect=left_of(537, *S1_BAND)),
        tile("Shaft2", 288, -48, trigger_rect=left_of(395, *S1_BAND)),
        tile("Shaft3", 864, -48, trigger_rect=right_of(800, *S1_BAND), armed_by=Path("../Shaft2")),
        tile("Shaft4", 960, -48, trigger_rect=right_of(896, *S1_BAND), armed_by=Path("../Shaft2")),
        tile("Shaft5", 672, -48, trigger_rect=left_of(775, *S1_BAND), armed_by=Path("../Shaft4")),
        block("Strip", r(912, G, 48, D), steps=[{"to": v(0, D), "speed": V, "hide": True}], **follow("Shaft4", 2.7)),
        false_door("DoorLeft", 264, G),
        false_door("DoorRight", 1032, G, rise_with=Path("../Shaft2"), rise_delay=1.49, rise_time=OPEN),
        trap("Exit", "moving_exit", dict({"anchors": [v(648, G + 48), v(648, G)], "triggers": [], "hop_linear": True, "hop_time": OPEN}, **follow("Shaft4", 2.0))),
    ],
    "def": d(mechanic="fake_exit", solution=S1_SOLUTION, par=12.0, deaths=(6, 20),
             goal="One low room, one door, a few steps. Then there are two doors.",
             tags=["fake_exit", "backtrack", "bait", "memory"]),
    "name": "Three Doors",
    "map": [
        ("R1", "R32-1-1, -2: on the way to the door a shaft opens in front of him, then a second one right at the door's foot", ["Shaft1", "Shaft2"], "RETAINED"),
        ("R2", "R32-1-4: that door kills", ["DoorLeft"], "RETAINED"),
        ("R3", "R32-1-3, -7: a second door comes up behind him, at the other end; it kills too", ["DoorRight"], "RETAINED"),
        ("R4", "R32-1-5, -6: on the way to it two more shafts open, in the same places seen from there", ["Shaft3", "Shaft4"], "RETAINED"),
        ("R5", "R32-1-8, -9: two seconds later a third door comes up in the middle of the room; it is the real one", ["Exit"], "RETAINED"),
        ("R6", "R32-1-10, -11, -12: the shafts kill at the bottom; the ones behind him wait for the second door; every life starts from nothing", ["Shaft3", "Shaft4"], "RETAINED"),
        ("A1", "A32-1-1: the piece of floor between the two far shafts, where he sees the third door come, goes down shortly after it", ["Strip"], "ADDED"),
        ("A2", "A32-1-2: one more shaft at the foot of the real door; the reference leaves the last walk to him", ["Shaft5"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 200"], ["Shaft1"]),
        ("into the first door", f("to 468|jump 2|grounded|to 344|jump 2|dir l|wait 100"), ["DoorLeft"]),
        ("into the second door", S1_LEFT + S1_BACK + f("wait 5|to 934|jump 2|dir r|wait 100"), ["DoorRight"]),
        ("stay and look at the third door", S1_LEFT + S1_BACK + ["wait 300"], ["Strip"]),
        ("run to the third door", S1_LEFT + S1_BACK + f("wait 110|to 924|jump 2|grounded|dir l|wait 100"), ["Shaft5"]),
    ],
    "why": "In the reference the two shafts of a side lie 96 apart and everything is over once the third door is there; ours leave him one tile to land on, take that tile away, and open once more at the door.",
    "decisions": [
        "UNKNOWN: what arms the shafts on the far side → the second shaft, with which the second door comes (owner, 2026-12-23)",
        "The last shaft waits for his place, not for the door: he meets it also when he goes back before the door is there",
    ],
}

# ---- 032·2 The Ferry --------------------------------------------------------------------------------------------------------------------
S2_BAND = (240, 240)
FERRY_V = 124.0      # reference 120; it is gone 48 pt before the ledge: the last way is a jump

S2_PITS = f("to 1062|jump 2|to 940|dir 0|grounded")
S2_ON = f("to 895|to 906|dir 0")
S2_RIDE = f("wait 178|jump 2|dir l|wait 14|dir 0|grounded|wait 114")
S2_SOLUTION = S2_PITS + S2_ON + S2_RIDE + f("dir l|jump 2|to 372|dir 0|grounded|wait 4|jump 2|dir l|clear 200")

STAGE2 = {
    "spawn": v(1128, G), "kill_y": KILL_Y, "props": props(G, open_sides=True),
    "solids": [r(0, 0, 1296, 192), r(0, G, 288, D), r(1056, G, 240, D)],
    "nodes": [
        tile("Pit1", 1008, 48, trigger_rect=left_of(1065, *S2_BAND)),
        block("Hop", r(960, G, 48, D), carry_x=False, trigger_rect=left_of(1006, *S2_BAND), steps=[{"to": v(48, 0), "speed": V}]),
        tile("Pit2", 816, -48, trigger_rect=left_of(896, *S2_BAND)),
        block("Slab", r(384, G, 432, D), steps=[{"to": v(0, D), "speed": V, "hide": True}], **follow("Pit2", 1.5)),
        block("Ferry", r(864, G, 96, D), steps=[{"to": v(-2 * FERRY_V, 0), "speed": FERRY_V},
                                               {"to": v(-3.93 * FERRY_V, 0), "size": v(1, D), "time": 1.93, "hide": True}], **follow("Pit2", 2.0)),
        trap("Bullet", "shells", dict({"origins": [v(-40, 460)], "speed": 450.0, "size": v(34, 48), "look": 1, "dir": v(1, 0), "blast": v(116, 110)}, **follow("Pit2", 1.5))),
        trap("Ledge", "collapsing_floor", {"segment_rect": r(336, G, 48, D), "trigger_rect": r(336, G - 36, 48, 36), "zone_require": "grounded", "shake_time": 0.6}),
        tile("Pit3", 288, 48, trigger_rect=left_of(347, *S2_BAND)),
        ("exit", "Exit", {"position": v(264, G)}),
    ],
    "def": d(mechanic="moving_block", solution=S2_SOLUTION, par=14.0, deaths=(10, 30),
             goal="A floor from one side to the other. He is told that it holds.",
             tags=["keep_moving", "bait", "timing", "momentum"]),
    "name": "The Ferry",
    "map": [
        ("R1", "R32-2-1, -2: a pit opens towards him, and while he jumps over it, it hops one tile on, to where he comes down", ["Pit1", "Hop"], "RETAINED"),
        ("R2", "R32-2-3: a second pit opens away from him", ["Pit2"], "RETAINED"),
        ("R3", "R32-2-4: a second and a half later the whole middle of the floor goes down in one piece, wherever he is", ["Slab"], "RETAINED"),
        ("R4", "R32-2-5: the piece between the pits is all that is left, and it sets off with him", ["Ferry"], "RETAINED"),
        ("R5", "R32-2-6: half-way it begins to wear away from both sides", ["Ferry"], "RETAINED"),
        ("R6", "R32-2-7: at the door the last pit opens towards him", ["Pit3"], "RETAINED"),
        ("R7", "R32-2-8, -9, -10: only the fall kills; each place works once in a life; every life has the whole floor back", ["Pit1", "Pit2", "Pit3"], "RETAINED"),
        ("A1", "A32-2-1: a bullet comes over the ferry on its way: he has to jump on a piece of ground that moves on under him", ["Bullet"], "ADDED"),
        ("A2", "A32-2-2: the ledge before the last pit gives way soon after he has landed on it", ["Ledge"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 200"], ["Pit1"]),
        ("jump early", f("to 1090|jump 2|dir l|wait 120"), ["Hop"]),
        ("run on over the floor", S2_PITS + f("to 868|jump 2|dir l|wait 200"), ["Slab"]),
        ("stand still on the ferry", S2_PITS + S2_ON + ["wait 400"], ["Bullet"]),
        ("rest on the ledge", S2_PITS + S2_ON + S2_RIDE + f("dir l|jump 2|to 372|dir 0|wait 200"), ["Ledge"]),
    ],
    "why": "In the reference the ferry is a rest: whoever has found it stands still until its end, and stands still again on the ledge. Ours sends a bullet over it, and the ledge does not wait.",
    "decisions": [
        "By calculation a perfect run could get over the sinking floor of the reference; ours is one tile longer, and it cannot (owner, 2026-12-23)",
        "UNKNOWN: whether the hop also happens to a Nib on the floor → yes, at any height",
    ],
}

# ---- 032·3 Stepping Up ------------------------------------------------------------------------------------------------------------------
S3_BAND = (240, 240)

S3_A = f("to 284|jump 2|grounded|to 466|to 410|dir 0|wait 40")
S3_B = f("to 474|jump 2|grounded|to 706|to 650|dir 0|wait 60")
S3_C = f("to 714|jump 2|grounded")
S3_SOLUTION = S3_A + S3_B + S3_C + f("to 909|jump 2|to 1008|dir 0|grounded|wait 6|to 1050|jump 2|clear 200")

STAGE3 = {
    "spawn": v(160, G), "kill_y": KILL_Y, "props": props(G),
    "solids": [r(0, 0, 1296, 192), r(0, 192, 96, 528), r(1200, 192, 96, 528), r(96, G, 192, D), r(336, G, 144, D), r(528, G, 192, D), r(768, G, 144, D), r(1104, G, 96, D)],
    "nodes": [
        tile("Shaft1", 288, -48, trigger_rect=right_of(226, *S3_BAND)),
        rising("Block2", 528, G, 48, trigger_rect=right_of(465, *S3_BAND)),
        tile("Shaft2", 480, -48, **follow("Block2", 0.25)),
        block("Block3", r(768, G, 48, 48), start_hidden=True, trigger_rect=right_of(705, *S3_BAND),
              steps=[{"to": v(0, -96), "speed": V}, {"wait": 0.43, "to": v(0, -48), "speed": V}]),
        tile("Shaft3", 720, -48, **follow("Block3", 0.15)),
        tile("Shaft4", 912, -48, trigger_rect=right_of(851, *S3_BAND)),
        block("Hop", r(960, G, 48, D), carry_x=False, trigger_rect=right_of(962, *S3_BAND), steps=[{"to": v(-48, 0), "speed": V}]),
        block("Porch", r(1008, G, 96, D), steps=[{"to": v(0, D), "speed": 600.0, "hide": True}], **follow("Exit", 0.7)),
        trap("Exit", "moving_exit", {"anchors": [v(1128, G), v(1128, G - 48)], "triggers": [right_of(1042, *S3_BAND)], "hop_linear": True, "hop_time": OPEN,
                                     "door_enter_airborne": True}),
        rising("DoorBlock", 1104, G, 48, **follow("Exit")),
        trap("Teeth", "hidden_spikes", dict({"spikes_pos": v(1092, G), "count": 2, "wall_dir": -1, "up_time": -1.0, "pop_time": 0.05, "reveal_on_fire": True,
                                             "rides_on": Path("../DoorBlock")}, **follow("Exit", 0.06))),
    ],
    "def": d(mechanic="moving_block", solution=S3_SOLUTION, par=12.0, deaths=(6, 20),
             goal="Another flat floor. Where it is not flat, it is worse.",
             tags=["bait", "memory", "patience", "momentum"]),
    "name": "Stepping Up",
    "map": [
        ("R1", "R32-3-1: a plain shaft opens in front of him", ["Shaft1"], "RETAINED"),
        ("R2", "R32-3-2, -3: a block jumps up and stops him, on the very tile that opens a quarter of a second later", ["Block2", "Shaft2"], "RETAINED"),
        ("R3", "R32-3-4, -5, -6: the next block flies up twice as high, too high for him; the tile in front of it opens; then the block comes down again, half-way, and is a step", ["Block3", "Shaft3"], "RETAINED"),
        ("R4", "R32-3-8: a plain shaft again", ["Shaft4"], "RETAINED"),
        ("R5", "R32-3-9, -10: the door goes up on a block with teeth on the side he comes from; it works up there", ["Exit", "DoorBlock", "Teeth"], "RETAINED"),
        ("R6", "R32-3-7, -11, -12: the blocks carry him and do not hurt; the shafts and the teeth kill; everything once in a life", ["Block2", "Block3"], "RETAINED"),
        ("A1", "A32-3-1: the plain shaft hops one tile on under his jump", ["Hop"], "ADDED"),
        ("A2", "A32-3-2: the floor in front of the teeth goes down a moment after the door has gone up", ["Porch"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 200"], ["Shaft1"]),
        ("stop at the block", f("to 284|jump 2|grounded|dir r|wait 120"), ["Block2", "Shaft2"]),
        ("stop at the high block", S3_A + f("to 474|jump 2|grounded|dir r|wait 120"), ["Block3", "Shaft3"]),
        ("jump the plain shaft early", S3_A + S3_B + S3_C + f("to 880|jump 2|dir r|wait 120"), ["Hop"]),
        ("walk to the door", S3_SOLUTION[:-3] + ["dir r", "wait 100"], ["Teeth"]),
        ("look at the door", S3_SOLUTION[:-3] + f("to 1044|dir 0|wait 150"), ["Porch"]),
    ],
    "why": "In the reference the fourth shaft is a rest for him who knows the first one, and before the raised door he may stand as long as he likes. Ours moves under his jump, and the floor before the door leaves him 0.7 s.",
    "decisions": [
        "UNKNOWN: whether a run at full speed gets through under the high block → no: our tile opens 0.15 s after it, not 0.25 (then a held run just got under it)",
        "Whether he is in the air or not makes no difference to any line, as measured",
    ],
}

# ---- 032·4 Too Strong -------------------------------------------------------------------------------------------------------------------
S4_BAND = (400, 80)
S4_RULE = {"phys_jump_velocity": -1780.0, "phys_gravity": 2360.0, "show_cue": False}

S4_1 = f("to 1108|dir 0|wait 110")
S4_2 = f("to 878|jump 2|grounded")
S4_3 = f("to 534|jump 2|grounded")
S4_4 = f("to 344|dir 0|wait 60|to 216|dir 0|wait 130")
S4_SOLUTION = S4_1 + S4_2 + S4_3 + S4_4 + f("to 180|dir 0|wait 115|to 60|clear 200")

STAGE4 = {
    "spawn": v(1224, G), "kill_y": KILL_Y, "props": props(G, open_sides=True, kill_top_y=0.0),
    "solids": [r(1056, G, 240, D), r(864, G, 144, D), r(528, G, 288, D), r(240, G, 192, D), r(144, G, 48, D), r(0, G, 96, D)],
    "nodes": [
        trap("Rule", "control_rule", S4_RULE),
        block("Shaft1", r(1056, G, 48, D), start_hidden=True, trigger_rect=left_of(1113, *S4_BAND), steps=[{"wait": 1.47, "to": v(-48, 0), "speed": V}]),
        block("RoofA", r(816, 288, 96, 48), behind_terrain=False, crush=True, trigger_rect=r(804, 336, 120, 8), zone_require="airborne",
              steps=[{"wait": 0.35, "to": v(0, 144), "speed": 600.0}]),
        block("RoofB", r(576, 288, 96, 48), behind_terrain=False, solid=False),
        trap("Crate", "push_block", {"block_rect": r(576, G - 48, 48, 48), "push_dir": -1, "gravity": 1970.0, "fall_slide": 100.0}),
        trap("RoofC", "hidden_platform", {"platform_rect": r(432, 192, 144, 48), "reveal": 3}),
        block("Pillar", r(384, G, 48, 144), start_hidden=True, trigger_rect=left_of(348, *S4_BAND),
              steps=[{"to": v(0, -144), "speed": 600.0}, {"wait": 0.25, "to": v(-144, -144), "speed": 146.0}]),
        trap("Lift", "hidden_platform", {"platform_rect": r(192, 576, 48, 48), "trigger_rect": r(196, 552, 40, 24), "zone_require": "grounded", "trigger_delay": 1.46,
                                         "action": 2, "move_offset": v(0, -96), "move_time": 0.32, "linear": True}),
        block("Shaft5", r(96, G, 48, D), carry_x=False, trigger_rect=left_of(186, *S4_BAND),
              steps=[{"to": v(-48, 0), "speed": V}, {"wait": 1.31, "to": v(0, 0), "speed": V}]),
        ("exit", "Exit", {"position": v(60, G)}),
    ],
    "def": d(mechanic="control_rule", solution=S4_SOLUTION, par=14.0, deaths=(10, 30),
             goal="Four holes in the ground, and he has never jumped so well.",
             tags=["controls", "bait", "hidden", "patience", "push"]),
    "name": "Too Strong",
    "map": [
        ("R1", "R32-4-1, -2: his jump throws him out of the picture, and out there he dies; he can only jump where something is over his head", ["Rule", "@stage.kill_top_y"], "RETAINED"),
        ("R2", "R32-4-3: the first shaft closes by itself, if he comes near and waits", ["Shaft1"], "RETAINED"),
        ("R3", "the hanging block over the second shaft is solid: under it his jump is an ordinary one", ["RoofA"], "RETAINED"),
        ("R4", "R32-4-4: the next one looks the same and is only a picture", ["RoofB"], "RETAINED"),
        ("R5", "R32-4-5: the crate is not to be jumped on; he pushes it into the third shaft", ["Crate"], "RETAINED"),
        ("R6", "R32-4-6: over the third shaft there is something, but nobody sees it before his head is there", ["RoofC"], "RETAINED"),
        ("R7", "R32-4-7: a pillar shoots up behind him and pushes him on", ["Pillar"], "RETAINED"),
        ("R8", "R32-4-8: the fourth shaft has a floor deep down; it waits a moment and lifts him out", ["Lift"], "RETAINED"),
        ("R9", "R32-4-9: the edges of the picture kill", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A32-4-1: the solid block does not stay up: his head has loosened it, and it comes down a moment later", ["RoofA"], "ADDED"),
        ("A2", "A32-4-2: one more shaft between him and the door, with nothing overhead: the first lesson again, when the door is in reach", ["Shaft5"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 200"], []),
        ("jump the first shaft", f("to 1068|jump 2|dir l|wait 100"), []),
        ("trust the second block", S4_1 + S4_2 + f("to 650|jump 2|wait 100"), []),
        ("stay under the first block", S4_1 + f("to 890|dir 0|wait 10|jump 2|wait 120"), ["RoofA"]),
        ("jump the last shaft", S4_1 + S4_2 + S4_3 + S4_4 + f("to 160|jump 2|wait 100"), ["Shaft5"]),
        ("run to the door", S4_1 + S4_2 + S4_3 + S4_4 + ["dir l", "wait 100"], ["Shaft5"]),
    ],
    "why": "In the reference the way is open once he has let himself be lifted; ours asks for the patience of the first shaft a second time, and the one solid thing overhead comes down on him who stays under it.",
    "decisions": [
        "UNKNOWN: whether the hidden ceiling and the deep floor are there from the start → yes, they are only not drawn",
        "The jump is the reference's: 1780 pt/s up, 2360 pt/s² down",
    ],
}

# ---- 032·5 Worn Down --------------------------------------------------------------------------------------------------------------------
S5_G = 528.0
PILLARS = [(8, 384), (7, 480), (6, 576), (5, 672), (4, 768), (3, 864), (2, 960), (1, 1056)]      # P8 is the first step, P1 the last, as in the notes


def top(n):
    return 144.0 + 48.0 * (n - 1)


def pillar(n, x, more=(), **kw):
    h = 720 - top(n)
    src = {"trigger_rect": right_of(420, 240, 240)} if n == 8 else follow("P8")
    return block("P%d" % n, r(x - 48, top(n), 96, h), behind_terrain=False,
                 steps=[{"to": v(0, 0), "size": v(1, h), "time": 2.5, "hide": True}],
                 switch_with=Path("../Button"), switch_signal=Sn("step_started"), switch_signal_count=2, hold_in_turn=True,
                 switch_steps=[{"to": v(0, 0), "size": v(48, h), "time": 1.5}] + list(more), **dict(src, **kw))


def tired(n, x):
    """A step that begins to sink once he stands on it."""
    return pillar(n, x, [{"hold": 0, "to": v(0, 480), "speed": 12.0}], hold_triggers=[r(x - 40, top(n) - 12, 80, 12)], hold_require="grounded")


S5_TEASE = f("to 318|jump 2|grounded|to 404|jump 2|to 424|to 150|dir 0|grounded")
S5_BUTTON = f("wait 66|to 112|jump 2|wait 28|grounded|wait 60|to 290|dir 0|wait 60")


def hop(c):
    """From the pillar with its middle at c to the next one."""
    return f("to %d|jump 2|to %d|dir 0|grounded|wait 6" % (c + 14, c + 86))


S5_LOW = f("to 322|jump 2|to 372|dir 0|grounded|wait 6") + hop(384) + hop(480)
S5_BAIT = f("to 590|jump 2|wait 6|to 575|dir 0|grounded|wait 50")
S5_HIGH = hop(576) + hop(672) + hop(768) + hop(864)
S5_FALL = f("to 974|jump 2|to 1018|dir 0|grounded")
S5_CLIMB = S5_TEASE + S5_BUTTON + S5_LOW + S5_BAIT + S5_HIGH
S5_SOLUTION = S5_CLIMB + S5_FALL + f("wait 76|dir r|jump 2|to 1146|dir 0|clear 200")

STAGE5 = {
    "spawn": v(121, S5_G), "kill_y": KILL_Y, "props": props(S5_G, kill_top_y=0.0),
    "solids": [r(0, 0, 96, 720), r(96, S5_G, 240, 192), r(1104, 144, 192, 576), r(1200, 0, 96, 144)],
    "nodes": [
        block("Button", r(84, 440, 12, 32), solid=False, nub=True, nub_base=v(-1, 0), hold_in_turn=True, hold_triggers=[r(96, 424, 40, 44)],
              steps=[{"wait": 2.24, "to": v(12, 0), "time": 0.07}, {"hold": 0, "to": v(6, 0), "time": 0.05}], **follow("P8")),
        pillar(8, 384), pillar(7, 480), pillar(6, 576),
        pillar(5, 672, [{"hold": 0, "to": v(0, -48), "speed": V}, {"wait": 0.19, "to": v(0, 0), "speed": V}], hold_triggers=[r(588, 300, 60, 100)], hold_require="jump"),
        tired(4, 768), tired(3, 864), tired(2, 960),
        pillar(1, 1056, [{"hold": 0, "to": v(0, 600), "speed": 600.0, "hide": True}], hold_triggers=[right_of(1014, 0, 260)], hold_require="airborne"),
        block("Lift", r(1104, S5_G, 48, 48), start_hidden=True, steps=[{"to": v(-120, 0), "speed": 450.0}, {"wait": 0.233, "to": v(-120, -556), "speed": V}],
              **follow("P1", 0.5, "step_started", 3)),
        ("exit", "Exit", {"position": v(1152, 144)}),
    ],
    "def": d(mechanic="moving_block", solution=S5_SOLUTION, naive_dies=False, par=22.0,   # a held run stops at the first step
             deaths=(8, 25),
             goal="A staircase. Solid, wide, eight steps. He only has to be quick.",
             tags=["pressure", "vertical", "switch", "backtrack", "bait"]),
    "name": "Worn Down",
    "map": [
        ("R1", "R32-5-1, -2: past the first step the whole staircase comes apart into eight pillars that wear away, faster than he can climb", ["P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8"], "RETAINED"),
        ("R2", "R32-5-3, -4, -5: a button comes out of the wall behind him; pressed with a jump it brings back half of every pillar, also when all are gone", ["Button"], "RETAINED"),
        ("R3", "R32-5-6: one pillar jumps up one step in his face when he jumps at it, once", ["P5"], "RETAINED"),
        ("R4", "R32-5-7: the last pillar drops away under his jump", ["P1"], "RETAINED"),
        ("R5", "R32-5-8, -9: down there a block slides out of the wall for him who has kept to the pillar's side, and goes up with him", ["Lift"], "RETAINED"),
        ("A1", "A32-5-1: the steps after the one that jumped begin to sink once he stands on them; a step that has sunk a little is too low for the next", ["P4", "P3", "P2"], "ADDED"),
        ("A2", "A32-5-2: the lift does not stop at the door: he has to jump off on the way", ["Lift"], "ADDED"),
    ],
    "wrong": [
        ("run up the stairs", f("to 318|jump 2|grounded|to 398|jump 2|grounded|to 494|jump 2|grounded|to 590|jump 2|grounded|to 686|jump 2|grounded|to 782|jump 2|grounded|to 878|jump 2|dir r|wait 200"), ["P8"]),
        ("jump at the fifth step", S5_TEASE + S5_BUTTON + S5_LOW + f("to 590|jump 2|dir r|wait 100"), ["P5"]),
        ("rest on a high step", S5_CLIMB[:-14] + f("wait 60|to 878|jump 2|dir r|wait 100"), ["P4", "P3"]),
        ("hold on for the last step", S5_CLIMB + f("to 974|jump 2|dir r|wait 120"), ["P1"]),
        ("ride to the top", S5_CLIMB + S5_FALL + ["wait 200"], ["Lift"]),
    ],
    "why": "In the reference there is no clock any more after the button: one jump, one rest, on every pillar, and the lift stops at the door. Ours sinks under him from half-way on, and the lift goes on.",
    "decisions": [
        "UNKNOWN: whether the pillar that jumps up looks at his place or at his jump off the one before → his jump (owner, 2026-12-23)",
        "UNKNOWN: what happens to him who stands on a pillar that wears away → he stands on what is left of it, then he falls",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
