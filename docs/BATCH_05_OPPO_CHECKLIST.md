# Batch 05 on the OPPO: hand-play checklist (Level 021–025)

For the owner. The bot has cleared all 25 stages, but that does not show how hard they feel. Automated results: the OPPO
section of [HANDOFF_BATCH_05.md](HANDOFF_BATCH_05.md). Design notes: [BATCH_05_DESIGN_GATE_REPORT.md](BATCH_05_DESIGN_GATE_REPORT.md) §8.

## How to open a stage

`ANDROID_SERIAL=<phone> python3 -I tools/android/qa_app.py open LEVEL [STAGE]` opens it in the QA app
(`dev.internal.leveldevil2.qa`). The main app and its save are not touched.

Mark each stage **OK / too easy / too hard / unfair / bug**. Priority **A** needs the owner's judgement, **B** is a normal play.

| Stage | Pri. | Look at | OK? |
|---|---|---|---|
| 021·1–5 | B | Accepted by hand on 2026-12-20; only a second look | |
| 022·1 One Full Row | B | Is it clear after two or three deaths where the safe strip is, and that it does not last? | |
| 022·2 The Wrong One | **A** | The cage has no way out but Restart (owner's decision): still right after playing it? | |
| 022·3 Mind the Gap | B | Can the gaps be read in time on a small screen? | |
| 022·4 Left Is Right | **A** | Swapped legs, then the button that comes up behind: fun or only confusing? | |
| 022·5 Under the Plank | **A** | 36 s per try, 0.3 s margin in the last corridor, restart from corridor 1 | |
| 023·1 Steady, Steady, Burst | B | Is the last bullet after the silence a good joke? | |
| 023·2 Dig It Yourself | B | Is it clear that the bullets open the way? | |
| 023·3 Wrong Way Round | B | The gaps that step on: fair on touch? | |
| 023·4 The Decoy | **A** | The missile that gets faster: tense or too much? | |
| 023·5 Three Buttons Up | **A** | Two missiles on the way up | |
| 024·1 Heads Down | **A** | First stage where Nib jumps by himself: is that understood without a hint? | |
| 024·2 Five Higher | B | Reading the height of the next bounce | |
| 024·3 Lower, Lower | **A** | Strictest timing of the batch: a press two frames early fails | |
| 024·4 Every Second and a Quarter | **A** | The ceiling that gets faster | |
| 024·5 Twelve Cells | **A** | The most deaths expected (10–24); the Jump button works again only here | |
| 025·1 Mirror Image | B | Are the fake steps found without help? | |
| 025·2 Four Towers | B | 34 s; is a late death too expensive? | |
| 025·3 The Pit Below | **A** | The pit that is always under Nib | |
| 025·4 The Door Comes to You | B | Is the way back understood? | |
| 025·5 No Floor | **A** | Two saws; the last stage of the batch | |

## Only a hand can answer

- Thumb reach, a jump while a direction is held, a short tap against a long one.
- Whether bombs, bullets and missiles stand out at 720 p.
- Whether a death feels like the player's own mistake.
