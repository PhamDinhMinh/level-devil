# Level 046 · Sinking Feeling (D6–D7). Batch 17 — our own design (the reference game ends with its Level 46; owner, 2026-12-25: "think of them
# yourself"), approved 2026-12-25 and built the same day without a stop at the design gate. Design: docs/research/batch17_l046_design.md
# (authoritative; rule ids R46-0-n for the level, R46-k-n for stage k). World 03 "Lost Desert". Engine: traps/sand_bed.gd, traps/spout.gd,
# traps/sand_door.gd; Player.set_sand. Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.
#
# The level's idea: sand is a new material of the ground. Whatever stands still on it goes under (36 pt/s), walking slows it (12 pt/s), a jump
# gets him out (from a depth of 24 at most), and what the sand hides (its depth, a bottom, teeth, a door, a hole) is never shown until the sand
# is gone. One look for every sand piece.

LEVEL = {
    "name": "Something Down There",
    "reference": "none (our own design, Batch 17)",
    "goal": "It hears you land.",
    "tags": ["keep_moving", "reading", "timing"],
    "world": 3,
    "own_design": True,
}

KILL_Y = 760.0


def props(floor, **kw):
    return dict(ref_props(floor), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True, "mechanic": "sand_bed"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


def sand(name, rect, **kw):
    """A bed of sand (traps/sand_bed.gd): rect's top is the surface, its bottom the end of the sand."""
    return trap(name, "sand_bed", dict({"rect": rect}, **kw))


def spout(name, mouth, bed, **kw):
    return trap(name, "spout", dict({"mouth": mouth, "bed": Path("../" + bed)}, **kw))


def sand_door(name, bed, **kw):
    """The stage's Exit standing in a bed of sand (traps/sand_door.gd)."""
    return trap(name, "sand_door", dict({"door": Path("../Exit"), "bed": Path("../" + bed)}, **kw))


def line(name, x, way=0, band=None, **kw):
    """Fires when Nib passes x (with his feet between the two heights of `band`)."""
    p = {"line": float(x), "dir": way, "support_only": True}
    if band:
        p["band"] = v(*band)
    return trap(name, "lap_line", dict(p, **kw))


def hops(n, k=3):
    return "|".join(["hop %d" % k] * n)


# ==== THE REWORK (docs/BATCH_17_20_REWORK_BUILD.md §3, approved 2026-12-25): "Something Down There". A worm lives in the ground; it is deaf to footsteps and hears
# every landing. Stages 1 and up are replaced one after the other; a stage under the old headline "046.k" further down is still the old quicksand one.
F = 528.0
SHELL = [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672)]


def w(**kw):
    return dict({"difficulty": 4, "naive_dies": True, "mechanic": "sand_worm", "tags": ["reading", "bait"]}, **kw)


# ---- 046·1 Bait (the trial stage the owner approved, unchanged) ---------------------------------------------------------------------------
STAGE1 = {
    "spawn": v(96, F), "kill_y": KILL_Y, "props": props(F),
    "solids": SHELL + [r(48, F, 96, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1152, F)}),
        trap("Worm", "sand_worm", {"sand": r(144, F, 1104, 192), "stone": r(912, F - 48, 96, 48), "bait_x": 720.0, "door": Path("../Exit"), "door_to": 1152.0, "door_back": 240.0, "carry_speed": 400.0}),
    ],
    "def": w(solution=f("dir r|to 300|jump 22|grounded|dir l|to 200|dir 0|wait 60|dir r|to 868|jump 22|dir r|to 950|dir 0|grounded|wait 6|grounded|wait 40|dir r|grounded|to 1060|dir 0|wait 40|dir l|wait 45|grounded|jump 22|dir l|to 670|dir 0|wait 50|dir l|wait 46|dir 0|wait 48|dir l|clear 500"), par=20.0, deaths=(6, 12), goal="The door is right there."),
    "name": "Bait",
    "map": [("O1", "the door stands on the tongue of something in the sand; it hears landings; the boulder makes it spit the real door out", ["Worm", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Worm"])],
}


# ---- 046·2 Free Ride ------------------------------------------------------------------------------------------------------------------------
STAGE2 = {
    "spawn": v(96, F), "kill_y": KILL_Y, "props": props(F),
    "solids": SHELL + [r(48, F, 288, 192), r(1104, F, 144, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1200, F)}),
        spikes_up("PitTeeth", 336, 624, 32),
        trap("Ferry", "worm_ferry", {"bed": r(336, 624, 768, 96), "top_y": F, "tail": r(960, F, 144, 192)}),
    ],
    "def": w(solution=f("dir r|to 300|jump 23|wait 16|dir l|wait 18|dir r|wait 18|dir l|wait 18|dir r|wait 13|dir 0|wait 3|dir l|wait 2|dir r|wait 19|jump 23|clear 300"), mechanic="worm_ferry", tags=["keep_moving", "reactive"], par=16.0, deaths=(6, 12), goal="Somebody will catch you."),
    "name": "Free Ride",
    "map": [("O1", "the pit is far too wide; whoever leaps is caught by the back of the worm: a ferry that dives when he stands still, runs when he walks to its head, bucks when he lands on it and turns "
                   "round before the bank", ["Ferry"], "OWN"),
            ("O2", "the far bank is its other end and swims back over the pit with him", ["Ferry", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), [])],
}


# ---- 046·3 Two Mouths -----------------------------------------------------------------------------------------------------------------------
STAGE3 = {
    "spawn": v(84, 480), "kill_y": KILL_Y, "props": props(F),
    "solids": SHELL + [r(48, 480, 96, 240), r(960, 432, 144, 48)],
    "nodes": [
        ("exit", "Exit", {"position": v(1200, 432)}),
        trap("Pair", "worm_pair", {"sand": r(144, F, 960, 192), "perch": r(1104, 432, 144, 288), "ledge": r(960, 432, 144, 48), "door": Path("../Exit")}),
    ],
    "def": w(solution=f("dir r|wait 90|dir l|wait 50|dir 0|wait 200|dir r|to 850|dir 0|jump 23|wait 4|dir l|wait 28|dir 0|wait 35|dir r|wait 2|jump 23|wait 20|jump 23|clear 300"), mechanic="worm_pair", tags=["reading", "timing"], par=20.0, deaths=(6, 12), goal="Let them meet."),
    "name": "Two Mouths",
    "map": [("O1", "two worms hear every landing: the second one goes where he runs to; called half-way between them they ram each other and their heads are the step to the ledge, until one is trodden "
                   "on; every third time one hangs back", ["Pair"], "OWN"),
            ("O2", "the door stands on the lair of the second one: bait while it is at home, a door while it is away or knocked out under the stone", ["Pair", "@exit"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["Pair"])],
}


# ---- 046·4 Lie Low (invert, D7) ------------------------------------------------------------------------------------------------------------
# Sinking is the shelter: a sand layer is the floor of a low corridor with teeth above it, a broom of saws sweeps the corridor by the clock,
# faster than he is; the only cover is to go through the floor over one of three safe landings of the lower room, which is in plain sight.
S4_L = 432.0
S4_LOW = 672.0
S4_A = f("dir r|to 500|dir 0|through|grounded|dir r|to 566|dir r|hop 20|hop 20|dir 0|grounded|dir r|to 880|dir r|jump 8|grounded|to 1180|clear 200")   # stop over A, the lower way
S4_B = f("dir r|to 150|dir 0|wait 240|dir r|to 700|dir 0|through|grounded|dir r|to 760|dir r|hop 20|dir 0|grounded|dir r|to 880|dir r|jump 8|grounded|to 1180|clear 200")   # let the broom pass, sink over the river


def s4_saw(name, x):
    return saw(name, v(x, 408), 12, patrol_a=v(x - 792, 408), patrol_b=v(x, 408), patrol_dir=-1, patrol_speed=200.0, start_on_control=True)


STAGE4 = {
    "spawn": v(120, S4_L), "kill_y": KILL_Y, "props": props(S4_LOW),
    "solids": [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672),
               r(48, 48, 144, 252), r(48, S4_L, 144, 288), r(192, 48, 912, 324), r(1104, S4_L, 144, 24),
               r(384, S4_L, 48, 24), r(720, S4_L, 48, 24),               # the two islands
               r(192, S4_LOW, 384, 48), r(816, S4_LOW, 432, 48)],       # the lower floor: teeth 192–480 and 912–960 stand on it, the river is 576–816
    "nodes": [
        ("exit", "Exit", {"position": v(1200, S4_LOW)}),
        spikes_down("CeilingTeeth", 192, 372, 38),
        spikes_up("TeethL", 192, S4_LOW, 12),
        spikes_up("TeethR", 912, S4_LOW, 2),
        s4_saw("Broom1", 1056), s4_saw("Broom2", 1080), s4_saw("Broom3", 1104),
        sand("Layer", r(192, S4_L, 912, 24), through=True, grain_seed=41),
        sand("LowerR", r(576, S4_LOW, 240, 48), flow=120.0, grain_seed=43),
    ],
    "def": d(difficulty=7, solution=S4_A, par=12.0, deaths=(12, 25), goal="Down is the only way to hide.",
             tags=["reading", "timing", "inversion", "low_ceiling", "saw", "stop_and_look"]),
    "name": "Lie Low",
    "map": [
        ("O1", "R46-4-1: a sand layer as the floor of a low corridor, teeth above: no hop; walked, it holds; a stand lets him through in 0.67 s", ["Layer", "CeilingTeeth"], "OWN"),
        ("O2", "R46-4-3: the broom, by the clock from control, 200 pt/s from the far end: it kills whoever is not through the floor; a walker in sand slows down and is caught", ["Broom1", "Broom2", "Broom3"], "OWN"),
        ("O3", "R46-4-2: two stone islands in the layer reset his depth and give no cover", ["@terrain"], "OWN"),
        ("O4", "R46-4-4: the lower room is in plain sight: three places where falling is safe (a stone, a river that carries him on, the stone by the door), the rest teeth", ["@terrain"], "OWN"),
        ("O5", "R46-4-5: the lower way: two hops in the river with its flow, a stone, a running jump over 48 of teeth, the door", ["LowerR", "@exit"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 600"), ["Layer"]),
        ("hop in the corridor", f("dir r|to 300|hop 3|wait 120"), ["Layer"]),
        ("stop over the teeth to think", f("dir r|to 300|dir 0|wait 200"), ["Layer"]),
        ("stop on an island when the broom comes", f("dir r|to 408|dir 0|wait 300"), ["Layer"]),
        ("walk on with the broom behind", f("dir r|to 150|dir 0|wait 240|dir r|wait 500"), ["Layer"]),
        ("jump short of the lower teeth", S4_A[:11] + f("dir r|to 840|dir r|jump 8|grounded|wait 60"), ["Layer", "LowerR"]),
    ],
    "why": "Three stages of 'never stand still', and now standing still is the move; and it must be done over one of three places while a clock runs that he can see but not stop.",
    "decisions": [
        "The broom runs at 200 pt/s from 1080 the moment he has control (the proposal's 300 and 0.5 s head start left no walker time to sink over the first stone after the island reset him)",
        "The islands stand at 384–432 and 720–768 (the proposal: 480–528 and 816–864): the first before the stretch over the first stone, so that a stop at 500 has sand under it that has not been reset the moment before; the second so that no stretch between resets is longer than the 366 pt a walker holds before the layer lets him through",
        "The end ledge (1104–1248) is stone 24 thick: whoever walks the whole layer stands over the door with no way down but back onto the layer",
        "Two ways at the broom, both played: sink over the first stone before it comes (the solution), or wait on the start block until it has turned (4.3 s), walk behind it and sink over the river; the stone by the door is the third safe landing, but the broom comes back from 1080 before a walker behind it gets there, so in practice it is for nobody",
        "The lower teeth are static rows (honest), the river below flows toward the stone before them; the row before the door is 48 wide (the proposal's 96 cannot be jumped: a running jump carries 105 and the whole body must clear the row), a window of about 9 frames",
    ],
}


# ---- 046·5 Hourglass, Turned (combine, D7, the spike) --------------------------------------------------------------------------------------
# Two chambers: the trough above drains through a neck (under a spout) into the chamber below, which fills and lifts him; the stream buries a
# stander in a third of a second; the door on its ledge is shut by the sand at 7.0 s; a second hole, under the sand until the trough is empty, is the dry way.
S5_UP = 336.0
S5_FLOOR = 384.0
S5_LOW = 672.0
S5_UNDER_H = f("dir 0|grounded|dir 0|hop 20|hop 20|dir r|to 1080|dir r|jump 8|grounded|to 1198|clear 300")                 # hop on the spot under the far hole, run, jump onto the ledge
S5_WET = f("dir r|to 250|dir r|hop 20|hop 20|dir 0|grounded|dir r|to 600|dir r|through|dir r|to 650|dir 0|grounded|dir r|" + hops(2, 20)) + S5_UNDER_H   # down through the neck into the stream, and out of it at once
S5_DRY = f("dir r|to 300|dir r|" + hops(6, 20) + "|dir 0|grounded|dir r|grounded") + S5_UNDER_H                                   # over the neck to the far hole

STAGE5 = {
    "spawn": v(120, S5_UP), "kill_y": KILL_Y, "props": props(S5_LOW),
    "solids": [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672),
               r(48, S5_UP, 192, 48), r(1056, S5_UP, 192, 48),
               r(48, S5_FLOOR, 576, 48), r(720, S5_FLOOR, 192, 48), r(1008, S5_FLOOR, 240, 48),     # the trough's floor with the neck (624–720) and the second hole (912–1008)
               r(1152, 480, 96, 48)],                                                               # the ledge with the door, a niche under the floor
    "nodes": [
        ("exit", "Exit", {"position": v(1200, 480), "enter_airborne": True}),
        spikes_down("UnderTeethL", 48, 432, 24), spikes_down("UnderTeethM", 720, 432, 8),
        spikes_down("LedgeTeeth", 1152, 528, 4),
        sand_door("Ledge", "Lower", fixed=True, out_min=30.0),
        spout("Spout", r(630, 48, 36, 18), "Trough"),
        spout("Neck", r(630, S5_FLOOR, 36, 48), "Lower", show_mouth=False),
        sand("Trough", r(240, S5_UP, 816, 48), cap=48.0, holes=[v(624, 720), v(912, 1008)], level_rate=16.0, level_end=S5_FLOOR, grain_seed=47),
        sand("Lower", r(48, S5_LOW, 1200, 48), teeth_at=-15.0, flow=-60.0, flow_center=648.0, level_rate=-30.0, level_end=432.0, grain_seed=53),   # the roof's teeth are reached at 6.6 s, the door is shut at 7.0 s, the roof itself at 8.0 s
    ],
    "def": d(difficulty=7, solution=S5_WET, par=10.0, deaths=(15, 35), goal="Everything here is on the clock. So are you.",
             tags=["reading", "timing", "combination", "timed", "exit", "pressure"]),
    "name": "Hourglass, Turned",
    "map": [
        ("O1", "R46-5-1: the trough drains under him while he stands on it (16 pt/s, empty at 3 s), through the neck under the spout; the stream goes down with it", ["Trough", "Spout", "Neck"], "OWN"),
        ("O2", "R46-5-3: the lower chamber fills at 30 pt/s and lifts him; its teeth are safe once the sand stands over them", ["Lower", "UnderTeethL", "UnderTeethM"], "OWN"),
        ("O3", "R46-5-4: the stream buries a stander in a third of a second; the flows carry him away from it", ["Neck", "Lower"], "OWN"),
        ("O4", "R46-5-5: the ledge with the door in a niche under the floor, teeth under it: a jump from the surface reaches it from about 4.6 s, the sand shuts the door at 7.0 s and reaches the roof at 8.0 s; the roof over the left half and the middle carries teeth, the right part is plain", ["Ledge", "LedgeTeeth", "@exit"], "OWN"),
        ("O5", "R46-5-2: the second hole, under the sand until the trough is empty at 3.0 s: the dry way down, far from the stream, for whoever hops on across the trough", ["Trough", "@terrain"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 600"), ["Trough", "Lower"]),
        ("stand in the trough, then walk on", f("dir r|to 300|dir 0|wait 200|dir r|wait 600"), ["Trough", "Lower"]),
        ("through the neck at once", f("dir r|to 250|dir r|hop 20|dir 0|grounded|dir r|to 646|dir 0|wait 300"), ["Trough", "Lower"]),
        ("stand in the stream below", f("dir r|to 250|dir r|hop 20|hop 20|dir 0|grounded|dir r|to 600|dir r|through|dir r|wait 8|dir 0|wait 120"), ["Trough", "Lower"]),
        ("ride up under the ledge", S5_DRY[:13] + f("dir r|to 1200|dir 0|wait 400"), ["Trough", "Lower"]),
        ("too slow: hop about under the roof", S5_DRY[:13] + f("dir 0|grounded|dir l|to 1080|dir 0|" + hops(8, 20) + "|dir 0|wait 300"), ["Trough", "Lower"]),
        ("wait until the trough is empty, then run", f("dir r|to 150|dir 0|level Trough 383|dir r|to 600|dir r|jump 8|grounded|to 950|dir 0|grounded|dir r|wait 600"), ["Lower"]),
        ("wait until the trough is empty, run and jump at the ledge", f("dir r|to 150|dir 0|level Trough 383|dir r|to 600|dir r|jump 8|grounded|to 950|dir r|grounded|to 1120|dir r|jump 8|wait 300"), ["Lower"]),
    ],
    "why": "Everything from the level is on the clock at once: the trough sinks under him, the lower sand lifts him, the stream buries him, the flows pull, the roof's teeth come down to meet him, "
           "and all of it is honest and visible except the hole and the depth over the teeth.",
    "decisions": [
        "The fill is 30 pt/s (proposal); the surface presses whoever stands into the teeth under the upper floor at 6.6 s; no turning switch on the right rim (proposal: keep it dense)",
        "The ledge stands at 480, in a niche under the upper floor (the proposal: 528, with the door drowning at 5.6 s): at 528 the sand reached its top at 4.8 s and whoever stood pressed against it, the naive runner included, waded onto it and into the door before it drowned. At 480 the ledge is a jump from the surface from about 4.6 s",
        "The sand rises on to the roof (432, at 8.0 s) and shuts the door when less than 30 of it is out (7.0 s): with the sand stopping at 474 whoever waited on the rim for the empty trough ran over dry stone, mashed Jump at the ledge and cleared, however long he had waited. Now leaving the rim at 2.75 s still clears and waiting for the empty trough (3.0 s) does not",
        "A slow third way: under the plain right part of the roof a hopper rides the sand up and steps onto the ledge at about 6.5 s (four to six hops on the spot, then run; fewer or more are buried at the ledge unless he jumps there)",
        "The trough drains at 16 pt/s (the proposal's 24 emptied it at 2.0 s, before anyone could reach the neck from the rim with sand still in it): empty at 3.0 s",
        "Both holes are 96 wide (Nib runs over 48): the neck 624–720 under the spout, the second hole 912–1008",
        "The lower teeth bite until the sand stands over their tips (his feet reach them at a depth of 6 while the surface is within 21 pt of them: a landing is safe from 0.8 s)",
        "A bed's stone bottom (cap) stays where it is while the surface drains: in the trough a stander is stuck at the floor once the sand is under 36 deep (from 0.75 s), and freed when it is empty",
        "The neck's stream is drawn from the hole in the floor down to the lower surface (a spout without a pipe); the spout above pours onto the trough",
        "Both ways played by the bot: the stream (early, tight: a landing in the stream must be left within 11 frames or walked out of) and the second hole (hop on across the trough, drop where the sand has gone, no stream); whoever waits on the rim until the trough is empty and then runs arrives when the door is shut: two wrong routes, with and without a jump at the ledge",
    ],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
