# Performance Report

Date 2026-12-07 · Godot 4.7.2 · Compatibility renderer (OpenGL) · **macOS desktop only**.

**Scope:** these numbers are for a desktop Mac. They say nothing about Android performance, which has not been measured (no device). Do not quote them as mobile results.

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

## Exit-time engine messages

Every run ends with "N resources still in use / RID allocations leaked at exit" for fonts, shaped text and a few textures. They come from the static font cache in `UiTheme` (`static var _fonts`) and the theme merged into `ThemeDB`, which live until process exit by design. They don't grow during play (node/object counts above stay flat). Clearing the cache on exit would silence them; low priority.

## Not measured

- Android: FPS, frame pacing, thermals, battery, memory, startup time, APK size.
- Low-end desktop GPUs, Windows, Linux.
- Long sessions (> 10 min) on any platform.
