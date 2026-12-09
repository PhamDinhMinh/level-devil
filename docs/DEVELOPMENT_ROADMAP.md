# Development Roadmap

| Phase | Scope | Status |
|---|---|---|
| **1 · Game Design & Visual Foundation** | Pencil file (36 boards), 13 docs, map data for 200 levels, Level 001 detailed design | Done. Open items tracked in [DESIGN_QA_REPORT.md](DESIGN_QA_REPORT.md) |
| **2 · Core Prototype** | Godot project, player controller, Stage/Trap framework, Level 001 (5 stages) playable, HUD, instant respawn, save, settings, EN/VI, automated tests | **Done on desktop** (branch `feat/godot-core-prototype`). See [PHASE_2_IMPLEMENTATION_REPORT.md](PHASE_2_IMPLEMENTATION_REPORT.md) |
| **2.1 · Review, polish & flat UI** | Code review fixes (player/trap tween lifecycle, save hardening, runner modals and Back, active play time), Stage 03 take-off window, flat UI in Godot and Pencil, cold-start instrumentation, long-session QA | **Done** on the same branch, not merged. One Android phone used for smoke QA. See [PHASE_2_1_REVIEW_REPORT.md](PHASE_2_1_REVIEW_REPORT.md) |
| 3 · Meta & UI | Main Menu, World Overview, Adventure Map (JSON-driven), Settings tabs layout, language picker / first-run modal, World Complete. (Save/load, settings logic, EN/VI, Pause and Level Complete already exist from Phase 2) | Not started |
| 4 · Content production | Levels 002–020 (World 01), trap library implementation, audio, final map art for W01–W02 | Not started |
| 5 · Scale-out | Worlds 02–10 content (levels 021–200), remaining locales, tablet assets | Not started |
| 6 · Release prep | Store assets, package / bundle ID decision, privacy, performance and device QA | Not started |

Explicitly **not** planned until decided: AdMob, IAP, Firebase, analytics, cloud save, push notifications.

## Phase 2 entry criteria

- [ ] Open items in the QA report are reviewed by the user.
- [ ] Package / bundle ID decided, or a placeholder agreed for internal builds.
- [ ] Physics tuning values (player spec) accepted for prototype.
- [ ] Map art production approach agreed (repaint vs upscale of the placeholder images).

## Phase 2 exit status

- [x] Level 001 playable on desktop: 5 stages, zero-death routes verified by real-input bot.
- [x] Death → respawn in 0.57 s, no scene reload, counted once.
- [x] Save (versioned, atomic, recoverable), settings (live), EN/VI.
- [x] 77 automated tests green (fixed-step and real time). Phase 2.1: 135 tests / 1,030 checks green.
- [x] Android debug build + smoke QA on one phone (Phase 2.1). Multi-device and release-build QA remain for Phase 6. See [ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md).
- [ ] Human playtest of Level 001 difficulty.
- [x] Pencil stage boards 29–33 updated with the Phase 2 geometry changes (Phase 2.1; the file must be saved in Pencil with Cmd+S before commit).

## Phase 3 entry criteria

- [ ] Phase 2 branch reviewed and merged by the user.
- [x] Android device available (CPH1933, adb).
- [ ] Pencil file saved and committed with the Phase 2.1 board changes.
- [ ] Main Menu / Map implementation order agreed.
