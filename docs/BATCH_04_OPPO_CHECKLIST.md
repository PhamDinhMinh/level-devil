# Batch 04 on the OPPO: QA checklist (Level 016–020)

For the owner and for the next session with the phone. Prepared offline on 2026-12-18. **§2 ran on 2026-12-19: all pass**, see
[BATCH_04_OPPO_QA_REPORT.md](BATCH_04_OPPO_QA_REPORT.md); §3 waits for the owner. Automated part first, then the play by hand. Design questions: [BATCH_04_DESIGN_GATE_REPORT.md](BATCH_04_DESIGN_GATE_REPORT.md) §2.

## 1. Build

| Item | Value |
|---|---|
| File | `build/level-devil-2-qa.apk` (local only, git-ignored) |
| Package | `dev.internal.leveldevil2.qa`, debug build, installs beside the main app and does not touch its save |
| Built from | 2026-12-19 12:33, the tree of the OPPO QA report commit (P2 018·3, P3 020·4 included) |
| Size | 43 879 610 bytes |
| SHA-256 | `303eade98858cd55519b18d492e147b2ea822e108c140f26fc621ebd43d6acd8` |

A later gameplay or engine commit needs a new build: `python3 -I tools/android/qa_app.py build`.
This APK holds QA data on purpose. It must never be shipped.

## 2. Automated pass (Claude, ≈ 15 min of phone time)

| # | Step | Pass when |
|---|---|---|
| 1 | `qa_app.py install`, then `launch` | The app starts, no error in logcat |
| 2 | `qa_app.py play 16-20` | 25 / 25 clear, 0 deaths |
| 3 | `qa_app.py play 1-20`, `dumpsys meminfo` every 15 s | 100 / 100 clear; PSS flat (Batch 03: 177–187 MB) |
| 4 | Frame rate per stage, from the same report | Average ≈ 59 fps (Batch 03: 58.6–59.6); no new stage under 56.9 |
| 5 | Watch these stages first | 012·3 (most expensive on the Mac, 1.17 ms per frame against a median of 0.10), then 018·5, 016·5, 020·5 |
| 6 | Home, then back to the app, while 020·3 turns and while 017·4 bounces | The stage goes on or pauses cleanly; Nib is not inside a piece |
| 7 | Restart 20 times in a row in 020·5 and 018·3 | Every start is the same; no frame drop that grows |

## 3. The 25 stages by hand

`qa_app.py seed LEVEL STAGE` opens the app at a stage. Mark each one **OK / too easy / too hard / unfair / bug**.
Priority **A** needs the owner's judgement; **B** is a normal play.

| Stage | Pri. | Look at | OK? |
|---|---|---|---|
| 016·1 Two Pockets | B | Saws now come out of the wall; is the second chase after the stamp clear? | |
| 016·2 One Slab | B | Strictest take-off of the batch (6 frames): does the hop off the lip feel fair on touch? | |
| 016·3 Nine Dots | **A** | Is the cost of a retry fair? The dots, bombs and steps look the same on purpose | |
| 016·4 Both Sides | **A** | 26 s per try and two growing saws; is the upside-down control readable on touch? | |
| 016·5 The Long Way Back | **A** | **New timing**: the devil follows the reference clock. Tense, or too tight? | |
| 017·1 The Follower | B | Is it clear that the bar is getting thin? | |
| 017·2 Wrecking Ball | B | Frame rate with the giant ball on screen | |
| 017·3 Pistons | B | Can the clock of the seven balls be read on a small screen? | |
| 017·4 Three Bouncers | **A** | Only 3 of 9 actions survive a 300 ms reaction | |
| 017·5 Stepping Balls | B | Footing on a moving ball: does every jump press count? | |
| 018·1 Two Plugs | B | Letting go of the pillar in time | |
| 018·2 Push Back | B | Feel of pushing a block on touch | |
| 018·3 Loose Stairs | **A** | Changed by P2 (2026-12-19): is the end fair now? | |
| 018·4 Islands | B | Stopping the third nub on the gap | |
| 018·5 Zigzag | **A** | Is the fast saw wall fair on the second descent? | |
| 019·1 Filler | **A** | **New timing**: the wall falls at once, as in the reference. Right for a D4? | |
| 019·2 Going Up | **A** | Is the rising floor understood without a hint? | |
| 019·3 Bait | B | Is the rule "one, two, one, none" found without help? | |
| 019·4 Five Shafts | B | Do the buttons and the door's steps read clearly? | |
| 019·5 The Slow Lift | B | 26 s per try: tense or only slow? | |
| 020·1 The Lid | B | Does the real door show in time? | |
| 020·2 Three Planks | B | Walking up and down turning planks; no slide, no lost jump | |
| 020·3 The Square | **A** | Footing on the turning square, at the corners too (engine fix of 2026-12-18) | |
| 020·4 The Plug | **A** | Changed by P3 (2026-12-19): a D5 now? Is the door fair? | |
| 020·5 The Bar | **A** | Longest rule set; is one clear worth the retries as the end of World 01? | |

## 4. Only the phone can answer

- Frame rate, frame time spikes, memory (PSS) and heat. The Mac numbers are headless: no drawing, no GPU.
- Touch: thumb reach, a jump while a direction is held, a short jump against a full one.
- Whether green balls and turned pieces stand out from the background at 720 p.
- Sound and vibration together with the new traps.
