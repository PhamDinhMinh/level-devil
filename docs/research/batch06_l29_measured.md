# Reference L29 — measured notes (Batch 06, owner's play, passive recording)

Status: **3 / 5 stages measured (S1, S2, S3)**. Recorded 2026-12-22 16:22–16:28; the owner played and cleared S1–S3 and then had to leave, Claude recorded
passively. **S4 and S5 are UNKNOWN: not played, not recorded.** Three agents measured one stage each; the lead read frames of every stage ("Cross-check").
Captures: `~/qaplay-runs/batch06/b06_l29_c01` … `c04` on the home Mac only (not in git); below "c01" … "c04". These notes are meant to be enough without the
video. The scripts and pictures sat in a session scratch folder and may be gone.

## Level summary: one small spike (reference Part 2, door 13)

One idea: **a bare room with one small spike (or one small group) in it, and the spike is never just that.** Nib moves as always: 244 px/s, jump 57 px.

| Stage | Task | Tricks | Lives seen | Deaths | R-IDs |
|---|---|---|---|---|---|
| S1 | Three small spikes on a flat floor | They split up: one runs at him, one ahead to his landing place, one after him from behind; a block is suddenly there; all sweep out and come back | 25 | 24 | R29-1-1…12 |
| S2 | One small spike in the middle | It is the tip of a pyramid that rises, hangs, grows teeth underneath, falls; the way is over its steps, and their spikes come back behind him | 3 | 2 | R29-2-1…9 |
| S3 | One small spike on a plank | It comes at him, a ceiling nobody can see keeps him from jumping it, it sinks and comes back from behind, faster than he runs | 11 | 10 | R29-3-1…8 |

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

## Cross-check by the lead (frames read)

- S1, c02 60.3–68.4: block there from one frame to the next, the pair sweeping left, the three coming back from the right and passing under Nib on the block: confirmed.
- S2, c02 117.6–119.9: bare steps, the way over the top, the spikes coming back from right to left: confirmed.
- S3, c03 108.4–115.7: the spike walking left, sinking at 368, coming back from the left edge and catching Nib; the cells shown by his head: confirmed.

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
