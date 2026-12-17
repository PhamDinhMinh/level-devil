# Level 012 · Flight (D3–D5). Phase 4.3 Batch 03. DRAFT (pre Design Gate): not for production; every
# stage waits for the owner's review and the phone checks listed in "decisions" (UNKNOWN).
# Reference: reference L12, measured in docs/research/batch03_l12_measured.md (flight model §A, stages §B).
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2 (baseline_physics), Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn,
# flight_rule, bumper.
#
# Flight (every stage): the measured first regime (§A4 "fresh"): gravity 2980 pt/s², a flap SETS vy = −566,
# auto-run 194 pt/s started by the first jump press, unlimited flaps, no cooldown, no air steering. The
# second regime (gravity 2350, flap −494, fall cap 7 cap px/frame = 600 pt/s) starts at the first bumper
# turn in 012·2, 012·4 and 012·5 (D16, owner-approved 2026-12-17: ControlRule.flight_turn_*; §A4: every S2,
# S4 and S5 life is uncapped before its first bumper turn and capped after it); 012·1 and 012·3 have no
# measured switch and stay on the first regime. 012·4 / 012·5 win back the easier regime with added rows (A3).
# Fall cap: none measured (≥ 1490 pt/s seen) → flight_max_fall 1490.
# Ground start (012-1 / 012-9, 7 observations): on the ground the first L / R press also starts the auto-run, in
# the stage's run direction (not the pressed one; ControlRule.flight_ground_start). D16 (N2 phone check,
# owner-approved 2026-12-17): a ground press in the other direction gives one 9 pt step that way, then the run
# goes on even while it is held (ControlRule.flight_press_step; 012·3: no step). No wall-turn rule exists (the
# measured "wall turns" were L releases).
# Units: reference play px ≈ our pt 1:1. Turns (owner playtest 2026-12-17): a stub turns Nib only on real contact
# with the stub itself (bumper rect = the stub, margin 0, 0.5 pt contact on every side), not 27 pt before it
# (§A5's measured margin) and not at the block's full height. Stubs are drawn in the shared nub look (nub = True,
# SunsetMint.draw_nub: a rounded little ledge of the terrain material; the owner rejected the dark stone-mover
# look, "no black lump, like the picture"); 012·3's stub and 012·4's
# turn ledge (once the door has left it) are not drawn at all (owner request) but still turn Nib on contact.
# A bumper rides each stub (attach_to): a hidden (retracted) stub turns nobody (§A5). A stub armed later is
# gated by the trap that arms it (armed_by), so its hold zones (follow its block, retract on its own turn
# +0.05 s: a 1 pt contact strip at its tip, after the bumper has turned Nib) only count from then.
# Doors: the reference enters the door on overlap while flying, so every door here is enter_airborne
# (ExitDoor.enter_airborne / MovingExit.door_enter_airborne): reached on overlap in the air or standing.
# Bot: a flight route is open-loop taps ("jump 2" = one press, "wait N" frames between), planned on a model of
# the flight integration and checked by suite 19 (fixed 60 fps, deterministic).

LEVEL = {
    "name": "Flight",
    "reference": "reference L12",
    "goal": "Nib flies: every tap is a flap, the run never stops, and only the stubs turn him around.",
    "tags": ["controls", "bumper", "chain", "relocate", "sequence"],
}

KILL_Y = 760.0
PRESS_STEP = 9.0                  # D16: a ground L / R press steps 3 cap px (≈ 9 pt), then the run goes on (012·4 sample)
REGIME2 = {"flight_turn_gravity": 2350.0, "flight_turn_flap": -494.0, "flight_turn_max_fall": 600.0}   # §A4, D16
CEIL = r(0, 0, 1296, 48)          # the top bar (reference cap y 0–16) is a ceiling in every stage
FLY = {"flap_velocity": -566.0, "flight_gravity": 2980.0, "flight_max_fall": 1490.0, "flight_speed": 194.0,
       "flight_ground_start": True, "flight_press_step": PRESS_STEP, "show_cue": False,
       "flight_start_dir": 1}     # the stage's run direction (012·3: −1); Nib stands facing it
CONTACT = 0.5                     # owner 2026-12-17: a turn needs contact with the stub (any side, 0.5 pt)
NO_ZONE = r(0, 0, 0, 0)


def props(**kw):
    p = ref_props(576.0)
    p["open_sides"] = True        # §A5: no side walls; leaving the room sideways kills
    p.update(kw)
    return p


def fly(**kw):
    p = dict(FLY)
    p.update(kw)
    return flight_rule("Flight", **p)


def rule(name, speed, **kw):
    """A flight-number change fired by a chain (not the base rule)."""
    p = dict(FLY, script="control_rule", apply_base=False, fire_flight="on", flight_speed=speed)
    p.update(kw)
    return ("trap", name, p)


def block(name, rect, steps=None, **kw):
    """A terrain-look moving block (VTC: drawn as terrain at rest)."""
    p = {"script": "moving_block", "block_rect": rect, "stone": False}
    if steps:
        p["steps"] = steps
    p.update(kw)
    return ("trap", name, p)


def pop_spikes(name, x, base, n, **kw):
    """A hidden 15 pt row flush under the surface `base`; it stays up once fired."""
    p = {"script": "hidden_spikes", "spikes_pos": v(x, base - 15.0), "count": n, "tall": True,
         "visual_hazard": True, "up_time": -1.0}
    p.update(kw)
    return ("trap", name, p)


def face_teeth(name, x_face, y, n, wall_dir, **kw):
    """A hidden tooth column (n × 24 pt) in a pillar face at x_face. wall_dir 1 = on a right face (teeth point
    right), −1 = on a left face (teeth point left)."""
    x = x_face if wall_dir > 0 else x_face - 12.0
    p = {"script": "hidden_spikes", "spikes_pos": v(x, y), "count": n, "wall_dir": wall_dir,
         "visual_hazard": True, "up_time": -1.0, "pop_time": 0.05}
    p.update(kw)
    return ("trap", name, p)


def stub(name, rect, out, arm=None, moves=(), turn_zone=None, retract_on=None, **kw):
    """A stub nub on a block face (`out` = +1 sticks out to the right, −1 to the left).
    arm: the trap whose trigger arms (shows) it; None = armed at spawn. moves: [(hold zone, step)] its block's
    moves it follows (the step's "to" is the offset from its rest place). turn_zone: its turn region; the stub
    retracts into the face 0.05 s after Nib enters it. retract_on: a spawn-armed stub retracts on that
    bumper's first turn instead."""
    steps, holds = [], []
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "nub": True, "nub_base": v(-out, 0),
         "crush": False, "behind_terrain": True}
    off = v(0, 0)
    if arm is not None:
        p.update(start_hidden=True, fire_with=Path("../" + arm), chain_delay=0.01, armed_by=Path("../" + arm))
        steps.append({"to": v(0, 0), "time": 0.01})
    for zone, st in moves:
        holds.append(zone)
        steps.append(dict(st, hold=len(holds) - 1))
        off = st["to"]
    back = {"wait": 0.05, "to": v(off[0] - rect[2] * out, off[1]), "time": 0.05, "hide": True}
    if turn_zone is not None:
        holds.append(turn_zone)
        steps.append(dict(back, hold=len(holds) - 1))
    if retract_on is not None:
        p["fire_with"] = Path("../" + retract_on)
        steps.append(back)
    p["steps"] = steps
    if holds:
        p["hold_triggers"] = holds
    p.update(kw)
    return ("trap", name, p)


def bump(name, rect, stub_name=None, margin=0.0, **kw):
    """A turn on contact with `rect` (the stub's own shape): margin 0 = the face, v_margin = top / bottom."""
    if stub_name:
        kw["attach_to"] = Path("../" + stub_name)
    kw.setdefault("v_margin", CONTACT)
    return bumper(name, rect, margin=margin, **kw)


def tip(rect, out):
    """The 1 pt contact strip at a stub's tip (`out` = +1 tip on the right, −1 on the left): Nib is in it only
    while he touches the stub (its retract hold zone)."""
    x = rect[0] + rect[2] if out > 0 else rect[0] - 1.0
    return r(x, rect[1], 1, rect[3])


def taps(waits, end=None, pre=()):
    """Bot taps: one "jump 2" (a flap press) after each wait (frames; 0 = none). end: a closing line.
    pre: lines run first (after landing), e.g. a walk to the take-off point."""
    out = ["grounded"] + list(pre)
    for w in waits:
        if w:
            out.append("wait %d" % w)
        out.append("jump 2")
    out.append(end or "clear 120")
    return out


def line(x, w=24.0, y=48.0, h=672.0):
    """A vertical trigger line (the zone Nib's collider enters)."""
    return r(x, y, w, h)


# ================================================================================================
# Bot tap schedules (frames between presses), planned on the flight model; suite 19 checks them.
# ================================================================================================
W1 = [0, 10, 10, 20, 21, 20, 21, 21, 21, 20, 21, 21, 21, 21, 20]
W1_HIGH = [0] + [10] * 35
W1_LOW = [0, 25, 20, 21, 20, 21, 21, 21, 21, 20, 21, 21, 21, 21]
_W2 = [0, 38, 17, 21, 21, 21, 21, 20, 21, 21, 21, 20]                     # to the B2 stub (contact, feet ≈ 350-405)
_W2B = _W2 + [33, 22, 24, 23, 23, 23, 24, 23, 23, 23, 23, 24]              # + 2nd regime, under the ledge to the wall stub
_W2C = _W2B + [11, 11, 11, 11, 11, 21, 24, 23, 23, 23, 24, 23, 23, 21]     # + climb to the B1 stub (last flap off the turn frame)
W2 = _W2C + [33, 23, 23, 23, 24, 23, 23, 23, 23, 28]                       # + down onto the ledge, run in
W2_ABOVE = [0, 34, 19, 21, 21, 21, 21, 20, 21, 21, 21, 21, 20, 21, 21, 21]   # D16: above B2's height, no turn
W2_HIGH = _W2 + [18, 11, 11, 11, 11, 11, 16] + [21] * 10
W2_LOW = _W2B + [28, 22, 23, 24, 23, 23, 23, 24, 23, 23, 23, 23, 24, 23]
W2_OVER = _W2C + [17, 24, 23, 23, 23, 24, 23, 23, 23, 24, 23, 23, 23]
W2_LID = _W2C + [30, 23, 24, 23, 23, 23, 23, 24, 23, 23, 23]
_W3 = [0, 22, 20, 21, 21, 20, 21, 21, 21, 21, 20, 21, 21, 21]               # to the stub (contact)
W3 = _W3 + [13, 19, 21, 21, 21, 20, 21, 21, 21, 21, 13, 22, 21, 20, 21, 21, 21, 20, 21, 21, 21, 21, 20, 21, 21]  # under the spur
W3_SPUR = _W3 + [10, 22, 21, 20, 21, 21, 21, 21]                            # back at the take-off height
W3_LOW = _W3 + [35, 18, 21, 21, 21]
W3_HIGH = _W3 + [10, 10, 10, 10]
W3_UNDER = [0, 28, 20, 21, 21, 21, 20, 21, 21, 21, 21, 20, 21, 21]
_W4 = [0, 1, 1, 1, 1, 19, 21, 43, 21, 10, 10, 10, 71, 10, 10, 10, 16, 25]
_W4T = _W4 + [21, 21]                                                       # to the right-ledge turn (2nd regime after it)
W4 = _W4T + [32, 0, 18, 18, 22, 2, 20, 45, 5, 9, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,   # D16: re-planned on the
             1, 43, 17, 3, 0, 0, 0, 1, 18, 2, 24]                                         # 2nd regime; A3: P1's new gap
W4_OVER = _W4 + [21, 21, 24, 13, 21, 21, 21]
W4_P7 = _W4 + [39, 21, 21, 21, 21, 20, 21, 21, 21, 20, 21]
W4_P6 = _W4T + [32, 0, 0, 11, 23]
W4_P1OLD = _W4T + [32, 16, 21, 31, 10, 21, 52, 10, 10, 10, 10, 17, 54]      # A3: back at P1's old gap height
_W5 = [0, 18, 21, 21, 21, 21, 21, 20, 21, 21, 21, 20, 21, 21, 21, 21, 20]   # to the R3 stub (2nd regime after it)
_W5B = _W5 + [10, 11, 21, 24, 23, 23, 24, 23, 23, 23, 23, 24, 23, 23, 23]    # + to the L2 stub
_W5C = _W5B + [15, 11, 18, 24, 23, 23, 24, 23, 23, 23, 23, 24]              # + high past R1's line, to the R2 stub
_W5D = _W5C + [36, 23, 23, 11, 11, 15, 24, 23, 24, 23, 23, 23, 24, 23, 23, 23, 23, 24]   # + to the L1 stub
_W5E = _W5D + [16, 4, 0, 0, 11, 11, 11]                                     # + climb to the ceiling
W5 = _W5E + [6] * 27 + [10, 14, 14, 14, 14, 14, 14, 14, 14, 34, 23, 23, 18, 11, 11]   # ceiling stub, A3 dive, door
W5_CEIL = _W5E + [6] * 48                                                   # A3: hug the ceiling back
W5_L2LOW = _W5 + [10, 24, 23, 24, 23, 23, 23, 24, 23, 23, 23, 23, 24, 23, 23]
W5_R2HIGH = _W5C + [27, 23, 24, 23]
W5_L1LOW = _W5C + [36, 23, 23, 11, 20, 24, 23, 23, 23, 23, 24, 23, 23, 23, 23, 24, 23, 23]
W5_R1HIGH = _W5B + [15, 11, 11, 11, 16, 24, 23, 24, 23, 23, 23, 23, 24, 23, 23, 21, 11, 17]   # over R1 after its slide
W5_R1LURE = _W5D + [16, 4, 0, 0, 18, 24, 23, 23, 24, 23, 23, 23, 23, 24, 23, 23, 23, 23]


# ---- 012·4 pillar comb: 7 pillars from the ceiling to below the room, pitch 144, one 96 pt gap each -----------
P_X = [240.0 + 144.0 * k for k in range(7)]
P_GAP = [(264, 360), (360, 456), (168, 264), (456, 552), (264, 360), (312, 408), (312, 408)]
P_BOTTOM = 800.0


def pillar_solids(skip=()):
    out = []
    for k, (x, (a, b)) in enumerate(zip(P_X, P_GAP)):
        if k in skip:
            continue
        out += [r(x, 48, 48, a - 48), r(x, b, 48, P_BOTTOM - b)]
    return out


def right_face(k):
    return P_X[k] + 48.0


P1_LINE = line(480)   # 012·4 A3: on the way back, Nib's left edge 504 (just out of P3's gap) lifts P1's gap


# ---- 012·5 bumper room ------------------------------------------------------------------------------------------
L_LINE = line(213)                 # Nib's left edge 189 pt out from the left blocks (§B S5: x0 ≈ 136 cap)
R1_LINE = line(965, h=288)         # his right edge 283 pt short of R1, in the upper half (§B S5: x1 ≈ 391 cap)
R2_LINE = line(1098)               # A1
# Stub lengths (owner playtest 2026-12-17, 'one short, one long': ours were 12 on the blocks and 24 on the wall,
# 1 : 2): the reference ratio, measured §A5 / §B S2 / §B S5: block stubs 4–6 cap px out (S5 R3 / L2: 6) ≈ 17 pt,
# the 012·2 left-wall stub 7 cap px ≈ 20 pt, 6 : 7 → 18 and 21 pt on the 3 pt grid. Heights unchanged (24).
STUB_OUT, WALL_STUB_OUT = 18.0, 21.0
L2_TURN = tip(r(48, 372, STUB_OUT, 24), 1)     # contact strips at the stubs' tips (raised / dropped places)
L1_TURN = tip(r(48, 228, STUB_OUT, 24), 1)
R2_TURN = tip(r(1248 - STUB_OUT, 372, STUB_OUT, 24), -1)
CEIL_TURN = r(960, 66, 36, 1)            # the contact strip under the ceiling stub's bottom
S5_TEETH_X, S5_TEETH_LINE = 192.0, 384.0   # 012·5 A3: teeth x 192–432, fire at Nib's left edge 408 (heading left)

B2_STUB, B1_STUB = r(1056 - STUB_OUT, 348, STUB_OUT, 24), r(1056 - STUB_OUT, 180, STUB_OUT, 24)   # on B2 / B1's left faces
B3_STUB = r(1056 - STUB_OUT, 516, STUB_OUT, 24)
WALL_STUB = r(48, 456, WALL_STUB_OUT, 24)                                     # 012·2 left-wall stub (under the ledge)

CEIL_TEETH_LINE = 792.0  # D3: 012·1 A1 fires with Nib's right edge 24 pt under the teeth (was x 612)
# 012·3 left piece (reference §B S3 x0-57 y337-383 play; frames s3a/s3b): a small wall block at the left edge
# (cap x56-69 ≈ 39 pt, 46 tall) with a rounded stub in the middle of its right face (cap x70-75 ≈ 18 pt, ≈ 8 cap tall)
S3_WALL = r(0, 312, 39, 48)
S3_STUB = r(39, 324, STUB_OUT, 24)
# the pedestal-slide hold zone (A2): a 6 pt strip in front of the stub tip, the stub's height ± 1 pt, so a turn on
# the stub's top or bottom edge counts too (a 1 pt tip strip missed a bottom-edge turn: the pedestal stayed put)
S3_HOLD = r(39 + STUB_OUT, 323, 6, 26)
S3_SPUR_X, S3_SPUR_DROP, S3_SPUR_LINE = 600.0, 240.0, 456.0   # 012·3 A1: hazard bottom 84 + 8 + 240 = y 332

STAGES = [
    # 012·1 Rising Ledge — R1 no floor: walking or jumping off the start ledge falls out; flapping is the
    # verb; R2 the door ledge and its door rise 144 pt in 0.17 s when Nib's left edge is 111 pt short of the
    # ledge face; R3 the right side is open: flying over the raised ledge exits the room (death); (the old
    # R4 wall turn is gone: no reference support, 012-9). A1 teeth drop out of the ceiling over the last third
    # of the gap once Nib is under them (a height band with the rising ledge; a ceiling flyer is cut); A2 two teeth pop on the raised ledge's front half
    # 0.2 s after it stops (land deep, by the door).
    {
        "spawn": v(108, 432), "kill_y": KILL_Y, "props": props(),
        "solids": [CEIL, r(0, 48, 48, 672), r(48, 432, 96, 48)],
        "nodes": [
            fly(),
            block("Ledge", r(1056, 480, 144, 48), [{"to": v(0, -144), "time": 0.17}], trigger_rect=line(969)),
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(1152, 480), v(1152, 336)],
                              "triggers": [], "hop_arcs": [0.0], "hop_times": [0.17],
                              "fire_with": Path("../Ledge"), "door_enter_airborne": True}),
            ("trap", "CeilTeeth", {"script": "sliding_hazard", "spikes_pos": v(768, 48), "count": 10,
                                   "ceiling": True, "start_hidden": True, "offset": v(0, 132),
                                   "rise_time": 0.06, "move_time": 0.3, "visual_hazard": True,
                                   "trigger_rect": line(CEIL_TEETH_LINE)}),
            pop_spikes("LandTeeth", 1056, 336, 2, reveal_on_fire=True, trigger_rect=NO_ZONE,
                       fire_with=Path("../Ledge"), chain_delay=0.37, pop_time=0.05),
        ],
        "def": {
            "difficulty": 3,
            "goal": "Find the flap, cross the gap in the band under the dropped teeth, and land deep on the risen ledge.",
            "mechanic": "control_rule",
            "tags": ["controls", "first_contact", "floor", "relocate", "spikes", "hidden", "ceiling", "timing"],
            "par": 7.0, "deaths": (3, 8), "naive_dies": True,
            "solution": taps(W1),
        },
        "name": "Rising Ledge",
        "map": [
            ("R1", "No floor: the gap is far wider than a jump; walking or jumping off the start ledge falls out",
             ["@terrain", "Flight"], "RETAINED"),
            ("R2", "The door ledge and its door rise 144 pt in 0.17 s when Nib's left edge is 111 pt short of it",
             ["Ledge", "Door"], "RETAINED"),
            ("R3", "Open right side: flying over the raised ledge leaves the room (death)", ["@stage.open_sides"],
             "RETAINED"),
            ("A1", "Teeth drop 132 pt out of the ceiling over x 768–1008 once Nib is under their left end: a "
                   "ceiling flyer is cut; fly the band between them and the risen ledge", ["CeilTeeth"], "ADDED"),
            ("A2", "Two teeth pop on the risen ledge's front half 0.2 s after it stops: land by the door",
             ["LandTeeth"], "ADDED"),
        ],
        "wrong": [
            ("walk off the start ledge", ["dir r", "to 300"], []),
            ("tap L once and let go: the run goes on right off the ledge", ["dir l", "wait 3", "dir 0", "wait 120"],
             []),
            ("hold L from the spawn (playtest 2026-12-17): one step left, then the run goes right off the ledge "
             "while L is still held", ["dir l", "wait 150"], []),
            ("one ground jump, no flap", ["jump 2", "wait 120"], []),
            ("fly along the ceiling: the teeth drop onto him", taps(W1_HIGH, "wait 60"), ["CeilTeeth"]),
            ("fly low at the ledge's old height", taps(W1_LOW, "wait 120"), ["Ledge"]),
        ],
        "why": "Same rising ledge and open edge, plus a height band (ceiling teeth) and a short landing (teeth).",
        "decisions": [
            "012-8 (phone check 2026-12-17, 3 low lives): a LOW approach raises the ledge too, at the same distance "
            "(x0 ≈ 400–403 cap, also fully below the ledge's bottom); the low flyer then passed under the risen ledge "
            "and died at the right edge → the full-height x line is confirmed. Wrong route 'fly low at the ledge's "
            "old height' ends the same way (under the risen ledge, out of the room or the bottom)",
            "012-9 (CLEAR; 012-1 flight_ground_start and the R4 removal D7 ratified 2026-12-17): the old R4 'a started run turns 57 pt before the left wall' is removed with its bumper: "
            "the measured turns were L releases (012-1), no frame shows a wall turn",
            "D16 (N2, phone check 2026-12-17, owner-approved 2026-12-17): a held L on the ground gives one 3 cap px "
            "(≈ 9 pt) step left, then the run goes right while L is still held (012·4 sample; no move while held) → "
            "flight_press_step 9. A left wall at Nib's height in 012·1 itself was not tried",
            "Door: entered on overlap in flight, as the reference (enter_airborne)",
            "Owner playtest 2026-12-17: a HELD L at the start sent Nib left for good (the first frame after a "
            "(re)spawn is airborne, a pre-run walk there turned him left and the run then started left from that "
            "facing). Fixed: before the run L / R never walk or turn him in ground-start mode, and the start "
            "direction is set (flight_start_dir 1): L or R → one 9 pt step, then the run goes right off the ledge, "
            "as in the reference. Wrong route 'hold L from the spawn' and suite 31 cover the held press",
            "D3 (owner-approved 2026-12-17, option A): the first draft's teeth finished dropping (x 612 line + 0.36 s) "
            "before a ceiling flyer reached them, so he passed ABOVE them and could drop into the door. Now A1 fires "
            "when Nib's right edge reaches x 792 (his whole collider under the teeth' left end, at any height): the "
            "teeth sweep down 132 pt in 0.36 s while he moves ≈ 70 pt on, still under them, so a ceiling flyer is cut "
            "and a band flyer (head below y 192) is not. Nothing changes at frame 0 (VTC: hidden in the ceiling until "
            "they move). Wrong route 'fly along the ceiling: the teeth drop onto him' dies by them",
            "Flight regime: first measured regime only (no bumper turn in this stage; D16 second regime is 012·2)",
        ],
    },
    # 012·2 Pillar Drop — R1 Nib starts on a pillar; the door sits below, walled in by the pillar (our lid over
    # it); R2 B2's stub (armed at spawn) turns a rightward flyer at B2's own height, then retracts (D16); after
    # that turn the flight runs in the second regime (heavier fall, 600 pt/s cap, §A4); R3 the left-wall stub turns him (below the ledge), the pillar retracts up and B3's stub arms;
    # R4 B3 runs off to the right (≈ 260 pt/s) as he heads for it, B1's stub arms at the same moment (a low
    # flyer follows B3 out); R5 B1's stub turns him and retracts; R6 back over the pillar's old place to the
    # door (flying over it leaves the room). A1 teeth pop out of the lid's right face 0.3 s after the B1 turn:
    # come down onto the ledge before the lid.
    {
        "spawn": v(120, 144), "kill_y": KILL_Y, "props": props(),
        "solids": [CEIL, r(0, 336, 144, 48), r(0, 240, 96, 48), r(0, 384, 48, 144),
                   r(1056, 168, 48, 48), r(1056, 336, 48, 48)],
        "nodes": [
            fly(**REGIME2),
            block("Pillar", r(96, 144, 48, 192), [{"to": v(0, -288), "time": 0.96, "hide": True}], behind_terrain=True,
                  fire_with=Path("../WallTurn")),
            stub("B2Stub", B2_STUB, -1, retract_on="B2Turn"),
            bump("B2Turn", B2_STUB, "B2Stub", side=1),
            stub("WallStub", WALL_STUB, 1),
            bump("WallTurn", WALL_STUB, "WallStub", side=-1),
            block("B3", r(1056, 504, 48, 48), [{"to": v(300, 0), "time": 1.15, "hide": True}],
                  trigger_rect=line(962), zone_dir=1, armed_by=Path("../WallTurn")),
            stub("B3Stub", B3_STUB, -1, arm="WallTurn",
                 moves=[(line(962), {"to": v(300, 0), "time": 1.15, "hide": True})]),
            bump("B3Turn", B3_STUB, "B3Stub", side=1),
            stub("B1Stub", B1_STUB, -1, arm="B3", turn_zone=tip(B1_STUB, -1)),
            bump("B1Turn", B1_STUB, "B1Stub", side=1),
            face_teeth("LidTeeth", 96, 240, 2, 1, trigger_rect=NO_ZONE, fire_with=Path("../B1Turn"),
                       chain_delay=0.3),
            ("exit", "Exit", {"position": v(48, 336), "enter_airborne": True}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Loop the room on the stubs (B2, the wall, B1) to free the door, then drop in by the lid.",
            "mechanic": "bumper",
            "tags": ["bumper", "controls", "chain", "relocate", "hidden", "spikes", "sequence", "direction_reversal",
                     "bait"],
            "par": 21.0, "deaths": (3, 7), "naive_dies": True,
            "solution": taps(W2),
        },
        "name": "Pillar Drop",
        "map": [
            ("R1", "Start on a pillar; the door is below, walled in by the pillar (and our lid) until it goes",
             ["@terrain", "@spawn", "Pillar", "Flight"], "RETAINED"),
            ("R2", "B2's stub, armed at spawn, turns a rightward flyer at B2's own height and retracts; after the "
                   "turn the fall is capped harder (second regime, 600 pt/s)", ["B2Stub", "B2Turn", "Flight"],
             "RETAINED"),
            ("R3", "The left-wall stub (under the ledge) turns him; the pillar retracts up (300 pt/s) and B3's "
                   "stub arms", ["WallStub", "WallTurn", "Pillar", "B3Stub"], "RETAINED"),
            ("R4", "Heading right, B3 runs off the room (≈ 260 pt/s, 1.15 s) and B1's stub arms: a low flyer "
                   "follows B3 out", ["B3", "B3Stub", "B3Turn", "B1Stub"], "RETAINED"),
            ("R5", "B1's stub turns him (at B1's height) and retracts", ["B1Turn", "B1Stub"], "RETAINED"),
            ("R6", "Back over the pillar's old place down to the door; flying over the door leaves the room",
             ["@exit", "@stage.open_sides"], "RETAINED"),
            ("A1", "Teeth pop out of the lid's right face 0.3 s after the B1 turn: land on the open ledge before "
                   "the lid, then run in", ["LidTeeth"], "ADDED"),
        ],
        "wrong": [
            ("walk off the pillar", ["dir l", "to 40"], []),
            ("tap L on the pillar and let go: the run goes on right off it", ["dir l", "wait 3", "dir 0", "wait 120"],
             []),
            ("fly in above B2 (between B1 and B2): the stub only turns at B2's height, out of the room",
             taps(W2_ABOVE, "wait 240"), []),
            ("fly left over the pillar before it goes", taps(W2_HIGH, "wait 240"), ["B2Turn"]),
            ("stay low after the wall turn: follow B3 out", taps(W2_LOW, "wait 240"), ["B3", "B3Stub"]),
            ("fly over the lid and the door", taps(W2_OVER, "wait 240"), ["B1Turn"]),
            ("come in high: the lid's teeth", taps(W2_LID, "wait 240"), ["LidTeeth"]),
        ],
        "why": "The same three-stub loop; the door is a landing (not an overlap) under a lid whose face grows teeth.",
        "decisions": [
            "Design: a terrain lid over the door (ours, harmless) — re-justified for D16: the old held-L walk-in "
            "basis is gone (a ground press now steps 9 pt and the run goes on). The lid stays as the reference R1 "
            "'door walled in by the pillar' made solid from above, so the door is a landing under it, reached "
            "only from the right once the pillar is gone (§B S2); it also carries A1's teeth",
            "Design: a pillar that comes back down to leave a 96 pt slot (first idea for A1) cannot be flown "
            "(a flap always rises 54 pt) → A1 is the lid's tooth column instead",
            "D16 (owner-approved 2026-12-17): B2's stub turns only a flyer at B2's own height (feet 330–396); the "
            "old band (B1's foot to B2's foot, from y 73–143 cap) mixed B1 and B2 turns (§B S2 step 2 note). A "
            "flyer between B1 and B2 is not turned and leaves the room (wrong route)",
            "012-5 / D16 (owner-approved 2026-12-17): after the B2 turn the flight switches to the second regime "
            "(gravity 2350, flap −494, fall cap 7 cap px/frame = 600 pt/s, §A4); bot taps re-planned on it",
            "012-7 resolved (owner 2026-12-17): the ground L / R press gives one 9 pt step, then the auto-run "
            "continues (flight_press_step)",
            "Owner playtest 2026-12-17: a stub turns Nib only on contact with the stub itself (any side, 0.5 pt), "
            "not 27 pt before it (§A5's measured margin, whose true shape stays UNKNOWN §C2) and not over the "
            "block's full height: the B2 band is now feet 348–408 (stub y 348–372), still only at B2's own height; "
            "touching a bare block face never turns (he slides along it, as a pillar). Harder than the reference "
            "(later, narrower turns); taps re-planned. The left-wall stub is a stub node too (was terrain)",
            "Owner playtest 2026-12-17: stubs are drawn in the shared nub look of the L014 buttons and L015 switches "
            "(moving_block nub, SunsetMint.draw_nub): a rounded little ledge of the terrain material sticking out of "
            "its face, 3 pt mint top and dark-teal edge line, teal body, dark-teal underside, pixel-cut outer corners, "
            "drawn behind the terrain so a retract slides it into the face. The first draft's terrain-linked 12 × 24 "
            "nubs (a 9 pt mint top) looked ugly and the dark stone-mover look that replaced them was rejected ('a "
            "black lump'); visible = what they are (VTC)",
            "Stub lengths (owner playtest 2026-12-17, 'one short, one long', owner chose the reference ratio): the "
            "block stubs were 12 pt out and the left-wall stub 24 (1 : 2); the reference has 4–6 cap px on the "
            "blocks (≈ 17 pt) and 7 on the wall (≈ 20 pt), 6 : 7. Now 18 (B1 / B2 / B3) and 21 (wall), heights "
            "unchanged: B2 / B1 / B3 turn 6 pt earlier, the wall stub 3 pt later; taps checked",
            "Door: entered on overlap in flight, as the reference (enter_airborne)",
            "Pillar: up 288 pt at 300 pt/s into the ceiling, then hidden (no collision box left outside the room)",
        ],
    },
    # 012·3 Closing Spikes — R1 spike rows above and below; Nib starts by the door on a block, flight starts
    # to the left (a ground L / R press runs left at once, no step: D16 phone check); R2 the block shrinks to
    # a pedestal under the door on his first move (ground walk or take-off, 1.45 s); R3 the left-wall stub
    # turns him; R4 that turn starts the rows closing (18.6 pt/s each, linear); R5 6.9 s later the door and
    # pedestal slide 48 pt right (1.47 s); R6 after the turn his run slows to ≈ 71 pt/s within ≈ 4 s (two
    # steps); the rows are slab edges (terrain slabs grow with them). A1 on the way back two teeth drop out of
    # the ceiling over x 600–648 (head must pass below y 332); A2 the pedestal thins to 36 pt as it slides.
    {
        "spawn": v(1032, 384), "kill_y": KILL_Y, "props": props(),
        "solids": [r(0, 0, 1296, 84), r(0, 639, 1296, 81), S3_WALL],
        "nodes": [
            fly(flight_start_dir=-1, flight_press_step=0.0),
            ("trap", "CeilRow", {"script": "sliding_hazard", "spikes_pos": v(0, 84), "count": 54, "ceiling": True,
                                 "offset": v(0, 264), "move_time": 14.19, "linear": True, "visual_hazard": True,
                                 "fire_with": Path("../StubTurn")}),
            ("trap", "FloorRow", {"script": "sliding_hazard", "spikes_pos": v(0, 624), "count": 54, "tall": True,
                                  "offset": v(0, -264), "move_time": 14.19, "linear": True, "visual_hazard": True,
                                  "fire_with": Path("../StubTurn")}),
            block("CeilSlab", r(0, 0, 1296, 84), [{"to": v(0, 0), "time": 14.19, "size": v(1296, 348)}],
                  crush=False, solid=False, behind_terrain=True, fire_with=Path("../StubTurn")),
            block("FloorSlab", r(0, 639, 1296, 81), [{"to": v(0, -264), "time": 14.19, "size": v(1296, 345)}],
                  crush=False, solid=False, behind_terrain=True, fire_with=Path("../StubTurn")),
            block("Block", r(1008, 384, 144, 48),
                  [{"to": v(0, 0), "time": 1.45, "size": v(48, 48)},
                   {"hold": 0, "wait": 6.9, "to": v(48, 0), "time": 1.47, "size": v(36, 48)}],
                  trigger_rect=r(1008, 300, 144, 84), zone_dir=-1,
                  hold_triggers=[S3_HOLD]),
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(1080, 384), v(1128, 384)], "triggers": [],
                              "hop_arcs": [0.0], "hop_times": [1.47], "hop_open": [True],
                              "fire_with": Path("../StubTurn"), "chain_delay": 6.9, "door_enter_airborne": True}),
            stub("Stub", S3_STUB, 1),                             # the reference wall block + stub (owner re-check)
            bump("StubTurn", S3_STUB, "Stub", side=-1),           # turns on contact with the stub, as 012·2
            rule("Slow1", 130.0, flight_press_step=0.0, fire_with=Path("../StubTurn"), chain_delay=2.3),
            rule("Slow2", 71.0, flight_press_step=0.0, fire_with=Path("../StubTurn"), chain_delay=3.8),
            ("trap", "CeilSpur", {"script": "sliding_hazard", "spikes_pos": v(S3_SPUR_X, 84), "count": 2,
                                  "ceiling": True, "start_hidden": True, "offset": v(0, S3_SPUR_DROP),
                                  "rise_time": 0.06, "move_time": 0.4, "visual_hazard": True,
                                  "trigger_rect": line(S3_SPUR_LINE), "zone_dir": 1}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Fly left to the stub, then ride the slowing run back between the closing rows onto the moved pedestal.",
            "mechanic": "sliding_hazard",
            "tags": ["bumper", "controls", "chain", "spikes", "timed", "relocate", "size", "hidden", "keep_moving"],
            "par": 16.0, "deaths": (2, 5), "naive_dies": True,
            "solution": taps(W3),
        },
        "name": "Closing Spikes",
        "map": [
            ("R1", "Spike rows above and below; Nib starts on a block by the door facing left, the run starts to "
                   "the left",
             ["CeilRow", "FloorRow", "Flight"], "RETAINED"),
            ("R2", "The block shrinks to a pedestal under the door on Nib's first move (a ground walk or the "
                   "take-off; 1.45 s), not while he stands",
             ["Block"], "RETAINED"),
            ("R3", "The stub on the small wall block at the left edge turns him (open sides: under or over it "
                   "leaves the room)", ["Stub", "StubTurn", "@stage.open_sides"], "RETAINED"),
            ("R4", "That turn starts both rows closing at 18.6 pt/s each (full close ≈ 14 s); the rows are the edges "
                   "of terrain slabs that grow with them", ["CeilRow", "FloorRow", "CeilSlab", "FloorSlab"],
             "RETAINED"),
            ("R5", "6.9 s after the turn the door and its pedestal slide 48 pt right in 1.47 s", ["Door", "Block"],
             "RETAINED"),
            ("R6", "After the turn the run slows to ≈ 71 pt/s within ≈ 4 s (approximated in two steps)",
             ["Slow1", "Slow2"], "RETAINED"),
            ("A1", "On the way back two teeth drop 240 pt out of the ceiling over x 600–648 once Nib passes x 456: "
                   "dip under them (head below y 332), then climb back to the door", ["CeilSpur"], "ADDED"),
            ("A2", "The pedestal thins from 48 to 36 pt as it slides: a shorter landing", ["Block"], "ADDED"),
        ],
        "wrong": [
            ("press R on the block: the run starts left (no step), the block shrinks, off its edge",
             ["dir r", "wait 3", "dir 0", "wait 60"], ["Block"]),
            ("come back at the take-off height: the ceiling spur", taps(W3_SPUR, "wait 240"),
             ["StubTurn", "CeilSpur"]),
            ("fly under the stub", taps(W3_UNDER, "wait 240"), []),
            ("come back low", taps(W3_LOW, "wait 240"), ["StubTurn", "FloorRow"]),
            ("come back high", taps(W3_HIGH, "wait 240"), ["StubTurn", "CeilRow"]),
        ],
        "why": "Same closing room, slide and slowdown; the way back dips under a ceiling spur and the moved pedestal is "
               "thinner.",
        "decisions": [
            "UNKNOWN (deferred, owner-approved 2026-12-17) 012-11: is the door enterable BEFORE the stub turn? "
            "Hardest reading kept: no route reaches the door before the turn (an R press runs left at once)",
            "D16 (owner-approved 2026-12-17): a ground L / R press starts the run left with no step (phone check: a "
            "held R moved Nib left from the first frame) → flight_press_step 0 here",
            "D16 / C3 (phone check c04@22.85–22.92): the block starts shrinking on the first ground walk, not only "
            "after take-off → its zone fires on any leftward move inside it (zone_dir −1); wrong route 'press R "
            "on the block' fires it",
            "D16: the old A1 WalkTeeth (a tooth for a rightward walk into the door) is removed: with the reference "
            "controls no right walk exists, so it could never fire. Replaced by A1 CeilSpur (real challenge on "
            "the way back): two ceiling teeth drop 240 pt (0.4 s, 0.06 s rise) when Nib passes x 456 heading "
            "right, ≈ 1 s before he reaches them; a flyer at the take-off height (head ≈ 280–340) is cut, the "
            "solution dips to feet 378–434 under them (window: feet ≥ 370), then climbs back to the door. Hidden "
            "in the ceiling until it moves (VTC)",
            "UNKNOWN (phone check §C5): the slowdown's mechanism (measured 68 → 25 cap/s in 3–4 s): two steps "
            "(130 pt/s at +2.3 s, 71 pt/s at +3.8 s) fitted to the owner's 6.9 s / 9.4 s positions; flaps unchanged",
            "012-13 (CLEAR, look only, D7 ratified 2026-12-17): the rows are slab edges (own2@305.5, 328.0) → two terrain-look slabs grow "
            "with them (same 264 pt in 14.19 s, linear; look only: solid = false, the teeth in front always kill "
            "first, so no collision is needed and the static checks see the room unchanged)",
            "Owner playtest 2026-12-17: the stub (now x 39–57, y 324–348) turns Nib on contact only (was 13 pt before "
            "it, measured 0–9 cap from the tip); the door-slide hold zone is the 8 pt strip at its face. It was "
            "hidden after the first playtest note (read as 'must be invisible', the 012·4 note); the owner's re-check "
            "the same evening reported it missing ('the switch is gone') and asked to draw it as the reference: a "
            "small wall block at the left edge (S3_WALL 39 × 48, terrain; cap x56-69) with a rounded stub in the "
            "middle of its right face (S3_STUB 18 × 24, the shared stub nub look; cap x70-75), as 012·2's wall stub. "
            "The turn is on contact with the stub only (as 012·2): 9 pt further right than the old 48 pt face, "
            "24 pt tall (was the full 48); taps re-checked",
            "Owner playtest 2026-12-17: Nib stands facing outward, i.e. left (away from the door and the room's "
            "right edge, into the open room where the run goes; flight_start_dir −1 also sets the facing)",
            "A terrain floor under the floor row (y 639): the row rises off a surface; the room is unchanged",
            "Door: entered on overlap in flight, as the reference (enter_airborne)",
        ],
    },
    # 012·4 Pillar Slalom — R1 a comb of 7 pillars, one 96 pt gap each (pillars never turn Nib, he slides
    # along a face); R2 at P6 the door leaves the right ledge and comes up on the start ledge (0.34 s); R3 the
    # right ledge's face turns him (contact; above or below it leaves the room); R4 0.1 s after that turn 7
    # teeth come out of the pillars' right faces; after that turn the flight runs in the second regime (§A4).
    # A1 the same turn shifts P4's gap up 48 pt (the way back is not the way out); A2 two teeth come out of
    # P7's left face beside its gap 0.1 s after the door goes; A3 on the way back P1's gap rises 48 pt as he
    # leaves P3 and two teeth come out of P1's right face where the gap was.
    {
        "spawn": v(24, 384), "kill_y": KILL_Y, "props": props(),
        "solids": [CEIL, r(0, 48, 48, 288), r(0, 384, 120, 48)] + pillar_solids(skip=(0, 3)),
        "nodes": [
            fly(**REGIME2),
            block("P4Top", r(P_X[3], 48, 48, P_GAP[3][0] - 48), [{"to": v(0, -48), "time": 0.25}],
                  behind_terrain=True, fire_with=Path("../RightTurn"), chain_delay=0.1),
            block("P4Foot", r(P_X[3], P_GAP[3][1], 48, P_BOTTOM - P_GAP[3][1]), [{"to": v(0, -48), "time": 0.25}],
                  fire_with=Path("../RightTurn"), chain_delay=0.1),
            block("P1Top", r(P_X[0], 48, 48, P_GAP[0][0] - 48), [{"to": v(0, -48), "time": 0.25}],
                  behind_terrain=True, trigger_rect=P1_LINE, zone_dir=-1, armed_by=Path("../RightTurn")),
            block("P1Foot", r(P_X[0], P_GAP[0][1], 48, P_BOTTOM - P_GAP[0][1]), [{"to": v(0, -48), "time": 0.25}],
                  trigger_rect=P1_LINE, zone_dir=-1, armed_by=Path("../RightTurn")),
            face_teeth("T1Mid", right_face(0), P_GAP[0][1] - 48, 2, 1, trigger_rect=NO_ZONE,
                       fire_with=Path("../P1Foot"), chain_delay=0.25, reveal_on_fire=True),   # VTC: in the open gap at rest
            ("trap", "Door", {"script": "moving_exit", "anchors": [v(1248, 384), v(84, 384)],
                              "triggers": [line(936)], "zone_dir": 1, "hop_arcs": [-400.0], "hop_times": [0.34],
                              "door_enter_airborne": True}),
            block("RightLedge", r(1200, 384, 96, 48), [{"to": v(0, 0), "time": 0.01, "hide": True}],
                  fire_with=Path("../Door"), chain_delay=0.1),      # owner 2026-12-17: the turn point is not drawn
            bump("RightTurn", r(1200, 384, 96, 48), side=1),
            face_teeth("T1Up", right_face(0), 168, 2, 1, trigger_rect=NO_ZONE, fire_with=Path("../RightTurn"),
                       chain_delay=0.1),
            face_teeth("T1Down", right_face(0), 408, 2, 1, trigger_rect=NO_ZONE, fire_with=Path("../RightTurn"),
                       chain_delay=0.1),
            face_teeth("T2Down", right_face(1), 504, 2, 1, trigger_rect=NO_ZONE, fire_with=Path("../RightTurn"),
                       chain_delay=0.1),
            face_teeth("T3Up", right_face(2), 72, 2, 1, trigger_rect=NO_ZONE, fire_with=Path("../RightTurn"),
                       chain_delay=0.1),
            face_teeth("T5Up", right_face(4), 168, 2, 1, trigger_rect=NO_ZONE, fire_with=Path("../RightTurn"),
                       chain_delay=0.1),
            face_teeth("T6Up", right_face(5), 216, 2, 1, trigger_rect=NO_ZONE, fire_with=Path("../RightTurn"),
                       chain_delay=0.1),
            face_teeth("T6Down", right_face(5), 456, 2, 1, trigger_rect=NO_ZONE, fire_with=Path("../RightTurn"),
                       chain_delay=0.1),
            face_teeth("P7Up", P_X[6], 264, 2, -1, trigger_rect=NO_ZONE, fire_with=Path("../Door"), chain_delay=0.1),
            face_teeth("P7Down", P_X[6], 408, 2, -1, trigger_rect=NO_ZONE, fire_with=Path("../Door"),
                       chain_delay=0.1),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Slalom out through the gaps, turn on the far ledge, and slalom back without touching a toothed face.",
            "mechanic": "moving_exit",
            "tags": ["controls", "exit", "relocate", "spikes", "hidden", "bumper", "direction_reversal", "backtrack",
                     "timing"],
            "par": 14.0, "deaths": (3, 6), "naive_dies": True,
            "solution": taps(W4),
        },
        "name": "Pillar Slalom",
        "map": [
            ("R1", "A comb of 7 pillars (ceiling to floor), one 96 pt gap each; pillars never turn Nib: he slides "
                   "along a face", ["@terrain", "P4Top", "P4Foot", "Flight"], "RETAINED"),
            ("R2", "Reaching P6 the door leaves the right ledge and comes up on the start ledge (0.34 s)", ["Door"],
             "RETAINED"),
            ("R3", "The right ledge's face turns him (contact); over or under it leaves the room; after that turn "
                   "the flight runs in the second regime (softer fall, 600 pt/s cap)",
             ["RightLedge", "RightTurn", "@stage.open_sides", "Flight"], "RETAINED"),
            ("R4", "0.1 s after that turn 7 teeth (48 pt) come out of the pillars' right faces (P1 ×2, P2, P3, P5, "
                   "P6 ×2)", ["T1Up", "T1Down", "T2Down", "T3Up", "T5Up", "T6Up", "T6Down"], "RETAINED"),
            ("A1", "The same turn shifts P4's gap up 48 pt: the way back is not the way out", ["P4Top", "P4Foot"],
             "ADDED"),
            ("A2", "Two teeth come out of P7's left face beside its gap 0.1 s after the door goes", ["P7Up", "P7Down"],
             "ADDED"),
            ("A3", "On the way back, as he leaves P3, P1's gap rises 48 pt (0.25 s) and two teeth come out of P1's "
                   "right face where the gap was: climb to the new gap", ["P1Top", "P1Foot", "T1Mid"], "ADDED"),
        ],
        "wrong": [
            ("fly on over the right ledge", taps(W4_OVER, end="wait 60"), ["Door"]),
            ("push P7's left face after the door goes", taps(W4_P7, end="wait 30"),
             ["Door", "P7Down"]),
            ("push P6's toothed face on the way back", taps(W4_P6, end="wait 30"),
             ["RightTurn", "T6Down"]),
            ("fly back into P1's old gap: the teeth where it was", taps(W4_P1OLD, end="wait 30"),
             ["RightTurn", "P1Foot", "T1Mid"]),
            ("one ground jump, no flap", ["jump 2", "wait 120"], []),
        ],
        "why": "Same slalom, door wrap and teeth, and the reference's softer flight after the turn; the way back "
               "has two moved gaps (P4, P1 with teeth where it was) and P7 bites on the way out.",
        "decisions": [
            "D16 (owner-approved 2026-12-17): from the right-ledge turn (the first bumper turn of the life) the "
            "flight runs in the second regime (gravity 2350, flap −494, fall cap 600 pt/s), as in every S4 life "
            "(§A4: falls capped at 6 cap px per frame after the turn, 369.3–374.9 s); bot taps re-planned on it",
            "A3 restores the difficulty the softer regime takes away: P1's gap rises 48 pt (line at Nib's left edge "
            "504, just out of P3) and two teeth fill the old gap's lower half on P1's right face 0.25 s later; the "
            "new gap 216–312 has teeth on both lips (T1Up, T1Mid); a flyer at the old height dies (wrong route)",
            "UNKNOWN (phone check): the S4 cap is 6 cap px per frame where S2 / S5 show 7; one value (600 pt/s, "
            "7 cap) is used, as in 012·2. Whether a pillar contact (not a bumper) also switches the regime is "
            "UNKNOWN: only the bumper turn switches here",
            "UNKNOWN (deferred, owner-approved 2026-12-17) 012-14: the wrap trigger is an x line 24 pt before P6 "
            "(touching P6 unproven); hardest reading kept",
            "D9 (owner-approved 2026-12-17): the wrap drawn as a dip and the fixed bot tap schedules are accepted "
            "engine approximations",
            "Owner playtest 2026-12-17: the turn point (the right ledge) is not drawn once the door has left it: "
            "the ledge vanishes (look and collision) 0.1 s after the door goes; the bumper on its rect still turns "
            "Nib on contact (margin 0, was 2), so a flyer at the old ledge height turns, above or below leaves the "
            "room. At frame 0 it carries the door, drawn as terrain",
            "Spawn by the wall (x 24): the door's landing spot (x 84) is ≥ 2 tiles away (validator EXIT_TOO_CLOSE)",
            "Visual: the door's wrap (out of the right edge, in from the left) is drawn as a dip below the room "
            "(moving_exit has no wrap path); same 0.34 s",
            "Start ledge 120 pt wide, door 84: landing window ≈ 0.3 s like the reference's ledge",
            "Door: entered on overlap in flight, as the reference (enter_airborne)",
        ],
    },
    # 012·5 Bumper Chain — R1 no floor, start on L3 (bottom left), the door enclosed top left; R2 R3's stub
    # (armed at spawn) turns him, retracts and arms L2's; R3 heading left, L2 jumps up 48 pt (a flyer at its
    # old height goes out); R4 L2's stub turns him, retracts, arms R1's; R5 heading right high, R1 slides up 48
    # and R2's stub arms, R1's stub retracts until the L1 turn; R6 R2 turns him, L1's stub arms; R7 L1 turns him, R1's stub stays armed; R8 3.4 s
    # later R1 runs out of the room and a ceiling stub appears; R9 rising under it turns him and the door's
    # cover retracts (1.05 s); fly left onto the door shelf. From the R3 turn the flight runs in the second
    # regime (§A4). A1 R2 drops 48 pt as he heads for it; A2 L1 jumps up 48 pt as he heads for it (like L2);
    # A3 on the way back to the door teeth drop 132 pt out of the ceiling over x 192–432.
    {
        "spawn": v(24, 576), "kill_y": KILL_Y, "props": props(),
        "solids": [CEIL, r(0, 144, 48, 48), r(0, 576, 48, 144), r(1248, 480, 48, 48)],
        "nodes": [
            fly(**REGIME2),
            block("Cover", r(48, 48, 48, 144), [{"to": v(0, -144), "time": 1.05, "hide": True}],
                  behind_terrain=True, fire_with=Path("../CeilTurn")),
            stub("R3Stub", r(1248 - STUB_OUT, 492, STUB_OUT, 24), -1, retract_on="R3Turn"),
            bump("R3Turn", r(1248 - STUB_OUT, 492, STUB_OUT, 24), "R3Stub", side=1),
            block("L2", r(0, 408, 48, 48), [{"to": v(0, -48), "time": 0.13}], trigger_rect=L_LINE, zone_dir=-1,
                  armed_by=Path("../R3Turn")),
            stub("L2Stub", r(48, 420, STUB_OUT, 24), 1, arm="R3Turn",
                 moves=[(L_LINE, {"to": v(0, -48), "time": 0.13})], turn_zone=L2_TURN),
            bump("L2Turn", r(48, 420, STUB_OUT, 24), "L2Stub", side=-1),
            block("R1", r(1248, 168, 48, 48),
                  [{"to": v(0, -48), "time": 0.33},
                   {"hold": 0, "wait": 3.4, "to": v(96, -48), "time": 0.17, "hide": True}],
                  trigger_rect=R1_LINE, zone_dir=1, armed_by=Path("../L2Turn"), hold_triggers=[L1_TURN]),
            # 012-17: R1's stub retracts 2 frames into the slide-up (bare face) and comes back on the L1 turn
            block("R1Stub", r(1248 - STUB_OUT, 180, STUB_OUT, 24),
                  [{"to": v(0, 0), "time": 0.01},
                   {"hold": 0, "to": v(0, -4.8), "time": 0.033},
                   {"to": v(STUB_OUT, -48), "snap": True, "hide": True},
                   {"hold": 1, "to": v(0, -48), "snap": True, "show": True},
                   {"wait": 3.4, "to": v(96, -48), "time": 0.17, "hide": True}],
                  crush=False, stone=False, nub=True, nub_base=v(1, 0), behind_terrain=True, start_hidden=True,
                  fire_with=Path("../L2Turn"),
                  chain_delay=0.01,
                  armed_by=Path("../L2Turn"), hold_triggers=[R1_LINE, L1_TURN]),
            bump("R1Turn", r(1248 - STUB_OUT, 180, STUB_OUT, 24), "R1Stub", side=1),
            block("R2", r(1248, 312, 48, 48), [{"to": v(0, 48), "time": 0.13}], trigger_rect=R2_LINE, zone_dir=1,
                  armed_by=Path("../R1")),
            stub("R2Stub", r(1248 - STUB_OUT, 324, STUB_OUT, 24), -1, arm="R1",
                 moves=[(R2_LINE, {"to": v(0, 48), "time": 0.13})], turn_zone=R2_TURN),
            bump("R2Turn", r(1248 - STUB_OUT, 324, STUB_OUT, 24), "R2Stub", side=1),
            block("L1", r(0, 264, 48, 48), [{"to": v(0, -48), "time": 0.13}], trigger_rect=L_LINE, zone_dir=-1,
                  armed_by=Path("../R2Turn")),
            stub("L1Stub", r(48, 276, STUB_OUT, 24), 1, arm="R2Turn",
                 moves=[(L_LINE, {"to": v(0, -48), "time": 0.13})], turn_zone=L1_TURN),
            bump("L1Turn", r(48, 276, STUB_OUT, 24), "L1Stub", side=-1),
            block("CeilStub", r(960, 48, 36, 18),
                  [{"to": v(0, 0), "time": 0.01},
                   {"hold": 0, "wait": 0.05, "to": v(0, -18), "time": 0.05, "hide": True}],
                  start_hidden=True, crush=False, stone=False, nub=True, nub_base=v(0, -1), behind_terrain=True,
                  fire_with=Path("../R1"),
                  fire_signal=Sn("step_started"), fire_count=2, chain_delay=3.4, armed_by=Path("../L1Turn"),
                  hold_triggers=[CEIL_TURN]),
            bump("CeilTurn", r(960, 48, 36, 18), "CeilStub", max_turns=1),
            ("trap", "BackTeeth", {"script": "sliding_hazard", "spikes_pos": v(S5_TEETH_X, 48), "count": 10,
                                   "ceiling": True, "start_hidden": True, "offset": v(0, 132),
                                   "rise_time": 0.06, "move_time": 0.3, "visual_hazard": True,
                                   "trigger_rect": line(S5_TEETH_LINE), "zone_dir": -1,
                                   "armed_by": Path("../CeilTurn")}),
            ("exit", "Exit", {"position": v(24, 144), "enter_airborne": True}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Play the stub chain R3 → L2 → R2 → L1 → ceiling: each turn arms the next, and the last opens the door.",
            "mechanic": "bumper",
            "tags": ["bumper", "controls", "chain", "sequence", "bait", "relocate", "reveal", "memory", "finale"],
            "par": 34.0, "deaths": (4, 9), "naive_dies": True,
            "solution": taps(W5),
        },
        "name": "Bumper Chain",
        "map": [
            ("R1", "No floor; Nib starts on L3 (bottom left); the door is enclosed (shelf, cover, ceiling, edge)",
             ["@terrain", "@spawn", "@exit", "Cover", "Flight"], "RETAINED"),
            ("R2", "R3's stub (armed at spawn) turns him and retracts; L2's stub arms; after that turn the flight "
                   "runs in the second regime (softer fall, 600 pt/s cap)",
             ["R3Stub", "R3Turn", "L2Stub", "Flight"], "RETAINED"),
            ("R3", "Heading left, L2 jumps up 48 pt (any height) as his left edge passes x 237: at the old height "
                   "he flies under it and out", ["L2", "L2Stub"], "RETAINED"),
            ("R4", "L2's stub turns him and retracts; R1's stub arms", ["L2Turn", "L2Stub", "R1Stub"], "RETAINED"),
            ("R5", "Heading right high, R1 slides up 48 pt (0.33 s) and R2's stub arms; R1's stub retracts two "
                   "frames into the slide (a bare face: R1 turns nobody)", ["R1", "R1Stub", "R2Stub"], "RETAINED"),
            ("R6", "R2's stub turns him and retracts; L1's stub arms", ["R2Turn", "R2Stub", "L1Stub"], "RETAINED"),
            ("R7", "L1's stub turns him and retracts; R1's stub comes back out with that turn (a lure)",
             ["L1Turn", "L1Stub", "R1Stub", "R1Turn"], "RETAINED"),
            ("R8", "3.4 s after the L1 turn R1 runs out of the room (0.17 s) and a stub appears under the ceiling",
             ["R1", "R1Stub", "CeilStub"], "RETAINED"),
            ("R9", "Rising under the ceiling stub turns him; it retracts and the door's cover retracts up "
                   "(137 pt/s); fly left onto the door shelf", ["CeilTurn", "CeilStub", "Cover"], "RETAINED"),
            ("A1", "R2 drops 48 pt as he heads for it (its stub with it)", ["R2", "R2Stub"], "ADDED"),
            ("A2", "L1 jumps up 48 pt as he heads for it, like L2 (its stub with it)", ["L1", "L1Stub"], "ADDED"),
            ("A3", "On the way back to the door, teeth drop 132 pt out of the ceiling over x 192–432 once Nib is "
                   "under their right end: a ceiling flyer is cut; dive under them, then climb to the door",
             ["BackTeeth"], "ADDED"),
        ],
        "wrong": [
            ("one ground jump, no flap", ["jump 2", "wait 120"], []),
            ("stay at L2's old height", taps(W5_L2LOW, "wait 240"), ["R3Turn", "L2"]),
            ("stay at R2's old height", taps(W5_R2HIGH, "wait 240"), ["R1", "R2"]),
            ("stay at L1's old height", taps(W5_L1LOW, "wait 240"), ["R2Turn", "L1"]),
            ("fly on at R1's height after its slide (its stub is in: no turn, out of the room)",
             taps(W5_R1HIGH, "wait 240"), ["R1"]),
            ("follow R1's lure at the end", taps(W5_R1LURE, "wait 240"), ["L1Turn", "R1", "CeilStub"]),
            ("hug the ceiling back to the door", taps(W5_CEIL, "wait 240"), ["CeilTurn", "BackTeeth"]),
        ],
        "why": "The full measured chain and the reference's softer flight after the first turn, with two more "
               "blocks that move away from the height Nib aims at and ceiling teeth on the way home.",
        "decisions": [
            "Door condition (§B S5, established): the cover opens on the ceiling-stub turn at the end of the chain",
            "D16 (owner-approved 2026-12-17): from the R3 turn (the first bumper turn of the life) the flight runs "
            "in the second regime (gravity 2350, flap −494, fall cap 600 pt/s), as in every S5 life (§A4: plateaus "
            "7,7,7,7 at 475.6, 513.4, 525.1 s); bot taps re-planned on it",
            "A3 restores the difficulty the softer regime takes away: hugging the ceiling (easy with the capped "
            "fall) is cut on the way home by teeth dropping 132 pt over x 192–432 (fired at Nib's left edge 408, "
            "heading left, armed by the ceiling-stub turn); he dives under them and climbs ≈ 120 pt to the door",
            "UNKNOWN (phone check, not performable from the video): whether a non-bumper turn also switches the "
            "regime, and whether the S5 cap is 6 or 7 cap px per frame; one value (600 pt/s) is used, as in 012·2",
            "Owner playtest 2026-12-17 (012·2 / 012·3 rule applied here for consistency, 012·5 not yet played): every "
            "stub turns Nib only on contact with the stub (any side, 0.5 pt; was 27 pt before the tip and the "
            "block's full height); the ceiling stub needs his head (or side) to touch it (was 29 pt under it). "
            "Retract zones are 1 pt strips at the tips. Stubs drawn in the shared nub look (terrain material, see 012·2). "
            "Taps re-planned. Stub length (owner playtest 2026-12-17, reference ratio, see 012·2): 18 pt out (was "
            "12; reference R3 / L2 6 cap px ≈ 17 pt), the ceiling stub unchanged (36 × 18, reference ≈ 31 × 17)",
            "012-15 (owner 2026-12-17: not performable): R1's slide-up is an x line here (Nib's right edge 283 pt "
            "short, upper half) and R1's run-out a 3.4 s timer from the L1 turn; the run speed is fixed, so x and "
            "time cannot be told apart in play: kept as is",
            "UNKNOWN (deferred, owner-approved 2026-12-17) 012-16: can the door open without the chain (ceiling "
            "stub reached otherwise)? Hardest reading kept: the ceiling stub only exists after the chain",
            "012-17 (CLEAR, D7 ratified 2026-12-17): R1's stub retracts two frames into the slide-up (own2@513.445) and is re-armed with "
            "the L1 turn (520.277): R1 turns nobody in between, so a flyer at R1's height leaves the room",
            "Door: entered on overlap in flight, as the reference (enter_airborne)",
        ],
    },
]
