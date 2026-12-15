# World 01 · Batch 01 · R4 acceptance and Phase 4.1.1 closeout

Phase 4.1.1, milestone R4 (the user's Gameplay Review Gate), 2026-12-15. Branch `feat/world-01-difficulty-rework`.
Before this: [R3 test report](WORLD_01_BATCH_01_R3_TEST_REPORT.md),
[Visual Trap Consistency report](WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md),
[Touch Controls Review](WORLD_01_TOUCH_CONTROLS_REVIEW.md).

**Status: accepted. Phase 4.1.1 is closed.**

## 1. The user's verdict

On 2026-12-15 the user played the latest release APK on the OPPO CPH1933, confirmed that the touch controls sit
right, and formally accepted Level 001–005. Approved as the foundation:

| Area | What is approved | Where it is specified |
|---|---|---|
| Gameplay | All 25 stages of Level 001–005 as built (R3 + Visual Trap Consistency fix) | [R3 report](WORLD_01_BATCH_01_R3_TEST_REPORT.md), board 50 |
| Physics | P-S2 | [PHYSICS_TUNING.md](PHYSICS_TUNING.md) |
| Camera | REF: fixed room per stage, 1280 × 720 play area, death shake | [Camera report](WORLD_01_CAMERA_REFERENCE_REPORT.md) |
| Art | G2 Sunset Mint, decorative brick margin walls, character and object scale | board 49, [g2-final](research/r2-0/visual-polish/g2-final/README.md) |
| HUD | Minimal: Pause, 5 stage pips, Restart | board 49 |
| Touch controls | Reference layout: 174 × 72, x 219 / 453 / 1206 px, y 618, full-height zones | [Touch Controls Review](WORLD_01_TOUCH_CONTROLS_REVIEW.md), suite 28 |
| Visual Trap Consistency | Disguised pieces look like terrain until they fire; mandatory for all 200 levels | [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §3, suite 27 |
| Trap Engine | The current components and triggers | [TRAP_CATALOG.md](TRAP_CATALOG.md) |

Level 001–005 is frozen: no more redesign and no further difficulty increase. Stages flagged in R3 for a closer
look in R4 (003·3 job 1, 003·4 dodge, 004·5 drop, 005·3 rows 1–2) are accepted as built.

What this report does **not** claim: a measured "harder than the reference" result. The evidence is the user's own
play of both games and the per-stage layer counts and windows in the R3 report (§3, §7).

## 2. Backlog

Reviewed in [WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md) ("Phase 4.1.1 closeout").

- **Closed (16):** W01-001 … W01-007, W01-010 … W01-014, W01-017, W01-019, W01-020 — each with its evidence
  (fix commit and suite, or the user's play and decision).
- **Still open (6):** W01-008, W01-009, W01-016, W01-018 (unchanged); W01-015 (no dedicated P-S2 test per
  trap yet, so not marked fixed; deadline now "before a Phase 4.2+ stage uses one").
- **New:** W01-021 multi-device QA of the touch controls and camera on aspects other than 20:9, moved to Phase 6
  (mandatory multi-device QA), with a smoke check in Phase 4.5 if a second device is available;
  W01-022 R3 build deviations not yet drawn back on board 50, Phase 4.5.

## 3. Final regression before the merge

Run on the Mac, headless, on the tip of `feat/world-01-difficulty-rework` with these docs.

| Check | Result |
|---|---|
| Full fixed-step suite (`tools/run_tests.sh`, 29 suites) | **352 tests, 8301 checks, 0 failed** (wall time 70 s) |
| Validator (`validate_levels.tscn`) | **5 levels, 25 stages, 0 errors, 0 warnings** |

**One failure found and fixed on the way.** The first full run failed one check,
`06_services.test_hud_layout_aspects` on 4:3: "all HUD elements inside the safe area" reported Left, Right and Jump.
This was a stale expectation, not a game bug. The approved touch layout (`8854514`,
[Touch Controls Review](WORLD_01_TOUCH_CONTROLS_REVIEW.md) §6) deliberately puts the buttons in the band under the
room on screens taller than 16:9, outside the play area, while this older check still required every HUD element to
sit inside the play area. The targeted run for `8854514` did not include suite 06, so the failure was not seen then.
The test now holds the touch buttons to the device safe area and keeps the HUD icons (Pause, Restart, pips) inside
the play area; overlaps are still checked, and suite 28 checks the button layout on 7 aspects. Confirmed: the check
fails without the change and passes with it. No game code changed.

Not re-run, as agreed: the full real-time suite and the soak. Nothing since the last runs changed the engine,
physics, save or lifecycle (the last code change, `8854514`, touched only the touch controls and had its own
targeted run). The one failure found was a stale test expectation (above), not a regression in gameplay, physics
or lifecycle, so it does not call for the long runs.

## 4. Pencil

`design/level-devil.pen` on disk is identical to the committed version `5e221da` (touch controls at the reference
layout, board 50 room overlay); there is no unsaved change to commit.

## 5. Next

Merge into `main` (fast-forward), tag `phase-4.1.1-complete`, then Phase 4.2 (Level 006–010) on
`feat/world-01-batch-02` under the Reference-first, Additive Difficulty Upgrade rules.
