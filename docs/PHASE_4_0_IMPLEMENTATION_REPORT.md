# Phase 4.0 Implementation Report — Gameplay Research, Trap Engine & Level Production Pipeline

Branch `feat/level-production-foundation`, from `main` `49c10fc` (tag `phase-3-complete`). **Approved by the user on 2026-12-11** and merged into `main` together with Phase 4.1 (fast-forward; tags `phase-4.0-complete`, `phase-4.1-complete`). This report describes Phase 4.0 as delivered; Phase 4.1 is reported in [PHASE_4_1_IMPLEMENTATION_REPORT.md](PHASE_4_1_IMPLEMENTATION_REPORT.md).

Phase 4.0 builds the production foundation for World 01 and later worlds. It does not add Levels 002–020: those are planned in [WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md) only. The current Level 001 is now treated as a prototype that validated the systems; Phase 4.1 redesigns it and builds Levels 002–005 (25 stages).

## 1. Milestones

| Milestone | Commit | Result |
|---|---|---|
| M0 Baseline | `49c10fc` | Docs, Pencil, registry, schema, trap engine, player, runner, save and tests reviewed. Baseline: 192 tests / 4,213 checks green |
| M1 Reference research | `face769` | 7 stages of the reference game cleared on the phone (L1 S1–S5, L2 S1), L2 S2 attempted (8 deaths, not cleared). Patterns and anti-clone rules documented |
| M2 Trap engine v2 | `1d7fc2c` | Zone conditions, trigger delay, chains, gates, audio cue hook, parameter schema; six new World 01 traps; trap catalog |
| M3 Level schema v2 and tools | `c234645` | StageDef / LevelDef v2, validator CLI, geometry reachability, similarity check, 3 stage templates, `new_level` tool |
| M4 Validation and difficulty | `93679c3` | Solution bot, D1–D7 difficulty estimator, Level 001 migrated to schema v2 with solutions |
| M5 Pencil and content plan | `5ba16e4` + `.pen` in the M7 commit | Board 36 "Level Production Templates"; 95 stage concepts for Levels 002–020; World 01 artwork review and 3 palette options |
| M6 Engine issues, performance, Android | `6abb77f` | Three engine issues reproduced without project code; 1,000-stage load and Settings cycle tests; Level Card neighbour avoidance; device QA on the CPH1933 |
| M7 Tests and docs | this commit | Fixed-step, real-time and soak runs; reports; roadmap; Phase 4.1 scope change in the roadmap and content plan; `.pen` with board 36 |

## 2. What was implemented

### 2.1 Reference research (§5–§8)

[REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md):

- **Method:** uhid virtual keyboard and screencap contact sheets. No root, no APK extraction, nothing bought, progress never reset.
- **Per-stage tables:** real attempt counts and D-ratings.
- **Patterns found:** one mechanic in five framings, proximity triggers, fixed relocation, same sprite with a different rule, verb-reactive traps, inversion, low ceiling.
- **Anti-clone rules.**

The original goal was 20 or more stages. Only 7 were cleared plus 1 attempted, because of input jitter, about 4 fps capture and ad and pop-up interruptions. This is stated honestly in the document.

`tools/android/hid_keys.py` is reusable for our own device QA (used again in M6).

### 2.2 Trap engine v2 (§9)

[TRAP_ENGINE_ARCHITECTURE.md](TRAP_ENGINE_ARCHITECTURE.md), [TRAP_CATALOG.md](TRAP_CATALOG.md):

- **`TriggerZone` conditions:**
  - `require` ANY / GROUNDED / AIRBORNE / JUMP. JUMP uses `Player.last_jump_frame`.
  - `require_dir` ±1, checked every frame while the player is inside.
- **`TrapBase` exports:**
  - `trigger_delay`, `audio_cue` (`"none"` silences).
  - `fire_with` + `chain_delay` (chains).
  - `armed_by` (gates: the zone is armed only after another trap fires).
  - `zone_require` / `zone_dir`.
- **Parameter API:**
  - `param_schema()` and `apply_params()` validate data-driven parameters.
  - `solid_rects()`, `floor_only_rects()` and `trigger_rects()` expose geometry to the validator.
- **Six new traps:** `sliding_hazard`, `shifting_gap`, `collapse_wave`, `fake_floor`, `falling_block` (block or spikes) and `disappearing_platform`.
- **Catalog:** `TrapCatalog` has 12 ids, covering 12 of the 32 library traps; the other 20 are inventoried with a plan.
- **Unchanged:** existing traps keep their behaviour, and only now route audio through `_cue()`.

### 2.3 Level and stage schema v2, production tools (§9–§10)

[LEVEL_SCHEMA.md](LEVEL_SCHEMA.md), [LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md):

- **StageDef v2 fields:** `difficulty`, `teaching_goal`, `mechanic`, `tags`, `par_time_s`, `expected_deaths`, `solution`, `naive_dies`.
- **LevelDef v2 fields:** `schema_version` 2, `title_key`, `teaching_goal`, `tags`, `difficulty()`.
- **Compatibility:** v1 data still loads.
- **`StageGeometry`:** support, blocked spawn, surfaces, jump reach and a BFS reachability check with real jump physics (ceilings ignored, documented), plus a layout hash.
- **`LevelValidator`** plus a CLI (`tools/levels/validate_levels.tscn -- --dir --json --strict`) check:
  - schema, unique ids and asset references;
  - spawn and exit, geometry, trap params and trigger dependencies;
  - objects outside the play area, and reachability;
  - similarity (Jaccard ≥ 0.8 is a warning, not a verdict).
- **Templates and tool:** stage templates `t_corridor`, `t_two_tier` and `t_gauntlet`; `tools/levels/new_level.tscn` creates a 5-stage level skeleton from templates.
- **Loading:** only the current stage is loaded and the next one warmed. Nothing preloads 1,000 stages; verified at 1,000 stage paths in M6.

### 2.4 Automated validation and difficulty (§11–§12)

[GAMEPLAY_VALIDATION_GUIDE.md](GAMEPLAY_VALIDATION_GUIDE.md), [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md):

- **`SolutionBot`** replays a stage's `solution` script through InputMap actions: `to`, `dir`, `wait`, `jump`, `hop`, `grounded`, `launched`, `clear`. It reports cleared, died, frames and a failure reason. It also runs the "naive" run (hold right) to check `naive_dies`. A broken route never hangs (frame cap).
- **`DifficultyEstimator`** maps trap tiers, timing windows and deaths to D1–D7.
- **Gameplay tags vocabulary** and similarity warnings.
- **Level 001** migrated to schema v2:
  - difficulties D1 / D2 / D2 / D3 / D3;
  - bot clears 4.85 / 4.70 / 4.70 / 9.28 / 5.37 s;
  - narrowest timing windows 19 / 26 / 14 / 14 / 24 frames.
- **Limit:** the bot proves that the intended solution works, not that every stage is solvable in every way. Global physics were not changed.

### 2.5 Pencil production workflow (§13)

Board **36 — Level Production Templates** in `design/level-devil.pen`. It sits below the existing boards and overlaps none. The brand is unchanged: icon 1B, Nib, pixel art, flat UI, and no shadow, bevel, 3D base or focus ring.

| Section | Contents |
|---|---|
| Stage Template | 840 × 384 stage on the 35 × 16 grid of 24 pt tiles, with: <br>- safe spawn zone<br>- trigger zone (L5)<br>- trap area (L3)<br>- exit<br>- running-jump reach guide<br>- intended route (dotted) |
| Trap states | BEFORE / TRIGGERED / AFTER cards |
| Trap sequence | Timeline from trigger and delay, through telegraph and motion, to chain and reset |
| Spec card | StageDef v2 fields, and the five stage roles: I intro, R reframe, D deceive, V verb, C combine |
| Level Template | 5 stage cards (role, D chip, goal, tags, mechanic, par), difficulty curve with the "never jump more than one tier" rule, level header fields and validation commands |
| World 01 palette | Options A Meadow, B Dusk Forest and C Bright Hills, each with swatches and a mini stage mock |

### 2.6 World 01 content plan and artwork (§16–§17)

[WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md):

- **Arc:** Green Kingdom.
- **Levels 002–020:** theme, 5 stage concepts with roles, trap combinations, difficulty progression, new mechanics, surprise moments, challenge estimate, research references and originality notes. That makes **95 concepts**, plan only.
- **Artwork review and replacement proposal:**
  - 24 pt tile set, readable traps, props;
  - map node coordinates unchanged;
  - nothing copied from the reference game.

**Not implemented (by spec):** Levels 002–020 themselves, new artwork, and changes to other worlds.

### 2.7 Engine issues and review items (§14)

[PHASE_4_0_PERFORMANCE_REPORT.md](PHASE_4_0_PERFORMANCE_REPORT.md) and [tools/repro/](../tools/repro/README.md):

| Item | Result |
|---|---|
| `Parameter "t" is null` + `DummyTexture` RID leak | Engine bug in the headless dummy renderer: textures created on worker threads. Reproduced without project code. Not hidden |
| Gradient textures in Main Menu and Map | Ruled out as the cause |
| Preceding suite before `14_navigation` | Explained: background stage loads overlap texture creation |
| ObjectDB leak at exit | Engine: a threaded load of a script with a constant `preload` leaves one `LoadToken`. Bounded |
| LoadToken at 1,000 stages | Flat; new test |
| Control growth | Engine, about 30–40 B per Control ever created, in doubling steps |
| SettingsScreen reuse | No leak in 100 cycles; new test |
| Level Card covering nodes | Two-pass placement. Covering a neighbour or the marker dropped from 157 to 74 of 160 cases, with 0 on 4:3. Short screens still need a compact card (Phase 4.1 decision) |

### 2.8 Android (§15)

On the CPH1933, everything was checked:

- **Install and save:** `install -r` kept the save and settings byte-identical, and Level 001 works.
- **Frame time:** map drags hold 60 fps (p99 ≤ 17.3 ms, no frame over 25 ms).
- **RAM:** PSS stays flat over 30 screen cycles.
- **Input:** touch works, as does run and jump at the same time (through the uhid keyboard).
- **Back and lifecycle:** Back works, background and foreground auto-pause, and logcat shows no Godot errors.

Three replay deaths were added to the save by blind test runs (63 → 66). No progress was lost.

## 3. Tests

See [PHASE_4_0_TEST_REPORT.md](PHASE_4_0_TEST_REPORT.md).

- **Fixed-step run:** **230 tests / 4,558 checks / 0 failed**.
  - The 192 baseline tests are kept.
  - Phase 4.0 adds 38 tests in four new suites:
    - `17_trap_engine_v2`: 15;
    - `18_level_validation`: 10;
    - `19_gameplay_bot`: 10;
    - 3 regressions in `14` and `15`.
- **Real-time run:** 230 tests / 4,558 checks / 0 failed (47 min), with no engine message at exit.
- **20-minute real-time soak:** 29 Level 001 cycles, 7 / 7 checks. Objects and nodes are flat, and static memory rose 0.019 MB per cycle (limit 0.05). At exit it printed 4 bounded engine preload tokens, the same count after 2 minutes.
- **Assertions:** none was relaxed or removed.
- **Harness change:** `test_main.gd` now reports a timeout once instead of every frame.

## 4. Known issues and limits

- **Research:** 7 of the ≥ 20 targeted stages were cleared on the reference game (see §2.1).
- **Engine:** the headless engine messages remain in some real-time runs. They are engine-side, reproduced, and not hidden.
- **Level Card:** it still covers a neighbour node on short screens when no clear spot exists.
- **Bot coverage:**
  - The bot validates one intended solution per stage.
  - The reachability check ignores ceilings and moving geometry.
  - Similarity is a warning, not a verdict.
- **Trap library:** 20 of the 32 library traps are inventoried but not implemented. They are planned against the World 01 content plan.
- **Android scope:** one device, debug build. Real two-finger touch could not be injected over adb.

## 5. User approvals

| Date | Approval |
|---|---|
| 2026-12-10 | Phase 4.0 started on the user's request (full spec) |
| 2026-12-10 | Permission to press CONTINUE on the reference game's terms dialog during M1 research |
| 2026-12-10 | Pencil file saved by the user (Cmd+S) with board 36 |
| 2026-12-10 | **Phase 4.1 scope changed:** full redesign of Level 001 (the current one is a prototype) and Levels 002–005, 25 stages. Roadmap and content plan updated |
| 2026-12-10 | **Production strategy changed:** batches of 5 levels, each starting with full research of the matching reference levels (Research → Pencil design with approval → Godot → QA). The 95-concept plan is a draft only. Roadmap, research doc and content plan updated |
| Pending | World 01 palette option (A / B / C) before any art is produced |
| Pending | Compact Level Card for short screens (Phase 4.1) |
| Pending | Go-ahead for Phase 4.1 (batch 1: research reference L1–L5, then design Level 001–005) |

## 6. Pencil file

The user saved `design/level-devil.pen` in Pencil (Cmd+S) on 2026-12-10. Board 36 (296 nodes: Stage Template, Level Template, World 01 palette) was checked in the document, and the file is committed with M7.
