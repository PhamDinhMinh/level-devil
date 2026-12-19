# Level 020 · Upside Down (D5, World 01 finale). Phase 4.4 Batch 04 — DRAFT (pre Design Gate): not approved, not in
# production. Research: docs/research/batch04_l20_measured.md (authoritative; corrected by batch04_unknown_triage.md),
# design input: docs/BATCH_04_RESEARCH_REPORT.md §7. World x = reference play px + 8, y 1:1. Helpers injected by
# build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Upside Down",
    "reference": "reference L20",
    "goal": "Walls that fall over, floors that turn, a bar that carries you round the room: nothing stays level.",
    "tags": ["timing", "carry", "crush", "finale"],
}

KILL_Y = 780.0


def right_at(x, y, h, w=8):
    """A line that a Nib walking right reaches when his centre is at x (his front edge is 12 pt ahead)."""
    return r(x + 12, y, w, h)


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


def block(name, rect, **kw):
    """A terrain-look MovingBlock that comes out of / goes into the terrain behind it."""
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


def turn(name, rect, steps, pivot=None, **kw):
    """A terrain piece that turns about `pivot` (default its centre)."""
    c = pivot or v(rect[0] + rect[2] / 2.0, rect[1] + rect[3] / 2.0)
    return trap(name, "rotating_body", dict({"rect": rect, "pivot": c, "steps": steps}, **kw))


def d(**kw):
    return dict({"difficulty": 5, "naive_dies": True}, **kw)


# ---- 020·1 The Lid: the left wall falls over the whole room; the door is under its foot -----------------------------
S1_F = 480.0
S1_SOLUTION = ["dir r", "to 400", "dir l", "to 160", "dir 0", "wait 105", "dir l", "clear 120"]

# ---- 020·2 Three Planks --------------------------------------------------------------------------------------------
S2_F, S2_H = 480.0, 46.0
S2_SOLUTION = ["dir r", "to 440", "jump 30", "to 746", "jump 30", "grounded", "to 1105", "jump 30", "clear 120"]

# ---- 020·3 The Square ----------------------------------------------------------------------------------------------
S3_T = 385.0
S3_ON = ["dir r", "to 420", "jump 30", "grounded"]
S3_SOLUTION = S3_ON + ["stay 648 1040", "dir r", "to 780", "jump 30", "grounded", "to 1002", "jump 30", "clear 120"]

# ---- 020·4 The Plug ------------------------------------------------------------------------------------------------
S4_U, S4_L = 240.0, 528.0
S4_RUN = ["dir l", "wait 130", "dir l", "to 100", "grounded", "dir r", "to 232", "dir 0", "wait 5", "dir l", "to 90", "dir r", "to 600", "dir 0"]
S4_SOLUTION = S4_RUN + ["wait 40", "dir r", "clear 300"]

# ---- 020·5 The Bar: one bar carries Nib round a room with no floor --------------------------------------------------
S5_L, S5_H = 334.0, 23.0
S5_SLIDE = {"fire_with": Path("../Bar"), "fire_signal": Sn("step_started"), "fire_count": 4}


def peg(name, x, y, **kw):
    return saw(name, v(x, y), 24, cog=True, **kw)


S5_HOP = ["dir r", "to 160", "dir 0", "wait 252", "jump 30", "grounded"]
S5_TOP = S5_HOP + ["wait 250", "dir l", "jump 30", "grounded"]
S5_STAY = S5_TOP + ["dir r", "to 900", "dir 0", "wait 80", "dir r", "to 890", "dir 0", "wait 50"]
S5_SOLUTION = S5_STAY + ["dir l", "to 800", "jump 30", "grounded", "dir 0", "wait 60", "dir l", "to 585", "dir 0", "wait 300",
                         "dir l", "to 190", "jump 30", "clear 90"]

STAGES = [
    {
        "spawn": v(264, S1_F), "kill_y": KILL_Y, "props": ref_props(S1_F),
        "solids": [r(0, 0, 8, 720), r(1105, 0, 191, 720), ground(8, 64, S1_F), ground(120, 985, S1_F)],
        "nodes": [
            ("exit", "Exit", {"position": v(48, S1_F)}),
            turn("Lid", r(8, -830, 183, 1550), [{"omega": 24.5}], pivot=v(26, 266), trigger_rect=right_at(376, 0, S1_F)),
            block("Step", r(72, S1_F, 48, 240), behind_terrain=False, trigger_rect=r(80, S1_F - 20, 32, 20), zone_require="grounded",
                  trigger_delay=0.4, crush=False,
                  steps=[{"to": v(0, 48), "time": 0.15, "transient": True}, {"to": v(0, 0), "wait": 2.6, "time": 0.3}]),
            trap("FakeDoor", "fake_exit", {"door_pos": v(1032, S1_F), "trigger_rect": r(1017, S1_F - 48, 30, 48)}),
        ],
        "def": d(mechanic="rotating_body", solution=S1_SOLUTION, par=12.0, deaths=(4, 10), naive_dies=False,   # a held run left stops at the wall
                
                 goal="The wall comes down over the whole room. The only way out is where it stood.",
                 tags=["crush", "timing", "fake_exit", "backtrack", "hidden", "patience"]),
        "name": "The Lid",
        "views": {"frames": [150, 231]},
        "map": [
            ("R1", "R20-1-1: the whole left wall falls over the room at 24.5 °/s once Nib is 388 pt across", ["Lid"], "RETAINED"),
            ("R2", "R20-1-2: the door on the right is fake", ["FakeDoor"], "RETAINED"),
            ("R3", "R20-1-3: the real door stands inside the wall's foot, free from 2.6 s after the start until the lid closes",
             ["@exit", "Lid"], "RETAINED"),
            ("R4", "R20-1-4: the closing wall crushes Nib, at the right side first, at the door last", ["Lid"], "RETAINED"),
            ("A1", "A20-1-1: the floor in front of the real door sinks 48 pt 0.4 s after Nib steps on it: only a straight walk "
                   "gets across", ["Step"], "ADDED"),
        ],
        "wrong": [
            ("go for the door on the right", ["dir r", "wait 300"], ["Lid"]),
            ("stay in the middle", ["dir r", "to 400", "dir 0", "wait 260"], ["Lid"]),
            ("walk after the wall's foot", ["dir r", "to 400", "dir l", "wait 300"], ["Lid", "Step"]),
            ("wait right in front of the door", ["dir r", "to 400", "dir l", "to 130", "wait 2", "to 104", "dir 0", "wait 300"],
             ["Lid", "Step"]),
        ],
        "why": "In the reference any place near the left side is safe to wait; ours punishes the obvious one.",
        "decisions": ["The fake door crumbles when Nib walks into it, as every fake door of this game (reference: nothing happens)",
                      "UNKNOWN: a half uncovered door → it can be used as soon as Nib fits under the wall's foot",
                      "UNKNOWN: the end of the turn → the wall keeps turning"],
    },
    {
        "spawn": v(70, S2_F), "kill_y": KILL_Y, "props": dict(ref_props(S2_F), open_sides=True),
        "solids": [r(0, S2_F, 149, S2_H), r(1187, S2_F, 109, S2_H), r(1272, 0, 24, S2_F)],
        "nodes": [
            turn("Plank1", r(149, S2_F, 335, S2_H), [{"omega": -10.4}], trigger_rect=right_at(148, 0, S2_F)),
            turn("Plank2", r(484, S2_F, 336, S2_H), [{"omega": 11.9}], trigger_rect=right_at(503, 0, S2_F)),
            turn("Plank3", r(820, S2_F, 335, S2_H), [{"omega": -20.0, "until": 0}, {"omega": 49.0}], trigger_rect=right_at(824, 0, S2_F),
                 hold_triggers=[right_at(976, 0, S2_F)]),
            block("Lip", r(1155, S2_F, 32, S2_H), armed_by=Path("../Plank3"), trigger_rect=r(1010, 200, 140, 280),
                  zone_require="airborne", steps=[{"to": v(32, 0), "time": 0.25, "transient": True}, {"to": v(0, 0), "wait": 1.0, "time": 0.25}]),
            ("exit", "Exit", {"position": v(1229, S2_F)}),
        ],
        "def": d(mechanic="rotating_body", solution=S2_SOLUTION, par=8.0, deaths=(5, 12),
                 goal="The floor is three planks. Keep running, and jump while there is still something to jump from.",
                 tags=["keep_moving", "precision_jump", "timing", "drop", "hidden"]),
        "name": "Three Planks",
        "map": [
            ("R1", "R20-2-1: no wall on the left: walking out of the room kills", ["@stage.open_sides"], "RETAINED"),
            ("R2", "R20-2-2: plank 1 turns left at 10.4 °/s and never stops", ["Plank1"], "RETAINED"),
            ("R3", "R20-2-3: plank 2 turns right at 11.9 °/s and never stops", ["Plank2"], "RETAINED"),
            ("R4", "R20-2-4: plank 3 lifts first, then flips the other way as soon as Nib is past its middle", ["Plank3"],
             "RETAINED"),
            ("R5", "R20-2-5: the gaps that open between the planks lead out of the room", ["@terrain"], "RETAINED"),
            ("A1", "A20-2-1: as Nib jumps off plank 3 the first 32 pt of the ledge slide away", ["Lip"], "ADDED"),
        ],
        "wrong": [
            ("walk out on the left", ["dir l", "wait 60"], []),
            ("rest on the first plank", ["dir r", "to 250", "dir 0", "wait 500"], ["Plank1"]),
            ("never jump", ["dir r", "wait 400"], ["Plank1"]),
            ("jump off the last plank too late", S2_SOLUTION[:6] + ["to 1000", "dir 0", "wait 20", "dir r", "to 1130", "jump 30", "wait 100"], ["Plank3"]),
        ],
        "why": "The reference ledge can just be reached from plank 3; ours pulls its edge back, so only a high, early jump lands.",
        "decisions": ["Plank 3 turns back by position, not by a timer (video re-check, batch04_unknown_triage.md row 53)",
                      "UNKNOWN: whether the planks ever stop → they do not"],
    },
    {
        "spawn": v(120, S3_T), "kill_y": 640.0, "props": dict(ref_props(S3_T), open_sides=True, air_keeps_platform_speed=False),
        "solids": [r(0, S3_T, 142, 335), r(1153, S3_T, 143, 335)],
        "nodes": [
            turn("Plank", r(142, S3_T, 337, 20), [{"angle": -33.0, "time": 1.5}, {"to": v(-700, 0), "speed": 148.0, "wait": 1.5, "hide": True}],
                 pivot=v(142, S3_T), trigger_rect=right_at(144, 200, 185)),
            turn("Square", r(479, 240, 337, 331), [{"omega": -20.7, "time": 2.95}, {"omega": 24.5, "time": 1.5}, {"omega": -29.9, "time": 1.5},
                 {"omega": 35.1, "time": 1.5}, {"omega": -40.2, "time": 1.5}, {"omega": 44.0, "time": 2.0}, {"omega": -54.5}],
                 trigger_rect=right_at(636, 60, 180)),
            trap("StubSpikes", "hidden_spikes", {"spikes_pos": v(1030, S3_T - 15), "count": 2, "tall": True, "up_time": -1.0,
                 "reveal_on_fire": True, "trigger_rect": r(880, S3_T - 24, 120, 24), "zone_require": "floor"}),
            block("Stub", r(1153, S3_T, 240, 20), start_hidden=True, fire_with=Path("../Square"), fire_signal=Sn("step_started"),
                  fire_count=2, steps=[{"to": v(-240, 0), "speed": 16.0}]),
            ("exit", "Exit", {"position": v(1176, S3_T)}),
        ],
        "def": d(mechanic="rotating_body", solution=S3_SOLUTION, par=30.0, deaths=(7, 16),
                 goal="Stay on top of a square that will not stay still until there is somewhere to jump to.",
                 tags=["carry", "timing", "patience", "precision_jump", "spikes", "hidden"]),
        "name": "The Square",
        "views": {"frames": [420, 1342]},
        "map": [
            ("R1", "R20-3-1: the plank tilts up to 33° once Nib steps on it", ["Plank"], "RETAINED"),
            ("R2", "R20-3-2: 1.5 s later it slides out of the room: no way back", ["Plank"], "RETAINED"),
            ("R3", "R20-3-3: the square starts to turn when Nib crosses its middle", ["Square"], "RETAINED"),
            ("R4", "R20-3-4: it rocks, every swing faster and wider", ["Square"], "RETAINED"),
            ("R5", "R20-3-5: after 11 s it spins for good at 54.5 °/s", ["Square"], "RETAINED"),
            ("R6", "R20-3-6: a stub grows out of the right ledge at 16 pt/s from the first swing back", ["Stub"], "RETAINED"),
            ("R7", "R20-3-7: no wall on the left", ["@stage.open_sides"], "RETAINED"),
            ("R8", "R20-3-8: nothing below", ["@terrain"], "RETAINED"),
            ("A1", "A20-3-1: two spikes pop out of the stub as Nib lands on it", ["StubSpikes"], "ADDED"),
        ],
        "wrong": [
            ("walk out on the left", ["dir l", "wait 60"], []),
            ("run on over the square", S3_ON + ["dir r", "wait 200"], ["Plank", "Square"]),
            ("stand still on the square", S3_ON + ["to 660", "dir 0", "wait 900"], ["Plank", "Square"]),
            ("jump before the stub is long enough", S3_ON + ["stay 648 500"] + ["dir r", "to 780", "jump 30", "wait 150"],
             ["Plank", "Square"]),
            ("walk along the stub", S3_SOLUTION[:-3] + ["wait 120"], ["Plank", "Square", "StubSpikes"]),
        ],
        "why": "After the long ride the reference lets Nib walk home; ours puts one more jump on the stub.",
        "decisions": ["The spikes stand at a fixed place (x 1030–1078), 40 pt or more past the farthest landing: never under Nib",
                      "UNKNOWN: a Nib who never crosses the middle → the square waits for him",
                      "UNKNOWN: the stub's end → it stops after 240 pt"],
    },
    {
        "spawn": v(1078, S4_U), "kill_y": KILL_Y, "props": ref_props(S4_U),
        "solids": walls() + [r(382, S4_U, 243, 45), r(673, S4_U, 235, 242), r(761, 482, 147, 46), r(673, S4_L, 235, 43), r(48, S4_L, 240, 43)],
        "nodes": [
            ("exit", "Exit", {"position": v(740, S4_L)}),
            turn("PanelR", r(908, S4_U, 340, 45), [{"angle": 180.0, "time": 0.45, "solid": False, "snap": True}], trigger_rect=right_at(1191, 0, S4_U)),
            turn("PanelL", r(48, S4_U, 334, 45), [{"angle": 180.0, "time": 0.5, "solid": False, "snap": True}], trigger_rect=r(92, 0, 8, S4_U)),
            trap("Pillar", "push_block", {"block_rect": r(768, -47, 48, 287), "push_dir": -1, "floats": True, "slot_x": 625.0, "slot_wait": 0.3,
                 "slot_offset": v(0, 287), "slot_time": 0.33, "size_with": Path("../Hatch"), "size_delay": 0.5, "sink_speed": 576.0, "sink_depth": 288.0}),
            block("Hatch", r(625, S4_L, 48, 43), behind_terrain=True, trigger_rect=r(240, 300, 8, 228), steps=[{"to": v(48, 0), "speed": 105.0, "hide": True}]),
            turn("PanelB", r(288, S4_L, 337, 43), [{"angle": -180.0, "time": 0.47, "solid": False, "snap": True}],
                 fire_with=Path("../Hatch"), chain_delay=0.5),
            block("Niche", r(673, 436, 88, 46), crush=True, loop=True, fire_with=Path("../Hatch"), chain_delay=1.05,
                  steps=[{"to": v(0, 46), "time": 0.1, "transient": True}, {"to": v(0, 0), "wait": 1.0, "time": 0.3}, {"to": v(0, 0), "time": 0.8}]),
        ],
        "def": d(mechanic="rotating_body", solution=S4_SOLUTION, par=20.0, deaths=(5, 12), naive_dies=False,   # a held run left ends in the lower corridor
                
                 goal="Close one hole to reach the next. The floor decides which way is down.",
                 tags=["push", "drop", "timing", "backtrack", "exit", "patience"]),
        "name": "The Plug",
        "views": {"frames": [290, 441]},
        "map": [
            ("R1", "R20-4-1: the right floor flips when Nib reaches its far end", ["PanelR"], "RETAINED"),
            ("R2", "R20-4-2: the pillar can only be pushed left; over the gap it stops, then drops and plugs it", ["Pillar"],
             "RETAINED"),
            ("R3", "R20-4-3: the left floor flips at its far end: the way down", ["PanelL"], "RETAINED"),
            ("R4", "R20-4-4: in the lower corridor the floor under the plug slides away and the plug falls into the hole",
             ["Hatch", "Pillar"], "RETAINED"),
            ("R5", "R20-4-5: the lower floor flips too as the plug falls", ["PanelB"], "RETAINED"),
            ("A1", "A20-4-1: once the plug sits, the door's niche slams shut in 0.1 s on a 2.2 s cycle (open 0.8 s) and crushes a Nib under it", ["Niche"], "ADDED"),
        ],
        "wrong": [
            ("go to the right end", ["dir r", "wait 120"], ["PanelR"]),
            ("run on in the lower corridor", S4_SOLUTION[:6] + ["wait 240"], ["PanelL", "Hatch", "PanelB"]),
            ("run straight into the door", S4_RUN + ["dir r", "clear 200"], ["Niche"]),
        ],
        "why": "The reference ends with a free walk; ours ends at a door whose niche slams shut on a Nib who walks in late.",
        "decisions": ["The reference nubs at the flip places are left out: they would show the trigger points of three traps",
                      "Owner P3 (2026-12-19): D5 kept, the niche closes faster instead. Was: closes in 0.3 s on a 3.2 s cycle, 40 pt deep, only pushes (no stop or arrival ever died). Now: 88 pt deep with the door at its far end, closes in 0.1 s, open 0.8 s of 2.2 s, crushes. Walking in during the last ≈ 20 f of the open phase dies; a Nib who reaches a closed niche is stopped and walks in when it opens. Safe entry ≈ 33 f per cycle. It is seen cycling from the whole lower corridor: a wait, not a guess",
                      "UNKNOWN: the lower flip → it always flips 0.5 s after the hatch opens; a Nib on it falls. Was: only "
                      "under a Nib on it in those 0.5 s, so a player who stopped in time never saw it turn (owner's Manual QA "
                      "2026-12-19: \"no rotation down there\")",
                      "Owner's Manual QA (2026-12-19): Nib seemed to walk through the pillar once it had dropped into its slot. "
                      "Collision was right; the drawn tail of the pillar (it hangs from above the room) stayed up as a false "
                      "column. Fixed in BlockVisual for every moved terrain piece (bleed from where it is now)"],
    },
    {
        "spawn": v(121, 540), "kill_y": KILL_Y, "props": dict(ref_props(540.0), open_sides=True, air_keeps_platform_speed=False),
        "solids": [r(0, 240, 96, 24)],
        "nodes": [
            turn("Bar", r(-46, 540, S5_L, S5_H), [
                {"angle": 29.0, "time": 0.5}, {"to": v(1015, 0), "speed": 237.0}, {"angle": -29.0, "to": v(1059, -281), "time": 1.5, "wait": 0.4},
                {"angle": 0.0, "to": v(978, -288), "time": 0.8, "wait": 1.4}, {"to": v(191, -288), "speed": 80.0}],
                trigger_rect=right_at(138, 400, 140)),
            peg("PegTR", 983, 264), peg("PegMid", 648, 455), peg("PegBL", 360, 598), peg("PegBR", 936, 598),
            peg("PegTop", 648, 264, fire_with=Path("../Bar"), fire_signal=Sn("step_started"), fire_count=5, chain_delay=2.29,
                steps=[{"to": v(744, 264), "speed": 80.0}, {"to": v(363, 264), "wait": 2.5, "speed": 127.0}]),
            peg("PegTL", 312, 264, fire_with=Path("../Bar"), fire_signal=Sn("step_started"), fire_count=5, chain_delay=4.27,
                steps=[{"radius": 98, "time": 1.6}, {"radius": 0.0, "time": 0.05}]),
            saw("Rider", v(-20, 540), 2, cog=True, start_hidden=True, ride=Path("../Bar"), fire_with=Path("../Bar"), fire_signal=Sn("step_started"), fire_count=2,
                chain_delay=2.0, steps=[{"radius": 24, "time": 0.15}, {"to": v(224, 540), "speed": 80.0}]),
            ("exit", "Exit", {"position": v(72, 240)}),
        ],
        "def": d(mechanic="rotating_body", solution=S5_SOLUTION, par=32.0, deaths=(8, 18),
                 goal="One bar, no floor. It takes you all the way round the room, past everything that can kill you.",
                 tags=["carry", "keep_moving", "precision_jump", "timing", "saw", "finale"]),
        "name": "The Bar",
        "map": [
            ("R1", "R20-5-1: the bar tips 29° and slides right at 237 pt/s with Nib on it", ["Bar"], "RETAINED"),
            ("R2", "R20-5-2: a jump keeps none of the bar's speed", ["@stage.air_keeps_platform_speed"], "RETAINED"),
            ("R3", "R20-5-3: cog pegs kill", ["PegTR", "PegMid", "PegBL", "PegBR", "PegTop", "PegTL"], "RETAINED"),
            ("R4", "R20-5-4: at the right the bar stops, swings up, holds 1.4 s", ["Bar"], "RETAINED"),
            ("R5", "R20-5-5: below there is nothing", ["@stage.open_sides"], "RETAINED"),
            ("R6", "R20-5-6: it lowers to the top row and slides left at 80 pt/s", ["Bar"], "RETAINED"),
            ("R7", "R20-5-7: the bar carries Nib into the top right peg", ["PegTR"], "RETAINED"),
            ("R8", "R20-5-8: the top middle peg comes along the bar towards Nib, waits, then runs on to the left", ["PegTop"],
             "RETAINED"),
            ("R9", "R20-5-9: the top left peg grows to a big saw and is gone", ["PegTL"], "RETAINED"),
            ("R10", "R20-5-10: the door is reached only from the end of the bar's way", ["@exit"], "RETAINED"),
            ("A1", "A20-5-1: 2 s into the slide a peg comes up at the bar's left end and runs along it at Nib", ["Rider"], "ADDED"),
        ],
        "wrong": [
            ("stand still on the bar", ["dir r", "to 160", "dir 0", "wait 330"], ["Bar", "Rider"]),
            ("jump in place early", ["dir r", "to 160", "dir 0", "wait 90", "jump 30", "wait 10", "jump 30", "dir l", "wait 120"], ["Bar"]),
            ("run off the right end", ["dir r", "wait 200"], ["Bar"]),
            ("do not jump the top right peg", S5_HOP + ["wait 330"], ["Bar", "Rider"]),
            ("walk into the top middle peg", S5_STAY + ["dir l", "wait 60"], ["Bar", "PegTop"]),
        ],
        "why": "The reference's first ride is a rest; ours sends its last trick along the bar at once.",
        "decisions": ["The door stands on a small ledge at the left edge (reference: it floats), so a jump that is a little long "
                      "still lands",
                      "The saw and the middle peg follow the bar's way, not Nib (video re-check, batch04_unknown_triage.md rows 66, 67)",
                      "UNKNOWN: the hold of the steep bar → always 1.4 s"],
    },
]
