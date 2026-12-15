# Level 004 · One Object, Multiple Meanings (D3–D6). R2.1 redesign, Pencil board 50 column "Level 004"
# (cards 004·1–004·5), docs/WORLD_01_BATCH_01_REDESIGN_REPORT.md §7. Reference-room world coords (room
# 1296 × 720, view x 8–1288), P-S2, Sunset Mint. Helpers injected by build_batch01.py: ground, walls, ref_props.
# The ember (pickup) is a reward, a marker, a decoy, a bait and finally a bite. Hidden floors never reveal,
# never flash and hide again on every life (R1.3 hint policy).

LEVEL = {
    "goal": "Embers reward, mark hidden floors, lie and finally bite: read what each one means here before trusting it.",
    "tags": ["pickup", "meaning", "hidden", "reveal"],
}

KILL_Y = 780.0
NEVER, VANISH, MOVE = 0, 1, 2          # HiddenPlatform.Reveal.NEVER / Action.VANISH / Action.MOVE
COLLECT, HAZARD = 0, 1                 # Pickup.Kind
P_MOVE, P_DRIFT = 5, 4                 # Pickup.OnFire.MOVE / DRIFT


def ember(name, x, y, **kw):
    props = {"script": "pickup", "pos": v(x, y)}
    props.update(kw)
    return ("trap", name, props)


def hidden(name, rect, **kw):
    """An invisible solid that never reveals itself (no blink when it goes)."""
    props = {"script": "hidden_platform", "platform_rect": rect, "reveal": NEVER, "blink_count": 0}
    props.update(kw)
    return ("trap", name, props)


def drop(name, x, w, zone, require="grounded", **kw):
    props = {"script": "collapsing_floor", "segment_rect": ground(x, w), "trigger_rect": zone,
             "zone_require": require, "shake_time": 0.0}
    props.update(kw)
    return ("trap", name, props)


# 004·2: the bridge vanishes in 48 pt pieces from x 312 rightward at 240 pt/s, from 0.6 s after the
# first landing on it (piece k at 0.6 + 0.2·k s). A: 312–552, decoy gap 552–600, B: 600–792, E: 792–888.
DECAY_START, DECAY_STEP = 0.6, 0.2
BRIDGE = [("A%d" % (i + 1), 312 + 48 * i) for i in range(5)] + [("B%d" % (i + 1), 600 + 48 * i) for i in range(4)]

# 004·5: hazard embers (centre x, y); drift right at 70 pt/s from the progress line, wrapping x 48–1248.
# R3: E3 moved 512 → 536 (card): after the 48 pt drop from M2 a P-S2 Nib (24 pt collider) lands at x ≥ 492, 4 pt
# from an ember at 512, so no hop could clear it; 536 keeps the valley spacing of E1 and E5.
E5 = [(336, 410), (352, 568), (528, 458), (536, 568), (720, 410), (736, 568), (1040, 470), (1100, 568)]
DRIFT = 70.0

STAGES = [
    # 004·1 Ember Trail — travel right. A floor trail of embers; H1 (96) drops when a grounded Nib's front is
    # within 73 pt, its two embers falling with it; two floating embers over L2 lure a jump whose landing drops L2.
    {
        "spawn": v(120, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 576), ground(720, 144), ground(960, 288)],
        "nodes": [ember("e%d" % x, x, 560) for x in range(240, 577, 48)] + [
            drop("H1", 624, 96, r(551, 500, 169, 76)),
            ember("eh1", 648, 560, on_fire=P_MOVE, move_offset=v(0, 160), move_time=0.35, fire_with=Path("../H1")),
            ember("eh2", 696, 560, on_fire=P_MOVE, move_offset=v(0, 160), move_time=0.35, fire_with=Path("../H1")),
            drop("L2", 864, 96, r(864, 548, 96, 28), require="landed"),
            ember("f1", 792, 500),
            ember("f2", 840, 500),
            ember("g1", 1008, 560),
            ember("g2", 1056, 560),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Embers as a reward: follow the trail, jump the floor that drops, and leave the floating pair alone.",
            "mechanic": "pickup",
            "tags": ["pickup", "meaning", "drop", "bait", "first_contact", "reading"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 612", "dir r", "hop", "to 1176"],
        },
    },
    # 004·2 Ember Bridge — travel right over a bottomless gap on an invisible bridge marked by embers. A 24 pt
    # invisible wall stops a walker at the edge; the first landing starts the decay (0.6 s, then 48 pt pieces at
    # 240 pt/s); the ember at 576 marks the decoy gap; E vanishes when Nib's front is within 72 pt of it.
    {
        "spawn": v(120, 480), "kill_y": KILL_Y, "props": ref_props(480.0),
        "solids": walls() + [ground(48, 240, 480), ground(888, 360, 480)],
        "nodes": [
            hidden("Wall", r(280, 456, 8, 24)),
        ] + [
            hidden(n, r(x, 480, 48, 24), action=VANISH,
                   **({"trigger_rect": r(312, 470, 576, 10), "zone_require": "landed", "trigger_delay": DECAY_START}
                      if n == "A1" else
                      {"fire_with": Path("../A1"), "chain_delay": DECAY_START + DECAY_STEP * ((x - 312) // 48)}))
            for (n, x) in BRIDGE
        ] + [
            hidden("E", r(792, 480, 96, 24), action=VANISH, trigger_rect=r(720, 440, 72, 40)),
        ] + [ember("e%d" % x, x, 466) for x in range(336, 865, 48)] + [
            ("exit", "Exit", {"position": v(1176, 480)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Embers as markers: they show an invisible bridge, except one; keep moving ahead of the decay.",
            "mechanic": "hidden_platform",
            "tags": ["pickup", "hidden", "chain", "keep_moving", "timing", "disguise"],
            "par": 7.0, "deaths": (2, 4), "naive_dies": False,  # held run stops at the invisible wall (card)
            "solution": ["to 250", "dir r", "hop", "to 528", "dir r", "hop", "to 770", "dir r", "hop", "to 1176"],
        },
    },
    # 004·3 Don't Jump Here — travel right under a roof. An honest 48 pt hole teaches the jump; then any jump press
    # with Nib under the 192 pt slab hidden flush in the roof (672–864) drops it to the floor in 0.12 s (crush);
    # it rises back 1.0 s later and stays. The raised ember under it is the bait.
    {
        "spawn": v(120, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 384), ground(480, 768), r(48, 0, 624, 336), r(672, 0, 192, 312),
                             r(864, 0, 384, 336)],
        "nodes": [ember("t%d" % x, x, 560) for x in range(528, 1009, 48) if x != 768] + [
            ember("raised", 768, 500),
            ("trap", "Slab", {"script": "moving_block", "block_rect": r(672, 312, 192, 24), "stone": False,
                              "trigger_rect": r(684, 400, 168, 176), "zone_require": "jump",
                              "steps": [{"to": v(0, 240), "time": 0.12, "transient": True},
                                        {"to": v(0, 0), "time": 0.4, "wait": 1.0}]}),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Embers as bait: jump the honest hole, then do not jump under the roof; the high ember is not worth it.",
            "mechanic": "moving_block",
            "tags": ["pickup", "drop", "bait", "disguise", "inversion", "repeat"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 410", "dir r", "hop", "to 1176"],
        },
    },
    # 004·4 Stones Under Embers — travel right over a bottomless gap on four invisible stones, one under each
    # ember: gaps 48 / 72 / 96 / 48 need three jump lengths. S3 drops 0.4 s after a landing; a jump press on S3
    # slides S4 (and its ember) +48 in 0.1 s, so the last jump must be a full one.
    {
        "spawn": v(120, 480), "kill_y": KILL_Y, "props": ref_props(480.0),
        "solids": walls() + [ground(48, 240, 480), ground(840, 408, 480)],
        "nodes": [
            hidden("S1", r(336, 480, 48, 24)),
            hidden("S2", r(456, 480, 48, 24)),
            hidden("S3", r(600, 480, 48, 24), action=VANISH, trigger_rect=r(600, 470, 48, 10),
                   zone_require="landed", trigger_delay=0.4),
            hidden("S4", r(696, 480, 48, 24), action=MOVE, move_offset=v(48, 0), move_time=0.1,
                   trigger_rect=r(600, 420, 48, 60), zone_require="jump"),
            ember("e1", 360, 466),
            ember("e2", 480, 466),
            ember("e3", 624, 466),
            ember("e4", 720, 466, on_fire=P_MOVE, move_offset=v(48, 0), move_time=0.1, fire_with=Path("../S4")),
            ("exit", "Exit", {"position": v(1176, 480)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Embers mark the stones: measure each hop, never wait on the third, and follow the last stone when it moves.",
            "mechanic": "hidden_platform",
            "tags": ["pickup", "hidden", "inversion", "timing", "commit_late", "reading"],
            "par": 8.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 266", "dir r", "jump 3", "wait 14", "dir 0", "grounded", "to 376", "dir r", "jump 3",
                         "wait 18", "dir 0", "grounded", "to 494", "dir r", "hop", "to 652", "dir r", "hop", "to 786",
                         "dir r", "hop", "to 1176"],
        },
    },
    # 004·5 Embers Bite — travel right over hills and valleys. Every ember kills on touch, in the collect look.
    # Floating ones sit where a jump off a hilltop peaks; one waits in every valley. Crossing the line on the third
    # hilltop sets them all drifting right at 70 pt/s (wrapping); the stair is climbed non-stop and the drop from
    # T4 is steered between two drifting embers into the door.
    {
        "spawn": v(120, 528), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 144, 528), ground(192, 96, 480), ground(288, 96), ground(384, 96, 528),
                             ground(480, 96), ground(576, 48, 528), ground(624, 48, 480), ground(672, 96),
                             ground(768, 48, 528), ground(816, 48, 480), ground(864, 48, 432), ground(912, 48, 384),
                             ground(960, 288)],
        "nodes": [
            ember("E%d" % i, x, y, kind=HAZARD, disguise=True, on_fire=P_DRIFT, drift_velocity=v(DRIFT, 0),
                  wrap_rect=r(48, 0, 1200, 720),
                  **({"trigger_rect": r(624, 420, 48, 60)} if i == 0 else {"fire_with": Path("../E0")}))
            for i, (x, y) in enumerate(E5)
        ] + [
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Finale: every ember bites. Walk off the hills under them, hop the valley ones low, then time the drop.",
            "mechanic": "pickup",
            "tags": ["pickup", "meaning", "finale", "reading", "keep_moving", "timing"],
            "par": 10.0, "deaths": (3, 6), "naive_dies": False,  # held run stops at M1
            # Walk off M1 under E0 into V1, hop E1 low, walk off M2, step-hop E3, hop M3a over M3b (the line
            # fires in the air), hop E5 out of V3 and climb the stair non-stop (E4 reaches T3 ≈ 1.8 s later).
            "solution": ["to 170", "dir r", "hop", "to 300", "dir 0", "grounded", "to 318", "dir r", "hop", "dir 0",
                         "wait 6", "to 466", "dir 0", "wait 10", "dir r", "wait 2", "dir 0", "wait 14", "grounded",
                         "dir r", "hop", "dir 0", "wait 2", "dir r", "hop", "dir r", "hop 12", "dir r", "hop 12",
                         "dir r", "hop 12", "dir r", "hop 12", "to 1176"],
        },
    },
]
