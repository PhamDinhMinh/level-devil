# Level 001 · Floor Lies (D3–D4). R2.1 redesign, Pencil board 50 column "Level 001" (cards 001·1–001·5),
# docs/WORLD_01_BATCH_01_REDESIGN_REPORT.md §4. Reference-room world coords (room 1296 × 720, view x 8–1288),
# P-S2, Sunset Mint. Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down.
# Every floor that drops has no tell: shake_time 0, no memory mark (R1.3 / R2.0 hint policy).

LEVEL = {
    "goal": "The floor lies: it drops ahead, drops on landing, moves, chases and finally takes the door away.",
    "tags": ["floor", "drop", "keep_moving", "stop_and_look"],
}

KILL_Y = 780.0


def drop(name, x, w, zone, require="grounded", **kw):
    """A floor segment that drops with no tell (support off on the first frame, HOLE-01)."""
    props = {"script": "collapsing_floor", "segment_rect": ground(x, w), "trigger_rect": zone,
             "zone_require": require, "shake_time": 0.0}
    props.update(kw)
    return ("trap", name, props)


STAGES = [
    # 001·1 Early Floor — travel left. A drops 0.30 s ahead of a grounded runner (73 pt look-ahead,
    # A included); B, just past it, drops when Nib LANDS on it from a jump. Only a jump that clears
    # A + B (96 pt) or a stop at the edge then a standing jump wins.
    {
        "spawn": v(1176, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 504), ground(648, 600)],
        "nodes": [
            drop("A", 600, 48, r(600, 540, 121, 36)),
            drop("B", 552, 48, r(552, 560, 48, 16), require="landed"),
            ("exit", "Exit", {"position": v(120, 576)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "The floor ahead drops as you arrive, and the floor past it drops if you land on it in panic.",
            "mechanic": "collapsing_floor",
            "tags": ["floor", "drop", "first_contact", "direction_reversal", "commit_late"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 655", "hop", "to 120"],
        },
    },
    # 001·2 Landing Lies — A (96) opens ahead of a grounded Nib within 110 pt; landing on island L
    # opens C (96) at once and L itself drops 15 f (0.25 s) after the landing.
    {
        "spawn": v(120, 480), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 192, 480), ground(240, 192), ground(696, 552)],
        "nodes": [
            drop("A", 432, 96, r(322, 540, 206, 36)),
            drop("L", 528, 72, r(528, 560, 72, 16), require="landed", trigger_delay=0.25),
            ("trap", "C", {"script": "collapsing_floor", "segment_rect": ground(600, 96), "shake_time": 0.0,
                           "fire_with": Path("../L")}),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Land and go at once: the landing opens the next hole and then takes the floor under you.",
            "mechanic": "collapsing_floor",
            "tags": ["floor", "drop", "repeat", "keep_moving", "timing"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 424", "hop", "to 582", "hop", "to 1176"],
        },
    },
    # 001·3 Moving Hole — P1 slides 96 toward a grounded Nib within 144 pt (0.15 s, fixed spot
    # 432–528); P2 slides 72 away (to 1080–1176) on a jump inside Z2, under the natural landing.
    {
        "spawn": v(96, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 384), ground(624, 384), ground(1176, 72)],
        "nodes": [
            ("trap", "P1", {"script": "shifting_gap", "strip_rect": ground(432, 192), "gap_width": 96.0,
                            "gap_from": 528.0, "gap_to": 432.0, "move_time": 0.15,
                            "trigger_rect": r(384, 540, 144, 36), "zone_require": "grounded"}),
            ("trap", "P2", {"script": "shifting_gap", "strip_rect": ground(1008, 168), "gap_width": 96.0,
                            "gap_from": 1008.0, "gap_to": 1080.0, "move_time": 0.15,
                            "trigger_rect": r(912, 520, 96, 56), "zone_require": "jump"}),
            ("exit", "Exit", {"position": v(1212, 576)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Two honest pits with opposite rules: one comes to you, one runs from your jump.",
            "mechanic": "shifting_gap",
            "tags": ["floor", "pit", "disguise", "visible_hazard", "stop_and_look", "bait"],
            "par": 8.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 376", "dir 0", "wait 30", "to 418", "hop", "to 930", "hop", "to 1072", "hop", "to 1212"],
        },
    },
    # 001·4 Don't Stop — S0 drops on the first move; a collapse wave at 1.3× run with a fixed head start;
    # the pillar must be climbed and sinks 0.5 s after Nib stands still on it; the hanging block's
    # spikes kill a jump under it.
    {
        "spawn": v(84, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 72), ground(1152, 96), r(720, 0, 192, 480)],
        "nodes": [
            spikes_down("BlockSpikes", 720, 480, 8),
            drop("S0", 120, 48, r(83, 570, 2, 6), require="any", zone_on_exit=True),
            ("trap", "Wave", {"script": "collapse_wave", "strip_rect": ground(168, 984), "tile_width": 49.2,
                              "interval": 0.1552, "first_delay": 1.10, "direction": 1,
                              "trigger_rect": r(168, 540, 40, 36), "zone_require": "grounded"}),
            ("trap", "Pillar", {"script": "moving_block", "block_rect": r(576, 528, 96, 48), "stone": False,
                                "trigger_rect": r(576, 500, 96, 28), "zone_require": "grounded",
                                "zone_max_speed": 1.0, "trigger_delay": 0.5, "crush": False,
                                "steps": [{"to": v(0, 192), "time": 0.3, "hide": True}]}),
            ("exit", "Exit", {"position": v(1200, 576)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Never stop: the first step costs the floor, a wave chases you and even the resting pillar sinks.",
            "mechanic": "collapse_wave",
            "tags": ["floor", "chase", "drop", "keep_moving", "inversion", "speed"],
            "par": 6.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["dir r", "hop", "to 540", "hop", "to 1200"],
        },
    },
    # 001·5 Last Laugh — travel left. A wave at 1.4× run 1.2 s after the first move; D1 (96) opens
    # 0.27 s ahead; while Nib is airborne over D1 the door hops 432 → 240; D2 (48) opens 0.20 s ahead
    # of the door's new spot.
    {
        "spawn": v(1176, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 240), ground(1200, 48)],
        "nodes": [
            ("trap", "Wave1", {"script": "collapse_wave", "strip_rect": ground(816, 384), "tile_width": 48.0,
                               "interval": 0.1404, "first_delay": 1.0, "direction": -1,
                               "trigger_rect": r(1175, 570, 2, 6), "zone_on_exit": True}),
            ("trap", "Wave2", {"script": "collapse_wave", "strip_rect": ground(336, 384), "tile_width": 48.0,
                               "interval": 0.1404, "direction": -1, "fire_with": Path("../Wave1"),
                               "chain_delay": 1.0 + 10 * 0.1404}),
            drop("D1", 720, 96, r(720, 540, 162, 36)),
            drop("D2", 288, 48, r(288, 540, 97, 36)),
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(432, 576), v(240, 576)],
                              "triggers": [r(720, 420, 96, 150)], "zone_require": "airborne",
                              "hop_time": 0.35, "arc_height": 60.0}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Finale: run from the wave, and the door you aimed for jumps away while you are in the air.",
            "mechanic": "moving_exit",
            "tags": ["floor", "chase", "drop", "combination", "finale", "keep_moving", "direction_reversal"],
            "par": 6.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 836", "hop", "to 352", "hop", "to 240"],
        },
    },
]
