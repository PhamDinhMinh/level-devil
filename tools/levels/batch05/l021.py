# Level 021 · Dug Out (D5). Phase 4.5 Batch 05 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch05_l21_measured.md (authoritative). Design input: its "Design notes for our Level 021·N"
# blocks and docs/BATCH_05_RESEARCH_REPORT.md. World x = reference play px + 8 (play px = screen x − 160), y 1:1.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Dug Out",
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
S1_CLIMB = ["dir r", "to 470", "jump 30", "grounded", "to 878", "dir 0", "wait 6",
            "jump 30", "grounded", "jump 30", "grounded",                          # 480, 432 (right column)
            "dir l", "to 800", "dir 0", "jump 30", "grounded",                     # walk onto the block, up to 384
            "dir l", "jump 30", "grounded", "dir 0",                               # left into the left column (336)
            "jump 30", "grounded"]                                                 # 288: the block starts rising
S1_TOP_RUN = ["dir r", "to 872", "dir 0", "jump 30", "grounded", "jump 30", "grounded", "jump 30", "grounded"]
S1_SOLUTION = S1_CLIMB + S1_TOP_RUN + ["dir l", "to 452", "jump 30", "grounded", "clear 240"]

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
        trap("Floor", "hidden_platform", {"platform_rect": r(288, S1_FLOOR, 720, 24), "reveal": NEVER, "blink_count": 0}),
        step("Ledge", 448, S1_LEDGE, 560),
        ("spikes", "TeethLow", {"position": v(832, 432), "count": 2, "direction": "r", "visual_hazard": True}),
        ("spikes", "TeethMid", {"position": v(800, 288), "count": 2, "direction": "l", "visual_hazard": True}),
        ("spikes", "TeethTop", {"position": v(832, S1_TOP), "count": 2, "direction": "r", "visual_hazard": True}),
        step("Step480", 844, 480, 68), step("Step432", 844, 432, 68), step("Step384", 776, 384, 48),
        step("Step336", S1_COL_L, 336, 48), step("Step288", S1_COL_L, 288, 84),
        step("Step240", S1_COL_R, 240, 68),
        step("Step192", S1_COL_R, 192, 68, trigger_rect=r(S1_COL_R, 152, 68, 40), zone_require="grounded",
             action=VANISH, wobble_time=0.45),
        step("Step144", S1_COL_R - 12, S1_TOP, 80),
        block("Chaser", r(712, 560, 192, 64), behind_terrain=False, spiked=True, spiked_sides=True, spiked_silhouette=True,
              crush=False, trigger_rect=r(S1_COL_L, 248, 48, 40), zone_require="grounded",
              steps=[{"wait": 0.8, "to": v(0, -492), "speed": S1_RISE},
                     {"wait": 0.35, "to": v(-280, -492), "speed": 160.0}]),
        trap("DoorTeeth", "hidden_spikes", {"spikes_pos": v(368, S1_TOP - 15), "count": 2, "tall": True, "visual_hazard": True,
                                            "up_time": -1.0, "trigger_rect": r(560, 96, 24, 48), "armed_by": Path("../Chaser")}),
        ("exit", "Exit", {"position": v(318, S1_TOP)}),
    ],
    "def": d(mechanic="hidden_platform", naive_dies=False, solution=S1_SOLUTION, par=16.0, deaths=(5, 12),
             goal="Find the stairs nobody drew, and do not stop once the block below starts to rise.",
             tags=["vertical", "keep_moving", "reading", "disguise", "spikes", "timing"]),
    "name": "The Stairs Nobody Drew",
    "map": [
        ("R1", "R21-1-1: a jump from the start block lands on an invisible ledge under the lower room's ceiling",
         ["Floor", "Ledge"], "RETAINED"),
        ("R2", "R21-1-2: invisible 48 pt stairs zig-zag up the shaft", ["Step480", "Step432", "Step384", "Step336", "Step288",
                                                                        "Step240", "Step144"], "RETAINED"),
        ("R3", "R21-1-3: teeth on the shaft's blocks kill a straight jump and a step taken at the wrong height",
         ["TeethLow", "TeethMid", "TeethTop"], "RETAINED"),
        ("R4", "R21-1-4: when Nib reaches the left column's top step a spiked block rises through the terrain after him",
         ["Chaser"], "RETAINED"),
        ("R5", "R21-1-5: teeth pop up on the corridor floor before the door once the block has surfaced", ["DoorTeeth"],
         "RETAINED"),
        ("A1", "A21-1-1: the surfaced block slides on along the corridor toward the door and stops at the teeth",
         ["Chaser"], "ADDED"),
        ("A2", "A21-1-2: the step at 192 gives way 0.45 s after Nib lands on it: no pause on the last climb", ["Step192"],
         "ADDED"),
    ],
    "wrong": [
        ("walk along the floor", ["dir r", "wait 200"], []),
        ("walk left from the shaft's first step", S1_CLIMB[:9] + ["dir l", "wait 60"], []),
        ("jump straight up twice from the block", S1_CLIMB[:11] + ["dir l", "to 806", "dir 0", "jump 30", "grounded", "jump 30",
                                                                    "wait 60"], []),
        ("rest on the left column", S1_CLIMB + ["wait 400"], ["Chaser"]),
        ("rest on the 192 step", S1_CLIMB + S1_TOP_RUN[:7] + ["wait 120"], ["Step192"]),
        ("wait for the teeth to go", S1_CLIMB + S1_TOP_RUN + ["dir l", "to 440", "dir 0", "wait 200"], ["Chaser", "DoorTeeth"]),
    ],
    "why": "The reference's block stops where it surfaces; ours follows Nib along the corridor, so the jump over the "
           "teeth has to come at once, and the last climb has no step to rest on.",
    "decisions": ["UNKNOWN: the pop-up teeth → they stay up for the life: Nib jumps them to reach the door",
                  "UNKNOWN: the block's trigger height → standing on the left column's top step (288)",
                  "UNKNOWN: the pop-up teeth's trigger → Nib walking left past x 584 in the corridor once the block has started; they come up ≈ 0.7 s ahead of a running Nib",
                  "The block surfaces 3.7 s after the trigger (reference ≈ 4.5 s): our Nib climbs faster; the margin of a clean climb stays ≈ 0.6 s"],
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
S2_TO_BRANCH = ["dir r", "to 832", "dir 0", "wait 8", "jump 30", "grounded", "jump 30", "grounded"]   # 528, 480
S2_CONNECTOR = ["dir l", "to 466", "dir 0", "jump 30", "grounded", "jump 30", "grounded"]            # 432, 384
S2_THIRD = ["dir r", "to 734", "dir 0", "wait 4", "jump 30", "grounded", "jump 30", "grounded"]        # 336, 288
S2_UPPER = ["jump 30", "grounded", "jump 30", "grounded", "dir l", "to 514", "dir 0"]                 # 240, 192, left
S2_SOLUTION = S2_TO_BRANCH + S2_CONNECTOR + S2_THIRD + S2_UPPER + ["jump 30", "grounded", "jump 30", "grounded",
                                                                  "dir r", "clear 300"]

STAGE2 = {
    "spawn": v(648, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
    "solids": walls() + side_fill(288, 1008) + [r(288, 0, 720, 48), r(288, 624, 720, 96)] + s2_cells("#"),
    "nodes": [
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
            steps=[{"to": v(264, 552), "time": 0.0}, {"to": v(744, 552), "speed": 300.0}]),
        saw("ShaftSaw", v(840, 168), S2_SAW_R, start_hidden=True, fire_with=Path("../Dig1"),
            hold_triggers=[r(816, 440, 48, 40)], hold_require="grounded",
            steps=[{"to": v(840, 168), "time": 0.0}, {"hold": 0, "wait": 1.7, "to": v(840, 456), "speed": 320.0},
                   {"to": v(504, 456), "speed": 240.0},
                   {"wait": 0.5, "to": v(456, 456), "speed": 240.0}, {"to": v(456, 360), "speed": 240.0},
                   {"to": v(700, 360), "speed": 220.0}]),
        saw("LeftSaw", v(264, 456), S2_SAW_R, start_hidden=True, trigger_rect=r(288, 432, 72, 48), armed_by=Path("../Branch1"),
            steps=[{"to": v(264, 456), "time": 0.0}, {"to": v(792, 456), "speed": 300.0}]),
        saw("LoopSaw", v(792, 168), S2_SAW_R, start_hidden=True, trigger_rect=r(480, 144, 232, 48), armed_by=Path("../Loop1"),
            trigger_delay=0.2, steps=[{"to": v(792, 168), "time": 0.0}, {"to": v(520, 168), "speed": 230.0}]),
        ("exit", "Exit", {"position": v(840, 96)}),
    ],
    "def": d(mechanic="moving_block", naive_dies=False, solution=S2_SOLUTION, par=20.0, deaths=(5, 12),
             goal="The room is solid until you move; every tunnel you open lets a saw in behind you.",
             tags=["keep_moving", "reading", "saw", "vertical", "chain"]),
    "name": "Dug Out",
    "map": [
        ("R1", "R21-2-1: walking right digs the tunnel on and a shaft up to a waiting saw",
         ["Dig1", "Dig2", "Dig3"], "RETAINED"),
        ("R2", "R21-2-2: invisible 48 pt steps up the shaft; an invisible lid stops a third jump",
         ["Shaft528", "Shaft480", "Shaft432", "ShaftLid"], "RETAINED"),
        ("R3", "R21-2-3: on the second step two branches and a connector open on the left",
         ["Branch1", "Branch2", "Branch3"], "RETAINED"),
        ("R4", "R21-2-4: 1.7 s later the saw drops down the shaft and runs along the lower branch after Nib",
         ["ShaftSaw"], "RETAINED"),
        ("R5", "R21-2-5: a saw comes in from the left wall at the left end of a tunnel (the start tunnel and the lower "
               "branch)", ["DigLeft1", "FloorSaw", "LeftSaw"], "RETAINED"),
        ("R6", "R21-2-6 / R21-2-7: the connector climbs on two invisible steps from its foot only; beside it the jump bumps",
         ["Conn432", "Conn384"], "RETAINED"),
        ("R7", "R21-2-8: at the upper branch's end a third shaft opens with a loop above it",
         ["Loop1", "Loop2", "Loop3", "Loop4", "Loop5", "Third336", "Third288", "Third240", "Third192", "Left144", "Left96"],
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
                  "Saw speeds are set against our faster Nib: the chase runs at 240 pt/s (Nib ≈ 245)"],
}


def placeholder(name, n):
    """Batch 05 work in progress: a plain stage that keeps the level buildable until stage n is written."""
    x = 240 + 144 * n
    return {
        "spawn": v(168, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [ground(48, x - 48, 576), ground(x + 96, 1152 - x, 576)],
        "nodes": [("exit", "Exit", {"position": v(1128, 576)})],
        "def": d(difficulty=1, mechanic="hidden_platform", solution=["dir r", "to %d" % (x - 20), "jump 30", "clear 300"],
                 par=5.0, deaths=(0, 1), goal="Placeholder (Batch 05 work in progress).", tags=["breather"]),
        "name": name,
        "map": [("R1", "R21-%d: placeholder until the stage is written" % n, ["@terrain"], "RETAINED")],
        "wrong": [("walk on", ["dir r", "wait 200"], [])],
        "why": "Placeholder.",
        "decisions": [],
    }


STAGE3 = placeholder("Placeholder 3", 3)
STAGE4 = placeholder("Placeholder 4", 4)
STAGE5 = placeholder("Placeholder 5", 5)

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
