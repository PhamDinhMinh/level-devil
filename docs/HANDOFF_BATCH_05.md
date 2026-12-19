# Batch 05 handoff: Level 021–025 (research phase)

## State 2026-12-19 evening

- Branch `feat/world-02-batch-05`, from `feat/world-01-batch-04` at `2253caa` (see report §1 for the dependency).
- Reference research: **L21 S1 cleared**, **L21 S2 not cleared** (10 attempts), the other 23 stages not yet
  researched. Notes: [research/batch05_l21_measured.md](research/batch05_l21_measured.md); report:
  [BATCH_05_RESEARCH_REPORT.md](BATCH_05_RESEARCH_REPORT.md).
- Reference game on the OPPO: Part 2 map, door 5 (L21), resumes at **S2** (S1 counted). Death counter was 694
  before L21 (not read after).
- Captures and attempt log: `~/qaplay-runs/batch05/` (local only, not in git; `attempts.jsonl` has every script and
  outcome).
- No Batch 05 gameplay, spec or engine change.

## Resume

1. `adb connect 192.168.1.2:5555`; `adb shell wm dismiss-keyguard` (swipe lock, no PIN); open the reference app, Part 2
   map (arrow bottom right; answer "NO" to the "New levels" pop-up), door 5.
2. `export QAPLAY_DIR=~/qaplay-runs/batch05`; runs as `qaplay.py run l21s2_aN "…" --restart 293,48 --lead 1.0
   --retry-tap 800,200 --stage L21S2 --every 3 --scale 0.25` (smaller captures pull fast over Wi-Fi; `--every 2
   --scale 0.35` pulls ≈ 300 MB raw and takes minutes). Read positions with `qaplay.py track RUN --crop
   440,60,720,560` (text, cheaper than sheets). The reference restart button is at (293, 48).
3. In `sync`, use RMAX 15 (Nib is pure black); RMAX 40 fired on other dark pixels in L21 S2.
4. Options worth trying for L21 S2: wait at step 1 of the shaft until the saw has passed below; look for another
   opening when the saw is gone; ask the owner to play it while recording passively.
