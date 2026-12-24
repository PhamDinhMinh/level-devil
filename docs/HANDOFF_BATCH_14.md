# Batch 14 handoff: Level 044 (draft, built in one go)

## State 2026-12-24 (read this first)

- **044 "Insert Coin": 5 / 5 stages.** The owner played the reference, Claude recorded, measured, designed and built without a stop at the design gate (one agent per stage).
- **The owner's remark on the reference:** some stages are of the kind one learns by heart; in the brick stage, for example, let him go left or right to break them. So no stage of ours runs off a list: what comes answers what he does, and every stage has at least two ways, each played by a test.
- Checks: full regression with Levels 1–46 (`python3 -I tools/qa_scope.py batch`, 2026-12-24, home Mac): PASS 951, FAIL 0, SKIP 1 (`13_soak`, left out by default). Validator: 46 levels, 222 stages, 0 errors, 0 warnings. `build_batch01.py 1-46 --check` is clean.
- On the OPPO (QA app, 2026-12-24): bot run of 044, 5 / 5 stages with 0 deaths, 56.3–59.6 fps on average (044·5 the lowest). The first run showed bricks and saws of 044·5 in front of the floor on their way down, and a script error of the bot after 044·4 (it went on counting after the door): both repaired, the second run is clean. The six save files were unchanged by the install. Pictures: `~/qaplay-runs/batch13_15_bot_20261224/` (home Mac only).
- **Nobody has played it by hand.** All numbers are bot play at fixed 60 fps.
- Branch `feat/world-02-batch-07`. Push and merge only on the owner's word.

## What the level asks

Every stage is another old arcade machine, and Nib is a part of it ([measured](research/batch14_l44_measured.md)). The same three buttons do something else each time.

| Stage | The machine | What is ours (harder) |
|---|---|---|
| 044·1 Two Paddles | two paddles, he is the ball; the door lies on a paddle | the spot on the paddle decides his way; teeth and a saw go to where he was last; the door slips away once |
| 044·2 Centre of Attention | he runs round a ring, things fly out of the middle | small saws fly to where he is, cogs to where he will be, pairs to both sides, wheels build a wall where he stood |
| 044·3 Loud Engine | a ship; the edges of the field are joined | every push is heard by the nearest cog; the door is in the large one, which he has to lead into a small one; an edge works once |
| 044·4 One Small Step | a lander | two switches and two ways to the door; a cannon that aims at the height he is going to have |
| 044·5 Break Out | a wall of bricks, he is the ball, the door behind it | he aims, left or right half first; a brick comes down, a saw comes after him, the door runs from the hole |

R and A rules, solutions and wrong routes: [BATCH_14.md](BATCH_14.md).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 044·1 | the last hits, 8 to 13 frames in the bot run; whether aiming with the paddle is understood | `speeds` of `Ball` |
| 044·2 | whether the four kinds can be told apart in time | `gap` of `Leaders` first |
| 044·3 | the hardest one by the simulated player (about 6 lives of 100 get through) | `hunt_speed` (70), `door_speed` (62) |
| 044·4 | the ship on a phone; the cannon | `reload`, `bullet_speed` of `Gun` |
| 044·5 | whether the rule of the saw (never back the way you came) is understood | `trail` of `RowMid` 0.7 → 0.85; the bot numbers have to be found again then |

## Choices made without asking

- Difficulty D7. The expected deaths are estimates (simulated players, the owner's own deaths in the reference).
- Rock never kills the lander, as in the reference. Jump does nothing in the paddle and the ring stages, as in the reference.
- 044·5: from above the bricks hold 8 touches, so that he can roll along the wall to the door but not for ever. The bot's script there is brittle: whoever changes a size or a speed has to find new `meet` numbers.
- What the recording does not show is marked UNKNOWN in the "decisions" of the stage.

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- **`Player.ride`**: an object that moves Nib instead of the usual movement and reads the buttons itself. Rides: `pong_ride`, `ball_ride`, `rim_ride`, `ship_ride`.
- Their pieces: `pong_paddle`, `pong_saw`, `pong_door`, `brick_row`, `brick_door`, `rim_thrower`, `rim_door`, `cog_field`, `tracking_gun`.
- Bot commands `meet`, `rim`, `ship`, `hang`, `turn`. The cards show a turned Nib and a turned door. Suite 55 (ball, s1 to s5, s3_ship).
- Validator: under a ride `SPAWN_NO_GROUND` is only a note.

## Still to do

1. The owner's hand play (table above).
2. Merge to `main` on the owner's word.

Cards: Pencil board 82 (`P78ug`, level frame `MhsaE`) in `design/level-devil-030-060.pen`, and as pictures in `design/review/batch09/l044` (the folder number comes from the level number).
Captures of the reference: `~/qaplay-runs/batch13/`, home Mac only (`MacBook-Pro-cua-MAC-2`), never in git.
