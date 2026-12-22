# Reference L28 — measured notes (Batch 06, owner's play, passive recording)

Status: **5 / 5 stages measured** (recordings 2026-12-22 14:33–14:40 for S1–S4 and 14:48–14:52 for S5; the owner played and cleared all
five, Claude recorded passively). The lead checked key events of every stage on the frames ("Cross-check" below).
Captures: `~/qaplay-runs/batch06/b06_l28_c01`, `b06_l28_c02`, `b06_l28s5_c01`, `b06_l28s5_c02` on the home Mac only (not in git); below
they are "c01", "c02" and, in S5, "d01". These notes are meant to be enough without the video. The scripts sat in a session scratch
folder and may be gone.

## Level summary: Nib flies (reference Part 2, door 12)

One idea: **the Jump button is a jet pack**. Held, it pushes Nib up; let go, he falls. There is no jump any more. Every stage asks for
flying to buttons or through gaps, and every stage plays one trick on what the player has just learned.

| Stage | Task | Tricks | Attempts seen | Deaths seen | R-IDs |
|---|---|---|---|---|---|
| S1 | Five buttons in turn, then the door slides in | Button 4 is a fake: it turns into spikes when Nib comes near | 2 | 1 | R28-1-1…8 |
| S2 | A column grows down and closes the room; its five buttons open five bars | The start block vanishes at the first step; button 5 changes side; the roof of the door box grows spikes | 7 | 6 | R28-2-1…12 |
| S3 | Fly over a T-shaped block to the door | The door slips to the start side; a big saw goes round the block, so Nib must fly the whole way back | 4 | 3 | R28-3-1…8 |
| S4 | Five buttons on five floating blocks | Button 3 makes Nib crawl; one homing shell; the door comes back at the start | 4 | 3 | R28-4-1…9 |
| S5 | A shaft almost four screens high, camera follows | Spikes rise behind Nib; a row of saws closes; two guns; a ledge changes side; a saw follows up the last shaft | 4 | 4, then cleared on the 5th life | R28-5-1…13 |

(S5: five lives seen, four deaths. S1 and S5 had begun before the recording did, so earlier lives there are UNKNOWN.)

## Movement of the level (measured over all stages)

| Figure | Measured | Part 1 |
|---|---|---|
| Jump held | speed changes by **1280 px/s² upwards**, up to **300 px/s** | jump impulse, 57 px high |
| Jump released | **1280 px/s² downwards**, up to **300 px/s** | about the same gravity, no such low limit |
| From full fall to full climb (or back) | **≈ 0.47 s**, about 35 px more in the old direction before he turns | — |
| Left / Right held, air and floor | **≈ 183 px/s**, reached in ≈ 0.07 s | 243 |
| Left / Right released in the air | glides on and slows evenly: stops after **≈ 0.45–0.5 s** and ≈ 40 px | stops almost at once |
| Ceiling | Nib is held against it and can slide along it without harm | — |
| Look | small black flakes fly out below Nib while Jump is held | — |

Medians of 82 presses, 63 releases, 48 presses and 38 releases of Left / Right. Up and down are exactly symmetric. It works from the floor in the same way: Nib lifts off
slowly, there is no jump impulse. It is **not** a flap: one long hold and several short ones obey the same rule.
Nib's death resets everything in every stage. After a death the game waits: Nib comes back only when a touch button is tapped.

**The death counter on the map read 970 before this level.** L27 began at 886 and had 84 deaths: 886 + 84 = 970, which closes the open check in
[batch06_l27_measured.md](batch06_l27_measured.md).

## Method and units

Screen px of the 1600 × 720 landscape capture, capture scale 0.35 (one capture px = 2.86 screen px: positions ± 3 px), ≈ 33 ms between samples.
The room is x 160–1440. Colours: air (200, 94, 65), terrain, buttons, spikes, saws and shells all (78, 13, 105), door (200, 200, 200), Nib black.

| Chunk | Time (s) | Screen |
|---|---|---|
| c01 | 0–64.2 | **S1** (Nib already in the air at the start) |
| c01 | 67.5–199.3 | **S2**, then an ad |
| c01 → c02 | c01 227.9 – c02 44.5 | **S3**, then ads |
| c02 | 91.9–156.7 | **S4**, then an ad to the end |
| d01 | 0–107.3 | **S5** (to 22 s: dead, waiting for a tap), then an ad |

## Cross-check by the lead (frames read)

- S1: 19.87–20.20 (fake turns into spikes, death), 42.52–42.76 (button 5 comes), 45.50–46.03 (door slides in): confirmed.
- S2: 143.52–143.92 (button 5 goes in on the left, comes out on the right), 181.52–181.65 (roof spikes), 197.61–199.21 (into the box): confirmed.
- S3 (c02): 14.01–14.48 (door slips), 15.11 (saw comes out of the stem), 43.72–44.52 (last run with the saw behind): confirmed.
- S4 (c02): 98.50–99.11 (gun and shell), 103.35–103.73 (death), 130.41–130.62 (door slides in): confirmed.
- S5: measured by the lead.

## For the design

- **Owner's order (2026-12-22): in our 028·5, spikes close to the side walls may be added to make it harder.** In the reference both walls of the shaft
  are bare, and hugging them is the safe way past the saw rows (the owner waited at x 1390 for 5 s). Spikes there close exactly that rest. This counts as an added trap.
- **Engine (inference, not measured):** Nib needs a "thrust while Jump is held" rule. The engine has flight by single flaps and changed gravity, but not this.
  A stage-wide slow-down of Nib (S4, button 3) and a camera that follows upwards over almost four screens (S5) must also be checked.
- Our Visual Trap Consistency rule stands: the reference hides its traps well here, nothing trembles before it moves.

---

## S1 (fly to five buttons in turn; the fourth is a fake that turns into spikes; then the door slides in) — cleared by the owner (recording `b06_l28_c01`)

Owner's play, recorded passively. Times are seconds of c01. Window: the recording opens at 0.06 with Nib **already in the air** and button 1 already out, so the
start of the first life is missing (Nib is about 340 px right of the spawn point, so at least 1.9 s of it). Nib gone into the door at **64.16**, last room frame ≈ 65.5.
**2 lives seen, 1 death, 1 clear.** Lives before the recording: UNKNOWN. Clearing life 22.41 → 64.16 = **41.8 s**, of which 17.8 s (46.3 → 64.2) only to get into the door.
Sampling ≈ 33 ms, positions ± 3 px. Nib's box below is the body without the flight puffs. The flight itself is described in "Movement of the level".

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 160–1440 | 0–720 | one screen, no scrolling |
| Ceiling | 160–1440 | 0–97 | flat; **Nib may touch it and slide along it without harm** |
| Left ledge | 160–297 | 431–720 | spawn: Nib stands at x 269–283, feet 431, 14 px from the edge |
| Right ledge | 1303–1440 | 431–720 | empty until the door comes; Nib stood on it 4.2–5.3, nothing happened |
| Void | 297–1303 | open at the bottom | 1006 wide, no floor and no spikes on it |
| Button 1 | 1120–1151 | 97–114 | ceiling, right part, centre 1136 |
| Button 2 | 297–314 | 489–520 | right wall of the left ledge, centre y 504 |
| Button 3 | 1286–1303 | 489–520 | left wall of the right ledge, centre y 504 (mirror of 2) |
| Button 4 (fake) | 786–814 | 97–114 | ceiling, exactly the middle, centre 800 |
| Spikes of button 4 | 777–823 | 97–111 | three teeth, 46 wide, 14 high, at the same place |
| Button 5 | 449–480 | 97–114 | ceiling, left part, centre 464 (mirror of 1) |
| Door | 1303–1351 | 383–431 | final place: flush with the left edge of the right ledge |

```
y  97 ====[5]===========[4 -> VVV]===========[1]====   ceiling
          464               800              1136
y 383                                          |D|
y 431 _S__                                     ____   ledges
y 504 ____[2]                              [3]____
y 720     |            open void            |
x   160  297                               1303  1440
```

Button: a nub about 31 × 17 px in the terrain colour, the same look on ceiling and walls. Pressed, it sinks to ≈ 6 px and stays so.
Colours: air (200, 94, 65), terrain / buttons / spikes (78, 13, 105), door (200, 200, 200), Nib black.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R28-1-1** | **Only one new button is out at a time, always in the same order 1 → 2 → 3 → 4 → 5** | the button before it is pressed | The next nub is first visible **0.13 s** after the press and fully out 0.03 s later. Old buttons stay sunk. Both lives show the same order and places | press 2.65 → 2.79; 11.14 → 11.24; 16.89 → 17.03; 27.85 → 27.99; 33.05 → 33.18; 39.06 → 39.20 |
| **R28-1-2** | **A button is pressed by a passing touch** | Nib's body near the nub | No push, landing or direction needed; pressed while rising, falling and sliding along the ceiling. It already sinks with a small gap left: 9–11 px sideways at button 1, 0–9 px from below at 2 and 3, 17 px sideways and 9 px above at button 3 from the air, 11 px at button 5. So the touch zone is larger than the picture | 2.62–2.65, 11.11–11.14, 16.86–16.89, 27.82–27.85, 33.02–33.05, 39.03–39.06, 43.76–43.79 |
| **R28-1-3** | **Button 4 is a fake: it becomes ceiling spikes when Nib comes near** | Nib's centre passes ≈ **84 px** beside its centre (x ≈ 881–886), **at any height** | The nub sinks in 0.07 s, bare ceiling for 0.03–0.07 s, spikes full 0.13–0.16 s after the first move. Nib at y 97 (sliding on the ceiling) and at y 163 set it off at the same x, so distance along x counts, not straight distance | 19.90–20.07 (body x 874–897); 41.65–41.79 (871–891) |
| **R28-1-4** | **The spikes kill** and never go back | touch | At flying speed the 84 px last ≈ 0.45 s, the change takes 0.16 s: the spikes stand ready ≈ 0.2 s before Nib arrives. Dead on the first frame of overlap (Nib's left edge 820, spikes to 823). The spikes stay out to the end of the stage | death 20.20–20.23; still out at 64.5 |
| **R28-1-5** | **Button 5 comes without button 4 being pressed** | not settled: time or place (see below) | First visible **1.07 s** after the fake began to move (0.93 s after the spikes were full). Nib was then at centre x ≈ 688, 112 px past the spikes and still flying left | 41.65 → 42.72, one life only |
| **R28-1-6** | **The door slides in from the right screen edge** | button 5 pressed | First visible at the edge (x 1434) **1.67 s** after the press, slides left over the ledge at a steady ≈ **151 px/s**, stops at x 1303 after 0.87 s and never moves again. No growing, no jump; it does not react to Nib | press 43.79; slide 45.47–46.33; still at 46.4–64.1 |
| **R28-1-7** | **The door is open at once; it takes Nib from the side, not from the top** | body inside the door | Feet 6 px into the top frame, twice (52.53–52.63), did not count: Nib flew on. Entry: beside it on the ledge, pushing left, gone when the box reached the door's right side | 52.53–52.63; 64.13 → 64.16 |
| **R28-1-8** | **Everything resets at a death** | respawn | All buttons back in, only button 1 is out, fake button and spikes gone. The game forgets nothing in favour of the player: the fake must be set off again | 22.14 (reset), 27.85–39.20 (same sequence again) |

### Attempts

| # | Spawn | End | Buttons | Killed by | How |
|---|---|---|---|---|---|
| a1 | before 0.06 | **died 20.23** | 1 (2.65), 2 (11.14), 3 (16.89), fake 4 set off 19.90 | the spikes of the fake | flew left along the ceiling straight at the "button", Jump and Left held; it turned under Nib 0.3 s before the touch |
| **a2** | 22.41 | **cleared 64.16** | 1 (27.85), 2 (33.05), 3 (39.06), fake 4 set off 41.65, 5 (43.79) | — | |

After the death: debris and room shake ≈ 0.8 s, bare room again with the pieces flying together from 22.14, Nib whole at 22.41 = 2.2 s after the death.

### Winning route (a2)

1. 22.67 Right off the left ledge, Jump held: long climb to the ceiling, slides along it to the right into button 1 (27.85). The place of the fake was still bare ceiling then.
2. Turns, back to the left ledge, drops below its top and comes **up** its wall into button 2 (33.05, body top at y 526).
3. Across the void again to the right ledge's wall, from below up into button 3 (39.06).
4. Flies left and up towards the middle, but **lets Jump go at 41.55 with the head at y ≈ 186**. The fake turns at 41.65, Nib falls and passes **under** the spikes (centre x 800 at 42.09, head at y 229): the bait is spent, no harm done.
5. Button 5 comes out at 42.72; Nib climbs and slides left along the bare ceiling into it (43.79).
6. Turns right in the air; the door has stopped (46.33) long before Nib is there.
7. **Four passes at the door**: 49.4 stopped short and fell left of it; 52.5 skimmed its top and flew over; 53.9 coming back, fell past its left edge into the void; fell to y ≈ 705 (58.83, 15 px from the bottom edge) before climbing again. The door was never shut and did not move: the owner simply could not place the flight.
8. 63.4–63.8 over the top of the door, drops onto the ledge right of it, Left at 64.09, in at 64.16.

### Observation versus inference

- **Solid:** order and places of the five buttons, 0.13 s to the next one (6 of 6), the fake's trigger place (2 lives, 2 heights, 5 px apart), its shape and timing, the slide of the door, the reset.
- **Solid:** ceiling contact is harmless apart from the spikes (long slides at 2.6–3.0, 19.6–20.1, 27.0–27.9, 43.2–43.9).
- **Inference:** button 5 on a timer. 1.07 s is far from the 0.13 s of a real press, but "Nib has passed the spikes by about 110 px" fits the only sample equally well.
- **Inference:** the door starts off screen 0.1–0.2 s after the press and needs the rest of the 1.67 s to reach the edge. Only the visible part is measured.
- **Design meaning (inference):** the first three buttons teach "fly to the nub, touch it"; the fourth uses that habit. A careful player sees the spikes in time only when not hugging the ceiling at full speed. The mirrored places (1 / 5, 2 / 3) make the player cross the void four times.

**UNKNOWN**
- Start of the first life: is button 1 out from the first frame (in a2 it is out at 22.14, before Nib is whole) — for the very first entry not seen.
- What really brings button 5 (timer or place), and whether it comes if Nib turns back to the right after setting off the fake.
- Whether the fake also fires when Nib comes from the left, or from straight below.
- Where the player dies when falling out of the bottom: nobody fell out in S1 (lowest: feet at y ≈ 705). The left and right screen edges above the ledges were not touched.
- Exact size of the buttons' touch zone and of the door's zone (6 px at the top did not count).
- Whether the order can be broken: the later buttons are not there to be touched before their turn.

## S2 (a column grows down and closes the room; five buttons on it open five bars; the last button changes side; the door box grows spikes on its roof) — cleared by the owner (recording `b06_l28_c01`)

Owner's play, recorded passively. Times are c01 seconds. Window: Nib stands from **67.5**; Nib gone into the door at **199.25**, then the closing screen and an ad.
**7 attempts, 6 deaths, 1 clear.** Clearing attempt 184.33 → 199.25 = **14.9 s** (first movement 184.76, so 14.5 s of play).
Sampling: every recorded frame (≈ 33 ms), pixel classes, ± 3 px; every death and key event read on zoomed frames.
Recording holes (s, about 0.2–0.3 long): 76.97, 93.10, 109.10, 125.06, 136.10, 147.13, 152.50, 168.55, 174.17, 179.88. None hides a death or a button event.

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 160–1440 | 0–720 | **no ceiling: the top is open**. Side edges 160 / 1440 never touched |
| Start block | 249–297 | 240–289 | about 48 × 48, floating; Nib stands on it, feet 240 |
| Column | 777–823 | from above the screen to 143 at rest | 46 wide; grows down to 529 |
| Spike floor | 160–1440 | tips 560, solid from 574 | whole width, terrain colour |
| Door box | 1257–1440 | 143–289 | roof 143–191, inside 191–240, floor 240–289 |
| Five bars in the box | 1257–1269, 1277–1289, 1297–1309, 1320–1331, 1340–1351 | 191–240 | about 12 wide, gaps about 9; called bar 1 (outer) … bar 5 (next to the door) |
| Door | about 1351–1403 | 191–240 | at the end of the box's corridor, white |
| Button (nub) | 20 out of the column's side when free, 6 when pressed | about 29 high | in the terrain colour |

```
y   0          (open)      | column |              (open)
y 143                      |________|        ______________
y 191  [Nib]               grows down        | | | | | [D]    bars 5 4 3 2 1 open one per button
y 240  [###] start block        |            |_____________
y 289                           v
y 529                      ........ end of the column
y 560  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^  spikes
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R28-2-1** | **Nothing runs while Nib stands on the start block** | — | 20 s without input: column, block and box did not change by a pixel | 68.4–89.0 |
| **R28-2-2** | **The first step starts everything: the start block shrinks away and the column starts down** | Nib's first movement (0.07–0.13 s after Right is lit, Nib moved about 12 px) | Both start in the same frame. The block shrinks from all sides toward its centre and is gone in **≈ 0.50 s**: no way back, no resting place on the left | 89.125, 112.430, 116.408, 129.573, 132.931, 164.342, 184.861 (7 of 7) |
| **R28-2-3** | **The column grows down at a constant speed and never pauses** | R28-2-2 | **≈ 30 px/s**, from y 143 to y **529** in ≈ 13.0 s; stops there, 31 px above the spike tips. Pressing buttons, or Nib's death, does not change it. Nib (40 high) cannot pass under it any more in about the last second | full runs 89.1 → 102.1, 132.9 → 145.8, 164.3 → 177.2, 184.9 → 197.8 |
| **R28-2-4** | **The column's sides are harmless**; it is a wall | contact | Nib slides up and down along both sides many times. Under it: never crushed, see UNKNOWN | 119.1–119.3, 142.0–143.5, 170.5–171.4 |
| **R28-2-5** | **Five buttons, one after the other, hang on the column and go down with it** | see below | Fixed distance to the column's lower end, sides alternate: B1 **left** 24 px above the end, B2 **right** 72, B3 **left** 120, B4 **right** 168, B5 214 (left, then right). Pressed ones stay as small stubs | all lives |
| **R28-2-6** | **B1 is hidden at the start**, comes out of the left side | the column's growth | first tip ≈ 0.27–0.30 s after the column starts, fully out in 0.07 s | 89.394, 112.732, 129.841, 164.644, 185.128 |
| **R28-2-7** | **Each press opens one bar and brings the next button** | Nib touches the nub from the side | Bars open from the door outward: B1 → bar 5, B2 → bar 4 … B5 → bar 1. The bar sinks into the box floor in ≈ **0.13 s**; the next nub shows ≈ 0.07–0.10 s after the press and is fully out ≈ 0.07 s later | B1 104.63, 119.15, 187.33; B2 121.72, 136.81, 188.67; B3 125.87, 138.75, 190.46; B4 142.15, 173.20, 193.06; B5 174.95, 194.90 |
| **R28-2-8** | **B5 is a bait: it changes side** | a timer: ≈ **1.40–1.47 s** after it came out on the left | It comes out on the left (Nib is on the right after B4), goes in, and ≈ 0.2–0.3 s later comes out on the **right** at the same height. A player who flies round for it arrives at a bare side; one who waits by B4 only has to press it | out 142.19 / 173.23 / 193.10; in 143.60 / 174.64 / 194.54; right 143.9 / 174.97 / 194.80 (3 of 3) |
| **R28-2-9** | **Spikes come up on the whole roof of the box** | Nib **lands on the roof** (feet y 143) | Tips the next frame (0.03 s), full (≈ 11–14 high) in ≈ 0.07 s, over the whole roof 1257–1440; Nib dies at once. They stay up until the respawn. Flying low over the roof does nothing | lands 181.55, tips 181.586, dead 181.62; over the roof in the air 180.9–181.5 |
| **R28-2-10** | **Flying out of the top kills** | about 14–23 px of Nib's head above the screen edge | Dies within one or two frames; debris falls from the edge. Touching the edge with the head only is safe | deaths 106.65, 114.82, 131.25; safe 181.0–181.2 |
| **R28-2-11** | **The spike floor kills on touch** | contact | normal | 127.25, 143.85 |
| **R28-2-12** | **Respawn after a tap; everything is reset** | any touch button after the death | Reset ≈ 0.07–0.13 s after the tap (Left, Right and Jump all worked). Block back, column at 143, B1 hidden, all five bars closed, roof smooth. Nothing is kept from one life to the next | 111.66 → 111.73, 163.88 → 163.98, 184.19 → 184.33 |

**The way across.** Buttons are pressed from their own side and the top is closed by R28-2-10, so the only way seen from side to side is **under** the column, which gets lower all the time.
Needed crossings: B1 left → B2 right → B3 left → B4 right = **3** (the third at the latest ≈ 12 s after the first step); B5 needs none, if the player waits.
A player who watches too long is locked in: in a1 B1 was pressed only at 104.63, with the column already at its end, and no crossing was possible.

### Attempts (all deaths read on frames)

| # | Reset | First step | Death / end | Buttons | Killed by | How |
|---|---|---|---|---|---|---|
| a1 | 67.5 | 89.02 | 106.65 | B1 | **top edge** | hovered at x ≈ 350 for 11 s watching the column, pressed B1 when it was closed, then flew up along its left side and out of the top |
| a2 | 111.73 | 112.36 | 114.82 | 0 | **top edge** | Jump held too long on the way to B1 (x ≈ 630) |
| a3 | 116.01 | 116.3 | 127.25 | B1 B2 B3 | **floor spikes** | third crossing at x ≈ 765, already in a gap of only ≈ 100 px (column end y ≈ 460, tips 560), hovered there 0.5 s and touched the tips |
| a4 | 129.17 | 129.47 | 131.25 | 0 | **top edge** | as a2 (x ≈ 565) |
| a5 | 132.57 | 132.80 | 143.85 | B1–B4 | **floor spikes** | B5 on the left; dived down the right side to go round under the column, touched the tips. B5 came out on the right 0.05 s later |
| a6 | 163.98 | 164.24 | 181.62 | B1–B5 | **roof spikes of the box** | was already inside the open box (178.8–180.0), left it again and landed on its roof |
| **a7** | 184.33 | 184.76 | **cleared 199.25** | B1–B5 | — | |

Three top edge, two floor spikes, one roof. Idle times: 68.4–89.0 (standing on the block) and 143.9–163.9 (dead, no tap; the game waits, nothing moves).
The "Skip" button is on screen from the reset at 132.57, i.e. after the 4th death of the stage. It was never used.

### Winning route (a7)

1. 184.76 Right, off the block; short presses of Jump, keeping between y ≈ 40 and 290. B1 at **187.33** (column end y ≈ 220).
2. On under the column, up on its right side: B2 at **188.67** from the right.
3. Slides down the right side, 189.4–189.9 back under the end (y ≈ 300), up on the left: B3 at **190.46** (column end y ≈ 311).
4. Slides down the left side, under the end again 191.7–192.2 (column end y ≈ 350), up on the right: B4 at **193.06**.
5. **Stays on the right side** and hovers there while B5 is out on the left (193.10–194.54) and changes side; presses it at **194.90**.
6. Right and up, then falls in front of the box, enters the corridor from the left at 197.5 between roof and floor, without touching the roof.
7. Stands beside the door 198.1–199.2 (about 1.1 s, nothing happens), one more step Right: gone **199.25**.

Difference from a6: a6 had solved the same puzzle but flew above the box instead of leaving it alone. The door itself makes no last move.

### Observation versus inference

- **Solid:** start rule (7 of 7), column speed and end (4 full runs), order and side of the buttons, one bar per press from the door outward, change of side of B5 (3 of 3), cause of all six deaths, reset.
- **B5's change of side is a timer (strong inference):** the three delays are equal, while Nib's height was very different (y ≈ 450, 180, 280). But Nib was on the right side all three times, so "only when Nib is on the right" is not excluded.
- **Roof trigger = touch (inference from one case):** Nib was above the roof for 0.6 s without effect, and the spikes came one frame after landing.
- **Column start = first movement:** the time after the first input and the distance moved fit equally well (both about the same in all lives).
- **Inference, design idea:** the room teaches "wait and look first" on the block, then punishes waiting in the air; the bait is a button on the far side.

**UNKNOWN**
- Does the column's lower end kill or push Nib when it comes down on it? Never happened.
- Does B5 go back to the left later, if it is not pressed on the right? After the death in a5 it stayed on the right, unpressed, for 20 s (143.9–163.9), but a timer may stop when Nib is dead.
- Does B5 change side when Nib is on the left? Can it be pressed on the left in its 1.4 s? Not tried.
- Can B1 be left for later, and can the column be passed at the very end (31 px gap)? No sign that it can.
- Do the box's left end, underside or inside carry a trap? Nib stood inside for 1.1 s twice without effect; the underside was never touched.
- Side edges of the room (x 160 and 1440): never touched.
- Jumping / standing on the start block without leaving it: does it start the column? Only walking off it was seen.
- Sound cues: the recording has no sound.

## S3 (a T-shaped block: fly over it to the door, the door slips to the other side, a big saw follows you all the way back) — cleared by the owner (recordings `b06_l28_c01`, `b06_l28_c02`)

Owner's play, recorded passively. Times are chunk seconds, "c01" / "c02" in front. Window: c01 iris opens ≈ 227.7, Nib stands from **227.92**; c02 Nib gone into the door at
**44.52**, ad from 46.36. **4 attempts, 3 deaths, 1 clear.** Clearing attempt c02 20.31 → 44.52 = **24.2 s**.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Holes: between the chunks (after c01 239.98; about 1.3 s, estimated from Nib's flight speed), c02 17.68–17.83, 38.57–38.74.
Nib flies here as in S1 and S2 (physics: see the common section). There is no button to press in this stage.

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Room | 160–1440 | 49–720 | ceiling solid (y 0–49), Nib can press against it; **no floor, no side walls** |
| Slab (the bar of the T) | 343–1257 | 237–431 | 914 wide, 194 high; its sides and underside are smooth and safe |
| Teeth on the slab | 343–1257 | 226–237 | the whole top, one tooth per 16 px, always up |
| Stem | 729–871 | 431–720 | goes on to the bottom of the picture: **no way round underneath** |
| Left ledge | 680–729 | 529–577 | 49 wide; Nib starts here (box 697–711, feet 529) |
| Right ledge | 871–920 | 529–577 | the same size, mirrored |
| Door, at the start | 871–920 (white 877–914) | 480–529 | on the **right** ledge |
| Door, after the swap | 680–729 (white 686–723) | 480–529 | on the **left** ledge, over the start place |
| Gap over the slab | 343–1257 | 49–226 | **177 high** |
| Gap left / right of the slab | 160–343 / 1257–1440 | 49–720 | **183 wide** each |

```
y  49  |=======================ceiling==========================|
       |              gap over the slab, 177                    |
y 226  |      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^          |
       | 183  |                 slab                  |   183   |
y 431  |      |_______________         _______________|         |
y 480  |                    N |  stem | D                       |    N = start, D = first door
y 529  |                   ===|       |===                      |
y 720  |      open: death     |       |      open: death        |
x     160    343           680 729   871 920          1257     1440
```
Colours: air ≈ (200, 94, 65), terrain / teeth / saw ≈ (78, 13, 105), door (200, 200, 200) with a purple frame.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R28-3-1** | **The door slips to the other ledge** | Nib comes down past the slab's right end | First change seen when Nib is at x 1257–1280 (right against the slab's end) and its feet are at y 440 (a3) and 449 (a4); one frame before they were at 429 and 440. So the line is **feet ≈ 430–445, the height of the slab's underside**. x alone is not the trigger: a3 had been at that x for 0.23 s. Nib is still ≈ 340 px from the door | c02 14.04, 31.25 |
| **R28-3-2** | **How it slips** | the same | Slides sideways into the stem, gone after **0.10 s**; nothing for 0.20 s; slides out of the stem on the left ledge, complete after 0.10 s. **0.40 s in all**, the same in both lives. Once only: no second swap when Nib comes back | c02 14.04–14.44, 31.25–31.65 |
| **R28-3-3** | **The saw comes out of the stem** | **1.00 s after the door starts to move** (time only) | Appears on the right side of the stem at centre height y 526, already turning; grows while it moves: diameter ≈ 110 px at first sight, ≈ 165 after 0.35 s, **240 (final) after ≈ 1.0 s**. Nib's place does not matter: ≈ 220 px away in a3, ≈ 400 px away and leaving in a4 | c02 15.04 (14.04 + 1.00), 32.25 (31.25 + 1.00) |
| **R28-3-4** | **The saw goes round the T on a fixed path** | time | Corner points (centre): stem → (1374, 526) → (1374, 143) → (257, 143) → (257, 526) → (704, 526) = the left door. Straight legs, no curve. Speed **≈ 447 px/s on level legs, ≈ 300 px/s on upright legs**. Same path and the same first two legs in a3 (Nib dead) and a4 | table below |
| **R28-3-5** | **It fills every passage** | — | 240 wide against gaps of 177 and 183: it cannot be passed beside, over or under in those gaps. Under the slab it leaves only ≈ 73 px above the open bottom. It is drawn over the teeth and over the door | c02 36.3–41.2 |
| **R28-3-6** | **The saw kills on touch** | circle against Nib's box | a3: Nib whole at 15.38 with ≤ 10 px to go, gone at 15.41 | c02 15.38 → 15.41 |
| **R28-3-7** | **The open edges kill** | Nib leaves the picture | Right edge x 1440 (a1, half of Nib already out, not falling yet) and bottom y 720 (a2) | c02 0.07; 2.46 |
| **R28-3-8** | **Nothing survives a respawn** | respawn | Door back on the right ledge, saw gone, both triggers armed again (a4 repeats a3 to within one frame) | c02 20.04 → 20.14 |

The saw's timetable (seconds after it is first seen; a4, with a3 where it was seen):

| Leg | Leaves | Arrives | Then waits |
|---|---|---|---|
| stem → right side, level | 0 | 1.27 (a3 1.24) | 1.45 (a3 1.45) |
| right side, up | 2.72 (a3 ≈ 2.7) | 4.00 (a3 ≈ 3.96) | 2.47 |
| over the slab, to the left | 6.47 | 8.95 | none |
| left side, down | 8.98 | 10.26 | 1.22 |
| under the slab, right to the door | 11.48 | 12.53, **stays there** | — |

In a3 the respawn (saw + 5.1 s) came before the third leg, so everything after 4.0 s was seen **once** only.

### Attempts (death = last frame with Nib whole)

| # | Spawn | End | Killed by | How |
|---|---|---|---|---|
| a1 | c01 227.92 | c02 ≈ 0.07 | **right edge of the picture** | flew up on the left, over the slab along the ceiling, kept Right too long and went out past x 1440. Never reached the trigger |
| a2 | c02 1.43 | 2.43 | bottom | walked off the start ledge with Left; Jump was never pressed |
| a3 | c02 4.43 | 15.38 | **the saw** | came round the right end, **the door slipped away**, flew on under the slab towards the ledge; the saw came out of the stem in its face |
| **a4** | c02 20.31 | **cleared 44.52** | — | turned back at once and flew the whole way round again |

Nobody died on the teeth. In a1 Nib's lowest pixel was at y ≈ 223, within ≈ 3 px of the tips, unharmed (c01 236.37).
Respawn waits for the player: after all three deaths Nib came back at the moment a touch button was **let go** (c02 1.19, 4.17, 20.07); a release 0.7 s after a death was too early and did nothing.

### Winning route (a4)

1. 20.41 jump off the start ledge to the left, up through the left gap (≈ 24–25 s), over the slab along the ceiling holding Right (≈ 25–30 s).
2. 29.98 lets go, drops down the right gap at x ≈ 1305; 30.98 Left. **31.25 feet pass the slab's underside: the door slips.**
3. The player does not go on: 31.75 presses Right + Jump, climbs the right gap again. The saw is seen at 32.25, ≈ 400 px behind.
4. 33.4 is back over the slab, Left held, flying along the ceiling at ≈ 180 px/s. The saw stands still low on the right (to 34.97), then high on the right (to 38.72), so the player gets well ahead.
5. 38.5–39.3 reaches the left gap, falls. The saw now crosses the whole slab in 2.5 s.
6. 40.4–41.4 catches the fall at y ≈ 400–450, goes in under the slab at 41.9. **Closest moment on the side: ≈ 12 px** (41.98), the saw coming down beside.
7. 42.1–43.7 flies along the underside; the saw waits low on the left until 43.73, then comes at 447 px/s.
8. 44.32 lets go of Right over the door, drops into it: gone 44.52. **The saw's rim was ≈ 5–15 px from Nib in the last frame** and covered the door one frame later.

Deadline: the saw's rim is at the new door **≈ 13.2 s after the swap** (≈ 12.2 s after it is first seen); the owner needed 13.27 s from swap to door. The door then sinks as usual behind the saw.

### Observation versus inference

- **Solid:** the geometry, door swap and its 0.40 s, the saw's delay of 1.00 s, its path up to the top right corner (twice), size and speeds, the three deaths.
- **The saw does not steer towards Nib:** its first two legs and the wait between them were the same with Nib dead (a3) and with Nib flying ahead (a4).
- **Inference:** the later waits are times too, not a reaction to Nib. The legs start 2.72, 3.75, 2.51 and 2.50 s apart, close to whole steps of 1.25 s, and one leg takes 1.25 or 2.5 s. But they were seen once, and the start of the third leg (38.72) falls about when Nib reached the left gap, so a place trigger is not ruled out.
- **Inference, the idea of the stage:** the walk to the door is learned one way, then must be flown backwards under pressure; going on towards the old door is the trap.

**UNKNOWN**
- Left edge of the picture: Nib never went past x ≈ 229. The right edge and the bottom kill, the left was not tested.
- Whether the teeth kill (never touched), and their exact hit box.
- Whether the swap needs Nib to be on the right side at all, or only near the door or below y ≈ 435; every try came down the right gap.
- Whether a player standing on the right ledge, or hiding at the bottom under the saw (≈ 73 px free), survives.
- Whether waits 2 and 4 of the saw are times or triggers (see above); what a much faster player would meet.
- Whether the empty right ledge matters after the swap.

## S4 (five buttons on five floating blocks; the third button is a trap that slows Nib down; a gun fires one homing shell) — cleared by the owner (recording `b06_l28_c02`)

Owner's play, recorded passively. Times are seconds of c02. Window: curtain opens ≈ 91.7, Nib visible **91.92**; Nib in the door **156.68**; ad from ≈ 158.
**4 attempts, 3 deaths, 1 clear.** Clearing attempt 134.90 → 156.68 = **21.8 s**.
Positions are screen px (capture px / 0.35, ± 3 px), ≈ 33 ms between samples. Recording holes over 0.1 s: 103.38–103.63 (**just before death 1**), 110.91–111.17, 118.45–118.69, 143.21–143.33.

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Ceiling | 160–1440 | 0–49 | solid: Nib slides along it with its head at y 49 |
| Left side block | 160–249 | 289–337 | spawn on it (centre x ≈ 224, feet 289); later the gun, then the door |
| Block 1 / 2 / 3 / 4 / 5 | 391–440 / 583–631 / 777–823 / 969–1017 / 1160–1209 | 289–337 | 48 × 48, equal steps of ≈ 193 px |
| Right side block | 1351–1440 | 289–337 | safe to stand on; nothing appears on it |
| Below the row | whole width | 337–720 | empty, no floor visible in the picture |
| Door (final place) | 200–249 | 240–289 | on the left block, right-aligned: exactly where Nib spawned |

The blocks never move (only the short shakes below). Room picture is x 160–1440, dark bands outside. Nib went as far as x 183 and x 1431, y 49 and y 603, and never touched the left, right or bottom limit.

| Button | Face | Box when out | Pressed |
|---|---|---|---|
| B1 | top of block 1 | 400–431 × 271–289 (out 17) | 6 px stays out |
| B2 | right side of block 2 | 631–649 × 297–326 | 6 px |
| **B3 (trap)** | left side of block 3 | 757–777 × 297–326 | 6 px |
| B4 | underside of block 4 | 977–1006 × 337–354 | 6 px |
| B5 | right side of block 5 | 1209–1226 × 297–326 | 6 px |

```
y  49 =================================================================
y 240  [gun / door]
y 289  [ left ]   [B1^]    [2 B2>]   [<B3 3]    [ 4 ]    [5 B5>]   [ right ]
y 337                                            vB4
x     160   249  391-440  583-631   777-823   969-1017  1160-1209 1351  1440
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R28-4-1** | **Buttons come one after another** | the one before is pressed | Only B1 is there at spawn. B1 pressed → B2 out after **0.10–0.13 s**. B2 pressed → B3 after **0.10–0.13 s**. B4 pressed → B5 after **≈ 0.10–0.13 s**. A button grows in ≈ 0.07 s | B1 → B2: 95.43 → 95.53, 106.67 → 106.81, 119.22 → 119.32, 136.27 → 136.37. B2 → B3: 97.30 → 97.40, 108.54 → 108.68, 121.46 → 121.59, 138.54 → 138.64. B4 → B5: 127.47 → 127.57, 142.71 → 142.85 |
| **R28-4-2** | **B4 does not wait for B3** | B2 pressed | B4 comes out **0.87 s** after B2 (0.868, 0.870, 0.869, 0.870), whether B3 is pressed or not. So **B3 is not needed**: lives 3 and 4 never pressed it and still got B4, B5 and the door | 98.17, 109.41, 122.33, 139.41 |
| **R28-4-3** | **B3 is a trap: it makes Nib slow** | Nib presses B3 | From the press on, Nib moves at about **1/8 speed in every direction**: sideways ≈ **24 px/s** instead of ≈ 184, falling at most ≈ 38 px/s instead of ≈ 305, rising ≈ 28–40 instead of ≈ 300. The room shakes ≈ 1–5 px for ≈ 0.45–0.5 s. The shell keeps its full speed (R28-4-5), so Nib can no longer escape. It lasted until death both times (4.8 s, 6.7 s); a respawn removes it | pressed 98.87 and 109.45; shake 98.90–99.37, 109.51–109.95; Right held 110–116: x 746 → 896 in 6.2 s |
| **R28-4-4** | **A gun rises from the left block** | B2 pressed, **1.24 s** later (0.37 s after B4) | A box ≈ 48 × 43 on a thin foot comes up out of the block at x 200–249, fully up (top y 240) in ≈ 0.27 s, fires to the right ≈ 0.33 s after its first pixel, sinks again; gone ≈ 0.85 s after it appeared. No room shake when it fires without B3 | first pixel 98.54, 109.78, 122.70, 139.77 (0.37 s after B4 in 4 of 4); shell leaves 98.87, 110.15, 123.06, 140.11 |
| **R28-4-5** | **One homing shell** | the gun, once per life | Bullet shape (flat back, round nose) ≈ 48 × 37, terrain colour, nose turned the way it flies. Constant **105 px/s** (p10–p90 101–109; no acceleration; same in all lives). It always flies **straight at Nib's present position**: direction error 0–4° at all times, turns up to ≈ 130°/s seen, no turning limit seen | L3 123.6–132.9, L4 141–157.7 (makes a full U-turn over the row at 149.4–153) |
| **R28-4-6** | **The shell flies through terrain** | — | It passes behind / through blocks 1–5 in one straight line without slowing; same colour as the blocks, so it is hidden there for up to ≈ 0.5 s. It never expires: still flying 17.6 s after the shot, also after Nib entered the door | 124.4–124.9, 128.0–128.6, 130.0–130.5, 143.3–144.0, 145.1–145.6 |
| **R28-4-7** | **Touching the shell kills** | overlap | Nib and shell vanish in the same moment in a square blast ≈ 120 px wide that shrinks in ≈ 0.3–0.4 s; the room shakes ≈ 0.6 s | 103.70, 116.18, 133.02 (3 of 3 deaths) |
| **R28-4-8** | **The door comes back at the start** | B5 pressed, **0.67–0.70 s** later | The door slides in **from the left picture edge** along the top of the left block, x 160 → 249 in ≈ 0.3 s (≈ 290 px/s), and stops where Nib spawned. It does not move again. B5 is at the far right, so Nib must fly the whole room back past the shell | B5 129.81 → door 130.48–130.78; 145.40 → 146.11–146.37 |
| **R28-4-9** | **Door is a normal door** | Nib walks into it | works from its left side; closes with teeth, sinks into the block | 156.68–157.4 |

Pressing is generous: B4 and B5 went in while ≈ 10–25 px of air was still visible between Nib and the nub (127.47, 129.81, 145.40).

### Attempts

| # | Spawn | End | Killed by | How |
|---|---|---|---|---|
| a1 | 91.92 | 103.70 | shell | pressed B1 95.43, B2 97.30, **B3 98.87**: Nib almost stops at x ≈ 739 beside block 3; shell arrives in 4.8 s |
| a2 | 105.27 | 116.18 | shell | B1 106.67, B2 108.54, **B3 109.45**: crawls over block 3 with Right held (x 746 → 896), shell catches it at (896, 325) |
| a3 | 117.62 | 133.02 | shell | flies under B3; B4 127.47, B5 129.81, door out 130.78. Turns back at the right side at the same height as the shell and meets it at (≈ 1276, 215) |
| **a4** | 134.90 | **cleared 156.68** | — | flies under B3 again, lures the shell to the right |

Respawn: Nib visible again 1.4–1.9 s after a death. **Everything resets**: all buttons, gun, shell, door and the slowness. No progress survives. No death by falling, no spikes in the stage.

### Winning route (a4)

1. B1 136.27 (fly on to the top of block 1), B2 138.54 (fall past the right side of block 2).
2. **Under block 3**, not between 2 and 3 at block height: at 139.4 Nib is at y ≈ 410, B3 stays out.
3. Short stop on block 4 (140.9–141.2), down on its left, B4 from below at 142.71.
4. Under block 5, a wait in the air there (143.3–145.2), up its right side, B5 at 145.40. Door out by 146.37.
5. **Lure:** lands on the right side block and waits there 147.3–149.1 while the shell comes at it from the left, to 195 px away.
6. 149.1 straight up to the ceiling, then Left along the ceiling. The shell turns up behind and passes under Nib: nearest **114 px** between centres at 150.45. At ≈ 184 against 105 px/s Nib is then safe.
7. 152.2 drops through the row between blocks 2 and 3, low to y ≈ 600, up again left of block 1, over the door, lands on its left side at 156.2, walks in: 156.68, shell still ≈ 425 px behind.

Margin at the end: 425 px ≈ 4 s of shell flight. The hard moment is step 6, the pass at the right end.

### Observation versus inference

- **Solid:** all delays (4 lives each, 2 for B5 and door), shell speed and aim, slowness after B3 (two lives with, two without), door path, three deaths.
- **Inference:** gun and B4 are on one clock started by B2 (0.87 s and 1.24 s after it in 4 of 4), not by B3: in lives 3 and 4 B3 was never touched, in life 1 the gun was already rising when B3 was pressed. Counting from the *appearance* of B3 fits almost as well (0.735–0.770 s to B4).
- **Inference:** level idea of the stage: the button that lies most naturally in the way is the one not to press, and the goal comes back to the start behind the pursuer.
- Not a bullet "creature": it is a shell from a gun, one per life.

**UNKNOWN**
- Does the slowness of B3 ever end? Would B4 and B5 still work after B3? (Nib never got that far.)
- Are the left, right and bottom limits deadly, solid or open? Never reached.
- Does the gun's box kill or block when touched? Can a block stop Nib from being hit while the shell is inside it?
- Does the shell hit exactly by box or by shape? Contact seen at ≈ 40–52 px between centres.
- Is there a second shell if Nib lives longer than 17 s after the shot?
- Sound cues: the recording has no sound.

## S5 (a shaft almost four screens high: saw rows, two spiked floors with guns, then a narrow chimney with a saw behind) — cleared by the owner (recording `b06_l28s5_c01` = "d01")

Owner's play, recorded passively. Times are d01 seconds. The recording opens with Nib dead and the game waiting for a tap (0–22.4), so at least one life before it is not seen.
**5 lives seen, 4 deaths, 1 clear.** Clearing life 60.0 → 107.2 = **47 s**.
The camera follows Nib up and down. Heights below are **room heights**: y 0 is the top of the picture at the start, negative is higher. They come from adding up the
camera's movement frame by frame: ± 3 px within one screen, up to ± 10 px between far screens. The camera rises 1985 px in all.

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Side walls | 160–200, 1400–1440 | whole height | **bare and harmless**, Nib slides along them |
| Bottom | 200–1400 | open below 720 | falling out kills |
| Start ledge | 200–249 | 577–623 | Nib starts here |
| Slab A | 200–1400 | 337–431 | hole **777–823** (46 wide), Nib is 14–26 wide |
| Teeth of slab A | on the whole top | 322–337 | not there at first |
| Saw row 1 | ≈ 365–1230 | 3–97 | nine saws, ≈ 94 each, edge to edge, turning on the spot. Gaps at the walls ≈ 165–170 |
| Saw row 2 | 200–589 and 1011–1400, later 417–1183 | −325 to −231 | 4 + 4 saws; open in the middle at first, open at the walls afterwards (217 each side) |
| Block 1 with button | 777–823 | −546 to −497 | button on its top |
| Slab B | 200–1400 | −736 to −689, teeth to −751 | closed at first; right end 1303–1400 opens |
| Slab C | 200–1400 | −934 to −883, teeth to −949 | closed at first; left end 200–297 opens |
| Corridor between B and C | 200–1400 | −883 to −751 | 132 high |
| Block 2 with button | 777–823 | −1077 to −1029 | button 789–811 on its top, to −1094 |
| Ceiling of the hall | 200–1400 | −1366 | solid; hole **823–871** opens later |
| Chimney | 729–871 | −1886 to −1366 | 142 wide, four ledges 94 × 48 that leave 48 free on one side |
| Ledges (bottom to top) | 729–823; 777–871; 729–823, **later 777–871**; 777–871 | −1414 / −1557 / −1700 / −1843 (tops) | free side: right, left, right (then left), left |
| Door | ≈ 683–731 | floor −1843 | in a niche 631–729 to the left of the chimney's top |

```
y -1937        [D]____|  |        niche with the door
y -1843          |    ===|        ledge 4, free on the left
y -1700          |===>   |        ledge 3 slides over: free right -> free left
y -1557          |    ===|        ledge 2, free on the left
y -1366  ========|=== [ ]|======  ceiling, hole 823-871 opens with button 2
y -1077                [b2]
y  -949  [open]^^^^^^^^^^^^^^^^^  slab C, left end opens with button 1
          gun 2 (2 barrels) -->
y  -751  ^^^^^^^^^^^^^^^^^[open]  slab B, right end opens with button 1
          gun 1 (3 barrels) -->
y  -546                [b1]
y  -278  oooo  ->        <- oooo  saw row 2
y    50     ooooooooooooooo       saw row 1
y   337  ^^^^^^^^^^ hole ^^^^^^^  slab A
y   577  N=                       open bottom
x       200       777-823    1400
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R28-5-1** | **Spikes rise on the whole of slab A** | Nib comes up out of the hole: his feet are at y ≈ 290–297; or he lands on it | 15 px high, full in ≈ 0.07 s. They stay. In a2 Nib never got that high and landed on the slab beside the hole: spikes and death in the next frames | 42.27, 54.73, 62.92 (feet 297, 289, 297); 36.71 → 36.78 |
| **R28-5-2** | **Saw row 1 never moves** | — | Only the two gaps at the walls lead past it | all lives |
| **R28-5-3** | **Saw row 2 closes the middle and opens the walls** | Nib between the rows comes within **≈ 300 px** of the room's centre line | Both halves move inwards at **≈ 300 px/s** and meet in **≈ 0.72 s**, then stand. The wide opening in the middle (422) is gone; two of 217 are open at the walls, where the row had been closed | starts 47.75 with Nib at x ≈ 502 and 72.04 at x ≈ 1105 (298 and 305 from x 800); closed 48.47, 72.80 |
| **R28-5-4** | **Button 1 opens both slabs at once** | Nib touches the button on block 1 | Slab B's right end (97 wide) slides into the right wall in **0.20 s**, slab C's left end into the left wall in the same time | 79.23–79.43 |
| **R28-5-5** | **Gun 1 comes out of the left wall under slab B** | button 1, **≈ 1.5 s** later (or a place, one case) | Three barrels one above the other (x 249–297, y −688 to −545), out in 0.30 s; fires **≈ 0.35 s** after it stands | 80.77–81.07, shot 81.40 |
| **R28-5-6** | **Three shells fly level to the right** | the shot | **≈ 430 px/s**, straight, not homing; hit the right wall after ≈ 2.5 s with a blast ≈ 80 px deep, the room shakes ≈ 0.4 s. They cover only the upper part, there is room below them | 81.47–83.9, blast 83.95–84.4 |
| **R28-5-7** | **Gun 2 comes out in the corridor between B and C** | Nib flies left into the corridor (at x ≈ 1240, one case) | Two barrels that fill the height of the corridor (−880 to −751); out in 0.30 s, fires **≈ 0.95 s** after it stands | 86.70–86.98, shot 87.92 |
| **R28-5-8** | **Two shells fill the corridor** | the shot | **≈ 550 px/s**, faster than Nib (183): nobody can fly out in front of them from the far end. The way out is back round the right end of slab B and down. Each gun fires **once**; gun 2 slides back into the wall afterwards | 87.95–89.95, gun gone from 89.6; crossing 91–97 without a shot |
| **R28-5-9** | **Button 2 opens the ceiling** | Nib touches the button on block 2 | A 48-px hole (823–871) opens from left to right in **≈ 0.17 s**. Before that the ceiling is one closed line | 102.09–102.26 |
| **R28-5-10** | **A saw grows out of block 2 and follows** | button 2, **1.1 s** later | Rises straight up at a constant **≈ 118 px/s** at x ≈ 800, growing from nothing to ≈ 95 px after 0.6 s, ≈ 170 after 1.6 s, final **≈ 190**. It is wider than the chimney (142) and passes through its ledges, so nobody can pass it. Still rising after the clear | first seen 103.19; centre −1136 at 103.76, −1257 at 104.76, −1365 at 105.77, −1493 at 106.76, −1610 at 107.77 |
| **R28-5-11** | **The third ledge of the chimney changes side in front of Nib** | Nib below it, coming from the left (x ≈ 785, feet ≈ −1597, one case) | Slides 48 px to the right in **≈ 0.15 s**: the free side was right, now it is left. The player has to fly back with the saw below | 105.00–105.16 |
| **R28-5-12** | **Saws and spikes kill on touch, the open bottom kills** | contact | normal | deaths below |
| **R28-5-13** | **Everything resets at a death** | tap | Slab A smooth, row 2 open in the middle, camera at the bottom. There is no checkpoint in the shaft | 32.8, 39.4, 51.6, 60.0 |

### Attempts

| # | From | End | Killed by | How |
|---|---|---|---|---|
| a1 | 22.6 | 30.7 | open bottom | flew past the hole in slab A to the right wall, let go, fell out at x ≈ 1270 |
| a2 | 32.0 | 36.78 | spikes of slab A | came up through the hole and landed beside it |
| a3 | 39.0 | 49.5 | saw row 1 | went left round row 1, flew to the middle, **row 2 closed**, sank onto row 1 at x ≈ 810 |
| a4 | 51.2 | 57.8 | saw row 1 | clipped its left end from below at x ≈ 390 |
| **a5** | 60.0 | **cleared 107.2** | — | |

### Winning route (a5)

1. 60.0–62.9 along the underside of slab A to the hole, up through it, on to the right.
2. 65.6–66.2 up the right wall past row 1. 66.5–70 waits at the right wall (x 1390), sinking and climbing, sure of the bare wall.
3. 72.04 goes towards the middle to x ≈ 1105: **row 2 closes**. Turns back at once; from 74.3 up the right wall past it.
4. 76–79 along the underside of slab B to the middle, falls on button 1 (79.23).
5. Drops under block 1, sees gun 1, stays **below** the three shells (82.4–83.9), then right and up through the new hole at the right end of slab B (85.3).
6. 86–87.6 into the corridor to the left, **sees gun 2 and turns round**; is out at the right end and down before the shells pass (89.5–89.9).
7. 91–97 through the empty corridor to the left end, up (97.4–98.3). Slides along the hall's closed ceiling looking for a hole (98.7–101.4).
8. 102.05 button 2, up through the hole at 103.5. The saw is ≈ 200 px behind.
9. Chimney: 103.9 left, 104.7 up, 104.9 right, **105.0 the ledge moves**, 105.7 left again, 106.5 up, 107.1 into the door from the right. The saw's top was ≈ 90 px under his feet at 106.4, the narrowest moment.

### Observation versus inference

- **Solid:** geometry, spikes of slab A (3 lives + 1 landing), row 2's trigger distance and speed (2 lives, one from each side), both button effects, speeds of shells and saw, four deaths.
- **Seen once only** (one life came that far): everything above row 2.
- **Inference:** gun 1 runs on a clock from button 1; gun 2 and the third ledge on Nib's place. One sample each: the other reading is possible.
- **Inference, the idea of the stage:** a short exam of the level (S1's buttons, S2's changing side, S3's saw, S4's shells) on one long climb without a checkpoint.

**UNKNOWN**
- Lives before the recording, and what the first entry looks like.
- Whether the shells kill (never touched; S4's shell does), and whether guns fire again if the player waits.
- Whether row 2 also closes when Nib flies up the wall without coming near the middle: at the wall it is closed until it moves, so it has to be set off.
- Whether the saw stops at the door, and how long after button 2 a slower player is caught. Estimated: its top reaches the door's floor (−1843) ≈ 5.7 s after it appears; the owner needed ≈ 3.9 s.
- Sound cues: the recording has no sound.
