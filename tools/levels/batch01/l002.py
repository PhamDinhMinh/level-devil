# Level 002 · Reactive Hazards (D2–D3). Pencil boards 38.1–38.5 (data node DATA_L002).
# Spike rows "K x,y,w,u" occupy tile row y: top-left = (x*24, (y+1)*24 - 12).

LEVEL = {
    "goal": "Spikes react to a jump, an approach, a fall and a door; read what set them off and plan the next try.",
    "tags": ["spikes", "reactive", "bait", "reading"],
}

TIDE_FROM = 846.0                 # off-screen right
TIDE_TIME = TIDE_FROM / 110.0     # 110 pt/s, slower than the run (165)

STAGES = [
    # S01 Jump Bait — a row that slides +96 pt when jump is pressed in its zone; an identical static
    # row further on. Memory: a groove shows the travel.
    {
        "spawn": v(72, 288),
        "solids": [tr(0, 12, 35, 4), tr(20, 11, 3, 1)],
        "nodes": [
            ("spikes", "StaticRow", {"position": v(648, 276), "count": 2}),
            ("trap", "Row", {"script": "sliding_hazard", "spikes_pos": v(288, 276), "count": 2,
                             "offset": v(96, 0), "move_time": 0.3, "trigger_rect": tr(7, 8, 6, 4),
                             "zone_require": "jump", "memory_mark": True}),
            ("exit", "Exit", {"position": v(783, 288)}),
        ],
        "def": {
            "difficulty": 2,
            "goal": "Cause and effect: a jump sets the row off, so bait it with a hop, then cross where it stopped.",
            "mechanic": "sliding_hazard",
            "tags": ["spikes", "reactive", "first_contact", "bait"],
            "par": 7.0, "deaths": (1, 2), "naive_dies": True,
            "solution": ["to 200", "hop", "to 345", "hop", "dir r", "hop", "to 610", "hop", "to 790"],
        },
    },
    # S02 Two Minds — row A twitches and comes toward Nib; row B on the plateau runs away to the
    # edge he takes off from. Memory: both grooves.
    {
        "spawn": v(48, 288),
        "solids": [tr(0, 12, 13, 4), tr(13, 10, 9, 6), tr(22, 12, 13, 4)],
        "nodes": [
            ("trap", "RowA", {"script": "sliding_hazard", "spikes_pos": v(216, 276), "count": 2,
                              "offset": v(-72, 0), "move_time": 0.35, "twitch_time": 0.15,
                              "trigger_rect": tr(3.5, 9, 3, 3), "memory_mark": True}),
            ("trap", "RowB", {"script": "sliding_hazard", "spikes_pos": v(384, 228), "count": 2,
                              "offset": v(96, 0), "move_time": 0.6, "trigger_rect": tr(14, 7, 2, 3),
                              "memory_mark": True}),
            ("exit", "Exit", {"position": v(783, 288)}),
        ],
        "def": {
            "difficulty": 2,
            "goal": "Two identical rows with opposite minds: stop for the one that comes, follow the one that leaves.",
            "mechanic": "sliding_hazard",
            "tags": ["spikes", "reactive", "repeat", "reading", "patience"],
            "par": 8.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 80", "dir 0", "wait 40", "to 110", "hop", "to 270", "hop", "dir 0", "wait 40",
                         "to 455", "hop", "to 790"],
        },
    },
    # S03 Pick a Shaft — a row slides under whichever shaft Nib falls down (AIRBORNE); escape
    # ledges beside the shafts; the near door is fake (fades, spikes pop).
    {
        "spawn": v(48, 96),
        "solids": [tr(0, 4, 9, 2), tr(11, 4, 9, 2), tr(22, 4, 13, 2), tr(0, 12, 35, 4),
                   tr(6, 8, 3, 1), tr(22, 8, 3, 1)],
        "nodes": [
            ("trap", "RowL", {"script": "sliding_hazard", "spikes_pos": v(288, 276), "count": 2,
                              "offset": v(-72, 0), "move_time": 0.35, "trigger_rect": tr(9, 4.2, 2, 3.6),
                              "zone_require": "airborne"}),
            ("trap", "RowR", {"script": "sliding_hazard", "spikes_pos": v(384, 276), "count": 2,
                              "offset": v(96, 0), "move_time": 0.35, "trigger_rect": tr(20, 4.2, 2, 3.6),
                              "zone_require": "airborne"}),
            ("trap", "FakeSpikes", {"script": "hidden_spikes", "spikes_pos": v(12, 276), "count": 2,
                                    "trigger_delay": 0.2, "up_time": 0.0}),
            ("trap", "FakeDoor", {"script": "fake_exit", "door_pos": v(39, 288),
                                  "trigger_rect": r(24, 240, 30, 48), "spikes_path": Path("../FakeSpikes")}),
            ("exit", "Exit", {"position": v(783, 288)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Choose a shaft and steer onto its ledge as the row follows you; then pick the far door, not the near one.",
            "mechanic": "sliding_hazard",
            "tags": ["spikes", "reactive", "disguise", "fake_exit", "vertical", "reading"],
            "par": 8.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["to 230", "dir l", "grounded", "dir 0", "wait 10", "dir r", "hop", "to 355", "hop", "to 790"],
        },
    },
    # S04 Climb Chase — spikes sprout one platform behind the climber (chain); the block over P3
    # threatens, then lands and becomes the only step to the exit. Device QA: the top ledge and
    # door sit right beside the block (x 216-288, door x 240) so the gameplay HUD never covers them.
    {
        "spawn": v(744, 288),
        "solids": [tr(0, 12, 35, 4), tr(25, 10, 4, 1), tr(19, 8, 4, 1), tr(11, 6, 6, 1), tr(9, 2, 3, 1)],
        "nodes": [
            ("trap", "FloorSpikes", {"script": "hidden_spikes", "spikes_pos": v(0, 276), "count": 35,
                                     "trigger_rect": tr(25, 8.6, 4, 1.4), "zone_require": "grounded",
                                     "trigger_delay": 0.3, "up_time": 0.0}),
            ("trap", "P1Spikes", {"script": "hidden_spikes", "spikes_pos": v(600, 228), "count": 4,
                                  "fire_with": Path("../FloorSpikes"), "chain_delay": 1.3, "up_time": 0.0}),
            ("trap", "P2Spikes", {"script": "hidden_spikes", "spikes_pos": v(456, 180), "count": 4,
                                  "fire_with": Path("../FloorSpikes"), "chain_delay": 2.5, "up_time": 0.0}),
            ("trap", "P3Spikes", {"script": "hidden_spikes", "spikes_pos": v(336, 132), "count": 3,
                                  "fire_with": Path("../FloorSpikes"), "chain_delay": 4.0, "up_time": 0.0}),
            ("trap", "Block", {"script": "falling_block", "block_rect": tr(12, 0, 2, 2), "land_y": 144.0,
                               "trigger_rect": tr(13, 4.6, 4, 1.4), "zone_require": "grounded",
                               "shake_time": 0.3, "solid_after": True}),
            ("exit", "Exit", {"position": v(240, 48)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Keep climbing ahead of the spikes, but stop once: the block that threatens you is the step to the exit.",
            "mechanic": "hidden_spikes",
            "tags": ["spikes", "chain", "inversion", "vertical", "keep_moving", "commit_late"],
            "par": 9.0, "deaths": (2, 5), "naive_dies": False,
            "solution": ["to 735", "hop", "to 610", "hop", "to 470", "hop", "dir 0", "wait 45",
                         "to 346", "dir 0", "jump 14", "dir l", "wait 8", "dir 0", "grounded",
                         "to 334", "dir l", "hop", "to 240"],
        },
    },
    # S05 Tide — the only door is fake and releases a spike tide (110 pt/s); the deep pit is the
    # shelter, the shallow one is not. Implementation note: the step beside the fake door sinks
    # flush while the tide passes (otherwise standing on it would skip the designed shelter) and
    # rises back for the way up to the real door, which hops in from off-screen.
    {
        "spawn": v(48, 288),
        "solids": [tr(0, 12, 10, 4), tr(10, 14, 2, 2), tr(12, 12, 9, 4), tr(21, 13, 2, 3),
                   tr(23, 12, 12, 4), tr(29, 8, 6, 1)],
        "nodes": [
            ("trap", "FakeDoor", {"script": "fake_exit", "door_pos": v(759, 288), "trigger_rect": tr(30, 9, 2, 3)}),
            ("trap", "Step", {"script": "moving_block", "block_rect": tr(26, 10, 2, 2), "stone": False,
                              "crush": False, "support_only": True, "fire_with": Path("../FakeDoor"), "chain_delay": 0.2,
                              "steps": [{"to": v(0, 48), "time": 0.3},
                                        {"to": v(0, 0), "time": 0.4, "wait": 3.3}]}),
            ("trap", "Tide", {"script": "sliding_hazard", "spikes_pos": v(TIDE_FROM, 276), "count": 6,
                              "offset": v(-TIDE_FROM, 0), "move_time": TIDE_TIME, "linear": True,
                              "fire_with": Path("../FakeDoor"), "chain_delay": 0.2}),
            ("trap", "PitBSpikes", {"script": "hidden_spikes", "spikes_pos": v(504, 300), "count": 2,
                                    "fire_with": Path("../Tide"), "chain_delay": TIDE_TIME, "up_time": 0.0}),
            ("trap", "RealDoor", {"script": "moving_exit", "anchors": [v(900, 192), v(759, 192)],
                                  "triggers": Raw("Array[Rect2]([])"), "hop_time": 0.35, "arc_height": 40.0,
                                  "fire_with": Path("../Tide"), "chain_delay": TIDE_TIME}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Finale: the only door releases a tide; shelter in the deep pit, not the shallow one, then climb to the real door.",
            "mechanic": "fake_exit",
            "tags": ["spikes", "fake_exit", "combination", "finale", "backtrack", "reading", "chain"],
            "par": 16.0, "deaths": (2, 4), "naive_dies": False,
            "solution": ["to 215", "hop", "to 470", "hop", "dir r", "hop", "to 745", "to 580", "hop", "to 262",
                         "dir 0", "wait 330", "dir r", "hop", "to 470", "hop", "dir r", "jump 14", "dir 0", "grounded",
                         "dir r", "hop", "to 780"],
        },
    },
]
