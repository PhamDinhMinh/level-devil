# Phase 4.0 Performance & Engine Issues Report

Date 2026-12-10 · branch `feat/level-production-foundation` · Godot 4.7.2.stable (`ed1daf0bf`) · one Android phone (OPPO CPH1933, Android 11, 1600 × 720, debug APK).

This report covers spec §14 (headless engine errors and the review items) and §15 (Android performance). Test counts are in [PHASE_4_0_TEST_REPORT.md](PHASE_4_0_TEST_REPORT.md).

## 1. Summary

| Item | Verdict | Where it comes from | Action |
|---|---|---|---|
| `Parameter "t" is null` + `DummyTexture` RID leak (headless) | **Engine bug**, reproduced without project code | Headless dummy renderer: textures created on worker threads | Documented; the project code is correct; not hidden |
| Interaction "suite before `14_navigation`" | Explained | Background stage loads (`l001/s02` → `one_way.png`) run on loader threads while the main thread creates textures | Same as above |
| Gradient textures in Main Menu / Map (Phase 3 hypothesis) | **Ruled out** | Gradients built on the main thread alone never trigger the error | — |
| "N ObjectDB instances leaked at exit" | **Engine bug**, reproduced without project code | Threaded load of a script whose constant `preload()`s a resource leaks one internal `LoadToken` | Documented; bounded (1 per such script); regression test |
| Threaded LoadToken growth at 1,000 stages | **No growth** | 1,000 distinct stage paths: object count flat, still 1 token at exit | New regression test |
| Engine Control memory growth | **Engine**, reproduced without project code | ≈ 30–40 B static memory per Control ever created, in doubling steps | Documented; negligible at our scale |
| SettingsScreen reuse | **No leak** | Built per open, freed on close; 100 cycles flat | New regression test; reuse not needed |
| Resource loading lifecycle | OK | Current stage loaded, next one warmed, unfetched requests released | Covered by tests |
| Level Card covers neighbour nodes | **Improved**, not eliminated | Placement now prefers spots clear of neighbours and the marker | 157 → 74 of 160 cases; 4:3 never; short screens remain (Phase 4.1) |
| Android (CPH1933) | **Pass** | `install -r`, save kept, Level 001, drag 60 fps, RAM flat, touch, run + jump, Back, background / foreground, logcat clean | Evidence below |

## 2. Headless engine errors

### 2.1 Reproductions

All three are minimal Godot projects in [tools/repro/](../tools/repro/README.md), with no project code. Run them with `tools/repro/run.sh`.

| Case | Runs with the message (Godot 4.7.2, macOS, headless) |
|---|---|
| `dummy_texture_race --mode=race`: 4 worker tasks create `ImageTexture`s while the main thread creates `GradientTexture2D` + `ImageTexture` | **3 / 3**: 225–275 × `ERROR: Parameter "t" is null` at `texture_2d_initialize (servers/rendering/dummy/storage/texture_storage.h:85)`, then `1 RID allocations of type 'DummyTexture' were leaked at exit` |
| `--mode=workers_only` (main thread idle) | **3 / 3**: 14–27 errors and the RID leak |
| `--mode=main_only` (gradients and textures on the main thread) | **0 / 3** |
| `threaded_preload_token`: `load_threaded_request` + `load_threaded_get` of a script with `const R := preload(...)` | **3 / 3**: `1 ObjectDB instance was leaked at exit` (a bare `RefCounted` with refcount 0 in `--verbose`, the engine's internal `ResourceLoader::LoadToken`) |
| Same script with a plain `load()` / a script without a preload loaded threaded | **0 / 3** |
| `control_growth`: 5,000 Controls (or Labels) added and freed per round | Static memory +0.235 / +0.47 / +0.94 / +1.88 / +3.75 MB steps; ≈ 31 B per Control after 55,000, ≈ 39 B after 195,000. Plain `Node`: 0 B |

### 2.2 Analysis

**`Parameter "t" is null` and the RID leak.**

- The error fires when a worker thread creates a texture under the headless dummy renderer, even with the main thread idle. When only the main thread creates textures, it never fires. The likely cause is that the dummy texture storage's RID owner is not safe to use from several threads at once. This is an inference from the behaviour: we did not read the engine source.
- In the project, the worker-thread textures come from background loads:
  - Boot warms the menu background (`Texture2D`).
  - World Overview warms thumbnails.
  - LevelRunner warms the next stage. `l001/s02` contains `OneWayPlatform`, whose `preload("…/one_way.png")` then loads on a loader thread.
- That is why the error needs "a suite before `14_navigation`" and appears only in some runs. It depends on whether a background load overlaps texture creation on the main thread.
- Rate on this branch: **4 of 8** real-time runs of `13_soak,14_navigation`. The `Parameter "t" is null` error appeared in all 4. Only 1 of those runs also printed the RID leak.
- The Phase 3 suspect, gradient textures, does not trigger the error on its own (`main_only` = 0 / 3).

**ObjectDB leak at exit.**

- Inside the project the source was narrowed with a throw-away probe scene:
  - It leaks only for `l001/s02.tscn`, or for `one_way_platform.gd` loaded on its own.
  - It does not leak for `s01`, the templates, `level` data, the texture itself, or other trap scripts.
- The standalone project shows the rule: a threaded load of a script whose constant preloads another resource leaves one token per such script.
- `ExitDoor` also preloads textures but is already loaded synchronously before any threaded load, so it does not leak.

**Control growth.** Static memory grows with every Control that enters the tree, even after it is freed, in capacity-doubling steps. At our scale this is ≈ 6 KB per Settings open (≈ 200 Controls). It would take hundreds of thousands of Controls to reach a few MB.

### 2.3 Impact and mitigation

| Issue | Impact | Mitigation |
|---|---|---|
| Dummy texture race | **Headless test runs only.** Devices use real renderers; logcat on the CPH1933 was clean. No check fails because of it | None in project code: worker-thread loading is correct Godot usage and must stay for smooth stage changes. Do not hide the message. Re-check on each engine upgrade with `tools/repro/run.sh`; worth an upstream report with `dummy_texture_race/` |
| Threaded preload token | One `RefCounted` per qualifying script, reported at exit. Bounded: Phase 4.0 measured exactly **1** token after 10 and after 1,000 stage loads | Optional: load such scripts once synchronously at boot, or load their textures in `_ready()` instead of a constant `preload`. Not applied: it is cosmetic, and the new test guards growth |
| Control growth | ≈ 30–40 B per Control ever created | Keep building screens on demand (cheap). If a profile ever shows it, reuse long-lived screens. Upstream report with `control_growth/` |

No warning was suppressed and no assertion was relaxed. The old test comment that blamed "one token per distinct path" was wrong and is corrected in `test_14_navigation.gd`.

## 3. Review items (§14)

### 3.1 Threaded LoadToken growth at 1,000 stages

New test `14_navigation::test_threaded_loads_flat_across_1000_stage_paths`:

- 1,000 distinct stage scenes (copies of `l001/s02` in `user://`, each with its own `stage_id`) go through LevelRunner's path: `Assets.warm` → `Assets.fetch` (waits for the worker) → instantiate → free.
- Object count every 100 loads: `1793, 1794, 1794 … 1794`.
- No request is left registered.
- A standalone probe of the same loop measured +1.5 MB static memory after 1,000 loads (29.1 → 30.6 MB, with the ResourceLoader path cache) and **1** leaked token at exit, the same as with 10 loads.
- Runtime is 1.8 s in the fixed-step run.

The schema already loads only the current stage and warms the next one. Nothing scales with the total stage count.

### 3.2 SettingsScreen reuse

New test `14_navigation::test_settings_open_close_100_cycles_no_growth`:

- 100 cycles of open, switch tab and Back on the Adventure Map.
- Exactly one Settings per tap, none left open.
- `Locale.locale_changed` connections return to the baseline.
- Node delta ≤ 5.
- Object samples `1880, 1882, 1884, 1849, 1850`.

Building the screen on every open is cheap, always matches the live locale, and leaks nothing. A reused instance would add state-reset risk for no measurable gain.

### 3.3 Resource loading lifecycle

`core/util/assets.gd` handles background loads:

- `warm` requests a load only when the resource is not cached and not already requested.
- `fetch` takes a threaded result (waiting if needed) or falls back to `load()`.
- `release` takes the result of a request nobody will use, so the loader drops it.

LevelRunner releases the previously warmed stage before warming the next. World Overview releases thumbnail requests when it closes. All of this is covered by `test_threaded_load_tokens_bounded` (released request gone, repeated loads flat) and the 1,000-path test above.

### 3.4 Level Card covering neighbour nodes

Before, placement tried right → left → above → below and avoided only the selected node and the HUD.

Now `AdventureMap.place_card()` makes two passes:

- **Pass 1:** the four sides, then 4 diagonal and 4 corner spots and 4 offset spots above and below. It also requires the card to stay clear of the previous and next nodes and the player marker (`card_soft_obstacles()`).
- **Pass 2:** the old rule, as a fallback.

New test `15_adventure_map::test_level_card_avoids_neighbours_and_marker` (4 aspects × W01 + W08, every node):

| Aspect | Cases covering a neighbour or the marker, before → after |
|---|---|
| 4:3 | 39 → **0** |
| 16:9 | 39 → **11** |
| 19.5:9 | 39 → 37 |
| 21:9 | 40 → 26 |
| **Total** | **157 → 74 of 160** |

The existing hard rules (inside the safe area, never on the selected node, never on the HUD) still hold in all 480 checks.

**Remaining:** on screens about 390 pt tall (19.5:9, 21:9, and the 20:9 CPH1933, see `docs/screenshots/phase-4-0/level_card_fallback_20x9.jpg`), the 240 × 157 pt card plus a node does not fit above or below. Neighbours sit about 73–90 pt to each side, so no clear spot exists and pass 2 covers one or more of them. **Phase 4.1 proposal:** a compact card (about 200 × 110 pt) on short screens, or a bottom-sheet card. This is a design decision for the user.

## 4. Android QA (CPH1933)

Device connected over USB (`529a7711`). Debug APK exported with `godot --headless --export-debug "Android"` and installed with **`adb install -r`**. There was no uninstall, no `pm clear` and no data wipe. No emulator was used, and no Godot or browser window was opened on the Mac.

| Check | Result | Evidence |
|---|---|---|
| `install -r` keeps data | ✓ `save.json`, `save.json.bak`, `settings.cfg` **byte-identical** before and after install (md5) | session log |
| Existing save read | ✓ CONTINUE · LV 002, progress 1 / 200, Level 001 completed, best 1:07.7 | `level_001_stage_1.png`, `map_w01.jpg` |
| Level 001 still works | ✓ Level Card REPLAY → Stage 1 loads with HUD, touch controls and death counter | `level_001_stage_1.png` |
| Frame time while dragging the map | ✓ 5 windows of repeated drags: p50 **16.7 ms**, p95 16.9–17.1 ms, p99 17.0–17.3 ms, max 17.9 ms, **0 frames > 25 ms**. Idle: p50 16.7, max 17.5 ms | SurfaceFlinger `--latency` on the Godot SurfaceView |
| RAM across screen changes | ✓ 30 Overview ↔ Map cycles: PSS 172.8 → 172.2 / 172.3 / 172.1 / 172.2 / 172.6 / 172.6 MB (every 5 cycles), same PID throughout. In Level 001: 171.1 MB; in background: 147.6 MB; back on the map after the level: 181.2 MB | `dumpsys meminfo` |
| Touch input | ✓ Holding the on-screen Right button (0.5 s long press) moved Nib ≈ 80 pt, matching 165 pt/s; buttons in Map, Card, Pause and Confirm respond to taps | `adb input` |
| Run and jump at the same time | ✓ Right held + Jump pressed: Nib leaves the ground while moving and clears the Stage 1 gap | `run_jump_sheet.png` (≈ 4 fps captures) |
| Back | ✓ In game Back opens Pause, Back again resumes; Pause → EXIT TO MAP → confirm returns to the W01 map | `back_pause_resume_foreground.png` |
| Background / foreground | ✓ Home, then relaunch: the same process (PID 16629) resumes **auto-paused** in the level | `back_pause_resume_foreground.png` |
| Logcat | ✓ No Godot errors or script errors from app start to finish. Only `GLThread: eglSwapBuffers failed: EGL_BAD_SURFACE` once, at the moment of going to the background (surface destroyed; the app resumed normally), and one OPPO system-service error line | session log |

**Changes to the device or save:**

- Three mistimed blind runs in the Level 001 replay added **3 deaths** to the save (`total_deaths` 63 → 66) and updated the replay's `run_ms`. Completion, best time, current level and settings are unchanged.
- `svc power stayon usb` was set during the session to keep the screen awake and was reset to `false` afterwards.

**Limits:**

- One device, debug build.
- SurfaceFlinger keeps only the last 127 frames, so each drag window covers the final ≈ 2.1 s of its drag sequence.
- Real two-finger touch cannot be injected over adb on this device (SELinux blocks touch injection). The simultaneous run and jump went through the uhid virtual keyboard, which drives the same InputMap actions as the touch buttons. A human two-thumb check remains on the Phase 6 device list.
- This OPPO build has no `screenrecord`.
