# Batch 02 strategy review (Level 006–010), 2026-12-15

This is a re-review of the Batch 02 Research Gate output
([BATCH_02_RESEARCH_REPORT.md](BATCH_02_RESEARCH_REPORT.md)) against the new mandatory strategy,
**Reference-first, Additive Difficulty Upgrade** ([GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md)).

What this document covers:
- every reference trap in the 25 stages, with an ID (the R-IDs below), written as logic only, with no coordinates;
- a verdict on each old upgrade proposal (report §5);
- the corrections needed before the Design Gate;
- the UNKNOWN items and the engine gaps.

**Batch 02 design and implementation have not started**, and they wait for the user's confirmation. The research
itself (25/25 stages cleared, report §1, [field notes](research/batch02_field_notes.md),
[attempts log](research/batch02_attempts.jsonl)) is reused as it is. Only the items listed in §5 need more
verification.

## 1. Verdict in one paragraph

**None of the 25 old proposals can enter the Design Gate.** Report §5 calls itself "directions" that "keep the
reference stage's core idea" with "our own route and trap chain". In practice every direction keeps the theme
but replaces the reference stage's trap sequence with a new puzzle. Most of them also add hints (rail marks,
outlines, grooves, footprints, pulses, exit markers), and the proposed curve (D3–D4) is below several
reference stages (L6 S3/S4, L7 S2/S4/S5, L8 S2/S4/S5 are D5; L9 S2 is D6). The Batch 02 design restarts from
the R-ID inventory in §3: all R-IDs retained, then ADDED traps.

## 2. Old Batch 02 rules that are now void

| Old rule (where) | Problem under the new strategy | Correction |
|---|---|---|
| "Keep the core idea, own route and trap chain" (report §5 intro, handoff "Rules in force") | Allows dropping and reordering reference traps | Keep every R-ID in order; only layout and expression are ours |
| "Compare at least two independent differences per stage … including trap order" (report §5 "Reuse and fixture scope") | Forces a change of trap order | Removed. Difference comes from our layout and the ADDED traps |
| "Troll first, fair second": a tell as it fires plus a memory mark (report §3, §5) | Memory marks and added tells are hints (HINT-01) | Removed |
| Teleport exit markers after first use (report §3, decision 4) | A hint the reference does not have; the reference's exits are invisible | Exits stay invisible as in the reference |
| A cue on Nib before a timed state ends (report §3) | Removes L9 S2's core surprise (the uncued revert) | Removed; the revert stays uncued |
| ≥ 14 f for every required action (report §6, decision 2) | Can lengthen the reference's reaction windows | Windows equal the reference or tighter, and not below the tier floors of DIFFICULTY_SYSTEM |
| "At most 3 repeats of the same beat"; the risky beat within ≈ 4 s, or a skippable setup (report §3) | Would cut L8 S4 (six approaches), L6 S3 (five layers) and L6 S4 (the slow rebuild) | The reference's repeats and setups are retained |
| Curve A: D3–D4 with one D5 (report §6, decision 2) | Below the reference on 9 stages | Each stage ≥ its reference stage's tier; World 01 target for 006–010 is D4–D6 (DIFFICULTY_SYSTEM) |
| "At most one tier between neighbouring stages" (report §3, §6) | Already removed in R1.3 | Removed |
| Level 009 could "need a replacement theme" without `body_rule` (report §5, decision 3) | Would drop all of L9's mechanics | `body_rule` must be built; replacing the theme is not allowed |
| `Move-while-moving` zone (decision 5) | Serves our re-invented 010 s03, not a reference mechanic | Not needed unless the Design Gate proves a reference use |

## 3. Reference trap inventory and old-proposal verdicts

Notes on reading this section:
- R-IDs list the reference challenges in order. Timings are approximate: they come from captures at 4–60 fps,
  and the design must make them equivalent under P-S2, not copy them.
- `UNK` marks an item that is inferred or unverified (§5).
- The tier given is the report's estimate for the reference stage; ours must be at least that.
- Old-proposal problem tags:
  - **REINVENT**: takes only the theme or general idea;
  - **DROP**: removes reference traps;
  - **EASIER**: a simpler mechanic or a lower tier;
  - **HINT**: adds a marker, outline, rail or cue.

### Level 006 ← L6 "platforms with a schedule" · Moving Platforms

**S1 Ferry (ref D2)**
- R1: three side-by-side blocks carry Nib toward the door ledge.
- R2: the left block drops at ≈ 2.0 s.
- R3: the right block drops at ≈ 4.0 s.
- R4: the middle block docks at the ledge at ≈ 6.6 s.
- The choice of block is blind on the first try.

Old proposal "Express ferry / return shuttle": **REINVENT, DROP** (no three-block choice, no timed drops), **HINT** (rail).
Correction: rebuild R1–R4 in order, then add.

**S2 Scroll (ref D4)**
- R1: the first input starts a row of floating blocks scrolling toward a wall, where they wrap into it.
- R2: Nib keeps no platform speed in the air.
- R3: riding past a position line reverses the row for good, and the blocks widen. `UNK`: the trigger is inferred as a position line.
- R4: the door ledge is reached by jumping from a block edge.

Old proposal "Turnaround" (a switch, rail arrows): **REINVENT, HINT, EASIER** (proposed at D3).
Correction: R1–R4.
Engine needs:
- a start-on-first-input trigger;
- a check of how carry velocity behaves in the air (R2).

**S3 Stack (ref D5)**
- R1: landing on a floating block in a shaft is the trigger (a position sensor).
- R2: wall blocks slide in at Nib's feet from alternating sides, ≈ 1.25 s apart, building a pillar of 5 layers.
- R3: a block that arrives while Nib is in its path shoves Nib off.
- R4: from the top of the pillar, walk to its edge and jump to the ledge.

Old proposal "Bricklayer" (two competing builders, socket outline): **REINVENT, DROP** (no 5-layer timed build), **HINT, EASIER** (D4).
Correction: R1–R4.

**S4 Rebuild (ref D5)**
- R1: the first input makes a bridge of 5 small blocks vanish.
- R2: block 1 returns when Nib nears the edge.
- R3: the rest rebuild one at a time while the first ones vanish behind Nib.
- R4: hop, never walk, from block to block; wait on block 4 for block 5.

Old proposal "Still Bridge" (a rest point releases a replacement stone): **REINVENT, HINT** (outline), **EASIER**.
Correction: R1–R4.

**S5 Riser (ref D4)**
- R1: climbing the staircase starts a bottom-up collapse that cannot be outrun.
- R2: one middle step rises to ledge height when stood on, while the others drop.
- R3: the top step crumbles on touch.
- R4: from the riser, walk to its edge and jump to the ledge.

Old proposal "Counterweight" (a sinking weight raises a dock, paired rail marks): **REINVENT, HINT**.
Correction: R1–R4.

### Level 007 ← L7 "springs lie" · Springs

**S1 Spawners (ref D3)**
- R1: the shelf spring's bounce spawns shelf spikes.
- R2–R3: two floor springs each spawn trailing floor spikes, which the bounce clears.
- R4: the third spring spawns ceiling spikes, so the player must jump over it.

Old proposal "Echo": **DROP** (one spike wake instead of R1–R4), **HINT** (spike scar).
Correction: R1–R4.

**S2 Bait pit (ref D5)**
- R1: three pits; pits 1 and 3 have springs.
- R2: pit 2 has no spring, and its spikes retract (bait).
- R3: flying over pit 3 extends its spikes.
- R4: bouncing in pit 3 and leaving it raises a block with a spring at its edge.
- R5: jump up beside that block and land on its far end for a high bounce.

Old proposal "Relay" (call a high spring down): **REINVENT, DROP, EASIER** (D3).
Correction: R1–R5.

**S3 Runaway spring (ref D3)**
- R1: the spring on a pillar slides away after first contact.
- R2: after ≈ 3 s the spring detaches and floats.
- R3: ride it with steering taps and bounce to the far ledge.

Old proposal "Runaway" (a fork, split trail): **partial**. It keeps the detach but adds a choice and a **HINT**.
Correction: R1–R3 as they are.

**S4 Shaft (ref D5)**
- R1: the shaft spring dodges sideways while Nib falls.
- R2: chained bounces under an overhang.
- R3: ceiling spikes appear over a tall block.
- R4: a spring pops up past the tall block, so jump over it.
- R5: drop down the far shaft and walk back to the door.

Old proposal "Dodger" (a feint parks the pad, groove): **REINVENT, DROP** (R2–R5), **HINT, EASIER**.
Correction: R1–R5.

**S5 Shifting row (ref D5)**
- R1: four springs over an open pit.
- R2: the row shifts just before each contact, in a fixed pattern that ends with the last spring beside the ledge.
- R3: after the third contact, hold toward the ledge.

Old proposal "Chorus" (line up answering pads, ticks): **REINVENT, HINT, EASIER** (D4).
Correction: R1–R3.

### Level 008 ← L8 "the tile sends you" · Teleport Tiles

The reference rule in every stage:
- touch a tile → Nib dissolves for ≈ 0.8 s → drops in from an invisible exit anchor;
- exits are never next to another tile;
- used tiles often vanish.

**S1 First jumps (ref D3)**
- R1: two pits too wide to jump.
- R2: tile 1 drops Nib past pit 1.
- R3: tile 2 drops Nib over pit 2's spikes, and a narrow shaft holding tile 3 opens during the fall.
- R4: steer into the shaft; tile 3 drops Nib beside the door.

Old proposal "Return Ticket" (a foothold appears, a flash links the stone and exit): **REINVENT, HINT**.
Correction: R1–R4.

**S2 Drifter (ref D5)**
- R1: there is no floor, so a fall kills.
- R2: a low ceiling blocks jumps, and a narrow slot cannot be jumped through.
- R3: tile 1 drifts, and its exit drifts with it.
- R4: tile 2, under the slot, falls away (a trap).
- R5: wait ≈ 4.6 s, then drop through the slot as tile 1 passes under it.
- R6: tile 3 dodges to the wall when approached; meet it there.

Old proposal "Drifter" (park the destination with a counterweight, marked destination): **DROP** (R4–R6), **HINT** (mark).
Correction: R1–R6. The low ceiling is a reference constraint; keep it, on our own layout.

**S3 Compartments (ref D4)**
- R1: the tile next to spawn is bait and drops Nib into a sealed column.
- R2: walking on retracts the corridor ceiling, so the player climbs to the upper corridor.
- R3: a pit opens above the bait tile, so jump it.
- R4: one tile retreats.
- R5: one tile dodges to a wall; meet it there.

Old proposal "Backtrack" (a loop shortcut, a groove): **REINVENT, HINT**.
Correction: R1–R5.

**S4 Push-back (ref D5)**
- R1: a tile at body height that cannot be jumped.
- R2: each touch sends Nib back, steps the tile on, and drops one floor chunk.
- R3: on the sixth approach the floor collapses, one chunk comes to rest low, and a tile spawns beside it.
- R4: steer onto the chunk and walk into the new tile.

Old proposal "Push-back" (a weight and an alternate exit, impact outline): **DROP** (the six-approach destruction), **HINT, EASIER**.
Correction: R1–R4, including all six approaches.

**S5 Hunter (ref D5)**
- R1: an open pit.
- R2: two floating blocks just under the ceiling, so the player cannot jump.
- R3: a floating bait tile moves above whichever row tile Nib heads for, in a scripted order, and drops Nib to death. `UNK`: whether it is scripted or reactive.
- R4: a fixed sequence of five tiles avoids the hunter.

Old proposal "Hunter" (lure the tile to a spare track, rail): **REINVENT, HINT, EASIER**.
Correction: R1–R4.

### Level 009 ← L9 "your body changes size" · Size Domes

The reference rules:
- one-shot domes on floors, ceilings and walls;
- most changes are gradual (they start ≈ 0.6 s after the touch), and some are timed;
- the forms are tall, tiny, tall-and-thin, wide-and-flat, very wide (slow fall) and normal.

**S1 Grow, shrink (ref D3)**
- R1: a floor dome makes Nib grow tall, starting late.
- R2: tall Nib dies on ceiling spikes, so run while still short.
- R3: a ceiling dome shrinks Nib very small, which removes a pit's spikes and lets Nib pass under a column.
- R4: a last floor dome would grow Nib from floor to ceiling into a spike block, so hop it.

Old proposal "Clearance": **REINVENT, HINT** (dome outlines).
Correction: R1–R4.

**S2 Strand (ref D6)**
- R1: grow, then hit a ceiling dome and shrink to tiny.
- R2: the shrink opens a hole by the start and raises a platform across the pit, with gaps at both ends.
- R3: tiny Nib jumps very low, and the far dome cannot be avoided.
- R4: the far dome makes Nib large; cross back over the platform while large.
- R5: an **uncued** timed revert to normal size at ≈ 1.3 s; a normal jump clears the last gap.

Old proposal "Borrowed Time" (a high switch, pulse and rail): **REINVENT, HINT** (a pulse defeats R5), **EASIER** (D4 vs D6).
Correction: R1–R5, with no cue.

**S3 Thin, then wide (ref D4)**
- R1: an upper dome makes Nib tall and thin, so Nib can drop down a narrow shaft.
- R2: on the lower floor a crack opens and widens; jump it early.
- R3: a lower dome makes Nib wide and flat, and wide Nib bridges the gap.
- R4: T-shaped springs on blocks bounce wide Nib up to the door ledge.

Old proposal "Selective Spring" (form-gated spring, a shifting gap): **REINVENT, HINT**.
Correction: R1–R4. `UNK`: the crack's timing (user-recorded, plus one Claude replay).

**S4 Wide climb (ref D4)**
- R1: Nib becomes wide on a pillar.
- R2: small blocks form stairs.
- R3: a dome on the top block makes Nib very wide and slow-falling; Nib drifts to the door shelf and reverts.
- R4: floor spikes on the left punish the first instinct.

Old proposal "Glide": **partial**. It keeps the slow fall but adds a reset dome and a **HINT**.
Correction: R1–R4. `UNK`: the stair trigger details (user-recorded only).

**S5 Size chamber (ref D3)**
- R1: walking toward the door opens a hole and drops Nib into a sealed chamber.
- R2: ceiling domes cycle Nib through wide, very wide, then normal.
- R3: the very-wide form coincides with a second shaft opening in the ceiling.
- R4: a spring appears and launches normal Nib up the shaft to the door.

Old proposal "Size Lock" (choose the dome order, a moving exit, spent outlines): **REINVENT, HINT**.
Correction: R1–R4. `UNK`: the dome-cycle timing (a single recording, rec6).

### Level 010 ← L10 "the door lies" · Door Games (chest node)

**S1 Retreat (ref D4)**
- R1: on approach, the door slides away and floor spikes pop where it stood.
- R2: the same happens a second time.
- R3: jumping toward the door pops spikes where Nib lands.
- R4: the door sinks and reappears by the spawn.
- R5: on the way back, a spike set creeps after Nib.

Old proposal "Shy Door" (a safe detour, a hop trace): **DROP** (R3–R5), **HINT, EASIER** (D3).
Correction: R1–R5.

**S2 Stepping pads (ref D4)**
- R1: a spike field with one pad.
- R2: each landing spawns the next pad further from the door.
- R3: at the end, the real door appears back on the safe floor.
- R4: the pads sink into the spikes within ≈ 2 s, in order, so hop back quickly.

Old proposal "Wrong Bridge" (displaced pads as a shortcut, outlines): **REINVENT, HINT**.
Correction: R1–R4.

**S3 Zigzag (ref D3)**
- R1: a descending zigzag corridor.
- R2: at the bottom, the door slides toward a spike bed as Nib approaches.
- R3: a spike bump pops up in front of Nib; jump it and catch the door.

Old proposal "Patient Door" (`move-while-moving`, motion ticks): **REINVENT** (a new engine mechanic), **HINT**.
Correction: R1–R3, plus additions. This stage has the most room for ADDED traps.

**S4 Decoy (ref D4)**
- R1: a room with no floor.
- R2: a door on a floating stem is a decoy; touching it reveals the real door on a small ledge, and the decoy drops away. `UNK`: whether the trigger is landing or proximity.
- R3: jump to the real door at once.

Old proposal "Decoy" (stay on the weight until the real door hops, a fading stamp): **partial**. It keeps the decoy but changes the timing logic and adds a **HINT**.
Correction: R1–R3 once R2 is verified.

**S5 Puppet door (ref D4)**
- R1: Nib is walled in at one end of a platform.
- R2: the door copies Nib's input (left, right, jump).
- R3: door hazards: a gap at the far edge, a spike bump in the middle, and a pit that opens near Nib.
- R4: steer the door to Nib.

Old proposal "Puppet Door" (two phases, release plate, paired footprints): **partial**. It keeps R2 but adds a re-invented second phase and a **HINT**.
Correction: R1–R4, with ADDED traps on the door's path instead of a new phase.

**Summary:**
- REINVENT: 17 of 25 stages. Each of these also loses the reference sequence.
- DROP without re-invention: 4 more (007 s01, 008 s02, 008 s04, 010 s01). Explicit DROP tags total 8.
- Partial: 4 kept part of the logic (007 s03, 009 s04, 010 s04, 010 s05), and they still need correcting.
- HINT: 25 of 25.
- EASIER: 10 (a lower tier or a simpler mechanic).

## 4. Engine gaps (need approval to build; reuse first)

| Mechanic | Stages | Closest existing | Work needed |
|---|---|---|---|
| Spring as a trap: a bounce event, moving support, dodge, detach, spawning hazards on bounce, a row shift before contact | 007 all; 009 s03, s05 | `interactables/spring.gd` (static), `moving_block`, `hidden_spikes`, `fire_with` | A spring `TrapBase` adapter (`triggered` on bounce), carriage by `moving_block`, detach. Medium |
| Teleporter tile: dissolve, invisible exit anchor (fixed or moving), drifting or dodging tile, bait tile, one-shot vanish | 008 all | none (`moving_block` for drift and dodge) | A new `teleporter` component. **No exit markers.** Medium |
| Body rule: tall, tiny, thin, wide, very wide with slow fall, a timed revert, gradual growth, hurtbox and collision in sync | 009 all | none | A new `body_rule`, the largest item. Required: replacing the theme is not allowed |
| Puppet door: the door body copies Nib's input, with its own collision and hazards | 010 s05 | `moving_exit` (anchor hops) | A new door actor. Medium to large |
| Start-on-first-input trigger | 006 s02, s04 | zones (`zone_require`) | Small: a stage-level "first input" event for `fire_with` |
| No platform velocity kept in the air | 006 s02 (and maybe every carrier) | `moving_block` carry (engine platform velocity) | **Verify** our behaviour first, then add a per-stage carry rule if needed. Global physics stays unchanged |
| A door that slides or sinks and reappears, triggered by approach | 010 s01, s03 | `moving_exit` (zone per hop) | Probably existing; verify "sinks" and "reappears" |
| Pads that spawn in sequence and then sink | 010 s02 | `hidden_platform` (reveal, then MOVE or VANISH), chains | Probably existing |
| A stacking pillar, with blocks shoving Nib | 006 s03 | `moving_block` (push, `start_hidden`), chains | Probably existing; verify that the push does not crush |
| A bridge that rebuilds and vanishes in sequence | 006 s04 | `disappearing_platform`, `hidden_platform`, chains | Probably existing |
| A riser step plus a collapse that cannot be outrun | 006 s05 | `moving_block`, `collapse_wave` | Existing |

## 5. UNKNOWN items (to verify before the Design Gate)

The original captures (≈ 1.9 GB) are not in the repository. The reference save on the OPPO has L1–L10
completed, so the items below can be re-verified by replaying those stages, following the reference play rules
in the handoff.

| Stage | Item | Why it is unknown |
|---|---|---|
| L6 S2 | The reversal trigger: a position line, or something else | Inferred from position |
| L8 S5 | Whether the hunter follows a scripted order or reacts to Nib | Scripted order inferred from 6 tries |
| L8 S1–S5 | The exit-anchor positions and whether exits move | Inferred, except S2 |
| L9 S3 | The crack's start time and widening speed | User recording plus one replay |
| L9 S4 | The stair-block trigger and the timing of the very-wide drift | User recording only |
| L9 S5 | The dome-cycle timing and the shaft-opening sync; first-clear deaths | One recording (rec6) |
| L10 S1 | First-clear deaths | The user's first clear was not recorded |
| L10 S4 | Whether the decoy trigger is landing or proximity | Not resolvable at the recording scale |
| All | Exact timings | Captures at 4–60 fps; the values are approximate |

## 6. Corrections to make before the Batch 02 Design Gate

1. Treat report §3, §5 and §6 and decisions 2, 4 and 5 as superseded (§2 above).
2. Verify the UNKNOWN items in §5. Until then, each stays `UNKNOWN` in its mapping table and cannot be counted as retained.
3. Get the user's approval for the engine work in §4. `body_rule`, `teleporter`, the spring adapter and the puppet door are required to retain L7–L10.
4. Fill in a mapping table per stage ([templates/STAGE_TRAP_MAPPING_TEMPLATE.md](templates/STAGE_TRAP_MAPPING_TEMPLATE.md)), using the R-IDs in §3, then ADDED traps.
5. Tiers: each stage at least its reference tier (L6 2/4/5/5/4, L7 3/5/3/5/5, L8 3/5/4/5/5, L9 3/6/4/4/3, L10 4/4/3/4/4), inside the World 01 target D4–D6.
6. Decisions still open from report §7:
   - decision 1 (themes): now fixed by the user;
   - decision 6 (flip lines): not relevant, because L6–L10 have no control flips and W01-002 stays open;
   - decision 7 (the user-cleared stages): treated as accepted, since the user asked to reuse the research.
