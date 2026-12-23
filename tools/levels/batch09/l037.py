# Level 037 · Uphill From Here (D6). Batch 09 — built without a stop at the design gate (owner, 2026-12-23; built 2026-12-24), not in production.
# Research: docs/research/batch09_l37_measured.md (authoritative). The level's idea: slopes. What rolls comes down them, and what fits a mountain fits over his head.
# Rooms are ours: mirrored, with other distances. Speeds, times and trigger distances are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Uphill From Here",
    "reference": "reference L37",
    "goal": "No steps, no gaps. Just a hill.",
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


# ---- 037·1 Roll Call --------------------------------------------------------------------------------------------------------------------
S1_X, S1_T = 216.0, 216.0      # the edge of the plateau and its height
S1_F, S1_B = 1128.0, 504.0     # the foot of the ramp and the lower floor: 288 pt up over 912 = 17.5° (reference 17.1°)
S1_WALL = 1248.0
S1_LINE = [v(-240, S1_T), v(S1_X, S1_T), v(S1_F, S1_B), v(S1_WALL, S1_B), v(S1_WALL, S1_T)]      # what the balls bounce on: it runs on behind the door
S1_DROP = 312.0                # where the big balls come down: 96 below the edge
S1_DOOR = 72.0


def S1_ball(name, **kw):
    return trap(name, "bouncing_ball", kw)


def S1_big(name, **kw):
    return S1_ball(name, start=v(S1_DROP, -48), velocity=v(0, 360), radius=48.0, surface=S1_LINE, **kw)


S1_UNDER = f("to 470|dir 0")                                    # under the arcs, between the places where the big balls touch the ramp
S1_OVER = S1_UNDER + f("wait 124|jump 20|grounded")             # over the small one
S1_BACK = S1_OVER + f("to 276|wait 4|to 360|dir 0|wait 45")     # over the line, down again, ball 3 goes by
S1_SOLUTION = S1_BACK + f("to 188|jump 20|clear 200")

STAGE1 = {
    "spawn": v(1188, S1_B), "kill_y": KILL_Y, "props": props(S1_B),
    "solids": [r(0, S1_T, S1_X, 720 - S1_T), r(S1_F, S1_B, S1_WALL - S1_F, 720 - S1_B), r(S1_WALL, S1_T, 48, 720 - S1_T)],
    "slopes": [ramp(S1_X, S1_T, S1_F, S1_B)],
    "nodes": [
        S1_big("Ball1", trigger_rect=left_of(900, 280, 224, 96)),
        S1_big("Ball2", **follow("Ball1", 1.8)),
        S1_ball("Small", start=v(-40, S1_T - 18), velocity=v(240, 0), radius=18.0, bounce=0.0, surface=S1_LINE, **follow("Ball2", 0.3)),
        S1_ball("Ball3", start=v(-180, S1_T - 48), velocity=v(750, 0), radius=48.0, gravity=0.0, max_speed=750.0, trigger_rect=left_of(276, 60, 200, 96)),
        trap("Teeth", "hidden_spikes", {"spikes_pos": v(108, S1_T - 15), "count": 2, "tall": True, "visual_hazard": True, "up_time": -1.0, "pop_time": 0.06,
                                        "trigger_rect": left_of(172, 60, 156, 48), "armed_by": Path("../Ball3")}),
        ("exit", "Exit", {"position": v(S1_DOOR, S1_T), "enter_airborne": True}),
    ],
    "def": d(mechanic="bouncing_ball", solution=S1_SOLUTION, par=12.0, deaths=(4, 14),
             goal="A hill and a door on top of it. Others are on their way too.", tags=["momentum", "timing", "reading", "backtrack", "patience"]),
    "name": "Roll Call",
    "views": {"frames": [283, 393]},
    "map": [
        ("R1", "R37-1-1: a quarter of the way up the ramp (x 900) a ball two and a half Nibs high drops on its top and comes down in long bounces", ["Ball1"], "RETAINED"),
        ("R2", "R37-1-2: 1.80 s after it a second one takes exactly the same way; who runs on without a stop meets it at the top", ["Ball2"], "RETAINED"),
        ("R3", "R37-1-3: just below the edge he crosses a line and a third ball shoots out from behind the door, flat, 750 pt/s, once a life; he has to go back down and let it pass over him", ["Ball3"], "RETAINED"),
        ("R4", "R37-1-4, -5, -7: every ball kills from any side; the big ones swing in the lower part of the ramp for good; every life starts from nothing", ["Ball1", "Ball2", "Ball3"], "RETAINED"),
        ("R5", "R37-1-6: the door is real, also from the air; one even ramp of 17.5 degrees leads up to it", ["@terrain", "@exit"], "RETAINED"),
        ("A1", "A37-1-1: 0.3 s after ball 2 a small ball sets off from behind the door; it does not bounce, it rolls all the way down: the safe place under the arcs is on its way, he has to jump it", ["Small"], "ADDED"),
        ("A2", "A37-1-2: once ball 3 has been, teeth come up in front of the door one step before he is there, and stay: walking in is death, a jump from the edge of the plateau goes over them", ["Teeth"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", f("dir l|wait 300"), ["Ball1", "Ball2"]),
        ("stop where the big ball comes down again", f("to 620|dir 0|wait 200"), ["Ball1"]),
        ("stand safe under the arcs", S1_UNDER + f("wait 250"), ["Ball1", "Ball2", "Small"]),
        ("over the small ball and straight to the door", S1_OVER + f("dir l|wait 200"), ["Ball3"]),
        ("back down too far", S1_OVER + f("to 276|wait 4|to 640|dir 0|wait 300"), ["Ball3", "Ball1"]),
        ("walk to the door after ball 3", S1_BACK + f("dir l|wait 200"), ["Teeth"]),
        ("jump for the door from below the edge", S1_BACK + f("to 236|jump 20|wait 60"), ["Teeth"]),
    ],
    "why": "In the reference the place under the arcs is safe for as long as he likes, and after ball 3 nothing more comes. Ours sends a small ball along the ground through that very place, and keeps one last thing for the step before the door.",
    "decisions": [
        "UNKNOWN: the exact line of ball 1 (540-576 in the reference) → x 900, 228 pt up the ramp (reference 220-256): who runs on without a stop meets ball 2 at the top, as measured",
        "UNKNOWN: how high above the picture ball 1 starts → it is there at once, just above the picture, at 360 down",
        "UNKNOWN: whether ball 3 needs ball 2 to have come → no, only the line; before ball 2 nobody gets there",
        "Ball 3 starts at x -180, 456 from the line (reference 342): that leaves a quarter of a second after the line to turn round; it still cannot be outrun",
        "The balls are the cog in the terrain colour, as every lethal ball of ours, not the plain disc of the reference",
        "The small ball rolls: at the height of a hop it could not be jumped. Radius 18, not 24: a jump up the slope loses 17 pt of its 57, with 24 only a jump on the spot cleared it. It ends in the corner at the foot and stays there",
        "The teeth look at his place only after ball 3 has started, and lie so near the door that ball 3 always gets the one who runs through",
        "A2 was first meant the other way round (teeth where he lands if he jumps for the door, walking safe): who simply walks would never have seen it",
    ],
}


# ---- 037·2 Drifting Apart ---------------------------------------------------------------------------------------------------------------
S2_T = 480.0                       # the floor
S2_C, S2_R = 540.0, 272.0          # the middle of the mountain; its height = half its width (45°)
S2_LINE = S2_C + 135               # his middle passes this on the way up: it comes apart (reference: half way up)
S2_GO, S2_V, S2_SINK = 288.0, 96.0, 169.0      # so far and so fast apart (3.0 s), then down
S2_DOOR = 48.0


def S2_half(name, way, **kw):
    """One of the two mountains; at rest both stand in the same place and look like one."""
    return block(name, r(S2_C - S2_R, S2_T - S2_R, 2 * S2_R, S2_R), polys=[[(S2_C - S2_R, S2_T), (S2_C, S2_T - S2_R), (S2_C + S2_R, S2_T)]],
                 steps=[{"to": v(way * S2_GO, 0), "speed": S2_V}, {"to": v(way * S2_GO, S2_R + 8), "speed": S2_SINK},
                        {"to": v(way * S2_GO, 780), "time": 0.1, "hide": True}], **kw)      # out of sight at once: the hole beside the door goes down there


def S2_teeth(name, flank):
    """A row on a flank of the left mountain (place before it moves): out the moment it starts to sink, gone with it."""
    return trap(name, "hidden_spikes", dict({"slant": flank, "tall": True, "visual_hazard": True, "up_time": -1.0, "rides_on": Path("../Left"),
                                             "retract_with": Path("../Left"), "retract_signal": Sn("step_started"), "retract_count": 3},
                                            **follow("Left", signal="step_started", count=2)))


S2_OVER = f("to 675|hop|hop")                      # from the line in two jumps over both tops
S2_TOP = S2_OVER + f("wait 14|dir 0")              # at rest on the very top of the left one
S2_SOLUTION = S2_TOP + f("wait 190|dir l|to 176|hop|clear 200")

STAGE2 = {
    "spawn": v(1176, S2_T), "kill_y": KILL_Y, "props": props(S2_T, open_sides=True),
    "solids": [r(0, S2_T, 72, D), r(168, S2_T, 1128, D)],
    "nodes": [
        trap("Saw", "saw_blade", dict({"center": v(S2_C, S2_T - 42), "radius": 150.0, "behind_terrain": True,
                                       "steps": [{"to": v(1500, S2_T - 42), "speed": 750.0, "hide": True}]}, **follow("Left", 4.0))),
        S2_teeth("TeethOut", [(S2_C - 252, S2_T - 20), (S2_C - 40, S2_T - S2_R + 40)]),
        S2_teeth("TeethIn", [(S2_C + 40, S2_T - S2_R + 40), (S2_C + 142, S2_T - S2_R + 142)]),
        tile("Tile", 72, -96, w=96, trigger_rect=left_of(192, 0, S2_T, 120), armed_by=Path("../TeethOut")),      # before the mountains: they lie over it
        S2_half("Left", -1, trigger_rect=left_of(S2_LINE, 0, S2_T, 120)),
        S2_half("Right", 1, **follow("Left")),
        ("exit", "Exit", {"position": v(S2_DOOR, S2_T)}),
    ],
    "def": d(mechanic="moving_block", solution=S2_SOLUTION, par=10.5, deaths=(4, 12),
             goal="One mountain between you and the door. Do not get too attached to it.", tags=["platform", "timing", "bait", "patience"]),
    "name": "Drifting Apart",
    "views": {"frames": [345, 402]},
    "map": [
        ("R1", "R37-2-1: half way up the mountain comes apart; two of the same size slide away from each other, 96 pt/s for 3 s, and carry whoever stands on them", ["Left", "Right"], "RETAINED"),
        ("R2", "R37-2-2, -5: in the gap that opens under him turns a saw as high as a house; it has been in the mountain all the time", ["Saw"], "RETAINED"),
        ("R3", "R37-2-3: the left mountain comes to rest over the door and hides it; then both sink into the ground, 169 pt/s, and let him down", ["Left", "Right"], "RETAINED"),
        ("R4", "R37-2-4: 4 s after the split the saw rushes off to the right, 750 pt/s, over the sinking right mountain and the whole floor behind it; only the left one saves him", ["Saw"], "RETAINED"),
        ("R5", "R37-2-6: the room is open on both sides; who keeps running over the top and down runs out of the picture, past the hidden door", ["@terrain"], "RETAINED"),
        ("A1", "A37-2-1: the moment the left mountain begins to sink, teeth come out on both of its flanks; only the very top stays bare: about 100 pt to stand on", ["TeethOut", "TeethIn"], "ADDED"),
        ("A2", "A37-2-2: the mountain is gone, the door is free: 24 pt before the last two tiles in front of it they slide away; the hole stays", ["Tile"], "ADDED"),
    ],
    "wrong": [
        ("walk on over the split without a jump", f("to 675|dir l|wait 300"), ["Left", "Right"]),
        ("stop where it comes apart", f("to 675|dir 0|wait 400"), ["Saw", "Right"]),
        ("back down to where he came from", f("to 675|dir r|to 1150|dir 0|wait 300"), ["Saw"]),
        ("over both tops and wait on the way down", S2_OVER + f("wait 50|dir 0|wait 200"), ["TeethOut"]),
        ("across the gap and wait below the top", S2_OVER + f("dir r|wait 9|dir 0|wait 200"), ["TeethIn"]),
        ("over the top and on, down the other side", S2_OVER + f("dir l|wait 300"), ["Left"]),
        ("the mountain is gone, run for the door", S2_TOP + f("wait 190|dir l|wait 200"), ["Tile"]),
    ],
    "why": "In the reference he may stand anywhere on the far flank of the right mountain and is put down beside the door. Here both flanks bite when it sinks: after the hurry over the gap he has to go and stand on the point of the "
           "mountain, the place that has just come apart under him. The walk to the door afterwards looks like the reward and has a hole in it.",
    "decisions": [
        "UNKNOWN: whether the split needs the ground under his feet → by place only, on foot or in the air, over the whole height: nobody jumps over the line",
        "UNKNOWN: what the gap does to who stays in it → the saw, 1.3 s after the split at the earliest",
        "UNKNOWN: the other side of the picture → deadly like the first, both sides are open",
        "A1 was planned for the outer flank alone. Played, two jumps and then nothing at all were enough: the landing place on the inner flank was safe. With teeth on both sides he has to choose his place; he has about 1.5 s for it",
        "A row ends a little beside the top so that he is safe with both feet on the point; the outer one goes down to the edge of the room: no quiet corner beyond the door",
        "Second way in, left open on purpose: who leaps off the top to the left within the first second after it has begun to sink flies over the teeth and over the hole, straight to the door. Too early he lands on the teeth, too late in the hole",
        "The tiles go as soon as he is 24 pt before them, also high in the air, but not before the mountain sinks: nobody lands on a tile that is on its way out. Once a life; he can stop, look at the hole and jump. Two tiles and not one: over one of 48 a jump from the rim carried him past the door and out of the room, and a late leap off the mountain cleared it",
        "The top of the left mountain ends up at x 252: the door is wholly inside it, and its foot lies outside the room, so there is no quiet corner beside the door",
        "The teeth go in for good when their mountain is under the ground, otherwise they would be seen, and bite, in the open shaft",
    ],
}


# ---- 037·3 Mind Your Head ---------------------------------------------------------------------------------------------------------------
S3_F, S3_T = 576.0, 216.0                                   # the floor, the summit
S3_L, S3_SL, S3_SR, S3_R = 216.0, 576.0, 720.0, 1080.0      # foot, the summit's two edges, foot: 45 degrees, 360 high
S3_GAP = 112.0       # the ceiling's solid edge above the ground; its teeth hang 17 further down, so 95 are free
S3_WARN = 0.94       # so long the picture trembles before something happens (measured, both times)
S3_1, S3_2, S3_3 = 1008.0, 666.0, 456.0      # the three places: 72 up the climb, 54 onto the summit (as measured), 120 down the far side


def S3_warn(time=S3_WARN, **kw):
    return dict({"to": v(0, 0), "time": time, "tremble": 2.0}, **kw)


def S3_to(dy, **kw):
    return dict({"to": v(0, dy), "speed": V}, **kw)


def S3_face(name, a, b):
    """Teeth along a slanted face of the ceiling; they ride on it."""
    return trap(name, "hidden_spikes", {"slant": [a, b], "ceiling": True, "up_at_start": True, "up_time": -1.0, "visual_hazard": True, "rides_on": Path("../Ceiling")})


def S3_under(name, up, **kw):
    """Teeth under the summit's block, out only when it has landed."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(552, S3_T - 96), "count": 8, "ceiling": True, "pop_time": 0.07, "up_time": up, "retract_time": 0.07,
                                             "rides_on": Path("../Block")}, **kw))


S3_LAND = S3_WARN + 72 / V + 0.07
S3_Y = S3_F - S3_GAP                         # the lowest edge of the ceiling, over the feet of the mountain
S3_CEILING = [
    [(-104, -240), (560, -240), (560, S3_T - 96), (S3_L, S3_Y), (S3_L - 16, S3_Y), (-104, S3_Y - 304)],
    [(560, -240), (736, -240), (736, S3_T - 96), (560, S3_T - 96)],
    [(736, -240), (1400, -240), (1400, S3_Y - 304), (S3_R + 16, S3_Y), (S3_R, S3_Y), (736, S3_T - 96)],
]
S3_BLOCK = [[(552, -240), (744, -240), (744, S3_T - 96), (552, S3_T - 96)]]      # over the summit; it goes with the ceiling and falls by itself, too

S3_BACK = f("dir l|to 1008|dir 0|wait 12|dir r|to 1150|dir 0")
S3_FLOOR = S3_BACK + f("wait 185")
S3_OVER = S3_FLOOR + f("dir l|to 456|dir 0")
S3_SOLUTION = S3_OVER + f("wait 125|dir l|clear 400")

STAGE3 = {
    "spawn": v(1188, S3_F), "kill_y": KILL_Y, "props": props(S3_F, open_sides=True),
    "solids": [r(0, S3_F, 1296, 144)],
    "slopes": [[(S3_L, S3_F), (S3_SL, S3_T), (S3_SR, S3_T), (S3_R, S3_F)]],
    "nodes": [
        trap("Ceiling", "moving_block", {"polys": S3_CEILING, "stone": False, "crush": True, "trigger_rect": left_of(S3_1 + 6, 390, 120),
             "steps": [S3_warn(), S3_to(96), S3_to(0, wait=0.68), S3_warn(0.45, wait=0.15), S3_to(96), S3_to(0, wait=0.3)]}),
        S3_face("FaceTeeth1", (744, S3_T - S3_GAP + 24), (S3_R, S3_Y)),
        S3_face("FaceTeeth2", (S3_L, S3_Y), (552, S3_T - S3_GAP + 24)),
        trap("Block", "moving_block", {"polys": S3_BLOCK, "stone": False, "crush": True, "carrier": Path("../Ceiling"), "trigger_rect": left_of(S3_2 + 6, 120, 100),
              "steps": [S3_warn(), S3_to(72), S3_to(0, wait=0.77)],
              "switch_with": Path("../Third"), "switch_signal": Sn("triggered"), "switch_steps": [S3_warn(), S3_to(72), S3_to(0, wait=1.2)]}),
        S3_under("BlockTeeth1", 0.6, cancel_with=Path("../Third"), **follow("Block", S3_LAND)),
        S3_under("BlockTeeth2", 1.0, **follow("Third", S3_LAND)),
        block("Third", r(384, 900, 48, 48), solid=False, trigger_rect=left_of(S3_3 + 4, 230, 110),        # the third place's clock; never in the picture
              steps=[{"to": v(0, 0), "time": S3_WARN}, {"to": v(0, 0), "time": 1.1}, {"to": v(0, 0), "time": 0.1}]),
        trap("SlopeTeeth", "hidden_spikes", dict({"slant": [(S3_L + 24, S3_F - 24), (384, S3_F - 168)], "visual_hazard": True, "pop_time": 0.08, "up_time": -1.0, "retract_time": 0.1,
             "retract_with": Path("../Third"), "retract_signal": Sn("step_started"), "retract_count": 3}, **follow("Third", 0.0, "step_started", 2))),
        ("exit", "Exit", {"position": v(96, S3_F)}),
    ],
    "def": d(mechanic="moving_block", solution=S3_SOLUTION, par=17.0, deaths=(5, 15),
             goal="Up, over, down, door. The ceiling has the same shape as the mountain. It must be a coincidence.",
             tags=["reading", "backtrack", "patience", "bait", "timing"]),
    "name": "Mind Your Head",
    "views": {"frames": [130, 610]},
    "map": [
        ("R1", "R37-3-1, -2, -4: past the foot of the climb the picture trembles, 0.94 s later the whole ceiling drops 96 at 300 pt/s and closes the tunnel, once a life; the summit is too far, he has to be back on the floor", ["Ceiling"], "RETAINED"),
        ("R2", "R37-3-7: the teeth on both slanted faces kill at any time, him who jumps on the slope too; the ceiling crushes with its bare edge as well", ["FaceTeeth1", "FaceTeeth2"], "RETAINED"),
        ("R3", "R37-3-5, -6: on the summit the same warning, then a block of its own drops 72 and grows teeth when it has landed; here he has to go on, over the edge", ["Block", "BlockTeeth1"], "RETAINED"),
        ("R4", "R37-3-7, -8: the side of the picture he comes from is open and kills; the door is real", ["@terrain", "@exit"], "RETAINED"),
        ("A1", "A37-3-1: 120 down the far side the picture trembles a third time: teeth come out of the ground in front of him, down to the foot, and the block falls on the summit behind him again; he has to stand still, about 2 s", ["Third", "SlopeTeeth", "BlockTeeth2"], "ADDED"),
        ("A2", "A37-3-2: the ceiling goes up, the picture trembles again, only half as long, and it comes down a second time and lies 0.3 s; who follows it up at once is caught on the climb", ["Ceiling"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 300"], ["Ceiling"]),
        ("stand still at the first warning", f("dir l|to 1008|dir 0|wait 150"), ["Ceiling"]),
        ("run back out of the picture", f("dir l|to 1008|dir 0|wait 12|dir r|wait 150"), ["Ceiling"]),
        ("up again as soon as it opens", S3_BACK + f("wait 88|dir l|wait 200"), ["Ceiling"]),
        ("stand still on the summit", S3_FLOOR + f("dir l|to 650|dir 0|wait 120"), ["Block"]),
        ("run on at the third warning", S3_FLOOR + f("dir l|wait 300"), ["Block", "Third", "SlopeTeeth"]),
        ("run back at the third warning", S3_OVER + f("wait 18|dir r|wait 120"), ["Block", "Third"]),
    ],
    "why": "In the reference two warnings are the whole stage, and behind the summit he walks to the door. Ours asks the same question three times and wants another answer each time: back, on, stand still. "
           "And the ceiling, once it has opened, is not done yet.",
    "decisions": [
        "UNKNOWN: whether the ceiling's bare face over the floor kills → it crushes him against the floor like every other part of it; he is clear of it from x 1130 on, 50 past the foot",
        "UNKNOWN: whether the pocket under the lowered ceiling's middle is safe → there is no pocket here: the summit's block goes down with the ceiling and the tunnel is shut from foot to foot; nobody could have reached it in time, in neither of the two drops",
        "UNKNOWN: whether going back saves him from the summit's block too → yes, if he turns at once; the block then has had its turn and he can cross",
        "UNKNOWN: whether the summit's block falls a second time → not by itself; with us the third place calls it",
        "UNKNOWN: whether the other side of the picture is open → it is, but the door stands in front of it",
        "The first place is 72 past the foot, not 102: our Nib is wider and has to go further out of the ceiling's way; at 102 he could run on for 0.25 s before he turned round, now for 0.3 s; stopping at once he has 0.5 s to think, as in the reference",
        "The block is 192 wide, not 240: it meets the ceiling's slanted faces without lying over their teeth; safe from it he is 36 past the edge (reference 31)",
        "The second drop comes in every life, not only for him who is close behind: he who waits on the floor sees it and learns it without dying. It has a warning of its own, 0.45 s",
        "He who runs from the second place to the third without a stop calls the block back in the middle of its fall: it goes up while the picture trembles and falls again",
        "The teeth on the far side begin 72 below the third place and stay out 1.1 s: at a run he is in the middle of them when they come, and he cannot reach the foot before",
    ],
}


# ---- 037·4 Rolling Hills ----------------------------------------------------------------------------------------------------------------
S4_T = 528.0         # the floor
S4_H = 80.0          # a hill: twice as wide as high, 45 degrees
S4_A, S4_B, S4_C, S4_D = 72.0, 304.0, 552.0, 800.0      # the left foot of each hill, in the order he meets them
S4_DART = 72.0       # hill A, back over the start, 480 pt/s
S4_SLIDE = 96.0      # hill B, 300 pt/s, 0.49 s after the feint
S4_BACK = 192.0      # hill C comes back past its own place, as far as into hill D
S4_REST = 0.43       # ... after so long a rest (measured: the time until it sinks)
S4_GROW = 240.0      # hill D: so much higher, and each foot so much farther out, 150 pt/s
S4_DOOR = 1204.0
S4_ROW = S4_B + 48.0  # the teeth under hill B, 4 of 24: they reach 16 under its foot after the slide
S4_PULL = S4_ROW + 96 - S4_B      # so far hill C has gone back when its foot leaves the row: from there on the row comes along


def S4_tri(x, h=S4_H):
    return [(x, S4_T), (x + h, S4_T - h), (x + 2 * h, S4_T)]


def S4_hill(name, x, steps, **kw):
    return trap(name, "moving_block", dict({"polys": [S4_tri(x)], "stone": False, "crush": False, "carry_x": False, "steps": steps}, **kw))


def S4_teeth(name, x, n, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, S4_T - 12), "count": n, "up_time": -1.0}, **kw))


S4_FEINT = {"polys": [S4_tri(S4_C - 23, S4_H + 23)], "time": 0.07}
S4_OVER_A = f("to 122|jump 20|grounded")
S4_OVER_B = S4_OVER_A + f("to 366|jump 20|grounded")
S4_SOLUTION = S4_OVER_B + f("dir 0|wait 20|dir r|clear 500")

STAGE4 = {
    "spawn": v(48, S4_T), "kill_y": KILL_Y, "props": props(S4_T, open_sides=True),
    "solids": [r(0, S4_T, 1296, 720 - S4_T)],
    "nodes": [
        S4_hill("HillA", S4_A, [{"to": v(-S4_DART, 0), "speed": 480.0}], trigger_rect=right_of(S4_A + 54, 300, 228)),
        S4_teeth("TeethA", S4_A + 80, 3, up_at_start=True),
        S4_hill("HillC", S4_C, [
            S4_FEINT, {"polys": [S4_tri(S4_C)], "wait": 0.18, "time": 0.07},
            {"hold": 0, "to": v(S4_B - S4_C, 0), "speed": V},
            {"wait": S4_REST, "to": v(S4_BACK, 0), "speed": V},
            {"to": v(S4_BACK, S4_H), "speed": V, "hide": True}],
            trigger_rect=right_of(S4_B + 3, 300, 228), hold_triggers=[right_of(S4_B + 170, 300, 228, 200)]),
        S4_hill("HillB", S4_B, [{"to": v(-S4_SLIDE, 0), "speed": V}], **follow("HillC", 0.49)),
        S4_teeth("TeethB", S4_ROW, 4, up_at_start=True, rides_on=Path("../Heel")),
        block("Heel", r(S4_ROW, 800, 96, 24), solid=False,
              steps=[{"to": v(S4_BACK + S4_C - S4_B - S4_PULL, 0), "speed": V}, {"to": v(S4_BACK + S4_C - S4_B - S4_PULL, 16), "time": 0.07}],
              **follow("HillC", S4_REST + S4_PULL / V, "step_started", 4)),
        S4_hill("HillD", S4_D, [{"polys": [S4_tri(S4_D - S4_GROW, S4_H + S4_GROW)], "time": S4_GROW / 150}], trigger_rect=right_of(S4_D - 54, 200, 328)),
        S4_teeth("TeethD", 1224, 3, trigger_rect=r(1224, 200, 72, 328)),
        ("exit", "Exit", {"position": v(S4_DOOR, S4_T)}),
    ],
    "def": d(mechanic="moving_block", solution=S4_SOLUTION, par=8.5, deaths=(4, 15),
             goal="Four hills and a door. Hills stay where they are.", tags=["momentum", "bait", "reading", "timing"]),
    "name": "Rolling Hills",
    "views": {"frames": [144, 330]},
    "map": [
        ("R1", "R37-4-1: near the top of the first hill the hill darts back from under him and bares three teeth at its far foot", ["HillA", "TeethA"], "RETAINED"),
        ("R2", "R37-4-2: with his first step onto the second hill the third one, far ahead, swells for a moment: a feint", ["HillC"], "RETAINED"),
        ("R3", "R37-4-3: 0.49 s later it is the second hill that slides away under him, over a row of teeth", ["HillB", "TeethB"], "RETAINED"),
        ("R4", "R37-4-4, -6: once he is over the teeth the third hill runs at him, lifts him and passes below him; a hill never kills", ["HillC"], "RETAINED"),
        ("R5", "R37-4-5: in front of the last hill it grows, from 80 to 320 high, lifts him and half covers the door", ["HillD"], "RETAINED"),
        ("R6", "R37-4-7, -8, -9: only the teeth and the open sides kill, the door is real, every life starts from nothing", ["TeethA", "TeethB", "@terrain", "@exit"], "RETAINED"),
        ("A1", "A37-4-1: the third hill does not sink where it stops: it comes back once, and brings the teeth of the second hill along at its heel", ["HillC", "Heel", "TeethB"], "ADDED"),
        ("A2", "A37-4-2: the ground behind the door is no landing place: over it a row of teeth comes up", ["TeethD"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", f("dir r|wait 300"), ["HillA"]),
        ("onto the second hill, and rest on its top", S4_OVER_A + f("to 380|dir 0|wait 120"), ["HillC", "HillB"]),
        ("jump off its foot at the feint", S4_OVER_A + f("to 312|jump 20|grounded|wait 60"), ["HillC", "HillB"]),
        ("stay calm and wait until the third hill is gone", S4_OVER_B + f("dir 0|wait 300"), ["HillC", "Heel"]),
        ("walk on a little and wait there", S4_OVER_B + f("to 650|dir 0|wait 300"), ["HillC", "Heel"]),
        ("jump from the last slope over the door", S4_OVER_B + f("dir 0|wait 20|to 1120|jump 20|dir r|wait 60"), ["HillD", "TeethD"]),
        ("jump all the way", f("dir r") + f("jump 5|grounded") * 20, ["TeethD"]),
    ],
    "why": "In the reference he may stand between the hills as long as he likes, and once the third hill has passed below him the stage is over but for a climb. Ours teaches the same calm (a hill never kills), and then the hill comes back "
           "with the teeth at its heel: he who waits for it to sink is caught, he who goes on is not. The last slope invites a big jump over the door; the way in is to walk down.",
    "decisions": [
        "UNKNOWN: whether the second hill slides by the clock or at a second place → by the clock, 0.49 s after the feint, also when he has stepped back",
        "UNKNOWN: what starts the third hill → his place, once he is over the teeth (x 474), in the air too; he who never gets that far is left alone",
        "UNKNOWN: what makes the third hill sink → it does not sink there: 0.43 s after it has stopped (the measured rest) it comes back 440 pt, once, whatever he does, and sinks inside the last hill",
        "The teeth come along as soon as the hill's foot has left them, at its speed, in full view behind it. Ways out: be on the last hill in time, or jump over them when the hill has passed",
        "Six teeth of 16 in the reference are four of 24 here (96 wide, as measured); the first row is three of 24, so the first hill darts 72, not 48",
        "Standing in front of the four teeth he is not lost: from the new slope of the second hill a jump goes over them",
        "The last hill grows 1.6 s, not 1.75: its top (y 208) stays in the picture, and its foot ends in the middle of the door",
        "UNKNOWN: whether the door takes him from the side of the slope → yes: he who walks down is in",
        "Both sides are open and kill, as the right one does in the reference",
    ],
}


# ---- 037·5 There Goes the Door -----------------------------------------------------------------------------------------------------
# Floor line, left to right: 45° everywhere but the two ends and the short bottom of the third valley. The ceiling over it is the same line S5_H higher
# and fits into it like a second set of teeth. He starts at the right, runs left, and has to come all the way back.
S5_H = 192.0
S5_FLOOR = [(0, 480), (96, 480), (168, 408), (264, 504), (360, 408), (504, 552), (648, 408), (744, 504), (792, 504), (888, 408), (1008, 528), (1128, 408),
            (1200, 480), (1296, 480)]
S5_FIRST, S5_LAST = 168.0, 1128.0      # the peak before the first door, the peak before the second one
S5_PIT = 744.0                         # the bottom of the third valley: 48 wide, two teeth
S5_DOOR, S5_HOME = 48.0, 1248.0
S5_ROOF = 480 - S5_H                   # the ceiling over the spawn, which stays
S5_CORNER = 1056.0                     # where the last tooth's face runs into it
S5_FACE = 288.0                        # so far that face goes on, up and outward, behind it
# The ceiling: the place that starts it, its speed as measured for the first half, a rest as if that were all, the second half twice as fast.
S5_START, S5_PRESS, S5_REST, S5_FAST = 528.0, 51.0, 1.0, 100.0


def s5_floor():
    """The ground under the line, one convex piece per stretch."""
    return [ramp(*a, *b) for a, b in zip(S5_FLOOR, S5_FLOOR[1:]) if a[1] != b[1]]


def s5_ceiling():
    """The same line S5_H higher, up to the last valley; from there it goes on rising over the last peak into the ceiling that stays."""
    line = [(x, y - S5_H) for x, y in S5_FLOOR if x < S5_LAST]
    line.append((line[-1][0] + S5_FACE, line[-1][1] - S5_FACE))
    return [[(a[0], -240), (b[0], -240), b, a] for a, b in zip(line, line[1:])]


def s5_from(x):
    """A zone that a Nib going right enters when his centre passes x, at any height he can reach."""
    return r(x + 7, 96, 1296 - x - 7, 624)


S5_BACK = f("dir l|to 175|dir r")                              # to the first peak: the door goes; and round
S5_RUN = S5_BACK + f("to 330|hop 12|to 560|hop 12")            # over the second and the third peak
S5_OVER = S5_RUN + f("to 715|hop 12")                          # over the teeth

STAGE5 = {
    "spawn": v(S5_HOME, 480), "kill_y": KILL_Y, "props": props(480, open_sides=True),
    "solids": [r(S5_CORNER, 0, 1296 - S5_CORNER, S5_ROOF), r(0, 480, 96, 240), r(S5_PIT, 504, 48, 216), r(1200, 480, 96, 240)],
    "slopes": s5_floor(),
    "nodes": [
        trap("Teeth", "hidden_spikes", {"spikes_pos": v(S5_PIT, 492), "count": 2, "up_time": -1.0, "trigger_rect": s5_from(560), "armed_by": Path("../Exit")}),
        trap("Ceiling", "moving_block", {"polys": s5_ceiling(), "stone": False, "trigger_rect": s5_from(S5_START), "armed_by": Path("../Exit"), "steps": [
            {"to": v(0, S5_H / 2), "speed": S5_PRESS},
            {"wait": S5_REST, "to": v(0, S5_H), "speed": S5_FAST}]}),
        trap("Exit", "moving_exit", {"anchors": [v(S5_DOOR, 480), v(S5_HOME, 480)], "triggers": [r(0, 96, S5_FIRST + 10 - 7, 624)],
                                     "hop_vanish": Raw("Array[Vector3]([Vector3(0.2, 0.2, 0.2)])")}),
    ],
    "def": d(mechanic="moving_exit", solution=S5_OVER + f("wait 5|hop 12|wait 5|hop 12|wait 5|hop 12|clear 400"), par=15.5, deaths=(3, 8),
             goal="It is a short walk to the door. Both times.", tags=["backtrack", "bait", "exit", "pressure"]),
    "name": "There Goes the Door",
    "map": [
        ("R1", "R37-5-1: five peaks, four valleys, all 45°, under a ceiling of the same shape; on the way out nothing happens at all", ["@terrain"], "RETAINED"),
        ("R2", "R37-5-2: ten points before the last peak the door shrinks away in 0.2 s, 130 pt from him", ["Exit"], "RETAINED"),
        ("R3", "R37-5-3, -5: 0.2 s later it grows again exactly where he started, and that one is real", ["Exit"], "RETAINED"),
        ("R4", "R37-5-4: once the door has moved, the whole ceiling comes down at 51 pt/s and shuts the corridor; whoever only walks is too slow, whoever hops is not", ["Ceiling"], "RETAINED"),
        ("R5", "R37-5-6: both sides of the room are open, and leaving it kills", ["@terrain"], "RETAINED"),
        ("A1", "A37-5-1: in the third valley, plain ground on the way out, two teeth come up on the way back: here he may not land, he has to walk down first and jump from the slope", ["Teeth"], "ADDED"),
        ("A2", "A37-5-2: half way down the ceiling stops for a second, as if that were all; then it comes on twice as fast", ["Ceiling"], "ADDED"),
    ],
    "wrong": [
        ("on through the open side after the door that has gone", f("dir l|wait 500"), ["Exit"]),
        ("only walk on the way back", S5_BACK + f("to 715|hop 12|wait 400"), ["Ceiling", "Teeth"]),
        ("land in the third valley as in the others", S5_RUN + f("to 660|hop 12|wait 120"), ["Teeth"]),
        ("walk through the third valley", S5_RUN + f("wait 120"), ["Teeth"]),
        ("take the rest of the ceiling for its end", S5_OVER + f("to 950|dir 0|wait 300"), ["Ceiling"]),
        ("run from the ceiling, back to the first end", S5_BACK + f("to 540|dir l|to 48|dir 0|wait 400"), ["Ceiling"]),
        ("hop on past the second door", S5_OVER + f("wait 5|hop 12|wait 5|hop 12|wait 5|hop 12|to 1150|jump 12|wait 90"), ["Exit"]),
    ],
    "views": {"frames": [412, 585], "captions": ["1 · Player view at rest (frame 0): a zigzag floor under a zigzag ceiling, the door at the other end",
        "2 · 6.87 s (frame 412): he has reached the last peak; the door has gone and stands where he started",
        "3 · 9.75 s (frame 585): on the way back; the ceiling is on its way down, two teeth stand in the third valley"]},
    "why": "In the reference the way back asks for one thing, speed, and whoever keeps tapping Jump has it. Ours asks once for a step instead of a hop, and stops the ceiling just when he starts to count on its pace.",
    "decisions": [
        "UNKNOWN: whether place or clock starts the ceiling -> place (x 528 on the way back, only after the door has moved): everybody gets the same time, and one who stands at the far end thinking is not punished for a thing he has not seen",
        "UNKNOWN: whether the ceiling kills or only blocks -> it kills: caught between it and the floor he is crushed at once",
        "Nobody can be shut in alive: at the first end the ceiling comes down as far as the floor too (in the reference a chamber stays open there); the only room left is the one with the door, and the open side beside it",
        "UNKNOWN: whether the other side of the room kills as well -> yes, both sides are open",
        "192 pt high instead of 152 and valleys of three depths (96, 144, 120), so that there is room to hop and no two hops are the same; the third valley has a flat bottom of 48 for the teeth, and the ceiling has a flat tooth to match",
        "The teeth come up at x 560 going right: 0.7 s before the last moment to change his step",
        "The ceiling starts earlier than in the reference (600 pt before the last peak instead of 340), because it rests for a second and the teeth cost him a step: 3.25 s until it has him, about 2.8 s for a run with hops, 3.4 s for a walk",
        "The way out is free, 6 s; he learns the slopes there, and that hopping is the faster way",
    ],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
