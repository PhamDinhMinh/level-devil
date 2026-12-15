# World 01 · Batch 01 · R3 Godot implementation and test report

Phase 4.1.1, milestone R3 (2026-12-14). Branch `feat/world-01-difficulty-rework`.
Spec: [WORLD_01_BATCH_01_REDESIGN_REPORT.md](WORLD_01_BATCH_01_REDESIGN_REPORT.md) (R2.1) and Pencil board 50.

**Status: accepted.** All 25 stages are built and pass every headless check; the user played them on the OPPO (R4) and
accepted Level 001–005 on 2026-12-15. Closeout: [WORLD_01_BATCH_01_R4_ACCEPTANCE_REPORT.md](WORLD_01_BATCH_01_R4_ACCEPTANCE_REPORT.md).

Original status (2026-12-14): waiting at the Gameplay Review Gate.
The release APK is installed on the OPPO CPH1933 with the save kept. The user's own play (R4) is the verdict.
This report does **not** claim the game is harder than the reference: the evidence for that is the user's play,
which has not happened yet (§7).

## 1. Commits

| Level | Commit | Content |
|---|---|---|
| 001 Floor Lies | `e35fb61` | Reference room, Stage `art_style` / `world_rect`, TriggerZone LANDED / `max_speed` / `on_exit`, SlidingHazard start_hidden / stage2, HiddenSpikes tall, estimator player-reading factor |
| 002 Reactive Spikes | `a92d2b4` | Terrain `world_size` = room (legacy wall at x 840 removed), FallingBlock crush check (softlock fix), HiddenSpikes `reveal_on_fire`, estimator pursuers |
| 003 Moving Blocks | `44dfee8` | MovingBlock step keys `lethal` and `transient` |
| 004 Embers | `f63b7fc` | Pickup `disguise` |
| 005 Controls Lie | `adcaf05` | SlidingHazard `sink` / `emerge_after_fires`, ControlRule `toggle_require` |
| Perf harness, docs | this commit | Debug-only `r3` autoplay in `perf_trace.gd` (every R3 stage by its solution, per-stage frame times, timeouts on every wait); this report; backlog, roadmap, difficulty system |

Every stage is built by `tools/levels/build_batch01.py` from `tools/levels/batch01/lNNN.py`. Production
physics is untouched: R3 stages opt into P-S2 with `baseline_physics`; no tuning value was changed to make a trap work.

## 2. Test results (Mac, headless, fixed 60 Hz)

| Check | Result |
|---|---|
| Full suite (`tools/run_tests.sh`) | **341 tests, 7946 checks, 0 failed** |
| Validator (`validate_levels.tscn`) | 5 levels, 25 stages, **0 errors, 0 warnings** |
| Solution clears (suite 19, SolutionBot, real input only) | 25 / 25 |
| Designed wrong moves die (suite 21) | 25 / 25 stages, 2–4 wrong moves each; the solution clears again after each death and after a pause mid-trap |
| Naive held run dies | 20 stages. 004·2 and 004·5 stop safely at a wall or step; 005·2, 005·3 and 005·5 go the wrong way under reversed controls into a wall (all as designed) |
| Hole audit (suite 22), engine rework (24), reference room (25) | pass |
| Debug `r3` autoplay (LevelRunner, HUD, transitions, save on the perf file) | 25 / 25 cleared, 0 deaths, no timeout |

**Save, physics, controls and other levels.** Levels outside the redesign keep their scenes and legacy physics
(suites 02–07 run on legacy fixtures and production scenes). The save format is unchanged (version 3); the
autoplay never writes the real save. Touch arrows never swap (suite 24). No hint, badge or rule line is drawn
in any R3 stage (suite 21 now checks that every Level 005 line is unmarked).

## 3. Windows and tiers

Narrowest take-off window per stage (SolutionBot, P-S2 run 244 pt/s; frames at 60 Hz), against the tier floor
(D1–D3 8 f, D4 7 f, D5 6 f, D6 5 f):

| Stage | Tier | Take-off windows (f) | Other measured windows |
|---|---|---|---|
| 001·1 Early Floor | D3 | 11 | |
| 001·2 Landing Lies | D3 | 11, 8 | |
| 001·3 | D3 | 11, 12, 10 | |
| 001·4 | D4 | 14 | wave `first_delay` 1.10 s |
| 001·5 | D4 | 11, 16 | wave `first_delay` 1.0 s |
| 002·1 | D3 | 11, 8, 9 | |
| 002·2 | D5 | 11, 13, 8, 10 | jump under the roof measures 100 pt (card 86) |
| 002·3 | D4 | 11 | crawler 10.8 f (**user rule ≥ 7 f met**) |
| 002·4 | D4 | 13, 16, 11 | stall: 8 f survives, 10 f dies (**≥ 7 f met**) |
| 002·5 | D5 | 10, 11 | tide spare 36 f; wave2 8 f survives / 10 f dies |
| 003·1 | D3 | 9, 9, 11 | come-back ≈ 14 f |
| 003·2 | D4 | 10 | |
| 003·3 | D5 | 14, 11 | charge 14 f |
| 003·4 Ride and Dodge | D4 | 12 | **walk-back band 11 f** (≥ 8 f provisional rule met); dodge starts K1 28 f, K2 30 f — to verify on the phone |
| 003·5 | D5 | 10 | strip wait ≥ 16 f |
| 004·1 Ember Trail | D3 | 11 | |
| 004·2 Ember Bridge | D4 | 13, 18, 10 | |
| 004·3 Don't Jump Here | D3 | 18 | |
| 004·4 Stones Under Embers | D5 | 15, 13, 11, **7**, 14 | standing on S3 survives ≤ 16 f |
| 004·5 Embers Bite | D6 | 11, **6** | stair slack 18–21 f |
| 005·1 Mirror Start | D4 | 10, 9, 14 | |
| 005·2 Off-beat | D5 | 10, 9, 9, 10 | |
| 005·3 Jump Switch | D5 | 16, 16, 10, **8** | button presses 20 / 19 / 12 / 8 f |
| 005·4 Spring Legs | D4 | 11, 10, 18 | roof-gap bump 11.3 f |
| 005·5 Flip Lines | D6 | 14, 16, 18, 14 | the danger is the direction, not the jump |

Every stage meets its tier floor. **Estimator** (suite 19; declared vs. estimate): 11 match or ±1, 9 are 2 above
or below. The additive estimator was calibrated on the Phase 4.1 stages and over-counts layered R2.1 designs
(001·5, 003·1, 004·1 estimate D5–D6) or under-counts control stages (005·5 estimates D4 for a D6). The tier
of an R3 stage therefore comes from the R2.1 tier table; the hard rule is the window floor. The estimator gap
is recorded, not tuned away.

## 4. Deviations from the cards

| Stage | Card | Built | Why |
|---|---|---|---|
| 002·2 | pounce −96 | −60 | tuned in R3 against the measured jump under the roof (100 pt, card 86); the comment in `l002.py` still says −96 |
| 002·4 | (no forced stop) | block `trigger_delay` 0.35, crush check | a climber who does not stop is crushed; exposed a softlock, fixed in `falling_block.gd` |
| 003·1 | R delay 1.0 s | 0.65 s | come-back window was 36 f; 0.65 brings it to ≈ 14 f |
| 003·3 | job 1 | a push, lenient | recorded for R4 |
| 003·4 | dodge 8 f | band 11 f (`CLUSTER_G` 3000) | a wider ride extended the front, not the rear |
| 003·5 | pillar hold 0.6 s, wall crushes | hold 0.9 s; the wall parks a stalled Nib on the strip | the bait needed no wait at 0.6 |
| 004·1 | — | route jumps from the edge after H1 drops; H1's zone covers H1 (card text) | the old zone let an early jump land on H1 |
| 004·5 | E3 at 512 | 536 | after the drop from M2 no hop could clear an ember at 512 |
| 004·5 | "time the drop between two embers" | a non-stop climb reaches T4 ≈ 1.9 s after the line and drops free; the ember pairs block the drop only for a player who waits on T4 more than ≈ 1.4 s (≈ 60 f gaps) | the card's picture assumes ≈ 6 s; the real pressure is the stair chase (E4 reaches T3 ≈ 1.8 s). **Watch in R4** |
| 005·2 | flip line at 744 | grounded strip ending at 730 | from 744 the 8 f lock slid even a let-go Nib into S2; now letting go survives, holding the old key dies (card intent) |
| 005·3 | ≈ 7 f per row | 20 / 19 f for rows 1–2, 12 / 8 f for the last two | sink 0.5 s per card; rows 1–2 are more lenient than the card. **Watch in R4** |
| 005·5 | vertical lines on the far edges | grounded floor strips over each platform after shafts 1, 2 and 4 | a mid-air flip would throw Nib back into the shaft; any landing still fires the line |

## 5. Device: OPPO CPH1933

| Item | Status |
|---|---|
| Release APK | Built from `adcaf05` content (`--export-release`, arm64). No release keystore exists (store signing is Phase 6), so it is signed with the editor's debug key, the same certificate as the installed app (SHA-256 `778994c6…`), so `install -r` keeps the data. Package `dev.internal.leveldevil2.debug`, not debuggable. The APK is not committed |
| Install | `adb install -r`, 2026-12-14 17:58. Save backed up before (outside the repo). Save shows Levels 1–5 completed, so all five are open |
| FPS, frame time, RAM, stability | **Done 2026-12-15** after the user's play (with the Visual Trap Consistency fix): 25 / 25 cleared, 0 deaths, 57.6–59.4 FPS, p95 ≤ 20.3 ms, PSS 184–190 MB flat. See [WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md](WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md) §4 |
| 003·4 dodge on the phone | Played by the user in R4, accepted 2026-12-15 (W01-001 closed) |
| W01-002 flip lock on touch (005·2, 005·5) | Played on touch by the user, accepted 2026-12-15 (W01-002 closed; suite 28) |

Mac headless harness check (not a device number): no frame over 33 ms in any stage, object count 1 870–2 480
with no growth across 25 stages; 002·4 is the heaviest stage (382 nodes, the wave).

## 6. What changed in the engine (shared code)

- `TriggerZone`: `LANDED`, `max_speed`, `on_exit`.
- `SlidingHazard`: `start_hidden`, `rise_time`, `hide_at_end`, `stage2_*`, `sink`, `emerge_after_fires`.
- `HiddenSpikes`: `tall`, `visual_hazard`, `reveal_on_fire`.
- `MovingBlock`: step keys `lethal` and `transient` (transient stops are not solid for reachability).
- `FallingBlock`: kills on overlap while falling (no more Nib stuck in the floor).
- `Pickup`: `disguise` (a hazard in the collect look).
- `ControlRule`: `toggle_require`.
- `Stage`: `art_style`, `world_rect()`, `ROOM`, `REF_VIEW`; terrain `world_size` set to the room.
- `PerfTrace`: debug-only `r3` autoplay with a 20 s timeout on every wait.

All defaults keep the old stages unchanged (suites 02–07, 20).

## 7. Comparison with the reference

Not concluded. What the data supports so far:
- **Layers:** every R3 stage has at least as many trap layers as its reference stage (R2.1 table), and
  every one has a designed wrong move that dies (suite 21).
- **Windows:** 6–18 f, at or above the tier floor; the reference's windows were estimated 3–4 f tighter
  than P-S (R1.2). Tighter windows are not the goal: difficulty comes from surprise and reading.
- **Fairness:** no hint, badge, line or memory mark; no softlock (crush check, hole audit); every trap
  resets on death.
- **Open:** whether this is harder, more creative and fairer than the reference is decided by the user's play
  in R4, together with the stages flagged above (004·5 drop, 005·3 rows 1–2, 003·4 dodge, 003·3 job 1).

## 8. Gameplay Review Gate

**Update 2026-12-15.** The user played all 25 stages (gameplay good). Their one finding, visual tells on trap pieces,
is fixed in [WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md](WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md), which also holds the
OPPO performance pass. A new release APK is installed for the re-check.


**Closed 2026-12-15.** The user played the final release APK (touch controls fixed, Visual Trap Consistency
fixed) and accepted all 25 stages. The stages flagged in §4 and §7 (004·5 drop, 005·3 rows 1–2, 003·4 dodge,
003·3 job 1) are accepted as built. The comparison with the reference is the user's verdict from their play; this
report adds no measured "harder" claim beyond §3 and §7. Final regression and closeout:
[WORLD_01_BATCH_01_R4_ACCEPTANCE_REPORT.md](WORLD_01_BATCH_01_R4_ACCEPTANCE_REPORT.md).
