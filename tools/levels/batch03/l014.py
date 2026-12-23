# Level 014 · Physics Swap (D4–D5). Phase 4.3 Batch 03. DRAFT (pre Design Gate): not for production; every
# stage waits for the owner's review and the phone checks listed in "decisions".
# Reference: reference L14, measured in docs/research/batch03_l14_measured.md (movement §B, stages §C, engine §D).
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2 (baseline_physics), Sunset Mint.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.
#
# The reference verb is the ordinary run-and-jump; what changes is the PHYSICS, per stage (§B):
#   014·1 P-S2 as measured (walk 246, gravity 2 350–2 700, jump ≈ 57–66 pt: our 244 / 2 596 / 60) + auto-run
#         (after the first L / R press Nib keeps running that way with no button: ControlRule phys_auto_run);
#   014·2 low gravity 400 pt/s², fall cap 150, jump rise ≈ 206 (v0 406);
#   014·3 walk changes at floor buttons: 244 → 89 → 500 → 91 pt/s (jump as P-S2);
#   014·4 walk 594, constant fall 54 pt/s (the reference never jumped: our P-S2 jump kept);
#   014·5 heavy gravity 4 800, fall cap 900, walk 234, jump rise ≈ 18 pt (v0 420, see 014·5).
# Engine (Phase 4.3, done for L14; no engine file is changed by this spec):
#   gap 1  ControlRule phys_run_speed / phys_gravity / phys_max_fall / phys_jump_velocity (per-stage physics);
#   gap 2  ControlRule fire_run_speed (a zone-fired speed change: the 014·3 floor buttons);
#   gap 3  pressed-button look: a non-solid moving_block (solid = false) with the shared nub look (nub = true,
#          SunsetMint.draw_nub: a rounded little piece of the terrain material) that sinks 6 pt behind its floor
#          (owner playtest 2026-12-17: the first terrain hump looked ugly, the dark look was rejected);
#   gap 4  moving_block solid = false (014·2 fake plate D);
#   gap 5  moving_block "size" step (014·2 plate E shrinks from both ends about its centre);
#   also   saw_blade "radius" steps (014·4 growing / shrinking saw), Stage kill_top_y (014·5 lift out the top),
#          ControlRule phys_auto_run (014·1, owner playtest 2026-12-17).
# ENGINE GAP left (014·2): a solid = false moving_block still pushes / lifts Nib (manual _push); see 014·2.
# Button presses use "snap" steps: a non-solid button that tweens down pushes (crushes) the Nib standing on it.
# Conversion: play px ≈ our pt (§0). Our Nib collider is 24 pt wide (the reference Nib ≈ 14 play): gaps that must
# NOT be crossable (014·5 stairs and pillars) keep the reference's gap / Nib-width ratio, not its raw width.

LEVEL = {
    "name": "Physics Swap",
    "reference": "reference L14",
    "goal": "Same run and jump, different physics in every stage: floaty, slow, fast, sinking, heavy.",
    "tags": ["controls", "spikes", "saw", "relocate", "timing"],
}

KILL_Y = 780.0
KILL_Y_OPEN = 756.0     # open bottom (014·2, 014·5): dead once the whole body (36 pt) is below the bottom edge (720)
KILL_TOP = -60.0
NO_ZONE = r(0, 0, 0, 0)
PRESS = [{"to": v(0, 6), "snap": True}]      # a pressed button sinks 6 pt (snap: never pushes Nib)


def props(**kw):
    p = ref_props(576.0)
    p.update(kw)
    return p


def block(name, rect, steps=None, **kw):
    """A terrain-look moving block (VTC: drawn as terrain at rest)."""
    p = {"script": "moving_block", "block_rect": rect, "stone": False}
    if steps:
        p["steps"] = steps
    p.update(kw)
    return ("trap", name, p)


def pop_spikes(name, x, base, n, **kw):
    """A hidden 15 pt row flush under the surface `base`; pops in 2 frames and stays up once fired."""
    p = {"script": "hidden_spikes", "spikes_pos": v(x, base - 15.0), "count": n, "tall": True,
         "visual_hazard": True, "up_time": -1.0, "reveal_on_fire": True, "pop_time": 0.07}
    p.update(kw)
    return ("trap", name, p)


def rule(name, **kw):
    """A ControlRule (per-stage physics base, or a fired change with apply_base False)."""
    p = {"script": "control_rule", "show_cue": False}
    p.update(kw)
    return ("trap", name, p)


# ================================================================================================
# 014·1 Spike Corridor — R1 physics = P-S2 (measured walk 246, jump 57–66, gravity 2 350–2 700) with auto-run (once
# L or R is pressed Nib keeps running that way, no button held; a wall stops him, only the other button turns him);
# R2 two floors:
# floor and a shelf above it, the door at the shelf's left end; R3 floor spikes pop 117 pt ahead of Nib;
# R4 a spring at the floor's right end throws Nib up through the gap right of the shelf; R5 shelf spikes pop
# 112 pt ahead of a Nib walking left; R6 just past them the shelf erodes into a hole over the floor spikes;
# R7 spikes pop in front of the door (80 pt ahead); R8 the door is entered in the air.
# A1 a second floor strip pops before the spring when Nib lands past the first; A2 the shelf's right end, where
# the spring throw lands, has teeth that pop 0.25 s after the landing.
# ================================================================================================
S1_SOLUTION = ["grounded", "dir r", "to 538", "jump 30", "grounded", "to 920", "jump 30", "grounded",
               "to 1130", "jump 30", "aim 1212", "aim 1100", "dir l", "to 800", "jump 30", "grounded",
               "wait 2", "to 656", "jump 30", "grounded", "to 222", "jump 30", "clear 240"]
S1 = {
    "spawn": v(96, 576), "kill_y": KILL_Y, "props": props(),
    "solids": walls() + [r(48, 0, 1200, 48), ground(48, 1200), r(48, 432, 528, 48), r(624, 432, 528, 48)],
    "nodes": [
        rule("Phys", phys_auto_run=True, support_only=True),   # kills nothing: not a trap type in the estimate
        pop_spikes("FloorSpikes", 576, 576, 2, trigger_rect=r(447, 528, 12, 48)),
        pop_spikes("FloorSpikes2", 960, 576, 2, trigger_rect=r(624, 552, 240, 24), zone_require="landed"),
        ("trap", "Spring", {"script": "spring_trap", "pad_pos": v(1212, 576)}),
        pop_spikes("LandTeeth", 1056, 432, 4, trigger_rect=r(1056, 408, 96, 24), zone_require="landed",
                   trigger_delay=0.25),
        pop_spikes("ShelfSpikes", 720, 432, 2, trigger_rect=r(800, 396, 80, 36), zone_require="grounded",
                   zone_dir=-1),
        ("trap", "Hole", {"script": "collapsing_floor", "segment_rect": r(576, 432, 48, 48),
                          "trigger_rect": r(636, 396, 48, 36), "shake_time": 0.1,
                          "zone_require": "grounded", "zone_dir": -1}),
        pop_spikes("DoorSpikes", 144, 432, 2, trigger_rect=r(232, 396, 40, 36), zone_dir=-1),
        ("exit", "Exit", {"position": v(108, 432), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 4,
        "goal": "Every strip of floor can grow teeth: jump them as they pop, ride the spring up and walk the shelf home.",
        "mechanic": "hidden_spikes",
        "tags": ["spikes", "hidden", "spring", "two_tier", "keep_moving", "first_contact"],
        "par": 12.0, "deaths": (3, 6), "naive_dies": True,
        "solution": S1_SOLUTION,
    },
    "name": "Spike Corridor",
    "map": [
        ("R1", "Physics: the normal run and jump (measured walk 246, jump 57–66 pt, gravity 2 350–2 700 = P-S2), "
               "with auto-run: after the first L / R press Nib keeps running that way with no button held (a wall "
               "stops him, only the other button turns him; every life starts standing)",
         ["@stage.baseline_physics", "Phys"], "RETAINED"),
        ("R2", "Two floors: the floor and a shelf over it, the door at the shelf's left end, a gap right of it",
         ["@terrain", "@exit"], "RETAINED"),
        ("R3", "Floor spikes (2 teeth) pop in 2 frames when Nib on the floor is 117 pt before them",
         ["FloorSpikes"], "RETAINED"),
        ("R4", "A spring at the floor's right end throws Nib up through the gap to shelf height",
         ["Spring"], "RETAINED"),
        ("R5", "Shelf spikes pop when Nib walking left on the shelf is 112 pt before them", ["ShelfSpikes"],
         "RETAINED"),
        ("R6", "Just past the shelf spikes the shelf erodes into a 48 pt hole over the floor spikes (≤ 0.13 s)",
         ["Hole"], "RETAINED"),
        ("R7", "Spikes pop right in front of the door when Nib walking left is 80 pt before them",
         ["DoorSpikes"], "RETAINED"),
        ("R8", "The door is entered in the air (the jump over the door spikes)", ["@exit"], "RETAINED"),
        ("A1", "A second floor strip pops before the spring when Nib lands past the first strip",
         ["FloorSpikes2"], "ADDED"),
        ("A2", "The shelf's right end, where the spring throw lands, grows teeth 0.25 s after the landing",
         ["LandTeeth"], "ADDED"),
    ],
    "wrong": [
        ("walk the floor", ["dir r", "to 700"], ["FloorSpikes"]),
        ("walk on after the first strip", ["grounded", "dir r", "to 538", "jump 30", "grounded", "to 1100"],
         ["FloorSpikes2"]),
        ("turn back where the spring lands", S1_SOLUTION[:12] + ["grounded", "dir r", "wait 6", "dir l", "wait 60"],
         ["LandTeeth"]),
        ("walk the shelf", S1_SOLUTION[:12] + ["dir l", "to 600"], ["ShelfSpikes"]),
        ("fall through the hole and turn back", S1_SOLUTION[:16] + ["wait 20", "dir r", "wait 60"],
         ["Hole", "FloorSpikes2"]),
        ("walk into the door", S1_SOLUTION[:20] + ["to 110"], ["DoorSpikes"]),
    ],
    "why": "Same two floors and four pop-up surprises; a second floor strip and a biting landing spot add two jumps.",
    "decisions": [
        "Physics: the measured S1 numbers equal P-S2 (walk 246 vs 244, jump ≈ 60): only the auto-run rule below",
        "Auto-run (owner playtest 2026-12-17, 'Nib keeps moving with no button'; checked in the video): in reference S1 "
        "Nib ran on at the full walk with no button held in both recordings (B03Q_c05 86.6–88.1 s and 93.7–97.6 s, "
        "L13b_c01 194.9–198.0, 205.4–209.3, 209.9–213.8, 216.5–220.0, 220.6–224.7 s: 1.5–4.1 s each at 85–86 "
        "cap/s = 246 pt/s, on the floor, on the shelf and in the air); against a wall he stays there (c05 89.6–90.0 "
        "s) and after the hole's edge stopped him he ran on the same way (81.6–81.8 s); only L / R turned him; each "
        "life started standing until the first press. Ours: ControlRule phys_auto_run (Player.rule_auto_run; "
        "support_only, so the difficulty estimate does not count the rule as a third trap type: D4 kept, windows "
        "unchanged, narrowest 7 f = the D4 floor). "
        "Wrong routes re-planned: no Nib can stand still, so 'stand where the spring lands' became 'turn back "
        "where the spring lands' and the hole route falls through the hole and turns back into the second floor "
        "strip (a Nib running on through the hole lands left of the floor spikes and loses the shelf, as in the "
        "reference, where the floor spikes also sit right of the hole)",
        "S2 has NO auto-run (video, B03Q_c05 116.7–168 s, L13b_c02 44.9–169 s): after a release Nib slows to a stop "
        "in ≈ 8 frames (≈ 0.25 s, ≈ 10 cap ≈ 30 pt), the same stop as in S3 and S4; ours keeps the P-S2 stop",
        "Hole: collapsing_floor with a 0.1 s wait (the reference erodes open in 0.13 s), fired 60 pt right of it",
        "Shelf 48 pt thick over a 96 pt floor corridor (ref 46 / 97): a floor jump grazes the shelf, as in the "
        "reference",
        "D10 (owner-approved 2026-12-17, accepted as recorded): feasibility probe: stuck=2 are bot-script desyncs (the probe's run-on misses the timed hole), not a "
        "softlock: traced, both clear after a 2 s pause",
    ],
}

# ================================================================================================
# 014·2 Rising Plates — R1 low gravity: 400 pt/s², fall cap 150, jump rise 206 (v0 406); R2 no floor (open
# bottom); start ledge left, door ledge high on the right wall; R3 a spike block stands out of the bottom edge, its
# teeth pop when Nib in the air passes x 448; R4 pillar A rises 0.5 s later at 285 pt/s (a real landing);
# R5 pillar B rises 1.0 s after A (the "bridge" over the spike block); R6 both sink at 77 pt/s when Nib passes
# x 560–600; R7 lift C rises 1.8 s after the sink at 92 pt/s to y 192 (carries Nib up); R8 three saws drop from
# the ceiling onto C at 151 pt/s when C's top passes y 251; R9 plate D rises 1.45 s after the saws at 91 pt/s to
# the ceiling: it is NOT solid; R10 plate E rises 2.0 s after D at 86 pt/s and never stops while visible: from top
# 294 it shrinks from both ends while rising on, gone at top 220 in 0.85 s: jump to the door ledge before it is gone.
# Softlock guard (ours, as 014·5): 2 s after E is gone the start ledge sinks like the pillars (77 pt/s).
# Every plate waits under the bottom edge hidden and not solid until it starts to rise (start_hidden), and the open
# bottom kills once Nib's whole body is below the edge (kill_y 756): a drop into the pit never lands on a plate
# that has not come up yet (owner playtest 2026-12-17).
# A1 the door ledge's front module drops 0.2 s after a landing on it (walk on or jump into the door).
# A2 teeth pop on the door ledge's left face 0.4 s after Nib in the air comes up beside it: a short jump that
# scrapes up the face is cut (added with L14-2: the measured E ends higher, so the jump got ≈ 9 f easier).
# ================================================================================================
S2_PHYS = {"phys_gravity": 400.0, "phys_max_fall": 150.0, "phys_jump_velocity": -406.0}
S2_LOW = 720.0                                       # plates wait just under the bottom edge
S2_SINK = r(560, 0, 40, 720)                          # R6 line (hold zone of A and B)
S2_C_T = 5.1                                          # C's top at y 251: (720 − 251) / 92
S2_E_SHRINK = 294.0                                   # E starts shrinking at top 294 (ref ≈ 291–297) ...
S2_E_GONE = 220.0                                     # ... rises on while shrinking, gone at top 220 (ref ≈ 217)
S2_GUARD = 2.0                                        # softlock guard: the start ledge sinks 2 s after E is gone
S2_TO_A = ["grounded", "dir r", "to 128", "jump 30", "to 456", "dir 0", "grounded"]
S2_TO_C = ["wait 8", "dir r", "jump 30", "wait 22", "dir l", "to 330", "dir 0", "grounded"]
S2_SOLUTION = S2_TO_A + S2_TO_C + ["to 370", "dir 0", "wait 240", "dir r", "jump 30", "to 1030", "dir 0",
                                   "grounded", "wait 200", "dir r", "jump 30", "to 1180", "clear 240"]
S2 = {
    "spawn": v(84, 528), "kill_y": KILL_Y_OPEN, "props": props(),
    "solids": walls() + [r(48, 0, 1200, 48), r(576, 576, 96, 144), r(1200, 144, 48, 48)],
    "nodes": [
        rule("Phys", **S2_PHYS),
        pop_spikes("Teeth", 576, 576, 4, trigger_rect=r(448, 48, 24, 528), zone_require="airborne"),
        block("PillarA", r(384, S2_LOW + 12, 96, 144),
              [{"to": v(0, -144), "speed": 285.0}, {"hold": 0, "to": v(0, 0), "speed": 77.0, "hide": True}],
              hold_triggers=[S2_SINK], fire_with=Path("../Teeth"), chain_delay=0.5, start_hidden=True),
        block("PillarB", r(720, S2_LOW + 12, 96, 144),
              [{"to": v(0, -144), "speed": 285.0}, {"hold": 0, "to": v(0, 0), "speed": 77.0, "hide": True}],
              hold_triggers=[S2_SINK], fire_with=Path("../Teeth"), chain_delay=1.5, start_hidden=True),
        block("LiftC", r(240, S2_LOW, 144, 48), [{"to": v(0, 192 - S2_LOW), "speed": 92.0}],
              fire_with=Path("../PillarA"), fire_signal=Sn("step_started"), fire_count=2, chain_delay=1.8,
              start_hidden=True),
    ] + [saw("Saw%d" % (i + 1), v(x, 70), 22.0, start_hidden=True,
             steps=[{"to": v(x, 192 - 22), "speed": 151.0}],
             fire_with=Path("../LiftC"), chain_delay=S2_C_T) for i, x in enumerate([264.0, 312.0, 360.0])] + [
        block("PlateD", r(816, S2_LOW, 144, 48), [{"to": v(0, 48 - S2_LOW), "speed": 91.0}], solid=False,
              fire_with=Path("../LiftC"), chain_delay=S2_C_T + 1.45),
        block("PlateE", r(960, S2_LOW, 144, 48),
              [{"to": v(0, S2_E_SHRINK - S2_LOW), "speed": 86.0},
               {"to": v(0, S2_E_GONE - S2_LOW), "time": 0.85, "size": v(0, 48), "size_time": 0.85, "hide": True}],
              fire_with=Path("../LiftC"), chain_delay=S2_C_T + 3.45, start_hidden=True),
        block("StartLedge", r(48, 528, 96, 48), [{"to": v(0, 240), "speed": 77.0, "hide": True}],
              fire_with=Path("../PlateE"), fire_signal=Sn("step_started"), fire_count=2,
              chain_delay=0.85 + S2_GUARD),
        ("trap", "FaceTeeth", {"script": "hidden_spikes", "spikes_pos": v(1140, 144), "count": 2, "wall_dir": -1,
                               "up_time": -1.0, "reveal_on_fire": True, "pop_time": 0.07,
                               "trigger_rect": r(1068, 144, 72, 144), "zone_require": "airborne", "trigger_delay": 0.4}),
        ("trap", "LedgeFront", {"script": "collapsing_floor", "segment_rect": r(1152, 144, 48, 48),
                                "trigger_rect": r(1152, 120, 48, 24), "shake_time": 0.2}),
        ("exit", "Exit", {"position": v(1224, 144), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Float across on platforms that rise from below; half of them lie: the bridge sinks, a plate is air, a lift brings saws.",
        "mechanic": "moving_block",
        "tags": ["controls", "relocate", "fake", "saw", "timing", "patience", "chain"],
        "par": 22.0, "deaths": (5, 10), "naive_dies": True,
        "solution": S2_SOLUTION,
    },
    "name": "Rising Plates",
    "map": [
        ("R1", "Low gravity: 400 pt/s², fall cap 150, jump rise 206 (measured 390–410, 150, 206)", ["Phys"],
         "RETAINED"),
        ("R2", "No floor (open bottom); start ledge left, door ledge high on the right wall; once plate E is gone "
               "(no way left to the door) the start ledge sinks like the pillars (ours, softlock guard)",
         ["@terrain", "@exit", "StartLedge"], "RETAINED"),
        ("R3", "A spike block stands out of the bottom edge; its teeth pop in 2 frames when Nib in the air "
               "passes x 448", ["Teeth", "@terrain"], "RETAINED"),
        ("R4", "Pillar A rises 0.5 s after the teeth at 285 pt/s: a real landing", ["PillarA"], "RETAINED"),
        ("R5", "Pillar B rises 1.0 s after A at 285 pt/s, right of the spike block (looks like the bridge)",
         ["PillarB"], "RETAINED"),
        ("R6", "A and B sink at 77 pt/s when Nib passes x 560–600", ["PillarA", "PillarB"], "RETAINED"),
        ("R7", "Lift C rises 1.8 s after the sink starts at 92 pt/s to y 192 and carries Nib up", ["LiftC"],
         "RETAINED"),
        ("R8", "Three saws (Ø 44) appear under the ceiling when C's top passes y 251 and drop onto C at 151 pt/s",
         ["Saw1", "Saw2", "Saw3"], "RETAINED"),
        ("R9", "Plate D rises 1.45 s after the saws at 91 pt/s to the ceiling: not solid", ["PlateD"], "RETAINED"),
        ("R10", "Plate E rises 2.0 s after D at 86 pt/s and never stops while visible: from top 294 it shrinks "
                "from both ends while rising on, gone at top 220 in 0.85 s", ["PlateE"], "RETAINED"),
        ("A1", "The door ledge's front module drops 0.2 s after a landing on it", ["LedgeFront"], "ADDED"),
        ("A2", "Teeth pop on the door ledge's left face 0.4 s after Nib in the air comes up beside it: a short "
               "jump that scrapes up the face is cut", ["FaceTeeth"], "ADDED"),
    ],
    "wrong": [
        ("walk off the start ledge", ["dir r", "to 300"], []),
        ("drop into the pit where lift C waits, before it rises", ["grounded", "dir r", "to 250", "dir 0", "wait 300"],
         []),
        ("float straight right", ["grounded", "dir r", "to 128", "jump 30", "to 700", "wait 200"], ["Teeth"]),
        ("jump to the bridge", S2_TO_A + ["wait 8", "dir r", "jump 30", "to 768", "dir 0", "wait 300"],
         ["PillarA", "PillarB"]),
        ("ride C to the top", S2_TO_A + S2_TO_C + ["to 330", "dir 0", "wait 600"], ["Saw2"]),
        ("land on plate D", S2_SOLUTION[:20] + ["to 888", "dir 0", "wait 400"], ["PlateD"]),
        ("wait on plate E", S2_SOLUTION[:24] + ["wait 400"], ["PlateE"]),
        ("stop on the door ledge's front", S2_SOLUTION[:26] + ["to 1160", "dir 0", "wait 330"], ["LedgeFront"]),
        ("jump short and scrape up the ledge face", S2_SOLUTION[:23] + ["wait 186", "dir r", "jump 30", "wait 120"],
         ["FaceTeeth"]),
        ("float back to the start ledge and wait", S2_TO_A + S2_TO_C + ["wait 90", "dir l", "to 100", "dir 0",
                                                                         "grounded", "wait 1200"],
         ["PlateE", "StartLedge"]),
    ],
    "why": "The same timed chain of rising plates in floaty gravity; the door ledge bites a slow landing and a "
           "short jump that scrapes up its face.",
    "decisions": [
        "Timer chain as measured: teeth → A +0.5 → B +1.0; A/B sink on the x 560 line; C +1.8 after the sink; "
        "saws when C's top passes y 251 (5.1 s of C's rise); D +1.45; E +2.0",
        "Plate E as measured (L14-2, D7 ratified 2026-12-17, video 2/2 lives, docs/research/batch03_contradictions_review.md): rises at "
        "86 pt/s, never stops while visible, starts shrinking at top ≈ 291–297 (ours 294), rises on while shrinking "
        "and is gone at ≈ 217 after ≈ 0.85 s (ours 220, 0.85 s). The first draft stopped at 264 at 92 pt/s. "
        "Window E → door ledge (the bot's wait on E before the jump, frame by frame, 60 fps): first draft 164–273 = "
        "110 f; the measured E alone 180–298 = 119 f (≈ 9 f easier: E ends 44 pt higher); with A2 194–298 = 105 f. "
        "A2 (FaceTeeth; D5, owner-approved 2026-12-17) puts the difficulty back without touching R10: the shrinking end of E stays the last chance",
        "UNKNOWN (phone check §E4): plate D never solid (ours: solid = false)",
        "Softlock guard (ours, the 014·5 principle): after the sink C, D and E run on a timer and nothing comes "
        "back, so a Nib who floats back to the start ledge was stuck alive once E is gone. 2 s after E is gone "
        "(no route to the door is left: D is air, C carries the saws, A and B have sunk) the start ledge sinks at "
        "the pillars' 77 pt/s out of the bottom edge (the open bottom kills, R2). No plate time or speed changes. "
        "Wrong route 'float back to the start ledge and wait' must die",
        "Jump: P-S2 has no variable jump (jump_cut 1), so the rise is always the measured 206",
        "Pit bug (owner playtest 2026-12-17: a drop into the pit where the lift comes up survived before any lift "
        "had risen): pillars A / B, lift C and plate E waited SOLID just under the bottom edge (tops 720 / 732) and "
        "the kill line was feet 780, so a Nib who dropped over them stood on them out of sight, alive. Now they "
        "are start_hidden (no body until their first step starts) and the open bottom kills at feet 756 (the "
        "whole 36 pt body below the 720 edge; the reference shows TAP TO RETRY after a Nib leaves the bottom, "
        "measured notes §0). No plate time, speed or place changes. Wrong route 'drop into the pit where lift C "
        "waits, before it rises' must die",
        "Engine: moving_block solid = false never pushes, carries or crushes (fixed 2026-12-16): Nib falls through "
        "plate D as measured (the wrong route dies by the open bottom)",
    ],
}

# ================================================================================================
# 014·3 Speed Buttons — R1 three corridors (spawn ledge top left, door at the bottom right), a post hangs in
# the middle of each with a floor button under it (Nib walks under, 48 pt clear); every life starts at the P-S2
# walk; R2 button 1 sets the walk to 89 pt/s; R3 saw 1 (Ø 72) comes out of the right wall 0.4 s later and rolls
# left at 197 pt/s to the left end; R4 1.6 s after the saw a hole opens in shelf 1 by the left wall (the only way
# down); R5 button 2 sets the walk to 500 pt/s and spikes pop 0.1 s later 216 pt ahead; R6 button 3 at the right
# end of corridor 2: the spikes go down, a hole opens by the left wall 0.5 s later and saw 2 (Ø 88, fills the
# corridor) appears at the right end 0.67 s later rolling left at 585 pt/s; R7 saw 2 rests at the hole, then
# drops into corridor 3 1.0 s after the corridor-3 button (floor 1.7 s) and rolls right at 300 pt/s at 3.0 s; that
# button sets the walk to 91 pt/s; R8 the gap at the
# right end of shelf 1 (kept; its use UNKNOWN).
# A1 a second strip pops by button 3 when Nib lands past the first one, and stays up for the run back.
# ================================================================================================
S3_RUN1 = ["grounded", "dir r", "to 640", "to 120", "grounded"]
S3_RUN2 = ["to 640", "to 836", "jump 8", "grounded", "wait 3", "jump 8", "grounded"]
S3_BACK = ["dir l", "jump 8", "grounded", "to 120", "grounded"]
S3_DOOR = 1224.0                   # D6: 48 pt right of the first draft's 1176 (keeps the reference race, see decisions)
S3_SOLUTION = S3_RUN1 + S3_RUN2 + S3_BACK + ["to 640", "to %d" % S3_DOOR, "clear 300"]
S3_SAW2_HOLD = r(624, 492, 32, 36)  # D6: button 4 8 pt left of the first draft (still under the post)
S3_SAW2_LEAVE, S3_SAW2_FLOOR, S3_SAW2_ROLL = 1.0, 1.7, 3.0   # D6: after the corridor-3 button (ref +1.00 / +1.71 / +3.01 s)
S3 = {
    "spawn": v(84, 144), "kill_y": KILL_Y, "props": props(main_floor_y=528.0),
    "solids": [r(0, 0, 48, 240), r(0, 240, 96, 480), r(1248, 0, 48, 720), r(48, 0, 1200, 96),
               r(48, 144, 96, 48), r(48, 240, 48, 48), r(144, 240, 1056, 48), r(144, 384, 1104, 48),
               ground(96, 1152, 528), r(624, 96, 48, 96), r(624, 288, 48, 48), r(624, 432, 48, 48)],
    "nodes": [
        rule("Phys"),
        block("Btn1", r(632, 228, 32, 12), PRESS, solid=False, nub=True,
              trigger_rect=r(632, 204, 32, 36)),
        rule("Slow1", apply_base=False, fire_run_speed=89.0, fire_with=Path("../Btn1")),
        saw("Saw1", v(1284, 204), 36.0, start_hidden=True, steps=[{"to": v(84, 204), "speed": 197.0}],
            fire_with=Path("../Btn1"), chain_delay=0.4),
        block("Hole1", r(96, 240, 48, 48), [{"to": v(0, 0), "time": 0.3, "size": v(0, 48), "hide": True}],
              fire_with=Path("../Saw1"), chain_delay=1.6),
        block("Btn2", r(632, 372, 32, 12), PRESS, solid=False, nub=True,
              trigger_rect=r(632, 348, 32, 36)),
        rule("Fast", apply_base=False, fire_run_speed=500.0, fire_with=Path("../Btn2")),
        ("trap", "Spikes2", {"script": "sliding_hazard", "spikes_pos": v(864, 369), "count": 2, "tall": True,
                             "visual_hazard": True, "start_hidden": True, "offset": v(0, 0), "rise_time": 0.07,
                             "move_time": 0.05, "fire_with": Path("../Btn2"), "chain_delay": 0.1,
                             "return_with": Path("../Btn3")}),
        pop_spikes("Strip2", 1152, 384, 2, trigger_rect=r(936, 360, 216, 24), zone_require="landed"),
        block("Btn3", r(1208, 372, 32, 12), PRESS, solid=False, nub=True,
              trigger_rect=r(1200, 348, 48, 36)),
        block("Hole2", r(96, 384, 48, 48), [{"to": v(0, 0), "time": 0.15, "size": v(0, 48), "hide": True}],
              fire_with=Path("../Btn3"), chain_delay=0.5),
        saw("Saw2", v(1204, 340), 44.0, start_hidden=True,
            steps=[{"to": v(140, 340), "speed": 585.0}, {"hold": 0},
                   {"wait": S3_SAW2_LEAVE, "to": v(140, 484), "time": S3_SAW2_FLOOR - S3_SAW2_LEAVE},
                   {"wait": round(S3_SAW2_ROLL - S3_SAW2_FLOOR, 2), "to": v(1340, 484), "speed": 300.0}],
            hold_triggers=[S3_SAW2_HOLD], fire_with=Path("../Btn3"), chain_delay=0.67),
        block("Btn4", r(624, 516, 32, 12), PRESS, solid=False, nub=True,
              trigger_rect=S3_SAW2_HOLD),
        rule("Slow2", apply_base=False, fire_run_speed=91.0, fire_with=Path("../Btn4")),
        ("exit", "Exit", {"position": v(S3_DOOR, 528)}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Every button changes your speed: crawl from a saw, sprint over spikes, then outrun the next saw.",
        "mechanic": "control_rule",
        "tags": ["controls", "speed", "saw", "chase", "spikes", "hidden", "backtrack", "timing"],
        "par": 30.0, "deaths": (6, 11), "naive_dies": True,
        "solution": S3_SOLUTION,
    },
    "name": "Speed Buttons",
    "map": [
        ("R1", "Three corridors (spawn ledge top left, door bottom right), a post with a floor button under it in "
               "each; every life starts at the normal walk", ["Phys", "@terrain", "@exit"], "RETAINED"),
        ("R2", "Button 1 sets the walk to 89 pt/s", ["Btn1", "Slow1"], "RETAINED"),
        ("R3", "Saw 1 (Ø 72) comes out of the right wall 0.4 s after button 1, rolls left at 197 pt/s to the left "
               "end", ["Saw1"], "RETAINED"),
        ("R4", "1.6 s after saw 1 appears a hole opens in shelf 1 by the left wall (0.3 s)", ["Hole1"], "RETAINED"),
        ("R5", "Button 2 sets the walk to 500 pt/s; spikes pop 0.1 s later 216 pt ahead", ["Btn2", "Fast", "Spikes2"],
         "RETAINED"),
        ("R6", "Button 3 at the right end: the spikes go down, a hole opens by the left wall 0.5 s later, saw 2 "
               "(Ø 88) appears at the right end 0.67 s later and rolls left at 585 pt/s",
         ["Btn3", "Spikes2", "Hole2", "Saw2"], "RETAINED"),
        ("R7", "Saw 2 rests at the hole until the corridor-3 button (no timer); 1.0 s after the press it leaves the "
               "hole, is on the floor at 1.7 s and rolls right at 300 pt/s at 3.0 s; that button sets the walk to "
               "91 pt/s", ["Saw2", "Btn4", "Slow2"], "RETAINED"),
        ("R8", "A 48 pt gap at the right end of shelf 1 (by saw 1's entry)", ["@terrain"], "RETAINED"),
        ("A1", "A second strip pops before button 3 when Nib lands past the first one and stays up for the run "
               "back: two fast jumps each way", ["Strip2"], "ADDED"),
    ],
    "wrong": [
        ("walk on after button 1", ["grounded", "dir r", "to 1000"], ["Saw1"]),
        ("wait at button 1", ["grounded", "dir r", "to 640", "dir 0", "wait 400"], ["Saw1"]),
        ("run on after button 2", S3_RUN1 + ["to 640", "to 1000"], ["Spikes2"]),
        ("run on after the first strip", S3_RUN1 + S3_RUN2[:4] + ["wait 60"], ["Strip2"]),
        ("wait at button 3", S3_RUN1 + S3_RUN2 + ["dir 0", "wait 120"], ["Saw2"]),
        ("walk back without a jump", S3_RUN1 + S3_RUN2 + ["to 900"], ["Strip2"]),
        ("rest in corridor 3", S3_RUN1 + S3_RUN2 + S3_BACK + ["to 640", "to 800", "dir 0", "wait 600"], ["Saw2"]),
    ],
    "why": "The same three speed buttons and saw runs; a second strip makes both fast runs a double jump.",
    "decisions": [
        "UNKNOWN (phone check §E1): buttons set fixed speeds (89 / 500 / 91) or toggle? Ours set (both fit the "
        "recording); the shelf-1 gap kept as terrain: reaching it means passing saw 1",
        "L14-5 / D6 (phone check 2026-12-17, owner-approved 2026-12-17): saw 2 waits at the hole for the "
        "corridor-3 button (41.7 s with no press: nothing came; also no timer before button 3, O1). After the press "
        "it leaves the hole +1.00 s, is on the floor +1.71 s and rolls +3.01 s at ≈ 300 pt/s (the old '2.97 s' was "
        "the roll). Ours copies it: hold on the button zone, +1.0 s / +1.7 s / +3.0 s (the first draft: 2.2 s, a "
        "0.3 s drop, roll at +2.5 s). Race kept: with the reference times our corridor left the saw ≈ 160 pt (0.5 s) "
        "behind Nib at the door (reference ≈ 29 pt, 0.1 s), so the door moves 48 pt right (1176 → 1224, against the "
        "right wall as 014·2) and button 4 8 pt left (still under the post): the saw is ≈ 0.1 s behind again "
        "(suite 19 'rest in corridor 3' and the solution check it)",
        "[since 2026-12-23 every switch has the look of the nub of 021·5: one narrower dark row, no mint cap (SunsetMint.draw_switch); size unchanged. Before that:] Button look (owner playtest 2026-12-17, 'the touch point looks ugly', then 'like the picture, no black "
        "lump'): the shared nub look (moving_block nub, SunsetMint.draw_nub: a rounded 32 × 12 piece of the terrain "
        "material, 3 pt mint top with pixel-cut corners, 3 pt dark-teal edge line, teal body) instead of the first "
        "draft's terrain-linked hump; a press sinks it 6 pt behind the floor (only its mint top and edge stay out: "
        "the pressed state); not solid; same rects, zones and steps",
        "Every life starts at the P-S2 walk: the base ControlRule (no change) resets the fired speeds",
    ],
}

# ================================================================================================
# 014·4 Shrinking Saw — R1 walk 594 pt/s, constant fall 54 pt/s (also down the walls); R2 open room, no floor,
# spawn block at the top centre, a pole at the bottom centre; R3 a saw on the pole grows to r 183 in 1.1 s at
# every life start; R4 one wall button shown at a time (right, left, right, left, each ≈ 95 pt lower): touching it
# removes it, shows the next and shrinks the saw a step (183 → 149 → 100 → 51); touching the wall elsewhere does
# nothing; R5 button 4 shows on the left wall and moves to the right wall 0.87 s later; R6 touching it there
# retracts the saw and puts the door on the pole; R7 the door is entered in the air (falling onto it).
# A1 teeth pop on the right wall just above button 3 when button 2 is touched: a Nib who crosses at once arrives
# too high and is cut; he must wait ≈ 0.2–0.6 s at button 2 and arrive under the teeth, still on the button.
# ================================================================================================
S4_PHYS = {"phys_run_speed": 594.0, "phys_max_fall": 54.0}
S4_CEIL = 72.0                     # D17: ceiling bottom 48 pt over the spawn block top (120), as the reference
S4_BTN = {"solid": False, "behind_terrain": False, "nub": True}   # nub: the shared terrain-nub look
# button zones: Nib's body against the wall at the button. Owner playtest 2026-12-17 ("too fast on floor 2"): a zone
# reaches 3 pt above and 9 pt below its 24 pt bump, as the reference's touch does (L13b_c04: touches counted with
# Nib's top 3 cap = 9 pt below the bump and his bottom 4–7 cap = 11–20 pt above it); the bumps are unchanged.
S4_ZUP, S4_ZDN = 3.0, 9.0


def s4_zone(x, bump_y):
    return r(x, bump_y - S4_ZUP, 24, 24 + S4_ZUP + S4_ZDN)


S4_Z1 = s4_zone(1224, 232)
S4_Z2 = s4_zone(48, 326)
S4_Z3 = s4_zone(1224, 423)
S4_Z4 = s4_zone(1224, 517)
SHOW = {"to": v(0, 0), "snap": True, "show": True}


def s4_btn(name, rect, after, zone, steps=None, **kw):
    """A wall button: hidden until the button `after` is touched, removed when its zone is touched."""
    out = steps or [dict(SHOW), {"hold": 0, "to": v(12 if rect[0] > 600 else -12, 0), "snap": True, "hide": True}]
    p = dict(S4_BTN, start_hidden=True, hold_triggers=[zone], fire_with=Path("../" + after),
             fire_signal=Sn("step_started"), fire_count=2, armed_by=Path("../" + after), chain_delay=0.02)
    p.update(kw)
    return block(name, rect, out, **p)


S4_SOLUTION = ["dir r", "to 1230", "wait 70", "to 70", "dir 0", "wait 15", "to 1230", "dir 0", "wait 100", "to 676", "dir 0",
               "clear 300"]
S4 = {
    "spawn": v(648, 120), "kill_y": KILL_Y, "props": props(main_floor_y=672.0),
    "solids": walls() + [r(48, 0, 1200, S4_CEIL), r(624, 120, 48, 48), r(624, 672, 48, 48)],
    "nodes": [
        rule("Phys", **S4_PHYS),
        saw("Saw", v(648, 648), 183.0, regrow_from=2.0, regrow_time=1.1, behind_terrain=True,
            steps=[{"radius": 149.0, "radius_time": 0.7}, {"hold": 0}, {"radius": 100.0, "radius_time": 0.7},
                   {"hold": 1}, {"radius": 51.0, "radius_time": 0.7}, {"hold": 2},
                   {"radius": 0.0, "radius_time": 0.15, "hide": True}],
            hold_triggers=[S4_Z2, S4_Z3, S4_Z4], fire_with=Path("../Btn1"), armed_by=Path("../Btn1"),
            chain_delay=0.02),
        block("Btn1", r(1236, 232, 12, 24), [{"to": v(12, 0), "snap": True, "hide": True}],
              trigger_rect=S4_Z1, **S4_BTN),
        s4_btn("Btn2", r(48, 326, 12, 24), "Btn1", S4_Z2, fire_signal=Sn("triggered"), fire_count=1),
        s4_btn("Btn3", r(1236, 423, 12, 24), "Btn2", S4_Z3),
        s4_btn("Btn4", r(48, 517, 12, 24), "Btn3", S4_Z4,
               steps=[dict(SHOW), {"wait": 0.87, "to": v(1188, 0), "snap": True, "show": True},
                      {"hold": 0, "to": v(1200, 0), "snap": True, "hide": True}]),
        ("trap", "WallTeeth", {"script": "hidden_spikes", "spikes_pos": v(1236, 375), "count": 2, "wall_dir": -1,
                               "up_time": -1.0, "reveal_on_fire": True, "pop_time": 0.07,
                               "fire_with": Path("../Btn2"), "fire_signal": Sn("step_started"), "fire_count": 2}),
        ("trap", "Door", {"script": "moving_exit", "anchors": [v(648, 800), v(648, 672)], "triggers": [],
                          "hop_times": [0.05], "hop_arcs": [0.0], "door_enter_airborne": True,
                          "fire_with": Path("../Btn4"), "fire_signal": Sn("step_started"), "fire_count": 3}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "You run fast and sink slowly: touch each wall button before you sink past it, and the saw shrinks to a door.",
        "mechanic": "saw_blade",
        "tags": ["controls", "saw", "size", "sequence", "relocate", "timing", "keep_moving"],
        "par": 12.0, "deaths": (1, 4), "naive_dies": True,
        "solution": S4_SOLUTION,
    },
    "name": "Shrinking Saw",
    "map": [
        ("R1", "Walk 594 pt/s, constant fall 54 pt/s (measured 594, 54)", ["Phys"], "RETAINED"),
        ("R2", "Open room, no floor; spawn block top centre, a pole bottom centre", ["@terrain", "@spawn"],
         "RETAINED"),
        ("R3", "A saw on the pole grows to r 183 in 1.1 s at every life start", ["Saw"], "RETAINED"),
        ("R4", "One wall button at a time (right, left, right, left, ≈ 95 pt apart): touching it removes it, shows "
               "the next and shrinks the saw 183 → 149 → 100 → 51; the wall elsewhere does nothing",
         ["Btn1", "Btn2", "Btn3", "Saw"], "RETAINED"),
        ("R5", "Button 4 shows on the left wall and moves to the right wall 0.87 s later", ["Btn4"], "RETAINED"),
        ("R6", "Touching button 4 retracts the saw and puts the door on the pole at once", ["Saw", "Door"],
         "RETAINED"),
        ("R7", "The door is entered in the air (Nib sinks onto it)", ["Door"], "RETAINED"),
        ("A1", "Teeth pop on the right wall just above button 3 when button 2 is touched: cross too early and "
               "they cut", ["WallTeeth"], "ADDED"),
    ],
    "wrong": [
        ("sink by the first button", ["dir r", "to 1230", "dir 0", "wait 600"], []),
        ("go to button 4's first place", S4_SOLUTION[:8] + ["wait 2", "to 70", "dir 0", "wait 400"], ["Btn4"]),
        ("cross to button 3 at once", ["dir r", "to 1230", "wait 70", "to 70", "to 1230", "dir 0", "wait 300"],
         ["WallTeeth"]),
    ],
    "why": "The same pulsing saw and wall-button run; the third button now has teeth above it, so the crossing is timed.",
    "decisions": [
        "L14-6 (phone check 2026-12-17, 8/8 presses on the spawn block): a jump exists but the ceiling stops it at "
        "once (feet ≈ 14 play above the block, head at the ceiling, standing again 2 frames later). D17 "
        "(owner-approved 2026-12-17): the ceiling over the room is lowered to 48 pt headroom over the spawn block "
        "(ceiling bottom 72, was 48 = 72 pt headroom): our P-S2 jump there is a ≈ 12 pt hop into the ceiling, no "
        "advantage. UNKNOWN (§E3): an auto-run (Nib ran on 0.26 s with no button); ours none (the 0.09 s P-S2 stop)",
        "[since 2026-12-23 every switch has the look of the nub of 021·5: one narrower dark row, no mint cap (SunsetMint.draw_switch); size unchanged. Before that:] Buttons: 12 × 24 non-solid wall bumps (gap 3) with the shared nub look (owner playtest 2026-12-17, "
        "'the touch point looks ugly', then 'like the picture, no black lump': moving_block nub, SunsetMint.draw_nub, "
        "a rounded little ledge of the wall's own material, mint top, dark-teal edge line and underside, teal body, "
        "pixel-cut outer corners; button 4 turns with it when it jumps walls; the first draft drew a terrain-linked "
        "bump); a touch = Nib's body against the wall at the button; each next button's zone only "
        "arms when its button shows (armed_by)",
        "Touch zones (owner playtest 2026-12-17, 'too fast on floor 2, no time to run'): the zones were the 24 pt "
        "bumps, tighter than the reference's touch (L13b_c04: button 2 counted with Nib's top 3 cap = 9 pt below "
        "the bump, life 1, 96.9 s; button 1 with his bottom 4–7 cap = 11–20 pt above it, lives 2 / 3). Window "
        "from touching button 1 to the latest take-off that still touches button 2 (60 fps): ours was 52 f "
        "(0.87 s), the reference ≈ 66 f (1.1 s: top 57 → 78 cap at 19 cap/s, ± 1 cap); ours now 68 f with zones 3 "
        "pt above and 9 pt below each bump (S4_ZUP / S4_ZDN; the bumps, speeds and heights are unchanged). A1 at "
        "button 2: take-off window 9–54 f after arriving (46 f, was 9–42 = 34 f), ≥ the D5 floor 6 f",
        "Constant fall: phys_max_fall 54 with the P-S2 gravity (54 is reached in 1 frame), also down the walls",
        "Saw radii as measured (183, 149, 100, 51 = 64, 52, 35, 18 cap); door on the pole top (feet 672, room "
        "bottom, main_floor_y 672 as 013·4)",
    ],
}

# ================================================================================================
# 014·5 Plate Conveyor — R1 heavy gravity 4 800 pt/s², fall cap 900, walk 234, jump rise ≈ 18 pt; R2 no floor,
# spawn on pillar A, the door on pillar B across a gap no jump clears, a ceiling opening top left; R3 five stair
# blocks go DOWN to the left, away from the door: a walk-off falls between two of them, every step needs a jump;
# R4 Nib crossing B3's right edge (in the air, hopping down from B4) sinks pillar A (131 pt/s) and starts a PURE
# TIMER chain (measured, docs/research/batch03_unknowns_l14_l15.md §1: every plate / lift crosses its reference
# point at the same time ± 0.05 s in 6/6 lives, whatever Nib does; no pause, no loop): R5 plate P1 (top 528, ref
# 531) comes out of pillar A and moves left at 132 pt/s into the left wall; R6 the stairs fall together at 5.1 s
# (129 pt/s); R7 lift E1 rises (89 pt/s) and stops in the ceiling opening (a rider stays alive; once P2 is out of
# reach it rises on through the opening and kills: softlock guard); R8 plate P2
# out of the right wall at 3.74 s, left at 132 pt/s through pillar B into the left wall; R9 lift E2 (86 pt/s) stops
# under the opening (top 96, ≈ 18.2 s) and stays; R10 plate P3 out of the left wall at 17.18 s, right at 132 pt/s,
# over the door into the right wall; R11 the door is entered falling.
# A1 teeth pop on pillar B's left half (left of the door) as Nib on P3 passes x 900: drop exactly onto the door.
# Route (as the reference win): step off B3's left end onto P1 BEFORE the stairs fall; P1 slides under B1, which
# pins Nib (B1's bottom = P1's top) until the stairs fall; P1 then carries him left and E1 rises under him with no
# input; walk off E1's right edge onto P2; P2 carries him left, walk off its right end over the lift column onto
# E2; at the top walk off E2's right edge onto P3; P3 carries him right, step off over the door.
# ================================================================================================
S5_PHYS = {"phys_run_speed": 234.0, "phys_gravity": 4800.0, "phys_max_fall": 900.0, "phys_jump_velocity": -420.0}
S5_SINK_LINE = r(552, 300, 60, 84)  # B3's column up to 84 pt above it: crossing its right edge in the air fires
S5_STAIRS = [("B1", 312.0, 480.0, 48.0), ("B2", 432.0, 456.0 - 24.0, 48.0), ("B3", 552.0, 384.0, 60.0),
             ("B4", 672.0, 336.0, 60.0), ("B5", 792.0, 288.0, 60.0)]   # jumped gaps 60 (pillar→B5→B4→B3)
S5_P_SPEED = 132.0                  # P1 / P2 / P3 (measured 132 / 133 / 131)
S5_P1_TOP = 528.0                   # = B1's bottom (ref P1 531, B1 529): B1 pins a rider until the stairs fall
S5_P1_AT = (478.0, 3.79)            # P1's left end at x 478 (the B2–B3 drop column) at 3.79 s (ref: at x 554)
S5_FALL = 5.1                       # the stairs fall (measured 5.07–5.10)
S5_E1_AT_P1 = 6.7                  # E1's top at P1's top (ref 6.9, see decisions)
S5_E2_AT = (429.0, 14.35)           # E2's top at y 429 at 14.35 s (measured 14.3–14.4)
S5_E2_TOP_T = S5_E2_AT[1] + (S5_E2_AT[0] - 96.0) / 86.0   # E2 reaches the top (96) at ≈ 18.22 s
S5_E2_ON = 23.0                     # softlock guard: E2 rises on through the opening once P3 is out of reach
S5_E1_STOP = 48.0                   # D11: E1 stops in the ceiling opening, its top on the ceiling line (ref ≈ 51)
S5_E1_TOP_T = S5_E1_AT_P1 + (S5_P1_TOP - S5_E1_STOP) / 89.0   # E1 reaches the opening at ≈ 12.1 s
S5_P2_GONE = 3.74 + (1392.0 - 340.0) / S5_P_SPEED            # P2's right end passes E1's right edge: ≈ 11.7 s
S5_E1_ON = 14.0                     # softlock guard: E1 rises on through the opening (≈ 2.3 s after P2 is gone)


def s5_timed(name, rect, steps, delay, **kw):
    """A block of the timer chain started by the pillar sink (R4)."""
    return block(name, rect, steps, fire_with=Path("../PillarA"), chain_delay=round(delay, 2), **kw)


S5_STEPS = ["grounded", "dir l", "to 904", "jump 6", "grounded", "to 784", "jump 6", "grounded", "to 664",
            "jump 6", "grounded", "dir 0"]
# on B3 (the chain started in the air): step off its left end onto P1 as it passes under the B2–B3 gap, before the
# stairs fall (window 62 f); B1 pins Nib on the sliding P1 until they fall, then E1 rises under him (no input)
S5_TO_E1 = ["wait 198", "dir l", "to 540", "dir 0", "grounded", "wait 150", "grounded"]
# E1 rises: walk off its right edge onto P2 passing under it (70 f); P2 carries Nib left, walk off its right end
# over the lift column onto the rising E2 (36 f)
S5_TO_E2 = ["wait 226", "dir r", "to 360", "dir 0", "grounded", "wait 64", "dir r", "wait 30", "dir 0", "grounded"]
# E2 at the top: walk off its right edge onto P3 passing under it (44 f), walk up to P3's front
S5_TO_P3 = ["wait 441", "dir r", "to 360", "dir 0", "grounded", "dir r", "wait 16", "dir 0"]
# P3 carries Nib right: step off its front over the door, past the teeth (14 f)
S5_SOLUTION = S5_STEPS + S5_TO_E1 + S5_TO_E2 + S5_TO_P3 + ["wait 268", "dir r", "wait 14", "dir 0", "clear 300"]
S5_ON_P2 = S5_STEPS + S5_TO_E1 + S5_TO_E2[:5]
S5 = {
    "spawn": v(960, 240), "kill_y": KILL_Y_OPEN, "props": props(kill_top_y=KILL_TOP),
    "solids": walls() + [r(48, 0, 96, 48), r(384, 0, 864, 48), r(1104, 240, 96, 480)],
    "nodes": [
        rule("Phys", **S5_PHYS),
        block("PillarA", r(912, 240, 96, 480), [{"to": v(0, 480), "speed": 131.0, "hide": True}],
              trigger_rect=S5_SINK_LINE),
    ] + [s5_timed(n, r(x, y, w, 48), [{"to": v(0, 480), "speed": 129.0, "hide": True}], S5_FALL)
         for n, x, y, w in S5_STAIRS] + [
        s5_timed("P1", r(912, S5_P1_TOP, 144, 48), [{"to": v(-1056, 0), "speed": S5_P_SPEED, "hide": True}],
                 S5_P1_AT[1] - (912 - S5_P1_AT[0]) / S5_P_SPEED, start_hidden=True, behind_terrain=True),
        s5_timed("E1", r(192, 720, 144, 48), [{"to": v(0, S5_E1_STOP - 720), "speed": 89.0},
                                              {"to": v(0, -816), "speed": 89.0, "hide": True,
                                               "wait": round(S5_E1_ON - S5_E1_TOP_T, 2)}],
                 S5_E1_AT_P1 - (720 - S5_P1_TOP) / 89.0, start_hidden=True),
        s5_timed("P2", r(1248, 336, 144, 48), [{"to": v(-1392, 0), "speed": S5_P_SPEED, "hide": True}], 3.74,
                 behind_terrain=True),
        s5_timed("E2", r(192, 720, 144, 48), [{"to": v(0, 96 - 720), "speed": 86.0},
                                              {"to": v(0, -816), "speed": 86.0, "hide": True,
                                               "wait": round(S5_E2_ON - S5_E2_TOP_T, 2)}],
                 S5_E2_AT[1] - (720 - S5_E2_AT[0]) / 86.0, start_hidden=True),
        s5_timed("P3", r(-96, 144, 144, 48), [{"to": v(1392, 0), "speed": S5_P_SPEED, "hide": True}], 17.18,
                 behind_terrain=True),
        pop_spikes("DoorTeeth", 1104, 240, 2, trigger_rect=r(900, 96, 24, 48)),
        ("exit", "Exit", {"position": v(1176, 240), "enter_airborne": True}),
    ],
    "def": {
        "difficulty": 5,
        "goal": "Heavy as stone: hop down the stairs away from the door, then ride the plates and lifts round the room to it.",
        "mechanic": "moving_block",
        "tags": ["controls", "precision_jump", "relocate", "timing", "chain", "patience", "finale"],
        "par": 30.0, "deaths": (8, 19), "naive_dies": True,
        "solution": S5_SOLUTION,
    },
    "name": "Plate Conveyor",
    "map": [
        ("R1", "Heavy gravity 4 800 pt/s², fall cap 900, walk 234, jump rise ≈ 18 pt (measured)", ["Phys"],
         "RETAINED"),
        ("R2", "No floor; spawn on pillar A, door on pillar B across a 96 pt gap no jump clears; ceiling opening "
               "top left", ["@terrain", "@exit", "@spawn"], "RETAINED"),
        ("R3", "Five stair blocks go down to the left, away from the door; a walk-off falls between them",
         ["B1", "B2", "B3", "B4", "B5"], "RETAINED"),
        ("R4", "Crossing B3's right edge (in the air, hopping down from B4) sinks pillar A at 131 pt/s (the way "
               "back is gone) and starts a pure timer chain (measured, no waiting for Nib)", ["PillarA"], "RETAINED"),
        ("R5", "Plate P1 (top 528) comes out of pillar A and moves left at 132 pt/s into the left wall; its left "
               "end is under the B2–B3 gap at 3.79 s; B1 pins a rider until the stairs fall", ["P1"], "RETAINED"),
        ("R6", "The five stairs fall together at 5.1 s (129 pt/s)", ["B1", "B2", "B3", "B4", "B5"], "RETAINED"),
        ("R7", "Lift E1 rises at 89 pt/s under the opening, lifts the rider off P1 at 6.7 s and stops in the "
               "opening (top 48, ≈ 12.1 s): a rider stays alive there. Once P2 is out of reach (14 s) it rises on "
               "through the opening and out (ours, softlock guard)", ["E1", "@stage.kill_top_y"], "RETAINED"),
        ("R8", "Plate P2 comes out of the right wall at 3.74 s (top 336), left at 132 pt/s through pillar B into "
               "the left wall", ["P2"], "RETAINED"),
        ("R9", "Lift E2 rises at 86 pt/s (top 429 at 14.35 s), stops under the opening (top 96) at ≈ 18.2 s; "
               "once P3 is out of reach (23 s) it rises on through the opening (ours, softlock guard, as E1's)",
         ["E2", "@stage.kill_top_y"], "RETAINED"),
        ("R10", "Plate P3 comes out of the left wall at 17.18 s (top 144) and moves right at 132 pt/s over the "
                "door into the right wall", ["P3"], "RETAINED"),
        ("R11", "The door is entered falling (from P3)", ["@exit"], "RETAINED"),
        ("A1", "Teeth pop on pillar B's left half as Nib on P3 passes x 900: drop onto the door, not before it",
         ["DoorTeeth"], "ADDED"),
    ],
    "wrong": [
        ("walk off pillar A", ["dir l", "to 700"], []),
        ("jump the pillar gap", ["dir r", "to 1000", "jump 6", "wait 60"], []),
        ("walk down the stairs", ["grounded", "dir l", "to 904", "jump 6", "grounded", "to 700", "wait 60"], []),
        ("drop off B3 before P1 comes", S5_STEPS + ["wait 20", "dir l", "to 540", "dir 0", "wait 120"], ["PillarA"]),
        ("step off B3 after P1 has passed", S5_STEPS + ["wait 280", "dir l", "to 540", "dir 0", "wait 120"], ["P1"]),
        ("wait on B3", S5_STEPS + ["wait 600"], ["PillarA", "B3"]),
        ("stay on E1 at the opening after P2 has gone (softlock guard)", S5_STEPS + S5_TO_E1 + ["wait 640"], ["E1"]),
        ("ride P2 into the left wall", S5_ON_P2 + ["wait 240"], ["P2"]),
        ("let P3 pass and stay on E2", S5_STEPS + S5_TO_E1 + S5_TO_E2 + ["wait 1000"], ["E2", "P3"]),
        ("drop off P3 onto the pillar's front", S5_SOLUTION[:-5] + ["wait 240", "dir r", "wait 14", "dir 0", "wait 70"],
         ["DoorTeeth"]),
        ("drop off P3 too early", S5_SOLUTION[:-5] + ["wait 200", "dir r", "wait 14", "dir 0", "wait 70"], []),
    ],
    "why": "The same heavy stairs and timed plate conveyor; the door pillar grows teeth, so the last drop is aimed.",
    "decisions": [
        "Jump v0 420 (rise 18.4 pt, the measured 17–20) instead of the fitted v0 ≈ 300 (rise 9 at 4 800): the rise "
        "is what the stairs are built on",
        "The jumped stair gaps (pillar → B5 → B4 → B3) are 60 (ref gap 49): a walk-off "
        "falls between steps, a jump down one step lands with a take-off window of ≥ 6 f (the first draft's 72 pt gaps left a 1 f window: "
        "unfair, below the D5 floor); the pillar gap 96 (ref 49, our Nib is wider) is never crossed by a jump",
        "Pure timer from the pillar sink, no waiting for Nib (video evidence, docs/research/batch03_unknowns_l14_l15.md "
        "§1, L14-8): in 6/6 lives every plate and lift crossed its reference point at the same time ± 0.05 s whatever "
        "Nib did (dead or alive, boarding 0.2–1.2 s apart). Ours, measured: P1 / P2 / P3 132 pt/s (ref 132 / 133 / "
        "131), E1 89, E2 86; P2 out of the right wall 3.74 s (ref 3.72–3.77), the stairs fall 5.1 s (ref 5.07–5.10), "
        "E2 top 429 at 14.35 s (ref 14.3–14.4), stops at top 96 at ≈ 18.2 s (ref 18.3–18.5), P3 out of the left "
        "wall 17.18 s (ref 17.17–17.19), left end at x 551 at 22.08 s (ref 554 at 22.06–22.11); no pause, no loop; "
        "P1 / P2 into the left wall, E1 stops in the opening and E2 stays at the top (each until its softlock "
        "guard), P3 over the door into the right wall (L14-10)",
        "Our layout back to the reference (L14-11): P1 runs at top 528 = B1's bottom (ref 531 / 529), so Nib boards "
        "it from B3 BEFORE the stairs fall and B1 pins him on the sliding P1 until they fall; P1's left end is under "
        "the B2–B3 drop column at 3.79 s (ref: 63 pt left of B3 at 3.79 s; our stair pitch is 120, ref 95). The "
        "sink fires on crossing B3's right edge, in the air (TriggerZone ANY over B3's column, ref 6/6 lives)",
        "E1 reaches P1's top at 6.7 s (ref ≈ 6.9; its top at 429 at 7.81 s, ref 8.04–8.07): our B1 stands 24 pt "
        "from the lift column (ref 194), so a rider released when the stairs fall (B1's top passes his feet 0.37 s "
        "later) reaches the column sooner; at the measured 6.95 s the pinned rider is already past E1's left edge "
        "and is scraped into the wall. 0.25 s earlier, never slower",
        "Windows (bot, 60 fps, each wait of the route moved frame by frame, the next one kept on the clock): "
        "B3 → P1 62 f = 1.03 s (ref ≈ 0.95 s), P1 → E1 no input (ref the same), E1 → P2 70 f = 1.17 s (ref ≈ 1.0 s), "
        "P2 → E2 36 f = 0.6 s for the bot's fixed 0.5 s walk-off (ref ≈ 2 s; a free walk-off has ≈ 1 s), E2 → P3 "
        "44 f = 0.73 s (ref ≈ 0.9 s), P3 → door 14 f = 0.23 s (A1 teeth left, the pillar's end right; ref ≈ 1 s "
        "with no teeth); the stair jumps keep ≥ 6 f (suite 19)",
        "L14-9 / D11 (owner statement 2026-12-17, owner-approved 2026-12-17): in the reference E1 STOPS at the "
        "ceiling opening; a Nib who stays on it is alive and the stage can no longer be cleared (the old capture's "
        "'E1 top at y 51 at 12.25 s' fits a stop on the ceiling line). Ours: E1 stops with its top on the ceiling "
        "line (48) at ≈ 12.1 s. Softlock guard (the owner's softlock rule, as E2): P2's right end passes E1's right "
        "edge at ≈ 11.7 s, after which E1 no longer leads to the door the reference way; at 14 s (≈ 2.3 s later) E1 "
        "rises on at its own 89 pt/s through the opening and out (kill_top_y). In our layout a rider could otherwise "
        "wait there and drop onto P3 (≈ 19.5 s), skipping P2 and E2: the guard closes that too. Exact stop height "
        "and time in the reference: UNKNOWN (no frames). Wrong route 'stay on E1 at the opening after P2 has gone' "
        "must die",
        "Softlock guard E2 (owner-approved 2026-12-16; UNKNOWN (deferred, owner-approved 2026-12-17) L14-15: in the "
        "reference nothing came again up to 26 s and the stuck Nib restarted by hand): E2 waits at the top, then at "
        "23 s rises on at its own 86 pt/s through the opening and out (kill_top_y), the same guard as E1's. 23 s is "
        "≈ 2 s after the last possible boarding of P3 from E2 (P3's left end passes E2's edge + a jump's reach, "
        "x ≈ 415, at ≈ 21.05 s); no plate time or speed changes, nothing comes back to save him. Wrong route 'let "
        "P3 pass and stay on E2' must die",
        "UNKNOWN (phone check §E6): the two restarts without a death screen (HUD restart?) — no design effect",
        "Open bottom (owner playtest 2026-12-17, the 014·2 pit bug): E1 / E2 wait under the bottom edge hidden and not "
        "solid until they start to rise (start_hidden), and the bottom kills at feet 756 (the whole body below the "
        "edge): a Nib who drops back into the lift column cannot stand on a lift that has not come up yet",
    ],
}

STAGES = [S1, S2, S3, S4, S5]
