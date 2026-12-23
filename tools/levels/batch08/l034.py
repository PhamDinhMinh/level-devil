# Level 034 · Bed of Thorns (D6). Batch 08 — built without a stop at the design gate (owner, 2026-12-23), not in production.
# Research: docs/research/batch08_l34_measured.md (authoritative). The level's idea: thorns everywhere, and they are not what they look like:
# here they carry him and the bare ground kills, there they come up behind him, floor by floor.
# Rooms are ours: mirrored, with other distances. Speeds, times and trigger distances are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Bed of Thorns",
    "reference": "reference L34",
    "goal": "Mind the thorns. Or do not.",
    "tags": ["bait", "reading", "vertical", "pressure"],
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


def forbidden(name, *actions, **kw):
    """Pressing one of these buttons (move_left, move_right, jump) kills him at once; being moved does not."""
    return trap(name, "first_input", dict({"kills": True, "actions": Raw("PackedStringArray(%s)" % ", ".join('"%s"' % a for a in actions))}, **kw))


# STAGES
# ---- 034·1 Soft Landing ----------------------------------------------------------------------------------------------------------------
S1_G = 480.0


def S1_soft(name, x, w, y=S1_G, **kw):
    """Thorns that look like all the others and carry him."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, y - 15), "count": w // 24, "tall": True, "visual_hazard": True, "up_time": -1.0,
                                             "up_at_start": True, "harmless": True}, **kw))


S1_ROW1 = f("to 1190|dir 0|grounded|wait 10")
S1_ROW2 = S1_ROW1 + f("to 1118|jump 2|to 1059|dir 0|grounded|wait 10")
S1_ROW3 = S1_ROW2 + f("to 1031|jump 2|to 963|dir 0|grounded|wait 10")
S1_ROW4 = S1_ROW3 + f("to 937|jump 2|dir l|grounded|to 806|dir 0|wait 12")
S1_HOP = S1_ROW4 + f("jump 2|grounded|wait 8")
S1_M = S1_HOP + f("jump 2|to 712|dir 0|grounded|wait 10")
S1_ROW5 = S1_M + f("to 656|dir 0|grounded|wait 8")
S1_STEP1 = S1_ROW5 + f("to 604|jump 2|to 512|dir 0|grounded|wait 10")
S1_STEP3 = S1_STEP1 + f("jump 2|to 462|dir 0|grounded|wait 10|jump 2|to 412|dir 0|grounded|wait 10")
S1_FLOOR = S1_STEP3 + f("to 366|dir 0|grounded|wait 10")
S1_LAST = S1_FLOOR + f("to 274|jump 2|to 184|dir 0|grounded|wait 12")
S1_SOLUTION = S1_LAST + f("to 154|jump 2|dir l|clear 200")

STAGE1 = {
    "spawn": v(1224, S1_G - 48), "kill_y": KILL_Y, "props": props(S1_G),
    "solids": [r(0, S1_G, 1296, D), r(1200, 432, 48, 48), r(480, 444, 48, 36), r(432, 408, 48, 72), r(384, 372, 48, 108), r(0, 456, 72, 24)],
    "nodes": [
        trap("Ground", "cursed_ground", {"strips": [r(1248, S1_G, 48, 8), r(1056, S1_G, 48, 8), r(960, S1_G, 48, 8), r(864, S1_G, 48, 8),
                                                    r(672, S1_G, 96, 8), r(528, S1_G, 48, 8)]}),
        S1_soft("Row1", 1104, 96),
        S1_soft("Row2", 1008, 48),
        S1_soft("Row3", 912, 48),
        S1_soft("Row4", 768, 96),
        block("Hopper", r(720, 432, 48, 48), behind_terrain=False, trigger_rect=r(768, 380, 40, 98), zone_require="airborne", steps=[{"to": v(-48, 0), "speed": V}]),
        S1_soft("HopperTeeth", 720, 48, 432, rides_on=Path("../Hopper")),
        trap("Turn", "cursed_ground", {"strips": [r(576, S1_G, 96, 8)], "late": True, "trigger_rect": r(576, 440, 96, 40), "zone_require": "grounded", "trigger_delay": 0.8, "warn": 0.25}),
        S1_soft("Row5", 576, 96, retract_with=Path("../Turn"), retract_signal=Sn("turning"), retract_time=0.25),
        S1_soft("Step1", 480, 48, 444),
        S1_soft("Step2", 432, 48, 408),
        S1_soft("Step3", 384, 48, 372),
        spikes_up("Row6", 192, S1_G, 2),
        trap("Row7", "hidden_spikes", {"spikes_pos": v(72, S1_G - 15), "count": 2, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.08,
                                       "trigger_rect": left_of(204, 330, 150)}),
        ("exit", "Exit", {"position": v(48, 456)}),
    ],
    "def": d(mechanic="cursed_ground", solution=S1_SOLUTION, par=13.0, deaths=(8, 25),
             goal="Thorns, and plenty of floor between them. He has always kept to the floor.",
             tags=["bait", "reading", "memory", "relocate"]),
    "name": "Soft Landing",
    "map": [
        ("R1", "R34-1-1, -2: up to the stairs the bare floor kills him who touches it, the piece behind the start as well; nothing shows it", ["Ground"], "RETAINED"),
        ("R2", "R34-1-3: the thorns there carry him; they look exactly like all the others", ["Row1", "Row2", "Row3", "Row4"], "RETAINED"),
        ("R3", "R34-1-5: the block hops one tile on the moment he jumps next to it, once a life; the tile it leaves is bare floor", ["Hopper", "HopperTeeth"], "RETAINED"),
        ("R4", "R34-1-4: the thorns on the block and on the three steps are harmless too", ["HopperTeeth", "Step1", "Step2", "Step3"], "RETAINED"),
        ("R5", "R34-1-6, -7: past the stairs everything is as usual again: the floor is safe, the next row kills", ["Row6"], "RETAINED"),
        ("R6", "R34-1-8, -9: the door on its block is real; every life starts from nothing", ["@terrain"], "RETAINED"),
        ("A1", "A34-1-1: the row behind the block carries him for 0.8 s only; then its thorns go in, he sees it for a quarter of a second, and it is bare floor", ["Row5", "Turn"], "ADDED"),
        ("A2", "A34-1-2: one more row comes up on the safe floor when he comes near the door; it kills, like the one before it", ["Row7"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 200"], []),
        ("the other way", ["dir r", "wait 100"], []),
        ("jump for the place where the block stood", S1_ROW4 + f("jump 2|to 752|dir 0|wait 60"), ["Hopper"]),
        ("rest behind the block", S1_ROW5 + f("to 620|dir 0|wait 120"), ["Turn"]),
        ("from the stairs into the thorns", S1_STEP3 + f("to 366|jump 2|to 236|dir 0|wait 60"), []),
        ("one row further, into the thorns", S1_LAST + f("jump 2|to 104|dir 0|wait 60"), ["Row7"]),
    ],
    "why": "In the reference he may rest on every row, and past the stairs one jump decides everything. Ours hurries him once in the middle, "
           "and asks twice whether he has noticed that the rule has ended.",
    "decisions": [
        "UNKNOWN: what makes the far side normal → the place alone; nothing changes when he passes the stairs",
        "UNKNOWN: the limit and the kind of the block's trigger → being in the air less than 60 pt from the block (reference between 30 and 60); walking and standing do nothing, flying in from further away counts",
        "UNKNOWN: whether the deadly floor is the floor or a strip on it → a strip of 5 pt, and it ends 3 pt short of the thorns: a foot over the edge by a hair is forgiven",
        "As in the reference, whoever jumps from close enough and holds on reaches the block's new place with the first jump; whoever aims at the block falls short",
        "The steps are three quarters of a tile high and the door's block half a tile: with a full tile the take-offs behind the block and at the door were under 6 frames wide",
        "Whoever goes back onto the block from the row behind it finds the row gone: only the floor is left, and it kills",
    ],
}

# ---- 034·2 ----
# A tower of zigzag shelves, 96 from floor to floor, open on both sides. y of the floors: 576, 480, 384, 288, 192; the steps lie between them.
S2_SWITCH = 852.0
S2_A, S2_AW = 408.0, 72.0        # hole A in the second shelf
S2_AR = S2_A + S2_AW
S2_B = 696.0                     # hole B in the top shelf, 96 wide; the block comes to rest under its near half
S2_RISE, S2_FAST = 1.6, 1.4      # s a floor (the reference 1.75 all the way); the last two are quicker
S2_AT = [0.12 + S2_RISE * n for n in range(7)] + [0.12 + S2_RISE * 6 + S2_FAST, 0.12 + S2_RISE * 6 + S2_FAST * 2]


def s2_thorns(name, x0, x1, y, n, **kw):
    """The thorns of one surface: all at once, by the switch's clock, and they stay. n = its place in the order from the bottom."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x0, y - 12), "count": int((x1 - x0) / 24), "up_time": -1.0, "pop_time": 0.07,
                                             "reveal_on_fire": True, "overhang": 12.0}, **dict(follow("Switch", round(S2_AT[n], 3)), **kw)))


S2_UP1 = f("to 388|jump 20|to 340|dir 0|grounded|dir r|jump 20|grounded")
S2_UP2 = f("to 908|jump 20|to 956|dir 0|grounded|dir l|jump 20|grounded")
S2_WAIT = f("to 518|dir 0|wait 118")
S2_BLOCK = f("to 740|dir 0|wait 56|jump 20|grounded")
S2_SOLUTION = S2_UP1 + S2_UP2 + S2_WAIT + S2_UP1 + S2_BLOCK + f("dir l|jump 20|grounded|clear 400")

STAGE2 = {
    "spawn": v(952, 576), "kill_y": KILL_Y, "props": props(576, open_sides=True),
    "solids": [r(360, 576, 624, 144), r(312, 528, 48, 192),
               r(408, 480, 528, 48), r(936, 432, 48, 96),
               r(S2_AR, 384, 888 - S2_AR, 48), r(360, 384, S2_A - 360, 48), r(312, 336, 48, 96),
               r(408, 288, 528, 48), r(936, 240, 48, 96),
               r(312, 192, S2_B - 312, 48), r(S2_B + 96, 192, 96, 48)],
    "nodes": [
        block("Switch", r(S2_SWITCH - 12, 468, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=r(S2_SWITCH - 12, 432, 24, 48),
              steps=[{"to": v(0, 6), "time": 0.05}]),
        s2_thorns("Thorns0", 360, 984, 576, 0),
        s2_thorns("Step0", 312, 360, 528, 1),
        s2_thorns("Thorns1", 408, 936, 480, 2),
        s2_thorns("Step1", 936, 984, 432, 3),
        s2_thorns("Thorns2", S2_AR, 888, 384, 4),
        s2_thorns("Thorns2b", 360, S2_A, 384, 4),
        s2_thorns("Thorns2a", S2_A, S2_AR, 384, 4, rides_on=Path("../HoleA")),
        s2_thorns("Step2", 312, 360, 336, 5),
        s2_thorns("Thorns3", 408, 936, 288, 6),
        s2_thorns("Step3", 936, 984, 240, 7),
        s2_thorns("BlockThorns", 936, 984, 240, 7, rides_on=Path("../Block")),
        s2_thorns("Thorns4", 312, S2_B, 192, 8),
        s2_thorns("Thorns4b", S2_B + 96, 888, 192, 8),
        block("HoleA", r(S2_A, 384, S2_AW, 48), carry_x=False, crush=True, trigger_rect=left_of(S2_AR + 63, 336, 48),
              steps=[{"to": v(S2_AW, 0), "speed": V}, {"wait": 1.0 - S2_AW / V, "to": v(0, 0), "speed": V},
                     {"wait": 0.04, "to": v(S2_AW, 0), "speed": V}, {"wait": 0.5 - S2_AW / V, "to": v(0, 0), "speed": V}]),
        block("HoleB", r(S2_B, 192, 96, 48), carry_x=False, trigger_rect=right_of(S2_B + 31, 240, 48),
              steps=[{"to": v(96, 0), "speed": V, "hide": True}]),
        block("Block", r(936, 240, 48, 48), steps=[{"to": v(S2_B - 936, 0), "speed": V}], **follow("HoleB", 0.5)),
        ("exit", "Exit", {"position": v(336, 192)}),
    ],
    "def": d(mechanic="hidden_spikes", solution=S2_SOLUTION, naive_dies=False, par=19.5, deaths=(6, 18),
             goal="Four floors up to the door. The ground floor is the nicest. For now.",
             tags=["vertical", "pressure", "keep_moving", "bait", "push"]),
    "name": "High Water",
    "map": [
        ("R1", "R34-2-1: a switch on the first shelf; the ceiling is too low to jump over it", ["Switch"], "RETAINED"),
        ("R2", "R34-2-2, -3, -4: it starts a flood of thorns: the whole ground floor at once, then one floor after another from the bottom, by the clock, also under his feet",
         ["Thorns0", "Step0", "Thorns1", "Step1", "Thorns2", "Thorns2a", "Thorns2b", "Step2", "Thorns3", "Step3", "BlockThorns", "Thorns4", "Thorns4b"], "RETAINED"),
        ("R3", "R34-2-5, -6: a hole in the second shelf opens towards him and closes again, one second after it began", ["HoleA"], "RETAINED"),
        ("R4", "R34-2-7: a wide hole opens in the top shelf, over his head", ["HoleB"], "RETAINED"),
        ("R5", "R34-2-8, -9, -10: half a second later a block slides out of the step; it pushes him into a dead end without hurting him, and it is the step up through the hole", ["Block"], "RETAINED"),
        ("R6", "R34-2-11: the sides of the tower are open; every life starts from nothing", ["@terrain"], "RETAINED"),
        ("A1", "A34-2-1: the flood takes 1.6 s for a floor instead of 1.75, and 1.4 s for the last two",
         ["Thorns0", "Step0", "Thorns1", "Step1", "Thorns2", "Step2", "Thorns3", "Step3", "Thorns4"], "ADDED"),
        ("A2", "A34-2-2: the hole that has just closed opens a second time, for half a second", ["HoleA"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 100"], []),
        ("walk on over the second shelf", S2_UP1 + S2_UP2 + ["dir l", "wait 200"], ["HoleA", "Step0", "Thorns1"]),
        ("walk on as soon as the hole has closed", S2_UP1 + S2_UP2 + f("to 518|dir 0|wait 74|dir l|wait 200"), ["HoleA", "Thorns1"]),
        ("wait too long before the hole", S2_UP1 + S2_UP2 + f("to 518|dir 0|wait 400"), ["Thorns2"]),
        ("let the block push", S2_UP1 + S2_UP2 + S2_WAIT + S2_UP1 + f("to 740|dir 0|wait 400"), ["Block", "Thorns3"]),
        ("rest on the block", S2_UP1 + S2_UP2 + S2_WAIT + S2_UP1 + S2_BLOCK + ["wait 400"], ["BlockThorns"]),
        ("stop before the door", S2_UP1 + S2_UP2 + S2_WAIT + S2_UP1 + S2_BLOCK + f("dir l|jump 20|grounded|to 440|dir 0|wait 400"), ["Thorns4"]),
    ],
    "why": "In the reference the hole is a matter of waiting once, and the flood leaves nearly three seconds at the door. Ours opens the hole again for him who trusts it, and the thorns get quicker just when he thinks he has outrun them.",
    "decisions": [
        "The tower is 48 narrower than the reference's (672 from side to side): the quicker flood and the second hole take the time that the shorter shelves give back",
        "UNKNOWN: whether the switch or his place starts the flood → the switch, 0.12 s after it is pressed; UNKNOWN: a list of times or a rising line → a list of times",
        "UNKNOWN: whether the hole can be hopped over → no: it is 72 wide instead of 48, and the ceiling is too low",
        "UNKNOWN: whether the holes open again on a second crossing → no; each runs once in a life, by the clock, after his first step over its line",
        "He who is still inside the hole when it shuts is crushed by it: otherwise he hung there wedged, out of reach of the thorns",
        "The thorns bite 12 pt past the ends of their shelves: otherwise he could stand unhurt on the outermost edge, for ever",
        "UNKNOWN: where the block goes if he is quicker than it → he cannot be: it meets him before the step at walking speed",
    ],
}

# ---- 034·3 Rolling Thorns ----------------------------------------------------------------------------------------------------------------
S3_G = 480.0          # the floor; the blocks hang from 384 to 432, so there are 48 under them: no room for a jump
S3_LOW = 576.0        # the floor of the tunnel nobody has drawn
S3_X0 = 252.0         # here every group comes up
S3_EDGE = 1248.0      # the end of the floor behind the spawn
S3_ROLL = 171.0       # pt/s, measured
S3_CYCLE = 9.6        # three groups, then the same again
S3_SHUT = left_of(372, 432, 48)


def S3_lap(up, go):
    """One lap of a group: up out of the floor, along it, over the edge, and back unseen."""
    return [{"at": up, "out": True, "time": 0.07}, {"at": go, "to": v(S3_EDGE + 6, S3_G - 6), "speed": S3_ROLL, "quiet": True},
            {"to": v(S3_EDGE + 30, 780), "speed": 600.0, "angle": 90.0, "quiet": True}, {"out": False, "time": 0.02, "quiet": True},
            {"to": v(S3_X0, S3_G - 6), "time": 0.02, "angle": 0.0, "quiet": True}]


S3_SINK = [{"out": False, "time": 0.07, "quiet": True}]


def S3_group(name, x=S3_X0, **kw):
    return trap(name, "spike_runner", dict({"start": v(x, S3_G - 6), "count": 3, "behind_terrain": True, "start_hidden": True}, **kw))


def S3_clocked(name, up, go, again=None):
    """Comes by the clock of the first group; when the gaps shut it sinks where it is, and may come again by the new clock."""
    cut = S3_SINK if again is None else S3_SINK + [{"to": v(S3_X0, S3_G - 6), "time": 0.02, "angle": 0.0, "quiet": True}] + S3_lap(*again)
    return S3_group(name, cycle=S3_CYCLE, steps=S3_lap(up, go), cut_with=Path("../Shut1"), cut_steps=cut, **follow("First"))


S3_TUNNEL = f("to 805|dir l|grounded")
S3_LEDGE = S3_TUNNEL + f("wait 46|jump 2|grounded")
S3_OUT = S3_LEDGE + f("jump 2|grounded")
S3_GAP3 = S3_OUT + f("dir 0|wait 5|to 490|dir 0")
S3_CLOSE = S3_GAP3 + f("wait 46|jump 2|dir l|to 368")                              # over the second group; the gaps shut
S3_WAIT = S3_CLOSE + f("to 690|dir 0")                                             # back in the earlier gap
S3_ONE = S3_WAIT + f("wait 80|jump 2|dir l|to 640|dir 0|grounded")                 # over the one from the door
S3_TWO = S3_ONE + f("wait 26|jump 2|dir r|to 676|dir 0|grounded|wait 5")           # over the one from behind
S3_THREE = S3_TWO + f("to 690|dir 0|wait 118|jump 2|dir l|grounded")
S3_SOLUTION = S3_THREE + f("to 490|dir 0|wait 60|jump 2|dir l|clear 200")

STAGE3 = {
    "spawn": v(1200, S3_G), "kill_y": KILL_Y, "props": props(S3_G),
    "solids": [r(0, S3_G, 624, D), r(840, S3_G, S3_EDGE - 840, D), r(624, S3_LOW, 216, 720 - S3_LOW), r(672, S3_G, 96, 48),
               r(0, 384, 144, 48), r(312, 384, 96, 48), r(504, 384, 96, 48), r(720, 384, 120, 48), r(936, 384, 96, 48), r(1128, 384, 168, 48)],
    "nodes": [
        trap("Lid", "fake_floor", {"tile_rect": r(624, S3_G, 216, D), "reveal_after_first": False}),
        trap("Ledge", "hidden_platform", {"platform_rect": r(624, 528, 48, 12), "one_way": True, "reveal": 0, "carry": False}),
        trap("WayOut", "hidden_platform", {"platform_rect": r(624, S3_G, 48, 12), "one_way": True, "reveal": 0, "carry": False}),
        trap("TunnelTeeth", "hidden_spikes", {"spikes_pos": v(624, S3_LOW - 12), "count": 9, "up_time": -1.0, "sweep_speed": 300.0, "sweep_dir": -1,
                                              "trigger_rect": r(624, 540, 216, 36), "zone_require": "grounded", "trigger_delay": 0.65, "z_index": 2}),
        S3_group("First", start_hidden=False, trigger_rect=left_of(1180, 432, 48), cut_with=Path("../Shut1"), cut_steps=S3_SINK,
                 steps=S3_lap(0.0, 0.0)[1:4]),
        S3_clocked("Group2", 3.24, 3.48, again=(3.74, 3.98)),
        S3_clocked("Group3", 6.48, 6.59, again=(6.98, 7.09)),
        S3_clocked("Group4", 9.24, 9.60),
        S3_group("Ahead", cycle=S3_CYCLE, steps=S3_lap(0.0, 0.5), **follow("Shut1")),
        S3_group("Behind", 888, steps=[{"at": 2.23, "out": True, "time": 0.07}, {"at": 2.47, "to": v(S3_X0, S3_G - 6), "speed": S3_ROLL, "quiet": True}] + S3_SINK,
                 **follow("Shut1")),
        block("Shut1", r(312, 384, 96, 48), trigger_rect=S3_SHUT, steps=[{"to": v(96, 0), "speed": V}, {"wait": 2.17, "to": v(0, 0), "speed": V}]),
        block("Shut2", r(48, 384, 168, 48), steps=[{"to": v(96, 0), "speed": V}, {"wait": 2.17, "to": v(-72, 0), "speed": V}], **follow("Shut1")),
        ("exit", "Exit", {"position": v(120, S3_G)}),
    ],
    "def": d(mechanic="spike_runner", solution=S3_SOLUTION, par=20.0, deaths=(8, 20),
             goal="Thorns do not walk. These have not been told.",
             tags=["rhythm", "hidden", "timed", "pressure"]),
    "name": "Rolling Thorns",
    "map": [
        ("R1", "R34-3-1, -2, -3, -4: groups of three thorns roll towards him, the first when he sets off, the others by the clock from the same place; they can only be jumped between the hanging blocks", ["First", "Group2", "Group3", "Group4"], "RETAINED"),
        ("R2", "R34-3-5, -7: a pit nobody has drawn; he sinks into the floor and stands unhurt in a tunnel, and the groups pass over him", ["Lid"], "RETAINED"),
        ("R3", "R34-3-6: the way out at its far end, two jumps up; from above it is floor", ["Ledge", "WayOut"], "RETAINED"),
        ("R4", "R34-3-8: as he comes near the door the last two gaps shut, and the next group comes up in front of him", ["Shut1", "Shut2", "Ahead"], "RETAINED"),
        ("R5", "R34-3-9: 2.5 s later they open again, the last one as far as the door, once per life", ["Shut1", "Shut2"], "RETAINED"),
        ("R6", "R34-3-10: the floor ends behind the spawn", ["@terrain"], "RETAINED"),
        ("A1", "A34-3-1: the tunnel is no place to wait: teeth come up in it, one after the other, from the end where he fell in", ["TunnelTeeth"], "ADDED"),
        ("A2", "A34-3-2: while he waits in the earlier gap a group comes up behind him too: two jumps, one each way", ["Behind"], "ADDED"),
    ],
    "wrong": [
        ("walk on and stop in the tunnel", S3_TUNNEL + f("dir 0|wait 120"), ["TunnelTeeth"]),
        ("hold Left", ["dir l", "wait 250"], ["TunnelTeeth"]),
        ("stand under a block at the start", f("to 1170|dir 0|wait 420"), ["First"]),
        ("walk off behind the spawn", ["dir r", "wait 120"], []),
        ("on to the door while the gaps shut", S3_CLOSE + f("dir l|wait 60"), ["Ahead"]),
        ("stand still when the gaps shut", S3_CLOSE + f("dir 0|wait 200"), ["Ahead"]),
        ("jump the one from the door and rest", S3_ONE + ["wait 100"], ["Behind"]),
        ("run from the one behind", S3_ONE + f("dir l|wait 120"), ["Group2"]),
    ],
    "why": "In the reference he may stand in the tunnel as long as he likes, and while the gaps are shut one jump is enough. Ours hunts him out of the tunnel, and in the only gap that is left a group comes from the door and right after it one from behind: two jumps, one each way.",
    "decisions": [
        "UNKNOWN: whether the pit is always there or opens as he comes → always there; it is 72 wide, not 48: with 48 he could cross it with quick hops under the block",
        "UNKNOWN: how the way out lets him through from below only → two one-way floors nobody has drawn, at 528 and at 480",
        "UNKNOWN: whether a group kills while it comes up → yes, from the first moment",
        "UNKNOWN: whether the left edge itself kills → the floor simply ends behind the spawn, in the picture; the groups roll off it",
        "When the gaps shut, every group on the way sinks into the floor and the clock starts anew with one in front of the door. In the reference the clock runs on, so one who came at the right moment could walk through to the door; now it is the same each time",
        "The new clock: a group at 0.0 (rolls at 0.5), 3.74 and 6.98 s, then the same again every 9.6 s; the one from behind comes up at 2.23 s and is in the gap about 0.9 s after the first, never at the same time",
        "The ledge under the way out is safe: from there he can choose his moment. The groups are 72 wide (three of our teeth), the reference's 48",
        "Five gaps, not six: the first ones are only for those who dawdle",
    ],
}

# ---- 034·4 ----
# Four rows of two teeth (48 wide, as the reference rows) on a flat floor, right to left. The bare floor is safe here; the rows are not honest.
S4_F = 480.0
S4_Y = S4_F - 6                              # centre of a tooth
S4_BAND = (S4_F - 160, 160)                  # the lines count at any height
S4_GE = 816.0                                # right edge of tile G: here row 1 stops
S4_X1, S4_X2, S4_X3, S4_X4 = 960.0, 744.0, 552.0, 360.0      # middles of the rows
S4_L, S4_LW = 432.0, 96.0                    # tile L, where one lands behind row 3
S4_DOOR = 96.0


def S4_row(name, x, steps, **kw):
    """Two teeth; steps in pt from the row's home."""
    return trap(name, "spike_runner", dict({"start": v(x, S4_Y), "count": 2, "steps": [dict(st, to=v(x + st["to"], S4_Y)) for st in steps]}, **kw))


S4_OVER1 = f("to 1008|jump 20|grounded")
S4_OVER2 = f("to 800|jump 20|grounded")
S4_OVER3 = f("to 627|jump 20|grounded")
S4_OVER4 = f("to 408|jump 20|grounded")
S4_SOLUTION = S4_OVER1 + S4_OVER2 + S4_OVER3 + S4_OVER4 + f("dir l|clear 200")

STAGE4 = {
    "spawn": v(1200, S4_F), "kill_y": KILL_Y, "props": props(S4_F),
    "solids": [r(0, S4_F, S4_L, D)],
    "nodes": [
        tile("TileG", 768, 48, **follow("Row2", 0.5)),
        tile("TileL", S4_L, -S4_LW, w=S4_LW, trigger_rect=r(S4_L, 440, S4_LW, 40), zone_require="grounded", trigger_delay=0.5),
        block("Ground", r(S4_GE, S4_F, 1296 - S4_GE, D), steps=[{"to": v(0, D + 60), "speed": V, "hide": True}], **follow("Row2", 1.2)),
        block("Middle", r(S4_L + S4_LW, S4_F, 768 - S4_L - S4_LW, D), steps=[{"to": v(0, D + 60), "speed": V, "hide": True}], **follow("TileL", 1.2)),
        S4_row("Row1", S4_X1, [{"wait": 0.4, "to": S4_GE + 24 - S4_X1, "speed": 170.0}],
               trigger_rect=r(S4_GE, 440, 112, 40), zone_require="grounded", rides_on=Path("../Ground")),
        S4_row("Row2", S4_X2, [{"to": -24, "speed": V}, {"wait": 0.1, "to": 0, "speed": V}], trigger_rect=left_of(828, *S4_BAND), rides_on=Path("../Middle")),
        S4_row("Row3", S4_X3, [{"to": 24, "speed": V}, {"wait": 0.1, "to": 12, "speed": V}], trigger_rect=left_of(636, *S4_BAND), rides_on=Path("../Middle")),
        S4_row("Row4", S4_X4, [{"to": -36, "speed": 76.0}, {"to": 48, "speed": V}, {"wait": 0.2, "to": S4_DOOR + 24 + 24 - S4_X4, "speed": 465.0}],
               trigger_rect=left_of(443, *S4_BAND)),
        ("exit", "Exit", {"position": v(S4_DOOR, S4_F)}),
    ],
    "def": d(mechanic="spike_runner", solution=S4_SOLUTION, par=6.5, deaths=(5, 15),
             goal="Four rows of thorns, and plenty of good floor between them to stand on.",
             tags=["timing", "keep_moving", "bait", "reading"]),
    "name": "Restless Rows",
    "map": [
        ("R1", "R34-4-1: the bare floor is safe; row 1 stands still until he has jumped it", ["Row1"], "RETAINED"),
        ("R2", "R34-4-2, -7: as he comes near, row 2 hops into the place where he wants to land, and back; once a life", ["Row2"], "RETAINED"),
        ("R3", "R34-4-3, -9: half a second after that hop the tile in front of row 2 is gone, for the rest of the life", ["TileG"], "RETAINED"),
        ("R4", "R34-4-4: row 3 lunges towards him and goes back, not quite all the way: who jumps late meets it", ["Row3"], "RETAINED"),
        ("R5", "R34-4-5, -8: row 4 creeps away, so that an early jump falls short, rushes back under him, then races to the door and stays there; always the same path", ["Row4"], "RETAINED"),
        ("R6", "R34-4-6, -11: the lines are places, at any height, each once a life; every life starts from nothing", ["Row2", "Row3", "Row4"], "RETAINED"),
        ("A1", "A34-4-1: a moment after he has landed behind it, row 1 starts to walk after him as far as the edge of the hole: no resting place before row 2", ["Row1"], "ADDED"),
        ("A2", "A34-4-2: the ground where he lands behind row 3 goes too, half a second after he has touched it: no resting place before row 4", ["TileL"], "ADDED"),
        ("A3", "A34-4-3: what lies behind an open hole sinks a moment later, thorns and all: whoever turned back is not left standing without a way", ["Ground", "Middle"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", f("dir l|wait 200"), []),
        ("rest behind row 1", S4_OVER1 + f("dir 0|wait 120"), ["Row1"]),
        ("stop in front of row 2", S4_OVER1 + f("to 806|dir 0|wait 120"), ["Row2", "TileG"]),
        ("jump row 3 late", S4_OVER1 + S4_OVER2 + f("to 606|jump 20|grounded|wait 30"), ["Row3"]),
        ("rest behind row 3", S4_OVER1 + S4_OVER2 + S4_OVER3 + f("dir 0|wait 120"), ["TileL"]),
        ("jump row 4 early", S4_OVER1 + S4_OVER2 + S4_OVER3 + f("to 430|jump 20|grounded|wait 30"), ["Row4"]),
        ("rest behind row 4", S4_OVER1 + S4_OVER2 + S4_OVER3 + S4_OVER4 + f("dir 0|wait 200"), ["Row4"]),
    ],
    "why": "In the reference he may stand as long as he likes between the rows; only the tile before row 2 punishes a stop. Ours lets him rest in one place only, between row 2 and row 3: "
           "behind row 1 the thorns come after him, behind row 3 the ground goes. Whoever keeps his rhythm never notices either.",
    "decisions": [
        "UNKNOWN: whether rows 1, 2 and 3 kill → yes, all four, also while they move",
        "UNKNOWN: whether the lines work in the air → yes, at any height",
        "UNKNOWN: whether the tile's clock starts from row 2's hop → yes, 0.5 s after it",
        "UNKNOWN: rows 3 and 4 a second time → once a life, as row 2",
        "Rows of two of our teeth (48, the width of the reference rows); three (72) leave only 4 frames for a jump",
        "Row 3 lunges 24 as measured but settles 12 nearer to him than it stood: going all the way back it leaves 4 frames for the jump, so 6",
        "The tile behind row 3 counts from his landing, not from the lunge: 0.5 s after the lunge he is still in the air",
        "Row 4 comes back only as far as the edge of that hole (48 past its home, reference 156): thorns do not float over a pit",
    ],
}

# ---- 034·5 Ground Floor ---------------------------------------------------------------------------------------------------------------
S5_G = 168.0         # corridor: ceiling 72, floor 168
S5_CEIL = 72.0
S5_DEEP = 432.0      # the pit: 168 → 600
S5_LIFT = 300.0
S5_UP = 56.0          # the lift goes this far past the corridor floor: 40 are left for his 36 (reference 48), so that the tips reach his head
S5_PAUSE = 0.8       # the lift is at the top; then the first teeth go in
S5_WARN = 0.85       # tips of the second row → the row
S5_STAY = 2.3        # reference 1.5


def S5_at(n, delay=0.0):
    """Follows the floor's n-th step: 1 falls, 2 lift starts, 3 passes the corridor floor, 4 is at the top, 5 goes down."""
    return follow("Floor", delay, "step_started", n)


def S5_front(name, x, n, **kw):
    """The group in the corridor: out from the start, in when the lift starts."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, S5_G - 12), "count": n, "up_time": -1.0, "up_at_start": True, "retract_time": 0.05,
                                             "retract_with": Path("../Floor"), "retract_signal": Sn("step_started"), "retract_count": 2}, **kw))


def S5_pit(name, x, n):
    """Teeth on the falling floor (numbers of its place before the fall): out just before it is down, in when it becomes a lift."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, S5_G - 12), "count": n, "up_time": -1.0, "pop_time": 0.03,
                                             "retract_time": 0.05, "reveal_on_fire": True, "audio_cue": Sn("none"), "rides_on": Path("../Floor"),
                                             "retract_with": Path("../Floor"), "retract_signal": Sn("step_started"), "retract_count": 2}, **follow("Floor", 0.69)))


def S5_roof(name, x, n, src, gone="Floor", **kw):
    p = {"spikes_pos": v(x, S5_CEIL), "count": n, "ceiling": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.07, "retract_time": 0.05, "retract_with": Path("../" + gone)}
    if gone == "Floor":
        p.update({"retract_signal": Sn("step_started"), "retract_count": 5})
    return trap(name, "hidden_spikes", dict(p, **dict(src, **kw)))


def S5_lid(name, x, w):
    """The corridor floor beside the pit, going up with the lift: at the top there is no step to hide on."""
    return block(name, r(x, S5_G, w, 72), start_hidden=True, steps=[{"to": v(0, -S5_UP), "speed": S5_LIFT, "transient": True}, {"to": v(0, -S5_UP), "time": S5_STAY, "transient": True},
                                                                    {"to": v(0, 0), "speed": S5_LIFT, "hide": True}], **S5_at(3))


S5_DOWN = f("to 1058|jump 2|dir l|grounded|dir 0|wait 12")
S5_HOP2 = f("to 726|jump 2|to 632|dir 0|grounded|wait 10")
S5_HOP3 = f("to 612|jump 2|to 506|dir 0|grounded|wait 10")
S5_RIDE = f("to 492|jump 2|to 392|dir 0|grounded|wait 10|to 588|dir 0")
S5_TOP = f("wait 84")
S5_BACK = f("to 464|dir 0|wait 70")
S5_RIDDEN = S5_DOWN + S5_HOP2 + S5_HOP3 + S5_RIDE
S5_SOLUTION = S5_RIDDEN + S5_TOP + S5_BACK + f("to 222|jump 2|dir l|clear 200")

STAGE5 = {
    "spawn": v(1176, S5_G), "kill_y": KILL_Y, "props": props(S5_G),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, 0, 1200, S5_CEIL), r(984, S5_G, 264, 552), r(192, S5_G, 48, 552), r(48, S5_G, 96, 552), r(144, 312, 48, 408)],
    "nodes": [
        S5_front("Front", 984, 2),
        S5_front("FrontLast", 960, 1, rides_on=Path("../Floor")),      # stands on the piece that falls: 6 frames for the jump instead of 4
        S5_pit("Field", 792, 7),
        S5_pit("Group2", 648, 2),
        S5_pit("Group3", 528, 2),
        S5_pit("Group4", 408, 2),
        S5_pit("Group5", 312, 2),
        S5_pit("Group6", 240, 2),
        block("Floor", r(240, S5_G, 744, 624), trigger_rect=left_of(991, 72, 96), hold_in_turn=True, hold_triggers=[left_of(450, 440, 160)],
              steps=[{"to": v(0, S5_DEEP), "speed": 600.0}, {"hold": 0, "to": v(0, 0), "speed": S5_LIFT}, {"to": v(0, -S5_UP), "speed": S5_LIFT, "transient": True},
                     {"to": v(0, -S5_UP), "time": S5_STAY, "transient": True}, {"to": v(0, 0), "speed": S5_LIFT}]),
        S5_lid("LidLeft", 48, 192),
        S5_lid("LidRight", 984, 264),
        S5_roof("DoorTeeth", 48, 8, S5_at(4)),
        S5_roof("LeftTeeth", 240, 13, S5_at(4), "Tips"),
        S5_roof("Tips", 504, 31, S5_at(4, S5_PAUSE), spikes_pos=v(504, S5_CEIL - 7), harmless=True),
        S5_roof("RightTeeth", 504, 31, follow("Tips", S5_WARN)),
        trap("TileTeeth", "hidden_spikes", dict({"spikes_pos": v(144, 300), "count": 2, "up_time": -1.0, "pop_time": 0.03,
                                                 "reveal_on_fire": True, "audio_cue": Sn("none")}, **follow("Tile", 0.22))),
        block("Tile", r(144, S5_G, 48, 144), trigger_rect=left_of(243, 72, 96), steps=[{"to": v(0, 144), "speed": 600.0, "hide": True}]),
        ("exit", "Exit", {"position": v(84, S5_G)}),
    ],
    "def": d(mechanic="moving_block", solution=S5_SOLUTION, par=12.5, deaths=(8, 25),
             goal="Three thorns, and the door is on the same floor.",
             tags=["bait", "vertical", "pressure", "memory"]),
    "name": "Ground Floor",
    "views": {"frames": [112, 392]},
    "map": [
        ("R1", "R34-5-1: a group of three teeth in the corridor, the door in sight behind it", ["Front", "FrontLast"], "RETAINED"),
        ("R2", "R34-5-2: in the jump over it the whole floor behind falls away, faster than he does", ["Floor"], "RETAINED"),
        ("R3", "R34-5-3, -4, -5: teeth come up only when the floor is nearly down: a wide field first, so he has to hold the direction while he falls, then single groups with bare floor between them", ["Field", "Group2", "Group3", "Group4", "Group5", "Group6"], "RETAINED"),
        ("R4", "R34-5-6: in the jump over the fourth group the bottom becomes a lift, all teeth go in, and it carries him past the corridor floor until he just fits under the ceiling", ["Floor", "LidLeft", "LidRight"], "RETAINED"),
        ("R5", "R34-5-7, -8, -9: at the top the half of the ceiling on the door's side grows teeth", ["LeftTeeth", "DoorTeeth"], "RETAINED"),
        ("R6", "R34-5-10, -11: the lift goes down to the corridor floor and stays: the corridor is whole", ["Floor", "LidLeft", "LidRight"], "RETAINED"),
        ("R7", "R34-5-12: the door is real", ["Exit"], "RETAINED"),
        ("A1", "A34-5-1: the free half does not stay free: the first teeth go in, tips show over the other half, then its teeth come out; he has to cross back", ["Tips", "RightTeeth"], "ADDED"),
        ("A2", "A34-5-2: when the corridor is whole again, one tile before the door drops as he comes near", ["Tile", "TileTeeth"], "ADDED"),
    ],
    "wrong": [
        ("hold Left (into the front teeth)", ["dir l", "wait 200"], []),
        ("let go in the fall", f("to 1058|jump 2|to 940|dir 0|wait 100"), ["Field"]),
        ("walk on in the pit", f("to 1058|jump 2|dir l|wait 160"), ["Group2"]),
        ("ride up where he landed", S5_DOWN + S5_HOP2 + S5_HOP3 + f("to 492|jump 2|to 392|dir 0|wait 200"), ["LeftTeeth"]),
        ("stay in the free half", S5_RIDDEN + ["wait 250"], ["RightTeeth"]),
        ("walk to the door", S5_RIDDEN + S5_TOP + S5_BACK + ["dir l", "wait 150"], ["Tile", "TileTeeth"]),
    ],
    "why": "In the reference everything is over once he stands in the right half: he waits, the lift goes down, and the corridor is only a corridor. Ours changes halves above his head, and keeps one tile for the last steps.",
    "decisions": [
        "UNKNOWN: whether the two places (the fall, the lift) count at any height → yes; nobody gets there on foot, the teeth are before them",
        "UNKNOWN: whether they work a second time → no, once in a life; the front teeth stay in after the lift has started",
        "UNKNOWN: whether the lift's edge offers a step to hide on at the top → ours does not: the corridor floor beside the pit goes up with it, over the door too",
        "UNKNOWN: whether the last teeth groups kill → yes, all alike",
        "The second row reaches one tile over the middle: standing on the border of the two halves saves nobody",
        "The lift stays 2.3 s at the top (reference 1.5), for the change of halves; 40 pt are left there (reference 48), or the tips would not reach his head",
        "The last of the three front teeth stands on the piece that falls: whoever is over it when the floor goes is not caught by it",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
