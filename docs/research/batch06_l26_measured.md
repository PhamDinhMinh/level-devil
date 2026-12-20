# Reference L26 — measured notes (Batch 06, owner's play, passive recording)

Status: **5 / 5 stages measured** (recording 2026-12-20 19:31–19:40; the owner played and cleared all five, Claude recorded
passively). The lead checked key events of every stage on the frames ("Cross-check" below).
Captures: `~/qaplay-runs/batch05/b05_l23_c08–c10` on the home Mac only (not in git). **The chunk names say `l23` because the
recorder ran on from L23; their content is L26.** "c08", "c09", "c10" below mean these chunks. These notes are meant to be
enough without the video. Scripts named in the stage sections sat in a session scratch folder and may be gone.

## Level summary: "Invert" (the map's sign; reference Part 2, door 10)

One idea: **gravity points up for the whole level**. Nib hangs upside down under ceilings, Jump pushes him down, a hole above him is a pit, and the top screen
edge is the bottom of the pit.

| Stage | Idea | Attempts | Deaths | R-IDs |
|---|---|---|---|---|
| S1 | One long slab; shafts open in it and he falls up and out; the door leaves at the right edge and comes back at the left, so the way is walked twice | 5 | 4 | R26-1-1…9 |
| S2 | An S-shaped room climbed by falling up; spike groups pop out, close, open, chase, hide, come back and sweep | 6 | 5 | R26-2-1…8 |
| S3 | An upside-down staircase chased by saws on a timer; a patrolling saw that grows and rolls; a hanging saw thrown at the door | 6 | 5 | R26-3-1…10 |
| S4 | **Nib walks at 61 px/s**; the door runs away four times and each flight sends a saw; a hidden block cuts the last jump | 7 | 6 | R26-4-1…10 |
| S5 | Pillars and blocks in turn, no ground between; patterned squares are **portals** to the next block, one of them is a fake; pillars dodge, the door slides | 22 | 21 | R26-5-1…9 |

Total: 46 attempts, 41 deaths, 5 clears, 46 R-IDs. The game's death counter agrees: 845 on the map before, 886 on the map after (`c10`, 211 s). S5 was counted
without knowing the expected number.

Common to the stages (each measured separately):
- **Gravity never flips.** It is up from the first frame to the last in all five. There is no button or trap that turns it.
- **Part 1's movement, mirrored top to bottom:** walk about 243 px/s, jump 57 px away from the ceiling and back in about 0.45 s, falling up capped at about 600 px/s. Only S4's
  walk differs (61 px/s); its jump is normal.
- **Left and Right are normal** (not swapped) and the Jump button works.
- The top, left and right screen edges kill where they can be reached. The bottom edge was never reached.
- In S5 a portal trip looks like a death (Nib bursts into specks) but is not: no shake, no reset, he is rebuilt under the next block after about 0.7 s.

**Evidence limits:** the first death of S3 falls in the gap between c08 and c09, so its cause is UNKNOWN. The fake portal was tested once; the door's flight in S5 was seen twice.

**For the design (inference, not measured):** the level needs a "gravity up" control rule (with Nib drawn upside down), S4 a slower walk, S5 a portal.

## Method and units

Same frame of reference as L20–L25: screen px of the 1600 × 720 landscape capture, capture scale 0.35 (one capture px =
2.86 screen px: positions ± 3 px), ≈ 33 ms between samples. `nib_motion.py` assumes an upright Nib: its rise / fall labels are not valid here,
so the figures come from the frames.

| Chunk | Time (s) | Screen |
|---|---|---|
| c08 | 44–65 | map, sign "Invert", death counter 845 |
| c08 | 66.3–114.1 | **S1**, then an ad |
| c08 | 190.7–235.2 | **S2** |
| c08 → c09 | c08 238.5 – c09 35.1 | **S3**, then an ad |
| c09 | 74.3–153.4 | **S4**, then an ad |
| c09 → c10 | c09 185.0 – c10 101.1 | **S5**, then an ad |

## Cross-check by the lead (frames read)

- S1 (c08): 67.6–68.8 (shaft, falls up and out), 71.2–71.4 and 86.2–86.4 (side edges kill), 81.0–81.4 (jump goes down), 94.2–94.6 (shaft 3), 100.0–100.5 (shaft 2 widens), 102.0–102.7 and 105.4–105.9 (door leaves, returns), 111.0–111.3 (shaft 1 shifts), 113.9–114.6 (door): confirmed.
- S2 (c08): 191.8–191.9 and 218.3–218.4 (spikes under Nib), 195.4–195.7 (jump), 213.6–214.1 (overshoot), 223.4–223.6 and 226.2–226.4 (groups close, open), 228.5–228.9 (chase), 230.6–230.7 and 232.1–232.3 (hides, returns), 234.1–235.2 (sweep, door): confirmed.
- S3 (c09): 0.1–0.5 (debris, respawn), 2.0–2.15, 6.5–6.7, 13.1–13.4 (three saw deaths), 17.4–19.7 (jump over the saw, it grows), 24.6–25.7 (hanging saw thrown), 34.0–35.1 (clear): confirmed.
- S4 (c09): 76.15–76.4 (door flees, saw), 86.8–87.0 (edge), 95.6–96.4 (saw stops and starts), 100.2–100.5, 113.2–113.5 (hidden block, saw), 148.6–150.0 (step back, no block), 153.2–153.5 (door): confirmed.
- S5: c09 186.6–187.6 (pillar slips, death), 206.3–207.3 (portal trip), 209.7–210.4 (pillar 2 dodges and returns), 230.0–231.1 (square travels); c10 37.9–38.3 (fake), 58.7–59.5 (door runs, death), 96.1–97.6 (real square), 100.3–101.1 (clear): confirmed.

---

## S1 (Nib hangs under one long slab; shafts open in it and he falls UP out of the screen; the door leaves at the right edge and comes back at the left, so the whole way is walked twice) — cleared by the owner (recording `b05_l23_c08`)

Owner's play, recorded passively. The chunk is named l23, the content is **L26 "Invert"**. Times are c08 s. Window: purple transition until ≈ 66.2,
Nib hanging at the spawn from **66.256**, Nib gone into the door at **114.057**, door gone into the slab ≈ 114.7, fade to the ad ≈ 115.6–116.1.
**5 attempts, 4 deaths, clear.** First spawn to clear 47.8 s; clearing attempt 97.132 → 114.057 = 16.9 s.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Frames missing inside play: 67.756–67.891, 79.001–79.068, 101.141–101.225 (no event lost).
"c" = centre x of Nib's box. Screen px, 1600 × 720. Playfield x 160–1440; outside are darker side bars.

### Level movement (owned by S1; the other stages may cite this)

**It is Part 1's movement mirrored top to bottom. Gravity points UP, always, in this stage. Nothing here flips it. Left and Right are normal.**

| Quantity | Measured | Evidence |
|---|---|---|
| Gravity direction | **up**: Nib stands on the underside of the slab, a jump goes DOWN and comes back up, a hole above him makes him fall up through it and out of the top | falls 68.026–68.893, 94.526–95.33; all jumps |
| Body, standing | 14 × 40 px, black. Upside down: two legs at the top touching the slab, body, narrow head at the bottom. y 431–471 under this slab | 66.69 |
| Body, running / in the air | 26–29 × 31–34 px, legs splayed at the top, head at the bottom. One air picture only, the same in jump and fall. While running the drawing alternates and sits up to 9 px off the slab (y 440–474): animation, not a hop | 67.36–67.49, 73.41–73.84 |
| Walk speed | **≈ 243 px/s**, both directions (8 px / frame): 243 (97.298 → 98.368, jump included), 244 (82.144 → 82.846), 242 to the left (110.247 → 111.017) | 3 runs |
| Start / stop | full speed after 1–2 frames; after release he slides ≈ 10–17 px in 3–5 frames | e.g. release 111.116: box left 531 → 514 |
| Speed in the air | ≈ 247 px/s with a direction held, fully steerable; with none held he goes straight up or down. One walking jump covers ≈ **105–110 px** | 98.000 → 98.267, 113.322 → 113.589; released in a1: x 466–491 for the whole fall |
| Jump | **57 px away from the slab** (head 471 → 529), apex ≈ **0.22 s**, back on the slab ≈ **0.43–0.47 s** after take-off | 73.406 → 73.840, 81.042 → 81.476, 9 more |
| Jump button | only the press counts: 3 frames held and 14 frames held give the same jump. Held through the landing it does not jump again | short 73.41, 81.04; long 91.68, 100.07; held through 80.17–80.44, 100.54–100.78, 109.78–109.91 |
| Fall (upward) | accelerates at ≈ 2350 px/s² (fitted by eye from 3, 5, 9, 11, 15, 17, 17, 20 px per frame), capped at **600 px/s** (20 px / frame) after ≈ 0.25 s | 68.059–68.8, 94.558–95.3 |
| Support | he stays up while any part of his 14-px box still overlaps the slab (6 px was enough); falls when the whole box is past the edge | stood at 434–449 with edge 440 (75.6–75.93) and 431–446 with edge 440 (112.92–113.15) |
| **Top edge of the screen** | **kills**: he leaves it at 600 px/s and bursts 1–4 frames after his box is wholly out (≈ 20–60 px beyond) | 68.99, 95.46 |
| **Left and right edges** | **kill**, although the slab runs on to the edge and nothing marks it: he bursts when his centre reaches ≈ 160 / 1440 | 71.316, 86.353 |
| Bottom edge | never reached: UNKNOWN. A jump goes only to y 529 | |

These agree with Part 1 (P-S2: 242–245 px/s, 57-px jump, 600 px/s cap) within the error, so our engine needs only the sign of gravity and a mirrored sprite.

### Layout at rest (66.7 s)

| Element | x | y | Notes |
|---|---|---|---|
| Slab | 160–1440 (edge to edge) | **289–431** (142 high) | one solid piece at the start; terrain colour (58, 10, 150); air (168, 100, 64) |
| Air above | 160–1440 | 0–289 | empty; a fall through the slab always ends at the top edge |
| Air below | 160–1440 | 431–720 | no floor seen; on-screen buttons y ≈ 615–690 |
| Spawn | box 269–283 (c 276) | 431–471 | hanging, no button needed |
| Door at rest | 1304–1353 outer, 1311–1346 inside | 431–480 | upside down, hangs under the slab, rounded end down |
| Door, final place | 200–249 outer, 206–243 inside | 431–480 | **left of the spawn** (after R26-1-5) |

Shafts, as they end up (all cut the full slab, y 289–431):

| Shaft | Opened on the way right | On the way back |
|---|---|---|
| G1 | 440–489 (49 wide) | moves to **391–440** |
| G2 | 823–871 (48), then widens to **823–920** (97) | stays 97 wide |
| G3 | not there | 1017–1063 (46) |

```
        160      276        391 440 489                 823  871 920     1017 1063                    1304 1353 1440
y 289    |###################|...|###|#####################|...:...|########|...|###########################|      G1 = 440-489, later 391-440
y 431    |###################|...|###|#####################|...:...|########|...|###########################|      G2 = 823-871, later 823-920
            [door 2]  N-->     G1'  G1                        G2  G2+         G3                        [DOOR] -> out    G3 only on the way back
```

### Rules

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R26-1-1 | **G1 opens in front of Nib** | c passes **≈ 365–370** going right (70 px before the shaft) | opens from x 440 to the right: 451, 471, 489 in 3 frames (600 px/s, ≈ 0.08 s). At a run Nib's box is over it ≈ 0.3 s later. Stays | 4 of 4: 67.723, 74.091, 88.692, 97.665 |
| R26-1-2 | **G2 opens** | c passes **≈ 670** going right (≈ 150 px before it) | opens 823 → 871 in 3 frames. Stays | 3 of 3: 77.500, 90.031, 98.903. Standing at c 618–619 for ≈ 0.25 s: nothing |
| R26-1-3 | **G2 widens under the jump** | c passes **≈ 820**, i.e. at the shaft's left edge, in the air | the right edge runs 871 → 920 in 3 frames (first seen 883–891). The shaft is now 97 wide: a jump aimed just past 871 falls into it, one with Right held all the way lands with ≈ 8–17 px to spare | 3 of 3: 79.770, 91.684, 100.104. Standing at c 816: nothing (91.38–91.65) |
| R26-1-4 | **Door runs away** to the right | c passes **≈ 1196–1200** going right, on the slab or landing | leaves at **≈ 150 px/s**, at once; completely out of the screen at T + ≈ 0.9 s. It cannot be caught: at T it is 90 px ahead and Nib gains only 90 px/s | 3 of 3: T = 82.579, 93.389, 102.026 |
| R26-1-5 | **Door comes back from the left edge** | timer: **T + 3.44 s** | slides in at x 160, ≈ 150 px/s to the right, stops at 206–243 inside at **T + 3.98 s** for good. In a5 Nib stood at c 1144 and in a3 at c 1413, so it does not depend on his place | 2 of 2: 86.019, 105.468 (stop 106.003). In a4 Nib died before |
| R26-1-6 | **The open screen edge is a bait** (kills) | Nib's centre reaches ≈ 160 or ≈ 1440 | the slab goes on to the edge and the door has just gone out there, but following it is death. No wrap-around for Nib | a2 71.316 left, a3 86.353 right |
| R26-1-7 | **G3 opens on the way back** | c passes **≈ 1125** going **left** (c 1121 at first sight, 1129–1131 one frame earlier) | opens from x 1017 to the right: 1026–1037, 1046–1057, 1063 in 3 frames. Passing the same x to the right did nothing (3 times). At a run Nib is over it ≈ 0.25 s after T | 2 of 2: 94.258, 106.370 |
| R26-1-8 | **G1 jumps towards Nib's landing side** | c passes **≈ 525–531** going **left** | the 49-px piece of slab 391–440 slides right into the old shaft in 3 frames (600 px/s), so the shaft is now 391–440. A jump timed for the old place (land just left of 440) would fall into it | one attempt: 111.149 (c 524; c 531 one frame earlier: nothing). Passing to the right did nothing (3 times) |
| R26-1-9 | **Door** | Nib's box touches the door frame | reached from the right at box left 243 (frame 249); he is gone the next frame, teeth close, door draws up into the slab ≈ 0.55–0.65 s later | 114.023 / 114.057; 114.56–114.69 |

Shafts close again only with the restart after a death. No spikes, no moving enemy, no head button in this stage. Every death was a screen edge: top 2, left 1, right 1.

### Attempts

| Attempt | Nib at spawn | Death | Cause | Last seen |
|---|---|---|---|---|
| a1 | 66.256 | **≈ 68.96** (burst seen 68.994) | ran right without jumping, fell up through G1 (R26-1-1), Right released 68.19 | box 466–491, falling at 600 px/s |
| a2 | 70.750 | **71.316** | walked left from the spawn off the left screen edge (R26-1-6) | box at 160 |
| a3 | 72.771 | **86.353** | passed G1 and G2, door ran away (82.579); went back to c 1150, then right again to c 1413; a last tap right slid him over the right edge just as the door came in on the left | box 1431–1440+ |
| a4 | 88.090 | **≈ 95.43** (burst seen 95.46) | passed G1 and G2, door ran away (93.389); ran left and fell up through the new G3 (R26-1-7) | box 1026–1051 |
| a5 | 97.132 | **cleared 114.057** | | door |

After a death black dots fly back to the spawn; the slab is whole again at the first of these frames, 1.1–1.5 s after the death, and Nib hangs there ≈ 0.3 s later.
A "Skip >>" button appears top right after the 4th death (from 96.97).

Buttons, jumps: a1 R; a2 L; a3 R + J at 73.41 (on the spot), 75.96, 79.74, 81.04 (on the spot); a4 R + J 88.99, 91.68, then L; a5 R + J 97.83, 100.07, 101.60, then L + J 107.67, 109.34, 113.19.

### Solution (owner, a5)

1. 97.264 run right. 97.665 G1 opens. **97.832 jump** at c ≈ 407–415, Right held, lands ≈ 98.267 at box 509–534, beyond 489.
2. Run on; 98.903 G2 opens. Stop at box 797–811 (12 px before the edge). **100.072 jump** with Right held: G2 widens at 100.104; lands 100.508 at 906–931, safe past 920.
3. 101.595 jump right, lands 102.026 at c 1201: the door runs away. Small steps right to c 1327, then back left; wait at c 1144 until the door has come in on the left (105.47–106.00).
4. 106.304 tap Left, c 1121: G3 opens (106.370). Walk to box 1074–1089, **107.673 jump left**, lands 108.112 at 963–991.
5. Walk to box 920–934 (exactly on the edge of G2). **109.344 jump left** over the 97-px shaft, lands 109.779 at 811–831: only ≈ 12 px of him is over the slab.
6. Run left; 111.149 G1 shifts to 391–440. Stop at box 431–446 (right on the edge).
7. **113.188 jump left**, lands 113.622 at 334–363. Run left into the door: gone **114.057**.

Minimum route: 3 shafts jumped left, 2 right, and the door trigger at c ≈ 1196 reached in between; G1, G2 and the door in one life, since all reset at death.
**Tightest margin:** G2 at full width. A walking jump covers ≈ 107 px; with 97 px to cross, take-off must be within about one body width (14 px) of the edge. This is wanted on the way back; on the way right the widening hides it.

### Observation versus inference

- **Solid** (3–4 attempts, agreeing within 1 frame and ≈ 6 px): R26-1-1, -2, -3, -4, all movement values.
- **Two attempts:** R26-1-5 (3.44 s both times), R26-1-6 (one per side), R26-1-7.
- **One attempt:** R26-1-8, R26-1-9.
- **Inference:** triggers are positions (centre); buttons and waiting changed nothing. ± 4 px on foot (one frame of running = 8 px).
- **Inference:** R26-1-7 and -8 are either direction-dependent or armed by an earlier event (the door leaving). In both cases the door had already left, so the recording cannot separate the two.
- **Inference:** the shafts open by the slab part on the right sliding right, or by the piece shrinking. The colour is flat, so it looks the same. For R26-1-8 the sliding piece itself is seen.
- **Inference:** idea of the stage: learn that "down" is up; the same corridor is walked twice and lies in a new way each time.

**UNKNOWN**
- Can G3 be triggered without the door having left, e.g. by turning back at c 1180? Nobody turned back before the trigger.
- Does the door take Nib while it moves or at its first place? Never touched there.
- Does G1 shift if Nib jumps over c 525? Is there any further change after it? Not seen.
- The bottom edge of the screen, and the side of a shaft as a wall: a1 fell against x 491 with a 489 edge and simply kept falling; side contact not otherwise tested.

### Proof frames for the lead (c08, s)

1. **66.69** and **81.04–81.48**: upside-down body, jump goes down and returns (gravity up).
2. **67.69–68.83**: G1 opens, a1 falls up out of the screen.
3. **71.25–71.42** and **86.29–86.39**: left and right screen edges kill.
4. **100.07–100.54**: G2 widens under the jump.
5. **102.00–102.83**, then **105.43–106.00**: door leaves right, returns left.
6. **94.22–94.60**: G3 opens, a4 falls up.
7. **111.11–111.22**: G1 shifts left.
8. **113.99–114.69**: door, clear.

---

## S2 (an S-shaped room climbed by falling UP; every landing place gets ceiling spikes that appear, slide, chase, hide and come back) — cleared by the owner (recording `b05_l23_c08`)

Owner's play, recorded passively. Times are c08 s. Iris opens 190.45–190.65, Nib first seen standing **190.681**, Nib gone into the door **235.208**,
door gone 235.91, closing iris 236.58–236.75. The next stage's iris opens from 238.35, its Nib stands 238.58. **6 attempts, 5 deaths, clear.**
Spawn to clear 44.5 s; clearing attempt 221.345 → 235.208 = 13.9 s.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Recording holes: 194.89–195.02, ≈ 217.25–217.63. The room shakes a few px for
≈ 0.6 s after a death and at the clear; positions from those moments were not used, except for the spike group of R26-2-8.

**Nib and gravity (checked on frames): upside down, gravity points UP, during the whole stage.** It never flipped.
- Body: the usual black Nib turned over: two short legs on top touching the surface, body below, narrow head at the bottom. Standing box 14–17 × 40, jump / run pose 26–29 × 34, arms out at the top.
- "Floor" = any underside. Walking past the end of a slab makes him fall up to the next underside.
- Left / Right are normal (not swapped). Walk and air speed 240–245 px/s. Short slide of 10–25 px after the button is released.
- Jump = away from the surface, i.e. down the screen: **57 px** (head 520 → 577), ≈ 0.22 s to the far point, ≈ 0.47 s in all. Reach with Right held: ≈ 110 px.
- Falling up: speed capped at **≈ 600 px/s** (20 px per frame, 202.93–203.16 and 208.84–209.11).
- Side walls are solid (stopped at box 540 on the left wall, 194.36 and 209.31). Screen edges play no part: the room is closed on all sides.
- Nobody touched the room's bottom (y 626): a jump only reaches y 577 in the lowest lane.

**Layout at rest** (191.0 s, pixel rows). Outside of the room everything is terrain.

| Element | x | y | Notes |
|---|---|---|---|
| Room | 537–1111 | 143–626 | walls left and right, ceiling 143, bottom 626 |
| Upper slab | 680–1111 | 289–337 | joined to the right wall; opening at the left 537–680 |
| Lower slab | 537–969 | 431–480 | joined to the left wall; opening at the right 969–1111 |
| Lane 1 (bottom) | 537–1111 | 480–626 | Nib walks on the underside y 480, left to right |
| Lane 2 (middle) | 537–1111 | 337–431 | underside y 337, right to left |
| Lane 3 (top) | 537–1111 | 143–289 | underside y 143, left to right |
| Door | 1017–1063 outer, 1023–1057 inside | 143–191 | hangs from the ceiling, upside down |
| Spawn | box 600–614 (603–620 in the first life) | feet 480 | under the lower slab |

No spike is visible at the start. Spike group = **3 spikes, 49 wide, 14–17 high**, points down, terrain colour (58, 12, 149); air (169, 101, 64).

| Group | Place when it appears | Later |
|---|---|---|
| A | lane 1, 631–680 | never moves |
| B | lane 2, 920–969 | 969–1018, back, then 680–729 |
| C | lane 2, 1063–1111 (at the wall) | 1014–1063, then back |
| D | lane 3, 729–777 | hides, then returns |
| E, F | lane 3, 823–871 and 920–969 | appear with D's return, never move |
| G | lane 3, comes out of the right wall | runs left through the whole lane |

```
     537       680  729  777 823 871  920 969  1017 1063 1111
y143 |__________________D_______E________F_____[DOOR]____|<-G      lane 3  ->
y289 |          |########################################|
y337 |          |(B end)_________________B_________C_____|         lane 2  <-
y431 |###################################|               |
y480 |__N__A_____________________________|               |         lane 1  ->
y626 |___________________________________________________|
       600 631-680                        969
```

### Rules

Triggers are Nib's centre. Every change is first seen ≈ 0.08 s (2–3 frames) after the centre passes the value given.

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence (c08) |
|---|---|---|---|---|
| R26-2-1 | **A, B, C and D pop out together** (A kills) | centre x **≈ 618** in lane 1 (range 616–624), on the surface or in the air | Half out in one frame, full in the next. A starts just in front of Nib: a runner is on it when it comes out | 6 of 6: 191.917, 195.124, 198.349, 216.195, 218.366, 221.708. Killed a1, a2, a4, a5 |
| R26-2-2 | **B and C close over the landing place** | centre x **≈ 963** at the right end of lane 1 (before the slab ends at 969), standing or in the air | B slides right 920 → 969, C left 1063 → 1014, 0.16 s at ≈ 300 px/s. Together a closed row **969–1063** above the opening | 202.661–202.80 (a3, jumping), 223.446–223.58 (a6, standing). Stayed closed 2.6 s while a6 stood there: waiting does not help. Standing at centre 951 did nothing |
| R26-2-3 | **They open again for somebody who goes up: a bluff** | Nib's centre y **≈ 477** (about the underside of the lower slab, 480) while falling up in the opening | B and C slide back to 920–969 and 1063–1111 in 0.17 s; gap 969–1063 is open ≈ 1 frame before or as Nib lands | 203.062–203.23 (a3, landed 203.194 at 986–1003), 226.253–226.42 (a6, landed 226.388 at 1006–1020) |
| R26-2-4 | **B chases Nib along lane 2** (kills presumably) | centre x **≈ 792** walking left in lane 2 (both attempts had jumped over B before) | B slides left 920 → **680** at **≈ 117 px/s**, 2.05 s, and stops at the slab's end, 680–729, for good. Half of Nib's speed | 206.973 → 209.03 (a3), 228.558 → 230.61 (a6) |
| R26-2-5 | **D hides** | centre x **≈ 660** walking right in lane 3 (range 656–664) | D sinks into the ceiling in 1–2 frames | 210.815–210.85 (a3), 230.697–230.73 (a6). A jump on the spot near it (a3, 211.5) brought nothing back |
| R26-2-6 | **D comes back behind Nib and E, F appear in front** (F kills) | centre x **≈ 780** in lane 3 (range 776–786), walking or in the air; moment T3 | Out in 1–2 frames. Nib stands in the gap 777–823 between D and E | 212.619 (a3, walking), 232.234 (a6, landing). F killed a3 |
| R26-2-7 | **Safe pockets of lane 3** (geometry) | — | 777–823 (46 wide) between D and E, 871–920 (49 wide) between E and F, 969–1017 between F and door. Box may overlap a group's foot by ≈ 5–8 px without harm | a3 stood at 817–831 beside E for 0.8 s; a6 stood at 886–900 for 1.2 s |
| R26-2-8 | **G sweeps lane 3 from the right** (kills presumably) | **timer: T3 + 1.95 s**, not Nib's place | Comes out of the right wall (1111), passes behind the door (hidden there) and over F, E, D, running left at **300 px/s** along the ceiling to the left wall, gone after ≈ 2.1 s. Does not turn | T3 + 1.94 (214.55, a3, already dead) and T3 + 1.95 (234.173, a6), though Nib's places and jumps differed. Left wall ≈ 236.2 |

All groups vanish at the next life and the triggers are armed again.

### Attempts (death = first frame in which Nib is gone)

| Attempt | Nib seen | End | How | Last box, buttons |
|---|---|---|---|---|
| a1 | 190.681 | **died 191.950** | Walked right; A came out under his feet | 631–651 on the surface; Right held |
| a2 | 193.989 | **died 195.961** | Walked left to the wall, then right, stopped at 617–634 (A came out beside him, harmless); jumped straight up at 195.526 and pressed Right only at the far point: came down on A | 654–680, y 497–529; Jump + Right |
| a3 | 197.564 | **died 214.087** | Got to lane 3; jump from pocket 777–823 with Right held to the end overshot the pocket 871–920 and landed on F | 914–929 on the ceiling; Right + Jump, released 214.02 |
| a4 | 215.495 | **died 216.228** | A jump on the spot, then walked right into A as it came out | 631–651; Right |
| a5 | ≤ 217.630 (hole) | **died 218.401** | Jump on the spot, then a tap of Right: released at 218.33, slid on into A | 631–646; none |
| a6 | 221.345 | **cleared 235.208** | | door |

After a death Nib does not come back by himself: the scene is reset ≈ 0.1 s after a button press (a3 press 215.058–215.094 → 215.192; a6 press 220.939 → 221.041, 2.6 s after
the death). Presses earlier than ≈ 0.9 s after the death did nothing. Nib is seen 0.2–0.4 s after the reset. (Inference from 5 cases.)

### Solution (owner, a6)

1. 221.574 jump from 600–614 with Right held: crosses the trigger in the air and flies over A, lands at 711–731 (222.044).
2. Run right in lane 1 and stop at the slab's end, 963–977 (223.41). B and C close above. Wait is free.
3. 226.02 tap Right, walk off the end, fall up at x 1000–1026 **towards the closed spikes**: they open, land 226.388 at 1006–1020.
4. Walk left to 977–994, 227.557 jump left over B (920–969), lands 883–903 (227.926).
5. Run left; from 228.558 B follows. Stop at the slab's end 674–689 (box half outside). 229.427 jump, steer left past the edge, fall up to the ceiling: lands 603–620 (230.097).
6. Walk right to 663–677: D hides. Go on to 691–706 and stop.
7. 231.801 jump right, land 783–809 (232.234): D, E, F out. Stand at 794–809.
8. 232.902 jump, Right from 232.97 and **released at 233.30**, lands exactly in the pocket at 886–900 (233.370).
9. Wait for G (seen 234.173). 234.574 jump straight, Right from 234.708: over G and F, lands 971–994 (235.042), run into the door: centre ≈ 1013 at 235.174, gone **235.208**.

**Tightest margins**
- Step 8: landing box must fit about 871–920, i.e. ± 17 px. a3 held Right ≈ 0.4 s in the air and came down 28 px too far; a6 held ≈ 0.33 s.
- Step 9: G reaches a Nib standing at 886–900 ≈ 0.7 s after it leaves the wall (T3 + 2.65 s). From landing at 777–823 that is all the time there is for two jumps or one jump over G. a6 jumped 0.40 s after G appeared.
- Step 5: B reaches Nib at 674–689 ≈ 1.95 s after the trigger. a3 left 1.5 s after it, a6 0.87 s.

### Observation versus inference

- **Solid:** gravity up, jump, speeds; R26-2-1 (6 of 6, four deaths); sizes and places.
- **Two attempts** (a3, a6), agreeing within ≈ 10 px or 1 frame: R26-2-2 … -6; speeds within 3 %.
- **R26-2-8 is a timer (inference, strong):** no common x, landing or jump moment fits both cases (they differ by 0.2–0.35 s), T3 fits within 1 frame.
- **Inference:** the trigger of R26-2-3 is height, not time: the closed time was 0.4 s (a3) and 2.8 s (a6).
- **Inference, the idea:** each thing seen is false. Open places close, closed ones open, the spikes left behind follow, hidden ones come back.

**UNKNOWN**
- Do B, C, D, E and G kill? Only A (four times) and F (once) touched Nib; same shape, so presumably yes.
- Do B and C open if Nib goes up near the right wall (x > 1063)? Both went up at centre 994–1013. What happens if he turns back?
- Does R26-2-4 also fire if Nib goes left without stopping, and does B go on if he turns back to the right? Not tried.
- Can G be avoided by reaching the door before T3 + 1.95 s? Not tried; a run with no waiting looks possible (≈ 240 px and two jumps).
- Does the room's bottom (626) kill or is it just a wall? Never touched.
- Would walking (not jumping) past 780 and on into E be stopped by E's base or be fatal? Not tried.

### Timestamps for the lead (c08)

1. **195.43–195.73** Nib upside down, jump goes down the screen. 2. **191.88–191.95** four groups out, A kills (also 218.33–218.40). 3. **223.41–223.58** B and C close; **226.22–226.42** they open.
4. **228.53–230.63** B chases to the slab's end. 5. **230.66–230.73** D hides; **232.20–232.24** D returns with E and F. 6. **213.62–214.09** overshoot, dies on F.
7. **234.14–235.21** G sweeps, jump over it, door. 8. **190.65–190.68** start; **238.35–238.58** next stage.

---

## S3 (upside-down staircase chased by stair saws; a patrolling saw that stops, grows and rolls after you; a second saw; a hanging saw that is thrown at the door) — cleared by the owner (`b05_l23_c08` → `c09`)

Owner's play, recorded passively. Times are s inside the named chunk; "c09" if not named. c09 0.000 = c08 241.877 (device clock).
**Recording hole: c08 239.986 → c09 0.089 = 1.98 s.** Window: Nib stands c08 **238.5**, enters the door c09 **35.10**.
**6 attempts, 5 deaths, clear.** The first death lies inside the hole (its debris and respawn are recorded). Clearing attempt 27.20 → 35.10 = 7.9 s.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Box = left–right x; "centre" = middle of the box.

### Gravity and Nib (measured here)

- **Gravity points up for the whole stage; it never flipped.** Nib hangs by the feet under surfaces: feet at the top, head down, the normal black sprite mirrored vertically
  (standing 14 × 40: feet on the ceiling line, narrow end down; arms spread at the top while airborne). Debris of a dead Nib still falls **down** (0.09, 2.2–2.9).
- Left / Right are **normal** (Right lit = x grows), Jump is normal but goes **down**, away from the ceiling.
- Walk 244 px/s (11.309 → 13.213: box 689 → 1154); same in the air (≈ 242). Jump: **57 px** away from the ceiling (head 374 → 431), apex 0.23 s, back on the same ceiling after ≈ 0.45 s
  (17.45 → 17.89; 22.33 → 22.79). "Falling" upward reaches ≈ 600 px/s (23.12 → 23.26). So: Part 1 movement with the sign of gravity changed.
- Top and bottom screen edges: never touched by a living Nib. The gap x 583–1017 in the upper terrain is open to the top; nobody went there.

### Layout at rest (c08 238.85, pixel rows read)

| Element | x | y | Notes |
|---|---|---|---|
| Upper left terrain | 160–583 | 0–143 | spawn ceiling = underside, y 143 |
| Stair block 1 | 249–297 | 143–191 | 48 × 48 |
| Stair block 2 | 297–343 | 191–240 | |
| Slab, upper half | 343–1303 | 240–289 | x 343–391 is the third step |
| Slab, lower half | 391–1303 | 289–337 | long walking ceiling, y 337 |
| Open right column | 1303–1440 | 143 and lower | the way round the slab's end |
| Upper right terrain | 1017–1440 | 0–143 | ceiling y 143, the door hangs on it |
| Door | 1017–1063 | 143–191 | hangs upside down; entered from the right |
| Passage between slab and upper terrain | 1017–1440 | 143–240 | only 97 high |
| Small saw 1 | centre 607 at the start | 337, radius ≈ 24 | lower half visible (337–360); patrols |
| Spawn | box 231–246 (217–231 in a3) | feet 143, head 183 | |

Walking surfaces, in order: y 143 → 191 → 240 → 289 → 337: each step is 48 px lower, so it needs one jump (57). Saws have the terrain's colour.

```
y 0   |######################|   (gap, hanging saw)   |#####################|
y 143 |######################|      column x 800       |#####################|   feet line of spawn and door
       N  [B1]                                         [DOOR]        <--- N comes back from the right
y 191      ^ [B2]
y 240          ^ [############ slab 343-1303 #####################]   ^
y 289             ^ [######### slab 391-1303 #####################]   |
y 337                 ---> walk right ---> (saw1) ---------> (saw2) --+
x     160  249 297 343 391        607            800   1017 1063 1233 1303  1440
```

### Rules

T = first frame in which stair saw 1 is visible. Centre = Nib's centre x.

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence (c09 unless noted) |
|---|---|---|---|---|
| R26-3-1 | **Inverted stage** (level rule) | — | gravity up, see above | whole stage; jump 17.42–17.89 |
| R26-3-2 | **Stair saws, one after the other** (kill) | first jump off the spawn ceiling: T comes **0.13 s** after the jump starts, at centre ≈ 250–254, feet y ≈ 200. Position or jump: not separable | saws of radius ≈ 23 push out of the underside of the spawn ceiling and of each step and stay, half visible: **T** x 200–246 (y 143–166), **T + 0.50 s** x 251–294 (191–214), **T + 1.00 s** x 297–343 (240–263), **T + 1.50 s** x 346–389 (289–311). Out fully within ≈ 0.10 s. It is a clock: Nib's place does not matter. They last until the reset | T = 1.085, 4.056, 8.266, 15.184, 27.732; each next one at +0.50 ± 0.01 in all attempts. Killed a2: stood still under block 2 from 1.82, saw 3 came 2.05–2.12 |
| R26-3-3 | **Small saw 1 patrols** (kills) | from the respawn (starts ≈ 0.1 s before Nib stands) | on the ceiling y 337, centre **598 ↔ 967**, ≈ 243 px/s, first to the right from 607; period ≈ 3.0 s | right turn 2.03, 5.10, 9.51, 16.22, 28.67; left turn 6.66. Killed a3 at 6.62 (Nib 563–577, saw 583–631 coming left) |
| R26-3-4 | **Saw 1 stops when jumped over** | Nib, in the air, has his centre at the saw's near (left) edge (saw centre − 24 ± 3) | stops dead and stays: centre 627 (a4), 658 (a5), 667 (a6). Meeting it on the ceiling does not stop it (a3) | stops 10.92, 17.52, 29.94 |
| R26-3-5 | **Then it grows …** | clock: ≈ **0.55 s** after the stop (Nib then at centre 742–773, back on the ceiling for 0.2–0.3 s) | radius 24 → **74** in ≈ 0.9–1.0 s around the same centre; visible to y **411** | 11.48 → 12.39, 18.09 → 19.0, 30.47 → 31.4 |
| R26-3-6 | **… and rolls after Nib** (kill presumed) | end of the growth | at once to the right, ≈ **295 px/s** (faster than Nib's 244), exactly **192 px** (4 cells) in ≈ 0.65 s, then rests for good: 743–894 (a4), 774–926 (a5), 783–934 (a6). Bluff for a Nib who keeps walking: he was ≈ 250–300 px ahead at the start of the roll | 12.41 → 13.05, 19.03 → 19.69, 31.43 → 32.08 |
| R26-3-7 | **Small saw 2 comes out in front of Nib** (kills) | centre passes **≈ 1155** (± 5) on the slab's underside; not at 1124 (a5 stood there 0.7 s) or 1150 | centre 1233, box 1209–1257, y 337–360; out in ≈ 0.10 s; does not move or grow. A running Nib has ≈ 0.2 s from trigger to contact | first visible 13.246, ≈ 21.00, ≈ 32.11. Killed a4 at 13.37 (box 1186–1206, Right held). a5 stood at 1186–1200 beside it safely for 0.4 s |
| R26-3-8 | **Hanging saw comes down on a column** (bluff first) | same clock T | centre x 800, radius ≈ 50, column 789–811. Lowest point y 49 at **T + 2.3 s**, sinks at **≈ 30.5 px/s**, stops at lowest point **217–220** (centre y 168) at ≈ T + 7.9 s | y 49 at T + 2.28 / 2.31 / 2.31 / 2.31 (a3–a6); 160 at 21.17; rest ≈ 23.05 |
| R26-3-9 | **Hanging saw flies at the door side** (kills) | clock: **1.40–1.42 s** after Nib's feet reach the upper right ceiling (y 143); equally 1.76 s after centre 1340 in the open column | leaves the column (which stays) and flies straight right at **≈ 450 px/s**, at whatever height it has (centre y 168 in a5, 147 in a6); passes over the door and leaves the picture at the right. Does not home in | landing 23.30 → launch 24.72; landing 33.63 → launch 35.04. Killed a5 at 25.64 (Nib standing 1254–1269, saw edge 1257) |
| R26-3-10 | Door | Nib's centre ≈ 1065 from the right | Nib inside and grille shut at once; the passing saw no longer matters | 35.084 → 35.118 |

All traps reset at a death: ≈ 1.1–1.35 s after it the pieces are drawn together at the spawn, Nib stands ≈ 0.3 s later.

### Attempts

| # | Nib stands | End | How it ended | Buttons |
|---|---|---|---|---|
| a1 | c08 238.5 | **death in the hole**, ≈ c08 240.8–241.1 (inferred from reset at c09 0.23) | **UNKNOWN.** Last seen c08 239.986 walking right against block 1 (226–251). At c09 0.089 only debris at the bottom, and **no stair saw visible**, although they stay after every other death | Right from 239.92 |
| a2 | 0.55 | **2.15** | stair saw 3 (R26-3-2) while standing still under block 2, box 300–314 | R .85, RJ .95–1.07, R 1.42, RJ 1.52–1.62, nothing from 1.65 |
| a3 | 3.59 | **6.62** | small saw 1 coming left, Nib standing 563–577, no jump | R from 3.82, J 3.92, 4.33, 4.56 (early, hit the step), 4.83, 5.23; taps of R 5.86, 6.33 |
| a4 | 8.00 | **13.37** | ran into small saw 2 (R26-3-7) | R from 8.17, J 8.13, 8.40, 8.67, 8.90, 9.11, 9.34, 9.54, 10.74; R held from 10.5 to the death |
| a5 | 14.72 | **25.64** | hanging saw (R26-3-9) while resting at 1254–1269 | J 15.05, 15.48, 15.75, 16.02, 16.22, 16.42, 16.65, 17.46, 22.34; L taps 24.02, 24.66 |
| a6 | 27.20 | **cleared 35.10** | | J 27.60, 27.93, 28.17, 28.37, 28.60, 28.81, 29.00, 29.81, 32.71; L held 33.71 → door |

Two jumps per step are often seen: the first is cut short by the next step's side or lands back on the same step.

### Solution (owner, a6)

1. 27.60 jump with Right held, on to block 1; go on without a rest, about one step per 0.5 s: y 337 reached at ≈ 29.2 (T + 1.5 s, level with the fourth stair saw).
2. Run right. 29.79 jump at centre ≈ 605 with saw 1 ≈ 95 px ahead and coming; over it, land 30.27 at centre 724. (a4 jumped ≈ 112 px ahead, a5 ≈ 63 px: both good.)
3. Keep Right held: the saw grows and rolls but does not catch up. Let go at 32.05, stop at 1171–1186, saw 2 comes out at 32.11.
4. 32.70 jump from centre ≈ 1195 over saw 2, land 33.14 at centre 1308 (the slab ends at 1303), run off the end.
5. Nib falls **up** the open column, Right held to centre ≈ 1404, feet on y 143 at 33.63.
6. 33.71 hold Left without a stop, 1.4 s to the door: in at **35.10**. The hanging saw left the column at 35.04 and reached the door's left edge at ≈ 35.42.

**Tightest margin:** landing → door. The saw launches 1.40 s after the landing and its edge needs ≈ 0.37 s to the door: ≈ **1.8 s** in all; a6 used 1.47 s, margin ≈ **0.3 s**.
Waiting on that ceiling is death by geometry (computed, not tried): the passage is 97 high, the saw at rest height fills y 117–217, Nib is 40. Other margin: stairs, 0.5 s per step.

### Evidence

R26-3-1 c09 17.42–17.89 jump down and back, over the saw · R26-3-2 c09 1.99–2.22 saw 3 kills a standing Nib · R26-3-3 c09 6.46–6.70 saw 1 kills · R26-3-4 c09 17.49–17.69 saw stops under Nib ·
R26-3-5 c09 11.45–12.38 growth · R26-3-6 c09 12.41–13.05, 31.43–32.08 roll · R26-3-7 c09 13.21–13.41 saw 2 comes out and kills; 20.93–21.10 trigger standing · R26-3-8 c09 17.49–23.1 descent ·
R26-3-9 c09 24.69–25.66 launch, kill · R26-3-10 c09 34.95–35.15 launch and door together.

### Observation versus inference

- **Solid** (4–5 attempts): stair clock, patrol path and speed, hanging saw's clock. **Three attempts:** stop, growth, roll, saw 2. **Two attempts:** launch delay and speed.
- **Inference:** the growth runs on a clock from the stop (0.55 s; x would also fit within ≈ 30 px). The launch runs on a clock from an event near the landing; the event itself
  (landing, crossing x ≈ 1303–1340, or height) cannot be separated, because both attempts fell along nearly the same path. It is not a fixed place of Nib at launch (1285 in a5, 1078 in a6) and not a clock from T (T + 9.5 / + 7.3 s).
- **Inference:** idea of the stage: stairs say "hurry", saw 1 says "keep running", saw 2 punishes exactly that; the hanging saw looks like a slow ceiling trap and punishes a rest before the door.

**UNKNOWN**
- How a1 died, and whether it died before the stair saws started. If R26-3-2 needed only the jump, a1 may never have jumped. The small saw is also ≈ 45–75 px behind its expected place at c09 0.09–0.22 (≈ 0.2–0.3 s), unexplained.
  Exactly one death fits in the hole (death → standing again takes ≈ 1.4–1.6 s); check against the game counter.
- Does the grown saw kill, and can Nib be caught by it when he stops after the jump? Nobody touched it. Does jumping back over it matter?
- What if saw 1 is never jumped over (waiting to the left of it)? Does landing behind it from the other side stop it too?
- Can the flying saw be dodged (e.g. by a jump in the open column), and is the ceiling safe afterwards? Not tried.
- Does the gap x 583–1017 in the upper terrain kill a Nib who falls up through it? Not tried.

### For the lead: proving timestamps (c09, s)

2.02–2.19 · 6.56–6.66 · 13.21–13.41 · 17.42–17.89 · 18.06–19.70 (grow, roll) · 24.69–25.66 · 34.95–35.15 · and 0.09–0.55 (debris and respawn after the unseen death a1).

---

## S4 (a slow Nib under one long ceiling; the door runs away four times and each flight sends a saw) — cleared by the owner (recording `b05_l23_c09`)

Owner's play, recorded passively. Times are c09 s. Window: transition (two eyes, then jagged teeth opening) 72.5–74.3, Nib standing from **74.347**,
Nib gone into the door at **153.362**, door shut 154.07, ad from ≈ 155. "AD-FREE!" pop-up 181.5–182.7, transition to S5 from 183.1.
**7 attempts, 6 deaths, clear.** Spawn to clear 79.0 s; clearing attempt 136.955 → 153.362 = 16.4 s. Progress dots show 4 of 5 filled.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes (± 3 px). Play-relevant recording holes (s): 99.546 (0.10), 115.235 (0.37), 131.175 (0.37),
141.950 (0.25), 147.314 (0.37). No death or trigger lies inside a hole.

**Nib is upside down** (checked on pixels): his two legs touch the ceiling, the head hangs below. Standing 14 × 37, y 337–374 (feet 337). Walk / air pose 26 × 31, y 346–377;
the foot edge of that pose sits 9 px off the ceiling, so compare like poses.

### Movement

| Quantity | Value | Evidence |
|---|---|---|
| Walk | **61 px/s**, both directions (8 fits: 60.6–62.6). About **a quarter of the normal 242** | R26-4-1 |
| Horizontal speed in the air | the same 61 px/s (fit 80.7–85.5, mostly jumping) | R26-4-1 |
| Jump | away from the ceiling, i.e. **down the screen**: 57 px; apex ≈ 0.20 s, back on the ceiling ≈ 0.42 s after leaving it. Height, duration and implied gravity (≈ 2350 px/s²) are the normal jump, mirrored | R26-4-2 |
| Left / Right | normal, not swapped | R26-4-1 |
| Gravity | always up in this stage, never flips | all attempts |
| Jump button | Nib leaves the ceiling within one frame. Height does not depend on the hold (67–668 ms). Presses in the air do nothing and are not buffered: a press ≈ 1 frame before landing gave no jump (100.213, cost a3), and holding through a landing gave no second jump | R26-4-2, -3 |

### Layout at rest (74.9 s)

| Element | x | y | Notes |
|---|---|---|---|
| Ceiling slab | 160–1440 (whole play width) | 289–337 (48 thick) | Nib hangs under it; empty above and below |
| Left end wall | 160–200 | down to 383 | 46 below the slab |
| Right end wall | 1400–1440 | down to 383 | as above; can be jumped round (a1) |
| Door, start | 1017–1063, centre **1040** | 337–383 | hangs upside down from the ceiling, 46 × 46 |
| Spawn | box 1180–1194, centre **1187** | feet 337 | 147 px right of the door centre |
| Saws | none visible at rest | | half disc 48 wide, 23 deep (y 337–360), centre on the slab's lower face, terrain colour |
| Block | not visible at rest; later 537–631 | 397–443 | 94 × 46, 60 px below the slab |

Colours: air (169, 101, 64), terrain / saw / block (58, 12, 149), door inside (200, 200, 200), Nib black.

```
y 289 ######################################################################
y 337 ##|      [D5]  [D4]      [D3]       [D2]        [D1]     N          |##
y 383 ##|                                                                 |##   end walls
y 397      [block]  (only after a jump near D5)
x    200   512   560       752        896         1040     1187         1400
```

### Rules

T = first frame in which the door moves. N = Nib's centre x.

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R26-4-1 | **Slow motion walk** (stage rule) | — | 61 px/s; nothing can be outrun (saw 600) | fits over 75.3–76.8, 110.0–113.2, 150.5–153.3 and five more |
| R26-4-2 | **Mirrored normal jump** | Jump while on the ceiling | see Movement | 77.573, 109.386, 149.553 |
| R26-4-3 | **No jump buffer** | Jump in the air | ignored | 82.218, 99.546, 100.213 |
| R26-4-4 | **The door runs away, 4 times** | N comes within **≈ 85 px** of the door centre (walking left, on the ceiling or in the air) | door slides left at **600 px/s** along the ceiling and stops: **1040 → 896 → 752 → 560 → 512** (−144, −144, −192, −48; 0.24, 0.24, 0.32, 0.08 s). After the fourth it stays and can be entered | table below |
| R26-4-5 | **Saw 1, left → right** (kills) | door flight 1 | comes out of the left end wall at T + 0.10 s, **600 px/s** along the ceiling, passes behind the door, goes into the right wall ≈ T + 2.1 s. Meets N ≈ 1035 at T + 1.45 s | 7 of 7; killed a3 |
| R26-4-6 | **Saw 2, right → left** | door flight 2 | out of the right wall at T + 0.10 s, 600 px/s, into the left wall ≈ T + 2.1 s. Meets N ≈ 930 at T + 0.83 s | 5 of 5; killed nobody |
| R26-4-7 | **Saw 3, left → right, with a false stop** (kills) | door flight 3 | out of the left wall at T + 0.10 s, 600 px/s; **stops at x 655 (631–680) from T + 0.87 to T + 1.50 s** (≈ 0.6 s), i.e. just right of the door, between it and Nib; then goes on right at 600 px/s. Pure timer: same pause with N at 776, 784, 818, 742 | 5 of 5 (pauses from 95.636, 108.684, 122.320, 131.877, 144.540); killed a2 and a5 |
| R26-4-8 | **Saw 4, right → left** (kills) | door flight 4 | as saw 2. Meets N 555 at T + 1.5 s, N 690 at T + 1.25 s | 3 of 3 (a4, a6, a7); killed a4 and a6 |
| R26-4-9 | **Hidden block under the last jump** | **Jump** pressed near the last door: N 567 (a4), N 628 (a6). **Not** at N 673 (a7) | block 537–631, y 397–443 appears complete within 0–1 frame of the jump, only 60 px below the ceiling; Nib's head hits it and the jump is cut from 57 px to ≈ 17–20 px and from 0.42 to **0.13–0.17 s**: he is back on the ceiling when the saw arrives. Stays until the reset. The block itself does not kill | 113.297, 135.185; counter-example 149.553–149.99 |
| R26-4-10 | **Right screen edge kills** | N ≈ 1439, i.e. the centre reaches x 1440 | Nib jumped under the right end wall, hung on its lower face (feet 383) and stood there unharmed at N 1433 for 0.5 s; walked right again and burst about 0.1 s later | a1, 86.880–86.980 (once) |

**Door flights: N at T** (door centre before the flight in brackets)

| Attempt | 1 (1040) | 2 (896) | 3 (752) | 4 (560) |
|---|---|---|---|---|
| a1 | 76.187, N 1124 | – | – | – |
| a2 | 89.421, 1124 | 91.759, 981 | 94.767, 836 | – |
| a3 | 99.110, 1122 (air) | – | – | – |
| a4 | 103.121, 1124 | 105.477, 982 | 107.851, 836 | 112.026, 644 |
| a5 | 116.739, 1127 | 119.114, 978 | 121.450, 836 | – |
| a6 | 126.296, 1124 | 128.637, 979 | 131.009, 839 | 134.150, 642 |
| a7 | 138.943, 1127 | 141.316, 978 | 143.674, 836 | 148.617, 644 |

Distance to the door centre: 82–87 px in all 20 flights.

### Attempts (death = first frame in which Nib has burst)

| Attempt | Standing | End | Cause | Last box, buttons |
|---|---|---|---|---|
| a1 | 74.347 | **86.980** | jumped saw 1 (77.573), then turned round and walked / jumped right to explore; left the screen on the right (R26-4-10) | 1426–1440 (clipped), feet 383–394, Right |
| a2 | 88.418 | **96.436** | jumped at 95.636 while saw 3 was standing still, landed, stood still; the saw started again (R26-4-7) | 777–791 standing, nothing held |
| a3 | 97.774 | **100.582** | four jumps while walking, the fourth (99.779) too early; landed 100.213 and pressed one frame too soon (no jump); saw 1 came 0.3 s later (R26-4-5) | 1023–1049, Left |
| a4 | 102.086 | **113.530** | jumped saw 4 at N 567: block, jump cut short, saw (R26-4-9, -8) | 540–569, Left + Jump |
| a5 | 115.235 | **123.187** | stood at N 818 and never jumped saw 3 | 811–826 standing, nothing held |
| a6 | 125.226 | **135.484** | stopped at N 627, jumped at 135.150: block again, saw 4 | 629–654, Right + Jump |
| a7 | 136.955 | **cleared 153.362** | | door |

After a death Nib is rebuilt from specks: standing again 1.2–2.0 s after the burst. Everything resets (door back at 1040 ≈ 0.3 s before Nib stands).

### How each saw is beaten

Nib is clear of a saw (feet below y 360) from ≈ 0.04 to ≈ 0.37 s after he leaves the ceiling; a saw overlaps his width for only ≈ 0.11 s.
So the jump must start **≈ 0.05–0.25 s before the saw reaches him** (inferred window ≈ 0.2 s). Seen in 15 successful jumps:

| Saw | Jumps that worked (start, N) |
|---|---|
| 1 | 77.573 (1082), 90.623 (1050), 104.306 (1052), 118.110 (1042), 127.700 (1036), 140.246 (1044) |
| 2 | 92.528 (933), 106.144 (938), 119.744 (942), 129.270 (942), 141.917 (942) |
| 3 | 109.386 (776, standing), 132.510 (742), 145.209 (742) — all after the saw had started again |
| 4 | 149.553 (673, moving right) |

### Solution (owner, a7)

1. 137.639 hold Left. 138.943 at N 1127 the door flees and saw 1 comes from the left; **jump 140.246** (T + 1.30), keep Left held.
2. 141.316 at N 978 door flight 2, saw 2 from the right (behind Nib); **jump 141.917** (T + 0.60).
3. 143.674 at N 836 flight 3. Walk on towards the standing saw; it starts again at 145.14; **jump 145.209** (T + 1.54).
4. 146.68–147.81 a detour right to N 690 (not needed for anything seen), back left.
5. 148.617 at N 644 flight 4. Release at once and **go back right** from 148.918; **jump 149.553** (T + 0.94) at N 673, right of the block's column; saw 4 passes. No block.
6. 150.455 hold Left for 2.9 s: no further flight or saw; Nib enters the door at N 541 (box edge overlapping the door), **153.362**.

**Tightest margin:** the retreat at saw 4. Walking 61 px/s, Nib gains at most ≈ 70 px before the saw arrives, and the safe zone starts somewhere in N 628–673 while the trigger is at 644.
a7 lost 0.30 s before turning and had just enough. Saw 2 gives the shortest warning: 0.83 s, from behind.

### Observation versus inference

- **Solid** (3–7 attempts, agreeing within 1 frame / 5 px): walk speed, jump, door stops, trigger distances, saw speed, directions, the pause of saw 3.
- **Two attempts:** the block (place and size identical).
- **Inference:** the block is triggered by jumping while near or over its column (a6's box 614–643 still overlapped 537–631; a7's 660–686 did not). It is not tied to the saw's place (saw at 680–726 in a4, 803–871 in a6).
- **Inference:** "85 px from the door" and "fixed x 1125 / 980 / 837 / 644" describe the data equally well; Nib never came from the left.
- **Inference:** idea of the stage: a slow Nib chases a door that always moves on; the same lesson (jump the saw) is varied by direction, a false stop, and at last a block that punishes the jump unless you step back first.

**UNKNOWN**
- Exact N limit of the block (between 628 and 673), and whether it would also appear for a jump left of the door or without saw 4.
- Does the left screen edge kill? What happens if Nib passes the door on the left side? Never tried.
- Can one avoid saw 4 by standing under the end walls or on the far side of the door? Never tried.
- Does touching the saw while it stands still kill? Never touched (nearest: a7, box 737 against saw edge 680).
- What triggers the exact edge death: only one case, box clipped by the screen; ± 5 px.

### Evidence IDs

R26-4-1 … R26-4-10 as in the rules table, all chunk c09 (`b05_l23_c09`). For checking:
**76.19–76.47** (door flees, saw 1 appears), **86.88–87.01** (edge death), **95.64–96.44** (saw 3 stands still, starts again, kills a2), **100.21–100.58** (press too early, saw 1 kills a3),
**113.26–113.53** (block, saw 4 kills a4), **135.12–135.48** (the same, a6), **148.62–149.99** (step back, jump without a block), **153.30–153.43** (enters the door).

---

## S5 (hop from hanging pillar to hanging pillar; moving square portals send Nib on; pillars and the door slide away) — cleared by the owner (recordings `b05_l23_c09` + `b05_l23_c10`)

Owner's play, recorded passively. "c9" / "c10" = seconds in that chunk. The chunks' clocks differ by 241.971 s (time on c9's clock = c10 time + 241.971, from the two `t0`).
Nib first stands **c9 185.041**, gone into the door **c10 101.099**, door inside shut 101.67, black 103.1, ad. Spawn to clear 158.0 s; clearing attempt c10 81.365 → 101.099 = 19.7 s.
**22 attempts, 21 deaths, clear.** Besides that **16 portal trips** that look like deaths (Nib bursts) but are not.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Hole between the chunks: c9 239.996 → c10 0.088, 2.06 s (see a10).
Other holes in play: c9 194.82–195.12 (a3's end), 205.64–206.03, 227.80–228.10; c10 12.84–13.08, 18.02–18.31 (a13's end), 28.17–28.28, 28.65–28.77, 33.71–34.01, 44.34–44.59, 53.68–53.85, 92.84–93.08.

### Nib and movement (checked on frames)

| Quantity | Value | Evidence |
|---|---|---|
| Body | upside down: two legs on top touching the underside, head down. Standing 14–17 × 40, jump / fall pose 26–29 × 32 with arms out | all |
| Gravity | **up** during the whole stage, never flips | all |
| Walk, air speed | **≈ 243 px/s** (27 clean fits, 239–250). Normal, not S4's 61 | c9 186.29–187.10, c10 34.75–35.15 |
| Left / Right | **normal, never swapped**: 821 of 821 moving frame pairs with one direction held go the right way, before and after deaths, screen shakes and portals | both chunks |
| Jump | down the screen, feet 431 → 494 (63 in changed pose, about 57 like for like), far point +0.23 s, back at the start height +0.44 s. Hold length 0.07–0.9 s makes no difference. Jump in the air: nothing | 40+ jumps |
| Falling up | capped at **≈ 600 px/s** (20 px per frame) | c9 186.80–187.33 |
| Block → pillar | jump from a block with Right held, 431 → 143: ≈ 1.0 s, up to ≈ 220 px sideways | c10 81.73–82.8 |
| Sides of pillars | solid: Nib slides up along them, box 1040–1069 at pillar 3 | c10 72.0–72.1 |
| Top screen edge | **kills** (only killer seen here). Nib leaves at the top; burst and screen shake ≈ 0.13 s after his feet pass y ≈ 50 | all 21 deaths |

### Layout at rest (c9 185.5). Play width 160–1440.

| Element | x | y | Notes |
|---|---|---|---|
| Left wall | 160–294 | 0–431 | Nib starts under it |
| Spawn | box 269–283, centre **276** | feet 431 | |
| Pillar 1 | 489–537 (48 wide) | 0–143 | moves to 440–489 |
| Pillar 2 | 777–823 | 0–143 | dodges and comes back |
| Pillar 3 | 1066–1111 | 0–143 | never moves |
| Right terrain | 1351–1440 | 0–143 | its left half 1351–1400 is the door's column and moves with the door |
| Door | about 1351–1400 outer, 1357–1394 inside | 143–191 | hangs under the column, upside down |
| Block 2 / 3 / 4 | 537–631 / 871–969 / 1209–1303 | 383–431 | floating; Nib hangs under them |
| Portal squares | none at rest | 103–137, pulsing to 100–140 | 37–43 square, concentric squares in terrain colour on air; they pulse in size |

```
y0   |wall|      |P1|           |P2|            |P3|           |##|##|
y103 |    |   [p1]->          ->[p2]         ->[FAKE]  [p4]    |##|##|
y143 |    |      |__|           |__|            |__|           [D ]___
y383 |    |        [block 2]        [block 3]         [block 4]
y431 |_N__|        [_______]        [_______]         [_______]
     160-294     489  537-631   777   871-969   1066  1209-1303  1351-1440
            no surface above the gaps: open sky = death
```

### Rules

Trigger lines T1–T4 are crossed while falling up. Feet y is Nib's top edge in the air pose, corrected back from the first moved frame.

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R26-5-1 | **Pillar 1 slips left** | **T1:** feet rise past y **≈ 388** (386–393) after leaving the left wall; x does not matter (centre 316–436) | 489–537 → **440–489** at 300 px/s, 0.16 s; stays until death. A jump aimed at its old place misses to the right | 22 of 22 attempts |
| R26-5-2 | **Portal 1 arrives** | timer: T1 | comes out of the left wall at T1 + 1.25 s, 300 px/s to the right, rests at **349–386** from T1 + 1.5 s. Comes even if Nib is already dead | all lives long enough, e.g. c9 204.97–205.21 |
| R26-5-3 | **The square is a portal, not a killer** | Nib's box touches it, at rest or still moving | Nib bursts into specks, these drift, gather and rebuild him under the **next block 0.70–0.74 s** later, at full control. No shake, no reset: pillar 1 stays moved, the square stays | **16 of 16**; moving: c9 226.495 (pad 340–374) |
| R26-5-4 | Portal targets | | 1 → block 2, centre **564**; 2 → block 3, centre **898**; 4 → block 4, centre **1233** | 9 / 5 / 2 trips |
| R26-5-5 | **Pillar 2 dodges and returns** | **T2:** feet rise past y **≈ 435** right of block 2 | 777–823 → **729–774** in 0.16 s (300 px/s), waits ≈ 0.12 s, starts back at T2 + 0.30 s, home at **T2 + 0.45 s**. Nib arrives ≈ T2 + 0.5 s, so the **original** place is right and correcting to the left kills | every flight, e.g. c9 209.84–210.27; also after walking off the block without a jump (c10 9.77–10.2), so it is a timer, not Nib's height |
| R26-5-6 | **The portal moves on to pillar 2** | timer: T2 + 1.23 s | the same square leaves 349, 300 px/s right, behind pillar 1, rests at **686–723** (left of pillar 2) from ≈ T2 + 2.35 s | c9 230.04–231.14, c10 30.00–31.11, 48.17–49.27, 67.93–69.03, 87.71–88.80 |
| R26-5-7 | **It moves on again and becomes a fake** | **T3:** feet rise past y ≈ 435 right of block 3; timer T3 + 1.23 s | 686 → **971–1014** (left of pillar 3), 300 px/s, at rest ≈ T3 + 2.2 s. **Does nothing:** Nib passed right through it (box 991–1020, overlapping 991–1014 for about 4 frames) and died at the top | move: c10 36.29, 53.08, 94.05. Harmless: **c10 38.02–38.22 (once)** |
| R26-5-8 | **The real third portal** | timer: T3 + ≈ 3.1 s | a second square slides **down from the screen's top** on the right of pillar 3, at rest at **1163–1206** at T3 + ≈ 3.5 s. Goes to block 4 | c10 38.12, 55.2–55.35, 96.15–96.32; used 56.421, 97.321 |
| R26-5-9 | **The door runs away** | **T4:** feet rise past y ≈ 421 right of block 4 (centre 1318 and 1351) | door and its column slide left 1351 → **1257–1303** at 300 px/s, 0.31 s; the rest 1400–1440 stays, so a 97 px hole opens where the door was. Stays there, can be entered | 2 of 2: c10 58.79–59.10 (a17 died in the hole), 100.69–101.00 (clear) |

Nothing else kills in this stage. At death everything resets: pillars home, squares gone, Nib under the left wall, whichever block he had reached.

### Attempts

End = screen shake, i.e. the burst at the top edge (± 1 frame). "Legs" = portal trips made. Sideways places are Nib's centre.

| Attempt | Standing | End | Legs | How it ended |
|---|---|---|---|---|
| a1 | c9 185.041 | **187.464** | 0 | jumped with Right held to pillar 1's old place; it slid left, passed right of it (510) |
| a2 | 189.369 | **192.544** | 0 | explored left; then missed pillar 1 on the left (Left pressed in the air) |
| a3 | 193.981 | **≤ 195.117** (hole) | 0 | walked off the wall; left of pillar 1 (416) |
| a4 | 196.620 | **197.690** | 0 | walked off; straight up at 316–330 |
| a5 | 199.628 | **200.831** | 0 | walked off; 369 |
| a6 | 202.502 | **210.805** | 1 (206.529) | leg 2: pressed Left in the air beside pillar 2 and missed it on the left (734) |
| a7 | 212.310 | **220.146** | 1 (216.135) | same (736) |
| a8 | 221.583 | **223.390** | 0 | 404, short of pillar 1 |
| a9 | 224.691 | **235.017** | 2 (226.495, 231.975) | leg 3: short of pillar 3, slid up its left side (1054) |
| a10 | 236.688 | **c10 0.416** | 1 (c9 238.826) | leg 2: 751, left of pillar 2 |
| a11 | c10 2.084 | **3.655** | 0 | 421, short of pillar 1 |
| a12 | 5.860 | **10.573** | 1 (8.600) | leg 2: walked off block 2, pressed Right too late (725) |
| a13 | 11.844 | **14.281** | 0 | stood on pillar 1, jumped left for the portal **too early** (T1 + 0.7 s); it came out 0.1 s too late |
| a14 | 15.952 | **≤ 18.408** (hole) | 0 | the same, T1 + 0.75 s |
| a15 | 19.847 | **21.382** | 0 | 428, short of pillar 1 by a few px |
| a16 | 22.719 | **38.391** | 2 (25.661, 31.808) | leg 3: stood under pillar 3, jumped left into the **fake** square, flew through it |
| a17 | 40.962 | **59.627** | 3 (43.905, 49.904, 56.421) | leg 4: Right held towards the door; it slid left, Nib went up through the hole (1385) |
| a18 | 60.881 | **72.244** | 2 (64.323, 69.535) | leg 3: walked off block 3, stopped by pillar 3's left side (1054) |
| a19 | 73.547 | **75.184** | 0 | 430, just left of pillar 1 |
| a20 | 76.487 | **77.557** | 0 | walked off; 430 |
| a21 | 78.959 | **80.062** | 0 | walked off; 398 |
| a22 | 81.365 | **cleared 101.099** | 3 (84.305, 89.303, 97.321) | door |

Totals by cause: pillar 1 missed 11 (a1–a5, a8, a11, a15, a19–a21), portal 1 jumped for too early 2 (a13, a14), pillar 2 missed 4 (a6, a7, a10, a12), pillar 3 missed 2 (a9, a18), fake square 1 (a16), door's hole 1 (a17) = **21**.
Portal trips: 1 + 1 + 2 + 1 + 1 + 2 + 3 + 2 + 3 = **16**. Bodies seen under a block or wall: 22 + 16 = 38.

**How deaths and portals were told apart:** after a death the screen shakes, squares vanish, pillar 1 is back at 489, Nib starts at 276 ≥ 1.2 s later, only after a button press (reset ≈ 0.1 s after it; earliest seen 1.0 s after the death).
After a portal there is no shake, squares stay, pillar 1 stays at 440 and Nib stands under the next block 0.7 s later without any press.
**The hole between the chunks** cannot hide a life: portal 1 is at rest on both sides of it, and death + reset + leg 1 takes at least ≈ 3.7 s (fastest parts seen) against 2.06 s.

### Solution (owner, a22, c10)

1. 81.731 jump from 266–280, Right until 82.40: feet pass the line, pillar 1 slides to 440–489; let go early, land on its underside at **451–466** (82.8). Landing works with the centre ≈ 433–496.
2. Wait there ≈ 1 s. Square arrives 83.77. 83.838 jump, then Left: touches it 84.305 → block 2 (84.973).
3. Walk to the block's right end (611–626), 86.043 jump + Right, let go ≈ 86.7, **do not react to pillar 2's dodge**: land at 800–814 (87.0).
4. Wait for the square (87.71–88.80). 88.835 jump, Left: 89.303 → block 3 (89.969).
5. 92.375 jump from 957–971 + Right → pillar 3 at 1089–1103 (93.31).
6. **Ignore the square on the left** (rests 94.98). Wait for the second one from above (96.15–96.32). 96.853 jump, Right from ≈ 97.05: 97.321 → block 4 (97.990).
7. Walk to the end of block 4 (1294–1309), 100.196 jump with Right to centre ≈ 1353; 100.697 at the line the door runs: **press Left**, follow it to centre 1282, enter from below **101.099**.

**Tightest margins:** leg 1 landing (a19 and a20 missed with centre 430, a7 landed at 433); pillar 2 and 3 are 46 wide, so the window is about the pillar plus ± 7 px;
leg 4 needs ≈ 70 px to the left within 0.4 s after the trigger. Nothing forces Nib on: waiting under pillars and blocks is free (up to 2 s seen, c10 35.55–37.59).

### Observation versus inference

- **Solid:** gravity, speeds, controls, R26-5-1 … -6, portals 1 and 2, all death causes.
- **Two or three cases:** portal 4 (2 trips), its timer (3), the door's flight (2, same size and speed).
- **Once:** the square at 971–1014 does nothing (a16).
- **Inference:** "T + 1.23 s" is a timer. The delay is the same whether Nib stands, has died or jumps.
- **Inference:** T1–T4 are invisible lines or zones a little above the blocks' undersides (y 431). Walking off without a jump triggers them too. The exact left / right limits are unknown; standing under a block (feet 431) does not trigger.
- **Inference, the idea:** the squares look like a killer and burst Nib, yet are the only way on; twice the square left of the pillar is right, the third time it is a fake and the true one comes on the right; every platform moves just after take-off, the second one only as a bluff.

**UNKNOWN**
- Does the left square at pillar 3 stay dead after the right one has come? Not tried.
- Does the bottom of the screen or the left / right edge kill? Never reached (a2 went only to centre 176).
- Can a gap be crossed without the portal (pillar → next block)? Never tried; pillar 1 → block 2 looks impossible with gravity up.
- What does portal 1 do if touched again in legs 2–4? Not reachable in practice.

### Evidence IDs

R26-5-1 … R26-5-9 as in the rules table.

**Timestamps for the lead**

1. **c9 206.36–207.23** touch the square, burst, rebuilt under block 2, no shake (portal). Compare **c9 187.33–187.50** (death at the top, shake) and 189.07–189.37 (reset).
2. **c9 186.73–186.93** pillar 1 slips left. 3. **c9 209.80–210.30** pillar 2 dodges and returns.
4. **c9 230.00–231.15** the square travels from pillar 1 to pillar 2 under its own timer.
5. **c10 37.92–38.22** Nib flies through the fake square; at 38.12 the true one comes down from the top.
6. **c10 96.15–96.35, 97.22–97.49** the true one on the right, used. 7. **c10 58.79–59.60** door runs away, Nib dies in the hole.
8. **c10 100.66–101.10** door runs, Left, clear.
