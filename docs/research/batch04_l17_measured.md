# L17 measured mechanics (reference), 2026-12-18

Claude plays the reference game on the OPPO itself (owner's instruction of 2026-12-18), the same way as L16. Every
attempt is a QaPlay run `l17sN_aM` in `~/qaplay-runs/batch04/` (not in git); the attempt log is
`batch04_attempts.jsonl`. These are notes, not a spec.

## Where L17 is in the reference

The reference's Part 1 map ends with L16 (the large devil door). The outro opens the **Part 2 map
"LEVEL DEVIL-er"** (purple). L17 here is the **first door of Part 2** (map node at screen (226, 478)); after it
the yellow arrow moves to the second door (325, 420), which we take as L18. The map also shows a locked castle node
"0/10" and a death counter (602 before L17, 621 after it: L17 took 18 deaths in our log, the 19th is UNKNOWN).

## Method and units

- Times are run ms `(ts − t0)/1e6` of the named run, ± 1 frame (frames every 33–67 ms).
- Coordinates are **play-area px** (x 0–1280 = screen x − 160, y = screen y), as for L16. ± 3 px.
- **Part 2 theme**: terrain and every solid object, balls included, are green (114, 156, 34); air is mint
  (151, 229, 215); the HUD buttons are purple; the door is grey (200) with a green outline. There is **no
  "TAP TO RETRY" caption**: after a death the HUD buttons disappear and the stage restarts by itself after
  ≈ 1.5–2 s (S4 a5, a7) or on a tap. `qaplay.py` now detects that screen (`retry_screen_without_caption`).
- New closed-loop QaPlay step **`free X0 X1 Y1[,Y2..] RMIN RMAX [TIMEOUT]`**: wait until none of the rows has a
  pixel with the red value in range (a lane clear of falling balls). It runs on the phone from live frames, like
  `sync`. Needed in S4, where the ball phase differs from one attempt to the next.
- Nib as in L16: 14 × 40, run 245 px/s, jump feet +63 px, ≈ 0.47 s and ≈ 107–115 px of run in the air; slides
  ≈ 17 px after release (≈ 28 px after a landing).

Common thread of L17: **green balls** (95 px discs, the terrain colour), each stage uses them differently.

---

## S1 (one room, a bar, a ball that follows Nib, two buttons, a door that slides in)

Layout: walls x 0–40 and 1240–1280, ceiling y 0–96, floor top y 528. A wide **bar** x 89–1191, y 311–409 under the
ceiling. A **ball** (95 px, x 163–257 at the start) bobs between y 140 and 306 above the bar. Floor **button 1**
x 197–220 (y 511–523). Spawn: Nib x 1064–1079 (right side). No door at the start.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R17-1-1 | **Ball follows Nib** | always (from the start) | The ball tracks Nib's x above the bar. Once the bar is gone it **drops onto Nib if he stands still** (a2: still ≈ 3.4 s, death at 11.1 s) and crushes him in the left corner (a1: Nib went to the left wall, ≈ 6.6 s) | a1, a2 |
| R17-1-2 | **Button 1** (left) | Nib steps on it (≈ 3.5 s in a3) | The bar thins and vanishes over ≈ 6 s (the ball's floor is gone). Button 2 appears at the right wall (x 1154) and slides to x 1060–1083 | a1–a3 |
| R17-1-3 | **Button 2** (right) | Nib steps on it (≈ 7.3 s) | The **door slides in from the left wall** (8.27 s, ≈ 270 px/s) and stops at x 377–423 | a3 |
| — | Door touched | ≈ 10.4 s | Clear; the ball fell onto the door's place 0.3 s later | a3 |

**Solution (Claude, a3):** `left 3.6 s` (to button 1), `right 3.8 s` (button 2), `left 3.0 s` (into the door,
never standing still while the ball is above). 2 deaths (a1, a2).

Wrong routes: going to the left wall and waiting (ball), standing still anywhere once the bar is gone (ball).

UNKNOWN (S1): whether the ball can be dodged sideways once it falls; whether button 2 works before the bar is gone.

---

## S2 (empty room, a giant ball)

Layout: walls 0–40 / 1240–1280, floor top 528. Spawn x 106–120 (left), door x 1146–1191 (y 480–528). Nothing else
visible.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R17-2-1 | **Giant ball** (radius ≈ 596 px, centre x ≈ 642) | Nib's right edge ≈ 380 (a1 1118 ms). **Position only**: standing at spawn 6 s and stepping to x 231 does nothing (a2) | Drops from above the ceiling, accelerating to ≈ 480 px/s; lands 1.37 s after the trigger (a1 2485). At the floor only x ≈ 433–851 is under it at Nib's height (a circle: the corners and the door stay free). Then it **bounces in place**: period ≈ 2.14 s (landings a3 2549, 4689, 6828), apex bottom y ≈ 286, so Nib (y 488–528) can run under it between landings. It never moves sideways | a1–a3 |

**Solution (Claude, a3):** walk right 1.1 s (trigger at x ≈ 390, stop outside the landing zone), sync on the ball
reaching the floor (row 500), wait 0.15 s, run right 3.8 s under the rising ball to the door (5.6 s). The second
landing (≈ 2.14 s later) is behind Nib (he is past x 894). 1 death (a1: walked straight on, crushed at x ≈ 651).

UNKNOWN (S2): whether the ball ever stops bouncing (watched ≈ 7 s); whether it kills on touch from the side while
high.

---

## S3 (two rows of ball pistons, then a pit)

Layout: ceiling y 0–48, floor top y 576. Seven balls in **columns** across x 306–974 with no gap between them:
group **A** at x 306–400, 497–591, 689–783, 880–974 (start in the top row) and group **B** at x 400–494, 591–689,
786–880 (start in the bottom row). Spawn x 151–166, door x 1098–1143.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R17-3-1 | **Ball pistons** | on a clock, from the stage start (independent of Nib) | Each ball falls from the ceiling (top y 74) to the floor (bottom y 571) and bounces back up like a ball under gravity: slow near the top, fast near the floor. **Period 3.005 s**; group B is **half a period** (1.5 s) after group A. A ball is low enough to hit Nib (bottom ≥ 534) only **≈ 0.15 s** per period. Measured standing still 12 s (a2): A floor hits −0.26, 2.75, 5.76, 8.76, 11.80 s; B 1.23, 4.24, 7.24, 10.25 s | a1, a2 |
| R17-3-2 | **Pit after the pistons** (sliding floor tile) | Nib's right edge ≈ 834 (a3 4522 ms); also fires when Nib is airborne over it (a4 5139) | A floor tile slides open from x 857 to x 906 in ≈ 0.13 s (49 px wide) right after the last column; Nib walking on falls in | a3, a4 |

**Solution (Claude, a4):** sync on column A1 hitting the floor (row 560, x 340–365 play), wait 0.9 s, walk right
2.0 s to x ≈ 640, stop 0.3 s, walk on; jump at x ≈ 806 (before the pit trigger), land past the pit, door at 6.3 s.
A computed plan (period and phases above): a continuous walk works only if it starts 0.96–1.04 s after an A floor
hit; one 0.3 s stop at x ≈ 640 widens the margin to ± 0.31 s. 2 deaths (a1: walked straight on, column B3 at
2.85 s; a3: the pit).

UNKNOWN (S3): whether the pit closes again; whether a ball kills from the side when Nib stands next to a column.

---

## S4 (a low alcove, three bouncing balls, pop-up spikes, a door that bounces away)

Layout: floor top y 528, walls 0–40 / 1240–1280. The left wall overhangs down to y 480 over x 40–88: a **low
alcove** (48 px tall) where Nib spawns (x 57–71); no ball fits in it, so it is the only safe place. Three balls
(95 px). Door x 951–1000 on the floor.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R17-4-1 | **Three bouncing balls** | always | Each ball bounces on the floor (bottom y 526) up to an apex top y ≈ 157–170 and moves sideways at ≈ 107 px/s, reflecting off the walls; they also bounce off each other. Low enough to hit Nib only ≈ 0.2 s around each landing. **Their phase is not the same at each attempt** (a1–a4 start frames differ by up to ≈ 350 px), so no fixed-time plan works | a1–a10 |
| R17-4-2 | **Two pop-up spikes** (12 px, green) | Nib's right edge ≈ 386 (a1 1283 ms); not while standing still (a2) | Spikes appear at once at x 203–214 (already behind Nib) and **586–597** (ahead). a1 died on the second one, not by a ball | a1, a3 |
| R17-4-3 | **Door bounces away** | Nib's right edge ≈ 663–686 (a3/a4 ≈ 2.52 s; a8 when Nib slid to 663) | The door jumps off the floor and **bounces round the room like the balls** (≈ 107 px/s, a floor landing every ≈ 2.52 s, apex top y ≈ 206), first up-right to the right wall: landings at x ≈ 1189–1237 (launch + 2.45 s), then 909–946, 657–691, 406–440, ≈ 126–160 near the left wall (reflects), 303–337 … (a4, watched 17 s). It keeps bouncing after Nib dies until the restart | a3, a4, a8 |
| R17-4-4 | **Spike under the door** | revealed when the door leaves | A spike at x 971–983 where the door stood | a1, a3 |

**Solution (Claude, a10):** reactive, with `free` lane checks: from the alcove walk right in 0.25 s steps, each
step only when no ball is low (rows 330/400/470 free of green over Nib's lane), to x ≈ 447; then one dash
holding right: jump at right edge 530 (over the 586 spike), pass the door trigger (the door launches), jump at
right edge 935 (over the 971 spike), release at right edge ≈ 1200 next to the right wall. The door's first
landing comes down on Nib there (7.2 s). 8 deaths (a1 spike; a3, a4, a7 balls; a5, a6, a9 spike landings;
a8 door launched early by a landing slide, then late).

Wrong routes: straight walk (spike); trigger the door and go back to the alcove (a ball on the way back, a4 and
a7); stopping just short of the trigger after the spike jump (the landing slide launches the door).

UNKNOWN (S4): whether the ball phase is random or carried over from the previous attempt; exact rule of ball–ball
collisions; whether the door can be caught at later landings (not tried; likely, from its path).

---

## S5 (two ledges over a spike floor, five bouncing balls as stepping stones)

Layout: left ledge x 0–329, top y 240 (spawn x 151–166); right ledge x 951–1280, top y 240, door x 1050–1095 on it.
The gap x 329–951 has a **floor of spikes** (y ≈ 607–620). Five balls (95 px): group **A** at x 366–460, 606–700,
846–940 and group **B** at x 486–580, 726–820. The ledges reach the screen edges (no walls).

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R17-5-1 | **Bouncing stepping balls** | always (clock) | Each ball bounces vertically between an apex top y 100 and a floor bounce at bottom y ≈ 603 (just above the spikes), period ≈ 3.07 s; A and B in **opposite phase**. Ball tops are **solid**: Nib can land on one and ride it down to the bounce and up to the apex (feet ≈ 100). The sides are solid too: walking into a ball that is higher than Nib's feet stops him and he falls (a5) | a1, a3, a5 |
| — | No hidden floor | — | Walking off the left ledge drops Nib onto the spikes (a2) | a2 |

**Solution (Claude, a8):** walk to the ledge edge (x ≈ 314), sync on ball A1 reaching its floor bounce (row 595),
wait 2.2 s (A1 is now coming down below the ledge level), jump right holding 0.32 s → land on A1 and ride it. At
each apex (sync on Nib's head at row 100, armed 0.8 s after the previous hop so it never fires mid-air) jump right
holding 0.44 s (≈ +120 px, the ball spacing): the next ball is just bouncing up from the floor and Nib lands on it
on the way down: B1, A2, B2, A3; from A3's apex the hop reaches the right ledge, walk into the door (13.2 s).
5 deaths (a2 no floor; a4 0.5 s hops drift +15 px each, slid off A3's curved edge; a5 first hop too early, hit
A1's side; a6 the apex sync fired mid-hop, double hop; a7 apex sync row too high at A3). After several deaths the
HUD showed a "Skip >>" button (never used).

UNKNOWN (S5): whether the screen edges kill or wrap (no walls; not tried); whether a ball top kills when it rises
into Nib from below.

---

## Engine notes (reuse and gaps), L17

- Reuse: Hazard/CollapsingFloor (S3 pit tile, slide-open); HiddenSpikes (S4 pop-up spikes, position trigger);
  MovingExit (S1 door sliding in; S4 door launch); TriggerZone position triggers everywhere.
- Gaps: a **ball body** (disc) that is solid on top and sides and kills when it lands on Nib; ball motions:
  follow-Nib-and-drop (S1), giant drop + fixed bounce (S2), clock-driven vertical pistons with phase groups (S3),
  free bouncing with wall reflection and ball–ball collision (S4), rideable vertical bouncers (S5); a **door that
  bounces** with the same physics (S4).
