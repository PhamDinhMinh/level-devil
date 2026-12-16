# Batch 3 field notes (reference L11–L15), 2026-12-16

Device: OPPO CPH1933, reference app `com.unept.leveldevil` (map death counter 320 at the start). Screen px
(1600 × 720, play area x 160–1440). Attempts: `docs/research/batch03_attempts.jsonl`. New tool: QaPlay `sync`
(closed loop on a pixel colour in a screen row) so a script reacts to a moving hazard like a player.

## L11 (sand / brown) — saw blades

> **Superseded by the measured notes [batch03_l11_measured.md](batch03_l11_measured.md)** (frame tracking,
> 2026-12-16). The first reading below is kept as the field log; where they differ, the measured notes win
> (e.g. no distance-based "breathing" in S3, S4 shaft saws swap walls, S5 deaths were falls).

### S1 · 7 attempts / 6 deaths · Claude
Flat floor from wall to wall, door at the right end, one small floor saw (half disc ≈ 45 px wide).
- R1 The saw patrols the floor by itself, from the start and without input: left edge ≈ x 520 ↔ 1000, ≈ 230 px/s
  (screen), slower than Nib's run (Nib ≈ 1.5× faster). It does not reset on a death (keeps its phase).
- R2 Once Nib jumps over it, the saw turns and follows him; ≈ 0.6 s later it grows ≈ 2× (≈ 95 px wide, ≈ 50 px tall)
  and speeds up to ≈ 1.7× Nib's run. Running for the door loses by ≈ 50 px (a5).
- R3 Answer: when the big saw is ≈ 60 px behind, jump BACK over it (left + jump); it rolls on out through the right
  wall and does not come back; then walk to the door.
- Deaths: landing on the small saw twice (jump too early, its speed is deceptive), caught at the door, a straight-up
  jump onto the big saw (it grows under you if you wait next to it).
- Reading: D3. The lie is "jumping the saw is the answer": it is only the trigger.

### S2 · 10 attempts / 8 deaths · not cleared by Claude (stage-help rule: owner asked to play)
Floor x ≈ 296–1304 with a pit at each end, door at x ≈ 1280, one small floor saw.
- R1 The saw patrols: left edge ≈ x 570 ↔ 705, ≈ 215 px/s.
- R2 Jumped over, it turns and chases, faster than Nib; it does not grow at this point.
- R3 Jumped back over, it grows GIANT by the door (≈ 170 px tall, not jumpable), rolls left, then shrinks and vanishes
  near the far left end. Survived by retreating left (a5, a8, a10). With the same script it once did not grow and
  hit Nib while he retreated (a9): the result varies with timing by a few frames.
- R4 A second saw pops up from the floor just before the door (≈ x 1150–1195) as Nib approaches, and then stays at
  the door. A jump from x 1040 (a8) or x 1082 (a10) lands on it. The way past is still unknown.
- Cleared by the OWNER after Claude's 10 failed tries (14:40), and again in the owner replay (recording owner_rec1
  210–217 s). The owner's line: jump the saw while it rolls TOWARD Nib (it then keeps patrolling, no chase, no
  growth), then run right with short hops; the last hop clears the pop-up spot (x ≈ 1150–1195) and lands at the door.
  Reading: the chase (R2) and the giant (R3) are what you get for jumping it the "wrong" way; R4 kills whoever walks
  the last metres on the floor. D4.

Owner play, recording `owner_rec1` (passive, no input; 300 s, 8311 frames). Deaths on the map counter 334 → 348
over S3–S5 and a full replay of L11. All of S3–S5 cleared by the OWNER.

### S3 · owner · ≈ 4 deaths
Left start ledge, a gap, a long middle platform with a half saw sunk in its middle, a gap, the right ledge with the
door. Under the platform a U corridor joins the two gaps.
- R1 The corridor under the platform is the bait: when Nib walks under the saw it grows down through the platform
  into the corridor and kills him (25.9–26.6 s, 34–35 s).
- R2 The saw "breathes" against Nib: it swells when Nib jumps or is far, and sinks to a small bump when he walks up
  to it on top (37.9 s), so it can be jumped.
- R3 Once he is past, it swells to a GIANT disc (≈ 1/2 of the room, 40.1 s) that fills both gaps and the corridor;
  Nib must already be on the right ledge (he hops the right gap at 40.4 s) and enter the door.
- Reading: D4. The lie: the safe-looking corridor is the trap; the scary saw on top is the way.

### S4 · owner · 1 death seen
An S-shaped corridor: a left shaft down from the start, the bottom corridor right, a ladder of thin ledges up to the
middle corridor (run left), a second ladder up to the top corridor (run right), the right shaft down to the door.
- R1 Two saws crawl on the left shaft wall; dropping in while one passes kills (68.8 s).
- R2 Saws crawl along the corridor surfaces after Nib (floor, wall beside the ladder, ceiling, right shaft wall),
  always a little behind; stopping lets one catch up.
- R3 At the end one rolls along the bottom floor to the door behind Nib; keep moving and walk in.
- Reading: D3, a chase through a maze; the ladders (thin ledges) are where it is tight.

### S5 · owner · ≈ 8 deaths
A big open room: start ledge top-left over a tall block, stepped blocks on the right, the door at the bottom right.
- R1 Saws come out of the top of the left block and of the walls and fly straight across the room, then leave
  through the far wall; others run along the bottom.
- R2 The TOP of a flying saw is safe: Nib stands on it and rides it (107 s, 120 s, 156–159 s); its sides and
  bottom kill.
- R3 Route: ride a saw from the start ledge right, step off onto the right middle block (160 s), drop down and ride
  or hop the bottom saw to the door (163.8 s).
- Reading: D4. The lie: the hazard is also the only platform.

## L12 (salmon) — flight

> **Superseded by the measured notes [batch03_l12_measured.md](batch03_l12_measured.md)** (frame tracking and
> the owner's button presses read from the screen, 2026-12-16). Where they differ, the measured notes win (e.g.
> horizontal motion is automatic and stubs turn Nib around; the S5 door opens through a chain of stub turns).

Owner play, recording `owner_rec2` (passive, no input; 600 s, 15448 frames). All five stages cleared by the OWNER.
The level's verb: Nib FLIES. Each jump press is a flap in the air (he climbs and holds height while tapping and
drifts with left/right); falling out of the room kills. Map death counter 348 → 372 (≈ 24 deaths) for L12.
Sheets are 1–3 s apart, so short events are a reading, not a measurement; to be checked before the specs are written.

### S1 · owner · ≈ 9 deaths, ≈ 170 s (most of it finding the verb)
Only a short ledge at the left and the door ledge at the right; nothing between, no floor.
- R1 The gap is far wider than a jump: walking or jumping off the ledge falls out (the first ≈ 150 s of deaths).
- R2 Flapping across works. The door ledge rises as Nib comes near (≈ 50 px), so a low approach hits its side or
  overshoots; one landing past the door fell off the far side (161–162 s).
- R3 Answer: fly high, come down on the raised ledge, walk in (171–172 s).

### S2 · owner · ≈ 6 deaths
Start on top of a tall pillar at the left; the door is BELOW, on a ledge tucked under the pillar. Three blocks at the
right with stubs on their faces; the stubs move (pistons).
- R1 The door is right under you but not straight down: the pillar foot and a wall stub block it.
- R2 The right blocks punch out sideways as Nib flies past.
- R3 Answer: a loop through the room and back under the pillar to the door (≈ 270 s).

### S3 · owner · ≈ 2 deaths
Spike ceiling and spike floor, start beside the door on a small block, a stub on the left wall.
- R1 The door next to the start does not let you in; its block drops away and leaves the door hanging.
- R2 The spike ceiling and floor close in slowly (≈ 300–308 s), a time limit; staying too long crushes.
- R3 Answer (reading): fly to the left-wall stub (a switch), come back to the door before the spikes meet.

### S4 · owner · ≈ 3 deaths
A comb of pillars hanging from the ceiling and rising from the floor, start ledge left, door ledge right.
- R1 Flying the slalom to the right: when Nib gets there the door JUMPS to the start ledge (342 s).
- R2 Spike teeth grow on the pillar sides on the way back (≈ 356 s).
- R3 Answer: fly the slalom back left to the door, in the middle of the gaps (376 s).

### S5 · owner · ≈ 4 deaths, ≈ 60 s of flight
A big empty room with no floor, start at the bottom left, the door high on the left wall, stubs on both side walls.
- R1 No floor at all: one missed flap is a fall.
- R2 The wall stubs move (pistons / shooters).
- R3 The door stays out of reach for a long flight; cleared at ≈ 530 s. The trigger is NOT understood yet; it needs
  a closer look at the recording (or one more owner play) before the spec.

Note: an ad during this recording opened the Play Store / instant-app page (Paper.io 2) while the owner played; no
install was made from Claude's side (Claude sent no input).
