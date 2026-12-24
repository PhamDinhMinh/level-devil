# Batch 15 handoff: Level 045 (draft, built in one go)

## State 2026-12-24 (read this first)

- **045 "Out of Order": 5 / 5 stages.** The owner played the reference, Claude recorded, measured, designed and built without a stop at the design gate (one agent per stage).
- Design rule from the owner's remark on Level 44: nothing to learn by heart, at least two ways at an important place.
- Checks: full regression with Levels 1–46 (`python3 -I tools/qa_scope.py batch`, 2026-12-24, home Mac): PASS 951, FAIL 0, SKIP 1 (`13_soak`, left out by default). Validator: 46 levels, 222 stages, 0 errors, 0 warnings. `build_batch01.py 1-46 --check` is clean.
- On the OPPO (QA app, 2026-12-24): bot run of 045, 5 / 5 stages with 0 deaths, 58.9–59.5 fps on average. The six save files were unchanged by the install. Pictures: `~/qaplay-runs/batch13_15_bot_20261224/` (home Mac only).
- **Nobody has played it by hand.** All numbers are bot play at fixed 60 fps.
- Branch `feat/world-02-batch-07`. Push and merge only on the owner's word.

## What the level asks

The game itself is broken ([measured](research/batch15_l45_measured.md)). It looks like the easiest room ever, and every time something else that has always been so is not so any more.

| Stage | What is broken | What is ours (harder) |
|---|---|---|
| 045·1 Stand-In | who obeys the buttons: teeth, a switch, the door | teeth nobody leads walk on by themselves; at the end the door and Nib obey together, in opposite directions; the pit grows |
| 045·2 Change Places | where things stand | his own jump makes him and the next thing in front change places; the door lets nobody in who has a danger behind his back |
| 045·3 Lights Out | the picture | dark while he moves, light and true while he stands; standing brings a wall of saws; the last picture lies |
| 045·4 Your Size | his size | left makes him tall, right makes him flat: he makes the shape himself, and the way he has to go gives him the wrong one |
| 045·5 Dropped Frames | time | every press of a button puts everything except him one second further on |

R and A rules, solutions and wrong routes: [BATCH_15.md](BATCH_15.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 045·1 | his last jump over the pit, 7 to 9 frames; about 3 s of waiting for the teeth | the widths of `EdgeL`, `EdgeR` |
| 045·2 | whether the rule "nothing behind his back" is found | the numbers of the danger pieces in the spec |
| 045·3 | how dark it is on the phone; whether standing still is found quickly | `S3_SAW` (150) |
| 045·4 | whether he sees soon enough that one step to the right makes him flat again | `S4_FALL` (170), `S4_ROWS` |
| 045·5 | whether "a press moves everything" is found; coming straight down into the door has only 7 frames, landing beside it 16 | `S5_PLACES` |

## Choices made without asking

- Difficulty D7. The expected deaths are estimates.
- Not mirrored: Nib at the left and the door at the right is the joke of all five stages.
- 045·2 and 045·3 are short (a clean run of 9 s): what costs time there is understanding, not walking.
- 045·3: hopping on the spot keeps it dark for as long as he likes. Meant so, it costs him the picture.
- What the recording does not show is marked UNKNOWN in the "decisions" of the stage.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- New traps `takeover`, `trading_places`, `placed_danger`, `dark_room`, `size_rule`, `skip_piece`.
- Bot commands `led`, `traded`, `close`. Suite 56 (s1 to s5).
- `stage.gd`: the burst of a Nib who has been turned over comes from his body, not from the ceiling.

## Still to do

1. The owner's hand play (table above).
2. Merge to `main` on the owner's word.

Cards: Pencil board 83 (`mZMhK`, level frame `PGlO5`) in `design/level-devil-030-060.pen`, and as pictures in `design/review/batch09/l045` (the folder number comes from the level number).
Captures of the reference: `~/qaplay-runs/batch13/`, home Mac only (`MacBook-Pro-cua-MAC-2`), never in git.
