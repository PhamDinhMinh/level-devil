# World 01 — Green Kingdom: Content Plan (Levels 001–020)

> **Status:**
> - **Batch 1 (L001–L005):** designed in Pencil, waiting for the user's Design Gate (§ Batch 1 final designs).
> - **L006–L020:** still drafts from Phase 4.0. Each batch of 5 levels is designed from full research of the matching reference levels ([REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §0), so any later concept may be changed or replaced. Batch 1 research: [BATCH_01_RESEARCH_REPORT.md](BATCH_01_RESEARCH_REPORT.md).

## How this plan is used from Phase 4.1

Workflow for every batch: Research → Analysis → Upgrade proposal → Pencil design (**user approval**) → Godot → QA (automated + phone) → Polish, commit and push.

| Batch | Our levels | Reference researched first | Phase |
|---|---|---|---|
| 1 | 001–005 (Level 001 fully redesigned; the current one is a prototype) | L1–L5, all stages | 4.1 |
| 2 | 006–010 | L6–L10 | 4.2 |
| 3 | 011–015 | L11–L15 | 4.3 |
| 4 | 016–020 | L16–L20 | 4.4 |

For each batch, this document gets a **final** section per level that replaces the draft: the reference stage it upgrades, and for each of our stages:
- what is new (layout, solution, trap chain);
- why it is more surprising and harder;
- its D tier on the curve.

Draft concepts that the research does not support are deleted, not kept for the sake of it.

Every concept uses a trap that **exists today** in [TRAP_CATALOG.md](TRAP_CATALOG.md) (or an engine feature: delay, chains, zone conditions). If the research shows a mechanic the engine lacks, the batch adds it to the trap engine before the Pencil design is approved.

Layouts are described conceptually. They are original and follow the anti-clone rules in [REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §6.

## Phase 4.1 scope (batch 1, changed by the user on 2026-12-10)

Phase 4.1 builds **25 stages**:

| Level | Work in Phase 4.1 | Stages |
|---|---|---|
| L001 | **Full redesign.** The current Level 001 is a prototype that validated the player, trap engine, schema, bot and save; it is not the shipping Level 001 | 5 new |
| L002–L005 | Designed from the batch 1 research (§ Batch 1 final designs; the Phase 4.0 drafts are deleted) | 20 |
| L006–L020 | Plan only, unchanged; not built in Phase 4.1 | — |

Rules for the Level 001 redesign:

- **New layouts, new solutions, new Pencil boards.** The prototype stages (`scenes/stages/l001/s01–s05`, boards 29–33, now marked SUPERSEDED) are kept only until the new stages replace them. They are not reused as-is.
- **Save compatibility.** The level keeps id `1`, 5 stages and its place on the map. A save that has Level 001 completed stays completed (best time and deaths kept); the phone's save must load unchanged. If stage ids change, the save stores per-level data only, so no migration is needed. This must be confirmed by a test before the old stages are removed.
- **Onboarding role.** Level 001 teaches controls, instant respawn and the core promise "the level reacts to you", at D1–D2. Under the 1:1 theme decision, Level 001 *is* The Floor Lies. It uses floor traps only, at D1–D2, and leaves reactive spikes, moving blocks, objects and control rules to L002–L005.
- **Same gates as every level:** `validate_levels` 0 errors, bot clears every stage, `naive_dies` holds where intended, device playtest against `expected_deaths`.

## Batch 1 final designs (Pencil, waiting for the Design Gate)

Designed 2026-12-10 from the batch 1 research and the user's Research Gate decisions (themes 1:1 with reference L1–L5, curve 001 D1–D2 … 005 D3–D5). They **replace** the Level 001 brief and the L002–L005 draft concepts, which are deleted. Each stage upgrades the matching reference stage in depth, surprise and fairness. No layout, coordinates, art, or full trap and solution sequence is taken from the reference.

**Status: designed, revised after the first review (official Nib, troll-first warning rule, palette C, flat Play button), waiting for the final Design Gate.** Nothing below is built in Godot until the user approves it.

Where to look:
- **Pencil** (`design/level-devil.pen`):
  - Board 37.0 holds the overview (curve and 5×5 grid).
  - Boards 37.1–41.5 hold one stage each.
- **Each stage board** shows:
  - the complete layout with a tech overlay (trigger zones, movement, intended route, hidden pieces, rule lines);
  - the trap activation chain, intended solution and common wrong moves;
  - BEFORE / TRIGGERED / AFTER;
  - the upgrade over the reference, difficulty, timing window and engine use;
  - a TROLL · TELL · MEMORY card (the first-try surprise, the warning at the trigger, the mark left for the next try).
- **Screenshots:** `design/screenshots/batch01/` holds every board at 1×, plus 42 (palette options), 43 (Compact Level Card), 44 (Nib check), 45 (trap warning rule) and 46 (Palette C final).
- **Old boards:** 29–33 (the prototype Level 001) are kept, renamed "SUPERSEDED by 37.x".
- **Rule and palette boards:** 45 (trap warning rule), 46 (Palette C · Bright Hills, final).
- **Nib:** every board uses the approved character (board 04, `Player/*` components = `art/sprites/player_sheet.png`). An early board-tool placeholder (a rounded block with no horns) was replaced on 2026-12-10; the user approved the restored Nib. Board 44 compares the placeholder with the official sprite: `44_nib_check.png`. Sprite, size, hitbox, physics and animation are unchanged. The only addition is a 1-art-px soft-cream pixel outline (#D9CBB0, light grey #9E9A93 as a quieter option), used only on dark backgrounds; Palette C needs none.

Geometry rules checked on every stage:
- Gaps of at most 4 tiles (running jump ≈ 5) and rises of at most 3 rows (apex 78 pt).
- Ceiling headroom checked.
- Windows of at least 14 f, most of them 20 f or more.
- **No change to global player physics.** The spring is a per-stage `control_rule` jump scale.

**Variety:**
- Direction across the 25 stages: right, left, climbing, descending, down shafts, and there-and-back.
- Terrain across the 25 stages: flat, ledges, bridge, shafts, tunnel, chasm, pits, platforms over a void.
- No two stages share a layout.

**Curve:** D1 D1 D2 D2 D2 | D2 D2 D3 D3 D3 | D2 D3 D3 D4 D4 | D3 D3 D3 D4 D4 | D3 D3 D4 D4 D5.
- Every step is at most one tier, including across level boundaries.
- L003 s01 steps back to D2 on purpose, as a gentle introduction to moving blocks.

### L001 — The Floor Lies · D1–D2

**Theme:** floor that reacts: dips, cracks, a sliding hole, a chase. Boards 37.1–37.5; screenshots `design/screenshots/batch01/37_*_l001_s0*.png`.

| St | Stage | D | Direction · terrain | Traps | Intended solution | Troll · tell · memory | Upgrade over the reference | Deaths | Narrowest window |
|---|---|---|---|---|---|---|---|---|---|
| s01 | **Soft Ground** (Introduce) | D1 | → left to right · flat + one step | nervous_floor · collapsing_floor | Walk right, hop the 2-tile step, and keep running across tiles 21–23 without stopping (they crack under anyone who stops). The door is on solid floor. | the harmless dip makes the floor feel safe; three tiles later the real floor gives way under anyone who stops. / cracks spread + creak, 0.9 s before the drop (enough to step off). / after the first fall the strip keeps its cracks on every retry. | Reference L1 S1 drops a plain tile just before the door with no tell, so the first death is forced. Ours keeps the floor looking innocent, but the drop warns at the moment it fires (cracks and a creak, 0.9 s) and only catches a player who stops, so a D1 first play can still be survived. After the first fall the cracks stay drawn. Layout, positions and trigger are our own. | 0–1 | 28 f |
| s02 | **Landing Lies** (Repeat) | D1 | ↗ climbing right · three rising ledges | collapsing_floor ×2 | Jump to ledge B and keep running off the landing. On the top ledge, walk rather than sprint: when the two tiles drop ahead, hop the 2-tile hole from its edge. | near the top the floor drops away ahead of Nib with no shake: a sprinter runs into the hole. / the landing cracks + creak 0.35 s; the far drop is its own tell (the hole opens in view, 2 tiles ahead). / both spots keep their cracks after they first fire. | Reference L1 S2 hides its second drop on the landing spot with no warning. Ours keeps both drops invisible until they fire but gives each its own rule: the landing cracks under you with a short warning (run on), the top floor drops ahead of you (stop and hop). The player learns that the floor reacts to them, not to a mark. | 0–2 | 20 f |
| s03 | **Moving Hole** (Disguise) | D2 | ← right to left · plateau → floor | shifting_gap · trigger_delay | Drop off the plateau and stop at the pit's right edge. Watch the hole slide, then jump the new hole and the small pit by the door. | one of two identical pits moves to where a normal jump lands. / a 0.35 s grind before it slides, then 0.6 s of visible travel. / the rail it scratched stays on every retry. | Reference L1 S3 slides a visible pit toward the player with no time to react. Ours hides which pit is alive (two identical pits), then warns as it fires: a 0.35 s grind before a 0.6 s slide to a fixed spot. The rail it scratches stays as a memory mark. The skill is stopping to watch, which S04 then turns around. | 1–2 | 20 f |
| s04 | **Don't Stop** (Invert) | D2 | → high bridge, then down · bridge over a void | collapse_wave ×2 · ceiling spikes | Run across the first half, rest on the stone pillar if you like, then run the second half without jumping. Drop down to the exit shelf. | the bridge falls behind Nib the moment he steps on it, right after S03 taught him to stop. / the first tile drops 0.4 s after the step, in view; the wave is slower than the run. / none needed: the pillar and the spiked slab are plain terrain, and the wave is the same every time. | Reference L1 S4 drops the floor and then chases from behind with no rest. Ours makes the chase readable and fair: it is slower than the run, there is one honest rest tile, and the second half adds a ceiling that turns a panic jump into the mistake. The player now chooses when to commit. | 1–3 | 42 f |
| s05 | **Last Laugh** (Combine / finale) | D2 | → up top, then ← below · two tiers | collapsing_floor · moving_exit · nervous_floor | Climb the steps and run the walkway (do not stop when it cracks). When the door hops, run back, drop through the new hole, hold left while falling, and walk into the door at tile 12. | the door hops back down behind you, and the trap you just escaped is the way to it. / the walkway cracks + creak 0.8 s; the door hop is a 0.35 s arc in view. / the walkway keeps its cracks after the first drop; the door always hops to the same spot. | Reference L1 S5 ends with a chase and a final drop. Our finale combines the level's lessons and ends on a laugh: the trap that fired behind you becomes your route, and the door's hop sends you back through it. The only danger is a readable pit, with a steering window, not a frame-tight jump. | 1–3 | 18 f |

### L002 — Reactive Hazards · D2–D3

**Theme:** spikes that react to a jump, an approach, a fall, a door. Boards 38.1–38.5; screenshots `design/screenshots/batch01/38_*_l002_s0*.png`.

| St | Stage | D | Direction · terrain | Traps | Intended solution | Troll · tell · memory | Upgrade over the reference | Deaths | Narrowest window |
|---|---|---|---|---|---|---|---|---|---|
| s01 | **Jump Bait** (Introduce) | D2 | → left to right · flat + bump | sliding_hazard (JUMP) | Bait the row: hop once anywhere in the zone, before reaching it. It slides to the end of its travel (the groove shows it after the first time). Then run up and jump it where it stopped, hop the bump, and jump the static row. | the first running jump is punished: the row slides under the landing. / the row slides in view (0.3 s), and only when jump is pressed. / a groove shows its travel from then on; the static row never gets one. | Reference L2 S1 slides spikes onto the landing point with no visible limit and keeps nothing for the next try. Ours trolls the first jump the same way, then leaves a groove that shows the full travel, so the second try is a plan (a bait hop), not another guess. The identical static row teaches that only a row that has moved gets a groove. | 1–2 | 20 f |
| s02 | **Two Minds** (Repeat) | D2 | → left to right · floor · plateau · floor | sliding_hazard ×2 (approach) | Stop as soon as row A twitches and let it come; then jump it. On the plateau, let row B run to the edge, then jump over it from the plateau down to the right floor. | two rows that look the same; the second runs to the very edge Nib takes off from. / A twitches 0.15 s and slides over 0.35 s; B slides away in view (0.6 s). / both leave grooves showing direction and range. | Reference L2 S2 gives one sprite three rules and asks for a pixel-tight takeoff. Ours keeps the surprise (two identical rows with opposite minds, no mark before they move), but row A twitches before it comes and both leave grooves for the next try, under an open sky. Difficulty comes from reacting and reading direction, never from a narrow takeoff. | 1–3 | 21 f |
| s03 | **Pick a Shaft** (Disguise) | D3 | ↓ top to bottom · high shelf · two shafts | sliding_hazard (AIRBORNE) · fake_exit | Drop into either shaft and hold toward the ledge beside it. Then go to the far door on the right: the near left door is fake. Coming from shaft L: walk right, jump the moved row, then the untouched one. | the row follows your shaft; then the closer of two identical doors is fake. / the row slides in view (0.35 s) while Nib falls 0.58 s; the fake door fades 0.2 s before its spikes. / deterministic: the same shaft rule and the same fake door on every try. | Reference L2 S3 lets you pick one of two drops, then sends the spikes to your pick. Ours keeps the choice but adds a late escape (a ledge to steer onto), so reaction counts as well as knowledge, and a second troll at the bottom: two identical doors, and the convenient one is fake. Its fade and the spikes it fires are the lesson. | 2–4 | 15 f |
| s04 | **Climb Chase** (Invert) | D3 | ↖ climbing left · four platforms + a ledge | hidden_spikes chain · falling_block | Climb without stopping until P3. Stop on P3's right part while the block shakes and lands (about 0.65 s), hop onto it, then jump to the exit ledge. | the block over P3 threatens Nib, then turns out to be the only step to the exit. / spikes sprout one platform behind (0.2 s pop); the block shakes 0.35 s before it falls. / the chase and the drop are the same every time. | Reference L2 S4 sprouts spikes behind the climber, a pure 'keep going' rhythm. Ours keeps the chase but breaks the rhythm once: the block first threatens Nib, then becomes the step to the exit. Stopping is wrong everywhere except the one place where it is required. | 2–5 | 36 f |
| s05 | **Tide** (Combine / finale) | D3 | → then ← then → · floor with two pits | fake_exit · sliding_hazard · hidden_spikes | When the door fades, run back left, jump pit B and drop into deep pit A. Let the tide pass over, climb out, run right, jump pit B (now spiked), climb the step and enter the real door on the upper ledge. | the only door is fake and releases a tide; on the way back the shallow pit has grown spikes. / the door fades 0.2 s, then the tide enters from the right at 110 pt/s (1.3 s spare to reach pit A). / the same tide and shelter every time; pit B's spikes stay up once fired. | Reference L2 S5 hides the shelter behind the start and gives no hint that it is one. Ours keeps the troll (a normal-looking door releases the tide), but both shelters sit in plain view and their depth is visible terrain, the tide is slower than the run, and there is a second beat on the way back: the shallow pit is now spiked. | 2–4 | 20 f |

### L003 — Moving Blocks · D2–D4

**Theme:** blocks that lift, push, carry, crush and become steps. Boards 39.1–39.5; screenshots `design/screenshots/batch01/39_*_l003_s0*.png`.

| St | Stage | D | Direction · terrain | Traps | Intended solution | Troll · tell · memory | Upgrade over the reference | Deaths | Narrowest window |
|---|---|---|---|---|---|---|---|---|---|
| s01 | **Lift** (Introduce) | D2 | → then ↑ · floor · high ledge | moving_block (rise · carry · crush) | Stand on the pillar and ride it up. When its top reaches the ledge (or a little before), walk or hop right onto the ledge, then go to the door. | the friendly lift keeps going, up into the slab. / the pillar shakes 0.3 s before it rises; the slab is in plain view. / it loops, so a missed step-off costs time, not a life. | Reference L3 S1 raises a pillar that pushes the player back, with no warning. Ours introduces the moving block as a friendly tool first: it shakes before it moves, it only moves with a rider, and it loops, so a miss costs time, not a life. The one danger, the crush, is in plain sight. | 0–2 | 72 f |
| s02 | **Tunnel Pusher** (Repeat) | D3 | ← right to left · low tunnel | moving_block (slide · push) | Jump the spikes, enter the tunnel and drop into the dip when the block grinds. Let it pass over, climb out and walk left to the door. (Outrunning it to the right and coming back over it also works.) | the block that locks the door wakes up and pushes Nib toward the spikes. / shake + grind, ≥ 1.3 s before it reaches the dip. / the dip is plain terrain; the push is the same every time. | Reference L3 S2 grows a pit and pushes from behind with a 60 ms takeoff. Ours warns with a shake and a grind, gives a wide shelter (a dip, not a pixel jump), and makes the push meaningful: the block was locking the door, so the threat is also the key. | 2–4 | 30 f |
| s03 | **Rail Stones** (Disguise) | D3 | → then ↑ · spike pit · four blocks | moving_block ×4 (sink · rise · slide) | Hop block to block without lingering, but feel each one: on block 3, after the shake it rises instead of sinking. Stop and ride it up and against the ledge, then walk off to the door. | four identical blocks; the one you would hop past is the lift, and the last one is a lure. / every block shakes 0.3 s, then block 3 rises (up, not down) in view. / block 3's rail stays drawn after its first ride. | Reference L3 S3 uses one block for three moves in sequence. Ours disguises four identical blocks with two behaviours and no mark: the odd one only shows itself by rising after its shake, and the lure (block 4) punishes autopilot. After the first ride, the rail it scratched stays as a memory mark. | 2–4 | 20 f |
| s04 | **Ride and Dodge** (Invert) | D4 | ← ride, then ↑ · spike floor · long ride | moving_block (carry) · falling_spikes ×2 | Board the block and walk against its motion (to its right end) as each cluster shakes, so it falls in front of you. When the block rises, jump left onto the exit ledge before it sinks. | the ride that carries you becomes the threat: after the exit lift it sinks into the spikes. / each cluster shakes 0.35 s over Nib's column; the block waits 0.6 s at the top. / drops and ride are the same on every try. | Reference L3 S4 is a passive ride across a gap. Ours makes the ride the challenge: two telegraphed drops to dodge by walking on a moving platform, then a timed exit before the platform turns into a threat. It inverts S03's 'stand still on the block'. | 3–6 | 14 f |
| s05 | **Closing Wall** (Combine / finale) | D4 | → left to right · floor · pit · platform | moving_block ×3 (push · carry · crush · rise) | Hop onto the loose block as it starts and ride it over the pit (or follow it and hop on before the wall arrives). Wait on it for the dust and the pillar, then hop to the pillar and on to the door platform. | the closing wall is what sends the bridge, and the pillar rising from the spikes is the step. / the wall moves slowly (7.3 s to the pit edge); the pillar puffs dust before it rises. / the same sequence on every try. | Reference L3 S5 closes a wall and drops a pillar on the landing with no warning. Ours makes every moving piece readable (the wall is slow, the pillar puffs dust first) and makes the threats the solution: the closing wall is what sends the bridge, and the rising pillar is the step. | 3–6 | 20 f |

### L004 — One Object, Multiple Meanings · D3–D4

**Theme:** one object (the ember): reward, bridge marker, false hint, stone marker, hazard. Boards 40.1–40.5; screenshots `design/screenshots/batch01/40_*_l004_s0*.png`.

| St | Stage | D | Direction · terrain | Traps | Intended solution | Troll · tell · memory | Upgrade over the reference | Deaths | Narrowest window |
|---|---|---|---|---|---|---|---|---|---|
| s01 | **Ember Trail** (Introduce) | D3 | ↘ descending right · three terraces · spike pit | pickup · collapsing_floor | Collect the two embers on terrace 2. From its edge take a running jump: the arc passes through both floating embers and lands on terrace 3. Collect the last one and enter the door. | the overhang under the floating embers looks like solid ground and drops when stood on. / cracks + 0.2 s shake (by design, a landing there is the mistake). / the overhang keeps its cracks after the first fall. | Reference L4 S1 lays objects as bait over a shaft: taking them is simply a mistake. Ours gives them real value (an optional count on the HUD and map, no currency), so the lure is a genuine risk-reward choice. The overhang looks solid (the troll), and skill is rewarded: one jump collects the embers without touching it. After the first fall it keeps its cracks. | 1–3 | 14 f |
| s02 | **Ember Bridge** (Repeat) | D3 | ← right to left · chasm between two cliffs | hidden_platform ×5 · pickup | Hop ember to ember without stopping: each one marks a 2-tile stone just below it. Keep ahead of the decay (one hop every 0.85 s is enough) and finish on the left cliff. | there is no visible bridge, and it decays behind you. / each stone flashes on contact and blinks before it vanishes (0.85 s per stone). / stones stay revealed after contact (keep_revealed). | Reference L4 S2 hides where its invisible bridge ends, so the player guesses and dies at the end. Ours marks every stone with an ember and decays the bridge object by object, so the player races something visible instead of guessing. | 1–3 | 18 f |
| s03 | **Don't Jump Here** (Disguise) | D3 | → left to right · stepped corridor | pickup · falling_block (JUMP) | Jump for the first raised ember. At the slab, either walk under it and skip ember 2, or bait it: jump at tiles 17–18 (inside the zone, outside the slab's column), let it fall, climb it, take the ember, and walk on to the door. | the second ember invites the same jump as the first, and the ceiling above it falls. / the slab drops 0.25 s after the press: a jump under it is the mistake, not a reflex test. / after the first fall, the slab's outline stays drawn in the ceiling. | Reference L4 S3 is a breather where a raised object says 'jump here' and the jump drops the floor; it teaches nothing the next stage uses. Ours plants a lesson that S04 reverses, hides the threat in an ordinary-looking ceiling (the troll), and keeps a full-collection route that recalls Level 002's bait idea. After it has fallen once, the slab's outline stays drawn. | 1–3 | 20 f |
| s04 | **Stones Under Embers** (Invert) | D4 | ↑ climbing · start ledge · spike floor · high exit | hidden_platform ×4 (one MOVE) · pickup | Jump to each ember: its stone is right below it (the reverse of S03). On stone 3, watch the last ember shake and the flash one hop closer. Take the short hop to the flash, not to the ember, then jump up to the exit ledge. | the ember the player has learned to trust moves its stone away at the last hop. / the stone wobbles 0.4 s, slides, and flashes at its new spot. / stones stay revealed after contact. | Reference L4 S4 hides stones under the objects, and its last stone dodges with no warning. Ours flashes each stone on contact, wobbles the last one before it moves and flashes it at its new spot, so the dodge is read, not memorised. It also reverses S03: the ember marks where to jump, until the one that lies. | 2–5 | 20 f |
| s05 | **Embers Bite** (Combine / finale) | D4 | → left to right · stepping stones over spikes | pickup (BECOME_HAZARD · DRIFT · BECOME_COLLECT) | Best: hop over the switch ember at the spawn. The others stay gold and still, and the route is a free collection. If you take it: cross each lane just after its red ember passes, reach the cure ember on stone 4, and walk to the door through gold embers. | one ember at the spawn looks like all the others and turns them all into drifting hazards. / the embers turn red with a cross, and each drifts on a fixed lane and speed. / the switch is always the spawn ember; hopping over it keeps the route a free collection. | Reference L4 S5 makes its objects deadly and sets them drifting with no sign of the change. Ours shows the change (gold → red with a cross), keeps every drift on a fixed lane and speed, and offers two ways to undo it: avoid the switch, or reach the cure. It sits one tier below the reference finale (D4, not D6). | 2–5 | 14 f |

### L005 — Control Rules · D3–D5

**Theme:** visible rule lines: reversed input, jump remap, jump strength, flips. Boards 41.1–41.5; screenshots `design/screenshots/batch01/41_*_l005_s0*.png`.

| St | Stage | D | Direction · terrain | Traps | Intended solution | Troll · tell · memory | Upgrade over the reference | Deaths | Narrowest window |
|---|---|---|---|---|---|---|---|---|---|
| s01 | **Mirror Line** (Introduce) | D3 | → left to right · flat · pit · step · void | control_rule (reverse) | Cross the line, see the cue and the swapped arrows, and use the flat to practise: press left to go right. Hop the spike pit, climb the step and jump the void to the door ledge. | one step over a line and left becomes right. / the cue appears on Nib and the touch arrows swap the moment the rule changes; eight safe tiles follow. / the line is fixed and stays drawn. | Reference L5 S1 reverses the controls from the first frame, so the first death comes before the rule is visible. Ours shows the rule before it can kill: a drawn line, a cue on Nib, swapped touch arrows, and eight tiles of safe floor before the first hazard. | 1–3 | 20 f |
| s02 | **Off-beat** (Repeat) | D3 | ← right to left, descending · five platforms | control_rule (reverse → normal) | Keep the reversed rhythm down the first three gaps. On the long platform pass the green line, switch back to normal input, run to the very edge and take the longer jump. | the learned rhythm breaks on the last beat, and the controls flip back just before it. / the line and the cue change on contact. / the same line and the same gap on every try. | Reference L5 S2 sets a rhythm under reversed controls that can be learned by repetition. Ours breaks it with one late beat and a visible switch back to normal just before it, so the player must read the cue under pressure, not just repeat. | 2–4 | 14 f |
| s03 | **Jump Switch** (Disguise) | D4 | → left to right · flat · four spike rows | control_rule (jump remap) · sliding_hazard ×3 | Press jump in front of each row and watch which ones sink: rows 1–3 do, row 4 does not. Walk across the sunk rows. Cross the green line (the cue goes away), then jump over row 4. | four unmarked rows; the last one ignores the button. / each press twitches rows 1–3 in view; row 4 stays still. / grooves appear under rows 1–3 after the first press. | Reference L5 S3 makes the jump button move the spikes, the best idea of the batch, but hides an extra set with no tell. Ours keeps all four rows unmarked (the troll), shows the link from the first press (rows 1–3 twitch and leave grooves, the memory language of Level 002; row 4 never does), and gives the jump back at a visible line. | 2–5 | 20 f |
| s04 | **Spring Legs** (Invert) | D4 | → over a wall, then up · wall · spiked corridor · high exit | control_rule (jump strength ×3) | Take the gold line and spring onto the wall. Walk over the green line, drop into the corridor and hop its pits with normal jumps. After the last gold line, walk out from under the spikes before springing up to the exit. | the last gold line sits under the spiked ceiling, so the springing habit kills. / crossing a line changes the cue on Nib (×1.5 / ×1). / the lines are fixed and drawn. | Reference L5 S4 gives one fixed super jump and a spiked ceiling. Ours makes jump strength a state the player switches at visible lines, needed in one place and deadly in another, and ends with a gold line placed under the spikes, so the habit becomes the trap. The player chooses where each jump goes. | 2–5 | 20 f |
| s05 | **Flip Lines** (Combine / finale) | D5 | → left to right · platforms over a void | control_rule (toggle lines · flip velocity) | Read each line before you reach it and switch hands as you cross: reversed after F1, normal after F2, reversed after F3 (walk under the spikes). Jump the last pit toward the door; at F4, mid-air, press the new direction to keep drifting right. | the last flip line is in mid-air over the final pit. / each line flips the cue and the arrows on contact; every line is drawn in advance. / the same lines on every try; nothing random. | Reference L5 S5 flips the direction at invisible lines that only fire sometimes. Ours makes every flip deterministic and visible (a drawn line, a cue on Nib, swapped arrows), so the challenge is reaction and planning, not guessing. Even the finale's mid-air line is shown in advance. | 3–8 | 15 f |

### Trap warning rule: troll first, fair second (adopted 2026-12-10)

> **SUPERSEDED.** Memory marks and added tells were removed in R1.3 (HINT-01). From 2026-12-15 the rules for Level 006–200 are [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md): Reference-first, Additive Difficulty Upgrade and Visual Trap Consistency. This section is kept as history only.

The user asked to keep the troll. The first design drew honest marks before a trap fired: cracks, grooves, rails, dark lamps, sprouts, rivets. That gave the joke away, so they are removed. Board 45 shows the rule with examples.

1. **Before:** a trap looks like ordinary terrain or an ordinary object. Nothing points at it before it fires. This is TRAP_LIBRARY rule 1 again.
2. **Tell at trigger:** the warning comes as the trap fires: crack, creak, shake, twitch, grind, wobble, blink.
   - At D1–D2 it gives time to react (≥ 0.35 s), or the trap only catches a player who stops.
3. **Memory:** once a trap has fired, it leaves a mark that stays across deaths in that stage: cracks, a groove, a rail, a slab outline. Hidden stones stay revealed.
   - The first try is the troll; the second is a plan.
   - This needs one small engine piece, `memory_mark` ([TRAP_CATALOG.md](TRAP_CATALOG.md)).
4. **Rule states stay visible:** a `control_rule` has a drawn line and a cue on Nib while it is active. The troll is where the line is and what it changes.
5. **Budget:**
   - At most one surprise death per stage at D1–D2, and two from D3.
   - Never randomness, traps that track the player, or windows under 14 f.

**Stages changed to follow the rule:**
- Marks removed from BEFORE, replaced by a tell at trigger and a memory mark: L001 s01, s02, s03, s05 · L002 s01, s02 · L003 s03 · L004 s01, s03 · L005 s03.
- Fake doors look exactly like real doors: L002 s03, s05.
- The L002 s05 shelter pits lost their sprouts; their depth is visible terrain.

**Every stage board** has a TROLL · TELL · MEMORY card.

### Other points for the Design Gate

1. **`collapse_wave` at D2** (L001 s04). The catalogue min tier is D3.
   - Proposal: lower it to D2 for a wave that is slower than the run and has a rest tile.
   - The alternative, raising the stage to D3, would break the L001 range.
2. **`falling_block` that stays solid** after it lands is used as a step (L002 s04, L004 s03). This is already the trap's AFTER state.
3. **Real door revealed by a `moving_exit` hop from off-screen** (L002 s05). The validator must accept an off-screen first anchor.
4. **Palette C · Bright Hills** is chosen and completed on board 46, with a bright sky. See the artwork section below.

## World arc

| Band | Levels | Tier | Focus |
|---|---|---|---|
| Batch 1 | 001–005 | D1–D5 | The Floor Lies, Reactive Hazards, Moving Blocks, One Object Multiple Meanings, Control Rules (final designs above; chest at 5) |
| First twists | 006–010 | D3–D4 (re-planned from batch 2 research) | Look up, blink, fake floor, reactive spikes, door games (chest at 10) |
| Rules bending | 011–015 | D3–D4 | Delays, return triggers, chains, gates (chest at 15) |
| Mastery | 016–019 | D4–D5 | Constraints and combinations; same sprite, different rule |
| Boss | 020 | D5–D6 | The Castle Gate: every World 01 lesson in one run |

Stage roles follow [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md):
1. **I**ntroduce
2. **R**epeat
3. **D**isguise
4. **V** = in**v**ert
5. **C**ombine / finale

Columns:
- **Trap**: catalogue id and key params.
- **Wrong move → counterplay**: what the first attempt usually does, and what works.

> Map: L005, L010 and L015 are chest nodes; L020 is the boss node (WORLD_MAP_DESIGN.md). Theme: hill castle, river with 3 bridges, windmill village. Stage art follows the World 01 artwork plan (§ at the end).

---

## L006 — Look Up · D2–D3

**Teaching goal:** blocks fall when you pass under them. Bait them, then use them.
**Level tags:** ceiling, bait, drop

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `falling_block` | A stone gate; the lintel block drops when you step under it | Walk under → step in and back out, then pass | 2 | first_contact, bait |
| s02 | R | 2 × `falling_block` | The second block's zone starts where the first one lands | Bait one, run under both → bait each separately | 2 | repeat, bait |
| s03 | D | `falling_block` `solid_after` → step | The fallen block is the only way up to the ledge | Avoid it → bait it, then climb it | 3 | disguise, vertical |
| s04 | V | `falling_block` with `trigger_delay` 0.5 s | It falls after you think you have passed | Stop past it → keep moving | 3 | inversion |
| s05 | C | `falling_block` + `collapsing_floor` | The block lands on a floor that then collapses; the block becomes a bridge | Panic → bait, wait, cross on the block | 3 | combination, chain |

## L007 — Blink · D2–D3

**Teaching goal:** platforms that blink will vanish. Read the tell and plan the hop.
**Level tags:** platform, timed, tell

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `disappearing_platform` 3 × 0.15 s, returns 1 s | One floating platform over the river | Stand on it → hop off during the blink | 2 | first_contact, timing |
| s02 | R | 3 platforms in a row | A rhythm of hops | Wait on any one → keep a hop rhythm | 2 | repeat, momentum |
| s03 | D | one blinking platform among solid ones (identical art) | Only one of them blinks | Trust all → watch which one blinks on touch | 3 | disguise, reading |
| s04 | V | `gone_time` −1 (does not return) | The way back is gone | Plan to return → commit forward | 3 | inversion, memory |
| s05 | C | blink + `falling_block` above the last platform | Bait the block onto the platform before it vanishes | Rush → time the bait so the block makes a step | 3 | combination, bait |

## L008 — Not There · D3

**Teaching goal:** some floor is only paint. Remember where you fell.
**Level tags:** fake, hidden, memory

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `fake_floor` reveal on | A cobbled village square; one stone is fake | Walk on → jump it (it is outlined after the first fall) | 2 | first_contact, memory |
| s02 | R | 3 × `fake_floor` in a pattern | Alternating fakes | Walk → remember the pattern | 3 | repeat, memory |
| s03 | D | `fake_floor` reveal **off** | No outline this time | Rely on the hint → memorise | 3 | disguise, memory |
| s04 | V | the "obvious" gap is solid (`invisible`-style use of a solid) and the floor next to it is fake | The pit is fine; the floor is not | Jump the pit, land on the fake → drop into the "pit" ledge | 3 | inversion, reading |
| s05 | C | `fake_floor` + `hidden_spikes` below | Falling through lands on spikes, except on one safe column | Random falls → find the safe drop | 3 | combination, finale |

## L009 — Jumpy Spikes · D3

**Teaching goal:** these spikes react to your jump. Bait them with a small hop.
**Level tags:** spikes, reactive, bait

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `sliding_hazard` `zone_require` JUMP, offset +1 tile | Jumping over them slides them under your landing | Full jump → small hop first (bait), then jump | 3 | first_contact, bait |
| s02 | R | approach-reactive `sliding_hazard` (ANY) | Walking near them makes them slide one tile toward you | Walk up → stop outside the zone, then jump long | 3 | repeat, reading |
| s03 | D | three identical rows: static / approach / jump | Same sprite, three rules | Treat all alike → read each | 3 | disguise, multi_trap |
| s04 | V | `sliding_hazard` with `return_after` 1 s | They slide away and come back | Wait → go while they are away | 3 | inversion, timing |
| s05 | C | jump-reactive spikes + `collapse_wave` | No time to bait twice | Bait, then sprint → one bait hop at full speed | 4 | combination, finale |

## L010 — Door Games (chest) · D3

**Teaching goal:** the door lies. Find the real exit.
**Level tags:** exit, fake, relocate

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `moving_exit` 1 hop | The door hops to a ledge when you get close | Rush the door → follow it up | 2 | first_contact, vertical |
| s02 | R | `moving_exit` 3 hops in a loop around the room | Chase it around | Chase blindly → cut corners to the last anchor | 3 | repeat, backtrack |
| s03 | D | `fake_exit` + real door behind spawn | The door ahead is fake | Walk ahead → turn around | 3 | disguise, direction_reversal |
| s04 | V | two doors: the "suspicious" one is real | After s03 you distrust doors | Avoid both → test the plain one | 3 | inversion, reading |
| s05 | C | `moving_exit` whose last anchor is next to a `fake_exit` | Which door is it? | Enter the nearest → follow the hop | 3 | combination, finale |

## L011 — Wait For It · D3–D4

**Teaching goal:** traps can fire late. Keep moving after a "safe" pass.
**Level tags:** timing, keep_moving

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `hidden_spikes` `trigger_delay` 0.5 s | They pop after you pass | Stop on them → keep walking | 3 | first_contact, keep_moving |
| s02 | R | delayed `collapsing_floor` × 2 | Two late drops | Pause between them → continuous run | 3 | repeat, momentum |
| s03 | D | instant trap, then a delayed trap with identical art | The first is instant, the second late | Expect the same timing → read the second | 3 | disguise |
| s04 | V | delay long enough to wait it out (1.2 s, stays up) | Here waiting *is* right | Run → let it fire, then pass | 4 | inversion, patience |
| s05 | C | delayed spikes + `shifting_gap` | Commit late and keep moving at once | Rush → hop, step, hop | 4 | combination, finale |

## L012 — Way Back · D3–D4

**Teaching goal:** some traps only fire when you come **back**.
**Level tags:** backtrack, direction_reversal

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `zone_dir` −1 `collapsing_floor` | The path is fine going out; the key ledge is behind (door on the left) | Walk back over it → jump it on the return | 3 | first_contact, backtrack |
| s02 | R | two return-triggered drops | — | — | 3 | repeat |
| s03 | D | a `falling_block` that only drops while you walk left | A gate that closes behind you | Return under it → bait it from the right | 3 | disguise, bait |
| s04 | V | return-triggered spikes that *open* a shortcut (chain `armed_by`) | Going back is rewarded | Avoid going back → use it | 4 | inversion, chain |
| s05 | C | out-and-back stage with three return triggers | Plan the return route | Retrace → choose the upper return path | 4 | combination, finale |

## L013 — Ceiling Rain · D4

**Teaching goal:** falling spikes. Bait from outside the column.
**Level tags:** ceiling, spikes, bait

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `falling_spikes`, zone one tile before the column | A castle hallway | Walk under → step in, step back, pass | 3 | first_contact, bait |
| s02 | R | 3 in a row with spaced zones | — | Bait all at once → one by one | 4 | repeat |
| s03 | D | falling spikes above a `fake_floor` | Retreating from the spikes drops you through | Step back onto the fake → step forward instead | 4 | disguise |
| s04 | V | falling spikes with `trigger_delay` 0.4 s | Baiting too fast fails | Quick bait → wait for the fall | 4 | inversion, patience |
| s05 | C | falling spikes + `collapse_wave` | A chase under a dangerous ceiling | Stop to bait → keep a rhythm where the wave timing baits for you | 4 | combination, finale |

## L014 — Domino · D4

**Teaching goal:** one trap sets off the next (`fire_with`). Trigger the chain from safety.
**Level tags:** chain, reading

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `falling_block` → `collapsing_floor` (chain 0.3 s) | The block's landing breaks the floor ahead | Run behind the block → wait for the chain to finish | 3 | first_contact, chain |
| s02 | R | a 3-link chain across the screen | — | — | 4 | repeat |
| s03 | D | a harmless trap starts a deadly chain | `nervous_floor` → spikes far ahead | Ignore the sink → watch where the spikes rise | 4 | disguise |
| s04 | V | the chain builds the path (blocks become steps) | Triggering is required | Avoid triggers → trigger on purpose | 4 | inversion, bait |
| s05 | C | chain + `moving_exit` | The door hops when the chain ends | Rush the door → wait for the chain, then chase | 4 | combination, finale |

## L015 — Locked Path (chest) · D4

**Teaching goal:** gates (`armed_by`). A trap stays dormant until another one fires.
**Level tags:** chain, memory

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | spikes armed by a floor drop | Safe until you trigger the drop | Trigger, then cross → cross first, then trigger from the far side | 4 | first_contact, reading |
| s02 | R | two gated traps | — | — | 4 | repeat |
| s03 | D | a gate opened by the *exit* door hop (`moving_exit` → `armed_by`) | The door's move arms floor spikes | Chase the door → take the high route | 4 | disguise |
| s04 | V | gate that **disables** danger (a chain disables a trap via timing) | Firing A makes B safe | Avoid A → fire A first | 4 | inversion |
| s05 | C | gates + delay + chase | — | — | 5 | combination, finale |

## L016 — Low Road · D4–D5

**Teaching goal:** the room limits your jump. A low ceiling means take-off close.
**Level tags:** low_ceiling, precision_jump

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | static spikes under a 3-tile ceiling | A castle cellar | High early jump bonks → late, short jumps | 4 | first_contact, low_ceiling |
| s02 | R | low ceiling + `shifting_gap` | — | — | 4 | repeat |
| s03 | D | low ceiling + approach-reactive `sliding_hazard` | — | — | 5 | disguise |
| s04 | V | the ceiling **rises** halfway (a `falling_block` drops away) | Later jumps can be high | Keep jumping short → read the room | 4 | inversion |
| s05 | C | low ceiling + `collapse_wave` | — | — | 5 | combination, finale |

## L017 — Same Face · D5

**Teaching goal:** identical sprites, different rules. Probe each one.
**Level tags:** multi_trap, reading, memory

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | three floor tiles: solid / `fake_floor` / `collapsing_floor` | — | — | 4 | first_contact, multi_trap |
| s02 | R | three doors: real / `fake_exit` / `moving_exit` | — | — | 5 | repeat |
| s03 | D | three spike rows: static / jump-reactive / delayed hidden | — | — | 5 | disguise |
| s04 | V | one of everything; the safe-looking one is the troll | — | — | 5 | inversion |
| s05 | C | a gauntlet mixing all of the above | — | — | 5 | combination, finale |

## L018 — Rush Hour · D5

**Teaching goal:** pressure plus precision.
**Level tags:** chase, momentum, precision_jump

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `collapse_wave` + `falling_block` steps | — | — | 4 | first_contact |
| s02 | R | wave + blinking platforms | — | — | 5 | repeat |
| s03 | D | wave + fake floor at the natural stride | — | — | 5 | disguise |
| s04 | V | wave stops halfway; the second half punishes rushing | — | — | 5 | inversion |
| s05 | C | two waves converging; exit in the middle (`moving_exit` 1 hop) | — | — | 5 | combination, finale |

## L019 — Full Circle · D5

**Teaching goal:** World 01 review. One stage per band, remixed.
**Level tags:** combination

| St | Role | Trap | Concept | D | Tags |
|---|---|---|---|---|---|
| s01 | I | proximity drop + hidden spikes (L002 + L003) | Callback to the first lessons with a new layout | 4 | repeat |
| s02 | R | shifting pit + chase (L004 + L005) | — | 5 | combination |
| s03 | D | bait + blink (L006 + L007) | — | 5 | combination |
| s04 | V | fake floor + jumpy spikes (L008 + L009) | — | 5 | combination |
| s05 | C | delay + return + chain (L011, L012, L014) | — | 5 | combination, finale |

## L020 — The Castle Gate (BOSS) · D5–D6

**Teaching goal:** everything World 01 taught, in a castle climb. Each stage has a "breather" beat.
**Level tags:** finale, combination

| St | Role | Trap | Concept | D | Tags |
|---|---|---|---|---|---|
| s01 | I | moat bridge: proximity drops + shifting gap | Approach the gate | 5 | finale |
| s02 | R | gatehouse: falling blocks + falling spikes (bait chain) | — | 5 | bait, chain |
| s03 | D | courtyard: same-face tiles + blink | — | 5 | multi_trap |
| s04 | V | tower stairs (vertical, two_tier): return triggers + gates | — | 6 | inversion, vertical |
| s05 | C | throne room: chase + fake exit + moving exit; the real exit opens World 02 | Big finale; no fake victory banner (reserved for later worlds) | 6 | finale, fake_exit |

---

## Production notes

- **Count:** 25 final batch 1 stages (L001–L005) plus 15 levels × 5 = 75 draft concepts for L006–L020. The rows marked "—" in L014–L018 share the level's goal; each needs a detailed beat on its Pencil board before it is built.
- **Phase 4.1 (25 stages):** research of reference L1–L5 first; then all 25 stages designed in Pencil and approved together; then built (Level 001 first, since it sets the onboarding baseline).
- **Later phases:** one batch of 5 levels per phase (4.2–4.4), same workflow.
- **Every built level must pass:** `validate_levels` (0 errors), suite 19 (bot), and a device playtest against `expected_deaths`.
- **Similarity:** `SIMILAR_STAGE` warnings are expected within a level (same mechanic by design). Across levels they must be explained, or the stage re-themed.

## World 01 artwork review & replacement plan (proposal, needs approval)

Current state (Phase 3):
- Stages use flat gameplay colours from `UiTheme.C` (`gp_bg`, `gp_terrain`, `gp_terrain_edge`).
- Props are pixel sprites: spike, door, door open, spring, one-way.
- Nib is the player.
- Map background `art/maps/w01_green_kingdom_bg.jpg`, with node coordinates in `data/maps`.

| Item | Proposal | Constraint |
|---|---|---|
| Stage palette | Green Kingdom: grass-top terrain (light green 3 pt edge on earth brown), pale sky background, river blue for pits | Flat colours only: no gradient, shadow, bevel or 3D. Keep contrast ≥ 3:1 between terrain and background for hazards. |
| Terrain tiles | 8×8 art px ×3 = 24 pt tile set: grass top, earth fill, stone (castle levels 016–020), wooden plank (bridges, L001 s04) | Same collision rects; art only |
| Trap readability | **Superseded 2026-12-15 by [GAMEPLAY_DESIGN_RULES.md](GAMEPLAY_DESIGN_RULES.md) §3 (Visual Trap Consistency, no memory marks).** Old text: Troll first, fair second (board 45): BEFORE looks ordinary. The tell (crack, twitch, grind, wobble) appears as the trap fires, and a memory mark stays after the first time | TRAP_LIBRARY rule 1 |
| Props | Village windmill, castle gate, banners as background-layer decor (no collision) | Do not crowd the 35 × 16 play area; decor stays in the top 4 rows or behind terrain |
| Map | Keep the background, node coordinates and 20-node layout unchanged | Node coordinates are data; art must align with them |
| Brand | Nib, icon 1B colours (#FFC83D), flat UI, no focus ring | Phase 3 brand rules |
| Reference | Nothing traced or copied from the reference game; its brown or orange monochrome rooms are avoided entirely | Anti-clone |

**Pencil:**
- Board *36 — Level Production Templates* in `design/level-devil.pen` holds the Stage Template (35×16 grid, BEFORE/TRIGGERED/AFTER, StageDef v2 spec card) and the Level Template (5 stage roles, difficulty curve).
- Board *42 — World 01 Palette Options A · B · C* renders the same stage (L001 s05) in A Meadow, B Dusk Forest and C Bright Hills. Each option is shown as proposed and with readability fixes, with swatches and WCAG contrast. Screenshot: `design/screenshots/batch01/42_w01_palette_options.png`.
- Board *43 — Compact Level Card* is a 272×64 card for screens under 400 pt tall, in five states (new, in progress, completed, chest, locked), compared with the full card on a 568×320 phone. The Play button is one flat gold tile: its darker inner border (it read as a bevel) was removed on 2026-12-10. Screenshot: `43_compact_level_card.png`.

Contrast against the sky as proposed on board 42 (dark skies):

| Option | Grass edge | Door | Nib | Dark hazard | Red hazard | Note |
|---|---|---|---|---|---|---|
| A Meadow | 5.0 | 8.6 | 1.2 | 1.0 | 4.9 | — |
| B Dusk Forest | 3.6 | 8.5 | 1.1 | 1.1 | 5.7 | Earth fill is only 1.9 |
| C Bright Hills | 6.2 | 9.3 | 1.4 | 1.2 | 4.3 | Red on grass is only 1.4 |

**Decision (user, 2026-12-10): Palette C · Bright Hills, completed on board 46** (`46_palette_c_bright_hills.png`). C was proposed with a dark navy sky, which caused the problems above. The final version has a bright sky, so the ink-dark Nib and hazards read with no outline and no recolouring.

| Token | Role | Hex | Contrast |
|---|---|---|---|
| `gp-bg` | sky | #CFEAF2 | Nib 14.7 : 1, spikes 12.1 : 1, door 12.1 : 1 |
| `gp-bg-alt` | far hills (decor, behind terrain) | #B4DE9A | 1.2 : 1 to the sky (quiet); Nib 12.2 : 1 |
| `gp-terrain` | earth | #7A4A2A | 5.9 : 1 to the sky |
| `gp-terrain-edge` | grass top, 6 pt | #4E9E3A | spikes on grass 4.5 : 1 |
| `gp-terrain-light` (new) | grass line, 2 pt | #9BD66E | — |
| `gp-hazard` | spikes | #2B2233 | red on grass was only 1.2 : 1, so hazards stay ink |
| `gp-door` / `-light` / `-glow` | door | #2B2233 / #FFF4D6 / #FFC83D | light on frame 13.9 : 1 |
| `gp-pickup` / `-edge` (new) | ember | #F2A516 / #2B2233 | the ember alone is 1.6 : 1, so it keeps a 1-art-px ink edge (7.4 : 1) |
| `gp-block` / `-edge` (new) | moving block | #8E97AB / #2B2233 | edge 5.2 : 1 |
| `gp-player` / `scarf` / `eye` | Nib | #16121C / #E8483B / #FFF6E5 | unchanged |

Rules that come with it:
- **Nib outline:** none on Bright Hills. The soft-cream pixel outline (#D9CBB0) is only for dark backgrounds such as later night or cave stages. The earlier pure cream was too bright.
- **Red:** kept only for "became dangerous" (L004 s05 embers).
- **Design boards 37–41:** stay in the neutral board palette; board 46 shows the in-game look.

**Next step:** after the Design Gate, map these tokens into `UiTheme` and make the tile set (8×8 art px ×3), then check on the phone in daylight and at low brightness.
