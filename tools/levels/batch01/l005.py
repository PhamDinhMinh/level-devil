# Level 005 · Controls Lie (D4–D6). R2.1 redesign, Pencil board 50 column "Level 005" (cards 005·1–005·5),
# docs/WORLD_01_BATCH_01_REDESIGN_REPORT.md §8. Reference-room world coords (room 1296 × 720, view x 8–1288),
# P-S2, Sunset Mint. Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down.
# Rules change what the INPUT does, never the physics. R1.3 / R2.0 hint policy: no rule badge, no drawn line,
# the touch arrows never swap (ControlRule cue_after_deaths / lines_after_deaths stay -1).

LEVEL = {
    "goal": "The controls themselves lie: test what each button does now before trusting your hands.",
    "tags": ["controls", "reverse", "remap", "jump_strength"],
}

KILL_Y = 780.0
NORMAL, REMAP = 0, 2                   # Player.JumpMode
SET_NORMAL = 1                         # ControlRule.FireReverse
# P-S2 jump velocity −558.1 pt/s: the card's super jump (launch −969 pt/s, feet +181) is a 1.7363 scale.
SUPER = 969.0 / 558.1


def rule(name, **kw):
    """The stage's base ControlRule (owns the rule; no badge, no line by policy)."""
    props = {"script": "control_rule"}
    props.update(kw)
    return ("trap", name, props)


def line(name, rect, **kw):
    """A one-shot, unmarked rule line (fires its change; the base rule lives elsewhere)."""
    props = {"script": "control_rule", "trigger_rect": rect, "apply_base": False}
    props.update(kw)
    return ("trap", name, props)


def flip_floor(x0, x1):
    """A flip line on the far edge x0 of a shaft, as a grounded floor strip x0–x1: the first landing (or step)
    past the shaft fires it, and a Nib in the air over the shaft is never thrown back (R3 for the card's line)."""
    return r(x0, 552, x1 - x0, 24)


def sink_row(name, x, **kw):
    """005·3: a 2-tooth row that sinks flush 0.15 s after the (remapped) press, for 0.5 s."""
    props = {"script": "sliding_hazard", "spikes_pos": v(x, 561), "count": 2, "tall": True,
             "visual_hazard": True, "offset": v(0, 15), "move_time": 0.06, "trigger_delay": 0.15,
             "return_after": 0.5, "sink": True}
    props.update(kw)
    return ("trap", name, props)


STAGES = [
    # 005·1 Mirror Start — travel right. Reversed from the first frame on a 96 pt pillar (36 pt each side of
    # Nib): a wrong press walks him off. Then a 96 gap, two teeth and a 48 step to the door, all mirrored.
    {
        "spawn": v(624, 480), "kill_y": KILL_Y, "props": ref_props(480.0),
        "solids": walls() + [ground(48, 240, 480), ground(576, 96, 480), ground(768, 336, 480),
                             ground(1104, 144, 432)],
        "nodes": [
            rule("Mirror", reverse_x=True),
            spikes_up("Sp", 912, 480, 2),
            ("exit", "Exit", {"position": v(1176, 432)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Reversed from the first frame: the first press walks Nib off his pillar; mirror every input.",
            "mechanic": "control_rule",
            "tags": ["controls", "reverse", "first_contact", "direction_reversal", "precision_jump"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 650", "dir r", "hop", "to 870", "dir r", "hop", "to 1070", "dir r", "hop", "to 1176"],
        },
    },
    # 005·2 Off-beat — travel left, reversed. Sets 1–2 on a steady beat; a grounded flip line at 744 restores
    # normal controls with the 8 f flip lock (W01-002), so a held key slides Nib back toward set 2; set 3 comes
    # one beat late.
    {
        "spawn": v(1176, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 1200)],
        "nodes": [
            # R3: the card's line at 744 is a grounded strip ending at 730: the 8 f lock (≈ 33 pt) from 742 stops
            # Nib at 775, 5 pt short of S2, so a player who lets go survives and one still holding runs into it.
            rule("Reversed", reverse_x=True, toggle_triggers=[r(600, 552, 130, 24)], toggle_require="grounded",
                 flip_velocity=True),
            spikes_up("S1", 984, 576, 2),
            spikes_up("S2", 792, 576, 2),
            spikes_up("S3", 552, 576, 2),
            spikes_up("S4", 360, 576, 2),
            ("exit", "Exit", {"position": v(120, 576)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Reversed, then an unmarked line flips it back: a held key slides Nib home, and set 3 is off the beat.",
            "mechanic": "control_rule",
            "tags": ["controls", "reverse", "direction_reversal", "timing", "inversion", "repeat"],
            "par": 8.0, "deaths": (1, 3), "naive_dies": False,  # a raw held run goes the wrong way, into a wall
            "solution": ["to 1080", "dir l", "hop", "to 890", "dir l", "hop", "to 650", "dir l", "hop", "to 458",
                         "dir l", "hop", "to 120"],
        },
    },
    # 005·3 Jump Switch — travel right, reversed. The jump button never lifts Nib before x 1056: each press
    # sinks every row 0.15 s later for 0.5 s (presses during a sink do nothing). R4 rises when the third
    # press's rows come back; past the unmarked line at 1056 the button jumps again, for the 48 pit.
    {
        "spawn": v(120, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 1056), ground(1152, 96)],
        "nodes": [
            rule("Remap", reverse_x=True, jump_mode=REMAP,
                 remap_targets=[Path("../R1"), Path("../R2"), Path("../R3")]),
            sink_row("R1", 336),
            sink_row("R2", 576),
            sink_row("R3", 816),
            sink_row("R4", 1008, start_hidden=True, emerge_after_fires=3, fire_with=Path("../R1")),
            line("JumpBack", r(1056, 500, 4, 76), fire_jump_mode=NORMAL),
            ("exit", "Exit", {"position": v(1200, 576)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "The jump button sinks the rows; a fourth row appears late, and the jump silently comes back for the pit.",
            "mechanic": "control_rule",
            "tags": ["controls", "reverse", "remap", "timing", "inversion", "reading"],
            "par": 9.0, "deaths": (2, 4), "naive_dies": False,  # a raw held run goes the wrong way, into a wall
            "solution": ["to 250", "jump 2", "to 490", "jump 2", "to 727", "jump 2", "to 925", "jump 2", "to 1100", "dir r",
                         "hop", "to 1200"],
        },
    },
    # 005·4 Spring Legs — travel right. Unmarked one-shot lines: 336 super jump on (feet +181, it bumps the 360
    # roof), 672 normal, 912 super again. Zone 1: bump inside the 72 pt roof gap over f1; zone 2: a normal hop
    # over f2; zone 3: a super jump from the pit edge (144 pit, roof 216).
    {
        "spawn": v(120, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 912), ground(1104, 144), r(48, 0, 288, 504), r(336, 0, 624, 360),
                             r(960, 0, 288, 216)],
        "nodes": [
            rule("Legs"),
            line("L1", r(334, 504, 4, 72), fire_jump_scale=SUPER),
            line("L2", r(670, 360, 4, 216), fire_jump_scale=1.0),
            line("L3", r(910, 360, 4, 216), fire_jump_scale=SUPER),
            spikes_down("c1", 384, 360, 6),
            spikes_down("c2", 600, 360, 3),
            spikes_down("c3", 888, 360, 3),
            spikes_up("f1", 528, 576, 2),
            spikes_up("f2", 768, 576, 2),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Breather: unmarked lines switch the jump between super and normal; pick the right jump for each zone.",
            "mechanic": "control_rule",
            "tags": ["controls", "jump_strength", "low_ceiling", "reading", "breather", "precision_jump"],
            "par": 8.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["to 476", "dir r", "hop", "to 735", "dir r", "hop", "to 940", "dir r", "hop", "to 1176"],
        },
    },
    # 005·5 Flip Lines — travel right, reversed. Grounded one-shot flip lines on the far edges of shafts 1, 2
    # and 4 (none after shaft 3): R → N → R → R → N, each with the 8 f flip lock (W01-002). Every landing past
    # a shaft crosses its line, so the sequence is deterministic.
    {
        "spawn": v(120, 576), "kill_y": KILL_Y, "props": ref_props(),
        "solids": walls() + [ground(48, 288), ground(384, 144), ground(576, 144), ground(768, 144),
                             ground(960, 288)],
        "nodes": [
            rule("Flips", reverse_x=True, flip_velocity=True, toggle_require="grounded",
                 toggle_triggers=[flip_floor(384, 528), flip_floor(576, 720), flip_floor(960, 1104)]),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Finale: unmarked lines flip the controls after shafts 1, 2 and 4 but not 3; test the direction after every landing.",
            "mechanic": "control_rule",
            "tags": ["controls", "reverse", "finale", "direction_reversal", "stop_and_look", "memory"],
            "par": 10.0, "deaths": (2, 4), "naive_dies": False,  # a raw held run goes the wrong way, into a wall
            "solution": ["to 320", "dir r", "hop", "to 510", "dir r", "hop", "to 700", "dir r", "hop", "to 895", "dir r", "hop",
                         "to 1176"],
        },
    },
]
