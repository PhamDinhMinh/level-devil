# Level 007 · Springs (D4–D6). Phase 4.2 Batch 02, Design Gate approved 2026-12-15.
# Mapping: docs/BATCH_02_STAGE_MAPPING.md "Level 007" (RETAINED 20 / ADDED 10); Pencil board 60.7.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn.
# Every spring is a spring_trap pad (official 24 × 18 art); pad_pos is its bottom centre.

LEVEL = {
    "goal": "Every spring does something besides bouncing: read what each one spawns, moves or hides.",
    "tags": ["spring", "launch", "relocate", "sequence", "fake"],
}

KILL_Y = 780.0


def spring(name, x, y, steps=None, **kw):
    props = {"script": "spring_trap", "pad_pos": v(x, y)}
    if steps:
        props["steps"] = steps
    props.update(kw)
    return ("trap", name, props)


def pop_spikes(name, x, base, n, **kw):
    """A hidden 15 pt row flush under the surface `base`; it stays up once fired (up_time < 0)."""
    props = {"script": "hidden_spikes", "spikes_pos": v(x, base - 15.0), "count": n, "tall": True,
             "visual_hazard": True, "up_time": -1.0}
    props.update(kw)
    return ("trap", name, props)


def ceiling_spikes(name, x, ceiling, n, **kw):
    """A hidden 12 pt row inside a ceiling whose bottom is `ceiling`; it drops into view when fired."""
    props = {"script": "sliding_hazard", "spikes_pos": v(x, ceiling), "count": n, "ceiling": True,
             "start_hidden": True, "offset": v(0, 0), "rise_time": 0.06, "move_time": 0.01,
             "visual_hazard": True}
    props.update(kw)
    return ("trap", name, props)


def block(name, rect, steps, **kw):
    props = {"script": "moving_block", "block_rect": rect}
    if steps:
        props["steps"] = steps
    props.update(kw)
    return ("trap", name, props)


# ---- 007·3 runaway spring: R1 139 pt/s for R2 3.0 s with the pillar, then A1 alone at 180 pt/s ---
RUN_SPEED, RUN_TIME = 139.0, 3.0
RUN_DX = RUN_SPEED * RUN_TIME            # 417 pt: the pillar stops at x 705
SOLO_SPEED = 180.0
SOLO_END = 984.0                         # the spring stops just short of the far ledge (x 1008)

# ---- 007·4 carpet (U8c rhythm) ---------------------------------------------------------------------
CARPET_START, CARPET_STEP = 0.5, 0.3

# ---- 007·5 shifting row: shift times after the first contact (reference L7 S5) -----------------
SHIFT_AT = [0.86, 1.67, 2.57, 3.2]
SHIFT_TO = [48.0, 0.0, 48.0, 96.0]
SHIFT_TIME = 0.12


def row_steps():
    out, t = [], 0.0
    for at, dx in zip(SHIFT_AT, SHIFT_TO):
        out.append({"wait": round(at - t, 4), "to": v(dx, 0), "time": SHIFT_TIME})
        t = at + SHIFT_TIME
    return out


STAGES = [
    # 007·1 Spawners — R1 the shelf spring's bounce spawns shelf spikes; R2/R3 each floor spring spawns
    # spikes under its take-off; A1 the landing after F2 grows spikes 0.25 s after Nib lands; R4 S3's
    # bounce drops the hood spikes (jump over S3); A2 landing past S3 sends it sliding after Nib.
    {
        "spawn": v(100, 288), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [ground(48, 1200, 576), ground(48, 288, 288), r(288, 192, 48, 96),
                             r(1008, 0, 192, 420)],
        "nodes": [
            spikes_up("StripA", 576, 576, 5),
            spikes_up("StripB", 840, 576, 5),
            spring("Shelf", 228, 288),
            pop_spikes("ShelfSp", 240, 288, 2, fire_with=Path("../Shelf")),
            spring("F1", 540, 576),
            pop_spikes("Trail1", 480, 576, 2, fire_with=Path("../F1")),
            spring("F2", 804, 576),
            pop_spikes("Trail2", 744, 576, 2, fire_with=Path("../F2")),
            # A1 covers where the held-right F2 bounce really lands (x ≈ 1024), up to S3
            pop_spikes("Landing", 960, 576, 4, trigger_rect=r(960, 552, 96, 24), zone_require="landed",
                       trigger_delay=0.25),
            # A2: sliding after Nib, S3 scoops a Nib who stopped under the hood into its spikes
            spring("S3", 1068, 576, [{"on": "approach", "to": v(120, 0), "time": 0.6}],
                   approach_rect=r(1080, 528, 120, 48), approach_require="landed", scoop=True),
            ceiling_spikes("Hood", 1008, 420, 8, fire_with=Path("../S3"), fire_signal=Sn("bounced")),
            ("exit", "Exit", {"position": v(1212, 576)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Bounce every spring holding right, then jump over the last one: it is the only spring that kills.",
            "mechanic": "spring_trap",
            "tags": ["spring", "spikes", "hidden", "sequence", "keep_moving", "first_contact"],   # the hood clears a jump by 60 pt: not a low ceiling
            "par": 6.0, "deaths": (1, 3), "naive_dies": False,  # a held run stops against the shelf spring (no jump)
            "solution": ["dir r", "to 165", "jump 10", "wait 2", "dir 0", "launched", "dir r", "grounded", "launched", "grounded", "to 764", "jump 10", "wait 2", "dir 0", "launched", "dir r", "grounded", "hop", "to 1212"],
        },
    },
    # 007·2 Bait Pit — R1 three pits, springs in pits 1 and 3; R2 pit 2's spikes retract when Nib lands on
    # the middle floor; A1 a weak spring rises in pit 2 (40 pt bounce) and the spikes come back 1.0 s after
    # Nib enters; R3 flying over pit 3 extends its spikes; R4 a pit-3 bounce, then landing back on floor B,
    # raises a block with a spring on its far end; R5 land on that spring for the high bounce; A2 the
    # block sinks 1.2 s after it rises; a new pit-3 bounce re-arms it.
    {
        "spawn": v(120, 480), "kill_y": KILL_Y, "props": ref_props(480.0),
        "solids": walls() + [ground(48, 192, 480), r(240, 576, 144, 144), ground(384, 144, 480),
                             r(528, 576, 96, 144), ground(624, 144, 480), r(768, 576, 96, 144),
                             ground(864, 384, 288)],
        "nodes": [
            spikes_up("Pit1L", 240, 576, 2),
            spikes_up("Pit1R", 336, 576, 2),
            spikes_up("Pit3L", 768, 576, 1),
            spikes_up("Pit3R", 840, 576, 1),
            spring("Pit1", 312, 576),
            spring("Pit3", 816, 576),
            # R2: up at rest (an honest visible row), sinks flush when Nib lands on the middle floor
            ("trap", "P2", {"script": "sliding_hazard", "spikes_pos": v(528, 561), "count": 4, "tall": True,
                            "visual_hazard": True, "offset": v(0, 15), "sink": True, "move_time": 0.1,
                            "trigger_rect": r(384, 456, 144, 24), "zone_require": "landed"}),
            # A1: the bait rises with R2; the spikes come back 1.0 s after Nib enters pit 2
            spring("Bait", 576, 576, [{"show": True, "time": 0.01}], start_hidden=True, launch=-456.0,
                   fire_with=Path("../P2")),
            pop_spikes("P2Back", 528, 576, 4, trigger_rect=r(528, 504, 96, 72), trigger_delay=1.0),
            # R3: a jump or bounce over pit 3 (above a walking Nib's head) extends its spikes
            pop_spikes("P3Ext", 792, 576, 2, trigger_rect=r(768, 288, 96, 144), zone_require="airborne"),
            # R4 + A2: armed by the first pit-3 bounce; landing back on floor B raises it; re-armed by the
            # next pit-3 bounce once it has sunk
            block("Raised", r(720, 480, 48, 48), [{"to": v(0, -48), "time": 0.3},
                                                   {"to": v(0, 0), "wait": 1.2, "time": 0.3}],
                  trigger_rect=r(624, 456, 144, 24), zone_require="landed", armed_by=Path("../Pit3"),
                  rearm_with=Path("../Pit3"), rearm_signal=Sn("bounced"), crush=False, stone=False,
                  behind_terrain=True),
            spring("RaisedSp", 756, 480, [{"show": True, "time": 0.01}, {"wait": 1.5, "hide": True, "time": 0.01}],
                   start_hidden=True, ride=Path("../Raised"), fire_with=Path("../Raised"),
                   rearm_with=Path("../Pit3"), rearm_signal=Sn("bounced")),
            ("exit", "Exit", {"position": v(1200, 288)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Never trust the spring in pit 2; bounce in pit 3, come back, and catch the raised spring at once.",
            "mechanic": "spring_trap",
            "tags": ["spring", "bait", "spikes", "hidden", "sequence", "timing", "backtrack", "vertical"],
            "par": 9.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["dir r", "launched", "grounded", "to 525", "jump 30", "grounded", "to 765", "jump 8", "dir 0", "launched", "dir l", "grounded", "dir r", "to 680", "jump 30", "grounded", "jump 6", "wait 4", "dir 0", "launched", "dir r", "grounded", "to 1200"],
        },
    },
    # 007·3 Runaway Spring — R1 the first contact sends the pillar and its spring right at 139 pt/s; R2 at
    # 3.0 s the pillar stops and the spring floats on; A1 alone it speeds up to 180 pt/s; R3 the last
    # bounce, held right, lands on the far ledge; A2 0.3 s after the landing a spring pops up under the
    # lintel: a jump clears it, a bounce meets the lintel's spikes.
    {
        "spawn": v(150, 432), "kill_y": KILL_Y, "props": ref_props(432.0),
        "solids": walls() + [ground(48, 192, 432), r(240, 576, 768, 144), ground(1008, 240, 336),
                             r(1104, 0, 96, 228)],
        "nodes": [
            spikes_up("Pit", 240, 576, 32),
            block("Pillar", r(288, 432, 48, 144), [{"to": v(RUN_DX, 0), "time": RUN_TIME}],
                  fire_with=Path("../Runaway"), crush=False),
            spring("Runaway", 312, 432, [
                {"on": "bounce", "to": v(RUN_DX, 0), "time": RUN_TIME},
                {"to": v(SOLO_END - 312.0, 0), "time": round((SOLO_END - 312.0 - RUN_DX) / SOLO_SPEED, 4)},
            ]),
            spring("Pop", 1140, 336, [{"on": "approach", "wait": 0.3, "show": True, "time": 0.01}],
                   start_hidden=True, approach_rect=r(1008, 312, 96, 24), approach_require="landed"),
            ceiling_spikes("Lintel", 1104, 228, 4, fire_with=Path("../Pop"), fire_signal=Sn("bounced")),
            ("exit", "Exit", {"position": v(1212, 336)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Ride the runaway spring with short taps, re-time at the detach, then jump the pop-up spring.",
            "mechanic": "spring_trap",
            "tags": ["spring", "carry", "timing", "relocate", "low_ceiling", "hidden", "momentum"],
            "par": 8.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["dir r", "to 230", "jump 14", "wait 2", "dir 0", "launched", "dir r", "wait 26", "dir 0", "launched", "dir r", "wait 26", "dir 0", "launched", "dir r", "wait 24", "dir 0", "launched", "dir r", "wait 26", "dir 0", "launched", "dir r", "wait 32", "dir 0", "launched", "dir r", "grounded", "to 1100", "hop", "to 1212"],
        },
    },
    # 007·4 Shaft — R1 the shaft spring dodges 48 left while Nib falls; R2 chained bounces under the
    # overhang onto P1; A1 spring 2 runs 48 right on approach; R3 landing on the tall block drops ceiling
    # spikes; R4 a spring pops up on the slab with R3 (jump over it); R5 drop down the right shaft and
    # walk back to the door; A2 a spike carpet follows from the right wall 0.5 s after the landing.
    {
        "spawn": v(150, 144), "kill_y": KILL_Y, "props": ref_props(144.0),
        "solids": walls() + [ground(48, 192, 144), r(240, 576, 624, 144), r(336, 240, 240, 48),
                             r(432, 480, 240, 48), r(720, 384, 96, 48), ground(864, 96, 240),
                             r(864, 0, 288, 96), r(960, 288, 192, 48), ground(960, 288, 576)],
        "nodes": [
            spikes_up("Shaft", 240, 576, 26),
            block("Pedestal", r(288, 528, 48, 48), [{"to": v(-48, 0), "time": 0.2}],
                  trigger_rect=r(240, 300, 96, 180), zone_require="airborne", crush=False),
            spring("S1", 312, 528, ride=Path("../Pedestal")),
            spring("S2", 588, 480, [{"on": "approach", "to": v(48, 0), "time": 0.2}],
                   approach_rect=r(552, 432, 120, 48)),
            spring("S3", 792, 384),
            ceiling_spikes("Ceil", 864, 96, 12, trigger_rect=r(864, 216, 96, 24), zone_require="landed"),
            spring("Pop", 1002, 288, [{"show": True, "time": 0.01}], start_hidden=True,
                   fire_with=Path("../Ceil")),
            # A2: the carpet starts 0.5 s after the landing and runs left 48 pt every 0.3 s (160 pt/s); the
            # chain counts from Carpet1's trigger, so its delays include the 0.5 s start
            pop_spikes("Carpet1", 1200, 576, 2, trigger_rect=r(1152, 520, 96, 56), zone_require="landed",
                       trigger_delay=CARPET_START),
        ] + [pop_spikes("Carpet%d" % (k + 1), 1200 - 48 * k, 576, 2, fire_with=Path("../Carpet1"),
                        chain_delay=round(CARPET_START + CARPET_STEP * k, 2)) for k in range(1, 6)] + [
            ("exit", "Exit", {"position": v(1008, 576)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Steer into the dodging spring, follow the running one, jump the pop-up, and outrun the carpet to the door.",
            "mechanic": "spring_trap",
            "tags": ["spring", "relocate", "vertical", "low_ceiling", "spikes", "hidden", "backtrack", "keep_moving",
                     "inversion"],
            "par": 9.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["dir r", "to 245", "dir 0", "wait 6", "dir l", "launched", "dir r", "grounded", "to 593", "jump 6", "wait 2", "dir 0", "launched", "dir r", "wait 20", "launched", "wait 10", "grounded", "jump 30", "grounded", "to 1170", "grounded", "dir l", "to 1008"],
        },
    },
    # 007·5 Shifting Row — R1 four springs, 144 apart, float over a spike pit; R2 from the first contact
    # the row shifts +48 / back / +48 / +48 at 0.86 / 1.67 / 2.57 / 3.2 s; R3 hold right after the third
    # contact; A1 the lip drops 0.15 s after landing; A2 the landing spikes pop at +0.25 s.
    {
        "spawn": v(120, 432), "kill_y": KILL_Y, "props": ref_props(432.0),
        "solids": walls() + [ground(48, 144, 432), r(192, 576, 648, 144), ground(888, 360, 336)],
        "nodes": [
            spikes_up("Pit", 192, 576, 27),
            spring("Row1", 276, 432, row_steps()),
            spring("Row2", 420, 432, row_steps(), fire_with=Path("../Row1")),
            spring("Row3", 564, 432, row_steps(), fire_with=Path("../Row1")),
            spring("Row4", 708, 432, row_steps(), fire_with=Path("../Row1")),
            ("trap", "Lip", {"script": "collapsing_floor", "segment_rect": r(840, 336, 48, 384),
                             "trigger_rect": r(840, 324, 48, 12), "zone_require": "grounded",
                             "shake_time": 0.15}),
            pop_spikes("Landing", 888, 336, 2, trigger_rect=r(840, 312, 96, 24), zone_require="landed",
                       trigger_delay=0.25),
            ("exit", "Exit", {"position": v(1200, 336)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Hop the row in its rhythm, follow every shift, and keep running once you reach the ledge.",
            "mechanic": "spring_trap",
            "tags": ["spring", "relocate", "sequence", "timing", "keep_moving", "drop", "spikes", "finale"],
            "par": 7.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["dir r", "to 192", "jump 14", "wait 2", "dir 0", "launched", "aim 420", "aim 612", "aim 708", "aim 756", "dir r", "grounded", "to 1200"],
        },
    },
]
