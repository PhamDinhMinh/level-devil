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


# ---- 048·1 Keep Your Distance (introduce, D5) -----------------------------------------------------------------------------------------------------
# FAR pieces: a wall he walks into (it goes), a floor lie on his own side of a pit (it goes 48 before the edge, harmless), the same lie across the next
# pit (it goes when he has left the floor). Over each pit a slab, reached by two one-way rungs: the second way; the second slab has a FAR part of its own.
S1_START = f("dir r|to 290|jump 2|grounded")                         # onto the step S1; the wall W1 goes as he walks off it
S1_PIT1 = f("to 658|jump 2|grounded")                                 # the long jump from the real edge (F1 is gone since x 624)
S1_PIT2 = f("to 1018|jump 2|grounded")                                # the long jump from the edge (F2 goes as he takes off)
S1_DOOR = f("to 1196|dir 0|clear")
S1_SOLUTION = S1_START + S1_PIT1 + S1_PIT2 + S1_DOOR
S1_ON_S1 = f("dir r|to 320|jump 2|grounded|dir 0|wait 6")             # up onto the step S1 (bump and hop), and stand
S1_RUNGS1 = f("to 484|dir 0|wait 3|jump 2|wait 20|grounded|jump 2|dir r|wait 12|dir 0|grounded|to 556|jump 2|grounded")   # straight up onto rung 1, up and over onto rung 2, onto the slab U1
S1_RUNGS2 = f("to 772|dir 0|wait 3|jump 2|wait 20|grounded|jump 2|dir r|wait 12|dir 0|grounded|to 844|jump 2|grounded")   # the same onto the slab U2

STAGE1 = {
    "spawn": v(96, 576), "kill_y": KILL_Y, "props": props(576),
    "solids": WALLS + [r(48, 576, 624, 144), r(336, 528, 48, 48), r(636, 432, 132, 12), r(768, 576, 264, 144), r(924, 432, 84, 12), r(1128, 576, 120, 144)],
    "nodes": [
        ("oneway", "Rung1", {"rect": r(480, 528, 48, 12)}),
        ("oneway", "Rung2", {"rect": r(540, 480, 48, 12)}),
        ("oneway", "Rung3", {"rect": r(768, 528, 48, 12)}),
        ("oneway", "Rung4", {"rect": r(828, 480, 48, 12)}),
        mirage("W1", FAR, [r(432, 480, 48, 96)]),
        mirage("F1", FAR, [r(672, 576, 48, 144)]),
        mirage("U2", FAR, [r(1008, 432, 120, 12)], look=SLAB),
        mirage("F2", FAR, [r(1080, 576, 48, 144)]),
        ("exit", "Exit", {"position": v(1200, 576)}),
    ],
    "def": d(difficulty=5, solution=S1_SOLUTION, naive_dies=False, par=10.0, deaths=(8, 15), goal="What goes when you come near was never a floor.",
             tags=["reading", "first_contact", "precision_jump", "bait"]),
    "name": "Keep Your Distance",
    "map": [
        ("O1", "R48-1-1, -2: a FAR piece is there while his middle is more than 48 pt away and gone, in one frame, within it; the wall W1 goes as he walks at it", ["W1"], "OWN"),
        ("O2", "R48-1-3: a floor lie on his side of the first pit: it goes 48 before the real edge, harmless, and the pit is 96 where it looked 48", ["F1"], "OWN"),
        ("O3", "R48-1-4: the same lie across the second pit: it goes the moment he leaves the edge, under his hop", ["F2"], "OWN"),
        ("O4", "R48-1-5: the second way over each pit is a slab, two rungs up; the second slab's far half is a FAR piece: it goes 48 before his feet, over the pit; "
               "whoever runs on drops into the pit, whoever jumps from its edge comes down on the far floor", ["U2", "@terrain"], "OWN"),
    ],
    "wrong": [
        ("run and hop the 48 of pit 1 where it is drawn", S1_START + f("to 700|jump 2|grounded|wait 60"), ["F1"]),
        ("stop in fright when F1 goes and jump from a stand", S1_START + f("to 644|dir 0|wait 8|jump 2|dir r|wait 60"), ["F1"]),
        ("hop the 48 of pit 2 from where it is drawn", S1_START + S1_PIT1 + f("to 1060|jump 2|grounded|wait 60"), ["F2"]),
        ("run along the second slab without looking", S1_START + S1_PIT1 + S1_RUNGS2 + f("dir r|wait 90"), ["U2"]),
        ("jump from the step on top of the wall", S1_ON_S1 + f("jump 2|dir r|grounded|wait 16|dir 0|wait 30"), ["W1"], "falls"),
    ],
    "views": {"frames": [130, 230]},
    "why": "Three pictures of the same kind, two of them harmless or on his own side, so he learns 'I will see it go in time'; the third goes exactly when he has "
           "left the floor. The honest answer, always the long jump, looks like over-caution.",
    "decisions": [
        "FAR radius 48 and hysteresis 12 for every FAR piece of the level; vanish and return in one frame (owner question 2: no fade)",
        "D5, not D6: the estimator sees one trap kind and three jumps; the design called it the gentlest stage of the level, and D5's 6-frame floor holds",
        "The slabs hang at y 432 and are reached by two one-way rungs (design: solid steps and slabs at 480): a solid step blocks the floor and a slab at 480 is exactly "
        "where a jumping Nib's head goes; rungs block nothing and the pit jumps pass under the slabs",
        "The second slab's FAR part covers 24 pt of the floor's end and the whole pit (120 pt): a walker who falls through from 432 drifts 81 pt and still comes down in the "
        "pit; the way on from the slab is a jump down from its real edge onto the far floor (a 12-frame band), not a hop over the hole",
        "Pit 1 lies at 672–768 and pit 2 at 1032–1128 (design: 624–720 and 960–1056): room for the rungs beside each pit",
        "The room keeps the wall columns 0–48 and 1248–1296 of every World 03 room; the design's x 0 floor starts at 48",
        "naive_dies false: whoever holds Right stops against the first step, nothing kills him there (the wrong routes above are the lessons)",
    ],
}


# ---- 048·2 Look Closer (repeat, D6) ---------------------------------------------------------------------------------------------------------------
# NEAR pieces: teeth that show themselves 96 ahead, stones over an impossible-looking gap that are seen from the edge; one FAR piece at the natural
# landing spot after three NEAR stones, and NEAR teeth at the landing on the far floor.
S2_T1 = f("dir r|to 200|jump 2|grounded")                             # over T1 (it shows 96 ahead)
S2_GAP1 = f("to 356|jump 2|grounded|to 490|jump 2|grounded")           # N1 shows 24 before the edge; two jumps of 72
S2_GAP2 = f("to 710|jump 2|grounded|to 840|jump 2|grounded|to 972|jump 2|grounded")    # N2, N3, then the long jump over F2's lie
S2_END = f("to 1112|jump 2|grounded|to 1222|dir 0|clear")             # T2 shows at the landing: hop it
S2_SOLUTION = S2_T1 + S2_GAP1 + S2_GAP2 + S2_END
S2_SLAB = f("to 580|dir 0|wait 3|jump 2|wait 20|grounded|jump 2|dir r|wait 12|dir 0|grounded|to 652|jump 2|grounded")   # straight up onto rung 1, up and over onto rung 2, onto the slab U

STAGE2 = {
    "spawn": v(96, 576), "kill_y": KILL_Y, "props": props(576),
    "solids": WALLS + [r(48, 576, 336, 144), r(576, 576, 192, 144), r(732, 432, 228, 12), r(1008, 432, 96, 12), r(1080, 576, 168, 144)],
    "nodes": [
        ("oneway", "Rung1", {"rect": r(576, 528, 48, 12)}),
        ("oneway", "Rung2", {"rect": r(636, 480, 48, 12)}),
        mirage("T1", NEAR, [teeth_rect(240, 576, 2)], look=TEETH),
        mirage("N1", NEAR, [r(456, 576, 48, 144)]),
        mirage("N2", NEAR, [r(816, 576, 48, 144)]),
        mirage("N3", NEAR, [r(936, 576, 48, 144)]),
        mirage("U", FAR, [r(960, 432, 48, 12)], look=SLAB),
        mirage("F2", FAR, [r(1032, 576, 48, 144)]),
        mirage("T2", NEAR, [teeth_rect(1152, 576, 2)], look=TEETH),
        ("exit", "Exit", {"position": v(1224, 576)}),
    ],
    "def": d(solution=S2_SOLUTION, par=14.0, deaths=(8, 18), goal="What is there only when you are close is honest to a walker.",
             tags=["reading", "repeat", "stop_and_look", "bait"]),
    "name": "Look Closer",
    "map": [
        ("O1", "R48-2-1, -2: a NEAR piece is there only while his middle is within 96 pt; the first teeth show themselves two steps from the spawn, 96 ahead", ["T1"], "OWN"),
        ("O2", "R48-2-3: the stone over the impossible gap shows itself 24 pt before the edge; the gaps are 72 and 72", ["N1"], "OWN"),
        ("O3", "R48-2-4: two more stones, each seen from the one before; the natural landing after the last is a FAR piece that goes at take-off", ["N2", "N3", "F2"], "OWN"),
        ("O4", "R48-2-5: teeth at his landing on the far floor, seen as he lands", ["T2"], "OWN"),
        ("O5", "R48-2-6: the slab, two rungs up, is the second way; its FAR part leaves a 48 hole over the gap", ["U", "@terrain"], "OWN"),
    ],
    "wrong": [
        ("hold Right", f("dir r|wait 150"), ["T1"]),
        ("run at the gap and jump before the stone has shown", S2_T1 + f("to 320|jump 2|grounded|wait 60"), []),
        ("from the last stone a hop onto the landing", S2_T1 + S2_GAP1 + f("to 710|jump 2|grounded|to 832|jump 2|grounded|to 950|jump 2|grounded|wait 60"), ["F2"]),
        ("the long jump, and keep holding Right", S2_T1 + S2_GAP1 + S2_GAP2 + f("dir r|wait 60"), ["T2"]),
        ("run along the slab", S2_T1 + S2_GAP1 + S2_SLAB + f("dir r|wait 120"), ["U"]),
    ],
    "views": {"frames": [130, 230]},
    "why": "Everything NEAR is honest to a walker and lethal to a runner; the one FAR piece sits at the landing spot that three NEAR stones have taught him to trust, "
           "and the stage repeats 'jump long' at the one place where the stones made him hop short three times in a row.",
    "decisions": [
        "NEAR radius 96 and hysteresis 12 for every NEAR piece of the level",
        "With the right wall at 1248 the landing teeth stand at 1152–1200 and the door at 1224 (the design: 1176 and 1260, in a room without walls): about 65 pt from the landing, 16 frames",
        "The slab hangs at y 432 and is reached by two one-way rungs at the floor's start (design: at 480 from a solid step at the floor's end, which blocked the floor and the jumps): its FAR part is over 960–1008, so a walker who falls through comes down in the gap, not on the last stone",
    ],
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
