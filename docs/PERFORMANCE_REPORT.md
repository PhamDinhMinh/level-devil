# Performance Report

Date 2026-12-07 · Godot 4.7.2 · Compatibility renderer (OpenGL) · **macOS desktop only**.

**Scope:** the Phase 2 sections are for a desktop Mac. Phase 2.1 (first section below) adds measurements from **one Android phone with a debug build**. Neither is a general Android performance result.

## Phase 3 (2026-12-09)

Main Menu cold start, navigation stress, a 20-minute device map session and a 60-minute headless soak: see [PHASE_3_PERFORMANCE_REPORT.md](PHASE_3_PERFORMANCE_REPORT.md). Headline: the menu is interactive ≈ 2.05 s after process start on the phone, the worst start frame dropped from 165 ms to ≈ 52 ms, and PSS is flat across navigation cycles.

## Phase 2.1 (2026-12-09)

### Cold start on device (OPPO CPH1933, Android 11, 1600 × 720, debug APK)

Method: `autoload/perf_trace.gd` (first autoload) records marks, spans and per-frame wall times. Each run: `am force-stop` → `am start -W` → autoplay (launcher → Level 001 Stage 1 → clear → Stage 2) on a separate save file. 10 runs per variant. Raw traces in `docs/perf/coldstart_before/` and `coldstart_after/`; aggregation `tools/perf_aggregate.py`.

| Median of 10 | Before | After (threaded next-stage warm-up) |
|---|---|---|
| `am start` TotalTime | 1,521 ms | 1,544 ms (1 outlier at 2,147; min 1,490) |
| Process start → first autoload | 1,049 ms | 1,042 ms |
| Autoload `_init` → boot scene (engine load) | 536 ms | 515 ms |
| Project autoloads (theme 20, fonts 18, save 9, registry 3, locale 3, audio 1) | ≈ 55 ms | same |
| Launcher ready → first frame | 42 ms | 54 ms |
| Stage 1 load when pressing Play | 40 ms | 0 ms |
| Stage 2 load inside the transition | 38 ms | 0.1 ms |
| Frame time p50 / p95 / p99 | 16.7 / 19.0 / **48.4** ms | 16.7 / 19.3 / **24.2** ms |
| Average FPS over the run | 57.8 | 58.3 |
| Worst frame (frame 1, launcher build behind the splash) | 156 ms | 165 ms |
| Static / video memory | 39.4 / 32.5 MB | 39.5 / 32.5 MB |

Findings: most of the ~1.5 s start is engine startup before project code. The two gameplay-visible hitches (64 ms on Play, 48 ms in the stage transition) were stage loads; a `ResourceLoader.load_threaded_request` warm-up of only the *next* stage removed them. No bulk preloading. The frame-1 launcher build is deferred (not gameplay). The 583 ms macOS frame below was not re-measured: windowed Mac runs were dropped in favour of the device.

### Long sessions

| Run | Result |
|---|---|
| Headless Mac soak, 20.2 min, 29 Level 001 runs (+116 deaths, 174 restarts, 87 pause/settings/confirm sequences, 58 language switches, 29 save reloads) | Nodes, objects, resources, orphans flat. Static memory +0.66 MB total (0.025 MB per run, mostly two steps): potential risk, not a confirmed leak. Details: [REGRESSION_TEST_REPORT.md](REGRESSION_TEST_REPORT.md) |
| Device UI soak, 20.3 min, 56 `adb` input loops, 57 deaths | Same process throughout, no crash/ANR/script errors. PSS 188 → 177 MB over the sampled last 12.5 min, native heap flat ≈ 62 MB |

### Trap tween retention

Hidden Spikes left cycling 1,000 times without a reset retained every finished Tween (3,999 refs, ≈ 2.3 KB per cycle) until the next reset. Fixed by pruning finished tweens; see [TRAP_ENGINE_ARCHITECTURE.md](TRAP_ENGINE_ARCHITECTURE.md).

### Exit-time messages

Fixed. Every suite run now exits with no "resources still in use", RID or ObjectDB leak messages. Causes were the static font cache, the theme merged into `ThemeDB`, and audio playbacks still in the mixer at quit. Note for future code: in Godot 4.7 a script with a `static var` stays referenced at exit and brings the warnings back (this happened once more during 2.1 and was removed).

## Machine

Apple M2, macOS, display 1920 × 1080 @ 60 Hz, window 1688 × 780 (2× the 844 × 390 canvas), vsync on, FPS limit setting 60.

## Gameplay run (real time, windowed)

Source: `tests/qa/qa_capture.tscn -- --only=perf`. The input bot plays Level 001 stages 1 → 5 through the LevelRunner (HUD, transitions, traps, Level Complete) while every frame is sampled. Output: `tests/output/perf.json`. Three cold-start runs on the final code; each completed the level with 0 deaths.

| Metric | Run A | Run B | Run C |
|---|---|---|---|
| Duration / frames | 32.6 s / 1923 | 32.6 s / 1924 | 32.1 s / 1930 |
| **FPS (average)** | **59.1** | **59.1** | **60.0** |
| Frame time p50 / p95 / p99 | 16.67 / 17.38 / 17.75 ms | 16.67 / 17.24 / 18.97 ms | 16.66 / 17.27 / 17.76 ms |
| Frame time max | 583 ms | 586 ms | 36 ms |
| Frames over 20 ms | 9 | 14 | 8 |
| Physics step p50 / max | 0.65 / 24.7 ms | 0.51 / 22.1 ms | 0.65 / 20.3 ms |
| Static / video memory | 41.3 / 21.7 MB | 41.3 / 21.7 MB | 41.3 / 21.7 MB |
| Nodes in tree / orphan nodes | 92 / 0 | 92 / 0 | 92 / 0 |
| Draw calls (last frame) | 30 | 30 | 38 |

**Where the slow frames are.** Run C logged each frame over 20 ms with its index: 46, 152, 328, 659, 989, 1595, 1733, 1929 (20–36 ms). Frames 328, 659, 989, 1595 and 1929 line up with the stage changes and Level Complete predicted from the stage clear times plus the 0.8 s transitions. In other words, they are stage loads during the fade-to-black, where a dropped frame isn't visible as a gameplay hitch.

**The ~585 ms frame.** It happened once in runs A and B and not in C. The A/B runs didn't record frame indices. It looks like a cold-start cost (first stage load, font and shader setup), but this is **not confirmed**. Next step: preload the stage scenes and warm the fonts on the launcher, then re-measure.

**Conclusion:** on this Mac, gameplay holds 60 FPS (p99 ≤ 19 ms) and physics takes well under 1 ms per step at the median. Slow frames cluster at stage loads; one cold-start stall is still open.

Earlier perf runs that failed to complete the level were a bot issue: focus changes release all inputs by design, and the bot didn't re-press. Fixed: the bot now re-asserts held actions every frame, like a thumb kept on a button.

## Death / respawn stress (100 deaths)

Source: `test_04_death.gd::test_stress_100_deaths`. It ran headless in real time; 1 death in 10 is a real hazard death by walking into spikes, and the rest are direct `die()` calls.

| Metric | Value |
|---|---|
| Deaths counted | 100 / 100 (each once) |
| Respawn: hit → control (game time) | 566.7 ms every time (34 frames) |
| Respawn: wall clock, median / max | 566.7 / 570.3 ms (target ≤ 650 ms). In the full real-time suite run, with another Godot process running at the same time: 566.9 / 603.5 ms |
| Nodes before / after | 75 / 75 |
| Objects before / after | 1767 / 1767 |
| Static memory delta | +26 KB |
| Save writes during the 100 deaths | 0 (persisted on the next checkpoint) |
| Leftover trap tweens | 0 |

## Other checks

| Check | Result |
|---|---|
| Stage transition | 0.80–0.82 s (fade out 0.2 + banner 0.4 + fade in 0.2), inputs released, control on the next stage |
| Pause / resume | Tree paused, player frozen, inputs released; no stuck input after resume |
| Focus loss (window / app) | Auto-pause and input release (`NOTIFICATION_APPLICATION_FOCUS_OUT`, `NOTIFICATION_WM_WINDOW_FOCUS_OUT`). Save flushed |
| FPS limit 30 | `Engine.max_fps = 30`; physics stays at 60 Hz, so gameplay is identical |
| Headless suites | 77 tests: ≈ 2 s fixed-step, 8.1 min real time |

## Exit-time engine messages (Phase 2, fixed in 2.1)

Every run ended with "N resources still in use / RID allocations leaked at exit" for fonts, shaped text and a few textures. They come from the static font cache in `UiTheme` (`static var _fonts`) and the theme merged into `ThemeDB`, which live until process exit by design. They don't grow during play (node/object counts above stay flat). Clearing the cache on exit would silence them; low priority.

## Not measured

- Android beyond one phone and a debug build: release build, low-end devices, thermals, battery, multi-device frame pacing. (APK size, debug: 29.9 MB.)
- Low-end desktop GPUs, Windows, Linux.
- Sessions longer than 20 minutes (Phase 3 adds a 60-minute headless soak).
