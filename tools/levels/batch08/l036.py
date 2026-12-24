# Level 036 · Carried Away (D6). Batch 08 — built without a stop at the design gate (owner, 2026-12-23), not in production.
# Research: docs/research/batch08_l36_measured.md (authoritative). The level's idea: what carries him does not wait for him, and what stands in its way comes along.
# Rooms are ours: mirrored, with other distances. Speeds, times and trigger distances are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Carried Away",
    "reference": "reference L36",
    "goal": "Stand still and enjoy the ride.",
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
# ---- 036·1 No Stopping ------------------------------------------------------------------------------------------------------------------
S1_T = 384.0         # the top of the plank and of the door's block; the blocks stand on that line
S1_V = 80.0          # the plank (reference 81)
S1_WAY = 1056.0      # from its place to the door's block: 13.2 s
S1_FALL = {"shake": 0.5, "by": v(0, 400), "speed": 500.0, "hide": True}      # "by": from wherever it is


def S1_plank(name, x, w, **kw):
    return block(name, r(x, S1_T, w, 48), steps=[{"to": v(-S1_WAY, 0), "speed": S1_V}], **dict(follow("Go"), **kw))


def S1_block(name, x, **kw):
    return block(name, r(x, S1_T - 48, 48, 48), **kw)


S1_A = f("to 1174|jump 2|to 1085|dir 0|grounded|wait 122")
S1_B = S1_A + f("jump 2|dir l|to 960|dir 0|grounded|wait 54")
S1_C = S1_B + f("jump 2|dir l|to 818|dir 0|grounded|wait 42")
S1_D = S1_C + f("jump 2|dir l|to 760|dir 0|grounded")
S1_E = S1_D + f("to 706|dir 0|jump 2|grounded|wait 15")
S1_F = S1_E + f("jump 2|dir l|to 525|dir 0|grounded|wait 160")
S1_G = S1_F + f("jump 2|dir l|to 420|dir 0|grounded|to 360|dir 0")
S1_H = S1_G + f("jump 2|grounded|wait 55")
S1_TOP = S1_H + f("jump 2|dir l|to 310|dir 0|grounded")
S1_SOLUTION = S1_TOP + f("wait 60|dir l|clear 200")

STAGE1 = {
    "spawn": v(1224, S1_T), "kill_y": KILL_Y, "props": props(S1_T, open_sides=True),
    "solids": [r(0, S1_T, 96, 48)],
    "nodes": [
        trap("Go", "first_input", {"actions": Raw('PackedStringArray("move_left", "move_right")')}),
        S1_plank("Plank", 1152, 144, crush=True),        # whoever hangs between its front and the door's block is squeezed
        S1_plank("Tail", 1296, 48, switch_with=Path("../Shover"), switch_signal=Sn("step_started"), switch_signal_count=2, switch_steps=[S1_FALL]),
        S1_block("Block1", 1056, steps=[S1_FALL], **follow("Go", 5.4)),
        S1_block("Shover", 792, trigger_rect=left_of(707, 150, 234), steps=[{"to": v(-192, 0), "speed": 450.0}, {"to": v(-192, 0), "time": 0.02}],
                 switch_with=Path("../Block3"), switch_signal=Sn("step_started"), switch_steps=[S1_FALL]),
        S1_block("Block3", 504, steps=[S1_FALL], **follow("Go", 11.1)),
        S1_block("Block4", 288, hold_triggers=[left_of(282, 150, 234)], hold_in_turn=True,
                 steps=[{"wait": 0.98, "to": v(0, 0), "time": 0.02}, {"to": v(0, 0), "time": 0.02}, {"hold": 0, "wait": 0.2, "to": v(-144, 0), "speed": 450.0}],
                 **follow("Teeth")),
        trap("Teeth", "hidden_spikes", {"spikes_pos": v(288, S1_T - 63), "count": 2, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.07, "retract_time": 0.07,
                                        "trigger_rect": r(276, 200, 84, 136 - 40), "rides_on": Path("../Block4"),
                                        "retract_with": Path("../Block4"), "retract_signal": Sn("step_started"), "retract_count": 2}),
        ("exit", "Exit", {"position": v(48, S1_T)}),
    ],
    "def": d(mechanic="moving_block", solution=S1_SOLUTION, par=18.0, deaths=(8, 25),
             goal="No floor, one plank, and the plank goes to the door by itself. It would be a pity to get off.", tags=["platform", "push", "bait", "patience"]),
    "name": "No Stopping",
    "views": {"frames": [412, 650]},
    "map": [
        ("R1", "R36-1-1, -2: with his first step the plank sets off for the door, 80 pt/s, and waits for nobody and nothing", ["Go", "Plank"], "RETAINED"),
        ("R2", "R36-1-4: single blocks stand on the line of its top; he has to go over them and wait there until the plank has come through below", ["Block1", "Block3"], "RETAINED"),
        ("R3", "R36-1-5: once he is past x 707, the block behind him rushes 192 pt after him, 450 pt/s, and shoves him off the front end", ["Shover"], "RETAINED"),
        ("R4", "R36-1-6, -7: his first jump beside the last block brings teeth out on its top, for 1 s, once a life", ["Teeth"], "RETAINED"),
        ("A1", "A36-1-1: when the shover has run, the last tile of the plank stays behind, shakes for 0.5 s and falls", ["Tail"], "ADDED"),
        ("A2", "A36-1-2: 0.2 s after he has gone past it, the last block comes after him, 144 pt to the edge of the door's floor; before the plank has docked there is nothing there to be pushed onto", ["Block4"], "ADDED"),
    ],
    "wrong": [
        ("stand still and ride", f("to 1220|dir 0|wait 500"), ["Plank"]),
        ("over the first block without a stop", f("to 1174|jump 2|dir l|wait 300"), ["Plank"]),
        ("past the line and ride on", S1_D + f("to 700|dir 0|wait 200"), ["Shover"]),
        ("jump the shover and keep to the rear end", S1_D + f("to 706|jump 2|dir r|to 800|dir 0|wait 200"), ["Shover", "Tail"]),
        ("straight onto the last block", S1_F + f("jump 2|dir l|to 420|dir 0|grounded|to 390|jump 2|dir l|wait 200"), ["Teeth"]),
        ("wait in front of the last block until the plank is there", S1_H + f("wait 300"), ["Tail", "Teeth"]),
        ("over the last block and on, before the plank is there", S1_TOP + f("dir l|wait 200"), ["Block4"]),
        ("settle down on the second block", S1_C + f("wait 900"), ["Block3", "Shover"]),
    ],
    "why": "In the reference the plank is long enough to wait on, in front of the last block too, until it has docked; only the teeth hurry him. Ours is too short for that and loses its last tile on the way: he has to spend the "
           "last second on top of the block that bit him a moment ago, and to stay there although the door is one step away.",
    "decisions": [
        "UNKNOWN: whether the plank starts by place or by button → by the first step, left or right; jumping on the spot does not start it",
        "UNKNOWN: what the shover looks at → only his place; whoever stands on it or goes back does not stop it",
        "UNKNOWN: what brings out the teeth → a zone beside and above the last block, reached only by a jump (his head above y 296)",
        "The last block goes three tiles, not one: one tile would only take the landing place away, three push him who comes too early off the front end",
        "The last block stops 48 short of the door's floor and never stands on it: the door cannot be shut, and the block can be jumped again",
        "Blocks nobody needs any more fall (the first 5.4 s after the start, the second and the third after 11.1 s): nobody is left standing with no way to go. The last one stays, from it there is always a way to the door",
        "Who falls into the closing gap between the plank and the door's floor is squeezed; without that he hung there alive",
    ],
}

# ---- 036·2 Mind the Stairs --------------------------------------------------------------------------------------------------------------
S2_T = 432.0         # the top of the plank, the flat underside of both stairs, the sill of the door
S2_V1, S2_V2 = 84.0, 66.0      # the plank before and after it has hidden (measured)
S2_A, S2_B = 264.0, 816.0      # where the stairs begin; five columns of 48, then a shaft of 48
S2_W = 144.0
S2_X0 = 24.0         # the plank's place at the start


def S2_at(front):
    """The plank's offset with its front edge at `front`."""
    return v(front - S2_W - S2_X0, 0)


def S2_top(i):
    """The top of a stair's column i (1 = the lowest step)."""
    return S2_T - 48.0 * i


def S2_col(name, x, i, foot=0.0, **kw):
    """One column of a stair. It hangs there until the plank is out of reach for good, then it goes down with whoever is still on it."""
    return block(name, r(x + 48 * (i - 1), S2_top(i), 48, S2_T - foot - S2_top(i)), steps=[{"to": v(0, 640), "speed": 600.0, "hide": True}], **kw)


def S2_roof(x):
    """The ceiling follows the steps of a stair that begins at x."""
    return [r(x - 48, 0, 48, 288), r(x, 0, 48, 240), r(x + 48, 0, 48, 192), r(x + 96, 0, 48, 144), r(x + 144, 0, 144, 96)]


S2_LATE1 = 5.0       # after the plank has hidden: about half a second later than the last landing on it from the first stair
S2_GONE = {"to": v(-24.5, 0), "size": v(1, 192), "time": 0.08, "hide": True}

S2_CLIMB = f("dir r|jump 8|grounded|jump 8|grounded|jump 8|grounded|jump 8|grounded|jump 8")
S2_UP1 = f("dir r|wait 3|dir 0|wait 125") + S2_CLIMB + f("to 482|dir 0|grounded")
S2_DOWN1 = f("wait 130|dir r|to 531|dir 0|grounded")
S2_UP2 = f("wait 225") + S2_CLIMB + f("to 1020|dir 0|grounded")
S2_SOLUTION = S2_UP1 + S2_DOWN1 + S2_UP2 + f("wait 12|to 990|dir 0|grounded|wait 330|dir r|clear 200")

STAGE2 = {
    "spawn": v(96, S2_T), "kill_y": KILL_Y, "props": props(S2_T, open_sides=True),
    "solids": [r(0, 0, S2_A - 48, 384)] + S2_roof(S2_A) + [r(S2_A + 288, 0, S2_B - S2_A - 336, 384)] + S2_roof(S2_B) + [r(S2_B + 288, 0, 192, 336), r(1200, S2_T, 96, 48)],
    "nodes": [
        trap("Go", "first_input", {"actions": Raw('PackedStringArray("move_right")')}),
        block("Plank", r(S2_X0, S2_T, S2_W, 48), steps=[
            {"to": S2_at(S2_A + 264), "speed": S2_V1}, {"to": S2_at(S2_A + 240), "snap": True},
            {"wait": 1.3, "to": S2_at(1152), "speed": S2_V2}, {"wait": 1.3, "to": S2_at(S2_B + 288 + S2_W + 6), "speed": S2_V2},
            {"to": S2_at(1296 + S2_W + 12), "speed": S2_V2, "hide": True}], **follow("Go")),
    ] + [S2_col("StairA%d" % i, S2_A, i, **follow("Plank", S2_LATE1 + 0.05 * (i - 1), "step_started", 3)) for i in range(1, 6)]
      + [S2_col("StairB%d" % i, S2_B, i, 48.0 if i == 5 else 0.0, **follow("Plank", 0.05 * (i - 1), "step_started", 5)) for i in (1, 2, 3, 5)] + [
        block("Gap", r(S2_B + 144, S2_top(4), 48, 192), carry_x=False, trigger_rect=right_of(S2_B + 192, 100, 100),
              steps=[S2_GONE, {"wait": 1.8, "to": v(-15, 0), "size": v(18, 192), "time": 0.6}, {"to": v(0, 0), "size": v(48, 192), "time": 0.1}],
              switch_rect=r(S2_B + 146, 256, 44, 170), switch_require="any", switch_with=Path("../Plank"), switch_signal=Sn("step_started"), switch_signal_count=5,
              switch_steps=[S2_GONE]),
        block("Foot", r(S2_B + 192, 384, 48, 48), carry_x=False, steps=[{"to": v(0, -48), "speed": 600.0, "hide": True}], **follow("Gap", 0.24)),
        block("Lid", r(S2_B + 192, 288, 48, 48), start_hidden=True, trigger_rect=r(S2_B + 244, 216, 40, 60), steps=[{"to": v(48, 0), "speed": 600.0}],
              switch_with=Path("../Plank"), switch_signal=Sn("step_started"), switch_signal_count=5, switch_steps=[{"to": v(0, 0), "speed": 600.0, "hide": True}]),
        ("exit", "Exit", {"position": v(1254, S2_T)}),
    ],
    "def": d(mechanic="moving_block", solution=S2_SOLUTION, par=24.0, deaths=(6, 20),
             goal="Two stairs in the way of a plank. The plank knows a way below them.",
             tags=["bait", "patience", "backtrack", "timing"]),
    "name": "Mind the Stairs",
    "map": [
        ("R1", "R36-2-1, -2: a plank of three tiles sets off with his first step to the door, carries him, slow and constant, and waits for nobody", ["Go", "Plank"], "RETAINED"),
        ("R2", "two solid stairs hang in the way, flat below, level with the plank's top: they stop him, the plank slides on under them, he climbs over", ["StairA1", "StairA2", "StairA3", "StairA4", "StairA5", "StairB1", "StairB2", "StairB3", "StairB5"], "RETAINED"),
        ("R3", "R36-2-3, -4: in the shaft behind the first stair the plank shows its edge, jumps back under the stair and comes on again 1.3 s later, slower", ["Plank"], "RETAINED"),
        ("R4", "R36-2-5, -6: when he comes onto the last column of the second stair, the column behind him opens, then the foot of the last one: the way is back", ["Gap", "Foot"], "RETAINED"),
        ("R5", "R36-2-7, -8: the shaft beyond it shuts below him and holds him until the plank has gone, then lets him fall", ["Lid"], "RETAINED"),
        ("R6", "R36-2-10, -11, -12: only the fall kills, the door is real, every life starts from nothing", ["@terrain", "@exit"], "RETAINED"),
        ("A1", "A36-2-1: the gap does not stay open: after 1.8 s it begins to close from its far side, slowly at first, then it is shut and the plank goes without him", ["Gap"], "ADDED"),
        ("A2", "A36-2-2: on the last ride the plank stops one tile short of the door for 1.3 s; who takes that for the end steps into the hole", ["Plank"], "ADDED"),
        ("A3", "A36-2-3: a stair goes down with him who is still on it when the plank is out of reach", ["StairA1", "StairA2", "StairA3", "StairA4", "StairA5", "StairB1", "StairB2", "StairB3", "StairB5"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 200"], ["Plank"]),
        ("drop at the first sight", S2_UP1 + f("wait 25|dir r|to 531|dir 0|wait 150"), ["Plank"]),
        ("take the second shaft as the first", S2_UP1 + S2_DOWN1 + S2_UP2 + f("wait 12|dir r|to 1083|dir 0|wait 700"), ["Lid"]),
        ("think too long over the gap", S2_UP1 + S2_DOWN1 + S2_UP2 + f("wait 150|dir l|wait 6|dir 0|wait 700"), ["Gap", "StairB5"]),
        ("get off when the plank stops", S2_UP1 + S2_DOWN1 + S2_UP2 + f("wait 12|to 990|dir 0|grounded|wait 215|dir r|wait 200"), ["Plank"]),
        ("stay on the first stair", S2_UP1 + ["wait 800"], ["StairA5"]),
    ],
    "views": {"frames": [256, 737], "dev_on": 2},
    "why": "In the reference the gap behind him stays open for the rest of the life, and the last ride is a rest up to the door. Ours shuts again, and the plank stops once where he expects to get off.",
    "decisions": [
        "UNKNOWN: whether the plank starts on a place or on his first step → on the first press of Right; Left and Jump leave it where it is",
        "UNKNOWN: whether the plank's jump back looks at its place or its clock → its place, the same thing at constant speed",
        "UNKNOWN: whether the gap looks at his place only → when his middle passes the edge of the last column, standing or in the air",
        "UNKNOWN: what opens the shut shaft again → the plank, once its rear end has passed the shaft: he can never land on it from there",
        "The gap opens towards the lower steps and closes from there: he who falls close to the last column falls clear, and it never closes on him who is inside",
        "The plank's stop does not hurt him who stands still; a tile that breaks off behind him was not taken: only a very late drop lands that far back",
        "A stair does not stay for ever (the reference's do): the first goes about half a second after the plank is out of reach, the second when the plank has passed the shaft",
    ],
}

# ---- 036·3 Losing Ground ----------------------------------------------------------------------------------------------------------------
S3_T = 408.0         # the top of the plank and of the door's block
S3_X = 1056          # left edge of the front tile at rest; the tiles are 6 (front) … 1 (rear), as in the research
S3_V = 81.0          # the plank
S3_WAY = 1008.0      # until its front tile (then number 5) stands at the door's block: 12.4 s
S3_SHOT = 460.0      # a tile that shoots, seen from the room; the steps are relative to the plank
S3_WARN = 0.4        # so long a tile hangs on after its signal; nothing shows it (it trembled until the owner's hand play of 2026-12-24)
S3_P = [1020, 708, 528]   # the three places: his centre passes them


def S3_tile(n, steps, **kw):
    return block("Tile%d" % n, r(S3_X + 48 * (6 - n), S3_T, 48, 48), carrier=Path("../Way"), steps=steps, **kw)


def S3_at(c):
    return {"trigger_rect": left_of(c, 60, 400)}


def S3_fall(speed, wait=0.0):
    return {"wait": wait + S3_WARN, "leave": True, "to": v(0, 360), "speed": speed, "hide": True}


def S3_rise():
    """Up in 0.65 s, visible for another third of a second, then it shoots."""
    return [{"to": v(0, -48), "time": 0.65}, {"to": v(0, -48), "time": 0.33}]


def S3_away(x):
    """Past the front of the plank it goes down in a slant, under the door: nobody rides it into the door."""
    return {"leave": True, "to": v(x - 420, 372), "speed": S3_SHOT * 1.41, "hide": True}


S3_J1 = f("dir l|wait 6|dir 0|wait 150|jump 20|grounded")
S3_J2 = S3_J1 + f("wait 78|jump 20|grounded")
S3_FRONT = S3_J2 + f("to 710|dir 0")
S3_J3 = S3_FRONT + f("wait 208|jump 20|grounded")
S3_LAST = S3_J3 + f("wait 8|dir l|wait 2|dir 0")
S3_SOLUTION = S3_LAST + f("wait 124|dir l|jump 20|clear 200")

STAGE3 = {
    "spawn": v(1176, S3_T), "kill_y": KILL_Y, "props": props(S3_T, open_sides=True),
    "solids": [r(0, S3_T, 96, 48)],
    "nodes": [
        trap("Go", "first_input", {"actions": Raw('PackedStringArray("move_left", "move_right")')}),
        block("Way", r(S3_X, 800, 288, 48), solid=False, steps=[{"to": v(-S3_WAY, 0), "speed": S3_V}], **follow("Go")),
        S3_tile(6, S3_rise() + [{"to": v(336, -48), "speed": S3_SHOT + S3_V}, {"to": v(336, -48), "time": 0.7}, {"to": v(0, -48), "speed": S3_SHOT - S3_V}, S3_away(0)],
                **S3_at(S3_P[0])),
        S3_tile(5, [{"wait": S3_WARN, "to": v(0, 5), "time": 0.06}, {"to": v(0, 0), "time": 0.14}, S3_fall(300.0, wait=4.2 - S3_WARN - 1.6 - 0.6)], **follow("Tile1", 1.6)),
        S3_tile(4, [S3_fall(300.0)], **follow("Tile1", 2.49 - S3_WARN)),
        S3_tile(3, [S3_fall(600.0)], **S3_at(S3_P[1])),
        S3_tile(2, [S3_fall(300.0)], **follow("Tile1", 2.24 - S3_WARN)),
        S3_tile(1, S3_rise() + [{"to": v(-240, -48), "speed": S3_SHOT - S3_V}, S3_away(-240)], **S3_at(S3_P[2])),
        ("exit", "Exit", {"position": v(48, S3_T)}),
    ],
    "def": d(mechanic="moving_block", solution=S3_SOLUTION, par=16.0, deaths=(8, 25),
             goal="The plank knows the way. It just does not need all of its tiles, or its passenger.",
             tags=["momentum", "push", "bait", "reading", "pressure"]),
    "name": "Losing Ground",
    "views": {"frames": [205, 485]},
    "map": [
        ("R1", "R36-3-1, -2: the plank sets off with his first step, goes at 81 pt/s and never waits; it carries him", ["Go", "Way", "@terrain"], "RETAINED"),
        ("R2", "R36-3-3, -4: the front tile rises as he passes a first place, is seen for a second and shoots back along the plank; it pushes or carries, it does not kill", ["Tile6"], "RETAINED"),
        ("R3", "R36-3-5: at a second place the tile in the rear half drops out; two pairs with a hole between them are left", ["Tile3"], "RETAINED"),
        ("R4", "R36-3-6, -7: at a third place the rear tile rises and shoots forward a second later", ["Tile1"], "RETAINED"),
        ("R5", "R36-3-8, -9: the same place starts a clock that takes the rest one by one, at last the tile he rides on; it runs on whatever he does", ["Tile2", "Tile4", "Tile5"], "RETAINED"),
        ("R6", "R36-3-10, -11: the door is real, and only the fall kills", ["@exit", "@terrain"], "RETAINED"),
        ("A1", "A36-3-1: the front tile stops behind the plank, travels along for 0.7 s and comes back once, at the same height", ["Tile6"], "ADDED"),
        ("A2", "A36-3-2: the last tile sinks a little under him, catches itself and holds, while the tile behind it goes", ["Tile5", "Tile4"], "ADDED"),
    ],
    "wrong": [
        ("one step, then stand", f("dir l|wait 6|dir 0|wait 400"), ["Go", "Tile6"]),
        ("hold Left", f("dir l|wait 200"), ["Go", "Way"]),
        ("one jump and rest", S3_J1 + f("wait 200"), ["Tile6"]),
        ("rest on the middle tile", S3_J1 + f("wait 74|jump 20|grounded|wait 250"), ["Tile3"]),
        ("do not look behind", S3_FRONT + f("wait 400"), ["Tile1"]),
        ("step back when the last tile sinks", S3_J3 + f("wait 2|dir r|wait 8|dir 0|wait 160"), ["Tile1", "Tile5", "Tile4"]),
        ("jump off when the last tile sinks", S3_J3 + f("wait 14|dir l|jump 20|wait 90"), ["Tile1", "Tile5"]),
        ("stay on the last tile", S3_LAST + f("wait 300"), ["Tile5"]),
    ],
    "why": "In the reference the front tile flies away for good. Ours comes back, so the first jump needs a second; and the tile he must not leave gives way a little under his feet long before it falls.",
    "decisions": [
        "CHANGED (owner's hand play, 2026-12-24): the tiles trembled before they fell; the tremble opened a light line beside the very tile that was about to go and gave it away. No tile shows anything now; the times are the same",
        "The middle tile drops at once in the reference → ours 0.4 s after he has passed the place, like all the others",
        "Both flying tiles go down in a slant once they are past the plank's front, under the door: in the reference one who rides the rear tile gets as far as the door and saves himself the clock",
        "The third place lies further from the door (reference 346 pt before its block, ours 432) and the last tile holds 4.2 s instead of 3.75: tried with 372 pt and 3.75 s, a rider of the rear tile could jump off it near the plank's front, land and be in the door before the clock was up",
        "UNKNOWN: whether a first step away from the door starts the plank too → yes, either direction does; a jump on the spot does not",
        "UNKNOWN: whether he can walk from the docked tile into the door → yes, level, but the clock goes on: it falls all the same",
        "UNKNOWN: what happens to one who stands on a tile when it falls → he sinks with it and can still jump off it for a moment",
    ],
}

# ---- 036·4 Three Stops ------------------------------------------------------------------------------------------------------------------
S4_G = 336.0         # the floor of the pit, the ledge, and the lift at both ends of its way
S4_P = 384.0         # the underside of the three pillars; the lift passes 96 below it
S4_V = 80.0          # the lift (reference 74)
S4_DROP = 58.0       # a slab comes down so far (reference 48): its body stops just over a standing Nib, only the teeth reach him
S4_HOLD1 = 3.3       # the first stop is longer than the others (2.0): its slab comes twice
S4_X = [0, -132, -372, -612, -756]     # the lift under the middle of pillars 1, 2, 3 and at the ledge, from its place in the pit
# The lift is 120 long (36 + 48 + 36) and the pillars are 144: whoever stands on its very end is still under the outer teeth.


def S4_lift(name, x, w, opens=False):
    """One of the three pieces of the lift. All three run the same steps, so that they stay together to the frame; one of them opens under pillar 3."""
    at = [v(x_, 144) for x_ in S4_X]
    gone, whole = v(1 if opens else w, 48), v(w, 48)
    return block(name, r(x, S4_G, w, 48), steps=[
        {"to": at[0], "speed": S4_V}, {"to": at[1], "speed": S4_V},
        {"wait": S4_HOLD1, "to": at[2], "speed": S4_V}, {"wait": 2.0, "to": at[3], "speed": S4_V},
        dict({"wait": 0.75, "to": at[3], "size": gone, "time": OPEN}, **({"hide": True} if opens else {})),
        {"wait": 0.59, "to": at[3], "size": whole, "time": OPEN},
        {"wait": 0.34, "to": at[4], "speed": S4_V}, {"to": v(S4_X[4], 0), "speed": S4_V}], **follow("Go"))


def S4_slab(name, x, stop, *more):
    """The lowest part of a pillar: down 0.75 s after the lift has stopped, up again after 1.5 s."""
    return block(name, r(x, S4_P - 96, 144, 96), steps=[{"wait": 0.75, "to": v(0, S4_DROP), "speed": V}, {"wait": 0.57, "to": v(0, 0), "speed": V}] + list(more),
                 **follow("LiftA", 0.0, "step_started", stop))


def S4_teeth(name, x, slab, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, S4_P), "count": 2, "ceiling": True, "up_time": -1.0, "rides_on": Path("../" + slab)}, **kw))


S4_TURN = {"retract_with": Path("../Slab1"), "retract_signal": Sn("step_started"), "retract_count": 3, "retract_time": 0.1}
S4_NEW = dict(follow("Slab1", 0.1, "step_started", 3), pop_time=0.1)

S4_ONE = f("to 1100|dir 0|wait 314")
S4_TWO = S4_ONE + f("to 938|dir 0|wait 380")
S4_THREE = S4_TWO + f("to 660|dir 0|wait 530")
S4_SOLUTION = S4_THREE + f("to 264|jump 20|clear 200")

STAGE4 = {
    "spawn": v(1068, S4_G), "kill_y": KILL_Y, "props": props(S4_G, open_sides=True),
    "solids": [r(1128, 0, 168, S4_P), r(864, 0, 144, S4_P), r(624, 0, 144, S4_P), r(384, 0, 144, S4_P), r(0, 0, 24, S4_P), r(24, S4_G, 156, 48)],
    "nodes": [
        trap("Go", "first_input", {"actions": Raw('PackedStringArray("move_left", "move_right")')}),
        S4_teeth("Teeth1", 912, "Slab1", up_at_start=True, **S4_TURN),
        S4_teeth("Turn1", 864, "Slab1", **S4_NEW),
        S4_teeth("Turn2", 960, "Slab1", **S4_NEW),
        S4_teeth("Teeth2", 624, "Slab2", up_at_start=True),
        S4_teeth("Teeth3", 720, "Slab2", up_at_start=True),
        S4_slab("Slab1", 864, 3, {"wait": 0.75, "to": v(0, S4_DROP), "speed": V}, {"wait": 0.45, "to": v(0, 0), "speed": V}),
        S4_slab("Slab2", 624, 4),
        spikes_down("Row3", 384, S4_P, 6),
        S4_lift("LiftA", 1008, 36),
        S4_lift("LiftB", 1044, 48, opens=True),
        S4_lift("LiftC", 1092, 36),
        block("Sill", r(180, S4_G, 72, 48), carry_x=False, hold_triggers=[left_of(336, S4_G - 144, 288, w=160)], hold_in_turn=True,
              steps=[{"hold": 0, "to": v(-72, 0), "speed": V, "hide": True}], **follow("LiftA", 0.0, "step_started", 8)),
        ("exit", "Exit", {"position": v(72, S4_G)}),
    ],
    "def": d(mechanic="moving_block", solution=S4_SOLUTION, par=29.0, deaths=(4, 12),
             goal="A lift, three stops, a door. Stand still and enjoy the ride.",
             tags=["reading", "patience", "bait"]),
    "name": "Three Stops",
    "views": {"frames": [372, 960]},
    "map": [
        ("R1", "R36-4-1: the floor of the pit is a lift; it leaves with his first step, left or right", ["Go", "LiftA", "LiftB", "LiftC"], "RETAINED"),
        ("R2", "R36-4-2, -3, -8: from then on it is a clock: down, along under three pillars with a stop at each, up to the ledge; it waits for nobody", ["LiftA", "LiftB", "LiftC"], "RETAINED"),
        ("R3", "R36-4-4, -5: 0.75 s after the stop the lowest part of the first pillar comes down; the teeth are over the middle: stand at an end", ["Slab1", "Teeth1"], "RETAINED"),
        ("R4", "R36-4-4, -5: under the second pillar the teeth are over both ends: stand in the middle", ["Slab2", "Teeth2", "Teeth3"], "RETAINED"),
        ("R5", "R36-4-6, -7: the third pillar is full of teeth and never moves; the middle of the lift opens instead", ["Row3", "LiftB"], "RETAINED"),
        ("R6", "R36-4-9: the door is real", ["Exit"], "RETAINED"),
        ("A1", "A36-4-1: the first pillar comes down twice; in between its teeth change places, and he has to change his", ["Slab1", "Turn1", "Turn2"], "ADDED"),
        ("A2", "A36-4-2: the piece of the ledge that the lift would join slips away as he comes near: the last walk needs a jump", ["Sill"], "ADDED"),
    ],
    "wrong": [
        ("one small step, then stand still", f("to 1072|dir 0|wait 400"), ["Slab1"]),
        ("stay at the right end", S4_ONE + ["wait 120"], ["Slab1", "Turn2"]),
        ("stay at the left end", f("to 1036|dir 0|wait 430"), ["Slab1", "Turn1"]),
        ("to the end again at the second stop", S4_ONE + f("to 938|dir 0|wait 220|dir r|wait 10|dir 0|wait 200"), ["Slab2"]),
        ("stay in the middle at the third stop", S4_TWO + ["wait 400"], ["LiftB"]),
        ("walk to the door", S4_THREE + f("dir l|wait 200"), ["Sill"]),
        ("hold Left", ["dir l", "wait 300"], ["LiftA"]),
    ],
    "why": "In the reference each stop asks one question, and whoever has found the right place may stand still until the lift goes on; the last walk is free. "
           "Ours asks twice at the first stop, early, where a death costs six seconds, and once more at the ledge, where a look is enough.",
    "decisions": [
        "UNKNOWN: what exactly starts the lift → the first Left or Right; a jump on the spot does not",
        "UNKNOWN: whether the body of the slab kills → no, only the teeth; whoever jumps under a bare part is pressed down on the lift again",
        "UNKNOWN: the teeth of the third pillar → deadly like all the others, for him who jumps, or who rides up with more than half of himself over the right end of the lift",
        "UNKNOWN: what happens to a Nib who leaves the lift or falls through it → nothing is below, the fall kills",
        "The lift runs at 80 (reference 74) and stops 3.3 s under the first pillar (reference 2.0) for the second blow; the ride takes 20.7 s (reference 21.6)",
        "The new teeth are out 0.5 s before the slab falls again; between the two blows he has a second to change his place",
        "After the second blow he already stands right for the second pillar: the change he now expects does not come",
        "The lift is 120 long, not 144: on its very end he is still under the outer teeth, and there is no perch between them and the fall",
        "At the ledge the lift stops 12 short of the third pillar: he who has backed to its right end is not carried up into the teeth beside it",
        "The sill slips away already while the lift rises if he rides on its left half; it cannot be reached from the rising lift before that",
    ],
}

# ---- 036·5 Shrinking Welcome ------------------------------------------------------------------------------------------------------------
S5_L, S5_R = 240.0, 1056.0             # the walls of the room, 17 tiles apart (reference 19)
S5_F = 600.0                           # the teeth stand on it, over the whole floor
S5_HID = 15.0                          # so deep under it the pillars wait: below the specks of its mint top, which they would cover
S5_Y1, S5_Y2, S5_Y3 = 504.0, 384.0, 264.0      # the top of the plank: at the start, after switch 1, at the door
S5_OFF = 3.0                           # drawing in, the plank also goes this much away from the wall: the gap there is wider than he is
S5_V = 120.0                           # the plank, about half his speed
S5_UP2, S5_UP3 = S5_Y2 - S5_Y1, S5_Y3 - S5_Y1
S5_P3, S5_P2, S5_P1 = 480.0, 648.0, 816.0      # the pillars, 48 wide; 3 is the first one on the way back
S5_TIPS = 7.0                          # so far below its place the middle pillar shows 5 pt of its teeth, which do not reach him yet
S5_SW1, S5_SW2 = r(S5_L, S5_Y1 - 42, 12, 42), r(S5_R - 12, S5_Y2 - 42, 12, 42)


def S5_up(top):
    """The way of a pillar from its place under the floor to a height."""
    return v(0, top - S5_F - S5_HID)


def S5_pillar(name, x, **kw):
    return block(name, r(x, S5_F + S5_HID, 48, 240), solid_inset=6.0, **kw)


def S5_teeth(name, x, pillar):
    return trap(name, "hidden_spikes", {"spikes_pos": v(x, S5_F + S5_HID - 12), "count": 2, "up_time": -1.0, "up_at_start": True, "rides_on": Path("../" + pillar)})


S5_RIDE1 = f("to 905|dir 0|wait 45|to 800|dir 0|wait 45|to 728|jump 2|grounded|to 560|dir 0|wait 55|to 440|dir 0|wait 8")
S5_PRESS1 = f("to 256|to 425|dir 0")
S5_OVER3 = f("wait 122|to 454|jump 2|grounded")
S5_OVER2 = f("to 600|dir 0|wait 54|to 630|jump 2|grounded")
S5_OVER1 = f("to 735|dir 0|wait 42|to 791|jump 2|grounded|to 900|dir 0|wait 26")
S5_PRESS2 = f("to 1037|to 960|dir 0")
S5_RIDE3 = f("wait 155|to 880|dir 0|wait 20|to 780|dir 0|wait 20|to 690|dir 0")
S5_LAST = f("wait 218|to 596|dir 0|wait 24|to 490|dir 0|wait 22|to 408|dir 0|wait 24|to 325|dir 0|wait 24|to 270|dir 0|wait 20|dir l|clear 200")
S5_UP = S5_RIDE1 + S5_PRESS1
S5_ACROSS = S5_UP + S5_OVER3 + S5_OVER2 + S5_OVER1
S5_SOLUTION = S5_ACROSS + S5_PRESS2 + S5_RIDE3 + S5_LAST

STAGE5 = {
    "spawn": v(936, S5_Y1), "kill_y": KILL_Y, "props": props(S5_Y1),
    "solids": [r(0, 0, 1296, 96), r(0, 96, S5_L, 96), r(0, 192, 168, 72), r(0, S5_Y3, S5_L, 480), r(S5_R, 96, 240, 624), r(S5_L, S5_F, S5_R - S5_L, 120)],
    "nodes": [
        ("spikes", "Floor", {"position": v(S5_L, S5_F - 12), "count": 34, "visual_hazard": True}),      # 12 high like those of the pillars
        S5_pillar("Pillar3", S5_P3, steps=[{"to": S5_up(S5_Y2), "speed": 600.0}], **follow("Switch1", 0.25)),
        S5_pillar("Pillar2", S5_P2, hold_triggers=[S5_SW1, right_of(S5_P3 + 63, 300, 100, 160)], hold_in_turn=True, steps=[
            {"to": S5_up(S5_Y1), "speed": 540.0},
            {"hold": 0, "wait": 0.25, "to": S5_up(S5_Y2), "speed": 450.0},
            {"wait": 3.25, "to": S5_up(S5_Y2), "time": 0.02},
            {"hold": 1, "to": S5_up(S5_Y2 + 60), "speed": 600.0},
            {"wait": 0.4, "to": S5_up(S5_Y2 + S5_TIPS), "speed": 600.0},
            {"wait": 0.2, "to": S5_up(S5_Y2), "time": 0.03}],
            switch_rect=r(S5_P2 + 12, S5_Y2 - 24, 24, 24), switch_steps=[
                {"to": S5_up(S5_Y2 + S5_TIPS), "speed": 1000.0}, {"wait": 0.07, "to": S5_up(S5_Y2), "time": 0.02}], **follow("Plank", 0.5)),
        S5_pillar("Pillar1", S5_P1, steps=[{"to": S5_up(S5_Y2), "speed": 600.0}], **follow("Switch1", 0.25)),
        S5_teeth("Teeth3", S5_P3, "Pillar3"), S5_teeth("Teeth2", S5_P2, "Pillar2"), S5_teeth("Teeth1", S5_P1, "Pillar1"),
        block("Plank", r(816, S5_Y1, 240, 48), carry_x=False, trigger_rect=left_of(932, 300, 204, 160), hold_triggers=[S5_SW1, S5_SW2], steps=[
            {"to": v(-576, 0), "speed": S5_V},
            {"hold": 0, "wait": 0.25, "to": v(-576 + S5_OFF, 0), "size": v(192, 48), "time": 0.5},
            {"to": v(-576 + S5_OFF, S5_UP2), "speed": 224.0},
            {"wait": 0.6, "to": v(24, S5_UP2), "speed": S5_V},
            {"hold": 1, "wait": 0.25, "to": v(24 - S5_OFF, S5_UP2), "size": v(144, 48), "time": 0.5},
            {"to": v(24 - S5_OFF, S5_UP3), "speed": 64.0},
            {"to": v(-288, S5_UP3), "speed": S5_V},
            {"wait": 0.5, "to": v(-288, S5_UP3), "size": v(96, 48), "time": 0.5},
            {"wait": 0.5, "to": v(-240, S5_UP3), "speed": S5_V},
            {"wait": 0.6, "to": v(-396, S5_UP3), "speed": S5_V},
            {"to": v(-516, S5_UP3), "size": v(48, 48), "time": 1.0},
            {"to": v(-672, S5_UP3), "speed": S5_V}]),
        block("Switch1", r(S5_L, S5_Y1 - 36, 12, 24), solid=False, nub=True, nub_base=v(-1, 0), trigger_rect=S5_SW1, steps=[{"to": v(-6, 0), "time": 0.05}]),
        block("Switch2", r(S5_R, S5_Y2 - 36, 12, 24), solid=False, nub=True, nub_base=v(1, 0), hold_in_turn=True, hold_triggers=[S5_SW2],
              steps=[{"to": v(-12, 0), "time": 0.07}, {"hold": 0, "to": v(-6, 0), "time": 0.05}], **follow("Plank", 3.8, "step_started", 4)),
        ("exit", "Exit", {"position": v(198, S5_Y3)}),
    ],
    "def": d(mechanic="moving_block", solution=S5_SOLUTION, par=32.0, deaths=(10, 30),
             goal="A wide plank, going his way. It is wider than anyone needs, and it will see to that.",
             tags=["momentum", "keep_moving", "switch", "vertical", "bait"]),
    "name": "Shrinking Welcome",
    "map": [
        ("R1", "R36-5-1, -2: the plank sets off with his first step towards the door, half as fast as he walks, and does not carry him: he has to walk to stay on it; only up it takes him along", ["Plank"], "RETAINED"),
        ("R2", "R36-5-3: a toothed pillar comes up in its way; the plank runs through it, he has to jump the teeth", ["Pillar2", "Teeth2"], "RETAINED"),
        ("R3", "R36-5-4, -5, -6: at the wall it waits for a switch, which sends up all three pillars, makes the plank a tile shorter from both ends and lifts it; then it goes back through three rows of teeth",
         ["Switch1", "Plank", "Pillar1", "Pillar2", "Pillar3", "Teeth1", "Teeth2", "Teeth3"], "RETAINED"),
        ("R4", "R36-5-7, -8, -9: a second switch comes out of the other wall only when the plank is on its way; it takes another tile and lifts the plank slowly to the height of the door", ["Switch2", "Plank"], "RETAINED"),
        ("R5", "R36-5-10, -11, -12: on the last run it stops in the middle, loses a tile, goes on, loses another one while it runs, and stops at the foot of the door as a single tile", ["Plank"], "RETAINED"),
        ("R6", "R36-5-13: the door is real; the teeth of the floor and of the pillars kill from every side", ["@exit"], "RETAINED"),
        ("A1", "A36-5-1: on the way back the middle pillar draws in before him, as if the way were free, and comes up again: soon, or at once under him who walks over it", ["Pillar2", "Teeth2"], "ADDED"),
        ("A2", "A36-5-2: after the stop in the middle the plank first goes a tile back, stops once more, and only then goes on to the door", ["Plank"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 200"], ["Plank", "Pillar2"]),
        ("take one step and enjoy the ride", f("to 925|dir 0|wait 200"), ["Plank"]),
        ("lean on the first switch", S5_RIDE1 + f("dir l|wait 200"), ["Switch1"]),
        ("walk back through the teeth", S5_UP + f("wait 122|dir r|wait 100"), ["Switch1", "Pillar3"]),
        ("the way is free: walk on", S5_UP + S5_OVER3 + f("to 600|dir 0|wait 48|dir r|wait 100"), ["Switch1", "Pillar2"]),
        ("walk on by habit after the stop", S5_ACROSS + S5_PRESS2 + S5_RIDE3 + f("wait 140|to 596|dir 0|wait 100"), ["Switch2"]),
        ("stand still on the last run", S5_ACROSS + S5_PRESS2 + S5_RIDE3 + f("wait 500"), ["Switch2"]),
    ],
    "views": {"frames": [550, 1230], "captions": ["1 · Player view at rest (frame 0): plank here, switch over there, the door high up",
        "2 · 9.2 s (frame 550): on the way back the middle pillar has drawn in before him; it comes up again",
        "3 · 20.5 s (frame 1230): the last run; two tiles are left, and the plank has just gone one back"]},
    "why": "The reference is the same all the way: walk along, jump every row of teeth, walk along. Ours takes one row away in front of him and puts it back under him who believes it, and just before the door the plank goes the wrong way for a moment.",
    "decisions": [
        "The room is 17 tiles wide instead of 19 and the last lift 120 high instead of 192: about 3.5 s less empty travel, which pays for the step back (1.4 s)",
        "The first pillar comes up 0.5 s after the start instead of 1.0 s: the way to it is shorter here, and it stands 0.3 s before the plank gets there; he cannot be over it so early",
        "UNKNOWN: whether pillars, second switch and shrinking go by time or by the plank's place → by the plank's clock",
        "UNKNOWN: whether the plank waits at the second switch without limit → yes, like at the first",
        "UNKNOWN: whether the plank can crush him → no, never; it only takes itself away",
        "Drawing in at a wall the plank leaves a gap of 27, just wider than he is: who goes on leaning on the switch falls, as in the reference; he has 0.6 s to step away",
        "The middle pillar draws in 1.9 s after the plank has left the wall, or when he has passed the pillar before it if that is later: never before there is something to walk on",
        "The solid part of a pillar is 6 narrower on each side than its picture (solid_inset): nobody can stand on its rim beside the teeth and be left there",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
