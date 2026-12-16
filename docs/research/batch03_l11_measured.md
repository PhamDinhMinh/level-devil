# L11 measured mechanics (reference, saw-blade theme), 2026-12-16

Offline measurement of the L11 recordings. It checks and corrects `batch03_field_notes.md` §L11. It is not a spec.

## Method and units

- Sources: `owner_rec1` (owner, S3/S4/S5, then a replay of S1/S2/S3/S4) and Claude's scripted runs `l11s1_a1..a7`,
  `l11s2_a1..a10` and `l11s3_a1`. Times are run ms: `(ts − t0)/1e6`. `own@T` means owner_rec1 at T ms.
- Tracker (throwaway, scratchpad): R channel per frame. Nib = R < 45. Brown (terrain and saws) = R 60–180. A moving
  blob is brown minus a per-stage static background, taken as the brown pixels present in ≥ 60 % of the frames sampled
  from that stage's window. Bounding boxes are in play-area px (x 0–1280, y 0–720, screen x − 160).
- Resolution: one capture px is 2.86 play-area px, so every coordinate is ± 3 px. Frame spacing is 33 ms (owner_rec1
  and most runs) to 67 ms (the slower runs), so times are ± 1 frame.
- Masked areas: the HUD rows y < 86 for the Nib search, and the control strip y > 586 (buttons drawn over the scene).
- "Half disc" means a disc whose centre sits on a surface, so only half shows. Sizes give the full diameter D.

## Nib (all stages)

| Quantity | Measured | Source |
|---|---|---|
| Standing bounding box | 14 × 40 px (running pose 20–29 × 34, airborne 26 × 31) | every run |
| Scale to our engine | collider 24 × 36 units vs 40 px tall → **0.90 units per ref px** (by height). The ref Nib is narrower (14 px ≈ 12.6 units) | |
| Run speed | 245–247 px/s | l11s1_a7 3718–4184; own@203519–205923 |
| Jump (hold 250 ms and 350 ms) | feet rise 63 px (feet 480 → 417), airborne ≈ 470 ms, ≈ 120–130 px horizontal while running. 250 ms and 350 ms holds gave the same height | s1_a2, s1_a7, s2_a2 |
| Death | death flash of about 0.5 s, then TAP TO RETRY; respawn at the stage start | |

Death state: in every stage all saws return to their start state after a respawn (S1, S2, S4, S5 seen directly; for
S3 see the regrowth below).

---

## S1 (flat floor, one floor saw)

Layout: walls x 0–40 and 1240–1280, full height. Floor slab x 89–1191, top y 480, bottom y 617. **Pits** x 40–89 and
1191–1240 (49 px wide, bottomless). Door x 1097–1143, y 431–480. Nib spawns at x 196 (centre).

| Trap | Measured |
|---|---|
| Patrol saw | Half disc D ≈ 50 (49–51 wide, 26 tall above the floor). Left edge moves between x 351 and 874 (centre 375–899) at **≈ 220 px/s** (218–223), turning at once. At spawn and after every respawn it is at left edge 663 moving **right**. It **resets on death**. Nib is only 1.12× faster |
| Stop trigger | While Nib is in the air over it, the saw **stops the instant its leading edge reaches Nib's centre x** (a7: 2547 ms, Nib cx 599, saw left 597; a5: 2116 ms, Nib 607 / saw 594; owner own@204188, Nib 671 / saw 674). Seen only with the saw moving left (toward Nib). Landing on it or meeting it on the ground kills, with no stop (a1, a2, a3) |
| Growth | ≈ 0.5 s after the stop (a7: 2547 → 3080 ms; a5: 2116 → 2587 ms) it grows in place from D 50 to **D 100** (51 tall) in ≈ 0.4 s |
| Roll | ≈ 1.0 s after the stop it rolls **right** at **≈ 410 px/s** (403–428; 1.65× Nib). It does not home in on Nib: it rolls right even after Nib has died (a4) or has jumped back to its left (a7). It falls into the **right pit** (x 1191–1240) and is gone (a7 4855–5120 ms). It does **not** go "through the right wall" |

Deaths seen: walked into the patrol saw (a1 1321 ms; own@199641); landed short and ran into it (a2 2050, a3 5438);
landed on the stopped saw (a4 2130); caught by the big saw before the door (a5 4056 at x 1061); a vertical jump that
came down on the big saw (a6 ≈ 4456).
Solutions seen:
- (a) Claude a7: jump the saw while it moves left, then jump back left over the big saw when it is close. It rolls on
  into the pit, then walk to the door.
- (b) Owner own@204055–205990: jump it while it moves left, so it stops far right (left edge 674). Then run straight
  to the door. He enters at ≈ 205990 with the big saw ≈ 40 px behind. Starting further left (a5, stop at 594) loses
  the race.

## S2 (floor between two wide pits, saw, then pop-up by the door)

Layout: floor slab x 137–1143, top y 480. Pits x 40–137 and 1143–1240 (97 px). Door x 1097–1143 (flush with the
slab's right end). Spawn x 196.

| Trap | Measured |
|---|---|
| Patrol saw | Half disc D ≈ 48. Left edge 403 ↔ 540 (centre 427–565), **205–215 px/s**, ≈ 35 ms pause at each turn. Spawn and respawn: left edge 423, moving right. Resets on death |
| Chase trigger (decided at the left turn) | Every case where Nib jumped over the left-moving saw: the saw always reaches its left turn (x 403) with Nib already past. If Nib's centre was **≥ ≈ 455** (beyond the saw's right edge 451) at that moment, the saw **stops at 403 for ≈ 1.0 s, then chases** (a3 459, a4 461–470, a5 461, a8 467, a10 461–474). If Nib was still above it (cx 444–450), it just turns and keeps patrolling (a9 450, owner own@213309 444). 6/6 consistent, but this is a **hypothesis** |
| Chase | Stays small (D 48). Rolls right at **≈ 637 px/s** (2.6× Nib). It does not home in: it stops at x 900–949 (centre ≈ 925) and parks there if nothing else happens (a3, after killing Nib at x 864) |
| Jump back over the chaser | When it passes under Nib it **sinks** to a 23 × 11 bump (a4 3783, a5 4120, a8 3953), then re-emerges at x 897–940 |
| Giant | Grows in place, centre ≈ 925, from D 46 to **D ≈ 275 (140 tall)** in ≈ 1.5 s (a5 4253 → 5720). Holds ≈ 0.3 s. Rolls **left at ≈ 385–392 px/s**. From left edge ≈ 400 it shrinks, still moving, and is gone at left edge ≈ 350 after ≈ 0.5 s (a4 6791–7191, a5 6990–7459, a8 ≤ 7362). Nib standing at x ≤ 304 survived every time (a5, a8, a10) |
| Pop-up by the door | Only after the giant has gone (post-giant branch: a7, a8, a10). A small saw rises at **x 1000–1049** (D ≈ 50, 23–26 tall), **rise ≤ 70 ms**, when Nib reaches **x ≈ 915–935**, on the ground (a7 2200–2299) or on take-off (a10 11421, a8 11976). It then **stays put** (≥ 1.3 s). The gap from its right edge to the door is 48 px |
| Owner branch | No chase was triggered (owner own@213000), so the saw kept patrolling. The owner hopped at x 724 and x 1004 and landed at the door (x 1096, own@216071). The pop-up **never appeared**: he walked x 907–987 on the ground and flew over 1000–1049 |

Deaths: walked into the patrol saw (a1 4052, a9 4219); landed behind the saw and met it on its turn (a2 1763); caught
by the chaser (a3 3416); walked into the giant (a4 5318); landed on the pop-up (a8 12328, a10 11872); walked into the
pop-up (a7 ≈ 2600).
Whether the post-giant pop-up can be passed: UNKNOWN (never done).

## S3 (platform with a sunk saw, corridor underneath, door on the right ledge)

Layout: left ledge x 0–183, top y 383. Middle platform x 231–1049, y 383–480. Right ledge x 1097–1280, top y 383.
Left gap x 183–231 drops into a **corridor** x 183–1049, y 480–529 (49 tall; Nib 40). Right shaft x 1049–1097 from
y 383 down to y 520. **Spring pad** (T shape) at the shaft bottom, x ≈ 1060–1083, y ≈ 520 (see R5). Door x 1143–1191,
y 337–383. Saw: half disc centred at (640, 383).

| # | Behaviour | Measured |
|---|---|---|
| R1 | Idle size | r 83 (D ≈ 166; top y 300). Constant while Nib idles at the start (l11s3_a1, 7 s; own 0–24 s) |
| R2 | After a respawn | Starts at **r 23** and regrows to r 83 in **≈ 1.0 s, whatever Nib does** (own@35852–36819 and own@220144–221080, Nib idle at first). This is the "swells when Nib jumps" in the notes: the regrowth only happened to overlap the jump |
| R3 | Corridor stab | When Nib in the corridor reaches **cx ≈ 605–614** (35 px left of the saw centre), it grows **r 83 → 163–169 in ≈ 0.2–0.27 s**, reaching through the platform to the corridor floor (it needs r ≥ 146), then shrinks back to r 83 in ≈ 0.3 s. Seen 4×: own@26192 (Nib 613), 34215 (616), 223320 (614), 227328 (613). It did not fire at Nib cx 599 (own@32475) |
| R4 | Shrink on approach | When Nib walking on the platform reaches **cx ≈ 465–475**, a **timed** shrink starts: r 83 → **r 23** (D 46, top y 360) in **≈ 0.47–0.50 s**. It goes on even when Nib stops (own@231443–231639, Nib stood at 527). It then stays r 23 while Nib jumps it and walks on (own@37522 → 37990; own@231141 → 231639) |
| R5 | Giant | Fires **≈ 2.25 s after the shrink trigger** (own: 37522 → 39760 = 2238 ms; 231141 → 233410 = 2269 ms; i.e. 1.77 s after the shrink ends both times), wherever Nib is (cx 1019 airborne in one, cx 951 on the ground in the other). r 23 → **r 170–177** (D ≈ 350, top y 206) in ≈ 0.25 s. It fills the corridor between x ≈ 460 and 820 but does not reach either gap. It holds ≈ 0.5 s, then rolls left (left edge ≈ 110 px/s) while slowly shrinking (r 174 → 106 over ≈ 1.1 s, own@234179–235249) |
| R6 | Spring | Clear 1: Nib dropped into the right shaft (own@40062–40295, feet y 523), and the pad's pole extended and launched him to feet y ≈ 343 (≈ 180 px, about 3× a jump). He then jumped to the ledge and the door (≈ 40.9 s). In the replay he jumped straight onto the right ledge (own@233710–234078) |

Deaths (owner): corridor stab ×3 (own@26.3, 34.3, 223.4 s) and once more at 227.4 s in the replay.
Route: wait for the regrowth or not (it does not matter), walk onto the platform, keep walking while it shrinks, hop the
r 23 bump, get to the right ledge or into the shaft within ≈ 2.2 s of passing x 470, and enter the door. The giant
cannot reach x > 820.

## S4 (S-shaped maze)

Layout (y increases downward):
- Start pocket x 40–280 on top of the left block, floor y 97. Nib spawns at x 143.
- Left shaft x 183–280, y 97 → 529.
- Bottom corridor x 183–760, y 529–577.
- Ladder-2 column x 711–760, y 383–577. Thin rungs at y 383, 431, 480 and 529 (pitch ≈ 48).
- Middle corridor x 329–760, y ≈ 337–383.
- Ladder-1 column x 329–377, y 143–383. Rungs at y 191, 240, 289 and 337.
- Top corridor x 329–857, y 143–191.
- Right shaft x 809–857, y 143 → 577.
- Bottom-right room x 857–1240, y 431–577. Door x 1143–1191, y 529–577.

| Trap | Measured |
|---|---|
| Left shaft pair | Two wall half discs, D ≈ 75 (they stick out 37–40). At rest: saw A on the **left** wall at y 417–494, saw B on the **right** wall at y 154–229. When Nib walks off the start ledge (Nib cx ≈ 215–221) they **swap walls**: each dashes straight across the shaft in **≈ 0.1 s** (own@63152–63252, 68031–68164, 71008–71140). After that the top saw is on the left wall and the bottom saw on the right wall |
| Wall saws afterwards | When Nib lands at the bottom and moves (own@72007), the top-left saw runs down the left wall at **≈ 1200 px/s** to the bottom-left corner (x 183–217, y 540–577) and stays there. The bottom-right saw goes down to the floor at own@72544, rolls a few px right and sinks into the floor (gone at 72875) |
| Corridor chaser | When Nib reaches **x ≈ 600–609** in the bottom corridor (own@77955; at x 479 earlier nothing happened), the corner saw (D ≈ 75 half disc) rolls right at **≈ 600 px/s** to the foot of ladder 2 (x 720–760) and **parks ≈ 0.8 s** (78891–79694). It then **climbs** the column's right wall at **≈ 150 px/s** to y 337 (79760–81030), sinks into the wall and is gone (81497). No saw was seen on the middle or top corridor surfaces |
| Right shaft peek saw | A wall half disc on the shaft's left wall (x 809, y ≈ 203–277, D ≈ 74, sticks out up to 37). It **comes out** when Nib is at x ≈ 727 on the top corridor (own@85242), **retracts** as he nears the shaft (85443–85912), and **comes out fully once he has fallen below it** (85976–86044). The owner fell past it untouched |
| Room pop-up | When Nib lands in the room (x 847, own@86378), a floor half disc D ≈ 50 rises at **x 926–977** in ≈ 70 ms and stays still. The owner jumped over it (own@88266–88669) and walked into the door (≈ 89.4 s) |

Deaths (owner): life 1 own@63386, falling at x 227–243 beside the top saw after the swap. The sprite gap was ≈ 9 px,
so the hitbox looks larger than the sprite (UNKNOWN). Life 2 own@68634, drifting left onto the bottom saw on the
right wall.
Route: fall along the right wall past the upper saw, drift left before y ≈ 410 past the lower saw, run right (the
chaser starts behind you), climb ladder 2, go left, climb ladder 1, go right, drop down the right shaft, jump the
pop-up, enter the door.
The second S4 recording (own@242–280 s) is a **pause screen**, so it has no data.

## S5 (open room over a bottomless pit, rideable flying saws)

Layout:
- Left block x 0–280, y 191–480. Its top is the spawn ledge; Nib spawns at x 196.
- Ceiling slab x 0–231, y 83–143.
- Bottom-left pocket x 0–280, y 480–577, floor y 577.
- Right blocks x 1049–1280: upper y 83–191, middle y 289–480. The **opening** between them is y 191–289.
- Door ledge x 1097–1280, y 577. Door x 1143–1191, y 529–577.
- Floor x 280–1097: **none**. Falling there kills.

| Saw | Path (straight lines, constant y) | Speed | Trigger (measured) |
|---|---|---|---|
| Saw 1 (D ≈ 100) | Centre y ≈ 216. Comes out of the left wall, shows as a half disc on the block top (y 166–191), flies free past x 280, **bounces** at the right block (right edge ≈ 1040–1049), flies back and goes into the left wall | right **≈ 165 px/s**, back **≈ 188 px/s** | **≈ 0.35 s after Nib first moves** after the spawn: 351–355 ms in A, B, C, F and G (own@93679 → 94030, 100796 → 101150, 104777 → 105130, 146625 → 146980, 152625 → 152980). It does not depend on x (Nib was at 236–293) |
| Saw 2 (D ≈ 100) | Centre y ≈ 311. Comes out of the right opening (shows as a half disc on the middle block's top, y 260–289), flies left and goes into the left block at x 280 | **≈ 280 px/s** | **Nib x ≈ 396–401** (4/4 lives: own@107697, 120096, 149601, 155516). In life E (Nib at the bottom-left) saw 1 passed x 400 and saw 2 never came |
| Saw 3 (D ≈ 90) | Centre y ≈ 596. Comes out of the bottom-left pocket's wall, crosses over the pit, passes through the door ledge (shows 26–28 px above y 577) and goes into the right wall (own@164823) | **≈ 225 px/s** | First seen with **Nib x ≈ 976–984** (3/3: own@110939, 123636, 159026). In each of those saw 2 was at x 280, so a chain from saw 2 is not ruled out |

- Rideable top: Nib stands on saw 1 (feet y 166–169 = the saw's top) and is carried along: own@107066–111474,
  119760–123771, 149068–149834, 154781–159192. He also rides saw 3 (feet 551 on its top 549) from own@163419 to
  163952, into the door.
- Side or bottom contact: **no S5 death by saw contact was seen**. All 7 S5 deaths were **falls into the pit**:
  own@98.6, 102.1, 115.3, 127.8, 130.6, 143.6 and 150.7 s. At 127.8 s he passed within ≈ 3 px of saw 3's edge, so that
  one is ambiguous. The notes' "its sides and bottom kill" is UNKNOWN for S5.
- Owner route (clear, own@152493–164018):
  1. Start walking (saw 1 comes out 0.35 s later).
  2. Jump onto saw 1 as it leaves the block edge.
  3. Ride it right. Saw 2 passes underneath, about 6 px of overlap between the two saws' rows.
  4. At x ≈ 1007 step onto the middle-right block in the opening (own@160011).
  5. Wait for saw 3.
  6. Drop from x ≈ 1030 onto saw 3's top (own@162884 → 163419).
  7. Ride or walk right onto the door ledge, then the door (≈ 164.0 s).
- Saw 1 cycle: one round trip per life (out → bounce → back into the wall in ≈ 11 s). Whether it comes again: UNKNOWN.

---

## Corrections to `batch03_field_notes.md` §L11

- S1 R1: the saw **does reset** on death (left edge 663, moving right). Nib is 1.12× faster, not 1.5×.
- S1 R2: the saw does not turn to follow. It stops under the jumping Nib, grows after ≈ 0.5 s, and from ≈ 1.0 s rolls
  **right** whatever Nib does.
- S1 R3: the big saw falls into the **right pit**; it does not leave through the wall. The owner shows a second
  answer: no jump back, just run, if it stopped far enough right.
- S2 R2: jumping it "while it rolls toward Nib" does **not** avoid the chase; Claude's chased runs did exactly that.
  What decides it is where Nib is when the saw reaches its left turn (see the table). The a9 run was not "same script,
  no growth": the chase was never triggered.
- S2 R3: the giant is ≈ 140 tall (D ≈ 275), not 170.
- S2 R4: the pop-up exists only in the post-giant branch. The owner never saw it.
- S3 R2: there is no "breathing" with distance. There is a time-based regrowth after a respawn, plus a **timed shrink**
  triggered at Nib x ≈ 470.
- S3 R3: the giant is **timed** (≈ 2.25 s after the shrink trigger), not "once he is past". Its radius is ≈ 175 (about
  a quarter of the room's width), not half the room.
- S3, new: a **spring pad** at the bottom of the right shaft. At 40.4 s the owner did not hop the gap: he fell in and
  was launched out.
- S4 R1: the two shaft saws do not crawl. They **swap walls in 0.1 s** when Nib leaves the start ledge.
- S4 R2: one chaser only (bottom corridor → ladder-2 wall, then it vanishes), plus a peek saw in the right shaft.
- S4 R3: the last saw is a **static pop-up** in the room that you jump. Nothing rolled to the door behind Nib.
- S5 R1: the "flying" saws are three fixed horizontal lines (y 216, 311 and ≈ 596), each with its own trigger.
- S5 R2: the deadly sides and bottom were not seen.
- S5 deaths: 7, all falls.

## To check with the owner on the phone (UNKNOWN)

1. S1: jump the saw while it moves **away** from Nib (right). Does it still stop? Does the big saw always roll right?
2. S2: jump so that Nib crosses the saw early (still above it when it turns) vs late (past it), several times each, to
   confirm the chase rule.
3. S2, no-chase branch: walk to the door without hopping. Does any pop-up appear?
4. S2, post-giant branch: is the pop-up passable (jump from x ≥ 960?), and is it the same saw coming back?
5. S3: touch the r 23 bump. Does it kill? Stand still after the shrink: does the giant come at 2.25 s anyway? Can the
   spring be reached from the corridor?
6. S4: the saw hitbox vs the sprite (death 1, ≈ 9 px gap). Does the corridor chaser climb because Nib climbs, or on a
   timer? Is the room pop-up triggered by landing or by x?
7. S5: does side or bottom contact with a flying saw kill? Does saw 1 come again after it returns into the wall? Saw
   3: Nib x ≈ 980 or a chain from saw 2?
8. Jump: does a longer hold (> 350 ms) give a higher jump? Only 250 and 350 ms were measured.
9. S4: a replay is needed; the second S4 recording was paused.

Key frames relied on (contact sheets in the scratchpad, regenerable with `qaplay.py sheet`): l11s1_a7 2900–5300;
own 37400–38700 (S3 shrink), 39650–41050 (S3 giant and spring), 40200–40520 (spring close-up) and 96000–116000 (S5).
