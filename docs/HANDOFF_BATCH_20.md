# Batch 20 handoff: Level 049 "Déjà Vu" (draft, built in one go)

## State 2026-12-25 (read this first)

- **049 "Déjà Vu": 5 / 5 stages, our own design** (no reference: the reference game ends at its Level 46). Designed in
  [batch17_l049_design.md](research/batch17_l049_design.md) (the proposal the owner approved on 2026-12-25, with a "Built" section at its end
  that lists every change made while building), built the same day without a stop at the design gate (owner's rule from Level 033).
- The level's idea: **the room remembers his last life.** After his first death in a stage a transparent Nib replays that life, and each stage
  decides what the ghost is: it kills on touch (·1), it comes back the wrong way (·2), it presses what he pressed (·3), it draws the hunters (·4),
  it holds the door shut (·5). Restart forgets the ghosts, a death does not; nothing is ever saved.
- Checks (this worktree, office Mac, 2026-12-25): suite 61 (s1–s5) 29 / 29; content suites 18, 19, 22, 27 for Level 049 green; the full
  regression `python3 -I tools/qa_scope.py batch`: see the commit message (PASS / FAIL counts). Validator: 0 errors, 0 warnings for 049.
- **Not on the OPPO yet, nobody has played it by hand.** All numbers are bot play at fixed 60 fps. The coordinator does the device run.
- Worktree branch of this build; merged into `feat/world-02-batch-07` by the coordinator. Push and merge to `main` only on the owner's word.

## What the level asks

| Stage | Name | Tier | The ghost is … | Two ways at the important place |
|---|---|---|---|---|
| 049·1 | Right Behind You | D6 | deadly, 0.5 s behind him on his last path | the floor (beat teeth, a strip that opens before the door) or the ledge (two pieces that go 0.3 s after his feet) |
| 049·2 | Rewind | D6 | deadly, replayed backwards from the death to the spawn | the ledge (a running jump off its end over landing teeth) or the floor (beat teeth); the hole in the ledge changes lane |
| 049·3 | Burnt Bridges | D6 | harmless, presses every switch he pressed at double speed: his old lane's one-shot gates are spent | the lower or the upper lane, four gates, a hole with a ladder between the lanes |
| 049·4 | Not You | D6 | harmless, and the three slabs hunt it instead of him until it is gone | call slab B or slab C down as the step over the wall; wait for the ghost's end moving, or still where it never was |
| 049·5 | Family Reunion | D7 | two: the last life forwards, the one before backwards; the door is shut while any is in the room | three lanes 144 apart (floor with the pit and beat teeth, middle with a vanishing piece, top with a strip); the door opens 0.3 s after the longer ghost |

Rules (O rows), solutions, wrong routes, bot times and windows: [BATCH_20.md](BATCH_20.md). Pictures: `design/review/batch10/l049/`.
Pencil: `design/specs/l049.pencil.js` is ready for a new frame in `design/level-devil-030-060.pen` (the owner saves; not done in this build).

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 049·1 | whether the ghost reads as "me, last time" at once; whether waiting for the beat teeth where he waited last life is found to be the trap; standing at the spawn 0.5 s dies from life 2 on (owner question 2 of the proposal) | `lag` of `Ghost` (0.5 s), `beat` period 0.6 s |
| 049·2 | the jump off the ledge's end: about 10 f of take-off band over four teeth that bite 24 pt further; a run off the end lands on their last tooth | the teeth count (`landing_teeth`), its `overhang` |
| 049·3 | whether "it presses my switches" is understood from a shut gate; a gate that closes on him crushes (the proposal said push) | `gate()` 2.0 s open time, `crush` |
| 049·4 | the fall of a slab: 0.56 s until it reaches his head (a human steps aside after seeing it start); the stop of 0.25 s; whether "they are after the ghost, not me" is found | `fall_gravity` 1600, `still_time` 0.25, `follow_speed` 220 |
| 049·5 | the shut door (drawn darker) and the wait for the longer ghost: funny or long; whether three lanes give enough room to keep clear of two ghosts | `open_delay`, `max_time` 30 s |
| all | the ghost's look on the phone: alpha 0.45 over Sunset Mint terrain, never taken for the live Nib (the one the camera and the buttons follow) | `alpha` of `ghost` |

## Choices made without asking (also in each stage's `decisions`)

- The proposal's "proposal" answers were taken (one look for every ghost, no tint; a death keeps the ghost, Restart forgets it; the spawn stand
  of 0.5 s dies in ·1, ·2, ·5; a slab that lands on the ghost shatters; the 30 s cap of ·5). 049·2 is named "Rewind" (the proposal's "The Way
  Back" is Level 030).
- Stairs: the proposal's 48-step stairs on the lane blocked the lane. Every stage has its stairs in the left corner (three solid steps climbed
  leftwards, 96 wide, with a one-way bridge from the top step onto the ledge), the spawn at x 380, and the lane under them open.
- 049·3: the hole of the ledge sits between the second upper switch and its gate (the proposal put the switch inside the hole); the upper gates
  rise into a roof (nothing can sink into a 48 pt ledge with a lane under it); a gate that closes on him **crushes**; a ladder of three one-way
  rungs under the hole lets a spent lower lane out (the proposal left that life to the pit or Restart, but between two shut gates neither can be
  reached).
- 049·4: the slabs **fall under gravity** (288 pt in 0.6 s, the head after 0.56 s) instead of a 0.4 s linear drop: with 0.4 s a human who sees
  the fall start cannot step out (react 0.25 s + move 0.2 s). A slab also waits while another one is still falling over the spot.
- 049·5: the three lanes are one-way lines 12 pt thick (48 pt ledges left only 96 pt of head room under them: a jump there bumps); ledge 2 is
  reached over two one-way rungs; its strip is a `hidden_platform` with a look-ahead zone (a `collapsing_floor` piece would not look like a line).
  The proposal's landing teeth under the top lane's end were dropped: a run off a 288 pt edge lands 145 pt out (the fall cap), where the door
  stands, so nothing there could tell a drop from a jump. 049·2 keeps its landing teeth (a 192 pt edge): they bite 24 pt past both ends and are up
  the instant he lands.
- 049·1 is declared D6 (the proposal: D5): the estimator gives D5, the level's curve wants D6; the D6 window floor (5 f) holds.
- A ghost that killed shows its cause by turning solid (alpha 0.9) for the death; the slab that lands plays "land", the one that shatters
  "creak".

## Engine added (all off by default, [catalogue](TRAP_CATALOG.md))

- `core/stage/life_recorder.gd` (LifeRecorder; made by `Stage._ready` only when a `ghost` trap is in the stage; `Stage.restart` forgets it),
  `core/traps/ghost_body.gd` (the ghost's body on the player layer for pressing), `traps/ghost.gd`, `traps/hunting_slab.gd`.
- `core/traps/trigger_zone.gd`: a pressing GhostBody fires a zone as a Nib would (the signal carries `null` for the player).
- `interactables/exit_door.gd`: `shut_while` + `open_delay`; the door reads the Nibs of its own Stage (a stage being freed no longer confuses it).
- `core/validation/solution_bot.gd`: `ghost_gone`, `fired NAME[,NAME]`. `tools/levels/build_batch01.py`: the same grammar; a wrong route may
  end in `"after"` (played in the life after a naive death; suite 19 runs the naive death first, no Restart).
- `core/validation/difficulty_estimator.gd`: a trap with `reads_a_stop()` counts as a player-reading trigger, one with `pursues()` as a pursuer.
- `core/traps/trap_catalog.gd`: `ghost`, `hunting_slab`. Suite 61 (s1–s5).

## Still to do

1. The OPPO bot run and the owner's hand play (table above). The ghost's readability on the phone is the first thing to look at.
2. Pencil: run `design/specs/l049.pencil.js` into a new frame (board 85 or the Batch 17 board the coordinator opens); the owner saves.
3. The owner's two proposal questions that build cannot settle: lag 0.5 s against 0.35 s in ·1; 049·4 shatter (built) against lie.
