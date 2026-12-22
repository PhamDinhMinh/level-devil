# Reference L27 — measured notes (Batch 06, owner's play, passive recording)

Status: **5 / 5 stages measured** (recording 2026-12-20 19:42–19:59; the owner played and cleared all five, Claude recorded
passively). The lead checked key events of every stage on the frames ("Cross-check" below).
Captures: `~/qaplay-runs/batch05/b05_l23_c10–c15` on the home Mac only (not in git). **The chunk names say `l23` because the
recorder ran on from L23; their content from c10, 211 s is L27.** "c10" … "c15" below mean these chunks. These notes are meant to be
enough without the video. Scripts named in the stage sections sat in a session scratch folder and may be gone.

## Level summary: "Rhythm" (the map's sign; reference Part 2, door 11)

One idea: **a clock ticks every 1.20 s and something flips on every tick**. Each stage flips a different thing. Nothing Nib does moves the clock; it
restarts at every respawn. The only warning is a tiny shake of the world (about 1–3 px, 0.1–0.25 s; buttons and HUD stay still).

| Stage | What flips | Other traps | Attempts | Deaths | R-IDs |
|---|---|---|---|---|---|
| S1 | Two spike sets swap places every 1.20 s | A saw 6.0 s after the drop, grows until it seals the corridor: only slow players meet it | 19 | 18 | R27-1-1…8 |
| S2 | **Nib's walk speed**: 247 px/s before the first tick, then about 605 and 105 in turn, also in the air | A patrolling half saw; a hidden hole; a pit only a fast jump clears | 16 | 15 | R27-2-1…9 |
| S3 | Floors split into 48-px cells and rejoin (cycle 2.40 s) | A step slides away; a roof cell drops and becomes a wall | 3 | 2 | R27-3-1…6 |
| S4 | Spikes rise and sink in every pit (cycle 2.40 s) | A pillar slides from under the jump; a safe pillar and a deadly pit swap roles; a hole before the door | 11 | 10 | R27-4-1…6 |
| S5 | **Left and Right swap** on every tick | Landing on block 5 starts a run of 13 bombs, left to right | 40 | 39 | R27-5-1…11 |

Total: 89 attempts, 84 deaths, 5 clears, 40 R-IDs. By count the game's death counter should read 970 (886 on the map before S1, `c10` 211 s). **Confirmed 2026-12-22: the map read 970 before L28.**
**Not checked yet:** the recording ends in the ad after S5.

### The owner's note on S5, checked

The owner reported that Left and Right swap when the screen shakes and swap back at the next shake. **Confirmed**, and the driver is a timer:

- First swap 1.28 s after Nib appears, then every 1.20 s (214 shakes fitted). Jumps, landings, presses and position play no part.
- Direction predicted from the clock alone agrees with the lit button in 1963 of 1963 moving samples.
- A button already held flips at once (within about 33 ms), on the ground and in the air. Jump is not affected. Controls are always normal at respawn.
- S1–S4 have the same tick and shake but **no** swap (S1: 1647 of 1647 samples normal, S2: 2733 of 2733, S4: 620 of 620 windows; S3: never opposite).

**Movement: Part 1's** (walk about 243 px/s, 57-px ballistic jump, about 0.45 s), except the S2 speed flip and the S5 swap. Gravity is normal.

**Evidence limits:** S3 was cleared on the third attempt, so its one-off traps were seen in two lives only. The recording has no sound: whether the beat has a sound
cue is UNKNOWN. Nobody touched the S1 saw.

**For the design (inference, not measured):** S2 and S5 need rules a trap cannot give: a timed change of walk speed, and a timed Left/Right swap. Both should restart at
respawn and show the same tiny shake, or the player has no fair warning.

## Method and units

Same frame of reference as L20–L26: screen px of the 1600 × 720 landscape capture, capture scale 0.35 (one capture px =
2.86 screen px: positions ± 3 px), ≈ 33 ms between samples.

| Chunk | Time (s) | Screen |
|---|---|---|
| c10 | 182–213 | map, sign "Rhythm", death counter 886 |
| c10 → c11 | c10 214.9 – c11 143.6 | **S1**, then an ad |
| c11 → c12 | c11 189.0 – c12 130.8 | **S2**, then an ad |
| c12 | 151.4–217.8 | **S3**, then an ad |
| c13 | 11.8–134.2 | **S4**, then an ad |
| c13 → c15 | c13 157.3 – c15 32.4 | **S5**, then an ad |

## Cross-check by the lead (frames read)

- S1 (c11): 7.5–7.9 and 27.7–28.0 (first swap after a spawn), 19.6–23.0 (saw appears, grows, seals the corridor), 30.2–30.5 (spikes rise under Nib), 137.4–143.6 (winning run): confirmed.
- S2 (c12): 24.4–27.3 (Right held: about 240 px/s, then about 620 from 25.4), 16.7–17.1 (falls on the saw), 81.4–81.6 (left edge kills), 97.3–97.5 (hole opens), 128.0–128.9 (fast jump over the pit): confirmed.
- S3 (c12): 155.0–155.6 and 159.1 (split), 173.4–173.6 (step slides), 183.3–184.2 and 205.4–205.7 (roof cell drops), 211.9–214.6 (clock runs on while Nib stands), 217.9 (door): confirmed.
- S4 (c13): 24.0–24.6 (pillar slides), 49.6–50.4 (pillar with spikes kills, helper pillar rises), 93.6–95.4 (clock runs on), 120.7–121.3 (safe pit), 131.6–131.9 (hole opens), 134.2 (door): confirmed.
- S5: c13 158.6–158.75 (Right lit, Nib goes left), 159.5–159.65 (Left lit, Nib goes right), c14 60.3–60.6 (turns in the air), 217.4–217.7 (bomb kills in the air), c15 24.5–32.5 (winning run): confirmed.

---

## S1 (two corridors, two spike sets that swap every 1.2 s with a tiny shake; a growing saw punishes slowness) — cleared by the owner (recordings `b05_l23_c10`, `b05_l23_c11`)

Owner's play, recorded passively. Times are chunk seconds, "c10" / "c11" in front. Window: c10 iris opens ≈ 214.65, Nib visible from **214.88**; c11 Nib gone into the
door at **143.61**, ad from ≈ 146–148. **19 attempts, 18 deaths, 1 clear.** Clearing attempt c11 135.24 → 143.61 = **8.4 s**.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Between the chunks: an unrecorded gap of 1–4 s inside attempt a2
(Nib at x 464 in c10 239.99, at x 711 in c11 0.10, both on the upper floor; a death + respawn + walk back would need about 4 s or more, so one life is **inferred**, not seen).
Other holes (s): c10 238.59–238.86; c11 12.74–12.87, 18.32–18.42, 35.02–35.18, 51.83–52.13, 90.05–90.15, 112.20–112.35, 127.74–127.92, 137.95–138.18, 144.68–144.80.

### Geometry (px)

| Element | x | y | Notes |
|---|---|---|---|
| Spawn alcove | 391–489 | 143–191 | its floor (y 191) is only x 440–489; spawn box 457–471, feet 191 |
| Hole out of the alcove | 391–440 | 191–240 | drops onto the upper floor, 146 px below the alcove floor |
| Upper corridor | 391–1209 | 240–337 | 97 high |
| Slab between the corridors | 391–1160 | 337–386 | |
| Hole at the right end | 1160–1209 | 337–386 | 49 wide; fall of 192 px, ≈ 0.50 s |
| Lower corridor | 391–1209 | 386–529 | 143 high |
| Door | 440–489 outer, 446–483 inside | 480–529 | on the lower floor, left end, normal direction of travel is right to left |
| Solid everywhere else | | | closed room: no open screen edge, no wrap. Walls simply stop Nib (391, 1209) |

Spikes: groups of three teeth, 48 wide, 17 high (upper y 320–337; lower y 512–529), terrain colour. Two fixed sets:

| | Upper floor | Lower floor |
|---|---|---|
| **Set B** (up at spawn) | 680–729, 1063–1111 | 680–729, 871–920 |
| **Set A** | 489–537, 871–920 | 583–631, 777–823, 969–1017 |

```
y 143  |S |                                                        S = spawn alcove
y 240  |  |__________________________________________________
       |      AAA        BBB        AAA        BBB           |     upper floor 337
y 337  |=================================================    |     hole 1160-1209
y 386  |                                                     |
       | [D]     AAA   BBB   AAA   BBB   AAA                 |     lower floor 529
x     391 440  583   680   777   871   969               1209
```
Floor never spiked (feet box must fit): upper 391–489, 537–680, 729–871, 920–1063, 1111–1160; lower 391–583, 631–680, 729–777, 823–871, 920–969, 1017–1209.
The middle gaps are 46–49 px on the lower floor, Nib is 14 wide standing, 26 running.

Colours: air ≈ (176, 92, 98), terrain / spikes / saw ≈ (54, 18, 112), Nib black.

### Rules

| R-ID | Rule | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R27-1-1** | **Spike sets swap on a fixed clock** | time only | Period **1.20 s** per swap, 2.40 s for the whole cycle (a1: 17 swap intervals from 216.118 to 236.536 = 1.201 s each, no drift). All groups of both floors swap together | c10 216.12–236.54; about 110 swaps seen in all, none missing outside recording holes |
| **R27-1-2** | **The clock restarts at respawn, always with set B up** | respawn | The first swap is at the same time of every life: B last full at spawn + **1.20–1.27 s**, A first visible at + **1.37–1.46 s**, full at ≈ + 1.45 s (spawn = first frame Nib is visible) | c10 216.25, 239.13; c11 7.84, 24.90, 27.94, 33.55, 43.86, 47.21, 59.80, 63.13, 75.66, 81.02, 103.58, 112.65, 119.79, 126.27, 136.68 |
| **R27-1-3** | **Shape of one swap** | the clock | old set sinks in 1–2 frames; floor empty ≈ 0.07–0.10 s; new set rises to full in ≈ 0.07–0.10 s. Old full to new full ≈ **0.20–0.25 s**. So each set is fully up ≈ 1.0 s of every 2.4 s | c10 216.118 (B full), 216.152 (tips), 216.183 (none), 216.252 (A 9 px), 216.351 (A full) |
| **R27-1-4** | **Tiny shake at every swap** | the clock | the room and spikes (not the buttons or HUD) jitter ≈ **2 px** (under one capture px, seen in edge pixels), x and y, changing every frame, for ≈ **0.10–0.17 s**, starting when the old set is gone and ending when the new one is up. Present at every swap that could be checked | c10 216.218–216.285, 217.369–217.537, 222.217–222.315 |
| **R27-1-5** | **No control swap here** | — | With a button held, Nib moved the same way as the button in 1647 of 1647 samples, across about 110 shakes. Jump: 73 presses with Nib alive, 72 jump at once; the other came in the last frame before a death | whole stage |
| **R27-1-6** | **Spikes kill on touch, also while still rising** | box overlap | Nib standing on a group's place dies within one frame of the tips appearing (tips at 30.346, gone at 30.380). Beside a group: died with 6 px of overlap from the right side (a14, a15, a17), but a4 stood 8 px into the left tooth of 489–537 for ≥ 0.2 s unharmed and died when it pressed Right | c11 30.35, 78.00, 133.44; 100.04, 109.86; 24.97–25.20 |
| **R27-1-7** | **Saw at the right wall, on a timer from the drop** (kills presumably) | Nib leaves the upper corridor through the right hole | First visible at the right wall **6.00–6.05 s** after Nib's head passes y 385 (= ≈ 6.30–6.35 s after the centre passes x 1160). Nib's later place does not matter (927, 947, 927, 741, 738, already in the door). If Nib dies and respawns first, it never comes | drop → saw: c10 229.32 → 235.37; c11 13.67 → 19.69, 50.51 → 56.53, 66.32 → 72.32, 93.92 → 99.97, 138.97 → 144.97 (6 of 6) |
| **R27-1-8** | **The saw rolls left and grows until it seals the corridor** | the same timer | Comes out of the wall at centre y ≈ 457, turning; centre moves left at **≈ 121 px/s** all the time. Diameter ≈ 107 when clear of the wall (+ 0.7 s), 137 at + 1.1 s, 170 at + 1.5 s, then constant at ≈ **200** from + 2.0 s: wider than the corridor (143), so it can be neither jumped nor passed. It hides and passes over the spike groups, which go on swapping. Goes on after Nib's death until the reset. No sign that it stops before the door | c11 19.69–23.13 (centre 1140 → 816, left edge 714 at 23.10); same in c10 235.4–237.46 |

Saw and time budget: left edge at x 714 at + 3.4 s; extrapolated to the door's right edge (489) at ≈ + 5.3 s, i.e. ≈ **11.3 s** after the drop. The clear needed 4.6 s from drop to door: a steady player never meets the saw. It only drives on those who wait.

### Attempts (death = last frame with Nib whole; B / A = set that killed)

| # | Spawn | End | Killed by | How |
|---|---|---|---|---|
| a1 | c10 214.88 | c10 235.27 | lower B 871–920 | watched the clock for long, then walked left into the group while it was up. Saw came out 0.1 s later |
| a2 | c10 237.76 | c11 4.97 | lower A 969–1017 | walked left into it while up |
| a3 | c11 6.47 | 21.86 | lower B 680–729 | walked left into it, saw ≈ 130 px behind |
| a4 | 23.50 | 25.20 | upper A 489–537 | stopped touching the group, pressed Right |
| a5 | 26.57 | 30.35 | upper A 871–920 | **stood on its place, it rose** |
| a6 | 32.19 | 40.72 | lower A 583–631 | **walked over its place as it rose**, last group before the door |
| a7 | 42.49 | 44.20 | upper A 489–537 | walked in, Jump pressed one frame too late |
| a8 | 45.84 | 57.10 | lower A 777–823 | walked left into it while up, saw just out |
| a9 | 58.43 | 60.17 | upper A 489–537 | walked in |
| a10 | 61.67 | 72.79 | lower A 583–631 | jumped 680–729, came down on the next group (up ≈ 0.05 s before) |
| a11 | 74.26 | 78.00 | upper A 871–920 | **stood on its place, it rose** |
| a12 | 79.59 | 85.82 | lower A 777–823 | **jumped 871–920, landed beside it as it rose**, ran in |
| a13 | 87.24 | 88.57 (debris to 88.64) | upper A 489–537 | **ran over it at the first swap** |
| a14 | ≤ 90.15 | 100.04 | lower B 680–729 | landed from a jump 6 px inside it |
| a15 | 102.14 | 109.86 | lower B 680–729 | the same |
| a16 | 111.26 | 116.90 | lower B 871–920 | ran into it while up |
| a17 | 118.38 | 123.39 | lower B 871–920 | **stopped at its right edge (914–929), it rose** |
| a18 | 124.87 | 133.44 | lower A 777–823 | **stood on its place, it rose** |
| **a19** | 135.24 | **cleared 143.61** | — | |

By group: upper A 489: 4, upper A 871: 2, lower A 969: 1, lower B 871: 3, lower A 777: 3, lower B 680: 3, lower A 583: 2 (= 18). 11 ran into or landed on spikes already up, 7 were caught by the swap.
All 18 by spikes, 0 by the saw, 0 falls. Nobody died on either upper B group. Respawn: Nib visible again ≈ 1.3–1.8 s after a death (2.5 s once, a1). Death itself shakes the whole room ≈ 5 px for ≈ 0.6 s, a separate effect, larger than the swap shake.

### Winning route (a19)

1. 135.24 spawn, Left off the alcove, land ≈ 135.6, Right from 135.68. No waiting.
2. Upper floor, running right without a stop. Ran over two bare places: A 489 (135.91–136.14, 0.4 s before the first swap) and B 680 (136.71–136.95, just after it). Jumped the two raised groups: 137.48 from ≈ 868 over A 871, ≈ 138.1 over B 1063. Two more jumps (136.14, 136.91) cleared nothing.
3. 138.63–138.87 off the end into the hole, Left in the air, land ≈ 139.4.
4. 139.70 jump from x ≈ 1041 over A 969 (**up**), land ≈ 978, stop 0.3 s on 920–969.
5. 140.47 jump from 967 over B 871 (**up**), land ≈ 830 by 141.1.
6. Stands from ≈ 141.1 at 786–804, i.e. on the bare place of A 777; **141.27 jumps straight up, 0.1 s before A rises under it** (first tips 141.41), then Left, lands 141.74 at ≈ 704 and stops at 683–697, on the place of B 680 while it is down.
7. **142.11 jumps again from there**, before B rises (A last full 142.44); lands ≈ 142.5–142.6 at ≈ 620 on the place of A 583, which has just sunk; stops at ≈ 610.
8. 143.21 jump from ≈ 550, over the door's right edge, down into the door: gone **143.61**. The saw appeared at 144.97, 1.36 s later.

The door then closes and sinks into the floor (≈ 143.6–144.3); clock, shake and saw go on behind it.
Simple rule for the player: the sets are fixed, every group can be jumped (17 high, 48 wide against a 55-px, ≈ 114-px-long jump); what kills is stopping or landing on a bare place at the swap.

### Basic movement of the level (also for S2–S5)

| Figure | Measured | Reference |
|---|---|---|
| Walk, button held ≥ 0.3 s, on the floor | right 243 px/s (186 windows), left 242 px/s (31) | 242 |
| Speed in the air | ≈ 245 px/s, the same | |
| Jump height | 54–57 px (38 full flat jumps, median 54) | 57 |
| Time to the top / back on the floor | 0.20 s / 0.43–0.47 s | ≈ 0.45 |
| Jump length at full run | 105–116 px | |
| Fall through the right hole, 192 px | ≈ 0.50 s | |
| Nib box | 14 × 40 standing, 26 wide running | |
| Jump button | works, same frame, 72 of 73 (see R27-1-5) | |
| Auto-jump, cell movement | none | |

So this is Part 1 movement. The new thing is the clock with its shake.

### Observation versus inference

- **Solid:** clock period, its restart, both sets, the shake at each swap, unchanged controls, saw timer (6 of 6) and saw speed (2 long runs, 3 short ones agree).
- **Not the driver of the swap:** jumps, buttons and position. Nib stood still without input at c10 225.6–228.5 and 230.8–234.4 and the swaps came at the same 1.20 s; attempts with many jumps show the same times after spawn.
- **Inference:** level idea = a beat that flips the stage, announced by a small shake. S1 flips the spikes; the owner's note says that in S5 the shake flips Left / Right. The other stages must confirm this.
- **Inference:** the saw's trigger is leaving the upper corridor. Passing x ≈ 1160 and falling past y ≈ 385 fit equally well (spread ≈ 50 ms each).

**UNKNOWN**
- Does the saw kill, and can Nib stand on or hide from it? Never touched. Does it stop at the door or go through the left wall? Longest run seen ends at centre 816.
- Saw trigger: exact line, and whether walking near the hole without falling starts it.
- Exact hit box of a tooth (8 px of overlap survived on the left side once, 6 px killed on the right side).
- Whether the clock starts with the stage or with Nib's appearance (they are always the same distance apart).
- The 1–4 s between the chunks.

### Proving timestamps

1. c10 216.12 → 216.35: B sinks, tiny shake, A rises. 2. c10 230.8–234.4: Nib stands still, swaps go on (230.72, 231.89, 233.09, 234.30).
3. c11 7.67–7.91 and 27.81–28.01: first swap 1.2–1.4 s after spawns 6.47 and 26.57. 4. c11 30.31–30.41: spikes rise under standing Nib, death.
5. c11 13.67 → 19.69: drop, then saw. 6. c11 20.26–22.97: saw rolls, grows, seals the corridor.
7. c11 137.48–137.72 and 139.70–139.95: jumps over raised groups in the winning run. 8. c11 143.2–143.61: into the door; 144.97 saw appears anyway.

---

## S2 (four long floors read as a zigzag; every 1.2 s the screen twitches and Nib's speed flips between very fast and very slow) — cleared by the owner (recordings `b05_l23_c11`, `b05_l23_c12`)

Owner's play, recorded passively. The chunks are named l23 but this is **L27**. Times are chunk s; "c11" / "c12" in front. Window: iris opens c11 ≈ 188.76–188.92,
Nib first seen **c11 188.99**; Nib gone into the door by **c12 130.84** (last seen 130.52, recording hole 130.52–130.84); door sunk 131.31; ad from ≈ 132.2.
**16 attempts, 15 deaths, clear.** Spawn to clear ≈ 183.8 s; clearing attempt c12 107.40 → ≈ 130.7 = 23 s.
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. c12 t = 0 is c11 t = 241.93, so the hole between the chunks is 2.03 s (c11 239.97 → c12 0.07):
same life (the F3 hole stays open, the saw and the beat stay in phase). Other holes > 110 ms: c12 11.81–12.11, 22.53–22.69, 60.14–60.41, 75.95–76.25, 92.36–92.66, 98.05–98.44, 114.48–114.85.
Nib: 14 × 37–40 standing, 26–29 × 31–34 running or in the air. "centre" = middle of his box.

### Main rule: the speed beat (read this first)

| R-ID | What | Measured | Evidence |
|---|---|---|---|
| **R27-2-1** | **Screen twitch on a clock** | The whole picture (floors, gaps, door) jumps by **one capture px (≈ 3 px) in x and y** to and fro for **≈ 0.10–0.17 s** (3–6 samples). First twitch **1.27 s after Nib is first seen** (14 of 15 measurable lives 1.24–1.30; one 1.20), then every **1.20 s** (life means 1.197–1.206 s over 8–18 beats). Pure timer: the same in lives with no button held, in the air, on any floor. Restarts with each life. The death shake is another thing: ≈ ± 5 px, 0.45–0.9 s | beats c12 25.43, 26.63, 27.85, 29.05, 30.29, 31.42 … 42.28 (15 beats, one life); c11 190.26 … 199.87 |
| **R27-2-2** | **Each twitch flips Nib's horizontal speed** | Before the first twitch **≈ 247 px/s** (242–250, normal). After twitch 1 **≈ 605 px/s** (× 2.5), after twitch 2 **≈ 105 px/s** (× 0.42), after 3 fast, 4 slow, and so on: **odd = fast, even = slow**, no exception in 15 lives. Flips at the twitch (within ± 1–2 samples), **with the button held and in mid-air too** | held through a flip: c12 25.43 (243 → 606), 29.05 (610 → 105), 30.29 (105 → ≈ 600), 31.42 (604 → 106). In the air: c12 16.75, 54.13, 130.29 |
| **R27-2-3** | **The slide after letting go follows the speed** | fast: **50–62 px** in ≈ 0.2 s; slow: **0–3 px**; normal (one clean case) 12 px | fast c11 190.86 (52), c12 35.40 (60), 53.30 (62); slow c12 32.63, 47.65, 57.37 (0); normal c12 45.21 |
| R27-2-4 | **Jump height and time do not change** | rise **52–57 px**, apex ≈ 0.17–0.20 s, air ≈ 0.40–0.47 s in both phases; only the length changes: fast **≈ 280 px** (249–300), slow **≈ 37–50 px**. Falling speed cap ≈ 600 px/s as usual | fast c12 28.58 (−262), 79.19 (−266); slow c12 46.98 (+46), 49.59 (+30) |

One fast beat carries Nib ≈ 725 px, one slow beat ≈ 125 px.

**Controls:** Left and Right are **never swapped in S2**. Lit button against direction in windows of 5 samples: 2733 agree, **0 opposite**, 2 still (falling against a floor edge).
Jump worked on every floor press, except two made in the last frame before a saw death (a3, a15). So the twitch here means "speed flip"; the owner's S5 swap is probably the same clock with another effect (inference, for the lead to test: 1.27 s + n × 1.20 s).

### Layout at rest (same in every life)

| Element | x | y | Notes |
|---|---|---|---|
| Play area | 160–1440 | | no side walls; the edges kill (R27-2-9) |
| Floor F1 | 160–1257 and 1351–1440 | 143–191 | gap **1257–1351** (94) |
| Floor F2 | 160–249 and 343–1440 | 289–337 | gap **249–343** (94) |
| Floor F3 | 160–1257 and 1351–1440 | 431–480 | gap **1257–1351**; a hidden hole opens at 871–969 (R27-2-7) |
| Floor F4 | 160–777 and 969–1440 | 577–624 | **pit 777–969** (192), open to the bottom |
| Spikes | 1066–1112, three teeth | 129–143 | on F1, always there, 145 px before the gap |
| Saw | hidden at the start | | comes out of F2 (R27-2-6) |
| Door | 249–297 | 529–577 | on F4, left |
| Spawn | centre 272 | feet 143 | F1, left |

Clear height between floors 98 px (F1 → F2, F3 → F4), 94 (F2 → F3). Floors 48 thick. Colours: air (176, 92, 96), terrain, spikes and saw all (59, 22, 116), side bands (141, 74, 77),
door inside (200, 200, 200), held button (254, 184, 84), Nib black. "Skip" appears from the respawn after the 4th death of the stage (c11 230.01).

```
y 143  ==N=============================^^^=====|    |==      spawn 272, spikes 1066-1112, gap 1257-1351
y 289  ==|    |===========(saw 680 <-> 968)==========      gap 249-343
y 431  =======================[871 hole 969]===|    |==      hole opens when Nib passes 766
y 577  ==[DOOR]================|   PIT   |=============      door 249-297, pit 777-969
x      160  249  343          777 871   969  1257 1351 1440
```

### Traps

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R27-2-5 | **Fixed spikes on F1** (kill) | — | 46 wide, 14 high. A jump clears them in the fast phase easily (from 920–1000 to 1184–1274). A slow jump (≈ 40 px) cannot: a2 fell into them | kills c11 207.36, c12 10.37 |
| R27-2-6 | **Half saw on F2** (kills) | Nib **drops through the F1 gap** (first visible 0–1 sample after his head passes y ≈ 111–117, i.e. feet just below F1's top). Not on time or x alone: a6 stood at centre 1253 and a13 at 1264 on the edge for ≈ 0.3–0.4 s with no saw; jumps passed x 1303 above the floor without it | Rises out of F2 at centre ≈ 703 in ≈ 0.07–0.1 s, half disc ≈ 45 wide at the floor, 20 high (y 269–289). Goes left at once to 680, then patrols **centre 680 ↔ 968** for the rest of the life at **≈ 330 px/s**, 0.868 s one way, **period 1.737 s**, no pause, whatever Nib does. Slower than fast Nib, 3 × faster than slow Nib | 14 of 14 drops: c11 197.56, 212.00, 218.08, 232.85; c12 14.35, 20.86, 26.66, 55.47, 63.29, 77.49, 86.81, 91.46, 104.05, 109.87. Killed 6 times |
| R27-2-7 | **Hidden hole in F3** | centre passes **≈ 766** going right (not at 764.0, yes at 767.0). Position only, no delay (≤ 1 sample); works in both phases | A slit opens at centre 920 and both sides draw back at ≈ 315 px/s each: 914 / 926 → **871–969** in **0.135 s**. 98 wide; stays open for the rest of the life. Straight above the F4 pit (777–969), so a drop in the slow phase ends in the pit | 6 of 6 lives that walked that far on F3 (a4, a5, a9, a11, a14, a16): c11 225.13, 239.27; c12 33.33, 69.70, 97.35, 116.39 |
| R27-2-8 | **F4 pit** (kills below the picture) | — | 192 wide: only a fast jump (≈ 280) clears it; normal (≈ 115 by calculation) and slow do not. Nib is gone at y ≈ 720 | kills c11 228.54, c12 4.87, 72.98 |
| R27-2-9 | **Left and right screen edges kill** | centre reaches ≈ 160 / 1440 | No wall, no wrap: dots burst at the edge. A stop with half the body out lives: a16 stood at centre ≈ 1435 for 0.4 s. The fast slide of 50–62 px does the killing: in all four cases the button was already released | right, F2: c11 200.34; right, F4: c12 42.92, 100.15; left, F3: c12 81.60 |


### Attempts (death = first frame in which Nib is gone; beat = number of the last twitch)

| # | Nib seen | End | Beat / speed | Cause | Buttons at the end |
|---|---|---|---|---|---|
| a1 | c11 188.99 | **200.34** | 9 fast | off the right edge of F2 | R until 0.07 s before, slide |
| a2 | 202.01 | **207.36** | 4 slow | jumped at the spikes in the slow phase, fell on them at centre 1090 | R |
| a3 | 209.50 | **214.07** | 3 fast | ran left into the saw (Nib 816, saw 774, coming at him) | L; Jump 0.07 s too late |
| a4 | 215.61 | **228.54** | 10 slow | jumped the F3 hole from its edge in the slow phase, fell through it into the pit | R |
| a5 | 230.31 | **c12 4.87** | 13 fast | through the F3 hole, landed on F4 right; ran left, Jump pressed when already over the pit | L |
| a6 | c12 6.29 | **10.37** | 3 fast | stepped back from the gap; twitch 3 came while Left was held, slid ≈ 50 px into the spikes from the right | released 0.2 s before |
| a7 | ≈ 11.9 (hole; seen 12.11) | **17.09** | 4 slow | jumped over the saw in the fast phase, twitch 4 came in the air, fell straight down on it | L |
| a8 | 18.44 | **22.82** | 3 fast | jumped from 1010, landed on the saw at 776 | L |
| a9 | 24.15 | **42.92** | 15 fast | off the right edge of F4 | R until 0.03 s before |
| a10 | 44.47 | **59.41** | 12 slow | twitch 12 just before the jump: short jump onto the saw | L |
| a11 | 60.85 | **72.98** | 9 fast → 10 slow | ran to the F3 hole in the fast phase, slid in, fell to the pit | released; Jump + R in the air do nothing |
| a12 | 75.05 | **81.60** | 5 fast | through the F2 gap with Left held, landed at 193 and slid off the left edge | released 0.13 s before |
| a13 | 83.37 | **87.58** | 3 fast | ran left into the saw | L |
| a14 | 89.02 | **100.15** | 9 fast | off the right edge of F4 | R until 0.03 s before |
| a15 | 101.62 | **106.06** | 3 fast | ran left into the saw, Jump 0.03 s too late | L |
| a16 | 107.40 | **cleared ≈ 130.7** | 19 fast | door | L |

Causes: **saw 6** (a3, a7, a8, a10, a13, a15), **screen edge 4** (a1, a9, a12, a14), **pit 3** (a4, a5, a11), **spikes 2** (a2, a6) = 15.
Respawn: Nib seen again 1.4–2.1 s after the death; everything resets (saw gone, hole shut, beat restarts).

### Solution (owner, a16; c12 s)

1. 107.43 run right at normal speed; twitch 1 at 108.70 makes it fast. **109.23 jump** from 906–920 (fast), over the spikes, land ≈ 1196 at 109.67.
2. Keep Right, drop into the F1 gap 109.84; saw starts 109.87. Twitch 2 (109.91) in the fall: lands on F2 at 1299, slow.
3. 110.17 hold Left, slow to 1212; twitch 3 (111.11) → fast. **111.61 jump** from ≈ 897 over the saw (it was at its left turn, 680, at 111.64), land 633.
4. Fast to 490, twitch 4 (112.28) → slow: creeps to 367, stops at 359 on the edge of the F2 gap, through twitch 5 (113.51). 113.88 short tap Left, drops straight down on F3 at 253 (114.28), no overrun.
5. Right in slow beat 6 to 422, stop, wait for twitch 7 (115.88). Fast: hole opens 116.39, **116.45 jump** from ≈ 801 over it, land ≈ 1064 (116.85), run on and stop at 1201.
6. Slow-phase taps to the F3 gap, 120.77 drops in, lands on F4 ≈ 1338 (the right part).
7. Waits several beats; runs up to the right edge (stood half out at 1435) to gain run-up. Positions at 1198–1268, twitch 17 (127.88) = fast.
8. **128.02 hold Left, 128.55 jump** from centre ≈ 955–970 at the pit edge (969), lands 668 on F4 left (128.98).
9. Slow beat 18, then 130.15 jump; twitch 19 in the air, flies into the door at 249–297 by 130.84. A jump is not needed there.

**Pattern of play:** slow beats to place Nib at an edge, fast beats for the three long jumps (spikes, saw, hole) and the one that has to be fast (pit).
**Tightest points:** pit: take-off within ≈ 85 px of the edge (280 − 192) in a fast beat with ≥ 0.45 s left; a5 pressed ≈ 0.05–0.1 s late.
Saw on the way left: fast Nib and saw can close at ≈ 935 px/s, so ≈ 0.1 s of reaction per 94 px; jumps that worked took off at ≈ 824–981 with the saw centre near the left half of its path.

### Observation versus inference

- **Solid** (every life): R27-2-1, -2 (parity, speeds), -6 patrol, F3 hole size and trigger (± 5 px), all geometry.
- **Inference:** the twitch and the speed flip are one event (always together, 100+ beats); the twitch is the player's only sign: no sound was recorded, no colour or HUD change was seen.
- **Inference:** the saw trigger is a zone inside the F1 gap just below the floor top; the exact height is ± 10 px.
- **Inference:** the edge kills at the centre, not at the box (one long stand half out).

**UNKNOWN**
- Is there sound at the twitch? (No audio in the captures.)
- Does the beat go on during the death pause? Small shifts appear there but are mixed with the death shake.
- Shortcut: from the F3 hole, holding Left in a fast beat, the fall lasts ≈ 0.3–0.4 s (≈ 180–240 px), so landing on F4 left of 777 looks possible. Nobody tried it. Check it before copying the layout.
- Does the F3 hole also open when Nib passes 766 going left, or in the air? Not seen.
- Nobody walked to the right part of F1 or F3 (1351–1440) and stood there; a1 and a10 only touched the edge in the fall.
- Normal-speed jump length was not recorded in S2 (no jump before twitch 1).

### Timestamps that prove the key claims

1. **c12 24.46–30.7**: one Right, then one Left hold through twitches 1, 3, 4, 5: 248 → 606 … 610 → 105 → fast. Speed flips with the button held.
2. **c12 25.39–25.60** and **29.02–29.19**: the 3-px twitch itself (zoom on a floor edge).
3. **c12 16.72–17.09**: twitch in mid-jump, Nib stops flying forward and drops on the saw (a7).
4. **c11 197.50–197.70**: Nib drops in the gap, saw comes out of F2 and turns at 680.
5. **c12 97.29–97.49**: F3 hole opens from 920 as Nib creeps past 766.
6. **c11 200.24–200.40** and **c12 81.43–81.63**: right and left edges kill after a release.
7. **c12 123.47–123.97**: Nib stands half out at the right edge and lives.
8. **c12 128.02–129.0**: the fast jump over the pit (a16).

---

## S3 (staircase whose walking floors split into blocks and rejoin on a fixed 2.4 s clock; a stepping stone slides away, a ceiling block drops) — cleared by the owner (recording `b05_l23_c12`)

Owner's play, recorded passively. The chunk is named l23; the content is **L27**. Times are c12 s or ms. Ad before and after. Particles of Nib from 151.24,
Nib standing from **151.44**, last seen at the door **217.75**, gone by **217.85**, door sunk by 218.52, transition from ≈ 219.46.
**3 attempts, 2 deaths, clear.** First spawn to clear 66.3 s; clearing attempt 185.78 → 217.80 = 32.0 s (very patient play).
Sampling: every recorded frame (≈ 33 ms), boxes from pixel classes, ± 3 px. Recording holes: 153.31–153.36, 155.65–155.78 (end of a1's fall), 162.60–162.87,
169.05–169.10, 173.64–173.91, 178.99–179.29, 188.48–188.55, 195.53–195.75, 205.54–205.59, 206.66–206.71, 211.29–211.34, 217.75–217.85.
Nib: walk 232–242 px/s, 57-px jump, ≈ 0.47 s on the flat, box 14 × 37–40 standing, 26–29 wide running, slides ≈ 10–20 px after the button is released; falls at up to ≈ 600 px/s.
"centre" = middle of the box.

**Layout at rest ("whole")**. Grid 48.5 px. No side walls seen, no floor below the stairs: falling out of the bottom (y 720) kills.

| Element | x | y | Notes |
|---|---|---|---|
| F1 (walking floor 1) | 160–534 | 529–577 | splits; spawn on it |
| U1 (roof over F1) | 249–489 | 431–480 | never moved |
| st1 (step 1) | 537–583 | 480–529 | never moved |
| F2 | 586–920 | 431–480 | splits |
| U2 (roof over F2) | 631–871 | 337–383 | never moved |
| st2 (step 2) | 920–969 | 383–431 | slides, R27-3-3 |
| F3 | 969–1303 | 337–383 | splits |
| U3 (roof over F3) | 969–1254 | 240–289 | loses two cells, R27-3-4 |
| st3 (step 3) | 1306–1351 | 289–337 | never moved |
| Door floor | 1351–1440 | 240–289 | never moved |
| Door | 1351–1400 outer, 1357–1394 inside | ≈ 191–240 | |
| Spawn | box 217–231, centre 224 (227 in a2) | feet 529 | |

Under each roof the corridor is 48 high and Nib 40, so he **cannot jump there**: the holes under the roofs can be crossed only by walking while the floor is whole.

**Layout when split.** Every second cell of F1, F2, F3 is a hole. What stays:

| Floor | Solid pieces (x) | Holes (x), 48 wide |
|---|---|---|
| F1 | 160–249, 297–343, 391–440, 489–534 | 249–297, 343–391, 440–489 |
| F2 | 586–631, 680–729, 777–823, 871–920 | 631–680, 729–777, 823–871 |
| F3 | 969–1014, 1066–1111, 1160–1209, 1257–1303 | 1014–1066, 1111–1160, 1209–1257 |

```
y 191                                                            [DOOR]
y 240                                  |U3########b##c#|         |#####   b = cell that retracts, c = cell that drops
y 289                                                        |st3|
y 337                  |U2########|    |F3=o==o==o==|                    o = hole when split
y 383                             |st2|
y 431  |U1########|    |F2=o==o==o==|
y 480             |st1|
y 529  F1==N=o==o==o==
x     160  224    489 537 586  871 920 969    1111 1209 1254 1303 1351 1440
```

### Rules

T = moment a split starts (extrapolated from the first edge seen, ± 15 ms).

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence (c12, s) |
|---|---|---|---|---|
| **R27-3-1** | **Floors split and rejoin on a fixed clock** | none: time only | Period **2.40 s**. T → T + 0.16: all holes of all three floors open together, the right-hand end of each long piece retreating left at **300 px/s** (first hole visible at its right side). Open until T + 1.20. T + 1.20 → + 1.36: the same pieces grow back right at 300 px/s. Whole until T + 2.40. So ≈ **1.04 s fully split, 1.04 s fully whole, 0.16 s each move** | 28 splits and 25 rejoins timed (the others fell in recording holes). a2: 10 periods 159.005 → 183.02 = 2.401 s; a3: 13 periods 186.985 → 218.19 = 2.401 s. Single intervals 2.37–2.44 |
| **R27-3-2** | **The clock restarts with every life** | respawn | First split **1.21–1.22 s after Nib stands**. While he is dead the old clock runs on; the reset shows all floors whole | Nib 151.439 → T 152.655; 157.785 → 159.004; 185.775 → 186.985. Old clock running while dead: rejoin 156.32–156.48; split 185.421, cut off by the reset at 185.474 |
| **R27-3-3** | **Step st2 slides away at each split** | latched when Nib is far enough right on F2: nothing with centre 804 and 812, active with 892 and 904 (exact line UNKNOWN, between **812 and 892**) | from then on, at every split st2 slides right 920 → **969** (box 969–1014) at 300 px/s, together with the floors, and hides under the first piece of F3; at the rejoin it slides back. The 920–969 slot is open during the split. Goes on every period until the next life, wherever Nib is. Below that line st2 stayed put through all splits | first slides 173.475–173.61 (a2, Nib 892) and 199.026–199.16 (a3, Nib 904). Not at 171.04 (804), 196.62 (812), nor in a1. Still sliding at 216.99 with Nib at 1321. Reset: no slide at 186.97 |
| **R27-3-4** | **Two cells of roof U3: one drops as a wall, one retracts** | Nib's centre passes **≈ 1111** on F3 (not at 1110, started at 1117) | within 0.16 s, 300 px/s: cell 1160–1209 drops 48 px on to F3 and becomes a solid block, top **289**; cell 1111–1160 retracts left. Roof left: 969–1111 and 1209–1254. Once per life, permanent, independent of the clock (a2: F3 split; a3: F3 whole). Blocks the corridor (Nib held at centre 1150) but opens a 98-px slot overhead: the block is a step up | 183.434–183.57 (a2), 205.440–205.59 (a3) |
| **R27-3-5** | **Holes kill by the fall** | standing or walking over a hole when split | Nib falls out of the bottom ≈ 0.45–0.7 s later. No spike or other killer in the stage. Being dropped on, or closed on, by a block never happened | a1, a2 |
| **R27-3-6** | **Micro-shake with each move of the clock** | each split and each rejoin | the world (not the HUD, not the buttons) shifts by ≤ 1 capture px (≈ 1–2 screen px) in x and y for ≈ 0.2–0.25 s, starting with the move. Too small to see on a sheet; measured from edge colours. None between the moves | edge shift in 10–16 of ≈ 35–45 frames per 50-ms bin up to T + 0.25 and T + 1.20 … 1.40, 0 in the sampled bins between. E.g. 166.28–166.44, 167.48–167.61 |

**What the clock is NOT:** not jumps, buttons or position. Splits come on the beat while Nib stands idle with no button held for up to 4 s (211.9–215.9: four changes), and no press moved one.

**Controls: normal.** Alive: 5 Left, 37 Right, 14 Jump presses; of 259 sampled frames with Left or Right held, Nib moved the lit way in 234, stood in 25 (against a wall or just starting), and
**moved the other way in 0**, in play that spans every micro-shake. **No swap of Left and Right in S3.** Jump works on each press. The only big shake is after a death: up to ≈ 3–6 px both ways, ≈ 0.7 s
(155.82–156.52, 184.27–184.94); HUD hidden then; controls normal in the next life.

### Attempts

| Attempt | Nib stands | Ended | Cause | Where, buttons |
|---|---|---|---|---|
| a1 | 151.44 | **died ≈ 155.65–155.78** | Walked on during the whole phase, let go at 154.88 and came to rest at centre 467, on hole 3 of F1 (440–489). Split T 155.08; falling from 155.22 | Left 155.28–155.38 too late; bottom edge 155.65 |
| a2 | 157.79 | **died 184.27** (last seen 184.24) | Stood safe on piece 1066–1111 (centre 1101) and pressed Right 0.38 s after the split (T 183.02): walked into hole 1111–1160, and the dropping roof block (R27-3-4) stopped him from crossing | Right 183.40–183.70; off the piece 183.47 |
| a3 | 185.78 | **cleared, gone 217.75–217.85** | | jumped into the door from st3 |

Reset 1.2–1.8 s after a death: floors whole / particles at 157.486 and 185.474, Nib 0.30 s later.

### Solution (owner, a3)

Rule: **stand on a piece, wait for the rejoin, walk to the next piece (97 px, ≈ 0.45–0.55 s with the slide) and stop; one hole per period.**

| Step | Time | Move | Window used |
|---|---|---|---|
| 1 | 186.01–186.41 | to F1 piece 297–343 (centre 315), before the first split | |
| 2 | 188.38–188.82 | to piece 391–440 (415) | 0.04 s after the rejoin |
| 3 | 190.92–192.33 | run under U1, jump at 191.42 from centre 527 on to st1 (191.73), jump 192.02 on to F2 piece 586–631 (601) | st1 is always safe |
| 4 | 193.63, 195.75, 198.22 | to F2 pieces 680–729 (692), 777–823 (812), 871–920 (904) | st2 slides at 199.03 |
| 5 | **200.595**–201.36 | jump to st2 (200.90), jump 201.06 to F3 piece 969–1014 (landed 201.29) | one whole phase, 200.36–201.38 |
| 6 | 202.97–203.40 | to F3 piece 1066–1111 (1090) | |
| 7 | 205.34–205.63 | 0.20 s after the rejoin run right: roof trap at 205.44, stopped by the block at 1150; Left 206.26 back to the piece (1092) | back on it before the split was complete (T 206.20) |
| 8 | 207.91–208.51 | next whole phase: run to 1147, jump 208.15 on to the dropped block (1198, feet 289) | the block is always safe |
| 9 | 210.65 | jump on to the roof piece 1209–1254 (feet 240), rest at its right edge (1255) | always safe |
| 10 | 215.98–216.32 | step off right, land on F3 piece 1257–1303 (1287) | piece is safe in either phase |
| 11 | 216.79–217.12 | jump on to st3 (1321) | always safe |
| 12 | 217.62–217.75 | jump right into the door | |

**Safe at any time:** the pieces, st1, st3, all roofs, the dropped block. st2 is safe only between the rejoin and the next split.
**Tightest margins:** step 5 landed on F3 0.09 s before the split (a2: landed ≈ 0.2 s after it started, on the piece, fine). Step 7: the walk back began 0.06 s after the split and he reached piece 1066–1111
just as hole 1111–1160 opened (206.36–206.43).

### Observation versus inference

- **Solid:** clock, speed, holes, restart (3 lives, 28 splits, 25 rejoins).
- **Two attempts:** st2 slide and U3 drop: places and speeds agree within 3 px / 1 frame.
- **Inference:** st2 and U3 triggers are positions. The idea: teach "one hole per beat", then break the two habits: the step that was safe is not (st2), and the last crossing is cut short by a wall (U3).
- **Inference:** the micro-shake is the game's normal rumble for moving blocks; it has no effect on play here.

**UNKNOWN**
- Exact st2 trigger line (812–892), and whether it reacts to Nib passing or standing.
- What happens to Nib standing on st2 when it slides (carried, dropped, pushed): nobody stood there at a split.
- What the rejoin does to Nib inside a hole, and the roof block landing on Nib (crush or push). Never happened.
- Can a 48-px hole be crossed at a run while it opens or closes, or jumped from a roof end? Not tried. Can U3's last piece be left by a jump straight to the door floor (gap 1254–1351 = 97 px)? Not tried.
- Screen edges: never touched (leftmost box 217, rightmost 1360 in the door).

### Check stamps (c12, s)

1. **155.08–155.45** split under Nib in hole 3 (a1 death). 2. **157.79 and 159.00–159.16** respawn, first split 1.22 s later. 3. **173.41–173.61** st2 slides for the first time (compare 171.04–171.17: it stays).
4. **183.40–183.74** roof cell drops while F3 is split (a2 death). 5. **205.41–205.69** the same with F3 whole. 6. **200.60–201.53** two jumps in one whole phase. 7. **211.9–215.95** Nib idle, no button, the clock runs on.
8. **217.62–217.85** door.

---

## S4 (two floors of shallow pits; all pit floors grow spikes on a fixed 2.4 s clock; one pillar slides away, then one pit and one pillar swap roles) — cleared by the owner (recording `b05_l23_c13`)

Owner's play, recorded passively. Times are c13 s or ms. Window: ad and transition until ≈ 11.7, Nib standing **11.79**, Nib gone into the door **134.218**, next ad from ≈ 136.3.
**11 attempts, 10 deaths, clear.** Clearing attempt 102.54 → 134.22 = 31.7 s. HUD: 4 of 5 boxes filled.
Sampling: every recorded frame (≈ 33 ms), terrain and Nib read from pixel classes, ± 3 px. Holes > 200 ms inside the play: 96.11 (283 ms), 111.99 (268 ms).

**Layout at rest** (16.2 s). Nib goes right → left on the upper floor, drops through the gap, then left → right below.

| Element | x | y | Notes |
|---|---|---|---|
| Upper floor | 160–1440 | top **191**, pit floor **240**, underside 289 | pits 49 deep |
| Spawn | box 1371–1386 | feet 191 | far right, upper floor |
| Upper right ledge | 1257–1440 | 191 | |
| **Pit A** | 1111–1257 (146) | 240 | first pit; 6 of the 10 deaths |
| Pillar A | 1063–1111 | 191 | 48 wide, like every pillar |
| **Pit B** | 920–1063 (143) | 240 | |
| Pillar B | 871–920 | 191 | |
| **Pit C** | 729–871 (142); **680–871 (191) after the slide** | 240 | |
| **Pillar C (slides)** | 680–729 → **631–680** | 191 | R27-4-3 |
| **Pit D** | 537–680 (143); 537–631 (94) after the slide | 240 | |
| Upper left ledge | 297–537 | 191 | |
| **Gap down** | **249–297** (48) | open | drop of 240 to the lower floor |
| Upper far left | 160–249 | 191 | safe, dead end |
| Lower floor | 160–1440 | top **431**, pit floor **480**, underside 529 | |
| Lower left ledge | 160–391 | 431 | |
| **Pit E** | 391–583 (192) | 480 | |
| Pillar E | 583–631 | 431 | |
| **Pit F (becomes the safe pit)** | 631–823 (192) | 480 | R27-4-4 |
| **Pillar F (becomes deadly)** | 823–871 | 431 | R27-4-4 |
| **Pit G** | 871–1063 (192) | 480 | |
| **Pillar G (appears later)** | **949–994** | 431 | absent at the start, R27-4-5 |
| Pillar H | 1063–1111 | 431 | |
| **Pit H** | 1111–1257 (146); floor only to 1209 after R27-4-6 | 480 | |
| Lower right ledge | 1257–1440 | 431 | |
| Door | 1351–1400 outer, 1357–1394 inside | 383–431 | |
| Spikes up | every pit floor, tips ≈ 14 px above it (226 upper, 466 lower) | | triangles ≈ 14 px wide; on pillar F tips ≈ 417 |

```
y 191 |##|gap|######|_D_|C|__C__|B|__B__|A|__A__|########  N spawns at the right, runs LEFT
      160 249 297  537 680 729 871 920 1063 1111 1257 1440
y 431 |######|__E__|E|__F__|F|__G__[G appears]__|H|__H__|###[DOOR]   runs RIGHT
      160   391 583 631 823 871 949-994 1063 1111 1257  1351
```

### Rules

| R-ID | Trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| **R27-4-1** | **Spike clock** (kills) | **fixed clock, restarted at every respawn.** Not jumps, buttons or position | All pits of both floors together. First spikes visible **1.37 s** after Nib appears (full 1.40 s), then every **2.405 s**. Up ≈ **1.08 s**, safe ≈ **1.33 s**. Rise: one half-height frame, full within ≈ 70 ms; they sink as fast. Runs on while Nib is dead (next beat 15.61 after the death at 13.60) | 46 beats in 11 attempts; 35 intervals, mean 2.405 (2.371–2.455, i.e. ± one or two frames). Same when Nib stood still (93.6–95.4) or walked and jumped. First beat 1.36–1.40 after the spawn in all 11 attempts |
| **R27-4-2** | **Tiny shake with every change** (harmless; a warning) | the clock | The picture, terrain and Nib, jitters by 1 capture px (≈ 3 px), down and / or left. It starts ≈ **0.15–0.2 s before** the spikes rise, and again in the ≈ 0.2 s after they have sunk. Nowhere else in the cycle. The HUD boxes do not move vertically (sideways not checked) | 2815 frames with Nib alive, binned by clock phase: 241 shifted, 240 of them in these two windows (the first runs on ≈ 0.1 s into the rise), 1 outside. E.g. 27.95–28.09, 127.89–127.92 |
| **R27-4-3** | **Pillar C slides away from you** | Nib's centre passes **≈ 766** going left in pit C, on the floor or in the air (last still frames 767–773, first moved 758–764) | 680–729 → **631–680**: 49 px left in ≈ 0.17–0.2 s, ≈ **290 px/s**. Stays there until the next life. A jump aimed at the old place falls short into pit C, now 191 wide | 5 of 5: 24.09, 34.77, 66.72, 100.80, 110.56. Fatal in a2, a10 |
| **R27-4-4** | **Pit F and pillar F swap roles** | first beat after Nib has left pillar E to the right | Until then pit F grows spikes as every pit and pillar F is bare. From this beat on **pit F never grows spikes, and pillar F (823–871) grows three** instead. Same clock | 3 of 3: 49.67 (Nib on pillar F, killed), 76.81 and 120.73 (Nib in pit F, safe). The beats before, Nib on pillar E (47.27, 74.40, 118.33): pit F spiked. Kept for all later beats, 6 in a11 |
| **R27-4-5** | **Pillar G rises in pit G** (help) | timer: ≈ **0.5 s** after the beat of R27-4-4 | 949–994 rises from 480 to 431 in ≈ 0.1 s. Splits the 192-px pit G into 78 and 69. Never spiked; stays | complete 50.34 (Nib already dead, so not his position), 77.43, 121.30 |
| **R27-4-6** | **Hole before the door** | Nib's centre passes **≈ 1105–1113** going right, leaving pillar H | The pit floor below 1209–1257 opens: hole starts at 1209 and widens to the right at ≈ 290 px/s, full **48 px** after ≈ 0.17 s. Open to the bottom of the screen. Stays open | one attempt: 131.678 closed, 131.712 5 px, 131.878 full |

**Controls: normal, no swap.** 620 windows of seven frames with one direction button lit: Nib moved the way of the button in all 620. The shakes of R27-4-2 change nothing in the controls, although
they look like what the owner describes in S5. Walk **244 px/s**, jump **57 px**, up and down ≈ 0.45–0.5 s, ≈ 109 px long. Pits A–D before the slide (≥ 142) cannot be cleared in one jump: you have to land in them.
Screen edges were never reached (Nib 209–1423).

### Attempts (death = first frame in which Nib is broken up)

| Attempt | Nib at spawn | Death | Cause | Buttons at the end |
|---|---|---|---|---|
| a1 | 11.794 | **13.599** | Walked off the ledge into pit A, 0.4 s after the first spikes rose | Left |
| a2 | 16.005 | **24.610** | Jumped for pillar C, it slid away (R27-4-3); stood in pit C, box 703–720, when the spikes rose | Left + Jump, then none |
| a3 | 26.682 | **49.673** | Rested on pillar F (box 849–863), its first spikes (R27-4-4) | Right, then none |
| a4 | 51.344 | **52.915** | Long jump into pit A; spikes rose while he was in the air | Left |
| a5 | 54.218 | **55.589** | Standing in pit A at the first beat (box 1183–1209) | Left, then Right |
| a6 | 58.628 | **79.230** | Waited safely in pit F, then jumped on pillar F and was there at the next beat | Right + Jump, then none |
| a7 | 81.370 | **82.739** | In pit A against the right wall at the first beat | Right, then none |
| a8 | 84.643 | **86.984** | Got out of pit A in time, then stepped back off the ledge onto the raised spikes | Left |
| a9 | 89.154 | **91.225** | Stepped off the ledge onto raised spikes | Left |
| a10 | 92.664 | **101.268** | As a2: pillar C slid away, stood in pit C beside it (box 706–720) | Left + Jump, then none |
| a11 | 102.539 | **cleared 134.218** | | Right |

By place: pit A 6, pit C after the slide 2, pillar F 2. Pits B, D, E, G, H: none. Respawn 1.3–3.0 s after the death.

### Solution (owner, a11): one pit per safe phase, rest on a pillar while the spikes are up

1. Wait on the right ledge; spikes 103.91–104.98. 104.88 walk left, **105.48 jump** in pit A to pillar A (there 105.75).
2. Wait 106.31–107.42. 107.62 left, 108.05 jump out of pit B to pillar B.
3. Wait 108.72–109.79. 110.12 left through pit C; pillar C slides at 110.56. **Keep walking and jump late**: 110.73 from box 706–731. On the slid pillar (634–649) from ≈ 111.0.
4. Wait 111.13–112.26. 112.48 left, 112.78 jump out of pit D, run on to the gap, fall at ≈ 113.98, steer right, land on the lower ledge ≈ 114.6.
5. Wait for the beat at 115.92. 117.36 right, 118.00 jump out of pit E to pillar E (594–609). Wait 118.33–119.40.
6. 119.66 right into pit F; jumped once and turned back instead of landing on pillar F. At **120.73 he stands in pit F: no spikes there.** 121.30 pillar G is up. Wait against pillar F (box 809–823), also through 123.14–124.21.
7. 124.54 jump over pillar F (it is bare for 1.3 s), down into pit G, 125.21 jump to pillar G, there **125.51**, level with the beat at 125.51. Wait two beats, until 129.01.
8. 129.11 right, 129.37 jump to pillar H, there 129.64. Wait 130.34–131.41.
9. 131.71 right into pit H, the hole opens ahead. **132.01 jump from box 1174–1200** over the hole, land on the ledge ≈ 132.31. At the door 132.65; tap Right 134.18, gone **134.218**.

**Tightest margin:** step 7. From the end of one spike phase to the start of the next is 1.33 s: pit F → over pillar F → pit G → pillar G took 0.97 s. He landed on pillar G in the frame of the beat.
From pillar to pillar over a 143-px pit took 0.9–1.0 s (step 1: 0.87 s from pressing Left), so ≈ 0.35 s is left per pit for waiting too long. Going in later than that, or at the sight of the first beat, is fatal.

### Observation versus inference

- **Solid:** R27-4-1 (46 beats), R27-4-2, R27-4-3 (5 of 5), normal controls.
- **Three attempts, agreeing:** R27-4-4, -5 (what happens and when).
- **One attempt:** R27-4-6. Trigger by position is inferred; Right was pressed in the same 33 ms, so a button press cannot be ruled out by this alone.
- **Inference:** R27-4-3 is a position, not a jump: in a3, a6 and a11 the pillar moved while Nib was walking, before he jumped.
- **Inference:** idea of the stage: learn the beat on the upper floor ("pits kill, pillars are safe"), then the beat turns that round once (pit F / pillar F). The shake is the fair warning.

**UNKNOWN**
- Exact trigger of R27-4-4: between centre ≈ 609 (pillar E, not yet) and ≈ 730 (pit F, done). A place, not a beat count: the swap came at beats 10, 8 and 8 of the attempt.
- What happens if Nib goes back to pillar E or pit E after the swap.
- Does anything kill beside spikes and the fall? Nobody touched a sliding pillar, stood on pillar C while it slid or on the spot where pillar G rises.
- Nobody fell through the hole of R27-4-6 (presumably fatal) and nobody tried it without the late jump.
- Can pit D (94 wide after the slide) be cleared in one jump? Never tried.
- Where the screen edges stop Nib.

**Proving timestamps (s):** 28.02–28.12 (shake and rise) · 93.6–95.4 (stands still, clock runs) · 24.06–24.61 (pillar C slides, death) · 49.64–49.67 (pillar F kills) ·
120.73–121.30 (pit F safe, pillar F spiked, pillar G rises) · 50.24–50.34 (pillar G rises with Nib dead) · 125.35–125.55 (arrival on pillar G at the beat) · 131.68–131.88 (hole opens) · 134.18–134.25 (door).
Working files: scratch/l27/s4_*.py, s4_*.png, s4_beats.txt, s4_ev*.txt.

---

## S5 (seven gaps, one door; every 1.2 s the picture gives a tiny shake and Left / Right swap; landing on block 5 starts a bomb run) — cleared by the owner (recordings `b05_l23_c13`, `c14`, `c15`)

Owner's play, recorded passively. Window: first standing frame c13 **157.34 s** → Nib gone into the door c15 **32.37 s** (then an ad).
**40 attempts, 39 deaths, 1 clear.** Deaths: 16 at the left screen edge, 20 in gaps, 3 by a bomb. Clearing attempt 8.1 s.
Times are seconds of the named chunk; c14 starts 241.726 s after c13, c15 starts 241.542 s after c14. Every recorded frame was measured (≈ 33 ms apart).
"x" of Nib = centre of his box. Block and door edges are sub-pixel (anti-aliasing), ± 1 px; Nib and bombs ± 3 px.
Recording holes that touch play: c13 169.47–169.77, 179.96–180.23, 185.73–186.03, 201.79–202.12, 234.73–235.04 (about); c14 107.39–107.64; plus the chunk changes.

**Owner's note: confirmed, and the cause is a clock.** Left and Right swap at a small shake and swap back at the next one, for ever.
Nothing the player does drives it: first swap **1.28 s** after Nib appears, then **every 1.20 s**. Jump is never affected.

### Layout at rest

Eight blocks, all tops y **386**, bottoms **483** (97 thick), nothing below; a fall ends off screen (y 720). Nib stands with feet at 383–386.

| Element | x | Width | Gap after it |
|---|---|---|---|
| Block 1 (spawn) | 160–343 | 183 | 343–391 = 48 |
| Block 2 | 391–487 | 96 | 487–534 = 47 |
| Block 3 | 534–631 | 97 | 631–680 = 49 |
| Block 4 | 680–774 | 94 | 774–823 = 49 |
| **Block 5** (bomb trigger) | 823–920 | 97 | 920–967 = 47 |
| Block 6 | 967–1063 | 96 | 1063–1111 = 48 |
| Block 7 | 1111–1207 | 96 | 1207–1254 = 47 |
| Block 8 (door, no bomb falls here) | 1254–1440 | 186 | right screen edge |
| Door | 1303–1351 outer, 1309–1346 inside | y ≈ 334–386 | on block 8 |
| Spawn | Nib x 227 | feet 383 | |

Grid reading: block 2 cells (cell ≈ 48), gap 1 cell. The blocks never move, shrink or break. No spikes, no walls, no ceiling.
The play area ends at x 160 (left) and the **left end kills** (R27-5-5).

```
y 386 |####1####|  |##2##|  |##3##|  |##4##|  |##5##|  |##6##|  |##7##|  |###8###[DOOR]#|
x     160  N    343 391 487 534 631 680 774 823 920 967 1063 1111 1207 1254  1303-1351 1440
bombs        320   415 465  560 609  704 752  849 895  992 1043  1137 1186     none
```

### Rules

| R-ID | Rule / trap | Trigger | Behaviour (measured) | Evidence |
|---|---|---|---|---|
| R27-5-1 | **Left / Right swap** | **timer from spawn** | swap n (0, 1, 2 …) at spawn + **1.284 s** + n × **1.201 s** (fit over 214 shakes, scatter about ± 1–2 frames). Normal for 0–1.28 s, inverted 1.28–2.49, normal 2.49–3.69, inverted 3.69–4.89, normal 4.89–6.09, inverted 6.09–7.29, normal 7.29–8.49 … Goes on as long as the life lasts (seen up to 23 swaps, A11) | Prediction from the clock alone against the lit button: **1963 of 1963** moving samples with one direction button held (≥ 45 ms away from a swap) go the predicted way. 205 of 211 expected shakes seen; the other 6 fall in recording holes or inside bomb shakes |
| R27-5-2 | **The shake is the only sign** | at each swap | whole world (blocks, door, Nib) jitters for **≈ 0.13 s** (4–5 samples, range ≈ 0.07–0.17), offset about **± 3 px** in x and y, random direction per frame. HUD and buttons do not move, change colour or change shape | c13 158.611, 159.813; c14 129.764, 132.169. Right button's edge constant to 0.02 px during shakes |
| R27-5-3 | **The swap acts at once, also on a held button, also in the air** | — | Nib reverses in the same sample in which the shake starts or the next one (≤ ≈ 33 ms) and runs at full speed the other way ≈ 1 sample later. No need to release and press again. No momentum carries him on | 24 swaps under a held button, all followed: e.g. c13 158.65 (first time, Right), c14 60.46, 71.45, 83.95 (Left), 237.94; c15 14.42 |
| R27-5-4 | **Jump unaffected** | — | every Jump press on the ground jumped, in both states; same height. Only presses made when Nib had already walked off an edge did nothing | chunks c13 + c14: 84 of 84 |
| R27-5-5 | **Left screen edge kills** | box edge goes past x 160 | Nib bursts. Standing with the box exactly at 160 (x 167) is safe; one more step left kills | 16 deaths. A3 stood there 0.6 s (c13 169.8–170.34) and died on the next press (Right, inverted) |
| R27-5-6 | **Gaps** | — | 48 wide, deadly only by falling off screen. Easy for one jump (57 px high, ≈ 110 px long), as long as no swap falls inside the flight | 20 deaths |
| R27-5-7 | **Bomb run starts** | **first landing on block 5** (T = first sample with feet on it, x 850–876) | T + **0.43 s** the first bomb enters at the top of the screen, at x 320 | 6 of 6 lives that reached block 5, delay 432–436 ms in the four timed: T = c14 129.229, 151.001, 211.467, 229.278; also c15 14.822, 28.522 |
| R27-5-8 | **13 bombs, a diagonal sweep left → right** | T | round bombs with a flat cap, terrain colour, 34 wide × 48 high. All fall straight down together at a constant **144 px/s**; each is 48 px (0.33 s) higher than the one on its left. Columns x: **320, 415, 465, 560, 609, 704, 752, 849, 895, 992, 1043, 1137, 1186** = one on the right end of block 1, two on each of blocks 2–7, **none on block 8** | 4 runs fitted |
| R27-5-9 | **Impact** | bomb bottom reaches the block top | bomb k (1–13) lands at **T + 2.88 + 0.333 × (k − 1) s**. Blast = growing / crumbling squares, ≈ 110–120 wide × 100 high around the column, gone after ≈ 0.35 s. Screen shakes more strongly (up to ≈ ± 14 px). Blocks stay whole | k = 1: T + 2.87–2.90; k = 13: T + 6.84–6.87 |
| R27-5-10 | **A bomb kills on touch, also in the air, and bursts there** | contact | | A37 c14 217.55 and A38 235.36 (bomb 12), A39 c15 21.22 (bomb 13) |
| R27-5-11 | **Death shake** | any death | ≈ 0.5 s, ± 3–6 px. Not a swap. The swap clock runs on while Nib is dead (shake c14 134.56 fits it) and is **reset by the respawn** | all deaths |

Impact time per block after T: block 2 at 3.2 / 3.5 s, block 3 at 3.9 / 4.2, block 4 at 4.5 / 4.9, block 5 at 5.2 / 5.5, block 6 at 5.9 / 6.2, block 7 at 6.5 / 6.9.

**What does not drive the swap.** Jumps, landings, presses and positions were tested by the clock itself: the same schedule fits lives in which Nib stood still for a second or more, never jumped (A3, A7–A10, A17)
or jumped eleven times (A6, A39). The bombs do not disturb the clock either; their shakes are separate from swaps.

**State at respawn:** always normal, clock at zero. The first 1.28 s are always safe.

**Movement:** walk ≈ 242–246 px/s in both states, jump 57 px, ≈ 0.46 s, as in Part 1. After releasing, Nib slides ≈ 15–20 px before he stands.

### Attempts

Spawn = first standing frame; end = last frame with a whole Nib. "Swaps" = swaps lived through. Presses = begun during that life.

| Attempt | Spawn | End | Life s | Furthest block | Swaps | Left / Right / Jump presses | How it ended |
|---|---|---|---|---|---|---|---|
| A1 | c13 157.34 | c13 163.02 | 5.7 | 1 | 4 | 2 / 4 / 2 | left screen edge; last x 169 |
| A2 | c13 164.89 | c13 166.46 | 1.6 | 1 | 1 | 1 / 1 / 1 | left screen edge; last x 169 |
| A3 | c13 168.30 | c13 170.34 | 2.0 | 1 | 1 | 1 / 1 / 0 | left screen edge; last x 167 |
| A4 | c13 171.98 | c13 189.57 | 17.6 | 1 | 14 | 5 / 16 / 5 | left screen edge; last x 170 |
| A5 | c13 191.61 | c13 196.10 | 4.5 | 2 | 3 | 0 / 4 / 4 | fell in gap 1–2 at x 359; last x 357 |
| A6 | c13 197.47 | c13 209.42 | 11.9 | 1 | 9 | 0 / 12 / 11 | left screen edge; last x 171 |
| A7 | c13 211.10 | c13 212.66 | 1.6 | 1 | 1 | 1 / 1 / 0 | left screen edge; last x 169 |
| A8 | c13 214.33 | c13 215.70 | 1.4 | 1 | 1 | 1 / 1 / 0 | left screen edge; last x 170 |
| A9 | c13 217.81 | c13 218.79 | 1.0 | 1 | 0 | 2 / 0 / 0 | left screen edge; last x 170 |
| A10 | c13 220.16 | c13 225.98 | 5.8 | 1 | 4 | 1 / 3 / 0 | left screen edge; last x 166 |
| A11 | c13 227.55 | c14 14.49 | 28.7 | 2 | 23 | 15 / 7 / 5 | fell in gap 1–2 at x 354; last x 353 |
| A12 | c14 16.42 | c14 27.99 | 11.6 | 2 | 9 | 0 / 7 / 5 | fell in gap 1–2 at x 364; last x 357 |
| A13 | c14 29.93 | c14 32.37 | 2.4 | 2 | 1 | 0 / 3 / 1 | fell in gap 1–2 at x 384; last x 383 |
| A14 | c14 34.38 | c14 38.45 | 4.1 | 3 | 3 | 0 / 2 / 2 | fell in gap 2–3 at x 527; last x 489 |
| A15 | c14 40.69 | c14 57.62 | 16.9 | 3 | 14 | 3 / 8 / 8 | fell in gap 2–3 at x 510; last x 510 |
| A16 | c14 59.15 | c14 60.93 | 1.8 | 1 | 1 | 0 / 1 / 1 | left screen edge; last x 170 |
| A17 | c14 62.33 | c14 68.65 | 6.3 | 2 | 5 | 0 / 6 / 0 | fell in gap 1–2 at x 383; last x 417 |
| A18 | c14 70.18 | c14 72.29 | 2.1 | 2 | 1 | 0 / 1 / 2 | fell in gap 1–2 at x 356; last x 324 |
| A19 | c14 73.96 | c14 76.57 | 2.6 | 3 | 2 | 1 / 1 / 2 | fell in gap 2–3 at x 527; last x 529 |
| A20 | c14 79.07 | c14 89.08 | 10.0 | 4 | 8 | 4 / 4 / 7 | fell in gap 2–3 at x 516; last x 517 |
| A21 | c14 90.89 | c14 98.50 | 7.6 | 3 | 6 | 3 / 1 / 4 | fell in gap 2–3 at x 516; last x 517 |
| A22 | c14 100.01 | c14 104.45 | 4.4 | 3 | 3 | 2 / 2 / 3 | fell in gap 2–3 at x 500; last x 449 |
| A23 | c14 107.03 | c14 107.39 | 0.4 | 1 | 0 | 1 / 0 / 0 | left screen edge; last x 190 |
| A24 | c14 109.41 | c14 112.49 | 3.1 | 2 | 2 | 1 / 2 / 2 | fell in gap 1–2 at x 356; last x 356 |
| A25 | c14 113.99 | c14 119.11 | 5.1 | 3 | 4 | 3 / 2 / 2 | fell in gap 2–3 at x 519; last x 510 |
| A26 | c14 121.71 | c14 122.41 | 0.7 | 1 | 0 | 1 / 0 / 0 | left screen edge; last x 170 |
| A27 | c14 124.88 | c14 133.57 | 8.7 | 5 | 7 | 3 / 4 / 7 | fell in gap 3–4 at x 670; last x 670 |
| A28 | c14 135.06 | c14 135.90 | 0.8 | 1 | 0 | 1 / 0 / 0 | left screen edge; last x 169 |
| A29 | c14 137.80 | c14 144.13 | 6.3 | 4 | 5 | 2 / 3 / 5 | fell in gap 2–3 at x 500; last x 503 |
| A30 | c14 145.54 | c14 154.51 | 9.0 | 5 | 7 | 1 / 5 / 6 | fell in gap 4–5 at x 814; last x 734 |
| A31 | c14 155.91 | c14 158.18 | 2.3 | 1 | 1 | 0 / 2 / 2 | left screen edge; last x 170 |
| A32 | c14 159.65 | c14 162.16 | 2.5 | 2 | 2 | 0 / 2 / 2 | fell in gap 1–2 at x 356; last x 327 |
| A33 | c14 163.63 | c14 170.72 | 7.1 | 4 | 5 | 2 / 4 / 6 | fell in gap 1–2 at x 356; last x 324 |
| A34 | c14 172.12 | c14 173.82 | 1.7 | 1 | 1 | 1 / 1 / 1 | left screen edge; last x 171 |
| A35 | c14 175.53 | c14 184.06 | 8.5 | 2 | 7 | 1 / 3 / 4 | left screen edge; last x 167 |
| A36 | c14 185.90 | c14 192.59 | 6.7 | 2 | 5 | 0 / 5 / 5 | fell in gap 1–2 at x 356; last x 356 |
| A37 | c14 193.96 | c14 217.52 | 23.6 | 7 | 19 | 1 / 8 / 9 | bomb in the air; last x 1141 |
| A38 | c14 218.95 | c14 235.33 | 16.4 | 7 | 13 | 1 / 8 / 7 | bomb in the air; last x 1136 |
| A39 | c14 236.67 | c15 21.19 | 26.1 | 7 | 21 | 1 / 15 / 11 | bomb in the air; last x 1169 |
| A40 | c15 24.25 | c15 32.37 | 8.1 | 8 | 6 | 3 / 4 / 7 | **cleared**; last x 1307 |

A11 runs across c13 → c14 and A39 across c14 → c15. "Last x" is off the gap in some falls because Nib drifted below the blocks.
Pattern: A1–A10 the owner finds out about the swap on block 1 (nine of ten die at the left edge, five by pressing Right while inverted, four by Left while normal); A11–A36 he learns to cross; A37–A39 he waits too long on blocks 5–7 and
the bombs catch him; A40 goes through without long waits. In at least seven deaths the swap came under a held button, in or just before a jump (A12, A14, A18, A30, A36 in gaps; A16, A34 at the edge).

### Solution (owner, A40, c15; s after spawn in brackets)

| Time | State | Action |
|---|---|---|
| 24.71 (0.47) | normal | Right, 24.95 jump gap 1–2, land on block 2 (x ≈ 419), release **25.48**, 0.05 s before the swap |
| 25.82 (1.57) | inverted | **Left**, 25.99 jump gap 2–3, land on block 3 ≈ 26.42, stand x 581 |
| 26.89 (2.64) | normal | Right, 27.06 jump gap 3–4, land on block 4 ≈ 27.45, stand x 719 |
| 27.92 (3.68) | swap at 27.93 | **Left** pressed on the beat, 28.09 jump gap 4–5, land on **block 5 at 28.52 = T** |
| 29.16 (4.91) | normal | Right, 29.20 jump gap 5–6, land on block 6 ≈ 29.66, stand x 984–993 and wait for the swap |
| 30.49 (6.25) | inverted | **Left**, 30.63 jump gap 6–7, land on block 7 ≈ 31.06, stand x 1124 |
| 31.60 (7.35) | normal | Right, 31.76 jump gap 7–8, land ≈ 32.23, slides into the door: gone after **32.37** (8.12) |

Rhythm: exactly one block per beat: wait for the shake, press, jump, land, let go. He used the mirrored button every second block.
**Margin against the bombs:** he left block 7 at T + 3.2 s; bombs 12 and 13 land there at T + 6.5 and 6.9 s. So about 3 s (two to three beats) to spare. One jump per beat from block 5 needs about 3.7 s.
A37–A39 were still on block 7 at T + 6.0–6.4 s.

### Observation versus inference

- **Solid:** the clock, the swap, its effect on held buttons, the bomb columns, speed and times.
- **Inference:** the bomb trigger is the first touch of block 5's top. All six arrived by a jump from block 4; a low trigger zone above the block would look the same. The timing fits the landing (delay spread 4 ms) better than any x position (spread ≈ 30 px in flight).
- **Inference:** purpose of the bombs: they forbid waiting. Without them a player could cross at one block per normal window. They come from behind, so they only push.
- **Inference:** design values are probably 1.2 s per swap, 13 bombs at 0.33 s.

**UNKNOWN**
- Does the blast of a bomb on the ground kill, and how far? All three bomb deaths were direct hits in the air.
- Is there a second sign of the swap, such as a sound? The recording has no sound.
- Does the right screen edge kill? Nobody went there.
- Can the bombs be started twice? After T nobody went back and landed on block 5 again in a way that would show it.
- What both direction buttons held together do in the inverted state.
- S1–S4 were not checked for this effect here.

### Timestamps for the lead to check

1. **c13 158.58–158.75**: first swap: Right lit, Nib turns from right to left as the picture twitches.
2. **c13 159.51–159.65**: Left lit, Nib walks right. Then swap back 159.81, and 160.38: Right lit, walks right.
3. **c14 60.39–60.56**: Right held in a jump, Nib reverses in the air at the shake.
4. **c14 237.87–238.00**: the same again, A39's first swap.
5. **c13 170.27–170.41**: standing at the left edge, Right pressed, dead.
6. **c14 211.43–211.97**: landing on block 5, first bomb enters at top left 0.43 s later.
7. **c14 217.48–217.62**: jump into bomb 12, it bursts in the air.
8. **c15 24.25–32.40**: the whole winning run.
