# Difficulty System (D1–D7)

> **Rewritten in Phase 4.1.1 R1.3 (2026-12-14)** after the user approved the Batch 01 difficulty audit ([WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md](WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md) §3.4, §7.2, §8) and the P-S2 physics. The old rules that made Level 001–005 easy are removed (list at the end). The 25 Batch 01 stages are redesigned against this document in R2 / R3; until then their data still reflects the old rules.

## Principles

1. **Physics like the original, gameplay harder.** Movement is the approved P-S2 baseline ([PHYSICS_TUNING.md](PHYSICS_TUNING.md)), the same feel as the reference. Difficulty comes from the stages, never from heavier or sloppier controls.
2. **Every level matches or beats its reference level.** Our lowest stage is at least the reference's lowest + 1; our top stage at least the reference's top.
3. **Retain all of the original's trap logic, then add (2026-12-15, mandatory from Level 006).**
   - Every researched reference trap is kept: type, number, order, trigger, behaviour, equivalent timing and challenge sequence.
   - Extra trap layers, surprises and combinations are added on top.
   - No reference trap is removed, simplified, slowed or replaced with an easier one.
   - Each stage's tier is at least its reference stage's tier.
   - See [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md).
   - More traps alone is not proof of difficulty; "harder" is confirmed by play on the phone.
4. **No safe path that neutralises a trap.** An escape ledge, a spare second or a route around the trap that costs nothing is a design bug unless the stage is about finding it.
5. **Chase traps are not slower than the player by default.** A collapse wave or tide may match or beat the run speed; it starts with a fixed head start, and a player who never stops wins by ≥ 6 f. The bot proves it (validator: `CHASE_SLOW` warns on a slower chase on baseline stages).
6. **Not every stage needs a warning.** A tell is optional. If a proximity or chase trap has one, it is ≤ 0.15 s, shorter than a comfortable reaction.
7. **Surprise deaths are allowed.** First-try trolls are the genre; the player learns from them. Each death shows its cause at the moment it happens (the player sees what moved).
8. **Fair means honest, not easy.** Difficulty never comes from collision bugs, imprecise or laggy input, randomness or softlocks. A visible hole drops Nib, a visible floor holds him, a relocating trap goes to a fixed target, and no trap tracks the player continuously.

## Hints and helper signals (R1.3 HINT-01, enforced by the engine)

Only the state signals the gameplay really needs are shown. The engine defaults (`core/stage/gameplay_policy.gd`) are:

| Signal | Default | Notes |
|---|---|---|
| Touch arrows swap while controls are reversed | **never** | The swap neutralised every reversed-control stage on touch |
| Memory marks (cracks, grooves, rails, outlines) | **off** | `memory_mark` in stage data is ignored; the player remembers the trap, not the screen |
| Found secret path stays visible after death (`keep_revealed`) | **off** | A hidden route hides again on every life |
| Control-rule badge over Nib | **never**, not even after a death (`cue_after_deaths` = −1; R2.0 decision) | A stage may opt in (N ≥ 0) only with a reason on its board |
| Drawn rule lines | **never** (`lines_after_deaths` = −1; R2.0 decision) | Line positions are not a free answer |
| Secret traps | no warning, no pre-show | No guide lines, arrows or markers that give the answer |

## Tiers

| Tier | Name | Window floor | Surprise and load |
|---|---|---|---|
| **D1** | Onboarding | ≥ 12 f | One troll; rarely used from now on |
| **D2** | First troll | ≥ 10 f | One hidden or proximity trap |
| **D3** | Two-step | ≥ 8 f | Repeat or disguise; a visible hazard that moves; a fake exit |
| **D4** | Inversion | ≥ 7 f | Punishes the previous lesson, or two trap types |
| **D5** | Combination | ≥ 6 f | 2–3 interacting traps, or an environmental constraint |
| **D6** | Gauntlet | ≥ 5 f | Several behaviours on identical-looking hazards; a memory sequence |
| **D7** | Boss / finale | ≥ 5 f | The world's lessons together; may have a fake victory |

Hard rules for every tier:
- **Hard floor 5 f**, for at most **one** precise action per stage; typical windows are 6–12 f. Anything tighter is forbidden (validated by the bot).
- No luck: relocating traps move to fixed targets.
- A blink tell is at least 0.1 s (validator `TELL_TOO_SHORT`).
- Trap holes are at least 48 pt (one gameplay module of two tiles) on baseline stages (validator `TRAP_HOLE_NARROW`).
- Expected deaths come from human playtests, not from the tool.

## Five-stage level structure (guideline)

A level teaches **one mechanic in five framings**. The reference research found the same arc ([REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §3.1).

From Level 006 the five stages are not framed by us: stage k follows reference stage k with all its trap logic retained (GAMEPLAY_DESIGN_RULES §1). The roles below describe what the reference usually does, and the tags are filled in from it.

| Stage | Role | Tags | Typical tier (World 01) |
|---|---|---|---|
| 1 | **Introduce**: the mechanic, already with a troll | `first_contact` | level's lower tier |
| 2 | **Repeat**: the same trick twice, or at the natural landing spot | `repeat` | level tier |
| 3 | **Disguise**: a visible or honest-looking variant | `disguise`, `visible_hazard` | level tier |
| 4 | **Invert**: punishes the lesson just learned | `inversion` | level tier + 1 |
| 5 | **Combine**: the mechanic plus one earlier mechanic, or a twist finale | `combination`, `finale` | level tier + 1 |

A level's tier is the highest stage tier (`LevelDef.difficulty()`). A level may have one **spike stage** up to **+2 tiers** above its neighbours, like the reference's L2 S2 or L4 S5; a breather is allowed but never below the reference's breather. See [WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md).

### World 01 curve, Level 001–020 (audit §8, approved 2026-12-14)

| Level | Reference | **Target** | Notes |
|---|---|---|---|
| 001 The Floor Lies | L1 D2–D4 | **D3–D4** | s1 D3, s4 / s5 D4 |
| 002 Reactive Hazards | L2 D3–D5 | **D3–D5** | s2 is the spike stage (D5) |
| 003 Moving Blocks | L3 D3–D5 | **D3–D5** | |
| 004 One Object | L4 D2–D6 | **D3–D6** | s3 breather (D3), s5 D6 |
| 005 Control Rules | L5 D2–D6 | **D4–D6** | s4 D4, s5 D6 |
| 006–010 (Batch 2) | L6–L10 D2–D6 | **D4–D6** | Research for L6–L10 kept; each stage ≥ its reference stage (L6 2/4/5/5/4, L7 3/5/3/5/5, L8 3/5/4/5/5, L9 3/6/4/4/3, L10 4/4/3/4/4). The Batch 02 report's curve A (D3–D4) and the 14 f window minimum are void ([BATCH_02_STRATEGY_REVIEW.md](BATCH_02_STRATEGY_REVIEW.md)) |
| 011–015 | not researched | **D5–D6** (provisional) | Fixed at each batch's Research Gate |
| 016–019 | not researched | **D5–D7** (provisional) | |
| 020 Boss | — | **D6–D7** | |

The Batch 01 tiers and expected deaths designed in Phase 4.1 are superseded. Backlog items W01-001 (L003 s04 windows) and W01-003 (L001 s02 take-off) stay open until they are verified on the redesigned stages.

### Batch 01 stage tiers, R2.1 redesign (Pencil board 50, 2026-12-14)

These are design tiers, waiting at the Design Gate. R3 checks them with the bot (windows against the tier floors and the estimator), and R4 is the user's play on the OPPO. Details: [WORLD_01_BATCH_01_REDESIGN_REPORT.md](WORLD_01_BATCH_01_REDESIGN_REPORT.md).

| Level | s1 | s2 | s3 | s4 | s5 | Range |
|---|---|---|---|---|---|---|
| 001 Floor Lies | D3 | D3 | D3 | D4 | D4 | D3–D4 |
| 002 Reactive Spikes | D3 | **D5** (spike) | D4 | D4 | D5 | D3–D5 |
| 003 Moving Blocks | D3 | D4 | D5 | D4 | D5 | D3–D5 |
| 004 One Object | D3 | D4 | D3 (breather) | D5 | D6 | D3–D6 |
| 005 Controls Lie | D4 | D5 | D5 | D4 (breather) | D6 | D4–D6 |

Two stages are flagged for R3. In 002·3 (crawler window 6–7 f) and 002·4 (wave margin 6 f), the window must reach the D4 floor of 7 f. If it cannot, the stage is re-tiered as D5.

**R3 result (2026-12-14).** Both flagged stages reached the D4 floor and stay D4: 002·3 crawler 10.8 f; 002·4 a stall of 8 f survives, 10 f dies. 003·4's dodge band is 11 f (≥ 8 f, provisional; verify on the phone). Every R3 stage meets its tier floor (D1–D3 8 f, D4 7 f, D5 6 f, D6 5 f); the narrowest are 004·5 6 f (D6), 004·4 7 f (D5) and 005·3 8 f (D5). Table per stage: [WORLD_01_BATCH_01_R3_TEST_REPORT.md](WORLD_01_BATCH_01_R3_TEST_REPORT.md) §3. The tiers stay design tiers until the user's play (R4).

## Estimator (`core/validation/difficulty_estimator.gd`)

The tier starts at 1 and gains:
- +1 or +2 for 2 or 3+ distinct trap types;
- +1 if any trap is reactive, relocating, chasing or chained (catalogue tags; a moving block relocates);
- +1 for 4+ jumps in the solution;
- +1 if the narrowest window is < 12 f, and another +1 if it is < 8 f;
- +1 for `low_ceiling` or `combination` tags;
- +1 when 3+ dangerous trap instances are linked by `fire_with` (Phase 4.1: L003 s05's wall, bridge and pillar).
- +1 for 1–2 control-rule changes the player must track, +2 for 3 or more (`control_changes`: a non-normal base rule, each trigger line, each toggle line; Phase 4.1, L005). Rules load thinking, not reflex.

Only traps that can hurt count: a `support_only` helper, a fake door without spikes and a hopping door are left out.

The result is clamped to 1–7 and is deliberately coarse. If the declared tier and the estimate differ by **2 or more**, suite 19 fails. Then either the rating is wrong or the stage is harder or easier than intended: fix one of them.

Legacy Level 001 (Phase 4.1 build; bot, fixed step): s01 D1/D1 · s02 D2/D1 · s03 D2/D1 · s04 D3/D3 · s05 D3/D4. These stages are superseded by the R2.1 designs (D3/D3/D3/D4/D4). The estimates are re-run when R3 builds them.

The estimator was calibrated on the legacy physics. R3 added two P-S2-only factors: +1 for player-reading triggers (jump-press, landing, speed and stage-2 zones) and +1 for a chase by 2 or more pursuers. On the 25 R3 stages it matches or is within 1 tier on 16 and is 2 tiers off on 9 (it over-counts layered designs such as 001·5, 003·1 and 004·1, and under-counts control stages such as 005·5). So for R3 stages suite 19 allows **2 tiers** and enforces the hard rule instead: the narrowest window meets the tier floor. Legacy stages keep the 1-tier rule. Recalibration is backlog W01-016.

## Device calibration

After a device playtest, compare real first-play deaths with `expected_deaths`. Do not add tells or widen windows to make a stage easier than its reference; if a stage is unfair, fix the cause (a collision or input problem, an unreadable death, a random element) and keep the difficulty.

## Rules removed on 2026-12-15 (Reference-first, Additive Difficulty Upgrade)

- "The reference contributes mechanics and lessons only; our own solution and trap chain."
- "Change at least two of … number and order of traps."
- The Batch 02 proposals: ≥ 14 f for every action, at most 3 repeats of a beat, the risky beat within ≈ 4 s, exit markers and timer cues, and curve A at D3–D4.

## Rules removed in R1.3 (they made Level 001–005 easy)

- Level 001 capped at D1–D2, Level 002 at D2–D3, and stage 1 at "level tier − 1".
- Window floors D1 ≥ 20 f, D2 ≥ 14 f, and "no Batch 1 window under 10–14 f".
- "At most one unavoidable surprise death per stage at D1–D2, two from D3."
- "The second try is always informed: the trap warns as it fires and leaves a memory mark" (troll-first warning rule as applied).
- "Tell at trigger ≥ 0.35 s at D1–D2, or the trap only catches a player who stops."
- Memory marks on by default; `keep_revealed` for hidden routes; touch arrows that swap; rule lines and badge drawn before the first death.
- "No step bigger than one tier between neighbouring stages."
- "A collapse wave is slower than run speed" (hard rule).
- "Add a tell or widen the window" as the answer to a high death count.
