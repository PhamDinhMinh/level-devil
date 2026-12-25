# Level 047 · wind and sandstorm: design proposal (Batch 17)

Status 2026-12-25: **proposal, nothing built, nothing measured.** Written for the owner to read and approve before any
spec, scene or engine code exists. World 03 "Lost Desert", the second of the four levels before the finale (046 quicksand,
**047 wind**, 048 mirage, 049 the ghost of the last life; 050 the climb). The reference game ends with its Level 46, so
every rule here is ours: there is no RETAINED column, and the spec's `map` will carry every line as our own (see §3, tooling).

All numbers are **P-S2** ([PHYSICS_TUNING.md](../PHYSICS_TUNING.md)): run 244 pt/s, jump −558 pt/s, gravity 2596 pt/s²,
apex 60 pt, air time 0.433 s (26 f), running jump ≈ 105 pt, collider 24 × 36, fall cap 600 pt/s. The brief's "apex 78,
gap ≤ 120" are the legacy numbers of Level 001–005; a 120 pt gap is the 5 f limit under P-S2. Steps of 48 are climbable
(by a jump), 72 are not. Every number below is a starting value for the probes, never a measurement.

## 1. The idea

Air is the only thing in this level that moves by itself, and it is honest in a mean way: it is never seen before it blows,
and once it blows it is shown exactly. Nib's jumps are no longer his own length, the places where he can stand still are
decided by the walls, and what he does with his feet decides where the wind goes next.

Level name: **Dust Devil** (alternative: *Second Wind*). Goal text: **"You will not see the wind coming. You will see it going."**

### 1.1 The wind in numbers (one model for the whole level)

A wind is a rectangle with a horizontal drift W (pt/s). Nib's horizontal speed is his own input speed plus the drift:
**in the air the full drift, on the ground 0.4 of it** (`ground_share`). The wind owns the air. The drift never appears at
once: it ramps at **1200 pt/s²** (0 → 150 in 0.125 s = 7–8 f; a full turn −150 → +150 in 15 f). Nothing is drawn or heard
before the ramp begins; from its first frame the wind draws **grains** (3 pt lines in the dark sand ink, 1 per 48 × 48 module
at |W| 90, 2 at 150, moving at 4 × W, positions from a fixed seed so every life looks the same) and plays a wind loop whose
pitch follows |W|. Still air has no grains. Grains are the level's one reading layer: **what has grains blows, what has none
is still, and the direction of the grains is the direction of the wind.** No wind ever lies about itself; the lies are in
*when* it starts and turns.

| W (pt/s) | running jump with | running jump against | standing jump (drift only) | he stands still, ground | he walks against, ground / air |
|---|---|---|---|---|---|
| 0 | 105.7 | 105.7 | 0 | 0 | 244 / 244 |
| 90 | 144.6 | 66.7 | 39 | slides 36 | 208 / 154 |
| 120 | 157.6 | 53.7 | 52 | slides 48 | 196 / 124 |
| 150 | 170.6 | 40.7 | 65 | slides 60 | 184 / 94 |
| 180 | 183.6 | 27.7 | 78 | slides 72 | 172 / 64 |

A gap of G pt is crossed when travel + 23 ≥ G (1 pt of the collider on each edge); the window in frames is about
(travel + 23 − G) / (speed per frame). So at W = +150 a 144 gap has ≈ 7.6 f, a 96 gap 15 f; at W = +90 a 120 gap 8.5 f and
a 144 gap 4 f (forbidden); against W = 150 a 48 gap 10 f and 96 is impossible. **|W| never exceeds 180 anywhere Nib can
stand**, so he can always walk against it (≥ 172 on the ground): no wind pins him in a corner (§4).

**Lee.** A wall of height h casts still air downwind for **2 h**, from the floor up to h. The lee has no grains. When the wind
turns, the lee changes sides. The trap computes the lees from the walls it is given (`shadows`), so this is one rule the
player can learn in 047·1 and trust everywhere, including 047·4 where it is turned against him.

**Columns (vertical wind).** An updraft replaces gravity inside its rectangle with a lift of **1800 pt/s²** towards a rise of
**300 pt/s**; a Jump on the ground inside it still gives −558 and the column then holds him at 300. Grains rise. Above the
column's top (where the grains end) the air is still: a rider overshoots the top by 17 pt and falls back in, a visible bob
of about 0.23 s, a natural hover. Leaving a column sideways he keeps his speed (air control is full). A downdraft adds
**−2600 pt/s²** to gravity (5196 in all) with a fall cap of 900: inside it a jump is 30 pt high, lasts 0.215 s and carries
52 pt (a 75 gap at most); a 48 step cannot be climbed in it. Grains fall.

**Things the wind moves.** A lethal ball (the cog look of every spiked ball) that stands in a wind rolls towards the drift,
accelerating at 600 pt/s² to W, and stops against a wall; in a lee it stays where it is. It never bounces (`bounce 0`).

## 2. The five stages

| Stage | Name | Role | Tier | Deaths exp. | One line |
|---|---|---|---|---|---|
| 047·1 | Carried Away | introduce | D6 | 8–16 | one steady tailwind, three jump lengths, the first lee |
| 047·2 | Hold On | repeat | D6 | 10–20 | three identical ledge edges start three gusts; the third means the opposite |
| 047·3 | Hot Air | disguise | D7 | 12–24 | columns that look alike: one falls, one breathes |
| 047·4 | Don't Stop | invert | D7 | 12–28 | the wind turns round whenever he stands still; the shelter runs him over |
| 047·5 | Dust to Dust | combine (spike) | D7 | 20–40 | a sandstorm crosses the room twice: headwind and blindness for 1.2 s, everywhere but in the lee |

Every room is 1296 × 720 on the 48 module unless said otherwise; x runs 0–1296 (walls 48 thick at both ends), the camera
shows 8–1288; floors top at 576 or higher; `kill_y` 760. Nib starts at the left, the door is at the right, as in 043–046.

### 047·1 · Carried Away (introduce, D6, 8–16 deaths)

**Room.** Ceiling 0–144. Wind over the whole room from frame 0, **W = +90** (to the right), grains from frame 0.
Left to right on floor level 576: start floor x 48–336, Nib at (120, 576) · pit A 336–384 (48) · island B 384–480 ·
a tooth row 480–576 (two modules, 15 pt teeth, on the floor) · floor C 576–768 with a 48 step at 672–720 (top 528) ·
wall W1 at 720–768, height 96 (top 480; not climbable) · floor 768–1056 (the lee of W1 is 768–960) · pit D 1056–1104 (48) ·
island E 1104–1200 with the door at (1152, 576) · a 48 slit 1200–1248 down to the kill line, against the right wall.

**Rules.**
- R47-1-1 One wind, the whole room, +90, from the first frame; grains and the loop from the first frame (nothing starts, so nothing is hidden).
- R47-1-2 In the air the drift is added whole: a running jump carries 145, a standing jump 39, a jump whose button is let go in
  the air 39 + 4.07 pt per frame the run was held. On the ground a Nib without input slides at 36 pt/s to the right.
- R47-1-3 W1 (96 high) casts a lee of 192 (768–960): no grains, no slide, plain jumps. The lee's end is visible: the grains begin again at 960.
- R47-1-4 Pit A, pit D and the slit kill; the teeth kill; nothing else does.

**Solution.** Pit A with a standing jump (62 ≥ 48; he taps Left while he lines up, because standing still slides him) or a
run with the button let go in the first frames; from B a running jump over the teeth (168 ≥ 96) into floor C, where the wind
presses him against W1; onto the step, from the step over W1 (feet at 108 > 96, travel 145: he comes down in the lee);
through the lee to 960, 96 pt of wind, pit D (48) with a standing jump or an early release, not with a run (168 from 1056
lands at 1224+: the slit). Door.

**Two ways at the important places.** Pit A and pit D: standing jump, or run + release (window ≈ 23 f each). Over W1: the
step at 672 with a running jump (feet 108 at the wall), or a jump from the floor onto the step's top first and a standing
jump off the step (travel 39 + 23 reaches the wall's top at 720–768: he lands on the wall and drops into the lee).

**Wrong routes.** Running jump at pit A → the teeth (lands at 481–504). Running jump at pit D → the slit. Standing at the
edge of A or D without input → slides in (36 pt/s, 1.3 s from the step's foot). Jumping over W1 from the flat floor → 60 < 96,
pressed back against the wall (no death, a lesson).

**Why it is harder than it looks.** Nothing is hidden and nothing starts; the whole stage is three jump lengths that are
not his, one of them (the slide) while he is doing nothing. Each death shows a jump that went where the grains were going.

**VTC.** The wind is on from the first frame, so there is no before/after; grains appear exactly where the drift is and
nowhere in the lee. Teeth are the standard 15 pt row; the wall, the step and the islands are plain terrain. Nothing lies.

**Open.** Whether the slide (0.4 share) is the right feel or too much for an introduction (Q4). Whether the slit's 48 at the
right wall reads as a pit (it is one module; the validator floor is 48).

### 047·2 · Hold On (repeat, D6, 10–20 deaths)

**Room.** Ceiling 0–96. Ground y 576 from 48 to 1248. A 48 shaft at 48–96 from the start ledge down to the ground.
Ledges (slabs 24 thick) at y 432: L1 96–336 (Nib at (168, 432)), L2 432–576, L3 672–816, L4 960–1104 with the door at
(1056, 432); a staircase right of L4: 1104–1152 top 528, 1152–1200 top 480, 1200–1248 top 432. Ground: clean 48–336,
teeth 336–432, clean 432–576, teeth 576–672, clean 672–1248. A lethal ball (radius 24) stands on the ground at (1080, 576).
No steady wind: the room is still and silent until a gust.

**Rules.**
- R47-2-1 Gust zones at the last 24 pt of each ledge, 144 high (y 288–432), `zone_require` ANY: a jump over the line fires it just as a step does. Each fires once per life.
  G1 (312–336): **W = −150** (against him), 1.0 s. G2 (552–576): **+150**, 1.0 s. G3 (792–816): **+150**, 0.5 s. Ramp 1200 at start and end.
- R47-2-2 Ground zone G4, x 672–960, y 528–576, GROUNDED: **W = −180**, 1.4 s, once per life. It also pushes the ball: it rolls left from 1080 at up to 180 pt/s and comes to rest at ≈ 828 (or against Nib).
- R47-2-3 Gaps: L1→L2 96, L2→L3 96, L3→L4 144. Teeth under the first two gaps; the ground east of 672 is clean.
- R47-2-4 Between gusts the air is still: a plain running jump crosses 96 with 8 f and never 144.

**Solution (upper way).** At L1's edge step into G1, hold Left or nothing (the gust presses him back onto the ledge at
60 pt/s), wait the second out, jump in still air (8 f). On L2 the same edge gives the opposite: ride G2 (jump as the grains
appear: 194 ≥ 96, he lands near L3's end, still carried), keep running into G3 and jump at once: 194 ≥ 144 (≈ 7.6 f).
Door. **Solution (low way).** One step left from the spawn, down the shaft; two tooth strips of 96 in still air (8 f each);
landing east of 672 fires G4: the ball rolls at him at 180 while his jump is only 64 pt long in the air, so he jumps *over*
it as it arrives (≈ 8 f) or stands on the first stair; up the stairs, left along L4 to the door.

**Two ways at the important places.** L1 edge: wait G1 out, or go down the shaft and take the low way. L2 edge: ride G2,
or wait it out and jump the 96 in still air. L3 edge: ride G3 (only 0.5 s: whoever stands in it to "feel" it first has
lost it), or drop to the clean ground and climb the stairs (the ball and G4 are the price). Nothing has to be remembered:
every gust shows its direction the moment he touches the line, and from every ledge the ground is one step away.

**Wrong routes.** Jump at L1's edge → G1 catches him in the air, 64 < 96, the teeth. Jump at L1 from 48 before the line →
the line is 144 high, the gust still starts, he falls short → teeth. Wait G3 out, then jump 144 in still air → the ground
(a fall, not a death: the bot must end 90 pt lower, `"falls"`). Land on the ground and stand → the ball. Hold Right while
waiting in G1 → 184 pt/s on the ground, off the edge → teeth.

**Why it is harder than it looks.** Three identical edges, three gusts of one second, and the correct answer is "wait",
"either", "never wait". The low way looks like the coward's way and has the only hazard that moves.

**VTC.** Before a gust the room is still: no grains, no sound, no mark on the ledge edges (the zones are invisible, like every
`TriggerZone`). The ball is the standard cog at rest; it moves only when grains move. The ledges are plain slabs.

**Open.** G3 0.5 s vs 0.7 s (the ride window against the "feel it first" punishment). Whether the zones should re-arm when he
leaves the ledge and comes back (proposal: once per life, so the stage never loops).

### 047·3 · Hot Air (disguise, D7, 12–24 deaths)

**Room.** 1296 wide, 1200 high (`room_top` −480), `kill_top_y` off (the room is closed at the top by a ceiling at −480).
Ground y 576: clean 48–528, **teeth 528–624**, clean 624–864, **teeth 864–960**, clean 960–1248. Nib at (120, 576).
Columns: **A** x 240–336, from the ground to y −192, updraft, always on. **D** x 528–624, **y 144 to 432** (its bottom 144
above the ground, its top 144 below the ceiling line of the ledges), downdraft, always on. **B** x 864–960, from the ground to
y −192, **quiet until Nib first enters it**, then it breathes: **1.5 s up, 1.0 s down**, for ever in that life.
Ledges (24 thick): P1 y 336, x 336–528 (right of A, up to D) · H y 144, x 384–528 (above P1, its right end at D) ·
P2 y 336, x 624–864 (from D to B) · S y 0, x 960–1008 (right of B) · T y 48, x 1056–1248 with the door at (1200, 48).

**Rules.**
- R47-3-1 Columns lift at 1800 pt/s² to 300 pt/s; a rider steers out sideways at any height and keeps his speed; above a column's top he bobs.
- R47-3-2 D is a downdraft (grains fall): a jump inside it is 30 high and 52 long. Under its bottom (432–576) the air is still.
- R47-3-3 B does nothing until he is inside it for the first time; then grains rise for 1.5 s, fall for 1.0 s (900 cap), rise again, and so on. The clock never restarts.
- R47-3-4 Teeth on the ground under D and under B kill; everything a rider falls onto elsewhere is a ledge or clean ground.
- R47-3-5 The door is entered on the ground only (default): a rider who floats past T at 300 pt/s does not enter it.

**Solution (low way).** Along the ground; the teeth under D with a plain jump (still air, 8 f; his head at the apex is at
480, 48 under D's bottom); on to 864 and a jump into B: his first entry starts the rise. At y 336 (0.8 s later) he steers
left onto P2, or rides on: at 1.5 s, at y ≈ 126, the grains turn and he falls; Left lands him on P2, Right on the clean
pocket 960–1248, nothing lands him on the teeth. From P2 he watches the breath, enters B at the first frame of an up-phase
(1.5 s × 300 = 450 ≥ 336 needed to S: he may enter up to 0.38 s = 23 f late), steps right onto S, drops 48 onto T, door.
**Solution (high way).** Ride A, leave it to the right between y 130 and y 60 (14 f): he lands on H. From H a running jump
in still air passes over D's top (at x 624 he has fallen only to y ≈ 124 < 144) and comes down on P2 through D's head,
faster, harmlessly. Then B as above.

**Two ways at the important places.** Past D: under it on the ground (teeth, 8 f) or over it from H. Onto P2 from B:
steer out at 0.8 s, or let the breath drop him and steer then. S: the only way is the timed entry; its 23 f and the fact
that B shows its phase at every moment make it a reading task, not a memory. The bob at A's and B's tops is a safe place
to look from (A's top: step off left onto nothing → the ground 48–240 is clean).

**Wrong routes.** P1 and the jump to P2 through D → 75 < 96 → the teeth under D. Down to the ground from P1 → fine (clean),
no death. Enter B from the ground and ride without steering → the breath drops him on the teeth. Enter B from P2 at the end
of an up-phase → he gets 200 pt, falls back onto P2 (a fall). Float past T inside B (he never can: S is the only exit height;
whoever rides to B's top bobs at −192 and must come down onto S or the pocket; the pocket 960–1248 is clean).

**Why it is harder than it looks.** Three columns of the same grains, one honest, one that falls, one that changes its mind
on a clock he started himself. The bait ledge P1 is the first thing A hands him.

**VTC.** A, D and B are drawn only by their grains; at rest B is nothing (plain room), and its first motion is the moment it
starts lifting him, so there is no tell before it moves. Up-grains and down-grains are the same line, only the motion differs
(as Level 005's lines never say what they do). Teeth standard. Ledges plain.

**Open.** Whether B should be on from the start (then the low way loses its surprise but the stage is readable from the
first second; proposal: quiet until entered, the owner decides). H's exact x (384 vs 432) is a probe.

### 047·4 · Don't Stop (invert, D7, 12–28 deaths)

**Room.** Ceiling 0–144. Floor y 576: start 48–288, Nib at (120, 576) · **pit 1** 288–384 (96) · floor 384–624 with a 48
step at 576–624 (top 528) · **wall W1** 624–672, height 72 (top 504) · floor 672–912 · **pit 2** 912–1056 (144) · door ledge
1056–1248, door at (1200, 576) under a roof piece 1104–1248 × 432–480 (a niche, 96 high, purely terrain). A lethal ball
rests at (768, 576). Wind over the whole room, **W = +150** at the start, grains from frame 0; W1 is its only `shadow`
(lee 672–816 with the wind to the right, 480–624 with the wind to the left, up to height 72).

**Rules.**
- R47-4-1 Whenever Nib is on the ground with neither Left nor Right pressed for **0.3 s (18 f)**, the wind turns round (−150 ↔ +150, ramp 1200, 15 f). Every time, not once. Jumping on the spot counts as standing (no L/R).
- R47-4-2 The lee of W1 is on its downwind side and moves with every turn. The ball rolls with the wind where there is wind, 600 pt/s² to 150, and rests in the lee or against the wall.
- R47-4-3 Pit 1 (96): tailwind running jump 194, standing jump 88 < 96. Pit 2 (144): needs the tailwind (≈ 7.6 f); against the wind 64, still air 128, both short.
- R47-4-4 W1 from the step: feet at 108 > 72. The niche roof is terrain; the door is honest.

**Solution A (never stop).** Run, jump pit 1 with the wind, onto the step without a pause, over W1 into the lee, hop the
resting ball (48 wide, apex 60), out of the lee at 816 into the wind, jump pit 2 at 912 with the tailwind, door. Not one
frame without Left or Right on the ground. **Solution B (turn it twice).** He stops on the step to look: the grains turn,
the step is now in the lee (480–624), the ball is in the wind and rolls left to the wall (0.64 s plus the ramp) and rests at
696. He jumps the wall in still air (128 from 624: he comes down at 729+, over the resting ball), walks to ≈ 850, stops
0.3 s (pushed 18 pt towards the wall, harmless), the wind turns back, run, pit 2 with the tailwind, door.

**Two ways at the important places.** Pit 2: arrive with the wind never turned, or turn it back by standing. The ball: hop
it at rest (A), or wait on the step until it has rolled to the wall (B). The lee: run through it (A) or use it as the one
place where standing costs only a turn and not a slide (B).

**Wrong routes.** Standing jump at pit 1 → 88 < 96 → death. Stop on the step, then jump the wall at once → the ball is
rolling at 150 under his landing at ≈ 740 → death (readable: it rolled when the grains turned). Stop in the lee at 672–744
with the ball at 768 → the ball rolls over him 0.5 s later. Stand at pit 2's edge with less than 18 pt to spare → the
slide (60 pt/s) puts him in. Arrive at pit 2 with the wind turned left and jump anyway → 64, the pit. Stand in the niche
with the wind left → pushed out towards pit 2 at 60 pt/s on the ground (hold Right: 184, harmless; a reminder, not a trap).

**Why it is harder than it looks.** Every lesson of 047·1 and 047·2 was "stand and wait": the lee is safe, the gust passes.
Here standing is the lever that moves the whole weather, and the first time it is pulled by accident. There is nothing to
learn by heart: the grains show the turn as it happens, and both ways are open in every life.

**VTC.** The turn has no tell: the grains reverse as the drift ramps, not before. The ball is the standard cog and moves
only with grains. The niche roof, the step and the wall are plain terrain. The 0.3 s rule is Nib's input, nothing drawn.

**Open.** 0.3 s vs 0.4 s for the turn (Q2). Whether a jump on the spot should count as standing (proposal: yes: the rule is
"no Left, no Right", and the touch buttons make it natural). W +150 vs +120 (pit 2 window 7.6 f vs 6 f).

### 047·5 · Dust to Dust (combine, D7, spike, 20–40 deaths)

**Room.** **1944 wide** (`room_width`, the camera follows), 720 high, ceiling 0–144, right wall 1896–1944. Floor y 576:
start 48–480, Nib at (120, 576) · **dip** 480–624: its floor at 672 (96 down) with a 48 tooth strip at 528–576 on the dip
floor and two 48 steps up at 576–624 (tops 624 and 576); from above it is also a **144 pit** · floor 624–912 with a 48 step
at 864–912 (top 528) · **wall W** 912–960, height 72 · floor 960–1296 (lee 960–1104 with the wind to the right, 816–912 with a
front blowing left) · **pit** 1296–1392 (96, lethal) · floor 1392–1632 · **column C** x 1632–1680, from the floor to y 192,
updraft, always on · teeth on the floor 1680–1896 under the door ledge · door ledge **T** y 384, x 1680–1896, door at
(1848, 384). Steady wind over the whole room **W = +120** from frame 0.

**Rules.**
- R47-5-1 The steady tailwind +120 (grains from frame 0): a 144 pit from a run (180 ≥ 144, ≈ 6 f) or a dip of two steps; the 96 pit 15 f with the wind, 8 f in still air, impossible against a front.
- R47-5-2 **Sand front F1** is released when Nib passes x 480 (a line, ANY): it enters the room at x 1944 and travels **left at 200 pt/s**, **240 wide**, until it has left at x 0. Inside the band the drift is **−150**, and **the picture is hidden**: terrain, teeth, ball, grains and door are covered by dust, only Nib is drawn; the HUD stays. The room goes on underneath unchanged. In front of and behind the band everything is as before (the tailwind +120 resumes with the ramp).
- R47-5-3 **F2** is released at x 1200, the same front again.
- R47-5-4 Lees hold against the front too: in the lee of W (816–912 while a front blows) the drift is 0 and the dust is thinner (he and the lee's floor are drawn; proposal, Q3).
- R47-5-5 Column C lifts to T; inside a front he is pushed left out of the column unless he holds Right (94 pt/s net in the air) and he is blind while he does it. Falling out leftwards lands on clean floor 1392–1632.
- R47-5-6 Nib's death inside a band shows the room (as `dark_room` does), so every blind death reads afterwards.

**Solution.** Jump the 144 with the tailwind or take the dip (two steps, ≈ 1.5 s slower, which moves the meeting with F1
≈ 250 pt nearer). F1 is released at 480; a runner at 364 pt/s meets it at about x 1390–1420, exactly at the 96 pit. Way 1:
be at the pit first and jump it in the tailwind (15 f) before the band arrives (the band is a visible wall of dust coming at
200; it enters the view ≈ 2 s before it reaches him). Way 2: stop before the pit, tap Right against the push (60 pt/s on the
ground, 1.2 s, 72 pt) until it has passed, then jump in the returned tailwind. Way 3: wait in the lee of W (816–912) and let
it pass with no push at all. F2 (released at 1200) meets the runner at about x 1680, in column C: ride C before it arrives
(C is 0.43 s from the floor to T's height, exit Right onto T) or stand at C's foot, let F2 pass (blind, pushed left on the
ground, hold Right), then ride. Door.

**Two ways at the important places.** The 144: jump or dip. The 96 pit: before the front, after it, or from the lee. The
column: before F2 or after it. At every place the honest clue is the same: a dust wall at 200 pt/s that can be seen from
far, and the grains' direction once it is on him.

**Wrong routes.** Jump the 96 as the band arrives → −150 in the air, 64 pt, the pit. Walk on blind holding Right → 184 pt/s
on the ground into the pit. Stand blind with nothing pressed → pushed left 72 pt, harmless, but on the dip's edge or the pit's
edge it is 60 pt/s into it. Ride C into F2 without holding Right → pushed out, lands on 1392–1632 (a fall). Exit C to the
right too early (below 384) → the teeth under T. Standing jump at the 144 → 75 < 144.

**Why it is harder than it looks.** It is 047·1 again with two clocks he started himself and cannot see: each front is
released by his own place, meets him at a point that depends only on his own speed, and for 1.2 s takes away both his jump
length and his eyes. The lee from 047·1 is the one honest shelter, and most players will have stopped trusting shelters after 047·4.

**VTC.** The front's release has no tell: the band comes into the view from the right at its speed, it is itself the motion.
Inside it nothing is drawn differently: it is hidden, not changed. The steady wind's grains and the band's dust are the same
ink. Teeth, steps, wall, column: standard. No memory of a previous life is needed: the room is seen in full until the band
is on him, and it is seen again 1.2 s later.

**Open.** Blind or not (Q3). Whether F2 should instead be released by the pit's edge (1296) so that it always meets him at
C (proposal: by place 1200, the same for everyone). The 144 at W 120 is a 6 f window: raise W to 150 (7.6 f) or keep the dip
as the intended way and the jump as the expert's (proposal: keep 120, the dip is a real way).

## 3. Engine parts needed (all off by default; frozen levels unchanged)

| Part | What | Parameters | Nearest existing piece |
|---|---|---|---|
| **`wind`** (new trap, `traps/wind.gd`) | A rectangle of moving air. Horizontal drift added to Nib's speed (full in the air, `ground_share` on the ground), vertical lift that replaces gravity (updraft) or adds to it (downdraft). Draws grains while it blows, from a fixed seed; plays the loop. Computes lees from `shadows` | `rect`, `drift` (pt/s, signed), `ramp` (1200), `ground_share` (0.4), `lift` (pt/s², 0 = none), `rise_max` (300), `fall_max` (900), `start` ON / ZONE / FIRED, `trigger_rect`, `duration` (0 = until told), `turn_with` (signal), `turn_on_still` (s, 0 = off; 047·4), `cycle_up` / `cycle_down` (047·3 B), `shadows` (rects), `shadow_factor` (2.0), `grains` (on), `audio_cue` | `control_rule` thrust / pull / rising (vertical regimes on the player: `Player.set_pull`, `set_rise`), `dark_room.belts` (a floor that carries him), `fire_run_scale` |
| `Player.set_wind(drift, lift, rise_max, fall_max)` | Per-frame hand-over from the winds that contain the collider (the nearest rect wins; none = normal). Keeps his velocity on leaving | — | `Player.set_rise`, `set_thrust` |
| **`sand_front`** (new trap) | A band that crosses the room at a fixed speed, carrying a drift and hiding the picture inside it; lees cut the drift. Nib's death inside shows the room | `trigger_rect`, `enter_x`, `dir`, `speed` (200), `width` (240), `drift` (−150), `blind` (true), `kill` (false), `lee_from` (a `wind` node whose shadows it respects) | `collapse_wave` (a travelling front), `dark_room` (hiding layer and death reveal), `wind` |
| `bouncing_ball.wind_push` (option) | The ball's vx moves toward the local drift at `wind_accel`; `bounce 0`; rests against walls and in lees | `wind_push` (bool), `wind_accel` (600) | `bouncing_ball` rolling mode |
| Grain painter | Part of `wind`: deterministic 3 pt lines, density by |W|, speed 4 × W, none in lees, none when the drift is 0. Suite 27: with every wind quiet the picture equals plain terrain; a wind ON from frame 0 is an honest designed signal (like the thrust flakes) and the suite's rest picture is taken before control | `seed` per stage | the jet pack's dark flakes |
| Bot | `to X` and `jump` in a drift: the bot's position predictor needs the drift (a `wind` hook like the beat hook); a `still N` line (no L/R for N frames) for 047·4; `"falls"` wrong routes as in Batch 16 | — | the `beat` and `runner` hooks |
| Tooling | `map` lines without a reference: a status **OWN** for `batch_report.py` and the validator (or ADDED with a note; the owner decides). Suite 58 (s1–s5) | — | suite 57 |
| Existing, reused as they are | `room_top`, `room_width` (+ `views.parts`), `hidden_spikes` with `up_time −1` for fixed teeth, `moving_block` for steps and slabs, `lap_line` for release lines, `TriggerZone` with `zone_require`, `fire_with` chains (a gust that fires with a line), `kill_top_y` if a column ever reaches an open top | — | — |

Nothing in `PlayerTuning` changes; every number above is a per-stage modifier through `Player.set_wind`, as `control_rule`
does it, so Level 001–046 play exactly as before (the regression and the frame-by-frame compare of Batch 07 prove it).

## 4. Risks, and what to probe when it is built

1. **Softlock by wind.** Rule: |drift| ≤ 180 wherever Nib can stand (he walks against at ≥ 172 on the ground); a downdraft
   never stands over the only way out of a place; every column top has a landing within a fall (047·3: A's top → clean ground
   48–240; B's top → S or the clean pocket); in 047·4 standing still always turns the wind back, so no state is final. Probe:
   from every floor piece of every stage, with every wind state, the bot reaches the door or a death within 10 s.
2. **A corner with a headwind.** 047·2 G1 presses him back onto L1 at 60 pt/s: the ledge is 240 long, the gust 1.0 s: he cannot
   be pushed off the far end (he would need 4 s). 047·5: a band pushes a standing Nib 72 pt; the dip's and the pit's edges are the
   only places where that kills, and both are visible before the band arrives.
3. **Windows.** 047·1 pit D standing jump has no frame window (position only); 047·2 G3 ride ≈ 7.6 f, low-way teeth 8 f, the
   ball hop ≈ 8 f; 047·3 H exit 14 f, B entry 23 f; 047·4 pit 2 ≈ 7.6 f; 047·5 the 144 ≈ 6 f (one precise action, the dip is the
   other way), the 96 15 f. All ≥ the D6/D7 floor of 5 f; the probes settle them, and any below 6 f that is not the stage's one
   precise action is widened by geometry (W or the gap), never by a tell.
4. **Zones fired in the air (047·2).** The 144-high zones must catch every jump from before the line; probe every take-off x from
   240 to 336 and every release frame: the gust must make the 96 impossible at all of them, otherwise G1 can be beaten by a
   jump from before the line and the "wait" lesson is skippable (allowed only if the owner wants it as a third way).
5. **047·3 B's clock.** Started by the first entry, never restarted: probe entries from the ground, from P2, in the air and on the
   ground, and the fall from 126 onto the teeth (death must be certain with no input, and avoidable with Left or Right at every
   frame of the down-phase). D's bottom 144 above the floor: the still-air jump's head stays 48 clear.
6. **047·4 turn rule.** "No Left, no Right on the ground for 18 f": the touch controls release between taps; probe that a normal
   change of direction (release → press, 1–3 f) never turns the wind, and that the ball's roll always meets the "stop on the step,
   jump at once" route and never the "wait for it" route.
7. **047·5 meeting points.** F1 released at 480 and F2 at 1200: compute and probe where a full-speed runner, a dip-taker and a
   waiter meet each band; the 96 pit must be reachable before F1 by a runner who never stops (DIFFICULTY_SYSTEM rule 5: wins
   by ≥ 6 f). The band and the camera: the band is released outside the view; it must never pop in inside the view.
8. **Blindness and fairness.** Inside a band only Nib is drawn: probe that nothing *changes* while he cannot see (no gust,
   no ball, no breath in 047·5), so what he saw 1.2 s ago is still true. Death reveals the room.
9. **Look on the OPPO.** Grains in the dark sand ink on the World 03 background; two densities (90 / 150) must be told apart at a
   glance; up- and down-grains must read in motion; the dust band must cover teeth completely. Owner's look check before play, as
   with the switches.
10. **Performance.** Grains are a few hundred lines per stage, moved in one `_draw`; the band is one polygon with a mask; measure
    fps on the OPPO (target as Batch 16: ≥ 58).
11. **Estimator (suite 19).** `wind` and `sand_front` need catalogue tags (`reactive`, `environmental`, `chase` for the band) so
    the estimate lands at D6–D7; otherwise the declared tiers fail by 2.
12. **Rule overlap.** 047·3 "quiet until entered" and 047·2 "fires once per life" are both deterministic and the same in every life
    (rule 7); nothing random anywhere, the grain seed is fixed.

## 5. Questions for the owner

1. **Grains.** Every wind draws its grains while it blows and never before (proposal). Or should the wind be invisible, shown only
   by Nib and the things it moves? (Then deaths are harder to read, against DIFFICULTY_SYSTEM rule 7.)
2. **047·4 trigger.** The wind turns when Nib stands still 0.3 s (proposal, the lever is his), or when he steps into a lee (then it
   is place-based like the gusts, and the lee is the thing that lies)?
3. **047·5 blindness.** Keep the band that hides the picture for 1.2 s (proposal), or make the front push only, with the room always
   visible? The hiding is close to 045·3 Lights Out; here it is short and moving, but it is the owner's call.
4. **Ground share.** A Nib with nothing pressed slides at 0.4 of the wind (36–60 pt/s). Keep (proposal: it is the level's
   "the ground is not yours either"), or wind only in the air (0)?
5. **Tiers and the name.** Stage 1 at D6 with 8–16 deaths as the gentlest stage of the level, or raise it (a gust at pit D)? Level name
   *Dust Devil* (an echo of the game's name) or *Second Wind*?

## 6. Built (2026-12-25, Batch 18; spec `tools/levels/batch18/l047.py`, suite 59)

Approved by the owner on 2026-12-25 with every "proposal" of §5 taken as the decision; 047·1 renamed **Tailwind** ("Carried Away" is Level 036).
Built and probed with the bot the same day. What differs from the proposal, and why (every number below is a bot measurement at fixed 60 fps):

| Where | Proposal | Built | Why |
|---|---|---|---|
| wind on a new life | the slide from the first frame | the wind takes hold with his first press of Left, Right or Jump; before it he stands where the respawn put him | a life has to begin on the spawn point (suite 27); the rule is one sentence and the same in every life |
| 047·4 turn rule | "on the ground without Left / Right 0.3 s, a jump on the spot counts" | his hands alone: 0.3 s without Left or Right, on the ground or in a jump on the spot | a jump leaves the ground; reading the hands keeps the stated rule true |
| 047·1 island E | 96 wide | 72 wide (1104–1176), the slit 1176–1248 | a running jump at pit D must reach the slit; only the short jump lands |
| 047·1 the wall from the step | "feet at 108 > 96, a running jump from the step" | a jump up the wall's face from the step (the wind carries him onto the top), or the same holding Right | the running jump reaches the face before it has risen 48 (the design counted the apex) |
| 047·2 teeth under the gaps | 96 wide (the whole gap) | 48 wide, centred (360–408, 600–648) | a 96 tooth row cannot be jumped in still air: 96 + 24 of collider − 6 of inset > 105 |
| 047·2 stairs | three of 48 | two: 1104–1152 top 528, 1152–1248 top 480; from the second a hop onto the fourth ledge | the third stair's 96 gap to the ledge was a marginal landing |
| 047·2 low way | hop the ball as it comes at him (≈ 8 f) | a stone (840–888, 48 high) on the ground: the fourth gust's one lee is in front of it, the ball stops against it, he hops over it from the stone's top after the gust | the head-on hop measured 4 frames (both ride the same wind, the closing speed is his own air speed); the stone keeps the ball as a threat for whoever stands east of it or jumps during the gust, and makes the wait readable |
| 047·3 the last column | 96 wide over clean ground, entered at a walk | 120 wide (840–960) over five teeth (840–960); entered by a jump from before the teeth (the zone begins at 816); a walker meets the teeth | the ground under the column had to kill a rider who falls back, and a column entered at a walk from clean ground let him drop back onto clean ground |
| 047·3 the downdraft | fall cap 900, teeth 528–624 (96) | fall cap 2000 (a slam), two teeth at 648–696 where a jump from the bait ledge comes down (654–667 measured for take-offs 505–528); the low way jumps them from 584–636 (≈ 13 f) | a 96 tooth row is not jumpable; with the 900 cap the bait jumper came down beyond any teeth the low way could jump |
| 047·3 the breath | entered from the ground, wait read off the grains | the same; the bot waits 64 frames and leaves the column at y 90 so it is on the step before the down-phase | the column's top and the step: a rider who waits for y 0 is caught by the down-phase 15 frames later |
| 047·4 the ball | resting at 768 in the lee, to be hopped | resting against the wall at 696 in the lee; the jump over the wall carries him past it; a stander in the lee is pushed onto it when the wind turns | a hop over a 48 ball in still air is a window of a few pt; against the wall it is the price of a stop, as the stage means |
| 047·5 fronts | 200 pt/s, 240 wide | 150 pt/s, 180 wide (the same 1.2 s of blindness) | with the step and the wall in the way a runner was never first at the pit, so way 1 (jump before the dust) did not exist |
| 047·5 steady wind | the whole room | x 48–1632: over the column, the teeth and the door's ledge the air is still (the fronts blow there) | the room wind blew a rider sideways out of the 48 pt column onto the teeth |
| 047·5 the dip | teeth 528–576, two steps 576–624 | teeth 480–552 under the edge, one step 552–624 (top 624); a runner off the edge lands on the step and climbs out, a stander who holds nothing slides onto the teeth | the runner's landing (≈ 550) decided where the step must be |
| 047·5 naive run | dies | stuck in the dip, alive (`naive_dies` false) | the troll of the dip is that the room does not let him run |

Measured on the bot (suites 19 and 59, fixed 60 fps): 047·1 clear 4.70 s, narrowest take-off 8 f; 047·2 4.53 s, 11 f (the low way clears, the ball rolls 169 pt and stops at the stone, seven early jumps at the first edge all caught); 047·3 8.23 s, 10 f (the high way clears without the wait; the bait jump comes down at 654; the bob above the first column tops at −196); 047·4 3.65 s, 14 f (the second way with two stops clears, the wind turns twice and not once more); 047·5 17.38 s by the dip and the lee, 18 f; the expert's way (the 144 with the wind, the pit before the first front, the column before the second) 7.65 s, and the 144 jump's window is 9 f (suite 59 sweeps it). Standing jump with +90: 38.7 pt; running jump: 148.5 pt. Estimator against the declared tiers: D4 / D6, D4 / D6, D5 / D7, D5 / D7, D6 / D7 (within the two tiers suite 19 allows for R3 stages). The tables: `docs/BATCH_18.md`. The lee's height is the wall's height: a jump out of a lee meets the wind (047·5: the step and the wall are passed after the front, not during it).

Not built (backlog): the wind loop sound (the audio kit has no loop; a started gust plays the trap cue with its first grains, a wind from frame 0 is silent); a wind that turns when he enters a lee (question 2, the owner chose the hands).
