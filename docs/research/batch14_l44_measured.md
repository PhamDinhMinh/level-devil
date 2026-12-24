# Reference L44: measured notes (Batch 14, owner's play, passive recording)

Status: **5 / 5 stages measured** (one agent per stage). Recorded 2026-12-24, the owner played, Claude recorded passively; **all five stages cleared through the door, none with Skip.**
Captures: `~/qaplay-runs/batch13/` (`b13_l43_c03` 191 s to `_c07` 117 s; the run also holds Level 43 and 45), on the home Mac only (`MacBook-Pro-cua-MAC-2`), not in git.
Units: each stage names its own.

**The level's idea: every stage is another old arcade machine, and Nib is a part of it.** The same three buttons do something else each time.

| Stage | The machine | Lives / deaths |
|---|---|---|
| S1 | two paddles, Nib is the ball | 10 / 9 |
| S2 | an octagon, he runs round a ring with his feet to the middle | 3 / 2 |
| S3 | a ship among rocks | 4 / 3 |
| S4 | a lander | 19 / 18 |
| S5 | a wall of bricks, Nib is the ball | 5 / 4 |

**The owner's remark after playing:** some stages follow a rule one learns by heart; in the brick stage, for example, let the player go left or right to break them. In the reference the path of S1 and S5 is the same in every life. In ours what comes answers what he does, and every stage has more than one way.

---

## S1 (the ball of a two-paddle game): cleared by the owner through the door (recording `l44s1_a`, `l44s1_b`, cut from `b13_l43_c03` 188–240 s and `b13_l43_c04` 0–126 s)

Times are seconds of the chunk, "a" = c03, "b" = c04. **10 lives, 9 deaths, 1 clear**: in the door at b 123.65, no Skip. Clearing life b 94.85 → 123.65 = 28.8 s.

**In one breath:** Nib flies in straight lines like the ball of the oldest arcade game; Left and Right move the two paddles, one up and the other down; the paddles get shorter, the left one grows teeth on its upper half, and in the end the door hangs sideways on the right one.

### Geometry (play px)
| Piece | Place |
|---|---|
| Field | x 110–1185 between the tips of the teeth, y 51–589 |
| Side walls | teeth from top to bottom on both, always deadly |
| Left paddle | x 142–187, 192 high, later 144 |
| Right paddle | x 1099–1144, the same |
| Nib | starts in the middle, box middle (638, 307); box 26 × 32 |
| Paddles at the start of a life | y 217–409 both |
| Door | lies on its side on the front of the right paddle, 45 deep, 32 high, its middle about 23 px under the paddle's upper end |

### Rules
| Id | What | Seen in |
|---|---|---|
| R44-1-1 | He stands in the middle until the first button (L or R, held or pressed), then flies off **up and to the right, always the same way**, whichever button it was | L 227.4 a, 25.75 b; R 198.4 a, 59.3 b, 68.3 b, 8.2 b |
| R44-1-2 | **Left: left paddle down, right paddle up. Right: left up, right down.** Both at 200 px/s, at once, no slide; they stop at floor and ceiling. Jump does nothing (one press, a 199.65, five samples: speeds unchanged) | all lives |
| R44-1-3 | He flies at **(±200, ±263) px/s, always**: every one of about 100 legs measured. He never gets faster | all |
| R44-1-4 | The place on the paddle does **not** change the angle: only the sideways speed turns over. Floor and ceiling turn the up and down over | hits at a 200.65 (near the lower end) and a 209.64 (upper third): same speeds |
| R44-1-5 | Met on the very end of a paddle the up and down turns over too. That is the only way his path ever differs between two lives | a 205.1 (y 487, lower end 477), a 238.85, b 5.98, b 54.95 |
| R44-1-6 | On his **first way to the left paddle**, at x ≈ 240, **both paddles shrink from 192 to 144** in about 0.45 s, from both ends alike | a 204.86, 238.5; b 5.9, 14.7, 32.3, 65.8, 74.8, 101.35 |
| R44-1-7 | After the 2nd hit on the left paddle (4th in all), when he passes x ≈ 346 to the right, **the upper half of the left paddle grows teeth** (three, 48 px) for the rest of the life | b 84.73 (x 346), b 111.28 (x 347); there in a from 215.1, b from 43.5 |
| R44-1-8 | After the 3rd hit on the right paddle (5th in all), when he passes x ≈ 830 to the left, **the door hangs on the right paddle's upper end** | a 219.8, b 47.17, 89.68, 116.22 |
| R44-1-9 | Paddles stop him from the front only; past the front he flies on into the teeth of the wall | every death |
| R44-1-10 | He touches the door from the front or from under it, no button | b 123.65 (he came up from the floor to y 538, door y 437–471, x 1040) |

### The path of a clean life
First hit right at y 424 (2.25 s after the first button), then left at 487–494, right at 293–306, left at 87–113, right at 227–250, left at 414–453 (lower half!), then the door. After an end hit (R44-1-5) other heights: a 205.1 → right 424, left 221, right 123, left 433.

### Lives
| # | From – to | Hits | Died of |
|---|---|---|---|
| 1 | a 192.6 – 196.2 | 0 | right wall: paddle 169–360, he came at 533 |
| 2 | a 197.8 – 223.5 | 5 | left wall: paddle 166–309, he came at 433, with the door already there |
| 3 | a 225.8 – 230.0 | 0 | right wall: paddle 134–329, he at 424 |
| 4 | a 231.7 – 239.1 | 1 | left wall: he met the lower end of the paddle, it threw him down behind it |
| 5 | c03/c04 – b 6.45 | 1 | left wall, the same again (lower end 489, he at 497) |
| 6 | b 8.2 – 24.3 | 3 | left wall: over the upper end of the paddle, y 71 |
| 7 | b 25.7 – 55.2 | 6 | right wall: under the paddle with the door on it, met its lower end at 475 |
| 8 | b 58.8 – 66.4 | 1 | left wall: paddle 180–323, he at 391 |
| 9 | b 68.2 – 93.3 | 5 | left wall: paddle 303–449, he at 530 |
| 10 | b 94.8 – 123.65 | 6 | – (door) |
Nobody died of the teeth on the paddle.

### What makes it easy
The path is the same in every life: whoever knows the six heights only has to put the paddles there in time (he has 4.5 s for each crossing, the longest way of a paddle takes 1.9 s). This is the "learnt by heart" of the owner's remark.

### UNKNOWN
What the teeth on the paddle do (never touched) · whether a held Jump does anything · what happens when he meets the door's edge · whether a third shrinking or more teeth come after more than 7 hits · the exact line of R44-1-6 to about ± 7 px (one sample).

---

## S2 (he runs round a ring in an octagon, things fly at him out of the middle): cleared by the owner through the door (recording `l44s2_a`, cut from `b13_l43_c04`)

Times are seconds of b13_l43_c04. Stage on screen about 143.2, first run 144.63. **3 lives, 2 deaths, 1 clear**, in the door at **198.0**; no Skip. A clearing life takes 15.5 s from his first step to the door.
Units: about 33 ms between samples. **play px = capture px / 0.35 − 160** (x), **/ 0.35** (y). Angles: 0 = the top, + = clockwise. "Dist" = play px from the middle. "T +" = seconds after his first step in that life.

**In one breath:** he stands head up near the top of an empty octagon. Left / Right make him run round an invisible circle, his feet to the MIDDLE and his head outwards (not feet outwards, as it seems at first). 2.3 s after his first step small triangles fly out of the middle to where he is at that moment, then cogs, both harmless to anyone who simply keeps running. Then four big claw wheels come out slowly, always to the top, the right, the bottom, the left, and stay there: he is shut into one quarter. A holder comes out of the rim at the top right and a small door flies there. Whoever is in that quarter has won; the others sit behind a wheel, and then the top and the bottom wheel roll towards the left one.

### Geometry (play px)

| Element | Value |
|---|---|
| Middle of everything | (639, 359) |
| Octagon | walls 311 from the middle, half a wall 129; rim y 46 to 669 |
| His circle | his middle at dist **236** (82.5 capture px, constant to ± 0.2), his feet at about 218; nothing shows it |
| Start of a life | angle 0, upright |
| Triangle / cog / wheel, full size | about 20 / 51 / 109 across |
| Places of the wheels | dist **263**, angles 0, 90, 180, 270 (all three lives) |
| Holder | at 45, about 60 square, dist about 275; the door's middle ends at dist 245, 51 square |

### Rules

- **R44-2-1** The buttons turn him round the circle: **90 deg/s** (3.0 deg per 33 ms sample, all lives) = 371 px/s, one round in 4.0 s; full speed within two samples, he stands at once when let go. He does NOT run on by himself. His picture turns with him.
- **R44-2-2** Right = clockwise, Left = anticlockwise, also at the bottom (at 128 Left takes him to the right, 162.5).
- **R44-2-3** Jump does nothing: 144.16, 159.93, 175.39, 178.65 (held 0.4 s): angle and dist unchanged.
- **R44-2-4** The clock starts with his first step, not with the stage: first triangle at T + 2.28 / 2.27 / 2.29 although he waited 1.4 s, 0.15 s and 0.03 s. (Jump at 144.16 did not start it.)
- **R44-2-5** Triangles: 8, at T + 2.28, 2.54, 2.83, 3.09, 3.36, 3.63, 3.83, 4.10; **425 px/s**, straight, full size after about 0.25 s. **Each flies to the angle he has when it comes out** (24 of 24 within 4 deg; life 1 and 2 to the left, life 3 to the right, other angles each time: no list). It needs 0.55 s to his circle; running on he is 50 deg further then.
- **R44-2-6** Cogs: 4 groups of 3 (0.2 s apart), groups at T + 5.2, 6.2, 7.2, 8.2; **450 px/s**; aimed in the same way (all tracked ones within 4 deg, but for one badly tracked in life 1). In life 3 he stood still from 190.9 on and only went on at 191.26: the cogs of 190.94 and 191.14 passed behind him.
- **R44-2-7** Wheels: 4, at T + 9.3, 10.3, 11.2, 12.2, **151 px/s**, in the fixed order top, right, bottom, left, wherever he is (he was at 284, 246 and 27 at the first). Full size after about 0.4 s. They stay at the rim and turn; one on his circle cannot be passed.
- **R44-2-8** About T + 15.5 the top and the bottom wheel move in to dist 240 and roll at **30 deg/s** along the rim to the left one, meet there after about 3 s and come back (life 1, 163.1 on). The right and the left one stay.
- **R44-2-9** The holder is there and the door comes out of the middle at T + 14.2, **163 px/s**, growing on the way, always to 45 (3 of 3 lives); it stands at T + 15.7.
- **R44-2-10** The door takes him also just before it stands: life 3, 198.0, its middle at dist about 215.

### Lives

| Life | From | Way | End |
|---|---|---|---|
| 1 | 143.4 | Left all the time through triangles and cogs; stood at 138, later 128 (lower right quarter) when the wheels were in | **162.77** ran Left into the right wheel (at 101 deg, 57 px from middle to middle); the door had been standing in the next quarter |
| 2 | 164.4 | the same way; stood at 224 (lower left) | **181.02** hit by the bottom wheel rolling to the left (54 px) |
| 3 | 182.4 | Right all the time; let go at 27, again at 60, a touch of Left to 39 (upper right quarter) | **198.0** the door came to him, a touch of Right, in |

**Winning route:** hold one direction for 8 s, then stand between 20 and 70 deg before the first wheel arrives, wait 6 s. Nothing that flies can hit him while he runs on; the one thing to know is the quarter, and that is learnt by dying.

### UNKNOWN
- How far the two wheels roll back after they have met, and whether they go on to and fro (life 1 ends at 291 on the way back).
- Whether anything kills at the octagon's walls or in the middle (he never leaves his circle).
- What happens if he never moves (longest wait 1.4 s).

---

## Reference L44 · stage 3 (the ship among the cogs), measured

Source: b13_l43_c04 from 209.8 s to its end, c05 0 – 9.3 s (560 × 252, about 33 ms a sample; units: play pt = capture / 0.35, x − 160). Slices l44s3_a, l44s3_b. Tracker and fits: `l44_out/s3_work/`.
Mode: automatic tracing of Nib's outline (middle and long axis), the cogs, the door and the lit buttons in every sample.

## In one breath
Nib hangs in the middle of a closed field; Left / Right turn him, Jump pushes him the way his head points. Four cogs drift off with his first button, some grow large after a while. After 12.5 s a small door crosses the
field again and again, turning, on a straight line. Whoever stays alive until it comes past him is through. The owner cleared it on the 4th life, mostly by hanging still at the left.

## Geometry
| Thing | Place (play pt) |
|---|---|
| Field, seen | x 231 – 1049, y 97 – 626 (818 × 526); everything else is frame |
| Start | his middle (638, 360), upright, still |
| Cogs at the start (width 51) | A (350, 215), B (447, 502), C (830, 502), D (927, 215) |
| Large cogs | width about 106 and about 157 |
| Door | an ordinary small door, turning |

## Rules
- **R44-3-1 Turning:** 133 deg/s while Left or Right is held, from the first sample and with none after it (six long holds: 133 each, both ways). A push does not change it.
- **R44-3-2 Push:** along his head; net gain 138 – 160 pt/s² on straight stretches (211.3 s, 212.0 s, 226.8 s), so 200 – 220 without the drag.
- **R44-3-3 Drag:** he slows down by himself, steadily by 50 – 65 pt/s² (165 → 82 pt/s in 1.5 s; 80 → 35 in 0.7 s), not in proportion to his speed; he stands in the end (from 229.9 s for more than 16 s at one place). No sinking here.
  Top speed: none seen; the fastest were 263 pt/s (213.4 s) and 244 (stage 4).
- **R44-3-4 Joined edges:** he leaves on one side and is in on the other within one sample, speed and angle kept (213.80 s top → bottom, 214.67 s left → right). The jump is about 717 across and 430 up / down, less than the
  field: he vanishes and comes out about 30 to 50 pt inside. The cogs and the door come round too.
- **R44-3-5 The cogs start with his first button** (they stand while he does nothing, 226.1 s) and run off **a fixed list**: at 5.4 s after it cog A is at (747, 365) in life 4 and (742, 361) in life 1, whatever he did.
  Speeds: A (−60, −63), B (+94, −66), C (+25, +52), D goes to x 999 at once and then up at 25 pt/s. Straight lines, never turning.
- **R44-3-6 Growth:** A from 51 to 106 wide in about 0.8 s, 5.2 s after the start; B from 51 to 157 in about 2.8 s, from 8.2 s; the others stay small as far as seen (22 s). Which cog is which after a lap is read from its line.
  They go on moving at the same speed meanwhile.
- **R44-3-7 Contact** with any cog kills. They pass through each other.
- **R44-3-8 Door:** first seen 12.5 s after the start, coming in over the lower right corner; straight on at about (−190, +190) = 268 pt/s, over the edges like all the rest, turning about 200 deg/s anticlockwise.
  It passes him about every 4 s, on lines that lie side by side. It touches him or he touches it: through. It does not react to him.

## Lives (all by the owner)
| # | From | End | Cause |
|---|---|---|---|
| 1 | 210.3 s | 216.2 s | small cog C, coming down at the right side; he had gone out over the left edge and come in there |
| 2 | 217.7 s | 219.6 s | cog B, coming up from the lower left; he had only turned and pushed once |
| 3 | 221.4 s | 224.6 s | small cog A at the lower right |
| 4 | 226.2 s | c05 8.7 s | **through** after 22.5 s |

## The winning route
Turn left, one long push to the left (226.8 – 227.9 s), glide, a short push up, and from 229.9 s he **hangs still at (325, 282)** for 17.6 s; only the angle changes now and then. The door passes him at 1.2 s and 5.2 s of c05
about 50 pt away; at 7.3 s and 8.3 s he pushes twice for a moment towards its line and it takes him at (351, 309). So the stage can be waited out: that place lies on none of the lines of the list.

## UNKNOWN
A top speed; whether a third or fourth cog grows later than 22 s; the first 0.3 s of each life (the picture is hidden by the start); whether the inset of the edges (30 – 50 pt) is the same on all four sides.

---

## S4 (the lander): cleared by the owner through the door (`b13_l43_c05` from 11.98 s, all of `_c06`, `_c07` to 29.2 s; close-ups `l44s4_a` … `l44s4_d`)

Times are seconds of the chunk: a = c05, b = c06, c = c07. **19 lives, 18 deaths, 1 clear**: in the door at c 29.2, no Skip. Clearing life b 221.7 → c 29.2 = about 48 s. The owner paused b 92 – 195.6 (dead, screen standing still).

**In one breath:** Nib is a lander: Left and Right turn him, Jump pushes him the way his head points, and left alone he sinks a little; from the lower left he flies over a rock into a chamber in the middle, where the switch steps aside, opens the roof of the door's shaft, half closes the way out and sends a wall that shoves him into teeth; then out, over the top to the right and down the shaft, whose walls grow teeth.

### Geometry (play px; cells of 48)
| Piece | Place |
|---|---|
| Room | x 40–1240, floor y 529, open at the top |
| Start | his middle (73, 497), upright, on the floor at the lower left |
| Steps on the left | floor to x 183, then tops y 529 (from x 231), 480 (x 280–377); one tooth each at x ≈ 160 and 303 |
| Rock | x 329–377, y 337–383, teeth on top (x 352) and on its left side |
| Chamber | x 471–800, y 431–529 (98 high); ceiling 48 thick; mouth x 569–712 (143 wide); its whole **right wall is teeth** (x ≈ 788–800) |
| Teeth beside the mouth | on the ledges at x ≈ 496 and 736, top y 383 |
| Hanging pillars | x 329–377 and x 471–569, both to y 191, one tooth under each, one to the right at (625, 120) |
| Massif | x 760–1000, top y 143, teeth on its left side and on top (x 783, 929, 977, 1217), a notch at x 811–857 |
| Door's shaft | x 1000–1191, y 191–529, getting narrower to x 1097–1240 at the foot; roof y 143–191; door 1166, feet on the floor |
| Switch | on the chamber floor, x 629–651, 15 high; later x 531–557 |

### Flight (about 60 flights of 0.4–4 s)
| What | Value |
|---|---|
| Turning | 133 deg/s, at once, none afterwards; also on the ground. He keeps his angle there, he does not come upright |
| Thrust | 140–160 pt/s² net from standing, along his head (regression 182 with a drag of 0.53/s) |
| Left alone | he slows down and ends at about 15–35 pt/s downwards; never faster and faster |
| Top speed seen | about 220 pt/s (life 9, downwards) |

The model of the ship (thrust 215, steady brake 60, sink 25) fits within the noise.

### Rules
| Id | What | Seen in |
|---|---|---|
| R44-4-1 | Left / Right turn him, Jump pushes him towards his head, nothing else moves him | all |
| R44-4-2 | He sinks slowly when nothing is pressed | a 60.2, 138.3; b 28.8 |
| R44-4-3 | **Rock never kills**: floor, ledges, walls and ceilings, met with any side: 211 px/s on a ledge leaning 53° (b 60.93), 172 px/s on the floor (c 26.43). He only stops, and can turn and take off again | b 60.9, 205.7; c 26.4 |
| R44-4-4 | Every tooth kills at once | 17 deaths |
| R44-4-5 | When he comes down through the mouth (his middle at y ≈ 360–370) the **switch glides 96 to the left**, at about 145 px/s | a 60.5, 192.5; b 230.2 |
| R44-4-6 | Touching the switch opens the **roof of the shaft** at once: x 1060–1131, in about 0.1 s | a 65.48, 91.06, 142.33, 166.4; b 42.02, 212.03 |
| R44-4-7 | **1.0 s after the press** the left half of the mouth closes: x 569–640, in about 0.1 s; 72 are left | a 66.50, 143.29, 167.4; b 42.99 (b 212.26 already after 0.2 s: the press itself may lie earlier, hidden behind Nib) |
| R44-4-8 | **3.0 s after the press** a wall as high as the chamber (48 wide) leaves its left wall and crosses it to x 737–783, at about 125 px/s. It shoves him along, into the teeth on the right | starts a 68.47, 94.07, 145.33, 169.44; b 45.03 |
| R44-4-9 | He who flies up along the left wall (his middle at y ≈ 80, x ≈ 160) has a **slab** shoot out under him, x 40–329, y 143–191, in 0.25 s; 0.15 s later it rises at about 85 px/s and carries him out of the picture: dead | a 37.6 – 39.5 (one life) |
| R44-4-10 | When he passes the hatch (his middle at y ≈ 186) **teeth come out of both walls of the shaft**: at y 217, 263, 312 (x 1000 and 1191), 360, 408 (x 1049 and 1240), 457 (x 1097 and 1240) | c 23.43 |
| R44-4-11 | The door took him while he lay beside it, when he turned towards it (his box had touched it for 2 s before) | c 26.6 – 29.14 |

### The winning way
Up and over the rock, between the pillars, down through the mouth, on to the old place of the switch, up again and left on to the new one (press ≈ b 239.9), round to the right and out through the right half of the mouth before the wall is there (c 4.7), a long rest in the open middle (c 5 – 16), up at x ≈ 700, along the top at y 65–110, over the hatch slowly, one long coast down the shaft at x 1108 without touching a button, a last push down beside the door.

### Lives
| # | From | To | Died of |
|---|---|---|---|
| 1 | a 11.98 | 17.1 | slid along the floor into the first tooth (x 160) |
| 2 | a 18.5 | 30.7 | tooth right of the mouth |
| 3 | a 32.1 | 39.5 | the slab on the left (R44-4-9) |
| 4 | a 41.1 | 47.1 | left tooth of the rock |
| 5 | a 48.6 | 70.1 | **teeth on the chamber's right wall**, after the press |
| 6 | a 71.6 | 94.9 | the same |
| 7 | a 96.6 | 99.8 | tooth on the step (x 303) |
| 8 | a 101.2 | 116.5 | tooth on top of the rock |
| 9 | a 118.1 | 125.6 | tooth left of the mouth, at about 220 px/s downwards |
| 10, 11, 12 | a 127.0, 149.3, 173.3 | 147.7, 171.8, 200.3 | teeth on the chamber's right wall |
| 13 | a 201.6 | b 15.4 | got out of the chamber; tooth on top of the massif (x 977) |
| 14, 15, 16 | b 23.7, 47.6, 74.5 | 46.2, 73.1, 92.0 | teeth on the chamber's right wall |
| 17 | b 195.6 | 216.4 | the same |
| 18 | b 217.7 | 220.1 | left tooth of the rock |
| 19 | b 221.7 | c 29.2 | – (door) |

**9 of 18 deaths on that one row of teeth**: the wall comes from behind, and he flees too far to the right instead of up. Nothing in the room answers him: every life has the same chain with the same times.

### UNKNOWN
Whether rock kills at more than 211 px/s · what exactly kills on the slab (out of the picture or something above it) · whether the top can be crossed on the left above the picture · whether the wall kills by itself (nobody was caught between it and a plain wall) · what the door wants (upright, or only touched far enough) · whether the slab also comes after the press.

---

## S5 (Breakout, Nib is the ball): cleared by the owner through the door (recording `l44s5_a`, cut from `b13_l43_c07` 46.5–118 s)

Times are seconds of the chunk. **5 lives, 4 deaths, 1 clear**: in the door at 115.3, no Skip. Clearing life 72.6 → 115.3 = 42.7 s, 18 meetings with the paddle.

**In one breath:** Nib stands on a flat paddle under a wall of bricks; the first button sends him off, always up and to the right; he flies in straight lines at one angle, every brick he touches is gone, and he has to go on until he happens to come to the ceiling where the small door hangs upside down. The only thing that ever changes is the paddle, which gets a third shorter.

### Geometry (play px)
| Piece | Place |
|---|---|
| Field | x 276–1000 between the side walls, ceiling y 50, tips of the teeth in the floor y ≈ 560 |
| Bricks | three rows of 50 with gaps of 3, ceiling free above them (52 px): 7 at y 102–149, 5 at y 152–199, 3 at y 202–250; each row fills the whole width |
| Door | upside down on the ceiling, middle x 639, 34 wide, 46 deep |
| Paddle | y 482–530, 142 wide, later 97; starts at x 569–711 |
| Nib | stands on the middle of the paddle; picture in flight 26 × 32 |

### Rules
| Id | What | Seen in |
|---|---|---|
| R44-5-1 | He stands until Left or Right; Jump alone does nothing (47.7–48.2, 72.35). Then he flies **up and to the right, always**, whichever button it was | lives 1, 2, 3, 4, 5 |
| R44-5-2 | Left / Right move the paddle at 315 px/s, no slide, from wall to wall (x 283–1000) | all |
| R44-5-3 | He flies at **(±209, ±263) px/s, always**, never faster | all legs |
| R44-5-4 | The spot on the paddle and the paddle's movement do **not** change his angle: only up and down turn over. So his path is the same in every life: first brick at x 796 (third of the lowest row), second hit at x 853, third at x 507, fourth at x 424 | lives 2–5 (58.28 / 64.96 / 74.99 the same place) |
| R44-5-5 | A brick he touches is gone at once and throws him back. At the joint of two bricks both go (x 853: two of the middle row; 105 s) | 58.28, 74.99, 83.9, 84.1 |
| R44-5-6 | With his second hit on the wall (the middle row) **the paddle shrinks from 142 to 97** in about 0.6 s, from both ends alike; it does not shrink again | 58.3, 65.0, 75.0 |
| R44-5-7 | Nothing comes out of the bricks, no brick falls, no row goes by itself, the door never moves | whole clearing life |
| R44-5-8 | Side walls and ceiling throw him back; missed by the paddle he falls into the teeth | all deaths |
| R44-5-9 | He is in the door when he touches it from below, no button; bricks may be left over (none were here) | 115.3 (x 625, y 110) |

### Lives
| # | From – to | Wall hits | Died of |
|---|---|---|---|
| 1 | 48.8 – 50.6 | 1 | teeth: paddle went left (283–423), he came down at x 990 |
| 2 | 52.2 – 54.0 | 1 | teeth: paddle 803–946, he at 992: 40 px too late |
| 3 | 55.9 – 61.0 | 3 | teeth: paddle 349–443, he at 310 |
| 4 | 62.5 – 71.0 | 5 | teeth: paddle 860–954, he at 970 |
| 5 | 72.6 – 115.3 | 11 | – (door); the last four bricks took 27 s, because he cannot aim |

### What makes it easy, and dull
The path is a tape: who knows where he comes down puts the paddle there. At the end he flies the same long loop again and again until it happens to cross the last bricks and the door.

### UNKNOWN
What happens at the very end of the paddle (never met there) · whether he comes into the door with bricks under it from the side · whether anything hides in bricks when they are hit in another order (the order was always the same).
