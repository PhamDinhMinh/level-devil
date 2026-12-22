# Reference L29 — measured notes (Batch 06, owner's play, passive recording)

Status: **5 / 5 stages measured.** Recorded 2026-12-22, the owner played, Claude recorded passively: S1–S3 at 16:22–16:28, S4 and S5 at 16:56–17:01 (all
cleared). Five agents measured one stage each; the lead read frames of every stage ("Cross-check").
Captures: `~/qaplay-runs/batch06/b06_l29_c01` … `c04` and `b06_l29s4_c01` … `c03` on the home Mac only (not in git); below "c01" … "c04" and "d01" … "d03". These notes are meant to be enough without the
video. The scripts and pictures sat in a session scratch folder and may be gone.

## Level summary: one small spike (reference Part 2, door 13)

One idea: **a bare room with one small spike (or one small group) in it, and the spike is never just that.** Nib moves as always: 244 px/s, jump 57 px.

| Stage | Task | Tricks | Lives seen | Deaths | R-IDs |
|---|---|---|---|---|---|
| S1 | Three small spikes on a flat floor | They split up: one runs at him, one ahead to his landing place, one after him from behind; a block is suddenly there; all sweep out and come back | 25 | 24 | R29-1-1…12 |
| S2 | One small spike in the middle | It is the tip of a pyramid that rises, hangs, grows teeth underneath, falls; the way is over its steps, and their spikes come back behind him | 3 | 2 | R29-2-1…9 |
| S3 | One small spike on a plank | It comes at him, a ceiling nobody can see keeps him from jumping it, it sinks and comes back from behind, faster than he runs | 11 | 10 | R29-3-1…8 |
| S4 | Down through five floors | A giant saw on every floor behind him; the last hole is only drawn, a button on the other side opens the real one; blocks shoot up, the third one sticks to the ceiling | 5 | 4 | R29-4-1…14 |
| S5 | Five teleport squares over a bottomless room | A wall of spikes that turns round at every teleport; a piece of a line vanishes, the last square dodges, the last line has its controls reversed and slow | 11 | 10 | R29-5-1…10 |

The death counter on the map read 988 before the level.

## Method and units

Screen px of the 1600 × 720 landscape capture, capture scale 0.35 (one capture px = 2.86 screen px: positions ± 3 px), ≈ 33 ms between samples. The room is
x 160–1440. The reference's small spikes are ≈ 17 px wide and 14–16 high.

| Chunk | Time (s) | Screen |
|---|---|---|
| c01 | 7–120 | **S1** (Nib stands still to 69) |
| c02 | 0–70.7 | **S1** to the clear |
| c02 → c03 | c02 74 – c03 0.25 | **S2** to the clear (the advertisement follows at c03 1 s) |
| c03 → c04 | c03 34 – c04 5.0 | **S3** to the clear, then an advertisement to the end |
| d01 | 27.8–104.4 | **S4** to the clear (the pause menu before it, an advertisement after it) |
| d01 → d03 | d01 116 – d03 32.3 | **S5** to the clear, then an advertisement |

## Cross-check by the lead (frames read)

- S1, c02 60.3–68.4: block there from one frame to the next, the pair sweeping left, the three coming back from the right and passing under Nib on the block: confirmed.
- S2, c02 117.6–119.9: bare steps, the way over the top, the spikes coming back from right to left: confirmed.
- S3, c03 108.4–115.7: the spike walking left, sinking at 368, coming back from the left edge and catching Nib; the cells shown by his head: confirmed.
- S4, d01 84.9–86.0 and 97.0–104.2: Nib walking across the drawn hole; the button coming out behind him and the floor at the wall sliding open; the three blocks,
  the third one under the ceiling: confirmed.
- S5, d03 24.2–32.5: the wall's turns, the missing piece, the last square standing at its second place after his fall on the right, his walk to the left with
  Right held: confirmed.

---

## S1 (three small spikes split up and hunt Nib along a flat floor; a block pops up; everything sweeps out to the left and comes back from the right) — cleared by the owner (recording `b06_l29_c01`, `b06_l29_c02`)

Owner's play, recorded passively. Times are seconds of the source chunk. c02 time = c01 time − 121.077; **1.13 s are not recorded** between the chunks (c01 119.994 → c02 0.045).
Nib stands at the spawn from c01 ≈ 7 s, first input c01 **68.98**. In the door c02 **70.24**. **25 lives, 24 deaths, 1 clear.** Clearing life c02 57.95 → 70.24 = **12.3 s**.
Positions are screen px (± 2–3 px); play px = screen px − 160. Samples ≈ 33 ms apart. Move starts and speeds come from straight-line fits through every sample of every life (start ± 0.02 s). Recording holes over 0.1 s: c01 83.85 (0.22), 94.03 (0.29); c02 15.07 (0.17), 25.72 (0.28), 62.83 (0.23), 68.11 (0.22), 71.41 (0.10).

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Floor | 160–1440 | top 383 | flat, whole width, no gap, no ceiling or walls in the picture |
| Spawn | centre 224 | feet 383 | Nib ≈ 14–20 wide, 37 high standing |
| Spike **A** / **B** / **C** (left, middle, right) | centres **497 / 511 / 527**; together 489–537 | tip ≈ 367, base 383 | each ≈ 17 wide at the base, 16 high; together one 48 px tile |
| Block (hidden at first) | **823–871** (centre 847) | 337–383 | 48 × 48 above the floor |
| Door | 1351–1402 | 336–383 | normal door, never moves |

```
y 337                                                    [block]                       [door]
y 383  N            A B C                                (hidden)                      [    ]
     ==========================================================================================
x     224   333|   497 511 527        620|          810| 823-871                       1351-1402
             T1            494|T2       T3            T4      (T = Nib centre that starts a move)
```

Resting places: A 497 → **400** → **881**; C 527 → **623** → **911**; B 511 → **897**. So the trio ends rebuilt in the order A B C, 384–386 px (8 tiles) further right.

**Nib in this stage:** walks ≈ 243 px/s; every jump rises 57 px whatever the hold time (0.07–0.60 s held, all jumps from the floor in the slices, over 50); ≈ 0.435 s from the first frame with Jump lit to the landing, ≈ 105 px far at full walk. Controls normal. No difference from the usual Nib.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R29-1-1** | **A runs at Nib** | Nib centre x ≥ **333** (331–334 in 24 of 24 lives; on the floor or in a jump) | no delay seen. A slides **left** 497 → 400 (**97 px, 2 tiles**), constant **300 px/s**, **0.325 s**, and stays there | starts c01 72.342, 74.749, 80.194, 82.401, 84.907, 93.361, 95.550, 100.262, 110.504, 114.515, 117.438; c02 2.476, 4.681, 7.790, 10.511, 15.274, 19.354, 23.990, 29.742, 38.304, 40.687, 49.127, 52.085, 58.502 |
| **R29-1-2** | **C runs ahead to the landing place** | Nib centre x ≥ **494** (492–497, 15 of 15; Nib always in the air, because B is in the way on the floor) | no delay seen. C slides **right** 527 → 623 (**96 px, 2 tiles**), **300 px/s**, **0.32 s**, stays | c01 76.703, 87.763, 98.102, 101.949, 111.789, 118.673; c02 5.349, 11.478, 15.922, 20.253, 24.947, 30.395, 41.690, 52.816, 59.335 |
| **R29-1-3** | **B chases Nib from behind** | Nib centre x ≥ **620** (617–622, 11 of 11; always in the air, in the jump over C) | no delay seen. B slides **right** 511 → 897 (**386 px, 8 tiles**), constant **375 px/s**, **1.03 s**, passes through C, stays. Faster than Nib (243), so it catches a Nib that lands and walks on | c01 77.806, 90.469, 106.228, 119.707; c02 17.059, 21.351, 25.86, 31.280, 42.843, 53.633, 60.022 |
| **R29-1-4** | **C follows B** | **time: 1.19 s after B starts** (1.184–1.211, 10 of 10; life 12 fits too) = ≈ 0.16 s after B stops | C slides **right** 623 → 911 (**288 px, 6 tiles**), constant **450 px/s**, **0.64 s**, stays | c01 79.010 (Nib dead), 91.658 (dead), 107.413; c02 18.249 (dead), 22.560 (dead), 27.05, 32.467, 44.053, 54.832, 61.206 |
| **R29-1-5** | **A follows last** | **time: 1.745 s after B starts** (1.736–1.754) = 0.55 s after C starts, 0.09 s before C stops | A slides **right** 400 → 881 (**481 px, 10 tiles**), constant **455 px/s**, **1.06 s**, stays | c01 107.966 (dead); c02 23.099 (dead), 27.61 (dead), 33.016, 44.596, 55.373; 61.77 (cut off after ≈ 0.03 s by R29-1-7) |
| **R29-1-6** | **The block pops up** | Nib centre x ≥ **810** (still absent at 806, 807, 807, 809; there at 811, 813, 814, 814); floor or air; does not wait for the spikes | the whole 48 × 48 block is there from one sample to the next (**≤ 0.035 s, no rise visible**), x 823–871, top y 337. Solid: stops Nib at x 814, can be stood on. Stays for the rest of the life. Its top is the **safe place** of the stage. Spikes go through it, hidden while inside. No shake, does not kill | first sample with block c02 35.123, 44.313, 55.022, 60.821 (last without: 35.089, 44.279, 54.990, 60.786) |
| **R29-1-7** | **All three sweep out to the left** | **time: 0.97–0.99 s after the block** (4 lives; Nib dead, at 701, at 764, at 879) | whatever each spike is doing is **cancelled**, all three start **left together at 600 px/s** from where they are, keep their spacing, and leave the picture at x 160 | starts c02 0.39, 36.09, 45.264, 55.972, 61.80. A turned round in mid-run at 703 (45.264) and 677 (55.972), and at ≈ 414 (61.80) |
| **R29-1-8** | **They come back from the right** | **time: 2.69 s after the block** (= 1.70 s after R29-1-7 starts) A's centre passes the right picture edge | the trio, in the order A B C with the first spacing (14 / 16 px), crosses the whole floor to the **left**, constant **528 px/s**, 1440 → 160 in **2.42 s**, passing **behind** the door and through the block (hidden at both), and leaves. **After that no spike is seen again** (4.3 s watched, to the clear) | c02 46.98 (Nib dead), 63.49 → out 65.97 |
| **R29-1-9** | **Spikes kill** | touch, moving or still | dead when centres are ≈ < 11–14 px apart on the floor. Room shakes ± 3–6 px ≈ 0.5–0.9 s. Spikes and the running clock go on after the death until the respawn | 22 deaths seen + 1 not recorded |
| **R29-1-10** | **The left picture edge kills** | Nib goes past x 160 with his left side (centre ≈ 170) | bursts at once, here in mid-air | c01 70.52–70.58 |
| **R29-1-11** | **Everything resets** | death | respawn 1.3–2.6 s later with the trio at 489–537 and no block | all lives |
| **R29-1-12** | **Each trigger works once per life** | — | walking back and over 494, 620 again starts nothing | c01 103.4–104.6 (back to 481, again to 561); c02 34.0–35.0 (back to 670, again to 799) |

Clock after T3 (B starts = 0): B stops 1.03, C 1.19 → 1.83, A 1.745 → 2.80. Clock after T4 (block = 0): sweep left 0.98, back in at the right edge 2.69, out at the left edge 5.11.

### Attempts

| # | Spawn | Death | Killed by | How far (Nib x) and how |
|---|---|---|---|---|
| 1 | c01 ≈ 7 | c01 70.55 | left edge | tries the controls, jumps out at the left; trio never moved |
| 2 | 71.89 | 72.63 | A moving left | 400, walks on |
| 3 | 74.30 | 78.24 | B chasing | 676, stands after landing |
| 4 | 79.64 | 80.52 | A moving left | 393 |
| 5 | 81.88 | 82.85 | A at 400 | jumps too early, lands on it, 407 |
| 6 | 84.47 | 90.86 | B chasing | 661, stands |
| 7 | 92.46 | 93.70 | A moving left | 393, stands |
| 8 | 95.12 | 98.32 | B at 511 | short jump lands on it, 507 |
| 9 | 99.66 | 107.76 | C second run | 794 reached, B jumped; dies at 776 |
| 10 | 109.33 | 112.55 | C at 623 | 607, walks into it |
| 11 | 114.05 | 115.18 | B at 511 | ≈ 495, walks into it |
| 12 | 116.99 | between c01 119.994 and c02 0.045 | not recorded | 689 running, B at 620 behind; the block came at c02 ≈ −0.59, so Nib reached ≈ 810 |
| 13 | c02 1.57 | c02 2.78 | A moving left | 399 |
| 14 | 4.25 | 5.81 | C at 623 | 601, comes down beside it running |
| 15 | 7.22 | 8.56 | B at 511 | 490, slides into it |
| 16 | 9.93 | 13.33 | A at 400 | goes back left from 541 and lands on it, 427 |
| 17 | 14.71 | 17.65 | B chasing | 730, stands |
| 18 | 18.92 | 21.84 | B chasing | 690, stands |
| 19 | 23.38 | 27.31 | C second run | 793 reached, B jumped; dies at 741 |
| 20 | 29.31 | 35.63 | the waiting trio (881–911) | jumps B, C and A on the left, goes right again; block at 814, over it, falls on the trio at 913 |
| 21 | 37.60 | 38.77 | A at 400 | lands on it, 407 |
| 22 | 40.24 | 45.67 | B / C sweeping left | 814 (first to stop at the block); jumps A, the pair hits at 667 |
| 23 | 48.29 | ≈ 49.82 | B at 511 | lands at ≈ 497 in front of it |
| 24 | 51.63 | 56.21 | B / C sweeping left | on the block at 861, jumps back down left, hit at 761 |
| **25** | 57.95 | **cleared 70.24** | — | on the block through both sweeps |

Totals: A 7, B standing 4, C standing 2, B chasing 4, C second run 2, trio standing 1, left sweep 2, left edge 1, not recorded 1.

### Winning route (life 25, c02)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 57.95 | Right (short stop 57.98–58.15) | 229 | A starts at 58.50 |
| 58.584–58.98 | Jump, Right held to 59.05 | 353 → 464 | over A, lands ≈ 59.02 |
| 59.251 | Jump (59.285 + Right to 59.685) | 476 → 579 | over B; C starts at 59.335 |
| 59.885 / 59.953 | Right / Jump, Right held | 590 → 711 | over C; B starts at 60.022; lands ≈ 60.39 |
| 60.556–60.72 | Jump, Right to 60.786 | 751 → 814 | B passes under him; **block at 60.82**, he slides down its left side |
| 60.953–61.088 | Left | 813 → 781 | lands ≈ 61.02 |
| 61.155 / 61.254 | Jump / + Right to 61.656 | 774 → 873 | over C on its second run, onto the block (≈ 61.6) |
| 61.69–64.77 | nothing | **879**, feet 337 | stands on the right edge of the block: left sweep from 61.80, return sweep passes under him ≈ 64.53–64.70 |
| 64.797–65.50 | Right | 887 → 1064 | steps down behind the sweep |
| 65.97–69.86 | short steps right | 1064 → 1264 | nothing more happens |
| 69.897 | Jump + Right | 1271 → 1353 | into the door at 70.24 |

Life 20 shows another way past B, C and A: jump each of them on the spot between x 700 and 800 (31.75, 32.78, 33.49), without going past 810.

### Observation versus inference

- **Solid:** all paths, speeds and end places; T1–T3 as places: the time between them differs widely (T1 → T2 0.65–2.86 s, T2 → T3 0.69–4.28 s) while Nib's x is the same within ± 3 px. T4 as a place: B start → block is 0.78, 1.37, 1.45, 3.83 s, x always ≈ 810.
- **Solid:** R29-1-4, -5, -7, -8 run on time, not place: same delay with Nib dead or alive and at different x.
- **Inference:** the triggers look at x only (feet height 320–383 made no difference at T1 and T4). At T2 and T3 Nib was never on the floor.
- **Inference:** no wait between trigger and move: with T at a fixed x a hidden delay of ≤ 0.03 s cannot be told from a trigger ≤ 8 px earlier. If the trigger uses Nib's front edge, add ≈ 7–10 px.
- **Inference:** C and A hang on B's start. "0.16 s after B stops" and "0.55 s after C starts" fit just as well.
- **Inference:** "0.98 s and 2.69 s" are counted from the block; both could be counted from T4 itself (same moment within one sample).
- **Inference (life 12):** B was ≈ 805 when Nib reached 810 and the block closed the way, so B most likely killed him there. Not seen.
- Later jumps and landings start nothing by themselves; only the x of T1–T4 and the clocks matter.

**UNKNOWN**
- Would C start if Nib passed 494 on the floor, B if he passed 620 on the floor? In life 23 Nib stood on the floor at ≈ 496 for one sample (c02 49.793) and C had not moved, but he was dead in the next sample, so this decides nothing.
- What the block does to a Nib standing at 823–871 when it pops up (push, lift or kill): he was always left of it or above it.
- Does the right picture edge kill? Never reached.
- Whether the return sweep can be jumped from the floor; nobody was on the floor in front of it.
- Where the spikes are between leaving at the left and coming in at the right, and whether they come back a second time after 4.3 s.
- Whether a block rise shorter than ≈ 0.035 s exists.
- Exact kill boxes of Nib and spikes. Sound cues: the recording has no sound.

---

## S2 (one small spike is the tip of a stepped pyramid: it rises, hovers, shows teeth underneath, falls, pulls its spikes in, then the spikes come back in a wave behind Nib) — cleared by the owner (recording `b06_l29_c02`, last steps in `b06_l29_c03`)

Owner's play, recorded passively. Times are seconds of c02 unless "c03" is written; c03 time 0 = c02 time 121.78. Positions are screen px (capture px / 0.35, ± 3 px), ≈ 33 ms between samples.
**3 attempts, 2 deaths, 1 clear.** Nib visible at c02 **≈ 74.8** (overview, 1 frame/s), stands still 75.8–92.0; Nib in the door at c03 **0.25** (= c02 122.03). Clearing attempt 105.40 → 122.03 = **16.6 s**.
Recording holes: 99.582–99.799 (**just before death 1**), 104.895–105.129, and **120.00 (c02) → c03 0.095 = 1.88 s** (between the two chunks; Nib is on the left floor, x 473 → 344).

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Floor | 160–1440 | 384–720 | flat, one piece, no hole, no ceiling. The pyramid does not leave a hole behind |
| Spawn | centre **≈ 1332** | feet 384 | same in all 3 lives |
| Door | 249–297 (outer) | 337–384 | on the floor, fixed; entered from its right side |
| Small spike at the start | centre 800, ≈ 791–809 | ≈ 369–384 | the only thing visible. It is the spike of the top step of the pyramid |
| Pyramid | **536–1064** (11 columns of 48, axis x **800**) | 6 steps of 48 = **288 high** | solid, terrain colour, mirror-symmetric |

Steps (level 1 = lowest). Columns 48 wide, one spike in the middle of each visible step top:

| Level | x of the whole row | Step tops left / right | Spike centres | Top y hidden (start) | Top y hovering | Top y on the ground |
|---|---|---|---|---|---|---|
| 1 | 536–1064 | 536–584 / 1016–1064 | 560 / 1040 | 624 | 240 | 324 |
| 2 | 584–1016 | 584–632 / 968–1016 | 608 / 992 | 576 | 192 | 276 |
| 3 | 632–968 | 632–680 / 920–968 | 656 / 944 | 528 | 144 | 228 |
| 4 | 680–920 | 680–728 / 872–920 | 704 / 896 | 480 | 96 | 180 |
| 5 | 728–872 | 728–776 / 824–872 | 752 / 848 | 432 | 48 | 132 |
| 6 (top) | 776–824 | 776–824 | 800 | **384** (= floor) | 0 (its spike is above the picture) | 84 |
| Underside | 536–1064 | | | 672 | **288** (96 above the floor) | **372** (12 above the floor) |

- **Step spike:** ≈ 17 wide at the base, ≈ 6 at the tip, **≈ 15 high** (seen 12–14). 11 of them.
- **Teeth on the underside:** 33 (3 per column of 48), pitch ≈ 14 inside a column with a slightly wider gap between columns, ≈ 11 wide, tips **≈ 12–15 below** the underside. Hovering: tips at y ≈ 300–303. On the ground: the pyramid **stands on its teeth**, 12 px of tooth gaps stay visible under it.

```
start:   door            . (spike 800)                        Nib 1332
y 384 ==============================================================
hover:            (top out of the picture)
y 240        ^|_________________________|^
y 288        vvvvvvvvvvvvvvvvvvvvvvvvvvvvv       <- teeth only after Nib is at x 916
y 384 ==============================================================
ground: y 84             _|^|_
                       _|     |_
y 324        _|                         |_
y 384 =======vvvvvvvvvvvvvvvvvvvvvvvvvvvvv==========================
x           536                          1064
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R29-2-1** | **The pyramid rises** | Nib's **centre reaches x ≈ 976–982** walking left on the ground (≈ 180 px from the spike). By place, not by time: 19.4 s, 1.5 s and 2.7 s after Nib appeared | No delay seen (< 1 frame). Rises straight up at a **constant 150 px/s** (fits: 149.9, 149.9, 150.1; no acceleration) over **384 px = 2.56 s**, then hovers, still. Cannot be stopped: goes on when Nib walks away (lives 1, 3) and after Nib's death (life 2). All 11 step spikes are out; **no teeth yet** | start 94.17 (x 982→973), 103.02 (982), 108.10 (982); hover reached 96.73, 110.66 |
| **R29-2-2** | Room shake while it rises | with R29-2-1 | whole picture jumps at random every frame, about ± 6 px in x and −7…+6 px in y, from the first moment to the stop; quiet when it hovers | 94.24–96.68, 103.09–, 108.17–110.61 |
| **R29-2-3** | It blocks / carries | — | Solid: Nib landed on the rising level-5 step and was carried up. Hovering without teeth it is harmless: Nib stood under its edge (x 1041) for 0.7 s and jumped at x 1076 → 979 with the head at y 291 (underside 288) | 103.63–103.79; 97.85–98.6; 98.95–99.35 |
| **R29-2-4** | **Teeth come out underneath** | Nib's **centre reaches x ≈ 916–918** under the hovering pyramid (148 px inside its right edge). On the ground, almost standing, Left already released; so not "turning back" and not a jump | all 33 at once, half out after 1 frame, full in ≈ 0.05 s. They stay for the rest of the life. Standing under them is safe (tips 300, Nib's head 345); **a jump under them kills** | life 3: x 919 at 111.513 no teeth, 916 at 111.550 half out, full at 111.582. Life 1: x 921 at 99.582 no teeth, full at 99.799 (hole) |
| **R29-2-5** | **The pyramid falls** | **time: 1.07 s after the teeth** started | Falls **84 px at a constant ≈ 300 px/s = 0.28 s** (no acceleration seen), stops with the teeth on the floor. Does not matter where Nib is: in life 3 Nib was outside, at x 1164; in life 1 dead. Landing: almost no shake (floor ≈ 2 px lower for ≈ 0.1 s) | life 3: teeth 111.53 → fall 112.60 → down 112.87. Life 1: fall 100.70 → down 100.98 |
| **R29-2-6** | **All step spikes pull in** | time: **≈ 1.13 s after it is down** (= 1.40 s after the fall starts, 2.47 s after the teeth). Nib stood still at x 1164, no button held | all 11 at the same time, in ≈ 0.05 s. The steps are then bare and safe to stand on. The teeth underneath stay | 113.985 full, 114.018 at 9 px, 114.052 gone |
| **R29-2-7** | **The step spikes come back as a wave from right to left** | once, at **≈ 118.85** (one life only, trigger not certain, see below): Nib had just stepped down onto the left level-2 step, centre x ≈ 572, going left | One column after the other, starting at the right end (x 1040), **every ≈ 0.107 s** (≈ 450 px/s), each out in ≈ 0.05 s, over the top and down the left side to x 560. Whole wave ≈ 1.1 s. Then all stay out, also after the clear | first frame seen, right to left: 118.865, 118.965, 119.065, 119.198, 119.27, 119.402, 119.500, 119.633, 119.733, 119.833, 119.933 |
| **R29-2-8** | Nothing more on the left side | — | From the left foot of the pyramid to the door nothing appears, moves or falls (seen to x 473 and from x 344 to the door) | 119.27–120.00, c03 0.10–0.26 |
| **R29-2-9** | Reset | death | Everything is back at the start (small spike only) with the next life. Nib is visible again 1.6–1.7 s after a death | 101.20 / 101.49, 105.13 / 105.36 |

### Attempts

| # | Nib visible | End | Killed by | How |
|---|---|---|---|---|
| a1 | ≈ 74.8 | **≈ 99.78** | **teeth**, by jumping into them | Rise at 94.17; jumps at x ≈ 911, turns back, waits at the right for the hover. Walks in at 96.7, tests the edge (x 1041), jumps once safely at 98.95. Passes x 916 in the recording hole, Jump was pressed in the hole and Nib bursts at x ≈ 870, y ≈ 311 |
| a2 | 101.49 | **≈ 103.80** | **step spike of level 5** (x 848) | Does not stop at the rise, jumps left at 103.29, lands on the rising level-5 step between its spike and the top block (centre x ≈ 835), pushes against the block for ≈ 0.17 s, bursts just after Left is released. Farthest left of the first two lives |
| **a3** | 105.36 | **cleared c03 0.25** | — | see below |

### Winning route (a3)

| Time | Input | What happens |
|---|---|---|
| 105.40–106.63 | Left | x 1332 → 1021, short run back right to ≈ 1135 (Right 106.87–107.30) |
| 107.47–108.13 | Left | x 982 at **108.10: pyramid rises** |
| 108.31–109.07 | Right (Jump 108.44–108.60) | back to x ≈ 1155, waits there until it hovers |
| 110.51–111.48 | Left | walks under it; Left released at x ≈ 921, slides to **916: teeth at 111.53** |
| 111.58–112.55 | **Right** | out from under it: right of x 1075 at 112.25, stops at x ≈ 1164. Pyramid falls 112.60–112.87 |
| 112.55–114.12 | nothing | step spikes in at **114.0** |
| 114.12–114.32, 115.02–115.09 | Left, twice short | to x ≈ 1076, against the right wall of level 1 |
| 115.35–115.79 | Jump, Left from 115.49 | onto level 1 (feet 324) at ≈ 115.60 |
| 116.09, 116.46, 116.90, 117.29, 117.70 | Jump, one per step, Left held almost all the time | levels 2, 3, 4, 5, then the top (117.70: over the edge of level 6). Extra Jump presses in the air (116.66, 117.09, 117.49) do nothing: no double jump |
| 117.86–118.0 | Left (+ Jump) | crosses the top block, feet touch it at x ≈ 786 at ≈ 118.0 |
| 118.0–119.03 | **Left held, no jump** | runs down the left steps, falling from edge to edge; wave starts 118.85; walks off level 1 at ≈ 119.03, on the floor at x 521 at **119.27** |
| 119.83– | Left | stops 0.55 s, walks on; (hole); c03 0.16–0.26 into the door |

Margins: after the teeth Nib has **1.35 s** until the pyramid is down. To the right it needs ≈ 0.66 s (916 → 1075). To the left (916 → 525) it would need ≈ 1.6 s at 243 px/s: by these numbers **running through is not possible**. Nib left level 1 on the left side ≈ 0.9 s before the wave reached it (119.03 against 119.93).

**Nib:** walk ≈ 243–245 px/s, normal controls. Free jump: head up **≈ 54–57 px** (seen 54, sampled). Levels 2–6 are 48 px steps: easy. **Level 1 is 60 px above the floor** (48 + 12 of teeth), slightly more than the free jump: with Left held at the top of the jump Nib still got on it, the head going up 8.6 px in one frame at the edge (115.488 → 115.522). Walking Nib half-width against a wall ≈ 11 px.

### Observation versus inference

- **Solid:** all step and spike places, rise speed and trigger place (3 lives), hover height, fall 1.07 s after the teeth (exact in life 3; life 1 fits a teeth time of 99.63 inside the hole, where Nib's extrapolated x is ≈ 909), pull-in of all spikes, order and pace of the wave.
- **Inference:** the teeth react to the place, not to a clock: hover → teeth is 2.9–3.0 s in life 1 and 0.87 s in life 3, and Nib was at x ≈ 916 ± 5 both times.
- **Inference:** the fall is a clock started by the teeth: 1.07 s fits both lives although Nib was dead in one and walking out in the other. So it can be lured down by touching x ≈ 916 and going back.
- **Inference:** the pull-in is a clock too (Nib stood still, no input). One life only.
- **Inference:** Nib gets onto level 1 thanks to a small ledge help of the reference (≈ 3–5 px). Our own jump must be checked against a 60 px step.
- **Inference:** falling on Nib kills; it was never seen.

**UNKNOWN**
- **What starts the wave (one life).** Three readings fit: (a) place: Nib's centre x ≈ 572–576 going left; (b) landing on the left level-2 step (feet reached y 276 at 118.83); (c) a clock: 5.98 s after the pyramid was down, 4.85 s after the spikes were pulled in. With (c) a slow Nib would be caught on the steps, with (a) or (b) the wave only punishes turning back or stopping on the last step. Not decidable from this recording.
- Whether R29-2-6 needs Nib outside, or a minimum distance; what happens if Nib touches the steps before the spikes are in.
- Whether a jump over x 976 or x 916 in the air triggers the same (always on the ground or in the hole).
- Whether the small spike kills before the rise, and whether the hovering underside without teeth hurts on contact (the head came within ≈ 3 px, no contact proven).
- The exact contact shape of a step spike: in life 2 Nib overlapped it in the picture for ≈ 0.17 s before the burst.
- Death by the falling pyramid, by the wave, or by the teeth after it stands: never seen.
- What Nib did between c02 120.00 and c03 0.095. Left and right ends of the room: never touched. No sound in the recording.

---

## S3 (the spike walks past you, then comes back behind you — under a ceiling you cannot see) — cleared by the owner (recording c03 43 s → c04 5 s)

11 lives in the slices: **10 deaths, clear on life 11**, Nib into the door at c04 5.02–5.05. Nib's feet are on the plank the whole time; nobody falls, there is no pit in the picture.
Sources: l29s3a = c03 43.02–119.98 (chunk end), l29s3b = c04 0.07–6.91. c04 time + 121.35 = c03 time. **1.45 s between the two chunks are not recorded** (c03 119.98 → c04 0.07), in the middle of the winning life.
Accuracy: positions ± 3 px (1 capture px = 2.86), times ± 0.033 s.

Nib is normal here: walks **244 px/s** both ways (8 runs, 243–246), free jump **54–57 px** high, ≈ 0.43 s in the air on level ground, controls normal, he stops and turns at once within ≈ 10–14 px.

### Geometry

48-px cells; cell edges at x = 200 + 48·n. Everything terrain colour except the door and Nib.

| Piece | Screen px | Note |
|---|---|---|
| Plank | x 160–1440 (whole room), y **480–528** | flat, no gap; open air above and below |
| Spawn | Nib centre x ≈ 224, feet 480 | same in all lives |
| Spike | triangle ≈ 17 wide × 14 high, centre x **800**, stands on the plank (y 466–480) | rest place = room centre |
| Door | x 1352–1400, y 432–480 | normal door on the plank |
| Hidden ceiling | row y **384–432**, cells from x **248** to **1352** (23 cells) | bottom is 48 px over the plank; Nib is 40 tall, so 8 px of headroom. Cells seen: 248–920 all, 968–1016, 1304–1352. Never touched, so not proved: 920–968, 1016–1304 |
| Free air | x < 248 | jumps there are free also after the trigger |
| Left room edge | x 160 | deadly (R29-3-7) |

```
 y384      [hidden ceiling: cells 248 ............................................. 1352]
 y432 ...................................................................................  D
        N                                      ^                                           D
 y480 ==================================================================================== 
 y528 x160 224    368(spike stops)  593(trigger)  800(spike)                       1352-1400
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence times |
|---|---|---|---|---|
| **R29-3-1** | **The spike comes at Nib** | Nib's centre passes **x ≈ 593** going right (590–597 in 10 of 10 fits; on the ground each time). Not time: Nib stood at the spawn 43.0–45.1 and nothing moved | No delay seen, no acceleration: slides LEFT along the plank at **150 px/s** (149.2–150.5), 800 → **368**, takes **2.88 s**. It does not look at Nib: same path whether he stands, walks away, jumps or is dead | starts c03 46.64, 50.61, 55.88, 61.21, 71.38, 76.65, 86.68, 92.66, 103.13, 108.57, (118.77) |
| **R29-3-2** | **It stops at 368 and sinks** | arrives at 368 | Stands still, then sinks straight down into the plank; nothing left **≈ 0.21 s** after arrival (0.19–0.23). Nib can stand 48 px beside it unharmed | gone 53.71, 58.96, 64.30, 74.48, 79.73, 89.75, 95.77, 106.19, 111.67, c04 0.51 |
| **R29-3-3** | **It comes back behind Nib, faster** | time only: **4.68 s after the trigger** = 1.80 s after it stopped at 368 = ≈ 1.59 s after it is gone (4 of 4: 1.81, 1.81, 1.80, 1.80; life 11 fits) while Nib was at x 436, 507, 516, 481, 634 | Comes in along the plank from outside the **left picture edge** (centre passes x 160) and runs RIGHT at a constant **371 px/s** (371–372), over the whole plank, through / over the door, out at the right edge x 1440 (3.45 s). ≈ 127 px/s faster than Nib | 65.90, 81.33, 97.34, 113.26, c04 2.10; leaves 84.77, 100.78, 116.70, c04 5.55 |
| **R29-3-4** | **Hidden ceiling, armed by the trigger** | exists after R29-3-1 (earliest hit: Nib x 614, 0.09 s after the trigger). Before it, 9 free jumps to full height between x 224 and x 570 | Row of solid, **invisible** cells x 248–1352, y 384–432. A jump under it rises only ≈ 6–8 px, head stops at y 432, Nib is down again in ≈ 0.07 s. So the 14-px spike cannot be jumped | every jump under the row from the trigger on, 50 reveals |
| **R29-3-5** | **A cell shows itself when a head hits it** | Nib's head touches the cell (same frame in which the head is at its top) | The touched cell(s) appear at once at **full size and full colour** (no fade, no growth, no movement): 1 cell if his body (about ± 11 px round the centre) is under one, 2 if it straddles an edge. They stay until death, do not fall, push or kill. Neighbours join to one bar: 96, 144 … 480 px. Showing changes nothing: hidden cells are just as solid | 47.03 (x 687 → 632–728), 61.29 (x 614 → 584–632), 72.17 + 72.21 (x 551 → 536–584, one frame later at x 544 also 488–536) |
| **R29-3-6** | **Touching the spike kills** | centres ≈ 16–20 px apart, from the front or from behind | Nib bursts to bits, the room shakes ± 3–5 px for ≈ 0.55–0.65 s; the spike keeps going | 7 deaths |
| **R29-3-7** | **The left room edge kills** | Nib's centre gets to x ≈ 160 (last seen whole at 167–170, moving left, in the air, feet y 417–431) | bursts, bits fly to the right. The spike was 235–275 px away | 73.78, 89.32, 105.66 |
| **R29-3-8** | **Everything resets on death** | respawn | spike back at 800, all cells hidden and off again, trigger armed again. Nib visible again 1.3–1.9 s after the death; he can walk at once | all 10 |

### Blocks shown, life by life (time c03: cell x-range, new ones only; all y 384–432)

| Life | Reveals |
|---|---|
| 1 | 47.03: 632–728 |
| 2 | 50.74: 584–680 · 52.61: 392–488 |
| 3 | 56.12: 584–680 · 57.72: 392–488 |
| 4 | 61.29: 584–632 · 62.17: 440–536 · 62.90: 296–392 · 63.57: 248–296 · 65.71: 392–440 · 66.38: 536–584 · 66.84: 632–680 · 67.28: 728–824 · 67.48: 824–872 · 67.68: 872–920 (680–728 never) |
| 5 | 71.7: 632–680 · 72.17: 536–584 · 72.21: 488–536 · 72.91: 344–392 · 73.14: 296–344 · 73.31: 248–296 |
| 6 | 76.98: 632–728 · 77.65: 536–584 · 77.69: 488–536 · 77.92: 440–488 · 78.12: 392–440 · 78.29: 344–392 · 78.49: 296–344 · 78.66: 248–296 · 81.73: 584–632 · 83.33: 968–1016 |
| 7 | 86.98: 632–680 · 88.08: 392–488 · 88.35: 344–392 · 88.51: 296–344 · 88.68: 248–296 |
| 8 | 92.89: 632–680 · 93.12: 680–728 · 94.46: 296–392 · 94.70: 248–296 · 97.44: 488–584 |
| 9 | 103.42: 632–680 · 104.49: 392–488 · 104.92: 296–392 · 105.09: 248–296 |
| 10 | 108.83: 632–680 · 109.06: 680–728 · 110.87: 248–296 · 115.36: 968–1016 |
| 11 | c04 4.99: 1304–1352 (a needless jump at the door) |

### Attempts

| # | Spawn (Nib visible) | End | Killed by | How |
|---|---|---|---|---|
| 1 | ≤ 43.02 | 47.21 | spike, leg 1 | jumps at x 687, ceiling; stands at 701, spike walks into him |
| 2 | 49.10 | 52.72 | spike, leg 1 | backs off to 439, then jumps Right at it; ceiling; dies at x 474 |
| 3 | 54.24 | 57.87 | spike, leg 1 | the same, dies at x ≈ 490 |
| 4 | 59.69 | 67.83 | spike, **from behind** | first to back off to the left end (204), jump free there; spike sinks at 368. Leaves at 65.07 (0.77 s after it is gone), jumps all the way, stops at 884, caught |
| 5 | 69.38 | 73.78 | left edge | jumps left out of the ceiling and off the room |
| 6 | 75.08 | 83.58 | spike, from behind | waits at 196, leaves 80.03 (+0.30 s), runs to 1013, stops and turns for a jump: ceiling; caught at x ≈ 1002 |
| 7 | 85.10 | 89.32 | left edge | as 5 |
| 8 | 91.15 | 100.09 | spike, from behind | waits at 216, leaves 96.10 (+0.33 s), runs without a stop, **caught at x 1190** |
| 9 | 101.61 | 105.66 | left edge | as 5 |
| 10 | 106.99 | 115.72 | spike, from behind | waits at 201, leaves 112.10 (+0.43 s), jumps at 987, caught at x 1078 |
| **11** | 117.00 | **cleared c04 5.03** | — | waits close to the place where the spike sinks |

### Winning route (life 11)

1. c03 117.07–119.13 Right (short taps first): 224 → 690. Trigger at 118.77 (x ≈ 593). Stops at x 690, spike 730.
2. 119.27 Left; still Left at the chunk end 119.98 (x 514, spike 620, Nib faster than the spike). [1.45 s not recorded.] At c04 0.07 he is at x 233 with Right held, spike 414.
3. c04 0.07–0.29 **Right towards the spike**, let go, stops at **x 321**; the spike stops at 368 at 0.30, 48 px in front of him.
4. Waits 0.3–0.81. Spike sinks, gone at 0.51.
5. **0.82 Right down** (0.32 s after it is gone), held without a break to 5.09. Runs over the place where it sank. The spike comes in at the left edge at 2.10 with Nib at x 634.
6. Gap 474 px at 2.10, 252 at 3.85, **104 px at the door** (5.02, Nib 1350, spike 1246). Jump at 4.94 does nothing (shows cell 1304–1352).
7. Door closes with teeth and sinks into the plank, gone ≈ 5.79; the spike runs over it and leaves at 5.55. Next stage 6.52.

No jump is needed anywhere. **Time budget** (computed from the measured speeds, contact at 20 px): Nib standing at x0 must set off at the latest
4.74 − (1350 − x0) / 244 seconds after the spike is gone: x0 = 321 → 0.53 s, x0 = 216 → 0.09 s, x0 = 200 → 0.03 s. That is why 6, 8 and 10 (+0.30 … +0.43 s from x ≈ 200) could not win and 11 could.

### Observation versus inference

- Observed: the spike does **not** chase. Speeds, stop place 368 and all times are the same in every life while Nib is in different places, moving either way, or dead (lives 2, 3, 5, 7, 9: it still goes to 368 and sinks after the death).
- Observed: the cells depend on Nib's place, not on the spike's (spike 32 px to 344 px away, left or right of him, or not there at all: 65.71).
- Inferred: the cells are a fixed hidden row and not "a block made over Nib when Jump is pressed". For it: cells always on the same 48-px grid; the second cell comes one frame later as his body moves under it (72.21, 77.69); no cell at x < 248 although Jump was pressed there (63.84, 79.0). A "block over Nib on jump, only between 248 and 1352, after the trigger" would look the same.
- Inferred: the ceiling is switched on by the same trigger as the spike. Right of x 570 nobody jumped before the trigger, so for that part it could also be there from the start.
- Inferred: the return is timed from the trigger or from the stop (both fit, always the same distance in time).
- Inferred: the left edge itself kills (nothing visible is there). The room picture is cut at x 160, so a hidden thing outside cannot be excluded.

**UNKNOWN**

- What Nib did in the 1.45 s between the chunks (he ended at x ≤ 233; no cell was shown in it).
- Whether the ceiling has all cells between 920 and 1304, and anything right of 1352.
- Whether Nib can stand on shown cells (their top is 96 px over the plank, his jump 57: never reached).
- Whether the returning spike can be jumped in the free part x < 248 (never tried), and whether the spike comes a third time after it left at the right (nothing in 0.95 s, c04 5.55–6.50).
- Whether walking off the left edge on the ground kills too (all three were in the air), and what the right edge does.
- Whether the trigger works when Nib crosses x 593 in the air (never done).
- Whether the spike still kills while it sinks (Nib was never on it).
- First seconds of the stage (34–43 s) are not in this slice.

---

## S4 (a giant saw chases Nib down a zigzag of four floors; the last hole is fake, a wall button opens the real one; then three blocks shoot out of the floor) — cleared by the owner (recording `l29s4a`, cut from `b06_l29s4_c01`, called d01)

Owner's play, recorded passively. All times are seconds of the chunk's clock (d01). Positions are screen px (capture px / 0.35, ± 3 px), ≈ 33 ms between samples.
**5 attempts, 4 deaths, 1 clear.** (Not 5–6 lives: there are exactly 5.) Deaths 39.34, 59.42, 72.40, 86.12, **all four by the saw**. Clear: Nib in the door at **104.40**. Clearing attempt ≈ 88.0 → 104.40 = **16.4 s**.
The slice starts at 26.02 with the pause menu open; Nib first moves at 27.81. Recording holes that matter: none (gaps 37.35 +0.13 s, 60.57 +0.23, 65.75 +0.34, all without an event).

### Geometry (px)

48 px grid with its origin at x 200. Walls: room inside is **x 200–1400**. All values are the grid values; measured edges are within 1–3 px.

| Element | x | y | Notes |
|---|---|---|---|
| Space above floor 1 | 200–1400 | 0–144 | open, no ceiling seen |
| Floor 1 | 200–1064, 1112–1400 | **144–192** | hole 1: **1064–1112** (cell 18, right) |
| Floor 2 | 200–488, 536–1400 | **240–288** | hole 2: **488–536** (cell 6, left) |
| Floor 3 | 200–1064, 1112–1400 | **336–384** | hole 3: **1064–1112** (cell 18, right) |
| Floor 4 | 200–488, 536–1400 | **432–480** | **hole 4a: 488–536 is FAKE** (looks open, is solid). **Hole 4b: 1352–1400** (cell 24, at the right wall) is closed until the button is pressed |
| Bottom floor | 200–1400 | **576**–720 | no hole |
| Corridors | | floors 2, 3, 4: **48 high**; bottom: **96 high** (480–576) | in a 48 corridor the saw fills everything: no jumping over it |
| Spawn | centre **367** | feet 144 | same in all lives |
| Door | outer 249–297 | 528–576 | bottom left, fixed; entered from its **left** side in the winning life |
| Wall button | 1383–1400, pressed 1394–1400 | 394–423 | right wall above floor 4, terrain colour, rounded; hidden at the start |
| Block B1 / B2 | **968–1016** / **728–776** | 528–576 when out | 48 × 48, come up out of the bottom floor |
| Block B3 | **488–536** | **480–528** when out | 48 × 48, comes up out of the bottom floor too, flies up and sticks under the ceiling, exactly below the fake hole |
| Saw | radius **≈ 50** (100 wide with teeth) | centre **24 px above the floor it runs on** | y centre 120 / 216 / 312 / 408 / 552. Terrain colour, small light hub hole ≈ 14 px, teeth turn. Its lower part is sunk in the floor and shows only in the holes |

```
        200      488 536              1064 1112      1352 1400
 144  N ============================|  h1  |================
 240  ===========| h2 |=====================================
 336  ==============================|  h3  |================
 432  ===========|FAKE|============================|h4b|(o button
 480             [B3]  <- flies up
 576  =D=================[B2]========[B1]===================
        249-297          728-776     968-1016
```

### Rules

"Saw enters / leaves" = its **centre** is at the wall face x 200 or 1400 (from a line fit, ± 0.01 s). "Nib leaves floor k" = first frame in which the feet are below the floor top (5–14 px).

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R29-4-1** | **Saw pass 1, floor 1, left → right** | Nib walking on floor 1. The saw enters when Nib's centre is at **x ≈ 812**; = **0.948 s after x 580** in all 5 lives (spread 0.002 s); = 1.80 s after Nib starts walking from x 367. Not a clock from the spawn (life 1 stood still > 1.8 s first) | centre y 120, constant **600 px/s**, 2.00 s from wall to wall. Goes **over hole 1, does not fall**, and disappears into the right wall | enters 29.598, 43.329, 62.911, 76.465, 89.845 |
| **R29-4-2** | **Saw pass 2, floor 2, right → left** | **≈ 2.29 s after Nib leaves floor 1** (2.27–2.31) = 2.09 s after landing on floor 2 = 3.46 s after pass 1 enters | y 216, constant 600 px/s, over hole 2, out through the left wall | 33.054, 46.789, 66.373, 79.923, 93.323 |
| **R29-4-3** | **Saw pass 3, floor 3, left → right** | **≈ 2.27 s after Nib leaves floor 2** (2.255–2.273) = 2.07 s after landing on floor 3. Not a clock from pass 2 (that varies 2.49–2.73) | y 312, constant 600 px/s, over hole 3, out right | 35.783, 49.446, 68.944, 82.444, 95.811 |
| **R29-4-4** | **Saw pass 4, floor 4, right → left, faster** | **≈ 2.19 s after Nib leaves floor 3** (2.185–2.209) = 2.02 s after landing on floor 4. Same whether Nib goes left or right there. Not a clock from pass 3 (2.51–2.82) | y 408, constant **900 px/s**, 1.33 s wall to wall, over the fake hole and over hole 4b, out left | 38.604, 51.968, 71.568, 84.986, 98.318 |
| **R29-4-5** | **Saw pass 5, bottom, right → left, slow** | **2.39 s after block B1 starts** (2.391 and 2.387), i.e. after Nib walks left past **x ≈ 1174**. Not a clock from landing (6.4 s and 3.3 s) or from the button (6.9 s and 3.8 s) | y 552, constant **300 px/s**, 4.00 s wall to wall. Runs through B1, B2 and in front of B3 and the door as if they were not there; out left | 58.234, 101.187 |
| **R29-4-6** | Saw, general | — | Never stops, never accelerates, never turns in the picture, never falls through a hole. Speed does not depend on Nib (each pass ± 1 % in all lives). It goes on after Nib's death. It is a full-size saw from the first pixel: **no small spike or other small form before it** | all lives |
| **R29-4-7** | **The left hole of floor 4 is fake** | — | It looks exactly like holes 1–3 (background colour, the saw's rim shows in it) but is **solid**: Nib walked right across it (x 599 → 330, feet 432 all the time) and stood still on it (x 524) | life 4 85.10–85.50; life 3 71.79–72.05 |
| **R29-4-8** | **Button comes out of the right wall** | **≈ 0.70 s after Nib leaves floor 3** = 0.53 s after landing on floor 4 = 1.50 s before saw pass 4. Not a place on floor 4: Nib was at x 1016, 958, 947 going left, or 1182, 1207 going right | slides out 17 px in ≈ 0.05 s | 37.097, 50.447, 70.080, 83.497, 96.829 |
| **R29-4-9** | **Pressing it opens hole 4b** | Nib touches it: Nib's centre **x ≈ 1345–1350** walking right on floor 4 | Button in to 1394 in 1 frame and stays in. At once the last floor cell slides right into the wall: left edge 1352 → 1400 at **≈ 300 px/s = 0.16 s**. Stays open. Nib, still walking, drops at x 1390 along the wall | 51.35–51.52; 97.40–97.57 |
| **R29-4-10** | **Block B1 shoots up** | Nib walks left past centre **x ≈ 1174** (182 px right of the block's centre) on the bottom floor. By place: in life 2 Nib had stood at x 1290 before and nothing happened | up at **300 px/s**, 48 px = 0.16 s, then stays, solid, 48 high | start ≈ 55.84 (x 1176), 98.80 (x 1173) |
| **R29-4-11** | **Block B2 shoots up** | centre **x ≈ 934** going left (again 182 px before its centre), Nib was in the air coming down from B1. In life 2 Nib came as far as x 953 and B2 did not come | same as B1 | start ≈ 99.89 |
| **R29-4-12** | **Block B3 shoots up and sticks to the ceiling** | centre **x ≈ 694** going left (182 px before its centre), again in the air coming down from B2 | out of the floor like the others but does not stop: 300 px/s, **96 px = 0.32 s**, top at y 480. Leaves a 48 px gap under it: Nib **walks under it freely**; a jump just before it hits its side (Nib hung at x 548 for 0.35 s) | start ≈ 100.96, stuck 101.27 |
| **R29-4-13** | Blocks | — | solid from the sides and on top; never seen to kill or carry; stay for the rest of the life | 56.46–59.4; 99.40–100.0; 100.5–100.9 |
| **R29-4-14** | Reset | death | everything back: button hidden, 4b closed, blocks gone, no saw. Nib is back 1.5–2.1 s after the death | 41.36, 60.94, 74.49, ≈ 88.0 |

**No room shake** in this stage except ≈ 0.5–0.7 s after each death (± 6 px). The "debris-like small things" are only Nib's own death pieces (black), not a trap.

**What kills:** the saw's real body is smaller than its picture. Last frame alive: Nib's nearest edge 38–50 px from the saw's centre (in life 1 the pictures already overlapped); first frame dead: ≤ 11–39 px. So a kill radius of **≈ 38 px (35–40)** fits all four deaths.

### Attempts

| # | Nib starts | End | Killed by | How |
|---|---|---|---|---|
| a1 | 27.81 | **39.34** | saw pass 4, floor 4, x ≈ 704 | Goes left on floor 4 towards the fake hole, stops at x 636, sees the button, turns back right at 38.92, meets the 900 px/s saw head-on; Jump at 39.22 is useless (ceiling 48 px) |
| a2 | 41.53 | **59.42** | saw pass 5, on top of B1, x ≈ 1000 | Goes **right** on floor 4 (50.18), presses the button 51.35, bottom at 51.82. Waits at the right (jumps on the spot 53.8–54.8). B1 at 55.84. Runs against B1 without jumping, jumps over it at 58.20 to x 953, turns back right and jumps **back over B1 into the saw** |
| a3 | 61.11 | **72.40** | saw pass 4, floor 4, x ≈ 616 | Goes left, stands **on** the fake hole at x 524, turns right at 72.02, saw |
| a4 | 74.66 | **86.12** | saw pass 4, floor 4, x ≈ 330 | Goes left, walks right over the fake hole to x 330, saw catches him from behind |
| **a5** | ≈ 88.0 | **cleared 104.40** | — | see below. ("Skip" button at the top right appears from this life on: game interface, not the stage) |

Farthest: a2 (bottom floor, x 953). Everybody who went left on floor 4 died there.

### Winning route (a5)

| Time | Input | What happens |
|---|---|---|
| 87.97–90.95 | Right | floor 1, x 367 → 1078. Saw 1 enters behind him at 89.845 |
| 91.01 | — | falls through hole 1 at x ≈ 1086, on floor 2 at 91.21 |
| 91.08–93.52 | Left (pressed in the air) | floor 2, x 1076 → 508. Saw 2 enters 93.32 |
| 93.56 → 93.72 | — | hole 2, on floor 3 |
| 93.66–96.30 | Right | floor 3, x 504 → 1110. Saw 3 enters 95.81 |
| 96.13 → 96.30 | — | hole 3, on floor 4 at x 1110 |
| **96.50**–97.70 | **Right**, not left | button comes out 96.83; pressed **97.40** at x 1345; hole 4b open; falls from 97.57 at x 1390, bottom at **97.87** |
| 97.93–102.58 | Left held | saw 4 enters 98.32 above him (harmless). B1 up 98.80 |
| 99.40–99.54 | **Jump**, pressed against B1 (x 1028) | over B1 (feet on its top ≈ 99.64–99.77), down at 100.00; B2 up 99.89 |
| 100.47–100.58 | **Jump**, against B2 (x 788) | over B2, down at 101.07; B3 up 100.96, stuck 101.27; saw 5 enters 101.19 |
| 101.54–101.71 | Jump (a mistake) | hits the side of B3, down again 101.94, walks under it |
| 102.58–103.11, 103.21–103.51 | nothing | stands at x 373, then x 333 |
| 103.51–103.71 | Left + Jump (Left until 103.88) | jumps **over the door**, lands at x 236 left of it; saw at x ≈ 590 |
| 103.91–104.31 | nothing | stands left of the door at x 233 |
| 104.31–104.40 | Right | walks into the door at x ≈ 250–258; saw centre at x ≈ 435 |

After the clear the saw runs on over the door and out (105.19); when it has passed, the closed door is gone from the picture.

**No jump is needed on floors 1–4** (the owner never jumped there except in the lost corner of a1). Needed jumps: B1 and B2.

Margins (saw centre at the hole minus Nib leaving the floor, Nib walking without a stop): floor 1 **0.30–0.31 s in all lives**, floor 2 1.0–1.25 s, floor 3 0.9–1.15 s. So hesitating ≈ 0.3 s on floor 1 after x ≈ 812 is deadly. On floor 4 going right: pass 4 reaches the hole 0.77 s after Nib has dropped (a5), 0.48 s in a2. Going left to the fake hole and back to the button is ≈ 1430 px = 5.9 s of walking against 2.0 s: **not survivable**. Bottom: saw 5 (300 px/s) is hardly faster than Nib (243 px/s); from x 1174 to the door Nib needs ≈ 3.7 s of walking, the saw's edge is there ≈ 6.0 s after the same moment: **≈ 2.3 s to spare** for jumps and stops (calculated).

**Nib:** walk **243–244 px/s** on every floor, normal controls; no difference from the other levels. Jump: head up 54–57 px (57 just touches the ceiling of the bottom corridor, y 480, so the stage does not show more; B1 and B2, 48 high, are cleared, also when pressed against the block). Falls: 96 px (hole 1–3) **≈ 0.20 s** after the first frame below the edge, 144 px (4b) ≈ 0.30 s. Leaves the floor with the centre at x ≈ 1084–1096 (h1, h3 going right) and ≈ 510 (h2 going left), about the middle of the hole.

### Observation versus inference

- **Solid (5 lives):** paths, speeds and entry times of passes 1–4, button time, fake hole. **Two lives:** pass 5, B1, button → hole 4b. **One life:** B2 and B3.
- **Solid:** passes 3 and 4 and the button belong to Nib's progress, not to the previous pass (the pauses between passes differ by 0.24–0.31 s while the delay from Nib's hole is constant within 0.02 s).
- **Inference:** the trigger of passes 2–4 is the hole Nib drops through. Nib always walked without a stop, so a place a little earlier on the same floor (or, for pass 2, a clock from pass 1) fits equally well. With "Nib drops through hole k" one rule covers all: enter after 2.29 / 2.27 / 2.19 s. The shorter time of the 900 px/s pass fits one common delay and a hidden start ≈ 100–150 px outside the wall.
- **Inference:** B1 and pass 5 have the same trigger (x ≈ 1174). Two lives, difference constant within 0.004 s; the place could be anywhere from x ≈ 1283 to ≈ 1030 with a matching delay.
- **Inference:** the three blocks use one rule: "Nib's centre is 182 px from the block's centre", also in the air.
- **Inference:** the door does not take Nib in the air: he passed through its picture at x 256–247, feet 540–551, without entering (103.81–103.85), and was taken on the ground at 104.40. Whether walking in from the right works was not tried; why the owner jumped over it is not known.

**UNKNOWN**
- The exact trigger place of pass 1 on floor 1 (somewhere x 367–812; walking off from the spawn fits too), and what happens if Nib stops on floor 1–3 before a hole (would the next pass wait?).
- Whether the saw waits outside the walls, and where, or is a new one for each pass.
- Whether the left hole of floor 4 is fake from the start or closes when Nib comes (it never changed its look; nobody crossed it before the button was out).
- Whether the button works when touched from the air, and whether hole 4b could close again.
- Whether a rising block kills or carries (Nib was never on one while it moved), and whether B3 kills by its underside or top.
- What happens if Nib lets the saw pass 5 go over and waits on a block, or whether more comes after pass 5. Nothing new appeared by the time of the clear (105.4 checked).
- Whether anything is at the closed ends of floors 1–3 (never visited). No sound in the recording.

---

## S5 (a chain of five teleporters over a bottomless room; a full-height spike wall that turns round at every teleport; the last teleporter dodges, and the last platform has reversed, slow controls) — cleared by the owner (recordings `b06_l29s4_c01` from 115.9 s, `b06_l29s4_c02`, cleared in `b06_l29s4_c03`)

Owner's play, recorded passively. "d01 / d02 / d03" = seconds inside chunk `b06_l29s4_c01 / _c02 / _c03`. d02 time 0 is the end of d01 (small gap); d03 time 0 = d02 time 121.25. Positions are screen px (capture px / 0.35, ± 3 px), ≈ 33 ms between samples. Turning times are line intersections (± 0.02 s).
**11 attempts, 10 deaths, 1 clear.** Stage visible at d01 ≈ 115.96; Nib in the door at d03 **32.30**. Clearing attempt: Nib visible d03 0.29 → 32.30 = **32.0 s**.
Many "bursts" in the recording are **not deaths**: a teleport also breaks Nib into black dots, which fly to the exit. A death shakes the room, a teleport does not.
Holes that matter: d02 105.999–106.250 (the first use of the last teleporter), d02 27.72–27.96, d02 98.23–98.53, d03 7.577–7.726, d03 30.70–31.07, and d02 119.99 → d03 0.04 (between death 10 and the last attempt).

### Geometry (px)

Everything lies on a 48-px grid that starts at x 152 / 200 / 248 …; one platform tile = 48 px = 3 dashes (pitch 16).

| Element | x | y (top–bottom) | Notes |
|---|---|---|---|
| Top-left ledge (solid) | 160–297 | 143–191 | the door stands on it |
| Door | 249–297 (outer) | ≈ 94–143 | fixed, entered from the right side |
| **TL** thin platform | 296–632 (7 tiles) | 143–151 | touches the ledge |
| **ML** thin platform | 248–584 (7 tiles) | 335–343 | open at both ends. **Tile 440–488 vanishes** (R29-5-6) |
| Bottom-left block (solid) | 160–297 | 575–720 | |
| **BL** thin platform | 296–584 (6 tiles) | 574–583 | touches the block |
| **TR** thin platform | 1160–1208 (1 tile) | 143–151 | |
| **MR** thin platform | 920–1208 (6 tiles) | 431–439 | |
| **BR** thin platform | 1016–1304 (6 tiles) | 574–583 | touches the block |
| Bottom-right block (solid) | 1303–1440 | 575–720 | |
| Spawn | centre **≈ 1040** (first tile of BR) | feet 577 | same in all lives |
| Between x 584 and 1016 | — | — | nothing: open to the bottom |
| Spike wall | centre **800** at the start; body 786–814 (28 wide), with teeth **771–829 (58 wide)** | 0–720 | teeth both sides, ≈ 15 long, pitch 16 (45 per side) |

Teleporters: nested square frames, about **40 × 40** (they pulse between 43 and 37 px every ≈ 0.27 s; look only).

| Name | Centre | Where it stands | Leads to: arrival point (Nib's centre) | What is there |
|---|---|---|---|---|
| **P1** | **(1328, 552)** | on the bottom-right block | **(560, ≈ 504)** | in the air over the last tile of BL, falls ≈ 55 px onto BL |
| **P2** | **(272, 552)** | on the bottom-left block | **(944, ≈ 120)** | high over the first tile of MR, falls ≈ 295 px onto MR (0.6 s) |
| **P3** | **(1184, 408)** | right end of MR | **(272, ≈ 216)** | over the first tile of ML, falls ≈ 100 px |
| **P4** | **(560, 312)** | right end of ML | **(1184, ≈ 72)** | over TR, falls ≈ 55 px |
| **P5** (the dodging one) | **(1232, 264)**, later **(1136, 264)** | in the air, right below TR | **(512, ≈ 72)** | over TL (5th tile), falls ≈ 55 px |

```
y  94  [D]                 *5'                               *4'
y 143 ####=====================                               ===          TL / TR
y 191 ####                              ^                         
y 264                                   #                      <-- [P5]    1232 -> 1136
y 312     *3'              [P4]         #        *2' falls
y 335     ============---=====          #                                  ML, --- = tile that vanishes
y 408                                   #                        [P3]
y 431                                   #         =================         MR
y 552    [P2]              *1' (y 504)  #               Nib             [P1]
y 575 ####==================            #               ==================####   BL / BR
y 720 ####                              v                                 ####
x     160                 584          800        920  1016              1304 1440
```

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R29-5-1** | **The spike wall starts** | Nib walks **right**: centre x ≈ **1055–1057** (≈ 16 px from the spawn, 0.05–0.07 s after Right). Not by time (Nib stood 0.1–1.6 s first), not by a jump on the spot (d02 2.91), **not by walking left** (d02 4.15 and 48.41: the wall stayed at 800 through the whole life) | Moves right at once, **constant 144 px/s**, no acceleration | starts (≈): d01 117.63; d02 6.93, 14.72, 23.54, 51.03, 68.39, 77.35, 110.54; d03 0.457 |
| **R29-5-2** | **The wall turns round at every teleport** | the moment Nib **touches** any teleporter (not the arrival) | Same speed the other way at once. All 60 teleports of the recording did it, no other turn was ever seen. While Nib is flying it already runs the new way. It never turned at a wall, a platform or a time; places seen between x 237 and 1148. It passes over platforms, teleporters and blocks, nothing stops it | 60 turns; fitted speeds 143–146 px/s |
| **R29-5-3** | The wall kills | Nib's centre closer than **≈ 32** to the wall's centre (standing: alive at 31.9–32.7, dead at 28.9; in the air: alive at 37.4, dead at 33.7) | dead at once, both sides. **No shelter anywhere**, on any platform. During the flight Nib is not touchable: the dots cross the wall freely | deaths 1, 3, 5, 8, 9, 10 |
| **R29-5-4** | **Teleport** | touching is enough: walking in (P1 at Nib x ≈ 1304, P2 at ≈ 298, P3 at ≈ 1161, P4 at ≈ 535 = **24–26 px centre to centre**), or falling in from above (feet ≈ 10–13 px below the top edge of the frame) | Nib breaks into ≈ 12 dots, gone for **0.66 s** (0.63–0.69 in all), then stands whole at the arrival point. **Speed is not kept**: arrives at rest and starts to fall from zero, also after a 600 px/s fall. Buttons work at once. Fixed pairs, never another exit. No teleporter stands at the exits, so there is **no way back** and no cooldown is seen | table above; 60 uses |
| **R29-5-5** | Order | — | P1 → BL → P2 → MR → P3 → ML → P4 → TR → P5 → TL → door | |
| **R29-5-6** | **A tile of ML vanishes** | Nib's **first arrival on ML** in this life (same frame as Nib becomes visible) | tile **x 440–488** (3 dashes) is gone at once, no warning, no animation. Stays away until the death. Gap 48 px: jump it, or fall through to BL | gone d02 20.405, 28.62, 56.04, 73.4, 82.6, 115.94; d03 5.571. In lives without ML it stayed |
| **R29-5-7** | **P5 dodges** | Nib **falls down on the right side of TR** (x 1221–1258) and the feet pass **y ≈ 180** (≈ 37 below TR). Not when Nib falls on the **left** side (d03 8.2–8.8, x 1125–1178, feet to 377: P5 stayed at 1232) | P5 slides **left 96 px, x 1232 → 1136, constant 600 px/s = 0.16 s**, stays there until the death. Once per life. So it is not under the right edge any more, but **exactly under the left edge** | d02 42.28, 64.30, 92.22, 118.28; d03 24.97 |
| **R29-5-8** | **Reversed and slow controls on TL** | after the arrival from P5. In the only life with a button held in the air, the first ≈ 0.07–0.09 s still moved the normal way (x ≈ 512 → 507), then it was reversed (feet at y ≈ 100) | **Left moves Nib right, Right moves Nib left**, both at **105 px/s** (instead of 243). He looks where he moves. Without a button he stands still: it is not a conveyor. Lasts until the door | Left → right: d02 106.99–107.59 (518 → 582), 119.42–119.92; Right → left: d03 30.27–32.27 (509 → 298 in 2.00 s) |
| **R29-5-9** | Falling out kills | feet below the bottom edge (720); also **leaving through the left side**: dead when the centre is at x ≈ 160 | — | d02 4.8, 49.0, 66.9; left side d02 20.95 (y ≈ 470) |
| **R29-5-10** | Reset | death | wall at 800 and still, P5 at 1232, tile back, Nib at the spawn. After the death the wall runs on until the reset | d02 1.98, 14.34, 22.58, 48.18, 68.04, 76.96, 110.13; d03 0.05 |

**Position of the wall, for the rebuild:** `x = 800` until t0 (Nib at x ≈ 1056); then `x = 800 + 144·(t − t0)`; at every touch time T of a teleporter the sign of the speed changes, the place does not. After one flight the wall is always **95 px** further the new way than at the touch.

### Attempts

Touch times of the teleporters, in brackets the wall's x at that moment.

| # | Nib visible | End | Killed by | How far |
|---|---|---|---|---|
| a1 | d01 ≈ 116.0 | d02 ≈ 0.12 | **wall** from the right, standing on BL at x 559 | P1 118.65 (946). Stood still where he landed |
| a2 | 2.28 | ≈ 4.8 | **fell** (x ≈ 880) | jumps left over the middle: too far. Wall never moved |
| a3 | 6.75 | ≈ 12.99 | **wall** from the left, in the air at (947, ≈ 230) while falling after P2 | P1 9.36 (1148), P2 12.00 (769): too late, wall at 865 on arrival |
| a4 | 14.67 | ≈ 20.95 | **left side of the room** | P1 15.89, P2 17.85, P3 19.72. Arrives on ML, holds Left, flies off |
| a5 | 23.31 | ≈ 47.15 | **wall**, in the air at (948, 125) after P2 | P1 24.55, P2 26.39, P3 27.94, falls through the gap, P2 30.51, P3 32.07, off the left end of ML, P2 34.86, P3 38.58, P4 40.49, right off TR: P5 dodges, lands on BR, P1 44.08 (1139), P2 46.40 (804) |
| a6 | 48.51 | ≈ 49.0 | **fell**, walked left off BR (x 1016) | wall never moved |
| a7 | 50.98 | ≈ 66.9 | **fell** off the right end of BL (Right still held at the arrival) | P1 52.05, P2 53.80, P3 55.36, gap, P2 58.08, P3 61.61, P4 63.36, right off TR: P5 dodges, P1 65.77 |
| a8 | 68.34 | ≈ 75.35 | **wall** from the left on MR at x 944, no button held | P1 69.41, P2 71.16, P3 72.72, off the left end of ML, P2 74.04 (728) |
| a9 | 77.30 | ≈ 107.61 | **wall** from the right on TL at x ≈ 584: held **Left** and walked right | P1 78.37, P2 80.35, P3 81.91, P2 85.23, P3 88.84, P4 91.08, right off TR (dodge), P3 from above 92.58, P2 95.09, P3 98.05, P4 99.94, left off TR but too far (x 1107, passes P5 at 28 px: no touch), P3 102.31, P4 104.57, left off TR short: **P5 106.05 (843)** |
| a10 | 110.43 | ≈ 119.94 | **wall** on TL at x ≈ 571: held Left again | **straight through in 7.9 s**: P1 111.62 (956), P2 113.70 (655), P3 115.26 (879), P4 117.04 (622), P5 118.42 (820) |
| **a11** | d03 0.29 | **cleared d03 32.30** | — | below |

### Winning route (a11, times d03)

| Time | Input | What happens | Wall x (direction after it) |
|---|---|---|---|
| 0.42–1.65 | Right | wall starts 0.457; **P1** at 1.478 | 946, turns left |
| 2.16 | — | arrives over BL, x 560 | 847 |
| 2.30–3.45 | Left | **P2** 3.348 | 677, turns right |
| 4.03 | Right from 3.63 to 5.15 | arrives over MR (x 944), falls while moving right; **P3** 4.898 | 775 at the arrival; 900, turns left |
| 5.57 | Right 5.64–6.90, Jump 6.07–6.33 (x 385) | arrives on ML, tile gone; jumps the gap; **P4** 6.690 | 803; 642, turns right |
| 7.38–8.33 | short Right (in the hole) to x 1210, waits 0.3 s, Left from 8.03 | on TR; drops off its **left** side, P5 still at 1232 | 741 → 877 |
| 8.56–8.88 | Right (Jump in the air does nothing) | falls into **P3** from above, 8.796 | 945, turns left |
| 9.46–10.72 | Right 9.60–10.72, Jump 9.93–10.09 (**x 361, too early**) | misses the gap's far side, falls through to BL at x ≈ 565 | 848 → 665 |
| 10.97–12.2 | Left | **P2** 12.037 | 478, turns right |
| 12.41–14.4 | Right | **P3** 13.590, on ML 14.275 | 701; only 601 on arrival: too close to run to P4 |
| 14.81–15.8 | Left off the left end of ML, Right back in the air | falls onto **P2** 15.629 | 408, turns right |
| 16.10–17.2 | Right | **P3** 17.183 | 631; 533 on arrival: again too close |
| 18.10–18.8 | Left off ML, Right back | **P2** 18.771 | 402, turns right |
| 19.44–21.71 | Right 19.64–20.10, then **waits 1.6 s** on MR at x ≈ 1073 | lets the wall come right | 499 → 826 |
| 21.71–22.2 | Right | **P3** 22.028 | 871, turns left |
| 22.71 | Right 22.38–23.94, Jump 23.32–23.6 (x 421) | over the gap; **P4** 23.782 | 773; 619, turns right |
| 24.45 | Right 24.69–24.8 | on TR; walks off the **right** side: **P5 dodges at 24.97** | 716 |
| 25.02–25.50 | Left | falls past P5 onto MR, x ≈ 1104 | 797 → 866 |
| 25.89–26.25 | Right | **P3** 26.140 | 958, turns left |
| 26.82 | Right 26.53–28.29, Jump 27.49–27.68 (x 407) | **P4** 28.027 | 860; 686, turns right |
| 28.70 | **Left 28.83–29.02** (0.2 s) | walks off the **left** side of TR, falls at x ≈ 1128 onto P5 (1136): **P5 29.264** | 783; 865, turns left |
| 29.93 | Left 29.97–30.06 (moves him only ≈ 5 px, then the other way) | lands on TL at x ≈ 513 at ≈ 30.13 | 769 |
| **30.235–32.30** | **Right held** | walks **left** 513 → 298 at 105 px/s, into the door at **32.30** | 726 → 427 (131 px behind Nib) |

**Shortest route for a bot** (pieces all measured, a10 up to P5 and a11 for the end; the sum itself was never played). t = 0 when the wall starts:

| t | Step | Wall x |
|---|---|---|
| 0 → 1.02 | Right held: P1 | 946 |
| 1.68 | arrive BL, **Left held from the arrival** (a7: P2 1.09 s after it) | 850 |
| 2.77 | P2 | 694 |
| 3.43 | arrive over MR, **Right held from the arrival** (P3 0.87–0.90 s after it) | 793 |
| 4.33 | P3 | 918 |
| 4.99 | arrive ML, Right held, Jump at x ≈ 385–420 (P4 1.10–1.12 s after it) | ≈ 823 |
| ≈ 6.1 | P4 | ≈ 662 |
| ≈ 6.8 | arrive TR: Right 0.10 s so that he drops off the right edge (x ≈ 1221), then **Left held from the moment P5 starts** (a10: Left at 0.60 s after the arrival, feet y ≈ 190): caught at Nib (≈ 1200, feet ≈ 245) while P5 is still sliding, 0.70 s after the arrival | ≈ 857 |
| ≈ 8.1 | arrive TL, **Right held** | ≈ 762 |
| ≈ 10.5 | door | ≈ 420 |

Margins: after P2 the wall comes from the left; with Right held at once a wall at 775–793 on arrival is safe, 865 kills in 0.33 s, 901 in 0.08 s, 826 kills if he stands still. On ML the wall comes from the right; Nib needs ≈ 1.1 s to P4 (wall runs 158 px), so it must be at **x ≳ 725** on arrival (computed; seen to work: 773–936, given up at 533–709). On TL he needs ≈ 2.1–2.4 s, so the wall must be at **≳ 670** on arrival (computed; seen 769).

**Nib:** walk ≈ 245 px/s on all platforms except TL, normal controls, jump head up **54 px**, no double jump. Fastest fall 600 px/s.

### Observation versus inference

- **Solid:** geometry, all five links, flight time, wall speed, turning at the touch, tile, P5's slide, the reversed controls (three visits, both buttons).
- **Inference:** the start is a place (x ≈ 1056), not a clock after pressing Right: the two spawn poses give 1055 and 1057. A rule "first step to the right" fits just as well.
- **Inference:** P5's trigger is a zone to the right of TR, under its height. Seen only at x 1221–1258; between 1178 and 1221 not tested, and standing on the edge at x 1210 does not trigger it.
- **Inference:** the tile is tied to the arrival on ML (Nib never came there in another way).
- The catch of a10 looks generous: the last two frames show 33 px (alive), then 45 px (already dots) between the centres. The touch box of the moving P5 may lag a little behind its picture.

**UNKNOWN**
- What the wall does when it reaches the left or right side of the room (never got beyond 237 / 1148).
- Whether the thin platforms can be jumped through from below: no jump ever reached one from below.
- Whether Jump works on TL, whether it is reversed or lower, and whether the reversal is a zone or starts with the arrival; how Nib behaves if he falls off TL's right end.
- Whether leaving through the right side kills (only the left side was seen), and whether a ceiling exists.
- Whether the tile 440–488 would also vanish under a standing Nib, and whether P5 would dodge a second time.
- What happened between d02 105.999 and 106.250 (P5's first use): start and arrival are clear, the touch itself is in the hole. No sound in the recording.
