# Difficulty System (D1–D7)

> **Under review (Phase 4.1.1, 2026-12-14).** The user found Batch 01 much easier than the reference. [WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md](WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md) §3.4 and §8 propose changes to these rules:
> - tier windows;
> - the one-tier step rule;
> - chase speed;
> - the surprise budget and the warning / memory policy;
> - a new curve for Level 001–020 that is never below the reference.
>
> The rules below stay in force until the user approves the audit. Do not use them to design new content in the meantime.

Every stage gets a difficulty tier in `StageDef.difficulty`.

- **Designers** set it, against the criteria below.
- **The bot** sanity-checks it: `DifficultyEstimator` must agree within one tier (suite 19).
- **The validator** gates traps by tier: `TRAP_TIER` fires when a trap's `min_tier` is above the stage's tier.

The tiers are about *surprise × execution*. A trap seen for the first time is hard once; precision is hard every time.

## Tiers

| Tier | Name | First-play deaths (target) | Execution | Surprise | Allowed |
|---|---|---|---|---|---|
| **D1** | Onboarding | 0–2 | Windows ≥ 20 f, 1–3 jumps, no precision | Harmless reaction or one obvious hazard | `nervous_floor`, `collapsing_floor` (slow shake), static spikes, springs |
| **D2** | First troll | 1–4 | Windows ≥ 14 f | One hidden or proximity trap; counterplay readable after one death | + `hidden_spikes`, `fake_floor`, `shifting_gap`, `sliding_hazard` (approach), `falling_block`, `disappearing_platform`, `moving_exit` |
| **D3** | Two-step | 2–6 | Windows ≥ 12 f, up to 4 jumps | Repeat or disguise: the same trap twice, a visible hazard that moves, a fake exit | + `fake_exit`, `collapse_wave`, `falling_spikes`, jump-reactive `sliding_hazard`, simple chains |
| **D4** | Inversion | 3–8 | Windows ≥ 10 f | Punishes the previous lesson (stop → must keep moving), or has 2 trap types | + delays (`trigger_delay`), return triggers (`zone_dir`) |
| **D5** | Combination | 4–10 | Windows ≥ 8 f, 4–6 jumps | 2–3 traps interacting, or an environmental constraint (low ceiling) | + 3-step chains, `armed_by` gates |
| **D6** | Gauntlet | 6–14 | Windows ≥ 7 f | Several behaviours on identical-looking hazards; a short memory sequence | anything in the catalogue |
| **D7** | Boss / finale | 8–20 | Windows ≥ 6 f (hard floor) | Combines the whole world's lessons; may have a fake victory | anything; must have a breather beat |

Hard rules for every tier:
- **Minimum timing window of 6 frames** (validated by the bot).
- No luck: relocating traps move to fixed targets.
- A collapse wave is slower than run speed.
- A blink tell is at least 0.2 s.

## Five-stage level structure (guideline)

A level teaches **one mechanic in five framings**. The reference research found the same arc ([REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §3.1).

| Stage | Role | Tags | Typical tier (World 01) |
|---|---|---|---|
| 1 | **Introduce**: the mechanic in its simplest form | `first_contact` | level tier − 1 |
| 2 | **Repeat**: the same trick twice, or at the natural landing spot | `repeat` | level tier |
| 3 | **Disguise**: a visible or honest-looking variant | `disguise`, `visible_hazard` | level tier |
| 4 | **Invert**: punishes the lesson just learned | `inversion` | level tier + 1 |
| 5 | **Combine**: the mechanic plus one earlier mechanic, or a twist finale | `combination`, `finale` | level tier + 1 |

A level's tier is the highest stage tier (`LevelDef.difficulty()`). See [WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md).

### Batch 1 curve (decided by the user, 2026-12-10)

Set at the batch 1 Research Gate. It replaces the earlier "D1–D2 for L001–L004" band:

| Level | Theme | Target range |
|---|---|---|
| 001 | The Floor Lies | D1–D2 |
| 002 | Reactive Hazards | D2–D3 |
| 003 | Moving Blocks | D2–D4 |
| 004 | One Object, Multiple Meanings | D3–D4 |
| 005 | Control Rules | D3–D5 |

Rules that come with it:
- The ranges are **targets, not quotas**. A level does not have to reach the top of its range.
- Difficulty comes from **thinking, observation, memory, choice and reflex**. It never comes from very tight input windows or from randomness. The window floors in the tier table above still apply, and no batch 1 stage goes below 10 f.
- **At most one tier** between two neighbouring stages, including across a level boundary (the last stage of one level and the first of the next).
- The tiers of L006–L020 are re-planned batch by batch from their own research; the World 01 arc table in the content plan is a draft beyond batch 1.

### Batch 1 designed tiers (Pencil, waiting for the Design Gate)

| Level | s01 | s02 | s03 | s04 | s05 | Expected deaths (range per stage) |
|---|---|---|---|---|---|---|
| 001 The Floor Lies | D1 | D1 | D2 | D2 | D2 | 0–1 … 1–3 |
| 002 Reactive Hazards | D2 | D2 | D3 | D3 | D3 | 1–2 … 2–5 |
| 003 Moving Blocks | D2 | D3 | D3 | D4 | D4 | 0–2 … 3–6 |
| 004 One Object, Multiple Meanings | D3 | D3 | D3 | D4 | D4 | 1–3 … 2–5 |
| 005 Control Rules | D3 | D3 | D4 | D4 | D5 | 1–3 … 3–8 |

Notes:
- **Steps.** No step is bigger than one tier: L001 s05 D2 → L002 s01 D2, L002 s05 D3 → L003 s01 D2, L003 s05 D4 → L004 s01 D3, L004 s05 D4 → L005 s01 D3.
- **Windows.**
  - Narrowest designed window: 14 f, in L004 s01/s05, L003 s04 and L005 s02.
  - Most windows are 20 f or more.
  - None is below the D-tier floors in the table above.
  - **Built exception (Phase 4.1):** L003 s04 was built with dodge windows of about 10 f and 12 f (build tuning, bot-verified). That is below the approved 14 f. It is tracked as P1 item W01-001 in [WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md) and must be raised to ≥ 14 f in Phase 4.5.
- **Peak.** Only L005 s05 reaches D5. That is the top of the 005 range; nothing reaches D6.
- **Estimator.** Built stages must still pass the estimator check. The declared tiers here are design targets.
- **Surprise budget** (troll-first warning rule, 2026-12-10):
  - At most one unavoidable surprise death per stage at D1–D2, and two from D3.
  - The second try is always informed: the trap warns as it fires and leaves a memory mark.
  - Expected deaths include the first-try troll.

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

Level 001 (bot, fixed step): s01 D1/D1 · s02 D2/D1 · s03 D2/D1 · s04 D3/D3 · s05 D3/D4.

## Device calibration

After a device playtest, compare real first-play deaths with `expected_deaths`. If they are consistently above the tier's range, add a tell or widen the window before re-rating the tier.
