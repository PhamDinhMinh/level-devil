# Gameplay Design Rules (Level 006–200)

**Status: mandatory.** Adopted by the user on 2026-12-15, after the Visual Trap Consistency review
(`fede0d9`). This is the rulebook for every stage from Level 006 to Level 200 (1 000 stages), not a
trial for Batch 02. Where another document disagrees, this one wins; §7 lists the rules it replaces.

Related documents:
- [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md): tiers and window floors;
- [LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md): the pipeline;
- [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md): how the reference is researched;
- [templates/](templates/): the stage mapping template, the gate checklists and the batch handoff template.

## 1. Strategy: Reference-first, Additive Difficulty Upgrade

**Formula.** Our stage = **all of the reference stage's trap logic and challenges** + **added traps** + **higher difficulty**.

**Mapping (fixed).**
- Reference Level N is our Level N, and reference Stage k is our Stage k (k = 1…5).
- Never change a level's theme, swap mechanics between stages, or change an agreed mapping.

**Retained, 100 %.** Everything the research identified in the reference stage is kept, behaving the same
under P-S2 physics and our own scale and layout:
- the trap types;
- the starting number of traps;
- the order in which they appear;
- the trigger conditions;
- the behaviour after the trigger;
- the direction of motion;
- the relative speed;
- equivalent timing and reaction time;
- how each trap deceives the player;
- how the traps interact;
- special control mechanics;
- the sequence of challenges;
- the nature and difficulty of each challenge.

**Added.** Extra traps may come before, between or after the reference traps, as long as the core
challenges and their order survive:

```
Reference:  A → B → C → Door
Allowed:    A → B → D → C → E → Door     (A, B, C retained; D, E added)
Forbidden:  A → D → C → Door             (B removed, even though the count is the same)
```

Upgrade patterns to prefer over inventing new mechanics:

| Reference | Our upgrade |
|---|---|
| One collapsing floor | Keep it and add more collapsing sections |
| One surprise spike row | Keep it and add a second or third row |
| One falling block | Keep it and add falling blocks out of step with it |
| One moving wall | Keep it and add traps during the dodge |
| One moving platform | Keep its logic and add spikes or falling traps |
| One lying spring | Keep it and add a challenge at the landing |
| One teleport tile | Keep its logic and add a trap at the arrival point |
| One control flip | Keep it and add a later flip situation |
| One trap before the door | Keep it and add a layer of deception when the player thinks it is safe |

An added trap must add real challenge, not just objects. The aim is more traps, a sensible density,
better trigger rhythm and better combinations of mechanics that already exist.

**Never, on our own initiative:**
- remove a reference trap;
- reduce the number of traps;
- skip a reference challenge;
- replace a reference trap with an easier mechanic;
- simplify a mechanic;
- reorder traps so that the surprise is lost;
- slow a trap down, or lengthen a reaction time, to make it easier;
- add an unnecessary safe resting spot;
- add a shortcut that skips the main challenge;
- add a hint that gives away the answer;
- redesign a whole stage just to differ from the reference.

**UNKNOWN is a state, not a guess.** If a mechanic is not fully researched, verify it, or mark it
`UNKNOWN` in the stage mapping table. A guessed mechanic never counts as retained. If a mechanic cannot be
kept, for a technical or design reason, report it and get the user's approval **before** replacing anything.

## 2. Own expression, never copies

We keep the reference's gameplay logic. We never copy its expression:
- no reference layout, coordinates, room shapes, art, audio, characters or level data;
- our own terrain design on the 48 pt module, our own graphics (World 01: G2 Sunset Mint), Nib, our own sounds and code.

The field notes in `docs/research/` hold measured reference positions and timings. They are research input,
never a source for stage geometry. See [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §6.

## 3. Visual Trap Consistency (mandatory, all 200 levels)

Approved 2026-12-15 ([WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md](WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md)).

1. A hidden trap looks exactly like normal terrain or the normal object it imitates before it fires.
2. No colour, seam, texture, size or shape may give a trap away.
3. A collapsing floor looks like normal floor.
4. A block that falls from the ceiling looks like part of the ceiling.
5. A moving wall looks like a normal wall before it fires.
6. Spikes use one consistent size and shape: up rows 15 pt, ceiling rows 12 pt flush to the surface.
7. After the trigger the trap shows its real state (motion, danger, collision).
8. On death or restart the trap's picture resets exactly.
9. Reuse the existing renderer and components (`BlockVisual` drawn as joined terrain, the terrain kit, the
   official spike art). No trap-only assets unless they are needed.
10. No per-frame redraw unless it is needed: pieces redraw only when they leave or rejoin their rest place.
11. No hints that reveal the answer.
12. **No trap marks before the trigger, in the Player View or in the game (2026-12-15, all 200 levels /
    1,000 stages).** Never use these on a hidden trap before it fires:
    - wavy or zigzag stripes, cracks, dashed lines, odd seams or joins, outlines marking the trap;
    - a different texture or colour, a warning icon, a flicker or wobble that warns;
    - a memory mark after a death.

    This covers collapsing floors, pits about to open, vanishing floors, hidden spikes, falling ceiling
    blocks, moving walls, collapsing stairs, fake doors and every ADDED trap.

    A trap's own delay stays, but it is invisible. Between TRIGGERED and the moment the trap really moves or
    changes its physical state, a hidden trap looks, sounds and collides exactly as at rest:
    - no wobble, shake or twitch (collapsing floor, falling block, nervous floor, hidden platform, moving
      block `shake` step, sliding hazard `twitch`);
    - no cracks, no blink, no colour or alpha change (disappearing platform, vanishing hidden platform);
    - no extra warning sound: the trap's cue and Nib's surprise play when the motion starts, not at the
      trigger.

    The engine enforces this: `GameplayPolicy.pre_motion_tells` is off, and every trap routes its wait
    through `TrapBase._wobble_or_wait`, `_announce_before` and `_announce_after`. A new trap kind with a
    wait reports it in `pre_motion_time()` and uses the same helpers.

    After the trigger the trap shows its real state, with no warning added before it.

    These marks are allowed only in DEV views and DEV notes. On a Pencil board, DEV material belongs in panels
    captioned "DEV VIEW" and never in a Player view.

**Enforced by suite 27** (`tests/suites/test_27_trap_look.gd`). It walks every produced stage (every level
with content in `WorldRegistry`, reference-room stages) and checks:
- the stage at rest is pixel-identical to the same shapes drawn as plain terrain;
- each collapsing floor, half-way between its trigger and its drop, still matches plain terrain;
- every trap with a wait (`trigger_delay` + `pre_motion_time()`), fired alone, keeps the same picture,
  collision and silence at the middle of each wait part;
- one fixture per trap kind waits without a tell and still acts on time after the wait;
- every spike row stands on, or hangs flush from, a surface;
- each stage uses one tooth size;
- the rest look is exact again after every trap fired and the stage reset;
- no piece processes per frame.

A new batch is covered as soon as its `LevelDef` exists. A new art style must give suite 27 its own
painter before its first stage passes the Implementation step.

Intentional, honest objects stay honest. These are designed signals, not tells:
- ink "stone" movers such as a ride platform;
- visible spike rows;
- the motion itself, once the trap really moves (a drop, a slide, a vanish).

## 4. Reuse the Trap Engine

Reuse these first: the trap components, triggers (`TriggerZone`, chains, `fire_with`, `armed_by`, delays),
sequences, `moving_block`, `falling_block`, `collapsing_floor`, `collapse_wave`, `hidden_platform`,
`hidden_spikes`, `sliding_hazard`, `control_rule` and the tested components ([TRAP_CATALOG.md](TRAP_CATALOG.md)).

A new component or mechanic is built only when at least one of these is true:
- the reference has a mechanic the engine cannot reproduce;
- an existing component cannot reproduce the needed behaviour exactly;
- it is truly needed for the upgrade.

There is never a separate trap engine per level. Do not brainstorm several different gameplay variants per
stage: the design is the reference logic plus additions.

## 5. Gameplay standard for every stage from Level 006

- All of the corresponding reference stage's trap logic and challenges are kept (§1).
- More traps and more surprises than the reference, and harder than the reference.
- No reference trap is replaced by an easier one, and no mechanic is simplified.
- No hint that reveals the answer:
  - no memory mark after a death;
  - no automatic button-icon change when controls flip;
  - no exit markers, timer cues or guide lines that the reference does not have.
- No difficulty from physics, collision or input bugs.
- No impossible stage and no softlock.
- No simple exploit or shortcut that skips the main challenge.
- Visual Trap Consistency (§3).
- Unchanged foundations:
  - P-S2 physics and the REF camera;
  - the approved gameplay scale;
  - the minimal HUD and touch controls;
  - the approved art foundation (World 01: G2 Sunset Mint and the decorative brick walls);
  - the Trap Engine, lazy loading and the save system.

  These are not re-researched without a real bug.
- A higher trap count alone does not prove a stage is harder. Verify that the added traps really add
  challenge when played. The tier and the solution bot are tools; real play on the phone is the acceptance test.
- The tier of a stage is at least the reference stage's tier ([DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md)).

## 6. Per-batch workflow (5 levels / 25 stages)

1. **Research Gate.**
   - Play the 5 reference levels and study all 25 stages.
   - Record every trap with an ID, plus its trigger, behaviour, timing and place in the challenge order.
   - List what is not understood (UNKNOWN).
   - Never skip a trap because the stage was already cleared.
2. **Design Gate.**
   - Draw the 25 stages on Pencil: all reference trap logic, plus added traps.
   - Fill in the RETAINED / ADDED mapping table per stage ([templates/STAGE_TRAP_MAPPING_TEMPLATE.md](templates/STAGE_TRAP_MAPPING_TEMPLATE.md)).
   - Check for ways to skip traps, and write the intended solution.
   - Export the board PNGs and present them to the user. No multiple alternative designs.
3. **Implementation.**
   - Build in Godot from the approved board, reusing components.
   - Check trap lifecycle, reset, collision, triggers and suite 27.
4. **QA and Gameplay Review.**
   - Run the validator, the solution bot and targeted regression.
   - Play on the OPPO and look for ways to skip traps.
   - Check performance and memory.
   - Compare the experience with the reference, and fix stages that are not hard enough.
5. **Closeout.**
   - Update the reports and sync Pencil with the built gameplay.
   - Commit and push.
   - Start the next batch only after approval.

Checklists: [templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md). QA cadence stays as agreed: no full
real-time or soak run after every small change ([DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) QA strategy).

## 7. Rules replaced by this document

| Old rule | Where | Now |
|---|---|---|
| "Keep each stage's core idea, with our own route and trap chain" (upgrade *directions*) | Batch 02 report §5, handoff | Keep **all** trap logic and order (§1); only layout and expression are our own |
| Anti-clone: change at least two of room shape, spawn/door, **number and order of traps**, travel direction, constraints | REFERENCE_GAMEPLAY_RESEARCH §6 | Trap number and order are retained; difference comes from our own layout and expression and from added traps (§2) |
| "Troll first, fair second": a tell at the trigger, a memory mark afterwards | WORLD_01_CONTENT_PLAN, TRAP_CATALOG, Batch 02 report §3 / §5 | No memory marks, no added tells (R1.3 HINT-01, §5). Only the reference's own tells and our designed signals |
| Teleport exit markers after first use; cues before a timed state ends | Batch 02 report §3, decision 4 | Not shown (hints). Invisible where the reference is invisible |
| ≥ 14 f for every required action; Batch 02 curve D3–D4 with one D5 | Batch 02 report §6, decision 2 | Tier floors of DIFFICULTY_SYSTEM; every stage ≥ its reference stage's tier; reaction times equivalent to the reference |
| "At most 3 repeats of the same beat" and "the risky beat within ≈ 4 s or a skippable setup" | Batch 02 report §3 | The reference's repetitions and setups are retained; changing them needs the user's approval |
| One mechanic in five framings chosen by us (introduce → repeat → disguise → invert → combine) | DIFFICULTY_SYSTEM, LEVEL_PRODUCTION_GUIDE §1 | The five roles follow the mapped reference stages |
