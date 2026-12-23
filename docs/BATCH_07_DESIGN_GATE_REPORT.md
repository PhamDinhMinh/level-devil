# Batch 07 Design Gate report: Level 031 –

Status 2026-12-23: **proposal for Level 031 and 032, waiting for the owner's approval; nothing is built.**
Owner's order (2026-12-23): follow the reference and make it harder. Strategy and wording: [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §1–§5.
Rooms are our own on the 48 pt module; no reference layout is copied. All numbers of the additions are starting values, to be settled with the probes.

## 1. Level 031: wheels of spiked balls

Research: [batch07_l31_measured.md](research/batch07_l31_measured.md) (rule ids R31-…). Idea of the level: the motion is one plain formula; one step of Nib changes a number in it.

| Stage | RETAINED (all of the reference) | ADDED | Why it is harder |
|---|---|---|---|
| 031·1 | R31-1-1…8: one wheel of 8 balls through three storeys; two balls step inward (A); the wheel turns round (B); it races and the two balls swing out (C) | **A1** a row of teeth rises where he lands on the ground, just after he has landed. **A2** a fourth change close to the door: the racing wheel turns round once more | A1: he cannot stand under the gap and study the wheel. A2: the far ball he has just let pass comes back at him |
| 031·2 | R31-2-1…10: slow ring, shuts round him, travels by the clock along the shelf, down the shaft, to the door; block on the last leg | **A1** a block rises on the shelf as well, on the ring's first leg. **A2** after the block on the ground the ring shrinks once more | A1: a jump inside the moving ring already on the first leg. A2: less room on the way to the door |
| 031·3 | R31-3-1…10: two rings turning against each other; the door leaves its place at the middle and rides on a circle | **A1** at the door's first pass through the floor, door and outer ring turn round. **A2** teeth rise under a Nib who stands still at the edge | A1: the second pass comes the other way, out of the floor. A2: the safe waiting place of the reference is gone |
| 031·4 | R31-4-1…11: two wheels through a thin line, slot, islands; each button lets a wheel fall; ledge, slanted roof | **A1** the balls lying on the first island roll after him. **A2** the middle island sinks shortly after he lands on it | A1: no stop after button 1. A2: he cannot wait there for a good moment for button 2 |
| 031·5 | R31-5-1…9: Nib circles round a ring, Left / Right slide it, the circling turns round once | **A1** a second turning round just before the door. **A2** one ball of the middle row slides to and fro in its gap | A1: the last approach has to be planned again. A2: one crossing depends on time as well as place |

### 1.1 Choices

1. **031·2, block on the last leg.** One life only shows it, so its trigger is UNKNOWN: Nib's place (x ≈ 619) or the clock (T + 9.48 s). Proposal: **the clock**, like everything else
   the ring does. At that moment the ring has not reached the block's place, so it cannot rise under a Nib who is inside the ring.
2. **031·4, falling wheels.** Where the balls come down depends on the moment of the press. This is kept, since the wheel can be watched before the press. Every press moment of one
   turn is to be tried with the probe; the design changes only if some moment cannot be survived.
3. **031·4, lying balls.** Whether they kill in the reference is UNKNOWN (never touched). Proposal: they kill, as every spiked ball does (one look, one meaning).

### 1.2 Engine parts needed (all off by default, frozen levels unchanged)

- **A ring of balls**: number, places, centre, radius and speed; changes of radius, speed, direction and centre by a zone, by another trap or by the clock; balls that let go and fall,
  lie or roll; a door carried on the circle.
- **Orbit control** for Nib (031·5): bound by the first input, Left / Right slide the ring, turning round at a line.
- The rest exists: rising blocks, teeth, sinking floors, buttons, sliding ledge, one-way line. The ball uses the cog look that every lethal peg already has.

## 2. Level 032: the ground opens and falls away

Research: [batch07_l32_measured.md](research/batch07_l32_measured.md) (rule ids R32-…). Idea of the level: pieces of the ground open, hop, sink, rise or wear away, set off by Nib's place;
what looks like help is as often a lie.

| Stage | RETAINED (all of the reference) | ADDED | Why it is harder |
|---|---|---|---|
| 032·1 | R32-1-1…12: shafts open in front of him, the first door is false and kills, so does the second one behind him, the third one in the middle is real | **A1** the piece between the two left shafts, where he waits for the third door, sinks shortly after that door has come. **A2** a fifth shaft opens at the foot of the real door | A1: he cannot stay and look. A2: the reference leaves the last walk unguarded |
| 032·2 | R32-2-1…10: a pit hops under his jump, a second pit, the floor sinks, the last piece is a ferry that wears away, a last pit at the door | **A1** a bullet crosses the ferry on its way. **A2** the ledge before the door gives way soon after he lands | A1: a jump on a moving piece. A2: no rest before the last pit |
| 032·3 | R32-3-1…12: a block stops him on the tile that opens, a block flies up and falls back, a plain shaft, the door goes up on a block with side spikes | **A1** the plain shaft hops one tile on under his jump. **A2** the tile where he waits in front of the side spikes opens after a moment | A1: the one easy place is no longer easy. A2: he has to jump at the door at once |
| 032·4 | R32-4-1…9: a jump that throws him out of the picture, a solid and a painted hanging block, a ceiling that cannot be seen, a crate, a pillar that pushes him, the last shaft is the lift | **A1** the solid hanging block falls shortly after his head has hit it. **A2** one more shaft opens before the door with nothing overhead; it closes by itself like the first one | A1: he has to run on at once. A2: the lesson of the first shaft again, when the door is in reach |
| 032·5 | R32-5-1…9: the staircase wears away, a button behind him brings back half, one pillar jumps up, the last one drops, a block lifts him | **A1** the pillars after the one that jumps up begin to sink slowly once he stands on them. **A2** the lift does not stop at the door's height | A1: no rest on the upper pillars. A2: he has to jump off at the right moment |

### 2.1 Choices

1. **032·1, when the left shafts are armed.** In the reference he walks over their places at the start and nothing opens; what arms them is UNKNOWN. Proposal: they are armed when the second
   door comes up. This fits everything seen.
2. **032·2, running past the ferry.** By calculation a perfect run without a stop could get over the sinking floor before it is gone, and never use the ferry (nobody did it).
   Proposal: close this in our version, since our rules allow no shortcut past the main challenge.
3. **032·5, the pillar that jumps up.** "Nib's place and height" and "his jump off the pillar before it" fit the recording equally well. Proposal: the jump.

### 2.2 Engine parts

Most exist: moving blocks, hidden ceiling, crate, buttons, false door, bullets, jump strength and gravity per stage. To be added, off by default: a pillar that narrows and
grows back around its centre on a button, with him on it; the ferry that wears away at two different speeds.

## 3. Order of work after the approval

Specs in `tools/levels/batch07/`, engine parts with their own tests, bot routes, probes for every take-off (floor of 6 frames) and for ways round a trap, full regression, then the QA app on
the OPPO and the owner's hand play. The cards go in `design/level-devil-030-060.pen`.
