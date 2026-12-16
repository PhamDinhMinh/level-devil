# Level 009 · Size Domes (D4–D5–D6). Phase 4.2 Batch 02, Design Gate approved 2026-12-15.
# Mapping: docs/BATCH_02_STAGE_MAPPING.md "Level 009" (RETAINED 21 / ADDED 10); Pencil board 60.9.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn.
# U8 / U10: a dome changes Nib's body on touch, after a short delay and gradually; no form slows the fall.
# Every dome is a body_dome with one translucent look (the form is never shown). Death or Restart
# always resets the form.

LEVEL = {
    "goal": "Every dome changes your body: learn what each size can reach, and how long it lasts.",
    "tags": ["body", "size", "timing", "sequence"],
}

KILL_Y = 780.0
TALL, TINY, THIN, WIDE, WIDE_FLAT, VERY_WIDE, NORMAL = range(7)


def dome(name, rect, form, **kw):
    props = {"script": "body_dome", "dome_rect": rect, "form": form}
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


def pop_spikes(name, x, base, n, **kw):
    """A hidden 15 pt row flush under the surface `base`; it stays up once fired."""
    props = {"script": "hidden_spikes", "spikes_pos": v(x, base - 15.0), "count": n, "tall": True,
             "visual_hazard": True, "up_time": -1.0}
    props.update(kw)
    return ("trap", name, props)


def spring(name, x, y, steps=None, **kw):
    props = {"script": "spring_trap", "pad_pos": v(x, y)}
    if steps:
        props["steps"] = steps
    props.update(kw)
    return ("trap", name, props)


NO_ZONE = r(0, 0, 0, 0)

# ---- 009·4 carpet (U8c): 48 pt modules from the left wall along the floor onto stair 1 (R4, 8
# modules), then 2 on stair 2 (A1); one module per 0.30 s (≈ 160 pt/s) ----
CARPET_STEP = 0.30
CARPET = [(48.0 + 48.0 * k, 576.0) for k in range(7)] + [(384.0, 528.0)] + [(480.0, 480.0), (528.0, 480.0)]

STAGES = [
    # 009·1 Grow, Shrink — R1 a floor dome grows Nib tall, late and slowly (0.6 s, 45 pt/s); R2 the
    # spiked low ceiling kills a tall Nib, so run while still short; R3 a ceiling dome only a tall
    # jump reaches shrinks him tiny: the step-down's spikes sink and he fits the column's slit;
    # A1 the spikes rise again 1.5 s later; A2 the column comes down 0.6 s after tiny Nib enters;
    # R4 the last dome (×8 tall) sits under a spiked block: hop it.
    {
        "spawn": v(96, 528), "kill_y": KILL_Y, "props": ref_props(528.0),
        "solids": walls() + [ground(48, 576, 528), ground(624, 393, 576), r(1017, 588, 30, 132), ground(1047, 201, 576), r(240, 0, 192, 459),
                             r(480, 0, 144, 402), r(984, 0, 96, 500)],
        "nodes": [
            dome("Grow", r(153, 510, 30, 18), TALL, delay=0.6, grow_time=0.8, crush=True),
            spikes_down("LowSp", 240, 459, 8),
            dome("Shrink", r(537, 402, 30, 18), TINY, delay=0.1, grow_time=0.3),
            ("trap", "PitSp", {"script": "sliding_hazard", "spikes_pos": v(624, 561), "count": 4,
                               "tall": True, "visual_hazard": True, "offset": v(0, 15), "sink": True,
                               "move_time": 0.1, "return_after": 1.5, "fire_with": Path("../Shrink")}),
            block("Column", r(816, 0, 96, 564), [{"wait": 0.6, "to": v(0, 12), "time": 0.08}],
                  trigger_rect=r(816, 540, 96, 36), stone=False),
            dome("Last", r(1017, 570, 30, 18), NORMAL, delay=0.0, grow_time=0.4, custom_scale=v(1, 8), crush=True),
            spikes_down("BlockSp", 984, 500, 4),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Outrun your own growth, jump into the high dome, and slip under the column at once.",
            "mechanic": "body_dome",
            "tags": ["body", "size", "timing", "low_ceiling", "drop", "keep_moving", "first_contact"],
            "par": 7.0, "deaths": (1, 3), "naive_dies": True,
            "solution": ["dir r", "to 500", "jump 30", "grounded", "to 990", "jump 10", "grounded",
                         "to 1176"],
        },
    },
    # 009·2 Strand — R1 grow tall, then the tall head meets a ceiling dome that shrinks Nib tiny;
    # R2 the shrink drops a hole by the start and raises the platform across the pit (48 pt gaps at
    # both ends); R3 tiny cannot hop the far dome; R4 it makes Nib tall under the spiked hood: back
    # off onto the platform during the delay; R5 an uncued revert to normal 1.3 s later; A1 the
    # platform then collapses from its left end at 200 pt/s; A2 the take-off edge drops 0.3 s after
    # Nib steps on it: run and jump the last gap in one motion.
    {
        "spawn": v(72, 528), "kill_y": KILL_Y, "props": ref_props(528.0),
        "solids": walls() + [ground(48, 144, 528), r(168, 0, 96, 450), r(288, 672, 624, 48),
                             ground(912, 120, 528), r(912, 0, 120, 468), r(1080, 672, 96, 48),
                             ground(1176, 72, 528)],
        "nodes": [
            spikes_up("PitSp", 288, 672, 26),
            spikes_up("GapSp", 1080, 672, 4),
            spikes_down("HoodSp", 912, 468, 5),
            dome("Grow", r(117, 510, 30, 18), TALL, delay=0.3, grow_time=0.6),
            dome("Shrink", r(201, 450, 30, 18), TINY, delay=0.0, grow_time=0.3),
            crumble("Hole", r(192, 528, 96, 48), 0.0, trigger_rect=NO_ZONE, fire_with=Path("../Shrink"),
                    fire_signal=Sn("form_applied"), chain_delay=0.3),
            # R2 + A1: the platform rises with the tiny form; the revert starts the wave from its left end
            ("trap", "Platform", {"script": "collapse_wave", "strip_rect": r(336, 528, 528, 24),
                                  "tile_width": 48.0, "interval": 0.19, "direction": 1,
                                  "rise_with": Path("../Shrink"), "rise_signal": Sn("form_applied"),
                                  "rise_from": 96.0, "rise_time": 0.3,
                                  "fire_with": Path("../R"), "fire_signal": Sn("form_reverted")}),
            dome("R", r(957, 510, 30, 18), TALL, delay=0.6, grow_time=0.6, revert_after=1.3, crush=True),
            # A2 + R5: the take-off edge rises only with R's revert (sunk below the room until then, so a
            # body that skipped R, or ran on after touching it, cannot reach the far ledge), then drops
            # 0.3 s after Nib stands on it
            ("trap", "Takeoff", {"script": "collapse_wave", "strip_rect": r(1032, 528, 48, 192),
                                 "tile_width": 48.0, "interval": 0.15, "first_delay": 0.3, "direction": 1,
                                 "trigger_rect": r(1032, 516, 48, 12), "zone_require": "grounded",
                                 "rise_with": Path("../R"), "rise_signal": Sn("form_reverted"),
                                 "rise_from": 192.0, "rise_time": 0.3}),
            ("exit", "Exit", {"position": v(1200, 528)}),
        ],
        "def": {
            "difficulty": 6,
            "goal": "Grow, shrink, cross, touch the far dome and back off, then run the moment you are normal.",
            "mechanic": "body_dome",
            "tags": ["body", "size", "timing", "low_ceiling", "patience", "drop", "keep_moving", "reading"],
            "par": 12.0, "deaths": (3, 6), "naive_dies": True,
            "solution": ["dir r", "to 140", "dir 0", "wait 50", "dir r", "to 230", "dir 0", "wait 20",
                         "dir r", "to 262", "jump 30", "grounded", "to 848", "jump 30", "grounded",
                         "to 940", "dir l", "jump 30", "grounded", "to 820", "dir 0", "wait 150",
                         "dir r", "to 850", "jump 30", "grounded", "to 1060", "jump 30", "grounded",
                         "to 1200"],
        },
    },
    # 009·3 Thin, then Wide — R1 an upper dome makes Nib thin, so he drops down the 18 pt shaft
    # beside the divider; A2 a lid closes the shaft 1.5 s after the form; R2 on the lower floor a crack
    # opens ahead and widens to a 192 pt pit: jump it early; R3 a lower dome makes Nib wide (216 pt)
    # and he walks back over the pit; A1 the pit widens to 240 pt 2.5 s after it reached 192; R4 the
    # T-springs on the stems (144 pt off the floor edge) bounce only a wide body up to the door lip.
    {
        "spawn": v(1150, 288), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [r(528, 288, 720, 48), r(492, 0, 18, 336), ground(408, 200, 576),
                             ground(848, 400, 576), r(48, 336, 120, 384), r(204, 594, 24, 126),
                             r(252, 594, 24, 126)],
        "nodes": [
            dome("Thin", r(753, 270, 30, 18), THIN, delay=0.3, grow_time=0.3),
            block("Lid", r(528, 288, 18, 48), [{"to": v(-18, 0), "time": 0.1}], stone=False,
                  behind_terrain=True, crush=False, fire_with=Path("../Thin"),
                  fire_signal=Sn("form_applied"), chain_delay=1.5),
            crumble("Crack", r(608, 576, 24, 144), 0.0, trigger_rect=r(552, 336, 12, 240)),
            ("trap", "Widen", {"script": "collapse_wave", "strip_rect": r(632, 576, 168, 144),
                               "tile_width": 42.0, "interval": 0.137, "direction": 1,
                               "fire_with": Path("../Crack"), "chain_delay": 0.98}),
            crumble("Edge", r(800, 576, 48, 144), 0.0, trigger_rect=NO_ZONE, fire_with=Path("../Crack"),
                    chain_delay=4.03),
            dome("Wide", r(881, 558, 30, 18), WIDE, delay=0.1, grow_time=0.9,
                 reach_rects=[r(276, 576, 132, 1)]),
            spring("T1", 216, 594, launch=-1147.0),
            spring("T2", 264, 594, launch=-1147.0),
            ("exit", "Exit", {"position": v(150, 336)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Thin: drop the shaft at once and jump the crack early. Wide: cross back and ride the T-springs.",
            "mechanic": "body_dome",
            "tags": ["body", "size", "timing", "drop", "keep_moving", "backtrack", "spring"],
            "par": 11.0, "deaths": (2, 4), "naive_dies": False,
            "solution": ["dir l", "to 526", "dir 0", "wait 40", "dir r", "to 580", "jump 30", "grounded",
                         "to 900", "dir 0", "wait 70", "dir l", "to 150"],
        },
    },
    # 009·4 Wide Climb — R1 one floor dome starts a slow growth to wall-to-wall width; R2 static
    # stairs; R3 the very wide body rests on the top block and the shelf at once, is held 2 s, then
    # shrinks over 1.2 s while Nib walks onto the shelf (DESIGN ASSUMPTION: timed, not position-based);
    # R4 a spike carpet creeps from the left wall along the floor (one module per 0.30 s) onto stair 1;
    # A1 two more modules on stair 2; A2 the top block sinks 0.5 s after Nib rests on it.
    {
        "spawn": v(96, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [ground(48, 336, 576), ground(384, 96, 528), ground(480, 96, 480),
                             ground(576, 96, 432), ground(960, 288, 384)],
        "nodes": [
            dome("Grow", r(177, 558, 30, 18), VERY_WIDE, delay=0.35, grow_time=2.5, revert_after=2.0,
                 revert_time=1.2, reach_rects=[r(768, 384, 192, 1)]),
            block("B4", r(672, 384, 96, 336), [{"wait": 0.5, "to": v(0, 300), "time": 1.1}],
                  trigger_rect=r(672, 372, 96, 12), zone_require="grounded", stone=False, crush=False),
        ] + [pop_spikes("Carpet%d" % (k + 1), x, y, 2, trigger_rect=NO_ZONE,
                        fire_with=Path("../Grow") if k == 0 else Path("../Carpet%d" % k),
                        chain_delay=0.5 if k == 0 else CARPET_STEP)
             for k, (x, y) in enumerate(CARPET)] + [
            ("exit", "Exit", {"position": v(1176, 384)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Climb at once while you grow, rest wide across the gap, and walk right as you shrink.",
            "mechanic": "body_dome",
            "tags": ["body", "size", "timing", "chase", "keep_moving", "drop"],
            "par": 9.0, "deaths": (2, 4), "naive_dies": True,
            "solution": ["dir r", "to 290", "jump 30", "grounded", "jump 30", "grounded", "jump 30", "grounded",
                         "jump 30", "grounded", "to 1176"],
        },
    },
    # 009·5 Size Chamber — R1 a floor dome makes Nib tiny; a 20 pt hole opens at the gate (only tiny
    # fits) and drops him into a sealed chamber; R2 a ceiling dome, reached by tiny's jump, puts spikes
    # on both chamber walls and grows Nib to very wide and flat (2.8 s); A1 floor spikes under the dome
    # 0.5 s later: leave the centre while growing; R3 at the peak a shaft opens and a spring appears
    # under it, and Nib reverts to normal; R4 the spring launches him up the shaft; A2 a ×(1, 4) dome
    # under a spiked lintel before the door: hop it.
    {
        "spawn": v(96, 288), "kill_y": KILL_Y, "props": ref_props(288.0),
        "solids": walls() + [r(48, 288, 292, 48), r(48, 336, 192, 384), r(360, 0, 48, 336),
                             r(408, 288, 232, 48), r(684, 288, 564, 48), r(384, 336, 96, 184), r(240, 576, 410, 144), r(674, 576, 46, 144),
                             r(650, 594, 24, 126),
                             r(720, 336, 528, 384), r(1056, 0, 96, 176)],
        "nodes": [
            dome("Tiny", r(177, 270, 30, 18), TINY, delay=0.0, grow_time=0.6),
            block("HoleP", r(340, 288, 20, 48), [{"to": v(-20, 0), "time": 0.08}], stone=False,
                  behind_terrain=True, crush=False, fire_with=Path("../Tiny"), fire_signal=Sn("form_applied"),
                  chain_delay=0.3),
            dome("Flat", r(417, 520, 30, 18), WIDE_FLAT, delay=0.2, grow_time=2.8, revert_after=0.01,
                 revert_time=0.6),
            ("trap", "WallL", {"script": "hidden_spikes", "spikes_pos": v(240, 336), "count": 10,
                               "wall_dir": 1, "up_time": -1.0, "fire_with": Path("../Flat")}),
            ("trap", "WallR", {"script": "hidden_spikes", "spikes_pos": v(708, 336), "count": 10,
                               "wall_dir": -1, "up_time": -1.0, "fire_with": Path("../Flat")}),
            pop_spikes("Under", 384, 576, 4, trigger_rect=NO_ZONE, fire_with=Path("../Flat"), chain_delay=0.5,
                       up_time=0.4),
            block("Lid", r(640, 288, 44, 48), [{"to": v(44, 0), "time": 0.14}], stone=False,
                  behind_terrain=True, crush=False, fire_with=Path("../Flat"), fire_signal=Sn("form_applied")),
            # the pad shows once the body is normal again (a pad appearing inside the flat body pinned it
            # into the floor)
            spring("Shaft", 662, 594, [{"show": True, "time": 0.01}], start_hidden=True, launch=-1265.0,
                   fire_with=Path("../Flat"), fire_signal=Sn("form_reverted")),
            dome("Lintel", r(1089, 270, 30, 18), NORMAL, delay=0.0, grow_time=0.4, custom_scale=v(1, 4),
                 crush=True),
            spikes_down("LintelSp", 1056, 176, 4),
            ("exit", "Exit", {"position": v(1200, 288)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Go tiny into the chamber, touch the high dome, keep clear of the centre and the walls, then ride the spring.",
            "mechanic": "body_dome",
            "tags": ["body", "size", "timing", "reading", "spring", "drop", "finale"],
            "par": 11.0, "deaths": (2, 4), "naive_dies": False,
            "solution": ["dir r", "to 354", "dir 0", "wait 80", "dir r", "to 410", "jump 30", "grounded",
                         "to 545", "dir 0", "wait 200", "dir r", "to 652", "dir 0", "launched", "wait 20", "dir r",
                         "grounded", "to 1040", "jump 30", "grounded", "to 1200"],
        },
    },
]
