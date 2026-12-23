# Reference L33 — measured notes (Batch 08, owner's play, passive recording)

Status: **5 / 5 stages measured.** Recorded 2026-12-23, the owner played, Claude recorded passively; all five stages cleared through the door, none with Skip.
One agent measured each stage. Captures: `~/qaplay-runs/batch08/b08_l33_c01` … `c04`, on the home Mac only (not in git).
Units: screen px of the 1600 × 720 capture (± 3 px), about 33 ms between samples, play px = screen px − 160.

**The level's idea: the way back is forbidden.** A button kills the moment it goes down, whichever trap is out; being pushed the same way does nothing. What pushes, drops and lifts him is what brings him to the door.

| Stage | Forbidden | The way |
|---|---|---|
| S1 | Left | stop before the saws, stop on the hole, stand still: a pillar pushes him to the door, one jump over spikes |
| S2 | Right | a toothed wall pushes him right, one jump over spikes; a big saw before the door is only a picture |
| S3 | nothing; Jump sinks him through the floor | down through hollow slabs, from opening to opening |
| S4 | changes three times, with every floor button | button, gap, button, button, ladder, then a block pushes him |
| S5 | Left, Right and every jump after the first | one jump, then 12.5 s without a button; every danger is only a picture |

Owner's remarks (2026-12-23): "S1 S2: kiểu nếu tiến chỉ đi tiến, ấn lùi auto chết, tương tự S4 cũng thế. Màn S5 kiểu nhảy xong nếu sợ di chuyển thì sẽ auto chết luôn, nếu đứng yên tự qua luôn." Confirmed by the frames; it is the button, not the movement.

---

## S1 (one way only: the Left button kills at once; a saw stack comes, waits and goes; a hole opens for whoever stops; a pillar carries Nib to the door) — cleared by the owner (recording `b08_l33_c01`, slice `l33s1`)

Owner's play, recorded passively. Times = seconds of c01. Positions = screen px (± 3; terrain edges ± 1); play px = screen px − 160. Samples ≈ 33 ms. "Nib x" = centre of his black box.
On screen from **≈ 29.3–29.5**, first input 30.32. **15 lives, 14 deaths, 1 clear**, in the door at **127.39**. Clearing life 117.67 → 127.39 = **9.7 s**. Left through the door, not with Skip (Skip offered from life 5).
Recording holes > 0.15 s: 29.99–30.28, 40.91–41.15, 45.96–46.14, 46.17–46.32, 56.43–56.62, 61.48–61.66, 87.95–88.20, 93.37–93.57, 104.54–104.79, 109.67–110.02. Only life 5's saw start (46.32) is touched by one.

**In one breath:** Nib stands on a long upper floor; the door is right below him at the left end of a corridor. **Any press of Left kills him, everywhere.** Walking right brings two stacked saws out of the right wall; they rush to a fixed place, wait 0.79 s and go back: he must stop short of that place. Then a hole opens in the floor, late: who walks on without a stop is already past it and cannot come back. He stops, drops through, and stands still: a pillar comes from the right and **pushes him left** to the door. He only has to jump once, over spikes that rise in the way.

### Geometry (px)

| Element | screen x | play x | y | Notes |
|---|---|---|---|---|
| Room | 248–1352 | 88–1192 | open top; upper floor surface 336 | side walls all the way |
| Upper floor | 248–1352 | 88–1192 | 336–384 | 48 thick |
| Lower corridor | 248–1352 | 88–1192 | ceiling 384, floor 480 | 96 high; its floor is 48 thick (480–528), empty below |
| Spawn | centre ≈ 368 | 208 | feet 336 | exactly above the door |
| Door (real) | 344–392, centre 368 | 184–232 | 431–480 | there from the start, never moves |
| Saw stack | 89 wide; stops at centre **656** (box 611–700) | **496** (451–540) | 220 to the floor | two saws of ≈ 89 px, centres ≈ y 264 and ≈ 325 (lower one half in the floor); ≈ 116 px above the floor |
| Hole H | **968–1016** | **808–856** | whole upper floor | 48 wide |
| Pillar P | 48 wide, stops at **392–440** | 232–280 | 384–480, whole corridor | ends touching the door's right side |
| Spikes K | **632–680**, three teeth | 472–520 | 466–480 | 14 high |

```
      |  N (368)                      saws stop                                              |
y 336 |======================================(656)====================[ hole 968-1016 ]======|
y 384 |                                                                                      |<- pillar comes
      | [door 344-392][pillar stops 392-440]      ^^^ 632-680                                |   out of the wall
y 480 |======================================================================================|
```

**Nib:** usual: walk ≈ 242 px/s, jump rise 57, ≈ 0.45 s in the air. Right and Jump work normally. In the corridor the jump is cut at 54 (head at the ceiling 384).

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R33-1-1** | **Left kills** | the **Left button** goes down, Nib alive | he bursts where he is, in the same sample in which the button lights up (≤ 33 ms); he never moves left first. On the floor or in the air, on the spawn, near the saws, past the hole, down in the corridor; whichever trap is out or none | **11 of 11 presses in life**: 30.852 (air), 32.724, 36.500, 41.881, 50.468, 53.158, 55.666 (air), 62.915, 76.701, 90.935 (corridor), 100.693 (corridor) |
| R33-1-1b | … but **being moved left** does not | pillar pushes him left without a button | alive for 617 px (1001 → 384) | lives 13, 15 |
| R33-1-1c | Right, Jump, standing still, letting go: harmless | — | many starts and stops, up to 3 s standing (70.80–74.13) | all lives |
| **R33-1-2** | **Saw stack comes** | Nib x ≥ **≈ 570** (play ≈ 410), floor or air; once per life | shows at the right wall ≈ 0.05–0.07 s after he passes 573; runs left at **640 px/s** to centre 656, 1.13 s from the wall to there | 10 of 10 lives that got there. He stood at 561 for > 0.6 s (life 5), and at 553, 556 and 559 (lives 15, 10, 12): nothing. At 576 (life 9): it came |
| **R33-1-3** | **… waits and goes back** | time | stands **0.79 s** at 656, then goes right at 640 px/s and is gone in the wall. In all ≈ 3.1 s, always the same, Nib alive or dead, whatever his place | 0.787 / 0.784 / 0.788 (lives 10, 12, 15) |
| **R33-1-4** | **Saws kill** | centres nearer than ≈ 35 px | Nib at 621 and at 639: dead. Nib at **581–599: safe** the whole wait (12 px between him and the saw at 599). Too high to jump (116 against 57) | dead 47.50, 116.13; safe lives 10–13, 15 |
| **R33-1-5** | **Hole opens late** | Nib x passes **≈ 880** (play ≈ 720), then **≈ 0.61 s** | left edge fixed at 968, right edge runs to 1016 at 300 px/s, 0.16 s; stays open | starts 75.903, 89.484, 99.963, 108.567, 124.003; delay from 880: 0.596, 0.613, 0.601, 0.623, 0.607 |
| R33-1-5b | … **a walker who never stops is past it** | — | at 242 px/s he is at ≈ 1026 when it starts. Life 10 was at 1033 when it was first seen, 8 px wide, behind him. The hole is then on his **left**, where he may not go | life 10 |
| R33-1-5c | … falling in does not kill | — | falls to the corridor floor, lands feet 480 | lives 11, 12, 13, 15 |
| **R33-1-6** | **Pillar comes** | Nib **falls through the hole** (feet ≈ 376 when its edge leaves the right wall) | leaves the right wall (1352) and runs left at **320 px/s** to 392–440, 3.0 s, stops there; goes on if he is dead | hole → pillar 0.84, 0.36, 0.44, 0.36 s, but feet 373–378 each time. Not seen in life 10, which did not fall |
| **R33-1-7** | **Pillar pushes, does not kill** | contact with its left side | carries him at 320 px/s, standing or in a jump, no button held | lives 13, 15 |
| **R33-1-8** | **Spikes rise** | **1.6 s** after the pillar leaves the wall = pillar's left edge at ≈ 835 | up in ≈ 0.07–0.1 s, 14 px, stay | 1.618, 1.609, 1.613, 1.595. Not Nib: in lives 11 and 12 he was already dead |
| **R33-1-9** | Spikes kill | touch | last alive x 681 on the floor | 111.12 |
| **R33-1-10** | Door lets him out | the pillar pushes him in | last seen 384, next sample his shadow in the door; the teeth close and it sinks | 127.36 → 127.39 |
| R33-1-11 | Everything resets | death | respawn 368, 1.4–2.9 s after death | all lives |

### Attempts

| # | Alive from | Death | Killed by | How |
|---|---|---|---|---|
| 1 | 29.5 | 30.85 | Left | jump right, then Left in the air at 473 |
| 2 | 32.66 | 32.72 | Left | at once on the spawn |
| 3 | 35.23 | 36.50 | Left | jump on the spot, then Left (a test) |
| 4 | 38.00 | 41.88 | Left | small steps and jumps to 599; Left when the saws come |
| 5 | 43.72 | 47.50 | saws | stands at 621 |
| 6 | 49.13 | 50.47 | Left | runs, turns back at 656 before the saws |
| 7 | 52.79 | 53.16 | Left | at once |
| 8 | 54.60 | 55.67 | Left | in the air at 537 |
| 9 | 58.05 | 62.92 | Left | stands at 576, Left when the saws come |
| 10 | 64.32 | 76.70 | Left | waits out the saws at 584, walks on without a stop, past the hole, stops at 1159, turns back |
| 11 | 78.24 | 90.94 | Left | stops at 921, walks into the open hole, Left in the corridor towards the door |
| 12 | 93.81 | 100.69 | Left | stops at 999, the hole opens under him, Left in the corridor |
| 13 | 103.10 | 111.12 | spikes | stands still, is pushed, does not jump |
| 14 | 113.22 | 116.13 | saws | stops too far on, 639 |
| **15** | 117.67 | **cleared 127.39** | — | below |

Totals: **Left 11**, saws 2, spikes 1.

### Winning route (life 15)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 117.74–118.44 | Right | 368 → 553 | stops |
| 119.77–119.87 | Right tap | 553 → 589 | saws start (seen 119.91) |
| 119.9–122.2 | nothing | **589** | saws stand beside him 121.04–121.83 and go |
| 122.21–123.85 | Right held | 589 → 1001 | follows them; passes 880 at ≈ 123.40 |
| 123.85 | Right let go | rests at **1001** | **on** the coming hole |
| 124.00 | nothing | 1001 | hole opens under him, he falls 124.2, lands 124.55; pillar leaves the wall 124.36 |
| 124.55–126.22 | nothing | 1001 → 749 | pillar touches him 125.44 and pushes; spikes rise 125.95 |
| 126.24–126.8 | **Jump** (held; no direction) | takes off ≈ 743, lands ≈ 610 at 126.66 | over the spikes, carried by the pillar |
| to 127.36 | nothing | 610 → 384 | pushed into the door |

Jump window (calculated, one success): take-off about x 760 to 695, ≈ 0.2 s.

### The owner's remark
"If you go forward you may only go forward; pressing back means death": **confirmed**, and more exact: it is the **Left button**, not the movement (R33-1-1, 1-1b). It holds from the first moment of the life, also before he has gone forward at all (lives 2, 3, 7), and also in the corridor, where Left is the way to the door.

### Observation versus inference
- **Solid:** Left; all places, speeds and sizes; saw timetable; pillar set off by the fall, not by the hole's time; spikes not set off by Nib.
- **Hole:** place + delay is an inference. The fit is equally good (spread 27–30 ms) for 852 + 0.72 s up to 888 + 0.58 s. "Nib on top of it" is excluded (he stood at 921 and 944 when it opened).
- **Saw trigger:** between 561 and 576. The real start place of the saws is hidden in the wall.

**UNKNOWN**
- Left held down through the respawn: never happened (always let go before he stood).
- Whether anything follows for a Nib who is past the hole (stuck, or something else): life 10 lived only 0.8 s after the hole.
- Whether Right is allowed in the corridor, and whether he can be crushed (against the right wall when walking right, or between pillar and door): not tried.
- Spikes by time (1.6 s) or by the pillar's place (≈ 835): the same thing here, the pillar's speed never changes.
- Whether the saws come again if he passes 570 a second time (impossible without Left).

---

## S2 (the Right button kills; the way right is made by a wall that pushes him) — cleared by the owner (recording `b08_l33_c01`, slice `l33s2`)

Passive recording. Times = seconds of c01, samples ≈ 33 ms. Positions = screen px (± 3); **play px = screen − 160**. "Nib x" = centre of his black box.
**10 lives, 9 deaths, 1 clear.** Spawn seen 130.80, first input 131.74; in the door at **193.65**. Clearing life 174.09 → 193.65 = 19.6 s, of which most is careful waiting in the lower corridor.
**Cleared inside this slice**, through the door, not with Skip: he vanishes at the door without a burst (all deaths burst), 1.8 s before the advertisement (195.49 → c02 ≈ 11); after it the empty S2 room shows once and the next stage starts with 3 squares (c02 ≈ 14). No further chunk is needed for S2.

**In one breath:** Nib stands in an upper corridor; the hole down is at the right, the door in the lower corridor at the far left. **Pressing Right kills him on the spot, always.** Walking left, a bump jumps up in front of him, drops again when he is near, and a toothed wall shoots out of the left end and stops short of him. Its teeth go in, and then the flat wall pushes him right, all the way over the corridor; three spikes rise in the way and he must jump (Jump only). The wall stops at the edge of the hole and he falls in. Below he walks left; a big saw rolls out of the left wall and parks over the door. It looks deadly but is harmless to the one who walks on: he goes into the door behind it.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 249–1351 (89–1191) | — | closed all round |
| Upper corridor | same | 191 – floor 336 | 145 high |
| Lower corridor | same | 384 – floor 480 | 96 high |
| Slab between | — | 336–384 | 48 thick |
| Hole in the slab | **1016–1112 (856–952)** | 336–384 | 96 wide |
| Spawn | **752 (592)** | feet 336 | upper corridor |
| Door | outer ≈ 343–391, centre **367 (207)** | bottom 480 | normal look, grey inside 351–385 |
| Bump | base 497–527, centre ≈ **512 (352)** | up 20 px, later 6–7 px | trapezoid, terrain colour |
| Spikes | **872–920 (712–760)**, 3 teeth of 16 | ≈ 16 high | out of the upper floor |
| Wall (pillar) | 48 thick + 14 px teeth on its right side | whole corridor 191–336 | first stop 391–440, teeth to 454; last stop **968–1016 (808–856)** |
| Saw | visible right edge at rest 377–388, radius ≈ 85–90, centre ≈ (300, 470) = (140, 470) (estimate) | cut by ceiling and floor | covers the whole door; keeps turning |

```
 y191 ______________________________________________________________________
      |=wall=>        bump            N(spawn)     ^^^ spikes  |  hole  |    |
 y336 |================512=============752=========872-920=====1016  1112====|
 y384 |                                                                      |
      | saw+DOOR 367              <- walk left                               |
 y480 |======================================================================|
```

Nib is the usual one: walk ≈ 245–250 px/s left, jump ≈ 57 px, ≈ 0.44 s in the air, fall 600 px/s. Pushed: at the speed of the wall.

### Laws

| R-ID | Law | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R33-2-1** | **Right button = death** | the Right button goes down | he bursts in the same sample (≤ 33 ms) in which the button lights up, before any step to the right | 7 of 7 presses with a living Nib: 131.74 (752, first touch of the stage), 135.48 (535, standing before the toothed wall), 152.875 (581, lower corridor), 156.28 (712), 157.95 (752, button held while he was appearing), 159.86 (752), 166.12 (1030, just landed below). No Right press was survived |
| **R33-2-2** | Moving right is not what kills | — | the wall carries him 500 px to the right in 5 lives, with no button: alive | lives 3, 4, 8, 9, 10 |
| **R33-2-3** | Left, letting go, standing and Jump are free | — | dozens of Left taps and releases, waits up to 3.4 s, jumps on the spot: nothing | all lives |
| **R33-2-4** | **The bump jumps up** | Nib x ≤ **≈ 665 (505)**, going left, also in the air | 0 → 20 px in ≈ 0.06–0.07 s (≈ 300 px/s); 150 px in front of him | first seen at x 665, 661, 660, 660, 662, 660 (6 of 6) |
| **R33-2-5** | **The bump sinks to 6–7 px and the wall is called** | Nib x ≤ **≈ 545 (385)** *and* low (feet below ≈ y 285) | bump down within one sample; it stays 6–7 px and he passes over it without a step. The wall's teeth show at x 249 **0.10 s** later (6 of 6) | walking: 541, 545, 538, 548. In the air at x 544 and 541 nothing happened until his feet came down to ≈ 288–291 |
| **R33-2-6** | **Toothed wall, first run** | R33-2-5 | runs right at ≈ **445–450 px/s**, stops with teeth at **454 (294)**, always the same place, wherever Nib stands (507–544) | 5 full runs, 0.42 s each |
| **R33-2-7** | **Teeth go in, then it pushes** | time | stands ≈ 0.75 s (0.72–0.77), teeth gone, ≈ 0.2 s more, then runs right again: total stop **≈ 0.97 s**. 48 px thick flat wall, 445 px/s; takes Nib along on its face (his centre 7–10 px before it), alive | 139.96, 145.39, 164.08, 171.79, 176.57 |
| **R33-2-8** | **Three spikes rise in his way** | Nib pushed past x ≈ **635 (475)** (wall face ≈ 628) | up in ≈ 0.07–0.1 s, stay | 5 of 5: 140.36, 145.79, 164.52, 172.22, 176.97 |
| **R33-2-9** | **The spikes kill** | Nib on the floor at x ≈ 880 | burst | 140.93 (no jump), 172.76 (jump pressed one sample too late) |
| **R33-2-10** | **Jump works while pushed** | Jump at x **847, 854, 861 (687–701)** | normal jump; the wall still carries him; over the spikes at 57 px height | lives 4, 8, 10 |
| **R33-2-11** | **The wall stops at the hole** | place | face at 1016 = left edge of the hole; Nib hangs on at x 1028 and falls straight down to y 480, no button needed. The wall stays and closes the way back | lives 4, 8, 10 |
| **R33-2-12** | **The saw** | Nib x ≤ **≈ 604 (444)** in the lower corridor, ≈ 0.2–0.25 s before it shows | rolls out of the left wall at ≈ 300 px/s, 0.4 s, stops over the door and turns there for good | shows 152.81 (Nib at 581) and 183.88 (Nib standing at 601); twice only |
| **R33-2-13** | **The saw is only a picture** (at least when parked) | Nib walks into it | he is drawn *behind* it and enters the door: last seen x ≈ 397, overlapping the teeth, no burst | 193.62 → 193.66 |
| **R33-2-14** | Reset | death | all back, new Nib after ≈ 1.4–2.0 s | all |

**Owner's remark** ("if you go forward you may only go forward; pressing back means death"): **confirmed, and sharper**: it is the **Right button**, from the very first moment (life 1 died on the first touch), in both corridors, not a turn after having gone left. Forward = Left.

### Lives

| # | Alive from | Death | Killed by | How |
|---|---|---|---|---|
| 1 | 130.80 | 131.74 | Right | first press of the stage |
| 2 | 133.38 | 135.48 | Right | jumps, stops at 535, flees from the toothed wall |
| 3 | 136.95 | 140.93 | spikes | pushed, no jump |
| 4 | 142.33 | 152.88 | Right | jump at 847, falls, walks left in small taps to 581; the saw shows, he flees |
| 5 | 154.88 | 156.28 | Right | at 712 |
| 6 | 157.95 | ≈ 157.99 | Right | already held while appearing |
| 7 | 159.39 | 159.86 | Right | at spawn |
| 8 | 161.41 | 166.12 | Right | right after landing below |
| 9 | 168.16 | 172.76 | spikes | Jump lit at 172.79, 33 ms late |
| **10** | 174.09 | **clear 193.65** | — | below |

### Clearing life (10)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 174.23–175.06 | Left held | 752 → 538 | bump up 174.59, down 175.03 |
| 175.10 | nothing | stops at 524 | wall in 175.13, stops at 454 at 175.56, teeth in 176.33 |
| 176.57 | nothing | carried from 176.72 | spikes up 176.97 |
| 177.47–177.57 | **Jump** only | 861 → 1028 | over the spikes, wall stops at the hole |
| 178.17 | nothing | 1027, lower floor | lands |
| 179.88–183.55 | Left in taps | 1021 → 601 | the saw shows 183.88, parked ≈ 184.3 |
| 183.95–191.39 | Left in 4 short taps, long waits | 598 → 435 | nothing more happens |
| 193.49 → | Left held | 435 → ≈ 393 | into the door behind the saw |

### UNKNOWN / inference
- Does Right kill in the air or while the wall pushes? Never pressed there. Nothing suggests an exception.
- Does the raised bump kill or block? Never touched. Do the wall's teeth kill? Never touched (nearest Nib 507, teeth 454). Teeth and the lost Right button suggest yes.
- What if he stands left of 454 when the wall comes, or walks into it? Not tried.
- Does the saw kill **while rolling**? Not tried: he was ≥ 180 px away. Whether he may walk on without waiting is therefore open; parked it does nothing at x ≥ 393.
- Spikes by Nib's place or by the wall's place/time: not separable, both always move together (spikes start ≈ 0.40–0.43 s after the push starts).
- Saw by place (≈ 604) with ≈ 0.2 s, of which part may be its way hidden inside the wall. Two lives only.
- The height condition of R33-2-5 rests on two airborne crossings; a trigger box 48 px high on the floor would explain it.
- Earliest useful jump over the spikes: tried only 847–861 (good) and ≈ 885 (dead).

---

## S3 (Jump does not lift him: it drops him through whatever he stands on, one level at a time; the way to the door is down through the floors) — cleared by the owner (recording `b08_l33_c02`, slice `l33s3`)

Owner's play, recorded passively. Times are seconds of c02. Positions are screen px (capture px / 0.35; Nib ± 3 px, terrain ± 1–2 px); **play px = screen px − 160** (y is the same). Samples ≈ 33 ms apart. "Nib x" = centre of his black box, "feet" = its lower edge (the walk picture makes it wobble by up to 9 px).
Stage visible from 14.93. **16 lives, 15 deaths, 1 clear**: into the door at **153.80**. Clearing life 141.43 → 153.80 = 12.4 s (first input 142.14). Left through the door, **not** with Skip. An advertisement follows from ≈ 155.5.

**In one breath:** a corridor at the top, a pit at its left, a gap at its right, three shelves below, the door at the bottom right. Walk off the pit's left edge without jumping: a plank shoots out under him and lifts him over. In this stage **Jump makes him sink through the floor**. Terrain is hollow for him: he comes to rest first on a slab's lower edge, standing *inside* it, and with the next Jump on the top of the slab below. The first time he goes below the corridor floor (gap or jump), spikes come up on all three shelves, each row with its opening elsewhere. Inside a slab the spikes above do not touch him, so he walks inside it to below/above the next opening and jumps again. Spikes also come up on and beside the door as he drops at it.

### Geometry (screen px)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 249–1351 | corridor 49–143 | bottom of the picture 720 |
| Spawn | 416 | feet 143 | |
| Left block | 249–489 | 143 to the bottom of the picture | no lower edge in the picture: a jump here is death |
| **Pit** | 489–631 (142 wide) | open to the bottom | under the slab the open space goes on to 823 |
| **Upper slab** | 631–1211 | 143–191 | 48 thick |
| **Gap** | 1211–1351 | 143 down to shelf 1 | bait |
| Shelves 1 / 2 / 3 | 823–1351 | 240–289 / 337–383 / 431–480 | 48 thick, 48 apart, joined to the right wall |
| Bottom floor | 1017–1351 | 623 to the bottom of the picture | again no lower edge: a jump here is death |
| Door (real, the only one) | 1257–1303 | ≈ 577–623 | |
| Bump on the ceiling | 323–340 | 49–57 | never moves, never used |
| Bump on the corridor floor | 1317–1340 | 126–143 | beyond the gap; slides right into the wall in ≈ 0.1 s when the spikes come (R33-3-5) |

Places where his feet come to rest, each one Jump apart: **143 → 191 → 240 → 289 → 337 → 383 → 431 → 480 → 623** (then out of the picture).

```
y 49   ____________________________________________________________________
      |  ^bump                                                             |
y 143 |====N====|  pit   |==============================|   gap     bump   |     feet 143
y 191 |=========|        |==========upper slab==========|                  |     feet 191 (inside)
y 240 |=========|                  |/\/\/\/\/\/\/\/\[1111-1160]/\/\/\/\/\/\|     feet 240
y 289 |=========|                  |===============shelf 1=================|     feet 289 (inside)
y 337 |=========|                  |/\/\[917-971]/\/\/\/\/\/\/\/\/\/\/\/\/\|     feet 337
y 383 |=========|                  |===============shelf 2=================|     feet 383 (inside)
y 431 |=========|                  |/\/\/\/\/|/\| -> free 1014-1351        |     feet 431
y 480 |=========|                  |===============shelf 3=================|     feet 480 (inside)
y 623 |=========|                              |====bottom floor==[door]===|     feet 623
x    249       489      631        823        1017    1211       1257-1303 1351
```

**Nib here:** walks both ways at about his usual speed (≈ 245 px/s), Left and Right normal, stands still safely. Falls at up to 600 px/s, reached ≈ 0.3 s after the jump. Only Jump is different.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R33-3-1** | **Jump = sink through the floor** | Jump pressed while standing or walking, anywhere | the jump picture, feet up by at most ≈ 6 px for ≈ 0.1 s (may be only the picture), then a normal fall **through** what he stood on, down to the next resting place. Length of the press (0.07–0.30 s) makes no difference. Never one upward jump in 16 lives | every Jump on the ground, e.g. 118.22 (191 → 240), 119.53 (240 → 289), 124.51 (289 → 337), 125.38 (337 → 383), 126.94 (383 → 431), 128.38 (431 → 480), 135.84 (480 → 623) |
| **R33-3-2** | **Slabs are hollow** | feet below the top of a slab | he stands on the slab's **lower edge** with his body inside, walks there freely, stops against the inside of its ends: upper slab at x **650** (left, 106.28–107.0) and **1193** (right, 85.0–85.9, Right held); left block on its right side at x 474 (94.8). Thickness of the end wall ≈ 8–10 px | lives 8, 9, 12, 14, 15, 16 |
| **R33-3-3** | **A block without a lower edge is an endless shaft** | Jump on the left block or on the bottom floor | falls out of the picture, bursts at y 720 | left block: lives 1, 2, 3, 6, 13; bottom floor: life 15 |
| **R33-3-4** | **The plank saves whoever walks into the pit** | walking off the pit's left edge **without Jump**: seen at x 521–526, feet ≈ 151 (10 of 10 such lives) | from the left wall at y 191–203 (12 thick) its right end runs 489 → 631 at ≈ 600 px/s, 0.24 s; it is under him before he lands (feet 191). **0.50 s after it starts** it goes up 48 px in ≈ 0.33 s (≈ 145 px/s), carrying him, until flush with the corridor (143); stays | starts 31.39, 37.31, 46.70, 57.44, 64.91, 73.53, 79.66, 97.69, 114.67, 142.57; rises 31.89, 37.81, 47.20, 57.94, 65.41, 74.03, 80.16, 98.19, 115.17, 143.07 (0.499–0.504 s each, he stands, walks or, in life 10, is already falling) |
| **R33-3-4b** | … not whoever jumps into it | Jump pressed as he leaves the edge (76.82, x 513) | crosses x 521–561 and feet 146–200 like the others, **no plank** at all | 1 case, life 11 |
| **R33-3-4c** | Jump on the plank | Jump at 73.63 on the plank | sinks through it too, dies in the pit | life 10 |
| **R33-3-5** | **Spikes on all three shelves** | his feet pass ≈ **y 152–157** right of the pit, by the gap or by a jump, at any x (687, 727, 864, 893, 1157, 1234, 1241, 1247). Standing on the plank at 191 (x ≤ 623) does not do it | first the floor bump slides into the right wall, ≈ 0.07 s later all rows rise together, full in ≈ 0.07 s; teeth ≈ 16 wide, ≈ 17 high; stay for the life | 35.20, 40.65, 53.75, 59.34, 65.7, 81.57, 102.54, 115.87, 143.60 |
| **R33-3-6** | **Openings** | — | shelf 1: free **1111–1160**; shelf 2: free **917–971**; shelf 3: spikes 823–1014, free 1014–1351. The same in every life | lives 4–16 |
| **R33-3-7** | **Spikes kill from above and from the side, not from inside** | touch | drop beside the opening: dead. Standing in opening 1 (feet 240) and walking left: dead at centre x ≈ 1107–1113. Walking inside shelf 1, 2 or 3 under the rows: nothing | deaths lives 4, 5, 7, 8, 9, 12, 14; inside: 120.9–123.6, 146.6–147.5, 130.5–131.3 |
| **R33-3-8** | **Three spikes walk along shelf 3** | his feet pass ≈ y 400–410 in the drop from shelf 2 (383) to the top of shelf 3 (x 1111 and 1149) | the last three teeth of the row (966–1014) leave it and go right at **≈ 90 px/s** (constant), stop at the right wall at 1303–1351 after ≈ 3.7 s, stay. They sweep the whole free part, so nobody can wait on top | starts 127.11, 150.39. No contact seen: that they kill is inferred |
| **R33-3-9** | **Spikes at the door** | dropping from shelf 3 near the door: feet between 509 and 526 at x 1259 | three teeth on top of the door (1257–1303, up to y ≈ 560) and three on the floor right of it (1303–1351, from 623), up in ≈ 0.07 s, stay | 152.16 (life 16). **Not** when he dropped at x 1061 and walked on the floor to 1207 (life 15) |
| **R33-3-10** | **The door lets him out** | touched from the **left** on the floor | he stood at x 1259 on its left edge for 1.4 s without entering; one press of Right took him in | 153.76 → 153.80 |
| **R33-3-11** | Everything resets | death | respawn at 416, 1.1–2.5 s later: no plank, no spikes, bump back | all lives |

**No "going back kills" here:** he walked left for 2.5 s inside the upper slab (104.07–107.0), on shelves 1 and 3, and stood still for many seconds. Nothing happened.

### Attempts

| # | Alive | Died | Killed by |
|---|---|---|---|
| 1, 2 | 14.93, 18.64 | 17.24, 20.18 | Jump at the spawn (416): sinks through the left block |
| 3 | 21.97 | 25.28 | same at x 354 |
| 4 | 26.91 | 35.33 | finds the plank, walks into the gap (Right held), spikes of shelf 1 at x 1250 |
| 5 | 36.74 | 40.82 | Jump at the gap's edge, spikes of shelf 1 at 1276 |
| 6 | 42.55 | 43.69 | Jump pressed at the respawn: through the left block |
| 7 | 45.63 | 53.88 | drops slowly at the gap's edge, spikes at 1236 |
| 8 | 56.37 | 62.48 | first time inside the upper slab (Jump at 862); jumps at 1193, right of opening 1 |
| 9 | 64.04 | 71.19 | jumps at 1141 into opening 1, walks left into the row |
| 10 | 72.76 | 74.80 | Jump on the plank |
| 11 | 76.42 | 77.92 | Jump at the pit's edge: no plank |
| 12 | 79.23 | 92.96 | as life 9 (jump at 1137) |
| 13 | 94.27 | 95.69 | Jump on the left block at x 441 |
| 14 | 97.26 | 111.99 | searches the inside of the upper slab to both ends, opening 1 at 1146, walks left into the row |
| 15 | 114.10 | 139.98 | finds the second Jump in opening 1; all the way down to the bottom floor at 1061, walks to 1207, turns back, **Jump at 1167 on the bottom floor**: sinks out of the picture |
| **16** | 141.43 | **cleared 153.80** | — |

Totals: sunk through a block without a lower edge 6 (left block 5, bottom floor 1), pit 2, spikes from above 4, spikes from the side 3.

### Winning route (life 16)

| Time | Input | Nib | What happens |
|---|---|---|---|
| 142.14 | Right held to 145.44 | 416 → pit | walks off the edge; **plank 142.57**, lands on it, stopped by the slab's end at 621, **lifted from 143.07** |
| 143.47 | Jump (Right still held) | x 654 | sinks into the upper slab, feet 191; **spikes 143.60** |
| to 145.44 | Right | → 1133, stops 1144 | walks inside the slab to above opening 1 |
| 145.48 | Jump | 1144 | 191 → 240, in opening 1 |
| 146.11 | Jump | 1144 | 240 → 289, inside shelf 1 |
| 146.61–147.44 | Left | 1144 → 930 | under the row of shelf 1 to above opening 2 |
| 147.55 | Jump | 930 | 289 → 337, in opening 2 |
| 148.48 | Right, short | → 959 | |
| 149.12 | Jump | 959 | 337 → 383, inside shelf 2 |
| 149.62 | Right held | → 1091 | to above the free part of shelf 3 |
| 150.19 | Jump + Right | 1100 → ≈ 1180 | 383 → 431 on top of shelf 3; **three spikes start 150.39** |
| 150.72 | Jump + Right | 1230 → 1309 | 431 → 480, inside shelf 3, away from them |
| 151.72 | Left, short | 1309 → 1263 | to just left of the door |
| 151.93 | Jump | 1259 | 480 → 623; **door spikes 152.16**; lands at the door's left edge between nothing and the teeth on top |
| 153.76 | Right | 1259 | into the door, 153.80 |

Eight Jumps, all downwards. Life 15 used the same seven stops at x 1141, 947, 1111, 1241 and 1061.

### Observation versus inference, UNKNOWN

- **Solid:** Jump sinks him; resting places; places of openings; plank and its 0.50 s; spikes by depth and not by time or x; the six deaths in blocks without a lower edge.
- **UNKNOWN — the law behind R33-3-1:** candidates: (a) Jump switches off the floor he stands on until he has left it, and terrain is only its outline; (b) every slab has two built-in one-way floors. The frames look the same; for a rebuild the list of resting places is enough.
- **UNKNOWN — why no plank in life 11:** (a) the plank asks for a fall without Jump, (b) the trigger is on the edge and does not see him in the jump state. One case only.
- **UNKNOWN — left limit of the trigger of R33-3-5:** somewhere right of 623 and up to 687 (in life 9 it fired at x ≈ 644, feet 157).
- **UNKNOWN — trigger of the door spikes:** an area near the door whose left limit lies right of 1061 (drop) and right of 1207 (walking on the floor). Whether walking on from 1207 would bring them, and whether the way along the floor is safe, was not played.
- **UNKNOWN — the two bumps:** the floor bump goes with the spikes; the ceiling bump does nothing. Nobody touched either.
- **Not tried:** touching the walking spikes; standing in the free part of shelf 3 until they arrive; the open left ends of the shelves; dropping on the door's top.

---

## S4 (one direction button kills, and every floor button swaps which one; at the end a block pushes him the forbidden way into the door) — cleared by the owner (recording `b08_l33_c02` 203–240 s = slice `l33s4a`, `b08_l33_c03` 0–94 s = slice `l33s4b`)

Passive recording. Times = seconds of the chunk, prefixed **a** (c02) or **b** (c03); samples ≈ 33 ms. Positions = screen px (± 3); **play px = screen − 160**. "Nib x" = centre of his black box, feet = its lower edge (running and jump pictures draw it ≈ 9 px higher than the true floor contact).
Stage visible from a203.84. **15 lives, 14 deaths, 1 clear** at **b92.91**. Clearing life b76.43 → b92.91 = 16.5 s (first input b77.14). Left through the door, **not** with Skip (advertisement from ≈ b94.45). Life 6 runs over the change of chunk.

**In one breath:** one long slab in the open air, the door near its right end, Nib left of it. **Right kills on the spot.** So he walks left, away from the door; a button jumps up in front of him. Pressed, it opens a gap behind him, and from now on **Left (and Jump) kills**, Right is free. He walks right and falls through the gap; a second slab appears under him, with a button at each end and a ladder of thin planks at the right. The right button swaps again (**Right kills**), so he must go all the way back left to the left button, which swaps a last time (**Left kills**, Jump is free). Right again over the slab, up the ladder with Jump only. On top the door is to the left, where he may not go: he stands still, a block comes out of the slab beside him, rises and **pushes him left into the door**.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Room | open at both sides and below | ceiling strip 0–49 | falling = death at the bottom of the picture |
| Upper slab | 343–1257 (183–1097) | 143–191 | whole at first |
| Gap | **583–631 (423–471)** | 143–191 | 48 wide, only after button 1 |
| Spawn | **803–807 (≈ 645)** | feet 143 | |
| Door (real, only one) | outer 1017–1063, centre **1040 (880)** | ≈ 95–143 | |
| Button 1 | centre **368 (208)**, 26 wide, base 31 | 17–20 high, pressed 6 | on the upper slab |
| Lower slab | 440–1257 (280–1097) | 289–337 | appears whole, with button 2 and ladder |
| Button 2 | centre **464 (304)** | as button 1 | left end of the lower slab |
| Button 3 | centre **1136 (976)** | as button 1 | right part of the lower slab |
| Ladder | **1260–1300 (1100–1140)**, 3 dashes of 11 px, 3 px apart | tops **143, 191, 240, 289, 337**, 6 thick | five one-way planks: he jumps through them from below and stands on them. **Not spikes**: harmless |
| Block | 48 × 48 | see R33-4-9 | hidden in the right end of the upper slab |

```
y 49  ceiling ______________________________________________________________
                                       N spawn 805      [door 1040]   <=push=[block]
y 143   (B1)====|  gap  |==============================================| ---    143
y 191   ========|583-631|==============================================| ---    191
                                                                         ---    240
y 289         (B2)========================================(B3)=========| ---    289
y 337         =========================================================| ---    337
x     343 368 440 464                                      1136      1257 1260-1300
```

Nib is the usual one: ≈ 245 px/s both ways, jump ≈ 57 px, fall 600 px/s; one jump = one plank (48 px).

### Which button kills (the heart of the stage)

| Phase | From | Left | Right | Jump | Evidence |
|---|---|---|---|---|---|
| **P1** | spawn | free | **kills** | never pressed | Right dead: a204.71 (x 803), a212.94 (701), b5.49 (803), b58.79 (807) = 4 of 4 |
| **P2** | button 1 pressed | **kills** | free | **kills** | Left dead: a210.14 (421, upper slab), a225.98 (607, lower), b57.10 (621, lower) = 3 of 3. Right alive: 11 of 11 first presses, from 0.17 s after button 1. Jump dead: a217.96 (584, at the gap's edge), b31.36 (1079, lower slab) = 2 of 2, both while Right was held |
| **P3** | button 3 pressed | free | **kills** | free | Right dead: b22.95 (1076), and b12.71 (below). Left alive: a234.90, b21.95, b39.74, b65.34, b82.22. Jump alive: b20.95 (alone), b41.55 (with Left held) |
| **P4** | button 2 pressed | **kills** | free | free | Left dead: b49.95 (1304), b72.66 (1279), both on the top plank = 2 of 2. Right alive: a237.87, b2.12, b42.69, b46.75, b47.04, b68.05, b84.86. Jump alive: all 16 presses |

### Laws

| R-ID | Law | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R33-4-1** | **The forbidden button kills when it goes down** | finger down on it | he bursts in the same sample (≤ 33 ms) in which it lights up, before any step | 12 of 12 presses in the table (10 direction, 2 Jump) |
| **R33-4-2** | **Buttons swap it, not the place, not his first step** | button 1, 3, 2 in this order | table above. Passing a pressed button again changes nothing (B3 passed again in P4, 4 lives) | all lives |
| **R33-4-3** | **A finger already down is spared for a while** | the held button becomes the forbidden one | Left still held after B1 up to ≈ 0.13 s, Left after B2 up to ≈ 0.06 s, Right after B3 **0.33–0.37 s** (b19.88–20.24, x 1187): alive. Right held **0.53 s** after B3: **dead** (b12.175 → b12.71, last alive at x 1224) | one death only; see UNKNOWN |
| **R33-4-4** | **Button 1 jumps up in front of him** | Nib x ≤ **≈ 570 (410)** going left | 0 → 17 px in ≈ 0.07 s, ≈ 200 px ahead | first seen at x 566–570, 10 of 10 lives (an 11th, life 10, falls in a 0.28 s hole of the recording) |
| **R33-4-5** | **Button 1 pressed: the gap opens** | touch, Nib x ≈ **400 (240)** | button down to 6 px; one sample later the gap starts at its right edge 631 and grows left to 583, 300 px/s, 0.16 s. Stays | 11 of 11 lives that got there |
| **R33-4-6** | **The lower slab appears** | he falls in the gap: feet between ≈ 180 and 189 | slab, button 2 (already up) and all five planks there **at once** in one sample, no movement. He lands at y 289 | 9 of 9, x 607–623 |
| **R33-4-7** | **Button 3 jumps up** | Nib x ≥ **≈ 887 (727)** on the lower slab going right | 0 → 17–20 px, ≈ 0.07 s, 250 px ahead | 887, 890 × 6 (7 of 7) |
| **R33-4-8** | **Buttons 3 and 2 pressed** | touch: B3 at Nib x ≈ **1100 (940)** going right; B2 at ≈ **496 (336)** going left | go down to 6 px, nothing else moves; only the forbidden button changes. No step, no block: he walks over them | B3 6 lives, B2 4 lives |
| **R33-4-9** | **The block** | **≈ 0.7 s after he lands on the top plank** (0.73, 0.74, ≈ 0.77) | (1) slides right out of the slab's end at slab height, **600 px/s**, 0.16 s, to 1303–1351, y 143–191; harmless, passes under his feet; (2) stands 0.60 s; (3) up 48 px to y 97–143 at ≈ 600 px/s (starts 0.75 s after the slide started); (4) stands ≈ 0.43 s; (5) **left at 150 px/s** (starts 1.23 s after the slide started), stops at 1063–1111, against the door | starts b49.55, b73.32, b90.09; ups b50.29, b74.06, b90.83; pushes b50.78, b74.55, b91.32. Runs on when he is dead |
| **R33-4-10** | **The push is safe and leads into the door** | touch of the block from its left | carries him from x 1293 to 1064 without any button; pushed left while Left is forbidden: alive | life 15 |
| **R33-4-11** | **The door lets him out** | centre ≈ 1061–1064, from the right | his shadow stands in the door, teeth close, the door sinks (gone ≈ b93.6) | b92.88 → b92.91 |
| **R33-4-12** | Beside the ladder is nothing | Right on a plank until x 1321 | falls past everything, bursts at the bottom | life 6. x 1304 and 1310 still stand |
| **R33-4-13** | Reset | death | slab whole, no lower slab, no ladder, P1 again; new Nib after ≈ 1.2–3.7 s | all |

**Owner's remark** ("if you go forward you may only go forward, back means death; S4 the same"): **right in spirit, with a correction**: it is again the *button*, from the first moment; but here it is **not always the same one**. It changes three times, at each floor button: Right → Left → Right → Left. "Back" is always the way he has just come from, and in P2 Jump kills too.

### Lives

| # | Alive from | Death | Phase | Killed by |
|---|---|---|---|---|
| 1 | a203.94 | a204.71 | P1 | Right, first press |
| 2 | a206.39 | a210.14 | P2 | Left at 421, after button 1 |
| 3 | a211.61 | a212.94 | P1 | Right at 701 |
| 4 | a214.51 | a217.96 | P2 | Jump (Right held) at the gap's edge: wanted to jump over it |
| 5 | a221.63 | a225.98 | P2 | Left at 607 just after landing below |
| 6 | a227.88 | b3.27 | P4 | falls off the right side of plank 2 (Right 0.1 s, slides to 1321) |
| 7 | b5.36 | b5.49 | P1 | Right |
| 8 | b7.28 | b12.71 | P3 | Right still held 0.53 s after button 3 |
| 9 | b14.55 | b22.95 | P3 | Right at 1076 after going back over button 3 |
| 10 | b26.33 | b31.36 | P2 | Jump (Right held) in front of button 3 |
| 11 | b34.65 | b49.95 | P4 | Left on the top plank, towards the door |
| 12 | b53.59 | b57.10 | P2 | Left at 621 on the lower slab |
| 13 | b58.72 | b58.79 | P1 | Right |
| 14 | b60.16 | b72.66 | P4 | Left on the top plank |
| **15** | b76.43 | **clear b92.91** | — | — |

Totals: Right 6 (one of them held), Left 5, Jump 2, fall 1.

### Clearing life (15)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| b77.14–78.80 | Left held | 807 → 396 | button 1 up b78.11, pressed b78.77 |
| b78.80 | nothing | stops 384 | gap b78.81–78.94 |
| b79.01–82.08 | **Right** held | 384 → 1101 | falls in at ≈ 600, lower slab b80.08, lands ≈ b80.25, button 3 up b81.21 |
| b82.08 | lets go **in time** | 1104 | button 3 pressed b82.12 |
| b82.22–84.72 | **Left** held | 1107 → 493 | button 2 pressed b84.72, lets go |
| b84.86–88.13 | **Right** held | 484 → 1281 | over button 3, onto plank y 289 |
| b88.17–89.13 | **Jump** × 5, nothing else (3 jumps from planks, 2 presses in the air) | 1291 | 289 → 240 → 191 → 143, top b89.37 |
| b89.37–91.34 | **nothing** | 1293 | slide b90.09, up b90.83, push from b91.32 |
| b91.34–92.88 | **nothing** | 1293 → 1064 | carried into the door |

### UNKNOWN / inference
- **R33-4-3, death b12.71 (life 8):** Right never went off, no hazard is visible and he was still ≈ 20 px from the planks. Candidates: (a) a grace time of about **0.5 s** after a swap, then the forbidden button also kills when merely held (fits every life: longest survived 0.37 s, death 0.53 s); (b) in P3 the place x ≳ 1230 kills. (a) is simpler; one case only.
- **Jump in P2:** both deaths happened with Right held. So "Jump kills" or "a second button kills" (Jump with Left held is fine in P3). Not tried alone. Jump in P1 never pressed.
- The *old* forbidden button is free again ≤ 0.17 s after the floor button (never tried sooner). How soon a *new press* of the newly forbidden one kills is known only from ≈ 1.5 s on (life 2).
- Is the block set off by standing on the top plank, or by height plus time? Always the same in 3 lives (x 1279, 1293, 1304).
- **Would the rising block hurt or lift him?** He never stood over x 1303–1351 with more than an edge. At x 1304 (life 11) he was already dead when it rose. Not seen: the "block that lifts him" of the overview; it rises *beside* him.
- Whether jumping over the gap in P2 would lead anywhere: not possible to test, Jump kills. The slab right of the gap leads straight to the door.
- What happens if he stands right of the block or lets the push run without him: not tried.

---

## S5 (one jump starts a clockwork; after it every button kills, and everything that looks deadly only carries him) — cleared by the owner (recording `b08_l33_c03`, slice `l33s5`)

Passive recording. Times = seconds of c03, samples ≈ 33 ms; **T+ = seconds after the take-off of the first jump** (clearing life: T0 = 176.65 ± 0.02). Positions = screen px (± 3); **play px = screen − 160**. "Nib x" = centre of his black box.
**6 lives, 5 deaths, 1 clear.** Room visible from ≈ 163.0, first input 164.65; in the door at **189.25**. Clearing life 176.45 → 189.25; from the jump to the door **12.6 s**, with one short press of Jump (≈ 0.1 s) and nothing else.
Cleared through the door, not with Skip (on offer): his shadow stands in the door, it closes 189.75–189.92; the advertisement follows at ≈ 190.76.
Recording holes in the clearing life: 180.861–181.095 (all at rest before and after) and 188.230–188.480 (same). No event lies in one.

**In one breath:** Nib stands on the middle one of three platforms; the door is on the top one, out of reach. **Left and Right kill at once, even before anything has happened; Jump works once, a second Jump kills.** The one jump starts a fixed show: a toothed block pushes him off the platform at the left, he drops among spikes, a big saw pushes him back right over the lower platform and through a long row of spikes, he drops onto a spiked ledge, the ledge lifts him to the top, and at last the door itself drives over to him. All teeth, spikes and the saw touch him and do nothing.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Room | walls 304–1304 (144–1144) | — | open below: no floor under the lower platform |
| Top platform | 440–1160 (280–1000) | 191–240 | 48 thick |
| Middle platform | same | 336–384 | |
| Lower platform | same; grows to **392 (232)** at the left | 480–528 | |
| Spawn | **800 (640)** | feet 336 | middle platform, under the bump and the door |
| Door | outer ≈ 776–824, centre **800 (640)**, goes to **1232 (1072)** | bottom 191, top ≈ 146 | normal look |
| Bump under the top platform | 785–814 | 240 → 257 (17 low), then 240 → 245 | only makes the low ceiling; it draws in as he jumps |
| Block | body 48 × 48, y 288–336; 3 teeth of ≈ 14 px on its **left** side | | places 1112–1160 → 488–536 → 440–488 |
| Short spikes | 392–440 (232–280), 3 teeth of 16 | ≈ 15 high on y 480 | on the grown piece |
| Long spikes | **824–1160 (664–1000)**, 21 teeth of 16 | ≈ 15 high on y 480 | |
| Saw | visible radius ≈ 75–80, centre y ≈ 460 | fills the space between middle and lower platform | |
| Ledge | **1160–1304 (1000–1144)**, 144 × 48 | top 576 → 191 | 9 teeth of 16, later drawn in |

```
 y191            =============[DOOR 800]===============           door drives -> 1232
      304 |      440              bump               1160  ledge up ^   | 1304
 y336 |          =[block <= pushes]==N 800==========[block rises]        |
      |     falls v                                                  ^   |
 y480 |       ^^^=========  saw pushes ->  ^^^^^^^^^^^^^^  falls v   |   |
 y576 |      392-440                       824 ...... 1160  ^^^^ledge^^^^ |
```

### Laws

| R-ID | Law | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R33-5-1** | **Left and Right buttons kill** | the button goes down | burst in the same or the next sample (≤ 36 ms); at most ≈ 5 px of a step | 4 of 4: Right 168.496 (standing, 0.2 s after landing), Left 170.288 (**in the air**, top of the first jump), Left 172.055 and Right 173.843 (**before any jump**, 0.33 and 0.17–0.2 s after appearing) |
| **R33-5-2** | **The first Jump is free, the second kills** | Jump goes down again | gone in the sample in which the button lights | first jump: 4 of 4 alive (164.65, 167.90, 170.09, 176.65); second: 165.722, standing, 0.68 s after landing (one case) |
| **R33-5-3** | Doing nothing and letting go are free | — | 1.6 s standing before the first jump: nothing moves, nothing kills | life 1; the whole ride of life 6 |
| **R33-5-4** | **The bump draws in** | the first jump | 17 → 5 px within one sample, when his head is still ≥ 23 px below it; so by the jump, not by a touch. He then jumps his usual ≈ 55–57 px, head just touching | 4 of 4 |
| **R33-5-5** | **The jump starts a clock** | the first jump | block starts up at T+ **1.52 / 1.52 / 1.50** | lives 1, 2 (both dead by then) and 6: time, not Nib's place, at least for this first piece |
| **R33-5-6** | **Block, teeth, spikes and saw do not hurt him** | — | he stands *in* the block's teeth for ≈ 2 s, on a short spike, in the saw's rim for 1.65 s, is dragged through 21 spikes and lands on a ledge tooth: no harm | life 6 |
| **R33-5-7** | Reset | death | all back, a tap on Jump or a direction during the death picture brings him back ≈ 0.35–0.45 s later, else he waits | all 5 deaths; tap 174.61 came too early (0.77 s after the death) |

**Owner's remark** ("once you have jumped, if you get scared and move you die; stand still and you get through by yourself"): **confirmed, and sharper**: Left/Right kill from the very start, not only after the jump; after the jump a second Jump kills too. Being pushed, dropped and lifted is harmless. As in S1/S2 the **button** kills, not the movement.

### Timetable after the first jump (life 6; Nib touches nothing)

| T+ (s) | c03 | What moves | Nib |
|---|---|---|---|
| 0.00 | 176.65 | Jump pressed; the bump draws in | up from (800, 336) |
| 0.40 | 177.05 | — | lands, same place |
| **1.50–1.67** | 178.15 | **Block** rises out of the right end of the middle platform, 1112–1160, 0 → 48 px, 300 px/s, teeth to the left | stands at 800 |
| **2.50** | 179.15 | Block runs left, **375 px/s** | stands |
| ≈ 3.30 | 179.95 | tooth tips reach his side (x 808), go through him; the flat face behind takes him | pushed at 375 px/s, centre ≈ 11 px before the face |
| **≈ 4.17** | 180.82 | Block stops, body 488–536 | stands at **478 (318)**, on the platform |
| **5.00** | 181.65 | Block kicks left **48 px at 600 px/s** (0.08 s), body 440–488, stays there. **At the same moment** the lower platform grows left 440 → 392, 300 px/s, done T+ 5.16 | thrown off: 478 → **430 (270)**, falls straight |
| 5.33–5.38 | 181.98 | **three short spikes** come up on 392–440 | in the air, feet ≈ 390 (90 px above them) |
| 5.50 | 182.15 | — | lands at y 480, x 430, on the third tooth: alive |
| **≈ 6.32** | 182.97 | **Saw** comes out of the left wall (x 304), right at **450 px/s** | stands |
| ≈ 6.64 | 183.29 | saw takes him when its centre is 60 px behind his; he is drawn inside its rim (≈ 15–20 px) | pushed right at 450 px/s |
| **7.06–7.12** | 183.71 | **21 long spikes** come up on 824–1160 | at x 624, 200 px before them |
| 7.52–8.27 | 184.17 | — | dragged through all the spikes, feet at 480 |
| **8.05–8.52** | 184.70 | **Ledge** slides out of the right wall, top 576, spikes on it, 300 px/s, left edge 1304 → 1160 | at x 1062 when it starts |
| 8.29 | 184.94 | saw runs on to centre ≈ 1135, stops ≈ 8.34 | leaves the platform (x ≈ 1172), falls at **1198 (1038)** |
| 8.60 | 185.25 | — | lands on the ledge, y 576, in the middle of the third tooth; the ledge has been complete for ≈ 0.08 s |
| **8.72–8.82** | 185.37 | saw goes **back left 47 px** (centre ≈ 1088), turns there for good; the way up is free | stands |
| **9.52** | 186.17 | **Ledge rises, 375 px/s**; its spikes draw in T+ ≈ 9.6–9.9 | lifted |
| **10.56** | 187.21 | Ledge stops flush with the top platform (191) | stands at 1198 |
| **≈ 11.95** | 188.60 | **Door** drives right along the platform, **600 px/s** | stands |
| **12.60** | 189.25 | door (centre ≈ 1190) takes him in; it goes on to **1232 (1072)**, stops 12.67 | in the door |
| 13.1–13.27 | 189.75 | door closes and sinks | cleared |

Round numbers that fit within ± 0.05 s: 1.5 rise, 2.5 run, 5.0 kick, 9.5 lift, 12.0 door.
**How near everything passes:** nothing misses him: block, short spikes, saw, long spikes and ledge all overlap his picture. The only real margins are the timings of the ground: grown piece complete 0.34 s before he lands, ledge complete 0.08 s before.

### Lives

| # | Alive from | First jump | Death | Killed by |
|---|---|---|---|---|
| 1 | ≈ 163.0 | 164.65 | 165.72 | **Jump again**, standing, before the block shows |
| 2 | 167.26 | 167.90 | 168.50 | **Right**, 0.2 s after landing |
| 3 | 169.82 | 170.09 | 170.29 | **Left**, in the air |
| 4 | 171.72 | none | 172.06 | **Left**, first touch |
| 5 | 173.64 | none | 173.84 | **Right**, first touch |
| **6** | 176.45 | 176.65 | **clear 189.25** | — |

### UNKNOWN / inference
- **Buttons during the ride were never pressed.** Whether they kill while he is pushed, falls or is lifted is not seen; the owner's remark and R33-5-1 (also in the air) suggest yes.
- Does a second Jump kill in the air? Only tried standing. One case in all.
- Clock or places: only one full ride, always from the same x. The block's rise is time (3 lives, 2 of them dead). The later pieces may be one timeline or triggered by Nib's place (long spikes at x ≈ 624, ledge at ≈ 1062, saw's return after he lands); a Nib who does nothing cannot show a difference.
- Clock from the take-off or from the landing (0.40 s later): not separable. Life 3 (dead in the air) was reset ≈ 0.15 s before the block was due.
- Are the spikes and the saw real killers for one who comes otherwise (by walking)? Not reachable: walking kills first.
- When the saw starts behind the wall: not visible; only its coming out at T+ 6.32.
- What happens to one who never jumps: 1.6 s seen, nothing.

---

