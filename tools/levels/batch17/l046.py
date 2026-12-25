# Level 046 · Sinking Feeling (D6–D7). Batch 17 — our own design (the reference game ends with its Level 46; owner, 2026-12-25: "think of them
# yourself"), approved 2026-12-25 and built the same day without a stop at the design gate. Design: docs/research/batch17_l046_design.md
# (authoritative; rule ids R46-0-n for the level, R46-k-n for stage k). World 03 "Lost Desert". Engine: traps/sand_bed.gd, traps/spout.gd,
# traps/sand_door.gd; Player.set_sand. Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.
#
# The level's idea: sand is a new material of the ground. Whatever stands still on it goes under (36 pt/s), walking slows it (12 pt/s), a jump
# gets him out (from a depth of 24 at most), and what the sand hides (its depth, a bottom, teeth, a door, a hole) is never shown until the sand
# is gone. One look for every sand piece.

LEVEL = {
    "name": "Sinking Feeling",
    "reference": "none (our own design, Batch 17)",
    "goal": "Whatever stands still here goes under. Doors included.",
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


# ---- 046·1 Don't Just Stand There (introduce, D6) -----------------------------------------------------------------------------------------
# Three beds of one look: one with a bottom, one without, one with teeth; a sand shelf over the long one that lets a stander through; a tooth
# ceiling over the last one. Room 1440 wide, the camera follows. Floor at 480.
S1_F = 480.0
S1_A = f("dir r|to 585|dir r|" + hops(6) + "|dir 0|grounded|dir r|to 1340|clear 200")                                      # under the shelf: bump hops
S1_B = f("dir r|to 445|dir r|jump 8|grounded|to 530|dir r|jump 8|grounded|to 700|dir 0|through|dir r|grounded|" + hops(3)
         + "|dir 0|grounded|dir r|to 1340|clear 200")                                                                       # over the shelf, down where it drops him

STAGE1 = {
    "spawn": v(120, S1_F), "kill_y": KILL_Y, "props": props(S1_F, room_width=1440.0),
    "solids": [r(0, 0, 1440, 48), r(0, 48, 48, 672), r(1392, 48, 48, 672),
               r(48, S1_F, 192, 240), r(240, 510, 192, 210), r(432, S1_F, 144, 240), r(1104, S1_F, 48, 240), r(1152, 525, 144, 195), r(1296, S1_F, 96, 240),
               r(1152, 48, 48, 372), r(1200, 48, 48, 324), r(1248, 48, 48, 372)],
    "nodes": [
        ("oneway", "Rung", {"rect": r(480, 432, 96, 12)}),
        ("exit", "Exit", {"position": v(1344, S1_F)}),
        spikes_down("CeilingTeethL", 1152, 420, 2),
        spikes_down("CeilingTeethR", 1248, 420, 2),
        sand("BedA", r(240, S1_F, 192, 30), cap=30.0, look_to=720.0),
        sand("Shelf", r(576, 384, 528, 24), through=True, grain_seed=3),
        sand("BedB", r(576, S1_F, 528, 240), grain_seed=5),
        sand("BedC", r(1152, S1_F, 144, 45), teeth_at=30.0, look_to=720.0, grain_seed=7),
    ],
    "def": d(solution=S1_A, par=14.0, deaths=(8, 15), goal="Keep walking. Jump when the walking stops working.",
             tags=["keep_moving", "reading", "first_contact", "hidden", "low_ceiling"]),
    "name": "Don't Just Stand There",
    "map": [
        ("O1", "R46-1-1: a bed of sand: he sinks, walking slows it, a jump gets him out; this one has a stone bottom at the chin, so nothing here kills", ["BedA"], "OWN"),
        ("O2", "R46-1-2: the same look, no bottom: too long to walk through, it buries the walker about 65 pt short of its end", ["BedB"], "OWN"),
        ("O3", "R46-1-3: the shelf over it is sand too, 24 thick: it lets a stander through onto the bed below, alive; under it only bump hops", ["Shelf", "Rung"], "OWN"),
        ("O4", "R46-1-4: a bed with teeth at the depth of a stand, under a tooth ceiling with a notch: the stander and the hopper die, the walker lives", ["BedC", "CeilingTeethL", "CeilingTeethR"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 600"), ["BedB"]),
        ("stand in the first bed to look", f("dir r|to 330|dir 0|wait 90|dir r|wait 400"), ["BedA", "BedB"]),
        ("stand on the shelf, then stand where it drops him", f("dir r|to 445|dir r|jump 8|grounded|to 530|dir r|jump 8|grounded|to 700|dir 0|wait 300"), ["Shelf", "BedB"]),
        ("hop through the last bed", S1_A[:10] + f("dir r|to 1170|hop 3|wait 60"), ["BedC"]),
        ("stop in the last bed to look at the door", S1_A[:10] + f("dir r|to 1230|dir 0|wait 90"), ["BedC"]),
        ("a late hop under the shelf", f("dir r|to 585|dir r|hop 3|hop 3|dir 0|wait 40|hop 3|wait 200"), ["BedB"]),
    ],
    "why": "Nothing is hidden by a trick: every bed is sand and looks like sand. What he cannot see is how deep it is, and each bed answers the lesson of the one before "
           "with its opposite: the first forgives a stand, the second is too long to walk, the third kills the hop that saved him.",
    "decisions": [
        "One honest sand look for every piece (R46-0-1): a flat ochre fill with sparse grains, flush with the stone, no edge line; the depth, the bottom and the teeth are under it. The three beds are painted down to the edge of the room, whatever holds them up",
        "Standing still 1.0 s buries him (36 pt/s), as proposed; the jump dies at a depth of 24, the first bed's bottom at 30 keeps him alive and stuck",
        "Wading out: pushing against a face that ends at the surface lifts him out (the sand is flush with the stone); a face that stands higher holds him",
        "The two steps up to the shelf are a dashed rung and the shelf's own edge (a solid step would have stopped the naive runner in front of it)",
        "Bed B is 528 wide: a walker from its start is buried at x 1039, 65 pt short of the stone; one bump hop and a walk end at 997, two at 1065, three reach the stone (R46-1-2; traced with the bot)",
        "The notch in the tooth ceiling (1200–1248) is bait: a hop that stays under it is too short to leave the bed, and any hop that travels puts his head under the teeth; walking through is the way (d ≈ 8 at the end)",
        "Two ways at Bed B, both tested: under the shelf (the solution takes six bump hops, each within 0.5 s of the landing) or over it (walk it and let it drop him near its end, then two hops)",
    ],
}


# ---- 046·2 Go With the Flow (repeat, D6) ---------------------------------------------------------------------------------------------------
# Rivers: one that carries him toward the door and turns against him 0.25 s after his first landing; a shelf over it with a tooth ceiling; a
# river against him under a ceiling; the door stands on sand (on a post the sand hides) and goes once he walks out from under the ceiling.
S2_F = 528.0
S2_RIDE = f("dir r|to 330|dir 0|wait 20|dir r|" + hops(7) + "|dir 0|grounded|dir r|to 760")
S2_R2 = f("to 830|dir r|" + hops(3) + "|dir 0|grounded")
S2_A = S2_RIDE + S2_R2 + f("dir r|to 1036|dir r|jump 8|grounded|dir 0|clear 200")                                           # walk out and jump at once
S2_B = f("dir r|to 270|dir r|jump 8|grounded|dir r|through|dir r|to 760|to 830|dir r|" + hops(4) + "|dir 0|grounded|dir r|to 1152|dir 0|clear 200")

STAGE2 = {
    "spawn": v(100, 480), "kill_y": KILL_Y, "props": props(S2_F),
    "solids": [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672),
               r(48, 480, 240, 240), r(720, S2_F, 96, 192),             # the start floor, 48 above the river; the stone between the rivers
               r(384, 48, 288, 324), r(864, 48, 168, 408)],
    "nodes": [
        ("exit", "Exit", {"position": v(1140, S2_F), "enter_airborne": True}),
        spikes_down("ShelfTeeth", 384, 372, 12),
        line("Line", 1032, 1, band=(529, 560)),
        sand_door("Post", "R3", post=r(1128, S2_F, 24, 48), post_drop=12.0, post_time=0.15, door_sink=10.0, fire_with=Path("../Line")),
        sand("R1", r(288, S2_F, 432, 192), flow=120.0, flow_on_enter=True, flow_to=-180.0, flow_delay=0.25, grain_seed=11),
        sand("Shelf", r(336, 432, 384, 24), through=True, grain_seed=13),
        sand("R2", r(816, S2_F, 288, 192), flow=-150.0, grain_seed=17),
        sand("R3", r(1104, S2_F, 144, 192), grain_seed=19),
    ],
    "def": d(solution=S2_A, par=12.0, deaths=(10, 20), goal="The river knows which way you want to go.",
             tags=["keep_moving", "reading", "repeat", "reactive", "exit"]),
    "name": "Go With the Flow",
    "map": [
        ("O1", "R46-2-1: a river that carries him toward the door, and turns against him 0.25 s after his first landing on it (a 0.2 s ramp, the grain turns with it)", ["R1"], "OWN"),
        ("O2", "R46-2-2: the shelf over it, with a tooth ceiling: a walker is let down at its end onto the untouched river, which carries him out", ["Shelf", "ShelfTeeth"], "OWN"),
        ("O3", "R46-2-3: a river against him (150 pt/s) under a ceiling: bump hops only, no rest", ["R2"], "OWN"),
        ("O4", "R46-2-4, -5: the door stands on sand; it sinks once he has walked out from under the ceiling (24 out for 1.35 s); whoever leaves the ceiling in the air never wakes it", ["Line", "Post", "R3", "@exit"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 600"), ["R1"]),
        ("ride the river and stand to see it turn", f("dir r|to 330|dir 0|wait 300"), ["R1"]),
        ("walk the river after the turn", f("dir r|to 330|dir 0|wait 30|dir r|wait 300"), ["R1"]),
        ("stop under the second ceiling", S2_RIDE + f("to 830|dir r|hop 3|hop 3|dir 0|wait 300"), ["R2"]),
        ("walk out and run to the door", S2_RIDE + S2_R2 + f("dir r|wait 400"), ["Line", "Post"]),
    ],
    "why": "Every flow is honest and can be read from its grain. What cannot be read is that the friendly one answers him, and that the door is standing on the same stuff.",
    "decisions": [
        "The start floor is 48 above the river and the shelf begins 48 beyond its edge: the naive runner runs off it into the river and is carried to the turn (a step or a shelf at head height would have stopped him)",
        "The post drops 12 (not 36) and the door (at 1140, 108 past the line) sinks 10 pt/s on a still last river; the second river runs at 150 (not 180): the door can be entered until 1.35 s after the line, a hop from the first 30 pt past the line comes down on it, a window of 9 frames (the proposal's 36 / 24 / 60 and 180 left no door to land on, and a drifting door made the landing a 4-frame window)",
        "The turned river stays turned for the life (proposal)",
        "Two ways at the river (ride it and fight the turn with bump hops / the shelf) and two at the door (walk out of the ceiling and jump at once / hop on through its end without a stop and come back along the last river), all four played by the bot",
    ],
}


# ---- 046·3 Hourglass (disguise, D7) --------------------------------------------------------------------------------------------------------
# The basin drains on its clock (24 pt/s): the door comes up out of the sand on a post at 3 s, the teeth at the bottom at 5.4 s; a spout at
# 2.5 s on the sand before the post; the right rim is a lie by a second. The second way: a staircase of sand-topped blocks and a sand ledge over
# the basin, from the left rim.
S3_F = 480.0
S3_BASIN = f("dir r|to 370|dir r|" + hops(5, 20) + "|dir 0|grounded|dir r|to 936|clear 300")                                   # under the first block, five hops, onto the sunk post
S3_HIGH = f("dir r|to 100|dir r|jump 8|grounded|to 215|dir r|jump 8|grounded|to 335|dir r|jump 8|grounded|to 455|dir r|jump 8|grounded|"
            + "to 560|dir r|" + hops(3, 20) + "|dir 0|grounded|dir r|to 975|dir 0|grounded|dir l|to 936|clear 300")

STAGE3 = {
    "spawn": v(96, S3_F), "kill_y": KILL_Y, "props": props(S3_F),
    "solids": [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672),
               r(48, S3_F, 192, 240), r(1056, S3_F, 192, 240), r(240, 624, 816, 96)],
    "nodes": [
        ("oneway", "Rung", {"rect": r(144, 432, 96, 12)}),
        ("exit", "Exit", {"position": v(936, 576), "enter_airborne": True}),
        sand_door("Post", "Basin", post=r(912, 576, 72, 48)),
        spout("Spout", r(858, 48, 36, 18), "Basin", start_delay=2.5),
        sand("Basin", r(240, S3_F, 816, 144), teeth_at=129.0, look_to=636.0, flow=60.0, flow_center=648.0, level_rate=24.0, level_end=624.0, grain_seed=23),
        sand("B1", r(264, 384, 96, 30), cap=30.0, grain_seed=29),
        sand("B2", r(384, 336, 96, 30), cap=30.0, grain_seed=31),
        sand("Ledge", r(504, 288, 456, 30), cap=30.0, grain_seed=37),
    ],
    "def": d(difficulty=7, solution=S3_BASIN, par=10.0, deaths=(10, 20), goal="The sand is leaving. Leave with it.",
             tags=["reading", "timing", "disguise", "timed", "exit"]),
    "name": "Hourglass",
    "map": [
        ("O1", "R46-3-1: the basin drains on its clock from the moment he has control; the grain runs to the middle, where the hole is", ["Basin"], "OWN"),
        ("O2", "R46-3-2: the door comes up out of the sand on a post: it opens at 3 s, the teeth at the bottom bite from 5.4 s", ["Post", "@exit", "Basin"], "OWN"),
        ("O3", "R46-3-3: a spout from 2.5 s on the sand before the post: whoever stands in its stream sinks twice as fast", ["Spout"], "OWN"),
        ("O4", "R46-3-4: the right rim is a lie by a second: a jump from the surface reaches a rim only in the first 2.25 s (calculated), crossing the basin takes longer", ["@terrain"], "OWN"),
        ("O5", "R46-3-5: the second way: a rung over the rim's end, two sand-topped blocks and a sand ledge over the basin: 0.5 s per landing, stuck at the chin for whoever stands; the ledge ends over the sand beside the post", ["Rung", "B1", "B2", "Ledge"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 600"), ["Basin"]),
        ("stand in the basin", f("dir r|to 370|dir r|hop 20|hop 20|dir 0|wait 200"), ["Basin"]),
        ("look first, hop late", f("dir r|to 370|dir 0|wait 150|dir r|" + hops(5, 20) + "|dir 0|grounded|dir r|to 936|wait 300"), ["Basin"]),
        ("stand in the stream", f("dir r|to 370|dir r|" + hops(4, 20) + "|dir 0|grounded|dir r|to 870|dir 0|wait 200"), ["Basin", "Spout"]),
        ("stand on a block", f("dir r|to 100|dir r|jump 8|grounded|to 215|dir r|jump 8|grounded|dir 0|wait 120|dir r|wait 400"), ["B1", "Basin"]),
        ("wait on the left rim for a door", f("dir r|to 100|dir 0|wait 420|dir r|wait 300"), ["Basin"]),
    ],
    "why": "It reads as 'get out before the sand is gone' and both rims are a lie, one unreachable and one empty: the way is down with the sand, and then the sand on the "
           "door's side is where the spout hits.",
    "decisions": [
        "The right rim stays impossible (proposal): by calculation a rim is reachable from the surface for 2.25 s and 816 pt of hops take longer than 3 s; suite 58 hops for it from four starts and never stands on it",
        "The second way is a staircase from the left rim (a rung, two blocks, 24 pt gaps) and a ledge over the basin instead of blocks hanging over it: hanging blocks 48 above the rim would have stood in the way of every hop in the basin (the hopper's head rises 60); the ledge at 288 is clear of every hop, only the first block bumps a hop taken under it",
        "The door is entered from the post, never from the sand beside it (its picture is 30 wide; the post is 72 wide, 912–984, so that a drop from the ledge's end lands on it): until 4.0 s the post is under the surface and he wades onto it, after that he jumps onto it (until the teeth at 5.4 s)",
        "A block and the ledge are sand 30 thick with their bottom at 30: whoever stands is stuck at the chin and wades off the end into the basin (alive) or off the ledge's end onto the post; a thicker block would have stood in the way of a stuck Nib's head at the next block",
        "The teeth tips stand at a depth of 129 (15 above the bottom at 144): the surface passes them at 5.4 s and the basin is bare at 6.0 s",
        "The drain's clock starts when he has control, so every life has the same timeline",
    ],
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
