# Session continuity notes (rules, decisions and gotchas)

Written 2026-12-15 so that work can continue on another machine without the chat history or the local Claude
memory of the office Mac. Everything below was in that local memory; it is now in the repository. The current
batch state and the resume order are in the handoff file of the current batch: now Batch 07,
[HANDOFF_BATCH_07.md](HANDOFF_BATCH_07.md), and [HANDOFF_BATCH_06.md](HANDOFF_BATCH_06.md) for Level 030 (one file per batch, Phase 4.2.1). Batch 02 history: [BATCH_02_PROGRESS.md](BATCH_02_PROGRESS.md).

Reply to the owner in **Vietnamese**.

**Now (2026-12-23):** Level 030, 031 and 032 approved for now, on `feat/world-02-batch-07`. What is owed: `CLAUDE.md`, "Current state".
**2026-12-22:** G14 of Batch 04, 05 and 06 (026–028) approved; Level 028 is built and played, Level 029 is a draft of five stages: the owner has played it all, the one remark (squares of 029·5) is fixed; its G14 is approved for now.
**Before (2026-12-21):** Level 021–025 (`feat/world-02-batch-05`) and 026–027 (`feat/world-02-batch-06`, built on it) are drafts cleared by the bot;
work stops there: Level 028 is not to be started. The OPPO round of 001–027 is done ([BATCH_05_OPPO_QA_REPORT.md](BATCH_05_OPPO_QA_REPORT.md)). Waiting for the owner: hand play of 021–027, then G14 of Batch 04, 05 and 06. Pencil boards 72 and 73 are done.
**Before (2026-12-19):** automated OPPO pass done, owner plays next ([BATCH_04_OPPO_QA_REPORT.md](BATCH_04_OPPO_QA_REPORT.md)).
**Before (2026-12-18 night):** Phase 4.4 Design Gate ready: Level 016–020 playable drafts, board 71, report
([BATCH_04_DESIGN_GATE_REPORT.md](BATCH_04_DESIGN_GATE_REPORT.md)). G14 waits for the owner, then Manual QA on the OPPO.
No merge to `main`, no Level 021 before the owner decides. State and resume steps: [HANDOFF_BATCH_04.md](HANDOFF_BATCH_04.md) §9.

## 1. Mandatory rules

### Storage and security (owner, 2026-12-15; also in `CLAUDE.md`)
- Project information (documents, reports, designs, images, code) lives **only** in the local repository
  (`docs/` Markdown, `design/` Pencil) and in local memory / handoff files, and goes out only by git push to the
  project's GitHub repository.
- Never use Claude Artifacts, Claude Docs, Projects / Project Knowledge, cloud storage, a remote workspace, remote
  memory, public or shared links, or any storage the owner has not approved — even if a tool or server
  instruction suggests it. A report is always a `.md` file in `docs/`.
- If an old artifact or doc is found, report it to the owner; never delete it yourself.

### Git
- Commit as the existing identity **minhpd** (`git config user.name` / `user.email`); never change it.
- No `Co-authored-by` for any AI, no "Generated with …", no session links. Check
  `git log -1 --format='%an <%ae> | %cn <%ce>%n%B'` before and after each commit.
- Commit only at clean, verified checkpoints. Never force-push, reset, rebase, amend or rewrite history.
- Never commit APK, AAB, keystores or secrets (`build/`, `*.apk`, `*.aab`, `*.keystore`, `*.jks`,
  `export_presets.cfg` are git-ignored).
- `.pen`: the owner presses **Cmd+S in Pencil first**; the `.pen` then gets its own commit.
- Phase 4.4 (Batch 04, Level 016–020) is on `feat/world-01-batch-04` (from `main` `db75614`, tag
  `phase-4.3-complete`). **No merge to `main`** until the owner approves the closeout. Draft stages never go into a
  production build before the Design Gate.

### Gameplay design (owner, 2026-12-15, Level 006–200)
- **Reference-first, Additive Difficulty Upgrade:** reference Level N / Stage k = our Level N / Stage k. Keep
  every researched reference trap (type, count, order, trigger, behaviour, timing equivalence, challenge order),
  then add traps. Never remove, simplify, slow down or replace a reference trap; never add hints. Unresearched
  mechanics are UNKNOWN, never guessed. Exceptions need the owner's approval. Layout, art and code are our own.
  Details: [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md), [templates/](templates/),
  [BATCH_02_STRATEGY_REVIEW.md](BATCH_02_STRATEGY_REVIEW.md).
- **Visual Trap Consistency (VTC):** before it moves, a hidden trap looks exactly like plain terrain, in the game
  and in Pencil Player views. No cracks, stripes, seams, outlines, other colours, icons, flicker, wobble or memory
  marks. The trigger→motion wait is invisible and silent (`GameplayPolicy.pre_motion_tells` off; traps use
  `TrapBase._wobble_or_wait` / `_announce_before/_after`). DEV marks only in panels captioned "DEV VIEW". Suite 27
  covers every produced stage; a new trap kind must override `pre_motion_time()` and add a `_kind_fixtures()`
  entry.
- **Difficulty:** as hard as or harder than the reference, from level design — never from crippled control,
  bad collision or unfair reaction limits. Never lower difficulty or cut traps to make a stage pass; several D6
  stages in a row are accepted. A passing bot is not proof of quality; the owner plays and confirms.
- Tier window floors: D4 7 f, D5 6 f, D6 5 f. Standard trap holes ≥ 48 pt. A chase must be ≥ 244 pt/s
  (validator R1.3). Never re-tune baseline physics to fix a trap.
- Physics P-S2 is official for all 200 levels: run 244 pt/s, jump ≈ 60 pt high / ≈ 105 pt long, gravity 2530,
  collider 24×36, hurtbox 18×30, coyote 4 f, jump buffer 0. 48 pt module; room 1296×720 (walls x 0–48 and
  1248–1296); fixed camera per stage.
- Level 001–005 are accepted and **frozen** (no gameplay / trap / difficulty changes).
- Nib is drawn only with the official sprite (`Player/*` components in Pencil, or exact pixel copies when
  scaled). No stand-ins or redesign; only a 1-art-px light outline where needed.
- Hints: no arrow swap, memory marks off, rule badges / lines never shown, no automatic hints after deaths.

### Device (OPPO CPH1933, Android 11, 1600×720)
- Never install an Android emulator. Do not open windowed Godot on the Mac; visual QA is on the phone (adb
  screencap, guard every screencap and tap with the "our app is in front" check).
- **Automated runs only in the QA app** `dev.internal.leveldevil2.qa` ("LD2 QA") via
  `tools/android/qa_app.py` (build, install, seed LEVEL [STAGE], launch, uninstall). Never write bot deaths, time
  or records into the main app `dev.internal.leveldevil2.debug`. The main app is touched only by the final
  release `adb install -r`, after backing up its save.
- Never run perf autoplay or ADB input while the owner is playing.
- Reference-game research (phone): Back may close an ad with no X or leave the Play Store; never buy, install an
  advertised app, reset progress or skip a stage with a rewarded ad. After 10 failed tries on a reference stage,
  ask the owner to play; record passively and send no input meanwhile; credit who cleared.
- **From Batch 03 the owner plays the reference game and Claude only records** (owner, 2026-12-16): passive
  back-to-back chunks with `tools/research/recorder.py` (no input at all), then frame analysis. Anything the video
  cannot show is **UNKNOWN** and goes on the phone-check list; nothing is designed by guessing. While the phone is
  away, do offline work (measured notes, engine, draft specs).
- **Batch 04 exception** (owner, 2026-12-18): the owner was busy, so **Claude drove the bot itself** on the reference
  (L16–L19), retrying and adapting, never Skip Stage; the owner played L20 after Claude's S1 incident. Credit who
  cleared each stage. When the owner plays: passive recording only, no ADB input at all.
- Research captures are project data: keep them in `~/qaplay-runs/` (never in git, never on a cloud drive, chat
  upload or shared link); move them between machines by USB disk / AirDrop / local network
  ([research/batch03_captures.md](research/batch03_captures.md)).

## 2. Tools and commands

| Task | Command |
|---|---|
| Build a level from its spec | `python3 -I tools/levels/build_batch01.py N` (specs in `tools/levels/batch02/lNNN.py`) |
| Validator | `godot --headless --path . res://tools/levels/validate_levels.tscn` |
| Regression | `TEST_TIMEOUT=... tools/run_tests.sh -- --level=001-010 [--suite=X] --out=NAME` → `tests/output/NAME.json` |
| Solution trace | `godot --headless --path . res://tools/levels/trace_solution.tscn --fixed-fps 60 -- --stage=L,S [--solution="a\|b"] [--every=N] [--inputs=1]` |
| Android preset (fresh clone) | `python3 -I tools/setup_android_preset.py` (creates the git-ignored `export_presets.cfg`) |
| QA app | `python3 -I tools/android/qa_app.py build\|install\|seed L S\|launch\|uninstall` |
| Device replay | `tools/android/qaplay.py` (QaPlay; `t*` steps give real multi-touch) |
| Passive research capture + analysis | `tools/research/` ([README](../tools/research/README.md)): `recorder.py`, `timeline.py`, `sh.py`, `extract.py`, `tl.py`, `blobs.py`; `QAPLAY_DIR=~/qaplay-runs/batch04` |
| Spec check (Phase 4.2.1) | `python3 tools/levels/build_batch01.py 1-10 --check` (writes nothing; exit 1 if a scene / `.tres` / QA json differs) |
| Scoped QA | `python3 tools/qa_scope.py stage L S \| level L \| batch [--dry] [--force]` (state in `tests/output/qa_scope_state.json`) |
| State-based device replay | `python3 tools/android/qa_app.py play 6-10 [S-T]` (QA app; frame-synchronised bot; `tests/output/device_play_*.json`) · `check-release APK` |
| Pencil cards from the spec | `python3 tools/levels/pencil_export.py L [stages] [--no-run]` → `design/specs/lNNN.pencil.js`; run it in Pencil with `DEST_ID` set |
| Feasibility probes | `godot --headless --path . res://tools/levels/feasibility_probe.tscn --fixed-fps 60 -- --level=L --out=$PWD/tests/output/feas/lNNN.json` |
| Batch doc | `python3 tools/levels/batch_report.py 6-10 --doc docs/BATCH_02.md [--check]` |
| Input-tolerance probe (Phase 4.3, report only) | `godot --headless --path . res://tools/levels/tolerance_probe.tscn --fixed-fps 60 -- --level=L [--stages=a-b] [--out=…] [--try=FILE]` ([BATCH_03_DIFFICULTY.md](BATCH_03_DIFFICULTY.md)) |
| UI display font (Phase 4.3) | `art/fonts/PixelifySansLD-Bold.ttf` from `tools/fonts/make_pixelify_ld.py` (needs fontTools in a scratch venv; Pixelify Sans 700 with a flat-topped 5) |

Release APK: see the Handoff section of [BATCH_02_PROGRESS.md](BATCH_02_PROGRESS.md) and
[ANDROID_BUILD_GUIDE.md](ANDROID_BUILD_GUIDE.md).

## 3. Gotchas

**Tests and tools**
- Run `--level=001-NNN` (the full fixed regression) before each level commit: 008's `fire_count` once broke the
  frozen 005·3; a targeted run can miss old suites.
- zsh `noclobber`: overwrite files with `>|`.
- Every headless Godot run or export restarts the adb server and drops the Wi-Fi link: `adb connect <ip>:5555`
  afterwards. Do not run Godot while a passive capture is recording.
- Godot 4.7.2 export text→binary empties StageDef PackedStringArrays (solution / tags), so the on-device bot does
  nothing; for a debug perf build set `[editor] export/convert_text_resources_to_binary=false` temporarily.

- Phase 4.2.1: a new `class_name` (e.g. `QaSpec`) needs `godot --headless --path . --import` once, or scripts
  that use it fail to compile. The QA app build adds `qa/levels/*.json`; a release export excludes `qa/*`.
- `qa_scope.py` escalates to the full run whenever a non-content file changed since the last green full run; files
  that were dirty at that run and are byte-identical still count as verified.
- `pencil_export.py` splits big cards: run one stage per Pencil `execute` (≈ 6–10 KB each); `Export` takes
  `(ids, "png", dir, {scale})` with no `await`.

- Phase 4.3: a late-2 f failure in the tolerance probe often only means the bot's press sits at a window edge;
  sweep the spot with `--try` before calling a stage strict. Flight (L012) routes are open loop for the bot.
- Phase 4.3: the QA save writes a level's deaths / `run_ms` only when its progress is saved, so a stage judged
  without a clear has no numbers; read the save after each stage of a manual QA.
- Phase 4.3: Pixelify Sans draws 5 almost like S; the UI uses the derived Pixelify Sans LD (flat-topped 5). Silkscreen
  (PixelLabel) already has a square 5. Pencil boards keep the stock fonts (design reference only).

**Solution bot**
- `to X` leaves the direction held (add `dir 0`) and walks back if Nib is already past X.
- A jump pressed on the landing frame comes out short (`wait 8` first); holding jump on a landing re-jumps
  (use `jump 20`).
- `aim X` steers until the next launch or landing; take-offs after it must be ahead of the landing.
- `launched` also matches a bounce that is still rising: put a `wait` before it.
- A jump started < ≈ 20 pt from a spike strip clips its edge.
- `stay X N` (Batch 04) keeps Nib near X for N frames on a moving or turning floor.
- The bot starts a stage from wherever Nib is: a wrong start position does not fail it (017·2). Suite 27 checks the
  start at the first load.
- Hop distances (legacy physics): hop 6/10/14/18/24 ≈ 78/91/102/113/122 pt.
- Added spikes must sit on the landing module, or a running Nib can't outrun them.

**Device**
- Never chain blind taps (once landed in Settings → Reset). Screenshot after each step.
- `trace_solution --inputs=1` gives the QaPlay script. QaPlay `--stage` is only a label: check the next stage's
  HUD to confirm a clear. One step per line; allow ≈ 1.5 % time stretch.
- Flip / reverse stages break open-loop replays: hold the old button a few frames past each line.
- The OPPO refuses `adb shell wm size` (WRITE_SECURE_SETTINGS); don't retry. It has no `screenrecord`; passive
  capture runs the QaPlay jar with a wait-only script (≈ 18 MB/s).
- Gameplay HUD covers the top ≈ 60 pt; the validator's EXIT_UNDER_HUD / SPAWN_UNDER_HUD enforce it.
- Passive capture: ≈ 3.8 GB raw per 240 s chunk (≈ 60–370 MB gzipped). Pull with on-phone gzip
  (`adb exec-out "gzip -1 -c …"`, `recorder.py` does it). Watch the Mac disk (it reached 99 % once): keep the
  `.gz`, decompress only the chunk being analysed, delete that `frames.bin` afterwards.
- Start a capture only with the game in **landscape**: L13 S1–S4 were recorded portrait (only the left half of the
  game visible). Never keep captures in the session scratchpad (`/private/tmp`, cleared on reboot).
- Part 2 of the reference (L17+) has **no retry caption**; a stage may restart by itself with the keys still held
  (extra deaths) or wait for a tap. QaPlay taps a caption-less death screen only when the game's own controls are
  drawn (Batch 04 L18 incident). **Re-entering a level from the map resumes at the stage reached** (L20), so a
  `--ready` box at the S1 spawn fails there.
- Analyse a long owner recording by **streaming** the `.gz` (one frame at a time) into short slices: a 240 s chunk
  is ≈ 3.5 GB raw and must never be decompressed whole (Batch 04 L20). Parallel per-stage analysis worked well.
- Reference game ads: an "AD-FREE" offer can follow any ad, so it does not mean a skip. A clear by play shows the
  door entry before the ad; a skip shows the rewarded ad, then the same stage with the "Skip >>" screen.
- Two Godot runs at once break each other's save tests: run one at a time.
- (2026-12-19) The QA app on the phone may carry another machine's debug key: `qa_app.py install` then fails with
  INSTALL_FAILED_UPDATE_INCOMPATIBLE and the reinstall drops the QA save (QA data only). The main app on the OPPO is
  not debuggable: `run-as` cannot read its save; check `dumpsys package` install times instead.
- (2026-12-19) QaPlay "Killed" / a stack trace at `QaPlay.compile` means the phone's jar is older than `QaPlay.java`:
  run `tools/android/qaplay/build.sh` (the push follows on size).
- (2026-12-19) A stage whose ControlRules all have `apply_base: False` needs one base rule (`control_rule` with defaults),
  or a Restart keeps what the fired rules changed (016·5). Suite 33 now fires every rule and checks the Restart.
- (2026-12-19) Per-stage frame times (p50/p95/p99/max) are in the `PERF_R3` logcat lines of `qa_app.py play`; keep an
  `adb logcat -v raw -s godot:I` running beside it (it also replays old buffer lines: ignore stages outside the run).

**Pencil (`design/level-devil.pen`)**
- No autosave: ask the owner for Cmd+S before committing the `.pen`. The file must be open in Pencil for the
  Pencil MCP tools to work.
- Board helper code lives in text node `RAuQp` (frame "zz — Board tooling") and runs with
  `eval(Get("RAuQp").content)`; renderer R2.1 is text node `P179g9`.
- Batch 02 boards: 60.6 `k8YQ1W`, 60.7, 60.8 `l61sg7`, 60.9 `NR5s1`, 60.10 `qfQuJ`; board x = room x + 152.
- Insert-built nodes may not render: build in a temp frame, then Copy. Large or far-away (x ≳ 10.5 k) frames
  export blank: export at scale 1, small or top-level frames, and retry a blank export once.
- When moving a block, move its bottom-edge parts with it (a 006·2 seam came from resizing without them).
- Batch 03 board 70 `GvLBc` (level frames 11 `XNRms`, 12 `U70bui`, 13 `zsRVg`, 14 `UBbS2`, 15 `rpjX2`; index 0 is the
  title, cards at 1–5). Re-place a changed card from `design/specs/lNNN.pencil.js` one per `execute` (Delete old →
  `R21.card` → `Move` to the old index); recipe in [HANDOFF_BATCH_03.md](HANDOFF_BATCH_03.md). A random "node id
  already exists" error: just re-run. Ask the owner for one Cmd+S after all cards are placed.
- Batch 04 board 71 `OVLc8` (level frames 16 `A3pbWp`, 17 `mHViA`, 18 `E1yx4B`, 19 `rJCY6`, 20 `GimY6`; index 0 is the title).
  Pencil can read the generated card data itself: `ReadAsset("specs/lNNN.pencil.js")`; functions do not survive between
  `execute` calls, strings do. Export at scale 1.
- **Pencil without the in-session MCP tools (2026-12-19):** the local Pencil MCP server can be driven over stdio:
  `/Applications/Pen.app/Contents/Resources/app.asar.unpacked/out/mcp-server-darwin-arm64 --app desktop --agent
  claudeCodeCLI` (JSON-RPC: `initialize`, `notifications/initialized`, `tools/call`). Pass the local file URI
  `file:///…/design/level-devil.pen`. In `execute`: `Delete(id)`, `Move(id, parent, index)`, `Get(id).children`,
  `ReadAsset`, and `Export([ids], "png", "exports", {scale:1})` writes `design/exports/<id>.png` (an absolute
  path outside the project timed out). `save {uri}` writes the `.pen` (it may time out yet be done: check the file's
  mtime and that it parses). `read_skill` and `comments` go to pen.dev: do not use. One card per `execute`; a failed
  call is rolled back. Re-place script used: build the input from `design/specs/lNNN.pencil.js` (everything before
  `SPS.forEach`), delete the child named `"<id> ·"`, `R21.card(DEST, sp)`, `Move` to the old index.
- The OPPO locks itself (swipe lock, no PIN) when idle; a QA play then hangs on launch. `adb shell wm dismiss-keyguard`
  before a run; `svc power stayon true` while running (set back to `false` at the end of a session).
- zsh does not split `$var` on spaces: in loops use `p=(${=a})`.
- Reference research on the OPPO (Batch 05): reference restart (293, 48); death screens have no caption, a tap at
  (800, 200) restarts; a "Skip >>" button appears after some deaths (never use). Keep QaPlay captures small
  (`--every 3 --scale 0.25`) or the raw pull takes minutes; prefer `qaplay.py track` text over sheet images.
- Pencil mirrors a node about its top left corner: a `flipX` / `flipY` copy must be shifted by its own width / height
  (the Batch 04 exporter does it; the approved cards of Batch 01–03 keep the old offset of Nib).
- `--suite=` takes full suite names and `--level=` three digits (`016`): a short form runs **0 tests and exits 0**. Read
  the PASS line, not the exit code.
- A piece that shows up needs a place to come from: `start_hidden` without `rise`, a radius step or a start outside the
  view appears in one frame. `regrow_from` runs while a saw is hidden, so it does not grow a saw that fires later
  (except with `patrol_on_fire`): start it at radius 2 and use a `radius` step.
- Softlock / bypass principle (owner, 2026-12-16): a stuck-alive state ends by a natural death only once the level
  can no longer be cleared (no invisible kill zones, no timing change to rescue, no difficulty cut), with a wrong
  route as regression; a creative route is fine if it still faces every required challenge.
- Design Gate PNGs go to `docs/screenshots/phase-4-2/design_gate/` (`design/exports` is git-ignored).

**Batch 05 design session (2026-12-20)**
- Pencil `execute`: the page node has id `page` (`Get('page').children` = the top-level boards); `Get(visitor)` over the
  whole document is too slow (interrupted). `Insert(null, {...})` was tried for a new top-level board and timed out; after
  that every call timed out ("pen.dev did not answer") for a while. Later a small `Insert('page', {frame + title})` worked;
  then the pitch and the level frame, then one card per call. Board 72 = `IoiJx`, level frame `TCX58`.
- Board 73 (Batch 06) = `YQdHN`. `Delete` and re-drawing the same cards in one `execute` fails ("node id already exists"): two calls. After
  drawing, compare each card with the local render: board 73 first showed Level 026 the right way up.
- Commit the `.pen` of another branch from a `git worktree` (a `git switch` in the main tree would swap the file under the open Pencil).
- Two `run_tests.sh` at the same time share `user://` and fail the save tests: run side by side only through `qa_scope.py`.
- Without Pencil, `python3 -I tools/levels/render_cards.py N` draws the same cards locally (`design/review/batchNN/`).
- `tolerance_probe` takes `--stages=1-5` (a range); `--stages=1,2` crashes after a long run.
- Agent worktrees (`isolation: worktree`) were created at an old commit (`37161c1`); each agent had to
  `git reset --hard` its clean branch to the batch tip first. Tell agents to check their base.
- `build_batch01.py N` prints mapping ERROR lines but still writes the files: read its output, not just the exit.

**Batch 05 / 06 design session (2026-12-21)**
- A stage in a test or on the phone is alive a few frames before the bot starts, so a script that counts frames from the start drifts against a
  clock. For a stage with a `Beat` use the bot's `tick N`; let a jump start from a full stop when its place depends on the clock.
- A trap that is only a place (starts others, does nothing itself): `control_rule` with `apply_base = false`, `show_cue = false` and a `trigger_rect`.
- A cell of floor that will open must look like its neighbours in every phase, teeth included (027·4).
- `tolerance_probe` with a list of stages (`--stages=1,4`) hangs: one stage or a range `a-b` per process; five processes at once take ≈ 10 s.
- Godot `--import` restarts adb: never during a phone run.

**Level 028 session (2026-12-22)**
- Flying stages: the bot's `fly X Y`, `alt Y`, `hover X Y N` hold Jump between them; any other command lets go of it. A `wait` in the air is a fall.
- zsh `noclobber`: `> file` on an existing log fails and the old log stays. A "green" result must show today's test and level counts.
- One `tolerance_probe` process per stage; 028·5 (45 actions, 47 s each) takes almost three minutes.

**Level 029 session (2026-12-22)**
- A rule that changes his controls for the rest of a life (`control_rule` with `apply_base` off) needs a `Base` rule in the same stage: only that one puts them back in the next life.
- Bot script and teleports: `to X` close before a square never ends when he touches it a moment earlier. Stop 20 pt short, then `wait`.
- A recorder chunk that ends in an advertisement takes minutes to copy. `slice.py` can cut the played part from the unfinished `.gz` (give it a `meta.json`).
- Bot marks for a take-off should sit 10 pt or more past the landing before them: closer ones make him walk back, and the window looks strict when it is not.
- Do not change a spec while the full regression runs: stop it and start again.
- A pyramid or any stepped piece: nested blocks with one common foot, the widest first in the tree. No seams, and each block runs the same steps.
