# Level 049 design proposal: The Ghost of His Last Life (Batch 17, World 03 "Lost Desert", a tomb)

Status 2026-12-25: **proposal for the owner to read and approve. Nothing is built, nothing is measured.** Every number is a starting
value on the 48 pt module, to be settled with the probes when the level is built. Rooms are our own; no reference exists for this level
(the reference game ends at L46). Format as in [BATCH_07_DESIGN_GATE_REPORT.md](../BATCH_07_DESIGN_GATE_REPORT.md) §1; rules R49-n-k are
the "map" lines of the future spec `tools/levels/batch17/l049.py`.

Physics used (P-S2, [PHYSICS_TUNING.md](../PHYSICS_TUNING.md)): run 244 pt/s, collider 24 × 36, jump apex 60 pt, a running jump clears about
105 pt; gap windows 48 / 96 / 120 / 144 pt = 23 / 11 / 5 / 0 frames; steps of 48 climbable, 72 not. Every gap in this level is 48 or 96 (never 120).
Where a jump also drops a storey the landing distance is estimated from the longer flight and marked "probe".

## 1. Idea

The tomb remembers. After his first death in a stage, a ghost of Nib replays his previous life (his feet point, frame by frame, from the moment
he had control to the moment he died), and the stage decides what that ghost is: it kills on touch, it comes back the wrong way, it presses what he
pressed, it draws the hunters, or it holds the door shut. Nothing in the ghost shows him the way: it shows him what he did, which is exactly what he
must not do again.

Goal text: **"The room forgets nothing. Least of all him."**

Level tier D7 (one spike stage, 049·5). Deaths are estimates for a first clear by hand.

## 2. The five stages

| Stage | Name | Role | Tier | Deaths (est.) | What the ghost is |
|---|---|---|---|---|---|
| 049·1 | Right Behind You | introduce | D5 | 8–15 | kills on touch; replays forwards, 0.5 s behind him |
| 049·2 | The Way Back | repeat | D6 | 10–20 | kills on touch; replays **backwards**, from where he died to where he began |
| 049·3 | Burnt Bridges | disguise | D6 | 10–20 | harmless to touch; presses every switch he pressed, at double speed: his old way is spent before he gets there |
| 049·4 | Not You | invert | D6 | 12–25 | the hunters go for the ghost, not for him, until the ghost is gone |
| 049·5 | Family Reunion | combine (spike) | D7 | 20–40 | two ghosts (last life forwards, the one before backwards), and the door stays shut while one of them is in the room |

Common to every stage (the level's rule, R49-0):

- R49-0-1 A stage with no death yet has no ghost. Life 1 is a plain stage with its own traps and its own deaths; the ghost makes life 2 harder.
- R49-0-2 The recording of a life runs from `control_returned` to `died`, one entry per physics frame (feet point, facing, sprite frame, flipped flag),
  at most 60 s (3600 frames); a longer life gives a ghost that ends at 60 s. A cleared life is not kept (there is no next life).
- R49-0-3 The ghost appears at the spawn `lag` = 0.5 s (30 f) after control returns, with Nib's own spawn frames (spawn1, spawn2), then replays. It is the
  official Nib sprite at alpha 0.45, nothing redrawn, no tint. It ignores terrain and traps: it is a replay, not a body with physics.
- R49-0-4 At the end of its recording (the frame of the old death) it fades over 0.2 s and is gone; during the fade it does nothing (no kill, no block, no press).
- R49-0-5 A death during the replay ends it; the new life's ghost is the life that just ended (049·5 keeps two). The pause menu's **Restart forgets every ghost**
  (`forget_memory`, like a memory mark); a death does not. Leaving the stage forgets them (a new Stage instance). Nothing is ever saved.
- R49-0-6 Deterministic: the ghost is the recorded positions, so the same inputs in the same life give the same ghost and the same result.
- R49-0-7 The deadly ghost's hurtbox is 20 × 32 (2 pt inside Nib's 24 × 36); the solid ghost's body is 24 × 36. The ghost is not a Nib for the door, the camera or the clocks.
- R49-0-8 **Standing at the spawn for 0.5 s meets the ghost.** In 049·1, ·2 and ·5 that kills (the death shows its cause: a transparent Nib forms on him). Life 1 is safe
  because there is no ghost yet. See question 2.

Every room below: 1296 × 720, one screen (`REF_VIEW` shows x 8–1288), ceiling solid y 0–96 unless said otherwise, left wall x 0–48, right wall x 1248–1296,
main floor top y 576, `kill_y` 760. Spawn and door are feet points. "Stairs" are 48-steps (climbable); every other rise is ≥ 72 (not climbable). A corridor under a
ledge is 144 high: apex 60 + 36 = 96, no bump.

### 049·1 Right Behind You (introduce, D5, 8–15 deaths)

**Room.** Floor x 48–1248 with a pit x 672–768 (96, open to kill_y). Stairs x 240–288 (top 528), 288–336 (480), 336–384 (432). Ledge x 384–1200, y 384–432
(48 thick), corridor under it 144 high. Spawn (150, 576). Door (1224, 576).

**Rules.**
- R49-1-1 Ghost: `touch = KILLS`, forwards, speed 1.0, lag 0.5 s, ends by vanishing (R49-0).
- R49-1-2 Teeth: `beat_spikes` row 48 wide at x 864–912 on the floor, the level's clock (`beat`, first tick 1.28 s after control, period 1.2 s), up 0.6 s / down 0.6 s, phase: up at the first tick.
- R49-1-3 Strip: `collapsing_floor` x 1104–1200 (96), delay 0.2 s, fired by a look-ahead zone at x 1030–1104 (full corridor height) **or** by contact. A runner who triggers
  it at x 1030 reaches it after 0.3 s: it is gone. From the corridor it is a 96 gap: a running jump from x ≤ 1092 (11 f window).
- R49-1-4 LedgeGap: `hidden_platform` VANISH, the ledge tiles x 816–912 (96), leaves 0.3 s after his feet touch it (a runner needs 0.39 s to cross). He falls into the corridor
  onto x 816–912, where the teeth are (R49-1-2) if they are up at that moment.
- R49-1-5 LedgeEnd: `hidden_platform` VANISH, the ledge's last tiles x 1104–1200, 0.3 s after his feet touch it. Whoever walks or stands there falls onto the strip (R49-1-3), which
  then has 0.2 s. Whoever runs across and jumps off at the end lands beside the right wall at x ≈ 1236, on the plain floor x 1200–1248, at the door.
- R49-1-6 The floor from x 1200 to 1248 is plain.

**Solution.** Life 1 (no ghost), lower way: run, jump the pit from x ≤ 650 (lands ≈ 790), stop at x ≈ 820 until the teeth go down, cross x 864–912, run on; the zone at 1030
fires the strip; running jump from x ≤ 1092 lands on x 1200–1248; door. Upper way: stairs (three jumps), ledge, running jump over x 816–912 from x ≤ 790 (lands ≈ 920), run
on and jump off the ledge's end from x ≈ 1150–1190 (the last tiles hold 0.3 s, a runner is on them 0.39 s: he must jump before they go); he lands at the door.
A third, found by accident: fall from the last tiles onto the strip and jump at once (12 f) over the 96 that are about to open: it works, and it is the hardest.
Life 2 and later: the same ways, with the ghost of the last life 0.5 s behind him on its own old path. He may not wait where he waited (the teeth stop: wait at least 48 pt
away from where he stood last life, or arrive in phase from farther back), and he may not go slower than last life anywhere on the old path.

**Two ways at the important place.** The strip: a running jump from the corridor floor, or a running jump off the ledge's end. Each has a trap of its own
(the strip's zone; the vanishing end). The teeth: wait, or arrive in phase.

**Wrong routes.** Hold Right: the pit (naive). Walk to the strip: it opens under him. Walk along the ledge's end: it goes, and the strip under him goes 0.2 s later. Run over the ledge gap:
a fall onto the teeth. Wait at the teeth where he waited last life: the ghost. Stand at the spawn and think: the ghost (life 2 on).

**Why harder than it looks.** The ghost does not block, so it looks like decoration for one life; it kills whoever becomes careful after a death, which is everybody. Two
timed pieces (teeth, strip) stand on the floor where the ghost also runs.

**The bot.** The naive run dies in the pit at ≈ 2.1 s; its ghost runs the floor to x 672 and fades there. The solution above never stops on the floor before x 672, so
it clears with that ghost and without any ghost (suite 19's death → solution check). Its first command must move within 30 f (R49-0-8).

**VTC.** The ghost is the mechanic itself and is seen from its first frame; the strip, the ledge gap, the ledge end and the teeth look like plain terrain at rest. No tell before
any of them moves.

**Open.** Lag 0.5 s against 0.35 s (the shorter the lag, the less waiting is allowed anywhere). Whether the ledge gap should fall onto the teeth or beside them.

### 049·2 The Way Back (repeat, D6, 10–20 deaths)

**Room.** Floor x 48–1248 with a pit x 528–624 (96). Stairs x 192–240 (528), 240–288 (480), 288–336 (432). Ledge x 336–1056, y 384–432, with a hole x 672–720
(he can drop to the floor there; nobody comes up). Spawn (150, 576). Door (1212, 576).

**Rules.**
- R49-2-1 Ghost: `touch = KILLS`, **reverse = true**: it appears 0.5 s after control where he died and runs his life backwards to the spawn, where it fades. A fall is replayed as
  a rise.
- R49-2-2 Teeth: `beat_spikes` x 912–960 on the floor, period 1.2 s, up 0.6 / down 0.6.
- R49-2-3 LedgeGap: `hidden_platform` VANISH x 768–864 (96) on the ledge, 0.3 s after his feet touch it; under it the plain floor.
- R49-2-4 Landing: `hidden_spikes` x 1056–1176 (5 teeth), zone the same rect up to y 384, `zone_require = LANDED`: they pop (0.1 s, live at 50 %) under whoever **lands**
  there; a runner along the floor does not land and is safe. Up 0.6 s, then down and armed again.
- R49-2-5 The ledge ends at x 1056 over the landing teeth. A running drop off the end (192 down, ≈ 0.4 s, ≈ 100 pt forward) lands on the teeth; a running jump off the end
  (flight ≈ 0.7 s, ≈ 170 pt, probe) lands at x ≈ 1200–1236 on the plain floor x 1176–1248, at the door. Take-off band ≈ 50 pt ≈ 12 f (probe).

**Solution.** Life 1, upper way: stairs, ledge, running jump over x 768–864 from x ≤ 740, run to the end 1056 and jump off, door.
Lower way: jump the pit from x ≤ 500, run to x ≈ 870, wait for the teeth, cross x 912–960, run (do not jump) to the door.
Life 2 on: the ghost comes **towards** him along his last path. If he repeats his last life he meets it at the middle of that life in time (the ghost at frame L − t, he at
frame t: they meet at t = L / 2). So each life he takes the lane he did not take, or he is on the other lane at the time the ghost passes: the ledge and the floor are
144 apart, the ghost on one is harmless to whoever is on the other; the hole at x 672–720 lets him change lane once on the way.

**Two ways at the important place.** The end: jump off the ledge end over the landing teeth, or run the floor through the beat teeth. The middle: stay in the lane or drop through
the hole.

**Wrong routes.** Hold Right: the pit (naive, ≈ 1.5 s). Drop off the ledge end: the landing teeth. Run the ledge gap: a fall (and then the lower route must be finished from there).
Jump on the floor between x 1056 and 1176: the landing teeth. Repeat last life: the ghost, head-on. Wait at the spawn: the ghost arrives there at the end of its run.

**Why harder than it looks.** The ghost is the mirror image in time of his best attempt: the farther he got, the longer and the more exact the thing that comes back at him. A player who
died on the ledge late finds the ledge blocked for the first half of the new life and the floor free, and the other way round next time: he must alternate and keep the times in his head.

**The bot.** The naive ghost stands up at (520, 576) at 0.5 s and runs left to the spawn by 2.0 s. The solution goes up the stairs from x 192 at once; while the ghost passes
x 192–336 (1.25–1.84 s) the bot stands on the steps with its feet at 528 or higher, its body above the ghost's top (540): to be probed, this is the one place where the
solution and the naive ghost are near each other. Without a ghost the same script clears.

**VTC.** Landing teeth, ledge gap: plain terrain at rest. The ghost's rise out of the pit is the replay and is visible.

**Open.** Whether the reversed ghost should start with the death burst played backwards (a nice picture, 0.25 s; not a tell, it has already appeared).

### 049·3 Burnt Bridges (disguise, D6, 10–20 deaths)

The ghost looks exactly like the ones of 049·1 and ·2, and does not kill: he avoids it for nothing. What it does is press.

**Room.** Two lanes. Floor x 48–1248. Stairs left x 192–240 (528), 240–288 (480), 288–336 (432). Ledge x 336–1008, y 384–432, with a hole x 648–696 (down only).
Right stairs from the floor: x 1008–1056 (528), 1056–1104 (480), 1104–1152 (432), door platform x 1152–1248 top y 384; the ledge's end at 1008 is 96 above the first step
and 144 from the platform: from the ledge he **drops** onto the right stairs (144 cannot be jumped). Pit x 960–1008 on the floor (48, 23 f). Spawn (150, 576).
Door (1200, 384).

**Rules.**
- R49-3-1 Ghost: `touch = NONE` (it passes through him), **`presses = true`** (every TriggerZone takes it for a Nib), **speed 2.0** ("the dead know the way"), lag 0.5 s, forwards.
  It is behind him for the first second and ahead of him from then on: ahead by (t − 1.0) s at time t.
- R49-3-2 Gates: four `moving_block` walls, each 48 wide, standing on its lane: L1 x 600–648 and L2 x 840–888 on the floor (144 high, up to the ledge's underside); U1 x 552–600 and
  U2 x 792–840 on the ledge (96 high, y 288–384; apex 60, nobody jumps it). Each gate sinks into its floor (`behind_terrain`) in 0.2 s when its switch fires, waits **2.0 s**, and
  rises in 0.2 s (push, no crush). One shot per life.
- R49-3-3 Switches: the shared nub, 24 × 12, 120 pt before each gate on its lane (floor switches at x 480 and 720, ledge switches at x 432 and 672), zone = its rect plus 24 above.
  Switch to gate at a run: 0.5 s.
- R49-3-4 Platform teeth: `hidden_spikes` x 1152–1200 (48) on the door platform, fired when he reaches x 1104 (the top step), up 0.5 s then down and armed again.
- R49-3-5 Nothing else kills. The hole in the ledge (648–696) is between U1 and U2; the lower switch L2 (720) is reachable from the hole.

**Solution.** Life 1: either lane. Lower: L1 switch 480 → gate open → through 600–648 → L2 switch 720 → through 840–888 → jump the pit 960–1008 → stairs → stop at x 1100 for
0.5 s or jump the 48 teeth → door. Upper: stairs, U1 (432 → 552), U2 (672 → 792), ledge end, drop onto the stairs, same end.
Life 2 on: the ghost runs his last life at double speed. Switches he reached last life after ≈ 3 s of play are pressed by the ghost more than 2.0 s before he gets there
(ahead by t − 1.0 s): those gates are shut again when he arrives, for the rest of the life. Switches he pressed earlier than that are pressed by the ghost while he is already through, or
while the gate is still open: no harm. So the far part of his old lane is **spent**, and he changes lane at the hole (upper → lower) or at the left stairs (lower → upper) before
the spent gate. A lane he did not walk last life is intact.

**Two ways at the important place.** Each pair of gates: continue in the lane (if it is not spent) or cross over (hole 648–696 downwards; the left stairs upwards, only from
the start). The end: wait 0.5 s on the top step or jump the 48 teeth.

**Wrong routes.** Hold Right: both lower gates open for the runner (he is ahead of his own switches) and the pit at 960 takes him (naive, ≈ 3.4 s). Run onto the platform: the teeth.
Repeat the last life's lane after a late death in it: the gate before the place of death is shut (the ghost pressed its switch 2+ s before him). Wait for a shut gate: it does not open
again this life (one shot); the lane is finished, the other lane is open from the hole (upper) or not at all (lower, past L1: he must go back to the left stairs).

**Why harder than it looks.** He expects the ghost to kill and runs from a thing that cannot hurt him; what it does he sees only at a shut gate, 2 s too late. The gates
that bite are exactly the ones nearest his last death, so the farther he gets the more of his way is taken from him. The one-shot gate means a wrong lane costs the life's time, not
a death: the player must give the life up (the pit, or Restart) and knows it.

**The bot.** The naive run presses L1 at 1.35 s and L2 at 2.33 s and dies in the pit at ≈ 3.4 s. Its ghost presses L1 at 1.18 s and L2 at 1.67 s: when the solution (lower lane) arrives at
L1 (1.35 s) and L2 (2.33 s) both gates are still open (open until 3.18 s and 3.67 s). So the lower solution clears with the naive ghost and, since each switch is one shot
and the solution presses it itself, without any ghost. The upper solution clears in both cases too (the naive ghost never goes up).

**VTC.** Gates are walls of the terrain kit; switches the shared nub (24 × 12, `button_standard.png`). A shut gate after a spent switch is the trap's real state, shown. The teeth: plain
platform at rest.

**Open.** 2.0 s open time against 2.5 s (the longer, the later in the life the ghost starts to bite). Whether the ghost's presses should also sound the switch (proposal: yes, it is
honest: he hears his old self ahead).

### 049·4 Not You (invert, D6, 12–25 deaths)

Three lives of running from the ghost; now the room runs after the ghost, and he is safe only as long as it lives.

**Room.** Ceiling solid y 0–240 (the room is 336 high). Floor x 48–1248 with a pit x 672–768 (96). Wall x 1056–1104 from the floor to y 504 (72 high, not climbable).
Spawn (150, 576). Door (1180, 576), behind the wall.

**Rules.**
- R49-4-1 Ghost: `touch = NONE`, forwards, speed 1.0, lag 0.5 s, **`hunted = true`**: traps with a `hunts` path go for it while it is in the room.
- R49-4-2 Slabs: three `hunting_slab` (new, §3), each 72 × 48, hanging under the ceiling (y 240–288), each with a range of x for its centre: A 96–528, B 528–1032, C 816–1056
  (B and C overlap 816–1032). A slab follows its target's x at 220 pt/s (slower than a run: it falls behind a runner and catches up when he slows) while the target is in its
  range, and stays at the range's end otherwise.
- R49-4-3 A slab **drops** when its target has stood still 0.25 s and the slab is over it (|dx| ≤ 12): 288 pt in 0.4 s. It kills whoever is under it when it lands. On the floor it lies as
  a 72 × 48 step. **A slab that lands on the ghost shatters** (gone for the life). A slab that has dropped never rises again this life. A slab does not drop while another slab lies
  under its target spot (it waits).
- R49-4-4 Target: the ghost while it is in the room; **him** from the moment the ghost is gone (its end), and in life 1. So in life 2 on he may stand still as long as the ghost lives:
  the slabs do not look at him.
- R49-4-5 The wall at 1056 needs a step: a slab lying within 24 pt of it (its top 528, the wall top 504: a hop of 24 up).

**Solution.** Life 1 (all three slabs hunt him): run; jump the pit without a stop before it; stop at x ≈ 1020 (B's centre reaches 1032 and C's 1056: both are over him), 0.25 s;
step back left 48 pt within the 0.4 s of the fall (≈ 12 f window; D6 floor 5 f); the nearer slab lands at x 984–1056 beside the wall, the other waits (R49-4-3); climb it,
hop onto the wall, door. Or stop at x ≈ 1000 under C only (B's centre would be at 1000 too: both come; the first to be over him drops): which slab lies there is a matter of where
exactly he stops, and the other is kept for later.
Life 2 on: the ghost runs his last life and stops where he stopped. Every stop of ≥ 0.25 s under a slab in range drops that slab **on the ghost**: the slab shatters, and kills him too
if he stands there (where he stood last life). He waits, moving or still, wherever he likes, until the ghost ends; then the slabs that are left hunt him and he calls one to the wall as in
life 1. He must therefore (a) not be where he was at the time he was there, (b) keep at least one of B and C from the ghost: a last life with stops under both B and C leaves no step
this life (see Risks), (c) be off his stopping place when the ghost ends, because from that frame a still Nib under a slab has 0.25 s.

**Two ways at the important place.** The wall: a step from slab C or from slab B (whichever the ghost did not waste; the stop that calls it differs by ≈ 48 pt). In life 2 on: wait for the
ghost's end near the wall (moving) or far from it (still, where the ghost never was).

**Wrong routes.** Hold Right: the pit (naive). Stop to look at the pit (life 1): slab B. Stop at the wall and stay: the slab on his head. Life 2: stand where he stood last life at that time:
the slab that comes for the ghost. Stand still under a slab when the ghost fades: the slab, 0.25 + 0.4 s later. Call slab A: it lies at ≤ 564, useless.

**Why harder than it looks.** The inversion: he is safe while the ghost lives and unsafe the moment it dies, and he knows that moment only roughly (he died then). The better his
last life (more stops survived), the more slabs it wastes now. "Do not stand still" and "stand still to get a step" are both true, at different times.

**The bot.** The naive run stops nowhere (it dies in the pit at 2.1 s), so its ghost wastes no slab; the slabs hunt it until 2.6 s and then the bot, which by then is past the pit and
makes its stop at 1020 as in life 1. The same script clears without a ghost (life-1 behaviour). `naive_dies = true`.

**VTC.** Slabs are visible terrain pieces under the ceiling and move only to follow (a visible, honest motion, like a ride platform); no tell before a drop (the 0.25 s is invisible).

**Open.** Shatter against lie (question 3). Follow speed 220 against 300. Whether slab A is wanted at all (it only punishes a stop before the pit). Whether two slabs over one spot
should both come down (a 96 step) instead of one waiting.

### 049·5 Family Reunion (combine, D7 spike, 20–40 deaths)

**Room.** Three lanes. Floor x 48–1248 with a pit x 624–720 (96) and beat teeth at x 960–1008. Ledge 1 x 384–912, y 432–480 (144 under it), reached by stairs x 192–240 (528),
240–288 (480), 288–336 (432) and a last step 336–384 (top 432 is the ledge itself). Ledge 2 x 528–1056, y 288–336, reached from ledge 1 by steps x 384–432 (384),
432–480 (336), 480–528 (288). Ledge 1 ends at 912 over the floor x 912–960 (just before the teeth). Ledge 2 ends at 1056 over landing teeth. Spawn (150, 576).
Door (1212, 576).

**Rules.**
- R49-5-1 Ghost A: the **last** life, `touch = KILLS`, forwards, speed 1.0, lag 0.5 s (the rule of 049·1).
- R49-5-2 Ghost B: the life **before last**, `touch = KILLS`, **reverse**, lag 0.5 s (the rule of 049·2). Life 2 has only A; life 3 on has both.
- R49-5-3 **The door is shut while a ghost is in the room** (`ExitDoor.shut_while`, §3) and opens 0.3 s after the last ghost has faded; shut it takes nobody and is drawn shut. Life 1: open
  from the start.
- R49-5-4 Recordings in this stage are replayed for at most **30 s** (`max_time`); a longer life gives a ghost that fades at 30 s wherever it is.
- R49-5-5 Floor: pit 624–720; `beat_spikes` 960–1008, period 1.2 s, up 0.6 / down 0.6. Ledge 1: `hidden_platform` VANISH x 720–816 (96), 0.3 s. Ledge 2: `collapsing_floor`
  x 912–1008 (96), delay 0.2 s, zone x 840–912 or contact. Landing teeth `hidden_spikes` x 1056–1176 (5 teeth), `LANDED`, under the end of ledge 2; a running jump off the end
  (288 down, flight ≈ 0.8 s, ≈ 190 pt, probe) reaches the right wall and lands on the plain floor x 1176–1248 at the door; a drop lands on the teeth.

**Solution.** Life 1: any lane; e.g. floor: pit, teeth, door. Ledge 2: steps, running jump over the strip from x ≤ 890 as it opens (11 f), jump off the end, door.
Ledge 1: jump the vanishing piece (11 f), drop at 912, teeth, door.
Life 2: A behind him on his last path; the door shut until A fades: he must stay alive at least as long as his last life, away from A, and then go in. Life 3 on: A behind, B head-on from
the before-last death, each on its own old lane and time; the door opens when the longer of the two has faded. Three lanes 144 apart give room; the beat teeth and the strip fix his
own times.

**Two ways at the important place.** The door: from the floor through the teeth, from ledge 2 over the landing teeth, from ledge 1 by the drop at 912 (then the teeth). Waiting for the
door: on any lane the ghosts are not on at that time; never at the spawn (A forms there), never on his own last path at his own last times.

**Wrong routes.** Hold Right: the pit (naive, ≈ 1.9 s). Reach the door at once in life 2: it is shut, and A arrives 0.5 s behind him. Repeat the last life: A is 0.5 s behind him all the way,
and any wait kills. Repeat the before-last life: B head-on at its middle. Stand at the spawn: A. Drop off ledge 2: the landing teeth.

**Why harder than it looks.** His two best attempts are in the room with him and the door waits for the longer of them: every good attempt makes the next one longer. The fake
victory of the finale: in life 2 he reaches the door and it does not open.

**The bot.** After the naive death: A = the naive run (fades at 2.4 s), B = none, the door opens at 2.7 s; the solution leaves the floor by the stairs at x 192 before A can be near it and
reaches the door at ≈ 12 s. Without ghosts the door is open from the start; the same script clears.

**VTC.** The shut door is the door's shut look; it opens as the ghost fades (a visible cause). Strip, vanishing piece, teeth: plain terrain at rest.

**Open.** The 30 s cap (question 4). Whether B should press too (proposal: no; three rules in one room are enough).

## 3. Engine parts needed (all off by default; frozen levels unchanged)

| Part | Kind | Nearest existing piece | Parameters (defaults) |
|---|---|---|---|
| `LifeRecorder` | new core piece on `Stage` | the memory-mark memory (`remembered`, `forget_memory`), `respawn_frames` | records the first Nib each physics frame from `control_returned` to `died`: feet (2 × float32), facing (int8), sprite frame (uint8), flipped (bit); `max_frames` 3600; `keep` 1 or 2 lives (ring); dropped by `Stage.restart()` (with `forget_memory`) and with the Stage instance; records only when a `ghost` trap is in the stage; never saved |
| `ghost` | new trap `traps/ghost.gd` | `echo_nib` (a second Nib look, `Player.frame_texture`), `walker` (a solid body that moves by itself) | `life` 1 / 2 (last, before last), `lag` 0.5, `speed` 1.0, `reverse` false, `touch` NONE / KILLS / SOLID, `presses` false, `hunted` false, `end` VANISH / STAY, `max_time` 60, `fade` 0.2, `alpha` 0.45; signals `appeared`, `ended`; state stays BEFORE for ever (like `echo_nib`), so suite 19's "every trap BEFORE after a death" holds; bot command `ghost_gone` (wait for `ended`) |
| `TriggerZone` option | change | `echo_nib` (every zone takes each Nib for a Nib) | a ghost body with `presses` counts as a Nib in `_fire` (`b is Player or b is GhostBody and b.is_active()`); `conditions_met` reads grounded / jump from the recording's flags |
| `ExitDoor.shut_while` | option | `moving_exit` (door disabled while it moves), `set_open` | `shut_while`: NodePaths of ghosts; `open_delay` 0.3; drawn shut, takes nobody while any named ghost is alive |
| `hunting_slab` | new trap | `falling_block` (falls, kills under it, lies as a solid step), `ball_body` FOLLOW (tracks a target's x) | `rect`, `range` (x from, x to), `follow_speed` 220, `still_time` 0.25, `drop_time` 0.4, `hunts` (a `ghost`; target = the first Nib when it is absent or ended), `shatters_on_ghost` true, `waits_for_lying` true |
| `beat`, `beat_spikes`, `collapsing_floor`, `hidden_platform` VANISH, `hidden_spikes` (`LANDED`), `moving_block` nub switches and gates (one shot, `behind_terrain`) | existing | – | as catalogued |

Suite 58 (s1 to s5) would cover: recording length and content, lag, reverse, fade, forget on Restart, no ghost in life 1, deadly / solid / pressing / hunted behaviour, the shut door, the slab's
three landings (floor, Nib, ghost), and the death → solution check with a ghost present. `touch = SOLID` and `end = STAY` are in the trap for later levels; no stage of 049 uses them.

## 4. Risks and what to probe when it is built

1. **Death → solution again (suite 19).** The check runs the naive run, lets it die, and then the solution with the naive ghost in the room. Every solution above is written so that it
   survives the naive ghost (049·1, ·5: never slower than a run on the floor before the pit; 049·2: on the stairs while the reversed ghost passes under; 049·3: the naive presses leave both
   lower gates open for the solution; 049·4: the naive run has no stops, so no slab is wasted) and clears without any ghost. Probe each with the ghost and without.
2. **The trap-state check right after control returns.** The ghost's trap state never changes (BEFORE), the recorder is not a trap, the shut door is not a trap: the check holds. A gate that the
   ghost opens after 0.5 s is TRIGGERED later, after the check.
3. **Wrong routes (suite 19) restart**, so they run without ghosts; the ghost's own wrong routes ("repeat the last life", "wait at the spawn") need a bot sequence `die → solution again`
   per stage, a new kind of route for the spec (`"after"`: a route played after another route's death, no Restart between). Proposal for the spec format.
4. **Softlock within a life (049·3, 049·4).** A spent lane (049·3, lower lane past L1) and a life whose ghost shattered both useful slabs (049·4) cannot be won in that life; both can be
   ended (the pit, or Restart). That is a life without a win, not a stage without one; the next life has a different ghost. If the owner wants no such life: 049·3 the hole in the ledge both
   ways (a 48 step), 049·4 a fourth slab.
5. **Standing at the spawn for 0.5 s dies (R49-0-8)** also with Auto Retry off: the recording starts at control return, after the tap. The bot's first command must move within 30 f.
6. **Determinism.** The replay is the recorded positions, so it is exact; the deadly hurtbox overlap is tested at the fixed step. The only new per-frame actors are the ghost and the slab,
   as `echo_nib` and `walker` are now: suite 27's "no piece processes per frame" must give them the same exemption (check how `walker` passes).
7. **Memory.** 3600 entries × 10 bytes ≈ 36 KB per life, two lives in 049·5: 72 KB. Nothing is saved.
8. **The replay and the room's clocks.** The `beat` restarts with every life, so the recorded times line up with the clock: a ghost that waited for the teeth waits in the right phase. A pause
   does not run physics: the recording has no pause in it.
9. **Human timing of 049·2.** "They meet at the middle of the last life in time" is the rule; whether the player feels it after two or three lives decides the stage. If not: lag 1.0 s there.
10. **Windows.** Every gap is 96 (11 f) or 48 (23 f); the strips and vanishing pieces are 96 (a running jump, 11 f). 049·4: stepping out from under a slab ≈ 12 f. The jumps off a ledge end
    over landing teeth (049·2, ·5) and off the vanishing end (049·1) rest on the flight of a jump that also drops 192 or 288 pt: the forward distances (≈ 170, ≈ 190, ≈ 130 pt) and the
    take-off bands (≈ 12 f) are estimates from P-S2 gravity and **must be probed first**; if a drop alone already clears the teeth, the teeth row grows by one tile. D5 floor 6 f, D6 / D7 floor 5 f:
    nothing intended is under 11 f except the slab exit.
11. **Reading on the phone.** A ghost at alpha 0.45 over Sunset Mint terrain and the dark tomb wall; check on the OPPO that it is seen at once and never taken for the live Nib (the live one
    is the one the camera and the buttons follow).
12. **049·3 at double speed.** The ghost's presses depend on its being ahead by t − 1.0 s; if the owner wants the gates to bite earlier, speed 2.0 → 2.5 or open time 2.0 → 1.5 s. The
    lower bound: the naive ghost must still leave L1 and L2 open for the solution (§049·3, the bot).

## 5. Questions for the owner

1. **One look for every ghost?** Proposal: the same transparent Nib (alpha 0.45, no tint) whether it kills, blocks, presses or is hunted; the player learns the stage's rule by touch, as with every
   lie in this game. Alternative: a faint tint per behaviour.
2. **Standing at the spawn for 0.5 s kills in 049·1, ·2 and ·5.** Keep (a quick first lesson of the level), or make the ghost harmless for its first 0.5 s?
3. **049·4:** a slab that falls on the ghost shatters (a life can run out of slabs and has to be given up), or lies as a step (easier; the ghost would then help, which the level's rule forbids)?
4. **049·5:** the door waits for the longer ghost, at most 30 s. Is 30 s acceptable as the longest wait, or should it be 20 s?
5. **Restart forgets the ghosts** (like memory marks), a death does not. Confirm; and confirm that nothing of the recording is ever saved or shown anywhere but in the room.

## 6. Built (2026-12-25, Batch 20)

Approved by the owner on 2026-12-25 and built the same day in one go (spec `tools/levels/batch20/l049.py`, suite 61, [HANDOFF_BATCH_20.md](../HANDOFF_BATCH_20.md),
[BATCH_20.md](../BATCH_20.md)). Level name **Déjà Vu**; 049·2 is **Rewind** ("The Way Back" is Level 030). What differs from the proposal, and why:

| Where | Proposal | Built | Why |
|---|---|---|---|
| every stage | 48-step stairs standing on the lane (x 192–384) | three solid steps in the left corner (96 wide, climbed leftwards), a one-way bridge onto the ledge, spawn x 380 | stairs on the lane are a wall across it: the floor lane could not be run |
| 049·1 | ledge 384–1200 | ledge 336–816 and 912–1104 (the two vanishing pieces as before) | the corner stairs take the first 336 pt |
| 049·2 | landing teeth 1056–1176 (five), pop 0.1 s | four teeth 1056–1152 that bite 24 pt further at both ends (overhang; the picture is unchanged) and are up the instant he lands (pop 0.02 s) | a run off the 192 pt edge comes down ≈ 106 pt out (the fall cap of 600 pt/s), on the last tooth, and had slid off a 0.1 s pop; the running jump (≈ 170 pt) clears them from a 40 pt band |
| 049·3 | hole 648–696, upper switch at 672 | hole 696–744, switch at 672 (zone 660–684), a ladder of three one-way rungs under the hole | the switch stood inside the hole; a spent lower lane was a box between two shut gates with no death to end it: the ladder is its way out (up to the second upper switch) |
| 049·3 | gates push, no crush | gates crush whoever stands in their line when they come back | a lower gate rising under the ledge has nowhere to push him; the upper gates rise into a roof over the ledge (nothing can sink into a 48 pt ledge with a lane under it) |
| 049·4 | drop 288 pt in 0.4 s, linear | a fall under gravity 1600 pt/s²: 288 pt in 0.6 s, the head of a standing Nib after 0.56 s | 0.4 s is less than react 0.25 s + step 0.2 s: nobody could step out of it; 0.56 s can be done |
| 049·4 | a slab waits while another lies under the spot | … or is still falling over it | two slabs that fire in the same frame would land on one spot |
| 049·4 | the slabs hunt him from the moment the ghost is gone | also while the ghost is still to come (the 0.5 s lag) nobody is hunted | otherwise a stand at the spawn in life 2 calls a slab before the ghost has appeared |
| 049·5 | ledges 48 pt thick, 144 apart; steps to ledge 2; collapsing strip | one-way lines 12 pt thick at 432 and 288; two one-way rungs (384, 336) up to ledge 2; the strip a `hidden_platform` with a look-ahead zone | 48 pt ledges leave 96 pt under them and a jump there bumps; a `collapsing_floor` piece does not look like a line |
| 049·5 | landing teeth under the end of ledge 2 | **no landing teeth**; the top lane ends over the plain floor by the door, its hazard is its strip; the middle lane ends at 912 over the beat teeth | a run off a 288 pt edge comes down ≈ 145 pt out (the fall cap), where the door stands, and a jump at the wall: with the wall at 1248 nothing could tell a drop from a jump there (tried, measured, dropped) |
| 049·1 tier | D5 | D6 | estimator D5, level curve D6; the window floor of D6 holds |

Measured (bot, fixed 60 fps; the final numbers stand in [BATCH_20.md](../BATCH_20.md)): clears ≈ 5.0 / 6.3 / 4.9 / 5.2 / 5.8 s; narrowest take-off windows ≈ 11 / 8 / 13 / 11 / 11 f; estimator D5 / D7 / D5 / D5 / D7
against declared D6 / D6 / D6 / D6 / D7 (suite 19 allows 2). Suite 19 plays every solution in life 1 and in the life after the naive death (the naive
ghost in the room); the `"after"` wrong routes (wait at the spawn, the same way with a look round) die in that life. Suite 61 measures: the ghost
appears 30 f after control and stands where the recording stands; the reversed ghost rises out of the pit; the pressing ghost fires the lower
switches at 0.5 s + half his own time; a life that pressed late (≈ 3.8 s and ≈ 8.3 s) finds L2 shut at the same pace next life and climbs out by the
ladder; a slab drops 15 f after the stop and crushes 34 f into its fall; it shatters on the ghost; two slabs never land on one spot; the door of
·5 is shut from the first frame of life 2 and opens 18 f after the last ghost; 30 s cap; two lives of 60 s hold 65 KB (ceiling 72).

Open for the owner (questions 2 and 3 of §5 remain his): the spawn stand of 0.5 s that dies in ·1, ·2, ·5 (built as proposed); shatter (built)
against lie in ·4. Everything else was built as proposed.
