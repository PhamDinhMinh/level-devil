# Batch 04 on the OPPO: automated QA report (Level 016–020, 2026-12-19)

For the owner. Branch `feat/world-01-batch-04`. **G14 is still open; nothing is merged to `main`; Level 021 is not
started.** This is the automated part of [BATCH_04_OPPO_CHECKLIST.md](BATCH_04_OPPO_CHECKLIST.md) §2; the play by hand
(§3) follows. A bot that knows the solution proves a stage can be cleared, not that it is easy.

## 1. Build and device

| Item | Value |
|---|---|
| Device | OPPO CPH1933, Android 11, 1600×720, over adb Wi-Fi |
| APK | `build/level-devil-2-qa.apk` (local only), package `dev.internal.leveldevil2.qa`, built 2026-12-19 12:33 from the working tree that became the commit of this report (P2, P3 included) |
| Size / SHA-256 | 43 879 610 bytes · `303eade98858cd55519b18d492e147b2ea822e108c140f26fc621ebd43d6acd8` |
| Main app `dev.internal.leveldevil2.debug` | Not touched: first install 2026-12-09 13:43:10 and last update 2026-12-16 12:01:44, the same before and after. It is a non-debuggable build, so its save cannot be read by `run-as` and no tool wrote to it |
| QA app | The copy on the phone was signed with another machine's debug key, so it was installed fresh: only its own synthetic QA save was lost |
| Raw data | `~/qaplay-runs/batch04_oppo_2026-12-19/` (logcat, PSS samples, captures; local only) |

## 2. Gameplay changes before the run (owner, 2026-12-19)

| # | Stage | Owner's word | Done | Effect |
|---|---|---|---|---|
| P1 | 016·5 | Keep the reference clock | Nothing changed | Judged by hand |
| P2 | 018·3 | Let the stub give way after ≈ 0.4–0.5 s, the player must meet the trap | 0.5 s (was 0.9 s) | The bar rests on the stub and falls with it. Rest on the stub: 0–13 f with a hop onto the bar and straight on, 0–7 f when walking along the bar first; longer dies. 0.45 s left 0–11 f. Bot route changed to the hop |
| P3 | 020·4 | Faster niche first, keep D5, fair window | Niche 88 pt deep (door at its far end), slams in 0.1 s, open 0.8 s of 2.2 s, crushes (was 40 pt, 0.3 s, 3.2 s, push only) | A faster close alone changed nothing: the 40 pt niche is crossed in 4 f. Now running straight in dies when it arrives in the last ≈ 20 f of the open phase; from a stop at the niche the entry window is ≈ 33 f per cycle. New wrong route "run straight into the door" |

Synced: specs → scenes, `.tres`, QA json (`build_batch01.py 1-20 --check` clean), `docs/BATCH_04.md`
(`batch_report.py --check` clean), `design/specs/l018*.json|js`, `design/specs/l020*` (only cards 018·3 and 020·4
changed), [BATCH_04_DIFFICULTY.md](BATCH_04_DIFFICULTY.md), [BATCH_04_DESIGN_GATE_REPORT.md](BATCH_04_DESIGN_GATE_REPORT.md).
Full regression on the Mac: **514 pass, 0 fail** (`qa_scope.py batch`, GREEN).

**Not synced: Pencil board 71.** This session had no Pencil tool, so the two cards on the board and their PNGs in
`docs/screenshots/phase-4-2/design_gate/` still show the 2026-12-18 version of 018·3 and 020·4. Next session with
Pencil: re-place the two cards from `design/specs/l018.pencil.js` / `l020.pencil.js` (recipe in
[SESSION_CONTINUITY_NOTES.md](SESSION_CONTINUITY_NOTES.md)), export the two PNGs, then the owner's Cmd+S.
The `.pen` the owner saved on 2026-12-19 12:17 (board 71 after the deep check) is committed (`15afe8a`).

## 3. Results

| Check | Result | Pass rule |
|---|---|---|
| 012·3 first (most expensive on the Mac) | Cleared, 58.1 fps, p50 16.6 ms, p95 19.2 ms, p99 27.3 ms | ≥ 56.9 fps |
| `qa_app.py play 16-20` | **25 / 25 cleared, 0 deaths**; 59.3 fps on average, lowest 57.8 (018·1) | 25 / 25, no stage < 56.9 |
| `qa_app.py play 1-20` (regression of 001–015 included) | **100 / 100 cleared, 0 deaths**; average per level 58.8–59.6; lowest stage 011·1 56.9 (Batch 03 lowest: 56.9) | 100 / 100 |
| PSS during the 100-stage run (70 samples, 18 min) | 131 → 137 MB, rising in the first 5 min, then flat (+0.8 MB over the last 10 min) | No growth that keeps going |
| 20 restarts in 020·5 (bar started each time) | Every start pixel-identical except Nib's idle blink; PSS 183.0–184.1 MB | Same start, flat memory |
| 20 restarts in 018·3 (pieces pushed each time) | Same; PSS 185.4–185.8 MB | Same |
| Home and back while 020·3 turns | The game comes back paused; on Resume Nib stands on the tilted plank, not inside it | Clean pause |
| Home and back while 017·4 bounces | Paused, then the balls go on; Nib in place | Clean pause |
| Touch (QaPlay, real multi-touch) | A jump pressed while right is held is taken; Nib keeps moving in the air. Short and full presses both jump; the height difference is not measurable on the reduced capture | By hand |
| Script errors in logcat | none | none |
| Temperature | battery 24.3–28.4 °C over ≈ 40 min of play | no throttling |
| Visual check, 25 stages at rest on the phone | No hidden trap shows (colour, outline, seam). Visible by design: 016·4 button 1 under the slab, the 016·3 dots, balls, saws, the 020·5 pegs | VTC |

The PSS here is `dumpsys meminfo` TOTAL PSS. The bot run (no menu) sits at 131–137 MB; a stage entered by hand from
the menu sits at 183–186 MB, in the 177–187 MB of the Batch 03 report.

### Per stage (Batch 04)

Run 1 = `play 16-20`; run 2 = inside `play 1-20`. Frame times in ms, from run 2. Each `max` is a single frame,
mostly at the stage's start.

| Stage | fps run 1 | fps run 2 | p50 | p95 | p99 | max |
|---|---|---|---|---|---|---|
| 016·1 | 59.1 | 59.6 | 16.71 | 18.66 | 23.98 | 82.7 |
| 016·2 | 59.5 | 59.5 | 16.73 | 19.09 | 26.09 | 68.8 |
| 016·3 | 59.6 | 59.5 | 16.68 | 19.07 | 24.84 | 72.3 |
| 016·4 | 59.7 | 59.7 | 16.49 | 22.51 | 26.31 | 66.6 |
| 016·5 | 59.7 | 59.7 | 16.65 | 21.52 | 26.93 | 55.3 |
| 017·1 | 59.1 | 59.0 | 16.66 | 18.78 | 25.05 | 100.1 |
| 017·2 | 59.2 | 59.5 | 16.68 | 18.39 | 20.12 | 59.7 |
| 017·3 | 59.4 | 59.1 | 16.59 | 19.42 | 24.72 | 71.5 |
| 017·4 | 59.1 | 59.4 | 16.71 | 18.26 | 20.56 | 63.2 |
| 017·5 | 59.5 | 59.5 | 16.67 | 18.18 | 20.39 | 73.5 |
| 018·1 | 57.8 | 58.4 | 16.72 | 19.02 | 27.63 | 102.2 |
| 018·2 | 59.6 | 59.4 | 16.66 | 19.94 | 25.09 | 65.5 |
| 018·3 | 59.6 | 59.7 | 16.34 | 23.72 | 27.81 | 52.9 |
| 018·4 | 59.6 | 59.6 | 16.69 | 18.32 | 19.96 | 71.4 |
| 018·5 | 59.6 | 59.6 | 16.51 | 24.06 | 27.06 | 63.0 |
| 019·1 | 59.2 | 59.3 | 16.66 | 17.91 | 19.12 | 65.7 |
| 019·2 | 59.5 | 59.5 | 16.67 | 18.23 | 21.06 | 72.2 |
| 019·3 | 59.5 | 59.5 | 16.68 | 18.30 | 23.20 | 67.8 |
| 019·4 | 59.7 | 59.6 | 16.70 | 18.20 | 19.52 | 68.4 |
| 019·5 | 59.6 | 59.7 | 16.68 | 18.16 | 21.04 | 96.0 |
| 020·1 | 58.7 | 58.8 | 16.67 | 17.91 | 23.27 | 70.5 |
| 020·2 | 59.0 | 59.2 | 16.71 | 18.33 | 19.52 | 69.6 |
| 020·3 | 59.7 | 59.7 | 16.69 | 18.36 | 19.53 | 73.0 |
| 020·4 | 59.5 | 59.6 | 16.63 | 18.30 | 20.23 | 66.7 |
| 020·5 | 59.7 | 59.7 | 16.71 | 24.22 | 28.36 | 50.6 |

## 4. OPPO against headless (Mac)

| Measure | Mac (headless, no drawing) | OPPO |
|---|---|---|
| Cost per frame | logic only: median 0.10 ms, new stages ≤ 0.24 ms, 012·3 1.17 ms | the frame is held by vsync: p50 16.4–16.7 ms on every stage, 012·3 included |
| 012·3 | most expensive stage | 58.1 fps, the same band as the others: its logic cost does not show on the phone |
| Lowest stage | – | 011·1 56.9, 018·1 57.8: first stage of a level after the level loads (load spike in `max`) |
| Memory | 40.1 → 40.1 MB static, 0 orphans after 6 passes of 100 stages | PSS flat after warm-up; restarts flat |
| Bot | 25 / 25, written wrong routes die | 25 / 25 and 100 / 100 with 0 deaths, in step with the game (no time stretch) |

Nothing differs between the phone and the headless run except what only the phone can show (vsync, load spikes).

## 5. Found by the owner's play (2026-12-19)

| Stage | Owner saw | Cause | Fix |
|---|---|---|---|
| 016·5 | After the first death the walk is slower; the stage could not be cleared (45 deaths in Level 016, stuck at S5) | The six bump rules only fire; the stage had no base rule, so a Restart kept the slowed run speed (down to 47 pt/s from the start) | Base rule `Phys` added to the spec, as in 014·3. First life unchanged (bot 1 517 f). New check in suite 33: every ControlRule of the 100 stages fired, then Restart must give Nib his first controls back; it failed only on 016·5 before the fix (22 stages with rules). Full regression 515 / 0. QA APK rebuilt and installed with the owner's QA save kept |
| 016·2 | No death after the big shove | By design: the shove (R16-2-3) carries Nib back to the start, once per life; it costs ground, not a life | Owner to say whether the added low pusher on the walk back (A16-2-1) is felt at all |

The 45 deaths of Level 016 do not measure 016·5: from the second try it could not be cleared.

## 6. Open after this run

- Play by hand on the OPPO (checklist §3), owner. Ten stages to judge first: §7; re-check list after the second round: §8.6.
- G14, the final tiers (D6), the closeout; then the merge on the owner's word.

## 7. The ten stages to judge first by hand

No routes or answers are given here on purpose.

| # | Stage | Question for the owner |
|---|---|---|
| 1 | 016·3 Nine Dots | Is the price of a retry fair? |
| 2 | 016·4 Both Sides | Is the upside-down control readable on touch over a 26 s try? |
| 3 | 016·5 The Long Way Back | Reference clock (P1): tense, or too tight? |
| 4 | 017·4 Three Bouncers | Fair on reaction, or only memory? |
| 5 | 018·3 Loose Stairs | New (P2): is the end now one move, and still fair? |
| 6 | 018·5 Zigzag | The second descent: fair? |
| 7 | 019·2 Going Up | Understood without a hint? |
| 8 | 020·3 The Square | Readable, and is Nib's footing fine? |
| 9 | 020·4 The Plug | New (P3): does it feel like a D5 now, and is the door fair? |
| 10 | 020·5 The Bar | As the end of World 01: is one clear worth the retries? |

Spare, if there is time: 019·1 Filler (reference timing, D4?).

## 8. Owner's Manual QA, round 2 (2026-12-19 afternoon): six items and the batch review

The owner played 20 of the 25 stages (the QA save shows Level 020 at 4 / 5; the save cannot tell which five are
unplayed, so none is marked as played here). Deaths in the save: L16 45 · L17 18 · L18 14 · L19 37 · L20 19.
Backup of the save: `~/qaplay-runs/batch04_manual_qa/owner_qa_save_2026-12-19.json` (local only).

### 8.1 The six items

| # | Owner saw | Cause found (measured, not guessed) | Fix | Regression |
|---|---|---|---|---|
| 1 | "016·5": the top rim of a ball has another colour and says "you can stand here" | 016·5 has no ball; the only balls of the batch are Level 017 (017·5 is the stepping-ball stage). `BallArt` drew a light cap arc on every ball | Cap removed from `traps/ball_body.gd` (every ball: edge + body only); the Pencil renderer draws the same | Cards 017·1–5 redrawn |
| 2 | "017·2": pushing an object shows where the pit is | 017·2 has no push and no pit (clean at rest on the phone). The described bug is **018·2**: once the bump was pushed into the slot, the floor line over the slot was missing, because a terrain piece kept treating a moved neighbour as if it were still at rest | `core/stage/block_visual.gd`: neighbours ("peers") join the terrain outline only while they are at rest and visible, and every neighbour is redrawn when a piece leaves or comes back to rest | suite 33 `test_slot_of_018_2_keeps_the_floor_line_once_the_bump_is_gone` (fails on the old code) |
| 3 | 017·5: a piece moves before Nib touches it | The lip had an airborne zone 35 pt before it (`r(925,0,8,230)`): it fell while Nib was still in the air | Lip now fires only when Nib **lands** on it (`trigger_rect` on its top, `zone_require="landed"`); A1 text changed. Solution still clears (613 f) | suite 33 `test_lip_of_017_5_moves_only_when_touched`: Nib stands next to it, jumps beside it, walks back: it must not move; it fails on the old spec (moved at frame 556) |
| 4 | 018·1 too easy | Only two short stops, no beat after pillar 2 | Reference traps kept (R1–R3, A1). **Added** A2: the top of pillar 2 (looks like pillar 1's fixed top) comes down 0.55 s after its foot is first pushed, so a Nib who lets go under it is crushed; A3: the last floor tile before the door slides open when Nib's right edge is 40 pt before it. Tier D4 → D5 | Measured: door-pit take-off works from x 1005 to ≈ 1068 (≈ 15 frames, no pixel jump); foot 2 must be pushed past x 830 (790 / 810 / 820 crush). New wrong routes "let go of the second foot early", "walk to the door" die (suite 19); bot clear 322 f |
| 5 | 019·5 shows a trap | Phone screenshot at rest (before: `~/qaplay-runs/batch04_oppo_2026-12-19/rest/19-5.png`): (a) the outlines of the two niche holes (NicheL x 674–720, y 142–240; NicheR 864–913, 191–288) were visible, because the plug pieces were drawn under the terrain (z 0); (b) a 1 px dark column of wall-teeth tips showed at the wall face (TeethL) | (a) `block_visual.gd`: a piece that plugs a hole in the terrain (its rest rect overlaps no solid) is drawn over the terrain while at rest, under it when moving; (b) `traps/hidden_spikes.gd`: wall teeth wait 2 pt deeper (`WALL_HIDE_MARGIN`); picture only, the bite still comes on its timer | suite 33 `test_closed_niches_and_waiting_wall_teeth_do_not_show` (Level 001–020; fails on the old code: z 0 for 008·1 Lid, 012·2 Pillar, 012·4 P4Top, teeth flush in 009·5, 012·2) |
| 6 | 020·4: once the first column is pushed Nib walks "through" it, and the panels below do not turn | Reproduced headless: the moved Pillar was **drawn** from y 0 to 363 but **collided** only at 76–363: the at-rest bleed (the piece's picture stretched to the room top) stayed when it moved, so a false column was drawn where nothing is. The panels: PanelB flipped only if Nib was still standing on it (hold condition), so a Nib who had stepped off saw no turn | Engine: a moving piece is drawn bled **from where it is now** (`_paint_as_terrain`), so picture = collision. Spec: PanelB always flips with the Hatch (0.5 s later) | suite 33 `test_moved_terrain_piece_is_drawn_where_it_collides` (Level 016–020, every 6th frame of each solution: picture ⊆ collision + 6 pt; fails on the old code at 020·4 Pillar and 019·2 Piece1, 17 pt too long); bot clear 669 f |

### 8.2 Batch review for the same classes

- **Picture ≠ collision** (item 6): checked by the new test on every stage of Level 016–020 on the solution runs;
  only 020·4 Pillar and 019·2 Piece1 were off, both fixed by the engine change.
- **Hidden piece shows at rest** (items 2, 5): the niche / wall-teeth test covers Level 001–020.
- **Moves before contact** (item 3): every air / proximity trigger of the batch listed:
  016·2 Pusher2, Gap (reference R16-2-2: they fire as Nib passes, intended); 018·2 Chaser (`zone_dir`, reference);
  019·3 Col2–4 and Edge (reference R19-3-1…5: the column rises when Nib is in the air over the gap, that *is* the
  trap); **020·2 Lip** (added A20-2-1: the first 32 pt of the ledge slide away as Nib jumps off plank 3, i.e. while he
  is in the air). 020·2 Lip is the same pattern as the old 017·5 lip, but here it is the whole point of the beat
  (a reachable landing that is gone when you arrive); it is kept and listed for the owner (§8.6).
- **Restart state** (016·5 earlier today): covered by the suite 33 control-rule test.

### 8.3 Level 001–015 (frozen)

Gameplay unchanged (`build_batch01.py 1-20 --check` clean, frozen solution and wrong-route tests green). The two
engine picture fixes change only how some pieces look **at rest**, now as they should:
008·1 Lid, 012·2 Pillar, 012·4 P4Top (plugs drawn over the terrain, no hole outline) and the wall teeth of 009·5,
012·2 and Level 014 (2 pt deeper inside the wall). Owner's word needed only to keep the old pictures.

### 8.4 Spec, data, Pencil

- Specs `l017.py`, `l018.py`, `l020.py` changed; scenes / `.tres` / QA JSON regenerated, `build_batch01.py 1-20
  --check` clean; `docs/BATCH_04.md` generated sections regenerated.
- Pencil board 71: **all 25 cards re-placed** from the regenerated `design/specs/l016–l020.pencil.js` (also 018·3 and
  020·4 from this morning), 25 Design Gate PNGs re-exported at scale 1 from Pencil; `.pen` written to disk by Pencil
  and checked (valid JSON, the 25 new card ids present).

### 8.5 Tests

- suite 33 (Batch 04 robustness) 13 / 13 on the new code; the new tests fail on the old code (checked by reverting).
- suite 30: `test_hidden_wall_spikes_wait_inside_the_wall` now expects the 2 pt margin.
- Full `qa_scope.py batch`: see §8.7.

### 8.6 For the owner when back: what to re-check (QA app; nothing here reveals a route)

| # | Stage | Why |
|---|---|---|
| 1 | 017·1–017·5 (balls) | New ball look, no light rim: does any ball still say "stand here"? |
| 2 | 017·5 Stepping Balls | The piece you saw move early: it must now move only once Nib is on it |
| 3 | 018·1 Two Plugs | Redesigned harder (D5): surprising, fair, not pixel-precise? |
| 4 | 018·2 Push Back | The floor over the slot after the push (this is the "pit shows" item, reported as 017·2) |
| 5 | 019·5 The Slow Lift | Nothing hidden should show at rest any more |
| 6 | 020·4 The Plug | The pushed column and the panels below |
| 7 | 020·2 Three Planks | Same family as item 2 (a ledge that moves while Nib is in the air, on purpose): keep or change? |
| 8 | The five stages not played yet | The save cannot tell which; Level 020 shows 4 / 5 |

**Owner's answers, 2026-12-22 (QA app, build of 2026-12-21 16:41):** 1 and 2 (017·1–5) OK, all five cleared; 3 (018·1) OK, cleared; 4 (018·2) OK by
the owner's word, no clear recorded; 5 (019·5) OK, nothing shows at rest, no clear recorded. 6 (020·4): two
picture faults, fixed (§8.8) and accepted on the new build; 7 (020·2) OK, the ledge that moves while Nib is in the air stays; 8: 020·5, the only stage the save showed
without a clear, OK and cleared (6 deaths).

Before / after pictures of 019·5 at rest on the OPPO (crops of the phone screen, scale ×2):
[niches before](screenshots/phase-4-4/manual_qa_r2/019-5_niches_before.png) ·
[niches after](screenshots/phase-4-4/manual_qa_r2/019-5_niches_after.png) ·
[wall teeth before](screenshots/phase-4-4/manual_qa_r2/019-5_wallteeth_before.png) ·
[wall teeth after](screenshots/phase-4-4/manual_qa_r2/019-5_wallteeth_after.png).
Full captures stay local in `~/qaplay-runs/batch04_fix_2026-12-19/` (bot plays of 017·5, 018·1, 018·2, 019·5, 020·4
and the rest shots of 019·5).

### 8.7 Results after the fixes

- Full `qa_scope.py batch`: **519 tests, 0 failed** (GREEN). `build_batch01.py 1-20 --check` clean.
- QA APK rebuilt from `fe494f6` and installed with `install -r`; the owner's QA save checked after the install
  (L16 45 / 5, L17 18 / 5, L18 14 / 5, L19 37 / 5, L20 19 / 4: unchanged).
- OPPO bot, Level 016–020: **25 / 25 cleared first try, 0 deaths**, 59.4 fps on average, lowest 58.1 (018·1);
  PSS 134–143 MB, flat; battery 30.6–31.6 °C. The phone had locked itself during the first capture (no PIN, swipe
  lock): unlocked with `wm dismiss-keyguard`, `svc power stayon true` set for the runs.
- Single-stage bot plays with passive capture: 017·5 (56.7 fps), 018·1, 018·2, 019·5 (59.0 fps), 020·4: all cleared,
  0 deaths.
- OPPO bot, Level 001–015 (frozen): **75 / 75 cleared first try, 0 deaths**, 59.2 fps on average, lowest 56.8
  (011·1, as before); PSS 132–142 MB; battery ≤ 32.4 °C.
- Feasibility probes: 017·5 bypass 0 / stuck 0; 018·1 bypass 0, one script-desync "stuck" (checked by hand, not a
  softlock, [BATCH_04_DIFFICULTY.md](BATCH_04_DIFFICULTY.md) note ²); 020·4 bypass 0 / stuck 0 (1 informational
  "blocked"). Tolerance 018·1: late 2 f / 5 f 11 / 11, slow reaction 100 / 200 / 300 ms 10 / 6 / 5 of 11.

### 8.8 Owner's play of 2026-12-22: two pictures of 020·4 (pictures only, collision was right)

| Owner's words | Cause | Fix | Regression test (suite 33, red on the old code) |
|---|---|---|---|
| "The column is so long after it is pushed, is that intended?" | Not intended; item 6 of §8.1 was only half fixed. The bleed was worked out anew, but the picture was painted once, when the pillar left its rest place and still reached the ceiling. That picture fell with it: a false column from the corridor floor up, Nib standing inside it. The old test painted every piece itself and could not see this | `block_visual.gd`: a moving piece is painted again when it reaches or leaves a room edge | `test_picture_follows_the_piece_*`: the picture on the screen is the one a new painting would give, Level 001 up |
| "The turning thing at the bottom is a little open", "it shows the trap" | The turning centre of a panel lies on half a pixel, and the engine rounds each node's position: the three panels stood 1 px off, with a pink line at the joint. The same in 020·2, 020·3 and 020·5 | `rotating_body.gd`: the picture has its own node with the stage's origin | `test_pieces_at_rest_are_drawn_on_their_pixel`, all levels |

The first fix also corrects pieces of frozen levels while they move (seen by the test in 009·2, 012·4, 012·5, 013·1, 013·4, 014·2, 014·5) and of 018·3, 019·2,
019·4, 019·5; gameplay and data are unchanged. Full regression 523 tests, 0 failed. On the phone (QA build of 2026-12-22 13:49, installed with the saves
unchanged): the floor is one line at rest (screenshot, enlarged), and the owner played it: "giờ chuẩn r nhé".
