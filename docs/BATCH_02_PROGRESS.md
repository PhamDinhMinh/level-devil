# Batch 02 (Level 006–010) · implementation progress and handoff

Branch `feat/world-01-batch-02`. This file is updated after every level, so the work can move to another machine.
The design source of truth is [BATCH_02_STAGE_MAPPING.md](BATCH_02_STAGE_MAPPING.md). Its "Implementation log"
section lists every change made at implementation.

## Status

**Phase 4.2 CLOSED (2026-12-16).** The user accepted Level 006–010, including the re-review of Level 009 (Size
Dome 30 × 18, 009·2 fix). `feat/world-01-batch-02` is merged into `main`, tag `phase-4.2-complete`. Level 011–015 is
on hold until the mass-production workflow is optimised (user, 2026-12-16).


| Level | Stages | State | Commits |
|---|---|---|---|
| 006 Moving Platforms | 5 / 5 | Done: validator, bot, `--level=006` regression, OPPO, skip check, Pencil sync. R-ID audit 20 / 20 | 3f0f16e (code + docs), 3d14107 (Pencil) |
| VTC review | — | Done: collapsing-floor cracks removed (engine), 006·2 board seam fixed, rule + checklist + suite 27 test. See [BATCH_02_VTC_REVIEW.md](BATCH_02_VTC_REVIEW.md) | ab118af |
| VTC engine round 2 | — | Done: every trap's trigger→motion wait is silent (`pre_motion_tells` off); 003·4 K1/K2 wobble removed (0.15 s kept); cue at the motion; shared suite 27 wait sweep (23 traps) + per-kind fixtures. See review §11 | 2eaabfd (engine), e992da1 (Pencil) |
| 007 Springs | 5 / 5 | Done: validator 0/0, bot 5/5 (0 deaths), `--level=002-007` 383 tests 0 failed, `--level=007` after fixes 0 real fails (1 flaky count, see log), OPPO in the QA app (LEVEL 007 CLEAR, 0 deaths), skip check, R-ID audit 20 / 20. Fixes: 007·1 A1 spikes x 960–1056, A2 SpringTrap `scoop`; 007·5 A2 spikes on the landing module. Pencil 60.7 synced (.pen waits for Cmd+S) | see git log |
| 008 Teleport Tiles | 5 / 5 | Done: validator 0/0, bot 5/5 (0 deaths), `--level=008` 387 tests 0 failed (also in a clean worktree), skip check, R-ID audit 23 / 23. Fixes: 008·4 rest chunk under the last reform (a held run cleared it), 008·3 A2 6 spikes, 008·5 door tile 42 pt (window). Engine: Teleporter `on: signal`, `free_feet_near`, `can_hurt` for deadly exits, TrapBase `fire_count`, validator warp edges. OPPO (QA app) 5 / 5 cleared. Pencil 60.8 synced and committed | see git log |
| 009 Size Domes | 5 / 5 | Done: validator 0/0, bot 5/5 (0 deaths), `--level=009` 391 tests 0 failed, Suites 27 / 30 green, skip check, R-ID audit 21 / 21. Engine: BodyDome `crush` / `revert_time` / `reach_rects`, rising `collapse_wave`, wall `hidden_spikes`, per-spring launch in the validator. OPPO (QA app) 5 / 5 cleared; Pencil 60.9 synced 2026-12-16 | see git log |
| 010 Door Games | 5 / 5 | Done: validator 0/0, bot 5/5 (0 deaths), `--level=010` 391 tests 0 failed, Suite 30 35 / 35, skip check, R-ID audit 19 / 19. Engine: MovingExit `hop_arcs` / `hop_times` / `hop_open`, MovingBlock `stand_time`, PuppetDoor `marks`; validator open slide / puppet exit / decoy spring. OPPO (QA app) 5 / 5 cleared; Pencil 60.10 synced | see git log |

After 010:
- full fixed regression and Suite 27: **done** (see the Handoff);
- FPS, RAM and trap lifecycle on the device: **done** 2026-12-16 (`r3 6-10`, 25 / 25);
- release APK via `adb install -r` (keep the save): **installed** 2026-12-16, save kept;
- report in `docs/`: [BATCH_02_QA_REPORT.md](BATCH_02_QA_REPORT.md) (complete).

Then **stop at the Gameplay Review Gate**: the owner plays all 25 stages. No merge to main and no Level 011+.

## Per-level checklist

1. Spec in `tools/levels/batch02/lNNN.py`, then `python3 -I tools/levels/build_batch01.py N`.
2. Validator: `godot --headless --path . res://tools/levels/validate_levels.tscn`. It must show 0 errors and 0
   warnings.
3. Regression: `tools/run_tests.sh -- --level=NNN --out=lNNN`.
4. Device play, in the **QA app only**: `tools/android/qa_app.py`. The procedure is in
   [ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md).
5. Skip check.
6. Log the fixes in the mapping doc's Implementation log, with an R-ID audit.
7. Sync the Pencil board. The owner saves with Cmd+S, then the `.pen` gets its own commit.
8. Commit as the repo identity, with no AI attribution, then push.

## Working notes (solution bot and routes)

- `to X` picks its direction when it starts. If Nib is already past X, the bot walks back. Use `hop`, or
  `jump N` then `dir 0`, and take off past each landing. A landing slides ≈ 25 pt after `dir 0`.
- Added spikes that pop after a landing must sit on the landing module. A running Nib is still over the next
  module when they pop, so he could never outrun them.
- A chase must not be slower than the run (244 pt/s), or the validator warns `CHASE_SLOW`.
- Every tag must come from the GameplayTags vocabulary, or the validator reports `TAG_UNKNOWN`.
- QaPlay script files take one step per line; pipe-joined scripts crash `QaPlay.compile`. A 1.5 % time stretch
  can be needed on the device.
- Headless Godot runs restart the adb server: reconnect with `adb connect <device>`.
- VTC: no picture or sound change before a hidden trap moves. Every `shake_time`, `wobble_time`, blink or
  `twitch_time` is an invisible delay. A new trap kind with a wait overrides `pre_motion_time()`, uses
  `_wobble_or_wait` / `_announce_*`, and adds a fixture to suite 27's `_kind_fixtures()`. Check device
  frames by eye, as well as suite 27.

## Handoff (2026-12-16: at the Gameplay Review Gate)

**Update 2026-12-16, dome size:** the owner rejected the stretched dome (1d0f4c2: too big). The dome is now a fixed
30 × 18 pt mound, measured on the original for both floor and ceiling domes, and **trigger = mound** by the owner's
choice. That is a gameplay change for Level 009. The geometry moved so each dome is reached as before (QA report,
"Dome look"; mapping, "Dome trigger 30 × 18"). Pencil `.pen` committed as 6fae778. Then 009·2 was fixed: the take-off edge rises only with R's revert and the
last gap is 96 pt, which closes the tiny hop over R and the 370 f walk-through shortcut. Gameplay is otherwise
unchanged. **Next: the owner's final Level 009 review.** The new `.pen` changes for 009·2 wait for Cmd+S.

**Update 2026-12-16 afternoon:** the owner played Level 006–010 and **accepted the gameplay**. Their one request,
a cleaner size-dome look from the original, is done (visual only; see "Dome look" in the QA report) and installed
on the OPPO for the owner's visual check. Still no merge to `main` and no Level 011+.

Device QA, Pencil and the release install are done; the game is open on the OPPO. **Waiting for the owner** to
play all 25 stages of Level 006–010. Results: [BATCH_02_QA_REPORT.md](BATCH_02_QA_REPORT.md).

Done on 2026-12-16 (all on `feat/world-01-batch-02`, pushed):
- QA-app replays 008·3–010·5 cleared (010 needed per-stage open-loop time stretch, see the report);
- device perf / RAM 006–010 with the debug `r3 6-10` autoplay (perf_trace now takes a level range and unlocks the
  earlier levels on the perf save); 25 / 25, 0 deaths;
- Pencil board 60.9 rebuilt to the built 009 geometry (renderer R2.1), `.pen` saved by the owner, own commit;
- release APK rebuilt, signed (cert `778994c6…`), main save backed up to `~/ld2-save-backup-20261216-1023.json`,
  `adb install -r` Success; menu shows CONTINUE · LV 007, 6 / 200 as before.

Next, only after the owner's play: fix what the owner reports (no difficulty cut, no trap removed, VTC), then the
owner decides on merge to `main` and Level 011+. Not allowed until then: merge to `main`, Level 011+.

Gotchas from this session:
- The release build is not debuggable: `run-as` on the main app is refused after the release install. Back up the
  save **before** installing (done); check the save afterwards on the main menu.
- Open-loop QaPlay replays drift per stage on the OPPO: try waits ×1.008 / ×1.015 / ×1.022 per stage from a fresh
  `seed L S`; the HUD pips (y 44) tell the current stage.
- `r3` autoplay needs a QA build with `[editor] export/convert_text_resources_to_binary=false` (temporary edit of
  `project.godot`, restored after the build), or the bot has no solution.

## Previous handoff

### Handoff (2026-12-15 evening: moving to the home machine)

Everything needed to continue is in the repository; no chat history or local Claude memory is needed. Read
`CLAUDE.md`, then [SESSION_CONTINUITY_NOTES.md](SESSION_CONTINUITY_NOTES.md) (all standing rules, decisions,
tools and gotchas that were in the office machine's local memory), then this section.

### Done (committed and pushed on `feat/world-01-batch-02`)
- All 25 stages of Level 006–010 are built in Godot: specs `tools/levels/batch02/l006.py`–`l010.py`, data
  `data/levels/l006.tres`–`l010.tres`, scenes `scenes/stages/l006/`–`l010/`. R-ID audits 20 / 20 / 23 / 21 / 19
  RETAINED, every ADDED item present, no trap removed or eased, no hint added. Every change made at
  implementation is in the Implementation log of [BATCH_02_STAGE_MAPPING.md](BATCH_02_STAGE_MAPPING.md).
- Engine extensions for 007–010 with Suite 30 tests (35 / 35), plus the `fire_count` fix that restored the frozen
  005·3.
- Headless end-of-batch QA, last run on the 010 commit (code has not changed since, so it need not be rerun):
  `--level=001-010` 395 tests, 9965 checks, 0 failed (Suite 27 7 / 7, Suite 30 35 / 35, 09_lifecycle and
  10_trap_stress green; 13_soak skipped, realtime only); validator 10 levels / 50 stages, 0 errors / 0 warnings;
  bot 25 / 25 with 0 deaths; skip checks all fail as intended.
- Device QA in the QA app: Level 006 and 007 all stages, 008·1–2.
- Report: [BATCH_02_QA_REPORT.md](BATCH_02_QA_REPORT.md) (device sections still open).
- Pencil: boards 60.6 (committed 3d14107), 60.7 and 60.8 synced in the editor; see below for the `.pen` state.

### Still open
1. **Device QA** (the OPPO refused adb at the office: wireless debugging off). QA-app replays of 008·3–5,
   009·1–5, 010·1–5; FPS / RAM / trap lifecycle for 006–010.
2. **Release install** on the OPPO with `adb install -r` (keep the save; back it up first).
3. **Pencil board 60.9 geometry** (60.10 is fully synced; 60.9 notes are synced). Redraw the 009 rooms to the
   built spec `tools/levels/batch02/l009.py` (board x = room x + 152; same element names in every cell of a
   stage, so one name → rect map per stage can be applied to all four cells; after resizing a terrain frame,
   set its inner `body` / `surface` / `edge` rectangles to the frame width):
   - 009·1: Floor 48–624 (top 528), Lower 624–1248 (top 576), Low ceiling bottom 459 (+ its spikes at 459),
     Ceil2 x 480–624 bottom 372, ceiling dome 504,372 96×48, pit spikes 4 from x 624, Block x 984–1080 bottom
     500 with 4 spikes, last dome 1020,564 24×12;
   - 009·2: StartA 48–192, Hole 192–288 (48 tall crumble), CeilC x 168–264 bottom 420, pit floor y 672
     (x 288–912) + gap floor 1080–1152 at 672, spikes at 657, Hood bottom 468 (+ spikes), domes at 108 / 192,420
     48×48 / 948;
   - 009·3: new layout (upper floor x 528–1248 at y 288, divider x 492–510 full height, shaft x 510–528 with lid,
     lower floors 408–608 and 848–1248 at 576, crack 608–632, widen 632–800, edge 800–848, lip x 48–168 top
     336 with the door at x 150, T-stems x 204 / 252 top 594, thin dome 744,264, wide dome 872,552);
   - 009·4: floor 48–384 at 576, B1–B3 at x 384 / 480 / 576 tops 528 / 480 / 432, B4 672–768 top 384, open gap
     768–960, shelf 960–1248 top 384, dome 168,552, carpet from the left wall;
   - 009·5: see the 009·5 solids in the spec (chamber x 240–720, gate hole x 340–360, lid 640–684, spring at
     662,594, lintel x 1056–1152 bottom 176, ceiling dome 384,490 96×48).
   Then the owner presses Cmd+S and the `.pen` gets its own commit.
4. Fill the device sections of the QA report, update this file, commit and push.
5. Open the game on the phone and **stop at the Gameplay Review Gate**: the owner plays all 25 stages.

Not allowed until the owner says so: merge to `main`, Level 011+.

### Resume order on the home machine
1. `git fetch && git checkout feat/world-01-batch-02 && git pull --ff-only`; check `git status` is clean and
   `git config user.name` is `minhpd`.
2. Tool check: Godot 4.7.2 (+ export templates 4.7.2), JDK 17, Android SDK (build-tools with `apksigner`,
   platform-tools). On a fresh clone: `python3 -I tools/setup_android_preset.py` (creates the git-ignored
   `export_presets.cfg`). Optional smoke check, only if the toolchain is new: the validator (no full regression
   needed — no code changed since it passed).
3. Phone: enable wireless debugging (or USB). The IP will differ from the office (`192.168.52.140`):
   `adb connect <ip>:5555`, `adb devices`. Remember that every headless Godot run drops the Wi-Fi link.
4. QA app: `python3 -I tools/android/qa_app.py build && … install`, then per stage `seed L S`, `launch` and the
   QaPlay replay (`trace_solution --inputs=1` gives the script). Order: 008·3–5, 009·1–5, 010·1–5. Never use the
   main app for these.
5. Device FPS / RAM / trap lifecycle (006–010), as in the R3 perf pass (debug build, `r3` autoplay, PERF_R3
   lines in logcat, `dumpsys meminfo`), never while the owner plays.
6. Pencil 60.9 / 60.10 sync (Pencil must have `design/level-devil.pen` open), ask the owner for Cmd+S, commit
   the `.pen` on its own.
7. Build, sign and install the release APK (next subsection).
8. Fill the QA report's device sections; update this Handoff; commit and push; open the game; stop at the
   Gameplay Review Gate.

### Building and signing the release APK
The APK is **not** in git (`build/` is ignored). Build it again on the home machine:

```sh
python3 -I tools/setup_android_preset.py          # once per clone
mkdir -p build
godot --headless --path . --export-release "Android" build/level-devil-2-b02-release.apk   # unsigned: no release keystore
APKSIGNER=~/Library/Android/sdk/build-tools/37.0.0/apksigner                              # any recent build-tools
$APKSIGNER sign --ks "$HOME/Library/Application Support/Godot/keystores/debug.keystore" \
  --ks-pass pass:android --key-pass pass:android --ks-key-alias androiddebugkey \
  --out build/level-devil-2-b02-release-signed.apk build/level-devil-2-b02-release.apk
$APKSIGNER verify --print-certs build/level-devil-2-b02-release-signed.apk | grep SHA-256
```

- Package `dev.internal.leveldevil2.debug`, arm64. The editor's debug keystore and its well-known `android`
  passwords are the standard Godot / Android debug values, not project secrets; the keystore file itself is never
  committed.
- **Keep the save:** `adb install -r` only works over the installed app if the certificate matches. The installed
  app is signed with the **office Mac's** debug key, certificate SHA-256
  `778994c6e2da256ba793a60aa87ec58f5ae29ee122607b171f82de58ab53a2de`. A home machine has its own debug keystore
  with a different certificate, and the install fails with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`. **Never uninstall
  the main app to get around this** (that deletes the owner's save). Options, owner's choice:
  copy the office `debug.keystore` to the home machine by a private local means (USB drive, not cloud, not git),
  or wait and install from the office machine.
- Before installing, back up the main save into a local folder outside the repo (read-only, never write to it):
  `adb exec-out run-as dev.internal.leveldevil2.debug cat files/save.json > ~/ld2-save-backup-$(date +%Y%m%d-%H%M).json`
  (the save is `files/save.json`, the same path `qa_app.py` uses for the QA app), then
  `adb install -r build/level-devil-2-b02-release-signed.apk`. If `run-as` is refused (a release build is not
  debuggable) or the file is empty, do not install: report it to the owner first.

### Pencil state at the handoff
- Committed at the handoff (after the owner's Cmd+S): boards 60.7 and 60.8 synced; 60.10 fully synced (010·1
  two-tooth sets and door anchors, 010·2 pads in the field at top 552 and field from x 324, 010·3 lip / Tier1 to
  1152 / bed from 1080 / Bump2 at 720, 010·4 floors at 576 / pit 624 / stone stem, 010·5 layout 48 pt lower
  with an open far gap) and its notes; 60.9 notes synced, 60.9 geometry still open (see "Still open" 3).
  If `git status` shows `design/level-devil.pen` modified on arrival, it was not saved before the commit: ask
  the owner.

### Working gotchas
- Bot `launched` also matches a bounce that is still rising: put a `wait` before it.
- Bot `aim X` steers onto a spring the player can see (used in 007·5).
- zsh `noclobber`: write scratch files with `>|`.
- Headless Godot restarts the adb server: `adb connect <ip>:5555` afterwards.
- More in [SESSION_CONTINUITY_NOTES.md](SESSION_CONTINUITY_NOTES.md) §3.
