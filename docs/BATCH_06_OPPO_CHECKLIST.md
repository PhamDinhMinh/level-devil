# Batch 06 on the OPPO: hand-play checklist (Level 026–027)

**The Vietnamese list for Level 021–027 replaces this one: [MANUAL_QA_L021_L027.md](MANUAL_QA_L021_L027.md).**

For the owner. The bot has cleared all ten stages, but that does not show how hard they feel. Design notes:
[BATCH_06_DESIGN_GATE_REPORT.md](BATCH_06_DESIGN_GATE_REPORT.md).

## How to open a stage

`ANDROID_SERIAL=<phone> python3 -I tools/android/qa_app.py open LEVEL [STAGE]` opens it in the QA app
(`dev.internal.leveldevil2.qa`). The main app and its save are not touched.

Mark each stage **OK / too easy / too hard / unfair / bug**. Priority **A** needs the owner's judgement, **B** is a normal play.

| Stage | Pri. | Look at | OK? |
|---|---|---|---|
| 026·1 The Ceiling Has Holes | **A** | First upside-down room: does it feel like reference L26? Are the HUD and the buttons in their usual places? | |
| 026·2 The Closed Row Is Open | B | Is it found that the closed row opens for whoever goes up to it? | |
| 026·3 Upstairs, Downstairs | **A** | Four saws on the stairs in a row, then the one that grows: too much without a rest? | |
| 026·4 In No Hurry | **A** | 34 s at a quarter of the speed: tense or boring after the fifth death? | |
| 026·5 Stepping Stones | B | Is it clear that the square is the way on, and when to wait for the second one? | |
| 027·1 Two Sets of Teeth | B | Can the rhythm be learned from the picture alone? | |
| 027·2 Fast, Slow | **A** | The fast beat (605 pt/s) on touch: can he still be stopped at an edge? | |
| 027·3 Every Other Floor | B | The cell with teeth: a good joke or unfair? | |
| 027·4 Pits and Pillars | **A** | The change of roles, with no warning before the teeth come up | |
| 027·5 Left Is Right | **A** | The hardest stage so far (10–30 deaths expected). Is the trembling visible enough on the phone? | |

## Only a hand can answer

- Whether the trembling (2.5–3 pt, 0.15 s) can be seen at 720 p, and whether it tires the eyes over a whole level.
- Thumb reach and a short tap during the fast beat.
