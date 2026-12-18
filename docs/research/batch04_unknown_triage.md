# Batch 04: triage of the 69 UNKNOWN rows

Decision D2 of the owner (2026-12-18). Every row of [BATCH_04_RESEARCH_REPORT.md](../BATCH_04_RESEARCH_REPORT.md) §8 is
classified here, using only the video already captured. Nothing was replayed on the reference.

| Class | Rows | Meaning |
|---|---|---|
| VERIFIED | 21 | Settled by video |
| PARTLY | 21 | Video shows part of it; the rest stays UNKNOWN and the spec uses the choice given |
| DESIGN CHOICE | 23 | Video does not settle it; the choice given does not contradict any run |
| DEFERRED | 4 | No spec needs it |

**Method.** Frames of `~/qaplay-runs/batch04` read directly (560 × 252). Positions are play px (screen x − 160), ± 3 px;
y is screen y. Times are run ms or s, ± 1 frame (33–67 ms; up to 130 ms for L20 S5). "Notes" marks a value taken from the
measured notes without a new measurement.

## Numbers the specs must use

- **L16 S5, door meets Nib (A16-5-1), `l16s5_a9`.** The door starts with Nib at x ≈ 283–310 and meets him at ≈ 24.5 s. At 24.27 s
  (Nib 243–257) the devil is 29 px behind him at head height (y 337) and 80 px at foot height (y 374). It advances ≈ 116 px/s and its
  outline swings as it turns, so the real margin is a few tenths of a second.
- **L18 S5, saw wall.** Slow ≈ 28 px/s; fast ≈ 83 px/s from Nib's first move after the teleport. The saws also grow, ≈ 150 → 220 px across.
- **L18 S5, margin in the clear (`l18s5_a14`, saw edge to Nib's left side).** 437 px at the start of the bottom shelf (15.82 s), 146 px at its
  left end (16.72 s), **6 px as Nib lands on the floor (17.15 s)**, ≈ 243 px at the door (18.63 s).
- **L18 S3.** Pieces shrink ≈ 15 px/s per end, all together; 192 px lasts ≈ 6.3 s.
- **L17 S4.** Fixed start (y 214, centres x 160 / 611 / 1091, all moving right), no ball–ball collision, no randomness.
- **L20 S2.** P3 reverses when Nib's right edge reaches its pivot (980).
- **L20 S4.** Pillar ≈ 287 px, lower nub 18 px.
- **L20 S5.** Peg slide at bar left ≈ 735–746; saw growth at bar left ≈ 574–597; steep hold 1.4 s with Nib still.

## Where the video contradicts the existing notes

1. **L17 S4 (R17-4-1):** the balls do not bounce off each other, and their phase is the same after every respawn. A fixed-time plan counted from the respawn is therefore possible.
2. **L18 S3 (R18-3-2, R18-3-3):** pieces do not creep back; they shrink from both ends.
3. **L16 S4 (R16-4-4):** the saws are not at ≈ 95 px by ≈ 12 s. The top saw's chord is 74 px at 12.4 s and reaches 95 px at ≈ 17.3 s.
4. **L18 S5 (R18-5-2, R18-5-4):** the speed-up and the stamp's removal wait for Nib's first move after the teleport.
5. **L20 S2 (R20-2-4):** the P3 reversal is not a 0.6 s timer.
6. **L16 S5 (R16-5-3):** the devil is one giant rotating toothed disc, not a slanted shape; ≈ 116 px/s, not 125.
7. **L16 S1 (R16-1-4):** the teeth do not fill the row to x 1091 at 3.52 s; the front is still at ≈ 897 at 3.72 s.
8. **L18 S4 (R18-4-4):** the left ledge also retracts when Nib is not on it (a14).
9. **L19 S5:** the a2 death is on video (8.22–8.67 s), although the notes call it unseen.
10. **L20 S5 (R20-5-4):** the steep hold is ≥ 1.4 s in a3 and a4, not 0.8–0.9 s (measured on the bar at x 1200, small drift included).

## All rows

| # | Stage | Item | Class | Evidence, and the choice for the spec |
|---|---|---|---|---|
| 1 | L16 S1 | Ceiling teeth (R16-1-4) | PARTLY | `l16s1_a5b` 3.49–3.72 s: the teeth front (≈ 850 at 3.62 s, ≈ 897 at 3.72 s, ≈ 450 px/s) trails a running Nib (≈ 1030) and never touches him. It would reach a Nib who stops. Effect of contact not seen. Choice: lethal, never catching a Nib who keeps running. |
| 2 | L16 S1 | Teleport block (R16-1-5) | DEFERRED | Reference death counter only; our game has its own rule for a teleport. |
| 3 | L16 S1 | Saw B roll start | PARTLY | Note times: B rolls 0.81 s (a1) and 0.84 s (a3) after it pops, and ≈ 0.35–0.39 s after A parks. Both delays are constant, so video cannot separate them. Choice: 0.8 s after the pop. |
| 4 | L16 S1 | Left pocket with A out | DESIGN CHOICE | Never tried. Choice: A stays lethal until it sinks. |
| 5 | L16 S2 | Pusher 1 / big shove triggers | DESIGN CHOICE | One value each. Choice: position triggers, which reproduce every run. |
| 6 | L16 S2 | Pillar (R16-2-5) | PARTLY | `l16s2_a5` rises at 9.54 s (Nib right edge 852). Nib then stays on the lip and jumps in `a5b` (3.1 s) with no second rise; same for `a4b` → `a4c` (2.3 s). Leaving the lip and coming back is untested. Choice: once per life. |
| 7 | L16 S3 | Moving square exits (R16-3-7) | PARTLY | `l16s3_a17` / `a18`: exits at x 434–460, ≈ 577–606, 723–749, ≈ 874–903 (146 px steps). Exit 3 has the same x although a17 comes out ≈ 50 ms later, but 50 ms is only 8 px. Choice: fixed points at these x values. No 5th hop seen. |
| 8 | L16 S3 | Moving square side contact | DESIGN CHOICE | Only touched from above. Choice: teleport from any side. |
| 9 | L16 S3 | Heli bouncer | VERIFIED | Does not come down: still at the top in `l16s3_a10` at 15.8 s, the end of the checked range. |
| 10 | L16 S3 | Triangle lower cells | DESIGN CHOICE | Only tops and the first cell's left side were touched (solid). Choice: solid cells. |
| 11 | L16 S4 | Column by the niche | VERIFIED | Never opens: `l16s4_a10`, button 5 pressed at 16.4 s, column x ≈ 1146–1197 still solid at 21.5 s. |
| 12 | L16 S4 | Saw growth | VERIFIED | Growth ends: top saw chord at y ≈ 309 is 95 px at 17.3 s and 94–95 px to 20.8 s (`l16s4_a10`). See contradiction 3. |
| 13 | L16 S4 | Buttons from the other side | DESIGN CHOICE | Never tried. Choice: a button works only from its own side. |
| 14 | L16 S4 | Saw start rule | VERIFIED | First input. `l16s4_a1` (input at 0.00 s): saw 1 seen at 0.53 s. `l16s4_jt` (input at 0.30 s): 0.91 s. Nothing moves before the input. |
| 15 | L16 S5 | Door return (R16-5-4) | VERIFIED | Nib's x. `l16s5_a9`: door starts at 23.1–23.3 s, Nib at x ≈ 283–310. In `a3` the devil reaches a living Nib (x ≈ 480) with the door still at rest, so neither the devil's position, its distance nor the time since the door ran sets it off. One positive run, so the threshold is ± 15 px. |
| 16 | L16 S5 | Slowdown (R16-5-1) | VERIFIED | Per bump. `l16s5_a6`: Nib walks back and forth ≈ 400 px after bump 1 and keeps ≈ 180 px/s. |
| 17 | L17 S1 | Ball dodge | DESIGN CHOICE | Never tried. Choice: lateral escape allowed, since the ball tracks x only above the bar. |
| 18 | L17 S1 | Button 2 timing | DESIGN CHOICE | Never pressed early. Choice: active as soon as it is in place. |
| 19 | L17 S2 | Giant ball | PARTLY | No damping: apex bottom y 286 at 3.5 s and again at 5.6–5.8 s (`l17s2_a3`). Side contact while high not seen. Choice: bounces for ever, lethal on contact. |
| 20 | L17 S3 | Pit tile | PARTLY | The pit stays open ≥ 5.0 s (`l17s3_a3`, 4.62 → 9.67 s). Side contact not seen. Choice: pit stays open; lethal contact. |
| 21 | L17 S4 | Ball phase | VERIFIED | Neither random nor carried over: the same path from each respawn. All three balls start at y 214, centres x 160 / 611 / 1091, moving right. `l17s4_a5` and `a7` match for 22 s at a fixed offset. Start frames differ only by how long the run waited. |
| 22 | L17 S4 | Ball–ball collisions | VERIFIED | No collision: balls pass through each other. `l17s4_a7` 11.00–11.94 s: two balls merge into a blob 103 px wide (one ball is 91–97 px) and separate with unchanged speed. Again at 13.28–14.08 s. |
| 23 | L17 S4 | Bouncing door | DESIGN CHOICE | Path is regular (notes, a4). No later catch was tried. Choice: can be caught at any landing. |
| 24 | L17 S5 | Screen edges | DESIGN CHOICE | Never tried. Choice: edges kill, as in L16 S5 and L20 S2. |
| 25 | L17 S5 | Ball from below | PARTLY | Riding a ball up is harmless (notes, a3). A ball top rising into an airborne Nib not seen. Choice: solid top, no kill. |
| 26 | L18 S1 | Sinking floor | VERIFIED | `l18s1_a3`: floor top 337 → ≈ 374 (≈ 37 px at ≈ 43 px/s); Nib dies ≈ 0.8 s after it starts. It does not matter how much further it would go. |
| 27 | L18 S1 | Push direction | PARTLY | Not for the S1 blocks. The S3 piece is pushed left 640 → 589 (`l18s3_a9` 1.95–2.22 s). Choice: one push component, both directions. |
| 28 | L18 S2 | Chaser at the chasm | PARTLY | `l18s2_a4`: at the slab edge at 5.81 s, gone by 6.21 s, during the death sequence. Fall not seen. Choice: falls into the chasm. |
| 29 | L18 S2 | Jump over the bump | PARTLY | Nib can cross the bump unpushed (a2) but the chasm is 144 px against a ≈ 126 px jump (notes). Not attempted. Choice: impossible by distance. |
| 30 | L18 S3 | Piece removal (R18-3-2) | VERIFIED | One timer. All free pieces, the bar included, start together and **shrink from both ends** at ≈ 15 px/s per end; a 192 px piece is gone in ≈ 6.3 s. `l18s3_a9` from 2.25 s, also a12, a13, a16. `a10` starts ≈ 30 s later with all of them gone. |
| 31 | L18 S3 | Bar creep start | PARTLY | `l18s3_a9`: tier touched ≈ 1.97 s, landing ≈ 2.08 s, shrink from ≈ 2.25 s. Same order in a12, a13, a16, so the cause cannot be separated. Choice: ≈ 0.15 s after the platform landing. |
| 32 | L18 S4 | Runaway door back | VERIFIED | It does not run back when Nib comes from the islands: `l18s4_a14`, door still at rest as Nib enters it at ≈ 11.0 s. |
| 33 | L18 S4 | Ledge retract | PARTLY | No retraction without the door run while Nib stays above (`a10`, to 6.0 s). `a14`: it retracts at ≈ 9.1–9.7 s with Nib on the islands. Choice: timer from the door run. |
| 34 | L18 S4 | Under platform 4 | VERIFIED | Only the right ledge, x 1048 to the wall at ≈ 1191 (`l18s4_a10` 3.0 and 6.0 s). |
| 35 | L18 S5 | Saw wall start | VERIFIED | The clock starts with play, not at stage load: at 8.9 s after the first input the saw edge is at x 139–142 in a4, a10–a14, whatever the idle time before it. First visible ≈ 5.7 s. |
| 36 | L18 S5 | Saw wall speed-up | VERIFIED | Neither stamp nor teleport alone: **Nib's first move after the teleport**. `l18s5_a7` and `a11` stand still after it for ≥ 3 s: wall stays at ≈ 28 px/s, stamp stays. `a12` moves at ≈ 16.15 s: stamp gone and saws growing in the same 0.1 s. Same in a13, a14. |
| 37 | L18 S5 | Teleport and counter | DEFERRED | Reference death counter only. |
| 38 | L19 S1 | Sliding block (R19-1-2) | DESIGN CHOICE | Never tried. Choice: pushes Nib, does not kill. |
| 39 | L19 S1 | Lower filler | DESIGN CHOICE | Only run across. Choice: sinks on a timer, so slow walking kills. |
| 40 | L19 S2 | Piece 3 stopper | PARTLY | No stopper in a8–a12 with Nib running across; nobody stood on it. Choice: no stopper. |
| 41 | L19 S2 | Floor refill | VERIFIED | No. `l19s2_a10`: 7.6 s (5.2–12.8 s) with piece 3 gone and piece 4 untouched, nothing refills. After piece 4 the floor is back in 1.87–1.94 s at x 1000 (a9, a11, a12). |
| 42 | L19 S3 | Pusher (R19-3-4) | VERIFIED | Only after the bait. Nib stands at x 603–617 from the end of a5 to the start of a6 (≈ 27 s) with no pusher. In a6 the bait column is up at 0.49 s and the pusher at 1.16 s. |
| 43 | L19 S4 | Shaft 5 alone | DESIGN CHOICE | Never skipped. Choice: shaft 5 alone raises the door fully. |
| 44 | L19 S4 | Zig-zag teeth | DESIGN CHOICE | Never touched. Choice: lethal. |
| 45 | L19 S5 | a1 death | PARTLY | a1's death is not recorded. `l19s5_a2`, same pose (x 503–517, right wall), dies between 8.22 and 8.67 s, when the wall teeth pop. Very probably the teeth. |
| 46 | L19 S5 | Saw timings | PARTLY | a4, a5 and a6 reach the block at the same time, so it starts at ≈ 13.85 s and the saw shows at ≈ 18.1–18.4 s in all three. Cannot be separated. Choice: relative to the block's trigger (saw ≈ +4.3 s). |
| 47 | L19 S5 | Left niche | DESIGN CHOICE | Never entered. Choice: pushes Nib out, no hidden kill. |
| 48 | L20 S1 | Partial door | DESIGN CHOICE | Earliest entry seen is T + 3.77 s. Choice: usable once the door body is uncovered (T + 2.62 s). |
| 49 | L20 S1 | Lid end | PARTLY | No stop or reversal up to ≈ T + 5.0 s (c02 a1 to 227.76 s; c03 to 4.06 s after the clear). Then the stage resets. Choice: keep turning. |
| 50 | L20 S1 | Airborne trigger | DESIGN CHOICE | Both visible triggers were on the ground (c02 222.75 and 234.91 s). Choice: position only, airborne included. |
| 51 | L20 S1 | Unrecorded pass (incident) | DEFERRED | Reference-app incident, not a gameplay rule. |
| 52 | L20 S1 | Counter after L20 | DEFERRED | Reference death counter only. |
| 53 | L20 S2 | P3 reversal | VERIFIED | Position: Nib's right edge at the pivot (x ≈ 972–983) in all three runs (c01 73.64, 88.96, 96.58 s). The delay varies (≈ 0.50–0.70 s) and so does the peak tilt (14.0°, 11.3°, 11.3°). |
| 54 | L20 S2 | Planks stop | PARTLY | Not up to ≈ 16 s / 168° (notes). Choice: never stop. |
| 55 | L20 S2 | Trigger order | DESIGN CHOICE | Always triggered in order. Choice: independent x triggers. |
| 56 | L20 S3 | Square idle | DESIGN CHOICE | ≤ 1.1 s idle seen. Choice: starts only when Nib crosses the centre. |
| 57 | L20 S3 | Stub length | PARTLY | Still growing at x 905 when the stage ended, 14.9 s after it started (notes). Earliest jump not tested. Choice: 16 px/s, stop at ≈ 905. |
| 58 | L20 S3 | Slide on faces | DESIGN CHOICE | Inputs were not recorded. Choice: no slide on faces; the rotation carries Nib. |
| 59 | L20 S3 | Left edge | PARTLY | S2 shows the same kill at x 0 twice, with nothing drawn (notes, d1 and d2). Choice: play-area bound. |
| 60 | L20 S3 | Plank with Nib | DESIGN CHOICE | Never on it. Choice: it carries Nib off-screen. |
| 61 | L20 S4 | Lower flip rule | PARTLY | One flip only (a3, Nib on the segment as the plug falls). In a4 Nib walks onto it after the landing (x 334–363 at 107.75 s): no flip. Choice: flip if Nib is on the segment when the plug starts to fall. |
| 62 | L20 S4 | Right flip, airborne | VERIFIED | Yes. c02 84.24 s: Nib airborne (feet y 212, floor 240), right edge 1203; the segment is turning at 84.31 s. A jump that stays at ≤ 1194 (78.96–79.09 s) does not set it off. |
| 63 | L20 S4 | Pillar back | DESIGN CHOICE | Never pushed right. Choice: no; it only moves left. |
| 64 | L20 S4 | Pillar length, lower nub height | VERIFIED | Pillar ≈ 286–289 px (c02 101.55 s: y 63–349; settled 240–529). Lower nub 18 px (y 511–529). It sinks flush when the trigger fires (seen between 105.07 and 105.34 s). |
| 65 | L20 S5 | Steep hold | PARTLY | Not a fixed time. a3 and a4 (Nib still, x ≈ 1180–1200) hold 1.40 s each; a5 (Nib at x ≈ 1080–1094, then moving right) ≈ 1.6 s. The stop before it is 0.27–0.34 s against 0.60 s. Rule not settled. Choice: fixed 1.4 s. |
| 66 | L20 S5 | Saw trigger | VERIFIED | Tied to the bar, not to Nib: growth starts with the bar's left end at 574–597 in a4 (Nib already dead) and a5. Bar position and time are equivalent (constant speed). At full size it is ≈ 23 px short of the bar's left end. |
| 67 | L20 S5 | Mid-top peg trigger | VERIFIED | Bar position: starts with the bar's left end at ≈ 735–746 in a4 (Nib x ≈ 966) and a5 (Nib x ≈ 800). |
| 68 | L20 S5 | Bar at the door | DESIGN CHOICE | The room resets after a death. Choice: it stays at its stop. |
| 69 | L20 S5 | Mid peg (640, 455) | DESIGN CHOICE | Never touched. Choice: lethal, like the other pegs. |
