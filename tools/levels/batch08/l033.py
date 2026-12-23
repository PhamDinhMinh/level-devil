# Level 033 · No Way Back (D6). Batch 08 — built without a stop at the design gate (owner, 2026-12-23), not in production.
# Research: docs/research/batch08_l33_measured.md (authoritative). The level's idea: the way back is forbidden. A button kills the moment it
# goes down; being pushed the same way does nothing, and what pushes, drops and lifts him is what brings him to the door.
# Rooms are ours: mirrored, with other distances. Speeds, times and trigger distances are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "No Way Back",
    "reference": "reference L33",
    "goal": "Straight on to the door. What is there to go back for?",
    "tags": ["controls", "reading", "patience", "bait"],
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
# ---- 033·1 Straight On ---------------------------------------------------------------------------------------------------------------
S1_U = 336.0          # the upper floor, 48 thick
S1_G = 480.0          # the floor of the corridor under it
S1_BAND = (150, 186)
S1_SAWS = dict(start_hidden=True, behind_terrain=True, trigger_rect=left_of(912, *S1_BAND))
S1_STOP = 808.0       # here the saws wait


def S1_saw(name, y):
    return saw(name, v(46, y), 44, steps=[{"to": v(S1_STOP, y), "speed": 640.0}, {"wait": 0.79, "to": v(46, y), "speed": 640.0, "hide": True}], **S1_SAWS)


def S1_teeth(name, x, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, S1_G - 15), "count": 2, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.08}, **kw))


S1_WAIT = f("to 896|dir 0|wait 125")
S1_DROP = S1_WAIT + f("to 440|dir 0|wait 20|grounded")
S1_ONE = S1_DROP + f("wait 86|jump 2|grounded")
S1_SOLUTION = S1_ONE + f("wait 19|jump 2|clear 200")

STAGE1 = {
    "spawn": v(1096, S1_U), "kill_y": KILL_Y, "props": props(S1_U),
    "solids": [r(0, 0, 96, 720), r(1200, 0, 96, 720), r(456, S1_U, 744, 48), r(408, S1_G, 792, D)],
    "nodes": [
        forbidden("Curse", "move_right"),
        S1_saw("SawTop", S1_U - 72),
        S1_saw("SawLow", S1_U - 11),
        block("Hole", r(408, S1_U, 48, 48), carry_x=False, trigger_rect=left_of(544, *S1_BAND), steps=[{"wait": 0.61, "to": v(-48, 0), "speed": V, "hide": True}]),
        block("Slab", r(96, S1_U, 312, 48), trigger_rect=r(96, 150, 312, 186), steps=[{"wait": 0.8, "to": v(0, 432), "speed": V, "hide": True}]),
        block("SlabLow", r(96, S1_G, 312, D), steps=[{"to": v(0, D), "speed": V, "hide": True}], **follow("Slab", 0.8)),
        block("Pillar", r(48, 384, 48, 96), trigger_rect=r(404, 376, 56, 30), steps=[{"to": v(985, 0), "speed": 320.0}]),
        S1_teeth("Teeth1", 672, **follow("Pillar", 1.3)),
        S1_teeth("Teeth2", 912, trigger_rect=r(724, 440, 180, 40), zone_require="grounded"),
        ("exit", "Exit", {"position": v(1096, S1_G)}),
    ],
    "def": d(mechanic="first_input", solution=S1_SOLUTION, par=11.0, deaths=(8, 25),
             goal="The door is right under his feet. He only has to go round, and he need not come back.",
             tags=["controls", "patience", "bait", "push"]),
    "name": "Straight On",
    "views": {"frames": [135, 464]},
    "map": [
        ("R1", "R33-1-1: the button for the way back kills the moment it goes down, on the floor, in the air, above and below; here it is Right", ["Curse"], "RETAINED"),
        ("R2", "R33-1-2, -3, -4: past a line two saws, one above the other, rush out of the wall to a fixed place, wait there 0.79 s and go back; too high to jump, he has to stop short of them", ["SawTop", "SawLow"], "RETAINED"),
        ("R3", "R33-1-5: a hole opens 0.61 s after he has passed a line: under him who stops, behind him who walks on", ["Hole"], "RETAINED"),
        ("R4", "R33-1-6, -7, -10: his fall calls the pillar; it pushes him to the door without a button, and without hurting him", ["Pillar"], "RETAINED"),
        ("R5", "R33-1-8, -9: teeth rise in his way while he is pushed", ["Teeth1"], "RETAINED"),
        ("A1", "A33-1-1: a second row further on, up only when he has landed from the first jump; two jumps at once end in it", ["Teeth2"], "ADDED"),
        ("A2", "A33-1-2: behind the hole the ground gives way, above and below, a moment after he has stepped on it; in the reference he stands there and is lost", ["Slab", "SlabLow"], "ADDED"),
    ],
    "wrong": [
        ("press the way back at once", f("press r|wait 30"), ["Curse"]),
        ("hold Left", ["dir l", "wait 200"], ["SawTop", "SawLow"]),
        ("turn back before the saws", f("to 896|dir 0|wait 30|press r|wait 30"), ["Curse"]),
        ("walk on over the hole", S1_WAIT + ["dir l", "wait 300"], ["Hole", "Slab"]),
        ("walk to the door", S1_DROP + f("press r|wait 30"), ["Curse"]),
        ("stand and be pushed", S1_DROP + ["wait 200"], ["Pillar", "Teeth1"]),
        ("two jumps at once", S1_ONE + f("jump 2|grounded|wait 60"), ["Teeth2"]),
    ],
    "why": "In the reference everything is over once he stands still in the corridor: one jump, and the pillar does the rest. Ours asks for a second one that he cannot take in the same breath, "
           "and whoever has missed the hole is not left standing with no way to go.",
    "decisions": [
        "UNKNOWN: what follows for a Nib who is past the hole → the ground there goes down 0.8 s after he has stepped on it",
        "UNKNOWN: whether the forbidden button is free in the corridor → no, it kills there too, though the door lies that way",
        "UNKNOWN: whether the teeth follow the time or the pillar's place → the time, 1.3 s after the pillar has set off (reference 1.6, its hole lies further from the wall)",
        "UNKNOWN: whether the saws come a second time → no, once a life",
        "Whoever has only just missed the hole and stands on its edge goes down with the ground and is still caught by the pillar",
    ],
}

# ---- 033·2 ----
S2_TOP = 336.0       # floor of the upper corridor (192–336); the slab under it is 48 thick
S2_LOW = 480.0       # floor of the lower corridor (384–480)
S2_FACE = 1008.0     # where the toothed wall stops first; its teeth reach 14 further
S2_HOLE = 288.0      # the hole's right edge, where it stops for good
S2_CALL = right_of(905, 288, 48, 283)


def s2_spikes(name, x, **kw):
    """Two teeth that come up out of the upper floor and stay."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, S2_TOP - 12), "count": 2, "up_time": -1.0, "pop_time": 0.08, "reveal_on_fire": True}, **kw))


def s2_teeth(name, wall, x, y, n, side, **kw):
    """Teeth on a side of a moving wall, out from the start; they ride on it."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, y), "count": n, "wall_dir": side, "reach": 14.0, "up_time": -1.0, "up_at_start": True,
                                             "rides_on": Path("../" + wall)}, **dict(follow(wall), **kw)))


S2_STOP = f("to 940|dir 0")
S2_JUMP1 = f("wait 118|jump 2|grounded")
S2_JUMP2 = f("wait 6|jump 2|wait 30|grounded")
S2_SOLUTION = S2_STOP + S2_JUMP1 + S2_JUMP2 + f("wait 20|dir r|clear 400")

STAGE2 = {
    "spawn": v(720, S2_TOP), "kill_y": KILL_Y, "props": props(S2_LOW),
    "solids": [r(0, 0, 1296, 192), r(0, 192, 96, 528), r(1200, 192, 96, 528), r(96, S2_TOP, 96, 48), r(S2_HOLE, S2_TOP, 912, 48), r(96, S2_LOW, 1104, 240)],
    "nodes": [
        forbidden("Curse", "move_left"),
        block("Switch", r(917, S2_TOP, 24, 12), solid=False, nub=True, nub_base=v(0, 1), start_hidden=True, hold_in_turn=True,
              trigger_rect=right_of(785, 192, 144), hold_triggers=[S2_CALL],
              steps=[{"to": v(0, -12), "time": 0.07}, {"hold": 0, "to": v(0, -6), "time": 0.05}]),
        s2_teeth("Teeth", "Wall", 1210, 192, 6, -1, retract_with=Path("../Wall"), retract_signal=Sn("step_started"), retract_count=3, retract_time=0.07),
        s2_spikes("Spikes1", 624, trigger_rect=left_of(872, 192, 144), armed_by=Path("../Wall")),
        s2_spikes("Spikes2", 384, trigger_rect=left_of(640, 192, 144), armed_by=Path("../Spikes1")),
        block("Wall", r(1224, 192, 48, 144), trigger_rect=S2_CALL,
              steps=[{"wait": 0.08, "to": v(S2_FACE - 1224, 0), "speed": 450.0}, {"to": v(S2_FACE - 1224, 0), "time": 0.75},
                     {"wait": 0.22, "to": v(S2_HOLE - 1224, 0), "speed": 445.0}]),
        s2_teeth("HunterTeeth", "Hunter", 72, 384, 4, 1),
        block("Hunter", r(24, 384, 48, 96), trigger_rect=r(96, 440, 1104, 40), zone_require="grounded",
              steps=[{"wait": 1.0, "to": v(1128, 0), "speed": 100.0, "transient": True}]),
        ("exit", "Exit", {"position": v(1176, S2_LOW)}),
        saw("Saw", v(1310, 470), 96, start_hidden=True, behind_terrain=True, harmless=True, trigger_rect=right_of(918, 384, 96), trigger_delay=0.2,
            steps=[{"to": v(1216, 470), "speed": 300.0}]),
    ],
    "def": d(mechanic="moving_block", solution=S2_SOLUTION, par=11.0, deaths=(5, 15),
             goal="The door is to the right, one floor down. The only hole in the floor is to the left.",
             tags=["controls", "push", "bait", "pressure", "reading"]),
    "name": "Do Not Look Back",
    "map": [
        ("R1", "R33-2-1, -2, -3: the button for the way back kills at once, at any place; being pushed that way does nothing", ["Curse"], "RETAINED"),
        ("R2", "R33-2-4, -5: a switch comes up in front of him and goes down when he reaches it", ["Switch"], "RETAINED"),
        ("R3", "R33-2-6: at that moment a toothed wall shoots out of the end of the corridor and stops short of him", ["Wall", "Teeth"], "RETAINED"),
        ("R4", "R33-2-7: its teeth go in, and it pushes him back all the way, unhurt", ["Wall"], "RETAINED"),
        ("R5", "R33-2-8, -9, -10: spikes come up in his way; he can jump while he is pushed", ["Spikes1"], "RETAINED"),
        ("R6", "R33-2-11: the wall stops at the edge of the hole, he falls in, and the way up is shut", ["Wall", "@terrain"], "RETAINED"),
        ("R7", "R33-2-12, -13: a big saw rolls over the door; it is only a picture, he walks into the door in it", ["Saw", "@exit"], "RETAINED"),
        ("A1", "A33-2-1: a second row of spikes, which comes up only when he is over the first", ["Spikes2"], "ADDED"),
        ("A2", "A33-2-2: below, a toothed wall comes slowly after him: he cannot stand before the saw for as long as he likes", ["Hunter", "HunterTeeth"], "ADDED"),
    ],
    "wrong": [
        ("press the way back", ["wait 20", "press l", "wait 30"], ["Curse"]),
        ("hold Right", ["dir r", "wait 200"], ["Wall", "Teeth"]),
        ("flee from the toothed wall", S2_STOP + f("wait 30|dir l|wait 20"), ["Curse", "Wall"]),
        ("let the wall push", S2_STOP + ["wait 300"], ["Spikes1"]),
        ("one jump and rest", S2_STOP + S2_JUMP1 + ["wait 100"], ["Spikes2"]),
        ("flee from the saw", S2_SOLUTION[:-2] + f("to 980|dir 0|wait 20|dir l|wait 20"), ["Saw", "Curse"]),
        ("wait for the saw to go away", S2_SOLUTION[:-2] + f("to 1010|dir 0|wait 900"), ["Saw", "Hunter", "HunterTeeth"]),
    ],
    "why": "In the reference one jump is enough while he is pushed, and below he may stand before the saw as long as he likes. Ours asks for a second jump right after the first, and what comes from behind down there is slower than he is, but it does not stop.",
    "decisions": [
        "UNKNOWN: what the bump of the reference is → the one switch of the game (owner, 2026-12-23): it goes down as he reaches it, and the wall comes; it blocks and hurts nobody",
        "UNKNOWN: whether the teeth of the wall kill → yes, while they are out; the flat wall only pushes",
        "UNKNOWN: whether the forbidden button also kills in the air and while he is pushed → yes, always",
        "The door stands at the very end of the corridor: one who jumps through it could not turn back to it",
        "UNKNOWN: whether the saw kills while it rolls → no, it never does: a picture is a picture from the start",
    ],
}

# ---- 033·3 Heavy Feet ------------------------------------------------------------------------------------------------------------------
# Every line he may rest on: 168 → 216 → 264 → 312 → 360 → 408 → 456 → 504 → 600, one press of Jump apart.
S3_BOTTOM = 600.0
S3_SHELVES = [264.0, 360.0, 456.0]
S3_WALK = 90.0       # pt/s, the walking teeth (measured)
S3_REST = 1.2        # s he may stand in an opening


def S3_row(name, x0, x1, base, src="Row1", **kw):
    """A row of teeth hidden in the ground from x0 to x1; it comes up with the first row."""
    p = {"spikes_pos": v(x0, base - 12), "count": int((x1 - x0) / 24), "up_time": -1.0, "pop_time": 0.07}
    if src:
        p.update(follow(src))
    p.update(kw)
    return trap(name, "hidden_spikes", p)


S3_PIT = f("to 900|dir l|wait 60")
S3_ONE = f("to 372|dir 0|wait 20|jump 2|grounded|wait 15|jump 2|grounded")
S3_TWO = f("wait 20|jump 2|grounded|to 516|dir 0|wait 20|jump 2|grounded")
S3_THREE = f("wait 20|jump 2|grounded|to 270|jump 2|grounded|wait 6|jump 2|grounded")
S3_SOLUTION = S3_PIT + S3_ONE + S3_TWO + S3_THREE + f("to 222|dir 0|wait 20|jump 2|grounded|wait 20|dir l|clear 200")

STAGE3 = {
    "spawn": v(1080, 168), "kill_y": KILL_Y, "props": props(S3_BOTTOM),
    "solids": [r(0, 0, 1296, 72), r(0, 72, 96, 648), r(1200, 72, 96, 648)],
    "nodes": [
        trap("Rule", "control_rule", {"jump_mode": 2, "show_cue": False}),
        trap("Hollow", "hollow_ground", {"slabs": [r(960, 168, 240, 552), r(288, 168, 528, 48)] + [r(96, y, 528, 48) for y in S3_SHELVES] + [r(96, S3_BOTTOM, 336, 120)],
                                         "through": [Path("../Plank")]}),
        block("Plank", r(960, 216, 144, 18), start_hidden=True, trigger_rect=r(818, 176, 140, 20),
              steps=[{"to": v(-144, 0), "speed": 600.0}, {"wait": 0.26, "to": v(-144, -48), "speed": 145.0}]),
        block("Lip", r(240, 168, 48, 48), carry_x=False, trigger_rect=left_of(316, 100, 60), steps=[{"to": v(-192, 0), "speed": V, "hide": True}]),
        S3_row("Row1", 96, 336, 264, None, trigger_rect=r(96, 180, 712, 34)),
        S3_row("Row1b", 384, 624, 264),
        S3_row("Row2", 96, 504, 360),
        S3_row("Row2b", 552, 624, 360),
        S3_row("Row3", 504, 624, 456),
        S3_row("Shut1", 336, 384, 264, None, trigger_rect=r(330, 236, 60, 26), zone_require="grounded", trigger_delay=S3_REST),
        S3_row("Shut2", 504, 552, 360, None, trigger_rect=r(498, 332, 60, 26), zone_require="grounded", trigger_delay=S3_REST),
        trap("Walkers", "spike_runner", dict({"start": v(468, 450), "count": 3, "start_hidden": True, "behind_terrain": True, "loop_from": 2,
                                              "hold_triggers": [r(96, 372, 528, 34)],
                                              "steps": [{"out": True, "time": 0.07}, {"hold": 0, "to": v(132, 450), "speed": S3_WALK},
                                                        {"to": v(468, 450), "speed": S3_WALK}, {"to": v(132, 450), "speed": S3_WALK}]}, **follow("Row1"))),
        S3_row("DoorSide", 96, 144, S3_BOTTOM, None, trigger_rect=r(96, 534, 156, 62)),
        S3_row("DoorTop", 156, 180, S3_BOTTOM - 48, "DoorSide", reveal_on_fire=True),
        ("exit", "Exit", {"position": v(168, S3_BOTTOM)}),
    ],
    "def": d(mechanic="hollow_ground", solution=S3_SOLUTION, par=13.0, deaths=(8, 25),
             goal="The door is downstairs. There are no stairs.",
             tags=["controls", "vertical", "reading", "timing", "bait"]),
    "name": "Heavy Feet",
    "map": [
        ("R1", "R33-3-1, -2: Jump never lifts him; it sinks him through what he stands on, one line at a time, and inside a slab he can walk", ["Rule", "Hollow"], "RETAINED"),
        ("R2", "R33-3-3: the block at the start and the bottom floor have no lower edge: a press there is the end", ["Hollow"], "RETAINED"),
        ("R3", "R33-3-4: a plank shoots out under him who walks off the edge into the pit, and lifts him over; it lets him through like every floor", ["Plank"], "RETAINED"),
        ("R4", "R33-3-5, -6, -7: once he is below the corridor's floor, teeth come up on all three shelves, each row with its opening elsewhere; they do nothing to him who is inside a slab",
         ["Row1", "Row1b", "Row2", "Row2b", "Row3"], "RETAINED"),
        ("R5", "R33-3-8: the last three teeth of the lowest row leave it and walk to the wall", ["Walkers"], "RETAINED"),
        ("R6", "R33-3-9, -10: teeth on the door and on its far side as he comes down beside it; he goes in from the near side", ["DoorTop", "DoorSide"], "RETAINED"),
        ("A1", "A33-3-1: an opening is no place to rest: 1.2 s after he has come to stand in it, its own teeth come up too", ["Shut1", "Shut2"], "ADDED"),
        ("A2", "A33-3-2: the end of the corridor runs away from under him as he comes to look into the gap", ["Lip"], "ADDED"),
        ("A3", "A33-3-3: the walking teeth set off while he is still inside the shelf above, and they come back: the last shelf has a rhythm", ["Walkers"], "ADDED"),
    ],
    "wrong": [
        ("jump at the start", f("wait 10|jump 2|wait 100"), ["Hollow"]),
        ("jump on the plank", f("to 900|dir 0|grounded|wait 4|jump 2|wait 100"), ["Plank"]),
        ("hold Left", ["dir l", "wait 300"], ["Lip", "Row1"]),
        ("down beside the opening", S3_PIT + f("to 440|dir 0|wait 20|jump 2|grounded|jump 2|wait 60"), ["Row1b"]),
        ("rest in the opening", S3_PIT + S3_ONE + f("wait 200"), ["Shut1"]),
        ("down at the first free place", S3_PIT + S3_ONE + S3_TWO + f("wait 20|jump 2|grounded|to 400|jump 2|wait 60"), ["Walkers"]),
        ("down on the door", S3_SOLUTION[:-9] + f("to 172|dir 0|wait 20|jump 2|wait 60"), ["DoorTop"]),
        ("jump at the door", S3_SOLUTION[:-2] + f("jump 2|wait 60"), ["Hollow"]),
    ],
    "why": "In the reference every line is a rest, and whoever knows the openings takes his time in them. Ours shuts an opening behind him who stands in it, "
           "and the last shelf is only free where the walking teeth are not.",
    "decisions": [
        "UNKNOWN: the law behind the sinking → each slab has two lines he can stand on, its top and its lower edge",
        "UNKNOWN: why the plank did not come for the jump off the edge → in ours that press sinks him into the block he stands on",
        "UNKNOWN: whether the way along the bottom floor is safe → yes; the teeth at the door come up for him who walks there as well, on the far side only",
        "The two bumps of the reference are left out: nobody touched them and they do nothing",
        "The walking teeth start one line earlier than measured, so that he can see them from above and choose his moment",
    ],
}

# ---- 033·4 Changed Your Mind -----------------------------------------------------------------------------------------------------------
S4_U = 288.0         # top of the upper slab
S4_L = 432.0         # top of the lower one: three planks further down
S4_PUSH = 240.0      # his own pace; the reference's block goes 150, which does not carry a jump over the teeth
S4_LADDER = (160, 52)


def S4_switch(name, x, floor, near, reach=36, **kw):
    """A switch that comes out of the ground in front of him (step 1) and is pressed (step 2). reach: its touch zone, from 4 before it on."""
    return block(name, r(x - 12, floor, 24, 12), solid=False, nub=True, nub_base=v(0, 1), start_hidden=True, hold_in_turn=True,
                 hold_triggers=[r(x - 16, floor - 16, reach, 16)],
                 steps=[near or {"to": v(0, -12), "time": 0.07}, {"hold": 0, "to": v(0, -6), "time": 0.05}], **kw)


def S4_turn(start=None, stop=None):
    """What is forbidden from the press of one switch to the press of another."""
    p = {}
    if start:
        p.update(start_with=Path("../" + start), start_signal=Sn("step_started"), start_count=2)
    if stop:
        p.update(stop_with=Path("../" + stop), stop_signal=Sn("step_started"), stop_count=2)
    return p


def S4_plank(n, y, gives=True):
    x, w = S4_LADDER
    p = {"platform_rect": r(x, y, w, 6), "one_way": True, "line_look": True, "reveal": 2, "appear_with": Path("../Lower")}
    if gives:
        p.update(trigger_rect=r(x, y - 12, w, 12), zone_require="grounded", armed_by=Path("../Lower"), action=1, blink_count=0, trigger_delay=0.7)
    return trap("Plank%d" % n, "hidden_platform", p)


S4_A = f("to 1090|dir 0|wait 12")
S4_B = f("to 398|dir 0|wait 12")
S4_C = f("to 970|dir 0|wait 12")
S4_D = f("to 190|dir 0|wait 6|jump 2|grounded|wait 6|jump 2|grounded|wait 6|jump 2|grounded")
S4_SOLUTION = S4_A + S4_B + S4_C + S4_D + f("wait 147|jump 2|clear 200")

STAGE4 = {
    "spawn": v(648, S4_U), "kill_y": KILL_Y, "props": props(S4_U, open_sides=True),
    "solids": [r(0, 0, 1296, 144), r(216, S4_U, 600, 48), r(864, S4_U, 288, 48)],
    "nodes": [
        forbidden("Not1", "move_left", **S4_turn(stop="Switch1")),
        forbidden("Not2", "move_right", "jump", **S4_turn("Switch1", "Switch3")),
        forbidden("Not3", "move_left", **S4_turn("Switch3", "Switch2")),
        forbidden("Not4", "move_right", **S4_turn("Switch2")),
        S4_switch("Switch1", 1116, S4_U, None, reach=52, trigger_rect=right_of(914, 200, 88)),
        block("Gap", r(816, S4_U, 48, 48), carry_x=False, steps=[{"to": v(48, 0), "speed": V, "hide": True}], **follow("Switch1", 0.0, "step_started", 2)),
        block("Lower", r(216, S4_L, 816, 48), behind_terrain=False, start_hidden=True, trigger_rect=r(816, S4_U + 42, 48, 60), armed_by=Path("../Gap"),
              hold_in_turn=True, hold_triggers=[r(160, S4_L - 12, 52, 12)], hold_require="grounded",
              steps=[{"to": v(0, 0), "snap": True, "show": True}, {"hold": 0, "wait": 1.4, "to": v(0, 312), "speed": 600.0, "hide": True}]),
        S4_switch("Switch2", 996, S4_L, {"to": v(0, -12), "snap": True, "show": True}, reach=52, rides_on=Path("../Lower"), **follow("Lower")),
        S4_switch("Switch3", 372, S4_L, None, trigger_rect=left_of(622, S4_L - 60, 60), rides_on=Path("../Lower"), armed_by=Path("../Lower")),
        S4_plank(1, S4_L + 48), S4_plank(2, S4_L), S4_plank(3, S4_L - 48), S4_plank(4, S4_L - 96), S4_plank(5, S4_U, gives=False),
        trap("Teeth", "hidden_spikes", {"spikes_pos": v(288, S4_U - 12), "count": 2, "up_time": -1.0, "pop_time": 0.05, "trigger_rect": right_of(204, 200, 88)}),
        block("Block", r(216, S4_U + 3, 48, 48), start_hidden=True, trigger_rect=r(160, S4_U - 12, 52, 12), zone_require="grounded", armed_by=Path("../Lower"),
              trigger_delay=0.7, crush=True, steps=[{"to": v(-128, 0), "speed": 600.0}, {"wait": 0.55, "to": v(-128, -75), "speed": 600.0},
                                        {"wait": 0.4, "to": v(156, -75), "speed": S4_PUSH},
                                        {"wait": 0.4, "to": v(156, -147), "speed": V},
                                        {"to": v(156, -51), "speed": V}, {"to": v(60, -51), "speed": V}]),
        ("exit", "Exit", {"position": v(432, S4_U)}),
    ],
    "def": d(mechanic="first_input", solution=S4_SOLUTION, par=20.0, deaths=(8, 25),
             goal="The door is a few steps away. He only has to make up his mind which way.",
             tags=["controls", "switch", "backtrack", "memory", "patience"]),
    "name": "Changed Your Mind",
    "map": [
        ("R1", "R33-4-1: at the start the button towards the door kills, the moment it goes down", ["Not1"], "RETAINED"),
        ("R2", "R33-4-4, -5: a switch comes up in front of him at the other end; pressed, it opens a gap behind him, and now the way on kills, and Jump too", ["Switch1", "Not2", "Gap"], "RETAINED"),
        ("R3", "R33-4-6: he falls through the gap, and only then there is a floor below, with a switch and a ladder", ["Lower", "Switch2", "Plank1", "Plank2", "Plank3", "Plank4", "Plank5"], "RETAINED"),
        ("R4", "R33-4-7, -8: the switch before the ladder sends him back: now Left kills", ["Switch3", "Not3"], "RETAINED"),
        ("R5", "R33-4-2, -8: the switch at the far end turns it round for the last time: Right kills, Jump is free", ["Switch2", "Not4"], "RETAINED"),
        ("R6", "R33-4-3: a finger that is down already is spared for half a second after a switch", ["Not2", "Not3", "Not4"], "RETAINED"),
        ("R7", "R33-4-9, -10, -11: on top he may not go to the door; a block comes out of the slab, rises beside him and pushes him there", ["Block"], "RETAINED"),
        ("R8", "R33-4-12, -13: nothing beside the slabs and the ladder; every life starts from nothing", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A33-4-1: every plank but the top one gives way 0.7 s after he has landed on it; when the first is gone, the whole lower slab follows", ["Plank1", "Plank2", "Plank3", "Plank4", "Lower"], "ADDED"),
        ("A2", "A33-4-2: teeth come up in the way he is pushed; Jump is free, and the block pushes him on in the air", ["Teeth"], "ADDED"),
    ],
    "wrong": [
        ("go to the door", ["dir l", "wait 60"], ["Not1"]),
        ("turn round for the door after the first switch", S4_A + f("to 900|dir 0|wait 10|dir r|wait 20"), ["Not2"]),
        ("jump the gap", S4_A + f("to 876|jump 2|wait 60"), ["Not2"]),
        ("go on to the ladder", S4_A + f("to 398|wait 60"), ["Not3"]),
        ("stay on a plank", S4_A + S4_B + S4_C + f("to 190|dir 0|wait 200"), ["Plank2"]),
        ("walk to the door from the top", S4_A + S4_B + S4_C + S4_D + f("wait 20|dir r|wait 30"), ["Not4"]),
        ("ride on the block", S4_A + S4_B + S4_C + S4_D + f("wait 60|to 150|dir 0|wait 300"), ["Block"]),
        ("let the block do it all", S4_A + S4_B + S4_C + S4_D + ["wait 300"], ["Teeth"]),
    ],
    "why": "In the reference the last third is a rest: a ladder without a clock, then a ride. Ours takes the planks away under him, and the ride needs one jump at the right moment, when he has just learnt to keep his fingers still.",
    "decisions": [
        "UNKNOWN: whether the block would lift him → it does, for him who gets on it out there; then it takes him over the teeth, but at the door it goes on up to the ceiling with him, and comes back along the slab for him who has got off",
        "The block pushes at his own pace, 240 instead of 150, and there are two teeth: at 150 his jump is too short even for that. It hangs 24 above the slab: it passes over the teeth and he cannot jump on it",
        "The lower slab goes down 1.4 s after he has stepped on the ladder: without the planks he would stand there for ever",
        "The two switches at the ends stand 24 from the edge; their touch zones reach to it, so that he cannot jump over them and stand behind",
        "UNKNOWN: whether a held button kills some time after a switch → yes, after 0.5 s",
        "UNKNOWN: whether Jump alone kills after the first switch → yes",
        "UNKNOWN: what sets off the block → standing on the top plank for 0.7 s",
    ],
}

# ---- 033·5 Hands Off: one jump, then no button at all ------------------------------------------------------------------------------
# One clock, started by the first press of Jump; every time below is seconds after it. He does nothing, so every piece meets him at the same place.
S5_TOP, S5_MID, S5_LOW, S5_LEDGE = 192.0, 336.0, 480.0, 576.0
S5_L, S5_R = 240.0, 1056.0             # the three platforms; the ledge's shaft is left of them, the gap he is pushed into right of them
S5_X = 648.0
S5_KICK = 5.25                         # the block has stood 0.83 s one step before the edge
S5_SAW = 6.55                          # 0.8 s after he has landed
S5_SAW_X0, S5_SAW_X1, S5_SAW_V = 1284.0, 264.0, 450.0
S5_PUSH = 60.0                         # the saw's centre is that far behind him
S5_REST = S5_SAW_X1 - S5_PUSH          # 204: where he stands from then on
S5_LIFT = 10.0
S5_TIP = S5_REST + 7 + 4 + 54          # the second saw (r 54) stops with its rim 4 pt from his side
S5_WAIT, S5_BOLT = 0.8, 600.0


def s5_at(t, name="Clock"):
    return follow(name, t)


def s5_teeth(name, x, base, n, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, base - 12), "count": n, "up_time": -1.0, "pop_time": 0.07, "harmless": True}, **kw))


def s5_saw(x):
    """The moment the big saw pushes him past x (it runs to the left)."""
    return S5_SAW + (S5_SAW_X0 - (x + S5_PUSH)) / S5_SAW_V


S5_SOLUTION = f("wait 30|jump 6|clear 1200")

STAGE5 = {
    "spawn": v(S5_X, S5_MID), "kill_y": KILL_Y, "props": props(S5_MID),
    "solids": [r(0, 0, 96, 720), r(1200, 0, 96, 720)] + [r(S5_L, y, S5_R - S5_L, 48) for y in (S5_TOP, S5_MID, S5_LOW)],
    "nodes": [
        forbidden("Curse", "move_left", "move_right"),
        forbidden("Once", "jump", free_presses=1, fresh_only=True),
        trap("Clock", "first_input", {"actions": Raw('PackedStringArray("jump")'), "fresh_only": True}),
        block("Switch", r(S5_X - 12, 240, 24, 12), solid=False, nub=True, nub_base=v(0, -1), steps=[{"to": v(0, -6), "time": 0.05}], **s5_at(0.15)),
        trap("BlockTeeth", "hidden_spikes", {"spikes_pos": v(S5_L + 48, S5_MID), "count": 2, "wall_dir": 1, "up_at_start": True,
                                             "harmless": True, "rides_on": Path("../Block")}),
        block("Block", r(S5_L, S5_MID, 48, 48), start_hidden=True, **s5_at(1.5), steps=[
            {"to": v(0, -48), "speed": V},
            {"wait": 0.84, "to": v(720, -48), "speed": 375.0},
            {"wait": S5_KICK - 1.5 - 0.16 - 0.84 - 1.92, "to": v(768, -48), "speed": 600.0}]),
        s5_teeth("ShortTeeth", S5_R, S5_LOW, 2, reveal_on_fire=True, **s5_at(S5_KICK + 0.35)),
        block("Piece", r(S5_R - 48, S5_LOW, 48, 48), steps=[{"to": v(48, 0), "speed": V}], **s5_at(S5_KICK)),
        saw("Saw", v(S5_SAW_X0, 452), 75, start_hidden=True, behind_terrain=True, harmless=True, push_at=S5_PUSH, **s5_at(S5_SAW), steps=[
            {"to": v(S5_SAW_X1, 452), "speed": S5_SAW_V},
            {"wait": 0.4, "to": v(S5_SAW_X1 + 48, 452), "speed": S5_SAW_V}]),
        s5_teeth("LongTeeth", S5_L, S5_LOW, 18, **s5_at(s5_saw(872))),
        trap("LedgeTeeth", "hidden_spikes", {"spikes_pos": v(-48, S5_LEDGE - 12), "count": 6, "up_at_start": True, "harmless": True,
                                             "rides_on": Path("../Ledge"), "retract_with": Path("../Ledge"),
                                             "retract_signal": Sn("step_started"), "retract_count": 2}),
        block("Ledge", r(-48, S5_LEDGE, 144, 48), **s5_at(s5_saw(338)), steps=[
            {"to": v(144, 0), "speed": V},
            {"wait": S5_LIFT - s5_saw(338) - 0.48, "to": v(144, S5_TOP - S5_LEDGE), "speed": 375.0}]),
        saw("Saw2", v(1260, S5_TOP - 54), 54, start_hidden=True, behind_terrain=True, harmless=True, **s5_at(S5_LIFT + 0.6), steps=[
            {"to": v(S5_TIP, S5_TOP - 54), "speed": S5_BOLT},
            {"wait": S5_WAIT, "to": v(1260, S5_TOP - 54), "speed": S5_BOLT, "hide": True}]),
        trap("Exit", "moving_exit", dict({"anchors": [v(S5_X, S5_TOP), v(S5_REST + 60, S5_TOP), v(S5_REST, S5_TOP)], "triggers": [],
                                          "hop_linear": True, "hop_times": [(S5_X - S5_REST - 60) / 600.0, 0.1], "hop_open": [True, True],
                                          "hop_after": [1.5]},
                                         **s5_at(S5_LIFT + 0.6 + (1260 - S5_TIP) / S5_BOLT + S5_WAIT + (S5_X - S5_TIP) / S5_BOLT))),
    ],
    "def": d(mechanic="first_input", solution=S5_SOLUTION, par=23.0, deaths=(3, 10),
             goal="The door is right over his head. One jump, and the rest will take care of itself.",
             tags=["controls", "patience", "bait", "exit"]),
    "name": "Hands Off",
    "map": [
        ("R1", "R33-5-1: Left and Right kill the moment they go down, from the first moment of a life, on the floor and in the air; being pushed does nothing", ["Curse"], "RETAINED"),
        ("R2", "R33-5-2: the first press of Jump is free, the second kills", ["Once"], "RETAINED"),
        ("R3", "R33-5-3, -5: nothing moves until he jumps; the jump starts one clock, and everything after it goes by that clock", ["Clock"], "RETAINED"),
        ("R4", "R33-5-4: the switch over his head goes in as he jumps", ["Switch"], "RETAINED"),
        ("R5", "R33-5-6: a toothed block comes up at one end of the platform and pushes him off the other; its teeth do nothing", ["Block", "BlockTeeth"], "RETAINED"),
        ("R6", "R33-5-6: he falls among short teeth on a piece that has just grown out of the lower platform: they do nothing", ["Piece", "ShortTeeth"], "RETAINED"),
        ("R7", "R33-5-6: a big saw takes him back over the whole lower platform, through a long row of teeth: neither does anything", ["Saw", "LongTeeth"], "RETAINED"),
        ("R8", "the ledge comes out of the wall just before he falls on it, the saw backs off, the ledge draws its teeth in and lifts him to the top", ["Ledge", "LedgeTeeth"], "RETAINED"),
        ("R9", "the door itself drives to him", ["Exit"], "RETAINED"),
        ("A1", "A33-5-1: the door stops a step short of him and stands there for a second and a half: whoever walks in presses a button", ["Exit"], "ADDED"),
        ("A2", "A33-5-2: before it, while he stands on top, a second saw rushes at him, stops a hair's breadth away and goes", ["Saw2"], "ADDED"),
    ],
    "wrong": [
        ("walk to the right at once", ["dir r", "wait 120"], ["Curse"]),
        ("walk away from the block", ["jump 6", "wait 150", "dir r", "wait 120"], ["Curse"]),
        ("jump over the block", ["jump 6", "wait 190", "jump 6", "wait 60"], ["Once"]),
        ("jump away from the big saw", ["jump 6", "wait 400", "jump 6", "wait 60"], ["Once"]),
        ("run from the second saw", ["jump 6", "wait 720", "dir l", "wait 60"], ["Curse"]),
        ("walk into the waiting door", ["jump 6", "wait 930", "dir r", "wait 60"], ["Curse"]),
    ],
    "views": {"frames": [480, 812], "captions": ["1 · Player view at rest (frame 0): the door is right over his head, on the top platform; a switch between them",
        "2 · 8.00 s (frame 480): one jump later the big saw takes him back; nothing of it hurts",
        "3 · 13.53 s (frame 812): on top; the second saw has stopped a hair's breadth away"]},
    "why": "The reference is over once the ride is; after the last lift nothing frightens him any more. Ours keeps two frights for the moment he believes he is through: a saw that stops at his side, and a door that stops one step away.",
    "decisions": [
        "One clock for everything (the research could not tell clock from places): it starts with the press of Jump, so the ride is the same in every life; the first piece moves 1.5 s later, long after he has landed",
        "UNKNOWN: whether the buttons kill during the ride -> yes, everywhere: on the floor, pushed, falling and lifted",
        "UNKNOWN: whether a second Jump kills in the air -> yes",
        "UNKNOWN: what happens to one who never jumps -> nothing: he may stand as long as he likes, the jump is always possible",
        "A Jump still held from the life before does not count as the one jump: he does not leave the ground from it either",
        "Speeds as measured (block 375 and 600, saw 450, lift 375, door 600 pt/s); the platforms are 816 wide instead of 720, so the ride takes 16 s instead of 12.6 s, 3 s of it for the two frights",
        "None of the teeth and saws of this stage hurts; only the two forbidden inputs do",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
