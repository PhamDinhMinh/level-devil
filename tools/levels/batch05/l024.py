# Level 024 · Out of Your Hands (D5–D6). Phase 4.5 Batch 05 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch05_l24_measured.md (authoritative). World x = reference screen x − 152, y 1:1, snapped to our 48 pt
# grid where the reference is within a few px of it. The movement is a ControlRule (auto_jump: Nib jumps by himself on a clock, the
# Jump button does nothing in 024·1–4; one huge jump in 024·5).
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Out of Your Hands",
    "reference": "reference L24",
    "goal": "Nib jumps by himself. You only choose where he comes down.",
    "tags": ["timing", "reading", "keep_moving", "combination"],
    "world": 2,
}

KILL_Y = 780.0
G24 = 2350.0                      # measured in all five stages; the bounce's height and period are the stage's rule


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


def block(name, rect, **kw):
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


def follow(src, delay=0.0, signal=None, count=1):
    p = {"fire_with": Path("../" + src), "chain_delay": float(delay)}
    if signal:
        p["fire_signal"] = Sn(signal)
        p["fire_count"] = count
    return p


def auto(period, rises, **kw):
    """The rule of 024·1–4: Jump is dead, Nib jumps by himself every `period` s if he stands."""
    p = {"jump_mode": 1, "auto_jump": float(period), "auto_rises": [float(h) for h in rises], "phys_gravity": G24, "show_cue": False}
    p.update(kw)
    return trap("Rule", "control_rule", p)


def nub(name, x, y, up, w=24, h=12, zone=None, press=None, **kw):
    """A button (x = its middle, y = the terrain it sits on): up = +1 on a floor, −1 under a ceiling. Never blocks Nib.
    The one switch size (24 × 12, look of 021·5; owner, 2026-12-23), half of it stays out when pressed."""
    rect = r(x - w / 2, y - h if up > 0 else y, w, h)
    p = {"solid": False, "crush": False, "nub": True, "nub_base": v(0, up)}
    if zone:
        p["trigger_rect"] = zone
        p["steps"] = [{"to": v(0, up * (h - 6 if press is None else press)), "snap": True}]
    p.update(kw)
    return block(name, rect, **p)


def teeth_down(name, x, y, n, **kw):
    """Spikes that come out of a ceiling at y."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, y), "count": n, "ceiling": True, "up_time": -1.0, "pop_time": 0.07}, **kw))


def signal_box(name, **kw):
    """An invisible helper: its trigger marks one moment for others to follow."""
    return block(name, r(24, 690, 12, 12), solid=False, crush=False, steps=[{"to": v(0, 1), "time": 0.01}], **kw)


def line(name, x, y, w):
    return ("oneway", name, {"rect": r(x, y, w, 12)})


def d(**kw):
    return dict({"difficulty": 5, "naive_dies": True}, **kw)


# ---- 024·1 Heads Down: four hanging columns; three grow teeth, the fourth cap has to be hit ------------------------------
S1_F, S1_C = 480.0, 240.0
S1_RISE = 210.0
S1_ONE = ["dir r", "to 236", "dir 0", "grounded", "wait 38", "dir r", "to 486", "dir 0"]
S1_TWO = ["wait 8", "dir r", "to 726", "dir 0"]
S1_THREE = ["wait 8", "dir r", "to 850", "dir 0"]
S1_FOUR = ["grounded", "grounded", "wait 45", "dir r", "wait 90"]
S1_SOLUTION = S1_ONE + S1_TWO + S1_THREE + S1_FOUR + ["to 1168", "dir 0", "clear 200"]


def s1_line(x):
    """Fires when Nib's middle passes x to the right, at any height."""
    return {"trigger_rect": r(x + 12, 0, 24, S1_F), "zone_dir": 1}


STAGE1 = {
    "spawn": v(120, S1_F), "kill_y": KILL_Y, "props": dict(ref_props(S1_F), open_sides=True),
    "solids": [r(0, S1_F, 912, 240), r(1152, S1_F, 144, 240), r(288, 0, 48, S1_C), r(528, 0, 48, S1_C), r(1008, 0, 48, S1_C)],
    "nodes": [
        auto(0.1, [S1_RISE]),
        nub("Cap1", 312, S1_C, -1, steps=[{"to": v(0, -12), "time": 0.07}], **s1_line(230)),
        teeth_down("Teeth1", 288, S1_C, 2, **follow("Cap1", 0.08)),
        nub("Cap2", 552, S1_C, -1, steps=[{"to": v(0, -12), "time": 0.07}], **s1_line(470)),
        teeth_down("Teeth2", 528, S1_C, 2, **follow("Cap2", 0.08)),
        block("Column3", r(768, -96, 48, S1_C + 96), behind_terrain=False, crush=False, **follow("Cap3", 0.07),
              steps=[{"to": v(0, 48), "time": 0.12}]),
        nub("Cap3", 792, S1_C, -1, steps=[{"to": v(0, -12), "time": 0.07}], **s1_line(710)),
        teeth_down("Teeth3", 768, S1_C + 48, 2, reveal_on_fire=True, **follow("Cap3", 0.19)),
        nub("Cap4", 1032, S1_C, -1, switch_rect=r(1014, 240, 36, 20), switch_require="any",
            switch_steps=[{"to": v(0, -6), "snap": True}]),
        block("Pit", r(912, S1_F, 192, 240), trigger_rect=r(984, 0, 24, S1_F), zone_dir=1, steps=[{"to": v(192, 0), "speed": 600.0}],
              switch_with=Path("../Cap4"), switch_steps=[{"wait": 0.14, "to": v(0, 0), "speed": 600.0}]),
        trap("LastFloor", "collapsing_floor", {"segment_rect": r(1104, S1_F, 48, 240), "trigger_rect": r(1104, 440, 48, 40),
                                               "zone_require": "grounded", "shake_time": 0.15}),
        ("exit", "Exit", {"position": v(1176, S1_F), "enter_airborne": True}),
    ],
    "def": d(mechanic="control_rule", solution=S1_SOLUTION, par=16.0, deaths=(6, 16),
             goal="Do not touch what hangs there. Except the last one.",
             tags=["timing", "low_ceiling", "bait", "momentum"]),
    "name": "Heads Down",
    "map": [
        ("R1", "R24-1-1: Nib jumps by himself, 210 pt high, once a second", ["Rule"], "RETAINED"),
        ("R2", "R24-1-2: Left and Right work in the air at full speed; Jump does nothing", ["Rule"], "RETAINED"),
        ("R3", "R24-1-3: the caps under columns 1–3 turn into teeth when Nib comes near", ["Cap1", "Teeth1", "Cap2", "Teeth2", "Cap3", "Teeth3"],
         "RETAINED"),
        ("R4", "R24-1-4: the columns are solid", ["@terrain"], "RETAINED"),
        ("R5", "R24-1-5: the floor before the door opens from left to right as Nib flies over it", ["Pit"], "RETAINED"),
        ("R6", "R24-1-6: the fourth cap looks the same but is a button: hit it with the head and the floor closes", ["Cap4", "Pit"], "RETAINED"),
        ("R7", "R24-1-7: a head bump makes the bounce shorter", ["@terrain"], "RETAINED"),
        ("R8", "R24-1-8: the left edge is open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("A1", "A24-1-1: the third column comes down one cell with its teeth: less room below it than under the others", ["Column3", "Teeth3"],
         "ADDED"),
        ("A2", "A24-1-2: the floor before the door drops after one landing: the next bounce has to end in the door", ["LastFloor"], "ADDED"),
    ],
    "wrong": [
        ("hold Right", ["dir r", "wait 400"], ["Cap1"]),
        ("walk out on the left", ["dir l", "wait 60"], []),
        ("rise under the first column", ["dir r", "to 292", "dir 0", "wait 120"], ["Teeth1"]),
        ("rise under the third column", S1_ONE + S1_TWO + ["to 780", "dir 0", "wait 120"], ["Column3", "Teeth3"]),
        ("fly past the fourth cap too low", S1_ONE + S1_TWO + S1_THREE + ["grounded", "grounded", "wait 45", "dir r", "to 985", "dir 0", "wait 120"],
         ["Pit"]),
        ("rest before the door", S1_ONE + S1_TWO + S1_THREE + S1_FOUR[:-1] + ["to 1112", "dir 0", "wait 150"], ["LastFloor"]),
    ],
    "why": "In the reference every column asks for the same thing and the closed floor is safe; ours changes the third column and lets the "
           "closed floor hold only once.",
    "decisions": [
        "Button look (owner, 2026-12-21: 'look at the switches of the earlier levels and do the same'): 32 × 12 (24 × 12 and without the mint cap since 2026-12-23, as the nub of 021·5) and half sunk when pressed, as in "
        "014–019; the reference's are 18 high. The zones that press it are unchanged",
        "The bounce uses the reference's own gravity (2350) as a rule of this level: with it height, air time and the 1.00 s period all match; "
        "the World's P-S2 value (2596) is untouched everywhere else",
        "UNKNOWN: whether Jump does anything here (never pressed in the reference) → nothing, as in S2–S4",
        "UNKNOWN: a cap 4 pressed before the floor opens → the floor then stays closed",
        "UNKNOWN: the right edge → open and deadly like the left one",
        "UNKNOWN: teeth when Nib comes from the right → they fire only on the way to the right, as measured",
    ],
}


# ---- 024·2 Five Higher: five ceiling buttons, each makes the bounce higher; the last one takes the floor -----------------
S2_F = 576.0
S2_RISES = [48, 143, 237, 340, 420, 470]
S2_ONE = ["to 1210"]
S2_TWO = ["dir l", "to 280", "dir 0", "wait 20"]
S2_THREE = ["to 1072", "dir 0", "wait 70", "grounded"]
S2_FOUR = ["dir l", "to 950", "dir 0", "grounded", "dir l", "to 470", "dir 0", "wait 130"]          # one short bounce before the hole
S2_FIVE = ["to 690", "dir 0", "wait 90", "dir r", "to 836"]
S2_ALL = S2_ONE + S2_TWO + S2_THREE + S2_FOUR + S2_FIVE
S2_SOLUTION = S2_ALL + ["to 925", "dir 0", "grounded", "dir l", "to 660", "dir 0", "clear 300"]


def s2_button(k, x, y):
    """Pressed when Nib's head comes within ≈ 24 pt of it from below, ± 35 pt to the side."""
    return nub("Button%d" % k, x, y, -1, zone=r(x - 23, y, 46, 48))


def slab(name, x, w, **kw):
    """A piece of the floor that falls at the reference's constant speed."""
    return block(name, r(x, S2_F, w, 144), crush=False, steps=[{"to": v(0, 200), "speed": 380.0, "hide": True}], **kw)


STAGE2 = {
    "spawn": v(648, S2_F), "kill_y": KILL_Y, "props": ref_props(S2_F),
    "solids": [r(0, 0, 192, 720), r(1248, 0, 48, 720), r(192, 0, 144, 384), r(336, 0, 240, 192), r(576, 0, 144, 64),
               r(720, 0, 240, 96), r(960, 0, 240, 288), r(1200, 0, 48, 480), r(624, S2_F, 48, 144), r(1200, S2_F, 48, 144)],
    "nodes": [
        auto(0.1, S2_RISES, auto_step_with=[Path("../Button%d" % k) for k in (1, 2, 3, 4, 5)]),
        s2_button(1, 1224, 480), s2_button(2, 264, 384), s2_button(3, 1080, 288), s2_button(4, 456, 192), s2_button(5, 840, 96),
        slab("FloorL", 192, 432, **follow("Button5")),
        slab("FloorM", 672, 144, **follow("Button5")),
        slab("Hole", 816, 96, armed_by=Path("../Button3"), trigger_rect=r(888, 300, 24, 276), zone_dir=-1, **follow("Button5")),
        slab("FloorR", 960, 240, **follow("Button5")),
        slab("PostB", 912, 48, armed_by=Path("../Button5"), trigger_rect=r(912, 540, 48, 36), zone_require="grounded", trigger_delay=0.25),
        ("exit", "Exit", {"position": v(648, 112), "enter_airborne": True}),
    ],
    "def": d(mechanic="control_rule", naive_dies=False, solution=S2_SOLUTION, par=32.0, deaths=(4, 14),
             goal="Every button lifts you a little higher. The last one wants something back.",
             tags=["switch", "vertical", "reading", "chain"]),
    "name": "Five Higher",
    "map": [
        ("R1", "R24-2-1: Nib bounces by himself; the height depends only on the number of buttons pressed", ["Rule"], "RETAINED"),
        ("R2", "R24-2-2: the Jump button does nothing", ["Rule"], "RETAINED"),
        ("R3", "R24-2-3: five ceiling buttons, each makes the next bounce higher", ["Button1", "Button2", "Button3", "Button4", "Button5"],
         "RETAINED"),
        ("R4", "R24-2-4: their order is forced by the height", ["Button1", "Button2", "Button3", "Button4", "Button5"], "RETAINED"),
        ("R5", "R24-2-5: the fifth button drops the whole floor but two posts", ["FloorL", "FloorM", "Hole", "FloorR"], "RETAINED"),
        ("R6", "R24-2-6: the pit kills", ["@terrain"], "RETAINED"),
        ("R7", "R24-2-7: ceilings and walls only block", ["@terrain"], "RETAINED"),
        ("R8", "R24-2-8: the door hangs in a shaft; Nib has to rise into it", ["Exit"], "RETAINED"),
        ("A1", "A24-2-1: on the way back from the third button a piece of the floor falls just where the bounce wants to land", ["Hole"], "ADDED"),
        ("A2", "A24-2-2: the right post sinks after one landing: no bounce to spare on it", ["PostB"], "ADDED"),
    ],
    "wrong": [
        ("leave the third button at once", S2_ONE + S2_TWO + S2_THREE + ["dir l", "wait 200"], ["Hole"]),
        ("stay under the fifth button", S2_ALL + ["dir 0", "wait 200"], ["FloorM"]),
        ("rest on the right post", S2_ALL + ["to 925", "dir 0", "wait 300"], ["PostB"]),
        ("steer past the right post", S2_ALL + ["wait 120"], ["FloorR"]),
        ("leave the post too late", S2_ALL + ["to 925", "dir 0", "grounded", "wait 40", "dir l", "to 660", "dir 0", "wait 200"], ["PostB"]),
    ],
    "why": "The reference takes the floor away once, at the end; ours also takes the landing place of the third height and gives the right "
           "post only once.",
    "decisions": [
        "UNKNOWN: whether each button adds a step or has its own height → each press is one step up (the order is forced, so it looks the same)",
        "UNKNOWN: whether the floor falls for button 5 or for the fifth press → for button 5",
        "UNKNOWN: whether the falling slabs carry → they are solid while they fall, nobody can climb on them",
        "The room is one cell lower than the reference (lowest floor 576) and the last bounce 470 instead of 534 pt, so the door hangs "
        "clear of the HUD",
        "Holding a direction toward the door does not kill: Nib starts right under it",
    ],
}

# ---- 024·3 Lower, Lower: seven floor buttons under a stair of teeth; each lowers the bounce by one step ------------------
S3_F = 528.0
S3_RISES = [470, 422, 374, 326, 278, 230]
S3_X = [1128, 984, 840, 696, 552, 408, 264]
S3_STEP = [(1104, 1296, 2), (960, 1104, 48), (816, 960, 96), (672, 816, 144), (528, 672, 192), (384, 528, 240), (240, 384, 288),
           (0, 240, 336)]
S3_GROW = [(0, 17), (0.5, 17), (0.83, 31), (1.33, 41), (1.83, 59), (2.4, 73), (2.9, 80), (4.6, 145), (5.4, 176), (6.3, 212), (8.0, 280), (10.0, 360)]
S3_ONE = ["wait 20", "to 1130", "dir 0", "wait 100"]
S3_TWO = ["dir l", "to 990", "dir 0", "wait 80"]
S3_THREE = ["dir l", "to 846", "dir 0", "wait 60"]
S3_FOUR = ["dir l", "to 700", "dir 0", "wait 40", "dir r", "to 736", "dir 0", "wait 60"]
S3_FIVE = ["dir l", "to 560", "dir 0", "wait 60"]
S3_SIX = ["dir l", "to 430", "dir 0", "wait 40"]
S3_ALL = S3_ONE + S3_TWO + S3_THREE + S3_FOUR + S3_FIVE + S3_SIX
S3_NEW = ["dir r", "to 780", "wait 1"]
S3_SOLUTION = S3_ALL + S3_NEW + ["dir l", "to 540", "dir 0", "wait 30", "dir l", "to 82", "dir 0", "clear 200"]


def s3_zone(x):
    """Nib comes down on it: his middle within 36 pt of the button's, his feet lower than 478."""
    return r(x - 24, 478, 48, 50)


def s3_button(k, **kw):
    """Goes down on touch; button 6 takes them all away."""
    x = S3_X[k - 1]
    p = dict(switch_with=Path("../Button6"), switch_steps=[{"to": v(0, 12), "snap": True, "hide": True}])
    p.update(kw)
    return nub("Button%d" % k, x, S3_F, 1, **p)


def s3_spike(name, x, offset, rise_after, slide_after):
    """One tooth on the floor that comes out, waits, then runs at 300 pt/s until the new button takes it away."""
    return trap(name, "sliding_hazard", dict({"spikes_pos": v(x, S3_F - 12), "count": 1, "offset": v(offset, 0), "linear": True,
                "move_time": round(abs(offset) / 300.0, 3), "start_hidden": True, "rise_time": 0.07, "visual_hazard": True,
                "twitch_time": slide_after - rise_after - 0.07, "remove_with": Path("../Pressed")}, **follow("Button6", rise_after)))


STAGE3 = {
    "spawn": v(1272, S3_F), "kill_y": KILL_Y, "props": dict(ref_props(S3_F), open_sides=True),
    "solids": [r(0, S3_F, 408, 192), r(504, S3_F, 984, 192), r(1104, -94, 192, 96)] + [r(a, 0, b - a, y) for a, b, y in S3_STEP[1:]],
    "nodes": [spikes_down("Stair%d" % (i + 1), a, y, int((b - a) / 24)) for i, (a, b, y) in enumerate(S3_STEP)] + [
        auto(0.1, S3_RISES, auto_step_with=[Path("../Button%d" % k) for k in (1, 2, 3)] + [Path("../Pressed4"), Path("../Button5")],
             auto_stop_with=Path("../Button6"), auto_grow_with=Path("../Pressed"), auto_grow=[v(a, b) for a, b in S3_GROW]),
        s3_button(1, zone=s3_zone(S3_X[0])), s3_button(2, zone=s3_zone(S3_X[1])), s3_button(3, zone=s3_zone(S3_X[2])),
        # A1: the fourth button slips one cell to the right as Nib comes down on it
        s3_button(4, trigger_rect=r(S3_X[3] - 24, 400, 48, 60), hold_triggers=[s3_zone(S3_X[3] + 48)], hold_in_turn=True,
                  steps=[{"to": v(48, 0), "time": 0.12}, {"hold": 0, "to": v(48, 6), "snap": True}]),
        signal_box("Pressed4", **follow("Button4", 0.0, "step_started", 2)),
        s3_button(5, zone=s3_zone(S3_X[4])),
        nub("Button6", S3_X[5], S3_F, 1, switch_rect=s3_zone(S3_X[5]), switch_require="any",
            switch_steps=[{"to": v(0, 12), "snap": True, "hide": True}]),
        s3_button(7, zone=s3_zone(S3_X[6])),
        s3_spike("SpikeL", 108, 1250, 0.13, 1.0),
        s3_spike("SpikeR", 1440, -1500, 0.93, 1.07),
        nub("ButtonN", 792, S3_F, 1, start_hidden=True, hold_triggers=[r(772, 492, 40, 36)], hold_in_turn=True, **follow("Button6", 1.1),
            steps=[{"to": v(0, 12), "snap": True}, {"to": v(0, 0), "time": 0.04}, {"hold": 0, "to": v(0, 6), "snap": True}]),
        signal_box("Pressed", **follow("ButtonN", 0.0, "step_started", 3)),
        block("Hole", r(408, S3_F, 96, 192), crush=False, armed_by=Path("../Pressed"), trigger_rect=r(576, 400, 24, 128), zone_dir=-1,
              steps=[{"to": v(0, 200), "speed": 600.0, "hide": True}]),
        ("exit", "Exit", {"position": v(72, S3_F), "enter_airborne": True}),
    ],
    "def": d(mechanic="control_rule", difficulty=6, naive_dies=True, solution=S3_SOLUTION, par=26.0, deaths=(6, 18),
             goal="Every button makes you smaller hops. Then none at all.",
             tags=["switch", "low_ceiling", "bait", "direction_reversal"]),
    "name": "Lower, Lower",
    "map": [
        ("R1", "R24-3-1: Nib bounces by himself, first 470 pt high", ["Rule"], "RETAINED"),
        ("R2", "R24-3-2: the Jump button does nothing, not even while he walks", ["Rule"], "RETAINED"),
        ("R3", "R24-3-3: floor buttons 1–5 make the next bounce one cell lower", ["Button1", "Button2", "Button3", "Button4", "Button5", "Pressed4"],
         "RETAINED"),
        ("R4", "R24-3-4: button 6 ends the bounce and clears all buttons", ["Button6", "Button7"], "RETAINED"),
        ("R5", "R24-3-5: a spike grows beside the door, waits, then runs right at 300", ["SpikeL"], "RETAINED"),
        ("R6", "R24-3-6: a second one comes in from the right edge", ["SpikeR"], "RETAINED"),
        ("R7", "R24-3-7: a new button comes up 1.1 s later", ["ButtonN"], "RETAINED"),
        ("R8", "R24-3-8: it takes both spikes away", ["ButtonN", "Pressed", "SpikeL", "SpikeR"], "RETAINED"),
        ("R9", "R24-3-9: the bounce comes back and grows without end", ["Rule", "Pressed"], "RETAINED"),
        ("R10", "R24-3-10: the right edge beside the spawn is open and deadly", ["@stage.open_sides"], "RETAINED"),
        ("R11", "R24-3-11: the stair of teeth kills", ["Stair1", "Stair2", "Stair3", "Stair4", "Stair5", "Stair6", "Stair7", "Stair8"], "RETAINED"),
        ("R12", "R24-3-12: the door takes him from the air", ["Exit"], "RETAINED"),
        ("A1", "A24-3-1: the fourth button slips one cell to the right as Nib comes down on it", ["Button4", "Pressed4"], "ADDED"),
        ("A2", "A24-3-2: two cells of floor drop on the way to the door: the growing bounce has to carry him over, and he may not wait long",
         ["Hole"], "ADDED"),
    ],
    "wrong": [
        ("hold Right at the spawn", ["dir r", "wait 60"], []),
        ("hold Left", ["dir l", "wait 200"], []),
        ("miss the second button", S3_ONE + ["wait 47", "dir l", "to 860", "dir 0", "wait 80", "dir l", "to 730", "dir 0", "wait 150"], []),
        ("go on without looking at the fourth button", S3_ONE + S3_TWO + S3_THREE + S3_FOUR[:4] + ["wait 30", "dir l", "to 600", "dir 0", "wait 150"],
         ["Button4"]),
        ("stand still after the sixth button", S3_ALL + ["wait 300"], ["Button6", "SpikeL"]),
        ("run to the door after the sixth button", S3_ALL + ["dir l", "wait 200"], ["Button6", "SpikeL"]),
        ("run back without looking at the floor", S3_ALL + S3_NEW + ["dir l", "wait 200"], ["Hole"]),
        ("wait after the new button", S3_ALL + S3_NEW + ["dir l", "to 640", "dir 0", "wait 700"], ["Pressed"]),
    ],
    "why": "In the reference every button is where it looks and the way back is one held button; ours moves one button and opens the floor "
           "under the way back while the bounce grows.",
    "decisions": [
        "UNKNOWN: whether the height depends on the number of buttons or on which → on the number; a step is only passable with the right number",
        "UNKNOWN: what button 7 does → nothing; it goes away with the others",
        "UNKNOWN: whether the spike kills while it stands beside the door → it does",
        "UNKNOWN: what drives the growing bounce → time since the new button (the reference's own heights at its own times), up to 360 pt",
        "UNKNOWN: the left edge → open and deadly like the right one",
        "The last height under each step leaves 10 pt between head and teeth, as in the reference (5–12)",
    ],
}

# ---- 024·4 Every Second and a Quarter: a shaft of dashed rows, a jump on the clock, a ceiling of teeth -------------------
S4_X0 = 336
S4_DOWN = ["wait 36", "dir l", "to 446", "dir 0", "wait 4", "grounded", "dir r", "to 910"]          # rows 1–5; the ceiling starts
S4_SEVEN = ["dir l", "to 356", "dir 0", "wait 150", "grounded"]                                       # row 7 slides from under him
S4_SECOND = ["dir r", "to 414", "dir 0"]
S4_LAST = ["wait 74", "dir r", "to 524", "dir 0", "grounded", "dir r", "to 552", "dir 0", "wait 44"]
S4_SOLUTION = S4_DOWN + S4_SEVEN + S4_SECOND + S4_LAST + ["dir r", "to 642", "dir 0", "clear 200"]


def cells(name, y, *runs):
    """Dashed platforms over the cells a…b (1–13) of the shaft."""
    return [line(name + ("" if len(runs) == 1 else "abcdefg"[i]), S4_X0 + 48 * (a - 1), y, 48 * (b - a + 1))
            for i, (a, b) in enumerate(runs)]


STAGE4 = {
    "spawn": v(648, 144), "kill_y": KILL_Y, "props": ref_props(528.0),
    "solids": [r(0, 0, S4_X0, 720), r(960, 0, 336, 720), r(624, 576, 48, 144)],
    "nodes": cells("Row1", 144, (1, 1), (4, 10), (13, 13)) + cells("Row2", 192, (1, 4), (10, 13)) + cells("Row3", 240, (2, 9))
        + cells("Row4", 288, (1, 1), (3, 3), (5, 5), (7, 7), (9, 9), (11, 11), (13, 13)) + cells("Row5", 336, (2, 13))
        + cells("Row6", 384, (3, 3), (6, 6), (9, 9), (12, 12)) + cells("Row8", 528, (4, 5), (9, 10), (12, 13)) + [
        auto(1.25, [57]),
        block("Ceiling", r(S4_X0, -761, 624, 720), behind_terrain=False, crush=False, spiked=True, trigger_rect=r(S4_X0, 204, 624, 36),
              zone_require="grounded", steps=[{"to": v(0, 1200), "speed": 24.0, "transient": True}],
              switch_rect=r(S4_X0, 400, 624, 31), switch_steps=[{"to": v(0, 1200), "speed": 42.0, "transient": True}]),
        trap("Row7", "hidden_platform", {"platform_rect": r(S4_X0, 432, 576, 12), "one_way": True, "reveal": 2, "line_look": True,
                                         "action": 2, "carry": False, "move_offset": v(48, 0), "move_time": 0.56, "wobble_time": 1.8,
                                         "trigger_rect": r(S4_X0, 396, 624, 36), "zone_require": "grounded"}),
        trap("Row8End", "hidden_platform", {"platform_rect": r(S4_X0, 528, 96, 12), "one_way": True, "reveal": 2, "line_look": True,
                                            "action": 1, "blink_count": 0, "wobble_time": 3.4,
                                            "trigger_rect": r(S4_X0, 492, 96, 36), "zone_require": "grounded"}),
        ("exit", "Exit", {"position": v(648, 576), "enter_airborne": True}),
    ],
    "def": d(mechanic="control_rule", difficulty=6, naive_dies=False, solution=S4_SOLUTION, par=30.0, deaths=(5, 16),
             goal="One jump every second and a quarter, whether you like it or not.",
             tags=["timing", "vertical", "patience", "keep_moving"]),
    "name": "Every Second and a Quarter",
    "map": [
        ("R1", "R24-4-1: Nib walks, and jumps by himself every 1.25 s", ["Rule"], "RETAINED"),
        ("R2", "R24-4-2: a tick in the air is lost", ["Rule"], "RETAINED"),
        ("R3", "R24-4-3: the Jump button does nothing", ["Rule"], "RETAINED"),
        ("R4", "R24-4-4: the first landing on the third row sends a ceiling of teeth down the shaft at 24 pt/s", ["Ceiling"], "RETAINED"),
        ("R5", "R24-4-5: the seventh row slides one cell 1.8 s after he lands on it: its gap changes sides", ["Row7"], "RETAINED"),
        ("R6", "R24-4-6: the dashed rows are one-way",
         ["Row1a", "Row1b", "Row1c", "Row2a", "Row2b", "Row3", "Row4a", "Row4b", "Row4c", "Row4d", "Row4e", "Row4f", "Row4g", "Row5",
          "Row6a", "Row6b", "Row6c", "Row6d", "Row8a", "Row8b", "Row8c"], "RETAINED"),
        ("R7", "R24-4-7: the gaps of the last row kill", ["@terrain"], "RETAINED"),
        ("R8", "R24-4-8: the door on its post, one cell below the last row", ["Exit"], "RETAINED"),
        ("A1", "A24-4-1: from the seventh row on the ceiling comes down faster (42 pt/s)", ["Ceiling"], "ADDED"),
        ("A2", "A24-4-2: the left end of the last row holds for 3.4 s only: two ticks, then it is gone", ["Row8End"], "ADDED"),
    ],
    "wrong": [
        ("stay on the fifth row", S4_DOWN + ["dir 0", "wait 900"], ["Ceiling"]),
        ("stay on the seventh row", S4_DOWN + ["dir l", "to 440", "dir 0", "wait 60", "dir l", "to 356", "dir r", "to 700", "dir 0", "wait 700"],
         ["Ceiling", "Row7"]),
        ("walk on over the last row", S4_DOWN + S4_SEVEN + S4_SECOND + ["wait 30", "dir r", "wait 120"], ["Row8End"]),
        ("press Jump at the gap", S4_DOWN + S4_SEVEN + S4_SECOND + ["wait 20", "dir r", "jump 20", "wait 120"], ["Row8End"]),
        ("wait on the last row", S4_DOWN + S4_SEVEN + S4_SECOND + ["wait 300"], ["Row8End"]),
    ],
    "why": "The owner cleared the reference with four seconds to spare and could wait on the last row; ours has a faster ceiling at the end and "
           "a last row that does not wait.",
    "decisions": [
        "UNKNOWN: whether row 7 slides on time or on a place → 1.8 s after the first landing, the better fit; it does not take Nib along",
        "UNKNOWN: whether the ceiling stops → it never does",
        "UNKNOWN: whether the ceiling kills a standing Nib → it does",
        "UNKNOWN: the other gaps of the last row → open and deadly",
        "Holding a direction toward the door does not kill at once: Nib starts right above it",
    ],
}

# ---- 024·5 Twelve Cells: the button works again, and there is only one jump: through the top of the screen --------------
S5_F, S5_C = 576.0, 96.0
S5_ONE = ["to 176", "dir 0", "jump 4", "wait 13", "dir r", "to 282", "dir 0", "grounded"]
S5_TWO = ["jump 4", "dir r", "to 400", "wait 10", "to 446", "dir 0", "grounded"]
S5_THREE = ["jump 4", "wait 60", "grounded"]                                  # straight up: the block slides in
S5_FOUR = ["jump 4", "wait 14", "dir r", "to 556", "dir 0", "grounded"]
S5_HOLE = ["dir r", "to 566", "dir 0", "wait 112", "dir r", "to 740", "dir 0"]
S5_FIVE = ["jump 4", "dir r", "to 850", "dir 0", "grounded"]
S5_SIX = ["dir r", "to 888", "dir 0", "jump 4", "dir r", "to 984", "dir 0", "grounded"]
S5_ALL = S5_ONE + S5_TWO + S5_THREE + S5_FOUR + S5_HOLE + S5_FIVE + S5_SIX
S5_SOLUTION = S5_ALL + ["dir r", "to 1008", "dir 0", "jump 4", "dir r", "to 1150", "dir 0", "clear 200"]


def roof(name, x, w, **kw):
    return block(name, r(x, S5_C, w, 48), behind_terrain=False, crush=False, **kw)


STAGE5 = {
    "spawn": v(72, S5_F), "kill_y": KILL_Y, "props": dict(ref_props(S5_F), kill_top_y=12.0),
    "solids": [r(0, 0, 48, 720), r(1248, 0, 48, 720), r(48, S5_F, 144, 144), r(384, S5_F, 96, 144), r(544, S5_F, 80, 144),
               r(672, S5_F, 96, 144), r(816, S5_F, 96, 144), r(1120, S5_F, 128, 144), r(144, S5_C, 96, 48), r(336, S5_C, 96, 48),
               r(768, S5_C, 96, 48), r(912, S5_C, 96, 48), r(1056, S5_C, 96, 48)],
    "nodes": [
        trap("Rule", "control_rule", {"phys_gravity": G24, "phys_jump_velocity": -1675.0, "bump_run_scale": 0.5, "show_cue": False}),
        trap("Second", "collapsing_floor", {"segment_rect": r(240, S5_F, 96, 144), "trigger_rect": r(240, 540, 96, 36),
                                            "zone_require": "grounded", "shake_time": 0.5}),
        roof("Slider", 480, 48, trigger_rect=r(456, 536, 24, 40), zone_require="jump", steps=[{"wait": 0.02, "to": v(-48, 0), "time": 0.1}]),
        roof("Ghost", 624, 48, solid=False),
        block("Hole", r(624, S5_F, 48, 144), crush=False, trigger_rect=r(566, 526, 202, 50),
              steps=[{"to": v(48, 0), "speed": 150.0}, {"wait": 1.18, "to": v(0, 0), "speed": 150.0}]),
        block("Shrink", r(960, S5_F, 96, 144), crush=False, trigger_rect=r(926, 0, 24, 560), zone_require="airborne", zone_dir=1,
              steps=[{"to": v(0, 0), "time": 0.5, "size": v(48, 144)}]),
        trap("DoorTeeth", "hidden_spikes", {"spikes_pos": v(1120, S5_F - 12), "count": 2, "up_time": -1.0,
                                            "trigger_rect": r(1092, 150, 24, 300), "zone_dir": 1, "visual_hazard": True}),
        ("exit", "Exit", {"position": v(1152, S5_F), "enter_airborne": True}),
    ],
    "def": d(mechanic="control_rule", difficulty=6, solution=S5_SOLUTION, par=30.0, deaths=(10, 24),
             goal="The button works again. You will wish it did less.",
             tags=["precision_jump", "patience", "disguise", "commit_late"]),
    "name": "Twelve Cells",
    "map": [
        ("R1", "R24-5-1: Jump works again, but there is only one huge jump; after the bump of his head he steers at 50 % until he lands (ours)", ["Rule"], "RETAINED"),
        ("R2", "R24-5-2: out of the top of the screen = death", ["@stage.kill_top_y"], "RETAINED"),
        ("R3", "R24-5-3: a jump from the third floor makes the small block slide in over it: it saves him, and opens the sky beside it", ["Slider"],
         "RETAINED"),
        ("R4", "R24-5-4: the block over the long floor is a ghost", ["Ghost"], "RETAINED"),
        ("R5", "R24-5-5: the long floor opens under the ghost for 1.8 s, once", ["Hole"], "RETAINED"),
        ("R6", "R24-5-6: the sixth floor shrinks to one cell while he flies to it", ["Shrink"], "RETAINED"),
        ("R7", "R24-5-7: the gaps kill", ["@terrain"], "RETAINED"),
        ("R8", "R24-5-8: the blocks only stop his head", ["@terrain"], "RETAINED"),
        ("R9", "R24-5-9: the door takes him from the air", ["Exit"], "RETAINED"),
        ("A1", "A24-5-1: the second floor drops half a second after the landing: no time to think there", ["Second"], "ADDED"),
        ("A2", "A24-5-2: teeth come up at the near end of the last floor during the last jump: only the door itself is safe", ["DoorTeeth"], "ADDED"),
    ],
    "wrong": [
        ("jump at the start", ["jump 4", "wait 60"], []),
        ("walk on", ["dir r", "wait 120"], []),
        ("jump on the run", ["to 180", "jump 4", "wait 60"], []),
        ("hold Right all the way from the first floor", ["to 176", "dir 0", "jump 4", "wait 13", "dir r", "wait 200"], ["Second"]),
        ("rest on the second floor", S5_ONE + ["wait 200"], ["Second"]),
        ("steer right at once from the third floor", S5_ONE + S5_TWO + ["jump 4", "dir r", "wait 60"], ["Slider"]),
        ("jump over the hole, under the ghost", S5_ONE + S5_TWO + S5_THREE + S5_FOUR + ["dir r", "to 580", "dir 0", "jump 4", "dir r", "wait 60"],
         ["Hole"]),
        ("walk on over the long floor", S5_ONE + S5_TWO + S5_THREE + S5_FOUR + ["dir r", "wait 200"], ["Hole"]),
        ("land on all of the sixth floor", S5_ALL[:-3] + ["wait 12", "dir 0", "wait 150"], ["Shrink"]),
        ("come down short of the door", S5_ALL + ["dir r", "to 1012", "dir 0", "jump 4", "dir r", "to 1120", "dir 0", "wait 100"], ["DoorTeeth"]),
    ],
    "why": "This was the hardest room of the reference (17 deaths) and it leaves time to think on every floor; ours takes that time away once and "
           "makes the last landing exact.",
    "decisions": [
        "Owner's play 2026-12-21: 'holding a direction while he falls, he flies two floors far and past the trap'. True, and in the reference too: "
        "0.78 s of falling at 244 pt/s is 190 pt, the floor after the next is 72–120 pt from the block. After the bump he now steers at 50 % "
        "(bump_run_scale, this stage only): one jump, one floor. Checked from every floor, standing and running (suite 35). "
        "First built with 40 %; the owner played it on 2026-12-22: fine, but 40 is a little low, make it 50",
        "The door stands 24 pt nearer than the reference's, so that the last jump keeps its room with the slower steering",
        "The near edges of the fourth and the last floor stand 16 pt further right than the reference's (2026-12-22): at 50 % a jump off the last "
        "points of the second or fifth floor still caught them by 2 pt",
        "UNKNOWN: the true height of the jump → take-off 1675 pt/s, which meets the blocks after 0.3 s as measured",
        "UNKNOWN: whether the ghost block is one from the start → it is",
        "UNKNOWN: whether the closing floor hurts → no, it only pushes",
        "UNKNOWN: where the top kills → as soon as his feet are above y 12",
        "Holding the button longer changes nothing, as for every jump of World 02 (P-S2)",
    ],
}

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
