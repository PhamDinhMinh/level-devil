# Batch 04 handoff: Level 016–020 (Phase 4.4, completes World 01)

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
| Research | **report submitted 2026-12-18, waiting for the owner**: 25/25 stages cleared (L16–L19 Claude, L20 owner), measured notes, inventory, engine gaps, additive proposal, UNKNOWN, decisions D1–D7 | [BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md), `research/batch04_l16…l20_measured.md`, field notes, captures |
| Design | not started (after the Research Gate) | mapping tables, Pencil board, exports |
| Implementation | not started (after the Design Gate) | commits, suite 27 |
| Gameplay Review | – | OPPO session, perf, comparison |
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

**2026-12-18 (home Mac), Research Gate submitted.** Branch `feat/world-01-batch-04`; nothing merged to `main`.

- Reference L16–L20 played: L16–L19 by Claude (bot on the OPPO, owner's instruction), L20 by the owner with a
  passive recording. All 25 stages cleared genuinely; no Skip Stage, rewarded ad or purchase. Incidents (L18 S3,
  L20 S1) handled by real replays: report §10.
- Docs: `research/batch04_l16…l20_measured.md`, field notes, captures inventory, attempt log,
  [BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md).
- Captures in `~/qaplay-runs/batch04/` (≈ 1.3 GB, gz only; not in git). Mac disk ≈ 14 GB free. Batch 03 data
  untouched.
- Reference save: the Part 2 map shows doors 1–4 done, ▼ on door 5 (L21); map counter 692 before the owner's S1
  replay.
- **Next**: the owner reviews the report and decides D1–D7. Then the Design Gate: specs `tools/levels/batch04/`,
  Pencil board, engine plans (`BallBody`, `PushBlock`, `RotatingBody`), reference probes for the UNKNOWNs a spec needs.
  No gameplay before the Design Gate.

### Pending owner decisions (report §9; the owner reviews them at home)

| # | Decision | Claude's proposal |
|---|---|---|
| D1 | Mapping: our 016 = reference Part 1 boss door (L16); our 017–020 = Part 2 map doors 1–4 (no number on screen) | accept the map order |
| D2 | Approve the Research Gate with the 69 UNKNOWNs open (report §8; probed on the reference only when a spec needs one) | approve |
| D3 | Engine work first: `BallBody` (L), `PushBlock` (M + M), `RotatingBody` (L), `SawBlade` `ride` (M), small extensions | build first, one per checkpoint, behind feasibility probes |
| D4 | L16 S3 bomb looks exactly like the pickups (VTC) | keep the reference look as a recorded VTC exception, or one shared "unknown dot" look |
| D5 | Killing screen edges with no wall drawn (L20 S2, S3), bottomless pits (L20 S4, S5) | keep (reference-first) |
| D6 | Tiers: L16 and L20 at D5, L17–L19 at D4–D5 | confirm after the first playable build |
| D7 | The 25 additive A-IDs (report §7) as the Design Gate input | approve the list; tune in the specs |

Nothing of Phase 4.4 after the Research Gate has started: no engine component, no spec, no Pencil board, no merge.

### Resume on another machine (home)

1. `git fetch && git checkout feat/world-01-batch-04 && git pull` (latest commit: see `git log -1`).
2. Captures (only needed to re-measure; every number is already in `docs/research/batch04_l16…l20_measured.md`):
   copy `batch04_research_2026-12-18.tar` and its `.sha256` from the office Mac `~/qaplay-runs/transfer/` by USB disk
   or local network (never a cloud or GitHub), check with `shasum -a 256 -c batch04_research_2026-12-18.tar.sha256`,
   then `mkdir -p ~/qaplay-runs && tar -xf batch04_research_2026-12-18.tar -C ~/qaplay-runs` (gives
   `~/qaplay-runs/batch04/`). Tools: `tools/research/README.md` ("Batch 04 additions").
3. Read this file §9, then [BATCH_04_RESEARCH_REPORT.md](BATCH_04_RESEARCH_REPORT.md) §1, §9, then
   [SESSION_CONTINUITY_NOTES.md](SESSION_CONTINUITY_NOTES.md).
4. Wait for the owner's D1–D7. Then the Design Gate (specs `tools/levels/batch04/l016.py … l020.py`, Pencil board,
   engine plans). Phone work (reference probes) needs the OPPO on adb; the reference save is on the Part 2 map with
   doors 1–4 done.
