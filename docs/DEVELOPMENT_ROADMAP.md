# Development Roadmap

| Phase | Scope | Status |
|---|---|---|
| **1 · Game Design & Visual Foundation** | Pencil file (36 boards), 13 docs, map data for 200 levels, Level 001 detailed design | Done. Open items tracked in [DESIGN_QA_REPORT.md](DESIGN_QA_REPORT.md) |
| **2 · Core Prototype** | Godot project, player controller, Stage/Trap framework, Level 001 (5 stages) playable, HUD, instant respawn, save, settings, EN/VI, automated tests | **Done on desktop**. Merged into `main` on 2026-12-10. See [PHASE_2_IMPLEMENTATION_REPORT.md](PHASE_2_IMPLEMENTATION_REPORT.md) |
| **2.1 · Review, polish & flat UI** | Code review fixes (player/trap tween lifecycle, save hardening, runner modals and Back, active play time), Stage 03 take-off window, flat UI in Godot and Pencil, cold-start instrumentation, long-session QA | **Done**, merged into `main` on 2026-12-10. One Android phone used for smoke QA. See [PHASE_2_1_REVIEW_REPORT.md](PHASE_2_1_REVIEW_REPORT.md) |
| **3 · Meta & UI** | Navigation, Splash → Main Menu, World Overview, Adventure Map (JSON-driven, 10 worlds / 200 nodes), Level Card, progression and World Complete, tabbed Settings, language picker, app icon (1B approved and applied) | **Implementation complete.** Merged into `main` on 2026-12-10, tag `phase-3-complete`. QA and artwork items are deferred (see [Phase 3 deferred items](#phase-3-deferred-items)). See [PHASE_3_IMPLEMENTATION_REPORT.md](PHASE_3_IMPLEMENTATION_REPORT.md) |
| 4 · Content production | Levels 002–020 (World 01), trap library implementation, audio, final map art for W01–W02 (plan in the Phase 3 report), Control Layout editor / Quick Settings | Not started. Waiting for the user's go-ahead |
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
- [x] Pencil boards 29 and 29.1 (icon concepts, 1B approved) saved and committed.
- [x] Android icon setup reproducible on a fresh clone: `python3 -I tools/setup_android_preset.py` (template without signing data).
- [x] Phase 2, 2.1 and 3 fast-forwarded into `main` in dependency order (no merge commits), regression suites green on `main`, tag `phase-3-complete`.

## Phase 3 deferred items

Phase 3 is complete as implementation. These items are deferred, not done:

| Area | Item | Planned |
|---|---|---|
| QA | Human playtest of Level 001 and the menu / map flow (debug APK) | before or early in Phase 4 |
| QA | Multi-device, low-end, release-build and store QA. Only one phone (CPH1933, debug build) was used, as a smoke test | Phase 6 |
| QA | Device frame times during map drags, thermals, release cold start | Phase 6 |
| QA | Known UI issues: Level Card can cover the player marker or a neighbour node on dense paths; the Controls tab needs a scroll on 390 pt-high screens | Phase 4 polish |
| QA | Engine Control growth (≈ 32 B per Control, Godot 4.7.2); desktop data dir shared by debug and release | watch / upstream |
| QA | Intermittent headless-only engine error in real-time runs (`Parameter "t" is null`, dummy texture RID at exit), pre-existing, no failed checks. See [PHASE_3_TEST_REPORT.md](PHASE_3_TEST_REPORT.md) | Phase 4 |
| Artwork | Final map art. `art/maps/*` are AI placeholders, internal prototype only, not for store or marketing | W01–W02 in Phase 4, W03–W10 in Phase 5 |
| Artwork | Store listing art (screenshots, feature graphic). The app icon itself is final (1B) | Phase 6 |
| Design | Hold-to-reset, Control Layout editor, Quick Settings sheet (boards 26, 28) | Phase 4 |
| Release | Package / bundle ID, release keystore and signing (never committed) | Phase 6 |

## Phase 4 entry criteria

- [x] Phase 2 and Phase 3 merged into `main` (2026-12-10, tag `phase-3-complete`).
- [x] Icon approved (1B, 2026-12-10).
- [ ] The user asks to start Phase 4.
- [ ] Map art production approach and licence agreed.
- [ ] Human playtest of Level 001 and the menu / map flow.
