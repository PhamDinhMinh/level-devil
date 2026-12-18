# Handoff · Batch 03 · 2026-12-18 (home Mac, closeout done, waiting for the owner)

Short resume card. The full state is in [BATCH_03.md](BATCH_03.md) ("Design Gate status", "Phone pass 2026-12-17",
D1–D18); rules in [SESSION_CONTINUITY_NOTES.md](SESSION_CONTINUITY_NOTES.md) and [CLAUDE.md](../CLAUDE.md). Earlier
checkpoints are in the git history of this file.

## State 2026-12-18 closeout (home Mac) — read this first

- **Design Gate G14 approved by the owner (2026-12-18).** Gameplay frozen as accepted.
- **Closeout done**, report [PHASE_4_3_CLOSEOUT_REPORT.md](PHASE_4_3_CLOSEOUT_REPORT.md): full `qa_scope.py batch`
  GREEN 466; `build_batch01 1-15 --check` / `1-10 --check` clean; L001–010 scenes / data identical to `main`; release
  export clean of solutions / QA data (`check-release`); OPPO device replay 001–015 75 / 75, 0 deaths, 59.2 fps avg,
  PSS 177–187 MB flat.
- **Font "5 looks like S"**: the S-like 5 is Pixelify Sans's (display role), not Silkscreen's; fixed with
  `art/fonts/PixelifySansLD-Bold.ttf` (only the 5 redrawn, same widths / metrics; `tools/fonts/make_pixelify_ld.py`).
  The owner's literal request (digits in Pixelify, letters in Silkscreen) was not applied because it would spread the
  problem. Before / after: `docs/screenshots/phase-4-3/font-5/`. QA app on the phone has the new font.
- **Waiting for the owner**: approve the font images and the closeout report. Then (only then): fast-forward merge to
  `main`, tag `phase-4.3-complete`, Batch 04 (Level 016–020). Plan in the report §8.

---

## State 2026-12-18 midday (home Mac, manual QA done) (superseded above)

- **Manual QA 9 / 9 OK (owner, QA app, 11:09–11:30)**: 011·2 (kept, no blind re-test), 011·5, 012·5, 013·1, 013·2
  (not too easy), 013·4 (look + behaviour + opaque HUD chip), 014·1, 014·4, 015·1. No gameplay change asked. Log:
  [BATCH_03.md](BATCH_03.md) "Manual QA". QA app = build of `b8d2e9f` (game code unchanged since), installed with
  `install -r`; main app and its save untouched.
- Pencil: board 70 committed after the owner's saves (`2f563df`, `8bd4054`); 013·4 card draws the opaque chip.
- **Open to close the batch** (BATCH_03.md "What is left to close Batch 03"): (1) owner approves Design Gate G14;
  (2) owner decides on "the 5 looks like an S" (pixel font Silkscreen, global UI, not a Batch 03 level item);
  (3) then the final full regression + release check and merge planning (never merge without the owner).
- No merge to `main`; Level 016 not started.

---

## State 2026-12-18 afternoon (home Mac) (superseded above)

- **Difficulty probe** (owner asked: does the batch have real room for a human, not just "the bot clears"?):
  [BATCH_03_DIFFICULTY.md](BATCH_03_DIFFICULTY.md). New report-only `tools/levels/tolerance_probe.gd` (presses 2 / 5 f
  late or early, reactions 100–300 ms slow, flight flaps ±2 / ±5 f, `--try` variants) + the feasibility probes re-run
  for L011–L015 + suite 19 windows / wrong routes. Result: 16 BALANCED, 9 NEEDS MANUAL REVIEW (the owner list below +
  **011·2**: crossing needs a 6 f phase of the 1.38 s saw cycle; stopping before the saw first rarely ends in a clear),
  0 TOO EASY / TOO STRICT on data. Watch 013·2 / 013·4 for "too easy once known". Nothing in the game was changed.
- **013·4 HUD fix** (look only): `Stage.hud_solid_progress` makes the HUD stage-progress chip opaque in that stage, so
  the sliding ceiling piece passes behind it; geometry / timing unchanged; suite 31 test added. Engine files touched:
  `core/stage/stage.gd`, `ui/hud/hud.gd`, `scenes/level/level_runner.gd`.
- **Pencil board 70 synced to the specs**: 22 of 25 cards were older than the 17 Dec fixes (only 013·3, 015·2, 015·3
  were current); all 22 re-placed from regenerated `design/specs/l011–l015.*` (011·4 now shows the low tunnel), and
  the renderer draws one-way lines as terrain dashes (as the game) instead of the old black bar. Card text checked
  against the spec JSON for all 25 (hash match). Design Gate PNGs re-exported (22 files).
- Tests: full `qa_scope.py batch` **GREEN 466** (465 pass, 1 skip, 0 failed); `build_batch01 1-15 --check` clean; `batch_report --check` clean.
- **Owner manual QA, 9 stages (owner, 2026-12-18: 011·2 added)**, QA app only, Claude seeds each stage, main app
  and save untouched, no solution or hint before the owner plays; log table in [BATCH_03.md](BATCH_03.md) "Manual QA":
  011·2 too strict? · 011·5 edge-slip feel · 012·5 difficulty after the stub change · 013·1, 013·2 difficulty /
  surprise (013·2 too easy?) · 013·4 flip block look and behaviour (too easy?) · 014·1 auto-run feel · 014·4 floor-2
  reaction time · 015·1 door timing.
- 013·4 Pencil card now draws the opaque HUD chip as the game (`pencil_export.py` exports `hud_solid`; renderer
  `R21.hud`); Design Gate PNG re-exported. Board 70 `.pen` committed `2f563df` (owner saved); the 013·4 card change needs one more owner Cmd+S, then a `.pen` commit.
- Design Gate G14 open; no merge to `main`; Level 016 not started.

---

## State 2026-12-18 morning (home Mac) — read this first

- Owner decisions applied (commit `levels(batch-03): owner decisions 2026-12-18`): **011·4 low tunnel** over the start
  (roof x 48–288, bottom y 96, as the reference) and **012·3 pedestal regression tests** in suite 31 (solution route +
  turns on the stub's edges; fails on the old 1 pt hold strip). Full `qa_scope.py batch` GREEN 465, 0 failed;
  `build_batch01 1-15 --check` clean; probes L011 unchanged.
- QA app rebuilt and installed (`install -r`) from that commit; QA save seeded to 011·1. Main app and its save untouched.
- The owner was busy and asked Claude to play: device replay `qa_app.py play 11-15` **25 / 25 cleared, 0 deaths**
  (`tests/output/device_play_11-15.json`), screenshots checked for every visual item, gameplay items checked against
  the suite 19 / 31 routes. Results per stage: [BATCH_03.md](BATCH_03.md) "Home re-test (QA app, 2026-12-18)".
- **Still needs the owner's hands** (feel / difficulty, a bot cannot judge): 011·5 slip, 012·5 difficulty, 013·1 /
  013·2 harder, 013·4 block look, 014·1 auto-run feel, 014·4 floor-2 reaction time, 015·1 door timing. The rest is
  optional to look at.
- Pending: re-place the 011·4 card on Pencil board 70 (`design/specs/l011.pencil.js` is regenerated; needs Pencil open
  + owner Cmd+S, then a separate `.pen` commit). Design Gate G14 open; no merge to `main`; Level 016 not started.

---

## State 2026-12-17 evening (office Mac, after the owner playtest fixes) — read this first

- Owner playtest (QA app, 14:28 build) logged in [BATCH_03.md](BATCH_03.md) "Owner playtest"; all fixes applied:
  L011 (`05e0434`), L012 (`3187928`), L013 (`3172655`), L014 (`cd1a1ad`), visuals (`8d81fb1`: one terrain-material
  nub look for the L012 stubs / L014 buttons / 015·4 switches, one-way lines in terrain colours instead of the black
  bar, 015·1 door fire x 474), L012 stub lengths to the reference ratio (`36342df`: blocks 18, 012·2 wall 21),
  012·3 left piece as the reference draws it (`6e97b3e`: 39 × 48 wall block + 18 × 24 stub) and its pedestal slide
  fixed (`ed0b6b2`).
- Owner re-check on the phone this evening: **012·2 OK, 012·3 OK** ("có vẻ oke", will re-test at home). Everything
  else is still to be re-tested (list below).
- Tests: full `qa_scope.py batch` GREEN 463 (0 failed) with the engine changes; then `qa_scope.py level 12` GREEN
  after each L012 change; `build_batch01.py 11-15 --check` and `1-10 --check` clean; `batch_report.py --check`
  clean; feasibility probes L012: bypass 0, stuck 0.
- QA app (`dev.internal.leveldevil2.qa`) on the phone is the latest build (`ed0b6b2`), QA save at 012·3. Main app
  and its save untouched.
- Branch pushed to `origin/feat/world-01-batch-03` (owner asked, 2026-12-17 evening). No merge to `main`. Design
  Gate G14 still open. Level 016 not started.

### Owner re-test list (at home, QA app; Claude seeds the stage with `qa_app.py seed L S` + launch)

| # | Stage | What to check |
|---|---|---|
| 1 | 012·3 | (OK this evening) re-check the end: door and pedestal slide right together, pedestal thins to 36 |
| 2 | 012·5 | stubs as long as 012·2's (18 pt); difficulty unchanged |
| 3 | 012·1 | at the start L or R both fly up-right, as the reference |
| 4 | 012·4 | the turn ledge stays invisible and still turns Nib |
| 5 | 011·1, 011·2, 011·3 | saws show only a half disc; 011·3 saw big on entry |
| 6 | 011·4 | saws slide / drop as the reference; rungs in the new terrain look (no black bar) |
| 7 | 011·5 | Nib slips at the edge as the reference |
| 8 | 013·1, 013·2 | harder (added A rows), reference logic kept |
| 9 | 013·4 | flip block looks like the reference; the flip close to the ceiling now kills |
| 10 | 013·5 | half-disc saws |
| 11 | 014·1 | once moving, Nib keeps running with no button held |
| 12 | 014·2, 014·5 | a drop into the lift pit before the lift comes up kills (logged as 014·3, fixed in 014·2 / 014·5) |
| 13 | 014·3 | floor buttons in the new look, sink when pressed |
| 14 | 014·4 | wall buttons in the new look; floor 2 leaves enough time (not easier than the reference) |
| 15 | 015·1 | the door no longer leaves for the other side too early |
| 16 | 015·4 | switches in the new look |
| 17 | 015·5 | the bar in terrain colours (no black) |

Not needed (unchanged since the owner played them): 013·3, 015·2, 015·3.

Open owner questions: (a) 011·4 — add a low ceiling over the start (a low tunnel as in the reference)? (b) add a
regression test that the 012·3 pedestal slides after the stub turn (the bots clear either way, so no test caught
the `6e97b3e` regression)?

On the home machine first: `git fetch && git switch feat/world-01-batch-03 && git pull --ff-only`;
`godot --headless --path . --import` on a fresh clone; `python3 tools/qa_scope.py batch` (tests/output is
git-ignored); `adb devices` for the phone. Rules learnt today: an owner image with "giống ảnh" is the target look;
check the reference frames (`~/qaplay-runs/batch03/_analysis/lNN/sNa.png`) before drawing or restoring any object;
tell the owner when a look change also moves a turn point or a trigger.

---

## State 2026-12-17

- Phone pass done (owner played, passive capture `B03P`, `B03Q` in `~/qaplay-runs/batch03`): L13 replayed in
  landscape (all 5 cleared by play, S2 / S4 doors seen), phone checks L11 / L12 / L14 / L15. Evidence:
  `docs/research/batch03_l13_replay.md`, `batch03_l1{1,2,4,5}_phonecheck.md`.
- Owner approved D1–D18 and the deferral list (2026-12-17 ≈ 10:50). Applied: L011 / L012 / L014 / L015 specs, L013
  rebuilt from the replay (engine: flip grace, sideways gravity, spiked block sides, falling ledges, nub trigger,
  growing half saw, cross chase, flight press step / second regime). Merged branch GREEN 457 tests, 0 failed.
- Board 70: all 25 cards re-placed, saved by the owner (`33bb128`); PNGs in `docs/screenshots/phase-4-2/design_gate/`.
- **Design Gate G1–G13 met; G14 (owner approval of the reworked cards) open.** Commits are local; push only when the
  owner says so. No merge to `main`. Level 016 not started.
- Follow-ups for the owner: D16 second flight regime only in 012·2 (012·4 / 012·5 harder first regime); L013 tier
  estimates ≈ 2 above declared (warning); owner playtest of the reworked stages.
- Gotchas found today: this office Mac's old Pencil could not read file format 2.21 and showed an empty document; a
  Cmd+S then wrote an empty `.pen` (restored from git). Update Pencil before opening the file on another machine.
  `tests/output/` is git-ignored: on a new machine rerun `qa_scope.py batch` and the probes before
  `batch_report.py --check`.

---

Previous card (2026-12-17 00:05, home):

## Branch

`feat/world-01-batch-03`, pushed to `origin`. The last commit of this checkpoint adds this file
(`git log -1 -- docs/HANDOFF_BATCH_03.md`). No merge to `main`. Author `minhpd`, no AI co-author or signature.
**Design Gate NOT passed. Level 016 not started.**

## Done (all offline, phone busy)

- Research L11–L15 (owner play, passive capture), measured notes L11–L15, engine for all five levels.
- DRAFT specs L011–L015 (25 stages): generated, bots clear, wrong routes die, feasibility probes run.
- Pencil board **70 — Batch 03 Design Gate** (`GvLBc`): 25 cards generated from the spec with the R21 renderer, saved
  by the owner and committed (`46178c8`). Level frames: 11 `XNRms`, 12 `U70bui`, 13 `zsRVg`, 14 `UBbS2`, 15 `rpjX2`.
- 014·5: pure timer (owner-approved) + softlock guard (E2 rises on at 23 s).
- Offline Design Gate pass (`95c7ac2`):
  - Softlocks closed by a natural death only when the level can no longer be cleared, no timing or difficulty
    change, one wrong route each: 011·5 (saw 1 / saw 2b come back, `again_rect`), 014·2 (start ledge sinks 2 s
    after plate E is gone), 015·3 (SafeTeeth sink after 1 s and re-arm).
  - Bypasses checked in Godot: 011·1 none; 013·5 confirmed and closed (ChaseLine); 015·5 confirmed and closed
    (EdgeTeeth over C0's full height).
  - Video contradictions with clear evidence applied reference-first (A rows add the difficulty back).
  - Generic engine options (default off, [TRAP_CATALOG.md](TRAP_CATALOG.md)): saw `turn_once`, `timer_*`,
    `kill_band`, `duck`, `again_rect`; `flight_ground_start`; moving_block `gravity_accel`, `gravity_speed`, `rest_fall`.

## Tests (last runs, 2026-12-16 evening)

- `python3 tools/qa_scope.py batch`: GREEN, 452 tests, 451 pass, 0 fail, 1 skip (302.6 s).
  Warning: suite 19 timing test is LONG (158 s vs the 120 s budget). Not a failure.
- `build_batch01.py 1-10 --check` and `11-15 --check`: clean (Level 001–010 unchanged).
- `batch_report.py 11-15 --doc docs/BATCH_03.md --check`: exit 0.
- Feasibility probes 11–15: bypass 0 on all 25 stages; stuck only 014·1 = 2 and 015·4 = 1 (bot script desyncs,
  not softlocks).

## Known issues

- Suite 19 timing test runs over its time budget (warning only).
- Probe "stuck" on 014·1 / 015·4 are bot-script desyncs (documented in the cards); not fixed.

## UNKNOWN and pending (need the phone)

- Contradictions still PENDING: 011-4d, U11 (013·4 block sides), U16 (013·4 spawn bar), L15-13.
- Every UNKNOWN line on the cards (pink) and in the checklist.
- Phone checklist (25 steps + N1–N4, one pass): [research/batch03_phone_checklist.md](research/batch03_phone_checklist.md).

## Open owner decisions (Design Gate)

1. 011·5: bottom-left pocket has no guard (the reference has it too); creative route "ride saw 1 back, drop onto
   saw 3" kept.
2. 012·1: a ceiling flyer passes over A1.
3. 015·4: C's branch stops 48 pt short of T4; one switch art for 014 and 015.
4. New A rows: 014·2 FaceTeeth, 015·3 SafeTeeth sink + re-arm, 015·4 CTeeth.
5. 014·3: saw-2 drop 2.2 s (ours) vs the measured 2.97 s.

## Next, in order

1. `git fetch && git switch feat/world-01-batch-03 && git pull --ff-only`; on a fresh clone
   `godot --headless --path . --import` once.
2. Owner reviews board 70 + the decisions above (no code needed until the owner answers).
3. When the phone is free: run the phone checklist with the owner (passive capture), then update the specs, regenerate
   (`build_batch01.py 11-15`, `batch_report.py 11-15 --doc docs/BATCH_03.md`, `pencil_export.py N`), re-place only
   the changed cards in Pencil, owner Cmd+S once, commit the `.pen` separately.
4. Design Gate by the owner. Only after approval: production / merge planning. No Level 016 before that.

## Re-placing a card in Pencil (how it was done)

`python3 tools/levels/pencil_export.py N` → `design/specs/lNNN.pencil.js` (array in `var SPS=[...];var DEST=`).
For one stage card, in Pencil `execute`: find the old child of the level frame whose name starts with `"<id> ·"`,
remember its index, `Delete` it, `eval(Get("P179g9").content)`, `var nid=R21.card(frame, sp)`, then
`Move(nid, frame, index)`. One card per call; a 60 s timeout may still have succeeded (check the frame); a random
"node id already exists" error is fixed by simply re-running.

## Prompt for Claude tomorrow

> Tiếp tục Phase 4.3 Batch 03 trên branch `feat/world-01-batch-03` từ checkpoint 2026-12-17. Đọc `CLAUDE.md`,
> `docs/HANDOFF_BATCH_03.md`, `docs/SESSION_CONTINUITY_NOTES.md` và `docs/BATCH_03.md` trước. Design Gate chưa duyệt;
> chờ quyết định của owner về các mục "Open owner decisions"; nếu có điện thoại thì làm checklist
> `docs/research/batch03_phone_checklist.md`. Không dùng Artifacts / cloud, commit bằng `minhpd`, không AI
> co-author, không merge `main`, không làm Level 016. Trả lời bằng tiếng Việt.
