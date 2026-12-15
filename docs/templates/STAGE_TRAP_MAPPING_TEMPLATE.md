# Stage trap mapping: Level NNN · Stage k

Fill in one table per stage **before the Design Gate** ([GAMEPLAY_DESIGN_RULES.md](../GAMEPLAY_DESIGN_RULES.md) §1, §6).
Use one file per batch: copy the block below 25 times.

## Level NNN · Stage k: <our stage name>

**Reference sources:**
- reference stage: Level NNN Stage k;
- field notes: `docs/research/batchNN_field_notes.md` §…;
- capture IDs or video timestamps: …;
- research status: COMPLETE, or PARTIAL (list the UNKNOWN items).

**Reference challenge order:** R1 → R2 → R3 → Door

**Our challenge order:** R1 → R2 → A1 → R3 → A2 → Door

| ID | Reference trap | Our trap (component) | Logic & trigger | Status |
|---|---|---|---|---|
| R1 | e.g. Floor gap opens under the first jump | `collapsing_floor` "Gap1" | Fires when the player passes x≈…; opens downward in ≤ 0.1 s; no warning | RETAINED |
| R2 | … | … | … | RETAINED |
| R3 | … | … | … | RETAINED / UNKNOWN |
| A1 | — | `falling_block` "Drop2" | Fires at the second landing, 0.35 s after R2; out of step with R2 | ADDED |
| A2 | — | … | … | ADDED |

Status values:
- `RETAINED`: the same logic as the reference, built under P-S2.
- `ADDED`: our addition.
- `UNKNOWN`: not fully researched. The Design Gate cannot pass while a retained trap is UNKNOWN, unless the user explicitly approves.
- `CHANGED (approved <date>)`: only after written approval from the user.

**Timing equivalence** (reaction windows on P-S2, in frames at 60 fps):
- reference R1: ≈ … f; ours: … f;
- …

**Why our version is harder** (a concrete reason, not just a count): …

**Intended solution** (every input, in order): …

**Skip check:**
- ways tried to skip traps (high jump, wall hug, waiting out a trigger, running back);
- the result of each, and a confirmation that no shortcut neutralises the main mechanic.

**Visual Trap Consistency:**
- the disguised pieces and what each looks like at rest;
- suite 27 is expected to pass.

**Engine needs:**
- the existing components used;
- any new component needed, with the reason.
