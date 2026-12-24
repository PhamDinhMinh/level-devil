# Level 035 · Pushing Luck (D6). Batch 08 — built without a stop at the design gate (owner, 2026-12-23), not in production.
# Research: docs/research/batch08_l35_measured.md (authoritative). The level's idea: blocks and pillars that do not kill; they push him to where he dies.
# Rooms are ours: mirrored, with other distances. Speeds, times and trigger distances are the measured ones unless a line says otherwise.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Pushing Luck",
    "reference": "reference L35",
    "goal": "Nothing here bites. It only pushes.",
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
# ---- 035·1 Side Step -------------------------------------------------------------------------------------------------------------------
S1_G = 480.0
S1_BAND = (240, 240)
S1_UP = -144.0        # the pillars stand 144 out of the floor
S1_SIDE = 96.0        # one step of the pillars, and the width of a ledge
S1_BEAT = 1.0
S1_MOVE = 0.32        # 96 pt at 300 pt/s
S1_JERK = (12.0, 0.04, 0.08)   # the feint: 12 pt at the speed of a real step, back at half of it


def S1_clock(*moves):
    """Steps from moments: (start, offset, seconds of the move)."""
    out, t = [], 0.0
    for at, to, sec in moves:
        out.append({"wait": round(at - t, 3), "to": to, "time": sec})
        t = at + sec
    return out


def S1_dance(near):
    """Both pillars run through the same beats, so they never drift; the near one lets the first real step and the bait pass."""
    a, b = v(0, S1_UP), v(S1_SIDE, S1_UP)        # far pillar: its place far from the gap, its place at the gap
    if near:
        a, b = v(-S1_SIDE, S1_UP), v(0, S1_UP)   # near pillar: its place at the gap, its place far from it
    home = b if near else a
    j, out, back = S1_JERK
    jerk = v((-S1_SIDE if near else 0.0) + j, S1_UP)
    return S1_clock((0.0, home, S1_MOVE), (0.98, b, S1_MOVE), (1.98, a, S1_MOVE), (2.98, b, S1_MOVE), (3.98, a, S1_MOVE),
                    (4.98, jerk, out), (4.98 + out, a, back), (5.98, b, S1_MOVE), (6.98, home, S1_MOVE))


S1_FIRE = dict(start_hidden=True, trigger_rect=left_of(709, *S1_BAND))

S1_OVER = f("to 752|jump 2|to 634|dir 0|grounded")
S1_NEAR = f("to 686|jump 2|to 798|dir 0|grounded")      # far ledge → near ledge
S1_FAR = f("to 754|jump 2|to 642|dir 0|grounded")       # near ledge → far ledge
S1_HOPS = S1_OVER + f("wait 14") + S1_NEAR + f("wait 16") + S1_FAR + f("wait 16") + S1_NEAR + f("wait 16") + S1_FAR
S1_STAY = S1_HOPS + f("wait 76") + S1_NEAR
S1_CLOSED = S1_STAY + f("wait 255")
S1_SOLUTION = S1_CLOSED + f("to 268|jump 2|dir l|clear 200")

STAGE1 = {
    "spawn": v(1176, S1_G), "kill_y": KILL_Y, "props": props(S1_G, open_sides=True),
    "solids": [r(0, S1_G, 192, D), r(240, S1_G, 360, D), r(744, S1_G, 552, D)],
    "nodes": [
        block("Far", r(552, S1_G, 48, 144), steps=S1_dance(False) + [{"wait": 2.68, "to": v(0, 0), "speed": 690.0, "hide": True}], **S1_FIRE),
        block("Near", r(840, S1_G, 48, 144), hold_triggers=[left_of(712, *S1_BAND, w=700)], hold_in_turn=True,
              steps=S1_dance(True) + [{"wait": 2.85, "to": v(0, S1_UP), "time": 0.02}, {"hold": 0, "to": v(-600, S1_UP), "speed": 235.0}], **S1_FIRE),
        block("Ledge", r(552, S1_G, 144, D), carry_x=False, crush=True, steps=[{"to": v(-S1_SIDE, 0), "speed": 450.0}, {"wait": 1.79, "to": v(48, 0), "speed": 200.0}],
              **follow("Far", 1.68, "step_started", 9)),
        tile("DoorPit", 192, -48, trigger_rect=left_of(336, *S1_BAND)),
        ("exit", "Exit", {"position": v(108, S1_G)}),
    ],
    "def": d(difficulty=5, mechanic="moving_block", solution=S1_SOLUTION, par=20.0, deaths=(6, 20),
             goal="One small gap, and nothing in this room can hurt him. It only wants to get past.",
             tags=["pressure", "timing", "bait", "push", "patience"]),
    "name": "Side Step",
    "views": {"frames": [150, 420]},
    "map": [
        ("R1", "R35-1-1: his jump over the gap makes two pillars rise, one behind each ledge, too tall to jump", ["Far", "Near"], "RETAINED"),
        ("R2", "R35-1-2, -3, -11: from then on a clock slides them to and fro, one step a second in 0.32 s, whatever he does; each step sweeps one of the two ledges", ["Far", "Near"], "RETAINED"),
        ("R3", "R35-1-7, -8, -9, -10: a pillar pushes and blocks, it does not kill; the gap does, and so does the edge of the picture", ["Far", "Near", "@terrain"], "RETAINED"),
        ("R4", "R35-1-4, -5: the bait: at the last step only the far pillar goes aside, the way to the door seems free, and one second later that ledge falls away", ["Far", "Ledge"], "RETAINED"),
        ("R5", "R35-1-6: who stays on the near ledge sees the far pillar sink and the ground come back", ["Far", "Ledge"], "RETAINED"),
        ("A1", "A35-1-1: one beat, after the fourth step, is a feint: both pillars jerk 12 pt and go back; who hops by the rhythm meets the pillar that has stayed at the gap", ["Far", "Near"], "ADDED"),
        ("A2", "A35-1-2: the pillar that stayed behind sets off after him once he walks to the door, a little slower than he is, and the floor opens once more in front of the door", ["Near", "DoorPit"], "ADDED"),
    ],
    "wrong": [
        ("over the gap and stand", S1_OVER + ["wait 200"], ["Far"]),
        ("one hop back and stand", S1_OVER + f("wait 14") + S1_NEAR + ["wait 200"], ["Near"]),
        ("hop at the feint", S1_HOPS + f("wait 20") + S1_NEAR + ["wait 100"], ["Near"]),
        ("take the free ledge", S1_STAY + f("wait 40") + S1_FAR + ["wait 200"], ["Ledge"]),
        ("walk to the door without looking", S1_CLOSED + f("dir l|wait 300"), ["DoorPit"]),
        ("stop in front of the last gap", S1_CLOSED + f("to 262|dir 0|wait 200"), ["Near", "DoorPit"]),
    ],
    "why": "In the reference five hops in an even rhythm are enough, and once the pillar has sunk the room is empty. Ours breaks the rhythm once, so that he has to look at the pillars and not count, "
           "and the pillar he has forgotten behind him takes part in the last walk.",
    "decisions": [
        "UNKNOWN: what a pillar does to a Nib over whom it rises → it cannot happen: they rise when he is over the gap, and he is not at either place before they stand",
        "UNKNOWN: whether he can outrun the far pillar → no, it stands in full height before he has crossed the ledge",
        "UNKNOWN: whether the rise wants a jump or a place → the place, 35 pt into the gap (reference 35), once a life; walking into the gap sets it off too",
        "UNKNOWN: what a pillar does to a Nib outside the pair → there is no way out of the pair until the far one has sunk",
        "The gap shuts completely (reference: to its old 48): the last walk looks like an empty floor, and the pillar behind him has a floor to go on",
        "The ground that comes back kills whoever is still falling in the gap; without that he would be held between the two walls",
        "The feint is the fifth beat: he is on the far ledge, has hopped four times in time, and staying is right; the next real step comes one second later",
        "The chase starts by place, but not before the far pillar has sunk; whoever waits on the near ledge has all the time he wants",
    ],
}

# ---- 035·2 ----
S2_F = 432.0        # the floor; it is 72 thick, with nothing under it
S2_H = 72.0
S2_MID = [(816.0, 240.0), (504.0, 264.0), (240.0, 216.0)]      # the three middle pieces (x, width), in his order
S2_REST = 0.25      # A1: how long the block stands at the far end before it comes back
S2_STAND = 0.5      # the door block stands this long at the edge: a jump from the last moment before the push is over by then (measured: 0.1)
S2_FLIP = 800.0     # his centre passes this in the jump over the second gap: from now on the blocks go the other way


def s2_lap(way, back=False):
    """One lap of 2 s (the last pause is a little shorter: every step takes one frame more): up, stop, across, stop, down, nothing. back = it comes home the same way before it sinks (A1)."""
    way, t = float(way), abs(way) / 600.0
    up, across = v(0, -48), v(way, -48)
    lap = [{"to": up, "speed": V, "transient": True}, {"wait": 0.42, "to": across, "speed": 600.0, "transient": True}]
    if back:
        lap += [{"wait": S2_REST, "to": up, "speed": 600.0, "transient": True}, {"wait": 0.15, "to": v(0, 0), "speed": V, "hide": True}]
        return lap + [{"wait": 1.95 - 0.16 - 0.42 - 2 * t - S2_REST - 0.15 - 0.16, "to": v(0, 0), "snap": True}]
    return lap + [{"wait": 0.59 - t, "to": v(way, 0), "speed": V, "hide": True}, {"wait": 0.62, "to": v(0, 0), "snap": True}]


def s2_sweeper(name, piece, side, back=False, **kw):
    """A block of 48 that rises at one end of a middle piece (side -1 = left) and goes to the other end, for ever."""
    x, w = S2_MID[piece]
    at = x if side < 0 else x + w - 48
    return block(name, r(at, S2_F, 48, 48), start_hidden=True, carry_x=False, push_gap=5.0, loop=True, steps=s2_lap(-side * (w - 48), back), **kw)


S2_ONCE = dict(follow("Clock", 0.0, "tick"), loop_until=Path("../Left1"))
S2_THEN = dict(trigger_rect=left_of(S2_FLIP, 200, 520, S2_FLIP - 12), trigger_delay=1.0)
S2_FIRST = f("wait 84|to 1112|jump 3|dir l|grounded|to 838|dir 0")                # behind the block of the first piece, where it rose
S2_SECOND = f("wait 72|to 832|jump 3|to 734|dir 0|grounded")                 # at once where he lands: this end is now where the block rises
S2_THIRD = f("wait 100|to 512|jump 3|dir l|grounded")
S2_DOOR = f("to 248|jump 3|dir l|grounded")
S2_BACK = f("dir r|to 150|jump 3|dir r|grounded|dir 0")
S2_SOLUTION = S2_FIRST + S2_SECOND + S2_THIRD + S2_DOOR + S2_BACK + f("wait 24|to 248|jump 3|dir l|grounded|dir 0|clear 200")

STAGE2 = {
    "spawn": v(1200, S2_F), "kill_y": KILL_Y, "props": props(S2_F, open_sides=True),
    "solids": [r(1104, S2_F, 192, S2_H)] + [r(x, S2_F, w, S2_H) for x, w in S2_MID] + [r(0, S2_F, 192, S2_H)],
    "nodes": [
        trap("Clock", "beat", {"first": 1.0, "period": 2.0, "shake": 0.0}),
        s2_sweeper("Right1", 0, -1, **S2_ONCE), s2_sweeper("Right2", 1, -1, **S2_ONCE), s2_sweeper("Right3", 2, -1, back=True, **S2_ONCE),
        s2_sweeper("Left1", 0, 1, **S2_THEN), s2_sweeper("Left2", 1, 1, **S2_THEN), s2_sweeper("Left3", 2, 1, back=True, **S2_THEN),
        block("DoorBlock", r(48, S2_F, 48, S2_H), start_hidden=True, carry_x=False, push_gap=5.0, trigger_rect=left_of(218, 200, 520, 206), zone_require="airborne",
              steps=[{"to": v(0, -S2_H), "speed": V, "transient": True}, {"wait": 0.23, "to": v(96, -S2_H), "speed": 475.0, "transient": True}, {"wait": S2_STAND, "to": v(96, 0), "speed": 430.0, "hide": True}]),
        block("Helper", r(168, S2_F, 24, 24), start_hidden=True, carry_x=False, push_gap=5.0, hold_in_turn=True, hold_require="grounded",
              hold_triggers=[r(240, 300, 216, S2_F - 300 + 4), r(0, 300, 144, S2_F - 300 + 4)],
              steps=[{"hold": 0, "to": v(0, 0), "snap": True, "transient": True}, {"hold": 1, "to": v(0, -24), "speed": V, "transient": True}, {"wait": 0.1, "to": v(-84, -24), "speed": 300.0, "transient": True},
                     {"wait": 0.3, "to": v(-84, 0), "speed": V, "hide": True}], **follow("DoorBlock")),
        ("exit", "Exit", {"position": v(72, S2_F)}),
    ],
    "def": d(mechanic="moving_block", solution=S2_SOLUTION, par=14.5, deaths=(6, 18), goal="Five pieces of floor, four small gaps. Somebody is sweeping.",
             tags=["push", "timing", "bait", "reading"]),
    "name": "Sweepers",
    "map": [
        ("R1", "R35-2-1, -4, -5, -6, -7: every 2 s a block rises at one end of each middle piece, stands, slides to the other end and sinks; it lifts him, stands in his way and pushes him into the gap, and hurts nobody", ["Clock", "Right1", "Right2", "Right3"], "RETAINED"),
        ("R2", "R35-2-2, -3: in his jump to the second piece the lap that runs becomes the last; 1 s later the blocks rise at the other end and go the other way, for the rest of the life", ["Left1", "Left2", "Left3"], "RETAINED"),
        ("R3", "R35-2-8, -9: over the last gap a higher block comes from behind the door and sweeps the door's piece once: back over the gap, and then come again", ["DoorBlock"], "RETAINED"),
        ("R4", "R35-2-10, -11: the bottom and the sides of the picture kill, the door is real", ["@terrain", "@exit"], "RETAINED"),
        ("A1", "A35-2-1: on the third middle piece the block comes back the same way before it sinks", ["Right3", "Left3"], "ADDED"),
        ("A2", "A35-2-2: on his second visit a small block comes up behind him and shoves him to the door: this one helps", ["Helper"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 200"], []),
        ("stand on the first piece", f("wait 84|to 1112|jump 3|dir l|grounded|to 948|dir 0|wait 200"), ["Right1"]),
        ("run on over the second piece", S2_FIRST + f("wait 72|to 832|jump 3|dir l|grounded|to 512|jump 3|dir l|wait 100"), ["Left3"]),
        ("rest where the second piece begins to push", S2_FIRST + S2_SECOND[:-3] + f("to 700|dir 0|wait 300"), ["Left2"]),
        ("stay behind the passed block of the third piece", S2_FIRST + S2_SECOND + S2_THIRD + f("to 420|dir 0|wait 300"), ["Left3"]),
        ("wait before the door", S2_FIRST + S2_SECOND + S2_THIRD + S2_DOOR + f("dir 0|wait 200"), ["DoorBlock"]),
        ("jump against the high block", S2_FIRST + S2_SECOND + S2_THIRD + S2_DOOR + f("wait 12|jump 3|dir l|wait 200"), ["DoorBlock"]),
        ("walk to the door through the high block", S2_FIRST + S2_SECOND + S2_THIRD + S2_DOOR + f("dir l|wait 200"), ["DoorBlock"]),
    ],
    "why": "In the reference the turn costs him nothing, for he is pushed the way he wants to go, and behind a passed block he may rest. Ours turns the first piece's lesson against him: "
           "the end that was safe there is the wrong one on the next, whoever runs on without looking jumps into a block, and on the last middle piece the block comes home, so nobody rests behind it.",
    "decisions": [
        "The turn comes in his jump over the second gap, not 40 pt behind the edge of the piece as measured: with ours at that place a run without a stop got over both pieces between two laps",
        "UNKNOWN: the turn's place and delay are measured only together → 1.0 s, as before the first lap",
        "The door block stands 0.5 s at the edge, not 0.1: else a jump against it, held on, came down behind it, and he need not go back",
        "UNKNOWN: the height of the door block, 72 to 75 → 72: too high for a jump from the floor (57)",
        "UNKNOWN: whether the right side of the picture kills → both sides do",
        "A block leaves 5 pt between itself and him, so that he falls at the end of the piece instead of hanging on its edge",
        "The pause at the end of a lap is a little shorter than measured, so that the lap is 2.0 s: every step takes a frame more",
    ],
}

# ---- 035·3 ----
S3_F = 480.0        # the floor: 48 thick, nothing under it. Every step is 48 high and one jump; the ways under the steps are 48 high too
S3_WALL = 72.0      # pt/s, measured
S3_FAST = 100.0     # A1: once the button is pressed (owner's hand play, 2026-12-24: 110 too fast, 90 a bit easy)
S3_SHUT = 0.8       # A2: so long the way under stair 2 is closed


def s3_stair(x, chute):
    """Four single blocks up, then two hanging ones on the way down behind them; the pillar with its block stands at the end. chute = width of the last one."""
    return [r(x + 48 * i, S3_F - 48 * (i + 1), 48, 48) for i in range(4)] + \
           [r(x + 192, S3_F - 96, 48, 48), r(x + 240, S3_F - 144, chute, 48), r(x + 240 + chute, 0, 48, S3_F - 144)]


S3_1, S3_2, S3_3, S3_4 = 120.0, 432.0, 720.0, 1032.0      # where the stairs begin; the last one has three blocks and no pillar behind it


def s3_step(name, x):
    """The step that comes out of the top of a stair (x = its first block) when he jumps for that top."""
    return block(name, r(x + 144, S3_F - 192, 48, 48), start_hidden=True, trigger_rect=right_of(x + 104, 200, 160),
                 steps=[{"to": v(48, 0), "speed": 600.0}, {"wait": 0.155, "to": v(48, -48), "speed": 600.0}])


def s3_up(n=4):
    return ["jump 2", "grounded"] * n


S3_ONE = f("to 104") + s3_up() + f("to 334|dir l|to 284|dir r")
S3_TWO = f("to 418") + s3_up(5) + f("to 692|dir l|to 596|dir r")
S3_THREE = f("wait 54|to 706") + s3_up(5) + f("to 982|dir l|to 855|grounded|dir r|jump 2|to 1018")
S3_END = s3_up(3) + f("to 1190|grounded|dir l|clear 200")
S3_SOLUTION = S3_ONE + S3_TWO + S3_THREE + S3_END

STAGE3 = {
    "spawn": v(72, S3_F), "kill_y": KILL_Y, "props": props(S3_F, open_sides=True),
    "solids": [r(0, S3_F, 1296, 48)] + s3_stair(S3_1, 72) + s3_stair(S3_2, 48) + s3_stair(S3_3, 72) +
              [r(S3_4 + 48 * i, S3_F - 48 * (i + 1), 48, 48) for i in range(3)],
    "nodes": [
        block("Wall", r(0, -48, 48, 816), behind_terrain=False, crush=True, trigger_rect=right_of(96, 0, S3_F),
              steps=[{"to": v(1344, 0), "speed": S3_WALL, "transient": True}],
              switch_with=Path("../Button"), switch_signal=Sn("step_started"), switch_signal_count=2, switch_steps=[{"to": v(1344, 0), "speed": S3_FAST}]),
        s3_step("Step2", S3_2), s3_step("Step3", S3_3),
        block("Shutter", r(S3_2 + 192, S3_F - 96, 48, 48), start_hidden=True, crush=True, trigger_rect=r(S3_2 + 48, S3_F - 90, 132, 90),
              steps=[{"to": v(0, 48), "speed": 600.0}, {"wait": S3_SHUT, "to": v(0, 0), "speed": 600.0, "hide": True}]),
        block("Stone", r(S3_3 + 192, S3_F - 96, 48, 48), start_hidden=True, solid=False, behind_terrain=False, steps=[{"to": v(0, 48), "speed": 600.0}],
              **follow("Step3", 0.37)),
        block("Button", r(868, S3_F, 24, 12), start_hidden=True, solid=False, nub=True, nub_base=v(0, 1), hold_in_turn=True,
              hold_triggers=[r(873, S3_F - 10, 14, 10)], steps=[{"to": v(0, -12), "speed": 150.0}, {"hold": 0, "to": v(0, -6), "time": 0.05}, {"to": v(0, -6), "time": 0.35, "tremble": 4.0}], **follow("Step3", 0.37)),
        trap("Exit", "moving_exit", {"anchors": Raw("[Vector2(1200, 480), Vector2(1104, 480)]"), "triggers": [r(1192, 200, 104, 280)], "hop_time": 0.32, "arc_height": 0.0, "hop_linear": True}),
    ],
    "def": d(mechanic="moving_block", solution=S3_SOLUTION, par=17.0, deaths=(5, 15), goal="Three stairs, up and over. Somebody behind him thinks he should not take his time.", tags=["pressure", "push", "vertical", "bait", "reading"]),
    "name": "The Wall Behind You",
    "map": [
        ("R1", "R35-3-1, -2: as he leaves the start, a wall over the full height starts and follows at 72 pt/s through every block; it only pushes, and kills when it squeezes him against something", ["Wall"], "RETAINED"),
        ("R2", "the way is a zigzag, three times: up the stair, over its top, down beside the pillar, back towards the wall under the stair, and on along the floor", ["@terrain"], "RETAINED"),
        ("R3", "R35-3-3, -4: on stairs 2 and 3 one more step slides out of the top as he jumps for it, and rises: one jump more", ["Step2", "Step3"], "RETAINED"),
        ("R4", "R35-3-5: the stone in the last way under the stair is only a picture; he walks through it", ["Stone"], "RETAINED"),
        ("R5", "R35-3-7, -8: the door slides 96 pt back under him while he falls to it; he lands behind it and walks in", ["Exit"], "RETAINED"),
        ("R6", "R35-3-9: the edge of the picture kills", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A35-3-1: the button that comes up at the foot of the last stair works: pressed, the wall goes on at 100 pt/s", ["Button", "Wall"], "ADDED"),
        ("A2", "A35-3-2: a real stone shuts the way under stair 2 for 0.8 s, with the wall coming; then it opens again. The one under stair 3 comes the same way, and does not open", ["Shutter", "Stone"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 200"], ["Wall"]),
        ("take the way down for the way on", S3_ONE[:9] + f("dir r|wait 400"), ["Wall"]),
        ("four jumps on the second stair", S3_ONE + f("to 418") + s3_up() + f("dir r|wait 400"), ["Step2", "Wall"]),
        ("turn back from the closed way", S3_ONE + S3_TWO + f("dir l|wait 300"), ["Shutter", "Wall"]),
        ("wait for the last stone to open", S3_ONE + S3_TWO + S3_THREE[:-4] + f("dir 0|wait 500"), ["Stone", "Wall"]),
        ("step on the button and rest", S3_ONE + S3_TWO + S3_THREE[:-2] + f("to 1018|dir 0|wait 300"), ["Button", "Wall"]),
        ("hold Right at the door", S3_ONE + S3_TWO + S3_THREE + s3_up(3) + f("dir r|wait 100"), ["Exit"]),
    ],
    "views": {"frames": [338, 572]},
    "why": "In the reference the wall has one speed and the way under the stairs is free. Ours makes him stand still once with the wall coming, at a stone that opens. The next one looks the same and never will; and he who runs over the button instead of round it has half a second left.",
    "decisions": [
        "UNKNOWN: what the bump at the foot of stair 3 does (nobody touched it) → it is a button, and it makes the wall faster; the picture trembles for a moment, so that he sees what he has done",
        "UNKNOWN: whether the stone is false from the start → ours comes down out of the block over it while he crosses the top, exactly as the real one of stair 2 did. It never carries or stops anything",
        "How the false stone is found: Nib is drawn in front of it, and the wall pushes him who waits before it straight through",
        "UNKNOWN: whether the extra step can push him → it is solid and lifts him; there is nothing over it, so it cannot hurt him",
        "UNKNOWN: whether the wall starts by place or by his jump → by place, 24 pt from the first step; before that he has all the time he wants",
        "The door goes for everyone who falls to it, also for one who drops close to the step",
    ],
}

# ---- 035·4 Low Ceiling ---------------------------------------------------------------------------------------------------------------
S4_G = 480.0
S4_X1, S4_X2, S4_X3, S4_X4 = 792.0, 600.0, 984.0, 1128.0      # the switches in the order they come up; the pit is 96-144
S4_IN, S4_SLOW, S4_RACE, S4_CRAWL, S4_LAST = 108.0, 61.0, 288.0, 43.0, 39.0      # pt/s of the ceiling


def S4_switch(name, x, after=None, **kw):
    """The one switch of the game, out of the floor; pressed by place (24 pt to either side of its middle, at any height), once it is out."""
    return block(name, r(x - 12, S4_G, 24, 12), solid=False, nub=True, nub_base=v(0, 1), start_hidden=True, hold_in_turn=True,
                 hold_triggers=[r(x - 12, 60, 24, 420)],
                 steps=[{"to": v(0, -12), "time": 0.05}, {"hold": 0, "to": v(0, -6), "time": 0.05}], **dict(after or {}, **kw))


S4_FIRST = f("to 800|dir 0|wait 6|to 978|dir 0")
S4_THIRD = S4_FIRST + f("wait 72")
S4_BOTH = S4_THIRD + f("to 1122|dir 0|wait 60")
S4_HOP = f("to 212|jump 20|to 124|dir 0")
S4_SOLUTION = S4_BOTH + S4_HOP + f("clear 200")

STAGE4 = {
    "spawn": v(1200, S4_G), "kill_y": KILL_Y, "props": props(S4_G, open_sides=True),
    "solids": [r(0, S4_G, 96, D), r(96, 576, 48, 144), r(144, S4_G, 1152, D)],
    "nodes": [
        S4_switch("First", S4_X1, trigger_rect=left_of(1080, 60, 420)),
        S4_switch("Second", S4_X2, follow("First", 0.62, "step_started", 2),
                  switch_with=Path("../Fourth"), switch_signal=Sn("step_started"), switch_signal_count=2, switch_steps=[{"to": v(0, 0), "time": 0.05, "hide": True}]),
        S4_switch("Third", S4_X3, follow("Second", 1.0)),
        S4_switch("Fourth", S4_X4, follow("Third", 1.0, "step_started", 2)),
        block("Ceiling", r(0, -720, 1296, 720), start_hidden=True, crush=True, steps=[{"to": v(0, S4_G), "speed": S4_IN, "transient": True}],
              pace_with=[Path("../First"), Path("../Second"), Path("../Third"), Path("../Fourth")], pace_speeds=[S4_SLOW, S4_RACE, S4_CRAWL, S4_LAST],
              **follow("First", 1.11)),
        rising("Block", 144, S4_G, 48, trigger_rect=left_of(301, 60, 420)),
        block("Lid", r(48, S4_G, 48, 24), start_hidden=True, carry_x=False, trigger_rect=r(96, 60, 72, 372),
              steps=[{"to": v(48, 0), "speed": V}, {"wait": 1.2, "to": v(0, 0), "speed": V, "hide": True}]),
        ("exit", "Exit", {"position": v(120, 576)}),
    ],
    "def": d(mechanic="moving_block", solution=S4_SOLUTION, par=13.0, deaths=(6, 20),
             goal="Open sky, a flat floor, a switch here and there. There is room enough overhead, for now.",
             tags=["bait", "pressure", "direction_reversal", "reading"]),
    "name": "Low Ceiling",
    "map": [
        ("R1", "R35-4-1: a few steps in, a switch comes up in front of him, by place", ["First"], "RETAINED"),
        ("R2", "R35-4-2, -10: 1.11 s later a ceiling as wide as the room comes down, pressed or not, and crushes him at the end", ["Ceiling"], "RETAINED"),
        ("R3", "R35-4-3: the first switch slows it, 108 to 61 pt/s", ["First", "Ceiling"], "RETAINED"),
        ("R4", "R35-4-4, -5, -6: 0.62 s after that a second one comes up in his way; it makes the ceiling race (288 pt/s), and a jump over it does not help: it goes down by place", ["Second", "Ceiling"], "RETAINED"),
        ("R5", "R35-4-7, -8: one second later a third one comes up behind him; it slows the ceiling once more (43 pt/s). He has to turn round before the second", ["Third", "Ceiling"], "RETAINED"),
        ("R6", "R35-4-11: a block jumps up right before the pit; he jumps it", ["Block"], "RETAINED"),
        ("R7", "R35-4-9: the door is in the pit; both sides of the picture kill", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A35-4-1: as he comes over the block a lid shuts the pit, for 1.2 s; who stays beside it or on it gets in, who hangs back has no time left", ["Lid"], "ADDED"),
        ("A2", "A35-4-2: the third switch does only half of it. The second still stands in his way until a fourth, again behind him and one second later, takes it away (and slows the ceiling to 39 pt/s): he has to turn round twice", ["Fourth", "Second"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 300"], ["Second", "Ceiling"]),
        ("jump over the second switch", f("to 670|jump 20|dir l|wait 300"), ["Second", "Ceiling"]),
        ("stop on the first switch", f("to 800|dir 0|wait 600"), ["Ceiling"]),
        ("go for the door after the third", S4_THIRD + ["dir l", "wait 400"], ["Second", "Ceiling"]),
        ("walk against the block", S4_BOTH + ["dir l", "wait 600"], ["Block", "Ceiling"]),
        ("wait on the block", S4_BOTH + f("to 212|jump 20|to 185|dir 0|wait 400"), ["Lid", "Ceiling"]),
        ("fly on over the pit", S4_BOTH + f("to 212|jump 20|dir l|wait 200"), []),
    ],
    "why": "In the reference he turns round once and has nearly eight seconds left for a walk of four. Ours asks for the same thought a second time, just when he believes it is done, "
           "and the pit shuts before his nose: a good run has a little over a second to spare. The rule never changes: a switch that comes up in his way after the first hurts, one behind him helps.",
    "decisions": [
        "UNKNOWN: whether the ceiling waits 1.1 s or starts high above → it waits 1.11 s, then comes in at 108 pt/s",
        "UNKNOWN: whether the second switch is pressed by place at any height → yes, all four are",
        "UNKNOWN: whether the third still helps once the second is down → it does, but he cannot be back in time to live from it",
        "UNKNOWN: whether the block comes by place or time → by place (Nib at 301)",
        "UNKNOWN: whether the ceiling stops on the block → no, it goes on to the floor; whether the right side kills → yes, like the left",
        "The switches go down when his middle is 24 pt from theirs (reference 35, its switches are wider): he all but touches them",
        "A2 as a second switch and not as one that must be stood on: every switch of the game goes down when he passes, and one that does not would look broken",
        "The ceiling kills when it reaches the head of a standing Nib against the floor (reference: 20 pt later), like every pressing block of the game",
    ],
}

# ---- 035·5 Pushed to the Door ----------------------------------------------------------------------------------------------------------
# A floating corridor 96 high, everything on a grid of 48; he runs to the left. Blocks and the pillar push, only the teeth and the void kill.
S5_G, S5_C = 480.0, 384.0             # floor and ceiling
S5_X0, S5_X1 = 48.0, 1248.0           # both ends are open
S5_FAST = 450.0
S5_BAND = (S5_C, 96)
S5_DOOR = 72.0
S5_COME = 1.0                         # seconds after the pillar: whoever runs on without a stop meets the block before the third teeth
S5_SINK = 1.0                         # the block before the door goes down into the floor in this time


def S5_block(name, x, **kw):
    """A block of 48 out of the floor. It pushes and lifts, but it does not take him along on its top."""
    return block(name, r(x, S5_G, 48, 48), start_hidden=True, carry_x=False, **kw)


def S5_teeth(name, x):
    """Two teeth of 24, 12 high, like the pair that runs later on."""
    return ("spikes", name, {"position": v(x, S5_G - 12), "count": 2, "visual_hazard": True})


S5_OVER_A = f("to 1186|jump 2|to 1084|dir 0|grounded")
S5_BAIT = S5_OVER_A + f("to 1062|dir 0|wait 10|jump 2|grounded")
S5_FIRST = S5_BAIT + f("wait 75|to 1036|jump 2|to 912|dir 0|grounded")
S5_PILLAR = S5_FIRST + f("to 730")
S5_SECOND = S5_PILLAR + f("to 646|jump 2|to 540|dir 0|grounded")
S5_RUN = S5_SECOND + f("to 480|dir 0|wait 54|jump 2|dir l|wait 10|dir 0|grounded")
S5_THIRD = S5_RUN + f("to 356|jump 2|to 244|dir 0|grounded")
S5_TOP = S5_THIRD + f("to 200|dir 0|wait 22|jump 2|to 130|dir 0|grounded")
S5_SOLUTION = S5_TOP + f("dir l|clear 200")

STAGE5 = {
    "spawn": v(1224, S5_G), "kill_y": KILL_Y, "props": props(S5_G, open_sides=True),
    "solids": [r(S5_X0, S5_C - 96, S5_X1 - S5_X0, 96), r(S5_X0, S5_G, S5_X1 - S5_X0, 96)],
    "nodes": [
        S5_block("Shove", 1104, trigger_rect=left_of(1213, *S5_BAND), steps=[
            {"to": v(0, -48), "speed": V}, {"wait": 0.04, "to": v(96, -48), "speed": V, "transient": True}, {"wait": 1.23, "to": v(-24, -48), "speed": S5_FAST}]),
        S5_teeth("Teeth1", 960),
        block("Hang", r(912, S5_C - 48, 48, 48), start_hidden=True, trigger_rect=r(912, S5_C, 133, 96), zone_require="airborne", steps=[
            {"to": v(0, 48), "speed": V}, {"wait": 0.74, "to": v(0, 0), "speed": V, "hide": True}]),
        block("Pillar", r(768, S5_C - 96, 48, 96), start_hidden=True, carry_x=False, trigger_rect=left_of(734, *S5_BAND), steps=[
            # "transient" is for the static check only: the pillar shuts the corridor, but always behind him
            {"to": v(0, 96), "speed": S5_FAST, "transient": True}, {"wait": 0.08, "to": v(-96, 96), "speed": V, "transient": True},
            {"wait": 0.4, "to": v(-144, 96), "speed": V, "transient": True}]),
        S5_teeth("Teeth2", 576),
        S5_block("Runner", 240, steps=[
            {"to": v(0, -48), "speed": V}, {"wait": 0.09, "to": v(96, -48), "speed": V}, {"wait": 0.38, "to": v(336, -48), "speed": S5_FAST}], **follow("Pillar", S5_COME)),
        S5_block("Step", 96, trigger_rect=left_of(251, *S5_BAND), steps=[{"to": v(0, -48), "speed": S5_FAST}],
                 stand_time=0.02, switch_steps=[{"to": v(0, 0), "time": S5_SINK, "hide": True}]),
        trap("Teeth3", "spike_runner", dict({"start": v(312, S5_G - 6), "count": 2, "steps": [{"to": v(168, S5_G - 6), "speed": S5_FAST}],
                                             "cut_with": Path("../Step"), "cut_signal": Sn("switched"), "cut_delay": S5_SINK,
                                             "cut_steps": [{"to": v(108, S5_G - 6), "speed": S5_FAST}]}, **follow("Step", 0.49))),
        ("exit", "Exit", {"position": v(S5_DOOR, S5_G), "enter_airborne": True}),
    ],
    "def": d(mechanic="moving_block", solution=S5_SOLUTION, par=11.0, deaths=(8, 25),
             goal="Everybody here wants him to get to the door. Some of them push a little early.",
             tags=["push", "bait", "pressure", "exit"]),
    "name": "Pushed to the Door",
    "map": [
        ("R1", "R35-5-1, -2, -3: at his first steps a block comes up in front of him, slides back and shoves him off the open end; 1.75 s after it came up it runs the other way and parks before the first teeth", ["Shove"], "RETAINED"),
        ("R2", "R35-5-4, -5: whoever is in the air near the first teeth brings a hanging block down just behind them; it goes up after 0.9 s and never comes back, so he baits it with a jump on the spot", ["Hang", "Teeth1"], "RETAINED"),
        ("R3", "R35-5-6, -7: a pillar drops behind him and pushes him to the second teeth", ["Pillar", "Teeth2"], "RETAINED"),
        ("R4", "R35-5-8, -9, -10: a block comes up behind the third teeth, slides through them and runs at him: it pushes whoever does not jump back into the second teeth", ["Runner"], "RETAINED"),
        ("R5", "R35-5-11, -12: a block comes up right before the door, half a second later the third teeth run after him; he jumps onto the block", ["Step", "Teeth3"], "RETAINED"),
        ("R6", "R35-5-13: the door is real; he goes in from the top of the block", ["Exit"], "RETAINED"),
        ("A1", "A35-5-1: the pillar does not stay before the second teeth: 0.4 s after its push it goes on one more tile, so the place there is none to rest", ["Pillar"], "ADDED"),
        ("A2", "A35-5-2: the block before the door goes down under his feet in one second, and the teeth he has just jumped come after him: the top is no place to look around", ["Step", "Teeth3"], "ADDED"),
    ],
    "wrong": [
        ("hold Left", ["dir l", "wait 200"], ["Shove"]),
        ("jump the first teeth without a bait", S5_OVER_A + f("to 1030|jump 2|dir l|wait 100"), ["Hang"]),
        ("jump again while the block still hangs", S5_BAIT + f("to 1028|jump 2|dir l|wait 100"), ["Hang"]),
        ("stand before the second teeth", S5_PILLAR + f("to 672|dir 0|wait 200"), ["Pillar"]),
        ("stand behind the second teeth", S5_SECOND + ["wait 300"], ["Runner"]),
        ("run on and jump the third teeth late", S5_PILLAR + f("to 646|jump 2|dir l|grounded|to 356|jump 2|dir l|wait 100"), ["Runner"]),
        ("walk on to the door", S5_THIRD + ["dir l", "wait 200"], ["Step", "Teeth3"]),
        ("stay on top of the last block", S5_TOP + ["wait 200"], ["Step", "Teeth3"]),
    ],
    "why": "Nothing solid here hurts him, it only puts him where something else does. In the reference two of these places are safe once he has reached them: between the pillar and the second teeth, and on top of the last block. "
           "In ours both give way after a moment, and the running block comes half a second sooner, so that he who simply runs on meets it before the third teeth and not behind them.",
    "decisions": [
        "UNKNOWN: whether the hanging block asks for a man in the air or for the Jump button → in the air, wherever he took off; it does not come for one who walks or stands",
        "UNKNOWN: whether the pillar needs the floor → no, it comes by place, at any height",
        "UNKNOWN: whether the running block pushes a man on the floor → yes, like the others: back into the second teeth",
        "UNKNOWN: whether the last block and the running teeth also come for a man in the air → yes, by place",
        "UNKNOWN: whether he gets into the door from the floor → the block always stands there first; its trigger spans the whole height of the corridor",
        "The running block comes 1.0 s after the pillar (reference 1.49): with 1.49 whoever ran on without a stop was over the third teeth before it mattered",
        "The first block parks 72 pt before the first teeth (reference 49): with less he has no room for a run-up and the jump has a window of 5 frames, now 6 to 7",
        "Two teeth of 24 for three of 16: the same width of 48",
        "The last block starts down when he has stood on it for a moment, and the teeth set off once it is level with the floor; from the top a step to the left is enough",
        "Before the first teeth, on the parked blocks and behind the second teeth after the run he may rest: from each of them the way on stays open",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
