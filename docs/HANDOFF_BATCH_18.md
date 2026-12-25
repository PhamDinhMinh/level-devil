# Batch 18 handoff: Level 047 "Dust Devil" (our own design; draft, built in one go)

## State 2026-12-25 (read this first)

- **047 "Dust Devil": 5 / 5 stages**, our own design (no reference: the original game ends at its Level 46). Proposed in
  [research/batch17_l047_design.md](research/batch17_l047_design.md), approved by the owner on 2026-12-25 with the other three levels of Batch 17
  ([BATCH_17_DESIGN_GATE_REPORT.md](BATCH_17_DESIGN_GATE_REPORT.md)), built the same day without a stop at the design gate (owner's rule from Level 033).
- Checks in the build worktree: suites 18, 19, 22, 27 for Level 047 and the new suite 59 (five files): 62 pass, 0 fail (`tests/output/l47_final.json`);
  the full fixed regression `python3 -I tools/qa_scope.py batch` (2026-12-25, office Mac, Levels 1–45, 047, 050): PASS 977, FAIL 0, SKIP 1
  (`13_soak`, left out by default), 978 tests, 34706 checks, no SCRIPT ERROR. Validator: 0 errors, 0 warnings for 047
  (`EXIT_UNREACHABLE` as info, bot-verified, for 047·3, ·4, ·5: the wind is outside the static jump model). `build_batch01.py --check` clean.
- **Not on the OPPO yet, nobody has played it by hand.** All numbers are bot play at fixed 60 fps. The coordinator installs and runs the device bot.
- Branch: the Batch 17 worktree branch, to be merged into `feat/world-02-batch-07` by the coordinator. Push and merge only on the owner's word.
- Numbering: 046 Sinking Feeling · **047 Dust Devil** · 048 Seeing Things · 049 Déjà Vu · 050 All the Way Up (the climb, built as 046). Spec
  `tools/levels/batch18/l047.py`, review pictures `design/review/batch10/l047/`, card data `design/specs/l047.*` (Pencil frame still to be drawn: the owner's
  file).

## What the level asks

Air is the only thing in this level that moves by itself, and it is honest in a mean way: never seen before it blows, shown exactly once it does
(grains: what has grains blows, what has none is still, their way is the wind's way). Nib's jumps are no longer his own length (+145 with a wind of 90, 39
from a stand, a slide of 36 pt/s when he holds nothing), the places where he can stand still are decided by the walls (a wall casts still air for twice its
height downwind, as high as itself), and in the fourth stage what he does with his hands decides where the wind goes next.

| Stage | What is new | The two ways at the important place |
|---|---|---|
| 047·1 Tailwind (D6) | one steady wind from frame 0, three jump lengths that are not his, the first lee | the wall: a jump up its face from the step, or the same holding Right; pit D: a short jump (a run reaches the slit) |
| 047·2 Hold On (D6) | three identical ledge edges start three gusts of 1 s: against him, with him, with him for half a second; a fourth gust on the ground rolls a ball | each edge: wait it out / ride it; or the low way down the shaft, waiting in the stone's lee while the ball comes |
| 047·3 Hot Air (D7) | columns of the same grains: one lifts, one presses down (a slam onto two teeth), one breathes 1.5 s up / 1.0 s down once he has entered it | under the downdraft (two teeth, ≈ 13 f) or over its head from the high ledge; the breathing column entered at the start of an up-phase |
| 047·4 Don't Stop (D7) | the wind turns round whenever his hands leave Left and Right for 0.3 s; the lee changes sides; a ball rests against the wall in the lee | never stop (the wind never turns), or two stops on the step (it turns and turns back) |
| 047·5 Dust to Dust (D7, spike) | a room half as wide again, a tailwind, two walls of dust released by his place: inside them the wind is against him and the picture is hidden; a column lifts him to the door | the 144 with the wind (9 f) or the dip; the pit before the first front / after it / from the lee; the column before the second front or after it |

Rules, solutions, wrong routes and the measured numbers: [BATCH_18.md](BATCH_18.md) and the proposal's §6.

## For the owner's hand play: the places to feel first

| Stage | What to judge | If it is wrong |
|---|---|---|
| 047·1 | the slide of 36 pt/s when he lets go (owner's question 4); whether the jump up the wall's face is found; pit D's short jump | `ground_share` (0.4), the island's width (72) |
| 047·2 | "wait, either, never wait" at three identical edges; the low way's stone and ball | gust lengths (1.0 / 1.0 / 0.5 s), `Gust4` 1.4 s |
| 047·3 | reading the breath of the last column (1.5 up, 1.0 down) from the second ledge; the slam of the downdraft | `cycle_up` / `cycle_down`, `fall_max` 2000 |
| 047·4 | whether 0.3 s of still hands is found as the lever; whether a change of direction ever turns it by accident (it should not: 1–3 frames of release do nothing) | `turn_on_still` (0.3 → 0.4) |
| 047·5 | 1.2 s of dust: readable or only blind; the lee of the wall as the shelter; the column with the still air over it | fronts `speed` 150 / `width` 180, `blind` |
| all | the grains on the phone: two densities (90 / 150), up- and down-grains, none in a lee; the dust band covers the teeth completely | `Wind.INK`, `grain_count`, `SandFront.DUST` |

## Choices made without asking (beside the proposal's own)

- The wind takes hold of Nib with his first press of a life (before it he stands on the spawn point, as every respawn leaves him).
- The turn rule of 047·4 reads his hands, not his feet: 0.3 s without Left or Right, standing or in a jump on the spot.
- A 96 tooth row cannot be jumped in still air (96 + 24 − 6 > 105): every tooth row he has to jump is 48 wide.
- 047·2 has a stone on the ground (not in the proposal): the fourth gust's lee is in front of it, the ball stops against it, the hop over the ball is
  from the stone's top. The head-on hop of the proposal measured 4 frames.
- 047·5's fronts are 150 pt/s and 180 wide (same 1.2 s), and the steady wind ends at the column. The naive run (hold Right) ends alive and stuck in the
  dip: `naive_dies` is false there.
- No wind loop sound: the audio kit has no loop. A started gust plays the trap cue with its first grains; a wind from frame 0 is silent.
- Expected deaths (8–16 / 10–20 / 12–24 / 12–28 / 20–40) are the designer's estimates; the owner's hands decide.

## Open points

1. The owner's hand play of all five stages (above).
2. The OPPO: fps with the grains (a few hundred rects redrawn only while a wind blows) and the dust band; the look of the grains and the dust on the phone.
3. Pencil: the cards of 047 into a new frame of `design/level-devil-030-060.pen` from `design/specs/l047.pencil.js` (with the Batch 17 redraw of 050).
4. A wind loop sound (backlog), if the owner wants one.
5. The three defects of the project check of 2026-12-25 (044·5, 045·2, 050·5) are untouched.

## Where things are

Spec `tools/levels/batch18/l047.py` · scenes `scenes/stages/l047/` · engine `traps/wind.gd`, `traps/sand_front.gd`, `traps/bouncing_ball.gd`
(`shown_at_start`, `wind_push`), `player/player.gd` (`set_wind`, `set_wind_band`, `move_axis`, `_wind_fall`) · catalogue `core/traps/trap_catalog.gd`,
`docs/TRAP_CATALOG.md` · estimator `core/validation/difficulty_estimator.gd` (a column counts as a control change, a front as a pursuer) · bot
`core/validation/solution_bot.gd` and `tools/levels/build_batch01.py` (`still N`) · tests `tests/suites/test_59_batch18_s1.gd` … `_s5.gd` · pictures
`design/review/batch10/l047/` · card data `design/specs/l047.json`, `l047.pencil.js`.
