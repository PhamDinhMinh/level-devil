# Level 004 · One Object, Multiple Meanings (D3–D4). Pencil boards 40.1–40.5 (data node DATA_L004).
# The object is the ember (pickup): a reward, a marker, a lie, a bait and finally a bite.
# Spike rows "K x,y,w,u" occupy tile row y: top-left = (x*24, (y+1)*24 - 12). Doors "D x,y" stand
# at (x*24 + 15, y*24). Embers are optional (no currency): the HUD counts them per life.

LEVEL = {
    "goal": "Embers reward, mark stones, lie and finally bite: read what each one means here before trusting it.",
    "tags": ["pickup", "meaning", "hidden", "reveal"],
}


def ember(name, x, y, **kw):
    props = {"script": "pickup", "pos": v(x, y)}
    props.update(kw)
    return ("trap", name, props)


def stone(name, x, y, w=2, **kw):
    props = {"script": "hidden_platform", "platform_rect": r(x * 24, y * 24, w * 24, 12),
             "reveal": 1, "keep_revealed": True}
    props.update(kw)
    return ("trap", name, props)


# S02 decay: stone k vanishes at 1.2 + 0.85·(k−1) s after the first landing (blink 0.3 s).
DECAY = 0.85

STAGES = [
    # S01 Ember Trail — embers reward a running jump; the overhang under the two floating embers
    # drops a lander into the spike pit. Memory: its cracks stay.
    {
        "spawn": v(60, 144),
        "solids": [tr(0, 6, 9, 10), tr(9, 8, 9, 8), tr(18, 15, 4, 1), tr(22, 10, 13, 6)],
        "nodes": [
            ("spikes", "PitSpikes", {"position": v(432, 348), "count": 4}),
            ("trap", "Overhang", {"script": "collapsing_floor", "segment_rect": tr(18, 8, 3, 1),
                                  "trigger_rect": tr(18, 6.6, 3, 1.4), "zone_require": "grounded",
                                  "shake_time": 0.2, "memory_mark": True}),
            ember("Ember1", 276, 182),
            ember("Ember2", 348, 182),
            ember("Ember3", 478, 132),
            ember("Ember4", 522, 124),
            ember("Ember5", 660, 230),
            ("exit", "Exit", {"position": v(783, 240)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Embers as a reward: a running jump collects the floating ones; landing under them is the trap.",
            "mechanic": "pickup",
            "tags": ["pickup", "meaning", "drop", "bait", "first_contact", "reading"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 425", "hop", "to 790"],
        },
    },
    # S02 Ember Bridge — five invisible stones over the chasm, one under each ember; the first
    # landing starts a decay chain. Hop ember to ember without stopping.
    {
        "spawn": v(768, 216),
        "solids": [tr(28, 9, 7, 7), tr(0, 9, 6, 7), tr(6, 15, 22, 1)],
        "nodes": [
            ("spikes", "PitSpikes", {"position": v(144, 348), "count": 22}),
            stone("Stone1", 24, 9, action=1, trigger_rect=r(576, 192, 48, 24), zone_require="grounded",
                  trigger_delay=0.9, blink_count=3, blink_time=0.1),
            stone("Stone2", 20, 10, action=1, fire_with=Path("../Stone1"), chain_delay=0.9 + DECAY * 1,
                  blink_count=3, blink_time=0.1),
            stone("Stone3", 16, 10, action=1, fire_with=Path("../Stone1"), chain_delay=0.9 + DECAY * 2,
                  blink_count=3, blink_time=0.1),
            stone("Stone4", 12, 9, action=1, fire_with=Path("../Stone1"), chain_delay=0.9 + DECAY * 3,
                  blink_count=3, blink_time=0.1),
            stone("Stone5", 8, 8, action=1, fire_with=Path("../Stone1"), chain_delay=0.9 + DECAY * 4,
                  blink_count=3, blink_time=0.1),
            ember("Ember1", 600, 200, on_fire=1, fire_with=Path("../Stone1"), chain_delay=1.2),
            ember("Ember2", 504, 224, on_fire=1, fire_with=Path("../Stone2"), chain_delay=0.3),
            ember("Ember3", 408, 224, on_fire=1, fire_with=Path("../Stone3"), chain_delay=0.3),
            ember("Ember4", 312, 200, on_fire=1, fire_with=Path("../Stone4"), chain_delay=0.3),
            ember("Ember5", 216, 176, on_fire=1, fire_with=Path("../Stone5"), chain_delay=0.3),
            ("exit", "Exit", {"position": v(63, 216)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Embers as markers: each one shows an invisible stone below it; keep the rhythm ahead of the decay.",
            "mechanic": "hidden_platform",
            "tags": ["pickup", "hidden", "reveal", "chain", "keep_moving", "timing"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 690", "dir l", "hop 10", "to 600", "dir l", "hop 10", "to 504", "dir l", "hop 10", "to 408", "dir l", "hop 14", "to 312", "dir l", "hop 14", "to 216", "dir l", "hop 10", "to 63"],
        },
    },
    # S03 Don't Jump Here — the first raised ember teaches "jump for it"; the second hangs under a
    # slab that looks like ceiling and falls when jump is pressed near it. Walk under, or bait it
    # with a jump outside its column, then climb it for the ember. Memory: dashed outline.
    {
        "spawn": v(60, 216),
        "solids": [tr(0, 9, 12, 7), tr(12, 11, 23, 5), tr(0, 0, 35, 4)],
        "nodes": [
            ember("Ember1", 180, 166),
            ("trap", "Slab", {"script": "falling_block", "block_rect": tr(19, 4, 4, 2), "land_y": 264.0,
                              "trigger_rect": tr(17, 8, 7, 3), "zone_require": "jump", "shake_time": 0.25,
                              "stone": False, "solid_after": True, "memory_mark": True}),
            ember("Ember2", 516, 208),
            ember("Ember3", 684, 254),
            ("exit", "Exit", {"position": v(783, 264)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Embers as bait: the lesson 'jump for it' turns against you under a slab; bait it from outside its column.",
            "mechanic": "falling_block",
            "tags": ["pickup", "drop", "bait", "disguise", "stop_and_look", "repeat"],
            "par": 8.0, "deaths": (1, 3), "naive_dies": False,
            "solution": ["to 180", "dir 0", "hop", "to 400", "dir 0", "hop", "wait 50", "dir r", "hop", "to 790"],
        },
    },
    # S04 Stones Under Embers — climbing invisible stones, one under each ember (the reverse of S03);
    # landing on stone 3 makes stone 4 wobble and slide one hop closer, flashing where it lands.
    # The last ember stays where its stone was. (Door 5 tiles left of the board: the HUD's right
    # chips cover the board's spot.)
    {
        "spawn": v(96, 288),
        "solids": [tr(0, 12, 11, 4), tr(11, 15, 24, 1), tr(20, 3, 15, 1)],
        "nodes": [
            ("spikes", "PitSpikes", {"position": v(264, 348), "count": 24}),
            stone("Stone1", 14, 11),
            stone("Stone2", 17, 9),
            stone("Stone3", 12, 7),
            stone("Stone4", 18, 5, action=2, move_offset=v(-48, 0), move_time=0.3, wobble_time=0.4,
                  flash_time=0.4, trigger_rect=tr(12, 5.6, 2, 1.4), zone_require="grounded"),
            ember("Ember1", 360, 248),
            ember("Ember2", 432, 200),
            ember("Ember3", 312, 152),
            ember("Ember4", 456, 104),
            ("exit", "Exit", {"position": v(615, 72)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Embers as a lie: trust them to find the stones, then watch the last stone leave its ember.",
            "mechanic": "hidden_platform",
            "tags": ["pickup", "hidden", "reveal", "vertical", "inversion", "stop_and_look"],
            "par": 9.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 250", "dir r", "hop 10", "to 350", "dir 0", "wait 8", "dir r", "hop 14", "to 432", "dir 0", "wait 8", "dir l", "hop 24", "to 312", "dir 0", "wait 50", "dir r", "hop 18", "to 408", "dir 0", "wait 8", "dir r", "hop 24", "to 615"],
        },
    },
    # S05 Embers Bite — touching the switch ember at the spawn turns every other ember into a
    # drifting hazard on three lanes (wrapping); the cure ember on stone 4 turns them back. Best:
    # hop over the switch and collect a calm route.
    {
        "spawn": v(24, 288),
        "solids": [tr(0, 12, 6, 4), tr(6, 15, 22, 1), tr(8, 10, 3, 6), tr(13, 8, 3, 8), tr(18, 8, 3, 8),
                   tr(23, 6, 3, 10), tr(28, 6, 7, 10)],
        "nodes": [
            ("spikes", "PitSpikes", {"position": v(144, 348), "count": 22}),
            ember("Switch", 84, 276, fire_on_collect=True),
            ember("Cure", 588, 136, fire_on_collect=True),
            ember("Lane1", 300, 214, on_fire=4, drift_hazard=True, drift_velocity=v(-80, 0),
                  wrap_rect=r(0, 0, 840, 384), fire_with=Path("../Switch"), cure_with=Path("../Cure")),
            ember("Lane2a", 420, 170, on_fire=4, drift_hazard=True, drift_velocity=v(100, 0),
                  wrap_rect=r(0, 0, 840, 384), fire_with=Path("../Switch"), cure_with=Path("../Cure")),
            ember("Lane2b", 540, 170, on_fire=4, drift_hazard=True, drift_velocity=v(100, 0),
                  wrap_rect=r(0, 0, 840, 384), fire_with=Path("../Switch"), cure_with=Path("../Cure")),
            ember("Lane3a", 660, 116, on_fire=4, drift_hazard=True, drift_velocity=v(-60, 0),
                  wrap_rect=r(0, 0, 840, 384), fire_with=Path("../Switch"), cure_with=Path("../Cure")),
            ember("Lane3b", 732, 132, on_fire=4, drift_hazard=True, drift_velocity=v(-60, 0),
                  wrap_rect=r(0, 0, 840, 384), fire_with=Path("../Switch"), cure_with=Path("../Cure")),
            ("exit", "Exit", {"position": v(783, 144)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Finale: the ember that looks like every other one is a switch; hop over it, or cross the lanes to the cure.",
            "mechanic": "pickup",
            "tags": ["pickup", "meaning", "finale", "reading", "inversion", "chain"],
            "par": 10.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 36", "dir 0", "wait 4", "dir r", "hop 6", "dir 0", "wait 8", "dir r", "hop", "to 216", "dir 0", "wait 8", "dir r", "hop", "to 340", "dir 0", "wait 8", "dir r", "hop 24", "to 456", "dir 0", "wait 8", "dir r", "hop", "to 588", "dir 0", "wait 8", "dir r", "hop 14", "to 783"],
        },
    },
]
