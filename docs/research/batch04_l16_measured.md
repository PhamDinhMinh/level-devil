# L16 measured mechanics (reference), 2026-12-18

Claude plays the reference game on the OPPO itself (owner instruction 2026-12-18: the owner is busy; Claude drives
the bot, retries, adapts, no Skip Stage). Every attempt is a QaPlay run `l16sN_aM` in `~/qaplay-runs/batch04/`
(not in git); the attempt log is `batch04_attempts.jsonl`. It is not a spec.

## Method and units

- Times are run ms `(ts − t0)/1e6` of the named run. Frames every 33–67 ms, so times are ± 1 frame.
- Coordinates are **play-area px** (x 0–1280 = screen x − 160, y = screen y), as in Batch 03. ± 3 px.
- Tools: `tools/research/blobs.py` (new for this batch): connected boxes of near-black pixels (Nib, R,G,B < 20)
  or of one colour (`--rgb`). L16 is a **dark theme**: air is orange (204, 117, 70), terrain and every trap are
  the dark brown (46, 20, 8) of the background, so traps are found with `--rgb 46,20,8` inside the air band.
  `qaplay.py run --dark 20` is needed for `--ready` on this theme (the default 60 took the background for Nib).
- Nib (same as Batch 03): 14 × 40 standing, run 245 px/s, jump: feet rise 63 px, ≈ 0.47 s airborne.

---

## S1 (corridor between two stair pockets; saws, ceiling teeth, a teleport block, a moving door, a pit)

Layout: one **air corridor** x 40–1240, y 336–384 (48 px tall: Nib is 40, so no jump clears anything in it).
At each end an **air pocket** shaped as stairs: left x 40–88 open up to y 192, x 88–136 to y 240, x 136–183 to
y 288; right mirrored (x 1094–1143 to y 288, 1143–1192 to y 240, 1192–1240 to y 192). Door x 1146–1191, y 337–384.
Spawn: Nib x 106–120.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R16-1-1 | **Saw A** (chaser) | Nib x ≈ 306–326 (left edge), position only: standing at spawn 6 s does nothing (a4) | Half disc 46 wide × 20 tall grows out of the left wall (x 40) at 0.93 s in a1, fully out ≈ 0.13 s later, then rolls **right at ≈ 270 px/s** (1.1× Nib) behind Nib. It **parks** at x 714–760 (a1 ≈ 3.6 s, a3 3.5 s, a5 3.55 s) whatever Nib does. It **sinks into the floor** in ≈ 0.06 s at the moment saw B starts rolling | a1, a3, a5 |
| R16-1-2 | **Saw B** (door guard) | Nib x ≈ 840 (left edge; a1 between 3068 and 3136 ms, a3 2953–3055, a5 ≈ 3052) | Pops up at x 1097–1143, right next to the door (under the right pocket's first step). Stands ≈ 0.8 s (a1 3136 → 3950, a3 3055 → 3890), then rolls **left at ≈ 214 px/s** (a3 1077 → 863 in 1.0 s) the whole corridor, kills Nib if he is in the corridor (a1 at x 1060–1086 ≈ 4.07 s; a3, standing at x 923–940, 4.65 s), then parks at x 231–280 (a3, a5 ≈ 7.8 s) | a1, a3, a5 |
| R16-1-3 | **Wall saw** | B parks | Vertical half disc grows out of the left wall: x 40–66, y 337–380 (a5 7917). It does not move. Nib standing at x 151–174 is not touched | a3, a5 |
| — | Phase end | ≈ 0.85 s after the wall saw | Saw B and the wall saw vanish together (a5 8765). The corridor is empty; nothing more happens while Nib waits (a5 tail, 5 s) | a5 |
| R16-1-4 | **Ceiling teeth wave** | Nib walking right from the pocket, at x ≈ 720 (a5b 2352 ms); only the first time | A row of teeth 14 px tall (y 337–351) appears from x 234 and extends **right at ≈ 450 px/s** (a5b 2352 → 3424 ms: right end x 277 → 754); at 3521 it fills the rest up to x 1091 at once. Nib's head is at y 343, so the teeth would reach him; he was never under them (UNKNOWN whether they kill) | a5b |
| R16-1-5 | **Concentric-square block** (teleport) | Nib x ≈ 940 (a5b 3387) | Rises out of the floor at x 1052–1094 in ≈ 0.13 s and fills the corridor in front of the right pocket. Touching it (a5b 3654) gives a death-like burst, but **no retry screen**: 0.93 s later Nib reappears at x 163–183 (the left pocket's mouth) and the teeth and the block are gone (teeth gone ≈ 4222) | a5b, a7b |
| — | After the teleport | — | Teeth and block do not come back: a6 walked to x 840 and waited 5 s, nothing | a6 |
| R16-1-6 | **Door jump** (exit moves) | Nib near the door, x ≈ 1117 (a6b ≈ 1164 ms; a7b ≈ 8.3 s) | The door disappears from the right end and stands in the **left pocket** at x 89–134 (y 337–384), where Nib started. In a7b the grey door blob is gone at 8248 and back on the left at 8380 | a6b, a7b |
| R16-1-7 | **Door slide + pit** | Nib running left, left edge ≈ 217–234 (a6c 4156) | The door slides left 49 px to x 40–89 in ≈ 0.2 s (a6c 4310–4511) and a **pit** opens where it stood: x 91–138, a shaft down to the screen bottom (a6c thin at 4261, full at 4406). Falling in kills: retry screen, the whole stage restarts | a6c |

Deaths: a1 (saw B, walking straight to the door), a3 (saw B, standing in the corridor), a5b (block, teleport; it
may or may not count as a death: UNKNOWN), a6c (pit). Retry restarts the whole stage (saws, door, everything).

**Solution (Claude, a7 + a7b + a7c, cleared 2026-12-18):**
1. Walk right 3.2 s (to x ≈ 863, triggers A on the way and B). Release.
2. Wait 0.55 s (A parks behind at 714–760 and sinks when B starts rolling at ≈ 0.8 s after it popped).
3. Run left 3.0 s back into the left pocket (to x ≈ 151–174). B follows at 214 < 245 px/s and parks at 231–280.
4. Wait ≈ 2.6 s: the wall saw grows, then B and the wall saw vanish.
5. Walk right and keep holding: the teeth wave and the block appear, Nib is teleported to x ≈ 163–183, walks on
   to x ≈ 1117 and the door jumps to the left pocket.
6. Run left from the right wall; at Nib x ≈ 166 (4.38 s) jump (0.3 s). The door has slid to x 40–89 and the pit
   opened under its old place; Nib lands in the door.

Wrong routes seen: straight to the door (B), waiting in the corridor (B), walking into the door's old place (it is
gone), walking into the relocated door (pit).

UNKNOWN (S1):
- Whether the ceiling teeth kill (Nib never stood under them) and whether they would reach Nib if he stopped.
- Whether the block teleport counts as a death on the map counter.
- Exact trigger of B's roll: 0.8 s after it pops, or A parking (both happen together in every run).
- What happens if Nib reaches the left pocket while A is still out (never tried).

---

## S2 (one long slab over the void; drop piece, pushers, a shove, a gap with a pillar, a door column)

Layout: one terrain slab x 88–1192, top y 288, bottom y 528, with air (void) on every side; ceiling at y 144.
Door x 1146–1191 on the slab (y 240–288). Spawn: Nib x 106–120. Leaving the slab = falling = death.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R16-2-1 | **Drop piece** | Nib starts walking (x ≈ 111–137, 0.13 s) | The 46 px slab piece right in front of spawn (x 140–186) falls away, leaving a shaft through the slab | a1 |
| R16-2-2 | **Pusher 1** | Nib lands past the shaft (≈ 0.3 s) | A block rises out of the slab right of the landing spot (x ≈ 283–334) to 49 px in ≈ 0.13 s, then slides **left** (≈ 0.5 s) and shoves Nib back into the shaft, then sinks (a2 0.32 → 0.99 s). 49 px < jump 63: a second jump on landing clears it | a2, a3 |
| R16-2-3 | **Big shove** | Nib at x ≈ 560–610 (a3 2.23 s) | A block rises just ahead (x ≈ 667–710) to ≈ 95 px (taller than the jump) and slides left fast (≈ 430 px/s), carrying Nib back to x ≈ 114–140. Meanwhile the first shaft closes (piece rises back) and a 48 px gap opens at x ≈ 378–426 under him; he is carried over it. The block parks at x ≈ 142–187 at ≈ 3.97 s and vanishes, the gap closes. Once per life; holding right through it is safe | a3 |
| R16-2-4 | **Gap** | Nib x ≈ 740 (a3b 1.18 s, a4 6.71 s) | The slab splits: gap x 857–951 opens, 20 → 94 px in ≈ 0.13 s. ≈ 0.4 s later the left lip x 809–857 drops; it comes back ≈ 1.6 s later | a3b, a4 |
| R16-2-5 | **Pillar** | Nib's right edge at x ≈ 840 (the lip) | 0.4 s later a pillar rises at x 951–1000 (the gap's far side) to y 191 (97 px, taller than the jump) in ≈ 0.13 s, stays ≈ 0.35 s, retracts by ≈ 1.08 s. Jumping as you reach the lip meets it in the air (a3b) | a3b, a4b |
| R16-2-6 | **Door column split** | Nib at x ≈ 1097 (a4c 1.12 s) | The slab's end column with the door slides right ≈ 45 px, leaving a 46 px gap x 1145–1191 | a4c |

Deaths: a1 (shaft), a2 (pusher 1), a3b (walked into the gap), a4c (door gap).

**Solution (Claude, a5 + a5b, cleared 2026-12-18):** press right and jump at once (0.3 s), jump again on landing
(0.62 s), keep holding right through the big shove (≈ 6 s), stop at x ≈ 731–746 (release + 0.25 s left), wait 2 s
(the lip drops and comes back), step 0.38 s to the lip (x ≈ 857: pillar up and down), wait 1.4 s, then jump the gap,
jump again 0.8 s after landing (1.10 s, Nib ≈ x 1120) over the door gap and let go of right 0.3 s after takeoff.

UNKNOWN (S2): whether pusher 1 / the big shove are position or time triggered (one value each); whether the pillar
rises again on a second approach.

---

## S3 (dots: pickups, a bomb and invisible stairs; heli bouncer; trapdoor; teleport squares)

Layout: left ledge x 0–328, top y 528. Three dots on it (y 494–509) at x 103–120, 200–217, 294–311. A **heli
bouncer** (block with a rotor, x 328–376) sits in front of the ledge, top y ≈ 567. Floating platform x 426–854,
y 240–289. A triangle of six dots on its right end. Right ledge x 952–1280, top y 528, door x 1146–1191
(y 480–528). Solid ceiling at y ≈ 46–51 (Nib bumps it). A cluster of 4 ceiling spikes (x 331–379, y 46–63) above
the heli. Between the ledges: void.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R16-3-1 | Dots 1 and 2 | touch | **Pickups**: they vanish, nothing else changes; skipping both changes nothing seen later | a1, a2, a15 |
| R16-3-2 | Dot 3 | touch | **Bomb** with the same look: kills | a2, a4, a11–a13 |
| R16-3-3 | **Heli bouncer** | Nib reaches it / x ≈ 270–300 (in a2 it rose after Nib died at the bomb) | Bounces Nib ≈ 117 px above its top (the T plate springs). Rises ≈ 100 px/s from top 567 to 231 (≈ 3.5 s), then stays there for good. While it is rising a bounce reaches the ceiling spikes (a3 death). At the top, bounces are safe: apex feet y 83–86, period 0.60 s | a2, a3, a14, a15p |
| R16-3-4 | **Trapdoor** | Nib at x ≈ 580–600 on the platform | Platform piece x 614–666 opens at once; falling through = death | a5b |
| R16-3-5 | **Invisible stairs** | — | The six dots are solid 48 px cells (x 713–761, 761–809, 809–857; tops y 192, 144, 96) drawn only as a dot. Nib runs in place against the first one | a6b–a6d |
| R16-3-6 | **Ceiling square** (teleport) | Nib lands on step 3 (top y 96) | A concentric-square block comes down from the ceiling at x 860–900, y 51–91 in ≈ 0.15 s and **stays** (pulses ± 3 px; ≥ 15 s; not relative to Nib's x or facing; stays when Nib goes back to step 2). It fills the only way down to the right: ceiling above (y 51), 5 px below (step top 96). Touch = burst; 0.66–0.8 s later Nib reappears at **x 434–460, y 343** (always the same, under the platform's left end) with no vertical speed. **A jump is accepted on exit** | a6e–a12 |
| R16-3-7 | **Moving teleport square** (the real route) | Every teleport by R16-3-6 (it was there in a6e, a7b, a8b, a10b, a16 and went unnoticed until a16) | A small concentric square (≈ 40 × 40) comes out of the left ledge's right wall (screen x ≈ 489, y 629–669, i.e. ≈ 100 px below the ledge tops) ≈ 0.5 s after the teleport and moves **right at ≈ 158 px/s** across the chasm; it disappears into the right ledge's wall (screen x ≈ 1111) ≈ 3.8 s later. It does not stop or reset when touched. Touching it is another teleport: Nib vanishes, ≈ 0.67–0.77 s later he reappears higher up (feet y ≈ 380, no speed, falls): exit 2 at screen x 737–766, exit 3 at 883–917, exit 4 at 1043–1069 (≈ 145–160 px apart, each a little ahead of where the square is then). Whether the exits are a fixed sequence of points or follow the square: UNKNOWN (both fit; the timing was the same in every run) | a8b, a16, a17, a18 |

Deaths (S3): a2, a3, a4, a5b, a6e, a7b, a8b, a10b, a11, a12, a13, a14, a16k (a deliberate restart), a17: 14. The
"Skip >>" button appeared after the 6th death; it was never used.

**Solution (Claude, a18, cleared 2026-12-18):** the square on the ceiling is not a wall to get past: it is the way in.
1. Climb to step 3 as below (dots 1–2 optional; the bomb jump; heli; platform; trapdoor jump; steps 1–3).
2. Walk right into the ceiling square (R16-3-6). Do not steer at exit 1 (screen x 594–620): fall straight down.
3. The moving square (R16-3-7) passes under the falling Nib at y ≈ 620 → exit 2 (737–766). Hold right 0.12 s.
4. Caught again → exit 3 (883–917). Hold right 0.32 s (the square is ≈ 95 px ahead by then).
5. Caught again → exit 4 (1043–1069). Hold right: Nib lands on the right ledge at x ≈ 1131 and runs into the door.

Script (a18, from spawn; `sync` waits for Nib's black pixels at each exit):
`press right|wait 0.87|hold 0.3 space|wait 0.12|release right|wait 1.61|press right|wait 0.6|release right|wait 0.5|`
`press right|wait 0.21|hold 0.3 space|wait 0.15|release right|wait 0.6|press right|hold 0.3 space|wait 0.45|`
`hold 0.3 space|wait 0.5|release right|wait 0.5|press right|press space|wait 0.22|release right|wait 0.1|release space|`
`wait 1.5|press right|wait 0.25|release right|sync 590 625 362 0 10 3|sync 640 900 368 0 10 4|press right|wait 0.12|`
`release right|sync 860 930 368 0 10 4|press right|wait 0.32|release right|sync 950 1110 368 0 10 4|press right|`
`wait 2.6|release right`

Wrong routes seen (all dead ends or deaths):
- Jump over the ceiling square from step 3: the ceiling stops the jump after ≈ 10 px (a7b).
- Wait on step 3 (15 s) or go back to step 2: the square stays (a8, a10). Face left on landing: same place (a9).
  Skip the pickups: same (a15c).
- Exit 1 + LEFT: 21 px short of the left ledge (a10b). Exit 1 + LEFT + jump: lands on the bomb (a11, a12). Exit 1 +
  jump + LEFT released 0.40 s after the exit lands safely between the bomb and the ledge edge (a16), but it is a
  dead end: the heli stays at the top and the ceiling square stays.
- Exit 1 + RIGHT: void (a6e, a7b). After exit 3, falling straight: the square is already ahead (a17).

UNKNOWN (S3):
- Exit rule of the moving square (fixed points or relative to the square), and what a 5th hop would give.
- Whether the moving square kills or teleports when Nib touches it from the side (only touched from above).
- Whether the heli ever comes back down (it stayed up ≥ 6.5 s with Nib on the left ledge, a16).
- What the triangle's lower cells are (only the tops were stood on).

---

## S4 (one slab across the room; jump = gravity flip with vertical wrap; two circling saws; five buttons; door niche)

Layout (screen px): slab x 200–1304, y 336–384, from the left wall to a block x 1304–1400 (y 48–384) with a notch
x 1352–1400, y 384–432 under it. Air above and below the slab; the room wraps vertically (out of the top = in at the
bottom). No door visible at the start. Spawn on top at x 220–234. A bump hangs under the slab at x 449–480.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R16-4-1 | **Jump = gravity flip** | jump key | Nib's gravity reverses (≈ 2280 px/s² the other way). From the top of the slab he falls up, leaves the top of the screen ≈ 0.5 s after the press, comes in from the bottom and stands upside down under the slab ≈ 1.0–1.05 s after the press; the same the other way. Left / right steer in the air (≈ 245 px/s, ≈ 17 px drift after release); one flip moves at most ≈ 220–250 px sideways | jt, a3–a11 |
| R16-4-2 | **Saw 1** (top) | ≈ 0.6 s after the first input (time, not position: it starts with Nib standing still) | Comes out of the block at x ≈ 1300 and rolls left on top of the slab ≈ 224–235 px/s, bounces at each end and keeps going for the whole stage. Rolls through the block column into the door niche and back | a1, jt, a3, a6, a7 |
| R16-4-3 | **Saw 2** (under) | ≈ 1.3 s after the first input | Comes out of the left wall under the slab and rolls right ≈ 228 px/s, bounces at each end, keeps going | a1, jt, a3, a7 |
| R16-4-4 | **Growing saws** | time | Both saws grow from ≈ 60 to ≈ 95 px wide by ≈ 12 s; then a saw on one side of the 48 px slab also kills on the other side (a10: the under saw killed Nib on top at x ≈ 1180, 18.4 s) | a7, a10 |
| R16-4-5 | **Button 1** (the bump under the slab) | Nib passes under it upside down (x 449–480) | Sinks; at once the notch under the block disappears, a **door niche** opens in the block (x 1352–1400, y 240–336, door 1357–1394) behind a solid column (x 1304–1352), and **button 2** rises on top of the slab (x 597–620) | a3, a4 |
| R16-4-6 | **Button 2** | Nib walks over it on top | Sinks; the niche ceiling rises 240 → 191; **button 3** rises under the slab at x 1266–1294 | a5 |
| R16-4-7 | **Button 3** | Nib lands on it under the slab | Niche ceiling 191 → 146; **button 4** rises on top at x 451–474 with three spikes right of it (x 491–531) | a6 |
| R16-4-8 | **Button 4** | Nib lands on it (from a flip, left of the spikes) | Niche ceiling 146 → 97; **button 5** rises under the slab at x 737–766 between spikes x 680–729 and 777–823 | a7 |
| R16-4-9 | **Button 5** | Nib lands on it from a straight flip | The niche opens to the top of the screen: falling through the vertical wrap at x ≈ 1360–1400 drops Nib into the niche onto the door | a10, a11 |

Deaths: a1 (saw 1), a2 (saw 1, jumped too early: the jump is a flip), jt (saw 2 under the slab), a3 (saw 1 back on
top), a4 (saw), a5 (saw), a7 (saw 1 at button 4), a8 (spikes right of button 4), a9 (spikes left of button 5),
a10 (under saw through the slab): 10. a6 was not a death (restart).

**Solution (Claude, a11, cleared 2026-12-18, script `~/qaplay-runs/batch04/l16s4_route.txt`):**
1. Flip at once (lands under at x ≈ 217), run right under the slab ahead of saw 2: button 1 at ≈ 2.0 s.
2. At x ≈ 695 (3.0 s) flip back on top after saw 1 has passed; step left over button 2 (4.35 s); run right to the
   column (7.5 s).
3. Flip straight down onto button 3 (8.66 s). Walk left under the slab to x ≈ 700, flip holding left and land on
   button 4 (12.24 s) left of its spikes.
4. Flip off button 4 (right pressed 0.12 s after the flip, else the spikes) and land under the slab at x ≈ 633;
   flip back on top holding right (x ≈ 880, 14.5 s); walk left to x ≈ 740; flip straight down onto button 5 (16.4 s).
5. Flip to the top holding right (17.5 s, x ≈ 960) and flip straight back under (behind the under saw, which is
   rolling left); walk to the right wall under the slab (19.3 s); flip down: Nib falls out of the bottom, comes in at
   the top and lands in the open niche on the door (20.4 s).

Wrong routes seen: jumping the saw (the jump is a flip), walking into the column (solid), stepping right from
button 4 (spikes), one flip from button 4 to button 5 (too far: lands on the spikes), running on top late in the
stage (the grown under saw reaches through the slab).

UNKNOWN (S4): whether the column ever opens (never seen); whether the saws keep growing after ≈ 18 s; whether
buttons can be pressed from the other side of the slab; the saws' exact start rule (first input or first frame).

---

## S5 (flat floor, six buttons that tire Nib, a door that runs to the start, the devil)

Layout: floor y 384 across the whole screen (x 160–1440, no side walls: walking off either edge kills). Six bumps on
the floor at x 451–477, 594–620, 740–766, 883–909, 1029–1051, 1171–1197; door x 1306–1351. Spawn x 266–280.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R16-5-1 | **Tiring buttons** | Nib passes over a bump (on foot or in the air: a jump does not avoid it) | The bump sinks (17 → 6 px) and Nib's walking speed drops for good: 245 → ≈ 180 → ≈ 115 → ≈ 90 → ≈ 60 → ≈ 61 (after 5) → ≈ 47 px/s (after 6). Walking back over a pressed bump, resting or waiting does not restore it. Unpressed bumps and pressed ones pulse (38–48 / 8–17 px) | a1, a2, a4, a6 |
| R16-5-2 | **Door runs away** | Nib's right edge ≈ 1150–1165 (≈ 150 px from the door) | The door slides right ≈ 470 px/s, leaves the right edge and comes in at the left edge (the door wraps, Nib does not), stopping at x ≈ 206–243, left of the spawn. The bumps vanish | a1b, a3, a7 |
| R16-5-3 | **Devil** | ≈ 6.8 s after the door ran | A huge jagged dark shape comes in from the right and sweeps left, front at Nib height ≈ 125 px/s (slanted: the top leads by ≈ 100 px); it reaches the door's new place ≈ 17.7 s after the door ran | a1b, a3, a7, a9 |
| R16-5-4 | **Door comes back to meet Nib** | Nib at x ≈ 470 walking left with the devil close behind (a9, 23.5 s) | The door slides right ≈ 130 px/s from x 206 to ≈ 370 and Nib walks into it. Exact trigger (Nib's x or the devil) UNKNOWN | a9 |
| — | Outro | after the door | A flat room with a picture door (landscape) at the right; walking in, Nib falls back in from the top, the devil's eyes appear and a purple "Part 2!" portal opens at the left; the portal leads to the map. The map shows the 15 doors + the large devil door (= L16), a picture node, a flag node "0/5", the counter 602, and a purple arrow node to **Part 2 ("LEVEL DEVIL-er")** | exit, part2, snaps |

Deaths: a1b (walked off the right edge / devil), a3 (devil), a5 (walked off the left edge), a7 (devil, 6 buttons),
a8 (tool: sync fired early, walked off the left edge): 5.

**Solution (Claude, a9, cleared 2026-12-18):** walk right over five bumps (~61 px/s), stop the moment the door starts
to slide (`sync 1362 1390 360 0 70` on the door frame, Nib's right edge ≈ 1150), turn back before bump 6 (x 1171),
walk left without stopping (≈ 16 s); the door comes back to meet Nib at ≈ 23.5 s, door at 24.9 s.

Wrong routes seen: walking on past the door's trigger (6th bump: too slow to get back), stopping on the way back
(the devil), jumping the bumps (still counted), walking off either edge.

UNKNOWN (S5): what exactly makes the door come back (Nib's x or the devil's distance); whether the slowdown is per
bump or per distance (both fit: every measured drop is at a bump).
