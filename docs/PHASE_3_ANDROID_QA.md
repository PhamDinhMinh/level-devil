# Phase 3 Android QA (smoke level)

Date 2026-12-09 · one phone: **OPPO CPH1933**, Android 11, 1600 × 720 (20:9), viewport ≈ 866 × 390 pt · **debug APK** (`dev.internal.leveldevil2.debug`) built from this branch with `godot --headless --export-debug "Android"` and installed over adb. No emulator was used (by agreement).

**What this is:** smoke QA on one device. Every Phase 3 screen was opened, the main flows were driven by hand with `adb input`, the results were checked from `adb screencap` screenshots, and logcat was watched for script errors. **What this is not:** release-build, multi-device, low-end or store QA. That stays in Phase 6.

## Flows checked

| Flow | Result | Evidence |
|---|---|---|
| Cold start → Splash → Main Menu | ✓ menu interactive ≈ 2.05 s after process start | [PHASE_3_PERFORMANCE_REPORT.md](PHASE_3_PERFORMANCE_REPORT.md), `main_menu.png` |
| Existing Phase 2 save on the phone (v2) | ✓ read without loss: Level 001 completed, 63 deaths, best 1:07.7, CONTINUE · LV 002. **The save was not reset** | `main_menu.png` |
| CONTINUE with Level 002 unplayable | ✓ opens the W01 map focused on Level 002, no gameplay load | `map_w01.png` |
| World Overview: 10 cards, lock overlay, swipe, page dots, toast for a locked world | ✓ | `world_overview.png` |
| Adventure Map W01–W10: art, path, nodes, chests, gate, boss, HUD inside the safe area | ✓ after fixes (below) | `map_w01.png` … `map_w10.png` |
| Drag, fling, Recenter, Prev/Next world arrows | ✓ | `map_*.png` |
| Level Card: completed level (REPLAY, best time, deaths), coming-soon level (disabled button) | ✓ | `level_card_replay.png`, `level_card_coming_soon.png` |
| Play Level 001 from the map → Pause → EXIT TO MAP → confirm | ✓ returns to the W01 map | `pause.png`, `exit_confirm_no_focus_ring.png` |
| Settings (5 tabs), EN ↔ VI live switch, controls preview | ✓ after fixes | `settings_general.png`, `settings_general_vi.png`, `settings_controls.png` |
| Android Back: map → overview → menu → quit confirm; card closes before leaving the map; settings over pause closes first | ✓ | [NAVIGATION_ARCHITECTURE.md](NAVIGATION_ARCHITECTURE.md#back) |
| Home → resume on the map | ✓ after fix: same view, no camera jump | `map_after_resume.png` |
| No visible focus ring on any button | ✓ | `exit_confirm_no_focus_ring.png` |
| Official app icon 1B (2026-12-10): `adb install -r` update, icon on the home screen, app data kept (save and settings byte-identical), save still read (CONTINUE · LV 002, Level 001 completed on the map) | ✓ | `device_home_icon_1b.png`, `device_home_icon_1b_crop.png` |
| 40 overview ↔ map cycles | ✓ PSS flat after warm-up, no errors | performance report |
| 20-minute mixed map / overview session | see the performance report | performance report |

Screenshots: [docs/screenshots/phase-3/](screenshots/phase-3/).

## Issues found on the device (all fixed in `ab3a885`)

| # | Issue | Fix | Test |
|---|---|---|---|
| D-1 | Map camera jumped after background → foreground (transient resize) | Keep the view centre across resizes; drop the touch in progress on focus loss | `test_15::test_resize_keeps_view_centre_and_focus_loss_drops_touch` |
| D-2 | Settings tab rail overflowed the screen height | Reset buttons moved to a Data section on the General tab | `test_16::test_tabs_and_pages`, `test_reset_progress_is_separate_and_confirmed` |
| D-3 | "Object freed while a signal is being emitted" on a language change inside Settings | Rebuild deferred to the next idle frame | `test_16::test_locale_switch_keeps_tab` |
| D-4 | Main Menu: Nib floated above the ledge, and the ledge overlapped the DEBUG row | Ledge and sprite positions computed from the safe rect | visual, `main_menu.png` |
| D-5 | World Overview lock icon off-centre | Centred with a min-size preset | visual, `world_overview.png` |
| D-6 | W06: the Next arrow hid behind a node, leaving no way to the next world | Arrows slide along the edge to a free spot | `test_15::test_world_arrows_available_and_banner_untrimmed` |
| D-7 | Locked-world notice truncated and covering nodes | Bottom-band banner sized from its text | same test |
| D-8 | W08 opened with the start flag under the HUD | A world opened from its start frames the flag and the first node | same test |

## Not covered

- Release build (no release keystore by design), other devices, tablets, low-end phones.
- Notch / cutout devices other than this phone's punch hole. Safe-area logic is covered by tests at 6 aspect ratios.
- Gamepad and hardware keyboard on Android.
- A human playtest. A debug APK can be built for one with the steps in [ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md). It installs side by side with any future release package because the package id ends in `.debug`.
