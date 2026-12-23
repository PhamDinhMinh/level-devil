# Batch 06 Design Gate report: Level 026–030

> **Level 028 (2026-12-22): see §5. Its G14 was approved by the owner on 2026-12-22.** Sections 1–4 are about Level 026–027.
>
> **2026-12-22: G14 of Level 026–027 is approved by the owner** after the hand play. The owner waived a repeat of the automated OPPO round after that day's fixes. Merged to
> `main` the same day, without Level 030 ([closeout](BATCH_04_06_CLOSEOUT_REPORT.md)). Older "open" notes below are history.

2026-12-21, branch `feat/world-02-batch-06`. **G14 approved by the owner on 2026-12-22.** Tables (R/A mapping, routes, evidence):
[BATCH_06.md](BATCH_06.md). Built from the research documents only; no new recording.

## 1. Stages

Every measured trap (R) is kept, in its order. Each stage has two added traps (A).

| Stage | Name | Tier | Added (A) |
|---|---|---|---|
| 026·1 | The Ceiling Has Holes | D5 | the island between the shafts goes 0.6 s after the landing; the birthplace opens before the door |
| 026·2 | The Closed Row Is Open | D5 | the very first group of teeth follows him too; teeth on the landing place after 0.6 s |
| 026·3 | Upstairs, Downstairs | D6 | a fifth stair saw on the long floor; a tooth on the last run |
| 026·4 | In No Hurry | D6 | a second saw 0.85 s behind the first; the last saw comes back |
| 026·5 | Stepping Stones | D5 | the third pillar moves and does not come back; it leaves when he waits too long |
| 027·1 | Two Sets of Teeth | D5 | the place where he lands and the doorstep are on the clock too |
| 027·2 | Fast, Slow | D6 | teeth on the last stretch; the pier at the right edge goes down after 2 s |
| 027·3 | Every Other Floor | D5 | a safe cell grows teeth after 2.65 s; the end of the roof and the last step give way |
| 027·4 | Pits and Pillars | D6 | the second pillar is safe for one beat only; the pillar that came to help sinks after 2.2 s |
| 027·5 | Left Is Right | D7 | the third block goes down after 2.5 s; the door steps aside toward the deadly edge |

## 2. Choices the owner may want to change

**Decided by the owner on 2026-12-21:** Level 026 stays a picture turned upside down; 027·4 trembles before the teeth, as the reference; 027·5's
sign is a light trembling of the things in the room, not a shake of the screen or the phone. (Level 024's own gravity 2350 stays too, Batch 05.)

- **Level 026 is an ordinary room shown upside down**, not a room with reversed gravity. The research measured the ordinary movement mirrored
  top to bottom, so it plays the same, and Nib's physics stays untouched. The HUD and the buttons are not turned.
- **026·3:** the big saw comes in at 48 pt/s instead of ≈ 30, so that it always hangs at the same height when it is thrown.
- **026·5** is declared D5: the estimator says D3 (few traps that kill), and the declared tier may be two away at most.
- **Level 027, the trembling:** the things in the room tremble by a few points (1.5 pt in 027·4 and ·5, was 3 until the owner found it too strong and too easy to notice on 2026-12-22; 2.5 pt elsewhere); HUD and buttons stand
  still. It comes with the change, never before it (VTC). **Exception, owner 2026-12-21:** in 027·4 it starts 0.17 s before the teeth rise and
  comes again for 0.2 s after they have sunk, as measured (R27-4-2).
- **It is a sign of the game, not the Screen Shake effect** (`Stage.tremble`): it stays with Screen Shake off and with Reduced Motion on, because
  027·5 has no other sign of the swap. No sound was added.
- **027·2 changes Nib's speed (605 / 105 pt/s) and his slide** as a rule of that stage only, as measured. The common World 02 physics
  is unchanged.
- Every other UNKNOWN has a written choice in its stage's `decisions` (`tools/levels/batch06/lNNN.py`).

## 3. Checks

| Check | Result |
|---|---|
| Full regression, all levels and suites (`qa_scope.py batch`, 2026-12-21) | 598 tests: 597 pass, 0 fail, 1 skip |
| `build_batch01.py 1-27 --check` | clean; Level 001–020 unchanged |
| Bot solutions 026, 027 | 10 / 10 clear |
| Written wrong routes | none clears |
| Feasibility probe | 10 stages: no softlock, no bypass |
| Tolerance (one press 2 f late), Level 027 | 159 of 160 actions hold; the weak one is in 027·1 |
| VTC (suite 27) | pass |
| Cards | all ten looked at (`design/review/batch06/`) |

The bot hears the clock of Level 027 (command `tick`), as a player does. Its clears say nothing about how hard a stage feels.

A tell found on a card and removed: the cell of 027·4 that opens before the door had no teeth while its neighbours did.

## 4. Still owed

1. **OPPO: done (2026-12-21).** 10 / 10 cleared, 0 deaths, 58.9–59.7 fps; the upside-down picture of Level 026 is right on the real screen; the trembling
   of 027·4 and 027·5 is 1–4 px with the HUD still ([BATCH_05_OPPO_QA_REPORT.md](BATCH_05_OPPO_QA_REPORT.md)).
2. **Pencil: done (2026-12-21).** Board 73 holds the ten cards, looked at and exported to `docs/screenshots/phase-4-5/design_gate/`. G13 is **met**.
3. **Difficulty by hand:** [MANUAL_QA_L021_L027.md](MANUAL_QA_L021_L027.md) (Vietnamese; the four open decisions come first). The tiers are provisional until then.
4. **G14: approved by the owner 2026-12-22.**

## 5. Level 028 · Jet Pack (2026-12-22, G14 approved)

Built from [batch06_l28_measured.md](research/batch06_l28_measured.md) (owner's play). While Jump is held Nib is pushed up, when it is let go he falls: 1280 pt/s²
both ways, at most 300 pt/s, 183 pt/s sideways. Every measured trap (R) is kept; two traps (A) are added per stage.

| Stage | Name | Tier | Added (A) |
|---|---|---|---|
| 028·1 | Five Buttons | D5 | the ceiling grows teeth on the way back from the last button; teeth behind the door for whoever flies over it |
| 028·2 | The Column | D6 | teeth under the column's end after the second button; teeth on its right side after the fourth |
| 028·3 | There and Back | D6 | teeth on the ceiling on the way back; teeth under the slab at the last corner |
| 028·4 | One Too Many | D6 | the right block has teeth 0.9 s after he lands there; the first block steps up on the way home |
| 028·5 | The Shaft | D7 | **owner's order:** spikes on the side walls beside both rows of saws; wall teeth 0.9 s after he comes to rest between the rows |

### 5.1 Choices the owner may want to change

- **028·4:** the shell is drawn in front of the blocks it flies through, so it can always be seen. The reference hides it for up to 0.5 s.
- **028·5:** the camera keeps Nib in the middle of the screen and stops at the two ends of the shaft. HUD and buttons stand still.
- **028·5** is long: the bot needs 47 s, and no place on the way is kept after a death, as in the reference.
- **Buttons** are ours, not the reference's size: one size for the whole level, 32 along the terrain and 12 out (014·3), on floors, ceilings and walls; half
  stays out when pressed. Owner's checks of 2026-12-22: the first draft's wall buttons had a cut lower edge; a first fix made them 24 long as in 014·4, which
  put two sizes into one room and was taken back. The reference has one size too (29–31). Suite 35 checks every level from 022 on. 014·4 itself is unchanged.
- **Cannons and bullets** are those of Level 023 (cannon 48 × 48, bullet 48 × 34, blast 116 × 110). The first draft of 028·5 had fatter bullets and stretched
  cannons; seen by the owner on 2026-12-22, fixed. The corridor's gun has three cannons where the reference has two bigger ones: it still leaves no gap. In 028·4
  the shell starts 8 pt further back, inside the muzzle. Suite 35 checks the sizes in every level from 022 on.
- Every UNKNOWN of the research has a written choice in its stage's `decisions` (`tools/levels/batch06/l028.py`).

### 5.2 Engine parts (all off by default)

`ControlRule` thrust / slow, `Stage.room_top`, `TrapBase.rides_on`, `moving_block` step key `center`: [TRAP_CATALOG.md](TRAP_CATALOG.md). Bot commands `fly X Y`,
`alt Y`, `hover X Y N`.

### 5.3 Checks

| Check | Result |
|---|---|
| Full regression (`qa_scope.py batch`, 2026-12-22) | 620 tests: 619 pass, 0 fail, 1 skip |
| `build_batch01.py 1-28 --check` | clean; Level 001–027 unchanged |
| Bot solutions | 5 / 5 clear, 0 deaths |
| Written wrong routes | none clears |
| Feasibility probe | 5 stages: no softlock, no bypass. Only one standing place per stage could be probed: the rest is flown |
| Tolerance (Jump let go too long by k frames, 112 actions) | 6 frames: all hold; 12 frames: 106; 18 frames: 99. The weak ones at 12 frames are in 028·5 (5) and 028·2 (1) |
| VTC (suite 27) | pass |
| Cards | rendered locally (`design/review/batch06/l028/`) and on Pencil board 73, frame `fcTUA`, PNGs in `docs/screenshots/phase-4-5/design_gate/` |

Known difference of the Pencil cards from the game: in 028·5 the hills do not sink with the camera. (The cards of Level 023 still show bullets as discs; the exporter
draws them right since 2026-12-22.)

### 5.4 Still owed

1. **OPPO (2026-12-22):** the bot cleared 5 / 5 with 0 deaths, 59.0–59.8 fps, the tall room included. Screenshots looked at: 028·1 at rest and the first half
   of 028·5. Not looked at on the phone: 028·2–4 and the chimney. In 028·5 the three touch buttons are faint against the bright sky.
2. **Hand play by the owner: done 2026-12-22**, 028·3 skipped at the owner's request. Remarks: button sizes, bullets of 028·5 (both fixed, §5.1); a pressed
   button that stays half out is fine. After the last fix the owner said "Oke rồi", no open remark. 028·4 and 028·5 together took 4 deaths, fewer than
   expected for D6 and D7; the owner did not ask for them to be harder, so the tiers stay as they are.
3. **G14 of Level 028: approved by the owner on 2026-12-22** ("duyệt 28"). Left: the merge to `main` and the closeout, on the owner's word.

## 6. Level 029 · Small Spike (5 / 5 stages, G14 approved for now by the owner, 2026-12-22)

The owner played the reference in two sittings (S1–S3, then S4–S5) and asked for the design and the tests at once
([batch06_l29_measured.md](research/batch06_l29_measured.md)). A room with one small spike in it, and the spike is never just that.

| Stage | Name | Tier | What we added (the reference part is kept whole) |
|---|---|---|---|
| 029·1 | Three Small Spikes | D6 | one spike comes a third time, from behind, for whoever takes his time; a tooth on the doorstep |
| 029·2 | The Tip | D6 | teeth on the floor on both sides where the pyramid comes down, for a second; the wave of spikes runs on along the floor to the door |
| 029·3 | It Comes Back | D6 | teeth in the far corner for whoever rests there; the spike looks out once more just after it has sunk |
| 029·4 | Five Floors | D6 | on the second floor one small spike comes up in front of him: he has to stop with the saw on its way; under the last block one comes at him from the door |
| 029·5 | The Wall Turns | D6 | the first square jumps up when he comes, so he has to jump into it; the last line loses a piece in front of him, with Left and Right swapped |

### 6.1 Choices the owner may want to change

- **029·1:** he can jump straight onto the block when it comes up, or land beside it as the owner did; both work. The reference itself cost the owner 24 deaths.
- **029·2:** what starts the wave of spikes was seen only once. Ours starts by place, on his way down the far side, so a slow climb is not punished.
- **029·2:** the first step is 60 px high in the reference, more than a free jump there. Ours is 54 pt; a jump is 60.
- **029·2:** the room trembles by 1.5 pt while the pyramid rises (027·4–5), the reference by about 6.
- **029·3:** the moment to run is 0.4 s long (25 frames) from the place where he waits. A first idea, a gate of teeth before the door, left almost no
  time and was dropped.
- **029·4:** the drawn hole of the fourth floor is there from the start, as in the reference. In the reference its three first floors only ask him to keep running.
- **029·5:** there are two ways past the dodging square: catch it while it slides (quick, a window of a few frames), or drop past it, go round once more and
  leave the small line on its left side, as the owner did. The bot takes the second one.
- **029·5:** if he falls off the last line, Left and Right stay swapped until that life ends (not seen in the reference).
- The small spikes are ours (24 × 12), as in every level.

### 6.2 Checks

| Check | Result |
|---|---|
| Bot, headless | 5 / 5, 0 deaths: 8.9 s, 13.9 s, 9.5 s, 15.3 s, 14.8 s |
| Wrong routes | 46, all die by the trap they should |
| Soft locks, bypasses | none. The probe marks six stops on the pyramid (029·2) as stuck: its script had let go of Left. With 2 s of rest on every step and Left held again the stage clears |
| Tolerance (one action too late) | 2 frames: all hold. 6 frames: 10 / 13, 20 / 20, 6 / 8, 18 / 18, 25 / 25 |
| Found by the tests and fixed | 029·5: after a death on the last line the next life would have kept the swapped, slow controls |
| Full regression | 635 tests: 634 pass, 0 fail, 1 skip; the specs of all 29 levels match their files |
| Phone | 029·1–3: OPPO CPH1933, QA app, bot 3 / 3, 0 deaths, 58–59 frames per second. 029·4–5: bot 2 / 2, 0 deaths, 58–59 frames per second. The owner's save files unchanged |
| Cards | `design/review/batch06/l029/` and Pencil board 73, frame `o0wMQU`; PNGs in `docs/screenshots/phase-4-5/design_gate/`. On the Pencil cards of 029·1 and 029·2 the high floor hides the hills, which the renderer draws at one height; the game shows them |

### 6.3 Owner's hand play

2026-12-22, OPPO, QA app: the owner played 029·1–3, no open remark ("oke rồi"). The choices of §6.1 stay as they are.
029·4–5 the same day: fine ("oke hay rồi"), one remark: the teleport squares of 029·5 were smaller (36 × 36) than those of the levels before it. Now 40 × 40, 4 pt
over their line and 0.65 s, as in 021·4; suite 39 keeps the size. **026·5 still has 36 × 36** (approved before this remark) and keeps them (owner, 2026-12-22).

### 6.4 Gate and what is left

1. **G14 of Level 029: approved for now by the owner on 2026-12-22** ("oke tạm duyệt"): the owner may still come back with remarks before the merge.
2. Decided by the owner on 2026-12-22: the squares of 026·5 stay 36 × 36 (all others are 40 × 40).
3. The merge to `main` (04, 05, 06) and the closeout, on the owner's word.

## 7. Level 030 · The Way Back (one long stage in five parts, third draft, G14 approved for now)

Our own design; no layout is taken from a reference level. The pieces are those of Level 021–029 plus three new lies: teeth that do nothing, a flag that keeps
nothing, a step nobody can see. Spec: `tools/levels/batch06/l030.py`.

| Draft (all 2026-12-22) | What it was | The owner |
|---|---|---|
| 1 | one stage of three screens, 34 s | too easy, not surprising enough; more stages, more false traps |
| 2 | five stages, 102 s together | "looks good"; join them to one long stage |
| 3 | one stage of more than ten screens (13,824 pt), 106 s without a mistake | approved for now (2026-12-23); part 2 is too easy |
| 3, part 2 harder (this one, 2026-12-23) | the same stage, 108 s; what changed: §7.4 | accepted for now (2026-12-23) |

Each part ends the same way: the door runs away, the wall behind it opens, a real flag stands right after the wall, and the wall shuts again. A death starts at the
last real flag. The five marks at the top of the screen count the parts.

| Part | Idea | What lies to him | How it ends |
|---|---|---|---|
| 1 The Opposite | every rule is turned round once | a hole he can walk over with a hole behind it he cannot see; teeth that do nothing, then the same teeth, real; a false flag, a false door | the door jumps back; when he has followed it, it leaps over him |
| 2 No Time to Look | saws are behind him all the way, a little faster than he runs | harmless teeth under a low ceiling; a false door; a wall that makes him jump back over two saws, one second apart; teeth where he runs on afterwards | the door leaves while he is in the air over the last false floor |
| 3 Wrong Way Round | Left and Right change places without a word | a ledge that is not there; bullets that only hit him when he jumps; a false flag gives him his hands back, the door takes them again | the door jumps back, then leaps over him |
| 4 Smoke | he flies | openings that drop or rise when he comes near, one that does not; a false flag takes the smoke away | the door comes up behind him as in parts 1 and 3, but this time it bites: the way on is the wall, which opens a second later |
| 5 There and Back | the first draft, harder; its own flag where he turns round | on the way back the cannon has risen, a false door, no floor | the real door leaps over him once more; this one is the exit |

### 7.1 Choices the owner may want to change

- **The flags are not saved.** They last as long as the level is open. Leaving it, or Android closing the game in the background, starts it from part 1.
- **Part 3 does not say when Left and Right change** and when they change back.
- **Restart** (the button and the pause menu) goes back to the very start of part 1, not to the last flag.
- Tier, par (130 s) and expected deaths (50–180) are estimates, to be corrected after the hand play.

### 7.2 Checks (2026-12-23, with the change of §7.4)

| Check | Result |
|---|---|
| Full regression | 648 pass, 0 fail, 1 skip |
| Bot, headless | the whole way in one go, 0 deaths, 107.9 s |
| Take-off windows | 48 take-offs, narrowest 6 frames (part 3, on the way out past the bullets), all others 7 or more; floor 6 |
| Wrong routes | 43, each dies |
| Dead ends, bypasses | 139 probes: none |
| Phone | OPPO CPH1933, QA app with the change of §7.4 (2026-12-23): the whole way twice, 0 deaths, 59.4 and 59.3 fps; part 2 looked at on pictures |

Take-offs, wrong routes and probes are tried from the flag of their part, as a player would. The whole way is also played in one go.

Found on the way and fixed: a rolling saw was taken away at x 1500, the width of an ordinary room (now the width of the room it is in); a pillar that rises showed its
cut-off lower end (now all of a moving block is drawn); the hills in the background ended after a few screens (in a very wide room they now move almost with the screen).

### 7.3 Still owed

1. **G14 approved for now by the owner on 2026-12-23** ("tạm thời duyệt"). **One open remark: part 2 is too easy ("phần 2 quá dễ").** Changed the same day, §7.4. **Accepted for now by the owner on 2026-12-23** ("tạm vậy rồi").
2. The cards in Pencil: board 74 still shows the three cards of the first draft. They are redrawn once part 2 is changed and accepted.
3. Before World 02 is released: the map, the level card and the Level Complete screen draw five marks for every level. For Level 030 they stand for its parts, and all
   five light up only when the level is cleared.

### 7.4 Part 2 made harder (2026-12-23)

Why it was too easy, measured in the third draft:

- **The chase could be switched off.** The natural reaction to a saw coming out of the wall, turning round and jumping over it, worked at the very start. After it nothing
  was behind him any more and he could rest before every trap (15 of 64 tried variants cleared the part that way).
- The saw ran 250 pt/s, he runs 244: over the whole chase it came only about 55 pt closer.
- At the wall one jump was enough, then he could rest. From the wall to the last false floor there were almost 200 pt with nothing in them.

| Change | Pieces | What it does |
|---|---|---|
| more saws | `Later1` … `Later5` | the wall sends saws until he has reached the end of the run. Whoever keeps running sees only the first two. 192 variants of "jump back at the start, then walk": none clears any more |
| a second saw at the wall | `Second` | one second behind the first: he has to jump again right after landing, into the gap between the two rows of teeth |
| teeth after the wall | `After` | they come up where he runs on, right before the false floor: two jumps in a row |
| speed | `Chaser` and the others | 254 pt/s instead of 250 |
| the wall | `Wall` | stands 2.3 s instead of 1.5, until the second saw is gone |

Take-offs of part 2: narrowest 7 frames. At the wall the first jump may come up to 10 frames after he stopped (12 is too late); the second one then has about 7 to 17 frames,
more when the first was early. Three wrong routes are new: jump back at the start, rest after the first saw, run on when the wall is gone.
