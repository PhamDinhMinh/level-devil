# Handoff — Phase 4.2 Batch 2 (Level 006–010), 2026-12-11

For a new Claude Code session on another machine. No chat history and no replay of the reference game are needed: all gameplay knowledge from the 25 reference stages is in the repository.

## Where we are

| Item | State |
|---|---|
| Branch | `feat/world-01-batch-02` (pushed). Never merge `main` |
| M0 QA tooling | Done (commit 4607a23) |
| M1 reference research (L6–L10, 25 stages) | **Done: 25 / 25 cleared and analysed.** Claude 17, user 8 (credit table in the report §1.1) |
| Research Gate report | **Draft written**: [BATCH_02_RESEARCH_REPORT.md](BATCH_02_RESEARCH_REPORT.md). It holds the outcome, per-stage analysis, 25 upgrade directions, the curve, reused traps, new mechanics and the user's decisions. Needs a final proofread (below) |
| Design Gate (Pencil) | **Not started.** Do not start it, and do not build Level 006–010 gameplay, until the user approves the Research Gate |

## Files with the research data

| File | Content |
|---|---|
| [BATCH_02_RESEARCH_REPORT.md](BATCH_02_RESEARCH_REPORT.md) | The Research Gate report (main deliverable) |
| [research/batch02_attempts.jsonl](research/batch02_attempts.jsonl) | Every QaPlay run (key script, timing, result, cause), plus summary entries for the user-cleared stages (`by: user`), the L9 S5 recording (`l9_user_replay_rec6`) and the L9 S3 replay. Text only |
| [research/batch02_field_notes.md](research/batch02_field_notes.md) | Raw field notes per level (L6–L10). They include some measured timings and positions, so **do not copy them into design docs** (anti-clone rule, REFERENCE_GAMEPLAY_RESEARCH §6). The report has the cleaned version |
| [../tools/android/qaplay.py](../tools/android/qaplay.py) | QaPlay host tool with the batch 2 fixes: `--retry-tap` gated on "game in front + TAP TO RETRY visible", gzip frame storage |

**No local recording is needed to continue.** The captures of the reference game (about 1.9 GB of frames, in the old machine's scratchpad `research02/`) are never committed (rule: captures of the reference stay out of the repo). Every mechanic they showed is already written down. Copy them only if you want to re-watch something; nothing in the remaining work depends on them.

## Remaining work before the Research Gate review

1. **Proofread the report:**
   - totals in §1.2;
   - D ratings in §4 and §6;
   - that §5 names no reference layout.
2. **Update [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md):**
   - add §0.6 "Batch 2 status" (like §0.5);
   - add condensed per-stage records for Levels 6–10 in §2, in words, from the report §4;
   - note the passive-recording method and the "user plays after 10 failed tries" rule in §0.4 / §1.
3. **Update [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md):**
   - in the 4.2 row: M1 research done, waiting for the Research Gate;
   - add a "Phase 4.2 gates (batch 2)" checklist like the Phase 4.1 one.
4. **Commit and push** (author minhpd, no AI attribution, check `git log -1 --format='%an <%ae> | %cn <%ce>%n%B'` before and after). Then **stop** and ask the user to review the Research Gate.

## Decisions the user must make (report §7)

1. **Themes:** 1:1 mapping, recommended:
   - 006 Moving Platforms;
   - 007 Springs;
   - 008 Teleport Tiles;
   - 009 Size Domes;
   - 010 Door Games (chest node).
2. **Curve:**
   - A (recommended): D3–D4, with one D5 at 010 s05;
   - B: D4–D5.
3. **Size domes (`body_rule`):** build it, the largest engine item, or replace Level 009's theme.
4. **Teleport exit markers:** shown after first use (recommended), always shown, or never shown.
5. **Level 010 additions:** approve the `puppet` exit and the "move-while-moving" zone condition for Level 010.
6. **Flip lines:** not used; W01-002 stays open.
7. **User-cleared stages:** accept the 8 stages the user cleared as complete.

## Rules in force (from the user)

- Commit and push per milestone. Author **minhpd**, no AI attribution or co-author trailer. Never force-push, rebase, amend or reset.
- Do not merge `main`. Do not commit APK, AAB, signing keys or secrets.
- Do not copy reference layouts or artwork. Keep each stage's core idea, with our own layout.
- Aim for more surprise and thinking. Follow "Troll first, fair second". Reuse existing traps first. Keep a sensible curve after L005 (s05 is D5, so L006 s01 must be ≥ D4).
- **Do not use flip lines** while W01-002 is open.
- No Pencil boards for the 25 stages, and no Level 006–010 gameplay, before the user approves.
- Reference play rules, if more play is ever needed:
  - Close ads only with the ad's own X or Close; Back is allowed after 30–60 s without a close control.
  - Never buy, install, reset progress, use the rewarded "Skip" or tap Ad-free.
  - After 10 failed tries on a stage, ask the user to play. Record passively and send no input while they play. Credit who cleared it.

## Phone notes, if the reference must be checked again

- **Device:** OPPO CPH1933 over adb. The reference package is `com.unept.leveldevil`.
- **Progress:** the game's save has L1–L10 completed (death counter 257); the map arrow points at L11.
- **QaPlay usage:** `python3 -I tools/android/qaplay.py run NAME "SCRIPT" --stage S --crop 160,0,1280,720 --retry-tap 800,123 [--ready X,Y,W,H]`, with `QAPLAY_DIR` set to a scratch folder.
  - Script steps: `press K`, `release K`, `hold SECONDS K`, `wait SECONDS`. **Times are in seconds.**
  - Keys: `left`, `right`, `space`.
- **Passive recording (no input):** a script that is only `wait 1800`.
  - Frames arrive only when the screen changes.
  - A static screen therefore ends the timeline early, which is harmless.
