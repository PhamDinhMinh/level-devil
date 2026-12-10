# Development Roadmap

| Phase | Scope | Status |
|---|---|---|
| **1 · Game Design & Visual Foundation** | Pencil file (36 boards), 13 docs, map data for 200 levels, Level 001 detailed design | Done. Open items tracked in [DESIGN_QA_REPORT.md](DESIGN_QA_REPORT.md) |
| **2 · Core Prototype** | Godot project, player controller, Stage/Trap framework, Level 001 (5 stages) playable, HUD, instant respawn, save, settings, EN/VI, automated tests | **Done on desktop** (branch `feat/godot-core-prototype`). See [PHASE_2_IMPLEMENTATION_REPORT.md](PHASE_2_IMPLEMENTATION_REPORT.md) |
| **2.1 · Review, polish & flat UI** | Code review fixes (player/trap tween lifecycle, save hardening, runner modals and Back, active play time), Stage 03 take-off window, flat UI in Godot and Pencil, cold-start instrumentation, long-session QA | **Done** on the same branch, not merged. One Android phone used for smoke QA. See [PHASE_2_1_REVIEW_REPORT.md](PHASE_2_1_REVIEW_REPORT.md) |
| **3 · Meta & UI** | Navigation, Splash → Main Menu, World Overview, Adventure Map (JSON-driven, 10 worlds / 200 nodes), Level Card, progression and World Complete, tabbed Settings, language picker, app icon (1B approved and applied) | **Done** on `feat/meta-ui-adventure-map` (stacked on the Phase 2 branch, not merged). Smoke QA on one phone. See [PHASE_3_IMPLEMENTATION_REPORT.md](PHASE_3_IMPLEMENTATION_REPORT.md) |
| 4 · Content production | Levels 002–020 (World 01), trap library implementation, audio, final map art for W01–W02 (plan in the Phase 3 report), Control Layout editor / Quick Settings | Not started |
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
- [x] Main Menu / Map implementation order agreed (Phase 3 spec).

## Phase 3 exit status

- [x] Release-like flow: Splash → Main Menu → World Overview → Adventure Map → Level Card → Level 001 → back to the map.
- [x] Map data for 10 worlds / 200 levels drives the map; unplayable levels never load a stage.
- [x] Settings: every control backed by a real persisted setting; EN/VI complete (153 keys).
- [x] Tests: see [PHASE_3_TEST_REPORT.md](PHASE_3_TEST_REPORT.md). Device smoke QA: [PHASE_3_ANDROID_QA.md](PHASE_3_ANDROID_QA.md).
- [x] App icon approved by the user (2026-12-10): 1B, applied in Godot and Android ([BRAND_IDENTITY_PROPOSALS.md](BRAND_IDENTITY_PROPOSALS.md)).
- [x] Pencil file saved and committed with board 29 (`a889d2c`).
- [x] Decision on v1 best times (§17 in the Phase 3 report): v1 best times cleared in migration; progress and v2 saves unchanged.

## Phase 4 entry criteria

- [ ] Phase 2 and Phase 3 branches reviewed and merged by the user.
- [x] Icon approved (1B, 2026-12-10).
- [ ] Map art production approach and licence agreed.
- [ ] Human playtest of Level 001 and the menu / map flow.
