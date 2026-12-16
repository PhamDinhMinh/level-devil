# Level 009 · Size Domes (D4–D5–D6). Phase 4.2 Batch 02, Design Gate approved 2026-12-15.
# Mapping: docs/BATCH_02_STAGE_MAPPING.md "Level 009" (RETAINED 21 / ADDED 10); Pencil board 60.9.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn.
# U8 / U10: a dome changes Nib's body on touch, after a short delay and gradually; no form slows the fall.
# Every dome is a body_dome with one translucent look (the form is never shown). Death or Restart
# always resets the form.

LEVEL = {
    "name": "Size Domes",
    "reference": "reference L9",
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
        "name": "Grow, Shrink",
        "map": [
            ("R1", "A floor dome makes Nib grow tall, starting late (≈ 0.6 s, ≈ 45 pt/s)", ["Grow"], "RETAINED"),
            ("R2", "Tall Nib dies on the spiked low ceiling, so run while still short", ["LowSp", "@terrain", "Grow"], "RETAINED"),
            ("R3", "A ceiling dome only a tall jump reaches shrinks Nib tiny: the pit spikes sink, he fits the column slit",
             ["Shrink", "PitSp", "Column"], "RETAINED"),
            ("A1", "The pit spikes rise again 1.5 s after the shrink: drop past the step-down at once", ["PitSp"], "ADDED"),
            ("A2", "The column (terrain look) comes down 12 pt 0.6 s after tiny Nib enters", ["Column"], "ADDED"),
            ("R4", "The last floor dome (×(1, 8)) grows Nib into a spiked block: hop it", ["Last", "BlockSp"], "RETAINED"),
        ],
        "wrong": [
            ("skip the tall dome: the high dome is out of reach, dies on the pit spikes",
             ["dir r", "to 125", "jump 30", "grounded", "to 500", "jump 30", "grounded", "to 1176", "wait 120"], []),
            ("late run under the low ceiling (11 f pause) is crushed (R2)",
             ["dir r", "to 300", "dir 0", "wait 11", "dir r", "to 500", "jump 30", "grounded", "to 990", "jump 10",
              "grounded", "to 1176", "wait 60"], ["Grow"]),
            ("wait 70 f after the shrink: the risen pit spikes kill (A1)",
             ["dir r", "to 500", "jump 30", "grounded", "dir 0", "wait 70", "dir r", "to 990", "jump 10", "grounded",
              "to 1176", "wait 60"], ["Shrink", "PitSp"]),
            ("stop under the column: crushed (A2)",
             ["dir r", "to 500", "jump 30", "grounded", "to 860", "dir 0", "wait 120"], ["Shrink", "Column"]),
            ("walk into the last dome: crushed into the spiked block (R4)",
             ["dir r", "to 500", "jump 30", "grounded", "to 1176", "wait 60"], ["Last"]),
        ],
        "why": "The tiny phase is timed twice: the pit spikes come back and the column comes down.",
        "decisions": [
            "Hurtbox never reached the ceiling teeth while growing → BodyDome crush on Grow and Last; low ceiling bottom 459 (run margin ≈ 7 f)",
            "Tiny's hop could not clear a 24 pt-tall last dome → dome 24 × 12, later 30 × 18 in a 30 × 12 floor notch (hop window x 972–1002)",
            "Review fix: Column comes down 0.6 s (not 0.5 s) after tiny Nib enters, 9.6 f margin",
            "Owner 2026-12-16: dome trigger = visible 30 × 18 mound; ceiling bottom 372 → 402 so a normal jump stays 12 pt short",
        ],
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
        "name": "Strand",
        "map": [
            ("R1", "Grow, then the tall head hits a ceiling dome and shrinks Nib tiny", ["Grow", "Shrink"], "RETAINED"),
            ("R2", "The shrink opens a hole by the start and raises a platform across the pit (gaps at both ends)",
             ["Hole", "Platform", "PitSp"], "RETAINED"),
            ("R3", "Tiny Nib jumps very low, and the far dome cannot be avoided", ["R"], "RETAINED"),
            ("R4", "The far dome makes Nib large; cross back over the platform while large", ["R", "HoodSp"], "RETAINED"),
            ("R5", "An uncued timed revert to normal at ≈ 1.3 s; a normal jump clears the last gap", ["R", "GapSp", "@terrain"],
             "RETAINED"),
            ("A1", "The platform collapses from its left end on R's revert: no safe wait far left", ["Platform"], "ADDED"),
            ("A2", "The take-off edge rises with the revert and drops 0.3 s after Nib stands on it", ["Takeoff"], "ADDED"),
        ],
        "wrong": [
            ("skip the first dome: no shrink, no platform, dies in the pit",
             ["dir r", "to 95", "jump 30", "grounded", "to 1200", "wait 120"], []),
            ("wait at the hole: falls (R2)",
             ["dir r", "to 140", "dir 0", "wait 50", "dir r", "to 230", "dir 0", "wait 120"], ["Shrink", "Hole"]),
            ("stay under the hood: dies growing tall (R4)",
             ["dir r", "to 140", "dir 0", "wait 50", "dir r", "to 230", "dir 0", "wait 20", "dir r", "to 262", "jump 30",
              "grounded", "to 848", "jump 30", "grounded", "to 940", "dir 0", "wait 150"], ["R"]),
            ("leave before the revert: the tall jump fails, dies in the pit (R5)",
             ["dir r", "to 140", "dir 0", "wait 50", "dir r", "to 230", "dir 0", "wait 20", "dir r", "to 262", "jump 30",
              "grounded", "to 848", "jump 30", "grounded", "to 940", "dir l", "jump 30", "grounded", "to 820", "dir 0",
              "wait 30", "dir r", "to 850", "jump 30", "grounded", "to 1060", "jump 30", "grounded", "to 1200", "wait 120"],
             ["R"]),
            ("wait far left on the platform: caught by the wave (A1)",
             ["dir r", "to 140", "dir 0", "wait 50", "dir r", "to 230", "dir 0", "wait 20", "dir r", "to 262", "jump 30",
              "grounded", "to 848", "jump 30", "grounded", "to 940", "dir l", "jump 30", "grounded", "to 400", "dir 0",
              "wait 200"], ["R", "Platform"]),
            ("stop on the take-off edge: it drops (A2)",
             ["dir r", "to 140", "dir 0", "wait 50", "dir r", "to 230", "dir 0", "wait 20", "dir r", "to 262", "jump 30",
              "grounded", "to 848", "jump 30", "grounded", "to 940", "dir l", "jump 30", "grounded", "to 820", "dir 0",
              "wait 150", "dir r", "to 850", "jump 30", "grounded", "to 1056", "dir 0", "wait 60"], ["Takeoff"]),
            ("run on after touching R: no take-off edge, dies in the last gap",
             ["dir r", "to 140", "dir 0", "wait 50", "dir r", "to 230", "dir 0", "wait 20", "dir r", "to 262", "jump 30",
              "grounded", "to 848", "jump 30", "grounded", "to 1030", "jump 30", "grounded", "to 1200", "wait 120"], ["R"]),
            ("tiny hop over R: no take-off edge, dies in the last gap",
             ["dir r", "to 140", "dir 0", "wait 50", "dir r", "to 230", "dir 0", "wait 20", "dir r", "to 262", "jump 30",
              "grounded", "to 850", "jump 12", "dir 0", "grounded", "dir r", "to 926", "jump 30", "grounded", "to 1200",
              "wait 120"], ["Shrink"]),
        ],
        "why": "The reference already sits at D6; the additions take away the safe wait on the platform and the stop "
               "before the last gap, with no window under the D6 floor.",
        # Pencil card (tools/levels/pencil_export.py): the approved board 60.9 views, kept here so a re-export
        # reproduces them: view 3 = large Nib backed off under the hood (frame 380), DEV overlay on view 3
        "views": {"frames": [139, 380], "dev_on": 2, "captions": [
            "1 · A floor dome by the start under a ceiling dome; a wide spike pit; a far floor under a spiked hood "
            "with a tall dome; the door past one more gap",
            "2 · Tall, then tiny (R1): the start floor falls away and a platform rises across the pit (R2). The far "
            "dome is the only way on: the take-off edge rises only with its revert (R3)",
            "3 · Large under the hood = death: back onto the platform while large (R4); the revert is uncued (R5) "
            "and starts the platform sinking (A1); then jump the last gap"]},
        "decisions": [
            "R5 stays uncued, as in the reference (no body flicker before the revert)",
            "Review fix: Hole starts at x 192, chain_delay 0.3; the platform rises in 0.3 s so tiny Nib can escape",
            "A platform 48 pt down let normal Nib skip → it waits 96 pt down and rises 96 pt in 0.3 s (rising collapse_wave)",
            "Validator R1.3 (chase slower than the player) → wave 0.19 s per 48 pt (253 pt/s, plan 200)",
            "Owner 2026-12-16: dome trigger 30 × 18; Shrink ceiling bottom 420 → 450",
            "Owner 2026-12-16: take-off edge sunk until R's revert, far ledge at x 1176 (last gap 96 pt) → tiny hop / run-on skips die",
        ],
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
        "name": "Thin, then Wide",
        "map": [
            ("R1", "An upper dome makes Nib thin, so he can drop down a narrow 18 pt shaft", ["Thin", "@terrain"], "RETAINED"),
            ("A2", "A lid closes the shaft 1.5 s after the thin form: the drop is a 90 f window", ["Lid"], "ADDED"),
            ("R2", "On the lower floor a crack opens ahead and widens; jump it early", ["Crack", "Widen"], "RETAINED"),
            ("R3", "A lower dome makes Nib wide; the wide body walks back over the pit", ["Wide"], "RETAINED"),
            ("A1", "The pit widens on to 240 pt 2.5 s after it reached 192: wide must cross at once", ["Edge"], "ADDED"),
            ("R4", "T-shaped springs on stems bounce only a wide body up to the door ledge", ["T1", "T2", "@exit"], "RETAINED"),
        ],
        "wrong": [
            ("thin walks over the crack: falls (R2)",
             ["dir l", "to 526", "dir 0", "wait 40", "dir r", "to 900", "wait 60"], ["Thin", "Crack"]),
            ("thin walks left to the stems: falls short (R4)",
             ["dir l", "to 526", "dir 0", "wait 40", "dir l", "to 150", "wait 120"], ["Thin"]),
            ("thin walks back over the pit without the wide dome: falls (R3)",
             ["dir l", "to 526", "dir 0", "wait 40", "dir r", "to 580", "jump 30", "grounded", "to 860", "dir l", "to 150",
              "wait 120"], ["Thin", "Crack"]),
            ("wait 180 f after the wide form: falls through the widened pit (A1)",
             ["dir l", "to 526", "dir 0", "wait 40", "dir r", "to 580", "jump 30", "grounded", "to 900", "dir 0",
              "wait 180", "dir l", "to 150", "wait 120"], ["Wide", "Edge"]),
        ],
        "why": "Both forms now come with a time limit: the shaft closes and the pit keeps widening.",
        "decisions": [
            "A 48 pt divider could be jumped onto the lip (skip) → divider full height",
            "A wide body's feet cannot reach x 96 → lip x 48–168, door at x 150; T1 at x 216 (T2 stays 144 pt off the floor edge)",
            "Review fix: the wide body hit the divider and missed a 72 pt lip → geometry reworked (custom launch 1147, apex ≈ 260)",
            "Nib dropping from the shaft crossed the floor zone in the air → crack zone is a full-height line at x 552–564",
            "The 90 f lid window was eaten by the walk → thin dome at x 744 (≈ 30–45 f to spare)",
            "Owner 2026-12-16: dome triggers 30 × 18 (Thin 753, Wide 881)",
        ],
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
        "name": "Wide Climb",
        "map": [
            ("R1", "One floor dome starts a slow growth to wall-to-wall width", ["Grow"], "RETAINED"),
            ("R2", "Static blocks form stairs", ["@terrain", "B4"], "RETAINED"),
            ("R3", "The very wide body rests on the top block and the shelf; held ≈ 2 s, then shrinks over 1.2 s (timed: DESIGN ASSUMPTION)",
             ["Grow", "@terrain"], "RETAINED"),
            ("R4", "A spike carpet creeps along the floor (one 48 pt spike per 0.30 s), then onto stair 1",
             ["Carpet1", "Carpet2", "Carpet3", "Carpet4", "Carpet5", "Carpet6", "Carpet7", "Carpet8"], "RETAINED"),
            ("A1", "Two more carpet modules on stair 2: no rest there", ["Carpet9", "Carpet10"], "ADDED"),
            ("A2", "The top block (terrain look) sinks 0.5 s after the wide body rests on it", ["B4"], "ADDED"),
        ],
        "wrong": [
            ("skip the dome: cannot bridge the 192 pt gap, falls",
             ["dir r", "to 120", "jump 30", "grounded", "to 290", "jump 30", "grounded", "jump 30", "grounded", "jump 30",
              "grounded", "jump 30", "grounded", "jump 30", "grounded", "to 1176", "wait 120"], []),
            ("held start (40 f pause after the dome): caught by the carpet (R4)",
             ["dir r", "to 230", "dir 0", "wait 40", "dir r", "to 290", "jump 30", "grounded", "jump 30", "grounded",
              "jump 30", "grounded", "jump 30", "grounded", "to 1176", "wait 120"], ["Grow", "Carpet1"]),
            ("40 f pause on stair 1: B4 sinks before the body bridges, falls (A2)",
             ["dir r", "to 290", "jump 30", "grounded", "dir 0", "wait 40", "dir r", "jump 30", "grounded", "jump 30",
              "grounded", "jump 30", "grounded", "to 1176", "wait 120"], ["Grow", "B4"]),
            ("stop on the top block: the sinking block and the carpet kill (A1 / A2)",
             ["dir r", "to 290", "jump 30", "grounded", "jump 30", "grounded", "jump 30", "grounded", "jump 30",
              "grounded", "dir 0", "wait 300"], ["Grow", "B4", "Carpet9"]),
        ],
        "why": "The carpet reaches higher (stair 2), and the top block does not wait.",
        "decisions": [
            "DESIGN ASSUMPTION kept: the shrink is timed (2 s hold, 1.2 s shrink), not position-based",
            "Review fix: carpet creeps from the left wall (the right side is stairs and shelf); logic unchanged",
            "BodyDome revert_time added for the 1.2 s shrink",
            "A block sunk out of the world is a validator warning → B4 sinks 300 pt (stays in bounds)",
            "Owner 2026-12-16: dome trigger 30 × 18 (x 177)",
        ],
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
        "name": "Size Chamber",
        "map": [
            ("R1", "A floor dome makes Nib tiny; a hole opens at the gate (only tiny fits) into a sealed chamber",
             ["Tiny", "HoleP", "@terrain"], "RETAINED"),
            ("R2", "A ceiling dome, reached by tiny's jump, puts spikes on both chamber walls and grows Nib very wide and flat",
             ["Flat", "WallL", "WallR"], "RETAINED"),
            ("A1", "Floor spikes under the dome 0.5 s after the touch: leave the centre while growing", ["Under"], "ADDED"),
            ("R3", "At the peak a shaft opens and a spring appears under it; Nib reverts to normal", ["Lid", "Shaft", "Flat"],
             "RETAINED"),
            ("R4", "The spring launches normal Nib up the shaft; a missed steer drops back in", ["Shaft"], "RETAINED"),
            ("A2", "A ×(1, 4) dome under a spiked lintel before the door: hop it", ["Lintel", "LintelSp"], "ADDED"),
        ],
        "wrong": [
            ("stay at the centre: the floor spikes kill (A1)",
             ["dir r", "to 354", "dir 0", "wait 80", "dir r", "to 410", "dir 0", "jump 30", "grounded", "wait 200"],
             ["Flat", "Under"]),
            ("move to the left wall while growing: wall spikes (R2)",
             ["dir r", "to 354", "dir 0", "wait 80", "dir r", "to 410", "jump 30", "grounded", "dir 0", "wait 60",
              "dir l", "wait 200"], ["Flat", "WallL"]),
            ("hold right into the right wall: wall spikes (R2)",
             ["dir r", "to 354", "dir 0", "wait 80", "dir r", "to 410", "jump 30", "grounded", "dir r", "wait 200"],
             ["Flat", "WallR"]),
            ("walk into the last dome: crushed into the lintel spikes (A2)",
             ["dir r", "to 354", "dir 0", "wait 80", "dir r", "to 410", "jump 30", "grounded", "to 545", "dir 0",
              "wait 200", "dir r", "to 652", "dir 0", "launched", "wait 20", "dir r", "grounded", "to 1200", "wait 60"],
             ["Lintel"]),
        ],
        "why": "The reference is a calm D3 finale; ours makes the growth a positioning task and ends with a hop under spikes.",
        "decisions": [
            "Tiny's jump reached y 533, the dome bottom 492 was out of reach → dome bottom 538 (standing normal Nib clears it by 2 pt)",
            "A pad shown inside the flat body pinned it into the floor → pad shows on form_reverted in a flush slot; shaft opens at the peak",
            "Static slab rects covered the hole and the shaft → slabs split around them",
            "Owner 2026-12-16: dome triggers 30 × 18; Stal bottom 490 → 520; lintel hop window x 986–1058",
        ],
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
