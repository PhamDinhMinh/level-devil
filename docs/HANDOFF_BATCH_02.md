# Handoff — Phase 4.2 Batch 2 (Level 006–010), 2026-12-11

> **2026-12-15: the strategy changed.** Batch 02 now follows **Reference-first, Additive Difficulty Upgrade** and **Visual Trap Consistency** ([GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md)).
> - The 25-stage research is reused as it is.
> - The old upgrade proposals (report §5), the curve (§6) and decisions 2, 4 and 5 are void.
> - The corrections, the R-ID trap inventory, the UNKNOWN items and the engine gaps are in [BATCH_02_STRATEGY_REVIEW.md](BATCH_02_STRATEGY_REVIEW.md).
> - The research was carried onto `feat/world-01-difficulty-rework` (`c3bf4ed`).
> - Design and implementation wait for the user's confirmation after the Level 001–005 acceptance.

Updated 2026-12-13 for the Research Gate. No chat history and no replay of the reference game are needed: all gameplay knowledge from the 25 reference stages is in the repository.

## Where we are

| Item | State |
|---|---|
| Branch | `feat/world-01-batch-02` (pushed). Never merge `main` |
| M0 QA tooling | Done (commit 4607a23) |
| M1 reference research (L6–L10, 25 stages) | **Done: 25 / 25 cleared and analysed.** Claude 17, user 8 (credit table in the report §1.1) |
| Research Gate report | **Reviewed, waiting for user approval**: [BATCH_02_RESEARCH_REPORT.md](BATCH_02_RESEARCH_REPORT.md). It holds the outcome, per-stage analysis, 25 upgrade directions, the curve, reused traps, new mechanics and seven pending decisions. |
| Design Gate (Pencil) | **Not started.** Wait for Research Gate approval before M2. Gameplay requires separate Design Gate approval |

## Files with the research data

| File | Content |
|---|---|
| [BATCH_02_RESEARCH_REPORT.md](BATCH_02_RESEARCH_REPORT.md) | The Research Gate report (main deliverable) |
| [research/batch02_attempts.jsonl](research/batch02_attempts.jsonl) | QaPlay run records (key script, timing, result, cause), plus summary entries for the user-cleared stages (`by: user`), the L9 S5 recording (`l9_user_replay_rec6`) and the L9 S3 replay. Text only |
| [research/batch02_field_notes.md](research/batch02_field_notes.md) | Raw field notes per level (L6–L10). They include some measured timings and positions, so **do not copy them into design docs** (anti-clone rule, REFERENCE_GAMEPLAY_RESEARCH §6). The report has the cleaned version |
| [../tools/android/qaplay.py](../tools/android/qaplay.py) | QaPlay host tool with the batch 2 fixes: `--retry-tap` gated on "game in front + TAP TO RETRY visible", gzip frame storage |

**No local recording is needed to continue.** The captures of the reference game (about 1.9 GB of frames, in the old machine's scratchpad `research02/`) are never committed (rule: captures of the reference stay out of the repo). Every mechanic they showed is already written down. Copy them only if you want to re-watch something; nothing in the remaining work depends on them.

## Current stop

M1 audit complete. Report §1.2 separates scripts, death evidence, discrepancies and replays. Reference records and the Phase 4.2 checklist are updated. Read §7 of the report for the seven decisions in Vietnamese. Wait for explicit approval before M2. No more reference play is needed.

## Decisions (report §7), status on 2026-12-15

1. **Themes:** fixed by the user. The mapping is 006 Moving Platforms, 007 Springs, 008 Teleport Tiles, 009 Size Domes, 010 Door Games (chest node), and reference Stage k is our Stage k.
2. **Curve:** void. Each stage is at least its reference stage's tier, inside the World 01 target D4–D6 ([DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md)).
3. **Size domes (`body_rule`):** it must be built, because replacing Level 009's theme is not allowed. The engine work still needs the user's approval.
4. **Teleport exit markers:** void. Exits stay invisible as in the reference (no hints).
5. **Level 010 additions:**
   - the puppet door is required, because it retains L10 S5;
   - `move-while-moving` is not needed, because it served a re-invented stage.
6. **Flip lines:** not relevant, because L6–L10 have no control flips. W01-002 stays open.
7. **User-cleared stages:** reused as research evidence, per the user's instruction to reuse the research.

## Rules in force (from the user)

- Commit and push per milestone. Author **minhpd**, no AI attribution or co-author trailer. Never force-push, rebase, amend or reset.
- Do not merge `main`. Do not commit APK, AAB, signing keys or secrets.
- **Gameplay** ([GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md)):
  - retain 100 % of each reference stage's trap logic, in order, then add traps and difficulty;
  - never remove, simplify, slow down or replace a reference trap;
  - no hints, memory marks, exit markers or timer cues;
  - an unresearched mechanic is UNKNOWN; any exception needs approval first.
- **Own expression:** do not copy reference layouts, coordinates or artwork.
- **Visual Trap Consistency:** disguised traps look exactly like terrain until they fire; suite 27 covers every produced stage.
- Reuse the Trap Engine. Build a new component (spring trap adapter, teleporter, `body_rule`, puppet door) only after the user approves it.
- **Do not use flip lines** while W01-002 is open.
- No Pencil boards for the 25 stages, and no Level 006–010 gameplay, before the user confirms.
- Follow the gates and checklists in [templates/GATE_CHECKLISTS.md](templates/GATE_CHECKLISTS.md).
- Reference play rules, if more play is ever needed, for example to verify the UNKNOWN items:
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
