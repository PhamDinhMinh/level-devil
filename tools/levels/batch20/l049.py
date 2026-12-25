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


# ---- 049·1 Right Behind You (introduce) --------------------------------------------------------------------------------------------------
# The ghost kills on touch and runs his last life 0.5 s behind him. Whoever waits where he waited last life dies; whoever is slower on the old
# path dies. Two timed pieces on the floor (the beat teeth, the strip) are where everybody waits.
S1_LOW = f("dir r|to 665|hop|to 800|dir 0|tick 4|dir r|to 1100|hop|clear")
S1_UP = f(CLIMB, "to 812|hop|to 1130|hop|clear")

STAGE1 = {
    "spawn": SPAWN, "kill_y": KILL_Y, "props": props(FLOOR),
    "solids": room() + CORNER + [r(48, FLOOR, 624, 144), r(768, FLOOR, 336, 144), r(1200, FLOOR, 48, 144), r(336, 384, 480, 48), r(912, 384, 192, 48)],
    "nodes": [
        BRIDGE,
        beat(),
        beat_teeth("Teeth", 864, FLOOR, 2),
        trap("Strip", "collapsing_floor", {"segment_rect": r(1104, FLOOR, 96, 144), "trigger_rect": r(1030, 432, 170, 144), "shake_time": 0.2}),
        vanish("LedgeGap", r(816, 384, 96, 48)),
        vanish("LedgeEnd", r(1104, 384, 96, 48)),
        ghost(touch=1),
        ("exit", "Exit", {"position": v(1224, FLOOR)}),
    ],
    "def": d(difficulty=6, solution=S1_LOW, par=9.0, deaths=(8, 15), goal="Whatever you did last time, do not do it where you did it.",
             tags=["memory", "timing", "keep_moving", "first_contact", "two_tier"]),
    "name": "Right Behind You",
    "map": [
        ("O1", "R49-0: after his first death a transparent Nib runs his last life again, from the spawn, 0.5 s after control returns; Restart forgets it, a death does not", ["Ghost"], "OWN"),
        ("O2", "R49-1-1: this ghost kills on touch: whoever waits where he waited, or is slower than he was on the old path, meets it", ["Ghost"], "OWN"),
        ("O3", "R49-1-2: teeth on the floor by the level's clock, up 0.6 s, down 0.6 s: the place everybody waits", ["Beat", "Teeth"], "OWN"),
        ("O4", "R49-1-3: a strip of the floor before the door opens 0.2 s after a look-ahead zone or a step: a runner finds it gone and jumps the 96 from before it", ["Strip"], "OWN"),
        ("O5", "R49-1-4, -5: the ledge is the second way; two pieces of it go 0.3 s after his feet touch them: over the teeth, and at its end over the strip", ["LedgeGap", "LedgeEnd"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 300")),
        ("walk onto the strip", f("dir r|to 665|hop|to 800|dir 0|tick 4|dir r|to 1150|dir 0|wait 90"), ["Strip"]),
        ("stand on the ledge's end", S1_UP[:-3] + f("to 1150|dir 0|wait 120"), ["LedgeEnd", "Strip"]),
        ("wait at the spawn after a death", f("wait 90"), [], "after"),
        ("the same way as last life, with a look round", f("dir r|to 500|dir 0|wait 60|dir r|to 665|hop|wait 60"), [], "after"),
    ],
    "why": "The ghost does not block and looks like decoration for one life; it kills whoever becomes careful after a death, which is everybody. The two timed pieces stand on the floor where the ghost also runs.",
    "decisions": [
        "Declared D6 (the proposal said D5): the estimator sees a reactive copy and timed teeth; the window floor of D6 (5 f) holds",
        "Proposal kept: one look for every ghost (alpha 0.45, no tint); standing at the spawn 0.5 s meets it and dies; Restart forgets the ghosts, a death does not; nothing is saved",
        "Suite 19 plays every solution twice: in life 1 (no ghost) and in the life after the naive death (the naive ghost in the room); both clear",
    ],
}


# ---- 049·2 Rewind (repeat) ----------------------------------------------------------------------------------------------------------------
# The ghost runs his last life backwards, from where he died to the spawn. Repeating the last life meets it head-on at its middle; the other lane
# (144 apart) is safe from it. Teeth that pop under whoever lands at the end of the ledge: a drop off the end dies, a running jump clears them.
S2_UP = f(CLIMB, "to 650|hop|hop|to 1040|hop|to 1215|clear")
S2_LOW = f("dir r|to 520|hop|to 860|dir 0|tick 4|dir r|clear")

STAGE2 = {
    "spawn": SPAWN, "kill_y": KILL_Y, "props": props(FLOOR),
    "solids": room() + CORNER + floor_with_pit(528, 624) + [r(336, 384, 336, 48), r(720, 384, 48, 48), r(864, 384, 192, 48)],
    "nodes": [
        BRIDGE,
        beat(),
        beat_teeth("Teeth", 912, FLOOR, 2),
        vanish("LedgeGap", r(768, 384, 96, 48)),
        landing_teeth("Landing", 1056, FLOOR, 4, 384),
        ghost(touch=1, reverse=True),
        ("exit", "Exit", {"position": v(1212, FLOOR)}),
    ],
    "def": d(difficulty=6, solution=S2_UP, par=10.0, deaths=(10, 20), goal="It comes back the way you went.",
             tags=["memory", "timing", "repeat", "two_tier", "precision_jump"]),
    "name": "Rewind",
    "map": [
        ("O1", "R49-2-1: the ghost kills on touch and replays backwards: it appears where he died and runs his life back to the spawn, where it fades; a fall is a rise", ["Ghost"], "OWN"),
        ("O2", "R49-2-2: beat teeth on the floor lane", ["Beat", "Teeth"], "OWN"),
        ("O3", "R49-2-3: a piece of the ledge goes 0.3 s after his feet touch it; under it the plain floor (a fall, then the lower lane)", ["LedgeGap"], "OWN"),
        ("O4", "R49-2-4, -5: teeth under the ledge's end that pop under whoever lands: a drop off the end dies, a running jump lands past them at the door; a runner on the floor never lands and is safe",
         ["Landing"], "OWN"),
        ("O5", "the hole in the ledge lets him change lane once on the way down; nobody comes up there", ["@terrain"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 300")),
        ("drop off the ledge's end", S2_UP[:-3] + f("to 1100|dir 0|wait 60"), ["Landing"]),
        ("a hop on the floor before the door", f("dir r|to 520|hop|to 860|dir 0|tick 4|dir r|to 1000|hop|dir 0|wait 60"), ["Landing"]),
        ("wait at the spawn after a death", f("wait 200"), [], "after"),
        ("the floor again after the death on the floor", f("dir r|to 450|dir 0|wait 150"), [], "after"),
    ],
    "why": "The ghost is the mirror image in time of his best attempt: the farther he got, the longer and the more exact the thing that comes back at him. He must alternate the lanes and keep the times in his head.",
    "decisions": [
        "Landing teeth 1056–1152 (four teeth; the proposal said five) that bite 24 pt further at both ends: a run off the end comes down about 106 pt out, on their last tooth; the running jump (a 192 pt drop, about 170 pt out) clears them from a 40 pt band",
        "The reversed ghost starts with the death's last frames played backwards (the fall is a rise out of the pit): no tell, it has already appeared",
    ],
}


# ---- 049·3 Burnt Bridges (disguise) -------------------------------------------------------------------------------------------------------
# The ghost looks exactly like the ones before and does not kill. It presses every switch he pressed, at double speed: from the second second on
# it is ahead of him, and a gate whose switch it has pressed more than 2 s before he arrives is shut again, for the rest of the life.
S3_ROOF = r(96, 96, 912, 96)           # the upper gates rise into it
S3_END = "jump 3|grounded|jump 3|grounded|dir 0|wait 48|dir r|jump 4|grounded|to 1200|clear"      # up the right stairs, the teeth, the door
S3_LOW = f("dir r|to 930|hop", S3_END)
S3_UP = f(CLIMB, "to 686|hop|to 1000|grounded|dir r|to 1030", S3_END)


def gate(name, x, y, h, up, sw, delay=0.0):
    """A wall 48 wide on its lane that goes out of the way (sinks `up` < 0 … rises `up` > 0) in 0.2 s when its switch fires, stays away 2.0 s and
    comes back in 0.2 s. One shot per life. It crushes whoever stands in its line when it comes back (the proposal said push: a push had nowhere
    to put him)."""
    return block(name, r(x, y, 48, h), crush=True, steps=[{"to": v(0, up), "time": 0.2}, {"wait": 2.0, "to": v(0, 0), "time": 0.2}], **follow(sw, delay))


STAGE3 = {
    "spawn": SPAWN, "kill_y": KILL_Y, "props": props(FLOOR),
    "solids": room() + CORNER + [S3_ROOF] + floor_with_pit(960, 1008) + [r(336, 384, 360, 48), r(744, 384, 264, 48)] + stairs(1008, FLOOR, (48, 96, 144)) + [r(1152, 384, 96, 192)],
    "nodes": [
        BRIDGE,
        switch("SwL1", 480, FLOOR), gate("L1", 600, 432, 144, 144, "SwL1"),
        switch("SwL2", 720, FLOOR), gate("L2", 840, 432, 144, 144, "SwL2"),
        switch("SwU1", 432, 384), gate("U1", 552, 288, 96, -192, "SwU1"),
        switch("SwU2", 672, 384), gate("U2", 792, 288, 96, -192, "SwU2"),
        ("oneway", "Ladder1", {"rect": r(696, 528, 48, 12)}), ("oneway", "Ladder2", {"rect": r(696, 480, 48, 12)}), ("oneway", "Ladder3", {"rect": r(696, 432, 48, 12)}),
        trap("PlatformTeeth", "hidden_spikes", {"spikes_pos": v(1152, 372), "count": 2, "trigger_rect": r(1100, 384, 12, 48), "pop_time": 0.08, "up_time": 0.5, "visual_hazard": True}),
        ghost(touch=0, presses=True, speed=2.0),
        ("exit", "Exit", {"position": v(1200, 384)}),
    ],
    "def": d(difficulty=6, solution=S3_LOW, par=9.0, deaths=(10, 20), goal="He knows the way. He will not keep it open for you.",
             tags=["memory", "switch", "disguise", "two_tier", "reading"]),
    "name": "Burnt Bridges",
    "map": [
        ("O1", "R49-3-1: the ghost passes through him and presses every switch he pressed last life, at double speed: behind him for the first second, ahead of him from then on", ["Ghost"], "OWN"),
        ("O2", "R49-3-2, -3: four gates, two on each lane, each opened for 2 s by the switch 120 pt before it, once per life; a gate the ghost opened 2 s before he arrives is shut for the rest of the life",
         ["SwL1", "L1", "SwL2", "L2", "SwU1", "U1", "SwU2", "U2"], "OWN"),
        ("O3", "R49-3-4: teeth on the door platform that pop when he reaches the top step, up 0.5 s, then armed again: a stop or a hop", ["PlatformTeeth"], "OWN"),
        ("O4", "R49-3-5: the hole in the ledge between the second upper switch and its gate lets him change lane: down onto the lower lane, or up a ladder of three one-way rungs out of a spent lower lane (then back to the second upper switch); the left stairs are the other way up", ["@terrain"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 400")),
        ("run onto the door platform", f("dir r|to 930|hop|jump 3|grounded|jump 3|grounded|jump 4|grounded|dir 0|wait 60"), ["PlatformTeeth"]),
        ("a jump from the ledge's end to the door platform: 144 pt, he comes down on the stairs", f(CLIMB, "to 686|hop|to 1000|hop|dir r|to 1170|dir 0|wait 90"), ["SwU1", "U1", "SwU2", "U2"], "falls"),
    ],
    "why": "He expects the ghost to kill and runs from a thing that cannot hurt him; what it does he sees only at a shut gate, 2 s too late. The gates that bite are exactly the ones nearest his last death, so the farther he got, the more of his way is taken from him.",
    "decisions": [
        "The upper gates rise into a roof over the ledge (the ledge is 48 thick with the lower lane under it: nothing can sink into it); the lower gates sink into the floor. Both are walls of the terrain look",
        "A gate that comes back while he stands in its line crushes him (the proposal said push; there is no room to push him to). In play the gate is open 2 s and 0.5 s from its switch",
        "The naive run presses L1 at ≈ 1.35 s and L2 at ≈ 2.3 s and dies in the pit; its ghost at double speed presses them at ≈ 1.2 and ≈ 1.65 s: both gates are still open when the lower solution arrives (suite 61 measures it)",
        "A spent lower lane is a box between two shut gates: the ladder under the hole is its way out (the proposal left the life to the pit or Restart; between L1 and L2 neither could be reached). A spent upper lane drops through the hole onto the lower one. Only the lower lane past L2 with a spent upper lane is given up (Restart)",
    ],
}


# ---- 049·4 Not You (invert) ---------------------------------------------------------------------------------------------------------------
# Three slabs under the ceiling hunt whoever stands still; in life 2 on they hunt the ghost, not him, until it is gone. He needs one lying slab
# as a step over the wall before the door, so once in every life he has to call one down and step out from under it.
S4_SOLUTION = f("dir r|to 665|hop|to 1020|dir 0|ghost_gone|fired SlabB,SlabC|wait 4|dir l|to 900|dir r|to 950|hop|hop|to 1180|clear")

STAGE4 = {
    "spawn": SPAWN, "kill_y": KILL_Y, "props": props(FLOOR),
    "solids": room(240) + floor_with_pit(672, 768) + [r(1056, 504, 48, 72)],
    "nodes": [
        ghost(touch=0, hunted=True),
        trap("SlabA", "hunting_slab", {"rect": r(60, 240, 72, 48), "range_x": v(96, 528), "hunts": Path("../Ghost")}),
        trap("SlabB", "hunting_slab", {"rect": r(492, 240, 72, 48), "range_x": v(528, 1032), "hunts": Path("../Ghost")}),
        trap("SlabC", "hunting_slab", {"rect": r(780, 240, 72, 48), "range_x": v(816, 1056), "hunts": Path("../Ghost")}),
        ("exit", "Exit", {"position": v(1180, FLOOR)}),
    ],
    "def": d(difficulty=6, solution=S4_SOLUTION, par=9.0, deaths=(12, 25), goal="They are not after you. Not yet.",
             tags=["memory", "stop_and_look", "keep_moving", "inversion", "timing"]),
    "name": "Not You",
    "map": [
        ("O1", "R49-4-1, -4: the ghost passes through him; while it is in the room the slabs go for it, not for him; from the moment it is gone (and in life 1) they go for him", ["Ghost"], "OWN"),
        ("O2", "R49-4-2, -3: three stone slabs under the ceiling follow their target's x at 220 pt/s within their range and fall (288 pt in 0.6 s) once it has stood still 0.25 s under them; a slab lies as a step, never rises again, shatters when it lands on the ghost, and waits while another lies under the spot",
         ["SlabA", "SlabB", "SlabC"], "OWN"),
        ("O3", "R49-4-5: the wall before the door is 72 high: a lying slab beside it is the step he needs", ["@terrain"], "OWN"),
    ],
    "wrong": [
        ("hold right", f("dir r|wait 300")),
        ("a look at the pit", f("dir r|to 500|dir 0|wait 90"), ["SlabA"]),
        ("stand at the wall and stay", f("dir r|to 665|hop|to 1030|dir 0|wait 90"), ["SlabC"]),
        ("stand still while the ghost lives, and go on standing when it is gone", f("dir r|to 500|dir 0|wait 300"), ["SlabA"], "after"),
    ],
    "why": "He is safe while the ghost lives and unsafe the moment it dies, and he knows that moment only roughly. The better his last life, the more slabs it wastes now. 'Do not stand still' and 'stand still to get a step' are both true, at different times.",
    "decisions": [
        "Proposal kept: a slab that lands on the ghost shatters; a life whose ghost wasted B and C has no step and is given up (the pit, or Restart)",
        "A slab also waits while another one is still falling over the spot, so two slabs never land on one place",
        "In the life after a death he waits by the wall until the ghost is gone before he stands still to call a slab (the bot: `ghost_gone`): while the ghost lives a stop calls nothing, and the first slab the ghost calls is the one it wastes",
        "The slabs are honest stone movers (BlockVisual.stone): no disguise, so no VTC painter; they move only to follow, a visible motion",
    ],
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
