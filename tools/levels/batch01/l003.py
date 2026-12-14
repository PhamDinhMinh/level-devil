# Level 003 · Moving Blocks (D3–D5). R2.1 redesign, Pencil board 50 column "Level 003" (cards 003·1–003·5),
# docs/WORLD_01_BATCH_01_REDESIGN_REPORT.md §6. Reference-room world coords (room 1296 × 720, view x 8–1288),
# P-S2, Sunset Mint. Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down.
# Blocks rise from the floor with no shake (moving_block start_hidden: invisible and not solid until they
# move); the only tells allowed are the 0.15 s shakes on 003·4's clusters (rule: a tell <= 0.15 s).

LEVEL = {
    "goal": "Blocks push, charge, carry and close in; read where each one stops and be somewhere else.",
    "tags": ["block", "push", "carry", "crush", "sequence"],
}

KILL_Y = 780.0

PILLAR_SLIDE = 96.0 / 200.0        # 003·1: 96 pt at 200 pt/s
R_DELAY = 0.65                     # 003·1: card 1.0 s; R3 bot: 1.0 left a 36 f come-back window, 0.65 → ≈ 12 f
WALL_FROM, WALL_TO = 1200.0, 432.0  # 003·5: the closing wall's face stops at x 432 (strip 384–432)
WALL_SPEED = 300.0
PILLAR5_HOLD = 0.9   # card 0.6 s: on P-S2 the bait hop's own air time (0.43 s) covered it, no wait was needed
RIDE_SPEED = 150.0
RIDE_W = 96.0
# R3: clusters fall at 3000 pt/s² (crossing Nib's head 0.47 s after the trigger): the walk-back band on the ride
# measured 6 f at the default 1600 (below the 8 f floor for 003·4); a still rider still dies.
CLUSTER_G = 3000.0

STAGES = [
    # 003·1 Push Back — travel right. Landing past the shaft raises a 48×96 pillar at 672 (0.15 s, no shake); it
    # waits 0.6 s, slides to the shaft edge at 200 pt/s and sinks for good. The retreat spot R (384–480) drops
    # 1.0 s after Nib's first landing on it: come back across between the pillar sinking and R falling.
    {
        "spawn": v(120, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 336), ground(576, 672)],
        "nodes": [
            ("trap", "R", {"script": "collapsing_floor", "segment_rect": ground(384, 96), "shake_time": 0.0,
                           "trigger_rect": r(384, 560, 96, 16), "zone_require": "landed", "trigger_delay": R_DELAY}),
            ("trap", "Pillar", {"script": "moving_block", "block_rect": r(672, 576, 48, 96), "stone": False,
                                "start_hidden": True, "trigger_rect": r(576, 540, 96, 36), "zone_require": "landed",
                                "steps": [{"to": v(0, -96), "time": 0.15, "transient": True},
                                          {"to": v(-96, -96), "time": PILLAR_SLIDE, "wait": 0.6, "transient": True},
                                          {"to": v(-96, 0), "time": 0.2, "hide": True}]}),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "The pillar pushes you back into the shaft: retreat across, then come back before the floor you stand on goes.",
            "mechanic": "moving_block",
            "tags": ["block", "push", "first_contact", "backtrack", "timing"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 466", "dir r", "hop", "to 588", "dir l", "hop", "dir 0", "wait 26", "to 466", "dir r", "hop", "to 1176"],
        },
    },
    # 003·2 Pit and Pusher — travel left. Nib's centre crossing x 472 drops Pa (364–412) at once and Pb (316–364)
    # 0.15 s later (the pit grows toward the door to 96); a silent 48×48 pusher rises 40 pt behind him at 520 and
    # slides left at 300 pt/s to the pit edge, then sinks. Only a late take-off at the very edge works.
    {
        "spawn": v(1176, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 268), ground(412, 836)],
        "nodes": [
            ("trap", "Pa", {"script": "collapsing_floor", "segment_rect": ground(364, 48), "shake_time": 0.0,
                            "trigger_rect": r(460, 400, 2, 176), "zone_dir": -1}),
            ("trap", "Pb", {"script": "collapsing_floor", "segment_rect": ground(316, 48), "shake_time": 0.0,
                            "fire_with": Path("../Pa"), "chain_delay": 0.15}),
            ("trap", "Pusher", {"script": "moving_block", "block_rect": r(520, 576, 48, 48), "stone": False,
                                "start_hidden": True, "fire_with": Path("../Pa"),
                                "steps": [{"to": v(0, -48), "time": 0.08, "transient": True},
                                          {"to": v(-108, -48), "time": 108.0 / 300.0, "transient": True},
                                          {"to": v(-108, 0), "time": 0.2, "wait": 0.3, "hide": True}]}),
            ("exit", "Exit", {"position": v(120, 576)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "The pit opens ahead and grows, and something rises behind you: never stop, take off at the very edge.",
            "mechanic": "collapsing_floor",
            "tags": ["floor", "drop", "block", "push", "keep_moving", "commit_late"],
            "par": 6.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["to 404", "dir l", "hop", "to 120"],
        },
    },
    # 003·3 One Block, Three Jobs — travel right. One 48×24 block: Nib's first move raises it at 264 and it slides
    # left at 300 pt/s to the shaft edge (hop it at once); his centre passing x 600 sends it charging right at
    # 700 pt/s (jump it); it parks against the 72 pt ledge and is the only step up to the door.
    {
        "spawn": v(180, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(144, 912), ground(1056, 192, 504)],
        "nodes": [
            ("trap", "Block", {"script": "moving_block", "block_rect": r(264, 576, 48, 24), "stone": True,
                               "start_hidden": True, "trigger_rect": r(156, 450, 48, 126), "zone_on_exit": True,
                               "hold_triggers": [r(600, 400, 2, 176)],
                               "steps": [{"to": v(0, -24), "time": 0.06, "transient": True},
                                         {"to": v(-120, -24), "time": 120.0 / 300.0, "transient": True},
                                         {"hold": 0, "to": v(744, -24), "time": 864.0 / 700.0, "lethal": True}]}),
            ("exit", "Exit", {"position": v(1176, 504)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "One block, three jobs: it pushes you back, charges you from behind, then becomes the only step to the door.",
            "mechanic": "moving_block",
            "tags": ["block", "push", "repeat", "reading", "inversion"],
            "par": 8.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["dir r", "hop", "to 760", "dir r", "hop", "to 985", "dir r", "hop", "dir r", "hop", "to 1176"],
        },
    },
    # 003·4 Ride and Dodge — travel right. Within 88 pt of the ledge edge a 96×24 ride rises out of the pit at the
    # edge and rides right at 150 pt/s (top 432), under the exit ledge (bottom 432), which scrapes a rider off.
    # Two 2-tooth clusters hang under roof stubs and drop (0.15 s shake) when the rider enters the 60 pt ahead
    # of them; walking back against the ride lets them fall ahead. Exit: a 24 pt jump onto the ledge.
    {
        "spawn": v(120, 456), "kill_y": KILL_Y, "props": ref_props(456.0),
        "solids": walls() + [ground(48, 240, 456), r(1008, 408, 240, 24), r(480, 0, 48, 240), r(744, 0, 48, 240)],
        "nodes": [
            ("trap", "Ride", {"script": "moving_block", "block_rect": r(288, 552, RIDE_W, 24), "stone": True,
                              "start_hidden": True, "crush": False, "trigger_rect": r(200, 400, 88, 56),
                              "steps": [{"to": v(0, -120), "time": 0.25},
                                        # waypoint at the ledge's edge (same speed): the static reachability
                                        # rides to it and jumps onto the exit ledge from there
                                        {"to": v(720 - RIDE_W, -120), "time": (720 - RIDE_W) / RIDE_SPEED},
                                        {"to": v(960 - RIDE_W, -120), "time": 240.0 / RIDE_SPEED, "transient": True}]}),
            ("trap", "K1", {"script": "falling_block", "style": 1, "block_rect": r(480, 240, 48, 24),
                            "land_y": 800.0, "trigger_rect": r(420, 300, 60, 132), "shake_time": 0.15, "fall_gravity": CLUSTER_G,
                            "solid_after": False}),
            ("trap", "K2", {"script": "falling_block", "style": 1, "block_rect": r(744, 240, 48, 24),
                            "land_y": 800.0, "trigger_rect": r(684, 300, 60, 132), "shake_time": 0.15, "fall_gravity": CLUSTER_G,
                            "solid_after": False}),
            ("exit", "Exit", {"position": v(1176, 408)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Ride across, step back against the ride when a cluster drops, and jump off before the ledge scrapes you.",
            "mechanic": "moving_block",
            "tags": ["block", "carry", "reading", "timing", "commit_late"],
            "par": 9.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 260", "dir r", "hop", "dir 0", "wait 6", "dir l", "wait 7", "dir 0", "wait 30", "dir r",
                         "wait 10", "dir 0", "wait 50", "dir l", "wait 7", "dir 0", "wait 110", "dir r", "hop", "to 1176"],
        },
    },
    # 003·5 Closing Wall — travel left. A full-height wall starts 0.3 s after the first move and slides left at
    # 300 pt/s, stopping with its face at 432 (a 48 pt strip 384–432 before the shaft). A jump pressed on the
    # strip raises a 48×96 pillar on the landing (240–288, no dust) that sinks 0.6 s later for good.
    {
        "spawn": v(1100, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 240), ground(384, 864)],
        "nodes": [
            spikes_up("Sp", 720, 576, 2),
            ("trap", "Wall", {"script": "moving_block", "block_rect": r(WALL_FROM, 0, 48, 576), "stone": False,
                              "trigger_rect": r(1076, 450, 48, 126), "zone_on_exit": True, "trigger_delay": 0.3,
                              "steps": [{"to": v(WALL_TO - WALL_FROM, 0), "time": (WALL_FROM - WALL_TO) / WALL_SPEED}]}),
            ("trap", "Pillar", {"script": "moving_block", "block_rect": r(240, 576, 48, 96), "stone": False,
                                "start_hidden": True, "trigger_rect": r(384, 500, 48, 76), "zone_require": "jump",
                                "steps": [{"to": v(0, -96), "time": 0.1, "transient": True},
                                          {"to": v(0, 0), "time": 0.15, "wait": PILLAR5_HOLD, "hide": True}]}),
            ("exit", "Exit", {"position": v(120, 576)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Outrun the wall, jump the spikes, then stop on the strip: the landing answers your jump, so bait it first.",
            "mechanic": "moving_block",
            "tags": ["block", "crush", "keep_moving", "bait", "stop_and_look", "finale"],
            "par": 8.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 790", "dir l", "hop", "to 410", "dir 0", "grounded", "hop", "dir 0", "wait 50",
                         "dir l", "hop", "to 120"],
        },
    },
]
