# Reference L35 — measured notes (Batch 08, owner's play, passive recording)

Status: **5 / 5 stages measured.** Recorded 2026-12-23, the owner played, Claude recorded passively; all five stages cleared through the door, none with Skip.
One agent measured each stage. Captures: `~/qaplay-runs/batch08/b08_l35_c01`, `b08_l35_c02`, on the home Mac only (not in git).
Units: screen px of the 1600 × 720 capture (± 3 px), about 33 ms between samples, play px = screen px − 160.

**The level's idea: blocks that push.** Hardly a block kills by touch. They sweep, lift, block and squeeze him; holes, teeth and the edges of the picture do the killing.

| Stage | What pushes | The way |
|---|---|---|
| S1 | two pillars beside a gap, on a clock of 1 s | hop from ledge to ledge; at the last step stay on the near side |
| S2 | a block on each middle piece, every 2 s; the direction flips once; a block behind the door | jump with the clock; before the door jump back once |
| S3 | a wall over the full height, slow, never stops | three stairs, up, over and back under; through a stone that is only a picture; the door runs away |
| S4 | the ceiling; three buttons slow it, speed it up, slow it | turn back before the second button, press the third |
| S5 | blocks, a hanging block and a pillar between three groups of teeth | bait each one, then pass; last over the running teeth onto the block and into the door from above |

Owner's remarks: none for this level.

---

## S1 (jumping the one gap raises a pillar on each side of it; for six seconds the pair slides one step left, one step right, and sweeps him into the gap unless he hops over it each time; the last step is a bait) — cleared by the owner (recording `b08_l35_c01`, slice `l35s1`)

Owner's play, recorded passively. Times are seconds of c01. Positions are screen px (Nib ± 3 px, terrain edges ± 1–2 px); **play px = screen px − 160**. "Nib x" = centre of his black box.
Room visible from 13.33, first walk 14.06. **5 lives, 4 deaths, 1 clear**: into the door at **69.72**. Clearing life 49.09 → 69.72 = 20.6 s, of which ≈ 7 s are only play in front of and behind the door (62.9–69.6).
**Left through the door, not with Skip:** at 69.8 his grey shadow stands in the door, the teeth close 70.0–70.4, the door is gone by ≈ 70.5; the advertisement slides in only at 71.26. Skip was on offer since the fourth death.

**In one breath:** a flat floor, one 45 px gap, the door far right. As he jumps the gap, two pillars shoot up, one 97 px before it and one 98 px behind it, too tall to jump. One second later the right pillar slides to the gap and pushes him in. After that both slide right, left, right, left, one step per second: each step takes away the ledge on one side, so he must hop over to the other. Then only the right pillar steps back: the right ledge looks free again, but one second later that ledge falls away. He must stay **left**. Two seconds later the right pillar sinks, the gap closes to its old width, and the way to the door is free.

### Geometry (screen px; play px in brackets)

| Element | x | y | Notes |
|---|---|---|---|
| Floor left | 160–777 (0–617) | 480 to the bottom of the picture | open left edge of the picture |
| **Gap** | **777–822** (617–662), 45 wide (probably 48: 776–824) | to the bottom | deadly at the bottom |
| Floor right | 822–1440 (662–1280) | 480 | |
| Spawn | centre ≈ 271 (111) | feet 480 | |
| Door | 1302–1351 (1142–1191), centre 1327 (1167) | 431–480 | real, never moves |
| Pillar **L**, place 1 | **631–680** (471–520) | top **337**, 143 tall, 48 wide | left ledge 680–777 = 97 px free |
| Pillar L, place 2 | 728–777 (568–617) | same | stands on the gap's left edge: **no left ledge** |
| Pillar **R**, place 1 | 822–871 (662–711) | same | stands on the gap's right edge: **no right ledge** |
| Pillar R, place 2 | **920–968** (760–808) | same | right ledge 822–920 = 98 px free |

One step = 97–98 px (two 48 px tiles). From the first step on, the two keep 142 px between their inner sides, so they never crush him; there is always exactly one ledge.

```
y 337            |L |            .            |R |
                 |  |            .            |  |                         [door]
y 480 ===========|  |=========|  gap  |=======|  |=========================[1302-1351]
x             631  680      777      822    920  968
```

**Nib:** as always: ≈ 250 px/s, jump rises 63 px in the picture (feet 480 → 417), ≈ 0.44–0.47 s in the air, ≈ 105–110 px far.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R35-1-1** | **Two pillars rise** | **place: Nib over the gap going right, x ≈ 812** (play 652; 812, 812, 811, 811 at the fitted start), feet ≈ 57–63 px above the floor | L at 631–680 and R at 920–968 come out of the floor together, **450 px/s**, 143 px in 0.32 s. Once per life | start 24.241, 30.055, 38.276, 51.393. Life 1 jumped up at the gap three times, as far as x 781, and turned back: nothing |
| **R35-1-2** | **R slides left** to the gap | **time: +0.98 s** after the rise starts | only R: 920 → 822, **300 px/s**, 0.33 s | +0.982, 0.982, 0.984, 0.983 |
| **R35-1-3** | **Both slide right, left, right, left** | time: +1.98, +2.99, +3.99, +4.99 | both together, same 97 px, 300 px/s, 0.33 s each, then 0.67 s rest | life 2 +1.99, 2.99; life 3 +1.98, 2.99, 3.99, 4.99; life 4 +1.98, 2.99, 3.99, 5.00; life 5 +1.98, 2.99, 3.99, 4.98 |
| **R35-1-4** | **Bait: only R slides right** | time: +5.98 | R 822 → 920, 300 px/s; L stays at 631 **for good** | lives 4 and 5: +5.975, 5.976 |
| **R35-1-5** | **The right ledge falls away** | time: 1.0 s after R35-1-4 (+6.98 life 4; +7.08 life 5, see below) | the gap's right edge runs 822 → 920 at **≈ 450 px/s**, 0.22 s, whole depth: a gap of 143 px up to the foot of R | lives 4 and 5 |
| **R35-1-6** | **R sinks and the gap closes** | time: **2.01 s** after R35-1-5 starts | both start together: R goes down at ≈ 690 px/s (gone in 0.21 s); the gap's right edge comes back 920 → 822 at **200 px/s**, 0.49 s. Then nothing more happens | 47.267 (life 4, he is dead), 60.483 (life 5) |
| **R35-1-7** | **A pillar pushes, does not kill** | its side meets him | carries him along at its own 300 px/s, no harm; pushes him over the edge into the gap | R: 25.24–25.58 (910 → 814), 33.06–33.40 (910 → 814). L: 32.06–32.36 (698 → 778) |
| **R35-1-8** | **Pillars block** | walking against them | he stops at x ≈ 910 at R; he was never higher than 63 px, they are 143 | lives 2, 3, 4, 5 |
| **R35-1-9** | **The gap kills at the bottom** | feet ≈ 720 | bursts | 26.11, 33.93, 46.05 |
| **R35-1-10** | **The left edge of the picture kills** | Nib runs out at x ≈ 160 (play 0) | bursts there, in the air, last living sample x 168 | 20.53 → 20.57, life 1 only |
| **R35-1-11** | **The programme runs on without him** | — | after his death it keeps the same beat until the respawn, then everything is reset | lives 2, 3, 4 |
| **R35-1-12** | **Nothing guards the door** | — | life 5 jumps about in front of, above and behind it for 7 s, x 1032–1392: nothing moves | 62.9–69.7 |

**Time, not place:** the steps come at the same delay (± 0.01 s) with Nib at 910, 885, 846, 840 (first step), or 798 in the gap, 698, 743, 811 (second step), or dead. No button and no direction changes them.
Clock (rise starts = 0): rise 0–0.32 · R left 0.98–1.31 · both right 1.98–2.31 · both left 2.99–3.32 · both right 3.99–4.32 · both left 4.99–5.32 · **R alone right 5.98–6.31** · ledge gone 6.98–7.20 · R sinks 8.99–9.20 · gap closed 9.48.
Life 5 is 0.10 s later from R35-1-5 on. The recording has a hole of 0.22 s at 57.99–58.21, inside that very second; probably a hitch of the game. Design value 1.0 s.
The first delay is 0.98 and all others 1.00 (± 0.01): probably the clock starts one frame before the pillars are seen, so the true trigger lies about 4 px earlier (x ≈ 808).

Where one can stand (times after the rise starts):

| Time | Left ledge | Right ledge |
|---|---|---|
| 0–0.98 | free | free |
| ≈ 1.0–2.0 | **safe** | swept |
| ≈ 2.0–3.0 | swept | **safe** |
| ≈ 3.0–4.0 | **safe** | swept |
| ≈ 4.0–5.0 | swept | **safe** |
| 5.0 to the end | **safe** | swept, free again 6.0–7.0 (**bait**), then a hole until ≈ 9.5 |

### Attempts

| # | On the floor | Death | Killed by | How |
|---|---|---|---|---|
| 1 | 13.4 | 20.57 | left edge of the picture | three trial jumps at the gap, each turned back; then hops left out of the picture |
| 2 | 22.03 | 26.11 | R, first step | stands at R (910); pushed into the gap at +1.3 |
| 3 | 27.85 | 33.93 | R, third step | hops left at +1.20; stands at L (698) and is pushed; jumps from the edge at +2.37 to the right; stands at R again, pushed; jump pressed 0.07–0.1 s too late (feet already 482) |
| 4 | 35.97 | 46.05 | **the bait** (R35-1-5) | five right hops, then hops right a sixth time at +6.17 to the free ledge, stands at 910; the floor goes away under him |
| **5** | 49.09 | **cleared 69.72** | — | below |

### Winning route (life 5; rise starts 51.393)

| Time | After the rise | Input | Nib x | What happens |
|---|---|---|---|---|
| 49.32 | | Right held | 307 → 738 | |
| 51.126 | −0.27 | Jump + Right | 747 → lands ≈ 861 | over the gap; **pillars rise**; stops at R, 910 |
| 52.094 / 52.395 | +0.70 / **+1.00** | Left / Jump + Left | 835 → 744 | hop 1, R slides under way behind him |
| 53.095 / 53.262 | +1.70 / **+1.87** | Right / Jump + Right | 785 → 887 | hop 2 (jump pressed just past the edge, still taken) |
| 54.098 / 54.399 | +2.71 / **+3.01** | Left / Jump + Left | 827 → 721 | hop 3; stops at 698 |
| 55.134 / 55.334 | +3.74 / **+3.94** | Right / Jump + Right | 752 → 844 | hop 4 |
| 56.103 / 56.270 | +4.71 / **+4.88** | Left / Jump + Left | 804 → 718 | hop 5; stands at 692 |
| 57.37 | +5.98 | nothing | 692 | R steps back: the bait. **He does not go** |
| ≈ 58.1–58.3 | | Right, short | 692 → 735 | stands near the edge |
| 58.47 / 60.48 | +7.08 / +9.09 | nothing | 735 | ledge gone; then R sinks and the gap closes (60.97) |
| 61.750 / 61.783 | +10.4 | Right / Jump + Right | 750 → 861 | over the gap; no pillar any more |
| 62.95–69.2 | | jumps | 1032 … 1392 | plays about; jumps over the door and lands behind it at 1355 |
| 69.553 | | Left | 1387 → ≈ 1350 | into the door from the right, 69.72 |

The first five hops of life 4 were the same at +0.97, 2.07, 3.09, 4.03, 5.10. So a hop taken between ≈ 0.13 s before and 0.1 s after the step starts is good (latest seen that worked: +0.39 s, life 3, pushed to the edge first).

### Observation versus inference

- **Solid:** all places, speeds and the clock (straight-line fits, error mostly ≤ 1.7 px, worst about 4 px). Pillars push and do not kill. The right ledge is the last trap.
- **Solid:** the rise is set off once; crossing 812 again later (both ways, several times) changes nothing.
- **Inference:** trigger by place. All four crossings were jumps at full speed, so "x ≈ 800 (middle of the gap) + 0.05 s" fits as well as "x ≈ 808–812, no delay". Life 1 proves only that x 781 is not enough.
- **Inference:** a jump is still taken shortly after the edge: worked ≈ 0.05 s after leaving the floor (32.427, 53.262, 56.270), failed at ≈ 0.07–0.1 s (33.463).
- **Door:** resting at 1352–1355 (25–28 px right of its centre) did not let him in, and he passed above it with feet at 417–431; he went in at about 1350 or less.

**UNKNOWN**
- What happens if a pillar rises under him (nobody stood at 631–680 or 920–968 at the rise): lifted or killed.
- Whether he can outrun R: at the rise he is at 812 and R is at 920; it is ≈ 90 px high after 0.2 s, when he has reached ≈ 860. By the numbers no, never tried from a better jump.
- What a pillar does to a Nib who stands **outside** the pair (left of L or right of R), and whether its top can be stood on.
- Whether he would be crushed between R and something else: no such place exists here.
- The right edge of the picture (1440): not touched.
- Whether the programme can also start without a jump, or by falling into the gap past the trigger: not seen.

---

## S2 (one-tile blocks rise, slide and sink on the three middle pieces, for ever; past the middle of piece 2 they change direction; a taller block comes out behind the door and sweeps him back once) — cleared by the owner (recording `b08_l35_c01`, slice `l35s2`)

Owner's play, passive recording. Times = seconds of c01. Positions = screen px (capture / 0.35, ± 3 px); **play px = screen px − 160**. "Nib x" = centre of his black box. Samples ≈ 33 ms.
Room visible from ≈ 124.8, first input ≈ 127.9. **7 lives, 6 deaths, 1 clear**: in the door at **178.99**. Clearing life ≈ 170.3 → 179.0 = 8.7 s. Left through the door, **not** with Skip (Skip offered from ≈ 153 on; his grey shadow stands in the door 179.01, the door then sinks 179.55–179.74, teeth ≈ 180.5, stage 3 from ≈ 182.2).
Recording holes over 0.1 s: 136.82–137.05, 158.36–158.61, 165.73–165.99, 173.14–173.46. None covers a law on its own (each is seen in other lives).

**In one breath:** five floor pieces, four one-tile gaps, door on the last. On all three middle pieces at once a 48 × 48 block rises at the **right** end, waits, slides to the **left** end at 600 px/s, waits, sinks; every 2.0 s. When Nib passes x ≈ 720 (piece 2) the pattern flips: from 1.0 s later the blocks rise at the **left** end and slide **right**. They never crush or kill by touch: they block, lift and **push him into the gaps**. Jumping the last gap brings up a taller block behind the door that sweeps the last piece to the left, once. Jump back out of its way, then return.

### Geometry (nominal, 48 px tiles)

| Element | screen x | play x | y |
|---|---|---|---|
| Piece 1 (spawn) | 160–344 | 0–184 | top 384, bottom 432 (48 thick), nothing under it |
| Piece 2a ("P2") | 392–632 | 232–472 | same; 5 tiles |
| Piece "P3" | 680–920 | 520–760 | same |
| Piece "P4" | 968–1208 | 808–1048 | same |
| Piece 5 (door) | 1256–1440 | 1096–1280 | same |
| Gaps 1–4 | 344–392, 632–680, 920–968, 1208–1256 | 184–232, 472–520, 760–808, 1048–1096 | 48 wide, open to the bottom |
| Spawn | 224 | 64 | feet 384 |
| Door | 1352–1400, centre 1376 | 1192–1240, centre 1216 | 336–384 |
| Moving block, left place | first tile of P2, P3, P4 | 232–280, 520–568, 808–856 | 336–384 when up |
| Moving block, right place | last tile | 424–472, 712–760, 1000–1048 | 336–384 when up |
| Door block | 1352–1400 → 1256–1304 | 1192–1240 → 1096–1144 | 48 wide, **≈ 72–75 high** (top ≈ 311) |

(The middle pieces are called P2, P3, P4 below. The sides and the top are open: no walls, no ceiling.)

**Nib:** usual: walks ≈ 250 px/s, jump rise ≈ 57 px, ≈ 0.45 s in the air. A jump from the floor clears a 48 px block or gap.

### Laws

| R-ID | Law | Trigger | Measured | Evidence |
|---|---|---|---|---|
| **R35-2-1** | **Pattern A: right → left**, on P2, P3, P4 together, always in step | **time**: first rise 1.0 s after Nib is alive, then every 2.0 s (2.006–2.02) | see the clock | rises at 125.853, 127.874, 129.880 / 132.853, (134.86) / 141.191 / 149.596, (151.6) / 154.091 / 165.234, 167.240 / 171.302. Nib stood still in the first cycle of life 1 with no button held: same |
| **R35-2-2** | **Flip to pattern B: left → right**, otherwise the same clock | **Nib x ≥ ≈ 720 (play 560), then 1.0 s**; once per life | the A cycle already running finishes, no new A starts; B has its own clock from the crossing. In life 6 both are seen at once (A sinking at the left place while B rises there, 168.45–168.6) | B first rises 136.98, 143.95, 156.86, 168.45, 173.92; Nib x 1.0 s earlier: **724, 720, 719, 722, 718** (5 of 5). Lives 1 and 4 never got past 656: no flip |
| **R35-2-3** | B stays | — | going back left does not bring A back (life 6: back to 670 at 168.2, B starts all the same; life 3: back to 741) | lives 3, 6, 7 |
| **R35-2-4** | The blocks **push** | side contact while sliding | he goes along at the full 600 px/s; holding the other way does not help (life 6: Right held, still pushed left 781 → 670). At the end of the piece he hangs over the gap (centre ≈ 10 px outside) and falls | left: life 6. Right: life 2 (876 → 930, falls), life 3 (741 → 896), life 7 (1059 → 1184) |
| **R35-2-5** | The blocks **lift**, and do **not carry** | standing on one | rising, it lifts him 48 px unhurt (life 2, 134.88–135.08; life 7, 174.0). Sliding, it goes away from under his feet: he stays at his x and drops when it has passed | life 5: x 1036 on top from 157.56, down by 157.82 |
| **R35-2-6** | The blocks **block** when they stand | side contact | a jump into the side of the block at the left place of the next piece ends in the gap | life 3, x 959, 146.43 |
| **R35-2-7** | They never crush | — | no life ended by touch of a block | 7 lives |
| **R35-2-8** | **Door block** | **place: Nib jumping over gap 4, x ≈ 1230 (± 10; play ≈ 1070)**; once per life | rises behind the door (door drawn in front of it, so only what stands above the door is seen), easing out; full height ≈ 0.25 s after the trigger. Slides left at ≈ 470–480 px/s from ≈ 0.47 s after the trigger, 96 px in 0.2 s, to the left edge of the piece; waits ≈ 0.1 s; sinks ≈ 0.17 s at ≈ 430 px/s. Pushes Nib like the others | first seen above the door 161.449 (Nib 1256) and 176.237 (Nib 1253); slide starts ≈ 161.80, ≈ 176.62; at the edge 162.017, 176.83. Independent of the B clock (0.46 and 0.22 s after a B rise) |
| **R35-2-9** | It does not come again | — | second crossing in life 7 (178.24–178.98): nothing | 1 of 1 |
| **R35-2-10** | Door is real, opens from any side | touch | he drops into it from above | 178.976 → 179.010 |
| **R35-2-11** | Gaps kill at the bottom of the picture; **walking out of the left side of the picture kills too** | y ≈ 720; x ≈ 160 | bursts, the picture shakes | life 1 for the left side |
| **R35-2-12** | Death puts everything back | — | pattern A again, 1.0 s after he is there | 6 of 6 |

**Clock of one cycle** (0 = start of the rise; same for A and B):

| from | to | what |
|---|---|---|
| 0 | 0.17 | rises 48 px, 300 px/s |
| 0.17 | ≈ 0.58 | stands (0.4) |
| ≈ 0.58 | ≈ 0.90 | slides 192 px at 600 px/s |
| ≈ 0.90 | ≈ 1.17 | stands at the other end (≈ 0.27) |
| ≈ 1.17 | 1.34 | sinks, 300 px/s |
| 1.34 | 2.0 | **flat, nothing there (≈ 0.67 s)** |

No button, no direction and no standing still changes the clock: rises happened with nothing held, with Right, with Right + Jump, and while he was dead.

### Lives

| # | Alive | End | How |
|---|---|---|---|
| 1 | ≈ 124.85 | 130.5 | watches two cycles, then holds Left and walks out of the picture on the left |
| 2 | 131.85 | ≈ 138.6 | lifted by the block at the right end of P2, jumps from its top over gap 2; flip; stops at 876 on P3, **pushed right into gap 3** (137.84–137.94) |
| 3 | ≈ 140.2 | ≈ 147.1 | is pushed right on P3, saves himself with jumps; then jumps gap 3 while the block stands at the left end of P4: **hits it, falls into gap 3** |
| 4 | 148.6 | ≈ 151.6 | walks off the end of P2 without jumping, gap 2 |
| 5 | 153.1 | ≈ 162.75 | gets to P4 over the top of the block, hops twice over sliding blocks, jumps gap 4, stops in front of the door: **door block pushes him from 1336 to 1247 into gap 4** |
| 6 | 164.2 | ≈ 168.9 | crosses to P3 during an A cycle, **pushed left into gap 2** |
| **7** | 170.3 | **clear 178.99** | below |

Deaths: gap 2 two (one pushed), gap 3 two (one pushed, one blocked), gap 4 one (pushed), left side one.

### The way through (life 7)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| 170.44 | Right; jump 170.74–170.94 | 250 → 324 → lands ≈ 430 | over gap 1; A rises at 171.30 |
| 171.78–171.88 | Jump + Right | 574 → 633 | blocked for a moment by the standing block, over it as it starts to slide; lands at the very end of P2, stops |
| 172.61–172.88 | Jump + Right | 641 → 747 | blocks nearly gone; over gap 2; **passes 720 at ≈ 172.93** |
| to 173.63 | Right, jump 173.63–173.80 | 764 → 890 → 984 | over gap 3; block B rises under him at the left end of P4 (173.92), lifts him, he runs on over it |
| 174.27–174.80 | nothing | 1059 → 1184 | block slides, **pushes him right** the whole piece |
| 174.83–174.97 | Jump, then Left 175.03–175.17 | 1206 → 1219 → 1164 | gets off at the last moment, comes back behind the block, waits for it to sink |
| 175.90 | Right; jump 176.04–176.30 | 1170 → 1299 | over gap 4; **door block rises** |
| 176.64 | **Left**; jump 176.74–176.87 | 1293 → 1196 | jumps back over gap 4 in front of the sweeping block, comes down on the P4 block (at its right place), runs left over it, down at ≈ 1107 |
| 177.74 | Right; jump 178.07–178.27 | 1101 → 1296 | over gap 4 again, nothing comes |
| 178.64–178.74 | Jump + Right | 1321 → 1384 | drops into the door 178.99 |

Other ways that should work (not played): jumping up from the last piece onto or over the door block is too high from the floor (72–75 against 57 px of jump).

### UNKNOWN

- **Delay and place of the flip separately.** He crossed at the same walking speed in all five lives, so 0.8 s with x ≈ 768 fits as well as 1.0 s with x ≈ 720 (range allowed by the lives: 0.8–1.28 s, x 770–651). 1.0 s is preferred: it is also the delay of the first A rise.
- Whether a block A due between the crossing and the flip is always dropped: yes in the cases seen (next A due 136.87, 143.20, 156.10, 169.25, 173.31: none came).
- **Exact start of the door block**: hidden behind the door for its first 48 px; ≈ 161.33 and ≈ 176.15 from the shape of the rise (Nib 1226 and 1231). A trigger a little earlier with a short delay is possible.
- Height of the door block: 75 measured, nominal probably 72 (1.5 tiles).
- Whether a block squeezes him if something stands on the other side: cannot happen in this room.
- Whether the right side of the picture kills like the left one: nobody went there.

---

## S3 (a wall over the full height follows him from right to left at 72 px/s and crushes him; two steps push up in front of him, a stone he must walk through, and a door that slides away under his feet) — cleared by the owner (slices `l35s3a` = `b08_l35_c01` 183–240 s, `l35s3b` = `b08_l35_c02` 0–6 s)

Owner's play, recorded passively. All times are seconds of **c01**; c01 = c02 + **241.76** (capture clocks). Not recorded: 239.98–241.86.
Positions below are **play px** (screen x = play + 160; y the same). Nib ± 3, edges ± 2, block places rounded to the 48 grid. "Nib x" = centre of his black box. Samples ≈ 33 ms.
Room from ≈ 183.0, first input 183.35. **6 lives, 5 deaths, 1 clear** through the door at **245.93** (c02 4.17), **not Skip** (on offer from ≈ 217): the last input is Right into the door, his grey shadow stands in it, teeth close, the door sinks (≈ 246.4–246.7), the wall runs on, advertisement from ≈ 247.4.
Holes over 0.2 s: 190.37 (0.25), 222.90 (0.27), 230.52 (0.32), 238.19 (0.35), c02 5.39 (0.20, after the clear). No trigger lies in one, except that the second step and the bump of the clearing life came in the gap between the chunks.

**In one breath:** a zigzag: up a stair to the left, over its top, back down to the right, left along the floor under the stair, up the next one. Three times. As he leaves the start a wall over the whole height starts behind him and never stops. The tops of stairs 2 and 3 get one more step just before he is there. The floor way of bay 3 is closed by a stone that is only a picture. At the end the door slides 96 px right, under him, while he falls towards it; he lands left of it and walks back right into it.

### Geometry (play px, 48 grid)

| Element | x | y | Notes |
|---|---|---|---|
| Floor | 0–1280 | 432–480 | thin, unbroken; nothing under it |
| Hanging pillars P1, P2, P3 | 808–856, 520–568, 232–280 | 0–288 | 288 apart; the way is under them |
| Blocks under them | same x | 384–432 | gap under the pillar 96 high |
| Stair 1 (no trick) | 1096, 1048, 1000, 952 | tops 384, 336, 288, 240 | each 48 × 48 |
| Way down behind 1 | 856, 904 | tops 288, 336 | then floor right of 952 |
| Stair 2 | 808, 760, 712, 664 | tops 384, 336, 288, 240 | + step **U2: 616–664, top 192** |
| Way down behind 2 | 568, 616 | tops 288, 336 | then floor right of 664 |
| Stair 3 | 520, 472, 424, 376 | tops 384, 336, 288, 240 | + step **U3: 328–376, top 192** |
| Way down behind 3 | 280 (top 288); 328–376, 336–**432** (two blocks high) | | lower half **false** (R35-3-5) |
| Behind P3 | 232 (top 384), 184 (top 336), 136 (top 288) | | up to the left, then the drop to the door |
| Bump B | 480–511 | 414–432 | R35-3-6 |
| Door | 88–136, later **184–232** | 384–432 | real |
| Wall W | 48 wide, first 1192–1240 | 0–720, also below the floor | drawn over everything |
| Spawn | ≈ 1173 | feet 432 | between stair 1 and W |

```
y 192                                     [U3]                          [U2]
y 240              |P3|                       [376]       |P2|              [664]       |P1|            [952]
y 288   [136]      |P3|[280]                      [424]   |P2|[568]             [712]   |P1|[856]           [1000]         |
y 336      [184]            [328]                     [472]        [616]            [760]        [904]          [1048]      |W
y 384 [D]=>   [232]         [false]                  B    [520]                     .   [808]                       [1096] N|
y 432 ======================================================================================================================
play  88  136 184 232  280   328  376  424  472  520  568  616  664  712  760  808  856  904  952 1000 1048 1096 1144  1192
```
**Nib:** usual: ≈ 245 px/s, jump ≈ 63 high. Controls normal. One step (48) needs one jump.

### Rules

| R-ID | Rule | Trigger | Behaviour | Evidence |
|---|---|---|---|---|
| **R35-3-1** | **The wall starts** | Nib leaves the foot of stair 1 going left, x ≤ **≈ 1152** (last still sample 1152–1156, first moving 1144–1153) | at once, **left at 72 px/s** (71.6–72.1), constant until the room resets or the picture ends. Does not wait, stop or turn with his place, direction or buttons; runs on when he is dead and after the clear. Goes through all blocks and pillars | T0 = 183.67, 195.37, 199.15, 213.66, 217.93, 233.49; 6 of 6 |
| R35-3-1b | … not by the first input or time | — | Left pressed 0.13–0.34 s before the start; first input to start and spawn to start differ from life to life | 183.35 → 183.67; 195.10 → 195.37 |
| **R35-3-2** | **The wall pushes, and kills only when it squeezes** | touch | standing in its way he is shoved along at its speed (lives 1, 2: 0.4–0.5 s, unharmed). Against a block or pillar he bursts when **≈ 11–13 px** are left (he is 14 wide) | pushed 196.6–197.17, 191.5–191.9; deaths 1–4 |
| **R35-3-3** | **Step U2 comes up** | Nib x ≤ **≈ 752** going left (jumping from 712 to 664) | slides **left out of block 664** at y 240–288, 48 px at **600 px/s** (0.08 s); **0.235 s** after the first move it rises 48 px at 600 px/s to top 192. Then it stays: a wall of 48 on the top of the stair, one more jump. Harmless | first move 187.81, 203.07, 222.40, 237.575; 4 of 4 who got there |
| **R35-3-4** | **Step U3 the same** | Nib x ≤ **≈ 464** | the same out of block 376, to 328–376, top 192 | 206.895, 225.89 (life 6 not recorded, but it stands at 241.86) |
| R35-3-4b | Stair 1 has no such step | — | | 6 lives |
| **R35-3-5** | **The lower half of 328–376 is false** | walking in from the right on the floor | he goes **through** it, unseen inside for ≈ 0.17–0.2 s; the picture does not change. The upper half (336–384) carries him | 209.80–209.97, 228.58–228.82, 243.32–243.52; 3 of 3 |
| **R35-3-6** | **A bump B comes up out of the floor** | as he comes over the top of stair 3: Nib x ≈ 415, or 0.37 s after U3 starts (cannot be separated) | 31 wide, 17 high, terrain colour, narrower on top; looks like a button. **Never touched** (his nearest edge 460). The wall runs over it and nothing happens | 207.27, 226.26 |
| **R35-3-7** | **The door slides away** | Nib x ≤ **≈ 121** going left (off block 136) | **right at 300 px/s, 96 px**, 0.32 s, to 184–232, under block 184. Once | starts 230.33, 244.85; 2 of 2 who got there, at different wall times (T 12.4, 11.4) |
| **R35-3-8** | **The door is real** | from the left, last seen x 174 | | 245.93 |
| **R35-3-9** | **Left edge of the picture kills** | walking off left, last seen x 16 | | 231.31 |
| R35-3-10 | Reset | death | wall at 1192, U2, U3, B gone, door at 88 | all lives |

**The time he has.** Left edge of W = 1192 − 72 × T (T from T0), so one bay of 288 px = **4.0 s**. In each bay he must go back right around the lower end of the way down (Nib x ≈ 962, 674, 386) with W still right of him:

| Turn at | W is there at T | clearing life there at T | nearest W seen while he got through |
|---|---|---|---|
| ≈ 962 | 3.05 | 2.4 | 971 with Nib 961 (life 5, 221.00) |
| ≈ 674 | 7.0 | 6.2 | 722 with Nib 707 (life 5, 224.44) |
| ≈ 386 | 11.0 | 9.6 | 451 with Nib 441 (life 3, 209.44) |
| door | ≈ 13.3 | **12.4** | 297 with Nib in the door |

### Attempts

| # | T0 | Death | Nib / wall | How |
|---|---|---|---|---|
| 1 | 183.67 | 192.18 | 577 / 582 | stands 1.4 s on U2 looking; the wall shuts the way down, pushes him against **P2** |
| 2 | 195.37 | 197.19 | 1056 / 1062 | stands still on step 1048 (a test): pushed against block 1000, squeezed |
| 3 | 199.15 | 211.63 | 287 / 291 | finds the false stone; then stands in 280–328 and jumps only straight up (block 280 is his ceiling) instead of left over 232; squeezed against **block 232** |
| 4 | 213.66 | 216.27 | 1013 / 1005 | hangs jumping on step 1000, squeezed against block 952 |
| 5 | 217.93 | 231.31 | 16 / 230 | whole way; the door slides, he lands at 73 left of it, goes on **left** and off the picture |
| **6** | 233.49 | **cleared 245.93** | — | below |

Totals: squeezed 4, left edge 1.

### Winning route (life 6)

| Time | T | Input | Nib x | What happens |
|---|---|---|---|---|
| 233.28 | | Left, Jump 233.41 | 1181 → 1152 | wall starts 233.49 |
| to 234.95 | 1.5 | Left held, Jump on each step | → 930 | up stair 1 and over 952 |
| 235.0–235.93 | 2.4 | nothing, then Right | 904 → 1007 | drops beside P1, back right under 952, on the floor (W 1014) |
| 235.98 | 2.5 | Left | 1004 → 868 | along the floor under 904 |
| 236.4–237.5 | | Left + Jumps | 868 → 764 | under P1, up stair 2 |
| 237.575 | 4.1 | Left + Jump | 752 → 675 | **U2** comes up; jump onto 664, jump over U2 at 238.12 |
| 238.64–239.71 | 6.2 | nothing, Right from 238.85 | 581 → 718 | down beside P2, back right to the floor (W 742) |
| 239.74– | 6.25 | Left | 715 → … | under 616, P2, stair 3 (partly not recorded), over U3 |
| 242.05–243.12 | 9.6 | nothing, Right 242.36, off 242.97 | 293 → 424 | down beside P3, back right over 328, on the floor, bump not touched |
| 243.17 | 9.7 | Left held | 424 → 321 | **through the false stone** |
| 243.62–244.6 | | Left + Jumps | 316 → 184 | over 232 under P3, over 184 and 136 |
| 244.85 | 11.4 | Left | 121 → 64 | **door slides right** under him; lands at 64 at 245.19 |
| 245.43–245.93 | 12.4 | Right held | 64 → 174 | into the door from the left (W 297) |

### UNKNOWN

- **Bump B:** a button by its shape, but nobody pressed it. Candidates: (a) a bait that kills or closes the way, (b) a help (opens the stone, stops the wall), (c) decoration. The way needs neither a press nor avoiding it widely: he turns ≈ 50 px left of it. Whether the wall "pressed" it cannot be seen; nothing changed.
- B by place (x ≈ 415) or by time after U3 (0.37 s): both fit in both lives.
- R35-3-1: place (x 1152), or his first real jump beside stair 1 (≈ 0.1 s after Jump, feet ≈ 380). He always jumped from the same spot.
- Whether the false stone is false from the start or only after U3 / B; nobody touched it earlier. Whether it can be entered from the left, and whether the pocket 280–328 matters.
- Whether U2 / U3 can push or crush him (nobody stood in their way), and U3 in the clearing life (not recorded).
- Whether the wall also kills from above or from its right side: nobody was there.
- Left edge: the edge itself or an invisible thing there. One case.

---

## S4 (a ceiling comes down over the whole room; three floor buttons come up one after another and change its speed: the first slows it, the second makes it race, the third, far behind him, slows it most and takes the second away) — cleared by the owner (recording `b08_l35_c02`, slice `l35s4`)

Owner's play, recorded passively. Times are seconds of c02. **All x are play px** (screen px − 160), y = screen px. Nib ± 3 px, terrain edges ± 1–2 px, samples ≈ 33 ms apart. "Nib x" = centre of his black box.
Room visible from ≈ 57.2, first input **57.84**. **7 lives, 6 deaths, 1 clear**: over the pit at **96.63**, in the door by 96.98. Clearing life 86.6 → 96.7 = **10.1 s**. Left through the door, **not** with Skip (Skip on offer from ≈ 74; at 96.98 his grey shadow stands in the door, which closes 97.4–97.5, then teeth and eyes, stage 5).
Recording holes over 0.1 s in the stage: 74.85 (0.23), 82.00 (0.33), 89.27 (0.30, hides B3 coming up in life 7), 96.63 (0.35, hides the drop into the door).

**In one breath:** a flat floor under open sky, the door at the bottom of a pit at the right. A few steps right and button B1 comes up; 1.1 s later the ceiling comes in from above, over the whole width. Passing B1 slows it, but 0.6 s later B2 comes up on the way; passing B2, on the floor **or in a jump**, makes the ceiling fall 4.7 times as fast, and nobody reaches the door. One second after B2, button B3 comes up **behind** him, back near the spawn. He must turn round before B2 and press B3: the ceiling gets slower still and B2 disappears. Then walk to the door; a block jumps up in front of the pit, he jumps it and drops in.

### Geometry (play px)

| Element | x | y | Notes |
|---|---|---|---|
| Floor | 0–1280, the whole picture | top 480 | no walls; both sides open. The left edge kills (R35-4-9) |
| Spawn | centre 113–116 | feet 480 | Nib 14 × 40 standing |
| Pit | **1144–1192** (48 wide), centre 1168 | 480 to 576 | door at its bottom |
| Door (real) | 1144–1192 | 528–576 | grey 1150–1186; flush with the pit |
| Button **B1** | **433–463**, centre 448 | top 463 up, ≈ 474 pressed | half-round, terrain colour, ≈ 17 high; pressed ≈ 6 stays out |
| Button **B2** | **625–655**, centre 640 | same | |
| Button **B3** | **241–271**, centre 256 | same | |
| Block | **1096–1144** (48 × 48) | 432–480 | comes later; stands against the left edge of the pit |
| Ceiling | whole width | lower edge comes from above the picture down to the floor (≈ 480) | solid terrain; same height at x 269 and 1183 |

B3, B1, B2 stand 192 px apart (4 tiles). None is there at the start.

```
y=0    ######################## ceiling, lower edge moving down ##########################
                                                                          
y 432                                                              [block]
y 480        N         B3         B1         B2                    [block]|  |
       ===================================================================|  |=======
                                                                          |D |
x           115        256        448        640                 1096  1144  1192   1280
 triggers:    ~135 -> B1    pressed at 293(<-)  413(->)  604(->)      ~987 -> block
```

**Nib:** 247–255 px/s walk, jump ≈ 57 px high, controls normal.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence (lives) |
|---|---|---|---|---|
| **R35-4-1** | **B1 comes up in front of him** | **place**: Nib x ≈ 132–138 going right, ≈ 0.06 s later | rises 17 px in ≈ 0.06 s (≈ 300 px/s) | starts 63.91, 69.385, 75.41, 81.72, 86.76, Nib at 141 (he had let go and stood there), 152, 152, 152, 152. Not time: 0.15–1.3 s after the first input or the spawn. Lives 1, 2 never went right: no button, no ceiling |
| **R35-4-2** | **The ceiling comes in** | **time: 1.11 s after B1 starts up** (edge at y 0), pressed or not | first speed **≈ 108 px/s** (107, 110) | y 0 at 65.025 (x 273) and 76.524 (x 346), both 1.115 s after B1, before he had touched it; it came while he had stood still for 0.65 s in life 3. Lives 4, 6, 7 pressed B1 at 1.05–1.07 s: y 0 at 1.142, 1.133, 1.12 s, already at the slow speed |
| **R35-4-3** | **B1 slows the ceiling** | Nib's centre ≈ 20 px outside the button's edge: x ≈ **413** (between 409 and 414–419 in 5 of 5) | from then **61 px/s** (60.9–61.2), at once; the button stays down for good; passing it again does nothing | speed breaks 65.625, 76.826 on the press; 4, 6, 7 slow from the start |
| **R35-4-4** | **B2 comes up on the way** | **time: ≈ 0.62 s after B1 is pressed** (0.60, 0.63, 0.64, 0.605, 0.63) | same rise | starts 66.21, 71.085, 77.44, 83.39, 88.445 with Nib at 558 (→), 382 (←), 566, 558, 368 (←): not place or direction |
| **R35-4-5** | **B2 makes the ceiling race** | Nib's centre x ≈ **604** going right (between 601 and 607) | from then **288 px/s** (287.7–288.5), at once, down to the floor | breaks 66.41, 78.37, 83.61 (lives 3, 5, 6) |
| **R35-4-6** | **Jumping over B2 does not help** | — | life 5 jumped: B2 went down at x 599–607 with his feet ≈ 40 px above the floor, ≈ 23 px above the button. So the press zone is tall (or place only) | 78.323–78.356 |
| **R35-4-7** | **B3 comes up far behind him** | **time: ≈ 1.0 s after B2 starts up** (1.00, 0.975, 0.97, 1.00) = 1.6 s after B1 is pressed; B2 pressed or not | same rise | 67.21, 72.06, 78.41, 84.39. In life 5 B2 had been pressed only ≈ 0.07 s before, in life 4 never. Life 7: in the hole 89.27–89.57, fits (expected 89.45) |
| **R35-4-8** | **B3 helps: slowest ceiling, and B2 goes away** | Nib's centre x ≈ **293** going left (between 299 and 290) | from then **43 px/s** (43.2, fit over 7.9 s, error < 2 px); **B2 sinks into the floor** within ≈ 0.03–0.06 s and its place does nothing any more | life 7 only: speed break 89.867, B2 gone 89.90; he walks over 625–655 at 92.0, still 43 px/s |
| **R35-4-9** | **The left edge of the picture kills** | Nib's centre ≈ 7, half out of the picture | bursts | lives 1, 2, 4: 58.29, 60.66, 72.66 |
| **R35-4-10** | **The ceiling kills by crushing** | lower edge at **≈ 460–465**, i.e. ≈ 20 px below the top of his standing head (440) | first it pushes his picture down (feet to 488–494), then he bursts; no kill at the first touch. It goes on to the floor and stays until the respawn | last living / first burst sample: 454/466, 460/473, 457/465 (lives 3, 5, 6) |
| **R35-4-11** | **A block jumps up before the pit** | Nib x ≈ **985–990** going right (one life; see UNKNOWN) | 48 px straight up at ≈ 300 px/s, 0.16 s, then stands. Blocks his walk (he stops at centre 1087), does not kill; can be jumped, its top can be walked on. The ceiling goes on past it | start 93.48–93.49, up 93.65 |
| **R35-4-12** | **Everything resets** | death | respawn at 113–116: no ceiling, no buttons, no block | all lives |

Clock (life 7, B1 pressed at 87.81 = 0): ceiling at y 0 +0.07 · B2 +0.63 · B3 ≈ +1.6 · B3 pressed +2.05 at ceiling 120 · then (460 − 120) / 43 = **7.9 s** until the crush.
What B2 costs: pressed at ceiling y 110, 127, 44 (lives 3, 5, 6), the crush came 1.23, 1.20, 1.47 s later. From x 604 the pit is 540 px away = 2.2 s of walking: **not possible**. Without B2 the slow 61 px/s would leave ≈ 7.5 s after B1, but B2 stands between him and the door from 0.62 s on, when he can be at 565 at most. So B3 is needed.
Safe places: none seen on the floor. The pit is not filled by the ceiling, and the door in it ends the stage.

### Attempts

| # | Spawn (seen) | Death | Killed by | How far and how |
|---|---|---|---|---|
| 1 | 57.2 | 58.29 | left edge | walks left at once, out of the picture |
| 2 | 60.0 | 60.66 | left edge | again |
| 3 | 62.7 | 67.61 | ceiling | jumps on the spot, stops at 141 when B1 comes up, walks on over B1 and B2, lets go at 801 and watches it come down at 813 |
| 4 | 69.0 | 72.66 | left edge | stops on B1 (447), turns back left before B2 is there; B3 comes up at 256 when he is already at 144; keeps Left held and leaves the picture |
| 5 | 74.3 | 79.55 | ceiling | stops at 576 before B2, waits 0.8 s, **jumps over B2: it is pressed all the same**; turns back at 736 and is crushed at 634 |
| 6 | 80.7 | 85.06 | ceiling | walks over B1 and B2, turns back at 651 and runs for B3, is crushed at 356, ≈ 63 px (0.25 s) too early |
| **7** | 86.6 | **cleared** | — | turns back **before** B2 and presses B3 |

Totals: left edge 3, ceiling 3.

### Winning route (life 7)

| Time | Input | Nib x | Ceiling y | What happens |
|---|---|---|---|---|
| 86.48–87.93 | Right held | 113 → 441 | — | B1 up 86.76, **pressed 87.81**; he stops on it at 451 |
| 88.10–88.66 | Left | 450 → 313, stands at **301** | 13 → 49 | ceiling at 61 px/s; B2 up 88.445 behind him |
| to 89.83 | nothing | 301 | → 120 | waits 1.1 s for B3 (comes in the hole, ≈ 89.45) |
| 89.83–90.00 | Left | 299 → 259, stands on B3 at 250 | 120 → 127 | **B3 pressed 89.86**: 43 px/s, B2 gone |
| ≈ 90.5–94.13 | Right held | 250 → 1087 | 148 → 306 | walks 837 px over all three places; block up 93.49 (Nib 990), he runs against it from 93.89 |
| 94.16–94.33 | Jump + Right | 1087 | 307 | over the block, its top under his feet ≈ 94.45 |
| to 94.65 | Right held | → 1181, lands at **1190** (94.76) | 334 | flies over the pit and stands on its right edge |
| 95.46–95.68 | Right | 1190 → 1261 | 363 → 377 | walks away from the pit, waits 0.55 s |
| 96.30–96.58 | Left | 1261 → 1184 | 400 → 412 | |
| 96.60 → | nothing | 1184 → falls at 1178 | 412 | into the pit and the door; 1.1 s before the crush |

### UNKNOWN

- **R35-4-2, start of the ceiling:** whether it waits 1.1 s and then moves, or moves at 108 px/s from B1's rise on from ≈ 120 px above the picture. Both fit within a sample (the second predicts y 0 at 1.15–1.17 s in lives 4, 6, 7; measured 1.12–1.14, slightly in favour of the first).
- **R35-4-6:** tall press zone or pure place (no height limit): one jump only, feet 40 px up. B1 and B3 were only passed on the floor.
- **R35-4-8:** whether B3 still slows the ceiling once B2 has been pressed. Life 6 tried and died 63 px short of it; at full walk from 604 it needs 1.25 s one way, so an earlier turn might just make it.
- **R35-4-11:** place (≈ 987) or time (3.6 s after B3): only life 7 got there. Place is likely: no other life passed 813.
- Whether the ceiling stops on B3 or on the block if one waits longer: not seen; it passed the block's top (432) at the same speed.
- Whether the right edge of the picture kills like the left one: he turned at 1261.

---

## S5 (a corridor with both ends open: everything solid that comes up or down also moves; blocks shove him off the left end, a hanging block spoils the first jump, a pillar drives him on, and the door can only be entered from above) — cleared by the owner (recording `b08_l35_c02`, slice `l35s5`)

Owner's play, recorded passively. Times are seconds of c02. Positions are screen px (capture px / 0.35; Nib ± 3 px, edges ± 1–2 px); **play px = screen px − 160**. Samples ≈ 33 ms. "Nib x" = centre of his black box.
Room visible from **100.24**, first input ≈ **102.55**. **14 lives, 13 deaths, 1 clear**: into the real door at **173.80**. Clearing life ≈ 160.31 → 173.80 = **13.5 s** (of it 4.1 s standing at the door).
**Skip was not used**: on offer from about the 5th life on (seen from 116–117); the last inputs lead into the door, his grey shadow stands in it, the teeth close (≈ 174.3) and the door sinks, room empty until the advertisement (black 175.5).
Holes over 0.1 s: 108.61–108.78, 115.43–115.70, **132.39–132.71** (hides the pillar's trigger in life 7), 139.62–139.89 (hides block A's trigger in life 8), 146.88–147.18, 172.29–172.57 (he stands), 175.10–175.31. 122.90–122.98 is 0.08 s.

**In one breath:** at his first steps block A comes up in front of him, slides left and shoves him off the open left end (or he jumps it); 1.75 s after it came up it runs back right and parks before the first spikes. The first jump near those spikes brings a hanging block C down just behind them, he hits its side and drops on the spikes; it is up again after 0.9 s and never comes back. In the middle of the corridor a pillar comes down behind him and pushes him towards the second spikes. 1.5 s after it, block B rises behind the third spikes, slides up to them, and runs left at him: jump over it. Close to the door block D rises right in front of it and closes it from the side; half a second later the third spikes run at him: jump over them onto D, and drop into the door from above.

### Geometry (screen px)

| Element | x | y | Notes |
|---|---|---|---|
| Upper slab | 249–1351 | 288–383 | ceiling at **383** |
| Lower slab (floor) | 249–1351 | **480**–577 | corridor **97** high; below and beside it: nothing, a fall kills at the bottom of the picture |
| Spawn | centre 273 | feet 480 | 24 px from the left end |
| Spikes 1 / 2 / 3 | **489–537 / 777–823 / 1063–1111** (3 of 16 each) | 466–480 | same colour as the floor, 14 high; 3 moves later |
| Door (real) | 1303–1351 | 431–480 | at the very right end |
| Block **A** | comes up at **343–391** | 431–480 | 48 × 48; then left to 249–297 (the end of the floor), then right to **391–440** for good |
| Block **C** | **537–583** (48) | 383–431 | out of the ceiling; its left side stands exactly over the end of spikes 1; 49 px free below it |
| Pillar **P** | **631–680** | 383–480 | closes the corridor; slides right to **729–777** (touches spikes 2), stays |
| Block **B** | comes up at **1112–1160** (touching spikes 3) | 431–480 | slides left to 1017–1063 (other side of spikes 3), then runs left to **777–825**, on top of spikes 2 and against the pillar, stays |
| Block **D** | **1256–1303** | 431–480 | against the door, stays |
| Spikes 3, end place | **1209–1257** | 466–480 | against block D |

In play px: slabs 89–1191; spawn 113; spikes 329–377 / 617–663 / 903–951 → 1049–1097; door 1143–1191; A 183–231 → 89–137 → 231–280; C 377–423; P 471–520 → 569–617; B 952–1000 → 857–903 → 617–665; D 1096–1143.
All pieces are one 48 px tile and stand on a 48 px grid.

```
y 288  ____________________________________________________________________________
y 383  ______________________[ C ]____[ P ]________________________________________
y 431       <-[ A ]->                  | |->                       <-[ B ]     [ D ][door]
y 480   N              ^^^             | |     ^^^            ^^^->
       =============================================================================
x     273    343    489-537 583  631-680    777-823       1063-1111 1160   1256 1303 1351
```

**Nib:** walks 245–255 px/s, jump 57 px high, ≈ 0.44 s, ≈ 100–110 px far. Under the 97 px ceiling the jump is not cut (head at 386, ceiling 383). On top of a 48 px block feet 431, head 394.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R35-5-1** | **Block A comes up in front of him** | Nib x ≥ **284** (283.5–285; 13 of 13 visible; 11 px from the spawn) | out of the floor at 343–391, **300 px/s**, 0.16 s | starts 102.598, 105.941, 110.653, 114.211, 116.919, 123.952, 126.808, 142.298, 145.138, 149.031, 154.945, 157.686, 160.342 |
| **R35-5-2** | **A slides left and shoves him out** | **time: 0.20 s after A starts** (0.198–0.205 in the clean fits; he is at 310–333 by then, walking, standing or jumping) | **300 px/s** (297–302), 343 → 249 in 0.31 s, stops level with the end of the floor. It **pushes** him, he is not hurt; his Right button does not hold it. At the end he hangs at x 239 beside the floor and falls | pushed off: 103.1, 114.75, 140.27, 155.48; caught but jumped out of the push: 106.37, 110.85, 124.19, 149.32, 160.61 |
| **R35-5-3** | **A comes back right** | **time: 1.75 s after A starts** (1.735–1.758, 9 clean lives; also when he is dead) = 1.23 s after it stopped | **450 px/s**, 249 → 391 in 0.32 s, parks at 391–440 for the rest of the life. **Pushes** him along; leaves him at x ≈ 450, **39 px before spikes 1**, unhurt (4 of 4) | starts 104.356, 107.67, 112.40, 115.95, 118.656, 128.566, 150.787, 156.686, 159.443, 162.085; pushed 107.71 (324 → 447), 128.88, 151.0, 162.38 |
| **R35-5-4** | **Hanging block C comes down when he jumps at spikes 1** | **in the air** and Nib x ≥ ≈ **440**. Walking or standing there does nothing | 300 px/s, 0.16 s, 48 px. Solid. A normal jump over spikes 1 hits its side at x 527 and he falls straight onto the spikes | see "Why a jump" |
| **R35-5-5** | **C goes back up and is used up** | **time: 0.90 s after C starts** (0.89–0.915; 6 clean lives) | 300 px/s, 0.16 s; later jumps do not bring it back (5 of 5 lives) | up 119.663, 128.832, 146.779, 151.294, 162.149 (and 159.35); later jumps 120.29, 129.45, 147.18, 151.79, 162.70 |
| **R35-5-6** | **Pillar P comes down behind him** | Nib x ≥ ≈ **714** (711–718; walking, on the floor) | **455 px/s** (446–457), 97 px in 0.21 s, closes the corridor from ceiling to floor. He is past it (its right side is 680): it does not hit him, it takes the way back | starts 121.878 (x 714), 152.771 (711), 164.533 (718); life 7 in a hole |
| **R35-5-7** | **P pushes him towards spikes 2** | **time: 0.29 s after P starts** (0.284–0.301) | **300 px/s**, 631 → 729 in 0.32 s, stops against spikes 2, stays. Too high to jump. It **pushes** him; who does not jump lands in the spikes | life 5: stands at 733, pushed from ≈ 122.35, dies at ≈ 789, 122.52 |
| **R35-5-8** | **Block B comes up behind spikes 3** | **time: 1.49 s after P starts** (1.490, 1.488, 1.489; also with him dead) | 1112–1160, 300 px/s, 0.16 s | 123.368, 133.993, 154.259, 166.022 |
| **R35-5-9** | **B slides through spikes 3** | **0.25 s after B starts** (0.252, 0.256) | 300 px/s, 1112 → 1017, 0.32 s; the spikes stay where they are. Now it stands before the spikes, on his side | 134.245, 166.278 |
| **R35-5-10** | **B runs at him** | **0.953 s after B starts** (0.953, 0.953) = 2.44 s after P. Not his jump: he jumped 0.13 s before it in life 7, 0.18 s before it in life 14, at x 899 and 976 | **450 px/s**, 1017 → 777 in 0.53 s, to the pillar. A jump clears it. He can touch down on it: it runs on **under him without carrying him** (x stays 961 / 1033) and he drops to the floor behind it | 134.946, 166.975 |
| **R35-5-11** | **Block D comes up before the door** | Nib x ≥ ≈ **1149** (1147, 1151; on the floor, Jump still held but not in the air) | 1256–1303, ≈ **450 px/s** (425, 483: only 3 samples each), 0.11 s, stays. The door cannot be reached from the floor any more | 137.433, 168.451 |
| **R35-5-12** | **Spikes 3 run at him from behind** | **time: 0.49 s after D starts** (0.498, 0.478); he stood still at 1196 / 1204, so no place | **450 px/s**, 1063 → 1209 in 0.32 s, stop against D, stay. **Kill** | 137.931 (kills 138.13), 168.929 (jumped) |
| **R35-5-13** | **The door opens from above** | he steps right off D and falls into it | standing on D's right edge with x 1304 for 1.4 s does nothing; at x 1321, feet ≈ 440 he is in | 173.68 → 173.81 |
| **R35-5-14** | Spikes 1–3 kill, the void kills at y ≈ 715, everything resets with death | — | respawn at 273 ≈ 1.5–2 s later | all lives |

Clocks: A = 0 → left 0.20 → at the end 0.52 → back 1.75 → parked 2.07. C = 0 → down 0.16 → up 0.90 → gone 1.06. P = 0 → down 0.21 → right 0.29 → stop 0.61 → B up 1.49 → B left 1.74 → stop 2.06 → B runs 2.44 → stop 2.98. D = 0 → up 0.11 → spikes run 0.49 → stop 0.81.
Pattern: slow moves 300 px/s, fast ones (A back, P down, B run, D, spikes) 450 px/s.

**Why a jump (R35-5-4):** C started within ≈ 20 ms of the jump picture in 112.07 (x 447), 118.75 (452), 124.92 (470), 127.93 (453), 143.25 (471), 145.89 (462), 158.47 (463). Before it he had walked to 453–467 (lives 6, 9, 10, 13) and stood at 447 for 1.0 s (life 5): nothing.
Twice he jumped **before** the line, and C came in mid-air when he crossed it: jump at 401 → C at x **440.0** (150.379); jump at 439 → C at **441.7** (161.257). Jumps farther left (310–381) bring nothing. No button order fits all of these.
Not separable: "in the air" or "Jump held" (held in every case). Life 2 jumped at 490 already in the spikes, no information.

### Attempts

| # | Death | Killed by | How |
|---|---|---|---|
| 1 | 103.70 | void, left end | walks on, A shoves him off |
| 2 | 109.05 | spikes 1 | jumps onto A, waits, A pushes him back to 450; then jumps too late (484) |
| 3 | 112.45 | spikes 1 (block C) | clears A, jumps at 453, hits C at 527 |
| 4 | 115.33 | void, left end | A shoves him off |
| 5 | 122.52 | spikes 2 | turns back in the air under C, waits, passes spikes 1; stands still at 733 after the pillar and is pushed in |
| 6 | 125.32 | spikes 1 (block C) | like 3 |
| 7 | 138.13 | running spikes 3 | passes P and B; stands at 1196 before D |
| 8 | 140.83 | void, left end | A |
| 9 | 143.64 | spikes 1 (block C) | like 3 |
| 10 | 147.54 | spikes 1 | C away, but jumps too early (≈ 430), comes down on the last spike |
| 11 | 153.19 | spikes 2 | jumps too early (727) in front of the coming pillar, lands at 816 |
| 12 | 156.04 | void, left end | A |
| 13 | 158.87 | spikes 1 (block C) | like 3 |
| **14** | **cleared 173.80** | — | |

Totals: void through A 4, spikes 1 six (4 of them by C), spikes 2 two (1 by P, 1 early jump), running spikes 1.

### Winning route (life 14)

| Time | Input | Nib x | What happens |
|---|---|---|---|
| ≈ 160.21 | Right in short touches | 284 | A up 160.34, slides 160.55, catches him at ≈ 325 and pushes to 299 |
| 160.611–≈ 160.98 | Jump + Right, then Right | 319 → 299 → walks off A's top → lands 381 at 161.01 | over A while it goes on to the end |
| 161.244 | **Jump** + Right | 439 | the bait: C comes down 161.26 |
| 161.411–161.61 | **Left** in the air | 459 → lands ≈ 402, stands 387 | back out; C stays till 162.15 |
| 161.997–162.13 | Right | 393 → 433 | A comes back from behind 162.09, C goes up 162.15, A pushes him to **450** |
| 162.698 | Jump + Right | 461 → lands 555 at 163.08 | over spikes 1 |
| 163.1–164.50 | Right in touches (waits at 636 and 687) | → 713, rolls to 721 | **P down 164.53**, slides 164.82 |
| 164.97–165.04 | (pushed), Right | 721 → 750 | the pillar just reaches him and moves him, then he walks ahead of it |
| 165.072 | Jump + Right | 761 → lands 861 at 165.47 | over spikes 2 |
| to 165.67 | Right | stands 921 | B up 166.02, left 166.28 |
| 166.242 | Right | 930 → 967 | stands before B (1017) |
| 166.809 | Jump + Right | 976 → touches B's top 167.01 at 1024 → floor 167.31 at **1033** | B runs away under him 166.98–167.51 |
| 167.979 | Jump + Right held | 1036 → lands 1133 at 168.38 | over spikes 3 |
| 168.45–168.65 | Right | 1151 → stands 1204 | **D up 168.45**; spikes 3 run from 168.93 |
| 169.116 | Jump, then Right | 1206 → on D 169.32 | the spikes pass under him |
| 169.55–171.02 | nothing | 1304 | stands on the crack between D and the door |
| 171.018 | Left (touch) | → 1279 | steps back, stands 2.4 s |
| 173.544 | Right | 1281 → 1321 | off D's edge, falls into the door from above, in at **173.80** |

### Observation versus inference
- **Solid:** all places, sizes, speeds, delays; A, P, D by place; A's two slides, C's return, P's push, B's three moves and the spikes' run by time (same delays with him alive, dead, near or far).
- **Solid:** blocks and pillar push and do not hurt; only the spikes and the void kill here (0 deaths by a block itself).
- **Inference:** likely design values: rise 0.16 + wait 0.05 (A); P 0.1 s wait before it slides; B's run 0.4 s after its slide ends; spikes 0.4 s after D stands.
- **Inference:** if the triggers use his front edge, add ≈ 7–10 px in his direction.

**UNKNOWN**
- C: "in the air" or "Jump button held" at x ≥ 440 (see above); its right limit; what happens to a man standing under C (49 px free, he is 40 high).
- P's exact line (711–718, three lives) and whether it needs the floor: in life 7 the start lies in a recording hole (132.50 by calculation, he was then near 715, before or at his jump).
- What P, A or B do when he is caught between two solids, or stands where A, B or D comes up. Nobody was there.
- What B does to a man standing on the floor in its run: nobody tried. By A's and P's example it would push him left onto spikes 2.
- Whether D and the running spikes also come if he crosses 1149 in the air.
- Whether the door would take him in from the side before D is up (D always came first, 154 px away from the door).
