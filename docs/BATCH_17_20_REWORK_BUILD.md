# Rework of Level 046–049: build brief

Approved by the owner on 2026-12-25 after playing the four trial stages on the OPPO ("à vậy oke tôi duyệt 4 màn này"). The ideas are in
[BATCH_17_20_REWORK_PROPOSAL.md](BATCH_17_20_REWORK_PROPOSAL.md) (Vietnamese); this file says how they are built. The first versions of 046–049
(quicksand, wind, mirage pieces, the obedient ghost) were not accepted: "no surprise at all, too easy, 46 and 47 the most boring".

## 1. What the trial taught

- The owner cleared the four trial stages with **32 deaths in 245 s**, about 8 a stage, and approved them. The rejected versions had 1 to 4 a stage.
- Aim: 6–12 deaths by hand in stages 1–4, 12–20 in stage 5. A bot cannot measure this; do not claim it as measured.
- What worked: a thing everybody trusts (door, sun, stage clear, his own death) turns out to be something else; it then goes on answering him.

## 2. Rules for every stage

1. At least **five reversals**, each caused by what he does, each turning over what the one before taught. One comes when he believes he has won.
2. Holding right dies within 3 s. Nothing shows before it moves. Restart and death put everything back (049: bodies and ghosts stay until Restart).
3. Readable: he understands why he died. Every deadly thing is seen moving at least 0.25 s before it reaches him, except the first trick of a stage.
4. At least two ways at the important place. No softlock: a life that cannot be won ends by itself or can be ended by walking into a danger.
5. A pit, a shaft or a trap piece that can be seen through or under a falling tile is a giveaway (found in the trial of 048·1). Look at rest pictures.
6. Existing engine and look: P-S2 physics, 48 pt module, `SunsetMint`, official Nib sprite, switches 24 × 12, new art only in the palette used by the trial traps.
7. Each stage is tested by a **driver** (a player who watches and answers, `tests/suites/test_62_prototype.gd`) and by a fixed `solution` route; plus tests for its
   surprises, its second way, its reset after a death and its Restart.

## 3. The twenty stages

Trial stages keep their trap, geometry and numbers unless marked. Everything below is a starting point: tune with the driver.

### 046 "Something Down There" (`sand_worm`)
1. **Bait** = trial stage 1, unchanged.
2. **Free Ride.** A pit of teeth far too wide, the worm swims in it with its back out: a ferry. It comes when he lands on the bank. Standing still on it 0.6 s: it dives. Walking
   towards its head: it goes faster. A jump on its back: it stops and shakes him off. Just before the far bank it turns round. The way on: run back to its tail as it turns, or jump off
   at the moment it slows. At the far door the ground he lands on is its other end.
3. **Two Mouths.** A second worm follows the first. Called to one spot they crash and lie still for 2 s: the heads are steps to a ledge 96 up. The third time they do not crash, one waits. The door on
   the ledge is the lure of the second one unless it is asleep.
4. **Swallowed.** It eats the door in front of him. Teeth still kill from the side; from above, into the open mouth, he is swallowed: a second screen (`Stage.view_lock`), the
   belly, pink walls that close in with each gulp, things it has eaten (the door, a boulder, a stone Nib). The door is swallowed deeper once; entering it is the end.
5. **The Floor Wakes.** Plain stone floor, no sand anywhere. The whole floor is its back: it rises, tilts, carries him up to spikes, dives, and comes round. The door is on its head. All earlier rules again.

### 047 "Nice Weather" (`falling_sun`, clouds, hills)
1. **Nice Weather** = trial stage 2, unchanged.
2. **Cloud Nine.** A pit too wide. The painted clouds can be stood on. A cloud rains itself away under him. The one he left follows and strikes where he stands still. The wall before the door has
   to be struck. A last cloud on the way is only painted; it looks the same, it is the one that does not drift.
3. **Sundown.** His x is the time of day: right = later. Bridge by day, door by night, teeth asleep by day. Pushing against a wall makes the time go on while he stands. At the door the sun comes up again.
4. **Change of Scenery.** Half-way the picture and the ground change places: hills become ground and run like waves, the floor becomes paint. They change back when he has got used to it, and once more in the air.
5. **Catch the Sun.** There is no door. It is in the sun. Everything from stages 1–4 hunts him or helps him; he has to bring it down, lead it, and get in while it is stuck.

### 048 "Seeing Things" (`false_clear`, `mirage_pool`)
1. **Stage Clear!** = trial stage 3; the false next stage copies the real 048·2, so that nobody trusts the ground there.
2. **The One Below.** He is the reflection. Teeth seen in the water kill, teeth on the bank do not; the picture above walks through things. In the middle the two change over, once more before the door.
3. **Still Waters.** The pool shows what is really there, as in the old 048·3, but the stage answers: a stone he has used is a lie from then on. Last trick: the water before the door is not there; he has to step in.
4. **Pick a Door.** Five doors. Each he comes to becomes a danger of another kind. The real one is always behind his back and stays only when he backs into it (or lets it come to him).
5. **The End.** He walks into a door, the screen shows THE END. The letters fall into the room: steps, a roller (the D), a tooth (the N). The door is in a letter. Then "THE END?" once more. The text must be our own.

### 049 "Déjà Vu" (`ghost`, `stone_lives`, `LifeRecorder`)
1. **Right Behind You.** The ghost of his last life follows his old way and helps: it sets off the traps he died of. Where he died it does not vanish; it turns round and comes for him.
2. **Stepping Stones** = trial stage 4, unchanged.
3. **Burnt Bridges.** It presses every switch he pressed, and he needs that (two switches at once). Then it goes one step further than he did and presses the bad one.
4. **Not You.** Slabs hunt the ghost, not him. Then it leaves its old way and comes to stand beside him. He has to use that: a slab where he wants it.
5. **Family Reunion.** All his lives of this stage are there. The last ghost goes through the door first and takes it along; another one has to hold it open.

## 4. Tooling

- 049·2 needs deaths. The spec key `"lives"` (a list of routes: each but the last ends in a death) stands beside `solution`; suite 19, the soak, the validator and the device `play` play the lives
  in order. Owned by the 049 work; no other level uses it.
- `false_clear` and 046·4 share the second screen: `room_width` 2592 and `Stage.view_lock`.

## 5. Who writes what

Each level is built in its own worktree: its spec (`tools/levels/batch17..20/l04N.py`, rewritten), scenes, data, QA, suites (58, 59, 60, 61 are replaced), cards, batch document and handoff.
Shared files (`trap_catalog.gd`, `difficulty_estimator.gd`, `solution_bot.gd`, `build_batch01.py`, `docs/TRAP_CATALOG.md`, `player.gd`, `stage.gd`) get additions only. The coordinator merges, takes out Level
051 and the traps no level uses any more, runs the full regression, and puts it on the OPPO.
