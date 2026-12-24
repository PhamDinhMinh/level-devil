# Batch 13 handoff: Level 043 (draft, built in one go)

## State 2026-12-24 (read this first)

- **043 "Soft Landing": 5 / 5 stages.** The owner played the reference, Claude recorded, measured, designed and built without a stop at the design gate (one agent per stage).
- The owner's remark after playing the reference: "quite easy, see how you can make it harder". So ours goes further from it than usual.
- Checks: full regression with Levels 1–46 (`python3 -I tools/qa_scope.py batch`, 2026-12-24, home Mac): PASS 951, FAIL 0, SKIP 1 (`13_soak`, left out by default). Validator: 46 levels, 222 stages, 0 errors, 0 warnings. `build_batch01.py 1-46 --check` is clean.
- On the OPPO (QA app, 2026-12-24): bot run of 043, 5 / 5 stages with 0 deaths, 58.5–59.8 fps on average. The six save files were unchanged by the install. Pictures: `~/qaplay-runs/batch13_15_bot_20261224/` (home Mac only).
- **Nobody has played it by hand.** All numbers are bot play at fixed 60 fps.
- Branch `feat/world-02-batch-07`. Push and merge only on the owner's word.

## What the level asks

Nib hardly weighs anything ([measured](research/batch13_l43_measured.md)). He sinks slowly, steers at once and glides on after the button is let go. The rooms are taller than the screen.

| Stage | What it is | What is ours (harder) |
|---|---|---|
| 043·1 The Way Down | a funnel, a slab whose gap wanders, springs that slide after him | the gap has to be called and caught; every ledge holds one landing; the door goes up, and the spring that killed him in the reference is the only way to it |
| 043·2 The Rhythm Section | rows of sliding saws; out at the bottom, in at the top, the second time with large saws | every row breaks its beat once, each in another way; the door is part of a fifth row |
| 043·3 The Hunter | a column of discs that comes for him, a spring that appears when it is needed | the disc that stays behind hunts: it looks for his height and shoots; from the second shot on there are two |
| 043·4 The Zigzag | a corridor as steep as his own fall, then seven doors of which one is real | no side left to lean on; the shaft and the pocket change parts; the doors change places under his feet |
| 043·5 Second Thoughts | he rises instead of sinking, and the picture leaves without him | gravity turns over just before the door, and he goes back through the same room with its teeth towards him |

R and A rules, solutions and wrong routes: [BATCH_13.md](BATCH_13.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 043·1 | the throw by the spring at the end: 2 to 12 frames to spare, the tightest place of the stage | `S1_THROW`, `S1_HIGH` |
| 043·2 | a late death costs about 20 s, because the first lap has to be flown again | `Go1` (190) first |
| 043·3 | whether he can see why each shot asks for another distance | `S3_SHOTS` (wait, speed), `S3_LOW` |
| 043·4 | whether the eye can follow the right door through five changes | `S4_SWAPS`, `S4_LAST`, `S4_ALONE`, `S4_WATCH` |
| 043·5 | 28 s without a checkpoint; the last stretch to the door, 12 frames in all | the bare floor at the door (`FloorR`) |

## Choices made without asking

- Difficulty D7. The expected deaths are estimates.
- The door changes of 043·4 are the same in every life: whoever watches gets through the first time, whoever does not can still learn them.
- 043·2: a missed door on the second lap is no death, he flies a third one with the same rules.
- 043·5: the picture drives at 245 pt/s, he rises at 255: half a second under a slab is survived, about 0.8 s is not.
- What the recording does not show is marked UNKNOWN in the "decisions" of the stage.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- Slow air and rising: `control_rule` with `phys_*` values; `stage.view_ahead`, `stage.view_drive`.
- `saw_blade` step keys `after`, `level`; `moving_exit.hop_throw`.
- New traps `saw_row`, `fall_line`, `room_loop`.
- Bot commands for steering in the air (`glide`, `down`, `up`, `launched`). Suite 54 (movement, s2, s3, s5).

## Still to do

1. The owner's hand play (table above).
2. Merge to `main` on the owner's word.

Cards: Pencil board 81 (`fUYLq`, level frame `Rxqhm`) in `design/level-devil-030-060.pen`, and as pictures in `design/review/batch09/l043` (the folder number comes from the level number).
Captures of the reference: `~/qaplay-runs/batch13/`, home Mac only (`MacBook-Pro-cua-MAC-2`), never in git.

## Owner's hand play (2026-12-24, evening, OPPO, home Mac)

- 043·1: the owner could not see how it is done and asked for a demonstration. On their word the gap in the middle now stands open for 1.8 s (was 1.3) and shuts in 0.7 s (was 0.5).
  After that they still asked for the bot to clear it. Next candidate if they come back to it: the throw by the last spring.
