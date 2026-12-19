# Level 018 · Push Back (D5). Phase 4.4 Batch 04 — DRAFT (pre Design Gate): not approved, not in production.
# Research: docs/research/batch04_l18_measured.md (authoritative), design input: docs/BATCH_04_RESEARCH_REPORT.md §7.
# Reference-room world coords (room 1296 × 720, view x 8–1288), P-S2, Sunset Mint; world x = reference play px + 8,
# y 1:1. Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Push Back",
    "reference": "reference L18",
    "goal": "Everything here can be pushed, and most of it pushes back: move the terrain before it moves you.",
    "tags": ["push", "carry", "drop", "chase"],
}

KILL_Y = 780.0
RUN = 244.0


def right_at(x, y, h, w=8):
    """A line that a Nib walking right reaches when his centre is at x (his front edge is 12 pt ahead)."""
    return r(x + 12, y, w, h)


def left_at(x, y, h, w=8):
    """The same for a Nib walking left."""
    return r(x - 12 - w, y, w, h)


def trap(name, script, props):
    return ("trap", name, dict(props, script=script))


def push(name, rect, **kw):
    """A terrain piece Nib pushes."""
    return trap(name, "push_block", dict({"block_rect": rect}, **kw))


def block(name, rect, **kw):
    """A terrain-look MovingBlock that comes out of / goes into the terrain behind it."""
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True}
    p.update(kw)
    return ("trap", name, p)


# ---- 018·1 Two Plugs: floor y 336; the feet of two pillars plug two pits; the floor before each pit sinks under a
# Nib who stops ---------------------------------------------------------------------------------------------------
S1_F = 336.0


def sink(name, x, w, foot, delay, zone):
    """A floor tile that sinks 40 pt at 43 pt/s once Nib stands still on it (after his push), with teeth under it."""
    return [
        block(name, r(x, S1_F, w, 48), armed_by=Path("../" + foot), trigger_rect=zone, zone_require="grounded",
              zone_max_speed=20.0, trigger_delay=delay, steps=[{"to": v(0, 40), "time": 40 / 43.0}]),
        trap(name + "Teeth", "hidden_spikes", {"spikes_pos": v(x, S1_F + 33), "count": int(w // 24), "tall": True,
                                               "up_time": -1.0, "fire_with": Path("../" + name), "chain_delay": delay + 0.2}),
    ]


S1_TWO = ["dir r", "to 412", "dir 0", "wait 24", "dir r", "jump 30", "grounded", "to 843", "dir 0", "wait 18", "dir r",
          "jump 30", "grounded"]
S1_SOLUTION = S1_TWO + ["to 1010", "jump 30", "clear 120"]

# ---- 018·2 Push Back: slab y 336, a bump, a chasm 960–1104, a pillar y 288 ----------------------------------------
S2_F, S2_H, S2_LOW = 336.0, 240.0, 36.0
S2_BACK = 43.0                     # how far the stopper shoves the bump back
S2_GONE = 600.0

# ---- 018·3 Loose Stairs: pieces over a void ------------------------------------------------------------------------
S3_SHRINK = {"size_with": Path("../Top"), "size_signal": Sn("triggered"), "size_delay": 0.15, "size_rate": -15.0}


def loose(name, rect, **kw):
    return push(name, rect, **dict(dict(floats=True, slide_decel=420.0, jump_kick=90.0, **S3_SHRINK), **kw))


# ---- 018·4 Islands: platforms y 240 over a floor y 576 --------------------------------------------------------------
S4_T, S4_F = 240.0, 576.0


def nub(i, x):
    return push("Nub%d" % i, r(x, S4_T - 48, 40, 48), slide_decel=1400.0, size_with=Path("../Drop"), size_rate=217.0, size_to=192.0,
                sink_delay=4.0, sink_speed=13.0, sink_depth=48.0, despawn_y=2000.0)


# ---- 018·5 Zig-zag --------------------------------------------------------------------------------------------------
S5_TOPS = (96.0, 192.0, 288.0, 384.0, 480.0)
S5_WALL_X, S5_SLOW, S5_FAST = -110.0, 28.0, 83.0


def wall_saw(i):
    return saw("Wall%d" % (i + 1), v(S5_WALL_X, 72.0 + 144.0 * i), 75, start_hidden=True, fire_with=Path("../FirstInput"),
               steps=[{"wait": 2.0, "to": v(1400, 72.0 + 144.0 * i), "speed": S5_SLOW}], boost_with=Path("../Again"),
               boost_speed=S5_FAST, boost_radius=100.0, boost_time=0.6)


S2_PUSH = ["dir r", "to 424", "jump 30", "grounded", "dir 0", "wait 50", "dir l", "to 390", "dir 0", "wait 60", "dir r"]
S3_TOP = ["dir l", "to 1125", "dir 0", "wait 30", "dir l", "jump 20", "grounded", "to 896", "dir 0", "wait 12", "dir l",
          "jump 30", "grounded", "dir 0", "wait 10", "dir r", "to 852", "jump 30", "grounded", "to 985", "dir 0", "wait 40",
          "dir r", "jump 30", "grounded", "to 1180", "jump 30", "grounded", "dir 0", "wait 10", "dir l", "jump 30", "grounded",
          "to 1040", "dir 0", "wait 30", "dir l", "jump 30", "grounded", "wait 14", "jump 30", "grounded", "jump 30", "grounded"]
S3_STUB = S3_TOP + ["to 660", "jump 30", "to 430", "dir 0", "grounded"]
S4_PUSH = ["dir r", "to 414", "dir 0", "wait 40", "dir r", "jump 30", "grounded", "to 654", "dir 0", "wait 40", "dir r",
           "jump 30", "grounded", "to 894", "dir 0", "wait 40", "dir l", "to 702", "dir 0", "grounded", "dir l"]
S4_BACK = ["to 620", "jump 30", "grounded", "to 432", "dir r", "wait 1", "to 535", "jump 30", "grounded", "to 775", "jump 30",
           "grounded"]
S5_DOWN = ["dir l", "to 930", "dir r", "to 1170", "dir l", "to 930", "dir r"]
S5_BLOCK = S5_DOWN + ["to 1230", "dir l", "to 790", "dir r"]


def d(**kw):
    out = {"difficulty": 5, "goal": "x", "tags": ["push"], "par": 20.0, "deaths": (4, 12), "naive_dies": True}
    out.update(kw)
    return out


STAGES = [
    {
        "spawn": v(96, S1_F), "kill_y": KILL_Y, "props": ref_props(S1_F),
        "solids": walls() + [r(192, 240, 96, 48), ground(48, 288, S1_F), r(336, 384, 96, 336),
                             r(432, 384, 144, 336), ground(576, 192, S1_F), r(768, 384, 96, 336), r(864, 384, 144, 336),
                             ground(1008, 72, S1_F), ground(1128, 120, S1_F)],
        "nodes": [
            push("Foot1", r(192, 288, 96, 48), push_dir=1, fall_slide=RUN, slide_decel=2700.0),
            push("Foot2", r(720, 288, 96, 48), push_dir=1, fall_slide=RUN, slide_decel=2700.0),
            spikes_up("Pit1", 432, 384, 6), spikes_up("Pit2", 864, 384, 6),
            *sink("Sink1", 336, 96, "Foot1", 0.35, r(336, 280, 96, 56)),
            *sink("Sink2", 768, 96, "Foot2", 0.1, r(768, 280, 96, 56)),
            # A18-1-2: the top of pillar 2 looks like the top of pillar 1, but it comes down 0.55 s after the first push
            block("Top2", r(720, 240, 96, 48), behind_terrain=False, fire_with=Path("../Foot2"), chain_delay=0.55,
                  steps=[{"to": v(0, 48), "time": 0.12}]),
            # A18-1-3: the last floor tile before the door slides open when Nib's right edge is 40 pt before it
            block("DoorPit", r(1080, S1_F, 48, 384), trigger_rect=r(1040, 48, 8, 288),
                  steps=[{"to": v(0, 0), "size": v(4, 384), "time": 0.13, "hide": True}]),
            ("exit", "Exit", {"position": v(1176, S1_F)}),
        ],
        "def": d(difficulty=5, mechanic="push_block", solution=S1_SOLUTION, par=10.0, deaths=(3, 8),
                 goal="Push the foot of each pillar into its pit, let go in time, and never rest before the hop.",
                 tags=["push", "spikes", "drop", "timing"]),
        "name": "Two Plugs",
        "map": [
            ("R1", "R18-1-1: the foot of pillar 1 slides with Nib, falls into the first pit and settles against its far side: "
                   "48 pt stay open", ["Foot1", "Pit1"], "RETAINED"),
            ("R2", "R18-1-2: pillar 2 and the second pit do the same", ["Foot2", "Pit2"], "RETAINED"),
            ("R3", "R18-1-3: the floor before pit 2 sinks onto teeth 0.1 s after Nib stops on it", ["Sink2", "Sink2Teeth"],
             "RETAINED"),
            ("A1", "A18-1-1: the floor before pit 1 sinks too, a little later", ["Sink1", "Sink1Teeth"], "ADDED"),
            ("A2", "A18-1-2: the top of pillar 2 comes down 0.55 s after its foot is first pushed; a Nib who lets go under it "
                   "is crushed", ["Top2"], "ADDED"),
            ("A3", "A18-1-3: the last floor tile before the door slides open when Nib's right edge is 40 pt before it",
             ["DoorPit"], "ADDED"),
        ],
        "wrong": [
            ("keep pushing", ["dir r", "wait 120"], ["Foot1"]),
            ("rest before the first hop", ["dir r", "to 424", "dir 0", "wait 160"], ["Foot1", "Sink1"]),
            ("rest before the second hop", S1_SOLUTION[:7] + ["to 850", "dir 0", "wait 120"], ["Foot2", "Sink2"]),
            ("let go of the second foot early", S1_SOLUTION[:7] + ["to 760", "dir 0", "wait 60"], ["Foot2", "Top2"]),
            ("walk to the door", S1_TWO + ["dir r", "wait 120"], ["DoorPit"]),
        ],
        "why": "The reference lets Nib wait before the first pit and walk to the door; ours makes both stops short ones, "
               "crushes a half push under pillar 2 and opens the floor before the door.",
        "decisions": ["The sinking floor goes down at 43 pt/s onto teeth (video re-check, batch04_unknown_triage.md row 26)",
                      "UNKNOWN: pushing a foot to the left → not possible here (push_dir 1)",
                      "Owner's Manual QA (2026-12-19): too easy, no trap felt. Two added beats: the top of pillar 2 (looks like "
                      "pillar 1's fixed top) falls on a Nib who lets go under it, and the door's floor opens, so the last "
                      "lesson is a jump, not a stop. Tier D4 → D5"],
    },
    {
        "spawn": v(96, S2_F), "kill_y": KILL_Y, "props": ref_props(S2_F),
        "solids": walls() + [r(48, S2_F, 336, S2_H), r(432, S2_F, 528, S2_H), r(1104, 288, 144, 288)],
        "nodes": [
            push("Bump", r(360, S2_F - 48, 144, 48), push_dir=1, slide_decel=900.0, slot_x=470.0, slot_wait=0.45,
                 slot_offset=v(-S2_BACK, 0), slot_time=0.16, slot_release=True),
            block("Stopper", r(720, S2_F, 48, 48), start_hidden=True, trigger_rect=right_at(458, 240, 96),
                  steps=[{"to": v(0, -48), "time": 0.1}, {"to": v(-106 - S2_BACK, -48), "speed": 300.0},
                         {"to": v(-106 - S2_BACK, 0), "wait": 0.3, "time": 0.15, "hide": True}]),
            block("Slot", r(384, S2_F, 48, S2_H), behind_terrain=False, fire_with=Path("../Stopper"), chain_delay=0.45, steps=[
                {"to": v(0, S2_GONE), "time": 0.15, "transient": True}, {"to": v(0, 0), "wait": 0.85, "time": 0.2}]),
            block("Chaser", r(720, S2_F, 48, 48), start_hidden=True, armed_by=Path("../Slot"),
                  trigger_rect=right_at(800, 200, 136), zone_dir=1,
                  steps=[{"to": v(0, -48), "time": 0.13}, {"to": v(240, -48), "speed": 300.0},
                         {"to": v(300, S2_GONE), "time": 0.6, "hide": True, "transient": True}]),
            block("PillarStop", r(1104, 288, 48, S2_LOW), start_hidden=True, armed_by=Path("../Slot"),
                  trigger_rect=r(890, 200, 200, 90), zone_require="landed",
                  steps=[{"to": v(0, -S2_LOW), "time": 0.13}]),
            ("exit", "Exit", {"position": v(1200, 288)}),
        ],
        "def": d(mechanic="push_block", solution=S2_PUSH + ["to 875", "jump 30", "grounded", "to 1022", "jump 30", "clear 120"],
                 par=16.0, deaths=(4, 10), goal="Ride out the block that shoves back, then turn the bump into a bridge.",
                 tags=["push", "carry", "drop", "chase", "precision_jump", "backtrack"]),
        "name": "Push Back",
        "map": [
            ("R1", "R18-2-1: pushed the first time, the bump meets a stopper that shoves it and Nib back, while a slot opens "
                   "behind him for about a second", ["Bump", "Stopper", "Slot"], "RETAINED"),
            ("R2", "R18-2-2: on top of the bump Nib rides the shove safely", ["Bump"], "RETAINED"),
            ("R3", "R18-2-3: on the second push a block rises behind Nib and runs right at 300 pt/s", ["Chaser"], "RETAINED"),
            ("A1", "A18-2-1: as Nib lands on the overhanging bump, a 36 pt stopper rises on the edge of the door pillar",
             ["PillarStop"], "ADDED"),
        ],
        "wrong": [
            ("keep pushing", ["dir r", "wait 200"], ["Stopper", "Slot"]),
            ("push the bump over the edge", S2_PUSH + ["wait 260"], ["Chaser"]),
            ("jump from the bump too early", S2_PUSH + ["to 875", "jump 30", "grounded", "jump 30", "wait 90"],
             ["PillarStop"]),
            ("leave the bump where it is", ["dir r", "to 330", "jump 30", "grounded", "to 930", "jump 30", "wait 100"], []),
        ],
        "why": "The reference ends with a plain hop onto the pillar; ours must clear a stopper from a sliding bump.",
        "decisions": ["The pillar's stopper is 36 pt high, as the pushers of 016·2: 48 pt would leave a 2 frame window",
                      "UNKNOWN: the chaser at the chasm → it falls in"],
    },
    {
        "spawn": v(1216, 576), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [ground(1008, 240, 576.0), r(768, 480, 96, 96), r(912, 432, 144, 48), r(1200, 336, 48, 96),
                             r(1008, 288, 144, 48), r(624, 192, 240, 48), r(48, 528, 144, 192)],
        "nodes": [
            loose("Step", r(984, 528, 192, 48), push_dir=-1),
            loose("Tier", r(936, 384, 192, 48)),
            loose("Slab", r(936, 240, 192, 48)),
            loose("Crown", r(648, 144, 192, 48)),
            loose("Bar", r(232, 384, 182, 48), floats=False),
            block("Stub", r(372, 432, 60, 48), behind_terrain=False, trigger_rect=r(372, 400, 72, 32), zone_require="landed",
                  trigger_delay=0.5, steps=[{"to": v(0, 400), "time": 0.5, "hide": True, "transient": True}]),
            trap("Top", "moving_block", {"block_rect": r(-200, 0, 24, 24), "solid": False, "stone": False,
                 "trigger_rect": r(624, 60, 240, 132), "zone_require": "grounded", "steps": [{"to": v(0, 0), "time": 0.1}]}),
            ("exit", "Exit", {"position": v(120, 528)}),
        ],
        "def": d(mechanic="push_block", par=24.0, deaths=(6, 14), naive_dies=False,   # a held run left stops at the block
                 solution=S3_STUB + ["wait 8", "jump 7", "dir l", "grounded", "jump 30", "clear 160"],
                 goal="Push the loose pieces into a staircase, then hurry: reaching the top makes them all shrink away.",
                 tags=["push", "precision_jump", "drop", "timing", "backtrack", "size"]),
        "name": "Loose Stairs",
        "map": [
            ("R1", "R18-3-1: loose pieces slide on when pushed and stop against the next piece", ["Step", "Tier", "Slab", "Crown"],
             "RETAINED"),
            ("R2", "R18-3-2: 0.15 s after Nib reaches the top platform every loose piece shrinks from both ends, 15 pt/s each",
             ["Top", "Step", "Tier", "Slab", "Crown", "Bar"], "RETAINED"),
            ("R3", "R18-3-3: so does the bar over the last gap; it rests on a stub and falls once it no longer reaches it",
             ["Bar"], "RETAINED"),
            ("A1", "A18-3-1 (changed): the stub gives way 0.5 s after Nib lands on it, and the bar that rests on it falls with it", ["Stub"], "ADDED"),
        ],
        "wrong": [
            ("fall from the top straight at the door", S3_TOP + ["to 660", "jump 30", "wait 120"], ["Top"]),
            ("rest on the stub", S3_STUB + ["wait 160"], ["Stub"]),
            ("run off the stub", S3_STUB + ["wait 2", "dir l", "wait 90"], ["Top"]),
        ],
        "why": "The reference gives time on the stub; ours lets it fall after 0.5 s and takes the bar with it, so the last two hops are one move.",
        "decisions": ["A18-3-1 was one more loose piece between the step and the block. It left no room to jump there (the tier "
                      "hangs 48 pt over the step), so the added trap moved to the stub",
                      "The pieces shrink, they do not creep back (video re-check, batch04_unknown_triage.md row 30)",
                      "The bar is 182 pt long and the stub 60 pt (reference 192 and 48): with our 24 pt Nib a fall from the top "
                      "could land on the bar and walk to the door without the stub",
                      "A Nib who stays at the top until all is gone can drop into the void at once: a dead end, not a softlock",
                      "Owner P2 (2026-12-19): the stub gives way after 0.5 s, was 0.9 s. At 0.9 s the bar had shrunk off the stub "
                      "first (≈ 40 f), so the added trap was hardly met. Now the stub goes at 30 f and the bar falls with it: a "
                      "hop onto the bar and straight on clears after a rest of 0-13 f on the stub; walking along the bar first "
                      "leaves 0-7 f. 0.45 s was tried and left 0-11 f"],
    },
    {
        "spawn": v(276, S4_T), "kill_y": KILL_Y, "props": ref_props(S4_T),
        "solids": [r(0, 0, 192, 720), r(1200, 0, 96, 720), r(240, S4_T, 192, 48), r(480, S4_T, 192, 48), r(720, S4_T, 192, 48),
                   r(960, S4_T, 240, 48), ground(192, 1008, S4_F), r(1104, 528, 96, 48)],
        "nodes": [
            nub(1, 340), nub(2, 580), nub(3, 820),
            trap("Drop", "hidden_spikes", {"spikes_pos": v(192, S4_F - 15), "count": 38, "tall": True, "up_time": -1.0,
                                           "trigger_rect": r(192, 330, 1008, 10)}),
            trap("Exit", "moving_exit", {"anchors": [v(265, 528), v(1152, 528)], "triggers": [r(192, 330, 234, 246)],
                                         "hop_times": [0.4], "hop_wrap": [True], "hop_linear": True}),
            block("LedgeL", r(192, 528, 144, 48), fire_with=Path("../Exit"), chain_delay=1.5,
                  steps=[{"to": v(-144, 0), "time": 0.4, "hide": True}]),
            block("LedgeR", r(1056, 528, 48, 48), armed_by=Path("../Exit"), trigger_rect=r(850, 440, 200, 110),
                  zone_require="landed", steps=[{"to": v(48, 0), "time": 0.15, "hide": True}]),
        ],
        "def": d(mechanic="push_block", solution=S4_PUSH + S4_BACK + ["to 1020", "jump 30", "clear 120"], par=20.0,
                 deaths=(6, 14), goal="Drop three stubs where you will need islands, then chase the door both ways over spikes.",
                 tags=["push", "spikes", "exit", "relocate", "backtrack", "timing", "precision_jump"]),
        "name": "Islands",
        "map": [
            ("R1", "R18-4-1: the nubs slide with Nib and fall through the gaps to the floor", ["Nub1", "Nub2", "Nub3"],
             "RETAINED"),
            ("R2", "R18-4-2: when Nib drops below the platforms the whole floor turns to spikes and each stub widens into an "
                   "island", ["Drop", "Nub1", "Nub2", "Nub3"], "RETAINED"),
            ("R3", "R18-4-3: the door runs off to the right ledge when Nib comes near the left one", ["Exit"], "RETAINED"),
            ("R4", "R18-4-4: 1.5 s later the left ledge slides into its wall", ["LedgeL"], "RETAINED"),
            ("R5", "R18-4-5: the islands sink at 13 pt/s from 4 s after the drop", ["Nub1", "Nub2", "Nub3"], "RETAINED"),
            ("A1", "A18-4-1: as Nib lands on island 3 the front of the right ledge slides away: the last step is a jump",
             ["LedgeR"], "ADDED"),
        ],
        "wrong": [
            ("drop without stubs", ["dir l", "wait 220"], ["Drop", "Exit", "LedgeL"]),
            ("wait on an island", S4_PUSH + ["dir 0", "wait 420"], ["Drop"]),
            ("walk the last step", S4_PUSH + S4_BACK + ["wait 120"], ["Drop", "LedgeR"]),
        ],
        "why": "In the reference the last island nearly touches the ledge; ours pulls that edge back under a sinking island.",
        "decisions": ["The spikes also cover the floor under the left ledge: without them a Nib on it survived its retreat",
                      "The nubs slide on 21 pt after Nib lets go (reference about 11 px): without it a release 2 frames late was a "
                      "fall",
                      "The door does not run back (video re-check, batch04_unknown_triage.md row 32)"],
    },
    {
        "spawn": v(1165, 96), "kill_y": KILL_Y, "props": ref_props(576.0),
        "solids": walls() + [r(1008, 0, 240, 48), r(1008, 96, 240, 48), r(768, 0, 48, 432), r(816, 192, 288, 48), r(1008, 288, 240, 48),
                             r(816, 384, 288, 48), r(864, 480, 384, 48), ground(48, 856, 576.0), r(904, 624, 64, 96),
                             ground(968, 280, 576.0)],
        "nodes": [
            trap("FirstInput", "first_input", {}),
            *[wall_saw(i) for i in range(5)],
            push("Runner", r(1008, 48, 48, 48), flee=True, flee_gap=40.0),
            spikes_up("Pit", 912, 624, 2),
            trap("Stamp", "teleporter", {
                "tile_rect": r(1108, 576, 40, 48), "exit_feet": v(1165, 96), "travel_time": 0.55, "uses_to_fire": 0,
                "one_shot": True, "start_hidden": True, "block_look": True, "approach_rect": r(998, 528, 8, 48),
                "steps": [{"on": "approach", "wait": 0.35, "show": True}, {"to": v(0, -48), "time": 0.17}]}),
            trap("Again", "first_input", {"armed_by": Path("../ShelfSaw")}),
            saw("ShelfSaw", v(834, 384), 18, start_hidden=True, regrow_from=2.0, regrow_time=0.15, behind_terrain=True, patrol_on_fire=True, patrol_a=v(834, 384),
                patrol_b=v(886, 384), patrol_dir=1, patrol_speed=90.0, fire_with=Path("../Stamp"), fire_signal=Sn("used"), chain_delay=0.55),
            ("exit", "Exit", {"position": v(1176, 576)}),
        ],
        "def": d(mechanic="push_block", solution=S5_BLOCK + ["to 1090", "wait 60"] + S5_DOWN[:-1] + ["dir r", "to 1170",
                 "dir l", "to 790", "dir r", "clear 260"], par=30.0, deaths=(6, 14), naive_dies=False,   # a held run right stops at the wall
                 goal="Drive the runaway block down the zigzag into the pit, take the stamp, and do it again ahead of the saws.",
                 tags=["push", "chase", "saw", "teleport", "low_ceiling", "backtrack", "keep_moving", "finale"]),
        "name": "Zigzag",
        "map": [
            ("R1", "R18-5-1: a block runs ahead of Nib and drops from shelf to shelf", ["Runner"], "RETAINED"),
            ("R2", "R18-5-2: a wall of saws comes from the left through everything at 28 pt/s; at Nib's first move after the "
                   "stamp it grows and speeds up to 83 pt/s", ["FirstInput", "Again"] + ["Wall%d" % i for i in range(1, 6)],
             "RETAINED"),
            ("R3", "R18-5-3: no room to jump in the corridor: the pit can only be crossed on the block", ["Pit", "Runner"],
             "RETAINED"),
            ("R4", "R18-5-4: a stamp rises in front of the door and puts Nib back at the start, once", ["Stamp"], "RETAINED"),
            ("A1", "A18-5-1 (changed): after the stamp a small saw patrols the dead end of shelf 3: a late turn there kills",
             ["ShelfSaw"], "ADDED"),
        ],
        "wrong": [
            ("stand still after the first step", ["dir l", "wait 2", "dir 0", "wait 2600"], ["FirstInput"]),
            ("turn late on shelf 3 the second time", S5_BLOCK + ["to 1090", "wait 60", "dir l", "to 930", "dir r", "to 1170",
                                                             "dir l", "to 890", "dir r", "wait 100"], ["Stamp", "ShelfSaw"]),
        ],
        "why": "The second descent of the reference is a race down a known path; ours puts a saw where a late turn ends.",
        "decisions": ["A18-5-1 was a saw across shelf 3. The reference leaves 6 px in front of the saw wall, so a wait there "
                      "would be unfair; at the dead end it costs no time to a Nib who turns in time",
                      "A wall closes the left ends of shelves 1 to 3 (x 768–816): without it the second descent could jump off "
                      "shelf 1 to the floor and skip the zigzag (found by a probe)",
                      "The saw wall's clock starts with the first input and it speeds up at Nib's first move after the "
                      "teleport (video re-check, batch04_unknown_triage.md rows 35, 36)"],
    },
]
