# Gameplay Validation Guide (Phase 4.0)

Validation has two layers. Both run in the normal test command (`tools/run_tests.sh`), so a broken level fails CI.

| Layer | Tool | Speed | Catches |
|---|---|---|---|
| Static | `LevelValidator` (suite 18; CLI `tools/levels/validate_levels.tscn`) | ms per stage, no physics | Schema, ids, assets, spawn/exit placement, bounds, trap params, tiers, tells, chain deps and cycles, jump-physics reachability, duplicates, similarity. Codes: [LEVEL_SCHEMA.md](LEVEL_SCHEMA.md). |
| Dynamic | `SolutionBot` (suite 19, `tests/suites/test_19_gameplay_bot.gd`) | ~0.1 s per stage run, fixed step | Whether the stage can actually be cleared, whether the troll works, reset after death or restart, level chaining, save and resume, softlocks, timing windows, difficulty sanity |

The bot uses **real input only**: it presses InputMap actions, exactly like the touch buttons and keyboard do. No teleports and no state pokes. Global physics is never changed for validation.

## Solution scripts (`StageDef.solution`)

Write one command per line; `#` starts a comment. The held direction **persists** between commands, just as a thumb stays on the button.

| Command | Effect |
|---|---|
| `to X` | Hold toward X until the feet cross X; the direction stays held |
| `dir r` / `dir l` / `dir 0` | Set the held direction |
| `wait N` | N physics frames |
| `jump N` | Hold jump N frames (30 = full height, 4 ≈ a small hop) |
| `hop [N]` | `jump N` (default 30), then wait until grounded |
| `grounded [M]` | Wait until standing (max M frames, default 240) |
| `launched` | Wait until launched upward fast (spring), max 90 frames |
| `tick [N]` | Wait until the stage's `Beat` has ticked N times in this life (without N: the next tick); the direction stays held (Batch 06) |
| `clear [M]` | Wait for the stage-cleared signal |

Examples (Level 001):

```
# s02: hop onto the one-way platform, then jump the collapsing segment from above
to 210
hop
to 350
hop
to 795

# s05: ride the spring past the fake door
to 420
hop
to 588
dir 0
wait 12
dir r
jump 10
dir 0
launched
dir r
grounded 180
to 795
```

Syntax is checked by `SolutionBot.check_syntax()` (suite 19, `test_solution_scripts_parse`).

## What suite 19 checks for every stage with a solution

| Test | Pass condition |
|---|---|
| `test_intended_solution_clears_every_stage` | Clears with 0 deaths; clear time ≤ `par_time_s` + 25 % (metric `<stage>_clear_s`) |
| `test_naive_player_gets_trolled` | If `naive_dies`: holding run toward the exit dies and does not clear |
| `test_death_resets_traps_then_solution_clears` | After a death (naive, or forced), every trap is BEFORE with 0 live tweens, and the solution clears again |
| `test_restart_mid_route_then_solution_clears` | Restart halfway through the route → traps BEFORE → the solution clears |
| `test_timing_windows_and_difficulty_estimate` | Every take-off (`to X` followed by `hop`/`jump`) is shifted ±36 pt in 3 pt steps. The contiguous clearing range is the window, which must be **≥ 6 frames**. The declared difficulty must be within 1 tier of `DifficultyEstimator`. Fixed step only: it is skipped in `--realtime` and reported as skipped. |
| `test_level_runner_chains_saves_and_resumes` | Through the real `LevelRunner`: stages 1–2, quit, resume at stage 3 from the save, finish → level completed and saved |
| `test_templates_are_playable` | Every template has a working solution. Troll templates kill a naive run; the puzzle template cannot be cleared naively. |
| `test_bot_never_hangs_on_a_broken_route` | An impossible route ends as a timeout within a bounded number of frames (no validator softlock) |
| `test_soak_solutions_repeat_without_growth` | 4 rounds of every solution: node count flat, object count flat after warm-up |

### Level 001 results (fixed step, Phase 4.0)

| Stage | Bot clear | Par | Narrowest take-off window | Declared / estimated |
|---|---|---|---|---|
| s01 | 4.85 s | 5.0 s | 19 f | D1 / D1 |
| s02 | 4.70 s | 5.0 s | 26 f | D2 / D1 |
| s03 | 4.70 s | 5.0 s | 14 f | D2 / D1 |
| s04 | 9.28 s | 10.5 s | 14 f | D3 / D3 |
| s05 | 5.37 s | 7.0 s | 24 f | D3 / D4 |

Windows are capped by the probe span (±36 pt ≈ 27 f), so 26–27 f means "very generous".

## Writing a good solution

1. Use `to X` + `hop` for take-offs, so the window test can probe them. Avoid timing jumps with `wait` alone.
2. Prefer the **intended** route, not an exploit. If the bot finds an easier route, fix the stage.
3. Keep `naive_dies = true` for troll stages. Set it to false only when a naive run gets stuck rather than killed (moving exit, puzzle stages).
4. After changing geometry, re-run suite 19 and update `par_time_s` from the `_clear_s` metric (+10–20 %).

## Limits

- The bot replays one route. It proves the stage *can* be cleared, not that a human will find the route; that is what the device playtest is for.
- The timing-window probe moves take-off positions, not frame timings inside the air. It approximates human slack.
- The static reachability check ignores ceilings, so the dynamic run is the authority.
- Real-time (`--realtime`) runs repeat everything except the timing-window sweep.
