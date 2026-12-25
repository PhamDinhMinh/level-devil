# Level 046 · Sinking Feeling (proposal, Batch 17) — sand and quicksand

Status 2026-12-25: **design proposal only, nothing built, nothing measured.** Every number below is a starting value for the probes.
Numbering: this level takes the place 046; the climb "All the Way Up" (now 046) becomes 050, the last level.
World 03 "Lost Desert". Rooms are our own on the 48 pt module; no layout is copied from any game. Rule ids R46-0-n are the level's rules, R46-k-n the stage's.
Physics used (P-S2, [PHYSICS_TUNING.md](../PHYSICS_TUNING.md)): run 244 pt/s, jump apex 60 pt, a running jump clears about 105 pt (48 / 96 / 120 pt gaps = 23 / 11 / 5 frames, 144 impossible), steps of 48 climbable, 72 not, collider 24 × 36.

## 1. The idea

Sand is a new material of the ground. Whatever stands still on it goes under: Nib, and anything else that stands on it. Moving slows it, a jump gets him out, and what the sand hides (its depth, a bottom, teeth, a door, a hole) is never shown until the sand is gone.

Goal text: **"Whatever stands still here goes under. Doors included."**

### 1.1 Level rules (every stage; the one thing the player has to learn)

| Rule | Text |
|---|---|
| R46-0-1 | **One look for every sand piece:** a flat ochre fill with sparse darker grains, flush with the stone beside it, no edge line, no mound, drawn as one mass with the ground down to the bottom of the room. Depth, a bottom, teeth, a post or a door under it are never shown. Stone keeps the terrain look. A sand piece looks the same whether it is 24 pt or bottomless. |
| R46-0-2 | **Sinking.** His depth d (pt of his body below the surface) grows **36 pt/s while he stands still**, **12 pt/s while he walks**, not at all in the air. Landing on sand sets d = 6 at once. Leaving the sand forgets d. |
| R46-0-3 | **Speed in sand** = 244 × (1 − d / 48): at d 12 → 183, d 24 → 122, d 30 → 92, d 36 → 61 pt/s. |
| R46-0-4 | **Jump** works from d ≤ 24 (the normal 60 pt arc from where he is: from d 24 he rises 36 above the surface). From d > 24 ("chest-deep") the button does nothing. |
| R46-0-5 | **Buried** at d = 36 (his head goes under): death, cause shown by the sand closing over him. A bed with a stone bottom at depth `cap` stops him there (alive, stuck to the chin at cap 30). A bed with teeth at depth `teeth_at` kills when his feet reach them. |
| R46-0-6 | Walking off the side of a bed onto stone is a step up of d pt: always climbable (d ≤ 36 < 48). Being pushed against a stone face counts as standing still. |
| R46-0-7 | **Flow.** A bed may flow sideways at `flow` pt/s; it carries his feet only while they are in the sand, nothing in the air. Its grain pattern drifts at exactly that speed: honest, readable, from the first frame. A flow that starts or turns on a trigger turns visibly at that moment and never before (0.2 s ramp). Being carried is not walking: a Nib who holds nothing on a flow sinks at 36. |
| R46-0-8 | **Level.** A bed's surface may rise (`fill`, a spout pours into it) or fall (`drain`, it runs out through a hole in its bottom) at a constant pt/s from a trigger or from frame 0. The surface moves visibly; a Nib in it keeps his d (a rising surface lifts him, a falling one lowers him). A door, a post or teeth under it appear exactly when the surface passes them. |
| R46-0-9 | **Stream.** A spout is a stone pipe mouth (honest, like a cannon) with a visible column of falling grains 24 wide. The column does not hurt; a Nib standing in it **in sand** sinks 60 pt/s faster. |
| R46-0-10 | **Things on sand.** A door standing on sand sinks at 24 pt/s and rides its flow; it can be entered while ≥ 24 pt of it is out. A door under the sand is not drawn (R46-0-1). |
| R46-0-11 | **Timings from landing (d = 6):** jump dead after 0.50 s standing / 1.5 s walking; buried after 0.83 s standing / 2.5 s walking. Distances walked from a landing without stopping: 252 pt until the jump dies, 343 pt until he is buried (from d = 0: 366 / 457). |
| R46-0-12 | **Hop lengths at 244 (P-S2):** free jump 105 pt in 0.43 s; under 72 pt of head room (bump at a rise of 36) 81 pt in 0.33 s; under 48 pt (rise 12) 47 pt in 0.19 s. A hop on sand loses about 18 pt to a flow of 180 during the 0.1 s on the ground. |

Nothing in the level has a tell: a bed does nothing until he stands on it, a flow is seen because it flows, a level is seen because it moves, and everything hidden is hidden by sand that is really there.

### 1.2 Depth tables (derived from R46-0-2…4; for the probes and the bot)

Standing still, from d 0 / from a landing (d 6):

| d reached | 12 | 18 (top below a broom at 420 when the surface is 432) | 24 (jump dies) | 30 (cap of A, C, the blocks) | 36 (buried) |
|---|---|---|---|---|---|
| from d 0 | 0.33 s | 0.50 s | 0.67 s | 0.83 s | 1.00 s |
| from d 6 | 0.17 s | 0.33 s | 0.50 s | 0.67 s | 0.83 s |
| in a stream (+60) from d 6 | 0.06 s | 0.13 s | 0.19 s | 0.25 s | 0.31 s |

Walking without a stop (speed falls with d; x(d) = 20.33 · (d − d² / 96) pt from d 0):

| d reached | 12 | 18 | 24 | 30 | 36 |
|---|---|---|---|---|---|
| pt from d 0 | 213 | 298 | 366 | 420 | 457 |
| pt from a landing (d 6) | 99 | 184 | 252 | 306 | 343 |
| speed there | 183 | 153 | 122 | 92 | 61 |

Against a flow of −180 the walking speed above is reduced by 180: nothing is gained from d ≈ 13 on. With +120 it is added: River R1 of 046·2 is crossed walking in ≈ 1.3 s at d ≈ 15.

Hops on sand: every landing starts at d 6; the next jump must come within 0.50 s (30 frames). A held Jump with the 0.10 s buffer re-jumps on the frame after landing. In a stream the same window is 0.19 s (11 frames).

## 2. The five stages

| Stage | Name | Role | Tier | Deaths (guess) | What is new |
|---|---|---|---|---|---|
| 046·1 | Don't Just Stand There | introduce | D6 | 8–15 | sinking, hidden depth, a sand shelf that lets him through, teeth over sand |
| 046·2 | Go With the Flow | repeat | D6 | 10–20 | flows; a river that turns under him; the door stands on sand |
| 046·3 | Hourglass | disguise | D6–D7 | 10–20 | the basin drains on a clock: the door is under the sand; what else is under it is teeth |
| 046·4 | Lie Low | invert | D7 | 12–25 | sinking is the shelter: a broom sweeps a low corridor, the only cover is to go through the floor, over the right place |
| 046·5 | Hourglass, Turned | combine (spike) | D7 | 15–35 | two chambers: the sand runs down from one into the other, fills it, lifts him, buries the door |

### 046·1 Don't Just Stand There (introduce, D6)

Room 1440 × 720 (`room_width` 1440, the camera follows), floor top y 480, walls 0–48 and 1392–1440. Nib starts x 120. Door x 1344 on stone 1296–1392.

| x | Piece | Rule |
|---|---|---|
| 48–240 | stone | start |
| 240–432 | **Bed A** (192 wide), bottom at depth 30 | R46-1-1: he sinks, slows, loses the jump at 24, stops at 30: stuck to the chin, alive; he wades out at 92 pt/s. Nothing here kills: it is the lesson |
| 432–528 | stone; 528–576 a step up to y 432 | two steps of 48 to the shelf |
| 576–1104 | **Shelf S** (sand, top 384, 24 thick, nothing under it) over **Bed B** (528 wide, bottomless) | R46-1-2: Bed B buries a walker 457 pt in, at x ≈ 1033, 71 short of the end. R46-1-3: the shelf lets him through at d ≥ 24: a walker from its start falls through at x ≈ 942 onto Bed B, lands at d 6, alive. Under the shelf 72 pt of head room: bump hops of 81, about 7 of them |
| 1104–1152 | stone | the shelf ends 96 above it: a drop |
| 1152–1296 | **Bed C** (144), teeth at depth 30; over it a ceiling block y 0–420 with teeth 420–432 on its underside at 1152–1200 and 1248–1296, a notch up to y 372 at 1200–1248 | R46-1-4: standing 0.83 s = the teeth; any hop under the teeth (rise > 12) = the teeth; walking straight through leaves him at d ≈ 7. In the notch a full hop (105) lands past 1296 on the stone |
| 1296–1392 | stone, door at 1344 | |

Solution: cross Bed A without stopping, up the two steps, Bed B **either** under the shelf (bump hops: land, jump within 0.5 s, ≈ 7 hops) **or** on the shelf (hop along it, or walk it and let it drop him near its end), walk Bed C without a stop, door.
Two ways at the important place (Bed B): under or over; each has its own risk (a hop that comes late / a shelf that gives way). Two ways at Bed C: walk through, or hop once exactly in the notch (take-off band 24 pt at ≈ 190 pt/s ≈ 7 frames: the second real way for whoever has learnt "hop").

Wrong routes: hold Right → buried at x ≈ 1033 (Bed B). Stand in Bed A to look → stuck, wades out (ends not cleared, "falls"). Hop through Bed C → ceiling teeth. Stop in Bed C to look at the door → teeth at 30. Stand on the shelf → through it in 0.5 s, lands in Bed B (alive). Drop from the shelf's end into Bed C and hop → teeth.
Why harder than it looks: Bed A teaches "walking keeps you up" and Bed B is just too long for it; Bed B teaches "hop" and Bed C kills the hopper. Every bed looks the same.
VTC: Bed A, B, C and the shelf are one look; the shelf's thickness, A's bottom and C's teeth are under sand. The ceiling teeth and the notch are honest terrain.
Open: Bed A's cap 30 (stuck) or 24 (he can still jump out)? Bed B 528 or 576 wide (the walker dies 71 or 119 short)?

Map lines for the spec (all OWN: there is no reference stage):
- O1 Bed A: sand sinks him, walking slows it, a jump gets him out, this one has a bottom (`BedA`).
- O2 Bed B: the same look, no bottom: too long to walk (`BedB`).
- O3 the shelf over Bed B is sand too and lets a stander through onto Bed B (`Shelf`).
- O4 Bed C under a tooth ceiling with a notch: the hopper and the stander die, the walker and the notch-hopper live (`BedC`, `Ceiling`).
Probe: the 7 hops under the shelf at every take-off frame of the 30-frame window; the shelf walker's fall point (≈ 942) with 0.1 s of hesitation added (≈ 870); the notch take-off band; whether a Nib stuck in Bed A can ever be pressed against the step's face (no flow here: he cannot).

### 046·2 Go With the Flow (repeat, D6)

Room 1296 × 720, floor top y 528. Nib x 100 on stone 48–240. Door at x 1128 (see R46-2-5).

| x | Piece | Rule |
|---|---|---|
| 240–288 | stone step, top 480 | a step of 48 from the floor |
| 288–720 | **River R1** (432, bottomless), flows **+120** (toward the door) from frame 0 | R46-2-1: 0.25 s after his first landing on it in a life it turns to **−180** (0.2 s ramp, the grain turns with it). Carried back, he is pressed against the step's face and buried in 1 s; or he jumps back onto the step. Against the turned flow a bump hop nets 63: 5–6 hops |
| 288–720 | **Shelf S** over R1, sand, top 432, 24 thick (48 above the step); a tooth ceiling over it (block 0–372, teeth 372–384) from x 384 to 672 | R46-2-2: on the shelf under the teeth no hop (12 pt of room). A walker from the step falls through at x ≈ 654 onto R1, which has not been touched and still flows +120: it carries him out before its turn (0.25 s; from x ≥ 589 he makes it). Whoever lands on the shelf later than x 337 falls through too early and meets the turn |
| 720–816 | stone | |
| 816–1104 | **River R2** (288, bottomless), flows **−180** from frame 0; a ceiling block 0–456 over 864–1032 (72 pt of room) | R46-2-3: walking nets 33 pt/s at d 6 and nothing at d 13; it is hopped: 81 − 18 = 63 net per bump hop under the ceiling, 87 in the open, about 5 hops. A stop under the ceiling = carried back onto the stone face at 816 and buried |
| 1032 | **Line L** (lap_line, dir +1, band: feet below y 520) | R46-2-4: fires only if he **walks** out from under the ceiling; a Nib whose feet are off the ground does not fire it |
| 1104–1248 | **River R3** (144, bottomless), flows **+60** toward the wall | |
| 1128 | **Door D** (1104–1152) on a stone post 24 wide (top 528, under the surface: not seen) | R46-2-5: when L fires the post drops 36 pt in 0.15 s. The door now stands on sand: sinks 24 pt/s, rides +60 (1128 → 1188 in 1 s), is gone (< 24 out) after 1.0 s |

Solution A: onto the step, onto R1 and ride; the moment it turns, hop against it to the stone; hop R2 under the ceiling; **walk** out at 1032 and jump within ≈ 0.4 s (from x 1032–1050, R2 drags): the 105 pt hop lands 1137–1155 on the door, which is then at 1154–1166 and still 24–30 pt out.
Solution B: the shelf, drop at its end, R2, and leave the ceiling **in the air** (bump hop from x ≤ 1020 lands ≤ 1101, in R2's last pt, then a full hop lands ≈ 1206 on R3 beyond the door; walk left 70 pt against +60 at 153 net, 0.46 s): the line never fires and the door never moves.
Two ways at R1 (ride and fight the turn / the shelf), two at the door (walk out and jump at once / leave the ceiling airborne).
Wrong routes: hold Right → ride R1, stand to see it turn → buried. Walk R1 after the turn → pressed at the step, buried. Stop under R2's ceiling → carried to the face at 816, buried. Walk out at 1032 and run to the door → the door is gone, he stands on R3 flowing into the wall, buried. Hop over R3 to the wall → buried at the wall.
Why harder than it looks: every flow is honest and can be read; what cannot be read is that the friendly one answers him and that the door is standing on the same stuff.
VTC: R1 before its turn looks exactly like a river flowing right (it is one). The door before L looks like a door on sand that happens not to sink (it stands on a post the sand hides). The step and ceilings are honest.
Open: the door's grace 1.0 s (24 pt/s) or 1.5 s (16 pt/s)? Does the turned R1 go back to +120 when he leaves it (proposal: no, it stays turned for the life)?

Map lines for the spec:
- O1 a river that carries him toward the door, and turns against him 0.25 s after his first step on it (`R1`).
- O2 the shelf over it, with a tooth ceiling: a walker is let down at its end onto the untouched river, which carries him out (`Shelf`, `ShelfTeeth`).
- O3 a river against him under a ceiling: hops only, no rest (`R2`, `Ceiling2`).
- O4 the door stands on sand; it sinks and drifts once he has walked out from under the ceiling; whoever leaves the ceiling in the air never wakes it (`Line`, `Post`, `Exit`).
Probe: the turn at 0.25 s against the fastest possible first landing (a jump from the step lands at x ≈ 393 after 0.43 s: the turn comes at ≈ 0.68 s, when he is in his second hop); every landing-to-jump window against −180; the door hop from x 1032 … 1050 at every frame of 0.4 s; way B's last walk left on R3 (d must stay ≤ 24: 0.46 s of walking adds 6: fine).

### 046·3 Hourglass (disguise, D6–D7)

Room 1296 × 720. Stone rims at y 480: left 48–240 (Nib starts x 120), right 1056–1248 (reached by nobody: a tease). **Basin** x 240–1056 (816 wide), stone walls down to its bottom at y 624, the whole bottom a row of teeth (under the sand). Surface at y 480 at frame 0.

| Piece | Rule |
|---|---|
| Basin drain (hole 624–672 in the bottom, under the sand) | R46-3-1: from frame 0 the surface falls **24 pt/s**: y 480 → 624 in 6.0 s, then the teeth are bare. The grain drifts toward the hole at **60 pt/s** from both sides (visible) |
| **Post P** (912–960, stone, top 576) with the **door** on it (528–576) | R46-3-2: under the sand at the start; its top shows at t 2.0 s (surface 528), it can be entered from t 3.0 s (24 out): from the sand beside it while the surface is between 552 and 606 (t 3.0–5.25), or from the post, which a jump from the surface reaches while the surface is above 630 (t < 6.25): always before the teeth come at 6.0 s |
| **Spout** in the ceiling over x 864–888 | R46-3-3: pours from t 2.5 s (a trap on the clock, started by the stage) straight onto the sand left of the post: +60 pt/s of sinking for whoever stands in the column |
| Rim jumps | R46-3-4: the right rim (480) can be reached from the surface only while the surface is above 534 (t < 2.25 s); 816 pt of hops take ≈ 3.35 s, against a flow that fights on the right half. Impossible by a second, in every life. The left rim can be regained in the same 2.25 s |
| **Blocks B1–B4** hanging from the ceiling, tops at y 432, x 240–336, 432–528, 624–720, 816–912; 24 of sand over 24 of stone (cap **30**) | R46-3-5: from the left rim up a 48 step; gaps of 96 (11-frame windows); each landing gives 0.50 s to jump before the jump dies; whoever is stuck wades off the edge and falls into the basin (alive). From B4 a 144 pt drop onto the post |

Solution A (the basin): hop right from the left rim (≈ 7 hops to the post, ≈ 3 s: the door opens as he arrives); the left half's flow helps; keep clear of the stream from 2.5 s; walk into the door from the sand or jump onto the post.
Solution B (the blocks): rhythm over B1–B4, drop onto the post from B4 (any time after 3.0 s: the door only gets more out, and the post never goes away).
Two ways, both open the whole life; B is the way for whoever has landed in a mess in the basin and climbed back to the left rim in the first two seconds, and for whoever waits.
Wrong routes: hop for the right rim → the surface is too low, buried at the right wall. Stand on the left rim and wait for a door → none, then B is the only way (not a softlock: B is always open). Stand in the basin → buried. Stand in the stream → buried faster. Land short of the post into the stream twice → buried. Too slow in the basin → the teeth at 6.0 s. Stand on a block → stuck at 30, slides off into the basin.
Why harder than it looks: it reads as "get out before the sand is gone" and both rims are a lie (one unreachable, one empty); the way is down with the sand. Then the sand on the door's side is where the spout hits.
VTC: the door, post and teeth are under the sand (R46-0-1). The blocks look like every shelf; their core is under their sand (046·1's shelf had none). The spout, the rims, the basin walls are honest terrain; the falling surface is honest motion.
Open: should the right rim be reachable by a perfect run (a 1 s route for experts; it would need a slower drain) or stay impossible? Blocks cap 30 (stuck) or `through` (fall through, as 046·1)?

Timeline of a life (the clock starts when he has control):

| t (s) | Surface y | What is true |
|---|---|---|
| 0.0 | 480 | flush with both rims; the grain drifts to the middle |
| 2.0 | 528 | the door's top shows beside x 936 |
| 2.25 | 534 | last moment a jump from the surface reaches a rim |
| 2.5 | 540 | the spout starts over 864–888 |
| 3.0 | 552 | the door can be entered (24 out) |
| 5.25 | 606 | last moment to walk into the door from the sand; from here only a jump onto the post |
| 6.0 | 624 | the sand is gone: teeth, and the hole at 624–672 |
| 6.25 | 630 | (the post would be out of reach from the surface: moot, the teeth came first) |

Map lines for the spec:
- O1 the basin drains on its clock; the grain runs to the middle (`Basin`).
- O2 the door comes up out of the sand on a post; it opens at 3 s and the teeth come at 6 (`Post`, `Exit`, `Basin.teeth_at`).
- O3 the spout at 2.5 s on the sand before the post (`Spout`).
- O4 the right rim is a lie by a second; the left rim is the foot of the second way (`@terrain`).
- O5 four sand-topped blocks with a stone core: a rhythm of 0.5 s windows, a drop onto the post (`B1`–`B4`).
Probe: the 7-hop basin run at every frame against the drain and the flow (the door must be open when the fastest run gets there, not before: else the fastest run is a wait); the rim at every take-off with the left half's +60; a stander on B4 at cap 30 wading off at 92 pt/s lands in the basin or on the post (both fine); a Nib who falls into the basin at t 5.9 (he dies at 6.0 on the teeth: shown).

### 046·4 Lie Low (invert, D7)

Room 1296 × 720. **Upper corridor**: a sand **layer** 24 thick, top y 432, from x 192 to 1104, nothing under it but the lower room; the ceiling block 0–372 with teeth 372–384 over 192–1104 (12 pt of head room: no hop). Start block 48–192 solid from 432 to 720 (its ceiling at 300). End ledge 1104–1248 stone, 432–456 only. **Lower room** 456–672 (216 of head room: full jumps), floor y 672, visible from the start under the layer.

| Piece | Rule |
|---|---|
| Layer | R46-4-1: walked, it holds 366 pt from d 0 (252 from a landing); standing, it lets him through in 0.67 s from d 0. He falls 216 and lands on what is below |
| Islands I1 480–528, I2 816–864 (stone, flush in the layer) | R46-4-2: a step on stone resets d. 192→480 = 288 pt (arrives at d ≈ 18), 528→816 = 288, 864→1104 = 240 |
| **Broom**: three saws r 12, centres y 408, a row 72 wide, patrol x 1080 ↔ 288 at **300 pt/s**, no pause, starts at 1080 going left at t 0.5 s (period 5.3 s) | R46-4-3: kills whatever stands in the corridor with its top above y 420: a Nib at d < 24. At d = 24 he is already through the layer. There is no ducking in the layer; the only cover is **down** |
| Lower floor, left to right | 192–480 teeth · **480–576 stone (A)** · **576–816 River R (bottomless, flow +120)** · 816–912 stone (B) · 912–1008 teeth (96) · **1008–1248 stone, door at 1200 (C side)** |
| Safe places to sink | R46-4-4: over 528–576 (onto A), over 576–816 (onto R: land d 6, the flow carries toward B), over 1056–1104 (onto the stone by the door). Everything else below is teeth |
| Lower way | R46-4-5: from A two hops in R (105 each, the flow adds 12 on the ground), one onto B, a running jump over the 96 of teeth (11 frames), door. From the C side straight in |

Solution A: walk from the start without stopping; the broom meets a walker at x ≈ 630 at t ≈ 2.0; stop at x ≈ 540 (t 1.5), sink, land on A at t ≈ 2.1 (broom at 650); R, B, the teeth, door.
Solution B: start on the start block, let the broom pass (it turns at 288 at t 3.1), walk behind it over I1 to the stretch over R and sink there whenever you like (the broom returns from 1080 at t 5.8); or go on over I2 and stop within 1056–1104 (a 24 pt band at ≈ 190 pt/s: 7–8 frames) for the C side.
Two ways at every pass of the broom: sink here (if what is below is safe) or be past it. Three safe landings, chosen by reading the lower room, which is visible.
Wrong routes: hop in the corridor → ceiling teeth. Stop over 192–480 to think → teeth. Stop on I1 when the broom comes → nothing to sink into, the broom. Walk on with the broom behind → it is faster (300 vs ≤ 244). Land on B and stop → B is safe (no softlock: the 96 teeth can always be jumped). Jump short of the 96 teeth → teeth.
Why harder than it looks: four stages of "never stand still" and now standing still is the move; and it must be done over one of three places while a clock runs that he can see but not stop.
VTC: the layer looks like every shelf; what is under it is in plain sight. The broom and all teeth are honest. The islands are stone and look like stone.
Open: broom 300 pt/s (walker caught) or 240 (a walker who never stops stays ahead for one length)? Teeth 912–1008 at 96 (11 frames) or 120 (5 frames, the stage's one precise action)? Proposal: 96.

The broom's clock (position of the row's middle; it is 72 wide):

| t (s) | 0.5 | 1.4 | 2.3 | 3.1 | 4.0 | 4.9 | 5.8 | 6.7 | 7.6 | 8.4 |
|---|---|---|---|---|---|---|---|---|---|---|
| x | 1080 → | 810 | 540 | 288 (turn) | 558 | 828 | 1080 (turn) | 810 | 540 | 288 (turn) |

A walker from the start (192 at t 0, ≈ 230 → 200 pt/s) is at 540 at ≈ 1.6 s and at 630 at ≈ 2.0, where the broom is: he has to be sunk through by then, over A (528–576) or over R (576–816). Behind the broom (after 3.1 s) he has 2.6 s before it comes back from 1080: enough for 288 pt of layer to I1 and 288 more to I2, not for the whole layer (912 pt ≈ 4.3 s). So every life has a stop in it, and the stop is the stage.

Map lines for the spec:
- O1 a sand layer as the floor of a low corridor, teeth above: no hop (`Layer`, `Ceiling`).
- O2 the broom, by the clock, faster than he is; it kills whoever is not through the floor (`Broom1`–`Broom3`).
- O3 two stone islands reset him and offer no cover (`I1`, `I2`).
- O4 the lower room is in plain sight: three places where falling is safe, the rest teeth (`@terrain`, `LowerR`, teeth rows).
- O5 the lower way: a river with the flow, a stone, 96 of teeth, the door (`LowerR`).
Probe: the walker's meeting point with the broom at ±0.1 s of start; the sink from d 18 (I1 to 540 adds 1 pt: stop at 540 → through at 0.17 s + the fall 216 pt in 0.41 s); whether a Nib who falls onto A's left edge (480–528) can be hurt by the teeth at 192–480 (his collider must land whole on A: the sink band is 528–576 for that reason); the broom's turn at 288 against a Nib standing at the start block's edge (x ≤ 180: 36 pt clear).

### 046·5 Hourglass, Turned (combine, D7, the spike)

Room 1296 × 720, both chambers on one screen. **Upper chamber** y 0–384: stone rim 48–240 at y 336 (Nib starts x 120), stone rim 1056–1248 at 336 (empty), between them a **trough** 240–1056 of sand 336–384 (48 deep) on a stone floor 384–432. **Spout** in the ceiling over x 636–660. **Lower chamber** 432–672, width 48–1248, floor at 672 all **teeth**. **Ledge E** 1152–1248 at y 528 (stone, teeth under it), the **door** on it at x 1200 (480–528).

| Piece | Rule |
|---|---|
| Neck N: hole 624–672 in the trough's floor, under the spout | R46-5-1: the trough drains through it (and through H) at 24 pt/s: empty at t 2.0. The stream falls through it into the lower chamber the whole life |
| Hole H: 912–960 in the trough's floor | R46-5-2: under the sand until t ≈ 2.0, then a bare hole: the second way down, far from the stream |
| Lower level | R46-5-3: rises **30 pt/s** from 672 at frame 0; the teeth tips (657) go under at 0.5 s but bite until the sand over them is 36: **safe from t 1.2 s** (surface 636) |
| Lower flow | R46-5-4: away from the stream at ±60 on either side (visible) |
| Ledge E, 528 | R46-5-5: a jump from the surface (d 6, rise 60) reaches it from t 3.0 s (surface 582); the door is < 24 out from t 5.6 s (surface 504); from t 6.6 the surface presses whoever is left into the teeth under the upper floor (432–444): the life ends |
| Trough | R46-5-6: sand 48 deep on stone: cap 48, so d 36 comes first: standing 1.0 s = buried, as everywhere |

Solution A (early, with the sand): one hop in the trough toward the neck, drop through it at t ≥ 1.2, land in the stream at d 6 (it sinks him at 96 pt/s standing: jump within 0.19 s, or walk out at 72 pt/s of sinking; the jump buffer makes it a held button), the flow carries him right; hop to x < 1152 under nothing, at t ≥ 3.0 jump onto E (not from under it: teeth), door by ≈ 3.5 s.
Solution B (late, dry): stay on the left rim until the trough is empty (2.0 s), walk its stone floor to H, drop (lands at ≈ 2.4 at x ≈ 936, right half, flow +60), two hops, onto E at 3.0, door by ≈ 3.5–4 s.
Two ways: the stream or the hole; one is fast and tight, the other calm and shorter on margin (2 s).
Wrong routes: stand in the trough → buried at 1.0 s. Through the neck at once → the teeth below (t < 1.2). Stand in the stream → buried in 0.3 s. Ride under E → its teeth. Wait on the right rim → nothing; back over the empty trough (safe stone), down H. Stand on the lower sand → buried. Too slow → the door is under at 5.6, the ceiling teeth at 6.6.
Why harder than it looks: everything from the level is on the clock at once: the trough sinks under him, the lower sand lifts him, the stream buries him, the flows pull, the door drowns, and all of it is honest and visible except the hole H and the depth over the teeth.
VTC: the spout, stream, holes (once bare), teeth, ledge are honest. H under sand is sand. The lower teeth under thin sand look like sand (R46-0-1, as 046·1 Bed C).
Open: fill 30 pt/s (door gone at 5.6) or 24 (7.0)? Should the right upper rim hold a switch that turns the hourglass (a drain for the lower chamber: the sand goes back down, the door comes out again, but the ledge is out of reach)? Proposal: no switch; keep it dense.

Timeline of a life:

| t (s) | Trough surface | Lower surface | What is true |
|---|---|---|---|
| 0.0 | 336 | 672 | the stream falls through the neck onto bare teeth |
| 0.5 | 348 | 657 | the teeth tips go under (they still bite) |
| 1.2 | 365 | 636 | 36 of sand over the teeth: landing below is safe |
| 2.0 | 384 (empty) | 612 | the trough is stone; the hole H is bare |
| 3.0 | – | 582 | a jump from the surface reaches the ledge E (528) |
| 5.6 | – | 504 | the door is less than 24 out: closed for the life |
| 6.6 | – | 474 | whoever is in the sand is pressed into the teeth under the upper floor |

Map lines for the spec:
- O1 the trough drains under him while he stands on it; the neck is the way down and the stream goes with it (`Trough`, `Spout`).
- O2 the lower chamber fills; its teeth are safe only under 36 of sand (`Lower`).
- O3 the stream buries a stander in 0.31 s; the flows carry him away from it (`Lower.stream`).
- O4 the ledge with the door, teeth under it; reachable from 3.0 s, drowned at 5.6 (`E`, `Exit`).
- O5 the second hole, under the sand until the trough is empty: the dry way (`H`).
Probe: landing in the stream at every frame from 1.2 s with Jump held (the buffer must re-jump him; if it does not, raise `stream_sink` to 48 or let the stream push him sideways); way B's arrival at E (drop at 2.0, two hops, the jump at 3.0: a 0.5 s rest on the surface somewhere is allowed); a Nib on E before the door drowns, and one who stays on E after 5.6 (the surface covers E at 6.4 and he is buried at 6.6+: no softlock); the right upper rim: back across the empty trough takes 816 pt ≈ 3.3 s from 2.0 → H at 5.3, lands 5.7: too late by design, the life ends at 6.6 (acceptable? question 4).

## 3. Engine parts needed (all off by default; frozen levels unchanged)

| Part | What | Parameters | Nearest existing |
|---|---|---|---|
| **`sand_bed`** (new, `traps/sand_bed.gd`) | A rect of sand with the level rules R46-0-2…10: Nib's depth, speed scale, jump gate, burial, a bottom, teeth, a shelf he falls through, a flow, a level that rises or falls, a stream | `rect` (its top is the surface), `cap` (−1 none), `teeth_at` (−1 none), `through` (bool: fall out at d ≥ height), `flow` (pt/s), `flow_with` + `flow_delay` + `flow_to` + `flow_ramp` (0.2), `fill` / `drain` (pt/s), `level_with`, `level_min` / `level_max` (y), `stream_rect` + `stream_sink` (60), `sink_still` 36, `sink_walk` 12, `land_depth` 6, `jump_depth` 24, `bury_depth` 36. Signals `entered`, `left`, `through`, `buried`, `level_passed(y)` | `hollow_ground` (sinking through a slab), `cursed_ground` (ground strips with a rule), `moving_block` belts of 045·3 (carrying) |
| **Player hooks** | `Player.sand_depth`, `set_sand(bed)`; run scale and jump gate read it; death cause `buried`; the sand bed draws a mask over his sunk part (also over the door) | – | `Player.set_form` (045·4), `control_rule` run scale |
| **`spout`** (new, or `sand_bed.stream`) | Pipe mouth drawn as terrain, a column of grains at 360 pt/s down to the linked bed's surface; starts a `fill` | `mouth` (rect), `bed` (path), `start_with` / `start_delay`, `stop_with`, `width` 24 | cannon mouths of 023 (look), `shells` (a stream of things) |
| **`moving_exit.on_sand`** | A door that stands on a bed: sinks `door_sink` 24 pt/s once nothing holds it, rides the flow, enterable while ≥ `door_out_min` 24 is out; `post` = a `moving_block` under it that drops on a sign | `on_sand`, `door_sink`, `door_out_min`, `post` | `moving_exit.hop_vanish`, `pedestal` |
| **Painter** | Sand look in the desert terrain kit (R46-0-1); grain drift drawn only while a flow runs or a level moves (VTC §3 rule 10: redraw only while something really moves) | – | `BlockVisual` joined terrain |
| **Clock traps** | 046·3 spout at 2.5 s, 046·5 everything from frame 0: a stage-start relay | `lap_line` fired by the stage with `chain_delay` | `beat.start_with`, `first_input` |
| **Bot / QA** | Bot words `sunk N` (wait until d ≥ N), `level Y` (wait until a bed's surface passes y), `through` (wait until he has fallen out of a shelf); suite 58 (s1–s5); validator rule SAND_STUCK: a bed with a cap and a flow against him must leave him ≥ 40 pt/s of walking out, or kill | – | suite 57 |

The broom of 046·4 is three `saw_blade` with `patrol_a` / `patrol_b` / `patrol_speed` (exists). Teeth rows, ceilings, steps, the step-up and `room_width` exist. `hidden_spikes` with `teeth_at` is replaced by the bed's own teeth, so one piece draws and kills.

## 4. Risks and what to probe when it is built

1. **Softlocks (forbidden).** Probe every capped bed: 046·1 Bed A (wade out at 92, no flow); 046·3 blocks (cap 30, wade off the edge into the basin, which kills or carries on); the left rim of 046·3 (the blocks are always open); 046·4 lower B (the 96 teeth jump is always possible), lower A (R flows toward B); 046·5 the right upper rim (back over the empty stone trough); the lower chamber ends in the ceiling teeth at 6.6 s. Rule for the validator: no place where he can neither die nor go on within 10 s.
2. **Windows.** Narrowest actions: 046·1 notch hop ≈ 7 f (optional way); 046·2 the jump after the line ≈ 24 f, the 5–6 hops against −180 each 30 f; 046·3 block gaps 11 f; 046·4 the stop within 1056–1104 ≈ 7 f (one of three ways), the 96 teeth 11 f; 046·5 the stream landing 11 f with the buffer. All ≥ the D6/D7 floor of 5 f; one precise action per stage at most, as the system asks. With the 60 pt apex nothing in the level is a 120 pt gap; every gap is 96 or a drop.
3. **Lies that depend on the numbers.** 046·1 Bed B (the walker dies 71 pt short), 046·3 right rim (t 2.25 s against ≈ 3.35 s of hops), 046·5 the door at 5.6 s. Probe each with the bot at every take-off frame and with flow help: if any is winnable, widen (Bed B + 48, drain + 4 pt/s, fill + 2 pt/s) rather than let a free route stand. Also probe the opposite: 046·2's door must be reachable from every walking exit at the line, 046·5's ledge from the surface at t 3.0 with the flow pulling toward the wall under it.
4. **Readability on the phone.** Nib sinking 36 pt in 1 s must be seen; the sand mask must be exact at the surface; the door going under must be read as "it sank", not "it vanished".
5. **Determinism.** Every flow turn, level and spout is on a fixed clock or a fixed line; nothing follows him; the bot plays 046·3 and 046·5 by the clock (`level Y`).
6. **Performance.** The grain drift and the masks are the only per-frame drawing; keep them to the beds that move, none at rest (suite 27 checks the rest picture).
7. **Expected deaths are guesses** (no play yet); the system wants 8–30 and one spike (046·5).

## 5. Questions for the owner

1. The sand look: one honest look for every sand piece, flush with the stone (R46-0-1), with depth and what is under it hidden by the sand — or sand that cannot be told from stone at all (then 046·1 is a hidden-floor level and the rule of two ways is harder to keep)?
2. Burial time: standing still 1.0 s to death (36 pt/s), or slower (1.5 s) for the phone?
3. 046·3: keep the right rim impossible, or make it a 1 s route for a perfect run (slower drain)?
4. 046·5 as the spike (door gone at 5.6 s, life over at 6.6 s): dense enough, or add the turning switch on the right rim?
5. Is the desert art (a sand fill in the terrain kit, a stone pipe mouth) part of this batch, or is sand drawn with the present kit's second colour until the World 03 art pass?

## 6. Built (2026-12-25)

Approved by the owner on 2026-12-25 (no question of §5 answered: the proposals above were taken) and built the same day as `tools/levels/batch17/l046.py`
with `traps/sand_bed.gd`, `traps/spout.gd`, `traps/sand_door.gd`, suite 58 and [BATCH_17.md](../BATCH_17.md) / [HANDOFF_BATCH_17.md](../HANDOFF_BATCH_17.md).
The numbers below come from bot play at fixed 60 fps unless they are marked as calculated; nobody has played by hand. What the build changed against §2–§3, and why:

**The engine (R46-0).** As proposed, with three rules that the proposal did not have: (a) **the edge**: pushing against a face whose top is at the
surface lifts him out (200 pt/s), a face standing higher than the surface holds him and he sinks (R46-0-6 made exact); (b) **a bed's stone bottom
stays where it is** while the surface drains (a stander in a draining trough is stuck at its floor once the sand over it is under 36, and freed when
it is empty); (c) **stone under the surface** (a ledge or a post the sand has risen over) carries him at its own height, and he is buried there once
36 of sand stands over his feet (without it a Nib on the ledge of 046·5 was wedged under the roof, alive and stuck). A row of teeth in a bed is a real hazard too, so a Nib dropping onto the bare teeth of an empty basin dies. The door on sand is its own
trap (`sand_door`, with the stage's ExitDoor as `door`), not an option of `moving_exit`. The spout fires when it pours (chains can follow it). Measured:
standing 36 pt/s, walking 12, a landing 6, the jump dead from 24, buried at 36 (1.0 s), a stander in a stream of +60 buried in 0.31 s.

**046·1.** The two steps up to the shelf are a dashed rung (480–576, 48 up) and the shelf's own edge: a solid step would have stopped the naive
runner in front of it. The notch in the tooth ceiling (1200–1248) is bait, not a second way: a hop that stays under it cannot leave the bed, and any
hop that travels puts his head under the teeth beside it. Bed B (528 wide) buries a walker from its start at x 1039, one bump hop and a walk at
997, two at 1065; three bump hops and a walk reach the stone (that is the lesson). The shelf lets a stander through in 0.5–0.67 s.

**046·2.** The start floor stands 48 above the river and the shelf begins 48 beyond its edge (336–720): the naive runner runs off into the river; a
shelf at head height over the floor's edge would have stopped him. The second river runs at **150** (not 180). The post drops **12** (not 36) and the
door stands at **1140** (108 past the line) and sinks **10 pt/s** on a still last river (R3 has no flow): it can be entered until **1.35 s** after the
line, a hop from the first 30 pt past the line comes down on it (a 9-frame take-off window in suite 19). The proposal's 36 / 24 pt/s / flow 60 and
180 left no door to land on, and a drifting door made the landing a 4-frame window against the D6 floor of 5.
The turned river stays turned for the life. Four ways played: ride and fight the turn / the shelf; walk out of the ceiling and jump at once / hop on
through its end without a stop and come back along the last river (the line never fires for that).

**046·3.** The second way is **a rung over the rim's end (144–240), two sand-topped blocks (264–360 at 384, 384–480 at 336, 30 thick with their
bottom at 30, gaps of 24) and a sand ledge at 288 (504–960)**, not blocks hanging 48 over the rim: those stood in the way of every hop in the basin
(the hopper's head rises 60), and a block thicker than 30 stood in the way of a stuck Nib's head at the next block. The post is **72 wide (912–984)**
so that a drop from the ledge's end lands on it; the door (30 wide) is entered from the post only: until 4.0 s the post is under the surface and he
wades onto it, after that he jumps onto it. The teeth tips stand at a depth of 129 (15 above the bottom): the surface passes them at **5.4 s**; the
door is 24 out at **3.0 s** (surface 552), the spout pours at 2.5 s, the rims are reachable from the surface for 2.25 s
(calculated). Bot: the basin 3.7 s, the high road 4.9 s.

**046·4.** The broom runs at **200 pt/s** from 1080 the moment he has control (the proposal's 300 with a 0.5 s head start left no time to sink over the
first stone after the island reset his depth); the islands stand at **384–432 and 720–768** so that no stretch between resets is longer than the
366 pt a walker holds before the layer lets him through; the tooth row before the door is **48 wide** (a 96 row cannot be jumped in this engine: the
whole body must clear it, a running jump carries 105). The third safe landing (the stone by the door) is in the room, but the broom comes back from
1080 before a walker behind it gets there: in practice it is for nobody. Two ways played: sink over the first stone before the broom (through at
≈ 2.3 s, the broom there at ≈ 2.6 s), or wait on the start block until it has turned (4.3 s), walk behind it and sink over the river.

**046·5.** The trough drains at **16 pt/s** (empty at 3.0 s; 24 pt/s emptied it at 2.0 s, before anyone could reach the neck from the rim with sand
still in it); both holes are **96 wide** (Nib runs over 48): the neck 624–720 under the spout, the second hole 912–1008. The ledge stands at **480**
in a niche under the upper floor (the proposal: 528, with the door drowning at 5.6 s): at 528 the sand reached its top at 4.8 s and whoever stood
pressed against it, the naive runner included, waded onto it and into the door before it drowned. At 480 the ledge is a jump from the surface from
about 4.6 s. The sand rises on to the roof (432, at 8.0 s) and **the door is shut at 7.0 s**, when less than 30 of it is out. A first build let the
sand stop at 474: whoever waited on the rim for the empty trough, however long, ran over dry stone, mashed Jump at the ledge and cleared. Now leaving
the rim at 2.75 s clears and waiting for the empty trough (3.0 s) does not, whatever he does at the ledge. The roof's teeth over the left half (48–624)
and the middle (720–912) stand in the way of a late hop. Under the plain right part (1008–1248) there is a slow third way: four to six hops on the
spot at x 1080, then run onto the ledge at about 6.5 s. The lower teeth bite until the sand stands 6 over their tips (a landing is safe from 0.8 s). Both ways wait under the far
hole (912–1008, where nothing hangs from the roof) with two hops on the spot before the jump onto the ledge: the stream (through the neck at ≈ 2.3 s,
land at d 6 in the stream, hop within 11 frames or walk out) or the far hole (six hops across the trough, drop where the sand has gone). Whoever waits
on the rim until the trough is empty and then runs arrives when the door is shut: two wrong routes, with and without a jump at the ledge.

Suite 58 also checks that the two ways of every stage differ in where they go (over or under the shelf, basin or high road, which landing, which hole).

**The lies that depend on numbers, proved by suite 58:** Bed B buries the walkers tried (straight on, with a stop, after one hop, after two; x < 1095); the right rim of 046·3 is never
reached by hops from four starts (the post and the door, or the teeth, come first); the door of 046·2 takes nobody 1.35 s after the line and never
wakes for an airborne crossing; the broom catches a walker who never stops, and the walker behind it; a Nib stuck in a block of 046·3 wades off into
the basin; 046·5 cannot be waited out (six ways of arriving late all die) and its full chamber
leaves nobody alive and stuck (three routes); the solutions of 046·3 and 046·5 take the same frames in two runs (every clock runs from control).

**Open for the owner (new):** the sand look on the phone (ochre `#D9A441`, grains `#B07D2A`); whether 046·5 leaves
enough time (the door shuts at 7.0 s, the bot clears at about 6 s); whether the 1.35 s of the 046·2 door are too kind.
