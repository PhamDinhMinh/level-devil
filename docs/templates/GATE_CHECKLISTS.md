# Gate checklists (Level 006–200)

These are the mandatory checklists for each batch of 5 levels / 25 stages
([GAMEPLAY_DESIGN_RULES.md](../GAMEPLAY_DESIGN_RULES.md) §6).

Copy them into the batch's handoff document and tick each box with evidence: a file, a commit, a capture
or a test result. A box without evidence is not ticked.

## Research Gate

- [ ] All 5 reference levels and 25 stages played or reviewed from captures (credit who cleared each).
- [ ] Every trap in every stage has an ID (R1, R2, …), plus:
  - its trigger condition;
  - its behaviour after the trigger;
  - its direction and relative speed;
  - its timing (and how it was measured: frame count, fps of the capture);
  - its place in the challenge order.
- [ ] How traps interact, and any special controls (reversal, body rules, puppets, …), are recorded.
- [ ] Every trap was recorded even when the stage was cleared quickly; no trap was skipped.
- [ ] UNKNOWN list: every incompletely understood mechanic, with what is missing and how to verify it.
- [ ] Engine gap list: reference mechanics the Trap Engine cannot reproduce yet.
- [ ] Research stored in `docs/research/` (attempt logs, field notes), and the records table updated in
      REFERENCE_GAMEPLAY_RESEARCH.

## Design Gate

- [ ] Every stage has a mapping table ([STAGE_TRAP_MAPPING_TEMPLATE.md](STAGE_TRAP_MAPPING_TEMPLATE.md)).
- [ ] 100 % of the researched reference traps are mapped as RETAINED:
  - none missing, removed, merged away or simplified;
  - the reference order is kept.
- [ ] No retained trap is UNKNOWN, or the user has approved a deferral in writing.
- [ ] Every CHANGED item has the user's written approval.
- [ ] Each stage has ADDED traps that add real challenge.
- [ ] The reaction windows equal the reference, or are tighter. None is longer, and none is below the tier floor of DIFFICULTY_SYSTEM.
- [ ] Each stage's tier is at least the reference stage's tier.
- [ ] The skip check is done, and no shortcut neutralises the main mechanic.
- [ ] Each stage's intended solution is written down and feasible under P-S2.
- [ ] Each stage has a concrete statement of why it is harder than the reference.
- [ ] There are no hints:
  - no memory marks;
  - no exit markers, timer cues or added tells;
  - no automatic button-icon swap.
- [ ] The Pencil boards are drawn:
  - our own layout on the 48 pt module, in the REF frame;
  - the official Nib components;
  - DEV overlays for trap IDs.
- [ ] **Player View vs DEV View (mandatory, all 200 levels).**
  - Before a hidden trap fires, a Player view shows it exactly as plain terrain or the object it imitates.
  - No wavy or zigzag stripes, cracks, dashed lines, odd seams or joins, outlines around the trap, other
    textures or colours, warning icons, flicker or memory marks.
  - Every terrain piece's parts sit on its own border: no stray edge line inside a block, and no top strip of
    one piece drawn over another.
  - Trigger zones, paths, hidden-trap positions, timings, the intended solution and RETAINED / ADDED tags
    appear only in DEV views (captioned "DEV VIEW") and DEV notes.
  - Objects the reference shows openly (stone movers, visible spikes, springs) stay visible as normal.
- [ ] The boards are exported to PNG and presented. Ask the user to press Cmd+S before committing the `.pen` file.
- [ ] The user has approved before implementation starts.

## Implementation checks (before QA)

- [ ] Only existing components are used, or a new component is justified by an engine gap.
- [ ] Trap lifecycle is correct: BEFORE → TRIGGERED → AFTER.
- [ ] The reset after a death or restart is exact in both state and picture.
- [ ] On the device (QA app), frames before each hidden trap fires match plain terrain: same edges, texture
  and colour, no stripes or seams. This is checked by eye as well as by suite 27.
- [ ] Collision is correct before, during and after the trigger.
- [ ] Triggers fire exactly as mapped, including chains and delays.
- [ ] Suite 27 passes for the new stages:
  - the rest look equals terrain;
  - a collapsing floor shows nothing between its trigger and its drop (no cracks, no wobble);
  - every hidden trap shows, plays and changes nothing between TRIGGERED and its motion (the shared
    wait sweep); a new trap kind adds a fixture to `_kind_fixtures()`;
  - the spike rows are consistent;
  - the reset restores the rest look;
  - nothing redraws per frame.
- [ ] The validator and the solution bot pass for each stage.

## Gameplay Review Gate (QA)

- [ ] Targeted regression for the touched systems. Run the full suite only at the batch milestone.
- [ ] Played on the OPPO, including attempts to skip traps.
- [ ] Every retained trap was seen to behave as in the reference during play.
- [ ] Compared with the reference: each stage is harder, or the gap is recorded in the backlog and fixed.
- [ ] Performance and memory on the OPPO hold the target, with no regression against the last batch.
- [ ] No difficulty comes from physics, collision or input bugs. There is no softlock, impossible stage or exploit.
- [ ] Gameplay problems the user reports stay OPEN until the user accepts them; passing tests do not close them.

## Closeout

- [ ] The batch report and handoff are updated, and the backlog items are recorded.
- [ ] Pencil is synced with the built gameplay (the user pressed Cmd+S), and the `.pen` file is committed separately.
- [ ] Committed as the project identity with no AI attribution, and pushed. No APK, AAB, keystore or secrets in git.
- [ ] Wait for the user's approval before the next batch.
