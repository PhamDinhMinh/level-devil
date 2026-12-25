# Level 048 · Seeing Things (D6–D7). Batch 19 — our own design (the reference game ends at its Level 46), approved by the owner 2026-12-25 and built the same
# day without a stop at the design gate. Design: docs/research/batch17_l048_design.md (authoritative; its §6 says what was changed in the build).
# The level's idea: what he sees depends on how far away he is. FAR pieces are there until he comes within 48 pt; NEAR pieces only while he is within 96;
# SLIDE pictures stand 96 pt from the truth until he is near. The water of the oasis shows every piece as he will find it. Three public rules, no clock.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Seeing Things",
    "reference": "our own design (no reference)",
    "goal": "Everything here is real. As long as you keep your distance.",
    "tags": ["reading", "precision_jump"],
    "world": 3,
    "own_design": True,
}

KILL_Y = 760.0
FAR, NEAR, SLIDE = 0, 1, 2            # Mirage.Kind
TERRAIN, SLAB, TEETH = 0, 1, 2        # Mirage.Look
WALLS = [r(0, 0, 48, 720), r(1248, 0, 48, 720)]


def props(floor, **kw):
    return dict(ref_props(floor), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def mirage(name, kind, rects, look=TERRAIN, **kw):
    """Pieces of one kind (traps/mirage.gd): their true rects; a FAR piece goes within 48, a NEAR one is there within 96."""
    return trap(name, "mirage", dict({"kind": kind, "pieces": list(rects), "look": look}, **kw))


def slide(name, rect, offset, **kw):
    """A SLIDE picture: solid at `rect`, drawn `offset` away while he is 288 or more from it, true from 96 on."""
    return trap(name, "mirage", dict({"kind": SLIDE, "pieces": [rect], "offset": offset}, **kw))


def mirage_door(name, kind, exit_name):
    """A door that is a mirage: FAR goes when he comes within 48 of it, NEAR is there only within 96."""
    return trap(name, "mirage", {"kind": kind, "pieces": [], "door": Path("../" + exit_name)})


def teeth_rect(x, floor, n):
    return r(x, floor - 15, 24 * n, 15)


def real_teeth(name, x, floor, n):
    """A 15 pt tooth row that is out from the start of every life (hidden_spikes, up_at_start)."""
    return trap(name, "hidden_spikes", {"spikes_pos": v(x, floor - 15), "count": n, "tall": True, "visual_hazard": True, "up_time": -1.0, "up_at_start": True})


def painted(name, rect):
    """Drawn like the terrain beside it, holds nothing (hidden_platform fake)."""
    return trap(name, "hidden_platform", {"platform_rect": rect, "reveal": 2, "fake": True, "carry": False})


def unseen(name, rect):
    """Solid, never drawn (hidden_platform reveal NEVER); the water shows it."""
    return trap(name, "hidden_platform", {"platform_rect": rect, "reveal": 0, "carry": False})


def pool(name, rect, **kw):
    return trap(name, "mirage_pool", dict({"rect": rect}, **kw))


def d(**kw):
    return dict({"difficulty": 6, "naive_dies": True, "mechanic": "mirage"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


# ---- 048·1 Stage Clear! (the lie is about the game itself; the trial stage the owner approved on 2026-12-25) ---------------------------------------
SHELL = [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672)]


def stones_room(dx=0.0):
    """The room of the stage that is not there."""
    return [r(dx, 0, 1296, 48), r(dx, 48, 48, 672), r(dx + 1248, 48, 48, 672), r(dx + 48, 528, 552, 192), r(dx + 432, 432, 48, 96),
            r(dx + 600, 576.0, 192, 144), r(dx + 792, 528, 456, 192), r(dx + 1056, 432, 192, 96)]


STAGE1 = {
    "spawn": v(120, 528), "kill_y": KILL_Y, "props": props(528, room_width=2592.0),
    "solids": SHELL + [r(48, 528, 288, 192), r(336, 624, 96, 96), r(432, 528, 168, 192), r(696, 528, 552, 192)],
    "nodes": [
        ("exit", "Exit", {"position": v(1176, 528)}),
        spikes_up("PitTeeth", 336, 624, 4),
        trap("Tile", "collapsing_floor", {"segment_rect": r(600, 528, 96, 192), "trigger_rect": r(570, 432, 24, 96), "shake_time": 0.0}),
        trap("Clear", "false_clear", {"door": Path("../Exit"), "next_solids": stones_room(1296.0), "next_spawn": v(1416, 528), "next_door": v(2484, 432), "next_teeth": r(1896, 576.0, 192, 15),
                                      "breaks_at": 1590.0, "lands_at": v(800, 100), "dark_x": 930.0}),
        trap("DarkTeeth", "hidden_spikes", {"spikes_pos": v(1056, 516.0), "count": 2, "up_time": -1.0, "visual_hazard": True, "fire_with": Path("../Clear"),
                                            "fire_signal": Sn("went_dark"), "chain_delay": 0.3}),
    ],
    "def": d(tags=["reading", "fake_exit"], mechanic="false_clear", par=20.0, deaths=(6, 12), solution=f("dir r|to 324|jump 22|grounded|to 584|jump 22|grounded|to 1130|wait 70|to 1500|wait 60|grounded|dir r|to 935|dir 0|wait 40|dir r|to 1014|jump 22|clear 400"), goal="Well done."),
    "name": "Stage Clear!",
    "map": [("O1", "the first clear is a lie: the next stage falls apart under him and he comes out of the ceiling of this one", ["Clear", "@exit"], "OWN"),
            ("O2", "a tile of the floor goes in front of him", ["Tile"], "OWN"),
            ("O3", "before the real door the screen goes dark by itself, and teeth come up in the dark", ["DarkTeeth"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), [])],
}


# ---- 048·2 The One Below (he is the one in the water) ---------------------------------------------------------------------------------------------
HALVES_UP = [r(48, 312, 348, 48), r(444, 312, 36, 48), r(648, 312, 240, 48), r(972, 312, 276, 48)]
HALVES_DOWN = [r(48, 312, 300, 48), r(396, 312, 84, 48), r(648, 312, 240, 48), r(972, 312, 276, 48)]

STAGE2 = {
    "spawn": v(96, 312), "kill_y": KILL_Y, "props": props(312),
    "solids": SHELL + [r(48, 672, 1200, 48)],
    "nodes": [
        ("exit", "Exit", {"position": v(1200, 312)}),
        trap("Halves", "two_halves", {"surface": 360.0, "upper": HALVES_UP, "lower": HALVES_DOWN, "upper_teeth": [r(276, 312, 72, 15), r(756, 312, 48, 15), r(1116, 312, 48, 15)],
                                      "lower_teeth": [r(192, 312, 48, 15), r(780, 312, 48, 15)], "line_x": 1056.0, "door": Path("../Exit")}),
    ],
    "def": d(tags=["reading", "inversion"], mechanic="two_halves", par=15.0, deaths=(6, 12), goal="The door is down there. So are you.",
             solution=f("dir r|to 176|jump 2|grounded|to 338|jump 2|grounded|to 470|jump 2|grounded|to 738|jump 2|grounded|to 872|jump 2|grounded|to 1190|clear")),
    "name": "The One Below",
    "map": [("O1", "the one in the water is real, the one on the bank is his picture; a gap in both halves changes the two over instead of killing; before the door they change over by "
                   "themselves, so he has to come there as the wrong one", ["Halves", "@exit"], "OWN")],
    "wrong": [("hold right: teeth that stand only in the water", f("dir r|clear 300"), []),
              ("hop the teeth of the bank: into the hole of the water", f("dir r|to 176|jump 2|grounded|to 262|jump 2|clear 120"), []),
              ("come to the line as the real one", f("dir r|to 176|jump 2|grounded|to 338|jump 2|grounded|dir r|clear 400"), ["Halves"])],
}


# ---- 048·3 Still Waters (disguise, D6) --------------------------------------------------------------------------------------------------------------
# The oasis: stones in the water, slabs over it, a painted slab, an unseen stone, a painted shore lip. The water reflects every piece as it really is.
S3_STAIR = f("dir r|to 172|jump 2|grounded|jump 2|grounded")                                  # the two steps at the quay's end (bump and hop)
S3_WATER = S3_STAIR + f("to 370|jump 2|grounded|to 512|jump 2|grounded|to 656|jump 2|grounded|to 800|jump 2|grounded|to 946|jump 2|grounded")   # off the stair onto the unseen stone, then stone to stone
S3_DOOR = f("to 1196|dir 0|clear")
S3_SOLUTION = S3_WATER + S3_DOOR
S3_UP = S3_STAIR + f("jump 2|grounded")                                                       # and onto the first slab
S3_SLABS = S3_UP + f("to 420|jump 2|grounded")                                                # L1 → L2 (48)

STAGE3 = {
    "spawn": v(96, 432), "kill_y": KILL_Y, "props": props(432),
    "solids": WALLS + [r(48, 432, 240, 288), r(192, 384, 48, 48), r(240, 336, 48, 96), r(336, 312, 96, 12), r(480, 312, 144, 12), r(864, 312, 144, 12),
                       r(480, 432, 48, 48), r(624, 432, 48, 48), r(768, 432, 48, 48), r(912, 432, 72, 48), r(1056, 432, 192, 288)],
    "nodes": [
        unseen("U1", r(336, 432, 48, 48)),
        painted("L3", r(672, 312, 144, 12)),
        painted("Lip", r(1008, 432, 48, 48)),
        pool("Pool", r(288, 480, 768, 240)),
        ("exit", "Exit", {"position": v(1200, 432)}),
    ],
    "def": d(solution=S3_SOLUTION, naive_dies=False, par=13.0, deaths=(8, 18), goal="The water does not lie.", mechanic="mirage_pool",
             tags=["reading", "disguise", "precision_jump", "patience"]),
    "name": "Still Waters",
    "map": [
        ("O1", "R48-3-1: the pool draws, mirrored about its surface at half strength, every solid as it really is: a painted piece has no reflection, an unseen one has", ["Pool"], "OWN"),
        ("O2", "R48-3-2: the water kills whoever goes 24 pt under; the quays and the stones hold (the last stone is 72 wide: the jump to the shore keeps its frames)", ["Pool", "@terrain"], "OWN"),
        ("O3", "R48-3-3: a stone that is never drawn above the water holds, right where whoever walks off the stair comes down; its reflection stands in the pool", ["U1"], "OWN"),
        ("O4", "R48-3-4: a slab in a row of slabs and the first piece of the far shore are painted: they hold nothing, and the water under them shows water", ["L3", "Lip"], "OWN"),
    ],
    "wrong": [
        ("L2 → the painted slab", S3_SLABS + f("to 612|jump 2|grounded|wait 60"), []),
        ("up the stair and straight on", S3_STAIR + f("dir r|wait 120"), []),
        ("912 → the painted lip, a hop", S3_WATER[:-3] + f("to 920|jump 2|grounded|wait 60"), []),
        ("768 → a hop short of the last stone", S3_WATER[:-6] + f("to 770|jump 2|grounded|wait 60"), []),
    ],
    "views": {"frames": [130, 230]},
    "why": "The lies are the honest-looking ones: a slab in a row of slabs, the first piece of the shore. The truth is drawn, but upside down, at half strength and "
           "48 pt lower than where he is looking; the stage never says so.",
    "decisions": [
        "The reflection is always sharp (owner question 1: not only while he stands still); the water is a death (question 5)",
        "The pool draws itself once per life: nothing in the stage changes, so nothing is redrawn per frame",
        "The slabs hang at y 312, 120 over the stones (design: 384, 48 over them): a slab 48 over a stone is exactly where a jumping Nib's head goes; the stair at the quay's end has two steps and is the foot of both ways",
        "The upper way (stair, L1, L2, off L2's end onto the stone at 624) is the second way over the first half; from the painted slab on there is only the water's account",
    ],
}


# ---- 048·4 Door to Door (invert, D7) ----------------------------------------------------------------------------------------------------------------
# The pit is drawn 96 pt left of where it is (SLIDE); a FAR tooth row beside a real one on the shelf; a FAR door in plain view and a NEAR door on the shelf.
S4_SHELF = f("dir r|to 484|dir 0|wait 3|jump 2|wait 20|grounded|jump 2|dir r|wait 12|dir 0|grounded|to 560|jump 2|grounded")   # the rungs: straight up, up and over, onto the shelf
S4_A = S4_SHELF + f("to 676|jump 2|grounded|to 792|dir 0|clear")                 # the FAR teeth are gone since 624; hop the real row; the NEAR door has shown
S4_B = f("dir r|to 920|jump 2|grounded|to 1046|jump 2|grounded|to 1158|dir l|wait 1|jump 2|grounded|to 1030|jump 2|grounded") + S4_SHELF[1:] + f("to 676|jump 2|grounded|to 792|dir 0|clear")   # the found way: under the shelf, over the teeth and the pit; the door goes; back over the pit and the teeth, and up the rungs after all
S4_SOLUTION = S4_A

STAGE4 = {
    "spawn": v(96, 576), "kill_y": KILL_Y, "props": props(576),
    "solids": WALLS + [r(48, 576, 912, 144), r(1152, 576, 96, 144), r(636, 432, 180, 12)],
    "nodes": [
        ("oneway", "Rung1", {"rect": r(480, 528, 48, 12)}),
        ("oneway", "Rung2", {"rect": r(540, 480, 48, 12)}),
        slide("P", r(960, 576, 96, 144), v(96, 0)),
        mirage("TeethA", FAR, [teeth_rect(672, 432, 2)], look=TEETH),
        real_teeth("TeethB", 720, 432, 2),
        mirage("TeethC", NEAR, [teeth_rect(960, 576, 2)], look=TEETH),
        mirage_door("FarDoor", FAR, "D1"),
        mirage_door("NearDoor", NEAR, "D2"),
        ("exit", "D1", {"position": v(1200, 576)}),
        ("exit", "D2", {"position": v(792, 432)}),
    ],
    "def": d(difficulty=7, solution=S4_SOLUTION, par=10.0, deaths=(12, 25), goal="The door you can see is the one you cannot reach.",
             tags=["reading", "inversion", "fake_exit", "backtrack"]),
    "name": "Door to Door",
    "map": [
        ("O1", "R48-4-1, -2: a SLIDE piece is solid at its true place and drawn 96 pt away while he is far; from the spawn the pit seems to lie at 960–1056, from 96 pt on it is at 1056–1152", ["P"], "OWN"),
        ("O2", "R48-4-3: the door in plain view is a FAR piece: a door in every respect until he comes within 48; then it is gone, and it never kills", ["FarDoor", "D1"], "OWN"),
        ("O3", "R48-4-4: the real door stands on the shelf and exists only within 96 pt of his middle: from the floor it is never seen", ["NearDoor", "D2"], "OWN"),
        ("O4", "R48-4-5: on the shelf a FAR tooth row beside a real one: from the floor one row of 96; the first half goes as he comes, the second stays", ["TeethA", "TeethB"], "OWN"),
        ("O5", "R48-4-6: NEAR teeth on the floor where the pit seemed to be: they show, with the true floor under them, 96 ahead of whoever runs right under the shelf; two one-way rungs lead up to the shelf", ["TeethC", "@terrain"], "OWN"),
    ],
    "wrong": [
        ("run right and jump the pit where it is drawn from afar", f("dir r|to 946|jump 2|grounded|dir r|wait 60"), ["TeethC", "P"]),
        ("run right under the shelf, the teeth show, no hop", f("dir r|wait 200"), ["TeethC"]),
        ("from the shelf, both tooth rows in one jump", S4_SHELF + f("to 648|jump 2|grounded|wait 60"), ["TeethA"]),
        ("walk onto the first row trusting nothing, then on into the second", S4_SHELF + f("to 700|dir 0|wait 10|dir r|wait 60"), ["TeethA"]),
    ],
    "views": {"frames": [90, 170]},
    "why": "The stage turns the first three round: there, coming close showed the truth and the truth was better than the picture. Here the one thing he wants most, "
           "the door, goes when he comes near, and the real door is where the picture shows a dead end of teeth; the pit lies the other way round, 'the floor is "
           "further on than you see', so whoever learnt 'jump long' lands exactly in it.",
    "decisions": [
        "The mirage door recedes and never kills (owner question 3); it comes back once he is 60 pt away, so the room is never a trap for the one who has understood it",
        "SLIDE: fully displaced from 288 pt, true from 96 pt; the picture at rest is one more piece of the terrain, joined to its neighbours",
        "Two real ways to the real door, both played by the bot: straight up the rungs and over the two tooth rows, or the trip to the false door and back the whole way (the design's second ladder at the shelf's right end would have put a rung over the teeth' hop and is left out)",
        "The shelf is a 12 pt slab at y 432 over a floor he can run along, and the ladders are one-way rungs (design: solid steps and a block from 432 to the floor): a block would have closed the floor and the found way with it",
    ],
}


# ---- 048·5 The Far Shore (combine, spike, D7) ---------------------------------------------------------------------------------------------------------
# The oasis again, every kind at once, two routes over the water, two doors. The water shows the truth of every piece.
S5_STAIR = f("dir r|to 124|jump 2|grounded|jump 2|grounded")                                  # the two steps at the quay's end
S5_LOWER = S5_STAIR + f("to 318|jump 2|grounded|to 464|jump 2|grounded|to 596|jump 2|grounded|to 724|jump 2|grounded|to 872|jump 2|grounded")   # off the stair onto 1; 2 (unseen), 4 (NEAR), 5 (true place), 6, 8 (over the painted 7), the quay
S5_SHORE = f("to 1098|jump 2|grounded|to 1230|dir 0|clear")                                # along the quay, over the NEAR teeth; the FAR door goes, the NEAR door shows
S5_SOLUTION = S5_LOWER + S5_SHORE
S5_UP_L3 = S5_STAIR + f("jump 2|grounded|to 474|jump 2|grounded")                            # onto L1; the FAR slab goes at its edge: the long jump onto L3
S5_UPPER = S5_UP_L3 + f("to 716|jump 2|grounded|dir r|wait 20|grounded") + S5_SHORE       # over the painted slab onto L5, through the FAR teeth, off its end onto the quay, over the shore teeth

STAGE5 = {
    "spawn": v(96, 432), "kill_y": KILL_Y, "props": props(432),
    "solids": WALLS + [r(48, 432, 192, 288), r(144, 384, 48, 48), r(192, 336, 48, 96), r(288, 312, 192, 12), r(576, 312, 144, 12), r(816, 312, 192, 12),
                       r(312, 432, 48, 48), r(816, 432, 72, 48), r(984, 432, 72, 48), r(1056, 432, 192, 288)],
    "nodes": [
        mirage("L2", FAR, [r(528, 312, 48, 12)], look=SLAB),
        painted("L4", r(720, 312, 96, 12)),
        mirage("TeethL5", FAR, [teeth_rect(912, 312, 2)], look=TEETH),
        unseen("S2", r(408, 432, 72, 48)),
        mirage("S3", FAR, [r(504, 432, 48, 48)]),
        mirage("S4", NEAR, [r(576, 432, 72, 48)]),
        slide("S5", r(696, 432, 72, 48), v(96, 0)),
        painted("S7", r(936, 432, 48, 48)),
        mirage("TeethQ", NEAR, [teeth_rect(1128, 432, 2)], look=TEETH),
        mirage_door("FarDoor", FAR, "D1"),
        mirage_door("NearDoor", NEAR, "D2"),
        pool("Pool", r(240, 480, 816, 240)),
        ("exit", "D1", {"position": v(1200, 432)}),
        ("exit", "D2", {"position": v(1232, 432)}),
    ],
    "def": d(difficulty=7, solution=S5_SOLUTION, naive_dies=False, par=16.0, deaths=(20, 40), goal="Read the water. Then jump.",
             tags=["reading", "combination", "finale", "two_tier", "fake_exit"]),
    "name": "The Far Shore",
    "map": [
        ("O1", "R48-5-1: every rule of the level in one room: FAR (a slab, a stone, teeth, a door), NEAR (a stone, teeth, a door), one SLIDE stone, painted and unseen pieces", ["L2", "S3", "TeethL5", "S4", "TeethQ", "S5", "L4", "S7", "S2"], "OWN"),
        ("O2", "R48-3-1 again: the pool reflects FAR as absent, NEAR as present, SLIDE at its true place, the unseen stone, no painted piece", ["Pool"], "OWN"),
        ("O3", "R48-5-2: the teeth on the quay, 72 pt in from its edge, show from the last stone and from the upper slab's end", ["TeethQ"], "OWN"),
        ("O4", "R48-5-3: the door in plain view goes as he comes to it; the real one shows 32 pt further on", ["FarDoor", "NearDoor", "D1", "D2"], "OWN"),
    ],
    "wrong": [
        ("up the stair and straight on", S5_STAIR + f("dir r|wait 120"), []),
        ("from the sixth stone a hop onto the painted seventh", S5_LOWER[:-3] + f("to 840|jump 2|grounded|wait 60"), []),
        ("on the slabs: hop the 48 at the FAR slab, and stop", S5_UP_L3[:-3] + f("to 440|jump 2|wait 32|dir 0|grounded|wait 60"), ["L2"], "falls"),
        ("on the slabs: walk onto the painted one and stand", S5_UP_L3 + f("to 784|dir 0|wait 90"), []),
        ("on the slabs: run on to the shore without looking", S5_UP_L3 + f("to 716|jump 2|grounded|dir r|wait 120"), ["TeethL5", "TeethQ"]),
    ],
    "views": {"frames": [110, 220]},
    "why": "Every picture a runner reads from the quay is wrong in a different way (a stone goes, one stands elsewhere, one holds nothing, two are not there yet, one "
           "is never shown) and the one true account is written upside down in the water. A runner can die seven times before he reads anything.",
    "decisions": [
        "One screen, as proposed (owner question 4); the water is a death (question 5)",
        "The slabs hang at y 312, 120 over the stones (design: 384), reached by a two-step stair at the quay's end; the lower way walks off the stair onto the first stone",
        "The two doors stand at 1200 and 1232 (design: 1140 and 1236; the right wall is at 1248, the quay's teeth at 1128–1176): the false one goes at middle x 1137, the real one shows at 1121",
        "The stones that are both a landing and a take-off (the unseen second, the NEAR fourth, the SLIDE fifth, the sixth, the eighth) are 72 wide and the eighth meets the quay; the ninth stone of the design is left out (design: nine 48 pt stones): with 48 pt stones every landing fell on the next stone's far edge and the take-off window closed below 5 frames. The quay's teeth stand 72 pt in from its edge so that whoever comes off the upper slabs lands before them",
        "A running jump from the first stone at the FAR third lands on the unseen second stone from eight of nine take-offs tried: the discovery the design accepted (its §4 risk 4); the"
        " wrong route 'jump at the third stone' of the design is therefore not in the list, the water keeps every other lie",
        "The upper route feeds the lower at the third slab's end (the stone below) and at the last slab's end (over the teeth onto the quay): both played in suite 60",
    ],
}


STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
