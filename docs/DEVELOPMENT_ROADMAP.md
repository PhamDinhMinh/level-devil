# Development Roadmap

| Phase | Scope | Status |
|---|---|---|
| **1 · Game Design & Visual Foundation** | Pencil file (36 boards), 13 docs, map data for 200 levels, Level 001 detailed design | Done. Open items tracked in [DESIGN_QA_REPORT.md](DESIGN_QA_REPORT.md) |
| **2 · Core Prototype** | Godot project, player controller, Stage/Trap framework, Level 001 (5 stages) playable, HUD, instant respawn, save, settings, EN/VI, automated tests | **Done on desktop**. Merged into `main` on 2026-12-10. See [PHASE_2_IMPLEMENTATION_REPORT.md](PHASE_2_IMPLEMENTATION_REPORT.md) |
| **2.1 · Review, polish & flat UI** | Code review fixes (player/trap tween lifecycle, save hardening, runner modals and Back, active play time), Stage 03 take-off window, flat UI in Godot and Pencil, cold-start instrumentation, long-session QA | **Done**, merged into `main` on 2026-12-10. One Android phone used for smoke QA. See [PHASE_2_1_REVIEW_REPORT.md](PHASE_2_1_REVIEW_REPORT.md) |
| **3 · Meta & UI** | Navigation, Splash → Main Menu, World Overview, Adventure Map (JSON-driven, 10 worlds / 200 nodes), Level Card, progression and World Complete, tabbed Settings, language picker, app icon (1B approved and applied) | **Implementation complete.** Merged into `main` on 2026-12-10, tag `phase-3-complete`. QA and artwork items are deferred (see [Phase 3 deferred items](#phase-3-deferred-items)). See [PHASE_3_IMPLEMENTATION_REPORT.md](PHASE_3_IMPLEMENTATION_REPORT.md) |
| **4.0 · Gameplay research, trap engine & level pipeline** | Reference research on the phone, trap engine v2 (+6 traps, catalog), level / stage schema v2, validator and tools, solution bot, D1–D7 difficulty, Pencil production templates (board 36), World 01 content plan (95 stage concepts), engine-issue reproductions, Android QA | **Done and approved by the user (2026-12-11).** Tag `phase-4.0-complete`; merged into `main` together with Phase 4.1 (fast-forward, 2026-12-11). See [PHASE_4_0_IMPLEMENTATION_REPORT.md](PHASE_4_0_IMPLEMENTATION_REPORT.md) |
| **4.1 · Batch 1: Level 001–005** | **Workflow (user, 2026-12-10):** <br>1. play every stage of reference L1–L5 on the phone;<br>2. analyse each stage;<br>3. propose an upgraded version of each;<br>4. design 25 new stages in Pencil for **approval**;<br>5. build in Godot only after approval;<br>6. automated tests plus a phone playtest;<br>7. polish, commit, push.<br>Level 001 is fully redesigned (the current one is a prototype). First task: better ADB control and observation tools | **Done and approved by the user (2026-12-11).** 25 stages built from the approved designs, final QA on the phone. Merged into `main` (fast-forward), tag `phase-4.1-complete`. Open polish items: [WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md). Reports: [PHASE_4_1_IMPLEMENTATION_REPORT.md](PHASE_4_1_IMPLEMENTATION_REPORT.md), [PHASE_4_1_TEST_REPORT.md](PHASE_4_1_TEST_REPORT.md), [PHASE_4_1_PERFORMANCE_REPORT.md](PHASE_4_1_PERFORMANCE_REPORT.md) |
| **4.1.1 · Gameplay Difficulty Audit (Batch 01)** | Added 2026-12-14 after the user's own playtest found Level 001–005 much easier than reference L1–L5. Compare all 25 stages with the reference on the phone; check "a hole appears but Nib does not fall"; list defects and hints; propose a stage-by-stage upgrade, a movement decision and a new D curve for Level 001–020. **No production gameplay, Pencil or physics change** until the user approves | **Done and accepted by the user (2026-12-15). Closed:** the user played the final release APK on the OPPO, confirmed the touch controls and accepted Level 001–005 (25 stages, P-S2, camera REF, G2 Sunset Mint, brick margins, scale, minimal HUD, touch controls, Visual Trap Consistency, Trap Engine). Level 001–005 is frozen. Closeout: [WORLD_01_BATCH_01_R4_ACCEPTANCE_REPORT.md](WORLD_01_BATCH_01_R4_ACCEPTANCE_REPORT.md); backlog reviewed (16 closed, 6 open, W01-021 moved to Phase 6). Fast-forwarded into `main`, tag `phase-4.1.1-complete`. History: audit approved (2026-12-14); the rework ran as R1–R4. R1.1 approved 2026-12-14 (P-S, D1–D7): [WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md](WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md). **R1.2 Physics Prototype done, waiting for the user's play on the OPPO**: P-S runs only in the debug Physics Lab (14 zones, live physics/camera/buffer/spike toggles); production physics unchanged until the user confirms. Report: [WORLD_01_PHYSICS_PROTOTYPE_REPORT.md](WORLD_01_PHYSICS_PROTOTYPE_REPORT.md). R1.2.1 Physics Feel Refinement done: the reference arc re-measured frame by frame (head 58 px / ≈ 0.43 s); arc variants in the lab; [WORLD_01_PHYSICS_FEEL_REFINEMENT_R121.md](WORLD_01_PHYSICS_FEEL_REFINEMENT_R121.md). **P-S2 approved 2026-12-14 as the official physics for all 200 levels** ([PHYSICS_TUNING.md](PHYSICS_TUNING.md)); camera R preferred, production camera open until the control band is solved. **R1.3 Engine and Gameplay Foundation Fixes done, waiting for the user's review**: HOLE-01/02/03, HINT-01, W01-002, P-S2 with the shared traps, per-stage baseline hook (old stages stay legacy), validator rules (trap hole ≥ 48 pt, chase not slower), lab camera R+BAND, new difficulty rules; [WORLD_01_ENGINE_REWORK_REPORT.md](WORLD_01_ENGINE_REWORK_REPORT.md). R1.3 approved 2026-12-14 (`28b26b0`); rule badge and lines changed to never shown. **R2.0 Camera Foundation done, waiting at the Camera Gate**: the reference camera measured on the OPPO (fixed room per stage, 1280 × 720 view of a 27 × 15 module room, hero 5.4 %, buttons under the lowest floor, 0.6 s death shake); prototype camera REF in the Physics Lab (zones 15–18), `Stage.view_rect`, suite 25; [WORLD_01_CAMERA_REFERENCE_REPORT.md](WORLD_01_CAMERA_REFERENCE_REPORT.md). **Camera Gate and Visual Polish Gate approved and closed 2026-12-14**: G2 Sunset Mint for World 01 (palette, terrain, background, decorative brick margin walls, production kit on Pencil board 49), the REF fixed camera per stage, P-S2, the character / object / gameplay scale, collapse into a real hole, the minimal HUD (Pause, 5 stage pips, Restart; no death count, timer or score) and outline rectangle buttons; trial in lab zones 16 and 19 (`0a331e8`, [g2-final/README.md](research/r2-0/visual-polish/g2-final/README.md)). No more palette, camera or physics research unless a real bug is found. **R2.1 Pencil redesign of Level 001–005 done, waiting at the Design Gate (2026-12-14).** Design and docs only. The goal is every stage harder, more surprising and with more trap layers than the reference. All 25 stages are on Pencil board 50 (the 25-stage overview is frame 50.0), with tiers D3–D4 / D3–D5 / D3–D5 / D3–D6 / D4–D6. Old boards 37–41 are marked SUPERSEDED. PNGs are in `design/screenshots/r2-1/`. Report: [WORLD_01_BATCH_01_REDESIGN_REPORT.md](WORLD_01_BATCH_01_REDESIGN_REPORT.md). The verdict "harder than the reference" comes after R3 and R4. R2.1 Design Gate passed 2026-12-14 (`1773871`, `1449940`). **R3 Godot done 2026-12-14, waiting at the Gameplay Review Gate**: all 25 stages built from board 50 (`e35fb61`, `a92d2b4`, `44dfee8`, `f63b7fc`, `adcaf05`), 341 tests / 7946 checks pass, validator clean, every stage meets its tier floor, release APK installed on the OPPO with the save kept; report [WORLD_01_BATCH_01_R3_TEST_REPORT.md](WORLD_01_BATCH_01_R3_TEST_REPORT.md). The user played all 25 stages on 2026-12-15 (gameplay good); their visual finding is fixed in the **Visual Trap Consistency Review** (disguised trap pieces drawn as joined terrain at rest; suite 27; OPPO perf pass 25 / 25 at ≈ 59 FPS, PSS flat; [WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md](WORLD_01_VISUAL_TRAP_CONSISTENCY_REPORT.md)), new release APK installed for the re-check. **Visual Trap Consistency approved 2026-12-15 as mandatory for all 200 levels** (suite 27 now covers every produced stage, plus reset and no-per-frame-redraw checks). **Level 001–005 gameplay accepted by the user 2026-12-15.** **Final Touch Controls Review done, waiting for the user's play on the OPPO**: Left / Right / Jump re-measured from the reference on the OPPO and matched (174 × 72, gap 60, bottom 30, full-height touch zones, held-touch fixes; suite 28; [WORLD_01_TOUCH_CONTROLS_REVIEW.md](WORLD_01_TOUCH_CONTROLS_REVIEW.md)). R4: the user played 003·4, the flip stages on touch and all other stages, and accepted them on 2026-12-15. Branch `feat/world-01-difficulty-rework`. Report: [WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md](WORLD_01_BATCH_01_DIFFICULTY_AUDIT.md). Regression suites `test_22_hole_audit` and `test_24_engine_rework`. Next, once approved: 4.1.2 Difficulty Rework (physics decision, engine fixes, Pencil redesign of the 25 stages for approval, Godot, phone playtest) |
| **4.2 · Batch 2: Level 006–010** | [Production strategy from Level 006](#production-strategy-from-level-006) with reference L6–L10; QA per the [QA strategy](#qa-strategy-from-phase-42) | **Done and accepted by the user (2026-12-16).** 25 stages (Reference-first: every reference trap RETAINED in order, plus ADDED), Visual Trap Consistency, engine components (moving platform + first-input trigger, spring trap, teleporter, body rule / size dome, puppet door). The user played all 25 stages on the OPPO release build and accepted the gameplay. Late fixes: size dome at the reference 30 × 18 with trigger = mound, and the 009·2 skip closed; Level 009 re-accepted. Merged into `main`, tag `phase-4.2-complete`. Reports: [BATCH_02_QA_REPORT.md](BATCH_02_QA_REPORT.md), [BATCH_02_STAGE_MAPPING.md](BATCH_02_STAGE_MAPPING.md), [BATCH_02_PROGRESS.md](BATCH_02_PROGRESS.md) |
| **4.2.1 · Mass Production Optimization** | Lighter level pipeline for the remaining 950 stages without lowering quality | **Done and accepted by the owner (2026-12-16).** Spec as single source, QA scopes + state-based device replay, Pencil cards and batch doc generated from the spec, ceiling rule and feasibility probes. Only gameplay change: the 006·4 Lip softlock fix (owner-approved). Merged into `main`, tag `phase-4.2.1-complete`. [PHASE_4_2_1_IMPLEMENTATION_REPORT.md](PHASE_4_2_1_IMPLEMENTATION_REPORT.md) |
| 4.3 · Batch 3: Level 011–015 | Reference L11–L15 with the Phase 4.2.1 workflow ([LEVEL_PRODUCTION_GUIDE.md §11](LEVEL_PRODUCTION_GUIDE.md#11-mass-production-workflow-phase-421)) | **Done 2026-12-18**: owner approved Design Gate G14 and the closeout ([PHASE_4_3_CLOSEOUT_REPORT.md](PHASE_4_3_CLOSEOUT_REPORT.md)); fast-forwarded into `main` (`db75614`), tag `phase-4.3-complete` |
| 4.4 · Batch 4: Level 016–020 | Same workflow with reference L16–L20; completes World 01 | **On `main` since 2026-12-22**, G14 approved the same day; World 01 has all 20 levels. [Closeout report](BATCH_04_06_CLOSEOUT_REPORT.md) |
| 4.5 · World 01 QA & polish | Full World 01 QA (world-level tier of the [QA strategy](#qa-strategy-from-phase-42): full real-time suite, 20-minute soak, 100+ death stress, performance, memory leaks, full regression); gameplay polish and the [World 01 polish backlog](WORLD_01_POLISH_BACKLOG.md) (P1 items first); Pencil ↔ Godot sync of every World 01 stage; final World 01 artwork. Audio and the Control Layout editor / Quick Settings land here unless done during the batches | **Started 2026-12-23**: what is done and what is left in [WORLD_01_QA_STATUS.md](WORLD_01_QA_STATUS.md) |
| 5 · Scale-out | Worlds 02–10 content (levels 021–200), remaining locales, tablet assets | **Started with World 02** (not released, Coming Soon). Batch 05 (021–025) and 026–029 of Batch 06 on `main` since 2026-12-22; 030 and Batch 07 (031, 032) approved for now, on `feat/world-02-batch-07` |
| 6 · Release prep | Store assets, package / bundle ID decision, privacy, performance and device QA (**real multi-device testing is mandatory before any production release**, see [Deferred items](#phase-3-deferred-items)) | Not started; the store export tool of W01-027 to W01-029 and the licence screen of W01-030 exist (2026-12-23) |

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
| QA | Human playtest of World 01 (Levels 001–020) and the menu / map flow (debug APK); first targets are the P2 items in [WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md) | Phase 4.5 |
| QA | **Mandatory before production release:** real multi-device testing (at least a 16:9 phone, a tall 21:9 phone, a 4:3 tablet and a low-end device), plus release-build and store QA. Up to Phase 4.1 only one phone (CPH1933, 20:9, debug build) was used; other screen sizes were covered by automated layout tests only (accepted by the user for Phase 4.1) | Phase 6 |
| QA | Thermals, release cold start (device frame times during map drags measured in Phase 4.0: p99 ≤ 17.3 ms, see [PHASE_4_0_PERFORMANCE_REPORT.md](PHASE_4_0_PERFORMANCE_REPORT.md)) | Phase 6 |
| QA | Level Card covering a neighbour node or the marker: reduced in Phase 4.0 (157 → 74 of 160 cases, 0 on 4:3); **short screens now use the Compact Level Card (Phase 4.1 M6)**. Controls tab needs a scroll on 390 pt-high screens | Controls tab: later |
| QA | Engine Control growth (≈ 30–40 B per Control ever created, Godot 4.7.2; reproduced in `tools/repro/control_growth`); desktop data dir shared by debug and release | watch / upstream |
| QA | Headless-only engine messages (`Parameter "t" is null`, dummy texture RID, ObjectDB token at exit): **investigated in Phase 4.0**, engine bugs reproduced without project code (`tools/repro/`), no failed checks. See [PHASE_4_0_PERFORMANCE_REPORT.md](PHASE_4_0_PERFORMANCE_REPORT.md) | watch / upstream |
| Artwork | Final map art. `art/maps/*` are AI placeholders, internal prototype only, not for store or marketing | W01 in Phase 4.5, W02–W10 in Phase 5 |
| Artwork | Store listing art (screenshots, feature graphic). The app icon itself is final (1B) | Phase 6 |
| Design | Hold-to-reset, Control Layout editor, Quick Settings sheet (boards 26, 28) | Phase 4.5 at the latest |
| Release | Package / bundle ID, release keystore and signing (never committed) | Phase 6 |
| Release | **Mandatory before the store** (owner 2026-12-18): remove bot / validator code and design metadata from the production export, check the real APK / AAB contents, Pixelify Sans LD licence notices ([W01-027 … W01-030](WORLD_01_POLISH_BACKLOG.md)) | Phase 6 |

## Phase 4 entry criteria

- [x] Phase 2 and Phase 3 merged into `main` (2026-12-10, tag `phase-3-complete`).
- [x] Icon approved (1B, 2026-12-10).
- [x] The user asks to start Phase 4 (Phase 4.0 spec, 2026-12-10).
- [ ] Map art production approach and licence agreed (moved to Phase 4.5, with the final World 01 artwork).
- [ ] Human playtest of Level 001 and the menu / map flow (moved to Phase 4.5, see the polish backlog).

## Phase 4.0 exit status

- [x] Reference gameplay researched on the phone within the method's limits (7 stages cleared, 1 attempted), [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md).
- [x] Reusable trap engine for the World 01 plan: [TRAP_ENGINE_ARCHITECTURE.md](TRAP_ENGINE_ARCHITECTURE.md), [TRAP_CATALOG.md](TRAP_CATALOG.md).
- [x] Level and stage schema v2, validator and production tools: [LEVEL_SCHEMA.md](LEVEL_SCHEMA.md), [LEVEL_PRODUCTION_GUIDE.md](LEVEL_PRODUCTION_GUIDE.md).
- [x] Automated gameplay validation and D1–D7 difficulty: [GAMEPLAY_VALIDATION_GUIDE.md](GAMEPLAY_VALIDATION_GUIDE.md), [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md).
- [x] Pencil production templates (board 36) and 95 stage concepts for Levels 002–020: [WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md).
- [x] Level 001 still works (tests and device); save kept on the phone (`install -r`, byte-identical).
- [x] No regression failure: [PHASE_4_0_TEST_REPORT.md](PHASE_4_0_TEST_REPORT.md).
- [x] Phase 3 engine-error report: [PHASE_4_0_PERFORMANCE_REPORT.md](PHASE_4_0_PERFORMANCE_REPORT.md).
- [x] Commits pushed per milestone on `feat/level-production-foundation`.
- [x] Pencil file saved in the app (Cmd+S, 2026-12-10) and committed with board 36.
- [x] User review of Phase 4.0: approved 2026-12-11 (palette C Bright Hills chosen at the Phase 4.1 Design Gate; Phase 4.1 started 2026-12-10).

## Phase 4.1 entry criteria

- [x] Strategy set by the user (2026-12-10): batches of 5 levels, Research → Design → Implementation → QA. Details: [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §0, plan: [WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md) (all concepts are drafts).
- [x] Phase 4.0 reviewed and approved by the user (2026-12-11).
- [x] The user asks to start Phase 4.1 (batch 1 research started on `feat/world-01-batch-01`).

## Phase 4.1 gates (batch 1)

- [x] ADB control and observation tools improved (on-device key timing, faster timestamped capture, attempt log).
- [x] All stages of reference L1–L5 played and recorded. None skipped or assumed; any stage that is too hard is escalated to the user.
- [x] Per-stage analysis and upgrade proposals written ([BATCH_01_RESEARCH_REPORT.md](BATCH_01_RESEARCH_REPORT.md)); reviewed at the Research Gate.
- [x] Research Gate approved by the user (2026-12-10): 1:1 themes, batch 1 curve (001 D1–D2 … 005 D3–D5), re-checks of L4 S3 and L5 S5 done, totals reconciled. Checkpoint tag `batch-01-research-gate`.
- [x] Engine foundation: `moving_block`, `hidden_platform`, `pickup`, `control_rule` with test fixtures (suite 20); global player physics unchanged; full suite green.
- [x] Compact Level Card (board 43) and World 01 palette A / B / C (board 42) exported for the user's choice. Palette C chosen later at the Design Gate.
- [x] 25 stages designed in Pencil (boards 37.0–41.5): layout, BEFORE / TRIGGERED / AFTER, zones, chain, solution, wrong moves, upgrade, D tier, timing window. Screenshots in `design/screenshots/batch01/`; summary and open points in [WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md) § Batch 1 final designs. Old Level 001 boards 29–33 are marked SUPERSEDED.
- [x] First Design Gate review (2026-12-10):
  - **Nib:** the official sprite is restored on every board (board 44) and approved by the user.
  - **Warning rule:** changed to "troll first, fair second" (board 45). The 12 stages concerned were revised, and every board has a Troll · Tell · Memory card.
  - **Palette:** C · Bright Hills is chosen and completed (board 46). The Nib outline is soft cream, used only on dark backgrounds.
  - **Compact Level Card:** the Play button is flattened.
  - **Checks:** all 25 boards were re-checked (data checks, layout, visuals).
  - **Screenshots:** re-exported to `design/screenshots/batch01/`.
- [x] **Final Design Gate: the user approves the 25 stages** (2026-12-10): Palette C Bright Hills with the bright sky, ink spikes, official Nib with no outline on Bright Hills, Compact Level Card with the flat Play button, Troll First / Fair Second, `memory_mark`, and `collapse_wave` at D2 for 001·4 only as a conditional exception (default min tier stays D3). Checkpoint tag `batch-01-design-gate`.
- [x] Approved stages built in Godot (M1–M5, 2026-12-11); `validate_levels` 0 errors; bot clears every stage; suites green (final: 273 tests, 5,886 checks; real time and 20-minute soak passed).
- [x] Phone playtest per level (M1–M5) and final QA on the phone (M7: 25 / 25 stages, 149-death soak, frame time, memory, logcat on the M6 build; final APK re-checked: Restart Stage on 004 · 2 / 004 · 4, Level 001, Level 005, 56-death soak); save compatible (schema v3 keeps Level 001 completion).
- [x] M7 fixes approved by the user (2026-12-11): Restart Stage hides found stones; replay tool tail; Level 005 rule lines readable without colour (pattern, ink edge, caps; Pencil boards 41.1–41.5 and 47 in sync).
- [x] Polished (M6: Compact Level Card, background hills, HUD chip), committed and pushed per milestone.
- [x] User review of Phase 4.1: approved 2026-12-11, no re-run of the full real-time or soak tests required. Polish items recorded in [WORLD_01_POLISH_BACKLOG.md](WORLD_01_POLISH_BACKLOG.md).
- [x] Merged into `main` by fast-forward (Phase 4.0 and 4.1 together), full fixed suite and validator re-run on `main`, tag `phase-4.1-complete`.
- [x] Phase 4.2 started by the user (2026-12-11).

## Phase 4.2 gates (batch 2)

Restarted on 2026-12-15 under the [production strategy from Level 006](#production-strategy-from-level-006). The
2026-12-13 gate list (seven decisions, ≥ 14 f windows, curve A, tells and memory marks) is void
([BATCH_02_STRATEGY_REVIEW.md](BATCH_02_STRATEGY_REVIEW.md) §2).

- [x] M0 QA tooling complete (`4607a23`): content filters, PASS / FAIL / SKIP / TIMEOUT / NOT RUN, suite timing.
- [x] M1 research complete, 25 / 25 documented clears (Claude 17, user 8); reused as it is.
- [x] Phase 4.1.1 closed and `main` merged into the batch branch (2026-12-15).
- [x] Engine components approved by the user (2026-12-15): moving platform + first-input trigger, spring trap, teleporter, body rule, puppet door. Not approved: move-while-moving (only with a proven reference need).
- [x] **Research Gate completion:** verify only the UNKNOWN items (L6 S2 reversal trigger, air momentum off a moving platform, L8 S5 hunter, L8 exit anchors, L9 S3–S5 details, L10 S4 decoy trigger, key timings). Anything not verified stays UNKNOWN.
- [x] Engine components as shared fixtures with tests; no change to P-S2, global physics or Level 001–005.
- [x] **Design Gate:** 25 stages in Pencil, all reference traps RETAINED in order plus ADDED traps, mapping table per stage, PNG per stage and overview. Stop for the user's review; no Godot stage before approval.
- [x] Implementation, QA and closeout per [templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).
- [x] Gameplay Review Gate: the user played Level 006–010 on the OPPO and accepted the gameplay (2026-12-16).
- [x] Size dome redone to the measured reference 30 × 18 with trigger = mound; 009·2 skip closed; Level 009 and the
  Size Dome design accepted by the user (2026-12-16).
- [x] Merged into `main`, tag `phase-4.2-complete` (2026-12-16).
- [ ] Next (user, 2026-12-16): optimise the mass-production workflow before Level 011–015.

## QA strategy from Phase 4.2

Approved by the user at the Phase 4.1 closeout (2026-12-11). Quality is not lowered: **every stage is still played by hand on the phone**. What changes is how often the long automated runs are repeated.

| Cadence | Required |
|---|---|
| **Every level** | `validate_levels` (0 errors); solution bot for the level (suite 19 filtered to the level); targeted tests for the traps and mechanics it uses (suites 20 / 21 filtered); all 5 stages played by hand on the phone (intended route, wrong moves and skip attempts, death / respawn with the trap look reset, Restart Stage, pause); suite 27 for the level's stages |
| **Every batch (5 levels)** | Full fixed-step suite; regression tests for everything the batch touched; quick FPS / RAM check on the phone (one SurfaceFlinger window in play, PSS over a short death soak, one cold start); short batch report |
| **Every world (20 levels)** | Full real-time suite; 20-minute soak; stress test with 100+ deaths on the phone; performance and memory-leak check; full regression; world report. For World 01 this is Phase 4.5 |
| **Immediately, on any change to the engine, physics, save or lifecycle** | The deep tests for that area, whatever the cadence: real-time timing and margin tests (physics, traps), save fault and migration tests (save), lifecycle, pause and memory trend tests (lifecycle), plus a short soak if memory could be affected |

Rules:

- **Do not re-run long tests for changes that cannot affect what they test.** Layout, colour or stage-data changes that leave the tested function alone need the validator, the affected level's bot and a phone check, not a full real-time run or a soak.
- **Never skip the hand play of each stage** on the phone, and never relax an assertion to save time.
- **Report every test as PASS, FAIL, SKIP, TIMEOUT or NOT RUN.**
  - A skipped test is never counted as passed.
  - A run cut by a time limit lists the tests it did not reach as NOT RUN.
  - A test stopped by the timeout is TIMEOUT, not FAIL.
- **Track the time of every suite.** Each report lists the wall time per suite. A suite that takes more than 1.5 × its last recorded time, or more than 10 minutes in fixed step, is flagged and explained in the report.

**Test runner work: done in Phase 4.2 M0** (`tests/test_main.gd`, `tests/qa_filter.gd`, `tools/run_tests.sh`, checked by suite 29 `qa_tooling`, numbered 22 before the Phase 4.1.1 merge). The runner scales to 200 levels / 1,000 stages without replaying everything in real time:

- **Filters on top of `--suite` / `--test`:**
  - `--world=01`;
  - `--level=006` or `--level=006-010`;
  - `--batch=2`;
  - `--trap=moving_block,control_rule`.
  - Stage-driven suites (18, 19, 21) only run the matching stages. Trap tests run only for the matching traps.
- **Status per test** in the JSON report and the summary line: `pass`, `fail`, `skip`, `timeout`, `not_run`. A run that hits its time limit still writes the report, with the remaining tests as `not_run`.
- **Per-suite wall time** in the report, compared with the previous report of the same name, and a warning line for unusually slow suites.
- **Real-time mode honoured everywhere:** tests that are deterministic only in fixed step skip themselves in real time (the `--mode=realtime` check fixed in Phase 4.1), and report SKIP.
- **Shared engine never filtered out:** a content filter only narrows stage loops (suites 18, 19, 21) and trap-named tests in the trap suites (03, 10, 17, 20). Every other suite, and every trap-suite test that names no trap (reset contracts, zones, chains, memory marks, scene memory), always runs. A level filter also selects the traps that level uses.
- **Run time limit:** `TEST_TIMEOUT` makes the runner stop itself 30 s early, mark the running test TIMEOUT and the rest NOT RUN, and still write the report (`tests/output/<out>.progress.json` names the running test if the shell backstop fires).
- **`--list=1`** prints the plan (selected stages, tests, filter skips) without running anything.
