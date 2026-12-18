# Level 011 · Saw Blades (D4–D5). Phase 4.3 Batch 03 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch03_l11_measured.md (authoritative) + batch03_field_notes.md §L11.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint; reference px ≈ our pt 1:1.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.
# Every saw is traps/saw_blade.gd. Positions are disc CENTRES; a "half disc" sits with its centre on its surface,
# drawn behind the terrain. Hidden saws (pop-ups, saws that come out of a wall) are start_hidden: nothing shows
# before they move (VTC). Every saw restarts from its spec point on every respawn (measured, all stages).
# Distances and timings that make a reference challenge (patrol ranges, trigger offsets, speeds, delays) are the
# measured ones; rooms, heights, pits, spawn / door places and the ADDED traps are ours.

LEVEL = {
    "name": "Saw Blades",
    "reference": "reference L11",
    "goal": "Every saw answers what you do: jump it, pass it, wait on it or ride it, and it changes.",
    "tags": ["saw", "chase", "reactive", "hidden"],
}

KILL_Y = 780.0
RISE = {"rise": 0.07, "z": 0}      # a pop-up's rise; z 0 keeps it a half disc behind its surface (owner playtest)


def popup(name, center, radius, **kw):
    """A floor saw hidden in its surface that pops up in 70 ms and stays (measured L11 S2 / S4), a HALF disc:
    it stays behind the terrain after the rise (z 0), so only the part above the surface shows, as the
    reference pop-ups (S2 D ≈ 50, 23–26 tall; S4 room D ≈ 50). Owner playtest 2026-12-17: drawn in front, the
    whole disc showed."""
    kw.setdefault("steps", [dict(RISE)])
    return saw(name, center, radius, start_hidden=True, behind_terrain=True, **kw)


def rung(name, x, y):
    """A thin one-way ladder rung, one module wide (S4 ladders)."""
    return ("oneway", name, {"rect": r(x, y, 48, 12)})


# ---- 011·1 Turnabout: the measured S1 saw (half disc r 25, patrol 520 pt at 220 pt/s, starts 59 % along
# the patrol moving right; jumped while it moves left it stops under Nib, grows to r 50 after 0.5 s in 0.4 s,
# rolls right at 410 pt/s 1.0 s after the stop and falls into the pit) ------------------------------------
S1_FLOOR = 528.0
S1_GROW = [{"wait": 0.5}, {"radius": 50.0, "time": 0.4}, {"wait": 0.1}, {"roll": 1, "speed": 410.0}]

# ---- 011·2 Turn Decision: the measured S2 saw (half disc r 24, patrol 138 pt at 210 pt/s, 35 ms pause;
# the chase is decided once: an airborne jumper 4 pt past the saw's right edge (mid-patrol, phone check
# 2026-12-17), or the first left turn with Nib at or past its centre (Nib's centre ≥ the right edge + 4 → chase,
# else never this life) → wait 1.0 s, rush at 637 pt/s; sinking to a 23 × 11 bump under an airborne Nib, it stops
# 0.2 s later where it is and grows there; giant r 137 in 1.5 s, hold 0.3 s, roll left 388 pt at 390 pt/s,
# shrink away in 0.5 s) ------------------------------------------------------------------------------------------
S2_FLOOR = 528.0
S2_A, S2_B = 386.0, 524.0
S2_PARK = 884.0                    # rush end with no sink: door left edge − 172 (old samples: park centre 925)
S2_DUCK_STOP = 0.2                 # sink → stop (phone check: 0.20, 0.24, 0.24, 0.25 s)
S2_LANDED = r(S2_A + 24.0, 400, 572.0 - S2_A - 24.0, 128)   # A2: Nib lands past the patrol saw's left end …
S2_ROLLER_T = 0.55                 # … and the roller fires 0.55 s later if the x 572 line has not fired it
LANDED = 4                         # TriggerZone.Require.LANDED (timer_require is not in the generator's name map)
S2_CHASE = [{"wait": 1.0}, {"to": v(S2_PARK, S2_FLOOR), "speed": 637.0, "duck": 11.5, "duck_stop": S2_DUCK_STOP},
            {"wait": 0.13}, {"radius": 137.0, "time": 1.5}, {"wait": 0.3},
            {"roll": -1, "speed": 390.0, "fall": False, "radius": 137.0, "radius_time": round(388.0 / 390.0, 3)},
            {"roll": -1, "speed": 390.0, "fall": False, "radius": 0.0, "radius_time": 0.5}]

# ---- 011·3 Sunk Saw: the measured S3 saw (r 83 half disc in the platform; regrows from r 23 in 1.0 s after
# every respawn; corridor stab at 35 pt left of its centre; timed shrink to r 23 in 0.48 s from 170 pt left of
# its centre; giant r 174 2.25 s after that trigger, holds 0.5 s, rolls left shrinking to r 106 in 1.1 s) -----
S3_TOP = 336.0
S3_CX = 648.0
S3_SAW = [{"radius": 23.0, "time": 0.48}, {"wait": 1.77}, {"radius": 174.0, "time": 0.25}, {"wait": 0.5},
          {"roll": -1, "speed": 172.0, "fall": False, "radius": 106.0, "radius_time": 1.1}]

# ---- 011·4 S-Maze: our S-shaped maze (start ledge 144, top corridor 144–192, middle 336–384, bottom 528–576)
S4_SHAFT_L, S4_SHAFT_R = 192.0, 288.0
S4_UP_Y, S4_LO_Y = 230.0, 480.0      # the two shaft saws (r 38) before / after the wall swap
S4_TOP_RUN = 0.95                  # D14: the top saw (now on the left wall) runs down 0.95 s after the swap starts
S4_LOW_RUN = 1.44                  # D14: the lower saw (now on the right wall) comes down 1.44 s after it
S4_CHASE_X = r(626, 528, 8, 48)     # bottom corridor x line (Nib centre ≈ 614, 106 before ladder 2)
S4_WALKOFF = r(S4_SHAFT_L, 150, S4_SHAFT_R - S4_SHAFT_L, 42)   # the shaft just under the ledge top: Nib has left the ledge
# The start is a low tunnel, as the reference draws it (B03Q c02 frames: the start pocket is one corridor high,
# ≈ 48, and its roof runs over the ledge and the shaft mouth to the shaft's right wall): roof bottom y 96, 48 over
# the ledge (Nib 36 tall, a jump ≈ 60 high bumps it). Owner decision 2026-12-18.
S4_CEIL = r(48, 0, S4_SHAFT_R - 48, 96)

# ---- 011·5 Saw Riders: three straight saw lines over a bottomless room (measured y offsets from their
# surfaces, speeds and triggers) -----------------------------------------------------------------------------
S5_Y1, S5_Y2, S5_Y3 = 217.0, 310.0, 595.0
S5_BAND = 0.5                      # 011-5a: the flying saws kill only in their middle band (|dx| ≤ r/2); sides safe
S5_LEDGE = r(48, 176, 240, 20)     # softlock guard: Nib's feet on the start ledge (saw 1 comes again)
S5_SLOT = r(1056, 270, 192, 20)    # softlock guard: Nib's feet in the opening (saw 2b comes again)
S5_FOOTING = 7.0                   # owner playtest 2026-12-17: Nib slips off a ledge edge once his centre is 7 pt past it
                                   # (the reference Nib's measured body is 14 px wide; ours stands up to 12 pt past)


STAGES = [
    # 011·1 Turnabout — R1 a floor saw patrols at 220 pt/s (Nib only 1.12× faster) and restarts on death;
    # R2 jumped while it moves toward Nib it stops under him, grows to r 50 and rolls right at 410 pt/s; R3 it
    # falls into the pit past the door; A1 a pop-up saw rises 54 pt ahead of a running Nib on the way to the door.
    {
        "spawn": v(192, S1_FLOOR), "kill_y": KILL_Y, "props": ref_props(S1_FLOOR),
        "solids": walls() + [ground(96, 1056, S1_FLOOR)],
        "nodes": [
            saw("Saw", v(710, S1_FLOOR), 25, behind_terrain=True, patrol_a=v(400, S1_FLOOR),
                patrol_b=v(920, S1_FLOOR), patrol_dir=1, patrol_speed=220.0, jump_over=True, jump_over_dir=-1,
                start_on_control=True, steps=S1_GROW),
            popup("PopUp", v(1030, S1_FLOOR), 25, trigger_rect=r(956, 400, 8, 128)),
            ("exit", "Exit", {"position": v(1104, S1_FLOOR)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Jump the saw as it comes at you, then outrun or jump back over what it grows into, and hop the pop-up on the way.",
            "mechanic": "saw_blade",
            "tags": ["saw", "chase", "size", "hidden", "precision_jump", "keep_moving", "first_contact", "pit"],
            "par": 7.0, "deaths": (3, 7), "naive_dies": True,
            "solution": ["dir r", "to 640", "jump 30", "grounded", "to 960", "jump 30", "grounded", "to 1104"],
        },
        "name": "Turnabout",
        "map": [
            ("R1", "A floor half disc (r 25) patrols 520 pt at 220 pt/s from 59 % along, moving right; restarts on death",
             ["Saw"], "RETAINED"),
            ("R2", "Jumped while it moves toward Nib, it stops under him; 0.5 s later it grows to r 50 in 0.4 s and "
                   "1.0 s after the stop rolls right at 410 pt/s whatever Nib does", ["Saw"], "RETAINED"),
            ("R3", "The big saw rolls on and falls into the pit; outrun it to the door or jump back over it",
             ["Saw", "@terrain"], "RETAINED"),
            ("A1", "A hidden saw pops up (70 ms) 54 pt ahead of a running Nib, 50 pt before the door, inside the "
                   "race with the big saw", ["PopUp", "@exit"], "ADDED"),
        ],
        "wrong": [
            ("walk into the patrol saw", ["dir r", "wait 300"], []),
            ("jump it, then stand", ["dir r", "to 640", "jump 30", "grounded", "dir 0", "wait 240"], ["Saw"]),
            ("run to the door on the ground", ["dir r", "to 640", "jump 30", "grounded", "dir r", "wait 240"],
             ["Saw", "PopUp"]),
            ("jump it at its left turn (bypass check)", ["dir r", "to 350", "dir 0", "wait 185", "dir r", "jump 30",
                                                         "grounded", "to 960", "jump 30", "grounded", "to 1104"], []),
        ],
        "why": "The reference race to the door is a straight run; ours puts a pop-up jump inside it.",
        "decisions": [
            "UNKNOWN (deferred, owner-approved 2026-12-17) 011-1a: does the saw also stop when jumped while it moves "
            "away (right)? Not reachable by following it (phone check: Nib 246 vs saw 214 px/s; the try came 0.14 s "
            "after its right turn). Only the left-moving stop was measured (+ 1 phone sample, same numbers) → jump_over_dir −1",
            "UNKNOWN (phone check): does the big saw always roll right? Measured right in every run → always right",
            "Bypass check (card review, 2026-12-16): a jump over the saw at its left turn, while it moves right (away), "
            "cannot pass it: Nib is only 1.12× faster, so he lands behind it and meets it at its right turn. Wrong route "
            "'jump it at its left turn' dies (suite 19) → jump_over_dir −1 kept (011-1a deferred)",
            "Patrol start: start_on_control (as 011·2): the patrol starts when Nib has control, the same moment in every life",
            "Owner playtest 2026-12-17 (pop-up showed its whole disc): every pop-up rises with z 0 and stays behind its "
            "surface, a half disc as the reference pop-ups (S2 D ≈ 50, 23–26 tall; S4 room D ≈ 50); the kill circle is "
            "unchanged (its lower half is inside the floor, out of Nib's reach), so no timing or window changed",
        ],
    },
    # 011·2 Turn Decision — R1 a floor saw patrols 138 pt at 210 pt/s; R2 decided once: a jumper airborne 4 pt
    # past its right edge (mid-patrol), or the first left turn with Nib at or past its centre (past its right edge
    # + 4 → chase, over it → never this life): it stops, waits 1.0 s and rushes right at 637 pt/s; R3 sinking to a
    # bump under an airborne Nib it stops 0.2 s later and grows there into a giant (r 137), rolls left at 390 pt/s
    # and shrinks away (with no sink it rushes to 172 pt before the door, 011-2c); R4 after the giant, a pop-up
    # rises 48 pt before the door when Nib
    # comes back; A1 past the patrol saw a hidden saw pops up and rolls at Nib (a second jump on the run); A2 the
    # same roller also comes 0.55 s after Nib lands past the patrol saw, so no pause on the run.
    {
        "spawn": v(156, S2_FLOOR), "kill_y": KILL_Y, "props": ref_props(S2_FLOOR),
        "solids": walls() + [ground(96, 1008, S2_FLOOR)],
        "nodes": [
            saw("Saw", v(406, S2_FLOOR), 24, behind_terrain=True, patrol_a=v(S2_A, S2_FLOOR),
                patrol_b=v(S2_B, S2_FLOOR), patrol_dir=1, patrol_speed=210.0, patrol_pause=0.035,
                turn_end=-1, turn_x=S2_A + 28.0, turn_side=1, turn_once=True, cross_chase=True, cross_margin=4.0,
                start_on_control=True, steps=S2_CHASE),
            saw("Roller", v(860, S2_FLOOR), 24, start_hidden=True, behind_terrain=True,
                trigger_rect=r(572, 400, 8, 128), timer_trigger_rect=S2_LANDED, timer_require=LANDED,
                timer_delay=S2_ROLLER_T, steps=[dict(RISE), {"roll": -1, "speed": 220.0}]),
            popup("PopUp", v(992, S2_FLOOR), 25, fire_with=Path("../Saw"), fire_signal=Sn("step_started"),
                  fire_count=len(S2_CHASE), hold_triggers=[r(886, 400, 8, 128)],
                  steps=[{"hold": 0}, dict(RISE)]),
            ("exit", "Exit", {"position": v(1080, S2_FLOOR)}),
        ],
        "def": {
            "difficulty": 4,
            "goal": "Be over the saw when it turns, or it hunts you; then clear the second saw before it turns again.",
            "mechanic": "saw_blade",
            "tags": ["saw", "chase", "size", "hidden", "precision_jump", "timing", "reading", "keep_moving",
                     "multi_trap"],
            "par": 7.0, "deaths": (4, 9), "naive_dies": True,
            "solution": ["wait 14", "dir r", "to 352", "jump 30", "grounded", "to 640", "jump 30", "grounded", "to 1080"],
        },
        "name": "Turn Decision",
        "map": [
            ("R1", "A floor half disc (r 24) patrols 138 pt at 210 pt/s (35 ms turns) from its spec point; restarts on death",
             ["Saw"], "RETAINED"),
            ("R2", "Decided once: an airborne Nib 4 pt past the saw's right edge stops it where it is (mid-patrol), "
                   "or at the first left turn with Nib's centre at or past the saw's centre, past its right edge (+4); "
                   "then it waits 1.0 s and rushes right at 637 pt/s. Nib over it at that turn → it patrols on for "
                   "the rest of the life", ["Saw"], "RETAINED"),
            ("R3", "The rusher sinks to a 23 × 11 bump under an airborne Nib and stops 0.2 s later where it is; "
                   "there it re-emerges and grows to a giant (r 137) in 1.5 s, holds 0.3 s, rolls left 388 pt at "
                   "390 pt/s and shrinks away in 0.5 s", ["Saw"], "RETAINED"),
            ("R4", "After the giant, a saw pops up (70 ms) 48 pt before the door when Nib comes back; it stays",
             ["PopUp", "@exit"], "RETAINED"),
            ("A1", "Past the patrol saw, a hidden saw pops up 288 pt ahead and rolls at Nib (220 pt/s): a second "
                   "jump on the run (fired at Nib x 572)", ["Roller"], "ADDED"),
            ("A2", "The same roller also fires 0.55 s after Nib lands past the patrol saw's left end: a pause after "
                   "the crossing gets it at once (the reference pause there is free since the chase is decided once)",
             ["Roller"], "ADDED"),
        ],
        "wrong": [
            ("walk into the patrol saw", ["dir r", "wait 300"], []),
            ("cross it, then wait", ["wait 14", "dir r", "to 352", "jump 30", "grounded", "to 550", "dir 0",
                                     "wait 300"], ["Roller"]),
            ("walk into the roller", ["wait 14", "dir r", "to 352", "jump 30", "grounded", "dir r", "wait 300"],
             ["Roller"]),
            ("cross late, jump back, then walk to the door after the giant",
             ["dir r", "to 340", "jump 30", "grounded", "to 520", "dir l", "to 470", "jump 30", "grounded", "to 230",
              "dir 0", "wait 88", "dir r", "jump 30", "grounded", "dir l", "to 230", "dir 0", "wait 150", "dir r",
              "to 640", "jump 30", "grounded", "dir r", "wait 200"], ["Saw", "Roller", "PopUp"]),
            ("jump back over the rusher, hop the roller, wait at x 250: the giant grows where the rusher stopped",
             ["dir r", "to 340", "jump 30", "grounded", "to 600", "dir 0", "wait 15", "dir l", "jump 30", "grounded",
              "to 250", "dir 0", "wait 20", "dir r", "jump 30", "grounded", "dir l", "to 250", "dir 0", "wait 300"],
             ["Saw", "Roller"]),
        ],
        "why": "The reference has one saw and a free run to the door (and, once crossed, a free pause); ours sends a "
               "second saw at Nib on that run and sends it at once when he pauses after the crossing.",
        "decisions": [
            "Evidence (011-2a, contradictions review CLEAR, applied 2026-12-16, D7 ratified 2026-12-17): later left turns with Nib far past "
            "did not chase (a9 2763 cx 781, a9 4120 cx 495, own1@214697 cx 781; phone check B03Q life 16: 5 more) → "
            "the chase is decided ONCE (saw_blade turn_once). UNKNOWN (deferred, owner-approved 2026-12-17) 011-2a: "
            "'decided once' vs 'only a narrow band ≈ 455–475' (nobody stood at ≈ 470 at a later left turn); the draft "
            "keeps 'decided once'. The pause it frees is taken back by A2",
            "D13 (owner-approved 2026-12-17; phone check B03Q, 4 of 7 chases): the chase also starts MID-PATROL once an "
            "airborne jumper is past the saw's right edge (Nib cx 17–29 px past it, saw moving left; life 6 right after "
            "its right turn) → saw_blade cross_chase (margin 4 pt, the turn rule's +4): the saw stops where it is, "
            "waits 1.0 s (measured 0.97–1.07) and rushes; at the left turn the old rule still decides (Nib over it → "
            "never this life). Wrong route 'cross late, jump back …' now jumps back from x 470 (the saw stops at ≈ 408)",
            "Evidence (011-2b, 3/3: a4 3783–3848, a5 4050–4121, a8 4005, applied 2026-12-16, D7 ratified 2026-12-17; + 5 phone samples "
            "2026-12-17): the chaser sinks to a 23 × 11 bump while it passes under an airborne Nib → rush step duck "
            "11.5 (sink / re-emerge 0.05 s: ours, not measured). The jump over the rusher is in the chase branch, "
            "where the roller (A1 / A2) also comes; the main route never meets it. A1 / A2 re-checked with D13: the "
            "crossing at the left turn is still free in the reference, so both stay ADDED",
            "D13 (owner-approved 2026-12-17; 5/5 giants came after a sink, 0/2 without): the rusher stops 0.2 s after "
            "the sink (measured 0.20–0.25 s, saw_blade duck_stop), where it is; the giant grows THERE (measured centres "
            "726–1015, not a fixed x) and rolls 388 pt left before shrinking away (the measured distance from the old "
            "park). New wrong route 'jump back over the rusher … wait at x 250' dies by the giant (the old "
            "park-at-884 giant ended at x 301)",
            "UNKNOWN (deferred, owner-approved 2026-12-17) 011-2c: does a giant come when Nib jumps back over the "
            "chaser during its 1 s wait (no sink) and stays alive? The reference showed no giant only with Nib dead "
            "(lives 3, 9). Hardest reading kept: with no sink the rusher runs to x 884 and grows there 0.13 s later",
            "A2 roller timer: landed zone x 410–572 (past the patrol saw's left end) + 0.55 s (contradictions review); "
            "a running Nib lands ≈ x 462 and reaches the x 572 line ≈ 0.45 s later, so the main route is unchanged",
            "Patrol start: start_on_control. The no-chase crossing window is measured by suite 19; a patrol that ran from the stage "
            "reset drifted ≈ 11 f after a death (the respawn), so the saw now starts its patrol when Nib gets control, "
            "the same moment in every life (first life, after a death, after Restart, through the level runner). Same "
            "rule on 011·1's patrol saw; 011·3's regrow (a timer from the respawn, not a patrol) and the triggered saws "
            "of 011·4–5 keep the default (their timing starts from Nib's own trigger)",
            "Owner playtest 2026-12-17: the roller and the post-giant pop-up rise with z 0 and stay half discs behind "
            "the floor (they showed their whole disc); kill shape and timing unchanged",
            "Implementation: a patrolling second saw (first A1 draft) made the route depend on two free-running phases → "
            "replaced by a pop-up roller fired by Nib's x (phase-locked to him)",
            "011-2d (phone check 2026-12-17): the post-giant pop-up was not passed by a jump from the trigger point "
            "(0 / 4 tries overall; trigger confirmed at Nib x 917 / 927 play); ours keeps the measured place (48 pt "
            "before the door) and trigger (Nib x ≈ 874) and fires once the giant starts shrinking (step_started of its "
            "last step); it rises 0.37 s ahead of a walking Nib (the chase branch is a longer second way to the door)",
        ],
    },
    # 011·3 Sunk Saw — R1 a big saw (r 83) sunk in a long platform; R2 it regrows from r 23 in 1.0 s after a
    # respawn; R3 the corridor under the platform is the bait: the saw stabs down into it; R4 walking on top, a
    # timed shrink to a r 23 bump starts 170 pt before it; R5 2.25 s after that trigger it swells to a giant
    # (r 174) and rolls left; R6 a spring at the bottom of the right shaft; A1 a hidden saw (r 36) pops up on the
    # door ledge's edge when Nib is in the air over the shaft: a direct jump to the ledge lands on it, the spring's
    # launch carries Nib over it.
    {
        "spawn": v(120, S3_TOP), "kill_y": KILL_Y, "props": ref_props(S3_TOP),
        "solids": walls() + [r(48, S3_TOP, 144, 384), r(240, S3_TOP, 816, 96), r(192, 480, 912, 240),
                             r(1104, S3_TOP, 144, 384)],
        "nodes": [
            saw("Saw", v(S3_CX, S3_TOP), 83, behind_terrain=True, regrow_from=23.0, regrow_time=1.0, regrow_first=False,
                trigger_rect=r(S3_CX - 158, 240, 8, 96), steps=S3_SAW),
            saw("Stab", v(S3_CX, S3_TOP), 83, behind_terrain=True, start_hidden=True,
                trigger_rect=r(S3_CX - 23, 432, 8, 48),
                steps=[{"radius": 166.0, "time": 0.23}, {"radius": 83.0, "time": 0.3, "hide": True}]),
            ("spring", "Spring", {"position": v(1080, 480)}),
            popup("PopUp", v(1138, S3_TOP), 36, trigger_rect=r(1056, 200, 48, 136), zone_require="airborne"),
            ("exit", "Exit", {"position": v(1210, S3_TOP)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Skip the corridor, walk at the big saw while it shrinks, hop the bump, and take the spring, not the jump.",
            "mechanic": "saw_blade",
            "tags": ["saw", "size", "bait", "hidden", "timing", "keep_moving", "reading", "commit_late"],
            "par": 7.5, "deaths": (3, 7), "naive_dies": True,
            "solution": ["dir r", "to 175", "jump 30", "grounded", "to 590", "jump 30", "grounded", "to 1210"],
        },
        "name": "Sunk Saw",
        "map": [
            ("R1", "A big saw (r 83) sunk in the middle of a long platform", ["Saw"], "RETAINED"),
            ("R2", "On entry it is big (r 83); after every respawn it starts at r 23 and regrows to r 83 in 1.0 s, "
                   "whatever Nib does",
             ["Saw"], "RETAINED"),
            ("R3", "The corridor under the platform is the bait: 35 pt before the saw's centre it stabs down "
                   "(r 166 in 0.23 s) and shrinks back in 0.3 s", ["Stab", "@terrain"], "RETAINED"),
            ("R4", "On top, 170 pt before its centre, a timed shrink to a r 23 bump (0.48 s) starts; hop it",
             ["Saw"], "RETAINED"),
            ("R5", "2.25 s after that trigger it swells to r 174 in 0.25 s, holds 0.5 s and rolls left shrinking "
                   "to r 106 in 1.1 s", ["Saw"], "RETAINED"),
            ("R6", "A spring at the bottom of the right shaft launches Nib ≈ 3 jumps high", ["Spring", "@terrain"],
             "RETAINED"),
            ("A1", "A hidden saw (r 36) pops up on the door ledge's edge when Nib is in the air over the shaft: a "
                   "direct jump lands on it, the spring's launch carries Nib over it", ["PopUp", "@exit"], "ADDED"),
        ],
        "wrong": [
            ("walk into the corridor (bait)", ["dir r", "wait 400"], ["Stab"]),
            ("walk into the bump", ["dir r", "to 175", "jump 30", "grounded", "dir r", "wait 300"], ["Saw"]),
            ("stop on the platform", ["dir r", "to 175", "jump 30", "grounded", "to 590", "jump 30", "grounded",
                                      "to 720", "dir 0", "wait 240"], ["Saw"]),
            ("jump the shaft to the ledge", ["dir r", "to 175", "jump 30", "grounded", "to 590", "jump 30", "grounded",
                                             "to 1040", "jump 30", "wait 90"], ["PopUp"]),
        ],
        "why": "The reference lets Nib jump straight to the door ledge; ours turns that jump into a death, so the "
               "spring in the shaft, a fall the reference only offers, becomes the way.",
        "decisions": [
            "011-3a (phone check 2026-12-17, B03Q life 2): walking into the r 23 bump kills (death c01@212.71) → "
            "ours: every saw kills on contact (confirmed)",
            "Phone check 2026-12-17: the timed giant came ≈ 2.2–2.4 s after the shrink trigger (220.4 → 222.6–222.8) → "
            "ours timed at 2.25 s (kept)",
            "UNKNOWN (phone check): can the spring be reached from the corridor? Ours: the corridor joins the shaft "
            "(field notes: a U corridor), the stab kills first",
            "Feasibility probe: holding right from the bump to the door clears (run-on = the intended spring route; "
            "the spring launch is automatic), so the solution has no separate 'launched' step",
            "Owner playtest 2026-12-17 (saw 1 big or small at first?): measured R1 r 83 constant while Nib idles from "
            "the stage start (l11s3_a1 7 s; own 0–24 s), R2 r 23 → 83 in 1.0 s only after a respawn → saw_blade "
            "regrow_first false: the first life starts at r 83, every reset (death or Restart) regrows from r 23 "
            "(Restart in the reference: UNKNOWN, treated as a respawn). The pop-up on the ledge edge rises with z 0 and "
            "stays a half disc (it showed its whole disc)",
            "Implementation: the stab is a second, hidden saw on the same centre (one saw runs one sequence per life); "
            "it shows at r 83 exactly over the resting saw and hides again at r 83",
        ],
    },
    # 011·4 S-Maze — R1 two wall saws in the start shaft swap walls in 0.1 s as Nib leaves the ledge; R2 on a
    # timer from the swap the upper one runs down to the corner (1200 pt/s) at 0.95 s and the lower one comes down
    # to the floor at 1.44 s and sinks; R3 a corridor x line sends the corner saw rolling (600 pt/s) to the foot of
    # ladder 2: it parks 0.8 s and climbs the column wall at 150 pt/s; R4 a peek saw in the right shaft comes out,
    # retracts as Nib nears and comes out again once he is below; R5 a pop-up in the room as he lands; A1 a saw
    # comes back out of the ladder-2 wall along the middle corridor floor (600 pt/s) and parks at the foot of
    # ladder 1: no stopping between the ladders.
    {
        "spawn": v(120, 144), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [r(48, 144, 144, 576), S4_CEIL, r(288, 0, 48, 528), r(336, 0, 912, 144), r(384, 192, 432, 144),
                             r(336, 384, 384, 144), r(768, 336, 48, 240), r(864, 144, 384, 288),
                             r(192, 576, 1056, 144)],
        "nodes": [
            saw("SawA", v(S4_SHAFT_L, S4_LO_Y), 38, behind_terrain=True, trigger_rect=S4_WALKOFF,
                steps=[{"to": v(S4_SHAFT_R, S4_LO_Y), "time": 0.1},
                       {"wait": round(S4_LOW_RUN - 0.1, 2), "to": v(S4_SHAFT_R, 576), "speed": 1200.0},
                       {"to": v(S4_SHAFT_R + 12, 576), "time": 0.1},
                       {"to": v(S4_SHAFT_R + 12, 640), "time": 0.33, "hide": True}]),
            saw("SawB", v(S4_SHAFT_R, S4_UP_Y), 38, behind_terrain=True, fire_with=Path("../SawA"),
                hold_triggers=[S4_CHASE_X],
                steps=[{"to": v(S4_SHAFT_L, S4_UP_Y), "time": 0.1},
                       {"wait": round(S4_TOP_RUN - 0.1, 2), "to": v(S4_SHAFT_L, 576), "speed": 1200.0},
                       {"hold": 0, "roll": 1, "speed": 600.0, "until_x": 768.0, "fall": False},
                       {"wait": 0.8},
                       {"to": v(768, 336), "speed": 150.0},
                       {"to": v(816, 336), "time": 0.3, "hide": True}]),
            rung("R2a", 720, 528), rung("R2b", 720, 480), rung("R2c", 720, 432), rung("R2d", 720, 384),
            saw("MidSaw", v(800, 384), 37, behind_terrain=True, start_hidden=True,
                trigger_rect=r(466, 336, 4, 48),
                steps=[{"roll": -1, "speed": 600.0, "until_x": 360.0, "fall": False}]),
            rung("R1a", 336, 336), rung("R1b", 336, 288), rung("R1c", 336, 240), rung("R1d", 336, 192),
            saw("Peek", v(778, 240), 37, behind_terrain=True, start_hidden=True, trigger_rect=r(746, 144, 4, 48),
                hold_triggers=[r(795, 144, 4, 48), r(816, 300, 48, 276)],
                steps=[{"to": v(816, 240), "time": 0.1}, {"hold": 0, "to": v(778, 240), "time": 0.47},
                       {"hold": 1, "to": v(816, 240), "time": 0.07}]),
            popup("RoomPop", v(958, 576), 25, trigger_rect=r(816, 552, 96, 24), zone_require="landed"),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Fall down the right wall, slip left past the lower saw, and never stop until the door.",
            "mechanic": "saw_blade",
            "tags": ["saw", "chase", "hidden", "vertical", "keep_moving", "precision_jump", "multi_trap",
                     "low_ceiling"],
            "par": 14.0, "deaths": (3, 7), "naive_dies": True,
            "solution": ["dir r", "to 270", "wait 6", "dir l", "wait 9", "dir 0", "grounded", "dir r", "to 750",
                         "jump 30", "grounded", "jump 30", "grounded", "jump 30", "grounded", "jump 30", "grounded",
                         "dir l", "to 362", "jump 30", "grounded", "jump 30", "grounded", "jump 30", "grounded",
                         "jump 30", "grounded", "dir r", "to 860", "grounded", "jump 30", "grounded", "to 1176"],
        },
        "name": "S-Maze",
        "map": [
            ("R1", "Two wall saws (r 38) in the start shaft swap walls in 0.1 s as Nib leaves the ledge (his feet "
                   "6 pt into the shaft, any x)",
             ["SawA", "SawB"], "RETAINED"),
            ("R2", "On a timer from the swap (landed or not): 0.95 s after it the upper saw runs down the wall to "
                   "the corner (1200 pt/s); 1.44 s after it the lower one comes down to the floor and sinks",
             ["SawA", "SawB"], "RETAINED"),
            ("R3", "106 pt before ladder 2 the corner saw rolls (600 pt/s) to the ladder foot, parks 0.8 s and "
                   "climbs the column wall at 150 pt/s, then sinks into it",
             ["SawB", "R2a", "R2b", "R2c", "R2d"], "RETAINED"),
            ("A1", "A saw comes back out of the ladder-2 wall along the middle corridor floor (600 pt/s) and parks "
                   "at the foot of ladder 1: no stopping between the ladders", ["MidSaw", "R1a", "R1b", "R1c", "R1d"],
             "ADDED"),
            ("R4", "A peek saw in the right shaft wall comes out, retracts as Nib nears and comes out again once "
                   "he is below it", ["Peek"], "RETAINED"),
            ("R5", "Landing in the room, a floor saw pops up (70 ms) 69 pt ahead and stays; jump it to the door",
             ["RoomPop", "@exit"], "RETAINED"),
        ],
        "wrong": [
            ("hold right down the shaft", ["dir r", "wait 300"], ["SawA", "SawB"]),
            ("drop straight off the ledge (the swap fires for any drop)", ["dir r", "to 200", "dir 0", "wait 150"],
             ["SawA", "SawB"]),
            ("stand at the shaft bottom", ["dir r", "to 270", "wait 6", "dir l", "wait 9", "dir 0", "grounded",
                                           "wait 120"], ["SawA", "SawB"]),
            ("wait at the foot of ladder 2", ["dir r", "to 270", "wait 6", "dir l", "wait 9", "dir 0", "grounded", "dir r",
                                              "to 750", "dir 0", "wait 120"], ["SawB"]),
            ("stop in the middle corridor", ["dir r", "to 270", "wait 6", "dir l", "wait 9", "dir 0", "grounded", "dir r",
                                             "to 750", "jump 30", "grounded", "jump 30", "grounded", "jump 30",
                                             "grounded", "jump 30", "grounded", "dir l", "to 420", "dir 0", "wait 120"],
             ["MidSaw"]),
            ("walk on after landing in the room",
             ["dir r", "to 270", "wait 6", "dir l", "wait 9", "dir 0", "grounded", "dir r", "to 750", "jump 30", "grounded",
              "jump 30", "grounded", "jump 30", "grounded", "jump 30", "grounded", "dir l", "to 362", "jump 30",
              "grounded", "jump 30", "grounded", "jump 30", "grounded", "jump 30", "grounded", "dir r", "to 860",
              "grounded", "wait 60"], ["Peek", "RoomPop"]),
        ],
        "why": "The reference lets Nib rest between the ladders; ours sends the chaser back out along the middle "
               "corridor, so the whole maze is one run.",
        "decisions": [
            "Owner decision 2026-12-18 (open question after the playtest): the start is a low tunnel as in the "
            "reference (start pocket one corridor high, its roof over the ledge and the shaft mouth): roof S4_CEIL "
            "x 48–288, bottom y 96, 48 pt over the ledge. Plain terrain (VTC: nothing moves, nothing hints); the "
            "route (walk off, fall) is unchanged; a jump off the ledge bumps the roof as in the reference",
            "UNKNOWN (phone check): saw hitbox vs sprite (death 1, ≈ 9 px gap). Ours: kill circle = radius − 2",
            "011-4b (phone check 2026-12-17, B03Q life 5): the corridor chaser climbs on a TIMER (it climbed while Nib "
            "stood on the second rung with no input and killed him; 0.87–0.91 s after parking, own1 0.87 s). D14 "
            "(owner-approved 2026-12-17): ours parks 0.8 s, ≈ 0.07–0.1 s (2–3 f) tighter than the reference: allowed "
            "(harder), kept as a written exception",
            "UNKNOWN (phone check): is the room pop-up triggered by the landing or by x? Ours: the landing",
            "011-4d / N1 (phone check 2026-12-17, 5/5 lives incl. one that died in the air and never landed): the "
            "shaft saws run on a TIMER from the wall swap, not on the landing: top saw 0.935–0.97 s, lower saw "
            "1.436–1.438 s after the swap. D14 (owner-approved 2026-12-17): ours 0.95 s / 1.44 s from the swap's "
            "start (the old draft ran them at the landing, 0.17 / 0.23 s earlier on a straight fall, and only if Nib "
            "landed). Wrong routes 'hold right down the shaft' and 'stand at the shaft bottom' still die by them",
            "Owner playtest 2026-12-17 (the shaft saws neither swapped nor ran down): the swap trigger was a thin x line "
            "(x 227–231) that the bot's run crosses but a Nib who steps off and drops near the wall (centre ≈ 210) "
            "never touches, so nothing fired and the timers never started. Reference: the swap comes as Nib walks off "
            "the start ledge (cx 215–221, 3 + 5 lives, ≈ 32–38 px past the ledge edge). Ours now: the whole shaft width "
            "just under the ledge top (feet 6 pt below it), so every way into the shaft fires it; a running walk-off "
            "fires at centre ≈ 221 (1 frame later than the old line). The 0.95 / 1.44 s timers (D14) run from it. New "
            "wrong route 'drop straight off the ledge' dies by the swapped top saw (the reference death 1). RoomPop "
            "rises with z 0: a half disc (it showed its whole disc)",
            "Owner playtest 2026-12-17 (frame looks wider): measured vs ours, ref px → pt: start shaft 183–280 (97) → "
            "192–288 (96); bottom corridor 183–760 × 48 → 192–768 × 48; middle corridor 329–760 × 46 → 336–768 × 48; "
            "top corridor 329–857 × 48 → 336–864 × 48; ladder columns 49 → 48; right shaft 809–857 → 816–864; room "
            "857–1240 × 146 → 864–1248 × 144. Every width already matches the measured one (± 1); nothing changed. "
            "Open: our Nib is 36 pt tall against the reference 40 px, so the same room reads ≈ 11 % roomier around him",
            "UNKNOWN (phone check): the peek saw's come-out time and its retract trigger (timer 0.2 s vs Nib's x); "
            "ours: 0.1 s out, retract at Nib x ≈ 783 over 0.47 s, out again in 0.07 s once he is below it",
            "Feasibility: between the swapped shaft saws (r 38, reference D ≈ 75) a straight fall fits a 6 pt band "
            "(Nib centre x 237–243); the reference band is ≈ 9 px. Kept: it still passes both saws, the drift is the readable way",
            "Polish: the one-way rung art is 72 pt wide; a 48 pt rung draws 24 pt into the wall (no collision change)",
        ],
    },
    # 011·5 Saw Riders — R1 a bottomless room under a low ceiling at the start: Nib can jump only at the ledge
    # end; R2 0.35 s after Nib first moves, saw 1 comes out of the left wall, flies right at 165 pt/s, bounces at
    # the right block and flies back at 188 pt/s; its top carries Nib; R3 saw 2 comes out of the right opening at
    # Nib x ≈ 398 and flies left at 280 pt/s under the rider; R4 saw 3 comes out of the bottom-left pocket at Nib
    # x ≈ 980 and runs at 225 pt/s through the door ledge; ride it to the door; R5 the flying saws' sides are safe
    # (only their middle band kills); A1 while Nib waits in the opening, a second saw on saw 2's line comes out of
    # the right wall 1.2 s after he lands there: hop it; A2 landing on the door ledge (stepping off saw 3's front)
    # a hidden saw pops up under Nib: ride saw 3 into the door. Softlock guards: saw 1 comes again while Nib is on
    # the start ledge after its round trip; saw 2b comes again while he stays in the opening.
    {
        "spawn": v(168, 192), "kill_y": KILL_Y, "props": dict(ref_props(576.0), edge_footing=S5_FOOTING),
        "solids": walls() + [r(48, 96, 192, 48), r(48, 192, 240, 288), r(48, 576, 240, 144), r(1056, 48, 192, 144),
                             r(1056, 288, 192, 192), r(1104, 576, 144, 144)],
        "nodes": [
            ("trap", "Start", {"script": "first_input"}),
            saw("Saw1", v(-4, S5_Y1), 50, behind_terrain=True, start_hidden=True, rideable=True,
                fire_with=Path("../Start"), chain_delay=0.35, kill_band=S5_BAND, again_rect=S5_LEDGE,
                again_delay=0.35,
                steps=[{"to": v(1006, S5_Y1), "speed": 165.0}, {"to": v(-60, S5_Y1), "speed": 188.0, "hide": True}]),
            saw("Saw2", v(1306, S5_Y2), 50, behind_terrain=True, start_hidden=True, trigger_rect=r(410, 0, 4, 480),
                kill_band=S5_BAND,
                steps=[{"to": v(-60, S5_Y2), "speed": 280.0, "hide": True}]),
            saw("Saw2b", v(1306, S5_Y2), 50, behind_terrain=True, start_hidden=True,
                trigger_rect=r(1056, 240, 192, 48), zone_require="landed", trigger_delay=1.2, kill_band=S5_BAND,
                again_rect=S5_SLOT, again_delay=1.2,
                steps=[{"to": v(-60, S5_Y2), "speed": 280.0, "hide": True}]),
            saw("Saw3", v(-4, S5_Y3), 45, behind_terrain=True, start_hidden=True, rideable=True,
                trigger_rect=r(992, 0, 4, 288), kill_band=S5_BAND,
                steps=[{"to": v(1340, S5_Y3), "speed": 225.0, "hide": True}]),
            popup("DoorPop", v(1140, 576), 36, trigger_rect=r(1104, 560, 144, 16), zone_require="landed"),
            ("exit", "Exit", {"position": v(1176, 576), "enter_airborne": True}),
        ],
        "def": {
            "difficulty": 5,
            "goal": "Board the saw at the ledge end, ride it across, run at the second pass in the opening, drop onto the low saw and ride it home.",
            "mechanic": "saw_blade",
            "tags": ["saw", "carry", "hidden", "timing", "patience", "precision_jump", "low_ceiling", "pit", "finale"],
            "par": 14.0, "deaths": (4, 9), "naive_dies": True,
            "solution": ["dir r", "to 262", "dir 0", "wait 72", "jump 30", "grounded", "wait 270", "dir r",
                         "to 1070", "grounded", "dir 0", "wait 92", "dir r", "jump 30", "grounded", "dir 0", "wait 28",
                         "dir l", "to 1040", "dir 0", "grounded", "wait 100", "dir l", "to 1176"],
        },
        "name": "Saw Riders",
        "map": [
            ("R1", "No floor between the ledges (a fall kills); a low ceiling over the start ledge: Nib can jump "
                   "only at its end", ["@terrain"], "RETAINED"),
            ("R2", "0.35 s after Nib first moves, saw 1 (r 50) comes out of the left wall, flies right at 165 pt/s, "
                   "bounces at the right block and flies back at 188 pt/s into the wall; its top carries Nib. Once "
                   "back in the wall, while Nib stays on the start ledge it comes again 0.35 s later (ours, softlock guard)",
             ["Start", "Saw1"], "RETAINED"),
            ("R3", "At Nib x ≈ 398 saw 2 (r 50) comes out of the right opening and flies left at 280 pt/s under the "
                   "rider, into the left block", ["Saw2"], "RETAINED"),
            ("A1", "1.2 s after Nib lands in the opening, a second saw on saw 2's line comes out of the right wall "
                   "(280 pt/s): hop it under the 96 pt opening. Once it has gone, while Nib stays in the opening it "
                   "comes again 1.2 s later (softlock guard)", ["Saw2b"], "ADDED"),
            ("R4", "At Nib x ≈ 980 saw 3 (r 45) comes out of the bottom-left pocket and runs at 225 pt/s through the "
                   "door ledge; drop onto it and ride or walk to the door", ["Saw3", "@exit"], "RETAINED"),
            ("R5", "A flying saw's sides do not kill (Nib slid down a side overlapping it): only the middle band "
                   "(|dx| ≤ r/2) kills, the cap carries", ["Saw1", "Saw2", "Saw3"], "RETAINED"),
            ("R6", "Narrow footing (owner playtest): Nib slips off a ledge edge once his centre is 7 pt past it, as "
                   "the reference Nib (a 14 px body) does", ["@terrain"], "RETAINED"),
            ("A2", "Landing on the door ledge (walking off saw 3's front) a hidden saw (r 36) pops up (70 ms) under "
                   "Nib: ride saw 3 into the door", ["DoorPop", "@exit"], "ADDED"),
        ],
        "wrong": [
            ("walk off the ledge", ["dir r", "wait 240"], ["Saw1"]),
            ("wait on the ledge for saw 1", ["dir r", "to 262", "dir 0", "wait 200"], ["Saw1"]),
            ("stand in the opening", ["dir r", "to 262", "dir 0", "wait 72", "jump 30", "grounded", "wait 270",
                                      "dir r", "to 1070", "grounded", "dir 0", "wait 200"], ["Saw2b"]),
            ("drop early", ["dir r", "to 262", "dir 0", "wait 72", "jump 30", "grounded", "wait 270", "dir r",
                            "to 1070", "grounded", "dir 0", "wait 92", "dir r", "jump 30", "grounded", "dir l",
                            "to 1040", "dir 0", "wait 120"], ["Saw3"]),
            ("walk off saw 3's front onto the ledge", ["dir r", "to 262", "dir 0", "wait 72", "jump 30", "grounded",
                                                       "wait 270", "dir r", "to 1070", "grounded", "dir 0", "wait 92",
                                                       "dir r", "jump 30", "grounded", "dir 0", "wait 28", "dir l",
                                                       "to 1040", "dir 0", "grounded", "dir r", "to 1176"],
             ["Saw3", "DoorPop"]),
            ("ride saw 1 all the way back (softlock guard)", ["dir r", "to 262", "dir 0", "wait 72", "jump 30",
                                                              "grounded", "wait 900"], ["Saw1"]),
            ("hop the second saw, then miss saw 3 (softlock guard)",
             ["dir r", "to 262", "dir 0", "wait 72", "jump 30", "grounded", "wait 270", "dir r", "to 1070", "grounded",
              "dir 0", "wait 92", "dir r", "jump 30", "grounded", "dir 0", "wait 600"], ["Saw2b", "Saw3"]),
        ],
        "why": "The reference wait in the opening is free and the door ledge can be walked; ours sends a second saw "
               "through the opening, so the wait for saw 3 has a hop in it, and only the ride on saw 3 reaches the door.",
        "decisions": [
            "Evidence (011-5a, contradictions review CLEAR for the sides, applied 2026-12-16, D7 ratified 2026-12-17): two side overlaps "
            "without death (own1@150004–150070 ≈ 7 px for 3 frames, own1@127781–127815) → R5: saw_blade kill_band 0.5 "
            "on saws 1, 2, 3 and 2b (same look, same rule in the room): only |dx| ≤ r/2 kills (the band = the 60° "
            "cap's width; a 7 px side overlap is far outside it). Bottom contact was never seen: it still kills in the "
            "band (UNKNOWN (deferred, owner-approved 2026-12-17) 011-5a underside: the phone check saw one more side "
            "contact, dx ≈ 0.85 r, no death; never a true underside contact). Measured with the bot: the bounce step-off window (15 f) and the "
            "saw 2b hop window (17 f) are the same as with deadly sides; only walking off saw 3's front opened → A2",
            "Validator: EXIT_UNREACHABLE is info here (dynamic: bot-verified): the static estimate has no carry stops "
            "for a rideable saw; suite 19 plays the solution",
            "011-5b (phone check 2026-12-17, B03Q life 2): saw 1 makes one trip per life: Nib stood 21.7 s in the "
            "bottom-left pocket and nothing came (saw 1 gone into the wall 158.8, nothing to 172.1) → ours one round "
            "trip per life; the ledge guard below (again_rect) stays ours (softlock), the pocket stays a dead end as in "
            "the reference",
            "UNKNOWN (phone check): is saw 3 triggered by Nib x ≈ 980 or chained from saw 2? Ours: the x line (3/3 measured)",
            "UNKNOWN: saw 1's start point inside the wall and the width of the rideable top were not measured; "
            "ours: centre just behind the left wall, a 60° cap (one radius wide)",
            "Saw 2 cannot reach Nib on the intended route (it passes under the rider), as in the reference: no wrong route kills by it",
            "Door: enter_airborne (entered on overlap): the owner rode saw 3 (26 pt above the ledge) into the door, and "
            "so does ours; with safe sides a walk off saw 3's front would reach the ledge, so A2's pop-up (landed zone on "
            "the ledge surface, the 011·3 A1 pattern) takes that back; the rider never lands on the ledge",
            "Softlock guards (ours, the 014·5 principle; card review 011·5 a/b): (a) riding saw 1 all the way back puts "
            "Nib on the start ledge after saw 3 has gone; saw 1 comes again (saw_blade again_rect = the ledge, 0.35 s, "
            "as often as he stays): the same death as 'wait on the ledge for saw 1'; boarding it again only leads to "
            "the opening. (b) missing saw 3 leaves Nib in the opening; saw 2b comes again 1.2 s after it has gone "
            "(≥ 6 s after his landing, long after saw 3's last boarding point): a standing hop cannot clear it. No "
            "trigger, time or speed of the reference saws changed; wrong routes 'ride saw 1 all the way back' and "
            "'hop the second saw, then miss saw 3' must die",
            "D1 (owner-approved 2026-12-17): a fall off the ledge end steered left lands in the bottom-left pocket "
            "(as the reference, phone check 011-5b: nothing comes there in the reference either); no guard: a saw sent "
            "through it would be a ride to the door that skips the room. The pit or Restart is the way out",
            "D2 (owner-approved 2026-12-17): creative route kept: riding saw 1 back and dropping onto saw 3 mid-room "
            "clears (≈ 9 f window per step-off timing, bot); it faces R1–R4 and skips the opening (A1). Harder than the "
            "A1 hop window (17 f)",
            "D15 (owner-approved 2026-12-17): saw 1 shows ≈ 1.0 s after the first R in the phone check (ours fires "
            "0.35 s after the first move) and saw 3 ≈ 0.5 s after x 980 (ours at once): ours kept (earlier = harder) "
            "until the old capture is re-read with the same method",
            "Owner playtest 2026-12-17 ('không bị tuột như bản gốc' = standing right at a ledge edge, the reference Nib "
            "slips off, ours stays): the measured notes have no slip sample; the only measured cause is the reference "
            "Nib's standing body, 14 px wide (ours: P-S2 collider 24, which stands until its centre is 12 pt past an "
            "edge). Stage-level, P-S2 untouched: Stage.edge_footing 7 (= half the measured body): on still terrain with "
            "nothing under Nib within ±7 pt of his centre he slides off (120 pt/s, ours) and falls. Saw caps (carriers) "
            "are left alone (their footing: UNKNOWN). Only harder (less standing room at the start-ledge end, the "
            "opening's edge and the door ledge); the solution and wrong routes are unchanged; suite 31 checks it",
            "Owner playtest 2026-12-17 ('ô chứa' too wide): measured vs ours, ref px → pt: bottom-left pocket x 40–280 × "
            "y 480–577 → 48–288 × 480–576 (240 × 96 both); start ledge headroom 143–191 → 144–192; ceiling end 231 → 240; "
            "ledge end 280 → 288; opening y 191–289 → 192–288. Every size already matches; nothing changed. Which space "
            "the owner meant is open (see 011·4: our Nib is 36 pt tall vs 40 px). DoorPop rises with z 0: a half disc",
            "Implementation: a standing hop cannot clear a r 50 saw under the 96 pt opening; a running hop toward it can (≥ 16 f)",
        ],
    },
]
