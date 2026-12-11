# Phase 4.1 Performance & Android QA Report — Batch 1 (Level 001–005)

Date 2026-12-11 · device OPPO CPH1933 (Snapdragon 665, Adreno 610, Android 11 / ColorOS V11.1, 720 × 1600, 60 Hz) · branch `feat/world-01-batch-01`.

Headless test results are in [PHASE_4_1_TEST_REPORT.md](PHASE_4_1_TEST_REPORT.md).

**Two builds were tested on the phone, and their results are kept apart:**

| Build | Code | What it was used for |
|---|---|---|
| **M6 build** | commit `4b7bfc5` (M6), debug APK | Full 25-stage playthrough, 149-death soak, frame time, memory, cold start, pause / resume, logcat, readability review (§2) |
| **Final M7 APK** | final Phase 4.1 code: M6 + Restart Stage fix for found stones, replay tool fix, rule-line patterns, test harness fix | Re-checks of every M7 change: Restart Stage on Level 004 Stages 2 and 4, Level 001 with the fixed replay tool, Level 005 Stages 1–5 after the rule-line change, a 56-death soak, frame time, memory, cold start, logcat (§3) |

Both were installed with `adb install -r` over the existing install. The save was kept (Main Menu progress 5 / 200 before and after), and progress was never reset. No APK, AAB or signing key is in the repository.

## 1. Summary

| Check | M6 build | Final M7 APK |
|---|---|---|
| Stages cleared on the phone | ✓ 25 / 25 | ✓ 13 stages replayed: Level 001 (5), Level 004 Stages 1–3 (to reach the checks), Level 005 (5); plus the Level 004 Stage 2 and 4 restart checks |
| Death / respawn | ✓ 149 deaths in 280 s, auto-retry every time | ✓ 56 more deaths in 105 s (counter 156 → 212), no stuck state |
| fps in play (QaPlay capture clock) | ✓ 58.8–60.0 for every stage | ✓ 59.6–59.9 for every run |
| SurfaceFlinger frame time | p50 16.7, p95 17.0, p99 17.2, max 33.4 ms; 2 of 877 frames > 25 ms | p50 16.7, p95 17.1, p99 17.3, max 33.2 ms; 2 of 895 frames > 25 ms |
| Memory (PSS) | 153.8 → 150.1 MB across 149 deaths | 183.2 → 150.6 MB in the first minute after a long session, then flat at 150.6 ± 0.1 MB |
| Cold start (`am start -W` TotalTime) | 4,108 ms | 3,102 ms (first start after the session); 1,379 and 1,411 ms (two warm repeats) |
| Restart Stage forgets found stones | ✗ found stones stayed visible (§2.2, item 4) | ✓ fixed: kept through a death, hidden by Restart Stage (Level 004 Stages 2 and 4) |
| Level 005 rule lines readable without colour | ◐ hue only | ✓ solid / dashed / beaded patterns with an ink edge and end caps (§4) |
| Logcat | ✓ no Godot error or warning; only OPPO system lines | ✓ no Godot error or warning across install, play, soak and three cold starts; one OPPO system line (`E RefClass: InvocationTargetException`) |
| Pause / resume / Exit to Map | ✓ | ✓ (pause → Exit to Map → "Leave this level?" shows the resume stage) |
| Save and unlock | ✓ "Level 00N+1 unlocked" at each level end; map 5 / 20; Main Menu 5 / 200 | ✓ unchanged by the install; Level 005 Complete shows "Level 006 unlocked" and Coming Soon |
| Debug overlay | ✓ off | ✓ off |
| Screen sizes | ◐ automated layout tests only (§5) | same |

No performance defect was found in M7. M7 found and fixed:

- one gameplay inconsistency (§2.2, item 4);
- one readability problem (§4);
- two tooling defects (§2.2, item 1, and the test-harness fix in the test report).

## 2. M6 build (commit `4b7bfc5`)

### 2.1 Final playthrough

Each stage is played on the phone by QaPlay. The bot's real input from the fixed-step trace (`trace_solution --inputs=1`) is replayed as a timed key script while the screen is captured at 60 fps. A stage counts as cleared only when the capture, or a guarded screenshot taken right after the run, shows the next stage (or the Level Complete card). Every tap and screenshot is guarded to our app being in the foreground.

Order: Level 004 Stages 4–5, Level 005 Stages 1–5, Level 001 (twice), Level 002, Level 003, then Level 004 Stages 1–5 again. The sweep started before an ADB drop (Level 004 Stage 1 passed at 59.4 fps). After reconnecting, the game had moved on by itself, so Level 004 was replayed in full.

| Level | Stages cleared | Deaths in the pass | fps (capture) | Notes |
|---|---|---|---|---|
| 001 The Floor Lies | 5 / 5 | 0 (second pass) | 59.0–60.0 | First pass: Stage 2 missed twice by replay drift, then cleared; Stage 4 replay ended early (tool defect, §2.2) |
| 002 Reactive Hazards | 5 / 5 | 0 | 59.2–59.9 | — |
| 003 Moving Blocks | 5 / 5 | 0 | 59.6–60.0 | — |
| 004 One Object, Multiple Meanings | 5 / 5 | 0 | 58.8–60.0 | — |
| 005 Control Rules | 5 / 5 | 0 | 59.7–60.0 | Stage 4 needed a second replay in the before-screenshot sweep; Stage 5 with the raw-button script (open-loop replay of flip lines, see M5) |

Wrong moves, memory marks, death and respawn, pause, Restart Stage and unlocks were played on the phone per level during M1–M5 (one milestone per level).

### 2.2 Findings

1. **`trace_solution --inputs=1` ended the replay script at the last input change, not at the exit.**
   - A route whose last step is a long hold (Level 001 Stage 4 is a single "run right") was released by the replay tail after about 2 s, so the device replay stopped on the pillar.
   - The game was fine.
   - Fix: the trace now prints a final `INPUTS` line that holds the last inputs until the frame where the bot's run ended (`wait 4.550` for Level 001 Stage 4).
   - Re-verified on the final APK (§3.1).
2. **Level 001 Stage 2 replay drift.**
   - The hop from the cracking ledge B to the top needs the take-off after the landing.
   - Two open-loop replays took off about 45 pt early (one or two frames of input drift before the ledge) and fell short.
   - A retry and the second full pass cleared it, and the final-APK pass cleared it first time.
   - Human timing for this jump is covered by the real-time test `03_traps.test_margin_s02_platform_takeoff_window` (passes).
   - Not a stage defect.
3. **ADB lost the phone** in the middle of the sweep (device still on USB). The user re-enabled it. No state was lost; the sweep restarted from Level 004.
4. **Restart Stage did not hide stones the player had found** (Level 004 Stages 2 and 4, `hidden_platform` with `keep_revealed`).
   - Keeping found stones through a death is intended (what you learned stays).
   - But by the approved rule, an active Restart Stage clears every memory mark, and the stones stayed visible.
   - Fix (approved): `HiddenPlatform.forget_memory()` forgets the reveal, so Restart Stage hides the stones again and a death still keeps them.
   - Regression checks are in `20_engine_foundation.test_hidden_platform_reveals_on_contact`.
   - Re-checked on the final APK (§3.1).

### 2.3 Frame time in play (SurfaceFlinger `--latency`, Godot SurfaceView)

| Window | Frames | p50 | p95 | p99 | max | > 25 ms |
|---|---|---|---|---|---|---|
| Level 005 Stage 3, intended route (moving hazard rows, jump-rule change, stage clear) | 877 | 16.7 ms | 17.0 ms | 17.2 ms | 33.4 ms | 2 |
| Phase 4.0 reference: map drags | — | 16.7 ms | 16.9–17.1 ms | 17.0–17.3 ms | 17.9 ms | 0 |

The two long frames fall in the stage-clear transition.

### 2.4 Death soak

| Run | Deaths | Duration | fps | PSS |
|---|---|---|---|---|
| soak1 | 42 (7 → 49) | 80 s | 59.8 | 150.5–152.0 MB |
| soak2 + soak3 | 107 (49 → 156) | 200 s | 59.8 | 149.3–150.9 MB |
| **Total** | **149** | 280 s | 59.8 | 153.8 MB before → 150.1 MB after |

Native heap went from 17.9 to 17.5 MB and graphics stayed at 41.8 MB across the soak. Each death fires the stage's reactive trap again and resets it, so the soak also covers 149 trap reset cycles on the device.

### 2.5 Cold start (debug build, `PERF_TRACE`)

| Metric | M6 build | Phase 3 |
|---|---|---|
| `am start -W` TotalTime | 4,108 ms | — |
| First frame drawn | 4,416 ms | — |
| First 10 s frame time p50 / p95 / p99 | 16.65 / 18.02 / 19.8 ms | 16.7 / 18.0 / 18.9 ms |
| Max frame | 77.6 ms (right after the first frame) | similar single spike |
| Static memory / video memory / objects (main menu) | 44.4 MB / 30.1 MB / 1,649 | — |

## 3. Final M7 APK

Built with `godot --headless --export-debug "Android"` after every real-time run had finished, so no build ran at the same time as a timing test. Installed with `adb install -r`: the first install date was kept and progress stayed at 5 / 200.

### 3.1 Re-checks of the M7 changes

| Check | Result |
|---|---|
| **Restart Stage, Level 004 Stage 2** | Took stones 1 and 2, then stood still until the decay dropped Nib into the spikes. After the respawn both found stones are still drawn. After Restart Stage (HUD button) every stone is hidden again and the death counter does not change |
| **Restart Stage, Level 004 Stage 4** | Landed on stone 1, then walked off into the pit. After the respawn stone 1 is still drawn; after Restart Stage it is hidden |
| **Level 001 with the fixed replay tool** | All 5 stages cleared in one pass with no new deaths (level counter 77 before and after). Stage 4 (one long "run right" through the collapse wave) now plays to the door; Stage 2 cleared first time |
| **Level 005 after the rule-line change** | All 5 stages cleared in one pass from the map card's replay, with no new deaths, in 1:31. Stage 4 cleared first time; Stage 5 used the raw-button script. After screenshots: `docs/screenshots/phase-4-1/rule_lines/after_l005_s01–s05.png` |
| **Rule-line readability on the phone** | Green (solid, with an ink edge), blue (dashed) and gold (beads on an ink string) differ by pattern, not only by hue. The 12 × 5 caps mark both ends of each line against the sky, the hills and the dirt walls. The lines sit in the same places as before and reveal no trap |

QaPlay capture fps for these runs: 59.6–59.9 (input lateness max 14 ms).

### 3.2 Frame time and memory

| Window | Frames | p50 | p95 | p99 | max | > 25 ms |
|---|---|---|---|---|---|---|
| Level 002 Stage 1 death soak (held right into the spikes, auto-retry) | 895 | 16.7 ms | 17.1 ms | 17.3 ms | 33.2 ms | 2 |

| Soak | Deaths | Duration | fps | PSS (every 10 s) |
|---|---|---|---|---|
| Level 002 Stage 1 | 56 (156 → 212) | 105 s | 59.7 | 183.2, 176.6, 176.1, 174.4, 168.3, 151.2, 151.0, 150.6, 150.6, 150.6 MB |

The soak began straight after a long play session (install, then Levels 005, 004 and 001). PSS fell as Android reclaimed memory from that session, then stayed flat at the M6 build's level: 150.6 MB, with native heap 21.3 MB and graphics 41.8 MB. Memory did not grow with deaths.

### 3.3 Cold start (debug build, `PERF_TRACE`)

| Metric | Run 1 (after the session) | Run 2 | Run 3 | M6 build |
|---|---|---|---|---|
| `am start -W` TotalTime | 3,102 ms | 1,379 ms | 1,411 ms | 4,108 ms |
| First frame drawn | 3,397 ms | 1,928 ms | 1,933 ms | 4,416 ms |
| First 10 s p50 / p95 / p99 | 16.61 / 20.50 / 22.80 ms | 16.69 / 19.27 / 21.73 ms | 16.64 / 19.10 / 20.89 ms | 16.65 / 18.02 / 19.8 ms |
| Max frame | 100.5 ms | 76.6 ms | 51.2 ms | 77.6 ms |
| Average fps / objects | 59.3 / 1,649 | 59.6 / 1,649 | 59.9 / 1,649 | — / 1,649 |

**How to read this table:**

- **Runs 2 and 3 are warm starts.** The APK pages were still in the file cache, so they are not comparable with the M6 cold start.
- **Boot is slightly slower than the M6 sample.** p95 / p99 are about 1–3 ms higher, and run 1 has one 100 ms frame.
- **This is boot only.** These numbers cover the first 10 s: main menu loading and the first draw. One sample per build varies about this much.
- **The rule-line change is unlikely to be the cause.** It draws only on Level 005, and the object count at the menu is identical (1,649).
- **Play is unchanged.** Frame time in play is the same as on the M6 build (§3.2).
- **Missing fields.** This phone cuts the logcat line at about 1 kB, so the trace's static / video memory fields were not captured this time.

## 4. Readability

WCAG contrast ratios of the Palette C gameplay colours. The phone's brightness was not changed; the ratios hold at any brightness.

| Pair | Ratio |
|---|---|
| Nib / sky · hill | 14.7 : 1 · 12.2 : 1 |
| Spikes / sky · hill | 12.1 : 1 · 10.1 : 1 |
| Terrain / sky | 5.9 : 1 |
| Grass edge / sky | 2.7 : 1 |
| Stone block / sky | 2.3 : 1 (plus an ink edge) |
| Ember / sky | 1.6 : 1 (plus an ink edge) |
| Background hill / sky | 1.2 : 1 (decor, intentionally quiet) |
| Memory mark (42 % ink) / sky · terrain · block | 2.4 : 1 · 1.4 : 1 · 1.9 : 1 (a reminder, not a warning) |
| Level 005 line colour / sky: blue · green · gold | 2.1 : 1 · 1.5 : 1 · 1.2 : 1 (on the M6 build this was all the line had) |
| **Level 005 line ink edge and caps (final)** / sky · hill · grass · terrain | **12.1 : 1 · 10.0 : 1 · 4.5 : 1 · 2.1 : 1** (on dirt walls the coloured core carries the line) |

Everything that can kill (spikes, hazard rows, ceiling spikes) is above 10 : 1, and so is Nib.

**Rule lines (fixed in M7, approved by the user).** On the M6 build the green and gold lines were almost as bright as the sky and the hills, so a player with red-green colour blindness might miss them. Each line now has:

- **its own pattern per rule colour**: green = solid core, blue = dashed core, gold = beads on a thin ink string;
- **a 1 pt ink edge** in the spike colour, the same edge the embers and blocks use;
- **a soft light halo** (28 % opacity) so the edge does not sink into dark terrain;
- **12 × 5 pt end caps** that mark where the rule line starts and stops.

What did not change and how it is guarded:

- No mechanic, trigger position, timing, physics or difficulty changed. A scene diff shows only the new `line_style` property.
- Suite 21 checks that every rule colour keeps one distinct pattern (`test_rule_lines_never_rely_on_colour_alone`).
- Pencil boards 41.1–41.5 were updated in the same way, and board 47 documents the rule.

Before / after screenshots are in `docs/screenshots/phase-4-1/rule_lines/`:

- `before_*`: the M6 build on the phone;
- `after_*`: the final APK on the phone;
- `pencil_before_*` / `pencil_after_*`: the Pencil boards.

## 5. Screen sizes

**No real multi-device testing was done in Phase 4.1.** The phone refuses `adb shell wm size`: ColorOS needs `WRITE_SECURE_SETTINGS`, which needs a developer option the user would have to switch on. No phone setting was changed. The user accepted the automated layout tests for Phase 4.1:

- `06_services.test_hud_layout_aspects`: HUD inside the safe area with no overlaps at 16:9, 19.5:9, 20:9, 21:9 and 4:3.
- `15_adventure_map`: every node reachable clear of the HUD at all aspects; the compact card at 844 × 390 and the full card at 1024 × 768.
- The validator's HUD rules (`EXIT_UNDER_HUD`, `SPAWN_UNDER_HUD`) on every stage, with the HUD footprint measured on the phone.
- Stage rendering on taller and wider screens:
  - The camera centres the 840 × 384 world.
  - Terrain touching the world edges bleeds 1,200 pt outward (`rect_terrain.gd`).
  - Each background hill fills 2,000 pt down.
  - So extra screen area shows ground, hills or sky, never a cut-off world.

**Real multi-device testing is on the mandatory QA list before any production release** (roadmap, Phase 6). It must cover at least a 16:9 phone, a tall 21:9 phone, a 4:3 tablet and a low-end device.

## 6. Limitations

- One phone, debug builds, one tester. Touch is replayed through the uhid keyboard, not real fingers.
- QaPlay replay is open loop: it proves the route works at device speed, not that every human timing works. Human timing windows are covered by the real-time margin tests.
- Level 005 Stage 5 needs a raw-button replay script. The fragile part is the replay of flip lines (a button change one frame early walks Nib the wrong way), not the stage.
- The final-APK re-checks covered the levels touched by M7 changes (001, 004, 005). Levels 002 and 003 were not replayed in full on the final APK: their code did not change after the M6 build, and Level 002 Stage 1 ran the 56-death soak.
- No thermal or battery measurement; no release build.
