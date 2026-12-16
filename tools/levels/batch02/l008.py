# Level 008 · Teleport Tiles (D4–D6). Phase 4.2 Batch 02, Design Gate approved 2026-12-15.
# Mapping: docs/BATCH_02_STAGE_MAPPING.md "Level 008" (RETAINED 23 / ADDED 10); Pencil board 60.8.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn.
# U3: touching a tile dissolves Nib, who reforms at its exit 0.65 s later with no speed (a mid-air exit
# drops him straight down). Every tile looks the same; exits are never drawn.

LEVEL = {
    "name": "Teleport Tiles",
    "reference": "reference L8",
    "goal": "Every tile sends you somewhere: learn where, and what waits when you reform.",
    "tags": ["teleport", "relocate", "sequence", "fake"],
}

KILL_Y = 780.0
DEATH = 900.0            # an exit below the kill line: the tile drops Nib out of the room


def tile(name, rect, exit_feet, steps=None, **kw):
    props = {"script": "teleporter", "tile_rect": rect, "exit_feet": exit_feet}
    if steps:
        props["steps"] = steps
    props.update(kw)
    return ("trap", name, props)


def pop_spikes(name, x, base, n, **kw):
    """A hidden 15 pt row flush under the surface `base`; it stays up once fired."""
    props = {"script": "hidden_spikes", "spikes_pos": v(x, base - 15.0), "count": n, "tall": True,
             "visual_hazard": True, "up_time": -1.0}
    props.update(kw)
    return ("trap", name, props)


def block(name, rect, steps, **kw):
    props = {"script": "moving_block", "block_rect": rect}
    if steps:
        props["steps"] = steps
    props.update(kw)
    return ("trap", name, props)


def crumble(name, rect, wait, **kw):
    """A collapsing floor that looks like terrain; `wait` is its silent delay (VTC)."""
    props = {"script": "collapsing_floor", "segment_rect": rect, "shake_time": wait}
    props.update(kw)
    return ("trap", name, props)


NO_ZONE = r(0, 0, 0, 0)

# ---- 008·2 drift (U7 ≈ 67 pt/s): raft 1 stops at x 588, so its last exit (x 756) is still on P3 ----
DRIFT_SPEED = 67.0
DRIFT_DX = 348.0
DRIFT_TIME = round(DRIFT_DX / DRIFT_SPEED, 3)      # 5.194 s; under the slot (x 528) at ≈ 4.3 s

# ---- 008·4 push-back: the tile steps 96 per touch; Nib reforms 192 behind it (≈ 2 modules behind
# the contact, U3); a floor chunk drops 1.4 s after each touch, from the start side (A1) -----------
PUSH_STEP = 96.0
CHUNK_DELAY = 1.4

STAGES = [
    # 008·1 First Jumps — R1 two 288 pt spike pits; R2 tile 1 drops Nib onto the pillar's near edge;
    # A1 that edge drops 0.25 s after the landing; R3 tile 2 drops Nib over pit 2 and a 48 pt shaft
    # holding tile 3 opens in its spikes during the fall; R4 steer into it, tile 3 drops Nib past the
    # door; A2 spikes rise under that landing 0.25 s later: turn back into the door at once.
    {
        "spawn": v(100, 384), "kill_y": KILL_Y, "props": ref_props(384.0),
        "solids": walls() + [ground(48, 240, 384), r(288, 528, 288, 192), ground(624, 96, 384),
                             r(720, 528, 96, 192), r(816, 576, 48, 144), r(864, 528, 144, 192),
                             ground(1008, 240, 384)],
        "nodes": [
            spikes_up("Pit1", 288, 528, 12),
            spikes_up("Pit2a", 720, 528, 4),
            spikes_up("Pit2b", 864, 528, 6),
            crumble("PillarLip", r(576, 384, 48, 336), 0.25, trigger_rect=r(576, 372, 48, 12),
                    zone_require="landed"),
            tile("T1", r(192, 378, 48, 6), v(600, 240)),
            tile("T2", r(648, 378, 48, 6), v(864, 240)),
            # R3: the lid (terrain look) and its two spikes slide under P2b when tile 2 is used
            block("Lid", r(816, 528, 48, 48), [{"to": v(48, 0), "time": 0.15}], stone=False,
                  behind_terrain=True, crush=False, fire_with=Path("../T2")),
            ("trap", "LidSp", {"script": "sliding_hazard", "spikes_pos": v(816, 513), "count": 2,
                               "tall": True, "visual_hazard": True, "offset": v(48, 0),
                               "move_time": 0.15, "fire_with": Path("../T2")}),
            tile("T3", r(816, 570, 48, 6), v(1176, 288)),
            pop_spikes("Landing", 1152, 384, 2, trigger_rect=r(1152, 360, 48, 24), zone_require="landed",
                       trigger_delay=0.25),
            ("exit", "Exit", {"position": v(1104, 384)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Walk into each tile, keep moving after every reform, and steer into the shaft that opens.",
            "mechanic": "teleporter",
            "tags": ["teleport", "relocate", "drop", "spikes", "hidden", "keep_moving", "first_contact"],
            "par": 6.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["dir r", "to 700", "aim 840", "dir l", "to 1104"],
        },
        "name": "First Jumps",
        "map": [
            ("R1", "Two pits too wide to jump (288 pt each, spiked)", ["@terrain", "Pit1", "Pit2a", "Pit2b"], "RETAINED"),
            ("R2", "Tile 1 drops Nib past pit 1, onto the pillar's near edge", ["T1"], "RETAINED"),
            ("A1", "The pillar's lip (terrain look) drops 0.25 s after the landing: walk on to tile 2 at once",
             ["PillarLip"], "ADDED"),
            ("R3", "Tile 2 drops Nib over pit 2; a shaft holding tile 3 opens during the fall (lid + its spikes slide)",
             ["T2", "Lid", "LidSp"], "RETAINED"),
            ("R4", "Steer into the shaft; tile 3 drops Nib past the door, on its far side", ["T3", "@exit"], "RETAINED"),
            ("A2", "Flush spikes rise under tile 3's landing 0.25 s after it: turn back into the door at once",
             ["Landing"], "ADDED"),
        ],
        "wrong": [
            ("jump over tile 1 and pit 1", ["dir r", "to 170", "jump 30", "grounded", "jump 30", "dir 0", "wait 120"], []),
            ("stop on the pillar lip", ["dir r", "to 590", "dir 0", "wait 150"], ["T1", "PillarLip"]),
            ("no steer: fall past the shaft", ["dir r", "to 700", "dir 0", "wait 150"], ["T2", "Lid", "LidSp"]),
            ("stop after tile 3", ["dir r", "to 700", "dir l", "to 845", "dir 0", "wait 200"], ["T3", "Landing"]),
        ],
        "why": "Each reform is followed by a beat that kills a pause.",
        "decisions": [
            "Implementation: the lid alone left its two spikes over the shaft → the spikes ride with the lid (LidSp)",
            "Implementation: the route waited a fixed 118 f and drifted after a restart → it waits for the tile-2 transfer (to 700)",
        ],
    },
    # 008·2 Drifter — R1 no floor; R2 a low ceiling (12 pt over Nib) and a slot nobody can jump;
    # R3 tile 1 rides a drifting raft and its exit drifts with it (+168, −96); R4 tile 2 under the
    # slot falls away with Nib; A1 the 48 pt beside the slot drops 0.4 s after Nib stands on it;
    # R5 drop through the slot as tile 1 passes under (≈ 4.3 s); R6 tile 3 dodges to the door
    # column when Nib reaches P3; A2 it steps back 48 as Nib falls toward it.
    {
        "spawn": v(100, 240), "kill_y": KILL_Y, "props": ref_props(240.0),
        "solids": walls() + [r(48, 576, 864, 144), r(48, 144, 528, 48), r(48, 240, 192, 48),
                             r(336, 240, 144, 48), r(576, 0, 96, 288), r(672, 144, 96, 48),
                             r(672, 240, 96, 48), r(912, 0, 48, 576), ground(960, 288, 384)],
        "nodes": [
            spikes_up("Floor", 48, 576, 36),
            crumble("P2Edge", r(480, 240, 48, 48), 0.4, trigger_rect=r(480, 228, 48, 12),
                    zone_require="grounded"),
            block("Raft1", r(240, 336, 48, 24), [{"to": v(DRIFT_DX, 0), "time": DRIFT_TIME}], crush=False,
                  fire_with=Path("../T1")),
            tile("T1", r(240, 330, 48, 6), v(408, 240), [{"to": v(DRIFT_DX, 0), "time": DRIFT_TIME}],
                 exit_follows=True),
            # R4: the bait ledge falls with tile 2, whose exit is out of the room
            ("trap", "Ledge", {"script": "falling_block", "block_rect": r(528, 432, 48, 24), "land_y": 600.0,
                               "trigger_rect": NO_ZONE, "shake_time": 0.0, "solid_after": False,
                               "fire_with": Path("../T2")}),
            tile("T2", r(528, 426, 48, 6), v(552, DEATH), [{"to": v(0, 168), "time": 0.45}]),
            # R6 + A2: raft 3 dodges to the door column when Nib is on P3, then steps back 48 as he falls
            block("Raft3", r(768, 480, 48, 24), [{"to": v(96, 0), "time": 0.3},
                                                  {"hold": 0, "to": v(48, 0), "time": 0.15}],
                  trigger_rect=r(672, 192, 96, 48), hold_triggers=[r(768, 330, 192, 40)],
                  hold_require="airborne", crush=False),
            tile("T3", r(768, 474, 48, 6), v(1104, 144), [
                {"to": v(96, 0), "time": 0.3},
                {"on": "signal", "source": Path("../Raft3"), "signal": "step_started", "to": v(48, 0),
                 "time": 0.15}], fire_with=Path("../Raft3")),
            ("exit", "Exit", {"position": v(1200, 384)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Ride the drifting tile's exit, wait away from the slot, drop on time, and meet the dodging tile twice.",
            "mechanic": "teleporter",
            "tags": ["teleport", "relocate", "low_ceiling", "patience", "timing", "bait", "drop", "keep_moving"],
            "par": 11.0, "deaths": (3, 6), "naive_dies": True,
            "solution": ["dir r", "to 252", "dir 0", "wait 248", "dir r", "to 548", "dir 0", "wait 70",
                         "dir r", "to 790", "aim 840", "wait 70", "dir r", "to 1200"],
        },
        "name": "Drifter",
        "map": [
            ("R1", "No floor: a fall kills (spike floor x 48–912)", ["Floor"], "RETAINED"),
            ("R2", "A low ceiling blocks jumps; the slot (x 528–576) cannot be jumped through", ["@terrain"], "RETAINED"),
            ("R3", "Tile 1 drifts on a raft (67 pt/s), and its exit drifts with it", ["Raft1", "T1"], "RETAINED"),
            ("R4", "Tile 2 under the slot falls away with its ledge (exit off the room)", ["T2", "Ledge"], "RETAINED"),
            ("A1", "The 48 pt beside the slot (terrain look) drops 0.4 s after Nib stands on it", ["P2Edge"], "ADDED"),
            ("R5", "Wait, then drop through the slot as tile 1 passes under (≈ 4.3 s)", ["T1", "Raft1"], "RETAINED"),
            ("R6", "Tile 3 dodges to the door column when approached (+96); meet it there", ["Raft3", "T3"],
             "RETAINED"),
            ("A2", "Raft 3 steps back 48 while Nib falls toward it: re-steer", ["Raft3", "T3"], "ADDED"),
        ],
        "wrong": [
            ("wait on the slot edge", ["dir r", "to 252", "dir 0", "wait 40", "dir r", "to 500", "dir 0", "wait 200"],
             ["T1", "P2Edge"]),
            ("early drop onto the bait tile", ["dir r", "to 252", "dir 0", "wait 40", "dir r", "to 548", "dir 0",
                                               "wait 200"], ["T2", "Ledge"]),
            ("no steer after P3", ["dir r", "to 252", "dir 0", "wait 248", "dir r", "to 548", "dir 0", "wait 70",
                                   "dir r", "to 790", "dir 0", "wait 150"], ["Raft3"]),
            ("no re-steer as raft 3 steps back", ["dir r", "to 252", "dir 0", "wait 248", "dir r", "to 548", "dir 0",
                                                  "wait 70", "dir r", "to 790", "wait 60", "dir 0", "wait 100"],
             ["Raft3"]),
        ],
        "why": "The natural waiting spot is a trap, and the final dodge has a second step.",
        "decisions": [
            "Review: exit offset +144 could reform Nib inside the column → +168 (every exit lands on P2 or P3)",
            "Implementation: tile 2's exit sat in the slot → exit off the room, falls with the ledge (bait drop is a death)",
            "Implementation: the drifting exit could reform Nib inside the column → free_feet_near() (engine); Raft1 stops at x 588",
            "Implementation: a +48 dodge left raft 3 short of the column → dodge +96; A2 steps back 48 while Nib falls (hold zone AIRBORNE)",
        ],
    },
    # 008·3 Compartments — R1 the tile beside the spawn is bait (exit over the sealed spiked column);
    # R2 walking right opens the corridor's hatch: climb the end block, then the upper floor; A1 the
    # hatch closes 1.5 s after it opens (crush), walking back past the zone opens it again; R3 walking
    # left on the upper floor opens a pit over the bait tile: jump it; R4 tile B retreats to the wall,
    # its exit is the notch; A2 the top floor opens a second trapdoor over hidden spikes; R5 tile C
    # dodges to the column wall: drop and meet it.
    {
        "spawn": v(660, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [r(144, 96, 48, 480), r(48, 576, 96, 144), r(192, 576, 912, 144),
                             r(192, 480, 336, 48), r(624, 480, 336, 48), r(1008, 528, 96, 48),
                             r(192, 312, 432, 48), r(720, 312, 288, 48), r(192, 264, 96, 48),
                             r(1104, 0, 48, 576), ground(1152, 96, 384)],
        "nodes": [
            ("trap", "Start", {"script": "first_input"}),
            spikes_up("Column", 48, 576, 4),
            tile("A", r(552, 570, 48, 6), v(96, 96)),
            block("Hatch", r(960, 480, 48, 48), [{"hold": 0, "to": v(-48, 0), "time": 0.2},
                                                  {"wait": 1.5, "to": v(0, 0), "time": 0.2}],
                  hold_triggers=[r(768, 528, 96, 48)], loop=True, stone=False, behind_terrain=True,
                  fire_with=Path("../Start")),
            block("Trap", r(528, 480, 96, 48), [{"to": v(0, 96), "time": 0.15, "hide": True}],
                  trigger_rect=r(672, 432, 96, 48), zone_dir=-1, stone=False, crush=False),
            tile("B", r(336, 474, 48, 6), v(240, 264), [{"on": "approach", "to": v(-144, 0), "time": 0.4}],
                 approach_rect=r(432, 432, 96, 48), uses_to_fire=0),
            block("Trap2", r(624, 312, 96, 48), [{"to": v(0, 96), "time": 0.15, "hide": True}],
                  trigger_rect=r(576, 264, 48, 48), zone_dir=1, stone=False, crush=False),
            pop_spikes("Trap2Sp", 624, 480, 6, fire_with=Path("../Trap2")),   # a running fall lands up to x ≈ 736
            block("RaftC", r(1008, 396, 48, 24), [{"to": v(48, 0), "time": 0.25}], crush=False,
                  fire_with=Path("../C")),
            tile("C", r(1008, 390, 48, 6), v(1176, 144), [{"on": "approach", "to": v(48, 0), "time": 0.25}],
                 approach_rect=r(912, 264, 96, 48), uses_to_fire=0),
            ("exit", "Exit", {"position": v(1212, 384)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Ignore the tile beside you, climb through the hatch at once, then read every floor that opens.",
            "mechanic": "teleporter",
            "tags": ["teleport", "bait", "vertical", "timing", "drop", "hidden", "spikes", "backtrack", "crush"],
            "par": 13.5, "deaths": (2, 4), "naive_dies": False,  # a held run stops against the end block (no jump)
            "solution": ["dir r", "to 978", "jump 6", "aim 1024", "dir l", "jump 30", "grounded", "to 628",
                         "jump 30", "grounded", "dir l", "wait 120", "dir r", "to 618", "jump 30", "grounded",
                         "to 1024", "dir 0", "aim 1080", "wait 60", "dir r", "to 1212"],
        },
        "name": "Compartments",
        "map": [
            ("R1", "The tile next to spawn is bait: it drops Nib into the sealed spiked column", ["A", "Column"],
             "RETAINED"),
            ("R2", "Walking on opens the corridor ceiling (hatch); climb to the upper corridor", ["Hatch", "Start"],
             "RETAINED"),
            ("A1", "The hatch closes 1.5 s after it opens (crushes); walking back past the zone opens it again",
             ["Hatch"], "ADDED"),
            ("R3", "A pit opens above the bait tile when Nib walks left; jump it (96 pt gap)", ["Trap"], "RETAINED"),
            ("R4", "One tile retreats to the wall (−144); its exit is the notch", ["B"], "RETAINED"),
            ("A2", "Trapdoor 2 on the top floor opens over hidden spikes on the upper floor", ["Trap2", "Trap2Sp"],
             "ADDED"),
            ("R5", "One tile dodges to the door column (+48) on its raft; drop and meet it", ["RaftC", "C", "@exit"],
             "RETAINED"),
        ],
        "wrong": [
            ("walk into the bait tile", ["dir l", "to 560", "dir 0", "wait 120"], ["A"]),
            ("late climb under the closing hatch", ["dir r", "to 978", "dir 0", "wait 49", "jump 6", "wait 60"],
             ["Hatch"]),
            ("walk into the opened pit", ["dir r", "to 978", "jump 6", "aim 1024", "dir l", "jump 30", "grounded",
                                          "to 500", "dir 0", "wait 120"], ["Trap", "A"]),
            ("run over trapdoor 2", ["dir r", "to 978", "jump 6", "aim 1024", "dir l", "jump 30", "grounded", "to 628",
                                     "jump 30", "grounded", "dir l", "wait 120", "dir r", "to 700", "wait 120"],
             ["B", "Trap2", "Trap2Sp"]),
        ],
        "why": "The climb is timed, and the top floor repeats the trapdoor with a deadly landing.",
        "decisions": [
            "Review: a closed hatch let Nib climb without R2 → the hatch sits flush over the end block, the only way up",
            "Review: the hatch loops: walking back past the zone opens it again (no softlock after A1)",
            "Implementation: raft C's top at 396 so the climb's jump clears it by 12 pt → kept",
            "Implementation: a running Nib fell past the 4 trapdoor-2 spikes and lived → Trap2Sp 6 spikes (x 624–768)",
            "Implementation: a held run stops against the end block (no jump) → naive_dies false",
            "Device QA: the route took off 6 pt from trapdoor 2's early edge → route take-offs centred (to 628 / to 618)",
        ],
    },
    # 008·4 Push-back — R1 a wall tile fills the 96 pt corridor; R2 each touch sends Nib back, steps the
    # tile on and drops one floor chunk; A1 the chunks fall from the start side (no backing off); R3
    # the sixth touch: the tile hides, the far floor collapses, one chunk comes to rest low and a new
    # tile appears beside it; R4 steer onto the chunk and walk into the new tile; A2 the chunk sinks
    # into the spikes 0.5 s after the landing.
    {
        "spawn": v(300, 432), "kill_y": KILL_Y, "props": ref_props(432.0),
        "solids": walls() + [r(48, 288, 1056, 48), r(528, 432, 144, 48), r(48, 576, 1056, 144),
                             r(1104, 0, 48, 432), ground(1104, 144, 432)],
        "nodes": [
            spikes_up("Pit", 48, 576, 44),
            tile("V", r(480, 336, 6, 96), v(288, 432),
                 [{"on": "use", "to": v(PUSH_STEP * k, 0), "time": 0.2} for k in range(1, 6)] +
                 [{"on": "use", "hide": True, "time": 0.01}], exit_follows=True),
        ] + [crumble("K%d" % k, r(48 + 96 * (k - 1), 432, 96, 48), 0.0, trigger_rect=NO_ZONE,
                     fire_with=Path("../V"), fire_signal=Sn("used"), fire_count=k, chain_delay=CHUNK_DELAY)
             for k in range(1, 6)] + [
            crumble("FarA", r(768, 432, 144, 48), 0.0, trigger_rect=NO_ZONE, fire_with=Path("../V"),
                    fire_signal=Sn("used"), fire_count=6),
            crumble("FarB", r(912, 432, 192, 48), 0.0, trigger_rect=NO_ZONE, fire_with=Path("../V"),
                    fire_signal=Sn("used"), fire_count=6),
            # R3 + A2: the rest chunk under Nib's last reform drops 96 with him, waits, then sinks at
            # 48 pt/s; a held run walks off its far end, the new tile is at its near end
            block("Rest", r(672, 432, 96, 48), [{"to": v(0, 96), "time": 0.35},
                                                 {"wait": 1.1, "to": v(0, 192), "time": 4.0}],
                  stone=False, crush=False, fire_with=Path("../V"), fire_signal=Sn("used"), fire_count=6),
            tile("N", r(672, 480, 6, 48), v(1176, 432), [{"show": True, "time": 0.01}], start_hidden=True,
                 fire_with=Path("../V"), fire_signal=Sn("used"), fire_count=6),
            ("exit", "Exit", {"position": v(1212, 432)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Touch the tile six times without backing off, fall with the floor onto the low chunk, and walk in at once.",
            "mechanic": "teleporter",
            "tags": ["teleport", "relocate", "repeat", "low_ceiling", "drop", "keep_moving", "sequence"],
            "par": 11.5, "deaths": (2, 4), "naive_dies": True,
            "solution": ["dir r", "to 950", "wait 10", "dir l", "wait 90", "dir r", "to 1212"],
        },
        "name": "Push-back",
        "map": [
            ("R1", "A body-height wall tile that cannot be jumped (6 × 96, full corridor height)", ["V"], "RETAINED"),
            ("R2", "Each touch sends Nib back, steps the tile on (+96) and drops one floor chunk",
             ["V", "K1", "K2", "K3", "K4", "K5"], "RETAINED"),
            ("A1", "The chunks fall from the start side (K1 → K5): no backing off", ["K1", "K2", "K3", "K4", "K5"],
             "ADDED"),
            ("R3", "Sixth touch: the tile hides, the far floor collapses, a chunk rests low, a tile appears beside it",
             ["V", "FarA", "FarB", "Rest", "N"], "RETAINED"),
            ("R4", "Steer back onto the chunk and walk into the new tile (exit on the door floor)",
             ["N", "Rest", "Pit", "@exit"], "RETAINED"),
            ("A2", "The rest chunk sinks into the spikes 1.1 s after its drop (48 pt/s)", ["Rest"], "ADDED"),
        ],
        "wrong": [
            ("back off after touch 3", ["dir r", "to 680", "dir l", "to 240", "dir 0", "wait 120"], ["V", "K3"]),
            ("held run after touch 6", ["dir r", "wait 600", "dir 0", "wait 1"], ["V", "FarA", "Rest"]),
            ("stand on the rest chunk", ["dir r", "to 950", "wait 10", "dir l", "wait 25", "dir 0", "wait 300"],
             ["Rest"]),
        ],
        "why": "No safe space behind, and the last chunk is not a resting place.",
        "decisions": [
            "Implementation: with the chunk past the last reform a held run cleared (R4 needed no steering) → Rest under the last reform (x 672–768), N at its near end",
            "Implementation: the chunk lands 0.35 s after use 6, Nib ≈ 0.9 s → Rest waits 1.1 s after its drop (≈ 0.55 s on it)",
        ],
    },
    # 008·5 Hunter — R1 an open spike pit; R2 two blocks just under the ceiling (no jumping); R3 a
    # floating bait tile (same look) moves over the tile Nib heads for, on a fixed script, and drops him
    # out of the room; R4 the sequence T1, T3, T2, T4 (falling onto T5) avoids it; A1 block 2 crumbles
    # 1.0 s after Nib arrives; A2 after the last transfer the hunter becomes a wall tile in front of the
    # door: jump over it.
    {
        "spawn": v(96, 288), "kill_y": KILL_Y, "props": ref_props(288.0),
        "solids": walls() + [ground(48, 96, 288), r(144, 0, 768, 192), r(336, 240, 96, 24),
                             r(144, 576, 960, 144), ground(1104, 144, 288)],
        "nodes": [
            spikes_up("Pit", 144, 576, 40),
            crumble("B2", r(720, 240, 96, 24), 1.0, trigger_rect=r(720, 228, 96, 12), zone_require="grounded"),
            tile("T1", r(168, 480, 48, 6), v(384, 240)),
            tile("T3", r(288, 480, 48, 6), v(384, 240)),
            tile("T2", r(432, 480, 48, 6), v(768, 240)),
            tile("T4", r(816, 480, 48, 6), v(1056, 96)),
            tile("T5", r(1032, 480, 48, 6), v(1128, 288)),
            # R3: scripted by Nib's progress (U4), never by his heading
            tile("Hunter", r(432, 432, 48, 6), v(456, DEATH), [
                {"on": "signal", "source": Path("../T3"), "to": v(-144, 0), "time": 0.3},
                {"on": "signal", "source": Path("../T2"), "to": v(600, 0), "time": 0.6},
                {"on": "signal", "source": Path("../T4"), "to": v(384, 0), "time": 0.3},
                {"on": "signal", "source": Path("../T5"), "hide": True, "time": 0.01},
            ], fire_with=Path("../T1"), fire_signal=Sn("used")),
            # A2: the hunter's last spot, a wall tile in front of the door
            tile("HunterDoor", r(1164, 246, 6, 42), v(1167, DEATH), [{"show": True, "time": 0.01}],
                 start_hidden=True, fire_with=Path("../T5"), fire_signal=Sn("used")),
            ("exit", "Exit", {"position": v(1212, 288)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Take the far tile first so the hunter moves, never wait on block 2, and jump its last spot.",
            "mechanic": "teleporter",
            "tags": ["teleport", "bait", "memory", "reading", "low_ceiling", "drop", "sequence", "finale"],
            "par": 12.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["dir r", "to 150", "dir 0", "wait 80", "dir l", "to 325", "dir 0", "wait 80",
                         "dir r", "to 440", "dir 0", "wait 80", "dir r", "to 830", "dir 0", "wait 160",
                         "dir l", "wait 5", "dir r", "jump 30", "grounded", "to 1212"],
        },
        "name": "Hunter",
        "map": [
            ("R1", "An open spike pit (x 144–1104)", ["Pit"], "RETAINED"),
            ("R2", "Two blocks just under the ceiling, so no jumping (B1 terrain, B2)", ["@terrain", "B2"], "RETAINED"),
            ("R3", "A floating bait tile (same look) moves over the tile Nib heads for, on a fixed script",
             ["Hunter"], "RETAINED"),
            ("R4", "A fixed order T1, T3, T2, T4 (falling onto T5) avoids it", ["T1", "T3", "T2", "T4", "T5"],
             "RETAINED"),
            ("A1", "Block 2 (terrain look) crumbles 1.0 s after Nib arrives", ["B2"], "ADDED"),
            ("A2", "After the last transfer the hunter becomes a 42 pt wall tile in front of the door: jump it",
             ["HunterDoor", "@exit"], "ADDED"),
        ],
        "wrong": [
            ("near tile first", ["dir r", "to 150", "dir 0", "wait 80", "dir r", "to 440", "dir 0", "wait 120"],
             ["T1", "Hunter"]),
            ("wait on block 2", ["dir r", "to 150", "dir 0", "wait 80", "dir l", "to 325", "dir 0", "wait 80", "dir r",
                                 "to 440", "dir 0", "wait 150"], ["T2", "B2"]),
            ("walk into the door tile", ["dir r", "to 150", "dir 0", "wait 80", "dir l", "to 325", "dir 0", "wait 80",
                                         "dir r", "to 440", "dir 0", "wait 80", "dir r", "to 830", "dir 0", "wait 160",
                                         "dir l", "wait 5", "dir r", "to 1160", "dir 0", "wait 120"], ["T5", "HunterDoor"]),
        ],
        "why": "No waiting on block 2, and the hunter makes one last move at the door.",
        "decisions": [
            "Review: T5's exit put Nib past the hunter's door spot (A2 void) → exit x 1128, hunter x 1164; it parks over spent T4 at transfer 4",
            "Implementation: the hunter's script follows Nib's transfers → on: signal steps (engine), not timers",
            "Implementation: the jump over a 48 pt door tile had a 3.9 f window → door tile 42 pt tall: ≈ 6 f",
            "Implementation: teleport tiles did not count as traps (estimate D2) → can_hurt() for room-leaving tiles: estimate D4",
        ],
    },
]
