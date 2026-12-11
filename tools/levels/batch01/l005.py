# Level 005 · Control Rules (D3–D5). Pencil boards 41.1–41.5 (data node DATA_L005).
# Rules change what the INPUT does in one stage, never the physics: reversed left/right, a jump
# button remapped onto the room, a stronger jump, flip lines. Every rule change is drawn as a
# line in the level and shown by a cue over Nib (and the touch arrows swap while reversed).
# Spike rows "K x,y,w,u" occupy tile row y: top-left = (x*24, (y+1)*24 - 12); ceiling rows hang
# from the ceiling's underside. Doors "D x,y" stand at (x*24 + 15, y*24).

LEVEL = {
    "goal": "The controls themselves are the trap: read the line and the cue, then adapt your hands.",
    "tags": ["controls", "reverse", "remap", "jump_strength"],
}

BLUE = Raw("Color(0.31, 0.639, 1, 1)")     # mirror / flip lines (UiTheme blue)
GREEN = Raw("Color(0.365, 0.827, 0.62, 1)")  # calm lines: back to normal (UiTheme green)
GOLD = Raw("Color(1, 0.784, 0.239, 1)")    # spring lines (UiTheme gold)

SET_NORMAL, SET_REVERSED = 1, 2
JUMP_NORMAL, JUMP_REMAP = 0, 2
# Line pattern per colour (ControlRule.LineStyle), so colour is never the only cue:
# blue mirror / flip lines dashed, green calm lines solid, gold spring lines beads.
SOLID, DASHED, BEADS = 0, 1, 2


def line(name, rect, color, **kw):
    """A trigger-only rule line (the stage's base rule lives in another ControlRule)."""
    style = {id(BLUE): DASHED, id(GOLD): BEADS}.get(id(color), SOLID)
    props = {"script": "control_rule", "trigger_rect": rect, "apply_base": False, "line_color": color,
             "line_style": style}
    props.update(kw)
    return ("trap", name, props)


def row(name, x, n):
    """S03 linked spike row: each remapped press sinks it 12 pt into the floor for 1.0 s."""
    return ("trap", name, {"script": "sliding_hazard", "spikes_pos": v(x * 24, 276), "count": n,
                           "offset": v(0, 14), "move_time": 0.12, "twitch_time": 0.12,
                           "return_after": 1.0, "memory_mark": True})


STAGES = [
    # S01 Mirror Line — one line reverses left/right; eight safe tiles teach it before the pit,
    # the step and the void. Crossing back does not undo it.
    {
        "spawn": v(60, 288),
        "solids": [tr(0, 12, 15, 4), tr(15, 14, 2, 2), tr(17, 12, 5, 4), tr(22, 10, 3, 6), tr(27, 10, 8, 6)],
        "nodes": [
            ("spikes", "PitSpikes", {"position": v(360, 324), "count": 2}),
            ("trap", "Mirror", {"script": "control_rule", "trigger_rect": tr(5.5, 8, 1, 4),
                                "fire_reverse": SET_REVERSED, "line_color": BLUE,
                                "line_style": DASHED}),
            ("exit", "Exit", {"position": v(783, 240)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "First control rule: a drawn line swaps left and right; learn it on safe ground first.",
            "mechanic": "control_rule",
            "tags": ["controls", "reverse", "first_contact", "reading", "direction_reversal"],
            "par": 8.0, "deaths": (1, 3), "naive_dies": False,
            "solution": ["to 330", "dir 0", "wait 6", "dir r", "hop", "to 440", "dir 0", "wait 6", "dir r",
                         "hop", "to 580", "dir 0", "wait 6", "dir r", "hop", "to 783"],
        },
    },
    # S02 Off-beat — reversed from the spawn; three 2-tile gaps set a beat, then a green line
    # restores normal input just before a 3-tile gap that needs a jump from the edge.
    {
        "spawn": v(768, 144),
        "solids": [tr(30, 6, 5, 10), tr(25, 7, 3, 9), tr(20, 8, 3, 8), tr(12, 9, 6, 7), tr(0, 10, 9, 6)],
        "nodes": [
            ("trap", "Reversed", {"script": "control_rule", "reverse_x": True}),
            line("Calm", tr(12.5, 5, 1, 4), GREEN, fire_reverse=SET_NORMAL),
            ("exit", "Exit", {"position": v(87, 240)}),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Reversed from the start, then a calm line flips it back right before the longest gap.",
            "mechanic": "control_rule",
            "tags": ["controls", "reverse", "timing", "reading", "repeat"],
            "par": 8.0, "deaths": (2, 4), "naive_dies": False,
            "solution": ["to 740", "dir 0", "wait 6", "dir l", "hop 14", "to 620", "dir 0", "wait 6", "dir l", "hop 14", "to 500", "dir 0", "wait 6", "dir l", "hop 14", "to 296", "dir 0", "wait 6", "dir l", "hop", "to 87"],
        },
    },
    # S03 Jump Switch — the jump button is remapped: each press sinks rows 1–3 for 1.0 s instead
    # of jumping. Row 4 is not linked; after the green line the jump works again for it.
    {
        "spawn": v(60, 288),
        "solids": [tr(0, 12, 35, 4)],
        "nodes": [
            ("trap", "Remap", {"script": "control_rule", "jump_mode": JUMP_REMAP,
                               "remap_targets": [Path("../Row1"), Path("../Row2"), Path("../Row3")]}),
            row("Row1", 8, 2),
            row("Row2", 13, 3),
            row("Row3", 19, 2),
            ("spikes", "Row4", {"position": v(624, 276), "count": 2}),
            line("Calm", tr(23.5, 8, 1, 4), GREEN, fire_jump_mode=JUMP_NORMAL),
            ("exit", "Exit", {"position": v(783, 288)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "The jump button moves the room: press to sink the linked rows, but the last row is not linked.",
            "mechanic": "control_rule",
            "tags": ["controls", "remap", "timing", "reading", "inversion"],
            "par": 9.0, "deaths": (2, 5), "naive_dies": True,
            "solution": ["to 160", "dir 0", "jump 4", "wait 16", "dir r", "to 290", "dir 0", "wait 40", "jump 4", "wait 16", "dir r", "to 430", "dir 0", "wait 40", "jump 4", "wait 16", "dir r", "to 590", "dir 0", "wait 6", "dir r", "hop", "to 783"],
        },
    },
    # S04 Spring Legs — gold lines make the jump 1.5× (apex 175 pt), a green line on the wall puts
    # it back. The last gold line sits under the spiked ceiling: walk out before springing. (Line at
    # tile 25, half a tile left of the board, so a spring right after it really reaches the spikes.)
    {
        "spawn": v(48, 288),
        "solids": [tr(0, 12, 12, 4), tr(12, 6, 4, 10), tr(16, 12, 3, 4), tr(21, 12, 2, 4), tr(25, 12, 10, 4),
                   tr(16, 0, 12, 4), tr(30, 6, 5, 1)],
        "nodes": [
            ("spikes", "CeilingSpikes", {"position": v(384, 96), "count": 12, "direction": "d"}),
            line("Spring1", tr(6.5, 8, 1, 4), GOLD, fire_jump_scale=1.5),
            line("Calm", tr(14, 2.5, 1, 3.5), GREEN, fire_jump_scale=1.0),
            line("Spring2", tr(25, 8, 1, 4), GOLD, fire_jump_scale=1.5),
            ("trap", "Legs", {"script": "control_rule"}),
            ("exit", "Exit", {"position": v(783, 144)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Track the jump strength: a spring jump clears the wall but kills under the spiked ceiling.",
            "mechanic": "control_rule",
            "tags": ["controls", "jump_strength", "low_ceiling", "reading", "inversion", "commit_late"],
            "par": 10.0, "deaths": (2, 5), "naive_dies": False,
            "solution": ["to 230", "dir 0", "wait 6", "dir r", "hop", "to 395", "dir 0", "grounded", "wait 6", "to 440", "dir 0", "wait 6", "dir r", "hop 10", "to 540", "dir 0", "wait 6", "dir r", "hop 10", "to 680", "dir 0", "wait 6", "dir r", "hop", "to 783"],
        },
    },
    # S05 Flip Lines — four blue lines each swap left/right once per life and reverse the current
    # speed (a short back-slide). F3 is under a spiked ceiling (walk), F4 hangs in mid-air.
    {
        "spawn": v(48, 288),
        "solids": [tr(0, 12, 9, 4), tr(11, 10, 5, 6), tr(18, 8, 5, 8), tr(18, 0, 3, 4), tr(26, 8, 3, 8),
                   tr(31, 8, 4, 8)],
        "nodes": [
            ("spikes", "CeilingSpikes", {"position": v(432, 96), "count": 3, "direction": "d"}),
            ("trap", "Flips", {"script": "control_rule", "flip_velocity": True, "line_color": BLUE, "line_style": DASHED,
                               "toggle_triggers": [tr(5.6, 8, 0.8, 4), tr(13.6, 6, 0.8, 4), tr(19.1, 5, 0.8, 3),
                                                   tr(29.5, 4, 0.8, 4)]}),
            ("exit", "Exit", {"position": v(807, 192)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Finale: four flip lines, one under spikes and one in mid-air; re-read the cue at every line.",
            "mechanic": "control_rule",
            "tags": ["controls", "reverse", "finale", "combination", "reading", "momentum"],
            "par": 12.0, "deaths": (3, 8), "naive_dies": False,
            "solution": ["to 190", "dir 0", "wait 6", "dir r", "hop", "to 360", "dir 0", "wait 6", "dir r", "hop",
                         "to 540", "dir 0", "wait 6", "dir r", "hop", "to 670", "dir 0", "wait 6", "dir r", "hop",
                         "to 807"],
        },
    },
]
