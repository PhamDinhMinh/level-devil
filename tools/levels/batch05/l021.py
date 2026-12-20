# Level 021 · The Room Moves (D5). Phase 4.5 Batch 05 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch05_l21_measured.md (authoritative). Design input: its "Design notes for our Level 021·N"
# blocks and docs/BATCH_05_RESEARCH_REPORT.md. World x = reference play px + 8 (play px = screen x − 160), y 1:1.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "The Room Moves",
    "reference": "reference L21",
    "goal": "Rooms that change as you move: invisible steps, tunnels that open and close, and a door that runs.",
    "tags": ["vertical", "keep_moving", "reading", "combination"],
    "world": 2,
}

KILL_Y = 780.0
NEVER = 0          # HiddenPlatform.Reveal.NEVER
VANISH = 1         # HiddenPlatform.Action.VANISH


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


def block(name, rect, **kw):
    """A terrain-look MovingBlock that comes out of / goes into the terrain behind it."""
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


def step(name, x, y, w=48, **kw):
    """An invisible one-way step (the reference's invisible stairs): a jump from below passes it and lands on it."""
    p = {"platform_rect": r(x, y, w, 12), "one_way": True, "reveal": NEVER, "blink_count": 0}
    p.update(kw)
    return trap(name, "hidden_platform", p)


HOP = ["jump 4", "grounded", "wait 8"]      # one cell up (≈ 0.18 s) and a short beat: ≈ 0.33 s per cell


def hops(n):
    return HOP * n


def cell_rule():
    """Reference L21's own movement (owner's decision 2026-12-20, option A): Nib walks 137 pt/s and Jump climbs exactly
    one 48 pt cell straight up, or bumps. 021·5 has no such rule: there the buttons drive the blocks."""
    return trap("Rule", "control_rule", {"cell_hop": True, "phys_run_speed": 137.0, "show_cue": False})


def d(**kw):
    return dict({"difficulty": 5, "naive_dies": True}, **kw)


def side_fill(x0, x1):
    """Terrain outside a narrow room (the reference's side bands): x 48..x0 and x1..1248."""
    return [r(48, 0, x0 - 48, 720), r(x1, 0, 1248 - x1, 720)]


# ---- 021·1 The Stairs Nobody Drew: invisible stairs up a toothed shaft, a spiked block that rises after Nib ------------
# Room x 288–1008 (reference screen 440–1160). Lower room y 480–720 with an invisible floor at 576; shaft x 728–912 up
# to the top corridor y 48–144; door at the corridor's left end.
S1_FLOOR, S1_LEDGE, S1_TOP = 576.0, 528.0, 144.0
S1_COL_R, S1_COL_L = 844, 728          # the right / left climbing columns of the shaft
S1_RISE = 140.0                        # reference: ≈ 140 px/s, surfaces ≈ 4.5 s after the trigger
S1_LOW = ["dir r", "to 470", "dir 0", "wait 4"] + hops(1) + ["dir r", "to 874", "dir 0", "wait 6"] + hops(1)     # 480
S1_BLOCK = S1_LOW + hops(1) + ["dir l", "to 804", "dir 0", "wait 4"] + hops(1)    # 432, onto the block, up to 384
S1_CLIMB = S1_BLOCK + ["dir l", "to 756", "dir 0", "wait 4"] + hops(2)            # 336, 288: the block starts rising
S1_TOP_RUN = ["dir r", "to 868", "dir 0", "wait 4"] + hops(3)                      # 240, 192, 144
S1_TEETH = ["dir l", "to 446", "dir 0"]                                           # stop short of the teeth
S1_SOLUTION = S1_CLIMB + S1_TOP_RUN + S1_TEETH + ["wait 40", "dir l", "clear 240"]

STAGE1 = {
    "spawn": v(456, S1_FLOOR), "kill_y": KILL_Y, "props": ref_props(S1_FLOOR),
    "solids": walls() + side_fill(288, 1008) + [
        r(288, 0, 720, 48),                       # ceiling of the top corridor
        r(288, S1_TOP, 440, 336), r(912, S1_TOP, 96, 336),   # the mass on both sides of the shaft
        r(728, S1_TOP, 104, 48),                  # upper-left block (teeth on its right face)
        r(812, 288, 100, 48),                     # middle block on the right wall (teeth on its left face)
        r(728, 432, 104, 48),                     # lower-left block (teeth on its right face)
        r(432, S1_FLOOR, 48, 48),                 # the start block (the only floor drawn in the lower room)
    ],
    "nodes": [
        cell_rule(),
        trap("Floor", "hidden_platform", {"platform_rect": r(288, S1_FLOOR, 720, 24), "reveal": NEVER, "blink_count": 0}),
        step("Ledge", 448, S1_LEDGE, 560),
        ("spikes", "TeethLow", {"position": v(832, 432), "count": 2, "direction": "r", "visual_hazard": True}),
        ("spikes", "TeethMid", {"position": v(800, 288), "count": 2, "direction": "l", "visual_hazard": True}),
        ("spikes", "TeethTop", {"position": v(832, S1_TOP), "count": 2, "direction": "r", "visual_hazard": True}),
        step("Step480", 844, 480, 68), step("Step432", 844, 432, 68), step("Step384", S1_COL_L, 384, 104),
        step("Step336", S1_COL_L, 336, 84), step("Step288", S1_COL_L, 288, 84),
        step("Step240", S1_COL_R, 240, 68),
        step("Step192", S1_COL_R, 192, 68, trigger_rect=r(S1_COL_R, 152, 68, 40), zone_require="grounded",
             action=VANISH, wobble_time=0.45),
        step("Step144", S1_COL_R - 12, S1_TOP, 80),
        block("Chaser", r(712, 560, 192, 64), behind_terrain=False, spiked=True, spiked_sides=True, spiked_silhouette=True,
              crush=False, trigger_rect=r(S1_COL_L, 248, 48, 40), zone_require="grounded",
              steps=[{"wait": 1.0, "to": v(0, -492), "speed": S1_RISE},
                     {"wait": 0.35, "to": v(-340, -492), "speed": 140.0}]),
        trap("DoorTeeth", "hidden_spikes", {"spikes_pos": v(368, S1_TOP - 15), "count": 2, "tall": True, "visual_hazard": True,
                                            "up_time": 1.5, "trigger_rect": r(560, 96, 24, 48), "armed_by": Path("../Chaser")}),
        ("exit", "Exit", {"position": v(318, S1_TOP)}),
    ],
    "def": d(mechanic="hidden_platform", naive_dies=False, solution=S1_SOLUTION, par=20.0, deaths=(5, 12),
             goal="Find the stairs nobody drew, and do not stop once the block below starts to rise.",
             tags=["vertical", "keep_moving", "reading", "disguise", "spikes", "timing"]),
    "name": "The Stairs Nobody Drew",
    "map": [
        ("R1", "R21-1-1: a jump from the start block lands on an invisible ledge under the lower room's ceiling",
         ["Floor", "Ledge"], "RETAINED"),
        ("R2", "R21-1-2: invisible 48 pt stairs zig-zag up the shaft", ["Rule", "Step480", "Step432", "Step384", "Step336",
                                                                        "Step288", "Step240", "Step144"], "RETAINED"),
        ("R3", "R21-1-3: teeth on the shaft's blocks kill a straight jump and a step taken at the wrong height",
         ["TeethLow", "TeethMid", "TeethTop"], "RETAINED"),
        ("R4", "R21-1-4: when Nib reaches the left column's top step a spiked block rises through the terrain after him",
         ["Chaser"], "RETAINED"),
        ("R5", "R21-1-5: teeth pop up on the corridor floor before the door once the block has surfaced", ["DoorTeeth"],
         "RETAINED"),
        ("A1", "A21-1-1: the surfaced block slides on along the corridor after Nib, past the teeth",
         ["Chaser"], "ADDED"),
        ("A2", "A21-1-2: the step at 192 gives way 0.45 s after Nib lands on it: no pause on the last climb", ["Step192"],
         "ADDED"),
    ],
    "wrong": [
        ("walk along the floor", ["dir r", "wait 200"], []),
        ("walk left from the shaft's first step", S1_LOW + ["dir l", "wait 60"], []),
        ("climb again from the block's step", S1_BLOCK + ["jump 4", "wait 60"], []),
        ("rest on the left column", S1_CLIMB + ["wait 400"], ["Chaser"]),
        ("rest on the 192 step", S1_CLIMB + S1_TOP_RUN[:4] + hops(2) + ["wait 400"], ["Step192", "Chaser"]),
        ("run straight on into the teeth", S1_CLIMB + S1_TOP_RUN + ["dir l", "wait 400"], ["Chaser", "DoorTeeth"]),
        ("wait too long at the teeth", S1_CLIMB + S1_TOP_RUN + S1_TEETH + ["wait 200"], ["Chaser", "DoorTeeth"]),
    ],
    "why": "The reference's block stops where it surfaces; ours follows Nib along the corridor as fast as he walks, so "
           "the stop at the teeth must be short, and the last climb has no step to rest on.",
    "decisions": ["Movement: reference L21's own (owner, 2026-12-20): walk 137 pt/s, Jump = one 48 pt cell straight up",
                  "UNKNOWN: whether the pop-up teeth retract → they go back down 1.5 s after they came up: a cell hop cannot "
                  "clear them, so Nib stops short and waits them out with the block behind him",
                  "UNKNOWN: the block's trigger height → standing on the left column's top step (288)",
                  "UNKNOWN: the pop-up teeth's trigger → Nib walking left past x 584 in the corridor once the block has started",
                  "The block surfaces 4.5 s after the trigger at 140 pt/s, as in the reference. Bot: a 0.5 s rest on the left "
                  "column still clears, 1 s dies; at the teeth a stop of 0.5–1.25 s clears"],
}

# ---- 021·2 Dug Out: the solid room opens as Nib moves; saws run along the new tunnels ---------------------------------
# Room x 288–1008, y 48–672 on a 48 pt grid (cols 0–14, rows 0–12; row k spans y 48 + 48 k). '#' terrain, '.' air at
# rest; letters are terrain-look blocks that open (dig) when their trigger fires: r = the tunnel right of the start and
# the first shaft, l = the tunnel left of the start, b = the two branches and the connector, t = the third tunnel and
# the loop; c = the terrain between the loop's two horizontals (it drops onto a Nib in the lower one).
S2_X0, S2_Y0, S2_CELL = 288, 48, 48
S2_GRID = [
    "####ttttt...###",   # 0  top row (feet 96); the door pocket cols 9–11 is open at rest
    "####t##########",   # 1  left vertical
    "####tttttt#r###",   # 2  upper horizontal (feet 192); col 9 third shaft; col 11 first shaft (its saw waits here)
    "####ccccct#r###",   # 3
    "####tttttt#r###",   # 4  lower horizontal (feet 288): the closing tunnel
    "#########t#r###",   # 5
    "###bbbbbbb#r###",   # 6  upper branch (feet 384)
    "###b#######r###",   # 7  connector
    "bbbbbbbbbbbr###",   # 8  lower branch (feet 480)
    "###########r###",   # 9
    "llllll....rr###",   # 10 start pocket (feet 576)
    "###############",   # 11
]


def s2_cells(ch):
    """Rects of the cells marked ch, merged into row runs, then runs stacked with the same span."""
    runs = []
    for j, row in enumerate(S2_GRID):
        i = 0
        while i < len(row):
            if row[i] == ch:
                k = i
                while k < len(row) and row[k] == ch:
                    k += 1
                runs.append([i, k, j, j + 1])
                i = k
            else:
                i += 1
    merged = []
    for a in runs:
        for m in merged:
            if m[0] == a[0] and m[1] == a[1] and m[3] == a[2]:
                m[3] = a[3]
                break
        else:
            merged.append(a)
    return [r(S2_X0 + S2_CELL * i0, S2_Y0 + S2_CELL * j0, S2_CELL * (i1 - i0), S2_CELL * (j1 - j0)) for i0, i1, j0, j1 in merged]


def s2_dig(name, ch, **trigger):
    """The cells ch open at once (the blocks vanish): the first block carries the trigger, the rest follow it."""
    out = []
    for k, rect in enumerate(s2_cells(ch)):
        kw = dict(trigger) if k == 0 else {"fire_with": Path("../%s1" % name)}
        out.append(block("%s%d" % (name, k + 1), rect, behind_terrain=False, crush=False,
                         steps=[{"to": v(0, 0), "time": 0.05, "hide": True}], **kw))
    return out


def s2_col(i):
    return S2_X0 + S2_CELL * i


S2_FEET = {0: 96, 2: 192, 4: 288, 6: 384, 8: 480, 10: 576}
S2_SAW_R = 20
S2_TO_BRANCH = ["dir r", "to 836", "dir 0", "wait 6"] + hops(2)          # 528, 480
S2_CONNECTOR = ["dir l", "to 460", "dir 0", "wait 4"] + hops(2)         # 432, 384
S2_THIRD = ["dir r", "to 740", "dir 0", "wait 4"] + hops(2)             # 336, 288
S2_UPPER = hops(2) + ["dir l", "to 508", "dir 0", "wait 4"]            # 240, 192, left
S2_SOLUTION = S2_TO_BRANCH + S2_CONNECTOR + S2_THIRD + S2_UPPER + hops(2)[:-1] + ["dir r", "clear 400"]

STAGE2 = {
    "spawn": v(648, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
    "solids": walls() + side_fill(288, 1008) + [r(288, 0, 720, 48), r(288, 624, 720, 96)] + s2_cells("#"),
    "nodes": [
        cell_rule(),
        *s2_dig("Dig", "r", trigger_rect=r(696, 528, 24, 48), trigger_delay=0.25),
        *s2_dig("DigLeft", "l", trigger_rect=r(576, 528, 24, 48)),
        *s2_dig("Branch", "b", trigger_rect=r(816, 440, 48, 40), zone_require="grounded"),
        *s2_dig("Loop", "t", trigger_rect=r(720, 336, 48, 48), zone_require="grounded"),
        block("Crush", s2_cells("c")[0], behind_terrain=False, trigger_rect=r(480, 240, 232, 48), armed_by=Path("../Loop1"),
              trigger_delay=0.8, steps=[{"to": v(0, 48), "time": 0.12}]),
        step("Shaft528", 816, 528), step("Shaft480", 816, 480), step("Shaft432", 816, 432),
        trap("ShaftLid", "hidden_platform", {"platform_rect": r(816, 372, 48, 12), "reveal": NEVER, "blink_count": 0}),
        step("Conn432", 432, 432), step("Conn384", 432, 384),
        step("Third336", 720, 336), step("Third288", 720, 288), step("Third240", 720, 240), step("Third192", 720, 192),
        step("Left144", 480, 144), step("Left96", 480, 96),
        saw("FloorSaw", v(264, 552), S2_SAW_R, start_hidden=True, fire_with=Path("../DigLeft1"),
            steps=[{"to": v(264, 552), "time": 0.0}, {"to": v(744, 552), "speed": 170.0}]),
        saw("ShaftSaw", v(840, 168), S2_SAW_R, start_hidden=True, fire_with=Path("../Dig1"),
            hold_triggers=[r(816, 440, 48, 40)], hold_require="grounded",
            steps=[{"to": v(840, 168), "time": 0.0}, {"hold": 0, "wait": 1.7, "to": v(840, 456), "speed": 320.0},
                   {"to": v(504, 456), "speed": 136.0},
                   {"wait": 0.5, "to": v(456, 456), "speed": 136.0}, {"to": v(456, 360), "speed": 136.0},
                   {"to": v(700, 360), "speed": 130.0}]),
        saw("LeftSaw", v(264, 456), S2_SAW_R, start_hidden=True, trigger_rect=r(288, 432, 72, 48), armed_by=Path("../Branch1"),
            steps=[{"to": v(264, 456), "time": 0.0}, {"to": v(792, 456), "speed": 170.0}]),
        saw("LoopSaw", v(792, 168), S2_SAW_R, start_hidden=True, trigger_rect=r(480, 144, 232, 48), armed_by=Path("../Loop1"),
            trigger_delay=0.2, steps=[{"to": v(792, 168), "time": 0.0}, {"to": v(520, 168), "speed": 132.0}]),
        ("exit", "Exit", {"position": v(840, 96)}),
    ],
    "def": d(mechanic="moving_block", naive_dies=False, solution=S2_SOLUTION, par=24.0, deaths=(5, 12),
             goal="The room is solid until you move; every tunnel you open lets a saw in behind you.",
             tags=["keep_moving", "reading", "saw", "vertical", "chain"]),
    "name": "Dug Out",
    "map": [
        ("R1", "R21-2-1: walking right digs the tunnel on and a shaft up to a waiting saw",
         ["Dig1", "Dig2"], "RETAINED"),
        ("R2", "R21-2-2: invisible 48 pt steps up the shaft; an invisible lid stops a third jump",
         ["Rule", "Shaft528", "Shaft480", "Shaft432", "ShaftLid"], "RETAINED"),
        ("R3", "R21-2-3: on the second step two branches and a connector open on the left",
         ["Branch1", "Branch2", "Branch3"], "RETAINED"),
        ("R4", "R21-2-4: 1.7 s later the saw drops down the shaft and runs along the lower branch after Nib",
         ["ShaftSaw"], "RETAINED"),
        ("R5", "R21-2-5: a saw comes in from the left wall at the left end of a tunnel (the start tunnel and the lower "
               "branch)", ["DigLeft1", "FloorSaw", "LeftSaw"], "RETAINED"),
        ("R6", "R21-2-6 / R21-2-7: the connector climbs on two invisible steps from its foot only; beside it the jump bumps",
         ["Conn432", "Conn384"], "RETAINED"),
        ("R7", "R21-2-8: at the upper branch's end a third shaft opens with a loop above it",
         ["Loop1", "Loop2", "Loop3", "Loop4", "Loop5", "Loop6", "Third336", "Third288", "Third240", "Third192", "Left144", "Left96"],
         "RETAINED"),
        ("R8", "R21-2-9: the loop's lower horizontal closes on a Nib walking in it (0.8 s)", ["Crush"], "RETAINED"),
        ("A1", "A21-2-1: the parked saw does not stay parked: 0.5 s later it climbs the connector and runs along the upper "
               "branch", ["ShaftSaw"], "ADDED"),
        ("A2", "A21-2-2: a saw comes out of the wall behind Nib in the loop's upper horizontal and runs to its left end",
         ["LoopSaw"], "ADDED"),
    ],
    "wrong": [
        ("walk left from the start", ["dir l", "wait 200"], ["DigLeft1", "FloorSaw"]),
        ("wait in the shaft", S2_TO_BRANCH + ["wait 300"], ["Branch1", "ShaftSaw"]),
        ("run to the lower branch's left end", S2_TO_BRANCH + ["dir l", "to 330", "dir 0", "wait 150"], ["LeftSaw"]),
        ("rest on top of the connector", S2_TO_BRANCH + S2_CONNECTOR + ["wait 400"], ["ShaftSaw"]),
        ("take the loop's lower horizontal", S2_TO_BRANCH + S2_CONNECTOR + S2_THIRD + ["dir l", "wait 150"], ["Crush"]),
        ("wait under the left vertical", S2_TO_BRANCH + S2_CONNECTOR + S2_THIRD + S2_UPPER + ["wait 200"], ["LoopSaw"]),
    ],
    "why": "In the reference the saws park and the climb waits for them; ours keeps a saw behind Nib in every tunnel he "
           "opens, so no tunnel is a place to stop.",
    "decisions": ["UNKNOWN: whether the connector opens only after the saws park → it is always there, from its foot "
                  "only (the bump beside it stays); the saw follows Nib up it instead of parking",
                  "UNKNOWN: the loop's exact shape → our own: two horizontals off the third shaft, the upper one leads on",
                  "Movement: reference L21's own (walk 137 pt/s, cell hops). The chase runs at 136 pt/s, Nib's own speed, as measured "
                  "(reference ≈ 150 px/s with Nib ≈ 137)"],
}


# ---- 021·3 The Cog Maze: a maze that shifts as Nib climbs, over a wall of cogs that rises from his first move ----------
# Room x 48–1248 on a 48 pt grid (cols 0–24, x = 48 + 48 i), rows 0–10 (y = 48 j); under row 10 the band y 528–720 with
# an invisible floor at 576. The maze sits one row higher than the reference (lowest floor 576). '#' terrain, '.' air at
# rest, '+' a terrain-look block that opens later. Row 2 the top corridor (feet 144), row 4 the side pockets (feet 240),
# row 5 row C (feet 288), row 7 row D (feet 384), row 9 row E (feet 480). The door pocket (row 0) sits right of the
# HUD's stage pips: door shafts cols 11 and 16, the door on the door block's col 15 (x 792).
S3_X0, S3_CELL = 48, 48
S3_GRID = [
    "###########......########",   # 0  door pocket (cols 11–16), feet 48
    "###########.###+.########",   # 1  door shafts 11 / 16; col 15 = the door block's cell under the door
    ".........................",   # 2  top corridor (feet 144)
    ".#+#.#.########+##.#.#+#.",   # 3  outer columns 0 / 24, decoy holes 2 / 22, pocket shafts 4 / 20, row-C shafts 6 / 18, middle 15
    ".....#.########+##.#.....",   # 4  side pockets (feet 240); middle shaft col 15
    "##.#.#.............#.#.##",   # 5  row C (cols 6–18, feet 288); outer shafts 2 / 22
    "##.#.###.######+.###.#.##",   # 6  row C → row D shafts 8 / 16; col 15 opens with the checkered column
    "##.#.................#.##",   # 7  row D (cols 4–20, feet 384)
    "##.#.#######.#######.#.##",   # 8  blinking cells 4 / 20, the middle box's shaft up (col 12)
    ".........#.....#.........",   # 9  row E (feet 480): left 0–8, middle box 10–14, right 16–24
    ".###.###.#.###.#.###.###.",   # 10 shafts down to the band
]
S3_BAND = 576.0
S3_RISE, S3_FAST = 32.0, 64.0      # the cog wall (pt/s): reference 30 → 60–65 px/s; tuned on the bot route (decisions)
S3_COG_R = 100.0
S3_COGS = [(145, 1), (285, 0), (434, 1), (570, 0), (722, 1), (860, 0), (1008, 1), (1150, 0)]   # (x, lower row)


def s3_x(i):
    return S3_X0 + S3_CELL * i


def s3_cell(i, j, w=1, h=1):
    return r(s3_x(i), S3_CELL * j, S3_CELL * w, S3_CELL * h)


def s3_solids():
    """The '#' cells, merged into row runs, then runs stacked with the same span."""
    runs = []
    for j, row in enumerate(S3_GRID):
        i = 0
        while i < len(row):
            if row[i] == "#":
                k = i
                while k < len(row) and row[k] == "#":
                    k += 1
                runs.append([i, k, j, j + 1])
                i = k
            else:
                i += 1
    merged = []
    for a in runs:
        for m in merged:
            if m[0] == a[0] and m[1] == a[1] and m[3] == a[2]:
                m[3] = a[3]
                break
        else:
            merged.append(a)
    return [s3_cell(i0, j0, i1 - i0, j1 - j0) for i0, i1, j0, j1 in merged]


def s3_air(i, j):
    return j >= len(S3_GRID) or S3_GRID[j][i] == "."


def s3_steps():
    """An invisible one-way step on every edge between two air cells of one column (shafts, and every hole in a corridor
    floor), plus the corridor floor over the three cells that open later (decoys 2 / 22, middle shaft 15)."""
    out = []
    for j in range(1, len(S3_GRID) + 1):
        y = S3_CELL * j
        for i in range(25):
            if s3_air(i, j - 1) and s3_air(i, j):
                out.append(step("St%d_%d" % (y, i), s3_x(i), y))
    for i in (2, 15, 22):
        out.append(step("St144_%d" % i, s3_x(i), 144))
    for y in (240, 192):                    # the middle shaft's own cells: it can be climbed once it has opened
        out.append(step("St%d_15" % y, s3_x(15), y))
    return out


S3_STEPS = s3_steps()
S3_SHUT = [{"to": v(0, 0), "time": 0.05}]                       # a cell turns to terrain and stays
S3_OPEN = [{"to": v(0, 0), "time": 0.05, "hide": True}]         # a terrain cell turns to air


def s3_shut(name, i, j, h=1, **kw):
    return block(name, s3_cell(i, j, 1, h), behind_terrain=False, crush=False, start_hidden=True, steps=S3_SHUT, **kw)


def s3_open(name, i, j, h=1, **kw):
    return block(name, s3_cell(i, j, 1, h), behind_terrain=False, crush=False, steps=S3_OPEN, **kw)


def s3_blink(name, i, j, shut, **kw):
    """Shut for `shut` s, then open again (R21-3-5's 1.5 s)."""
    return block(name, s3_cell(i, j), behind_terrain=False, crush=False, start_hidden=True,
                 steps=[{"to": v(0, 0), "time": 0.05, "transient": True},
                        {"wait": shut - 0.1, "to": v(0, 0), "time": 0.05, "hide": True}], **kw)


S3_SEALS = ["BoxSeal", "OuterL", "CheckC", "DoorL", "DoorR"]    # every sealing trap speeds the cogs up (R4 + A1)


def s3_cog(n, x, low):
    y = 720.0 + S3_COG_R + (50.0 if low else 0.0)
    return saw("Cog%d" % n, v(x, y), S3_COG_R, cog=True, start_hidden=True, fire_with=Path("../FirstInput"),
               steps=[{"wait": 0.5, "to": v(x, y - 1200.0), "speed": S3_RISE}],
               boost_with_any=[Path("../%s" % s) for s in S3_SEALS], boost_speed=S3_FAST)


S3_COG_NAMES = ["Cog%d" % (n + 1) for n in range(len(S3_COGS))]
S3_BAND_UP = ["dir l", "to 460", "dir 0", "wait 4"] + hops(2)           # i8 → row E (480)
S3_ROW_E = ["dir l", "to 268", "dir 0", "wait 84"]                     # i4: the blink
S3_CLIMB = hops(5)                                                     # 432 … 240 (pocket)
S3_POCKET = ["dir l", "to 76", "dir 0", "wait 54"] + hops(2)           # i0: blink, 192, 144
S3_CORRIDOR = ["dir r", "to 836", "dir 0", "wait 4"] + hops(2)[:-1]         # far shaft i16: 96, 48
S3_SOLUTION = S3_BAND_UP + S3_ROW_E + S3_CLIMB + S3_POCKET + S3_CORRIDOR + ["dir l", "clear 200"]


# ---- 021·4 Stamp Chain: teleport stamps chain through the rock while the door slides toward a spiked end ---------------
# Full room (reference screen x 160–1440 → world x 8–1288, x = screen − 152), snapped to the 48 pt grid; y = reference
# − 48 (one module up, so the lowest floor is 576). Cells: column c = x 48c, row k = y 48k. Everything is terrain except
# the air runs below; the A–B connector is a terrain-look block that slides open.
S4_AIR = [          # (c0, c1, k0, k1) inclusive cells of air at rest
    (6, 20, 2, 2),     # corridor A (feet 144); the reference ends at col 18, ours runs on to col 20 (A21-4-1)
    (6, 12, 4, 4),     # corridor B, start pocket (feet 240)
    (14, 24, 4, 4),    # corridor B, right part: the door's run and the spiked end (cols 22–24)
    (7, 9, 6, 8),      # the spiked room
    (3, 5, 9, 9), (5, 5, 8, 8), (3, 5, 7, 7),   # the C shape: lower arm (feet 480), vertical, upper arm (feet 384)
    (11, 20, 6, 6),    # corridor D (feet 336)
    (17, 17, 7, 9),    # the dead-end shaft under D (bottom feet 480)
    (12, 15, 8, 8),    # corridor E (feet 432)
    (15, 15, 9, 10),   # E's vertical down to the bottom corridor
    (15, 19, 11, 11),  # the bottom corridor (feet 576)
    (19, 19, 10, 10),  # the right vertical up to the lower-right arm
    (19, 22, 9, 9),    # the lower-right arm (feet 480)
    (22, 22, 6, 8),    # the far-right shaft, stamp F at its top
]
S4_CONNECTOR = (9, 3)  # the A–B connector cell (x 432–480, y 144–192): terrain until it slides open
S4_PILLARS = [(6, 6, 6, 8), (10, 10, 6, 8)]   # the spiked room's side walls, one solid each (its teeth sit flush on them)
S4_SPAWN_X = 600
S4_DOOR_X0, S4_DOOR_X1 = 696.0, 1128.0   # the door's run: from right of the wall into the middle of the spiked end
S4_TEETH_X = 1056                         # the spiked end of B: cols 22–24
S4_DOOR_TIME = 24.6                       # the whole slide at constant speed (17.6 pt/s); see decisions
S4_SHAFT = v(840, 480)                    # the shaft bottom under D
S4_BOTTOM = v(840, 576)                   # the bottom corridor
S4_ROOM = (336, 288, 144, 144)            # the spiked room


def s4_solids():
    """Terrain = every grid cell of x 48–1248 that is not air (rows merged into runs, runs stacked)."""
    air = set()
    for c0, c1, k0, k1 in S4_AIR:
        for c in range(c0, c1 + 1):
            for k in range(k0, k1 + 1):
                air.add((c, k))
    air.add(S4_CONNECTOR)
    for c0, c1, k0, k1 in S4_PILLARS:
        air.update((c, k) for c in range(c0, c1 + 1) for k in range(k0, k1 + 1))
    runs = []
    for k in range(15):
        c = 1
        while c < 26:
            if (c, k) not in air:
                e = c
                while e < 26 and (e, k) not in air:
                    e += 1
                runs.append([c, e, k, k + 1])
                c = e
            else:
                c += 1
    merged = []
    for a in runs:
        for m in merged:
            if m[0] == a[0] and m[1] == a[1] and m[3] == a[2]:
                m[3] = a[3]
                break
        else:
            merged.append(a)
    merged += [[c0, c1 + 1, k0, k1 + 1] for c0, c1, k0, k1 in S4_PILLARS]
    return [r(48 * c0, 48 * k0, 48 * (c1 - c0), 48 * (k1 - k0)) for c0, c1, k0, k1 in merged]


def s4_stamp(name, x, y, exit_feet=None, **kw):
    """A concentric-squares teleport stamp of 40 × 40 with its top-left at (x, y)."""
    p = {"tile_rect": r(x, y, 40, 40), "block_look": True, "travel_time": 0.65}
    if exit_feet is not None:
        p["exit_feet"] = exit_feet
    p.update(kw)
    return trap(name, "teleporter", p)


def s4_teeth(name, **kw):
    """One wall of the spiked room's teeth: hidden in the terrain, out 0.1 s after Nib reforms there, for good."""
    p = {"up_time": -1.0, "visual_hazard": True, "fire_with": Path("../StampB"), "chain_delay": 0.75}
    p.update(kw)
    return trap(name, "hidden_spikes", p)


S4_OPEN = ["dir l", "to 392", "dir 0", "wait 10"]                       # stop short of stamp B: the connector opens
S4_UP_A = ["dir r", "to 452", "dir 0", "wait 6"] + hops(2)              # 192, 144: corridor A
S4_TO_A = ["dir r", "to 950", "dir 0", "wait 45", "grounded"]           # past the door line; stamp A dodges; → the C
S4_C = ["dir r", "to 260", "dir 0", "wait 4"] + hops(2) + ["dir l", "to 206", "dir 0", "wait 45", "grounded"]   # → the shaft
S4_CLIMB = hops(3)                                                      # 432, 384, 336: D
S4_D = ["dir r", "to 950", "dir 0", "wait 45", "grounded"]              # a D stamp (D-right)
S4_TO_BOTTOM = S4_OPEN + S4_UP_A + S4_TO_A + S4_C + S4_CLIMB + S4_D + S4_CLIMB + S4_D
S4_TO_F = ["dir r", "to 932", "dir 0", "wait 4"] + hops(2) + [           # 528, 480: the arm
           "dir r", "to 1076", "dir 0", "wait 4"] + hops(2) + [          # 432, 384
           "jump 4", "wait 55", "grounded"]                              # into stamp F → B's right part
S4_SOLUTION = S4_TO_BOTTOM + S4_TO_F + ["dir r", "clear 600"]
S4_LEFT_E = ["dir l", "to 748", "dir 0", "wait 4"] + hops(3) + ["dir l", "wait 200"]   # wrong: left, up into E


# ---- 021·5 Strings Attached: the buttons drive the blocks, not Nib; carried up, pushed right, dropped into the door --
# Room x 384–912 (reference screen 537–1063), 11 columns of 48 pt (col k = 384 + 48 k), rows from the ceiling (row j =
# 96 + 48 j); no floor. Nib's block starts at col 4 row 7; the door stands on its own block at col 9 row 9.
S5_X0, S5_Y0, S5_CELL = 384, 96, 48
S5_RULE = 2            # Player.JumpMode.REMAP: Jump and Left / Right go to the block group (ControlRule)


def s5_cell(col, row, w=1, h=1):
    return r(S5_X0 + S5_CELL * col, S5_Y0 + S5_CELL * row, S5_CELL * w, S5_CELL * h)


def s5_nib(col):
    """Nib's feet x once the pusher has shoved him into column col (his left edge 0.1 pt right of the pusher)."""
    return S5_X0 + S5_CELL * col + 12.1


S5_LIFT = ["jump 4", "wait 22"]                       # one Jump; the step (0.2 s) and the lockout (0.1 s) pass
S5_R = ["press r", "wait 2", "press 0", "wait 22"]    # one Right press
S5_L = ["press l", "wait 2", "press 0"]
S5_UP = S5_LIFT * 6                                   # rows 7 → 1: the pusher pops in beside Nib
S5_TO_LANE = S5_R * 3                                 # cols 5, 6 (the lane block drops into col 8), 7
S5_WAIT = ["wait 100"]                                # the lane block goes back up (1.85 s after it dropped)
S5_SOLUTION = S5_UP + S5_TO_LANE + S5_WAIT + S5_R * 3 + S5_L + ["clear 120"]   # cols 8, 9 (the door steps), 10, drop


STAGE3 = {
    "spawn": v(648, S3_BAND), "kill_y": KILL_Y, "props": ref_props(S3_BAND),
    "solids": walls() + [r(576, -46, 288, 48), r(624, S3_BAND, 48, 48)] + s3_solids(),   # a lid on the door pocket
    "nodes": [
        cell_rule(),
        trap("Floor", "hidden_platform", {"platform_rect": r(48, S3_BAND, 1200, 24), "reveal": NEVER, "blink_count": 0}),
        *S3_STEPS,
        trap("FirstInput", "first_input", {}),
        s3_shut("BoxSeal", 12, 8, trigger_rect=r(624, 436, 48, 44)),
        s3_shut("BoxSealL", 10, 10, fire_with=Path("../BoxSeal")),
        s3_shut("BoxSealR", 14, 10, fire_with=Path("../BoxSeal")),
        s3_blink("BlinkL", 4, 8, 1.5, trigger_rect=r(240, 440, 48, 88), extra_triggers=[r(1008, 440, 48, 88)]),
        s3_blink("BlinkR", 20, 8, 1.5, fire_with=Path("../BlinkL")),
        s3_shut("OuterL", 2, 5, trigger_rect=r(144, 296, 48, 34), extra_triggers=[r(1104, 296, 48, 34)]),
        s3_shut("OuterR", 22, 5, fire_with=Path("../OuterL")),
        s3_open("DecoyL", 2, 3, fire_with=Path("../OuterL")),
        s3_open("DecoyR", 22, 3, fire_with=Path("../OuterL")),
        s3_shut("SwapL", 6, 3, 2, trigger_rect=r(240, 296, 144, 88), extra_triggers=[r(912, 296, 144, 88)]),
        s3_shut("SwapR", 18, 3, 2, fire_with=Path("../SwapL")),
        s3_open("Mid", 15, 3, 2, fire_with=Path("../SwapL")),
        s3_shut("CheckC", 15, 5, trigger_rect=r(768, 200, 48, 36), zone_require="grounded"),
        s3_shut("CheckTop", 15, 2, fire_with=Path("../CheckC")),
        s3_open("CheckDoor", 15, 1, fire_with=Path("../CheckC")),
        s3_open("CheckLow", 15, 6, fire_with=Path("../CheckC")),
        s3_shut("CapL", 4, 3, trigger_rect=r(240, 200, 48, 36), extra_triggers=[r(1008, 200, 48, 36)]),
        s3_shut("CapR", 20, 3, fire_with=Path("../CapL")),
        s3_blink("PBlinkL", 0, 3, 1.0, trigger_rect=r(48, 200, 48, 36), extra_triggers=[r(1200, 200, 48, 36)]),
        s3_blink("PBlinkR", 24, 3, 1.0, fire_with=Path("../PBlinkL")),
        s3_shut("DoorL", 11, 1, trigger_rect=r(558, 100, 84, 44), cancel_with=Path("../DoorR")),
        s3_shut("DoorR", 16, 1, trigger_rect=r(798, 100, 84, 44), cancel_with=Path("../DoorL")),
        *[s3_cog(n + 1, x, low) for n, (x, low) in enumerate(S3_COGS)],
        ("exit", "Exit", {"position": v(792, 48)}),
    ],
    "def": d(mechanic="saw_blade", naive_dies=True, solution=S3_SOLUTION, par=20.0, deaths=(10, 20),
             goal="Climb the maze to the door before the cogs do: every wall that shuts behind you speeds them up.",
             tags=["vertical", "keep_moving", "patience", "reading", "saw", "low_ceiling", "multi_trap"]),
    "name": "The Cog Maze",
    "map": [
        ("R1", "R21-3-1: an invisible floor under the maze and an invisible step at every 48 pt of every shaft",
         ["Rule", "Floor"] + [n[1] for n in S3_STEPS], "RETAINED"),
        ("R2", "R21-3-2: a wall of large cogs rises straight up through the maze from Nib's first input",
         ["FirstInput"] + S3_COG_NAMES, "RETAINED"),
        ("R3", "R21-3-3: walking under the middle box's shaft up shuts the box: the shaft up and both shafts down turn to "
               "terrain", ["BoxSeal", "BoxSealL", "BoxSealR"], "RETAINED"),
        ("R4", "R21-3-4: the box seal, the outer-shaft seal and the checkered column double the cogs' speed for the life",
         S3_COG_NAMES + ["BoxSeal", "OuterL", "CheckC"], "RETAINED"),
        ("R5", "R21-3-5: entering a side shaft at row E shuts both cells above row E for 1.5 s", ["BlinkL", "BlinkR"],
         "RETAINED"),
        ("R6", "R21-3-6: climbing an outer shaft shuts both their top cells under Nib's head and opens decoy holes above "
               "the pockets", ["OuterL", "OuterR", "DecoyL", "DecoyR"], "RETAINED"),
        ("R7", "R21-3-7: reaching row D shuts both row-C shafts to the corridor and opens a middle shaft under the door "
               "(a lure)", ["SwapL", "SwapR", "Mid"], "RETAINED"),
        ("R8", "R21-3-8: a jump into the middle shaft turns its column checkered and shuts Nib in", ["CheckC", "CheckTop",
                                                                                                    "CheckDoor", "CheckLow"],
         "RETAINED"),
        ("R9", "R21-3-9: arriving in a side pocket caps the shaft above it: the way on is the pocket's outer column",
         ["CapL", "CapR"], "RETAINED"),
        ("R10", "R21-3-10: the door shaft Nib comes to first closes; the far one stays open", ["DoorL", "DoorR"], "RETAINED"),
        ("A1", "A21-3-1: the near door shaft is a seal too: when it closes the cogs double their speed for the last run",
         ["DoorL", "DoorR"] + S3_COG_NAMES, "ADDED"),
        ("A2", "A21-3-2: the pocket's outer column blinks shut for 1.0 s when Nib comes under it, with the cogs much closer",
         ["PBlinkL", "PBlinkR"], "ADDED"),
    ],
    "wrong": [
        ("wait on row E", S3_BAND_UP + ["wait 600"], ["FirstInput"]),
        ("into the middle box", ["dir l", "to 556", "dir 0", "wait 4"] + hops(2) + ["dir r", "wait 700"], ["BoxSeal"]),
        ("up the outer shaft", S3_BAND_UP + ["dir l", "to 172", "dir 0", "wait 4"] + hops(3) +
         ["jump 4", "wait 700"], ["BlinkL", "OuterL"]),
        ("row D to row C and the middle shaft", S3_BAND_UP + S3_ROW_E + hops(2) +
         ["dir r", "to 454", "dir 0", "wait 4"] + hops(2) + ["dir r", "to 790", "dir 0", "wait 4", "jump 4", "wait 700"], ["SwapL", "CheckC"]),
        ("the near door shaft", S3_BAND_UP + S3_ROW_E + S3_CLIMB + S3_POCKET +
         ["dir r", "to 596", "dir 0", "wait 60", "dir r", "to 836", "dir 0", "wait 4"] + hops(2) + ["dir l", "wait 200"], ["DoorL"]),
        ("one 2 s hesitation", S3_BAND_UP + ["wait 120"] + S3_ROW_E + S3_CLIMB + S3_POCKET + S3_CORRIDOR +
         ["dir l", "wait 200"], ["FirstInput", "DoorL"]),
    ],
    "why": "The reference gives the cogs one speed-up and the climb one blink; ours makes the near door shaft a seal too, "
           "so the last run is at double speed, and the pocket's outer column blinks as well, when the cogs are close.",
    "decisions": [
        "Layout: the reference maze on our 48 pt grid, one row higher (lowest floor 576). The door pocket moved right of "
        "the HUD's stage pips (door shafts cols 11 / 16, door x 792): the two routes still need the same walk "
        "(corridor + door block 816 pt each way)",
        "Movement: reference L21's own (walk 137 pt/s, cell hops)",
        "Timing: the cogs rise at 32 pt/s (reference 30) and 64 pt/s after a seal (reference 60–65); they show 0.5 s after "
        "the first input at the room's bottom edge, as measured. Bot, intended (left) route: one extra 1 s stop before the "
        "corridor still clears, 2 s dies; after the near door shaft has closed (double speed) 0.5 s clears, 0.75 s dies. "
        "Mirror (right) route, a shorter corridor walk: 2 s clears, 2.5 s dies. The "
        "reference's clear had < 1 s to spare",
        "The cogs are drawn over the terrain (the cog look, terrain colours): the wall is a visible hazard all the way up",
        "UNKNOWN: the box seal's trigger → Nib under the box's shaft up (col 12), from either side",
        "UNKNOWN: the shaft swap's trigger → Nib arriving on row D from a side shaft (the zone covers the shaft cell above "
        "row D and row D up to the next column): the swap is done before a row-C shaft can be reached",
        "UNKNOWN: the near door shaft's distance → Nib's body within 18 pt of the shaft (his centre ≈ 30 pt), from "
        "either side",
        "UNKNOWN: the speed-up stacking → it does not stack: any seal sets the one fast speed",
        "UNKNOWN: whether the cogs turn → they do not (they rise straight up)",
        "UNKNOWN: the decoy holes and the hole under the door → not usable: no step in them (a jump from the pocket "
        "cannot reach the corridor; Nib is shut in under the hole under the door)",
        "UNKNOWN: the invisible bottom floor's span → the whole room width",
        "UNKNOWN: the blink repeats → once per life (both cells together), as every measured life showed one",
    ],
}
STAGE4 = {
    "spawn": v(S4_SPAWN_X, 240), "kill_y": KILL_Y, "props": ref_props(576.0),
    "solids": walls() + s4_solids(),
    "nodes": [
        block("Connector", r(432, 144, 48, 48), crush=False, trigger_rect=r(336, 192, 48, 48), zone_dir=-1,
              steps=[{"to": v(-48, 0), "time": 0.13, "hide": True}]),
        cell_rule(), step("Conn192", 432, 192), step("Conn144", 432, 144),
        s4_stamp("StampB", 292, 196, v(408, 384)),
        trap("Hover", "hidden_platform", {"platform_rect": r(384, 384, 48, 12), "reveal": NEVER, "blink_count": 0,
                                          "action": VANISH, "fire_with": Path("../StampB"), "chain_delay": 1.15}),
        s4_teeth("RoomFloor", spikes_pos=v(336, 417), count=6, tall=True),
        s4_teeth("RoomCeiling", spikes_pos=v(336, 288), count=6, ceiling=True),
        s4_teeth("RoomLeft", spikes_pos=v(336, 288), count=6, wall_dir=1),
        s4_teeth("RoomRight", spikes_pos=v(468, 288), count=6, wall_dir=-1),
        s4_stamp("StampA", 868, 100, v(168, 480), uses_to_fire=0, approach_rect=r(780, 96, 24, 48),
                 steps=[{"on": "approach", "to": v(96, 0), "time": 0.3}]),
        step("C432", 240, 432), step("C384", 240, 384),
        s4_stamp("StampC", 148, 340, S4_SHAFT),
        step("Shaft432", 816, 432), step("Shaft384", 816, 384), step("Shaft336", 816, 336),
        s4_stamp("StampDL", 532, 292, exit_points=[S4_SHAFT, S4_BOTTOM], use_group=Sn("d")),
        s4_stamp("StampDR", 964, 292, exit_points=[S4_SHAFT, S4_BOTTOM], use_group=Sn("d")),
        step("Left528", 720, 528), step("Left480", 720, 480), step("Left432", 720, 432),
        trap("EWall", "hidden_platform", {"platform_rect": r(624, 384, 12, 48), "reveal": NEVER, "blink_count": 0}),
        s4_stamp("StampE", 580, 388, S4_SHAFT),
        saw("GearE", v(744, 408), 11, start_hidden=True, cog=True, trigger_rect=r(640, 384, 96, 48), zone_dir=-1,
            trigger_delay=0.6, steps=[{"radius": 100.0, "radius_time": 1.5}]),
        saw("GearBottom", v(744, 552), 4, start_hidden=True, cog=True, trigger_rect=r(792, 528, 96, 48),
            trigger_delay=1.1, steps=[{"radius": 18.0, "radius_time": 0.2}, {"to": v(948, 552), "speed": 220.0},
                                      {"radius": 0.0, "radius_time": 0.3}]),
        step("Right528", 912, 528), step("Right480", 912, 480),
        step("Far432", 1056, 432), step("Far384", 1056, 384), step("Far336", 1056, 336),
        s4_stamp("StampF", 1060, 292, v(696, 240)),
        spikes_up("EndFloor", S4_TEETH_X, 240, 6),
        spikes_down("EndCeiling", S4_TEETH_X, 192, 6),
        trap("Door", "moving_exit", {"anchors": [v(S4_DOOR_X0, 240), v(S4_DOOR_X1, 240)],
                                     "triggers": [r(588, 96, 24, 48)], "zone_dir": 1, "hop_linear": True,
                                     "hop_arcs": [0.0], "hop_times": [S4_DOOR_TIME], "hop_open": [True]}),
    ],
    "def": d(mechanic="teleporter", naive_dies=False, solution=S4_SOLUTION, par=28.0, deaths=(4, 10),
             goal="Every stamp sends you somewhere else; chain them before the door slides into the teeth.",
             tags=["teleport", "keep_moving", "vertical", "bait", "chain", "saw", "spikes", "exit", "reading"]),
    "name": "Stamp Chain",
    "map": [
        ("R1", "R21-4-1: walking left in the start pocket, short of stamp B, slides the A–B connector open; two invisible "
               "48 pt steps climb it to corridor A", ["Rule", "Connector", "Conn192", "Conn144"], "RETAINED"),
        ("R2", "R21-4-2: stamp B puts Nib in the closed spiked room; teeth grow on its four walls and the hover floor "
               "gives way", ["StampB", "Hover", "RoomFloor", "RoomCeiling", "RoomLeft", "RoomRight"], "RETAINED"),
        ("R3", "R21-4-3: every stamp dissolves Nib and reforms him 0.65 s later at its exit (not solid, touch = use)",
         ["StampB", "StampA", "StampC", "StampDL", "StampDR", "StampE", "StampF"], "RETAINED"),
        ("R4", "R21-4-4: walking right along corridor A starts the door sliding at constant speed toward the spiked end",
         ["Door"], "RETAINED"),
        ("R5", "R21-4-5: stamp A → the C shape's lower arm; two invisible steps up its vertical",
         ["StampA", "C432", "C384"], "RETAINED"),
        ("R6", "R21-4-6: stamp C → the shaft bottom under D; three invisible steps up into D",
         ["StampC", "Shaft432", "Shaft384", "Shaft336"], "RETAINED"),
        ("R7", "R21-4-7: the first use of either D stamp loops back to the shaft bottom, the second use of either goes "
               "to the bottom corridor", ["StampDL", "StampDR"], "RETAINED"),
        ("R8", "R21-4-8: an invisible wall in corridor E stops Nib short of stamp E; three invisible steps up to E",
         ["EWall", "StampE", "Left528", "Left480", "Left432"], "RETAINED"),
        ("R9", "R21-4-9: walking left in E grows a spiked gear behind Nib at the junction (60 pt/s to r 88)", ["GearE"],
         "RETAINED"),
        ("R10", "R21-4-10: from the bottom corridor right, up the right vertical and the far-right shaft (invisible "
                "steps), stamp F → B's right part, behind the door", ["Right528", "Right480", "Far432", "Far384",
                                                                       "Far336", "StampF"], "RETAINED"),
        ("R11", "R21-4-11: static teeth on the floor and ceiling of B's right end; the door slides into them",
         ["EndFloor", "EndCeiling", "Door"], "RETAINED"),
        ("A1", "A21-4-1: stamp A dodges once: as Nib comes near it slides 96 pt on along corridor A", ["StampA"], "ADDED"),
        ("A2", "A21-4-2: a second gear grows at the bottom corridor's left end 1.1 s after Nib reforms there and rolls "
               "right under the right vertical", ["GearBottom"], "ADDED"),
    ],
    "wrong": [
        ("walk left into stamp B", ["dir l", "wait 200"], ["Connector", "StampB", "RoomLeft"]),
        ("stand still in the spiked room", S4_OPEN + ["dir l", "to 350", "dir 0", "wait 200"],
         ["StampB", "Hover", "RoomFloor"]),
        ("go left from the bottom corridor, up into E", S4_TO_BOTTOM + S4_LEFT_E, ["GearE"]),
        ("stop 1.8 s where the last D stamp puts Nib", S4_TO_BOTTOM + ["wait 110"] + S4_TO_F + ["dir r", "wait 300"],
         ["GearBottom"]),
        ("stop 3 s in D: the door slides into the teeth first", S4_TO_BOTTOM[:-5] + ["wait 180"] + S4_TO_BOTTOM[-5:] + S4_TO_F
         + ["dir r", "wait 300"], ["Door"]),
    ],
    "why": "The reference races the door through one loop-back; ours keeps a tighter race (≈ 2.5 s to "
           "spare), makes stamp A run from Nib once and sends a second gear after a Nib who pauses where the last D "
           "stamp puts him, so no reform is a place to stop.",
    "decisions": [
        "UNKNOWN: the D-stamp rule → one use count shared by both D stamps (Teleporter.use_group): the first use of "
        "either loops back to the shaft bottom, every later use of either goes to the bottom corridor (fits both runs)",
        "UNKNOWN: whether stamp E works → it is a real stamp (exit: the shaft bottom), but the invisible wall stops Nib's "
        "left edge 12 pt short of it: it can never be touched",
        "UNKNOWN: the gear's size → fixed at the E / vertical junction, it grows from r 11 at ≈ 60 pt/s to r 100 (reference "
        "88: our Nib's hurtbox is narrower, the gear must still reach him at the invisible wall) and stays; only a Nib who "
        "turns back before it appears gets out",
        "UNKNOWN: the spiked room → Nib reforms on an invisible hover floor (feet 384), the teeth come out of all four "
        "walls 0.1 s later, and the hover floor gives way 0.5 s after the reform: standing still dies too (no softlock)",
        "UNKNOWN: the door at the spiked end → it slides on into the teeth and stops in their middle (x 1128); from ≈ "
        "18.6 s after the trigger it cannot be reached without touching a tooth: the life is lost (as 010·3's spike bed), "
        "walking into the teeth or Restart. No new door behaviour",
        "UNKNOWN: the trigger lines → the connector opens when Nib's left edge passes x 384 walking left (52 pt short of "
        "stamp B: the reference's ≈ 0.2 s stopping window); the door line is x 588–612 in A, walking right",
        "UNKNOWN: second uses of stamps A, C, F → the same exit every time",
        "Movement: reference L21's own (walk 137 pt/s, cell hops); a third invisible step at 336 in the far-right shaft lets a "
        "hop reach stamp F",
        "Timing: the door slides 696 → 1128 in 24.6 s (17.6 pt/s; reference ≈ 15 px/s): the route with a 2 s stop still "
        "clears, a 3 s stop loses it",
        "Room: reference y − 48 (lowest floor 576) on the 48 pt grid; corridor A runs two cells past stamp A for A21-4-1",
        "Both gears use the SawBlade cog look (terrain colour, L20 S5): no new skin",
    ],
}
STAGE5 = {
    "spawn": v(600, 432), "kill_y": KILL_Y, "props": ref_props(576.0),
    "solids": walls() + side_fill(384, 912) + [r(384, 0, 528, 96)],
    "nodes": [
        trap("Rule", "control_rule", {"jump_mode": S5_RULE, "move_mode": S5_RULE, "remap_targets": [Path("../Blocks")],
                                      "show_cue": False}),
        trap("Blocks", "puppet_blocks", {"blocks": [Path("../NibBlock")], "join_block": Path("../Pusher"),
                                         "join_after": 6, "bounds": r(336, 48, 624, 672), "step_time": 0.2,
                                         "lockout": 0.1}),
        block("NibBlock", s5_cell(4, 7), carry_x=False),
        block("Pusher", s5_cell(3, 0), carry_x=False, start_hidden=True),
        block("WallNub", r(S5_X0, 396, 12, 24), solid=False, crush=False, nub=True, nub_base=v(-1, 0),
              fire_with=Path("../Blocks"), fire_signal=Sn("lifted"), steps=[{"to": v(-12, 0), "time": 0.1}]),
        block("CeilNub", r(588, S5_Y0, 24, 12), solid=False, crush=False, nub=True, nub_base=v(0, -1)),
        block("LaneBlock", s5_cell(8, -1), trigger_rect=r(672, 104, 48, 40),
              steps=[{"to": v(0, 48), "time": 0.15}, {"wait": 1.5, "to": v(0, 0), "time": 0.2}]),
        ("trap", "Door", {"script": "moving_exit", "anchors": [v(840, 528), v(888, 528)], "triggers": [r(816, 104, 48, 40)],
                          "hop_arcs": [0.0], "hop_time": 0.3, "pedestal": v(48, 48), "door_enter_airborne": True}),
    ],
    "def": d(mechanic="puppet_blocks", solution=S5_SOLUTION, par=12.0, deaths=(3, 8),
             goal="The buttons move the blocks, not you: lift, get pushed, wait for the lane, and drop where the door went.",
             tags=["controls", "puppet", "crush", "reading", "stop_and_look", "patience"]),
    "name": "Strings Attached",
    "map": [
        ("R1", "R21-5-1: the controls move the blocks, not Nib: Jump lifts Nib's block one cell, Left / Right slide the "
               "group one cell, one press = one cell; Nib never walks or jumps", ["Rule", "Blocks", "NibBlock"], "RETAINED"),
        ("R2", "R21-5-2: a press during a step (or within 0.1 s after it) is dropped: no input buffer", ["Blocks"],
         "RETAINED"),
        ("R3", "R21-5-3: on the 6th lift a second block pops in from its centre beside Nib (col 3, flush with the ceiling) "
               "and moves with the group from then on", ["Pusher"], "RETAINED"),
        ("R4", "R21-5-4: a 7th lift presses Nib into the ceiling (crush); the pusher slides up into it",
         ["NibBlock", "@terrain"], "RETAINED"),
        ("R5", "R21-5-5: Right: the pusher shoves Nib along with his block; Left: the blocks slide from under him (no "
               "sideways carry)", ["Pusher", "NibBlock"], "RETAINED"),
        ("R6", "R21-5-6: no floor: a Nib dropped anywhere but over the door falls out of the room",
         ["@stage.kill_y"], "RETAINED"),
        ("R7", "R21-5-7: the door on its floating block is entered from above in mid-fall", ["Door"], "RETAINED"),
        ("R8", "R21-5-8: the left-wall nub at Nib's row slides into the wall on the first Jump of each life; the ceiling "
               "nub over his column stays", ["WallNub", "CeilNub"], "RETAINED"),
        ("A1", "A21-5-1: when Nib is pushed over the door, the door slides one cell right on its block: one more push, "
               "then the drop", ["Door"], "ADDED"),
        ("A2", "A21-5-2: when Nib is pushed into col 6, a ceiling block drops into the lane at col 8 for 1.5 s: a push "
               "into it crushes him against it, so the pushes stop for a beat at col 7", ["LaneBlock"], "ADDED"),
    ],
    "wrong": [
        ("slide before the pusher is there", S5_R + ["wait 120"], ["Blocks"]),
        ("a seventh lift", S5_UP + S5_LIFT + ["wait 60"], ["Blocks", "Pusher", "WallNub"]),
        ("drop at once after the lifts", S5_UP + S5_L + ["wait 120"], ["Blocks", "Pusher"]),
        ("keep pushing into the lane", S5_UP + S5_R * 4 + ["wait 60"], ["Pusher", "LaneBlock"]),
        ("drop where the door was", S5_UP + S5_TO_LANE + S5_WAIT + S5_R * 2 + S5_L + ["wait 120"], ["Door"]),
        ("one push too many", S5_UP + S5_TO_LANE + S5_WAIT + S5_R * 4 + ["wait 60"], ["Door"]),
    ],
    "why": "The reference door waits under the push lane; ours steps aside when Nib comes over it, and a block drops "
           "into the lane on the way, so neither a steady rhythm of pushes nor a quick drop gets through.",
    "decisions": [
        "UNKNOWN: Left / Right before the pusher exists → they slide Nib's block from under him like Left does later "
        "(no sideways carry): the first L or R is a death the player learns from",
        "UNKNOWN: Nib's own controls → fully off: Left / Right / Jump never walk or jump him (ControlRule move_mode and "
        "jump_mode REMAP); he only falls",
        "UNKNOWN: the input lockout → no buffer: a press during the 0.2 s step or the 0.1 s after it is dropped; a held "
        "key never repeats (one press = one cell)",
        "UNKNOWN: Nib's collider → ours is 24 pt wide: the pusher leaves a 12 pt gap at the start (reference 11–17 px); "
        "after the first push he stands on the left half of his block, 12 pt left of the door's centre",
        "UNKNOWN: Right past the last column → the group may go one cell into the wall, so that push crushes Nib "
        "against the right wall (as a 7th lift crushes him against the ceiling); a further press is dropped",
        "UNKNOWN: the door from beside → it can only be entered from above (Nib never walks); one column beside it he "
        "falls past its block",
        "UNKNOWN: the nubs → look only (the reference never uses them): the left one marks Nib's start row and retracts "
        "on the first Jump, the ceiling one marks his column, never blocks anything",
        "Inputs during the death screen do nothing (reference: they still moved the blocks): presses come only from a "
        "live Nib",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
