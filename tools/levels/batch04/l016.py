# Level 016 · The Devil's Door (D5). Phase 4.4 Batch 04 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch04_l16_measured.md (authoritative), design input: docs/BATCH_04_RESEARCH_REPORT.md §7.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint; world x = reference play px + 8,
# y 1:1. Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "The Devil's Door",
    "reference": "reference L16",
    "goal": "The last door of Part 1 never stays where it was: survive what guards it, then go back for it.",
    "tags": ["saw", "exit", "teleport", "finale"],
}

KILL_Y = 780.0


def right_at(x, y, h, w=8):
    """A line that a Nib walking right reaches when his centre is at x (his front edge is 12 pt ahead)."""
    return r(x + 12, y, w, h)


def left_at(x, y, h, w=8):
    """The same for a Nib walking left."""
    return r(x - 12 - w, y, w, h)


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


# ---- 016·1 Two Pockets: one 48 pt corridor (no jump) between two stair pockets ---------------------------------
S1_F = 384.0
S1_LINE_B = right_at(855, 336, 48)
S1_STAIRS = [r(48, 0, 48, 192), r(96, 0, 48, 240), r(144, 0, 48, 288),
             r(1104, 0, 48, 288), r(1152, 0, 48, 240), r(1200, 0, 48, 192)]
S1_CHASE = [{"to": v(50, S1_F), "time": 0.13}, {"to": v(745, S1_F), "speed": 270.0}]
S1_TELE_T = 0.93                   # burst → Nib reappears (measured)


def chaser(name, **kw):
    """Saw A: a half disc grows out of the left wall in 0.13 s, rolls right at 270 pt/s and parks at x 745."""
    return saw(name, v(25, S1_F), 23, start_hidden=True, behind_terrain=True, **kw)


S2_TO_GAP = ["dir r", "jump 30", "grounded", "jump 30", "grounded", "wait 220", "to 566", "jump 30", "grounded"]
S2_TO_FAR = S2_TO_GAP + ["to 757", "dir 0", "wait 125", "to 840", "dir 0", "wait 80", "to 858", "jump 30", "grounded"]
S3_ON_PAD = ["to 262", "jump 19", "dir 0", "launched"]
S3_ON_PLATFORM = S3_ON_PAD + ["wait 110", "launched", "dir r", "to 440", "dir 0", "grounded"]
S3_TO_TOP = S3_ON_PLATFORM + ["to 468", "jump 30", "grounded", "to 608", "jump 30", "grounded", "wait 20"] \
    + ["jump 30", "grounded", "wait 8"] * 3
S4_TO_B3 = ["jump 2", "grounded", "dir r", "to 543", "jump 2", "grounded", "dir l", "to 430", "dir r", "to 1100", "wait 12",
            "dir 0", "jump 2", "grounded"]
S4_TO_B4 = S4_TO_B3 + ["dir l", "jump 2", "grounded", "to 620", "dir 0", "jump 2", "grounded", "dir l", "to 550", "jump 2",
                       "to 311", "dir 0", "grounded", "wait 4"]
S4_TO_B5 = S4_TO_B4 + ["jump 2", "wait 8", "dir r", "to 481", "dir 0", "grounded", "jump 2", "dir r", "grounded", "dir l",
                       "to 615", "dir 0", "jump 2", "grounded", "wait 4"]
S4_TO_COLUMN = ["dir r", "jump 2", "grounded", "to 1100", "wait 12", "dir 0", "jump 2", "grounded"]
S1_TO_STAMP = ["to 866", "dir 0", "wait 46", "dir l", "to 166", "dir 0", "wait 210", "dir r", "to 1000", "wait 70"]

# ---- 016·2 One Slab: top y 288, 240 deep, void around it ---------------------------------------------------------
S2_T, S2_H = 288.0, 240.0


S2_GONE = 600.0    # a falling piece goes past the kill line (780), so it can never bring a rider back up
S2_LOW = 36.0      # a pusher Nib can hop: the reference block is 49 px under a 63 px jump and a 14 px Nib; with our 60 pt
                   # jump and 24 pt Nib 48 pt would leave a 2 frame window, 36 pt leaves about 7


def slab(x, w):
    return r(x, S2_T, w, S2_H)


def pusher_steps(dx, speed=200.0):
    """Rise to hop height, slide left, sink away."""
    return [{"to": v(0, -S2_LOW), "time": 0.13}, {"to": v(dx, -S2_LOW), "speed": speed},
            {"to": v(dx, 0), "time": 0.12, "hide": True}]


def block(name, rect, **kw):
    """A terrain-look MovingBlock that comes out of / goes into the terrain behind it."""
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


# ---- 016·3 Nine Dots: ledges y 528, platform y 240, ceiling 48 ----------------------------------------------------
S3_L, S3_P = 528.0, 240.0
S3_BOMB2 = 528.0


def dot(name, x, y, bomb=False):
    """An ember; a bomb keeps the same look (owner decision D4, as the reference)."""
    p = {"pos": v(x, y), "radius": 8.0}
    if bomb:
        p.update(kind=1, disguise=True)
    return trap(name, "pickup", p)


def stair(name, x, y):
    """A solid 48 pt cell drawn as an ember."""
    return trap(name, "hidden_platform", {"platform_rect": r(x, y, 48, 48), "reveal": 0, "dot_look": True,
                                          "dot_radius": 8.0})


# ---- 016·4 Both Sides: one slab y 336–384 in a room that wraps top ↔ bottom; a jump is a gravity flip --------------
S4_T, S4_B = 336.0, 384.0
S4_R0, S4_R1, S4_GROW = 30.0, 52.0, 17.0       # saw radius on entry / at the end (reaches through the slab) / s to get there


def s4_btn(i, x, top, w=32, after=None):
    """Button i: a terrain nub on top of (or hanging under) the slab; rises when button i-1 is pressed, works only
    from its own side and only once it is out; a pressed button sinks and emits its second step (first for button 1)."""
    y, out_ = (S4_T, -12.0) if top else (S4_B - 12.0, 12.0)
    zone = r(x, S4_T - 30, w, 30) if top else r(x, S4_B, w, 30)
    press = {"to": v(0, 0), "time": 0.08, "hide": True}
    kw = dict(solid=False, crush=False, nub=True, nub_base=v(0, 1 if top else -1), hold_triggers=[zone],
              hold_require="floor" if top else "ceiling", hold_in_turn=True, behind_terrain=True)
    if after is None:
        return block("Btn%d" % i, r(x, y + out_, w, 12), trigger_rect=zone, zone_require="floor" if top else "ceiling",
                     **dict(kw, hold_triggers=[], hold_in_turn=False), steps=[dict(press, to=v(0, -out_))])
    return block("Btn%d" % i, r(x, y, w, 12), start_hidden=True, **s4_after(after), **kw,
                 steps=[{"to": v(0, out_), "time": 0.12}, dict(press, hold=0)])


def s4_after(i, n=None):
    """Fired by the press of button i."""
    return {"fire_with": Path("../Btn%d" % i), "fire_signal": Sn("step_started"), "fire_count": n or (1 if i == 1 else 2)}


S4_LID = [336.0, 240.0, 192.0, 146.0, 97.0, 48.0]     # the niche ceiling after button 0, 1, … 5


def s4_lid(i):
    """The piece of the block that button i takes out of the niche (it slides up into the block above). Lid 1 is drawn in
    front of the door: the reference shows no door before button 1."""
    y, h = S4_LID[i], S4_LID[i - 1] - S4_LID[i]
    return block("Lid%d" % i, r(1200, y, 48, h), behind_terrain=i != 1, **s4_after(i), steps=[{"to": v(0, -h), "time": 0.15, "hide": True}])


def s4_spikes(name, x, n, top, after):
    p = {"spikes_pos": v(x, S4_T - 15 if top else S4_B), "count": n, "tall": True, "up_time": -1.0}
    if not top:
        p["ceiling"] = True
    return trap(name, "hidden_spikes", dict(p, **s4_after(after)))


def s4_saw(name, x, y, d, delay):
    return saw(name, v(x, y), S4_R1, regrow_from=S4_R0, regrow_time=S4_GROW, patrol_on_fire=True, behind_terrain=True,
               patrol_a=v(24, y), patrol_b=v(1272, y), patrol_dir=d, patrol_speed=230.0,
               fire_with=Path("../FirstInput"), chain_delay=delay)


# ---- 016·5 The Long Way Back: a bare floor y 384 whose ends kill; six bumps that tire Nib for good -----------------
S5_F = 384.0
S5_BUMPS = [(299, 180.0), (442, 115.0), (588, 90.0), (731, 62.0), (877, 61.0), (1019, 47.0)]   # x, walk speed after it
S5_DEVIL_R = 300.0
# The devil comes in from outside the room, as in the reference. Measured again on l16s5_a9 (2026-12-18): its centre is at
# our x 1495 7.40 s after the door runs (6.8 s in the first notes was the first sight of its edge), 115 px/s.
S5_DEVIL_X = 1640.0
S5_DEVIL_T = round(7.40 - (S5_DEVIL_X - 1495.0) / 116.0, 2)
S5_HOP = ["dir r", "to 834", "jump 30"]


def s5_bump(i):
    x, _speed = S5_BUMPS[i]
    return block("Bump%d" % (i + 1), r(x, S5_F - 12, 26, 12), solid=False, crush=False, nub=True, nub_base=v(0, 1),
                 trigger_rect=r(x, 200, 26, 184), steps=[{"to": v(0, 8), "time": 0.1}],
                 switch_rect=right_at(994, 200, 184), switch_require="any",
                 switch_steps=[{"wait": 0.25, "to": v(0, 12), "time": 0.15, "hide": True}])


def s5_tire(i):
    return trap("Tire%d" % (i + 1), "control_rule", {"apply_base": False, "show_cue": False,
                "fire_run_speed": S5_BUMPS[i][1], "fire_with": Path("../Bump%d" % (i + 1))})


STAGES = [
    {
        "spawn": v(121, S1_F), "kill_y": KILL_Y, "props": ref_props(S1_F),
        "solids": walls() + S1_STAIRS + [r(192, 0, 912, 336), ground(48, 48, S1_F), ground(144, 1104, S1_F)],
        "nodes": [
            chaser("SawA", trigger_rect=right_at(331, 336, 48), vanish_with=Path("../SawB"), vanish_count=2,
                   steps=S1_CHASE),
            saw("SawB", v(1128, S1_F), 23, start_hidden=True, behind_terrain=True, trigger_rect=S1_LINE_B,
                steps=[{"rise": 0.07, "z": 0}, {"wait": 0.73, "to": v(264, S1_F), "speed": 214.0},
                       {"wait": 0.95, "hide": True}]),
            saw("WallSaw", v(26, 360), 22, start_hidden=True, behind_terrain=True, fire_with=Path("../SawB"),
                fire_signal=Sn("step_started"), fire_count=2, chain_delay=4.04 + 0.1,
                steps=[{"to": v(50, 360), "time": 0.13}, {"wait": 0.75, "hide": True}]),
            trap("Teeth", "hidden_spikes", {
                "spikes_pos": v(240, 336), "count": 36, "ceiling": True, "up_time": -1.0, "sweep_speed": 450.0,
                "armed_by": Path("../WallSaw"), "trigger_rect": right_at(735, 336, 48),
                "retract_with": Path("../Stamp"), "retract_signal": Sn("used")}),
            trap("Stamp", "teleporter", {
                "tile_rect": r(1058, 384, 46, 48), "exit_feet": v(181, S1_F), "travel_time": S1_TELE_T,
                "uses_to_fire": 0, "one_shot": True, "start_hidden": True, "block_look": True,
                "armed_by": Path("../WallSaw"), "approach_rect": right_at(955, 336, 48),
                "steps": [{"on": "approach", "show": True}, {"to": v(0, -48), "time": 0.13}]}),
            chaser("SawA2", fire_with=Path("../Stamp"), fire_signal=Sn("used"), chain_delay=S1_TELE_T + 1.2,
                   vanish_with=Path("../Exit"), vanish_signal=Sn("triggered"), steps=S1_CHASE),
            trap("Exit", "moving_exit", {
                "anchors": [v(1176, S1_F), v(120, S1_F), v(72, S1_F)],
                "triggers": [r(1144, 336, 8, 48), left_at(240, 336, 48)],
                "hop_times": [0.13, 0.2], "hop_arcs": [-120.0, 0.0], "zones_in_turn": True}),
            trap("Pit", "collapsing_floor", {
                "segment_rect": r(96, S1_F, 48, 336), "trigger_rect": left_at(240, 336, 48), "shake_time": 0.0,
                "armed_by": Path("../Exit")}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Wake both saws, run back, wait them out, take the stamp, then race to the far door and back.",
            "mechanic": "moving_exit",
            "tags": ["saw", "chase", "teleport", "exit", "backtrack", "low_ceiling", "keep_moving", "finale"],
            "par": 24.0, "deaths": (6, 14),
            "naive_dies": False,    # the door ends at the left: the naive check would run left, away from every trap
            "solution": S1_TO_STAMP + ["to 1138", "dir l", "to 172", "jump 30", "to 76", "clear 60"],
        },
        "name": "Two Pockets",
        "views": {"frames": [215, 1375]},
        "map": [
            ("R1", "R16-1-1: saw A grows out of the left wall once Nib is a third of the way in, rolls after him at "
                   "270 pt/s, parks at x 745 and sinks the moment saw B rolls", ["SawA"], "RETAINED"),
            ("R2", "R16-1-2: saw B pops up by the door, stands 0.8 s, rolls left at 214 pt/s down the whole corridor and "
                   "parks by the left pocket", ["SawB"], "RETAINED"),
            ("R3", "R16-1-3: a half saw grows out of the left wall when B parks; both vanish 0.85 s later", ["WallSaw"],
             "RETAINED"),
            ("R4", "R16-1-4: ceiling teeth run along the corridor behind Nib at 450 pt/s; gone "
                   "after the teleport", ["Teeth"], "RETAINED"),
            ("R5", "R16-1-5: a block of concentric squares rises in front of the right pocket; touching it puts Nib back "
                   "at the left pocket", ["Stamp"], "RETAINED"),
            ("R6", "R16-1-6: the door jumps to the left pocket when Nib gets to it", ["Exit"], "RETAINED"),
            ("R7", "R16-1-7: as Nib comes back the door slides 48 pt left and a pit opens where it stood",
             ["Exit", "Pit"], "RETAINED"),
            ("A1", "A16-1-1: 1.2 s after the teleport saw A comes again, parks, and sinks when the door jumps",
             ["SawA2"], "ADDED"),
        ],
        "wrong": [
            ("walk straight to the door", ["dir r", "wait 400"], ["SawA", "SawB"]),
            ("wait in the corridor", ["to 866", "dir 0", "wait 400"], ["SawB"]),
            ("stop after the teleport", S1_TO_STAMP + ["dir 0", "wait 400"], ["Stamp", "SawA2"]),
            ("walk to the door's new place", S1_TO_STAMP + ["to 1138", "dir l", "wait 400"], ["Exit", "Pit"]),
        ],
        "why": "In the reference the walk after the teleport is free; ours sends saw A out again, so the second crossing "
               "is a race too.",
        "decisions": [
            "The teeth run on at 450 pt/s and never fill the row at once (video re-check, batch04_unknown_triage.md)",
            "UNKNOWN: whether the ceiling teeth kill. Ours hang 12 pt into a 48 pt corridor: a walking Nib (36 pt) fits "
            "under them, a jump into them kills",
            "UNKNOWN: whether B rolls 0.8 s after it pops or when A parks (always together in the reference) → 0.8 s after "
            "it pops, and A sinks on that signal",
            "MovingExit zones_in_turn: Nib crosses the second line long before the door's first hop; without it the door "
            "never slid and the pit could be walked past (found by the wrong-route probe)",
        ],
    },
    # 016·2 One Slab — a slab over the void: drop piece, pusher, big shove, gap + lip, pillar, door column.
    {
        "spawn": v(121, S2_T), "kill_y": KILL_Y, "props": ref_props(S2_T),
        # the slab x 96–1200 is one piece to the eye; the parts between these solids are the traps
        "solids": walls() + [r(48, 0, 1200, 144), slab(96, 48), slab(192, 192), slab(432, 384), slab(960, 192)],
        "nodes": [
            trap("FirstMove", "first_input", {}),
            block("Drop", slab(144, 48), fire_with=Path("../FirstMove"),
                  steps=[{"to": v(0, S2_GONE), "time": 0.4, "hide": True}]),
            block("DropBack", slab(144, 48), start_hidden=True, fire_with=Path("../Shove"), chain_delay=0.3,
                  steps=[{"to": v(0, 428), "snap": True, "show": True}, {"to": v(0, 0), "time": 0.3}]),
            block("Pusher", r(288, S2_T, 48, S2_LOW), start_hidden=True, trigger_rect=r(192, 190, 60, 98),
                  zone_require="grounded", steps=pusher_steps(-108)),
            block("Shove", r(672, S2_T, 48, 96), start_hidden=True, trigger_rect=right_at(592, 190, 98), steps=[
                {"to": v(0, -96), "time": 0.13}, {"to": v(-522, -96), "speed": 430.0},
                {"to": v(-522, 0), "time": 0.12, "hide": True}]),
            # the gap under the carried Nib: open from just behind him until the shove has parked
            block("MidGap", slab(384, 48), fire_with=Path("../Shove"), chain_delay=0.13 + 0.72, steps=[
                {"to": v(0, S2_GONE), "time": 0.15, "transient": True}, {"to": v(0, 0), "wait": 0.5, "time": 0.25}]),
            block("Pusher2", r(648, S2_T, 48, S2_LOW), start_hidden=True, armed_by=Path("../MidGap"),
                  trigger_rect=right_at(586, 190, 98), zone_dir=1, steps=pusher_steps(-500, 330.0)),
            block("Gap", slab(864, 96), trigger_rect=right_at(755, 190, 98),
                  steps=[{"to": v(0, 0), "size": v(4, S2_H), "time": 0.13, "hide": True}]),
            block("Lip", slab(816, 48), fire_with=Path("../Gap"), chain_delay=0.4, steps=[
                {"to": v(0, S2_GONE), "time": 0.3, "transient": True}, {"to": v(0, 0), "wait": 1.05, "time": 0.25}]),
            block("Pillar", r(960, S2_T, 48, 96), start_hidden=True, trigger_rect=right_at(836, 190, 98),
                  trigger_delay=0.3, steps=[{"to": v(0, -96), "time": 0.13},
                                            {"to": v(0, 0), "wait": 0.35, "time": 0.2, "hide": True}]),
            block("DoorColumn", slab(1152, 48), trigger_rect=right_at(1112, 190, 98), behind_terrain=False,
                  steps=[{"to": v(48, 0), "time": 0.2}]),
            trap("Exit", "moving_exit", {"anchors": [v(1176, S2_T), v(1224, S2_T)], "triggers": [],
                                         "hop_linear": True, "hop_time": 0.2, "hop_open": [True],
                                         "fire_with": Path("../DoorColumn")}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Hop what pushes you back, ride out the shove, then read the gap, its lip and its pillar.",
            "mechanic": "moving_block",
            "tags": ["push", "carry", "drop", "exit", "backtrack", "timing", "patience", "multi_trap"],
            "par": 24.0, "deaths": (6, 14), "naive_dies": True,
            "solution": S2_TO_FAR + ["to 1114", "jump 30", "clear 120"],
        },
        "name": "One Slab",
        "map": [
            ("R1", "R16-2-1: the slab piece in front of the spawn falls away at Nib's first move; it comes back during "
                   "the big shove", ["FirstMove", "Drop", "DropBack"], "RETAINED"),
            ("R2", "R16-2-2: a block rises where Nib lands and shoves him back into that shaft; a second jump on landing "
                   "clears it", ["Pusher"], "RETAINED"),
            ("R3", "R16-2-3: a 96 pt block carries Nib back to the start at 430 pt/s while a gap opens and closes behind "
                   "him; once per life", ["Shove", "MidGap"], "RETAINED"),
            ("R4", "R16-2-4: a 96 pt gap opens ahead; 0.4 s later its left lip drops and comes back 1.6 s after that",
             ["Gap", "Lip"], "RETAINED"),
            ("R5", "R16-2-5: 0.4 s after Nib reaches the lip a 96 pt pillar rises on the far side, then sinks",
             ["Pillar"], "RETAINED"),
            ("R6", "R16-2-6: the end of the slab slides away with the door and leaves a 48 pt gap",
             ["DoorColumn", "Exit"], "RETAINED"),
            ("A1", "A16-2-1: on the walk back after the shove a second low pusher rises ahead of Nib", ["Pusher2"],
             "ADDED"),
        ],
        "wrong": [
            ("walk on at the start", ["dir r", "wait 60"], ["Drop"]),
            ("jump the hole and walk on", ["dir r", "jump 30", "grounded", "wait 120"], ["Pusher"]),
            ("walk into the gap", S2_TO_GAP + ["wait 120"], ["Gap"]),
            ("wait on the lip", S2_TO_GAP + ["to 840", "dir 0", "wait 120"], ["Gap", "Lip"]),
            ("jump as soon as you reach the lip", S2_TO_GAP + ["to 846", "jump 30", "wait 90"], ["Gap", "Pillar"]),
            ("walk into the door", S2_TO_FAR + ["wait 120"], ["DoorColumn"]),
        ],
        "why": "In the reference the walk back after the shove is free; ours puts a second pusher in it, just before the "
               "gap that needs patience.",
        "decisions": [
            "Pushers are 36 pt high, not 48: our jump is 60 pt (reference 63) and Nib 24 pt wide (reference 14)",
            "Falling pieces go 600 pt down, past the kill line: at 480 pt the lip brought a waiting Nib back up alive",
            "UNKNOWN: pusher 1 and the big shove, position or time (one value each) → position, as the other traps here",
            "The pillar rises 0.3 s after Nib reaches the lip (reference 0.4 s): at 0.4 s our Nib landed past it without "
            "stopping; the reference logic is that a hurried jump meets it in the air",
            "UNKNOWN: whether the pillar rises again on a second approach → once per life",
        ],
    },
    # 016·3 Nine Dots — pickups, two bombs and stairs that all look the same; a heli pad; the stamp on the stairs is
    # the way on: three more hops on the moving stamp under the platform.
    {
        "spawn": v(76, S3_L), "kill_y": KILL_Y, "props": ref_props(S3_L),
        "solids": walls() + [r(48, 0, 1200, 48), ground(48, 288, S3_L), ground(960, 288, S3_L),
                             r(432, S3_P, 192, 48), r(672, S3_P, 192, 48)],
        "nodes": [
            dot("Dot1", 119, 502), dot("Dot2", 216, 502), dot("Dot3", 310, 502, bomb=True),
            dot("Dot4", S3_BOMB2, S3_P - 26, bomb=True),
            block("HeliBlock", r(348, 585, 24, 24), behind_terrain=False, trigger_rect=right_at(296, 300, 228),
                  steps=[{"to": v(0, -336), "speed": 100.0}]),
            trap("Heli", "spring_trap", {"pad_pos": v(360, 585), "launch": -869.0, "ride": Path("../HeliBlock"), "stand_slop": 5.0,
                 "steps": [{"wait": 2.75}, {"launch": -769.0}]}),
            ("spikes", "HeliSpikes", {"position": v(336, 48), "count": 2, "direction": "d", "visual_hazard": True}),
            trap("Trapdoor", "collapsing_floor", {"segment_rect": r(624, S3_P, 48, 48),
                 "trigger_rect": right_at(592, 140, 100), "shake_time": 0.0}),
            stair("Stair1", 720, 192), stair("Stair2a", 768, 192), stair("Stair2", 768, 144),
            stair("Stair3b", 816, 192), stair("Stair3a", 816, 144), stair("Stair3", 816, 96),
            trap("Stamp", "teleporter", {
                "tile_rect": r(866, 0, 48, 48), "exit_feet": v(455, 343), "travel_time": 0.7, "uses_to_fire": 0,
                "start_hidden": True, "block_look": True, "approach_rect": r(820, 48, 40, 48),
                "steps": [{"on": "approach", "show": True}, {"to": v(0, 48), "time": 0.15}]}),
            trap("Mover", "teleporter", {
                "tile_rect": r(297, 629, 40, 40), "exit_points": [v(599, 380), v(744, 380), v(896, 380)], "travel_time": 0.7,
                "start_hidden": True, "block_look": True, "fire_with": Path("../Stamp"), "fire_signal": Sn("used"),
                "chain_delay": 0.25, "uses_to_fire": 99,
                "steps": [{"show": True}, {"to": v(663, 0), "time": 663.0 / 158.0, "hide": True}]}),
            ("exit", "Exit", {"position": v(1176, S3_L)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "The same dot is a coin, a bomb or a step; the stamp at the top is not a wall, it is the way on.",
            "mechanic": "teleporter",
            "tags": ["teleport", "pickup", "spring", "fake", "hidden", "disguise", "precision_jump", "reading"],
            "par": 24.0, "deaths": (8, 18), "naive_dies": True,
            "solution": S3_TO_TOP + ["dir r", "wait 25", "dir 0", "wait 98", "dir r", "wait 14", "dir 0", "wait 40", "dir r",
                                     "wait 100", "clear 160"],
        },
        "name": "Nine Dots",
        "map": [
            ("R1", "R16-3-1: the first two dots are pickups and change nothing", ["Dot1", "Dot2"], "RETAINED"),
            ("R2", "R16-3-2: the third dot looks the same and is a bomb", ["Dot3"], "RETAINED"),
            ("R3", "R16-3-3: the heli pad rises at 100 pt/s, bounces Nib all the way and stays at the top; a bounce while "
                   "it nears the top reaches the ceiling spikes", ["HeliBlock", "Heli"], "RETAINED"),
            ("R4", "R16-3-4: a trapdoor opens in the platform as Nib reaches it", ["Trapdoor"], "RETAINED"),
            ("R5", "R16-3-5: six more dots are solid, invisible stair cells",
             ["Stair1", "Stair2", "Stair2a", "Stair3", "Stair3a", "Stair3b"], "RETAINED"),
            ("R6", "R16-3-6: on the top step a stamp comes out of the ceiling and fills the only way on; touching it puts "
                   "Nib under the platform", ["Stamp"], "RETAINED"),
            ("R7", "R16-3-7: a second stamp then crosses the chasm at 158 pt/s; each touch puts Nib out one place further "
                   "on, and the third one reaches the right ledge", ["Mover"], "RETAINED"),
            ("A1", "A16-3-1: a fourth dot of the same look on the platform is a bomb too, just before the trapdoor",
             ["Dot4"], "ADDED"),
        ],
        "wrong": [
            ("walk into the third dot", ["dir r", "wait 90"], []),
            ("ride the pad to the top", S3_ON_PAD + ["wait 240"], ["HeliBlock", "Heli"]),
            ("walk into the fourth dot", S3_ON_PLATFORM + ["dir r", "wait 60"], ["Heli"]),
            ("walk over the trapdoor", S3_ON_PLATFORM + ["to 468", "jump 30", "grounded", "wait 70"], ["Trapdoor"]),
            ("fall without steering after the stamp", S3_TO_TOP + ["dir r", "wait 25", "dir 0", "wait 170"],
             ["Stamp", "Mover"]),
            ("hold right after the stamp", S3_TO_TOP + ["dir r", "wait 130"], ["Stamp", "Mover"]),
        ],
        "why": "The reference hides one bomb among the dots; ours puts a second one on the platform, where Nib already "
               "watches for the trapdoor.",
        "decisions": [
            "Owner decision D4 (2026-12-18): the bombs keep the look of the pickups, as in the reference",
            "The pad's bounce is stronger while it rises (it adds its own speed, as in the reference) and normal at the top",
            "The moving stamp puts Nib out at fixed places (x 599, 744, 896): video re-check, batch04_unknown_triage.md row 7",
            "The pad never comes down, as in the reference: a Nib who lets it go up alone must drop into the chasm (or the "
            "bomb) to try again. Both are within 1 s, so it is a dead end, not a softlock",
            "UNKNOWN: side contact with the moving stamp → a teleport from any side; a fifth hop was never seen",
        ],
    },
    # 016·4 Both Sides
    {
        "spawn": v(80, S4_T), "kill_y": 2000.0, "props": dict(ref_props(S4_T), wrap_room=True),
        "solids": walls() + [r(48, S4_T, 1200, 48), r(1152, 48, 48, 288)],
        "nodes": [
            trap("Flip", "control_rule", {"gravity_flip": True, "flip_gravity": 2280.0, "flip_max_fall": 720.0,
                                          "flip_in_air": False, "flip_grace_frames": 5, "show_cue": False}),
            trap("FirstInput", "first_input", {}),
            s4_saw("Saw1", 1200, S4_T, -1, 0.55),
            s4_saw("Saw2", 14, S4_B, 1, 1.06),     # inside the wall at rest: at x 24 six points of it stuck out
            block("Notch", r(1200, S4_B, 48, 48), **s4_after(1), steps=[{"to": v(0, -48), "time": 0.15, "hide": True}]),
            *[s4_lid(i) for i in range(1, 6)],
            s4_btn(1, 297, False),
            s4_btn(2, 445, True, 24, after=1),
            s4_btn(3, 1114, False, 30, after=2),
            s4_btn(4, 299, True, 24, after=3),
            s4_btn(5, 585, False, 30, after=4),
            s4_spikes("Spikes3", 1064, 2, False, 2),
            s4_spikes("Spikes4", 339, 2, True, 3),
            s4_spikes("Spikes5a", 528, 2, False, 4),
            s4_spikes("Spikes5b", 633, 2, False, 4),
            ("exit", "Exit", {"position": v(1224, S4_T)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "A jump turns the room over: press five buttons on both sides of one slab, between two growing saws.",
            "mechanic": "control_rule",
            "tags": ["controls", "inversion", "saw", "switch", "timing", "spikes", "multi_trap", "reading"],
            "par": 32.0, "deaths": (8, 18), "naive_dies": True,
            "solution": S4_TO_B5 + S4_TO_COLUMN + ["wait 18", "jump 2", "grounded", "wait 4", "jump 2", "grounded", "dir r",
                                                   "to 1222", "dir 0", "jump 2", "clear 160"],
        },
        "name": "Both Sides",
        "map": [
            ("R1", "R16-4-1: a jump flips gravity; Nib leaves through the top, comes in from the bottom and stands on the "
                   "other side of the slab about 1 s later", ["Flip", "@stage.wrap_room"], "RETAINED"),
            ("R2", "R16-4-2: 0.55 s after the first input a half saw rolls out of the right block along the top at 230 pt/s "
                   "and bounces end to end for good", ["FirstInput", "Saw1"], "RETAINED"),
            ("R3", "R16-4-3: 1.1 s after the first input a second one does the same under the slab, from the left", ["Saw2"],
             "RETAINED"),
            ("R4", "R16-4-4: both saws grow for 17 s, until each one reaches through the slab", ["Saw1", "Saw2"],
             "RETAINED"),
            ("R5", "R16-4-5: button 1, under the slab: the notch goes, the door niche opens behind the column and button 2 "
                   "comes out on top", ["Btn1", "Notch", "Lid1", "Btn2"], "RETAINED"),
            ("R6", "R16-4-6: button 2 raises the niche ceiling and brings button 3 under the far end", ["Lid2", "Btn3"],
             "RETAINED"),
            ("R7", "R16-4-7: button 3 raises it again and brings button 4 on top, with spikes right of it",
             ["Lid3", "Btn4", "Spikes4"], "RETAINED"),
            ("R8", "R16-4-8: button 4 raises it again and brings button 5 under the slab, between two spike rows",
             ["Lid4", "Btn5", "Spikes5a", "Spikes5b"], "RETAINED"),
            ("R9", "R16-4-9: button 5 opens the niche to the sky: only a fall through the wrap reaches the door", ["Lid5"],
             "RETAINED"),
            ("A1", "A16-4-1: two spikes come out with button 3, just left of it: no walking on and off it under the slab",
             ["Spikes3"], "ADDED"),
        ],
        "wrong": [
            ("wait on top", ["dir r", "wait 1", "dir 0", "wait 400"], ["Saw1"]),
            ("run right and jump the saw", ["dir r", "wait 160"], ["Saw1"]),
            ("wait under the slab", ["jump 2", "grounded", "wait 120"], ["Saw2"]),
            ("walk left from button 3", S4_TO_B3 + ["dir l", "wait 90"], ["Btn3", "Spikes3"]),
            ("flip right from button 4 at once", S4_TO_B4 + ["jump 2", "dir r", "wait 120"], ["Btn4", "Spikes5a"]),
            ("run for the door behind the top saw", S4_TO_B5 + ["dir r", "jump 2", "grounded", "jump 2", "grounded",
                                                               "to 1222", "dir 0", "jump 2", "wait 120"], ["Btn5", "Lid5"]),
        ],
        "why": "The reference room and its five buttons; the spikes beside button 3 take away the walk back under the slab, "
               "so the way to button 4 needs two more flips.",
        "decisions": [
            "The column never opens, and the saws stop growing at 17 s (video re-check, batch04_unknown_triage.md 11, 12)",
            "The right spike row by button 5 stands 8 pt further right than the reference's: our Nib is 24 pt wide, not 14",
            "UNKNOWN: a button pressed from the other side of the slab → works only from its own side",
            "UNKNOWN: the door niche is seen from the first button on, as in the reference: it shows the goal, not a trap",
        ],
    },
    # 016·5 The Long Way Back
    {
        "spawn": v(121, S5_F), "kill_y": KILL_Y, "props": dict(ref_props(S5_F), open_sides=True),
        "solids": [r(0, S5_F, 1296, 336)],
        "nodes": [
            # the base rule: every Restart gives Nib the full walk back (the six Tire rules only fire; without it a
            # death kept the slow walk, owner's OPPO play 2026-12-19)
            trap("Phys", "control_rule", {"show_cue": False}),
            *[s5_bump(i) for i in range(6)],
            *[s5_tire(i) for i in range(6)],
            saw("Roller", v(1330, S5_F), 20, start_hidden=True, behind_terrain=True, fire_with=Path("../Bump4"),
                steps=[{"to": v(-40, S5_F), "speed": 230.0, "hide": True}]),
            trap("Exit", "moving_exit", {
                "anchors": [v(1176, S5_F), v(72, S5_F), v(218, S5_F)],
                "triggers": [right_at(994, 200, 184), left_at(305, 200, 184)], "zones_in_turn": True,
                "hop_times": [0.58, 1.12], "hop_wrap": [True, False], "hop_linear": True, "hop_open": [False, True]}),
            saw("Devil", v(S5_DEVIL_X, 120), S5_DEVIL_R, start_hidden=True, behind_terrain=True, cog=True,
                fire_with=Path("../Exit"), chain_delay=S5_DEVIL_T, steps=[{"to": v(-320, 120), "speed": 116.0}]),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Every bump tires you for good; when the door runs home, turn at once and walk, the devil is coming.",
            "mechanic": "moving_exit",
            "tags": ["exit", "backtrack", "chase", "controls", "saw", "keep_moving", "finale"],
            "par": 28.0, "deaths": (5, 12), "naive_dies": True,
            "solution": S5_HOP + ["to 994", "dir l", "clear 1400"],
        },
        "views": {"frames": [283, 1090]},
        "name": "The Long Way Back",
        "map": [
            ("R1", "R16-5-1: each of six bumps slows Nib for good (244 → 180 → 115 → 90 → 62 → 61 → 47 pt/s); a jump does "
                   "not avoid them", ["Bump%d" % i for i in range(1, 7)] + ["Tire%d" % i for i in range(1, 7)] + ["Phys"], "RETAINED"),
            ("R2", "R16-5-2: 180 pt before the door it runs off the right edge, comes in at the left one and stops left of "
                   "the spawn; the bumps vanish", ["Exit"], "RETAINED"),
            ("R3", "R16-5-3: the devil, one giant turning toothed disc, then sweeps the room from the right at 116 pt/s",
             ["Devil"], "RETAINED"),
            ("R4", "R16-5-4: when Nib is back near the start the door comes to meet him at 130 pt/s", ["Exit"], "RETAINED"),
            ("A1", "A16-5-1 (changed): the fourth bump also sends a half saw along the floor from the right; a tired Nib "
                   "must hop it", ["Roller"], "ADDED"),
        ],
        "wrong": [
            ("walk on without hopping the saw", ["dir r", "wait 400"], ["Bump4", "Roller"]),
            ("walk on after the door", S5_HOP + ["wait 600"], ["Exit"]),
            ("stand and watch the door go", S5_HOP + ["to 994", "wait 1", "dir 0", "wait 700"], ["Exit", "Devil"]),
            ("press the sixth bump before turning back", S5_HOP + ["to 1030", "dir l", "wait 1100"], ["Bump6", "Devil"]),
            ("walk off the left edge", ["dir l", "wait 60"], []),
        ],
        "why": "The reference finale with its six bumps and its devil; the saw gives the slow walk out a test of its own.",
        "decisions": [
            "A16-5-1 was a second hop of the door in front of the devil. The video re-check leaves a few tenths of a second "
            "there, so it would need an exact walk; the added trap moved to the walk out, where nothing chases Nib",
            "The devil keeps the reference's clock: its centre passes x 1495 7.4 s after the door runs (measured again "
            "2026-12-18; the draft had 8.0 s there, and let it appear inside the room)",
            "The door comes back when Nib's x is about 305, whatever the devil does (batch04_unknown_triage.md row 15)",
            "Both ends of the floor kill, as in the reference (owner decision D5)",
        ],
    },
]
