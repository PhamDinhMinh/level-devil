# Phase 4.1 Implementation Report — Batch 1: Level 001–005

Branch `feat/world-01-batch-01`, from the Phase 4.0 branch (tag `phase-4.0-complete`). **Approved by the user on 2026-12-11 and merged into `main` by fast-forward (together with Phase 4.0), tag `phase-4.1-complete`.** Phase 4.2 (Level 006–010) has not started, and reference Levels 6–10 have not been researched.

Phase 4.1 replaces the prototype Level 001 and adds Levels 002–005: **25 new stages**, built in Godot from the Pencil designs approved at the Final Design Gate (2026-12-10), plus the engine, UI and tools they need.

## 1. Milestones

| Milestone | Commit | Result |
|---|---|---|
| Research Gate | `c737fb8`, `1be2aac` (tag `batch-01-research-gate`) | All 25 stages of reference Levels 1–5 cleared on the phone; analysis and upgrade proposals in [BATCH_01_RESEARCH_REPORT.md](BATCH_01_RESEARCH_REPORT.md) |
| Engine foundation | `eea2ca7` | `moving_block`, `hidden_platform`, `pickup`, `control_rule`; suite 20 |
| Design Gate | `781975e` … `54bed25` (tag `batch-01-design-gate`) | 25 stage boards, Palette C Bright Hills, official Nib, Troll First / Fair Second, Compact Level Card; approved by the user |
| M1 Level 001 "The Floor Lies" | `7b66ae1` | 5 stages; memory marks; save schema v3; debug launcher for L001–L005 |
| M2 Level 002 "Reactive Hazards" | `87a3ae1` | 5 stages; HUD rules in the validator |
| M3 Level 003 "Moving Blocks" | `73e7ea3` | 5 stages; carry-aware reachability; bot pause handling |
| M4 Level 004 "One Object, Multiple Meanings" | `ddf7d7f` | 5 stages |
| M5 Level 005 "Control Rules" | `251a931` | 5 stages; rule lines; control changes in the difficulty estimate |
| M6 UI polish | `4b7bfc5` | Compact Level Card, Bright Hills background hills, readable HUD progress chip |
| M7 Full QA and reports | this commit | Fixed, real-time and soak runs; final 25-stage playthrough, 149-death soak, frame time, memory and logcat on the phone (M6 build); Restart Stage now hides found stones (`hidden_platform`); replay trace fix; Level 005 rule lines readable without colour (pattern, ink edge, caps; Pencil boards 41.1–41.5 and new board 47); test-harness fix; final APK re-checked on the phone; reports |

Every milestone was committed and pushed as the user's Git identity with no AI attribution. No APK, AAB, keystore or secret is committed.

## 2. The 25 stages

Built by `tools/levels/build_batch01.py N` from the Python specs in `tools/levels/batch01/l00N.py` (one source of truth for geometry, traps, memory marks, solution, difficulty and tags). `validate_levels`: 5 levels, 25 stages, **0 errors, 0 warnings**.

| Level | Theme | Stages (D tier) | Target |
|---|---|---|---|
| 001 | The Floor Lies | Soft Ground (D1), Landing Lies (D1), Moving Hole (D2), Don't Stop (D2), Last Laugh (D2) | D1–D2 ✓ |
| 002 | Reactive Hazards | Jump Bait (D2), Two Minds (D2), Pick a Shaft (D3), Climb Chase (D3), Tide (D3) | D2–D3 ✓ |
| 003 | Moving Blocks | Lift (D2), Tunnel Pusher (D3), Rail Stones (D3), Ride and Dodge (D4), Closing Wall (D4) | D2–D4 ✓ |
| 004 | One Object, Multiple Meanings | Ember Trail (D3), Ember Bridge (D3), Don't Jump Here (D3), Stones Under Embers (D4), Embers Bite (D4) | D3–D4 ✓ |
| 005 | Control Rules | Mirror Line (D3), Off-beat (D3), Jump Switch (D4), Spring Legs (D4), Flip Lines (D5) | D3–D5 ✓ |

The tier never rises by more than one between consecutive stages. `collapse_wave` is used at D2 only in 001 · 4, as the approved conditional exception (tag `tier_exception`); its default minimum tier stays D3, and no trap's default difficulty was lowered. Level and stage names are in English and Vietnamese.

Every stage follows **Troll First, Fair Second**: the first visit looks ordinary, the warning comes at the trigger, and a **Memory Mark** stays afterwards. Memory Mark rules, as approved: shown only after the trap fires; kept through death and respawn; cleared by Restart Stage, a stage change or leaving the level; never saved; visual only (no collision or timing change).

## 3. What was implemented

### 3.1 Engine

- **New traps** (`eea2ca7`): `moving_block` (step sequence, push, carry, crush, hold zones, loop), `hidden_platform` (reveal on contact, keep, vanish, dodge), `pickup` (collect or hazard, meaning change, drift; no currency), `control_rule` (reverse, jump disabled or remapped onto traps, jump strength, toggles on landing or on one-shot lines, badge above Nib, swapped touch arrows).
- **Memory marks** on `TrapBase` with marks for collapsing floors (cracks), shifting gaps and moving blocks (rail), sliding hazards (groove) and falling blocks (outline).
- **Trap additions:** spikes in four directions; `nervous_floor` recover; `sliding_hazard` twitch and linear motion; `moving_exit` chained hop; `moving_block` rider-only hold zones; `control_rule` trigger-only lines drawn as coloured bands.
- **Global player physics, Nib's sprite, hitbox and animation are unchanged.** All control changes are per stage, through `control_rule`; `PlayerTuning` is untouched.
- **Restart Stage and found stones (M7 fix, approved):** an active Restart Stage hides `hidden_platform` stones the player had found (`keep_revealed`), like memory marks; a death still keeps them.
- **Rule lines readable without colour (M7 fix, approved):** `control_rule` lines get a `line_style` per rule colour (green solid, blue dashed, gold beads), a 1 pt ink edge in the spike colour, a soft light halo and 12 × 5 pt end caps. Drawing only: no trigger, timing, physics or difficulty change; the Level 005 scenes differ only by the new `line_style` property.
- **Save schema v3:** the old-layout Level 001 best time and run are cleared because the stages changed; completion, stages, deaths, unlocks and chests are kept.

### 3.2 Visuals and UI

- Palette C Bright Hills gameplay tokens, grass top on terrain, stone look for blocks, ink edge on embers, dark spikes.
- Bright Hills background hills (decor only, placed from a hash of the stage id, so every stage has its own stable skyline).
- HUD progress chip on a panel so the stage pips stay readable over terrain.
- **Compact Level Card** on screens under 400 pt tall (all phones in landscape): 272 × 64, level badge, status line, 5 stage pips, flat 48 × 48 play / restart tile, no close button; placed above or below the node and clear of the chest. Taller screens keep the full card.

### 3.3 Validation and tools

- Validator: `EXIT_UNDER_HUD` and `SPAWN_UNDER_HUD` with the HUD footprint measured on the phone; reachability follows landed blocks, block carries and the strongest jump rule of the stage.
- Difficulty estimate: counts only traps that can kill; +1 for 3+ chained dangerous traps; +1 / +2 for control changes. Every estimate is within one tier of the declared tier.
- SolutionBot: follows reversed controls, `press` holds raw buttons, frames do not count while paused.
- `trace_solution`: `--inputs` (QaPlay replay script, now ending with a hold up to the run's end), `--pause_at`, death cause.
- Debug launcher: jump to any stage of Levels 001–005 (debug builds only).
- Test harness (M7): `19_gameplay_bot.test_timing_windows_and_difficulty_estimate` now recognises the runner's `--mode=realtime` argument and skips itself in real time as intended (it ran for hours in real time before); it still gates the fixed-step run.

## 4. Tests and QA

- **Automated (final code):** fixed step 273 tests, 5,886 checks, 0 failed; real time all passed (suites 00–18 and 19–21 in two runs); 20-minute soak passed with flat memory; validator 0 errors, 0 warnings. Details in [PHASE_4_1_TEST_REPORT.md](PHASE_4_1_TEST_REPORT.md). 43 new tests, mainly suite 20 (engine foundation) and suite 21 (every wrong move of the 25 boards, memory marks, pause mid-trap, rule lines not colour-only).
- **Per level on the phone (M1–M5):** intended solution, wrong moves, softlocks, death, respawn, memory mark, pause, resume, Restart Stage, save and unlock, comparison with the Pencil board, difficulty and timing. Not only the solution bot.
- **Final QA on the phone, M6 build:** all 25 stages cleared; 149 deaths in a soak with flat memory; 59–60 fps; frame time p99 17.2 ms in play; clean logcat; no debug overlay.
- **Final QA on the phone, final M7 APK:** Restart Stage on 004 · 2 and 004 · 4 (found stones kept through a death, hidden by Restart Stage); Level 001 in one pass with the fixed replay tool; Level 005 in one pass after the rule-line change, rule lines readable; 56 more deaths with flat memory (150.6 MB); p99 17.3 ms in play; clean logcat; save kept by `install -r` (5 / 200). Details: [PHASE_4_1_PERFORMANCE_REPORT.md](PHASE_4_1_PERFORMANCE_REPORT.md), which keeps the two builds apart.

## 5. Deviations from the approved boards

All are small build-time adjustments found by device QA; each keeps the board's idea.

| Stage / screen | Change | Why |
|---|---|---|
| 002 · 4 Climb Chase | Top ledge and door moved beside the landing block (door x 240) | The gameplay HUD covered the designed door spot (the boards do not show the HUD) |
| 002 · 5 Tide | The step beside the fake door sinks flush while the spike tide passes, then rises back for the way up | Standing on the step would skip the designed shelter in the deep pit |
| 003 · 4 Ride and Dodge | Exit ledge and lift one tile lower; ceiling stubs 3 tiles long; drop zones ahead of their clusters | HUD band, and the falling clusters must hit a still rider but let a short walk dodge (windows ≈ 10 f and 12 f) |
| 004 · 4 Stones Under Embers | Door position adjusted; stones 1 and 3 moved apart (tiles 14 and 12) | A hidden stone sat directly above another, so the intended jump hit an invisible ceiling |
| 005 · 2 Off-beat | Beat hops of 14 frames instead of full hops | With full hops the "old beat" wrong move did not die |
| 005 · 4 Spring Legs | Second spring line half a tile left | So the spring jump cannot clear the ceiling spikes |
| Compact Level Card | Completed state shows the best time, not "best N deaths"; no tap-through to a stage list | Death totals are lifetime per level; there is no stage list screen |

## 6. Known issues and limits

Fixed in M7: Level 005 rule lines relied on colour alone (now pattern + ink edge + caps), and Restart Stage kept found stones visible.

1. **Jump button ring over Nib's feet at right-side spawns** (e.g. 005 · 2, spawn x 768): the touch control overlaps the character for the first second. Cosmetic; the HUD rules check doors and spawns against the top HUD only.
2. **Pickups are counted per life:** collected embers come back after a death, and the HUD shows the current life's count.
3. **Death totals** on the HUD and Level Complete card are the level's lifetime total from the save (Phase 3 behaviour); REPLAY does not reset them.
4. **Holding a direction through a flip line** in 005 · 5 is harmless: held input overrides the flipped velocity at once, so it is not used as a wrong move.
5. **QaPlay replay is open loop:** flip and reverse stages need raw-button scripts; a one-frame drift can miss a tight jump (seen once on 001 · 2). This is the test tool, not the game.
6. **No real multi-device testing.** Screen sizes other than the phone's 20:9 are covered by the automated layout tests only (accepted for Phase 4.1; ColorOS refuses `wm size`). Real multi-device testing is mandatory before a production release (roadmap, Phase 6).
7. **Bot and reachability limits:** the bot proves the intended route and the declared wrong moves, not that no shortcut exists; reachability ignores ceilings.
8. One phone, debug build, one tester; no human playtest by other players yet.

### Stages that need polish

Tracked with priorities and acceptance criteria in [WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md) (W01-001 … W01-009). Summary:

| Stage | What to look at |
|---|---|
| 001 · 2 Landing Lies | The take-off from the cracking ledge B has a tight window (the open-loop replay missed it twice on the phone). The real-time margin test passes; confirm with human players |
| 003 · 4 Ride and Dodge | Dodge windows of about 10 and 12 frames under the falling clusters, below the approved 14 f minimum: **P1, raise to ≥ 14 f in Phase 4.5** (W01-001) |
| 004 · 2 Ember Bridge | The decay rhythm (a stone every 0.85 s) is the whole stage; check that first-time players read the embers as markers in time |
| 005 · 2 Off-beat | Jump button ring over Nib's feet at the right-side spawn (known issue 1) |
| 005 · 5 Flip Lines | Holding a direction through a flip line is harmless (known issue 4), so the finale's trap is softer than on the board for players who hold: **P1 before any stage reuses flip lines** (W01-002); D5 timing should be playtested |
| 002 · 5 Tide | The sinking step (a build deviation, §5) should read as intended to new players |

## 7. User approvals

- Research Gate (2026-12-10): 1:1 themes with the reference levels, batch 1 difficulty curve, engine foundation scope.
- Design Gate review (2026-12-10): official Nib restored; Troll First / Fair Second; Palette C chosen and completed; soft cream Nib outline only on dark backgrounds; flat Play button.
- **Final Design Gate (2026-12-10):** the 25 stages; Palette C Bright Hills; dark spikes; official Nib with no outline on Bright Hills; Compact Level Card with the flat Play button; Troll First, Fair Second; `memory_mark`; `collapse_wave` at D2 only for 001 · 4; trap default difficulty not lowered.
- Build instructions: continue through M1–M7 without asking per level unless blocked; do not change global player physics or Nib; commit and push per milestone; do not merge `main`; stop after Phase 4.1.
- M7 (2026-12-11): the Hidden Platform Restart Stage fix and the replay tool fix; the Rule Lines readability change (pattern, ink edge, caps; Pencil and Godot in sync); automated layout tests accepted for screen sizes in Phase 4.1, with real multi-device testing mandatory before production.

## 8. Pencil file

The Pencil file approved at the Final Design Gate is committed (`54bed25`): boards 37.0–41.5 (25 stages), 42 (palettes), 43 (compact card), 44 (Nib check), 45 (warning rule), 46 (Palette C).

Changed in M7 (approved): boards 41.1–41.5 draw the Level 005 rule lines with the new patterns, ink edge and caps, in sync with Godot; new **board 47** documents the rule-line rule (one pattern per colour, never colour alone). Exports: `design/screenshots/batch01/41_*.png`, `47_l005_rule_lines.png`; before / after in `docs/screenshots/phase-4-1/rule_lines/`.

**Differences between Godot and the Pencil boards** are the build deviations of §5 (002 · 4, 002 · 5, 003 · 4, 004 · 4, 005 · 2, 005 · 4 and the compact card's status line). They are not drawn back into the boards. The boards also do not show the gameplay HUD or the touch controls, which is why some door spots moved.

## 9. Next

Phase 4.1 is approved and merged (closeout 2026-12-11). Open items are tracked in [WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md) and handled in Phase 4.5. QA from Phase 4.2 follows the cadence in [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md#qa-strategy-from-phase-42). Phase 4.2 (Level 006–010) starts only when the user asks.
