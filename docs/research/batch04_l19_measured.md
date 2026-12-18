# L19 measured mechanics (reference), 2026-12-18

Claude plays the reference game on the OPPO itself (owner's instructions of 2026-12-18), the same way as L16–L18.
Every attempt is a QaPlay run `l19sN_aM` in `~/qaplay-runs/batch04/` (not in git); the attempt log is
`batch04_attempts.jsonl`. These are notes, not a spec.

## Where L19 is in the reference

L19 is the **third door of the Part 2 map** (map node at screen (378, 335)). Map death counter 653 before L19,
**670 after** (17 deaths, matching the log: S1 0, S2 4, S3 7, S4 3, S5 3). Afterwards the arrow sits on the fourth
door (screen (448, 265)) = L20. The outro was the devil-eyes animation over the map, as after L17.

## Method and units

- Times are run ms, ± 1 frame (frames every 33–67 ms).
- Coordinates are **play-area px** (screen x − 160), y = screen y, ± 3 px.
- **Theme (new)**: inverted green: **terrain dark** (64, 138, 69), **air light** (162, 222, 131), grey door, black
  Nib. No retry caption (Part 2): the stage sometimes restarts by itself with the keys still held, which cost extra
  deaths in S3 (a1, a6: the held key walked Nib into the same trap again).
- Nib physics as in L16–L18 (run 245 px/s, jump ≈ 94 px high and ≈ 126 px long, air steering works).

Common thread of L19: **terrain that moves when Nib comes near** (rising/sinking floor pieces, columns, elevators),
and **one-shot traps that can be baited**.

---

## S1 (two corridors, two spike pits that fill and empty)

Layout: upper corridor y 96–240, x 184–1280 (Nib spawns at x ≈ 1070 on its floor, top 240); a spike pit x 568–712
in the upper floor (down to y ≈ 330); a shaft x 184–280 on the left joins the lower corridor y 432–528,
x 184–1096; a spike pit x 808–952 in the lower floor (to y ≈ 620); door x 1002–1046 on the lower floor.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R19-1-1 | **Pit filler rises** | stage start / Nib moving | The upper pit fills from below within ≈ 1.1 s (flush with the floor) | a1 0–1.1 s |
| R19-1-2 | **Filler keeps rising into a step** | Nib reaches the pit | It rises above the floor to a block ≈ 48 px high and lifts Nib, then **slides right** along the upper corridor to its right end (≈ 2.4–3.2 s), uncovering the spiked pit again | a1 1.46–3.24 s |
| R19-1-3 | **Mid-wall block drops** | Nib going down the left shaft | A block of the wall between the corridors (x ≈ 810–950) descends through the lower corridor into the lower pit and fills it flush, leaving a vertical shaft between the corridors (≈ 3.6–5.3 s) | a1 |
| R19-1-4 | **Lower filler sinks under Nib** | Nib on it near its right side (x ≈ 916–930) | It sinks back into the pit at once; Nib running at full speed just gets across | a2 2.98–3.18 s |

**Solution (Claude, a1 + a2, 0 deaths):** walk left (the filler lifts Nib over the pit), drop down the left shaft,
wait for the mid-wall block to fill the lower pit, then **run** right without stopping across the filled pit into the
door (≈ 3.35 s from the lower-left corner).

UNKNOWN (S1): what R19-1-2's sliding block does to a Nib still in the upper corridor; whether walking slowly over the
lower filler always kills.

---

## S2 (straight corridor, floor pieces that become elevators)

Layout: corridor y 336–480 (floor top 480) from x 0 to 1280; door x 1098–1142 on the floor. Three shafts in the
ceiling above x 280–328, 424–520 and 664–808 (open to the screen top). The floor under each shaft is a separate
piece; a fourth piece x 906–1098 lies just left of the door, under the solid ceiling. Spawn x ≈ 160.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R19-2-1 | **Floor piece rises into its shaft** | Nib over the piece (even in the air) | Piece 1 (280–328) rises ≈ 170 px/s up its shaft and out of the screen top, leaving a **permanent hole** to the void. Standing still 4 s anywhere does nothing; stopping at x ≈ 263 does not trigger it | a1, a2, a3 |
| R19-2-2 | Piece 2 + **stopper** | Nib's right edge reaches ≈ 430–440 | Piece 2 (424–520) rises; a 48 px stopper (520–568) to its right rises faster, so a Nib on piece 2 cannot run off and is carried up and out of the screen (death ≈ 2.8–3.8 s) | a1, a4 |
| R19-2-3 | Piece 3 | Nib ≈ 678 | Piece 3 (664–808) rises the same way (no stopper); leaves a 144 px hole | a8 |
| R19-2-4 | **Piece 4 opens its own shaft** | Nib ≈ 935–940 (also in the air) | The ceiling above 906–1098 opens and piece 4 rises ≈ 230 px/s; the wall right of the new shaft (the door's side) blocks Nib once he is lifted ≈ 104 px, so he cannot reach the door and is carried out | a9, a11 |
| R19-2-5 | **Floor refill** | piece 4 gone | ≈ 2.6 s after piece 4 rose, a floor block slides **left** from under the door (≈ 165 px/s) and refills 808–1098 | a11 (after death), a12 |

**Solution (Claude, a12):** jump over piece 1; walk until piece 2 triggers and step back at once (it rises alone);
wait ≈ 1.5 s, jump the 96 px hole; run straight across piece 3 while it rises (no stopper, Nib runs off its right
end); walk until piece 4 triggers (≈ 940) and step back; wait for it to leave and for the floor to slide back; walk
into the door (≈ 11.3 s). 4 deaths (a1, a4, a9, a11). "Skip >>" appeared, never used.

UNKNOWN (S2): whether piece 3 has a stopper that only shows when Nib stands on it; whether the floor refill also
happens without piece 4 having risen.

---

## S3 (five platforms, baited columns, a pusher, a falling edge)

Layout: five platforms, top y 384, thickness 96: x 0–232, 280–472, 520–712, 760–952, 1000–1280; gaps of 48 px over
the void. Nib spawns at x ≈ 1215 on the right; door x 42–86 on platform 1.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R19-3-1 | **Column at the far edge** | Nib jumps into the airspace of gap 4 (left of x ≈ 1000) | A 48 px column rises at the right end of platform 4 (904–952) ≈ 94 px (to y ≈ 290 = the jump apex) within ≈ 0.15 s; Nib hits its side and falls into the gap; it sinks back ≈ 0.5 s later. Jumping in place or stopping at the edge does not trigger it | a1, a2, a3 |
| R19-3-2 | **One-shot** | — | After it has risen once it never rises again: a **bait jump** (jump at the edge, steer back) followed by a real jump crosses | a4 |
| R19-3-3 | Same column at gap 3 | gap 3 airspace | Column at 664–712, same behaviour, same bait works | a5 |
| R19-3-4 | Gap 2 column + **pusher** | bait at gap 2, Nib back on platform 3 | The bait column (424–472) rises and sinks; ≈ 0.7 s after the bait a **pusher column** rises at platform 3's right part (616–664) and slides **left** ≈ 240 px/s to the edge, pushing Nib into gap 2; it stays there as a column, then sinks (≈ 1.5 s later) | a6, a7, a8 |
| R19-3-5 | **Gap 1: no column, the edge behind falls** | Nib jumps over gap 1 | No column. The left 48 px of platform 2 (280–328) drops away as Nib jumps, so a bait jump that steers back has nothing to land on | a7, a8 |

**Solution (Claude, a8):** at gaps 4 and 3: bait jump, steer back, then the real jump; at gap 2: bait jump and
**cross immediately** after landing back (before the pusher arrives); at gap 1: **jump straight** (no bait); walk
into the door (≈ 11 s). 7 deaths (a1 ×2, a2, a6 ×3, a7; four of them caused or repeated by the auto-restart with the
key held). The lesson of the stage: the bait that saves you at gaps 4–2 kills you at gap 1.

UNKNOWN (S3): whether the pusher also comes if Nib waits on platform 3 without baiting gap 2.

---

## S4 (corridor over five shafts, buttons that raise the door)

Layout: corridor y 96–192, x 40–1240; Nib spawns at x ≈ 110. Five shafts 48 px wide go down from its floor to
y ≈ 576: x 232–280, 424–472, 616–664, 808–856, 1000–1048, each with a dome **button** at the bottom. At the right
end a sixth shaft x 1144–1192 has **zig-zag teeth** on its walls (y 192–240, narrowest 18 px) and the door
(x 1151–1186) sits under a lid at its bottom, top y 391.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R19-4-1 | **Button + elevator** | Nib lands on a real button (shafts 1 and 3) | The door rises 48 px (≈ 170 px/s); then the shaft floor rises like an elevator and returns Nib to the corridor (≈ 3 s), the shaft ends filled | a1, a3 |
| R19-4-2 | **Trapdoor shaft** | Nib drops into shaft 2 | ≈ 0.25 s later its button and floor fall away to the screen bottom; Nib falls out (death ≈ 1.8 s) | a2 |
| R19-4-3 | **Saw shaft** | Nib at the bottom of shaft 4 | No door movement; ≈ 2.2 s later a spinning saw (terrain colour) appears at the shaft mouth and descends, killing Nib (≈ 3.8 s) | a4 |
| R19-4-4 | **Big button** | Nib on shaft 5's button | The door jumps to the corridor (bottom y 191) and the teeth vanish | a5 |
| R19-4-5 | **Elevator that does not stop** | shaft 5's elevator | It does not stop at the corridor: the ceiling opens above it and it carries Nib up out of the screen | a5 |

**Solution (Claude, a6):** shaft 1 button; jump over shaft 2; shaft 3 button; jump over shaft 4; shaft 5 button;
**hold right** during the elevator ride so Nib steps off the moment it reaches the corridor, into the door
(≈ 17.2 s). 3 deaths (a2, a4, a5).

UNKNOWN (S4): whether shaft 5 alone (without 1 and 3) raises the door fully; whether the teeth kill on contact.

---

## S5 (low corridors, two slow elevators, wall teeth, saws, niches)

Layout: low corridor (48 px high) y 528–576 at x 0–520, Nib spawns at x ≈ 160. A tall shaft x 376–520 rises from
it to the top corridor y 0–96 (x 376–856). Under the top corridor's right end a block x 712–856 (y 96–240) sits
over a shaft that runs down to the screen bottom; the door corridor (48 px high) y 528–576 leaves that shaft to the
right (x 856–1240), door x 1150–1190.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R19-5-1 | **Slow elevator** (left shaft) | Nib walks under the shaft | The floor under the shaft rises ≈ 40 px/s and reaches the top corridor at ≈ 12.1 s | a1, a3, a4 |
| R19-5-2 | **Saw down the left wall** | ≈ 5.4 s | A saw descends along the left wall of the shaft (lane up to x ≈ 434) and vanishes at the elevator top | a1, a3 |
| R19-5-3 | **Wall teeth** | elevator top at y ≈ 290 (≈ 8.4 s) | Teeth pop out of both shaft walls (≈ 14–17 px) at y ≈ 170–250 and kill a Nib standing against a wall. Mid-shaft (x ≈ 480) is safe from both the teeth and the saw | a3, a4 |
| R19-5-4 | **Sinking block** (right shaft) | Nib steps onto it (≈ 720) | It sinks ≈ 44 px/s (also without Nib). Starts ≈ 13.85 s | a4, a5 |
| R19-5-5 | **Saw from below** | ≈ 17.45 s | A saw rises ≈ 230 px/s from the bottom of the right shaft, passes **through** the block (≈ 19.0–19.5 s) and leaves the top ≈ 21.2 s; it kills a Nib riding the block (a4 ≈ 19.7 s) | a4, a5 |
| R19-5-6 | **Niches** | while the block sinks | Left niche x 666–712, y 142–240, open 16.95–19.0 s (closes **before** the saw passes); right niche x 856–905, y 191–288, open 18.6–21.5 s (covers the saw's pass). Each opens at about the block's top level | a5 |

**Solution (Claude, a6):** walk under the left shaft and stop mid-shaft (x ≈ 480); ride the elevator up; walk right
onto the sinking block; when the right niche opens (≈ 18.6 s, 17 px above the block) jump into it; wait for the saw
to pass; step back onto the block (≈ 21.2 s); **hold right**: Nib enters the door corridor when the block's top is at
≈ 568–576 (≈ 24.7 s), door ≈ 26.2 s. 3 deaths (a1/a2 unseen after the recording, a3 teeth, a4 saw).

Wrong routes: standing against either shaft wall (teeth, saw); riding the block (saw); hiding in the left niche
(closes before the saw passes, UNKNOWN whether it crushes or pushes out).

UNKNOWN (S5): what killed Nib after a1's recording (probably the teeth); whether the saw timings are absolute or
relative to the block's trigger.

---

## Engine notes (reuse and gaps), L19

- Reuse: MovingPlatform/elevator (S2, S4, S5), CollapsingFloor/trapdoor (S1 lower filler, S2 holes, S3 edge,
  S4 shaft 2), saws (S4, S5), buttons that move the exit (like L16 S4's niche buttons), position triggers.
- Gaps: **one-shot baitable column** at a gap's far edge (S3); **pusher column** that slides along a platform
  (S3); **floor piece that rises into a shaft and leaves a hole**, with a faster stopper (S2); **ceiling that opens
  to make a new shaft** (S2, S4); **floor block that slides in to refill a hole** (S2); **elevator that keeps going**
  through an opening ceiling (S4); **slow elevator with wall teeth that pop out** at a height (S5); **saw that passes
  through terrain** up or down a shaft (S5, as L18 S5's saw wall); **timed wall niches** that open beside a sinking
  block (S5).
