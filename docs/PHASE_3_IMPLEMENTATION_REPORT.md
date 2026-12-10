# Phase 3 Implementation Report: Main Menu, Adventure Map, Settings & Brand Identity

Date 2026-12-09 · branch `feat/meta-ui-adventure-map`, stacked on the Phase 2 / 2.1 branch `feat/godot-core-prototype`. **Not merged**: `main` still lacks Phase 2, and merging is the user's decision.

Related documents:

- [NAVIGATION_ARCHITECTURE.md](NAVIGATION_ARCHITECTURE.md)
- [ADVENTURE_MAP_RUNTIME.md](ADVENTURE_MAP_RUNTIME.md)
- [BRAND_IDENTITY_PROPOSALS.md](BRAND_IDENTITY_PROPOSALS.md)
- [PHASE_3_TEST_REPORT.md](PHASE_3_TEST_REPORT.md)
- [PHASE_3_PERFORMANCE_REPORT.md](PHASE_3_PERFORMANCE_REPORT.md)
- [PHASE_3_ANDROID_QA.md](PHASE_3_ANDROID_QA.md)

Screenshots (from the phone): [screenshots/phase-3/](screenshots/phase-3/).

## Summary

The game now starts like a release build: Splash → Main Menu → World Overview → Adventure Map → Level Card → gameplay → back to the map. The 10 worlds and 200 level nodes come from the existing map JSON. Only Level 001 is playable. Every other level shows its real locked or coming-soon state, and no stage is ever loaded for it.

Settings became a tabbed screen backed only by real settings. EN/VI covers every new screen. Five app-icon concepts were produced. Concept 1 was chosen, and its variant 1B was approved on 2026-12-10 and applied as the official icon in Godot and Android.

## Milestones

| # | Scope | Result | Commit |
|---|---|---|---|
| M0 | Baseline: Phase 2.1 suites green, device build OK | ✓ | — |
| M1 | `Nav` autoload (one screen at a time, fade, busy guard, save flush), Splash, Main Menu, hierarchical Back, debug launcher gated to debug builds | ✓ | `1d9d324` |
| M2 | World Overview (10 cards, lazy thumbnails, lock rule), Adventure Map runtime (JSON-driven art/path/nodes/markers, manual camera with overscroll limited to art bleed, drag/fling/wheel/keys, HUD in the safe area, Prev/Next world) | ✓ | `1d9d324`, fixes `ab3a885` |
| M3 | Level Card (stage bars, best time, deaths, REPLAY / PLAY / COMING SOON), progression (just-completed focus, unlock pop, World Complete screen), gameplay exit → map of that level | ✓ | `1d9d324` |
| M4 | Settings screen (General · Audio · Gameplay · Controls · Access & Graphics), language picker / first-run modal, Reset Settings vs Reset Progress, live EN ↔ VI, ui_tap de-dup check | ✓ | `1d9d324`, `ab3a885`, this docs commit |
| M5 | Brand: 5 icon concepts from the Nib sprite, size/mask tests, export pipeline, Pencil boards 29 and 29.1; Concept 1 variants 1A–1C; **1B approved and applied** (2026-12-10) | ✓ | `7fb0f73`, `d54b0b5` |
| M6 | Performance, tests, Android QA on the phone, 60-minute headless soak, exit-object investigation | ✓ | `ab3a885`, `637d4ac`, this docs commit |
| M7 | Pencil sync, documentation, commits | ✓ | `a889d2c`, this docs commit |

## What was built

**Navigation.** `autoload/nav.gd` swaps one screen at a time behind a short fade. It ignores input while busy, so double taps are blocked, and it flushes the save before every change. `Nav.open_map(world, focus_level, just_completed)` and `Nav.exit_gameplay(level, completed)` are the only ways into and out of gameplay.

**Main Menu** (`scenes/menu/main_menu.gd`):

- CONTINUE · LV nnn, or PLAY on a fresh install (Level 001);
- ADVENTURE MAP, SETTINGS, version label, and a DEBUG button in debug builds only;
- the current world's art as background, with Nib standing on a ledge.

**World Overview** (`scenes/menu/world_overview.gd`):

- 10 world cards from `WorldRegistry`, with progress "x / 20 levels" and a lock overlay plus a hint;
- page dots and a CONTINUE call to action;
- thumbnails loaded only for visible cards ± 1, and released when the screen closes.

**Adventure Map** (`scenes/map/`): see [ADVENTURE_MAP_RUNTIME.md](ADVENTURE_MAP_RUNTIME.md). Nodes, chests, gate and boss are drawn in code from the Pencil spec. Chests and gate are visual only, because claiming is not in scope. The Level Card picks a side that never covers the selected node or the HUD.

**Settings** (`ui/overlays/settings_screen.gd`):

- All 20 player settings in `autoload/settings.gd` are controls, each backed by a persisted value.
- A test fails on any control without a setting, and on any setting without a control.
- The Controls tab shows a live, non-interactive preview made from the real `TouchControls`.
- Settings opened from Pause hides Reset Progress.

**Language.** `language_picker.gd` lists only shipped locales (en, vi). On first run it records the answer in `meta/language_picked`, which survives Reset Settings. 153 keys are in each of `i18n/en.json` and `i18n/vi.json`.

**Focus ring.** No visible focus ring anywhere (`StyleBoxEmpty` for `focus` in the theme). Keyboard and gamepad focus logic still works and is tested. [FLAT_UI_GUIDELINES.md](FLAT_UI_GUIDELINES.md) and the Pencil Button component note are updated.

## Spec items answered in this phase

### §16 Audio: duplicate sounds

- `Kit.button` plays `ui_tap` on press. Map nodes, the gate, chests, toggles and choice buttons are not Kit buttons, so each plays it once itself.
- Sliders are silent while dragged, so there is no burst of taps.
- `Audio.play_music()` does nothing if music is already playing, so re-entering the menu never restarts the track.
- New test: `test_16::test_one_sound_per_action` counts `Audio.played_count` for a toggle, a slider drag, a choice button, a map node, a HUD button and the gate.

### §17 Best times saved by v1 builds (decided 2026-12-10, done)

v1 best times were wall-clock times. They can be too high (pauses were counted) or too low (a resumed run counted only its last stage). A too-low value would block real records forever. The original file is kept as `save.json.v1` (Phase 2.1, B-2).

- **Decision (user, 2026-12-10):** clear only the invalid v1 best times; keep all progress, stages, completion and death counts; do not touch current v2 saves.
- **Which v1 times are invalid:** all of them. Every v1 value was measured in wall-clock time, not v2 active time, and the file has nothing that shows which runs were paused or resumed. No single value can be trusted.
- **Change:** `SaveService._migrate()` sets `best_time_ms = 0` in the v1 → v2 step (v0 goes through the same step). Stages, completion, deaths, total deaths, current level and chests are unchanged. A v2 save is not migrated, so its best times are never touched. The `.v1` copy keeps the old values, so the change is reversible.
- **Regression tests (`11_save_faults`):** `test_migration_v1_clears_only_best_times` (every other field kept, a too-low v1 time no longer blocks a real record, `.v1` keeps the old times), `test_migration_v0_clears_best_times`, `test_v2_save_best_times_untouched`; `test_migration_v1_to_v2_keeps_original` now expects the time to be cleared. Without the fix, 3 of these tests fail.

### §20 Long session, exit objects, debug/release isolation, playtest build

- **60-minute soak:** passed: 86 cycles, with nodes, objects and resources constant. Static memory rose +2.4 MB in total. The cause was traced to engine-side growth of ≈ 32 B per Control that enters the tree, reproduced in an empty Godot 4.7.2 project, and to an unbounded `PerfTrace.mark()` list, which is now capped. Details: [PHASE_3_PERFORMANCE_REPORT.md](PHASE_3_PERFORMANCE_REPORT.md#headless-long-session-mac-60-min).
- **20-minute device session:** 57 mixed map/overview loops; PSS 185.9 → 184.0 MB, same process, no errors.
- **"RefCounted" at exit:** explained and bounded. Our part was unfetched threaded loads, now released with `Assets.release()`. The engine part is one token per distinct path, covered by `test_threaded_load_tokens_bounded`.
- **Debug/release isolation:**
  - The debug launcher, F3 overlay, stage jumps and perf autoplay are gated on `Game.debug_features()`, and tests simulate release with `Game.force_release`.
  - Perf autoplay writes `user://perf_save.json`. Tests write `user://test_save.json` / `test_settings.cfg`.
  - On Android the debug package id ends in `.debug`, so a debug install has its own data directory and can never touch a release player's save.
  - On desktop, debug and an exported release would share `user://`. This is acceptable for a prototype; Phase 6 should give release its own `config/name` or custom user dir.
- **Cold start:** re-measured on the device. The Main Menu is interactive at ≈ 2.05 s, the first frame is unchanged from 2.1, and the worst start frame dropped from 165 ms to 52 ms.
- **Playtest build:** the debug APK from [ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md) is the playtest build. It starts at the Main Menu like release. Testers should use the menu, not the DEBUG launcher, so best times stay valid. No APK is committed.

## Deviations from the spec / design boards

| Item | Design | Built | Why |
|---|---|---|---|
| Settings tabs | Language · Audio · Gameplay · Controls · Graphics · Other | General · Audio · Gameplay · Controls · Access & Graphics | Only settings with a real effect are shown. Graphics Quality, Particles, Battery Saver and the Other tab's links have no backend yet. Reduced Motion, Flash, Map Animation and FPS are grouped as "Access & Graphics" |
| Reset Progress | Danger Zone, 2-step dialog with HOLD TO RESET 2 s | Data section on General, danger confirm that names what is lost and that settings are kept, default focus on Cancel | Hold-to-reset is deferred, and the rail had no room for a Danger Zone on a 390 pt screen. Hidden from Pause |
| Control Layout presets, Customize Layout editor, Quick Settings sheet | Boards 26, 28 | Not built | Larger UI work with no Phase 3 dependency. Kept for Phase 4 |
| Chests / gate | Claim chest rewards, open gate | Visual states only, with toasts | Rewards and economy are out of scope |
| Map art | Final art | AI placeholder images (see Licence) | Final art is Phase 4 |
| Official app icon | Replace | Replaced by 1B (approved 2026-12-10): `art/icon/*`, `application/config/icon`, Android launcher icons | — |

## Licence status of art

| Asset | Status |
|---|---|
| `art/maps/*` (10 map backgrounds), `art/maps/thumbs/*` | **AI placeholder, internal prototype only.** Not for store builds, marketing or release |
| Brand concepts `art/brand/concepts/*`, `design/assets/brand/*` | Built only from the project's own Nib sprite and palette by `tools/build_icons.gd`. No third-party art. Excluded from exports (`art/brand/*` in the export filter). The official icon in `art/icon/*` comes from the same source |
| Fonts (Pixelify Sans, Silkscreen, Noto Sans) | SIL OFL, unchanged from Phase 2 |

## Phase 4 art plan (proposal)

1. **App icon:** done in Phase 3. 1B was approved and applied on 2026-12-10.
2. **Map art for W01–W02 first**, matching the content plan (Levels 002–020 are W01):
   - Canvas: at least the current 1584 × 672 / 1376 × 768, with ≥ 64 pt of bleed on every side. The camera never shows more than the art bleed.
   - Paint the path and clearings to the node coordinates in `data/adventure_map_nodes.json` and `data/map_markers.json`, so the JSON stays the source of truth and the runtime needs no change.
   - Keep the pixel scale consistent with the gameplay tiles. Keep the area under the HUD bands (top 64 pt, bottom 56 pt) free of key detail.
   - Provenance: commissioned or in-house, with a written licence on file. No AI output in release art unless the user decides otherwise.
3. **Replace thumbnails** with `tools/build_thumbs.gd` (automatic).
4. **W03–W10** follow in Phase 5 with the same checklist. The placeholders stay until each world is replaced.

## Known issues

- **Level Card overlap.** The card never covers the selected node or the HUD, but on dense paths it can cover the player marker or a neighbouring node. Closing the card or panning reveals them.
- **Controls tab scrolling.** On a 390 pt-high screen, the preview pushes the sliders below the fold, so the page needs a scroll.
- **Engine Control growth (Godot 4.7.2).** Each Control that enters the tree leaves ≈ 32 B (≈ 6 KB per Settings open). It is not fixable in project code. Mitigation, if ever needed: reuse long-lived screens; report upstream.
- **Device frame times.** No numbers were taken during map drags (see the performance report).
- **Desktop data dir.** Debug and release would share it (see §20).

## Pending approvals and user actions

1. **App icon:** **approved** on 2026-12-10: variant 1B of Concept 1, unchanged. It is applied in Godot (`application/config/icon`) and Android (launcher icons in the local `export_presets.cfg`, reproducible with `tools/setup_android_preset.py`), and checked on the CPH1933 home screen. See [BRAND_IDENTITY_PROPOSALS.md](BRAND_IDENTITY_PROPOSALS.md#official-app-icon-1b).
2. **§17:** done on 2026-12-10: v1 best times are cleared in migration; progress and v2 saves are unchanged (see §17 above).
3. **Pencil:** the saved file was committed in `a889d2c`. If more Pencil edits were made after that save, save again.
4. **Branches:** merged on 2026-12-10. `main` was fast-forwarded to `feat/godot-core-prototype` (Phase 2 and 2.1), then to `feat/meta-ui-adventure-map` (Phase 3), with no merge commits. Tag `phase-3-complete`. The feature branches are kept.
5. **Real-time full test run:** done on 2026-12-10: 192 tests, 4,213 checks, 0 failed (see [PHASE_3_TEST_REPORT.md](PHASE_3_TEST_REPORT.md)).
6. **Human playtest** of Level 001 and the menu/map flow with the debug APK.

## Commits (Phase 3)

| Hash | Message |
|---|---|
| `1d9d324` | feat(meta): navigation, main menu, world overview and adventure map runtime |
| `7fb0f73` | design: five app icon concepts from the Nib sprite and their export pipeline |
| `ab3a885` | fix(meta): issues found on the Android device |
| `637d4ac` | docs: Phase 3 device screenshots; brand master import files |
| `a889d2c` | design: Pencil board 29 Brand Identity (icon concepts); Button note: no focus ring |
| `ef7e4ce` | docs: Phase 3 implementation, test, performance and Android QA reports |
| `e00d56a` | docs: Phase 3 real-time full test run results |
| `084bc4d` | fix(save): clear v1 wall-clock best times in v1→v2 migration (§17) |
| `d54b0b5` | design: Concept 1 app icon variants 1A–1C for approval (Pencil board 29.1) |
| (next) | Official app icon 1B: Godot and Android, store exports, device check |
