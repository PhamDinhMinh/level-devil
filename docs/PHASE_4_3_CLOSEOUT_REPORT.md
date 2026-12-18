# Phase 4.3 · Batch 03 (Level 011–015): closeout report

Branch `feat/world-01-batch-03` (from `main` `bd5fd33`, tag `phase-4.2.1-complete`), pushed, **not merged**.
Written 2026-12-18 for the owner's closeout review. The merge to `main`, the tag `phase-4.3-complete` and Batch 04
(Level 016–020) wait for the owner's approval of this report and of the font images (§3).

## 1. Result

| Item | Result | Evidence |
|---|---|---|
| Design Gate G14 | **Approved by the owner, 2026-12-18**: "Tôi chính thức duyệt Design Gate G14 cho Batch 03, Level 011–015. Giữ nguyên toàn bộ gameplay đã nghiệm thu." | [BATCH_03.md](BATCH_03.md) gate table |
| 25 / 25 stages QA'd | Yes (table §2) | owner playtest 17 Dec (all 25), owner re-checks, home re-test, difficulty probe, 9-stage manual QA, device replay |
| Gameplay unchanged since approval | Yes: the closeout changed only the UI display font and docs | `git diff` of the closeout commits |
| Full regression | **GREEN: 466 tests, 13 284 checks, 0 failed** (1 skipped as before), 245.8 s, on the font commit | `qa_scope.py batch` (`tests/output/scope_batch.json`, local) |
| Level 001–010 gameplay unchanged | Yes: their scenes and `.tres` are byte-identical to `main` (`git diff origin/main` empty); `build_batch01.py 1-10 --check` and `1-15 --check` clean; suites 1–31 green; device replay 001–010 50 / 50 | §4 |
| Release build clean | Yes for solutions and QA data (§5) | `qa_app.py check-release` |
| OPPO performance / memory / regression | **75 / 75 stages (Level 001–015) cleared with 0 deaths**, average 59.2 fps (lowest stage 56.9), PSS 177–187 MB flat over 12 min | `tests/output/device_play_1-15.json` (local), §6 |
| Pencil, spec, code, docs in sync | Yes | §7 |

## 2. QA per stage (25 / 25)

Every stage has (a) a spec solution cleared by the bot headless (suite 19) and on the phone (device replay), (b) its
wrong routes dying (suite 19), (c) the VTC check (suite 27), (d) the tolerance / feasibility probe
([BATCH_03_DIFFICULTY.md](BATCH_03_DIFFICULTY.md)), and (e) the owner's hands:

| Level | Owner playtest 17 Dec | Owner re-check / re-test | Manual QA 18 Dec |
|---|---|---|---|
| 011 | all 5 played; fixes applied | home re-test 18 Dec (011·4 low tunnel by owner decision) | 011·2 OK (kept), 011·5 OK |
| 012 | all 5 played; 012·4 "quite good", 012·5 "ok" | 012·2, 012·3 OK (17 Dec evening); 012·3 pedestal tests | 012·5 OK |
| 013 | all 5 played; 013·3 ok | 013·4 HUD chip fix (look only) | 013·1, 013·2 (not too easy), 013·4 OK |
| 014 | all 5 played; 014·5 ok | auto-run, pit and button fixes checked | 014·1, 014·4 OK |
| 015 | all 5 played; 015·2/3/4 ok | 015·1 door fire, 015·5 bar restyle checked | 015·1 OK |

Difficulty probe: 16 BALANCED, 9 NEEDS MANUAL REVIEW → all 9 confirmed OK by the owner; none TOO EASY / TOO STRICT.

## 3. UI font: "the 5 looks like an S" (closeout item, owner 2026-12-18)

**What was found.** The S-like 5 is Pixelify Sans's own glyph (the UI "display" role, bold): map level nodes ("15"
read "1S"), PLAY / CONTINUE buttons ("01S"). Silkscreen (the "pixel" role: map header, progress, pause line) already
draws a square-topped 5. So the requested "digits in Pixelify Sans, letters in Silkscreen" would have spread the
S-like 5 to every Silkscreen label; it was **not** applied.

**What was done instead** (same goal, no layout change): `art/fonts/PixelifySansLD-Bold.ttf`, built by
`tools/fonts/make_pixelify_ld.py` = Pixelify Sans at wght 700 (what the UI used) with only the 5 redrawn on the
font's bold pixel grid (square top bar, straight left stem, middle bar, bowl, bottom terminal). Every other glyph,
the 5's advance width, ascent / descent and the import settings are identical, so text widths, baselines and layout
do not move. Family renamed "Pixelify Sans LD" (SIL OFL 1.1, no Reserved Font Name). Silkscreen is unchanged. The
theme's "display" role loads it (`ui/theme/ui_theme.gd`); it covers Adventure Map, menus, buttons, HUD and Pause
(they all take their fonts from that one role). Suite 06 (font coverage) green.

Before / after on the OPPO (QA app): [compare_before_after.png](screenshots/phase-4-3/font-5/compare_before_after.png),
full screens `map_before/after.png`, `menu_before/after.png`, `pause_after.png` in the same folder.

Pencil: only 9 Pencil texts use Pixelify Sans and the one with a 5 is a board label, not a UI mock-up; the boards
keep the stock fonts as design reference. No Pencil change.

**Owner decision needed:** approve the new 5 (or keep the old font: revert one line in `ui_theme.gd`).

## 4. Level 001–010 unchanged

- Scenes / `.tres` of 001–010: byte-identical to `main` (`git diff origin/main -- scenes/stages/l001…l010
  data/levels/l001…l010.tres` is empty); `build_batch01.py 1-10 --check`: "all outputs match the specs".
- Engine files shared with 001–010 did change for Batch 03 (23 files: saw, bumper, control rule, moving block /
  exit, trigger zone, stage, terrain, HUD, theme, player). New behaviour is switched on per stage where the specs
  ask for it (for example `Stage.hud_solid_progress`); the frozen stages are covered by suites 1–31 (all green) and
  by the device replay 001–010 (50 / 50, 0 deaths).

## 5. Release build

`godot --export-release "Android"` (unsigned: there is no release keystore on this Mac; signing is Phase 6), then
`qa_app.py check-release`: **no QA data** (`qa/` excluded); the QA APK is flagged as expected (rc 1). Inside the APK:

| Looked for | Result |
|---|---|
| Spec solutions (`qa/levels/*.json`, solution lines in level data) | absent (no `qa/`; strings like `jump 30` / `to 640` found nowhere) |
| `tests/`, `tools/`, `docs/`, `design/` | excluded by the preset filter |
| QA autoplay / device replay hook | code present in `autoload/perf_trace`, **disabled in a release build** (`autoplay_request` needs `OS.is_debug_build()`; suite 14) |
| `SolutionBot`, validator, difficulty estimator (`core/validation/*.gdc`) | **present as code** (class names referenced by `perf_trace`), unreachable in release; same as Batch 01 / 02 |
| Design text in level data (`goal`, `mechanic`, `tags`) | present in `data/levels/*.res`, never displayed (no hint UI); same as Batch 01 / 02 |

Backlog proposal (not done, Phase 6 store build): exclude `core/validation/` and the design strings from the store
export.

## 6. OPPO device pass (CPH1933, Android 11, QA app, 2026-12-18 11:39–11:56)

Device replay `qa_app.py play 1-15` (frame-synchronised SolutionBot inside the QA app; the player's save, the QA
save and the main app untouched): **75 / 75 cleared with 0 deaths**. Average fps per level 58.6–59.6; lowest single
stage 005·1 56.9 (frozen level, same range as Phase 4.2.1). `dumpsys meminfo` every 15 s (48 samples): PSS 177–187
MB, no growth over the run (no leak across 75 stage loads).

## 7. Sync

| Layer | State |
|---|---|
| Specs → scenes / `.tres` / QA json | `build_batch01.py 1-15 --check` clean |
| Specs → `docs/BATCH_03.md` | `batch_report.py --check` clean |
| Specs → Pencil board 70 | all 25 cards re-placed from the specs (text hash = spec JSON), 013·4 opaque HUD chip; `.pen` saved by the owner (`2f563df`, `8bd4054`); Design Gate PNGs re-exported |
| Docs | `CLAUDE.md`, `BATCH_03.md`, `HANDOFF_BATCH_03.md`, `SESSION_CONTINUITY_NOTES.md`, `LEVEL_PRODUCTION_GUIDE.md`, this report |

## 8. Merge plan (waits for the owner)

`main` is still `bd5fd33`, the branch's base, so the merge is a **fast-forward** (64+ commits, no conflicts).

1. Owner approves this report and the font images (§3).
2. On the final commit: `python3 tools/qa_scope.py batch` (GREEN), `build_batch01.py 1-15 --check`,
   `batch_report.py 11-15 --doc docs/BATCH_03.md --check`.
3. `git checkout main && git merge --ff-only feat/world-01-batch-03` (no rewrite, no force), identity check,
   `git push origin main`.
4. Tag `phase-4.3-complete` on that commit, push the tag.
5. Update `CLAUDE.md`, the roadmap and the handoff for Batch 04 (Level 016–020) and stop there for the owner.

Nothing in steps 3–5 runs without the owner's go.

## 9. Open items carried forward (record only)

- Deferred UNKNOWNs approved at the gate (BATCH_03.md D-table), e.g. 013·4 nub contact, 014·4 auto-run.
- Probe "stuck" 013·3 / 015·4 = timed-script desyncs (D10).
- Release export: validation code and design strings (§5), for the Phase 6 store build.
