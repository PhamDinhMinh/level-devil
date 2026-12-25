# Level 049 · Déjà Vu (D7). Batch 20 — our own design, no reference (the reference game ends at its Level 46); approved by the owner on
# 2026-12-25 from the proposal docs/research/batch17_l049_design.md (authoritative: rules R49-n-k), built the same day without a stop at the
# design gate. The level's idea: the room remembers his last life. After his first death a transparent Nib replays it, and each stage decides
# what that ghost is: it kills on touch, it comes back the wrong way, it presses what he pressed, it draws the hunters, it holds the door shut.
# Helpers injected by build_batch01.py: ground, walls, ref_props, spikes_up, spikes_down, v, r, Path, Sn, saw.

LEVEL = {
    "name": "Déjà Vu",
    "reference": "own design (Batch 17–20, no reference)",
    "goal": "The room forgets nothing. Least of all him.",
    "tags": ["memory", "timing", "reading"],
    "world": 3,
    "own_design": True,
}

KILL_Y = 760.0
FLOOR = 576.0


def props(floor, **kw):
    return dict(ref_props(floor), **kw)


def trap(name, script, p):
    return ("trap", name, dict(p, script=script))


def block(name, rect, **kw):
    p = {"script": "moving_block", "block_rect": rect, "stone": False, "behind_terrain": True, "crush": False}
    p.update(kw)
    return ("trap", name, p)


def follow(src, delay=0.0, signal=None, count=1):
    p = {"fire_with": Path("../" + src), "chain_delay": float(delay)}
    if signal:
        p["fire_signal"] = Sn(signal)
        p["fire_count"] = count
    return p


def d(**kw):
    return dict({"difficulty": 7, "naive_dies": True, "mechanic": "ghost"}, **kw)


def f(*lines):
    """Bot lines written in one string, | between them."""
    return [x for s in lines for x in s.split("|") if x]


def on_floor(name, x, y, zone, **kw):
    """The switch of the game on a floor y, its middle at x; whoever comes into `zone` presses it (a pressing ghost too)."""
    return block(name, r(x - 12, y - 12, 24, 12), solid=False, nub=True, nub_base=v(0, 1), trigger_rect=zone, steps=[{"to": v(0, 6), "time": 0.03}], **kw)


def switch(name, x, y, **kw):
    return on_floor(name, x, y, r(x - 12, y - 36, 24, 36), **kw)


def teeth(name, x, floor, n, **kw):
    """A row of teeth that is out from the start (12 pt, the look of every row of this world)."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, floor - 12), "count": n, "up_time": -1.0, "visual_hazard": True}, **kw))


def landing_teeth(name, x, floor, n, top, **kw):
    """R49-2-4: teeth that are up the instant he LANDS on them (pop 0.02 s; the proposal's 0.1 s let a runner's landing slide off their end), stay up
    0.6 s, go down and are armed again. A runner along the floor never lands there and is safe. The row bites 24 pt past both ends (overhang,
    picture unchanged), and its zone reaches as far."""
    return trap(name, "hidden_spikes", dict({"spikes_pos": v(x, floor - 12), "count": n, "trigger_rect": r(x - 24, top, n * 24 + 48, floor - top), "zone_require": "landed",
                                             "pop_time": 0.02, "up_time": 0.6, "overhang": 24.0}, **kw))


def beat(name="Beat", first=1.28, period=0.6):
    """The level's clock: the first tick 1.28 s after control, then one every 0.6 s; the rows of beat teeth are up 0.6 s, down 0.6 s."""
    return trap(name, "beat", {"first": first, "period": period})


def beat_teeth(name, x, floor, n, phase=1):
    return trap(name, "beat_spikes", {"spikes_pos": v(x, floor - 12), "count": n, "beat": Path("../Beat"), "phase": phase, "visual_hazard": True})


def vanish(name, rect, delay=0.3, zone=None, one_way=False, require="grounded"):
    """R49-1-4: a piece of a ledge that is there, and goes `delay` s after his feet have touched it (no blink, no wobble: VTC). With `zone`
    a look-ahead zone fires it instead (R49-1-3, a strip that is gone before the runner is there)."""
    x, y, w, h = rect
    p = {"platform_rect": rect, "reveal": 2, "action": 1, "blink_count": 0, "wobble_time": 0.0, "trigger_delay": delay,
         "trigger_rect": zone if zone else r(x, y - 2, w, 14), "zone_require": require}
    if one_way:
        p["one_way"] = True
        p["line_look"] = True
    return trap(name, "hidden_platform", p)


def ghost(name="Ghost", **kw):
    """R49-0: the ghost of his last life. touch 0 = passes through him, 1 = kills on touch, 2 = solid."""
    return trap(name, "ghost", dict({"lag": 0.5}, **kw))


SPAWN = v(380, FLOOR)
CORNER = [r(240, 528, 96, 48), r(144, 480, 96, 96), r(48, 432, 96, 144)]      # the stairs in the left corner, climbed leftwards; the lane stays open
BRIDGE = ("oneway", "Bridge", {"rect": r(96, 384, 240, 12)})                    # from the top step onto the ledge (one-way: the stairs under it keep their head room)
CLIMB = "dir l|to 350|jump 4|grounded|wait 3|jump 4|grounded|wait 3|jump 4|grounded|wait 3|dir r|jump 4|grounded"      # up them and onto the bridge at y 384


def stairs(x, floor, tops):
    """48-steps up from x, rising to the right, the i-th one `tops[i]` above the floor (solid: an overshoot stops at the next face)."""
    return [r(x + 48 * i, floor - t, 48, t) for i, t in enumerate(tops)]


def room(ceiling_h=96):
    return [r(0, 0, 1296, ceiling_h), r(0, ceiling_h, 48, 720 - ceiling_h), r(1248, ceiling_h, 48, 720 - ceiling_h)]


def floor_with_pit(a, b):
    """The main floor from x 48 to 1248 with one pit a–b open to the bottom."""
    return [r(48, FLOOR, a - 48, 144), r(b, FLOOR, 1248 - b, 144)]


F = 528.0
SHELL = [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672)]


def held(name, rect, plate_x, floor, away, **kw):
    """A bridge or a gate that depends on who stands on its switch (middle plate_x on `floor`)."""
    return trap(name, "held_piece", dict({"rect": rect, "plate": r(plate_x - 20, floor - 48, 40, 48), "nub": r(plate_x - 12, floor - 12, 24, 12), "away": away}, **kw))


# ---- 049·1 Right Behind You ----------------------------------------------------------------------------------------------------------------
# The ghost of his last life runs ahead and sets off what killed him. Where he died it turns round and comes for him; from the spawn on it comes
# along his own steps. The gate before the door is open only while somebody stands on the switch before it: the thing behind him has to do that.
S1_LIVES = [f("dir r|to 2000"),
            f("dir r|to 244|jump 8|grounded|dir 0|wait 150|dir r|to 348|jump 22|grounded|to 648|jump 22|grounded|to 1190|clear 600")]

STAGE1 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(F),
    "solids": [r(0, 0, 1296, 48), r(0, 48, 48, 672), r(1248, 48, 48, 672), r(960, 48, 288, 312), r(48, F, 336, 192), r(480, F, 768, 192)],
    "nodes": [
        ("oneway", "Line", {"rect": r(252, 480, 108, 12)}),
        trap("Tile", "collapsing_floor", {"segment_rect": r(384, F, 96, 192), "trigger_rect": r(392, 432, 24, 96), "shake_time": 0.0}),
        trap("Teeth", "hidden_spikes", {"spikes_pos": v(672, F - 12), "count": 2, "trigger_rect": r(640, 432, 32, 96), "trigger_delay": 0.08, "up_time": -1.0, "visual_hazard": True}),
        held("Gate", r(1056, 360, 48, 168), 880, F, v(0, 168), held_away=True, go_time=0.12, linger=0.35),
        ghost(after=1, presses=True, lag=0.4, skip_rest=0.6),
        ("exit", "Exit", {"position": v(1190, F)}),
    ],
    "def": d(difficulty=6, lives=S1_LIVES, par=16.0, deaths=(6, 12), goal="He knows the way. He also knows where you are.",
             tags=["memory", "timing", "keep_moving", "switch", "first_contact"]),
    "name": "Right Behind You",
    "map": [
        ("O1", "his last life runs ahead of him and sets off what killed him; where he died it turns round and comes back at him, deadly; from the spawn it follows his own steps and gets nearer whenever he stops", ["Ghost"], "OWN"),
        ("O2", "a tile of the floor goes under his feet, teeth come up in front of him: what the ghost has set off is over when he comes", ["Tile", "Teeth"], "OWN"),
        ("O3", "the gate before the door is open only while somebody stands on the switch before it: it shuts in front of whoever runs on from the switch; the one behind him opens it", ["Gate"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|clear 300"), ["Tile"]),
        ("the teeth behind the gap", f("dir r|to 372|jump 22|grounded|clear 200"), ["Teeth"]),
        ("follow the ghost", f("wait 40|dir r|to 330|dir 0|clear 300"), [], "after"),
    ],
    "why": "A ghost that goes ahead and springs the traps is a gift, until it turns round. Then the thing he runs from is the only one who can open the gate.",
    "decisions": ["Owner's word of 2026-12-25 after the first version: no surprise, too easy. New design, approved as an idea with the proposal; the stage itself has not been played by hand yet",
                  "In life 1 there is no ghost and the gate stays shut: the stage needs a death (spec key `lives`)"],
}


# ---- 049·2 Stepping Stones (approved trial stage) ------------------------------------------------------------------------------------------
# Every death leaves a stone Nib, solid, 48 high: a step up the wall, a stone in the pit. Past the pit they wake.
def stones_room(dx=0.0):
    """The ground of the stage; 048·1 shows the same room shape as a stage that is not there."""
    return [r(dx, 0, 1296, 48), r(dx, 48, 48, 672), r(dx + 1248, 48, 48, 672), r(dx + 48, F, 552, 192), r(dx + 432, 432, 48, 96),
            r(dx + 600, F + 48, 192, 144), r(dx + 792, F, 456, 192), r(dx + 1056, 432, 192, 96)]


S2_WAY = "dir r|to 325|jump 22|grounded|jump 22|grounded|to 586|jump 22"       # onto the stone at the wall, onto the wall, into the pit
S2_LIVES = [f("dir r|to 2000"), f(S2_WAY, "to 2000"),
            f(S2_WAY, "grounded|jump 22|grounded|to 1030|dir 0|wait 36|dir l|to 975|dir 0|wait 18|dir r|jump 22|grounded|jump 22|grounded|to 1188|clear")]


STAGE2 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(F),
    "solids": stones_room(),
    "nodes": [
        ("exit", "Exit", {"position": v(1188, 432)}),
        spikes_up("PitTeeth", 600, F + 48, 8),
        trap("FootTeeth", "hidden_spikes", {"spikes_pos": v(384, F - 15), "count": 2, "tall": True, "trigger_rect": r(406, F - 30, 26, 30), "trigger_delay": 0.35, "up_time": -1.0, "visual_hazard": True}),
        trap("Stones", "stone_lives", {"wake_x": 840.0, "ledges": [r(432, 340, 48, 93), r(1040, 340, 208, 93)]}),
    ],
    "def": d(difficulty=6, lives=S2_LIVES, par=30.0, deaths=(5, 20), goal="Nothing is wasted here.", mechanic="stone_lives", tags=["memory", "reading", "vertical"]),
    "name": "Stepping Stones",
    "map": [("O1", "every death leaves a stone Nib: a step up the wall, a stone in the pit; past the pit they wake and leap after him, and one of them is the step to the door", ["Stones"], "OWN"),
            ("O2", "teeth at the foot of the wall for whoever stands there", ["FootTeeth"], "OWN")],
    "wrong": [("hold right", f("dir r|clear 300"), ["FootTeeth"])],
    "why": "The wall is too high and the pit too wide for anybody who will not die. When he has understood that, what he has built gets up and comes after him.",
    "decisions": ["Played by the owner as a trial stage (Level 051·4) and approved on 2026-12-25; geometry, trap and numbers unchanged; only the two teeth at the foot are drawn 15 pt high like the ones in the pit (one tooth size in a stage)",
                  "It cannot be cleared without dying: the spec key `lives`"],
}


# ---- 049·3 Burnt Bridges ------------------------------------------------------------------------------------------------------------------
# He is born on the switch that holds the floor over the pit. Whoever leaves it takes the floor away, so a life has to be spent standing there: its
# ghost holds the floor for the next one. Once he is across, the ghost has had enough of that: it leaps after him, waits beside the second switch
# until he is on the last piece of floor, and steps on it.
S3_LIVES = [f("wait 180|dir r|to 2000"),
            f("dir r|to 832|jump 8|grounded|dir l|to 936|dir 0|wait 50|dir r|jump 12|to 996|dir l|grounded|dir 0|wait 110|dir r|to 1190|clear")]

STAGE3 = {
    "spawn": v(120, F), "kill_y": KILL_Y, "props": props(F),
    "solids": SHELL + [r(48, F, 384, 192), r(816, F, 144, 192), r(1104, F, 144, 192)],
    "nodes": [
        held("Bridge", r(432, F, 384, 192), 120, F, v(0, 260), go_time=0.35, linger=0.3),
        held("Plank", r(960, F, 144, 192), 880, F, v(0, 260), held_away=True, go_time=0.3, linger=0.35),
        ghost(after=3, presses=True, lag=0.2, pick=r(96, 432, 48, 96), cut_x=822.0, post=v(842, F), post_to=v(880, F), lure=r(992, 380, 112, 148)),
        ("exit", "Exit", {"position": v(1190, F)}),
    ],
    "def": d(difficulty=5, lives=S3_LIVES, par=16.0, deaths=(6, 12), goal="Somebody has to stay behind. Somebody does not want to.", mechanic="held_piece",
             tags=["memory", "switch", "patience", "bait", "reading"]),
    "name": "Burnt Bridges",
    "map": [
        ("O1", "he is born on the switch that holds the floor over the pit: the floor goes when he leaves it", ["Bridge"], "OWN"),
        ("O2", "the ghost of the life in which he stood there longest stands there again and holds the floor, as long as he did", ["Ghost"], "OWN"),
        ("O3", "once he is across, it leaves its place (the floor behind him goes), leaps after him and waits beside the second switch; when he is on the last piece of floor it steps on it", ["Ghost", "Plank"], "OWN"),
        ("O4", "the second switch takes the last piece of floor away for whoever runs over it, too", ["Plank"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|clear 300"), ["Bridge"]),
        ("the next life, not long enough", f("dir r|clear 300"), ["Bridge"], "after"),
    ],
    "why": "Everything he learns about the ghost is right until he is across: it stays where he stood, it holds what he held. Then it does the one thing he never did.",
    "decisions": ["The ghost takes the life in which he stood longest on the first switch, not the last one: whoever dies at the second pit does not have to stand there again",
                  "Two ways past the ghost at the second switch: jump out over the last floor and back (it presses, stands there 1.2 s and is gone, the floor comes back), or jump off the falling floor to the door",
                  "Every life can be ended: both pits stay open to him"],
}


# ---- 049·4 Not You ------------------------------------------------------------------------------------------------------------------------
# Two walls 96 high, a slab under the ceiling for each. A slab falls on whoever stands still under it: on him, or, when there is one, on the ghost.
# The first one is wasted on the ghost and is a step. Then the ghost gets up and comes to stand beside him, and the second slab comes with it. The
# last slab wants him, and it does not wait until he stops.
S4_ALONE = f("dir r|to 575|dir 0|fired SlabA|dir l|to 500|dir 0|wait 50|dir r|to 505|jump 22|grounded|jump 22|grounded|to 938|dir 0|fired SlabB|dir l|to 872|dir 0|wait 50|dir r|to 878|jump 22|grounded|jump 22|grounded|dir l|to 1002|dir 0|wait 40|dir r|to 1015|jump 22|grounded|to 1212|clear")
S4_LIVES = [f("dir r|to 2000"),
            f("to 430|dir 0|wait 160|dir r|to 492|jump 22|grounded|jump 22|grounded|to 940|dir 0|wait 26|dir l|to 815|dir 0|wait 70|dir r|to 850|jump 22|grounded|jump 22|grounded|dir l|to 1002|dir 0|wait 40|dir r|to 1015|jump 22|grounded|to 1212|clear")]

STAGE4 = {
    "spawn": v(240, 576), "kill_y": KILL_Y, "props": props(576.0),
    "solids": [r(0, 0, 1296, 200), r(0, 200, 48, 520), r(1248, 200, 48, 520), r(48, 576, 552, 144), r(600, 480, 384, 240), r(984, 384, 264, 336)],
    "nodes": [
        spikes_up("CornerTeeth", 48, 576, 2),
        ghost(after=2, hunted=True, lag=0.3, skip_rest=1.0),
        trap("SlabA", "hunting_slab", {"rect": r(300, 200, 72, 48), "range_x": v(150, 564), "land_y": 576.0, "hunts": Path("../Ghost"), "shatters_on_ghost": False, "over": 26.0}),
        trap("SlabB", "hunting_slab", {"rect": r(704, 200, 72, 48), "range_x": v(740, 948), "land_y": 480.0, "hunts": Path("../Ghost"), "shatters_on_ghost": False, "over": 26.0}),
        trap("SlabC", "hunting_slab", {"rect": r(1080, 200, 72, 48), "range_x": v(1086, 1150), "land_y": 384.0, "lead": 84.0, "follow_speed": 400.0}),
        ("exit", "Exit", {"position": v(1212, 384)}),
    ],
    "def": d(difficulty=6, lives=S4_LIVES, par=16.0, deaths=(6, 12), goal="They are not after you. Not yet.", mechanic="hunting_slab",
             tags=["memory", "stop_and_look", "keep_moving", "inversion", "bait"]),
    "name": "Not You",
    "map": [
        ("O1", "a slab under the ceiling goes along with its target and falls once it stands still: it is the end of whoever is under it and a step up the wall afterwards; the target is the ghost when there is one, else he", ["SlabA", "SlabB"], "OWN"),
        ("O2", "when his old life is over the ghost gets up, comes after him and stands beside him: now the slab that wants it wants his place too, and he has to lead it to the wall", ["Ghost"], "OWN"),
        ("O3", "the slab before the door does not want the ghost and does not wait for a stop: it falls where a runner is about to be", ["SlabC"], "OWN"),
        ("O4", "teeth in the corner: the way out of a life in which a slab lies in the wrong place", ["@terrain"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|clear 300"), ["SlabA"]),
        ("run for the door", S4_ALONE[:S4_ALONE.index("to 1002") - 1] + f("dir r|clear 200"), ["SlabC"]),
    ],
    "why": "The ghost is his shield for as long as it is somewhere else. It has nowhere else to go.",
    "decisions": ["Cleared in life 1 by whoever steps out from under each slab in time; from life 2 on the ghost is the bait (suite 61 plays life 1 alone, the spec key `lives` the other)",
                  "A slab that lands on the ghost stays whole (the first version shattered it): the death of one life is the step of the next"],
}


# ---- 049·5 Family Reunion (combine, spike) ------------------------------------------------------------------------------------------------
# Two ghosts: the last life forwards (049·1) and the one before backwards (049·2), each on its own lane and time; the door is shut while a ghost
# is in the room. Three lanes 144 apart, one-way lines, with the pieces of the level on them.
S5_FLOOR = f("dir r|to 615|hop|to 900|dir 0|tick 6|dir r|to 1170|dir 0|ghost_gone|dir r|clear")
S5_UP = f(CLIMB, "to 376|jump 4|grounded|jump 4|grounded|jump 4|grounded|to 900|hop|to 1040|hop|dir 0|ghost_gone|to 1212|clear")

STAGE5 = {
    "spawn": SPAWN, "kill_y": KILL_Y, "props": props(FLOOR),
    "solids": room() + CORNER + floor_with_pit(624, 720),
    "nodes": [
        ("oneway", "Ledge1a", {"rect": r(144, 432, 576, 12)}),
        ("oneway", "Rung1", {"rect": r(384, 384, 96, 12)}),
        ("oneway", "Rung2", {"rect": r(432, 336, 96, 12)}),
        vanish("Ledge1Gap", r(720, 432, 96, 12), one_way=True),
        ("oneway", "Ledge1b", {"rect": r(816, 432, 96, 12)}),
        ("oneway", "Ledge2a", {"rect": r(480, 288, 432, 12)}),
        vanish("Ledge2Strip", r(912, 288, 96, 12), delay=0.2, zone=r(840, 240, 168, 50), one_way=True, require="any"),
        ("oneway", "Ledge2b", {"rect": r(1008, 288, 48, 12)}),
        beat(),
        beat_teeth("Teeth", 960, FLOOR, 2),
        ghost("GhostA", touch=1),
        ghost("GhostB", touch=1, reverse=True, life=2),
        ("exit", "Exit", {"position": v(1212, FLOOR), "shut_while": [Path("../GhostA"), Path("../GhostB")], "open_delay": 0.3}),
    ],
    "def": d(difficulty=7, solution=S5_FLOOR, par=12.0, deaths=(20, 40), goal="Everyone you were is here. The door waits for all of them.",
             tags=["memory", "timing", "combination", "finale", "two_tier", "patience"]),
    "name": "Family Reunion",
    "map": [
        ("O1", "R49-5-1: the ghost of the last life, forwards, kills on touch, 0.5 s behind him (the rule of 049·1)", ["GhostA"], "OWN"),
        ("O2", "R49-5-2: the ghost of the life before last, backwards, kills on touch (the rule of 049·2); life 2 has only the first, life 3 on has both", ["GhostB"], "OWN"),
        ("O3", "R49-5-3: the door is shut while a ghost is in the room or still to come, and opens 0.3 s after the last one has faded; life 1 open from the start", ["@exit"], "OWN"),
        ("O4", "R49-5-5: three lanes 144 apart: the floor with the pit and the beat teeth; the middle lane with a piece that goes 0.3 s after his feet, ending over the beat teeth; the top lane, reached over two one-way rungs, with a strip that opens 0.2 s after its zone, ending over the plain floor by the door",
         ["Beat", "Teeth", "Ledge1Gap", "Ledge2Strip"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 300")),
        ("walk over the middle lane's piece", f(CLIMB, "to 700|dir 0|wait 10|dir r|to 790|dir 0|wait 60"), ["Ledge1Gap"], "falls"),
        ("wait at the spawn after a death", f("wait 90"), [], "after"),
        ("the floor again, slower", f("dir r|to 500|dir 0|wait 60|dir r|to 615|hop|wait 60"), [], "after"),
    ],
    "why": "His two best attempts are in the room with him and the door waits for the longer of them: every good attempt makes the next one longer. In life 2 he reaches the door and it does not open.",
    "decisions": [
        "The lanes are one-way lines 12 pt thick (not 48 pt slabs): with 48 pt ledges the lane under one would be 96 high and a jump there would bump; now every lane has 132 pt of head room",
        "The proposal's landing teeth under the top lane's end were tried and dropped: a run off a 288 pt edge comes down about 145 pt out (the fall cap of 600 pt/s), where the door stands, and a jump even further; with the wall at 1248 nothing could tell a drop from a jump there. The top lane's hazard is its strip; its end is a drop onto the plain floor. The middle lane's end at 912 drops onto the beat teeth",
        "Recordings are replayed for at most 30 s in this stage (proposal R49-5-4): a ghost of a longer life fades at 30 s wherever it is; the door waits that long at most",
        "The top lane's strip is a hidden_platform with a look-ahead zone (the collapsing_floor piece is 48 thick and would not look like a line)",
    ],
}

for _g in ("GhostA", "GhostB"):
    for _n in STAGE5["nodes"]:
        if _n[1] == _g:
            _n[2]["max_time"] = 30.0

STAGES = [STAGE1, STAGE2, STAGE3, STAGE4, STAGE5]
