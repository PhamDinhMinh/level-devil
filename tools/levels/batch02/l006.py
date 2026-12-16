# Level 006 · Moving Platforms (D4–D6). Phase 4.2 Batch 02, Design Gate approved 2026-12-15.
# Mapping: docs/BATCH_02_STAGE_MAPPING.md "Level 006" (RETAINED 20 / ADDED 10); Pencil board 60.6.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn.

LEVEL = {
    "name": "Moving Platforms",
    "reference": "reference L6",
    "goal": "Platforms keep a schedule: read when each block moves, then ride the one that keeps its promise.",
    "tags": ["platform", "carry", "sequence", "timing"],
}

KILL_Y = 780.0
ROW_SPEED = 147.0                       # U6: the 006·2 row, both ways


def start():
    """The first input of a life (left, right or jump) starts the stage's schedule."""
    return ("trap", "Start", {"script": "first_input"})


def block(name, rect, steps, **kw):
    props = {"script": "moving_block", "block_rect": rect}
    if steps:
        props["steps"] = steps
    props.update(kw)
    return ("trap", name, props)


def fall_floor(name, rect, **kw):
    props = {"script": "collapsing_floor", "segment_rect": rect,
             "trigger_rect": r(rect[0], rect[1] - 24, rect[2], 24)}
    props.update(kw)
    return ("trap", name, props)


# ---- 006·2 row: 5 blocks wrap behind the left wall and come back out of the ledge pillar ---------
ROW_W, ROW_Y = 96.0, 432.0
WRAP_L, WRAP_R = -48.0, 1104.0          # left edge fully behind the left wall / behind the ledge pillar
ROW_PITCH = (WRAP_R - WRAP_L) / 5.0     # 230.4: an even loop (the board's 192 pt pitch cannot close it)
DOCK_CX = 1104.0 - 72.0                 # a widened block (144) docks with its right edge on the ledge


def row_block(k):
    x0 = 720.0 + (k - 4) * ROW_PITCH    # Row4 carries Nib at x 768
    dock = DOCK_CX - (x0 + ROW_W / 2.0)
    props = {
        "loop": True, "behind_terrain": True, "fire_with": Path("../Start"),
        "steps": [
            {"to": v(WRAP_L - x0, 0), "speed": ROW_SPEED},
            {"to": v(WRAP_R - x0, 0), "snap": True},
            {"to": v(0, 0), "speed": ROW_SPEED},
        ],
        # R3: riding past the line turns the row right for good; it widens 96 → 144 in 0.4 s.
        # A2: a block at the ledge sinks 48 pt 0.4 s later (transient), then drops away.
        "switch_steps": [
            {"to": v(dock, 0), "speed": ROW_SPEED, "size": v(144, 24), "size_time": 0.4},
            {"to": v(dock, 48), "wait": 0.4, "time": 0.2, "transient": True},
            {"to": v(dock, 330), "time": 0.5, "hide": True},
        ],
    }
    if k == 1:
        props["switch_rect"] = r(560, 396, 40, 36)
        props["switch_require"] = "grounded"
    else:
        props["switch_with"] = Path("../Row1")
    return block("Row%d" % k, r(x0, ROW_Y, ROW_W, 24), props.pop("steps"), **props)


# ---- 006·3 stacker --------------------------------------------------------------------------------
SEED_TO_L1 = 1.0                        # layer 1 starts sliding 1.0 s after the seed landing
BEAT = 1.25                             # reference layer rhythm (75 f)
SLIDE = 0.25


def layer(k):
    top = 528.0 - 48.0 * k
    left = k % 2 == 1
    x0 = 384.0 if left else 768.0       # BEFORE: inside the shaft wall (terrain look, behind it)
    return block("Layer%d" % k, r(x0, top, 144, 48), [{"to": v(144 if left else -144, 0), "time": SLIDE}],
                 fire_with=Path("../Seed"), chain_delay=SEED_TO_L1 + (k - 1) * BEAT, crush=False,
                 stone=False, behind_terrain=True)


# ---- 006·4 vanishing bridge -----------------------------------------------------------------------
STONE_X = [312.0, 444.0, 576.0, 708.0, 840.0]
STONE_APPEAR = [0.0, 0.8, 1.6, 2.4, 4.0]       # after Nib reaches the edge (R2, R3; R4: Stone5 +1.6)
STONE_LIFE = [1.2, 1.2, 1.2, 1.8, 1.2]         # review fix: Stone4 lives 1.8 s


def stone(k):
    i = k - 1
    return block("Stone%d" % k, r(STONE_X[i], 432, 72, 24), [
        {"time": 0.01, "hide": True},                                  # R1: gone on the first input
        {"hold": 0, "wait": STONE_APPEAR[i], "time": 0.01},            # back on the edge's schedule
        {"wait": STONE_LIFE[i], "time": 0.01, "hide": True},           # vanishes behind Nib
    ], fire_with=Path("../Start"), hold_triggers=[r(240, 384, 48, 48)])


STAGES = [
    # 006·1 Three Ferries — R1 three joined ferries start 0.5 s after the first input (120 pt/s), R2 left
    # drops at 2.1 s, R3 right at 4.2 s, R4 middle docks at 6.1 s; A1 the lip collapses under a step,
    # A2 the lintel falls on a run for the door: stop, let it land, climb it.
    {
        "name": "Three Ferries",
        "map": [
            ("R1", "Three joined ferries leave 0.5 s after the first input (120 pt/s); the choice is blind",
             ["Start", "FerryL", "FerryM", "FerryR", "Pit"], "RETAINED"),
            ("R2", "The left ferry drops ≈ 2.1 s after the start", ["FerryL"], "RETAINED"),
            ("R3", "The right ferry drops ≈ 4.2 s after the start", ["FerryR"], "RETAINED"),
            ("R4", "The middle ferry docks at the door ledge ≈ 6.1 s after the start", ["FerryM", "@terrain"], "RETAINED"),
            ("A1", "Ours: the ledge lip collapses 0.15 s after Nib lands on it; jump off the ferry at once",
             ["Lip"], "ADDED"),
            ("A2", "Ours: the lintel falls on a Nib on the ledge; stop, let it land, hop it to the door",
             ["Lintel", "Exit"], "ADDED"),
        ],
        "wrong": [
            ("ride the left ferry", ["to 230", "dir 0", "wait 400"], ["FerryL"]),
            ("ride the right ferry", ["to 520", "dir 0", "wait 400"], ["FerryR"]),
            ("jump off the middle ferry before the dock", ["to 330", "dir 0", "wait 200", "dir r", "jump 30", "grounded"], []),
            ("walk off the docked ferry onto the lip", ["to 380", "dir 0", "wait 310", "to 1080", "dir 0", "wait 60"], ["Lip"]),
            ("run on for the door", ["to 380", "dir 0", "wait 310", "to 1036", "jump 20", "dir 0", "grounded", "to 1224"],
             ["Lintel"]),
        ],
        "why": "The reference ends when the middle ferry docks; ours punishes the natural walk off the ferry, then the "
               "natural run to the door, with opposite answers (jump at once, then wait).",
        "decisions": [
            "Implementation: the lintel trigger only covered the ledge lip for a GROUNDED Nib (a long jump skipped it) "
            "→ trigger = the whole ledge column x 1104–1248, any contact",
            "VTC review: the Lip waits 0.15 s with no cracks or wobble (pre_motion_tells off)",
        ],
        "spawn": v(120, 432), "kill_y": KILL_Y, "props": dict(ref_props(432.0), air_keeps_platform_speed=False),
        "solids": walls() + [ground(48, 144, 432), ground(192, 864, 576), ground(1104, 144, 432),
                             r(1008, 0, 240, 240)],
        "nodes": [
            start(),
            spikes_up("Pit", 192, 576, 36),
            block("FerryL", r(192, 432, 96, 24), [{"to": v(252, 0), "time": 2.1},
                                                  {"to": v(252, 400), "time": 0.35, "hide": True}],
                  fire_with=Path("../Start"), chain_delay=0.5),
            block("FerryM", r(288, 432, 96, 24), [{"to": v(672, 0), "time": 5.6}],
                  fire_with=Path("../Start"), chain_delay=0.5),
            block("FerryR", r(384, 432, 96, 24), [{"to": v(504, 0), "time": 4.2},
                                                  {"to": v(504, 400), "time": 0.35, "hide": True}],
                  fire_with=Path("../Start"), chain_delay=0.5),
            ("trap", "Lip", {"script": "collapsing_floor", "segment_rect": r(1056, 432, 48, 288),
                             "trigger_rect": r(1056, 420, 48, 12), "zone_require": "grounded",
                             "shake_time": 0.15}),
            ("trap", "Lintel", {"script": "falling_block", "block_rect": r(1152, 240, 48, 48), "land_y": 432.0,
                                "trigger_rect": r(1104, 240, 144, 192),
                                "shake_time": 0.0, "fall_gravity": 2351.0, "stone": False}),
            ("exit", "Exit", {"position": v(1224, 432)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Three ferries, one honest: ride the middle one, jump off at the dock, then stop for the lintel.",
            "mechanic": "moving_block",
            "tags": ["platform", "carry", "sequence", "timed", "drop", "crush", "stop_and_look", "multi_trap"],
            "par": 9.5, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 380", "dir 0", "wait 310", "to 1036", "jump 20", "dir 0", "grounded",
                         "wait 30", "dir r", "jump 30", "grounded", "to 1224"],
        },
    },
    # 006·2 Turnstile Row — R1 the first input scrolls the row left (147 pt/s), wrapping through the wall;
    # R2 no air carry; R3 riding past the line turns it right for good and widens it; A1 hidden ceiling
    # spikes pop 0.2 s after the turn; A2 the docking block sinks 0.4 s after it meets the ledge; R4 jump up.
    {
        "name": "Turnstile Row",
        "map": [
            ("R1", "The first input scrolls a row of blocks toward a wall, where they wrap into it (147 pt/s)",
             ["Start", "Row1", "Row2", "Row3", "Row4", "Row5", "Pit"], "RETAINED"),
            ("R2", "Nib keeps no platform speed in the air", ["@stage.air_keeps_platform_speed"], "RETAINED"),
            ("R3", "Riding past a line reverses the row for good, and the blocks widen 96 → 144",
             ["Row1", "Row2", "Row3", "Row4", "Row5"], "RETAINED"),
            ("A1", "Ours: hidden ceiling spikes pop 0.2 s after the turn, so a jump at the turn kills", ["Turn"], "ADDED"),
            ("A2", "Ours: a block that meets the ledge sinks 48 pt 0.4 s later, then drops away",
             ["Row1", "Row2", "Row3", "Row4", "Row5"], "ADDED"),
            ("R4", "The door ledge is reached by a jump from the block's edge", ["@terrain", "Exit"], "RETAINED"),
        ],
        "wrong": [
            ("jump toward the ledge before the turn", ["dir r", "jump 30", "grounded", "jump 30", "grounded", "wait 300"], []),
            ("jump at the turn", ["to 760", "dir 0", "wait 70", "jump 30", "grounded", "wait 200"], ["Turn"]),
            ("wait on the docked block", ["to 760", "dir 0", "wait 400"], ["Turn"]),
        ],
        "why": "The relief jump at the turn is now deadly, and the reference lets Nib wait on the block at the ledge; "
               "ours sinks it.",
        "decisions": [
            "Implementation: a 192 pt pitch could not close an even loop → five blocks, pitch 230.4 pt, 147 pt/s, "
            "hidden behind the terrain while they wrap",
            "Implementation: the popped spikes must hang flush under a low ceiling → ceiling piece y 240–372, six "
            "ceiling teeth x 504–648 pop 12 pt 0.2 s after the turn (ceiling sliding_hazard instead of hidden_spikes)",
        ],
        "spawn": v(768, 432), "kill_y": KILL_Y, "props": dict(ref_props(432.0), air_keeps_platform_speed=False),
        "solids": walls() + [ground(48, 1056, 576), ground(1104, 144, 384), r(480, 240, 240, 132)],
        "nodes": [
            start(),
            spikes_up("Pit", 48, 576, 44),
            ("trap", "Turn", {"script": "sliding_hazard", "spikes_pos": v(504, 372), "count": 6, "ceiling": True,
                              "start_hidden": True, "offset": v(0, 0), "rise_time": 0.06, "move_time": 0.01,
                              "visual_hazard": True, "trigger_rect": r(560, 396, 40, 36),
                              "zone_require": "grounded", "trigger_delay": 0.2}),
            row_block(1), row_block(2), row_block(3), row_block(4), row_block(5),
            ("exit", "Exit", {"position": v(1176, 384)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "The row turns when you ride past the line; don't jump at the turn, and leave the block the moment it docks.",
            "mechanic": "moving_block",
            "tags": ["platform", "carry", "sequence", "ceiling", "hidden", "timing", "direction_reversal", "patience"],
            "par": 6.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 760", "dir 0", "wait 234", "dir r", "jump 30", "grounded", "to 1176"],
        },
    },
    # 006·3 Stacker — R1 landing on the seed starts the build; R2 five layers slide out of the shaft walls,
    # alternating, 1.25 s apart; R3 a layer shoves a standing Nib; A1 a spike pulse on layer 3 (+0.45 to
    # +0.70 s after it lands); R4 the edge jump to the ledge; A2 the landing module's spikes pop at +0.25 s.
    {
        "name": "Stacker",
        "map": [
            ("R1", "Landing on a floating block in a shaft starts the build", ["Seed"], "RETAINED"),
            ("R2", "Wall blocks slide in at Nib's feet from alternating sides, ≈ 1.25 s apart, 5 layers",
             ["Layer1", "Layer2", "Layer3", "Layer4", "Layer5"], "RETAINED"),
            ("R3", "A block that arrives while Nib is in its path shoves Nib off",
             ["Layer1", "Layer2", "Layer3", "Layer4", "Layer5"], "RETAINED"),
            ("A1", "Ours: a spike pulse on layer 3 (+0.45 to +0.70 s): two jumps on that beat", ["Thorn", "Layer3"],
             "ADDED"),
            ("R4", "From the pillar top, walk to its edge and jump to the ledge", ["Layer5", "@terrain"], "RETAINED"),
            ("A2", "Ours: the ledge landing module pops spikes 0.25 s after the landing; keep running",
             ["Doorstep", "Exit"], "ADDED"),
        ],
        "wrong": [
            ("one jump on layer 3", ["to 600", "dir 0", "grounded 120", "dir r", "to 646", "dir 0", "wait 49", "jump 30",
                                     "grounded", "wait 48", "jump 30", "grounded", "wait 41", "jump 30", "grounded",
                                     "wait 60"], ["Thorn"]),
            ("stop on the ledge landing", ["to 600", "dir 0", "grounded 120", "dir r", "to 646", "dir 0", "wait 49",
                                           "jump 30", "grounded", "wait 48", "jump 30", "grounded", "wait 41", "jump 30",
                                           "grounded", "wait 4", "jump 30", "grounded", "wait 11", "jump 30", "grounded",
                                           "wait 45", "jump 30", "grounded", "to 676", "jump 30", "grounded", "dir 0",
                                           "wait 60"], ["Doorstep"]),
        ],
        "why": "The reference's rhythm is one jump per layer; layer 3 now forces an off-beat double jump, and the "
               "landing on the ledge cannot be a rest.",
        "decisions": [
            "Pre-implementation review: spikes up for good at +0.6 s made Layer4 unreachable → the Thorn is a pulse "
            "(+0.45 to +0.70 s), 11 f take-off window",
            "Implementation: Doorstep at x 816–864 was still under a running Nib at +0.25 s → Doorstep on the landing "
            "module x 768–816",
            "Doc correction: waiting on the seed is a lost beat (Layer1 shoves Nib onto the seed's end, Layer2 walls "
            "him in, Restart), not a spike death",
        ],
        "spawn": v(120, 192), "kill_y": KILL_Y, "props": ref_props(192.0),
        "solids": walls() + [ground(48, 480, 192), ground(528, 240, 576), ground(768, 480, 288)],
        "nodes": [
            spikes_up("PitL", 528, 576, 3),
            spikes_up("PitR", 696, 576, 3),
            block("Seed", r(600, 528, 96, 24), [], trigger_rect=r(600, 504, 96, 24), zone_require="landed"),
            # A1 (review fix: a pulse): drawn before the layers, so layer 3 hides the lowered teeth
            ("trap", "Thorn", {"script": "hidden_spikes", "spikes_pos": v(528, 369), "count": 6, "tall": True,
                               "visual_hazard": True, "reveal_on_fire": True, "pop_time": 0.05, "up_time": 0.2,
                               "fire_with": Path("../Seed"),
                               "chain_delay": SEED_TO_L1 + 2 * BEAT + SLIDE + 0.45}),
            layer(1), layer(2), layer(3), layer(4), layer(5),
            # A2 (implementation fix): the landing module x 768–816; the board's 816–864 is where a running
            # Nib is 0.25 s after the edge jump, so it could not be outrun
            ("trap", "Doorstep", {"script": "hidden_spikes", "spikes_pos": v(768, 273), "count": 2, "tall": True,
                                  "visual_hazard": True, "trigger_rect": r(768, 264, 144, 24),
                                  "zone_require": "landed", "trigger_delay": 0.25, "up_time": -1.0}),
            ("exit", "Exit", {"position": v(1176, 288)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Hop each layer as it slides in; on layer 3 jump twice, then run from the ledge landing.",
            "mechanic": "moving_block",
            "tags": ["platform", "push", "sequence", "spikes", "hidden", "timing", "vertical", "keep_moving"],
            "par": 13.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["to 600", "dir 0", "grounded 120", "dir r", "to 646", "dir 0", "wait 49", "jump 30", "grounded",
                         "wait 48", "jump 30", "grounded", "wait 41", "jump 30", "grounded", "wait 4", "jump 30",
                         "grounded", "wait 11", "jump 30", "grounded", "wait 45", "jump 30", "grounded", "to 676",
                         "jump 30", "grounded", "to 1176"],
        },
    },
    # 006·4 Vanishing Bridge — R1 the first input makes the 5 stones vanish; R2 stone 1 returns at the edge;
    # R3 the rest rebuild 0.8 s apart and vanish 1.2 s after they appear; R4 wait on stone 4 (Stone5 +1.6 s,
    # Stone4 lives 1.8 s); A1 ceiling spikes come down over stone 4 during the wait; A2 the door hops on and
    # the ledge lip drops 0.4 s after the landing.
    {
        "name": "Vanishing Bridge",
        "map": [
            ("R1", "The first input makes a bridge of 5 small blocks vanish",
             ["Start", "Stone1", "Stone2", "Stone3", "Stone4", "Stone5", "Pit"], "RETAINED"),
            ("R2", "Block 1 returns when Nib nears the edge", ["Stone1"], "RETAINED"),
            ("R3", "The rest rebuild one at a time (0.8 s) and vanish behind Nib (1.2 s)",
             ["Stone2", "Stone3", "Stone4", "Stone5"], "RETAINED"),
            ("R4", "Hop, never walk; wait on block 4 for block 5 (Stone5 +1.6 s, Stone4 lives 1.8 s)",
             ["Stone4", "Stone5"], "RETAINED"),
            ("A1", "Ours: ceiling spikes come down over stone 4 during the wait; rise back 0.1 s after Stone5 appears",
             ["Hush"], "ADDED"),
            ("A2", "Ours: the door hops 1056 → 1200 on the ledge landing; the ledge lip drops 0.4 s after a step",
             ["Door", "Lip"], "ADDED"),
        ],
        "wrong": [
            ("walk the bridge", ["dir r", "wait 400"], []),
            ("wait on stone 3", ["to 250", "jump 17", "dir 0", "grounded", "wait 12", "dir r", "to 376", "jump 17", "dir 0",
                                 "grounded", "wait 12", "dir r", "to 508", "jump 17", "dir 0", "grounded", "wait 12",
                                 "dir 0", "wait 120"], []),
            ("jump during the wait on stone 4", ["to 250", "jump 17", "dir 0", "grounded", "wait 12", "dir r", "to 376",
                                                 "jump 17", "dir 0", "grounded", "wait 12", "dir r", "to 508", "jump 17",
                                                 "dir 0", "grounded", "wait 12", "dir r", "to 640", "jump 17", "dir 0",
                                                 "grounded", "dir r", "to 760", "dir 0", "wait 20", "jump 30",
                                                 "grounded", "wait 100"], ["Hush"]),
            ("wait too long on stone 4", ["to 250", "jump 17", "dir 0", "grounded", "wait 12", "dir r", "to 376", "jump 17",
                                          "dir 0", "grounded", "wait 12", "dir r", "to 508", "jump 17", "dir 0", "grounded",
                                          "wait 12", "dir r", "to 640", "jump 17", "dir 0", "grounded", "dir r", "to 760",
                                          "dir 0", "wait 200"], ["Hush"]),
            ("short hop onto the lip and stop", ["to 250", "jump 17", "dir 0", "grounded", "wait 12", "dir r", "to 376",
                                                 "jump 17", "dir 0", "grounded", "wait 12", "dir r", "to 508", "jump 17",
                                                 "dir 0", "grounded", "wait 12", "dir r", "to 640", "jump 17", "dir 0",
                                                 "grounded", "dir r", "to 760", "dir 0", "wait 53", "dir r", "jump 22",
                                                 "dir 0", "grounded", "dir r", "to 905", "jump 12", "wait 6", "dir 0",
                                                 "grounded", "wait 60"], ["Lip"]),
            # Phase 4.2.1 regression (owner 2026-12-16): this route once left Nib alive on the pit corner (970, 576)
            ("step back onto the Lip from the ledge: the hole kills", ["to 250", "jump 17", "dir 0", "grounded", "wait 12",
                "dir r", "to 376", "jump 17", "dir 0", "grounded", "wait 12", "dir r", "to 508", "jump 17", "dir 0",
                "grounded", "wait 12", "dir r", "to 640", "jump 17", "dir 0", "grounded", "dir r", "to 760", "dir 0",
                "wait 53", "dir r", "jump 22", "dir 0", "grounded", "dir r", "to 900", "hop", "to 980", "dir 0",
                "wait 300"], ["Lip"]),
        ],
        "why": "The reference's wait on block 4 is a safe pause; ours is a frozen pause under spikes with a short exit "
               "window, and the ledge is not a finish line.",
        "decisions": [
            "Pre-implementation review: Stone4 lived 1.2 s but Stone5 came at +1.6 s (impossible) → Stone4 lives 1.8 s",
            "Implementation: stones are moving_block hide / hold / wait steps (not disappearing_platform); Hush is a "
            "ceiling sliding_hazard that slides 36 pt down; measured exit window ≈ 11 f (paper 6 f)",
            "Accepted: a full jump from stone 5 clears the lip (the door still hops; a short hop is still caught)",
            "Owner 2026-12-16 (Phase 4.2.1 fix): stepping back onto the dropped Lip left Nib alive on the pit floor's "
            "corner (24 pt collider on 1.6 pt of floor past the last tooth's hazard) → the pit floor and its spikes run "
            "on under the Lip column (x 960–1008, hidden inside the Lip until it drops): the hole kills",
        ],
        "spawn": v(120, 432), "kill_y": KILL_Y, "props": ref_props(432.0),
        "solids": walls() + [ground(48, 240, 432), ground(288, 720, 576), ground(1008, 240, 432),
                             r(672, 0, 144, 336)],
        "nodes": [
            start(),
            spikes_up("Pit", 288, 576, 30),
            stone(1), stone(2), stone(3), stone(4), stone(5),
            ("trap", "Hush", {"script": "sliding_hazard", "spikes_pos": v(672, 336), "count": 6, "ceiling": True,
                              "start_hidden": True, "offset": v(0, 36), "rise_time": 0.06, "move_time": 0.12,
                              "visual_hazard": True, "trigger_rect": r(708, 408, 72, 24), "zone_require": "landed",
                              "return_with": Path("../Stone5"), "return_with_step": 1,
                              "return_with_delay": STONE_APPEAR[4] + 0.1}),
            ("trap", "Lip", {"script": "collapsing_floor", "segment_rect": r(960, 432, 48, 288),
                             "trigger_rect": r(960, 420, 48, 12), "zone_require": "grounded",
                             "trigger_delay": 0.25, "shake_time": 0.15}),
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(1056, 432), v(1200, 432)],
                              "triggers": [r(960, 384, 96, 48)], "zone_require": "grounded"}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Hop the stones on their rhythm, freeze on stone 4 under the spikes, and leave the moment stone 5 appears.",
            "mechanic": "moving_block",
            "tags": ["platform", "sequence", "start", "ceiling", "spikes", "relocate", "timing", "patience"],
            "par": 8.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["to 250", "jump 17", "dir 0", "grounded", "wait 12", "dir r", "to 376", "jump 17", "dir 0",
                         "grounded", "wait 12", "dir r", "to 508", "jump 17", "dir 0", "grounded", "wait 12", "dir r",
                         "to 640", "jump 17", "dir 0", "grounded", "dir r", "to 760", "dir 0", "wait 53", "dir r",
                         "jump 22", "dir 0", "grounded", "dir r", "to 900", "hop", "to 1200"],
        },
    },
    # 006·5 Riser — R1 landing on step 2 starts a bottom-up collapse; R2 step 3 rises 240 pt in 1.0 s when
    # stood on; R3 step 5 crumbles on touch; R4 the edge jump to the shelf; A1 the shelf's landing module
    # pops spikes at +0.2 s; A2 the shelf collapses behind Nib, 0.4 s after the landing, at the run speed
    # (implementation fix: the board's 200 pt/s broke DIFFICULTY_SYSTEM rule 5, a chase is never slower
    # than the run; with the 0.4 s head start a Nib who never stops still wins by ≈ 0.49 s).
    {
        "name": "Riser",
        "map": [
            ("R1", "Climbing the stairs starts a bottom-up collapse that cannot be outrun",
             ["Stairs1", "Stairs2", "Stairs4", "Pit"], "RETAINED"),
            ("R2", "A middle step rises to ledge height when stood on (240 pt in 1.0 s), the others drop",
             ["Riser"], "RETAINED"),
            ("R3", "The top step crumbles on touch", ["Top"], "RETAINED"),
            ("R4", "From the riser, walk to its edge and jump to the ledge", ["Riser", "@terrain"], "RETAINED"),
            ("A1", "Ours: the shelf's landing module pops spikes 0.2 s after the landing", ["Lip"], "ADDED"),
            ("A2", "Ours: the shelf collapses behind Nib 0.4 s after the landing, at the run speed; never stop",
             ["Chase", "Exit"], "ADDED"),
        ],
        "wrong": [
            ("stand on the stairs", ["dir r", "hop", "hop", "dir 0", "wait 300"], ["Stairs1", "Stairs2"]),
            ("climb past the riser onto step 5", ["dir r", "hop", "hop", "hop", "hop", "dir 0", "wait 120"], ["Top"]),
            ("stop on the shelf landing", ["dir r", "hop", "hop", "hop", "dir 0", "wait 60", "dir r", "to 390", "hop",
                                           "dir 0", "wait 60"], ["Lip"]),
            ("stop on the shelf", ["dir r", "hop", "hop", "hop", "dir 0", "wait 60", "dir r", "to 390", "hop", "to 800",
                                   "dir 0", "wait 120"], ["Chase"]),
        ],
        "why": "The reference ends at the riser's jump; ours turns the shelf into a second escape, so the player cannot "
               "rest after the riser's aha.",
        "decisions": [
            "Implementation: R1 is chained collapsing_floors (Stairs1 → Stairs2 +0.5 s → Stairs4 +1.0 s) instead of one "
            "collapse_wave, so the wave skips the riser",
            "Implementation: Lip spikes x 480–576 were still under a running Nib at +0.2 s → Lip on the landing module "
            "x 480–528",
            "Implementation: the 200 pt/s chase broke DIFFICULTY_SYSTEM §5 → 244 pt/s; a Nib who never stops wins by "
            "≈ 0.49 s",
        ],
        "spawn": v(72, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [ground(48, 48, 576), ground(576, 672, 576)],
        "nodes": [
            spikes_up("Pit", 576, 576, 28),
            fall_floor("Stairs1", r(96, 528, 96, 192), trigger_rect=r(192, 456, 96, 24), zone_require="landed",
                       shake_time=0.1),
            fall_floor("Stairs2", r(192, 480, 96, 240), trigger_rect=r(0, 0, 0, 0), fire_with=Path("../Stairs1"), chain_delay=0.5,
                       shake_time=0.1),
            block("Riser", r(288, 432, 96, 288), [{"to": v(0, -240), "time": 1.0, "size": v(96, 48)}],
                  trigger_rect=r(288, 408, 96, 24), zone_require="grounded", stone=False),
            fall_floor("Stairs4", r(384, 384, 96, 336), trigger_rect=r(0, 0, 0, 0), fire_with=Path("../Stairs1"), chain_delay=1.0,
                       shake_time=0.1),
            fall_floor("Top", r(480, 336, 96, 384), shake_time=0.1),
            # A1 (implementation fix): the landing module x 480–528 (the board's 480–576 is still under a
            # running Nib 0.2 s after the edge jump)
            ("trap", "Lip", {"script": "hidden_spikes", "spikes_pos": v(480, 177), "count": 2, "tall": True,
                             "visual_hazard": True, "trigger_rect": r(480, 168, 96, 24), "zone_require": "landed",
                             "trigger_delay": 0.2, "up_time": -1.0}),
            ("trap", "Chase", {"script": "collapse_wave", "strip_rect": r(480, 192, 768, 48), "tile_width": 48.0,
                               "interval": 0.196, "first_delay": 0.4, "trigger_rect": r(480, 168, 768, 24),
                               "zone_require": "landed"}),
            ("exit", "Exit", {"position": v(1176, 192)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Stand on the step that rises, skip the top step, and never stop once you reach the shelf.",
            "mechanic": "moving_block",
            "tags": ["platform", "carry", "drop", "chase", "spikes", "hidden", "reading", "keep_moving", "finale"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": False,  # a held run stops at the first step (no jump)
            "solution": ["dir r", "hop", "hop", "hop", "dir 0", "wait 60", "dir r", "to 390", "hop", "to 1176"],
        },
    },
]
