# Level 050 · All the Way Up (D7). Batch 16 — built as Level 046 without a stop at the design gate (owner, 2026-12-23; built 2026-12-24); renumbered 050, the last
# level of the game, on the owner's word of 2026-12-25 (Level 046–049 are our own designs, Batch 17). Not in production.
# Research: docs/research/batch16_l46_measured.md (authoritative). The level's idea: hardly anything kills. He climbs, and what goes wrong costs him height, not a life.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "All the Way Up",
    "reference": "reference L46",
    "goal": "Nothing up here will kill you. That would be quicker.",
    "tags": ["timing", "reading"],
    "world": 3,
}

KILL_Y = 760.0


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


def d(**kw):
    return dict({"difficulty": 7, "naive_dies": True, "mechanic": "control_rule"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


def paths(*names):
    return [Path("../" + n) for n in names]


def line(name, x, way=0, band=None, **kw):
    """Fires when Nib passes x (with his feet between the two heights of `band`)."""
    p = {"line": float(x), "dir": way, "support_only": True}
    if band:
        p["band"] = v(*band)
    return trap(name, "lap_line", dict(p, **kw))


def on_floor(name, x, y, zone, **kw):
    """The switch of the game on a floor y, its middle at x; whoever comes into `zone` presses it."""
    return block(name, r(x - 12, y - 12, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=zone, steps=[{"to": v(0, 6), "time": 0.03}], **kw)


def on_wall(name, x, y, zone, **kw):
    """The same on a right-hand wall x, its middle at height y."""
    return block(name, r(x - 12, y - 12, 12, 24), solid=False, nub=True, nub_base=v(1, 0), trigger_rect=zone, steps=[{"to": v(6, 0), "time": 0.03}], **kw)


def teeth(name, x, floor, n, **kw):
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, floor - 12), "count": n, "up_time": -1.0, "visual_hazard": True}, **kw))


def goes(name, rect, side, speed, **kw):
    """A piece of floor that is taken away from one end: side = +1: its right end goes to the left until nothing is left."""
    x, y, w, h = rect
    step = {"to": v(-side * (w / 2 - 1), 0), "size": v(2, h), "time": w / speed, "hide": True}
    step.update(kw.pop("step", {}))
    return block(name, r(x, y, w, h), carry_x=False, behind_terrain=False, steps=[step], **kw)


def upto(run, cmd, count=1):
    """The way up to and with the count-th `cmd`."""
    at = -1
    for _ in range(count):
        at = run.index(cmd, at + 1)
    return run[:at + 1]


# ---- 046·1 The Long Way Round ------------------------------------------------------------------------------------------------------------
# Four storeys in a zigzag. The floors answer: a gap that goes to where a jump would land, a step that rises for who stands on it, a floor that goes
# behind him. Nothing kills. Whoever has fallen once finds a lift at the bottom.
S1_UP = f("dir r|to 226|jump 2|grounded|jump 2|grounded|to 440|dir 0|wait 8|jump 2|dir r|to 888|dir 0|wait 8|jump 2|dir r|grounded|to 1126|jump 2|grounded|jump 2|grounded|dir l|to 1214|jump 2|grounded")
S1_PILLAR = f("to 716|jump 2|to 262|jump 2|grounded|to 178|dir 0")
S1_TOP = f("wait 14|jump 2|grounded|dir r|to 184|jump 2|grounded|to 614|jump 2|grounded")
S1_STEP = f("to 716|jump 2|to 666|dir 0|grounded|wait 60|to 698|jump 2|dir r|grounded")               # the second way up, by the step in the middle
S1_LAST = f("to 846|jump 2|grounded|to 1080|dir 0|wait 6|jump 2|dir r|grounded")
S1_DOOR = f("dir 0|wait 30|dir l|wait 6|dir 0|wait 8|jump 2|dir l|clear")
S1_RUN = S1_UP + S1_PILLAR + S1_TOP + S1_LAST + S1_DOOR


def S1_floor(name, x, y, w, **kw):
    return trap(name, "answering_floor", dict({"strip_rect": r(x, y, w, 48), "support_only": True}, **kw))


def S1_gap(a, b, **kw):
    return dict({"gap": v(a, b)}, **kw)


STAGE1 = {
    "spawn": v(190, 576), "kill_y": KILL_Y, "props": props(576),
    "solids": [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672), r(48, 576, 1200, 144),
               r(288, 480, 48, 48), r(912, 432, 48, 48), r(1104, 480, 144, 96), r(1152, 432, 96, 48), r(1200, 384, 48, 48),
               r(144, 336, 96, 48), r(648, 336, 48, 48), r(144, 288, 48, 48), r(816, 336, 336, 48)],
    "nodes": [
        ("oneway", "Ledge", {"rect": r(240, 528, 48, 12)}),
        S1_floor("Ground", 336, 480, 768, gap=v(640, 736), lands=True, gap_width=96.0, keeps=[v(912, 960)]),
        S1_floor("Middle", 240, 336, 408, lands=True, gap_width=96.0, keeps=[v(552, 648)]),
        block("Step", r(648, 288, 48, 48), behind_terrain=False, loop=True, hold_in_turn=True, hold_require="grounded", hold_triggers=[r(656, 256, 32, 32)], trigger_rect=r(656, 256, 32, 32), zone_require="grounded", support_only=True,
              steps=[{"hold": 0, "wait": 0.4, "to": v(0, -48), "time": 0.6}, {"wait": 0.7, "to": v(0, 0), "time": 0.35}, {"wait": 1.0, "to": v(0, 0), "time": 0.01}]),
        S1_floor("StepFloor", 696, 336, 120, follow=Path("../Step"), steps=[S1_gap(696, 816, wait=0.4, time=0.2), S1_gap(696, 696, wait=1.5, time=0.15)]),
        S1_floor("Tip", 720, 192, 72, follow=Path("../Step"), steps=[S1_gap(720, 780, wait=0.4, time=0.3), S1_gap(720, 720, wait=2.0, time=0.2)]),
        block("Pillar", r(192, 288, 48, 48), behind_terrain=False, loop=True, hold_in_turn=True, hold_require="grounded", hold_triggers=[r(144, 256, 26, 32)], trigger_rect=r(144, 256, 26, 32), zone_require="grounded", support_only=True,
              steps=[{"hold": 0, "to": v(0, -48), "time": 0.07}, {"wait": 0.22, "to": v(-48, -48), "speed": 220.0}, {"wait": 1.3, "to": v(-48, -48), "time": 0.01, "hide": True},
                     {"snap": True, "to": v(-48, 0), "show": True}, {"wait": 0.1, "to": v(0, 0), "time": 0.18}]),
        S1_floor("Behind", 240, 192, 384, trigger_rect=r(342, 150, 282, 40), zone_require="grounded",
                 steps=[S1_gap(240, 376, speed=145.0), S1_gap(240, 624, speed=665.0), S1_gap(624, 624, wait=0.9, speed=480.0)]),
        S1_floor("Ahead", 792, 192, 216, trigger_rect=r(812, 150, 60, 40), zone_require="grounded",
                 steps=[S1_gap(864, 936, time=0.14), S1_gap(864, 864, wait=0.8, time=0.14), S1_gap(852, 984, wait=0.85, time=0.16), S1_gap(864, 864, wait=1.3, time=0.16),
                        S1_gap(864, 864, wait=0.6)]),
        S1_floor("Last", 1008, 192, 240, gap=v(1104, 1200), lands=True, gap_width=96.0),
        trap("Fell", "fall_line", {"line": 505.0, "support_only": True}),
        block("Lift", r(48, 576, 96, 24), carry_x=False, loop=True, hold_in_turn=True, hold_require="grounded", hold_triggers=[r(60, 530, 72, 32)], support_only=True, start_hidden=True,
              steps=[{"to": v(0, -12), "time": 0.2}, {"hold": 0, "wait": 0.25, "to": v(0, -240), "speed": 170.0}, {"wait": 0.7, "to": v(-100, -240), "time": 0.15, "hide": True},
                     {"snap": True, "to": v(0, 0)}, {"wait": 0.8, "to": v(0, 0), "time": 0.01}], **follow("Fell", 0.5)),
        trap("Door", "moving_exit", {"anchors": Raw("Array[Vector2]([Vector2(1222, 192), Vector2(1030, 192)])"), "triggers": Raw("Array[Rect2]([Rect2(1150, 150, 98, 42)])"),
                                     "hop_vanish": Raw("Array[Vector3]([Vector3(0.2, 0.2, 0.2)])")}),
    ],
    "def": d(mechanic="answering_floor", solution=S1_RUN, naive_dies=False, par=21.0, deaths=(6, 14), goal="Mind where you are going to land.",
             tags=["vertical", "reading", "timing", "backtrack", "floor", "relocate"]),
    "name": "The Long Way Round",
    "map": [
        ("R1", "R46-1-1: the first corridor has a place without a floor, and under it a way back to the beginning (in the reference it cannot be seen, here it can: see A1)", ["Ground"], "RETAINED"),
        ("R2", "R46-1-2: on the block by the shaft the inner half rises and shoves him off: he has to jump onto it", ["Pillar"], "RETAINED"),
        ("R3", "R46-1-3: the top floor goes behind him and leaves only a piece, he has to keep going", ["Behind"], "RETAINED"),
        ("R4", "R46-1-4: a hole ahead of him, a small one first, a wider one after it", ["Ahead"], "RETAINED"),
        ("R5", "R46-1-5: the door at the end has no floor in front of it and is not where he saw it", ["Door", "Last"], "RETAINED"),
        ("A1", "A46-1-1: the hole goes to where he is going to land; a jump from a stand calls it to his feet and leaves the way free", ["Ground", "Middle", "Last"], "ADDED"),
        ("A2", "A46-1-2: a second way up, the step in the middle: quicker, but its rise takes the floor beside it and the edge above it away", ["Step", "StepFloor", "Tip"], "ADDED"),
        ("A3", "A46-1-3: after the first fall a lift from the bottom to the second floor; it does not wait up there, and lets him off on the wrong side of the pillar", ["Fell", "Lift"], "ADDED"),
        ("A4", "A46-1-4: the door goes once more, over the gap that his last jump has called", ["Door", "Last"], "ADDED"),
    ],
    "wrong": [
        ("the reference's way: a running jump over the bad place", S1_UP[:6] + f("to 600|jump 2|grounded|wait 60"), ["Ground"], "falls"),
        ("a running jump on the second floor too", S1_UP + f("to 716|jump 2|to 500|jump 2|grounded|wait 10"), ["Ground", "Middle"], "falls"),
        ("a rest on the pillar", S1_UP + S1_PILLAR + f("wait 150"), ["Pillar"], "falls"),
        ("a look round on the top floor", S1_UP + S1_PILLAR + S1_TOP[:-3] + f("to 440|dir 0|wait 40|dir r|to 614|jump 2|grounded|wait 60"), ["Behind"], "falls"),
        ("run on along the top", S1_UP + S1_PILLAR + S1_TOP + f("to 960|grounded|wait 60"), ["Behind", "Ahead"], "falls"),
        ("a running jump to the door", S1_UP + S1_PILLAR + S1_TOP + f("to 846|jump 2|grounded|to 1100|jump 2|grounded|wait 60"), ["Last", "Door"], "falls"),
        ("run after the door and jump", S1_UP + S1_PILLAR + S1_TOP + S1_LAST + f("dir 0|wait 30|dir l|to 1140|jump 2|grounded|wait 60"), ["Door", "Last"], "falls"),
        ("wait too long on the step", S1_UP + f("to 716|jump 2|to 666|dir 0|grounded|wait 130|to 698|jump 2|dir r|grounded|wait 60"), ["Step", "StepFloor", "Tip"], "falls"),
    ],
    "views": {"frames": [655, 925]},
    "why": "In the reference every trap sits at its place and does the same each time: ten falls, then it is known by heart. Here the holes answer the jump he makes, so the place is never the point: he has to see where he will land.",
    "decisions": [
        "Nothing kills. `deaths` counts the falls of a storey or more that a first clear is expected to cost",
        "A gap moves only when he jumps, never when he walks or drops: he can stand and look at it as long as he likes. A jump from a stand brings it to his feet, and he steers clear of it in the air",
        "No hole is hidden: the gaps that answer can be seen all the time, the others open in front of his eyes. The reference's first one cannot be seen",
        "Two ways to the top, both tested: the pillar (longer, 19 frames for its jump) or the step (4 s quicker, 6 frames for its jump, and a miss costs two storeys)",
        "Every piece is ready again after it has run: a fall never closes the way. The lift comes back as often as he goes down",
        "The programmes never shut the floor on him: while he is in the gap they wait",
        "The door goes from the wall back towards the way he came, 192 pt, once; after that it stays",
        "The difficulty estimate sees little, because nothing here can hurt: the 7 is for the reading and for what a fall costs",
        "Beside the step there is always floor: the top storey hangs low there and stops a jump to the left, so a gap could not be crossed",
        "UNKNOWN: whether the reference's fake floor is there from the start or opens in his first run -> ours is open from the start",
        "UNKNOWN: whether the reference's top floor starts going by his place or by his landing up there -> ours starts by his place",
        "UNKNOWN: whether the reference's visible door can be entered at all -> ours can, but it goes first",
    ],
}


# ---- 046·2 ----
# He climbs through one tall room. Everything that carries him up looks at what he does: steps that are not there while he looks at them, a pillar
# that is tall only while he looks at it. traps/rungs.gd, traps/pusher.gd.
S2_FLOOR, S2_SHELF, S2_A, S2_B, S2_TOP = 576.0, 384.0, 96.0, -48.0, -240.0

S2_LADDER = [r(60, y, 72, 6) for y in (528, 480, 432)]
S2_SHY = [r(644, 336, 100, 6), r(752, 288, 80, 6), r(832, 240, 72, 6), r(944, 192, 112, 6), r(944, 144, 72, 6)]
S2_WALL = [r(1104 if i % 2 == 0 else 1200, 528 - 48 * i, 48, 6) for i in range(7)]


def s2_rungs(name, mode, lines, **kw):
    return trap(name, "rungs", dict({"mode": mode, "lines": lines}, **kw))


def s2_pusher(name, floor, x_from, x_to, **kw):
    return trap(name, "pusher", dict({"floor_y": floor, "x_from": float(x_from), "x_to": float(x_to)}, **kw))


# the ladder at the left, the shelf, the five steps he must not look at
S2_UP = f("dir l|to 104|dir 0|wait 8|jump 6|grounded|jump 6|grounded|jump 6|grounded|wait 4|dir r|jump 6|grounded|to 222|jump 6|grounded")
S2_STEPS = f("to 632|jump 6|grounded|to 732|jump 6|grounded|wait 1|jump 6|grounded|jump 6|wait 8|dir l|wait 1|dir 0|grounded|wait 6|jump 6|grounded|dir l|jump 6|grounded")
S2_WALLWAY = f("dir r|to 1080|jump 6|grounded|wait 1|jump 6|grounded|dir l|jump 6|grounded|dir r|jump 6|grounded|dir l|jump 6|grounded|dir r|jump 6|grounded|dir l|jump 6|grounded",
               "to 1124|jump 6|wait 11|dir r|wait 1|dir 0|grounded|wait 4|dir l|to 1036|jump 6|grounded|wait 1|jump 6|grounded")
S2_THROUGH_A = f("to 600|dir r|wait 2|dir 0|wait 26|jump 6|grounded")
S2_UP_B = f("dir l|to 172|jump 6|grounded|wait 4|jump 6|grounded|dir r|to 84|jump 6|grounded")
S2_ON_B = f("to 800|jump 6|wait 14|dir 0|grounded|wait 100|dir l|wait 6|jump 6|grounded")
S2_TO_DOOR = f("to 560|dir r|wait 2|dir 0|wait 18|jump 6|grounded|wait 8|jump 6|grounded|dir l|clear 300")
S2_SOLUTION = S2_UP + S2_STEPS + S2_THROUGH_A + S2_UP_B + S2_ON_B + S2_TO_DOOR

STAGE2 = {
    "spawn": v(640, 576), "kill_y": KILL_Y, "props": props(576, room_top=-600.0),
    "solids": [r(0, -600, 48, 1320), r(1248, -600, 48, 1320), r(48, 576, 1200, 144),
               r(264, 384, 376, 48), r(48, 96, 864, 48), r(48, 48, 96, 48), r(48, 0, 48, 48),
               r(168, -48, 888, 48), r(48, -240, 912, 96)],
    "nodes": [
        s2_rungs("Ladder", 2, S2_LADDER, shift=v(96, 0), back=1.2),
        s2_rungs("Shy", 0, S2_SHY, steady_with=Path("../SwitchStay")),
        s2_rungs("Restless", 1, S2_WALL),
        ("oneway", "Landing", {"rect": r(1008, 96, 72, 6)}),
        on_floor("SwitchStay", 840, 96, r(816, 40, 48, 60)),
        s2_pusher("PusherA", 96, 300, 912, line=680.0, line_dir=-1, band=v(30, 100)),
        s2_pusher("PusherB", -48, 260, 1056, line=440.0, line_dir=1, band=v(-120, -40), lift=192.0),
        s2_pusher("PusherC", -240, 240, 960, line=700.0, line_dir=-1, band=v(-320, -236)),
        s2_pusher("PusherD", -240, 240, 960, **follow("PusherC", 0.6)),
        ("exit", "Exit", {"position": v(132, -240)}),
    ],
    "def": d(mechanic="pusher", solution=S2_SOLUTION, naive_dies=False, par=31.0, deaths=(8, 20),
             goal="Help is right behind you. It would rather you did not stare.",
             tags=["reading", "vertical", "reactive", "push", "carry", "inversion", "keep_moving", "switch"]),
    "name": "Do Not Stare",
    "map": [
        ("R1", "R46-2-1, -8: the ladder shows itself when he is near, and all of it jumps aside when he jumps off the top rung: towards the shelf he lands on it, straight up he falls through",
         ["Ladder"], "RETAINED"),
        ("R2", "R46-2-3, -4: the wide space is crossed on steps he does not see from the shelf; next to them it goes down to the floor", ["Shy", "@terrain"], "RETAINED"),
        ("R3", "R46-2-5: a pillar runs at him along the corridor and pushes him out of it", ["PusherA"], "RETAINED"),
        ("R4", "R46-2-9: another one comes up in front of the door when he thinks he is there", ["PusherC", "@exit"], "RETAINED"),
        ("A1", "A46-2-1: the steps are gone only while he looks at them: he turns round before he comes down, or jumps past their middle; the one he stands on stays", ["Shy"], "ADDED"),
        ("A2", "A46-2-2: a second way up from the floor: rungs in a zigzag on the right wall that go from under anybody who stands still on them; it ends on the last two steps", ["Restless"], "ADDED"),
        ("A3", "A46-2-3: the pillar is as high as the corridor as long as he looks at it. With his back turned it ducks, and he jumps over it", ["PusherA"], "ADDED"),
        ("A4", "A46-2-4: in the next corridor the same pillar comes from behind and pushes him over the edge, and it is the only lift: he lands on it, stands still, and it carries him up", ["PusherB"], "ADDED"),
        ("A5", "A46-2-5: at the door a second pillar comes right behind the first: whoever turns back to the door after one jump is pushed off the roof", ["PusherD"], "ADDED"),
        ("A6", "A46-2-6: a switch where the corridor begins: from then on the steps stay, whatever he looks at. The second climb is short", ["SwitchStay"], "ADDED"),
        ("A7", "A46-2-7: a line under the edge of the second corridor catches whoever drops straight off it: one corridor lost, not the whole climb", ["Landing"], "ADDED"),
    ],
    "wrong": [
        ("walk on from the shelf", S2_UP + f("dir r|wait 200"), ["Ladder"], "falls"),
        ("straight up from the top rung", S2_UP[:10] + f("wait 6|jump 6|wait 100"), ["Ladder"], "falls"),
        ("rest on the wall ladder", S2_WALLWAY[:16] + f("dir 0|wait 90"), ["Restless"], "falls"),
        ("jump at the pillar, as in the reference", S2_UP + S2_STEPS + f("to 640|jump 6|grounded|jump 6|grounded|jump 6|grounded|jump 6|grounded|jump 6|grounded|wait 60"), ["PusherA"], "falls"),
        ("run away from it", S2_UP + S2_STEPS + f("to 600|dir r|wait 200"), ["PusherA"], "falls"),
        ("run on in front of the lift", S2_UP + S2_STEPS + S2_THROUGH_A + S2_UP_B + f("dir r|wait 420"), ["PusherB"], "falls"),
        ("one jump at the door, then back", S2_SOLUTION[:-5] + f("dir l|wait 300"), ["PusherC", "PusherD"], "falls"),
    ],
    "why": "In the reference the steps are invisible and learnt by falling, and the pillar can be jumped at one spot that nothing shows. Ours answers what he does: "
           "everything helps him as soon as he looks away, and the same pillar is what throws him out of one corridor and what lifts him out of the next.",
    "decisions": [
        "`deaths` counts falls: nothing in this stage kills",
        "Left out of the reference: the invisible spring (stage 3 has the springs) and the tile that opens in the corridor (stage 1 has the opening floors)",
        "What a mistake costs: the steps and the first corridor, down to the floor; the second corridor, back to the first; the door, back to the second. The way back is short: "
        "the steps stay after the switch, the wall ladder starts where he lands",
        "A pillar that has run is ready again as soon as he passes its line: he can let the lift go by and call it once more by going back",
        "Both ways up meet on the last two steps, so nobody gets by without having turned round once",
        "UNKNOWN: whether the reference's pillar at the top pushes: it went down before it reached him → ours does not go down, it ducks like the others",
        "UNKNOWN: what makes the reference's pillar sink to half its height: his jump beside it, at one place → ours has one rule for all four: does he look at it",
    ],
}


# ---- 046·3 ----
S3_ROOM = -1240.0         # top of the room
S3_L, S3_R = 384.0, 912.0 # the tower between its walls
S3_REST = 48.0            # the two ledges half way
S3_ROW = -110.0           # the row that slides
S3_DOOR = -870.0          # the slab of the niche


def s3_spring(name, x, top, seat=1, **kw):
    """A spring: seat 0 = on the floor, 1 = on a block, 2 = on a plate in the air."""
    return trap(name, "fly_spring", dict({"top": v(x, top), "seat": seat, "once": True}, **kw))


# The way of someone who has understood. Below there are two: long throws on the left, short springs on the right.
S3_LONG = f("to 490|jump 10|to 430|dir r|wait 2|dir 0|launched|wait 8|to 606|dir l|wait 2|dir 0|launched|wait 6|aim 446|grounded|to 452|dir 0")
S3_SHORT = f("to 806|jump 10|aim 862|launched|dir l|to 812|aim 804|launched|to 848|aim 884|launched|dir l|to 764|aim 754|launched|dir 0|up 40|dir r|to 850|dir 0|grounded")
S3_TURN = f("wait 20|jump 8|aim 410|launched|to 502|aim 516|launched|to 506|dir 0|up -275|aim 458|launched")          # ledge, row, the block that turns
S3_ASIDE = f("to 500|dir 0|up -420|down -230|dir l|launched|dir r|to 800|dir l|wait 2|dir 0|launched")               # down beside it, across, and look left
S3_FRONT = f("wait 8|aim 652|launched|to 768|wait 4|dir 0|up -850")                                                  # up to the open side: it turns away
S3_ROUND = f("aim 660|launched|to 530|aim 514|launched|dir 0|wait 4|dir r|clear 60")                                 # under it to the other side
S3_SOLUTION = S3_LONG + S3_TURN + S3_ASIDE + S3_FRONT + S3_ROUND

STAGE3 = {
    "spawn": v(560, 576), "kill_y": KILL_Y, "props": props(576, room_top=S3_ROOM),
    "solids": [r(0, S3_ROOM, S3_L, 720 - S3_ROOM), r(S3_R, S3_ROOM, 1296 - S3_R, 720 - S3_ROOM), r(S3_L, 576, S3_R - S3_L, 144),
               r(S3_L, 300, 56, 48), r(S3_L, S3_REST, 96, 48), r(S3_R - 96, S3_REST, 96, 48)],
    "nodes": [
        s3_spring("LongFloor", 432, 558, 0, launch=-1330.0, look_speed=330.0),
        s3_spring("LongBlock", 600, 268, launch=-1130.0, look_speed=330.0),
        s3_spring("ShortFloor", 864, 558, 0),
        s3_spring("Short1", 800, 436),
        s3_spring("Short2", 888, 314),
        s3_spring("Short3", 752, 192),
        s3_spring("LedgeL", 408, S3_REST - 18, 0),
        s3_spring("LedgeR", 888, S3_REST - 18, 0),
        s3_spring("Quick", 668, 558, 0, once=False, launch=-1760.0, opens_with=paths("LedgeL", "LedgeR")),
    ] + [
        s3_spring("Row%d" % (k + 1), 360 + 150 * k, S3_ROW, 2, drift=45.0, span=v(348, 948), row=Sn("row")) for k in range(4)
    ] + [
        s3_spring("Turner", 456, -250, once=False, turn_to=1),
        s3_spring("Long", 804, -340, 2, launch=-1180.0, look_speed=330.0),
        s3_spring("Middle", 648, -600, 2),
        s3_spring("Right", 780, -730, 2),
        s3_spring("Left", 516, -730, 2),
        ("exit", "Exit", {"position": v(672, S3_DOOR), "enter_airborne": True}),
        trap("Niche", "turning_niche", {"foot": v(648, S3_DOOR), "head": S3_ROOM, "door": Path("../Exit"), "open_side": 1, "hold": 3.0}),
    ],
    "def": d(mechanic="fly_spring", solution=S3_SOLUTION, naive_dies=False, par=12.0, deaths=(5, 15),
             goal="Every spring here is glad to help him. Once.",
             tags=["spring", "vertical", "relocate", "timing", "reading"]),
    "name": "Spring Cleaning",
    "map": [
        ("R1", "R46-3-1, -2: a narrow tower climbed from spring to spring, each on a block or in the air, each a jump of the same height; nothing kills",
         ["ShortFloor", "Short1", "Short2", "Short3", "LedgeL", "LedgeR", "@terrain"], "RETAINED"),
        ("R2", "R46-3-3: a row of small springs that slides sideways through the tower, out at one wall and in at the other", ["Row1", "Row2", "Row3", "Row4"], "RETAINED"),
        ("R3", "R46-3-4: under the door springs in the air, one in the middle and one on each side", ["Middle", "Right", "Left"], "RETAINED"),
        ("R4", "R46-3-6: the door stands in a niche with one open side; it turns away when he comes in front of it", ["Niche", "@exit"], "RETAINED"),
        ("A1", "A46-3-1: a spring throws him once; it stays down until he has touched something else. Bouncing on one spot until the next one is in line, the habit of the reference, ends on a flat spring",
         ["ShortFloor", "Short1", "Short2", "Short3", "LongFloor", "LongBlock", "Middle", "Right", "Left"], "ADDED"),
        ("A2", "A46-3-2: a second way up, on the left: springs that throw twice as high, and the way he is looking when he lands", ["LongFloor", "LongBlock", "Long"], "ADDED"),
        ("A3", "A46-3-3: the block turns a quarter after its throw: straight up from it there is nothing, but beside it the spring now points across the tower", ["Turner"], "ADDED"),
        ("A4", "A46-3-4: the row turns round every time he bounces on it", ["Row1", "Row2", "Row3", "Row4"], "ADDED"),
        ("A5", "A46-3-5: the niche turns away on both sides, and gives him 3 s to come round (the reference: 6 s, and only on one side)", ["Niche"], "ADDED"),
        ("A6", "A46-3-6: once he has been on a ledge half way, a spring comes out of the floor that throws him straight back up to the ledges", ["Quick"], "ADDED"),
    ],
    "wrong": [
        ("the long spring, looking at the wall", f("to 490|jump 10|to 430|dir 0|launched|wait 90"), ["LongFloor"], "falls"),
        ("bounce on the same spring again", S3_SHORT[:10] + f("launched|wait 60|to 800|wait 60"), ["Short2"], "falls"),
        ("up and down on the block that turns, then off to the left", S3_LONG + S3_TURN + f("wait 5|dir r|wait 10|dir 0|wait 5|dir l|wait 40|dir 0|wait 90"), ["Turner"], "falls"),
        ("thrown across without steering", S3_LONG + S3_TURN + S3_ASIDE[:6] + f("dir 0|wait 200"), ["Turner"], "falls"),
        ("the last long spring, looking right", S3_LONG + S3_TURN + S3_ASIDE[:6] + f("dir r|to 800|dir 0|launched|wait 8|aim 652|wait 140"), ["Long"], "falls"),
        ("straight to the open side of the door", S3_LONG + S3_TURN + S3_ASIDE + S3_FRONT + f("dir l|to 690|wait 30|dir 0|wait 200"), ["Niche"], "falls"),
    ],
    "why": "In the reference every spring waits for him and throws straight up; he bounces until things are in line, and the eight minutes are misses. "
           "Ours lets him down on the second bounce, throws where he looks, turns its block, and the door leaves him half the time. A fall costs seconds: ledges, the row and a spring in the floor bring him back.",
    "decisions": [
        "Our choice: harder must not mean longer. The reference took him 8 min 12 s, 41 climbs that ended on the floor again; ours is climbed in 9 s by the bot, and from the floor back to the ledges is one throw",
        "Deaths = falls: nothing in this stage kills",
        "Measured: a throw of the reference is 180 pt high like our spring; ordinary springs keep our tuning",
        "A flat spring gets up when he bounces on another one or stands on any ground beside it, so he is never stuck on one",
        "The springs that throw where he looks look like the others: he finds out by one throw, and there are three of them",
        "UNKNOWN: whether the niche of the reference also turns away on its second side -> ours does",
        "UNKNOWN: whether holding Jump changes a throw -> no, as everywhere in our game",
    ],
}


# ---- 046·4 ----
S4_TOP = -1080.0          # top of the room (264 above the rim)
S4_L, S4_R = 480.0, 816.0 # the tower; its shaft 624–672


def s4_h(up):
    """A height above the floor as a y of the stage."""
    return 576.0 - up


def s4_rungs(name, left=(), right=(), **kw):
    return trap(name, "side_rungs", dict({"lines": [r(432, s4_h(q), 48, 6) for q in left] + [r(816, s4_h(q), 48, 6) for q in right]}, **kw))


def s4_wall(name, x, up, mouths):
    """Half of a wall in a passage; it goes back into the tower towards the shaft once he stands at either mouth, and stays away."""
    left = x < 648
    return goes(name, r(x, s4_h(up + 96), 144, 96), -1 if left else 1, 900.0, support_only=True, **(mouths if isinstance(mouths, dict) else {"trigger_rect": mouths[0], "extra_triggers": mouths[1:]}))


def s4_mouths(up):
    return [r(424, s4_h(up + 70), 60, 72), r(812, s4_h(up + 70), 60, 72)]


# Down the shaft, the left spring, up the left rungs, into a square that rises, and back in from the free air on the right.
S4_FOOT = f("wait 5|to 392|launched|dir r|to 452|dir 0|grounded")
S4_LIFT = S4_FOOT + f("hop 3|hop 3|hop 3|hop 3|hop 3|wait 58|dir l|to 852|dir 0|grounded")
# From there the left side: through the passage, four rungs, wait, four rungs, wait, two rungs.
S4_LEFT = f("dir l|to 690|jump 3|to 460|dir 0|grounded|hop 3|hop 3|hop 3|hop 3|wait 130|hop 3|hop 3|hop 3|hop 3|wait 125|hop 3|hop 3")
# Or the right side (tests/suites/test_57_batch16_s4.gd plays it to the door): up the rungs that go, the spring, out, and back over the square with the first throw.
S4_RIGHT = f("hop 3|jump 3|launched|dir r|to 936|dir 0|launched|wait 10|dir l|to 846|dir 0|grounded")
S4_OVER = f("wait 20|dir r|to 616|jump 3|to 836|dir 0|grounded|hop 3|hop 3|hop 3|hop 3|hop 3|dir l|jump 3|to 800|dir 0|grounded")
S4_DOOR = f("wait 20|hop 3|wait 15|dir l|clear 100")
S4_SOLUTION = S4_LIFT + S4_LEFT + S4_OVER + S4_DOOR

STAGE4 = {
    "spawn": v(720, s4_h(1248)), "kill_y": KILL_Y, "props": props(576, room_top=S4_TOP),
    "solids": [r(0, S4_TOP, 48, 720 - S4_TOP), r(1248, S4_TOP, 48, 720 - S4_TOP), r(48, 576, 1200, 144)]
    + [r(x, s4_h(b), 144, b - a) for x in (480, 672) for a, b in ((48, 624), (720, 1104), (1200, 1248))]
    + [r(480, s4_h(1392), 48, 144), r(768, s4_h(1392), 48, 144)],
    "nodes": [
        trap("FloorSprings", "launch_pad", {"pads": [v(360, 567), v(936, 567)]}),
        trap("Squares", "square_loop", {"high": s4_h(568), "up_low": s4_h(330), "down_low": s4_h(92), "up_exit": v(896, s4_h(800)), "down_exit": v(372, s4_h(130))}),
        s4_rungs("Rungs", list(range(144, 481, 48)) + [624, 1104], list(range(144, 577, 48)) + [624, 1104]),
        s4_wall("Low1", 480, 624, s4_mouths(624)), s4_wall("Low2", 672, 624, follow("Low1")),
        s4_rungs("LeftRungs", range(672, 1057, 48)),
        trap("Side", "tower_side", {"lowest": s4_h(672), "number": 9, "ceiling": s4_h(1104)}),
        s4_rungs("RightRungs", (), (672, 720, 768), mode=1, still=0.6),
        trap("Spring", "launch_pad", {"pads": [v(840, s4_h(825))], "bases": [0]}),
        trap("Over", "square_over", {"band": v(s4_h(1300), s4_h(640)), "speed": 90.0, "tile_rect": r(820, s4_h(1068), 40, 40), "block_look": True, "exit_feet": v(648, s4_h(960))}),
        trap("Outside", "side_spring", {"pads": [v(948, s4_h(980))], "bases": [0], "home": v(-164, 0), "waits_for": Path("../Spring")}),
        s4_wall("High1", 480, 1104, s4_mouths(1104)), s4_wall("High2", 672, 1104, follow("High1")),
        s4_rungs("TopRungs", range(1152, 1345, 48), range(1152, 1345, 48), mode=2, band=v(s4_h(1190), s4_h(1090)), lag=3.6),
        ("exit", "Exit", {"position": v(648, s4_h(1344))}),
        trap("Slab", "shy_slab", {"top": s4_h(1344), "rim_y": s4_h(1392), "under_y": s4_h(1330), "door": Path("../Exit")}),
    ],
    "def": d(mechanic="square_loop", solution=S4_SOLUTION, naive_dies=False, par=29.0, deaths=(8, 20),
             goal="Whatever side he is on, the tower would rather have him on the other.", tags=["vertical", "reading", "bait", "timing"]),
    "name": "Round the Tower",
    "map": [
        ("R1", "R46-4-1: he starts under the door, at the very top, and the only way out is the shaft: down to the floor", ["@terrain", "Exit"], "RETAINED"),
        ("R2", "R46-4-2, -3: hatched squares send him round the tower, out into the free air on the right: he has to steer back at once", ["Squares"], "RETAINED"),
        ("R3", "The springs on the floor throw him to the first rungs", ["FloorSprings", "Rungs"], "RETAINED"),
        ("R4", "R46-4-7, -8: on the left the wall comes out below him rung by rung, and a piece four spaces high shoots out just above him", ["Side", "LeftRungs"], "RETAINED"),
        ("R5", "R46-4-6, -9: on the right a spring under a square that puts him into the shaft, and a second spring that comes out of the tower beside it", ["Spring", "Over", "Outside"], "RETAINED"),
        ("R6", "R46-4-11: passages through the tower that open when he comes to them", ["Low1", "Low2", "High1", "High2"], "RETAINED"),
        ("R7", "R46-4-12: the slab with the door slides away from him and leaves a hole over the shaft", ["Slab"], "RETAINED"),
        ("A1", "A46-4-1: the squares go round. Up on the left: a lift. Down on the right: they throw him back to the floor", ["Squares"], "ADDED"),
        ("A2", "A46-4-2: from the first passage two ways lead on: the left side pushes (count four rungs, wait under the block, but not for long, the wall comes up behind him), "
               "the right side has rungs that go from under him and the two springs", ["Side", "RightRungs", "Outside"], "ADDED"),
        ("A3", "A46-4-3: the square over the spring comes after him sideways: whoever does not go back over it with the first throw of the outer spring (the reference's owner bounced twice) has it between himself and the rungs, or over his head", ["Over"], "ADDED"),
        ("A4", "A46-4-4: the last rungs are only out on the side where he is not, and follow him 3.6 s later: through the second passage and up at once", ["TopRungs"], "ADDED"),
        ("A5", "A46-4-5: the door changes ends whenever he jumps. The jump that clears the reference ends in the hole; a hop on the spot brings the door to him", ["Slab"], "ADDED"),
        ("A6", "A46-4-6: a passage that has opened stays open: whoever falls down the shaft with a hand on its wall falls no farther than that", ["Low1", "Low2", "High1", "High2"], "ADDED"),
    ],
    "wrong": [
        ("up the right side from the floor, against the squares", f("wait 5|to 636|dir 0|grounded|to 860|dir r|launched|dir l|to 852|dir 0|grounded|hop 3|hop 3|hop 3|wait 60"), ["Squares"], "falls"),
        ("out of the lift and wait to see where he is", S4_FOOT + f("hop 3|hop 3|hop 3|hop 3|hop 3|wait 130"), ["Squares"], "falls"),
        ("up the left side without a stop", S4_LIFT + f("dir l|to 690|jump 3|to 460|dir 0|grounded|hop 3|hop 3|hop 3|hop 3|jump 3|wait 90"), ["Side"], "falls"),
        ("wait too long under the block", S4_LIFT + f("dir l|to 690|jump 3|to 460|dir 0|grounded|hop 3|hop 3|hop 3|hop 3|wait 330"), ["Side"], "falls"),
        ("straight up from the spring", S4_LIFT + f("hop 3|jump 3|launched|wait 200"), ["Spring", "Over"], "falls"),
        ("the reference's way: bounce outside until it suits him", S4_LIFT + S4_RIGHT[:6] + f("launched|wait 60|dir l|to 846|dir 0|wait 150"), ["Outside", "Over"], "falls"),
        ("the reference's way: jump to the door", S4_LIFT + S4_LEFT + S4_OVER + f("wait 20|to 780|jump 3|wait 60"), ["Slab"], "falls"),
    ],
    "why": "In the reference the squares hang still and there is one way up, learned by falling off it. Ours says what it wants: squares that go up take him up, those that come down take "
           "him down, the last rungs are where he is not, and the door runs from a jump. A fall costs him the storey, not the tower.",
    "decisions": [
        "R2 and R4 to R7 keep the piece of the reference, not its exact course: what is ours in them stands in A1 to A6",
        "Nothing in here kills. `deaths` are falls: expected 2 or 3 at the squares, 2 to 5 on the side he takes, 1 to 3 at the last rungs, 1 to 3 at the door",
        "Both ways from the first passage are fair and tested: the right one is six seconds shorter and asks for the stick, the left one for counting and patience",
        "How a careless player gets on again: pushed off the left side he lands on the left spring; down the shaft he is caught by the highest passage he has opened if he holds to a wall",
        "The right side below is no way up: the squares come down there. It is where he lands when he steers back too late, and the two rungs under the passage are still worth a try",
        "After a fall from the top by the shaft the last rungs may already be out on the side he comes to: they are where he was not. That is the rule, not a way round it",
        "The pushing wall waits while the block above is out, so that waiting for the block is always possible; it takes him if he stays about 1.5 s longer than that",
        "UNKNOWN: whether the reference's squares act the same from every side: ours do, only their direction counts",
        "UNKNOWN: whether the reference's slab goes to the left for somebody who comes from the right: ours does",
    ],
}


# ---- 046·5 ----
S5_TOP = -1200.0        # top of the room
S5_F1, S5_F2, S5_F3, S5_F4 = 192.0, -192.0, -576.0, -852.0      # the four storeys above the ground (576)
S5_X = 1224.0           # he starts here; the door ends here


def s5_rung(name, x, y, w=48):
    return ("oneway", name, {"rect": r(x, y, w, 12)})


def s5_lift(name, rect, low, up, first=None, rest=0.3, stay=0.8, speed=300.0):
    """A piece that carries him. It waits at `low` (offset) for a rider and goes to `up`, stands there `stay` s and comes back for the next one.
    `first`: seconds of its first way, from where it hangs down to `low`: he has only just landed on it."""
    x, y, w, h = rect
    ride = r(x + 6, y + low - 34, w - 12, 30)
    go = [{"hold": 0, "wait": rest, "to": v(0, up), "speed": speed}]
    steps = [{"wait": 0.3, "to": v(0, low), "time": first}] + go + [{"wait": stay - 0.3, "to": v(0, up), "time": 0.01}] if first else go + [{"wait": stay, "to": v(0, low), "speed": speed}]
    return block(name, r(x, y, w, h), trigger_rect=r(x + 6, y - 34, w - 12, 30), zone_require="grounded", hold_triggers=[ride], hold_require="grounded",
                 hold_in_turn=True, loop=True, behind_terrain=False, steps=steps)


def s5_chaser(name, x, to_x, zone):
    """Comes up out of the slab behind him and walks past the middle, sinks, and is ready again."""
    run = (to_x - x) * 1.0
    return block(name, r(x, S5_F3, 48, 48), trigger_rect=zone, zone_require="grounded", hold_triggers=[zone], hold_require="grounded", hold_in_turn=True, loop=True, start_hidden=True,
                 steps=[{"hold": 0, "to": v(0, -48), "time": 0.25}, {"wait": 0.15, "to": v(run, -48), "speed": 170.0}, {"wait": 0.5, "to": v(run, 0), "time": 0.3, "hide": True},
                        {"to": v(0, 0), "snap": True}])


# The way up, piece by piece. Every "to" is a place he can see: an edge, a step, a spring.
S5_STAIRS = f("dir l|to 1090|jump 16|to 995|jump 16|to 876|jump 16|to 756|jump 16|to 660|dir r|to 696|jump 16|to 838|jump 16|to 1019|jump 16")
S5_WALL = f("to 1130|grounded|jump 16|to 1220|dir 0|grounded|jump 16|grounded|dir l|to 1206|jump 16|to 1100")       # off the step at once, up the wall ...
S5_RIDE = f("to 1160|dir 0|up 200|wait 10|dir l|to 1110")                                                                # ... or down and up with it
S5_HILL = f("jump 16|to 991|jump 16|to 895|jump 16|to 796|jump 16|to 655|dir 0|grounded")
S5_RUNGS = f("jump 16|grounded|jump 16|grounded|jump 16|grounded")
S5_BRIDGE = f("wait 70|dir r|to 905|jump 16|grounded|jump 16|to 1010|grounded")
S5_LEFT = f("dir l|to 990|jump 16|to 866|dir 0|grounded|wait 45|dir l|to 798|jump 16|to 680|dir 0|grounded|up -425|wait 6|dir l|to 598|jump 16|to 474|dir 0|grounded|"
            "jump 16|grounded|jump 16|grounded|dir r|jump 16|to 560|grounded")
S5_RIGHT = f("to 1122|jump 16|aim 1164|launched|dir l|to 1056|grounded|jump 16|aim 1020|launched|dir r|to 1062|dir 0|aim 1068|launched|dir l|to 960|grounded")
S5_ON_L = f("to 610|dir 0|wait 22|jump 16|grounded|wait 45")          # turn round, up on what comes, and ride it under the ladder
S5_ON_R = f("to 902|dir 0|wait 22|jump 16|grounded|wait 45")
S5_HIGH = f("jump 16|dir 0|grounded|jump 16|grounded|jump 16|grounded|dir r|to 780|jump 16|to 884|grounded|jump 16|to 1019|jump 16|to 1120|grounded")
S5_DOWN = f("to 1224|grounded|dir l|to 1172|dir 0|grounded|dir r|clear 200")                             # after the door
S5_F2_RUN = S5_STAIRS + S5_WALL + S5_HILL + S5_RUNGS + S5_BRIDGE
S5_SOLUTION = S5_F2_RUN + S5_LEFT + S5_ON_L + S5_HIGH + S5_DOWN
S5_OTHER = S5_STAIRS + S5_RIDE + S5_HILL + S5_RUNGS + S5_BRIDGE + S5_RIGHT + S5_ON_R + S5_HIGH + S5_DOWN

STAGE5 = {
    "spawn": v(S5_X, 576), "kill_y": KILL_Y, "props": props(576, room_top=S5_TOP),
    "solids": [
        r(0, S5_TOP, 48, 720 - S5_TOP), r(1248, S5_TOP, 48, 720 - S5_TOP), r(48, 576, 1200, 144),
        # the mountain on the left, up to the second storey
        r(48, S5_F2, 432, 768), r(480, S5_F2, 168, 48), r(480, -144, 144, 240),
        # 1: stairs to the left, a row back to the right
        r(984, 528, 72, 48), r(864, 480, 72, 48), r(744, 432, 72, 96), r(624, 384, 72, 144), r(768, 336, 72, 24), r(936, 336, 84, 24),
        # 2: first storey, steps to the left, the place under the overhang, steps on the other side
        r(792, 192, 336, 48), r(960, 144, 96, 48), r(864, 96, 96, 96), r(792, 48, 72, 144), r(624, 48, 72, 24),
        r(888, -96, 48, 24), r(936, -144, 48, 72), r(984, S5_F2, 216, 48),
        # 3, on the left: three pillars; on the right: what the springs stand on
        r(792, -336, 48, 168), r(600, -432, 48, 168), r(396, -528, 48, 168), 
        # 4: the slab in two pieces, the ledge at the top
        r(528, S5_F3, 204, 48), r(780, S5_F3, 204, 48), r(1104, S5_F4, 96, 48),
    ],
    "nodes": [
        # 1
        s5_lift("Step", (1128, 336, 72, 12), 188, -144, first=1.0, rest=0.3, stay=1.0, speed=300.0),
        s5_rung("Wall1", 1200, 288), s5_rung("Wall2", 1200, 238),
        # 2
        block("Shove", r(432, 0, 192, 48), trigger_rect=r(630, 14, 60, 30), zone_require="grounded", steps=[{"wait": 0.35, "to": v(120, 0), "speed": 320.0}]),
        s5_rung("Rung1", 624, 0), s5_rung("Rung2", 624, -48), s5_rung("Rung3", 624, -96),
        block("Bridge", r(408, -96, 216, 48), trigger_rect=r(630, -130, 36, 30), zone_require="grounded", steps=[{"wait": 0.55, "to": v(264, 0), "speed": 400.0}]),
        # 3, on the left
        s5_lift("Foot1", (840, -192, 48, 24), 0, -144),
        s5_lift("Foot2", (648, -288, 48, 24), 96, -144, first=0.4),
        block("Foot3", r(444, -432, 48, 24), behind_terrain=False, trigger_rect=r(450, -466, 36, 30), zone_require="grounded", hold_triggers=[r(450, -466, 36, 30)],
              hold_require="grounded", hold_in_turn=True, loop=True,
              steps=[{"hold": 0, "wait": 0.35, "to": v(0, 216), "time": 0.8}, {"to": v(0, 240), "time": 0.1, "hide": True}, {"wait": 1.0, "to": v(0, 0), "snap": True, "show": True}]),
        s5_rung("Side1", 444, -480), s5_rung("Side2", 444, -528),
        # 3, on the right
        trap("Spring1", "spring_trap", {"pad_pos": v(1164, S5_F2)}),
        block("Runner", r(1068, -342, 48, 24), behind_terrain=False, trigger_rect=r(1070, -460, 64, 96), zone_require="airborne", steps=[{"to": v(-72, 0), "time": 0.25}]),
        trap("Spring2", "spring_trap", {"pad_pos": v(1092, -342), "ride": Path("../Runner")}),
        block("Comer", r(1104, -462, 48, 24), behind_terrain=False, trigger_rect=r(1056, -600, 48, 85), zone_require="airborne", steps=[{"to": v(-60, 0), "time": 0.25}]),
        trap("Spring3", "spring_trap", {"pad_pos": v(1128, -462), "ride": Path("../Comer")}),
        # 4
        s5_chaser("ChaserL", 528, 792, r(600, S5_F3 - 34, 40, 30)),
        s5_chaser("ChaserR", 936, 672, r(872, S5_F3 - 34, 40, 30)),
        block("Tile", r(732, S5_F3, 48, 48), behind_terrain=False, trigger_rect=r(738, S5_F3 - 34, 36, 30), zone_require="grounded",
              hold_triggers=[r(738, S5_F3 - 34, 36, 30)], hold_require="grounded", hold_in_turn=True, loop=True,
              steps=[{"hold": 0, "wait": 0.3, "to": v(0, 96), "time": 0.6}, {"to": v(0, 420), "time": 0.7, "hide": True}, {"wait": 1.5, "to": v(0, 0), "snap": True, "show": True}]),
        s5_rung("High1", 732, -672), s5_rung("High2", 732, -720), s5_rung("High3", 732, -768),
        block("Slide1", r(852, -816, 72, 12), behind_terrain=False, trigger_rect=r(858, -850, 60, 30), zone_require="grounded", hold_triggers=[r(858, -850, 60, 30)],
              hold_require="grounded", hold_in_turn=True, loop=True, steps=[{"hold": 0, "wait": 0.1, "to": v(-192, 0), "speed": 220.0}, {"wait": 0.4, "to": v(0, 0), "speed": 220.0}]),
        block("Slide2", r(996, -816, 72, 12), behind_terrain=False, trigger_rect=r(1002, -850, 60, 30), zone_require="grounded", hold_triggers=[r(1002, -850, 60, 30)],
              hold_require="grounded", hold_in_turn=True, loop=True, steps=[{"hold": 0, "wait": 0.1, "to": v(-192, 0), "speed": 220.0}, {"wait": 0.4, "to": v(0, 0), "speed": 220.0}]),
        # the door goes home
        trap("Exit", "moving_exit", {"anchors": [v(S5_X, S5_F4), v(S5_X, 576)], "triggers": [r(1116, S5_F4 - 60, 78, 56)], "hop_linear": True, "hop_time": 2.4}),
        block("Trapdoor", r(1200, S5_F4, 48, 48), steps=[{"to": v(-48, 0), "time": 0.12, "hide": True}], **follow("Exit")),
        block("Hatch", r(1200, S5_F2, 48, 48), steps=[{"wait": 0.9, "to": v(-48, 0), "time": 0.15, "hide": True}], **follow("Exit")),
    ],
    "def": d(mechanic="moving_block", solution=S5_SOLUTION, naive_dies=False, par=36.0, deaths=(5, 15),
             goal="He will remember every step of this climb. So will the door.", tags=["vertical", "reading", "timing", "relocate", "exit"]),
    "name": "Round Trip",
    "views": {"frames": [845, 1262]},
    "map": [
        ("R1", "R46-5-1: one very tall room; a staircase of blocks, and above it a row of small ones the other way", ["@terrain", "Step"], "RETAINED"),
        ("R2", "R46-5-3: a hill of steps, a small place beside it with a ladder over it, and as he stands there a slab comes out over his head's height", ["Shove"], "RETAINED"),
        ("R3", "R46-5-4: tall pillars, each higher than the last; each has a foot that carries him up along it", ["Foot1", "Foot2", "Foot3"], "RETAINED"),
        ("R4", "R46-5-5: springs on blocks in the air, and one slides away when he comes", ["Spring1", "Runner", "Spring2", "Spring3"], "RETAINED"),
        ("R5", "R46-5-6: a long slab; a pillar comes up behind him and walks after him, a piece of the slab goes down, and the ladder can only be reached from the top of the pillar",
         ["ChaserL", "ChaserR", "Tile"], "RETAINED"),
        ("R6", "R46-5-7: over the ladder a row of slabs that slide against him", ["Slide1", "Slide2"], "RETAINED"),
        ("R7", "R46-5-11: at the very top stands the door, and from there it goes all the way down to where he began", ["Exit", "@exit"], "RETAINED"),
        ("A1", "A46-5-1: a step sinks under him down to the ground: who stays on it is carried up twice as high, who jumps at once gets up the wall, who jumps late walks back to it. "
               "From then on it waits at the bottom, a lift for every later fall", ["Step", "Foot2"], "ADDED"),
        ("A2", "A46-5-2: the slab that throws him down stays out and is a stair the next time. The second one, higher up, looks the same and must not be fled from: it is the bridge", ["Shove", "Bridge"], "ADDED"),
        ("A3", "A46-5-3: two ways from the second storey: over the pillars (short, and a fall costs a storey) or over the springs (longer, and a fall costs nothing)",
         ["Foot1", "Foot2", "Foot3", "Spring1", "Spring2", "Spring3"], "ADDED"),
        ("A4", "A46-5-4: the third foot sinks like the two things before it, and does not come up again", ["Foot3"], "ADDED"),
        ("A5", "A46-5-5: the first spring runs away from him, the next one comes towards him: who runs after it as he has just learned jumps over it. Both stay where they went", ["Runner", "Comer"], "ADDED"),
        ("A6", "A46-5-6: whichever way he came, the pillar comes up behind his back; it pushes him over the piece that sinks, or he turns round and rides it", ["ChaserL", "ChaserR", "Tile"], "ADDED"),
        ("A7", "A46-5-7: the door falls through every floor down to the place he started from, and he goes after it: along the wall, past the lift that helps him up again", ["Exit", "Trapdoor", "Hatch"], "ADDED"),
    ],
    "wrong": [
        ("off the step when it is already sinking", S5_STAIRS + f("to 1160|dir 0|wait 45|jump 16|dir l|to 1090|dir 0|grounded|wait 20"), ["Step"], "falls"),
        ("look at the ladder first", S5_STAIRS + S5_WALL + S5_HILL + f("wait 200"), ["Shove"], "falls"),
        ("jump from the second slab as from the first", S5_STAIRS + S5_WALL + S5_HILL + S5_RUNGS + f("dir r|jump 16|wait 60|dir 0|wait 60"), ["Bridge"], "falls"),
        ("reference: trust every foot of every pillar", S5_F2_RUN + S5_LEFT[:S5_LEFT.index("to 474") + 3] + f("wait 120"), ["Foot3"], "falls"),
        ("run after the third spring as after the second", S5_F2_RUN + S5_RIGHT[:S5_RIGHT.index("to 1062")] + f("to 1128|dir 0|wait 120"), ["Comer"], "falls"),
        ("wait under the ladder", S5_F2_RUN + S5_LEFT + f("to 750|dir 0|wait 200"), ["Tile"], "falls"),
        ("take a breath on the row", S5_F2_RUN + S5_LEFT + S5_ON_L + S5_HIGH[:S5_HIGH.index("to 884") + 2] + f("dir 0|wait 30|dir r|wait 60|dir 0|wait 60"), ["Slide1"], "falls"),
    ],
    "why": "The reference took the owner 27 minutes, because the mistakes near the top send him all the way back. Ours is a third as high, and what threw him down once carries him up the next time. "
           "What is hard is that the mountain does everything twice, and the second time means something else.",
    "decisions": [
        "Nothing kills. \"deaths\" = falls",
        "Our choice: harder must not mean longer. 26 s for somebody who knows it; a fall costs one storey, at most two, and the second climb is shorter: the lift waits at the bottom, both slabs stay out, both springs stay where they went",
        "Mirrored: the reference starts at the left and has its shaft at the left; ours starts at the right and the door comes down on the right",
        "The reference's top (R46-5-11) shoves him down a shaft to the start, 21 minutes into the stage (the hole that opens in the floor is the shelter from it). Ours sends the door there instead: the long fall is the way to it",
        "Left out: the ladder in the shaft, the block with eyes, the floor that is drawn back, the blocks that shrink by the clock: length, and the ideas of other stages and levels",
        "The holes the door has broken stay open: the slow ones find their way down too",
        "No clock in the room: everything answers a step of his",
    ],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
