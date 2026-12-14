# Level 002 · Reactive Spikes (D3–D5). R2.1 redesign, Pencil board 50 column "Level 002" (cards 002·1–002·5),
# docs/WORLD_01_BATCH_01_REDESIGN_REPORT.md §5. Reference-room world coords (room 1296 × 720, view x 8–1288),
# P-S2, Sunset Mint. Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down.
# Every spike row is the 15 pt tall tooth with a tooth-shaped hazard; no tells, no memory marks.

LEVEL = {
    "goal": "Spikes read what you do: a jump, a stop, a fall, a landing or a door, and answer it.",
    "tags": ["spikes", "reactive", "bait", "reading", "chase"],
}

KILL_Y = 780.0


def slide(name, x, base, n, offset, time, zone=None, require="any", **kw):
    """A visible tall spike row on `base` that slides to a fixed offset when its zone fires."""
    props = {"script": "sliding_hazard", "spikes_pos": v(x, base - 15.0), "count": n, "tall": True,
             "visual_hazard": True, "offset": offset, "move_time": time, "zone_require": require}
    if zone is not None:
        props["trigger_rect"] = zone
    props.update(kw)
    return ("trap", name, props)


def sprout(name, x, base, n, **kw):
    """Tall hidden teeth that rise out of a surface and stay up (the climb wave, the fake door)."""
    props = {"script": "hidden_spikes", "spikes_pos": v(x, base - 15.0), "count": n, "tall": True,
             "visual_hazard": True, "up_time": 0.0, "pop_time": 0.08}
    props.update(kw)
    return ("trap", name, props)


# 002·4 climb wave: sprout times (s after Nib leaves Start). Tuned on the bot (R3): the non-stop route
# with the forced block wait leaves each surface >= 7 f (the D4 floor) before it sprouts.
WAVE_24 = [
    # name, x, base, teeth, delay (s after Nib's body leaves Start)
    ("WStart", 48, 240, 8, 0.6),
    ("WS1", 240, 336, 4, 0.80),
    ("WS2", 336, 432, 4, 1.10),
    ("WVa", 432, 576, 6, 1.50),
    ("WVb", 576, 576, 6, 2.00),
    ("WC1", 720, 528, 4, 2.65),
    ("WC2", 816, 480, 4, 3.89),
    ("WC3", 912, 432, 2, 4.45),
    ("WBlock", 960, 384, 2, 4.97),
    ("WC4", 1008, 336, 4, 5.49),
]

TIDE_FROM = 800.0
TIDE_SPEED = 360.0
WAVE2_SPEED = 250.0

STAGES = [
    # 002·1 Jump Bait — travel right. R0 static punishes a slow step off the ledge; R1 slides +72 onto the
    # running-jump landing when jump is pressed in Z1; R2 slides −48 under a STANDING hop (|vx| < 60) near it,
    # so the bait hop learned on R1 kills on R2; a running jump crosses R2.
    {
        "spawn": v(120, 432), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 192, 432), ground(240, 1008)],
        "nodes": [
            spikes_up("R0", 264, 576, 2),
            slide("R1", 528, 576, 2, v(72, 0), 0.12, zone=r(408, 500, 120, 76), require="jump"),
            slide("R2", 840, 576, 2, v(-48, 0), 0.12, zone=r(768, 500, 72, 76), require="jump",
                  zone_max_speed=60.0),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "A jump sets the row off: bait it with a hop, cross where it stopped, then do not bait the next one.",
            "mechanic": "sliding_hazard",
            "tags": ["spikes", "reactive", "first_contact", "bait", "inversion"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 420", "hop", "to 565", "hop", "to 805", "hop", "to 1176"],
        },
    },
    # 002·2 Three Minds — travel left in a tunnel with 90 pt clear height (every jump ≈ 86 pt). A slides +24
    # toward a Nib within 40; B creeps −24 away from a grounded Nib within 72 and pounces −96 onto the landing
    # when jump is pressed within 120; C is honest.
    {
        "spawn": v(1176, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 1200), r(192, 0, 864, 486)],
        "nodes": [
            slide("A", 888, 576, 1, v(24, 0), 0.08, zone=r(912, 486, 40, 90)),
            slide("B", 648, 576, 1, v(-24, 0), 0.12, zone=r(672, 500, 72, 76), require="grounded",
                  stage2_offset=v(-60, 0), stage2_trigger=r(672, 500, 120, 76), stage2_require="jump",
                  stage2_time=0.12),
            spikes_up("C", 408, 576, 1),
            ("exit", "Exit", {"position": v(110, 576)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Three identical spikes, three minds, under a roof that shortens every jump: read each before you jump it.",
            "mechanic": "sliding_hazard",
            "tags": ["spikes", "reactive", "repeat", "reading", "low_ceiling"],
            "par": 9.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 960", "hop 10", "to 750", "hop 10", "to 640", "hop 10", "to 470", "hop 10", "to 110"],
        },
    },
    # 002·3 Pick a Shaft — spawn between two shafts on a 198 pt deck. SL (clean) pops hidden teeth under the
    # fall (steer right to live); SR's visible teeth slide +96 away and duck into the floor (R3: a running drop lands at x ≈ 960, on their
    # new spot, so they are gone 0.25 s after the trigger, before the landing at 0.45 s) as Nib drops in. The first landing raises a
    # crawler by the real door (left) that crawls right at CRAWL pt/s under the 90 pt roof; the near door is fake.
    {
        "spawn": v(624, 288), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [r(48, 288, 240, 198), r(384, 288, 480, 198), r(960, 288, 288, 198), ground(48, 1200)],
        "nodes": [
            sprout("SL", 288, 576, 2, trigger_rect=r(288, 400, 96, 86)),
            slide("SR", 864, 576, 4, v(96, 0), 0.15, zone=r(864, 300, 96, 40), hide_at_end=True, rise_time=0.1),
            slide("Crawler", 144, 576, 2, v(1056, 0), 1056.0 / 160.0, zone=r(48, 560, 1200, 16), require="landed",
                  start_hidden=True, rise_time=0.1, linear=True, hide_at_end=True),
            sprout("FakeSpikes", 1152, 576, 2, trigger_delay=0.2),
            ("trap", "FakeDoor", {"script": "fake_exit", "door_pos": v(1176, 576),
                                  "trigger_rect": r(1161, 528, 30, 48), "spikes_path": Path("../FakeSpikes")}),
            ("exit", "Exit", {"position": v(96, 576)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "The clean shaft is the trap and the spiked one the bluff; below, jump the crawler and take the far door.",
            "mechanic": "sliding_hazard",
            "tags": ["spikes", "reactive", "disguise", "fake_exit", "vertical", "reading", "chase"],
            "par": 9.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 900", "grounded", "to 530", "hop 12", "to 96"],
        },
    },
    # 002·4 Climb Chase — the wave sprouts surface by surface, starting 0.6 s after Nib leaves Start; the climb
    # needs the block that falls (no shake, 0.3 s) from the roof onto C3 when Nib lands on C2: one forced stop.
    {
        "spawn": v(120, 240), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 192, 240), ground(240, 96, 336), ground(336, 96, 432), ground(432, 288),
                             ground(720, 96, 528), ground(816, 96, 480), ground(912, 96, 432), ground(1008, 96, 336),
                             ground(1104, 144, 288), r(912, 0, 192, 144)],
        "nodes": [
            sprout(WAVE_24[0][0], WAVE_24[0][1], WAVE_24[0][2], WAVE_24[0][3], trigger_rect=r(48, 0, 192, 240),
                   zone_on_exit=True, trigger_delay=WAVE_24[0][4]),
        ] + [
            sprout(n, x, b, k, fire_with=Path("../" + WAVE_24[0][0]), chain_delay=d,
                   reveal_on_fire=(n == "WBlock"))
            for (n, x, b, k, d) in WAVE_24[1:]
        ] + [
            ("trap", "Block", {"script": "falling_block", "block_rect": r(960, 144, 48, 48), "land_y": 432.0,
                               "trigger_rect": r(816, 470, 96, 10), "zone_require": "landed",
                               "shake_time": 0.0, "trigger_delay": 0.35, "fall_gravity": 2.0 * 240.0 / (0.3 * 0.3),
                               "solid_after": True, "stone": False}),
            ("exit", "Exit", {"position": v(1200, 288)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Climb ahead of the sprouting spikes, but wait once on the ledge: the block that falls is the only step up.",
            "mechanic": "hidden_spikes",
            "tags": ["spikes", "chain", "chase", "inversion", "vertical", "keep_moving", "commit_late"],
            "par": 7.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 690", "dir r", "hop", "to 775", "dir r", "hop", "dir 0", "wait 50", "dir r", "hop",
                         "dir 0", "grounded", "to 940", "dir r", "hop", "dir r", "hop", "dir r", "hop", "to 1200"],
        },
    },
    # 002·5 Tide — a 72 pt corridor; x >= 432 raises a tide at 800 that slides left at 1.5× run. Two identical
    # 24 pt dips: D2 ahead is the decoy (stays shallow), D1 behind sinks 24 more under Nib. Leaving D1 starts a
    # second row from 240 rightward at about run speed; near the end the door hops onto the step.
    {
        "spawn": v(300, 504), "kill_y": KILL_Y, "props": ref_props(504.0),
        "solids": walls() + [ground(48, 96, 504), ground(240, 240, 504), ground(480, 96, 528), ground(576, 576, 504),
                             ground(1152, 96, 456), r(48, 0, 1056, 432)],
        "nodes": [
            ("trap", "D1", {"script": "moving_block", "block_rect": ground(144, 96, 528), "stone": False,
                            "crush": False, "support_only": True, "trigger_rect": r(144, 504, 96, 24),
                            "zone_require": "grounded", "steps": [{"to": v(0, 24), "time": 0.12}]}),
            slide("Tide", TIDE_FROM, 504, 4, v(48 - TIDE_FROM, 0), (TIDE_FROM - 48) / TIDE_SPEED,
                  zone=r(432, 432, 24, 72), start_hidden=True, rise_time=0.1, linear=True, hide_at_end=True),
            slide("Wave2", 240, 504, 4, v(864, 0), 864.0 / WAVE2_SPEED, zone=r(150, 456, 84, 96),
                  zone_on_exit=True, armed_by=Path("../Tide"), trigger_delay=0.47,
                  start_hidden=True, rise_time=0.1, linear=True, hide_at_end=True),
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(1110, 504), v(1212, 456)],
                              "triggers": [r(984, 432, 120, 72)], "hop_time": 0.35, "arc_height": 24.0}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "The tide is faster than you: hide in the dip behind you, not the one ahead, then outrun the second row.",
            "mechanic": "sliding_hazard",
            "tags": ["spikes", "chase", "disguise", "backtrack", "low_ceiling", "finale", "reading"],
            "par": 12.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 440", "to 190", "grounded", "dir 0", "wait 150", "dir r", "hop", "to 545", "dir r", "hop",
                         "to 1120", "dir r", "hop", "to 1212"],
        },
    },
]
