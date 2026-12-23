# Level & Stage Schema (v2, Phase 4.0)

A **level** is one `LevelDef` resource at `data/levels/lNNN.tres` with 5 `StageDef`s. A **stage** is one single-screen scene at `scenes/stages/lNNN/sNN.tscn` (840 × 384 pt world, 24 pt tiles).

The data says *what* a stage is: id, difficulty, goal, tags and bot solution. The scene says *where* things are: terrain, traps, spawn and exit.

v2 only **adds** optional fields. v1 resources (Level 001 as shipped in Phase 3) load unchanged, and the save format is untouched: progress is keyed by level number and stage index, never by these fields. The validator holds a level to the v2 design rules only when `schema_version >= 2`.

## Scale: why this works for 1,000 levels

| Concern | Design |
|---|---|
| Loading | `WorldRegistry.level_def(n)` loads **one** file, `data/levels/l%03d.tres`, on demand and caches it. Nothing scans or preloads all levels; a test asserts that requesting two levels caches exactly two. |
| Stage memory | `LevelRunner` instantiates only the current stage and warms the next stage in the background. Stages are never reloaded on death (in-place `reset()`). |
| Totals and map | World and level counts come from `WorldDef`s (`first_level`, `level_count`), so there are no level files to count. Missing levels are "Coming Soon". |
| Cache size | Each cached `LevelDef` is a few KB (5 small sub-resources, no scenes). Even if a player opened all 1,000 levels in one session, that is well under 10 MB. |
| Ids | `lNNN_sNN` covers 999 levels. Level 1,000+ would need `l%04d`. The validator's `ID_FORMAT` and the file pattern change together in one place. |
| Validation | `LevelValidator` instantiates scenes **without** adding them to the tree, so a 1,000-level sweep is offline and physics-free. Cross-level checks (duplicate ids, layouts, similarity) run in `finish()`. |

## LevelDef

| Field | Type | v | Meaning |
|---|---|---|---|
| `number` | int | 1 | Global level number. Must match the file name `lNNN.tres` (`SCHEMA_FILENAME`). |
| `world` | int | 1 | World order. Must match the `WorldDef` that contains `number` (`SCHEMA_WORLD`). |
| `is_boss`, `has_chest` | bool | 1 | Map presentation |
| `stages` | Array[StageDef] | 1 | Normally 5 (`SCHEMA_STAGE_COUNT` warning otherwise) |
| `schema_version` | int | 2 | 1 = pre-4.0; 2 enables the design rules |
| `title_key` | String | 2 | Localization key |
| `teaching_goal` | String | 2 | What the 5 stages teach together, e.g. "floor removal in five framings" (`DESIGN_NO_GOAL`) |
| `tags` | PackedStringArray | 2 | Level tags (see Tags) |

## StageDef

| Field | Type | v | Meaning / rule |
|---|---|---|---|
| `id` | StringName | 1 | `lNNN_sNN` (`ID_FORMAT`), unique across all levels (`ID_DUPLICATE`), equal to the scene's `Stage.stage_id` (`ID_SCENE_MISMATCH`) |
| `index` | int | 1 | 1..5, equal to its slot (`SCHEMA_INDEX`) |
| `name_key` | String | 1 | Localization key (`SCHEMA_NO_NAME` warning) |
| `scene` | String | 1 | Path of the stage scene (`ASSET_SCENE_MISSING`, `ASSET_DEPENDENCY`) |
| `spawn` | Vector2 | 1 | Feet position. Must equal `Stage.spawn_point` (`SPAWN_MISMATCH`). |
| `camera_limits` | Rect2i | 1 | Reserved for scrolling stages |
| `traps` | Array[TrapRef] | 1 | Optional manifest. Each entry must exist in the scene with a matching def (`MANIFEST_*`) and valid params (`TRAP_PARAM`). |
| `difficulty` | int 0..7 | 2 | D1..D7 from [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md); 0 = unrated (v1 only) (`DESIGN_DIFFICULTY`) |
| `teaching_goal` | String | 2 | One sentence |
| `mechanic` | StringName | 2 | Main trap id from `TrapCatalog` (`DESIGN_MECHANIC`) |
| `tags` | PackedStringArray | 2 | See Tags |
| `par_time_s` | float | 2 | Clear time for a player who knows the trick (the bot measures this) |
| `expected_deaths` | Vector2i | 2 | First-play death range targeted by the designer |
| `solution` | PackedStringArray | 2 | Bot script; one command per line ([GAMEPLAY_VALIDATION_GUIDE.md](GAMEPLAY_VALIDATION_GUIDE.md)) (`BOT_NO_SOLUTION`) |
| `naive_dies` | bool | 2 | true = holding run toward the exit is expected to die (the stage has a troll) |

## Stage scene contract

The scene root is a `Stage` (`SCHEMA_NOT_STAGE`) with `stage_id` and `spawn_point`. Children use these classes:

| Node | Class | Notes |
|---|---|---|
| Terrain | `RectTerrain` | `solids` in world coordinates. Edge rects bleed outward visually. `slopes` (Batch 09, optional): convex polygons with a sloping top. |
| Traps | any `TrapBase` from `TrapCatalog` (`TRAP_UNKNOWN`) | Unique `trap_id` (`TRAP_NO_ID`, `TRAP_ID_DUPLICATE`) prefixed with the stage id (`TRAP_ID_PREFIX`) |
| Exit | `ExitDoor`, or a `MovingExit` trap | At least one (`EXIT_MISSING`) |
| Interactables | `Spikes`, `Spring`, `OneWayPlatform` | — |

## Tags

There is one vocabulary (`GameplayTags`), so the similarity checker compares like with like. Unknown tags give `TAG_UNKNOWN`.

- **Trap tags** come from `TrapCatalog`: `floor, drop, proximity, spikes, hidden, exit, relocate, fake, chain, reactive, pit, chase, pressure, ceiling, bait, platform, timed, tell, fake_danger, tutorial`.
- **Skill tags:** `precision_jump, timing, patience, reading, speed, momentum, backtrack, memory, bait, commit_late, stop_and_look, keep_moving`.
- **Structure tags:** `first_contact, repeat, disguise, inversion, combination, finale, direction_reversal, low_ceiling, vertical, two_tier, visible_hazard, fake_exit, multi_trap, chain, breather, wrap, switch` (`wrap`, `switch`: Phase 4.3).

## Validation codes

**Errors** block the level. **Warnings** need a human decision. **Info** (Phase 4.2.1) is report-only: a stricter check that is a warning from Level 011 on reports on the frozen Level 001–010 as info, which never fails `test_18`.

| Group | Codes |
|---|---|
| Schema | `SCHEMA_NOT_LEVEL`, `SCHEMA_FILENAME`, `SCHEMA_NO_WORLD`, `SCHEMA_WORLD`, `SCHEMA_INDEX`, `SCHEMA_NULL_STAGE`, `SCHEMA_NOT_STAGE` · warnings: `SCHEMA_STAGE_COUNT`, `SCHEMA_NO_NAME` |
| Ids | `ID_FORMAT`, `ID_DUPLICATE`, `ID_SCENE_MISMATCH` |
| Design (v2) | `DESIGN_NO_GOAL`, `DESIGN_DIFFICULTY`, `BOT_NO_SOLUTION` · warnings: `DESIGN_MECHANIC`, `TAG_UNKNOWN` |
| Assets | `ASSET_SCENE_MISSING`, `ASSET_DEPENDENCY` |
| Spawn | `SPAWN_MISMATCH`, `SPAWN_OUT_OF_BOUNDS`, `SPAWN_NO_GROUND`, `SPAWN_BLOCKED`, `SPAWN_UNDER_HUD`, `SPAWN_HAZARD` |
| Exit | `EXIT_MISSING`, `EXIT_OUT_OF_BOUNDS`, `EXIT_NO_GROUND`, `EXIT_BLOCKED`, `EXIT_UNREACHABLE`, `EXIT_UNDER_HUD` · warning: `EXIT_TOO_CLOSE`, `CEILING_REACH` (Level 011+; info on 001–010) |
| Collision | `COLLISION_DEGENERATE`, `TRIGGER_OUT_OF_BOUNDS` · `SLOPE_TOO_STEEP` (over 45°) · warning: `COLLISION_OUT_OF_BOUNDS` |
| Traps | `TRAP_UNKNOWN`, `TRAP_NO_ID`, `TRAP_ID_DUPLICATE`, `TRAP_PARAM`, `TRAP_AUDIO`, `WAVE_SPEED` (legacy stages only), `TELL_TOO_SHORT`, `TRAP_HOLE_NARROW` (baseline stages: a trap hole < 48 pt) · warnings: `TRAP_ID_PREFIX`, `TRAP_TIER`, `CHASE_SLOW` (baseline stages: a chase slower than the run) |
| Dependencies | `DEP_MISSING`, `DEP_CYCLE`, `MANIFEST_MISSING`, `MANIFEST_DEF` |
| Similarity | `DUPLICATE_LAYOUT` (same solids, spawn and exit) · warning: `SIMILAR_STAGE` (Jaccard ≥ 0.8 over tags, mechanic and trap types; only for stages with ≥ 3 features) |

`EXIT_UNREACHABLE` is a static estimate. Surfaces are linked with the player's real jump physics (`PlayerTuning`: apex ≈ 78 pt, running jump ≈ 120 pt, spring apex ≈ 181 pt), with static spikes removed from walkable floor. Ceilings are ignored. "Unreachable" is therefore always a real error; "reachable" still needs the bot run.

`CEILING_REACH` (Phase 4.2.1) runs the same graph with ceilings: each jump's rise is capped by the best headroom on its take-off surface (feet to the lowest solid overhead, minus the 33 pt body). Moving and opening pieces are ignored, so a stage whose path opens during play (008·3, the hatch) is flagged: confirm it with the bot and record the decision at the Design Gate.
