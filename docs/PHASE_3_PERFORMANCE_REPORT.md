# Phase 3 Performance Report

Date 2026-12-09 · Godot 4.7.2 · Compatibility renderer · branch `feat/meta-ui-adventure-map`.

**Scope:** one Android phone (OPPO CPH1933, Android 11, 1600 × 720, 20:9) with a **debug** APK, plus headless runs on the development Mac (Apple M2). Nothing here is a release-build or multi-device result. Phase 2.1 numbers come from [PERFORMANCE_REPORT.md](PERFORMANCE_REPORT.md).

## Cold start (device)

Method: `autoload/perf_trace.gd` marks and per-frame times. `am force-stop`, then a launcher start, on the user's real save (read only, no autoplay). There are **3 runs**, not 10: the Phase 2.1 autoplay path (launcher → Level 001) no longer matches the release start (Main Menu), so these runs stop at the menu. Raw traces are in `docs/perf/phase3_coldstart/run{1,2,3}.json`.

| Metric | Phase 3: run 1 / 2 / 3 | Phase 2.1 (median of 10) |
|---|---|---|
| Process start → first autoload (`perf_trace_init`) | 1,125 / 1,125 / 1,097 ms | 1,042 ms |
| Autoloads `_init` → boot scene ready | 581 / 629 / 628 ms | ≈ 555 ms (to `boot_scene_ready`) |
| Project autoload work (theme 19.5, fonts 17.4, save 3.9, locale 3.6, registry 3.0, audio 0.9) | ≈ 48 ms | ≈ 55 ms |
| **First frame drawn** | **1,787 / 1,830 / 1,809 ms** | 1,832 ms (launcher) |
| **Main Menu ready (interactive)** | **2,044 / 2,104 / 2,050 ms** | — (no menu in 2.1) |
| Worst frame | 51 / 53 / 53 ms (the frame after `menu_ready`: first draw of the menu art) | 165 ms (frame 1, launcher build) |
| Frame time p50 / p95 / p99 over the first ~10 s | 16.7 / 18.0 / 18.9 ms (median of runs) | 16.7 / 19.3 / 24.2 ms |
| Average FPS over the first ~10 s | 59.8 | 58.3 |
| Static / video memory | 41.4 / 30.1–32.2 MB | 39.5 / 32.5 MB |
| Objects at the report | 1,637 | — |

Reading:

- The engine start before project code is unchanged (≈ 1.1 s). Project autoloads stay under 50 ms.
- The menu is interactive about 2.05 s after process start. That is ≈ 220 ms later than the Phase 2.1 launcher, because the menu fades in from the splash colour and builds its scenery. The first frame itself is no later.
- The worst start frame dropped from 165 ms to ≈ 52 ms. It is the first draw of the menu scenery, behind the fade.
- The Phase 3 p95/p99 window is the idle menu, not gameplay, so it is **not** directly comparable with the Phase 2.1 gameplay run.
- Static memory is +1.9 MB: map registry, more strings, menu art.

## Navigation stress (device)

40 cycles of World Overview → Adventure Map (W01) → World Overview, driven by `adb input tap`.

| Sample | Total PSS |
|---|---|
| Before | 182,658 kB |
| Cycle 10 | 186,805 kB |
| Cycle 40 | 186,617 kB |

Result: PSS settles after the first cycles (texture and shader caches) and is then flat. There were no Godot errors in logcat and the process ID was the same throughout.

## Device map session (20 min)

57 loops in 20 minutes, driven by `adb input`. Each loop does a fast fling left and right, Recenter, taps Level 001 (opens the card), Back, taps the right-edge arrow, a diagonal drag, then Worlds → W01 card. Taps are blind, so some loops landed on the World Overview instead (the arrow tap hits a locked world card there, which shows a toast). Every loop returns to the W01 map through the W01 card, so the session mixes map, card, overview and world switches.

| Loop | 5 | 15 | 25 | 35 | 45 | 55 |
|---|---|---|---|---|---|---|
| Total PSS (kB) | 185,853 | 185,390 | 185,473 | 185,336 | 184,910 | 184,023 |

Result:

- PSS is flat to slightly down: −1.8 MB over the session.
- The process ID was the same throughout (no crash or restart), and the app finished on the W01 map in a normal state.
- logcat had no `godot` error lines from the app process. Some lines were collapsed by Android's `chatty` filter, so the log is not complete. A burst of OEM system services restarting at 16:53 is unrelated to the app.

## Headless long session (Mac, 60 min)

`TEST_TIMEOUT=4200 tools/run_tests.sh --realtime -- --suite=13_soak --soak=60`, real time and headless, on code from `ab3a885`. Each cycle does:

- a full Level 001 bot run;
- 4 deaths, 6 restarts, and 3 × pause → settings → back → exit confirm → back → resume on Stage 3;
- EN → VI → EN with a live HUD;
- a save flush and reload.

| Result | Value |
|---|---|
| Duration / cycles | 60.0 min / 86 cycles, 7 / 7 checks passed |
| Totals | 86 levels, 344 deaths, 516 restarts, 258 pause sequences, 172 language switches, 86 save reloads |
| Nodes after each cycle | 23 every time; 0 orphan nodes |
| Objects after each cycle | 1,730 every time (slope 0.0 per cycle) |
| Resources | 90 every time |
| Static memory | 34.31 → 36.74 MB (+2.43 MB; fitted slope 0.031 MB per cycle, under the 0.05 limit) |
| Exit | 4 ObjectDB instances (RefCounted) reported at exit; no "resources still in use" |

**Static memory shape.** There is a slow creep of ≈ 0.006 MB per cycle, plus four steps of +0.12, +0.24, +0.47 and +0.94 MB at cycles 7, 15, 31 and 62. Steps that double at doubling cycle counts are the signature of one growing container reallocating, not of leaked objects (objects, nodes and resources are constant).

**Diagnosis.** Accelerated fixed-step runs repeated one part of the cycle at a time (scratch suites, not committed):

| Part repeated alone | Static memory |
|---|---|
| Level 001 bot run | flat (160 cycles) |
| Deaths | flat (±0.2 MB sawtooth from audio buffers) |
| Restarts | slow growth with doubling steps (≈ 0.2 KB per restart) |
| Pause → Settings → back → exit confirm → back → resume | **+31 MB over 1,222 cycles**, doubling steps |
| Language switch + save reload | ≈ 2 KB per cycle |

Narrowing down from there:

- A SettingsScreen grows static memory with or without its pages, icons or locale connection.
- A bare `Control` that enters and leaves the tree leaves ≈ 32 bytes. One that never enters the tree, and `Node`, `Node2D` or `Sprite2D` in the tree, leave nothing.
- The same happens in an **empty Godot 4.7.2 project** with no project code: 30,000 `Control` in/out of the tree gives +0.94 MB; `Node2D` gives +0.00 MB. Turning accessibility off (`--accessibility disabled`) does not change it.

**Conclusion:**

- This is **engine-side growth of ≈ 32 B per Control instance that enters the tree**, in one container that doubles its capacity, which explains the steps.
- It is not a leak in project code. Objects, nodes and resources are flat.
- A Settings open (≈ 100 controls) costs ≈ 6 KB. A whole hour of the soak costs ≈ 2.4 MB. Gameplay itself (the Level 001 run) does not grow.
- On the device, PSS was flat over the 40-cycle and 20-minute sessions (PSS cannot resolve kB-level changes).
- Not verified on a release export template.
- If it matters later:
  - reuse long-lived UI (keep one SettingsScreen and hide/show it) instead of rebuilding it;
  - report it upstream with the minimal project (`Control.new()` → `add_child` → `queue_free`, 30,000 times).

**Fixed in project code:** `PerfTrace.mark()` kept appending after its one-time report: every stage load, restart and transition, ≈ 30 marks per cycle, forever. Marks are now kept only until the report, at most `MARK_CAP` = 256 (`test_14::test_perf_marks_bounded_in_long_sessions`).

**Fixed-step-only exit message:** a `--verbose` 2-minute fixed-step soak also reported 2 `AudioStreamWAV` + 2 `AudioStreamPlaybackWAV` (`death.wav`) at exit. The 60-minute real-time run and normal suite runs exit without it. It appears when game time runs much faster than the audio mixer; recorded, not treated as a product issue.

**The 4 objects at exit** were identified with `--verbose`: 4 × `RefCounted` with reference count 0. These are the engine LoadTokens for the 4 threaded-warmed stage paths (stages 2–5), exactly the bounded set described below. They are the same count after 1 cycle or 86.

## Exit-time "RefCounted" objects (§20)

Phase 2.1 reported 6 "RefCounted" objects at exit in some runs. This was investigated in Phase 3:

- **Cause 1 (ours, fixed).** A `ResourceLoader.load_threaded_request` that is never fetched keeps its request alive. This affected World Overview thumbnails for cards that were never shown, and the warmed next stage when the player quits mid-level. `Assets.release(path)` now fetches and drops unfetched requests. `WorldOverview._exit_tree` and `LevelRunner._exit_tree` call it.
- **Cause 2 (engine, bounded).** Godot 4.7 keeps one internal `LoadToken` (reported as RefCounted) for each distinct path that was ever threaded-loaded, even after the fetch. This is **one per path, not one per load**. `test_14_navigation.gd::test_threaded_load_tokens_bounded` loads the same paths repeatedly and checks that the object count does not grow with repetition.
- **Result:** the count at exit is bounded by the number of distinct paths ever warmed. In Level 001 play that is ≤ 16: the Main Menu scene and its background (boot), 10 overview thumbnails, and stages 2–5. It does not grow with session length. The headless suites exit without ObjectDB leak messages (see the 60-minute run above).

## Map runtime budget

| Item | Value | Source |
|---|---|---|
| Nodes per map (20 MapNodes + markers + HUD) | stable across 100 open/close cycles | `test_14_navigation.gd` (100-cycle stress), `test_15::test_map_open_close_cycles_do_not_leak` |
| Map art | one 1376 × 768 or 1584 × 672 JPEG per world, loaded only for the open world | `ADVENTURE_MAP_RUNTIME.md` |
| Overview thumbnails | 320 × 144, lazy, visible ± 1, released on exit | `world_overview.gd` |
| Per-frame work while idle | node pulse (current node only), player-marker bob; both off with Reduced Motion or Map Animation off | `test_15::test_animations_respect_reduced_motion_and_clean_up` |
| Fling | process-time samples, capped at 3,000 pt/s, decays to zero | `test_15::test_drag_pans_and_tap_selects` |

## Not measured

- A release build, low-end or other devices, thermals, battery.
- Frame times on the device *during* map drags. The trace records only the first ~10 s after launch, and Godot does not report frames to `dumpsys gfxinfo`. Drags looked smooth in use, but there are no numbers.
- Cold start at 10 runs per variant (3 here).
