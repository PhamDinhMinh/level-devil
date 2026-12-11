# Level 001 · The Floor Lies (D1–D2). Pencil boards 37.1–37.5 (data node DATA_L001).
# Helpers injected by build_batch01.py: tr(x, y, w, h) tile rect, t(x, y) tile point, v, r.

LEVEL = {
    "goal": "The floor reacts to Nib: it dips, cracks, drops ahead, slides, chases and finally becomes the way to the door.",
    "tags": ["floor", "drop", "keep_moving", "stop_and_look"],
}

STAGES = [
    # S01 Soft Ground — flat floor, one honest step; harmless dip, then a strip that cracks under a
    # player who stops (0.9 s). Memory: the strip keeps its cracks.
    {
        "spawn": v(60, 288),
        "solids": [tr(0, 12, 7, 4), tr(9, 12, 12, 4), tr(24, 12, 11, 4), tr(13, 10, 3, 2)],
        "nodes": [
            ("trap", "Dip", {"script": "nervous_floor", "tile_rect": tr(7, 12, 2, 4),
                             "trigger_rect": r(108, 216, 60, 72), "sink": 12.0, "wobble_time": 0.15,
                             "recover_after": 0.2}),
            ("trap", "Strip", {"script": "collapsing_floor", "segment_rect": tr(21, 12, 3, 4),
                               "trigger_rect": r(504, 254, 72, 34), "zone_require": "grounded",
                               "shake_time": 0.9, "memory_mark": True}),
            ("exit", "Exit", {"position": v(759, 288)}),
        ],
        "def": {
            "difficulty": 1,
            "goal": "The floor reacts: a harmless dip, then a strip that cracks under anyone who stops.",
            "mechanic": "collapsing_floor",
            "tags": ["floor", "drop", "first_contact", "keep_moving"],
            "par": 6.0, "deaths": (0, 1), "naive_dies": False,
            "solution": ["to 270", "hop", "to 780"],
        },
    },
    # S02 Landing Lies — three rising ledges; ledge B's front cracks on landing (0.35 s), and near
    # the top two tiles drop ahead of Nib with no shake. Memory: both keep their cracks.
    {
        "spawn": v(60, 288),
        "solids": [tr(0, 12, 7, 4), tr(9, 11, 5, 5), tr(18, 10, 4, 6), tr(24, 8, 4, 8), tr(30, 8, 5, 8)],
        "nodes": [
            ("trap", "Landing", {"script": "collapsing_floor", "segment_rect": tr(16, 10, 2, 6),
                                 "trigger_rect": r(384, 206, 48, 34), "zone_require": "grounded",
                                 "shake_time": 0.35, "memory_mark": True}),
            ("trap", "Ahead", {"script": "collapsing_floor", "segment_rect": tr(28, 8, 2, 8),
                               "trigger_rect": tr(26, 6, 1, 2), "shake_time": 0.1, "memory_mark": True}),
            ("exit", "Exit", {"position": v(783, 192)}),
        ],
        "def": {
            "difficulty": 1,
            "goal": "The same innocent floor has two rules: run off a cracking landing, stop when the floor drops ahead.",
            "mechanic": "collapsing_floor",
            "tags": ["floor", "drop", "repeat", "keep_moving", "stop_and_look"],
            "par": 8.0, "deaths": (0, 2), "naive_dies": False,
            "solution": ["to 150", "hop", "to 320", "hop", "to 505", "hop", "to 618", "dir 0", "wait 40",
                         "to 645", "hop", "to 800"],
        },
    },
    # S03 Moving Hole — right to left; one of two identical pits slides 6 tiles to where a normal
    # jump lands (0.35 s grind, 0.6 s travel). Memory: the rail it scratched.
    {
        "spawn": v(768, 216),
        "solids": [tr(26, 9, 9, 7), tr(0, 12, 4, 4), tr(6, 12, 4, 4), tr(19, 12, 7, 4)],
        "nodes": [
            ("trap", "Pit", {"script": "shifting_gap", "strip_rect": tr(10, 12, 9, 4), "gap_width": 72.0,
                             "gap_from": 384.0, "gap_to": 240.0, "move_time": 0.6, "trigger_delay": 0.35,
                             "zone_dir": -1, "trigger_rect": tr(19, 9, 4, 3), "memory_mark": True}),
            ("exit", "Exit", {"position": v(39, 288)}),
        ],
        "def": {
            "difficulty": 2,
            "goal": "Stop and watch: one of two identical pits slides to where a normal jump lands.",
            "mechanic": "shifting_gap",
            "tags": ["floor", "pit", "disguise", "patience", "stop_and_look", "direction_reversal"],
            "par": 8.0, "deaths": (1, 2), "naive_dies": True,
            "solution": ["to 470", "dir 0", "wait 60", "to 330", "hop", "to 165", "hop", "to 30"],
        },
    },
    # S04 Don't Stop — a bridge over a void falls behind Nib (wave slower than the run), one stone
    # pillar to rest on, a spiked slab that punishes a panic jump. collapse_wave at D2 is the
    # conditional exception approved at the Design Gate (tag tier_exception; default min tier D3).
    {
        "spawn": v(72, 144),
        "solids": [tr(0, 6, 8, 10), tr(17, 6, 2, 10), tr(28, 8, 7, 8), tr(22, 0, 3, 3)],
        "nodes": [
            ("spikes", "SlabSpikes", {"position": t(22, 3), "count": 3, "direction": "d"}),
            ("trap", "Wave1", {"script": "collapse_wave", "strip_rect": tr(8, 6, 9, 1), "tile_width": 24.0,
                               "interval": 0.18, "first_delay": 0.4, "direction": 1,
                               "trigger_rect": tr(8, 4, 1, 2)}),
            ("trap", "Wave2", {"script": "collapse_wave", "strip_rect": tr(19, 6, 9, 1), "tile_width": 24.0,
                               "interval": 0.18, "first_delay": 0.4, "direction": 1,
                               "trigger_rect": tr(19, 4, 1, 2)}),
            ("exit", "Exit", {"position": v(783, 192)}),
        ],
        "def": {
            "difficulty": 2,
            "goal": "Commit: the bridge falls behind you, so keep running; rest only on the stone pillar, and do not jump under the spikes.",
            "mechanic": "collapse_wave",
            "tags": ["floor", "chase", "inversion", "keep_moving", "low_ceiling", "tier_exception"],
            "par": 6.0, "deaths": (1, 3), "naive_dies": False,
            "solution": ["to 800"],
        },
    },
    # S05 Last Laugh — up to the walkway (cracks under Nib, 0.8 s), the door hops down behind him;
    # the hole he made is the way down, steering left past the spike pit. Memory: the cracks.
    {
        "spawn": v(48, 288),
        "solids": [tr(0, 12, 14, 4), tr(16, 12, 5, 4), tr(21, 14, 5, 2), tr(26, 12, 9, 4),
                   tr(4, 10, 2, 2), tr(6, 8, 2, 4), tr(8, 7, 10, 1), tr(21, 7, 13, 1)],
        "nodes": [
            ("spikes", "PitSpikes", {"position": t(21, 13.5), "count": 5}),
            ("trap", "Dip", {"script": "nervous_floor", "tile_rect": tr(14, 12, 2, 4),
                             "trigger_rect": tr(16, 10, 2, 2), "sink": 12.0, "wobble_time": 0.15,
                             "recover_after": 0.1}),
            ("trap", "Walkway", {"script": "collapsing_floor", "segment_rect": tr(18, 7, 3, 1),
                                 "trigger_rect": r(432, 134, 72, 34), "zone_require": "grounded",
                                 "shake_time": 0.8, "memory_mark": True}),
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(759, 168), v(303, 288)],
                              "triggers": [tr(27, 5, 2, 2)], "hop_time": 0.35, "arc_height": 60.0}),
        ],
        "def": {
            "difficulty": 2,
            "goal": "Finale: the trap you escaped becomes the route when the door hops back down.",
            "mechanic": "moving_exit",
            "tags": ["floor", "drop", "combination", "finale", "two_tier", "backtrack", "memory"],
            "par": 11.0, "deaths": (1, 3), "naive_dies": False,
            "solution": ["to 50", "hop", "dir r", "hop", "dir r", "hop", "to 670", "to 300"],
        },
    },
]
