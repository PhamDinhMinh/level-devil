# Level 003 · Moving Blocks (D2–D4). Pencil boards 39.1–39.5 (data node DATA_L003).
# Spike rows "K x,y,w,u" occupy tile row y: top-left = (x*24, (y+1)*24 - 12). Doors "D x,y" stand
# at (x*24 + 15, y*24).

LEVEL = {
    "goal": "Stone blocks lift, push, carry and crush; ride them, read where they stop, and never get caught between two solids.",
    "tags": ["block", "push", "carry", "crush", "sequence"],
}

STAGES = [
    # S01 Lift — a pillar in the floor gap rises 7 tiles while someone stands on it; a slab hangs
    # over the top, so riding it all the way crushes. Step off onto the ledge on the way up.
    {
        "spawn": v(72, 288),
        "solids": [tr(0, 12, 18, 4), tr(20, 7, 15, 9), tr(16, 0, 5, 4)],
        "nodes": [
            ("trap", "Lift", {"script": "moving_block", "block_rect": tr(18, 12, 2, 4),
                              "trigger_rect": tr(18, 10.6, 2, 1.4), "zone_require": "grounded",
                              "hold_triggers": [tr(18, 10.6, 2, 1.4)], "hold_require": "grounded",
                              "loop": True,
                              "steps": [{"hold": 0, "wait": 0.35, "to": v(0, -168), "time": 1.75},
                                        {"wait": 1.0, "to": v(0, 0), "time": 1.75}]}),
            ("exit", "Exit", {"position": v(759, 168)}),
        ],
        "def": {
            "difficulty": 2,
            "goal": "First moving block: a lift that runs while you stand on it; step off at the ledge before the slab.",
            "mechanic": "moving_block",
            "tags": ["block", "carry", "crush", "first_contact", "vertical", "timing"],
            "par": 7.0, "deaths": (0, 2), "naive_dies": False,
            "solution": ["to 456", "dir 0", "wait 50", "dir r", "to 790"],
        },
    },
    # S02 Tunnel Pusher — entering the low tunnel moving left wakes a block at the far end that
    # slides right through it; the dip in the tunnel floor is the only cover. Pushed past its stop,
    # you land on the spikes.
    {
        "spawn": v(768, 288),
        "solids": [tr(0, 12, 13, 4), tr(13, 14, 2, 2), tr(15, 12, 20, 4), tr(5, 0, 17, 9)],
        "nodes": [
            ("spikes", "Spikes", {"position": v(648, 276), "count": 2}),
            ("trap", "Pusher", {"script": "moving_block", "block_rect": tr(2, 10, 3, 2),
                                "trigger_rect": tr(18, 9, 2, 3), "zone_dir": -1,
                                "steps": [{"shake": 0.4, "to": v(528, 0), "time": 3.52}]}),
            ("exit", "Exit", {"position": v(29, 288)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Read the grinding block, take cover in the dip and let it pass over before walking on.",
            "mechanic": "moving_block",
            "tags": ["block", "push", "crush", "low_ceiling", "reading", "stop_and_look", "direction_reversal"],
            "par": 9.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["to 720", "hop", "to 345", "dir 0", "grounded", "wait 170", "dir l", "hop", "to 25"],
        },
    },
    # S03 Rail Stones — four stepping stones over a spike pit. Three sink under a rider; the third
    # rises and slides to the exit ledge instead. Memory: its rail stays drawn.
    {
        "spawn": v(72, 288),
        "solids": [tr(0, 12, 7, 4), tr(7, 15, 28, 1), tr(25, 6, 10, 1)],
        "nodes": [
            ("spikes", "PitSpikes", {"position": v(168, 348), "count": 28}),
            ("trap", "Stone1", {"script": "moving_block", "block_rect": tr(9, 12, 2, 1), "crush": False,
                                "trigger_rect": tr(9, 10.6, 2, 1.4), "zone_require": "grounded",
                                "steps": [{"shake": 0.3, "to": v(0, 96), "time": 2.0, "hide": True}]}),
            ("trap", "Stone2", {"script": "moving_block", "block_rect": tr(14, 12, 2, 1), "crush": False,
                                "trigger_rect": tr(14, 10.6, 2, 1.4), "zone_require": "grounded",
                                "steps": [{"shake": 0.3, "to": v(0, 96), "time": 2.0, "hide": True}]}),
            ("trap", "Stone3", {"script": "moving_block", "block_rect": tr(19, 12, 2, 1), "crush": False,
                                "trigger_rect": tr(19, 10.6, 2, 1.4), "zone_require": "grounded",
                                "memory_mark": True,
                                "steps": [{"shake": 0.3, "to": v(0, -144), "time": 2.25},
                                          {"to": v(96, -144), "time": 1.5}]}),
            ("trap", "Stone4", {"script": "moving_block", "block_rect": tr(24, 12, 2, 1), "crush": False,
                                "trigger_rect": tr(24, 10.6, 2, 1.4), "zone_require": "grounded",
                                "steps": [{"shake": 0.3, "to": v(0, 96), "time": 2.0, "hide": True}]}),
            ("exit", "Exit", {"position": v(759, 144)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Keep hopping over sinking stones, but feel the one that rises and ride it to the ledge.",
            "mechanic": "moving_block",
            "tags": ["block", "carry", "sequence", "spikes", "disguise", "patience", "stop_and_look"],
            "par": 10.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["to 115", "hop 20", "dir 0", "grounded", "dir r", "hop 20", "dir 0", "grounded", "dir r", "hop 20",
                         "dir 0", "grounded", "wait 240", "dir r", "to 790"],
        },
    },
    # S04 Ride and Dodge — a long ride left over a spike floor under two ceiling clusters that drop
    # when you pass under them; walk against the ride so they fall in front of you, then jump to the
    # exit ledge when the block lifts and before it sinks. Build tuning, same read as the board:
    # - ledge and lift one tile lower so the door stays clear of the gameplay HUD;
    # - each drop zone lies AHEAD of its cluster (shake 0.35 s + a 0.4 s fall carry a still rider
    #   under it; a zone on the column itself drops the spikes behind a still rider);
    # - cluster 1 sits 2 tiles further left (tile 17), so a rider who walked to the block's front
    #   end has room to walk back against the ride; cluster 2 sits 1 tile right (tile 14) with a
    #   3-tile zone so its spikes are down before the exit jump. Dodge windows ≈ 10 f and 12 f
    #   (positions-only model, then bot-verified);
    # - the ceiling stubs hang 3 tiles so the spikes start at y 72, below the HUD band (device QA:
    #   at the board's row 1 they were tangled with the stage pips).
    {
        "spawn": v(768, 216),
        "solids": [tr(28, 9, 7, 7), tr(0, 15, 28, 1), tr(2, 5, 5, 1), tr(17, 0, 2, 3), tr(14, 0, 2, 3)],
        "nodes": [
            ("spikes", "PitSpikes", {"position": v(0, 348), "count": 28}),
            ("trap", "Ride", {"script": "moving_block", "block_rect": tr(24, 9, 4, 1), "crush": False,
                              "trigger_rect": tr(24, 7.6, 4, 1.4), "zone_require": "grounded",
                              "steps": [{"to": v(-336, 0), "time": 2.8},
                                        {"to": v(-336, -72), "time": 0.75},
                                        {"wait": 0.6, "to": v(-336, 144), "time": 3.0}]}),
            ("trap", "Drop1", {"script": "falling_block", "style": 1, "block_rect": r(408, 60, 48, 24),
                               "trigger_rect": tr(19, 2, 3, 6.6), "shake_time": 0.35, "land_y": 348.0,
                               "solid_after": False}),
            ("trap", "Drop2", {"script": "falling_block", "style": 1, "block_rect": r(336, 60, 48, 24),
                               "trigger_rect": tr(16, 2, 3, 6.6), "shake_time": 0.35, "land_y": 348.0,
                               "solid_after": False}),
            ("exit", "Exit", {"position": v(111, 120)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Relative motion: walk against the ride so each cluster falls ahead of you, then leave at the top.",
            "mechanic": "moving_block",
            "tags": ["block", "carry", "spikes", "drop", "inversion", "timing", "commit_late"],
            "par": 12.0, "deaths": (3, 6), "naive_dies": True,
            "solution": ["to 537", "dir r", "wait 18", "dir 0", "wait 20", "dir l", "wait 4", "dir 0", "wait 20",
                         "dir r", "wait 10", "dir 0", "wait 110", "to 255", "dir l", "hop", "to 111"],
        },
    },
    # S05 Closing Wall — passing x 144 starts a wall across the floor (push, crush); a loose block
    # slides over the pit as a bridge, and when it arrives a pillar rises between the spike pits.
    {
        "spawn": v(96, 288),
        "solids": [tr(0, 12, 20, 4), tr(20, 15, 5, 1), tr(27, 15, 3, 1), tr(30, 10, 5, 6)],
        "nodes": [
            ("spikes", "PitA", {"position": v(480, 348), "count": 5}),
            ("spikes", "PitB", {"position": v(648, 348), "count": 3}),
            ("trap", "Wall", {"script": "moving_block", "block_rect": tr(0, 4, 3, 8),
                              "trigger_rect": tr(6, 9, 2, 3),
                              "steps": [{"shake": 0.5, "to": v(408, 0), "time": 6.8}]}),
            ("trap", "Bridge", {"script": "moving_block", "block_rect": tr(13, 10, 2, 2), "crush": False,
                                "fire_with": Path("../Wall"), "chain_delay": 0.5,
                                "steps": [{"to": v(168, 0), "time": 2.8}]}),
            ("trap", "Pillar", {"script": "moving_block", "block_rect": tr(25, 14, 2, 6), "crush": False,
                                "fire_with": Path("../Bridge"), "chain_delay": 2.8,
                                "steps": [{"shake": 0.5, "to": v(0, -96), "time": 0.6}]}),
            ("exit", "Exit", {"position": v(783, 240)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Finale: ride the loose block ahead of the wall, wait for the pillar, then cross to the door.",
            "mechanic": "moving_block",
            "tags": ["block", "push", "carry", "crush", "chain", "finale", "patience", "multi_trap"],
            "par": 14.0, "deaths": (3, 6), "naive_dies": True,
            "solution": ["to 300", "hop", "dir 0", "grounded", "wait 150", "dir r", "hop", "to 625", "dir 0",
                         "grounded", "dir r", "hop", "to 790"],
        },
    },
]
