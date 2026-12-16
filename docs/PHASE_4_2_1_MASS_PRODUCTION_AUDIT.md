# Phase 4.2.1 · Mass Production Optimization · audit and proposal

Branch `feat/mass-production-optimization` (from `main` a447dbb, tag `phase-4.2-complete`), 2026-12-16.
**Status: proposal, waiting for the owner's approval.** Nothing in the pipeline has changed yet. Level 011–015 is
not started.

Progress so far: 10 / 200 levels (50 / 1,000 stages); 950 stages remain.

## 0. Sources and how the numbers were taken

- Code read:
  - generator: `tools/levels/build_batch01.py` and the specs `tools/levels/batch0{1,2}/*.py`;
  - validation: `core/validation/*`;
  - tests: `tests/test_main.gd`, `tests/qa_filter.gd`, the suites;
  - Android: `tools/android/*` and `autoload/perf_trace.gd`;
  - traps: `traps/*` and `core/traps/*`;
  - Pencil renderer: R2.1, text node `P179g9`.
- Docs read: the Batch 01–02 reports, `LEVEL_PRODUCTION_GUIDE.md`, `templates/GATE_CHECKLISTS.md`.
- Test times come from the runner's own JSON:
  - `tests/output/l009.json` (2026-12-16);
  - `tests/output/b2_merge_fixed.json`;
  - `tests/output/timing_fixed.json`.
- Elapsed times come from commit timestamps on `main`. They measure the time between checkpoints of the working
  sessions, **not** the owner's effort, and some levels overlapped. The proposal below does not depend on them.
- No human time was measured anywhere. Section 5 therefore estimates reductions in **counts**: steps, files,
  syncs, test seconds. It does not estimate hours.

## 1. Bottlenecks found

### 1.1 Pencil and Godot hold two copies of the same stage

- Stage geometry lives in the Python spec, which builds Godot.
- The same geometry is typed a second time into Pencil `execute` calls for the cards:
  - Batch 01 kept it in text nodes `DATA_L001`–`DATA_L005`;
  - Batch 02 kept it only inside the calls.
- Nothing converts the spec into Pencil data. The renderer is already data-driven: `R21.card(dest, sp)` builds a
  whole card (Player view, state views, DEV overlay, notes) from one object `sp`. Only its input is hand-made.
- So every gameplay change is repeated in Pencil, often node by node. Batch 02 examples:
  - 7 `.pen` commits from 2026-12-15 to 2026-12-16 (10d9617, 3d14107, e992da1, 63a6863, b267790, 6fae778,
    2c02fd5);
  - Level 009 alone was re-synced 3 times;
  - the dome change patched 48 dome nodes and 24 terrain nodes one by one.
- Each `.pen` commit needs the owner's Cmd+S (Pencil has no autosave), so each sync is also an owner round trip.

### 1.2 The design document repeats the spec by hand, and drifts

- `BATCH_02_STAGE_MAPPING.md` has 1,606 lines. 423 of them (26 %) carry coordinates or timings that already sit in
  the spec or in test output.
- The 009·2 values appear in 4 places, and after one day two of them were wrong:
  - the Grow dome is "x 120" at line 745 and "x 108" at line 1406; the spec says 117–147;
  - the gap is "x 1080–1152" at line 1410; the spec says 1176.
- Test counts were typed 20 times across the Batch 02 docs, with 9 different values. `--level=009` alone shows 391,
  399 and 400.
- The R/A ids (R1…, A1…) exist only in comments in the specs and in hand-written tables.
- Real design reasoning (why harder, decisions, finding → change) is about 30–35 % of the file. That is an
  estimate by reading, not a measurement.

### 1.3 A "targeted" test run is almost a full run

- `--level=009` planned 400 tests and took 47.7 s. The last full fixed run took 65.5 s (357 tests then).
- Content filters narrow only two things (`qa_filter.gd:13-19`):
  - the stage loops in suites 19 and 21;
  - tests named after a trap in suites 03, 10, 17 and 20.
- Every other suite always runs in full. That is by design ("shared-engine regression plus the targeted content,
  never less").
- In the 009 run, these suites took 41.5 of the 47.7 s:

  | Suite | Seconds | Note |
  |---|---|---|
  | 23 physics lab | 12.6 | unrelated to level data |
  | 19 bot | 10.1 | |
  | 27 trap look | 8.1 | covers all stages |
  | 14 navigation | 4.1 | |
  | 15 map | 3.6 | |
  | 22 hole audit | 3.0 | Levels 001–005 only |

- There is no "changed files → affected suites" rule and there are no test tags.
- A spec-only change still runs the physics lab, the map and the menus.

### 1.4 Skip checks are not kept as tests

- Batch 01 keeps a `WRONG` table for all 25 stages (`test_21_batch01_stages.gd:11-121`), so its skips stay tested.
- Batch 02 has no such table. Its skip checks are prose plus ad-hoc bot runs. The only persisted Batch 02 bypass
  test is the one added for 009·2 on 2026-12-16.
- The 009·2 walk-through shortcut existed in the version the owner accepted on the first review. It was found only
  after the owner's second review. A kept wrong-route list per stage would have caught it at the stage commit.
- Validator gaps (`level_validator.gd`, `stage_geometry.gd`):
  - no timing feasibility;
  - ceilings are ignored in the reach graph (`stage_geometry.gd:119-120`);
  - no softlock check;
  - no bypass search.
- Impossible geometry and timing were caught by a separate pre-implementation review (4c2ce5e), after the Design
  Gate.

### 1.5 Android replays are open-loop by wall time

- QaPlay injects keys at absolute `System.nanoTime()` times (`QaPlay.java:141-170`). Its only state check is a
  pixel "ready" poll before the start (`qaplay.py:90-119`).
- The scripts come from the headless trace: physics frames ÷ 60 = seconds (`trace_solution.gd:69-87`).
- On the phone, physics advances from real frame time (vsync, avg 58.2–59.6 FPS), so the same seconds land on a
  different number of physics frames.
- Measured cost: Level 010 replays needed a different time stretch per stage. 010·1 died unstretched and at
  +1.5 %, and cleared only at +2.2 % (`BATCH_02_QA_REPORT.md:54-57`).
- A state-based on-device bot already exists. The debug `r3` autoplay (`perf_trace.gd:214-247`) runs the real
  `SolutionBot` in the real LevelRunner and waits on game state. It cleared 25 / 25 with 0 deaths. Two limits:
  - it is perf-only;
  - it needs a temporary `project.godot` edit, because the binary export empties the solution string arrays.
- The game prints nothing on death, clear or trap fire, so adb sees no state stream.

### 1.6 Engine: reuse is already good

- No stage-specific runtime code: 0 branches on stage or level numbers in `core/`, `traps/`, `player/`,
  `scenes/`, `ui/`.
- 20 trap components are configured only by exports. Batch 02 added 5 (992 lines). Each level then added +78 to
  +145 lines of engine extensions, all generic (e.g. `crush`, `rise_with`, `hop_arcs`).
- This part works and needs no redesign. The cost is when a missing capability is discovered: during
  implementation instead of at the Research Gate.

### 1.7 Docs and Git volume

- Batch 02 produced about 3,000 lines / 45k words of docs, plus 50 screenshots (11 MB).
- From 2026-12-15 there were 36 commits on `main`: 15 docs-only, 7 Pencil-only.
- The roadmap row for 4.1.1 is one line of 5,746 characters.
- The gotchas in `BATCH_02_PROGRESS.md` repeat `SESSION_CONTINUITY_NOTES.md`.

### 1.8 What must stay human

- Playing the reference stages (research, the owner's help rule).
- Choosing the ADDED traps and "why harder".
- The Design Gate and the Gameplay Review Gate (owner).
- Feel play on the phone.
- Cmd+S in Pencil.

None of the proposals below removes these.

## 2. Single source of truth: the stage spec

The Python spec (`tools/levels/batch0N/lNNN.py`) is already the source for terrain, spawn, door, trap placement,
triggers, timings, difficulty and the solution route. It builds the `.tscn` and the `.tres` that the validator and
the bot read. Three things are missing; all can be added as optional keys, so the existing specs stay valid:

| Data | Today | Proposed key in the stage dict |
|---|---|---|
| Trap mapping R/A | comments + hand tables | `"map": [("R1", "reference text", ["NodeA", "NodeB"], "RETAINED"), ("A1", "…", ["NodeC"], "ADDED")]`; the build checks every node name exists and every reference R-id is present |
| Wrong routes / skip checks | prose (Batch 02), `WRONG` table (Batch 01) | `"wrong": [("tiny hops R", "<bot route>"), …]`; each must fail |
| Design notes | hand text | `"why"`, `"decisions"`: short strings; the long reasoning stays in the doc |
| Pencil views | typed per card | derived (section 3); only `"views"` overrides when a state needs a manual pose |

Everything else in the Pencil card and the mapping tables is derived from what the spec already holds:
- `solids` → terrain;
- nodes → traps;
- `trigger_rect` → DEV zones;
- the bot trace → the DEV solution line;
- `def` → tier, goal and par.

## 3. Pencil: generate the cards from the spec

Add a small exporter `tools/levels/pencil_export.py LEVEL`. It converts the spec into the `sp` object that
`R21.card` already reads, and writes it to `design/specs/lNNN.json`, a local, versioned file:

- terrain and spikes from `solids` and spike nodes;
- each trap kind to its R2.1 drawer (`blk`, `spr`, `tile`, `dome`, `door`, `emb`), using the same drawing rules as
  the game (`BlockVisual`, the dome 30 × 18);
- `nib` from the spawn;
- DEV zones from the trigger rects;
- the solution polyline from `trace_solution` (feet every N frames);
- labels from the `map` R/A ids.

State views are made by applying each trap's known "after" state. The traps already expose these rects to the
validator (`after_rects`, `solid_rects`). A stage needs at most 3 views:
- Player view: before anything fires;
- Triggered view: after the main traps;
- DEV view: overlay on one of them.

Pencil side: one `execute` per level reads the JSON and **replaces** the level's cards with `R21.card` output,
instead of patching nodes.

- The component library stays: `SM/*`, `Player/*`, the Size dome.
- The card layout stays the one the owner already approved.
- No new frames are added. The cards are rebuilt in place.

Effect:
- a gameplay change means rebuild the spec, then re-run the exporter for that level;
- one Cmd+S per gate, instead of one per sync.

Limit: free-hand art (cloud positions, special arrows, hand-placed labels) becomes either derived or a small
`views` override. A card can still be hand-edited, but the next export overwrites it, so hand edits are reserved
for the Design Gate discussion.

## 4. Implementation and QA

### 4.1 Earlier feasibility checks (before the Design Gate)

The spec is drafted first, and the generator plus the bot run on the **draft** before the owner sees the cards.
This catches impossible distances and timings, the kind 4c2ce5e had to fix after the gate. It changes no rule:
- the owner still approves the design before anything counts as implemented;
- the draft scenes are built only to test feasibility.

**This changes the gate order, so it needs the owner's approval.**

Checks run on every draft:
- validator, plus a new rule: the reach graph respects ceilings (fix `stage_geometry.gd:119-120`);
- the bot solution;
- `window_probe` windows against the tier floor (already in suite 19);
- every `wrong` route must fail;
- generic probes per stage:
  - hold toward the exit (exists: `naive_dies`);
  - "keep running after each trap fires";
  - "wait N s at each trigger".
  These are cheap bot variants that catch run-on shortcuts like 009·2's.

### 4.2 Three QA scopes (no test is deleted or disabled)

| Scope | When | What runs |
|---|---|---|
| Stage | each spec edit | validator for that level; bot + windows + `wrong` + generic probes for the edited stages; suite 27 for those stages |
| Level | each level commit | the stage scope for all 5 stages; the level's component tests (suite 30 / 03 trap-named); **shared-engine suites only if engine files changed** |
| Batch | end of batch | full fixed regression (unchanged), validator on all stages, device QA, FPS / RAM, release APK |

Real-time mode and the 20-minute soak run only:
- after an engine change to physics, player or trap base;
- when a regression is suspected;
- at the world milestone (QA strategy, unchanged).

How "engine files changed" is decided:
- `git diff --name-only` against the last green level-scope run;
- any change under `core/`, `traps/`, `player/`, `scenes/`, `autoload/`, `ui/` or `project.godot` turns on the
  shared suites.

Implemented as a `--scope=stage|level|batch` flag in `tests/test_main.gd` plus a per-suite tag list (engine / ui /
content). Today's flags keep their meaning.

### 4.3 State-based device replay

- Turn the existing debug autoplay into a QA command: `qa_app.py play 9 1-5`.
  - It runs `SolutionBot` on the device, frame-synchronised with the game, through the same input actions as
    today's r3.
  - It is debug/QA builds only, never the release.
- Ship the solutions as a JSON file next to the level (`data/solutions/lNNN.json`), so the binary export no longer
  empties them. This removes the temporary `project.godot` edit.
- Print one logcat line per event (stage start, death with cause, clear, frame count), in debug/QA builds only.
  `qa_app.py` collects them into a JSON like the test runner's.
- Keep QaPlay for what needs real touch input (touch controls, the owner's input checks). Its scripts stay.

Expected result: no per-stage time stretch, and a death is reported with its cause and frame.

## 5. Docs and Git

- **One batch file instead of three or four.** `BATCH_NN.md` holds:
  - generated sections between markers, produced by `tools/levels/batch_report.py`:
    - per-stage R/A table (from `map`);
    - solution and wrong routes;
    - par, windows, validator and test results (from `tests/output/*.json`);
  - hand-written sections: research notes, why harder, decisions, handoff.
  No coordinates or test counts are typed by hand.
- The QA report is written once, at the end of the batch. No per-level report.
- Rules (VTC, Reference-first, no-cloud) stay in their one home (`CLAUDE.md`, `LEVEL_PRODUCTION_GUIDE.md`) and are
  linked, not repeated.
- Roadmap rows: one or two sentences plus links.
- Commits:
  - one commit per level (spec, generated scenes, generated doc sections);
  - `.pen` commits only at the Design Gate and at the batch closeout;
  - the QA-app APK only when a device check is due;
  - one release APK per batch review.
- I do not stop for approval between small steps. I stop only at the two owner gates.

## 6. Estimated reduction (assumptions stated)

| Work item | Batch 02 (measured) | After (estimate) | Assumption |
|---|---|---|---|
| Pencil syncs that need owner Cmd+S | 7 | 2 (Design Gate, closeout) | cards regenerated, not patched |
| Pencil node edits per gameplay change | node by node (e.g. 48 domes + 24 terrain nodes) | 0 manual; 1 export + 1 execute per level | exporter covers the trap kinds already in R2.1 |
| Hand-typed numeric lines in the mapping doc | 423 / 1,606 | ≈ 0 (generated) | design reasoning stays hand-written |
| Test seconds per level iteration (009) | 47.7 s, 400 tests | ≈ 15–20 s with no engine change | sum of the measured content suites (19, 27, 30, 03, validator) scoped to one level; shared suites skipped only when no engine file changed |
| Full fixed run per batch | 65.5 s | unchanged | not reduced on purpose |
| Device replay retries for timing | 010 needed up to 3 stretch values per stage | 0 | on-device bot is frame-synchronised (already shown by r3, 25 / 25) |
| Skip routes kept as tests | Batch 01: 25 stages; Batch 02: 1 test | every stage | `wrong` key plus generic probes |
| Shortcuts found after the owner's review | 1 (009·2) | target 0 | generic probes catch run-on shortcuts |

These are counts and test seconds, not hours. The real effect is measured on Batch 03 (section 9).

## 7. New workflow for a batch of 5 levels

1. **Research** (human + Claude, unchanged rules):
   - play reference L(n)–L(n+4);
   - R-ids, timings, UNKNOWN items;
   - list any engine capability that is missing.
2. **Engine gaps first:** add the missing generic components as tested fixtures, before any stage.
3. **Spec drafts** for the 25 stages, with `map`, solution, `wrong` routes and `why`.
4. **Automatic draft check** (section 4.1). Fix the drafts until green.
5. **Generated review pack:** Pencil cards (exporter + `R21.card`) and the generated mapping tables.
   → **Design Gate (owner).** One Cmd+S, one `.pen` commit.
6. **Implementation = the approved specs.**
   - The scenes are generated.
   - Per level: stage and level QA scopes, then one commit.
   - Changes go into the spec only. The cards are re-exported automatically.
7. **Batch QA:**
   - full fixed regression;
   - validator on every stage;
   - state-based device replay of all 25 stages;
   - perf `r3`;
   - release APK with `adb install -r`.
   → **Gameplay Review Gate (owner).**
8. **Fixes** from the owner's play go into the spec. The cards are re-exported and the affected stage and level
   scopes re-run. Then the closeout: generated report, one `.pen` commit, roadmap line.

## 8. Scope of the change and regression risk

What Phase 4.2.1 would change (tools only):
- new keys read by `build_batch01.py`;
- `pencil_export.py` and `batch_report.py`;
- a `--scope` flag and suite tags in the runner;
- a ceilings fix in the validator's reach graph;
- a generic wrong-route test in suite 19;
- the debug/QA-only on-device replay command;
- solutions written as JSON;
- additions to the R2.1 renderer;
- guide and template updates.

What it would not change:
- physics (P-S2), camera, touch controls, Sunset Mint visuals;
- trap behaviour;
- Level 001–010 gameplay or boards.

| Risk | Guard |
|---|---|
| The generator change alters the accepted levels | Regenerate Level 001–010 and require byte-identical `.tscn` / `.tres` (`git diff` empty) before merging |
| The validator ceilings fix flags accepted stages | Run it on 001–010. Any new finding is reported to the owner, not "fixed" in those levels |
| The scope filter misses a regression | Engine paths force the shared suites; the batch scope is always the full run; nothing is deleted |
| The on-device replay differs from real play | It uses the same input actions as r3. The owner's own play stays mandatory |
| Exported cards differ from the approved 60.x boards | The first export goes to a scratch frame and is compared with the boards. The approved boards are not replaced unless the owner agrees |
| The release build carries debug hooks | Every hook stays behind the debug/QA flag, as `perf_trace` does today; checked in the release smoke test |

## 9. How to measure before and after

Recorded for Batch 02 (above) and again for Batch 03:
- test wall time of each level-scope run, and of the batch full run (runner JSON);
- the number of `.pen` commits and Cmd+S requests per batch;
- the number of manual Pencil sync passes after the Design Gate;
- the number of hand-typed numeric lines in the batch doc;
- device replay: stages cleared on the first try, and the number of stretch retries;
- skip, shortcut or softlock issues found by the owner after a review (Batch 02: 1);
- issues found after the Design Gate that a draft check could have found (Batch 02: the pre-implementation review
  4c2ce5e);
- review rounds per level until accepted.

## 10. Proposed Phase 4.2.1 plan (small steps, applied from Batch 03)

| Step | Content | Check |
|---|---|---|
| M1 | Spec keys `map` / `wrong` / `why`; backfill Level 006–010 from the mapping doc and the skip checks; generic wrong-route test in suite 19 | 001–010 regenerate byte-identical; every backfilled wrong route fails; the accepted routes still clear |
| M2 | `--scope` flag and suite tags; logcat state lines; solutions as JSON; `qa_app.py play` | the batch scope equals today's full run; device replay of 006–010 clears with no stretch |
| M3 | `pencil_export.py` + R2.1 additions; test export of 009 into a scratch frame, compared with board 60.9 | visual diff reviewed with the owner; no approved board replaced |
| M4 | `batch_report.py`; `BATCH_NN.md` template; guide and checklist updates; validator ceilings rule | the generated tables for 006–010 match the spec; report-only on 001–010 |

After M1–M4: stop for the owner's review, then start Batch 03 with the new workflow and record the section 9
numbers.

## Decisions for the owner

1. Approve the spec as the single source, with the new optional keys (`map`, `wrong`, `why`).
2. Approve the Pencil cards regenerated from the spec, with free-hand edits only as `views` overrides.
3. Approve the draft feasibility check **before** the Design Gate. Draft scenes are built only for bot checks, not
   as an implementation.
4. Approve the three QA scopes. Shared suites are skipped at stage and level scope only when no engine file
   changed; the batch scope stays the full run.
5. Approve the debug/QA-only state-based device replay. QaPlay stays for touch input.
6. Approve the docs change: one `BATCH_NN.md` with generated sections, and the QA report only at the batch end.
7. Approve the M1–M4 order. Any item can be dropped or postponed.
