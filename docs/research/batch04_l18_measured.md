# L18 measured mechanics (reference), 2026-12-18

Claude plays the reference game on the OPPO itself (owner's instructions of 2026-12-18), the same way as L16–L17.
Every attempt is a QaPlay run `l18sN_aM` (replay runs `l18r_sN`) in `~/qaplay-runs/batch04/` (not in git); the
attempt log is `batch04_attempts.jsonl`. These are notes, not a spec.

## Where L18 is in the reference

L18 is the **second door of the Part 2 map "LEVEL DEVIL-er"** (map node at screen (325, 420)). Map death counter:
621 before L18, **650 after the first pass**, 653 after the S3 replay (see the incident below). After L18 the
yellow arrow sits on the third door (screen (378, 335)), which we take as L19.

## Method and units

- Times are run ms `(ts − t0)/1e6` of the named run, ± 1 frame (frames every 33–67 ms).
- Coordinates are **play-area px** (x 0–1280 = screen x − 160, y = screen y), as for L16–L17. ± 3 px.
- **Theme**: terrain (87, 150, 117), air (153, 216, 187), grey door. As in L17 there is no "TAP TO RETRY" caption:
  after a death the HUD buttons disappear; the stage restarts by itself (≈ 2.6 s, S3) **or waits for a tap** (S4 a3:
  still waiting after 20 s). `qaplay.py` now taps that screen only when the game's own on-screen controls are drawn
  at their exact spots (see the incident).
- Nib as before: 14 × 40 standing (26 wide running), run 245 px/s, jump feet up to ≈ 94 px above take-off, ≈ 126 px
  of run between take-off and landing at the same height; **jump height does not depend on how long jump is held**,
  and **holding jump does not re-jump** on landing (S4 a4).

Common thread of L18: **pushable terrain pieces** (blocks, nubs, bars, a runaway block) that slide with low friction;
most stages turn them against the player.

---

## S1 (flat floor, two pillars, two spike pits)

Layout: floor top y 336. Pillar 1 x 184–280 and pillar 2 x 712–808, both y 240–336. Spike pits x 424–568 and
856–1000. Door x ≈ 1146 on the floor, right of pit 2. Spawn at the left.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R18-1-1 | **Pillar foot is a pushable block** | Nib walks into pillar 1 | The lower half of the pillar (y 289–334) slides right with Nib at run speed. Once fully over pit 1 it falls in and settles **flush right** (x 472–568, top level with the floor), leaving an open gap x 424–472 on the left. It slides on ≈ 11 px after Nib stops | a1, a2 |
| R18-1-2 | Same with pillar 2 / pit 2 | Nib walks into pillar 2 | Same behaviour (block 2 fills the right part of pit 2) | a3, a4 |
| R18-1-3 | **Sinking floor** before pit 2 | Nib stops on the floor left of pit 2 | ≈ 0.1 s after he stops, the floor under him sinks (≈ 50 px/s) and reveals spikes along it | a3 |

**Solution (Claude, a4):** push block 1, release when Nib's right edge reaches x ≈ 406 (he stops at ≈ 423), wait
0.9 s for the block to drop, jump onto it and on; push block 2, release at ≈ 838, wait only 0.35 s (sinking floor),
jump onto block 2, walk into the door (5.4 s). 3 deaths (a1 walked into pit 1 behind the block; a2 slide left Nib
over the open left gap; a3 sinking floor).

UNKNOWN (S1): how far the sinking floor goes if Nib keeps standing; whether pushing a block **left** is possible.

---

## S2 (slab with a bump, chasm, door pillar)

Layout: slab x 40–952, top y 336; a **bump** x 354–494 (48 tall, y 288–336) on it; chasm x 952–1096 with no bottom;
pillar x 1096–1240, top y 288, door x ≈ 1146 on it. Spawn on the left of the slab.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R18-2-1 | **Stopper + push-back** | first push of the bump (its right edge ≈ 606) | A stopper block pops up at x 711–760; bump and stopper merge and slide **left**, pushing Nib back, while a **slot** x 377–423 opens in the slab behind him (closes again ≈ 1 s later) | a1, a3 |
| R18-2-2 | Riding the merged block | Nib jumps on top while it slides back | Safe: it stops at x 423–563, the stopper is gone | a3 |
| R18-2-3 | **Chaser block** | second push, bump reaching the slab edge | No stopper this time; a block pops at x 711–760 and **runs right ≈ 300 px/s** along the slab | a4, a5 |
| — | Bump over the chasm | pushed past x 952 | It falls into the chasm (no bottom) | a4 |

**Solution (Claude, a5):** push 1.9 s and jump onto the merged block, ride the push-back (slot opens and closes
under it); walk left off it, push the bump again until its right edge is at x ≈ 906 (it overhangs the chasm and
slides on to ≈ 946–1083 while still resting on the slab), jump onto it, jump from its edge to the pillar, door at
9.2 s (the chaser arrives after Nib has left). 2 deaths (a1 slot, a4 bump into the chasm).

UNKNOWN (S2): what the chaser does at the chasm; whether jumping over the bump without pushing it can reach the
pillar (a2 stopped short of the chasm).

---

## S3 (floating pushable pieces over a void, a climb, a bar that slides away)

Layout (start): Nib (right edge ≈ 1211) on a floor ledge x 1000–1240, top y 576. Door x 90–135 on a ledge x 40–184,
top y 528. Void below everything else. Pieces (all terrain colour):

| Piece | x | y |
|---|---|---|
| step | 977–1169 | 528–576 |
| block | 760–856 | 480–528 |
| lower + upper tier (one L) | 904–1048 / 928–1120 | 432–480 / 384–432 |
| wall ledge | 1192–1240 | 336–384 |
| L piece | 1000–1144 / 928–1120 | 288–336 / 240–288 |
| top platform + top tier | 616–856 / 640–832 | 192–240 / 144–192 |
| **bar** + **stub** (separate pieces) | 232–424 / 376–424 | 384–432 / 432–480 |

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R18-3-1 | **Low-friction pushable pieces** | Nib walks into one, or lands on it with speed | The piece slides on and stops against the next piece (the step stops at the block, the upper tier at the wall ledge). A jump off a piece shoves it (a1: 23 px). Idle for 8 s: nothing moves | a1–a9, a11 |
| R18-3-2 | **Pieces creep back / erode after use** | touched | Pushed pieces creep back (top tier and the L piece ≈ 15–20 px/s, a9); after the full climb most pieces are gone, **even the untouched bar** (a10) | a9, a10 |
| R18-3-3 | **The bar shrinks and slides away** | Nib reaches the top platform (bar starts 0.07 s later) | The bar's left end moves right ≈ 18 px/s and its right end creeps left ≈ 15 px/s. It rests on the stub: once its right end is left of x 377 it **falls into the void**. Any side contact by Nib shoves it at once (a13–a15: Nib's landing or jump next to its right end pushed it off) | a12–a15 |
| — | Stub alone | — | From the stub (top 432) a running jump left falls ≈ 100 px short of the door ledge | a13, a14 |

**Solution (Claude, a16, after the replay):** push the step left to the block → onto the step → standing jump onto
the block → lip of the tiers → push the upper tier right to the wall ledge → standing jump onto the wall ledge →
jump left to the L piece's lip → push the L piece left under the top platform → onto it → standing jump onto the
top platform → onto the top tier → run left and jump from its left edge.
New tail: **release left in the air** (sync at x 418–430, row 340) so Nib lands on the **stub** at x ≈ 415, clear
of the bar; jump straight up, press left 0.12 s later (Nib is now above the bar's top), land on the **bar** at
x ≈ 346 (12.52 s), jump again at once: Nib lands on the door ledge (13.3 s), door ≈ 15 s.
First pass: 2 deaths (a1 void, a12 bar). Replay: 3 deaths (a13–a15, bar). Full route:
`~/qaplay-runs/batch04/l18s3_route_v3.txt`.

Wrong routes: jumping from the step to the block (too long, a1); running jump at the wall ledge (hits its side,
a5); slow climb (pieces creep away); landing next to the bar's right end (shoves it off the stub).

UNKNOWN (S3): what exactly removes the pieces after the climb (a10; timer or chain); whether the bar's creep starts
on the top platform landing or on the top tier touch (they are 0.1 s apart in our runs).

### Incident (2026-12-18): S3 was passed once without a clear

After `l18s3_a12` (death) a Paper.io playable ad and the in-game "AD-FREE!" offer appeared. Two `run l18s3_a13`
attempts then reported "player not ready"; when the offer had been closed with its own X the game was on **S4**,
although S3 had never been cleared. Suspected cause: `qaplay.py wait_ready` tapped (800, 450) on what it took for a
caption-less death screen (a flat HUD box), while an ad was drawn inside the game's activity. A precedent on
2026-12-11 had the same outcome (blind taps over an ad followed by a stage skip). **No Skip button or rewarded ad was
used knowingly.** Fix: the caption-less tap now also requires the game's own control outlines (orange
254, 184, 84) at three exact spots, and at least 3.5 s on the death screen. Remedy: **L18 was replayed from the map**
(S1 and S2 with the known scripts, `l18r_s1`, `l18r_s2`) and **S3 was cleared for real** (`l18s3_a16`). S4 and S5
had already been cleared for real in the first pass.

---

## S4 (four platforms with nubs, a door that runs, a floor that turns to spikes)

Layout: four platforms at top y 240: x 232–424, 472–664, 712–904 and 952–1192 (platform 4 is a dead end:
nothing happens there for 4 s, a10). Each of the first three has a **nub** 38 × 48 (x 333–371, 573–611,
813–851, y 192–240). Gaps 48 px: x 424–472, 664–712, 904–952. Below: floor x 328–1048 at top 576, left ledge
x 184–328 and right ledge x 1048–1192, both top 528. Door x 234–280 on the left ledge. Spawn on platform 1. A "Skip >>" button appeared after several deaths (never used).

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R18-4-1 | **Nubs are pushable** | Nib walks into one | It slides with him; over a gap it **falls ≈ 0.3 s later** to the floor and stays there as a 48 px stub (top 528); no spikes while Nib stays up (a10). Standing still on a nub does nothing (a8, 4 s). Landing on nub 2 and running on makes it a ride: it carries Nib off platform 2 into gap 2 and down to the spike floor (a5) | a5, a8–a10 |
| R18-4-2 | **Spike floor on the drop** | Nib drops below the platforms (any gap, or off platform 1's left end) | The whole floor x 328–1048 turns to spikes. Stubs on the floor stay safe and **widen into islands** within ≈ 0.35 s: x 357–549, 600–791, 837–1029 (gaps 28 / 51 / 46 / 20 px to the ledges and between) | a1, a11, a12 |
| R18-4-3 | **Runaway door** | Nib comes near the left ledge from below (x ≲ 430 on island 1, or falling off platform 1's left end) | The door shrinks away on the left and appears on the **right ledge** (x 1103–1137) within ≈ 0.3–0.5 s. Standing at platform 1's left edge (x 231) does not trigger it (a7) | a2, a11, a13, a7 |
| R18-4-4 | **Left ledge retracts** | ≈ 1.5 s after Nib walked off platform 1 onto it (the door had run) | It slides into the left wall; Nib falls onto the spikes | a2 |
| R18-4-5 | **Islands sink** | ≈ 4 s after the drop | Down ≈ 13 px/s to spike level (577); Nib dies when they reach it | a13 |
| — | Jumping over nub 2 | — | Lands in gap 2 (only 53 px between nub 2 and the gap) | a6 |

**Solution (Claude, a14):** walk right and push nub 1 into gap 1 (release at x ≈ 416–440), let it drop, jump gap 1;
push nub 2 into gap 2, jump it; push nub 3 into gap 3; walk back left off platform 3 into gap 2 (lands on the
nub-2 island as all islands widen and the floor turns to spikes); run left onto island 1 until x ≈ 422 (the door
runs to the right ledge), turn at once and hop the islands right (each jump synced at an island's right end on row 520,
so the syncs still fire as the islands sink), door on the right ledge at ≈ 11 s. 7 deaths in
the first pass (a1, a2, a4, a5, a6, a11, a13) plus probes. Route: `l18s4_route.txt`.

UNKNOWN (S4): whether the door also runs from the right ledge back to the left; whether the left ledge retracts
without the door having run; what is under platform 4 besides the right ledge.

---

## S5 (zig-zag maze, a runaway block, a saw wall, a low corridor, a teleport stamp)

Layout: a zig-zag maze on the right half. Spawn on the **top shelf** x 1000–1240 (top y 96) under a ceiling 48 px
above it (no room to jump), with a **nub** x 1000–1048 at its left end (Nib reappears at x ≈ 1157 after the
teleport). Shelf tops: 1 x 856–1096 (y 192), 2 x 1000–1240 (288), 3 x 808–1096 (384), bottom shelf x 856–1240 (480). Under the bottom shelf a
**corridor 48 px high** (y 528–576) on the floor (top 576), with a spike **pit** x 895–960; door x 1146–1190 at its
right end.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R18-5-1 | **Runaway block** (the top nub) | Nib walks toward it on the same level | It slides ahead of Nib at his speed and drops at the shelf's end, shelf by shelf (top → 1 → 2 → 3 → bottom shelf). It ends on the bottom shelf above the door unless driven further | a1–a3, a6 |
| R18-5-2 | **Saw wall** | ≈ 6 s after the start | A column of 4–5 spinning saws (terrain colour, full height) enters at the left edge and moves right **≈ 29 px/s, through the maze walls**; it kills anything it reaches (Nib idle on the floor at 29 s, a4; in the corridor at 38 s, a10). **After the teleport (R18-5-4) it speeds up to ≈ 80 px/s** | a4, a10, a12, a13 |
| R18-5-3 | **Low corridor** | — | No jump inside (Nib does not rise); the pit x 895–960 can only be crossed when something fills it | a5 |
| R18-5-4 | **Teleport stamp** | Nib's right edge passes x ≈ 990 in the corridor | ≈ 0.35 s later a concentric-square block grows (0.17 s) at x 1100–1140, just left of the door, and stays (pulses ± 3 px). Touching it = burst (no retry screen) and Nib reappears on the **start shelf** ≈ 0.5–0.65 s later. Afterwards the stamp is **gone** and the door is free; the block stays in the pit. Retreating does not lift it (a11). Stopping at x ≤ 980 never triggers it (a10) | a7–a12 |

**Solution (Claude, a14):** first descent with the block: left (block drops to shelf 1), right (to shelf 2), left (to
shelf 3), **hold right off shelf 3** so Nib passes over the dropped block to the right wall of the bottom shelf,
then left: the block runs ahead and drops off the bottom shelf's left end onto the floor (≈ 754–802); Nib follows and lands left of it (landing sync x 660–740); walk right: the block runs into the pit and fills it; keep running into the stamp →
teleport to the start shelf; second descent at once, turning on each landing (syncs on the landing rows), along the
corridor over the filled pit, door at ≈ 19 s just ahead of the fast saw wall. 7 deaths (a3, a4, a5, a10, a11, a12, a13; a3 after the recording) plus deaths between runs from the saw wall (it kills a Nib left idle after a recording). Route:
`l18s5_route.txt`.

Wrong routes: standing still anywhere (saw wall); jumping in the corridor; entering the corridor before the block
fills the pit; walking into the stamp expecting a death (it is the way on); a slow second descent (fast saw).

UNKNOWN (S5): whether the saw wall's start is a timer from the stage start or triggered; whether its speed-up is
caused by the teleport or by the stamp; whether the teleport counts on the map death counter.

---

## Engine notes (reuse and gaps), L18

- Reuse: PushBlock (S1 pillar feet, S2 bump, S4 nubs) with fall-into-gap; CollapsingFloor/sinking floor (S1);
  MovingExit (S4 runaway door to the other ledge); HiddenSpikes over a whole floor on a position trigger (S4);
  teleport block from L16 S1/S3 (S5 stamp, same look: concentric squares, burst, reappear).
- Gaps: **low-friction sliding pieces** that stop against each other and creep back after use (S3); a **bar resting
  on a separate stub** that shrinks and slides off (S3); **stubs that widen into islands** and later **sink** (S4);
  **ledge that retracts into the wall** (S4); **stopper + push-back** merge with a slot opening behind (S2);
  **chaser block** (S2); **runaway block** that flees ahead and drops shelf to shelf (S5); a **saw wall** that
  passes through terrain and changes speed on an event (S5); teleport destination = spawn, one-shot (S5).
