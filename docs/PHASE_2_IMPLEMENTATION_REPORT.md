# Phase 2 Implementation Report — Godot Core & Playable Prototype

Date 2026-12-07 · Branch `feat/godot-core-prototype` (from `37161c1`) · Godot 4.7.2 stable · GDScript.

## Summary

Level 001 is playable end to end on desktop (macOS): 5 stages → Level Complete → Level 002 unlocked but guarded by Coming Soon. Death → respawn takes 0.57 s without reloading the scene. Progress and settings persist. EN and VI are complete. 77 automated tests (398 checks) pass in deterministic fixed-step mode and in real time. A real-input bot clears every stage with zero deaths.

**Not done:** Android build and device QA. Deferred by agreement (no device or emulator); additionally blocked by the missing Godot export templates. See [ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md). No human playtest yet.

## Environment

| Item | Value |
|---|---|
| Engine | Godot 4.7.2 stable (Homebrew CLI + /Applications) |
| Renderer | Compatibility (`gl_compatibility`) on desktop and mobile. Chosen for the widest Android GPU support; the 2D game needs nothing from Forward+/Mobile; desktop QA runs the renderer that ships |
| Machine | Apple M2, macOS, 1080p display |
| Android toolchain | JDK 17, SDK/NDK present; export templates missing; Godot auto-generated a debug keystore outside the repo; no device |

## What was built

| Area | Where | Notes |
|---|---|---|
| Project settings | `project.godot` | 844 × 390 viewport, `canvas_items` / `expand`, sensor landscape, 60 Hz physics, nearest filter, pixel snap, layers L1–L6 |
| App config | `config/app_info.tres` | App name "Level Devil 2" (working title), version 0.2.0-prototype, temporary id `dev.internal.leveldevil2.debug` |
| Data model | `core/defs/`, `data/` | WorldDef / LevelDef / StageDef / TrapDef / TrapRef. 10 WorldDefs → 200 levels. Only `l001.tres` has content. `tools/build_data.gd` generates the resources |
| Services (autoload) | `autoload/` | Settings → Locale → Audio → SaveService → WorldRegistry → Game |
| Availability rules | `WorldRegistry` | Separates *released* (world flag), *has content* (every stage scene exists), *unlocked* (save) and *completed* (save). `is_playable` = all three. Scenes that don't exist are never loaded |
| Player | `player/` | CharacterBody2D, all tuning in `player_tuning.tres`, 13-frame sheet, 10 animation states, single `die()` entry point |
| Trap engine | `core/traps/`, `traps/` | TrapBase + 5 traps. See [TRAP_ENGINE_ARCHITECTURE.md](TRAP_ENGINE_ARCHITECTURE.md) |
| Stages | `scenes/stages/l001/s01–s05.tscn` | `RectTerrain` solids, traps, interactables; geometry from [LEVEL_001_DESIGN.md](LEVEL_001_DESIGN.md) |
| Flow | `scenes/level/level_runner.gd` | Stage sequence, 0.82 s transitions, save per stage, resume, Level Complete, Coming Soon guard, pause / focus-loss / Android back |
| HUD | `ui/hud/` | Level label, 5 pips, deaths, pause, restart, multi-touch Left / Right / Jump; design safe insets merged with the device safe area |
| Overlays | `ui/overlays/` | Pause, Settings, Confirm, Level Complete, Coming Soon |
| Debug launcher | `scenes/debug/launcher.gd` | Continue, Stage 1–5, Level 002 guard test, settings, language, reset progress, debug overlay (F3). Replaces the Main Menu until Phase 3 |
| Theme | `ui/theme/ui_theme.gd` | Built from the design tokens. Merged into `ThemeDB` so Controls under CanvasLayers get it too |
| Audio | `audio/`, `autoload/audio.gd` | Buses Master / Music / SFX; 9 synthesized CC0 SFX + a prototype loop |
| Localization | `i18n/` | 16-locale catalog, EN + VI shipped (74 keys). Noto Sans for Vietnamese (pixel fonts lack its glyphs) |
| Save | `autoload/save_service.gd` | `user://save.json`: schema v1, atomic temp + rename, `.bak` recovery, validation, migration. No write per death or per frame. Settings are in `user://settings.cfg` |
| Tests | `tests/` | Runner, input bot, 8 suites, windowed QA capture. See [TEST_REPORT.md](TEST_REPORT.md) |

## Requirements checklist

| Requirement | Status |
|---|---|
| Compatibility renderer tried first, reason recorded | ✅ (above) |
| Viewport 844 × 390, stage world 840 × 384, 60 Hz, nearest | ✅ (test `project_settings`) |
| Never hardcode 200 levels | ✅ count comes from WorldDefs (test checks `world_registry.gd` contains no "200") |
| Player tuning exactly as specified, centralized | ✅ measured apex 78.1 pt, spring 181.3 pt ([PHYSICS_TUNING.md](PHYSICS_TUNING.md)) |
| Keyboard + multi-touch + gamepad, move and jump together, no stuck input | ✅ inputs released on pause, focus loss, stage change, restart |
| 5 traps + spring + door; reset kills timers/tweens, re-arms, restores collision, door back, no stale callbacks or duplicate connections | ✅ tested per trap |
| Death: burst, flash/shake toggles, counted once, stage reset, respawn without reload, control ≤ 0.65 s | ✅ 0.567 s |
| 100-death stress, real time measured | ✅ median 566.7 / max 570.3 ms, no growth in nodes or objects |
| Routes verified by real gameplay, minimal geometry changes, docs updated | ✅ 5 changes, see below |
| Flow: 1–5 → Level Complete; resume; Level 002 unlocked but not loaded | ✅ |
| HUD per design, safe area at 16:9 / 19.5:9 / 20:9 / 21:9 / 4:3 | ✅ automated layout test + screenshots |
| Settings applied live, no fake controls | ✅ panel test |
| Audio buses + 8 required SFX (+ creak), licences documented | ✅ `audio/LICENSE.md` |
| EN + VI via TranslationServer, Vietnamese font check, 16-locale catalog showing only translated locales | ✅ |
| Save: schema, atomic, validation, backup, migration, corruption-safe, separate settings | ✅ |
| Automated tests incl. per-stage real-input routes | ✅ 77 tests |
| Performance measured, not assumed | ✅ desktop only ([PERFORMANCE_REPORT.md](PERFORMANCE_REPORT.md)) |
| Phase 1 stray Pencil node | ✅ deleted after verification. **The design file must be saved in Pencil (Cmd+S)** |
| Android build / device QA | ❌ deferred (agreed); toolchain notes in [ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md) |

## Deviations from the Phase 1 design

| # | Change | Reason |
|---|---|---|
| 1 | Stage 02 collapse trigger → band 264–456 on the segment surface | The original strip could be jumped over |
| 2 | Stage 02 "120 pt in 0.25 s" wording replaced | It mixed units. The claim itself (sprinting fails) is now proven by a sweep test |
| 3 | Stage 04 P2 x 192 → 216 | The original gap was unreachable |
| 4 | Stage 05 spring → solid pad | A walk-in spring skipped the fake-exit trick |
| 5 | Stage 05 fake-exit trigger → doorway only (30 × 48) | Fires on entering the door, as designed visually |
| 6 | Stage 03 "wait 1.2 s and cross" alternative removed from the doc | Doesn't work (the zone re-arms) |
| 7 | Reduced Motion forces shake off | Matches SETTINGS_SPECIFICATION (code initially halved it) |
| 8 | Vietnamese uses Noto Sans for all font roles | Pixel fonts lack 96–110 Vietnamese glyphs |
| 9 | RectTerrain instead of TileMapLayer, tweens instead of AnimationPlayer, runtime input map, JSON string tables | See [GODOT_IMPLEMENTATION_PLAN.md](GODOT_IMPLEMENTATION_PLAN.md) |

## Bugs found and fixed during Phase 2 (by the tests or QA)

- `_update_anim` overwrote the death flash frame in the frame of a hazard death.
- After a restart, trigger zones re-fired on stale overlap data. Fixed with a 2-frame re-arm grace.
- Disabling a trap consumed its one-shot trigger.
- The Auto Retry hint raced the stage (timer vs signal). Replaced with an explicit `awaiting_retry` signal.
- A hand-edited save with `"completed": "yes"` raised a String == bool error. Validation is now type-safe.
- Full-rect Controls created in code had zero size (`set_anchors_preset` vs `set_anchors_and_offsets_preset`).
- The UI theme didn't reach HUD and overlays (theme inheritance stops at CanvasLayer / Node parents).
- The `✓` glyph in the stage banner is missing from every font. The text was reworded.
- Mixed-font rendering of "Tiếng Việt" on English screens: language names now use their own locale's font.
- Stage 02's collapse block had no bottom bleed, leaving a 6 pt beige strip below the world.
- `block_visual.gd` failed to parse (untyped loop variable). This silently removed the nervous and collapse visuals until the "all scripts compile" test was added.
- The ExitDoor stayed in its open sprite after a stage reset.

## Remaining issues / risks

1. **Android untested:** performance, touch feel, safe area, lifecycle, audio latency (full list in the Android guide).
2. **No human playtest:** difficulty targets unvalidated. Stage 03's floor take-off window is 14 pt.
3. **Pencil boards 29–33** don't show the 5 geometry changes yet.
4. Exit-time "resources still in use" engine messages from the static font cache. Harmless, not yet silenced.
5. Desktop perf: slow frames (20–36 ms) occur at stage loads during transitions. A single ~585 ms stall happened at cold start in 2 of 3 runs, cause not confirmed (see PERFORMANCE_REPORT).
6. Settings tabs, control layout editor, graphics tiers and Main Menu / Map are Phase 3 ([SETTINGS_SPECIFICATION.md](SETTINGS_SPECIFICATION.md)).
7. Map background art is still AI-assisted placeholder (Phase 1 issue 3), unused in Phase 2.

## How to run

```sh
godot --path .                      # play (debug launcher)
tools/run_tests.sh                  # 77 tests, fixed-step, ~2 s
tools/run_tests.sh --realtime       # same in real time (wall-clock timings), ~8 min
godot --path . --always-on-top res://tests/qa/qa_capture.tscn   # screenshots + perf → tests/output/
```

Controls: ← → / A D / gamepad stick or d-pad to move; Space / W / ↑ / Z / gamepad A to jump; Esc / P / Start to pause; R / Y to restart; F3 for the debug overlay. Mouse clicks emulate touch on the on-screen buttons.

## Git

The commits on `feat/godot-core-prototype` use the repository's existing identity and carry no AI attribution. Nothing was pushed or merged; to publish, run `git push -u origin feat/godot-core-prototype`.
