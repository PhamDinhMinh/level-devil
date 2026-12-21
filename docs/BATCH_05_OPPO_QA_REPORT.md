# Batch 05 and 06 on the OPPO: automated QA report (Level 021–027, 2026-12-21)

For the owner and for whoever continues the batches. **G14 is open; nothing is merged to `main`; Level 028 is not started.** Level 026–027 belong to
`feat/world-02-batch-06`; one round covered both batches. A bot that knows the solution proves that a stage can be cleared, not that it is
easy or fair: that is the hand play ([BATCH_05_OPPO_CHECKLIST.md](BATCH_05_OPPO_CHECKLIST.md); in Vietnamese `MANUAL_QA_L021_L027.md` on the Batch 06 branch).

**Result: no blocker found.** 135 / 135 stages cleared at the first try, 0 deaths, 0 script errors. Two small things are for the owner to judge (§3).

## 1. Build and device

| Item | Value |
|---|---|
| Device | OPPO CPH1933, Android 11, 1600 × 720, adb over Wi-Fi |
| APK | `build/level-devil-2-qa.apk` (local only), package `dev.internal.leveldevil2.qa`, built 2026-12-21 14:01 from the Batch 06 tree; no game file changed after it |
| Size / SHA-256 | 44 238 575 bytes · `b8075dea7f6f3317a6b91fa854062135c826c23c43657c1b248b7e32413ea970` |
| Install | 14:44, same signing key as the installed copy, not incremental; save self-test on the phone 6 / 6 before it, QA save unchanged after it and after the round |
| Main app `dev.internal.leveldevil2.debug` | Repaired before the round with the owner's word ([OPPO_ROUND_GUIDE.md](OPPO_ROUND_GUIDE.md) §4). Same data folder and install times before and after the round |
| Raw data | `~/qaplay-runs/batch05_06/` (local only) |

## 2. Results

| Check | Result | Pass rule |
|---|---|---|
| Bot, Level 021–027 | **35 / 35, 0 deaths**; 59.4 fps on average, lowest 58.5 (021·1) | all clear, ≥ 56.9 fps |
| Bot, Level 001–020 (regression) | **100 / 100, 0 deaths**; average per level 58.6–59.6 | all clear |
| Lowest stage of 001–020 | 005·1 at 56.8, three more runs 56.5 / 57.2 / 56.8. Below the 56.9 rule, but not new: 56.9 in Batch 03. The stage lasts 156 frames, and two slow frames pull its average down; p50 is 16.7 ms | ≥ 56.9 fps |
| Memory (PSS) | 021–027: 209 → 186 MB; 001–020: 182 → 182 MB (71 samples) | no steady growth |
| Battery temperature | 29.4 °C at the start, 32.4 °C at most during the restarts | no throttling |
| 20 restarts by touch in 024·3, 026·5, 027·5 | same picture at the start (SSIM ≥ 0.997), PSS flat after the first five | same start, flat memory |
| Home for 4 s and back in 022·3, 024·1, 026·4, 027·4, 027·5 | comes back paused, picture frozen, goes on after Resume | clean pause |
| 35 stages at rest, looked at | no hidden trap shows; Level 026 is drawn upside down with HUD and buttons in their usual places | VTC |
| Trembling of 027·4 and 027·5 (40 screens each, ≈ 3 per second) | the room stood 1–4 px off its place in 9 and in 6 of the 40 screens and at its place in all others; the HUD never moved | light, room only |

### After the owner's two fixes (2026-12-21, 16:42–16:49)

New QA APK (sha256 `4657736d…`), `selftest-save` PASS, the QA app's four saved files unchanged, the main app still found by Android. Bot on
022–024: **15 / 15, 0 deaths**, 0 script errors, 58.3–59.7 fps, PSS 196–204 MB. On the screen the button of 022·4 is the same picture as the one of
014·3 (enlarged side by side: same width, height and colour bands). What this does not show: how the slower steering of 024·5 feels; that is for the owner's hand. The table in §4 is the
first round, before the fixes.

## 3. For the owner to judge

| Stage | Seen | Question |
|---|---|---|
| 024·3 Lower, Lower | Nib starts in the last column on the right; at the top of his first bounces he passes partly behind the half-transparent Restart button | Does it disturb? The start beside the open, deadly edge is kept from the reference (R24-3-10), so moving Nib would lose a trap |
| 023·3 Wrong Way Round | The top right gun stands partly behind the Restart button; its bullets come out to the left of it | Can the gun still be read? |

Not measurable here: thumb reach, whether the trembling is noticed while playing, difficulty, fairness.

## 4. Per stage, Level 021–027

Frame times in ms. Each `max` is a single frame, mostly at the start of a level.

| Stage | Clear | fps | p50 | p95 | p99 | max |
|---|---|---|---|---|---|---|
| 021·1 | yes | 58.5 | 16.66 | 18.15 | 23.12 | 243.7 |
| 021·2 | yes | 59.5 | 16.62 | 21.15 | 25.97 | 72.6 |
| 021·3 | yes | 59.8 | 16.63 | 18.70 | 20.61 | 56.0 |
| 021·4 | yes | 59.7 | 16.60 | 20.45 | 25.27 | 64.8 |
| 021·5 | yes | 59.1 | 16.66 | 18.48 | 22.57 | 111.6 |
| 022·1 | yes | 58.6 | 16.67 | 18.52 | 22.74 | 154.2 |
| 022·2 | yes | 59.6 | 16.68 | 18.35 | 21.80 | 73.1 |
| 022·3 | yes | 59.6 | 16.50 | 22.53 | 27.84 | 57.2 |
| 022·4 | yes | 59.6 | 16.52 | 23.37 | 26.42 | 64.7 |
| 022·5 | yes | 59.6 | 16.66 | 18.59 | 23.32 | 103.9 |
| 023·1 | yes | 59.4 | 16.67 | 18.41 | 21.30 | 91.2 |
| 023·2 | yes | 59.7 | 16.69 | 18.73 | 21.87 | 80.9 |
| 023·3 | yes | 59.7 | 16.43 | 23.02 | 26.63 | 55.1 |
| 023·4 | yes | 59.5 | 16.68 | 18.26 | 20.89 | 64.8 |
| 023·5 | yes | 59.3 | 16.34 | 24.41 | 27.07 | 82.1 |
| 024·1 | yes | 59.1 | 16.70 | 18.47 | 20.90 | 79.3 |
| 024·2 | yes | 59.6 | 16.66 | 18.48 | 21.47 | 66.7 |
| 024·3 | yes | 59.7 | 16.70 | 18.22 | 20.55 | 73.0 |
| 024·4 | yes | 59.6 | 16.59 | 21.23 | 26.02 | 53.6 |
| 024·5 | yes | 59.3 | 16.61 | 20.90 | 26.14 | 107.3 |
| 025·1 | yes | 59.2 | 16.70 | 18.65 | 20.51 | 84.4 |
| 025·2 | yes | 59.6 | 16.71 | 18.13 | 20.08 | 67.4 |
| 025·3 | yes | 59.3 | 16.57 | 23.28 | 26.69 | 96.7 |
| 025·4 | yes | 59.6 | 16.54 | 22.60 | 27.13 | 51.3 |
| 025·5 | yes | 59.2 | 16.47 | 22.97 | 27.43 | 80.9 |
| 026·1 | yes | 59.0 | 16.72 | 19.00 | 23.46 | 89.8 |
| 026·2 | yes | 59.5 | 16.68 | 18.35 | 22.84 | 68.3 |
| 026·3 | yes | 59.3 | 16.33 | 25.04 | 28.03 | 68.0 |
| 026·4 | yes | 59.6 | 16.38 | 23.89 | 28.16 | 61.1 |
| 026·5 | yes | 59.6 | 16.52 | 21.61 | 25.33 | 74.0 |
| 027·1 | yes | 58.9 | 16.72 | 18.64 | 22.95 | 107.7 |
| 027·2 | yes | 59.7 | 16.65 | 20.12 | 25.38 | 67.4 |
| 027·3 | yes | 59.7 | 16.58 | 21.39 | 26.98 | 48.1 |
| 027·4 | yes | 59.7 | 16.72 | 18.51 | 20.66 | 80.5 |
| 027·5 | yes | 59.3 | 16.64 | 21.04 | 26.41 | 66.4 |
