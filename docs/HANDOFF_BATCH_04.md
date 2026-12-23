# Batch 04 handoff: Level 016–020 (Phase 4.4, completes World 01)

> **2026-12-22: G14 is approved by the owner** after the hand play. The owner waived a repeat of the automated OPPO round after that day's fixes. Merged to
> `main` the same day ([closeout](BATCH_04_06_CLOSEOUT_REPORT.md)). Older "open" notes below are history.

**Strategy:**
- Reference-first, Additive Difficulty Upgrade ([GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md));
- Visual Trap Consistency;
- mapping: reference Level N is our Level N, and reference Stage k is our Stage k.

## 1. Scope and themes

| Level | Theme (from the reference, fixed) | Stage 1–5 summary |
|---|---|---|
| 016 | Part 1 map, **large devil door** (last node of Part 1). Dark theme: air orange (204, 117, 70), terrain and traps dark brown (46, 20, 8) | S1 corridor: chasing saw, door-guard saw, ceiling teeth wave, teleport block, door jumps to the start + pit · S2 slab over the void: drop piece, pushers, big shove, gap + pillar, door column splits · S3 dots (pickups, bomb, invisible stairs), heli bouncer, trapdoor, ceiling teleport square + moving teleport square chain · S4 jump = gravity flip with vertical wrap, two circling growing saws, five buttons open a door niche · S5 six tiring buttons, door runs to the start, the devil sweeps, door comes back |
| 017 | Part 2 map "LEVEL DEVIL-er", **door 1** (screen 226, 478). Terrain and balls green (114, 156, 34), air mint (151, 229, 215), grey door; no retry caption | S1 ball follows Nib above a bar, two buttons, door slides in · S2 giant ball drops and bounces in place · S3 seven clock-driven ball pistons (two phase groups) + pit tile · S4 three bouncing balls, pop-up spikes, door bounces away · S5 five bouncing balls as stepping stones over a spike floor |
| 018 | Part 2 **door 2** (325, 420). Terrain (87, 150, 117), air (153, 216, 187), grey door | S1 pillar feet pushed into spike pits + sinking floor · S2 pushable bump, stopper + push-back with a slot, chaser block · S3 low-friction pushable climb, bar that shrinks off its stub · S4 pushable nubs into gaps, spike floor with widening then sinking islands, runaway door, retracting ledge · S5 runaway block down a zig-zag, saw wall through terrain, low corridor, teleport stamp |
| 019 | Part 2 **door 3** (378, 335). Inverted green: terrain dark (64, 138, 69), air light (162, 222, 131), grey door | S1 pit fillers that lift, slide and sink · S2 floor pieces rise into ceiling shafts (stopper, self-opening shaft, floor slides back) · S3 one-shot baitable columns, pusher, falling edge · S4 five shafts: real / trapdoor / saw / big buttons, elevator that does not stop · S5 slow elevator with wall teeth and a saw, sinking block, saw from below, timed niches |
| 020 | Part 2 **door 4** (448, 265), last level of World 01. Terrain (58, 105, 85), air (176, 214, 99) | S1 the left wall swings over the room like a lid and crushes; the right door is fake, the real one is uncovered in the wall's foot · S2 the floor is three planks that turn about their centres (the last one teases, then flips fast); open left edge · S3 hinged plank tilts then slides away, square rocks faster and faster then spins, a stub creeps out of the right ledge · S4 pushable ceiling pillar plugs a gap, three 180° flip panels, a plug falls into the lower floor · S5 no floor, lethal cog pegs, one bar carries Nib round the room (slide, lift, steep hold, slide back), a peg slides along the bar, a peg grows into a big saw |

## 2. Gate status

| Gate | Status | Evidence |
|---|---|---|
| Research | **approved conditionally by the owner (D2), 2026-12-18**; 69 UNKNOWNs triaged | [BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md), [research/batch04_unknown_triage.md](research/batch04_unknown_triage.md) |
| Design | **ready for the owner, G14 open** (2026-12-18) | [BATCH_04_DESIGN_GATE_REPORT.md](BATCH_04_DESIGN_GATE_REPORT.md), board 71, 25 PNGs |
| Implementation | engine and 25 playable drafts exist (allowed by the owner before G14) | commits `66ed66c`…, suites 18, 19, 21, 27, 32 |
| Gameplay Review | automated OPPO pass done 2026-12-19 (all pass); play by hand waits for the owner | [BATCH_04_OPPO_QA_REPORT.md](BATCH_04_OPPO_QA_REPORT.md) |
| Closeout | – | report, push |

Checklists: [GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).

## 3. Reference trap inventory

119 R-IDs (L16 33, L17 11, L18 18, L19 25, L20 32), one line each with links:
[BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md) §5; full trap tables in `research/batch04_lNN_measured.md`.

## 4. UNKNOWN items

69 open items, none blocking the Design Gate: report §8 (owner column: Claude probes the reference when a spec needs
the answer).

## 5. Engine gaps

Report §6 (checked against the code). About 70 % of L16–L19 is reuse (stage data). New components:

| Component | Stages | Size |
|---|---|---|
| `BallBody` (follow-drop, giant drop, clock pistons, free bounce, rideable; a door can ride it) | L17 S1–S5 | L |
| `PushBlock` (Nib-pushed; low friction + creep back; flee; drop into a slot) | L18 S1–S5, L20 S4 | M + M |
| `RotatingBody` (pivot anywhere, angular-velocity schedule, translation legs, carries and crushes) | L20 S1–S5 | L |
| `SawBlade` `ride` option (hazard moving in a platform's frame) | L20 S5 | M |
| Extensions: `HiddenSpikes` sweep, Teleporter block look, HiddenPlatform dot look, `MovingExit` wrap hop, `ControlRule` run scale, `SawBlade` radius during patrol / held step, devil sweep art, cog peg art | L16, L18, L20 | S each (art M) |

## 6. Changes requiring approval

None proposed: every reference trap is kept (report §7). Decisions for the owner are in report §9: D1 level mapping
(Part 1 boss door + Part 2 doors 1–4), D2 gate approval with open UNKNOWNs, D3 engine work first, D4 the bomb that
looks like a pickup (VTC), D5 invisible killing edges, D6 tiers, D7 the additive list.

## 7. Foundations in force (do not change)

- P-S2 physics, the REF camera, the approved scale and the 48 pt module;
- the approved art style for the world;
- the minimal HUD and touch controls;
- the Trap Engine, lazy loading and the save system;
- Visual Trap Consistency, enforced by suite 27.

## 8. Open issues carried over

Backlog items still OPEN from earlier batches, which only the user can accept: W01-001, W01-003, W01-021, W01-022,
W01-024, W01-026 and the Phase 6 store items W01-027 … W01-030 ([WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md));
Batch 03 deferred UNKNOWNs ([BATCH_03.md](BATCH_03.md) D-table).

## 9. State (update at each checkpoint)

**2026-12-22, owner's re-check finished.** All items of the QA report §8.6 are answered: OK; two picture faults of 020·4 were found, fixed and
accepted ([BATCH_04_OPPO_QA_REPORT.md](BATCH_04_OPPO_QA_REPORT.md) §8.8). All 25 stages have been cleared by the owner. **Left: G14.** No merge to `main` yet.

**2026-12-19 (afternoon), owner's Manual QA round 2 applied.** The owner played 20 / 25 stages and reported six items;
all six handled with regression tests that fail on the old code, plus a batch review for the same classes
([BATCH_04_OPPO_QA_REPORT.md](BATCH_04_OPPO_QA_REPORT.md) §8). Engine (`block_visual.gd`, `hidden_spikes.gd`,
`ball_body.gd`) changes pictures only, including the at-rest pictures of frozen 008·1, 009·5, 012·2, 012·4 and the Level
014 wall teeth (gameplay unchanged). Specs: 017·5 lip on landing, 018·1 redesigned (D5), 020·4 PanelB always flips.
Board 71: all 25 cards re-placed and saved through the local Pencil MCP server (`save` writes the file; no Cmd+S
needed), 25 PNGs re-exported. Full regression 519 / 0; OPPO 25 / 25 and 75 / 75 (Level 001–015), 0 deaths, ≥ 56.8 fps.
**Owner re-check list: report §8.6.** Still: G14 open, no merge to `main`.

**2026-12-19, automated OPPO pass done, Manual QA next.** Owner's answers to P1–P3: 016·5 unchanged; 018·3 stub
0.5 s (the bar falls with it); 020·4 niche 88 pt deep, closes in 0.1 s, crushes (D5 kept). Full regression 514 / 0.
OPPO: 25 / 25 and 100 / 100 (Level 001–020) with 0 deaths, 59.3 fps on average, lowest 56.9 (011·1), PSS flat,
restarts identical, clean pause on Home. **Pencil board 71 cards and PNGs of 018·3 and 020·4 are not redrawn yet** (no
Pencil tool in that session). Owner's play found a restart bug in 016·5 (slow walk kept after a death), fixed the same day with a base rule and a new
suite 33 check; regression 515 / 0. Next: the owner plays on (10 stages in the report §7), then G14. Still: no merge to `main`, no
Level 021.


**2026-12-18 (late night), Design Gate ready, offline deep check done.** Branch `feat/world-01-batch-04`; nothing
merged to `main`; G14 not approved; Level 021 not started.

- Done since the Design Gate: engine fixes in `RotatingBody` and `BallBody`, suite 33, 016·5 and 019·1 on the reference
  clock, visual fixes at rest, all 25 cards and PNGs made again, full regression 513 pass / 0 fail / 1 skip on `fdbe55f`.
  Details: [BATCH_04_DESIGN_GATE_REPORT.md](BATCH_04_DESIGN_GATE_REPORT.md) §4.
- QA APK built from `fdbe55f` in `build/` (local only); plan: [BATCH_04_OPPO_CHECKLIST.md](BATCH_04_OPPO_CHECKLIST.md).
- **Waits for the owner**: (1) Cmd+S in Pencil, then the `.pen` is committed on its own; (2) report §2: C1–C10, the
  changed added traps, proposals P1–P3; (3) G14.
- **Not done**: OPPO replay, performance and touch feel.

### Resume

1. `git fetch && git checkout feat/world-01-batch-04 && git pull`.
2. Read the Design Gate report §2, then [SESSION_CONTINUITY_NOTES.md](SESSION_CONTINUITY_NOTES.md).
3. Change a stage: edit `tools/levels/batch04/l0NN.py`, `build_batch01.py N`, `run_tests.sh -- --level=0NN`,
   `pencil_export.py N`, re-place its card on board 71 (recipe in the continuity notes), export the PNG again.
4. After G14: Manual QA on the OPPO, final tiers (D6), closeout as in Batch 03.
5. Captures are only needed to re-measure: `~/qaplay-runs/batch04/` (or the transfer bundle + `.sha256`, by USB or local
   network only).
