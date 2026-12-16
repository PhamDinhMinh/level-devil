# Level 010 · Door Games (D5–D6). Phase 4.2 Batch 02, Design Gate approved 2026-12-15.
# Mapping: docs/BATCH_02_STAGE_MAPPING.md "Level 010" (RETAINED 19 / ADDED 11); Pencil board 60.10.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn.
# The door is the trap: every door, real or fake, is the official door art.

LEVEL = {
    "name": "Door Games",
    "reference": "reference L10",
    "goal": "The door lies: it runs, it hides, it fakes itself, and at last it follows you.",
    "tags": ["exit", "fake", "relocate", "sequence"],
}

KILL_Y = 780.0
NO_ZONE = r(0, 0, 0, 0)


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


def spring(name, x, y, steps=None, **kw):
    props = {"script": "spring_trap", "pad_pos": v(x, y)}
    if steps:
        props["steps"] = steps
    props.update(kw)
    return ("trap", name, props)


def zone(x):
    """A door zone: a 24 pt line across the floor corridor at x."""
    return r(x, 480, 24, 96)


# ---- 010·1 retreat: anchors 600 → 840 → 1080 (slides), a dip to 192, a last hop to the wall ------
A1 = [600.0, 840.0, 1080.0]


# ---- 010·2 stepping pads: pitch 168, 72 pt stone pads with 96 pt gaps over a spike field -----------
PAD_X = [384.0 + 168.0 * k for k in range(5)]          # P1..P5 left edges: 384 552 720 888 1056
PAD_TOP = 552.0      # the pads stand in the field, 24 pt tall
WAVE = 0.62                                            # s between pads (plan 0.45 cannot be run: 168 pt ≥ 0.69 s)
SINK = [round(0.3 + (4 - k) * WAVE, 2) for k in range(5)]   # wave P5 → P1 after the landing on P5


def pad_top(k):
    return r(PAD_X[k], PAD_TOP - 12.0, 72, 12)


def pad(k):
    """P(k+1): appears on P(k)'s landing (P1 is there from the start), waits for the landing on P5,
    then sinks into the field in the wave; standing on it 1.0 s at a stretch sinks it at once (A1)."""
    sink = {"to": v(0, 24), "time": 0.4, "hide": True}
    props = {"block_rect": r(PAD_X[k], PAD_TOP, 72, 24), "stand_time": 1.0, "behind_terrain": True,
             "switch_steps": [dict(sink)]}
    wave = dict(sink, wait=SINK[k])
    if k == 0:
        props.update(trigger_rect=pad_top(4), zone_require="landed", steps=[wave])
    else:
        props.update(start_hidden=True, trigger_rect=pad_top(k - 1), zone_require="landed",
                     hold_triggers=[pad_top(4)], hold_require="landed",
                     steps=[{"to": v(0, 0), "time": 0.01}, dict(wave, hold=0)])
    props["script"] = "moving_block"
    return ("trap", "P%d" % (k + 1), props)



# ---- 010·4 decoy: the stem slides 300 + 300 pt with a 0.4 s pause, holds, then sinks ---------------
DECOY_SEG = 2.1
DECOY_HOLD = 0.15     # bounces come every 0.8 s: the 6th (4.8 s) is the last; the 7th finds no door
DECOY_END = 0.25 + DECOY_SEG + 0.4 + DECOY_SEG + DECOY_HOLD + 0.5    # the pad hides with the sunk stem

STAGES = [
    # 010·1 Retreat — R1 near the door it slides 240 pt away and spikes pop where it stood; R2 again;
    # R3 after each set, spikes pop under the landing 0.2 s later (land, jump); R4 the door sinks and
    # comes up by the start; R5 a spike pair creeps after Nib on the way back; A1 the returned door
    # retreats once more to the wall over new spikes; A2 the creeper runs 260 pt/s after 0.6 s.
    {
        "spawn": v(300, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [ground(48, 1200, 576)],
        "nodes": [
            ("trap", "Door", {"script": "moving_exit",
                              "anchors": [v(600, 576), v(840, 576), v(1080, 576), v(192, 576), v(96, 576)],
                              "triggers": [zone(528), zone(768), zone(1008), zone(240)],
                              "hop_arcs": [0.0, 0.0, -300.0, 0.0], "hop_times": [0.35, 0.35, 0.4, 0.25]}),
            # 2-tooth sets (48 pt): 3 teeth left a ≈ 4 f take-off (105 pt reach − 72 − hurtbox), under D5's 6 f
            pop_spikes("SetA", 576, 576, 2, trigger_rect=zone(528)),
            pop_spikes("LandA", 696, 576, 2, trigger_rect=r(624, 552, 72, 24), zone_require="landed",
                       trigger_delay=0.2),
            pop_spikes("SetB", 816, 576, 2, trigger_rect=zone(768)),
            pop_spikes("LandB", 936, 576, 2, trigger_rect=r(864, 552, 72, 24), zone_require="landed",
                       trigger_delay=0.2),
            pop_spikes("SetW", 168, 576, 2, trigger_rect=zone(240)),
            ("trap", "Creeper", {"script": "sliding_hazard", "spikes_pos": v(1128, 561), "count": 2,
                                 "tall": True, "visual_hazard": True, "offset": v(-888, 0),
                                 "move_time": round(888.0 / 260.0, 3), "linear": True,
                                 "trigger_rect": zone(1008), "trigger_delay": 0.6}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Jump every set the door leaves behind, never stop after a landing, and outrun the creeper back.",
            "mechanic": "moving_exit",
            "tags": ["exit", "relocate", "spikes", "hidden", "chase", "keep_moving", "backtrack", "first_contact"],
            "par": 9.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["dir r", "to 543", "jump 20", "aim 648", "dir r", "to 664", "jump 20", "aim 766",
                         "dir r", "to 784", "jump 20", "aim 880", "dir r", "to 900", "jump 20", "aim 1030",
                         "dir r", "to 1040", "dir l", "to 1016", "jump 20", "aim 912", "dir l", "to 894", "jump 20", "aim 792",
                         "dir l", "to 772", "jump 20", "aim 672", "dir l", "to 652", "jump 20", "aim 540",
                         "dir l", "to 262", "jump 20", "aim 140", "dir l", "to 96"],
        },
        "name": "Retreat",
        "map": [
            ("R1", "On approach the door slides away; spikes pop where it stood", ["Door", "SetA"], "RETAINED"),
            ("R2", "The same happens a second time", ["Door", "SetB"], "RETAINED"),
            ("R3", "Jumping toward the door pops spikes where Nib lands (land, jump)", ["LandA", "LandB"], "RETAINED"),
            ("R4", "The door sinks and comes up by the spawn", ["Door"], "RETAINED"),
            ("R5", "A spike pair creeps after Nib on the way back", ["Creeper"], "RETAINED"),
            ("A1", "The returned door retreats once more to the wall (x 96) over new spikes SetW", ["Door", "SetW"], "ADDED"),
            ("A2", "The creeper runs 260 pt/s after 0.6 s: any hesitation is caught", ["Creeper"], "ADDED"),
        ],
        "wrong": [
            ("held run right", ["dir r", "to 1200"], ["SetA"]),
            ("walk on after the first landing", ["dir r", "to 543", "jump 20", "aim 648", "dir r", "to 800"],
             ["LandA"]),
            ("30 f pause before the way back", ["dir r", "to 543", "jump 20", "aim 648", "dir r", "to 664", "jump 20",
                                                "aim 766", "dir r", "to 784", "jump 20", "aim 880", "dir r", "to 900",
                                                "jump 20", "aim 1030", "dir r", "to 1040", "dir 0", "wait 30",
                                                "dir l", "to 1016", "jump 20", "aim 912", "dir l", "to 894",
                                                "jump 20", "aim 792", "dir l", "to 772", "jump 20", "aim 672",
                                                "dir l", "to 652", "jump 20", "aim 540", "dir l", "to 96"],
             ["Creeper"]),
            ("walk straight into the returned door", ["dir r", "to 543", "jump 20", "aim 648", "dir r", "to 664",
                                                      "jump 20", "aim 766", "dir r", "to 784", "jump 20", "aim 880",
                                                      "dir r", "to 900", "jump 20", "aim 1030", "dir r", "to 1040",
                                                      "dir l", "to 1016", "jump 20", "aim 912", "dir l", "to 894",
                                                      "jump 20", "aim 792", "dir l", "to 772", "jump 20", "aim 672",
                                                      "dir l", "to 652", "jump 20", "aim 540", "dir l", "to 96"],
             ["SetW"]),
        ],
        "why": "One more retreat than the reference, and the way back is timed by a creeper faster than Nib.",
        "decisions": [
            "Review: back-path strips merged into 120 pt → anchors 600 → 840 → 1080, 48 pt landing spikes LANDED + 0.2 s",
            "Implementation: 3-tooth sets left ≈ 4 f take-off (< D5 6 f) → 2-tooth sets, 72 pt islands, narrowest 7 f",
        ],
    },
    # 010·2 Stepping Pads — R1 a spike field with one pad; R2 each landing shows the next pad (pitch
    # 168); A1 a pad stood on for 1.0 s without a break sinks; R3 the far door goes on P5's landing and
    # comes up by the start; R4 the pads sink P5 → P1 from +0.3 s, 0.45 s apart; A2 spikes pop at the
    # safe floor's edge 0.25 s after the landing back.
    {
        "spawn": v(150, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [ground(48, 240, 576), ground(288, 888, 576), ground(1176, 72, 576)],
        "nodes": [spikes_up("Field", 324, 576, 35)] + [pad(k) for k in range(5)] + [
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(1212, 576), v(96, 576)],
                              "triggers": [pad_top(4)], "zone_require": "landed",
                              "hop_arcs": [-300.0], "hop_times": [0.6]}),
            pop_spikes("Edge", 240, 576, 2, trigger_rect=r(240, 528, 72, 48), zone_require="landed",
                       trigger_delay=0.25, armed_by=Path("../Door")),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Hop out on each new pad without stopping, then hop straight back as the pads sink.",
            "mechanic": "moving_block",
            "tags": ["exit", "relocate", "platform", "drop", "keep_moving", "backtrack", "hidden", "timing"],
            "par": 10.0, "deaths": (2, 4),
            "naive_dies": False,   # the door's last place is by the start: a held run toward it waits at the wall
            "solution": ["dir r", "to 296", "jump 20", "aim 410", "dir r", "to 450", "jump 20", "aim 578",
                         "dir r", "to 618", "jump 20", "aim 746", "dir r", "to 786", "jump 20", "aim 914",
                         "dir r", "to 954", "jump 20", "aim 1080", "dir l", "to 1064", "jump 20",
                         "aim 920", "dir l", "to 896", "jump 20", "aim 752", "dir l", "to 728", "jump 20",
                         "aim 584", "dir l", "to 560", "jump 20", "aim 416", "dir l", "to 392", "jump 20",
                         "aim 250", "dir l", "to 96"],
        },
        "name": "Stepping Pads",
        "map": [
            ("R1", "A spike field with one pad", ["Field", "P1"], "RETAINED"),
            ("R2", "Each landing shows the next pad further from the door (pitch 168, gaps 96)",
             ["P2", "P3", "P4", "P5"], "RETAINED"),
            ("A1", "A pad stood on for 1.0 s without a break sinks (stand_time); leaving resets it",
             ["P1", "P2", "P3", "P4", "P5"], "ADDED"),
            ("R3", "At the end the far door goes and the real door appears back on the safe floor", ["Door"],
             "RETAINED"),
            ("R4", "The pads sink into the spikes in order (P5 → P1); hop back quickly",
             ["P1", "P2", "P3", "P4", "P5"], "RETAINED"),
            ("A2", "Spikes pop at the safe floor's edge 0.25 s after the landing back (Edge)", ["Edge"], "ADDED"),
        ],
        "wrong": [
            ("1.0 s stand on P1", ["dir r", "to 296", "jump 20", "aim 410", "dir 0", "wait 70", "dir r", "to 450",
                                   "jump 20", "aim 578"], ["P1"]),
            ("50 f pause on P2, then the way back", ["dir r", "to 296", "jump 20", "aim 410", "dir r", "to 450",
                                                     "jump 20", "aim 578", "dir 0", "wait 50", "dir r", "to 618",
                                                     "jump 20", "aim 746", "dir r", "to 786", "jump 20", "aim 914",
                                                     "dir r", "to 954", "jump 20", "aim 1080", "dir l", "to 1064",
                                                     "jump 20", "aim 920", "dir l", "to 896", "jump 20", "aim 752",
                                                     "dir l", "to 728", "jump 20", "aim 584", "dir l", "to 560",
                                                     "jump 20", "aim 416", "dir l", "to 392", "jump 20", "aim 250",
                                                     "dir l", "to 96"], ["P2"]),
            ("12 f pause on P5", ["dir r", "to 296", "jump 20", "aim 410", "dir r", "to 450", "jump 20", "aim 578",
                                  "dir r", "to 618", "jump 20", "aim 746", "dir r", "to 786", "jump 20", "aim 914",
                                  "dir r", "to 954", "jump 20", "aim 1080", "dir 0", "wait 12", "dir l", "to 1064",
                                  "jump 20", "aim 920", "dir l", "to 896", "jump 20", "aim 752", "dir l", "to 728",
                                  "jump 20", "aim 584", "dir l", "to 560", "jump 20", "aim 416", "dir l", "to 392",
                                  "jump 20", "aim 250", "dir l", "to 96"], ["P5", "Door"]),
            ("stop on the safe floor after the return", ["dir r", "to 296", "jump 20", "aim 410", "dir r", "to 450",
                                                         "jump 20", "aim 578", "dir r", "to 618", "jump 20",
                                                         "aim 746", "dir r", "to 786", "jump 20", "aim 914", "dir r",
                                                         "to 954", "jump 20", "aim 1080", "dir l", "to 1064",
                                                         "jump 20", "aim 920", "dir l", "to 896", "jump 20",
                                                         "aim 752", "dir l", "to 728", "jump 20", "aim 584", "dir l",
                                                         "to 560", "jump 20", "aim 416", "dir l", "to 392", "jump 20",
                                                         "aim 250", "dir 0", "wait 60"], ["Edge"]),
            ("run on past P5", ["dir r", "to 296", "jump 20", "aim 410", "dir r", "to 450", "jump 20", "aim 578",
                                "dir r", "to 618", "jump 20", "aim 746", "dir r", "to 786", "jump 20", "aim 914",
                                "dir r", "to 954", "jump 20", "aim 1080", "dir r", "to 1200"], ["P5"]),
        ],
        "why": "The outward trip allows no pause (a 1.0 s stand sinks the pad), and the landing back is not safe.",
        "decisions": [
            "Review: 'sink 1.0 s after landing' removed the pads before the return → stand timer 1.0 s, leaving resets it",
            "Implementation: 0.45 s per pad needs 373 pt/s (Nib 244) → wave 0.62 s per pad, pitch and gaps kept",
            "Implementation: a pad 28 pt above the floor was out of reach → pads stand in the field (top 552), field from x 324",
        ],
    },
    # 010·3 Zigzag — R1 a descending corridor (floors y 192 / 384 / 576, 144 pt clear), drops at the right
    # then the left; A1 a terrain chunk of floor 1 falls 0.35 s after Nib passes under it; A2 the landing
    # at the bottom crumbles 0.3 s after the landing; R2 the door slides toward the spike bed at 150 pt/s
    # (open while it slides: catch it); R3 a bump pops in front of Nib; A3 a second bump 0.3 s after the
    # landing past the first.
    {
        "spawn": v(96, 192), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [r(48, 192, 576, 48), r(720, 192, 432, 48), r(144, 384, 1104, 48),
                             r(144, 432, 24, 96), ground(144, 1104, 576)],   # lip: the drop lands on Land
        "nodes": [
            spikes_up("Bed", 1080, 576, 7),
            ("trap", "Chunk", {"script": "falling_block", "block_rect": r(624, 192, 96, 48), "land_y": 384.0,
                               "trigger_rect": r(624, 288, 96, 96), "zone_require": "grounded",
                               "shake_time": 0.0, "trigger_delay": 0.35, "solid_after": True,
                               "stone": False}),
            crumble("Land", r(48, 576, 96, 144), 0.3, trigger_rect=r(48, 552, 96, 24),
                    zone_require="landed"),
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(600, 576), v(1104, 576)],
                              "triggers": [zone(360)], "hop_arcs": [0.0], "hop_times": [round(504.0 / 150.0, 2)],
                              "hop_open": [True]}),
            pop_spikes("Bump", 456, 576, 2, trigger_rect=zone(360)),
            pop_spikes("Bump2", 720, 576, 2, trigger_rect=r(504, 552, 120, 24), zone_require="landed",
                       trigger_delay=0.3, armed_by=Path("../Bump")),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Run the zigzag without stopping, jump both bumps and catch the door before the spikes.",
            "mechanic": "moving_exit",
            "tags": ["exit", "relocate", "chase", "ceiling", "drop", "floor", "spikes", "hidden", "keep_moving"],
            "par": 15.0, "deaths": (2, 4),
            "naive_dies": False,   # a held run stands at the right wall of floor 2 (no death, no exit)
            "solution": ["dir r", "to 1200", "dir l", "to 128", "dir r", "to 436", "jump 20", "grounded",
                         "to 700", "jump 20", "grounded", "to 1060"],
        },
        "name": "Zigzag",
        "map": [
            ("R1", "A descending zigzag corridor (floors y 192 / 384 / 576, drops right then left)", ["@terrain"],
             "RETAINED"),
            ("A1", "A terrain chunk of floor 1 falls 0.35 s after Nib passes under it", ["Chunk"], "ADDED"),
            ("A2", "The landing at the bottom crumbles 0.3 s after the landing (terrain lip keeps the drop on it)",
             ["Land", "@terrain"], "ADDED"),
            ("R2", "At the bottom the door slides toward a spike bed as Nib approaches (open while it slides)",
             ["Door", "Bed"], "RETAINED"),
            ("R3", "A spike bump pops up in front of Nib; jump it and catch the door", ["Bump"], "RETAINED"),
            ("A3", "A second bump at x 720, 0.3 s after the landing past the first", ["Bump2"], "ADDED"),
        ],
        "wrong": [
            ("20 f pause under the chunk", ["dir r", "to 1200", "dir l", "to 672", "dir 0", "wait 20", "dir l",
                                            "to 128"], ["Chunk"]),
            ("24 f pause on the landing", ["dir r", "to 1200", "dir l", "to 128", "grounded", "dir 0", "wait 24",
                                           "dir r", "to 300"], ["Land"]),
            ("held run into the first bump", ["dir r", "to 1200", "dir l", "to 128", "dir r", "to 1000"], ["Bump"]),
            ("no jump at the second bump", ["dir r", "to 1200", "dir l", "to 128", "dir r", "to 436", "jump 20",
                                            "grounded", "to 900"], ["Bump2"]),
            ("40 f pause before the bumps loses the door", ["dir r", "to 1200", "dir l", "to 128", "dir r", "to 400",
                                                            "dir 0", "wait 40", "dir r", "to 436", "jump 20",
                                                            "grounded", "to 700", "jump 20", "grounded", "to 1200"],
             ["Door", "Bump"]),
        ],
        "why": "The reference (D3) had the most room: three added beats (chunk, crumbling landing, second bump), no new mechanic.",
        "decisions": [
            "Review: the second bump at x 648 popped ≈ 35 pt ahead (≈ 5 f) → x 720 (≈ 24 f)",
            "Implementation: steering right during the drop landed past Land (skip) → terrain lip x 144–168 under floor 2",
            "Implementation: MovingExit closed the door during a hop → hop_open (the sliding door can be caught)",
        ],
    },
    # 010·4 Decoy — R1 no floor (a spike pit); R2 a door on a stone stem is a decoy: contact bounces Nib
    # and starts it sliding toward the ledge (x 288 → 888); A1 a 0.4 s pause halfway; R3 at the end the
    # real door comes up on the ledge and the decoy sinks; A2 the lip crumbles 0.2 s after the landing.
    {
        "spawn": v(96, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [ground(48, 144, 576), ground(192, 864, 624), ground(1104, 144, 576)],
        "nodes": [
            spikes_up("Pit", 192, 624, 36),
            block("Stem", r(276, 588, 24, 36), [
                {"to": v(300, 0), "time": DECOY_SEG},
                {"wait": 0.4, "to": v(600, 0), "time": DECOY_SEG},
                {"wait": DECOY_HOLD, "to": v(600, 96), "time": 0.5, "hide": True}],
                fire_with=Path("../Decoy"), chain_delay=0.25, crush=False, behind_terrain=True),
            spring("Decoy", 288, 588, [{"on": "bounce", "wait": DECOY_END, "hide": True}], look=1,
                   ride=Path("../Stem")),
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(1176, 720), v(1176, 576)], "triggers": [],
                              "hop_arcs": [0.0], "hop_times": [0.3], "fire_with": Path("../Stem"),
                              "fire_signal": Sn("step_started"), "fire_count": 3}),
            crumble("Lip", r(1056, 576, 48, 144), 0.2, trigger_rect=r(1056, 552, 48, 24),
                    zone_require="landed"),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Ride the decoy door by bouncing on it, re-time at its pause, and leap to the ledge as it sinks.",
            "mechanic": "spring_trap",
            "tags": ["exit", "fake", "spring", "launch", "timing", "floor", "drop", "keep_moving"],
            "par": 9.0, "deaths": (3, 6), "naive_dies": True,
            "solution": ["dir r", "to 186", "jump 20", "aim 288", "aim 361", "aim 470", "aim 578", "aim 629",
                         "aim 743", "aim 890", "dir r", "to 1176"],
        },
        "name": "Decoy",
        "map": [
            ("R1", "A room with no floor (spike pit x 192–1056)", ["Pit"], "RETAINED"),
            ("R2", "A door on a floating stem is a decoy: contact bounces Nib and starts it sliding to the ledge",
             ["Decoy", "Stem"], "RETAINED"),
            ("R3", "At the end of the slide the real door appears on the ledge and the decoy falls",
             ["Door", "Stem", "Decoy"], "RETAINED"),
            ("A1", "A 0.4 s pause half-way splits the slide: re-time the bounce rhythm once", ["Stem"], "ADDED"),
            ("A2", "The lip (terrain look) crumbles 0.2 s after the landing: keep running", ["Lip"], "ADDED"),
        ],
        "wrong": [
            ("walk off the start ledge", ["dir r", "to 600"], []),
            ("pause on the lip", ["dir r", "to 186", "jump 20", "aim 288", "aim 361", "aim 470", "aim 578", "aim 629",
                                  "aim 743", "aim 890", "dir r", "to 1070", "dir 0", "grounded", "wait 40"],
             ["Lip"]),
            ("wait for a 7th bounce", ["dir r", "to 186", "jump 20", "aim 288", "aim 361", "aim 470", "aim 578",
                                       "aim 629", "aim 743", "aim 881", "aim 885", "aim 890", "dir r", "to 1176"],
             ["Decoy", "Stem"]),
        ],
        "why": "The bounce rhythm breaks once at the pause, and the landing must be deep (the lip crumbles).",
        "decisions": [
            "Review: the jump to the decoy at x 336 needed exactly 105 pt → decoy at x 288 (slide 288 → 888)",
            "Implementation: the 7th bounce came after the slide → decoy holds 0.15 s at x 888 and sinks; leap from the 6th",
            "Implementation: a door top 48 pt above the start ledge was out of reach → pit floor y 624, decoy top 540",
        ],
    },
    # 010·5 Puppet Door — R1 Nib is walled in a 96 pt pocket; R2 the door copies Nib's input; R3 the door's
    # hazards: a gap at the far edge, a bump (2 spikes) mid-way and a lid that opens near Nib; A1 the door
    # is 1.25× Nib's speed; A2 two spikes pop 0.3 s after the door clears the bump; R4 the door drops
    # into the pocket onto Nib.
    {
        "spawn": v(96, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [ground(48, 120, 576), ground(168, 48, 480), ground(312, 888, 480)],
        "nodes": [
            spikes_up("Bump", 672, 480, 2),
            crumble("PitLid", r(216, 480, 96, 240), 0.2, trigger_rect=NO_ZONE,
                    fire_with=Path("../Door"), fire_signal=Sn("passed"), fire_count=2),
            pop_spikes("Late", 456, 480, 2, trigger_rect=NO_ZONE, fire_with=Path("../Door"),
                       fire_signal=Sn("passed"), fire_count=1, chain_delay=0.3),
            ("trap", "Door", {"script": "puppet_door", "door_feet": v(1176, 480), "start_active": True,
                              "speed_k": 1.25, "kill_y": 700.0, "marks": [656.0, 528.0]}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "The door copies you: steer it left over the bump, the late spikes and the pit into your pocket.",
            "mechanic": "puppet_door",
            "tags": ["exit", "puppet", "controls", "spikes", "hidden", "floor", "drop", "timing", "finale"],
            "par": 6.0, "deaths": (3, 6), "naive_dies": True,
            # door jumps at f82 (bump, window ≈ f78–86), f126 (late spikes, f121–132), f172 (pit, f168–176)
            "solution": ["dir l", "wait 82", "jump 20", "wait 24", "jump 20", "wait 26", "jump 20", "wait 120",
                         "clear"],
        },
        "name": "Puppet Door",
        "map": [
            ("R1", "Nib is walled in at one end of the platform (pocket x 48–168, 96 deep)", ["@terrain", "@spawn"],
             "RETAINED"),
            ("R2", "The door copies Nib's input (left, right, jump)", ["Door"], "RETAINED"),
            ("R3", "Door hazards: a gap at the far edge, a spike bump mid-way and a pit that opens near Nib",
             ["@terrain", "Bump", "PitLid"], "RETAINED"),
            ("A1", "The door moves at 1.25× Nib's speed (speed_k): every door jump comes a fifth sooner", ["Door"],
             "ADDED"),
            ("A2", "Two spikes pop at x 456, 0.3 s after the door clears the bump: a third door jump", ["Late"],
             "ADDED"),
            ("R4", "Steer the door to Nib: it drops 96 pt into the pocket", ["Door", "@exit"], "RETAINED"),
        ],
        # wrong routes end a few frames after the door breaks: a `wait` runs on through the respawn
        "wrong": [
            ("hold right: the door walks into the gap", ["dir r", "wait 44"], ["Door"]),
            ("no jump at the bump", ["dir l", "wait 96"], ["Door"]),
            ("no jump at the late spikes", ["dir l", "wait 82", "jump 20", "wait 37"], ["Late"]),
            ("jump before the late spikes pop", ["dir l", "wait 82", "jump 20", "wait 12", "jump 20", "wait 12"],
             ["Late"]),
            ("no jump at the pit", ["dir l", "wait 82", "jump 20", "wait 24", "jump 20", "wait 64"], ["PitLid"]),
        ],
        "why": "A faster door (1.25×) and one more hazard on the same idea, with no second phase.",
        "decisions": [
            "Implementation: PitLid and Late followed Nib, not the door → PuppetDoor marks (x 656, x 528)",
            "Implementation: start_active left the door TRIGGERED after a reset → BEFORE until the first input",
        ],
    },
]
