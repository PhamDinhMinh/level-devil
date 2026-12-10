# World 01 — Green Kingdom: Content Plan (Levels 001–020)

> **Status: DRAFT.** Updated 2026-12-10 for the user's new strategy. The 95 stage concepts and the Level 001 brief below were written in Phase 4.0 from a 7-stage pilot study. They are **drafts only**: each batch of 5 levels is now designed from full research of the matching reference levels ([REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §0). Any concept here may be changed or replaced completely by that research. Batch 1 research is complete: [BATCH_01_RESEARCH_REPORT.md](BATCH_01_RESEARCH_REPORT.md) §4 proposes new directions for Level 001–005, and §5 lists the decisions (curve, themes, Level 001 rule) that must be made before these drafts are replaced.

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
| L002–L005 | Design from the batch 1 research (the drafts below are a starting point only) | 20 |
| L006–L020 | Plan only, unchanged; not built in Phase 4.1 | — |

Rules for the Level 001 redesign:

- **New layouts, new solutions, new Pencil boards.** The prototype stages (`scenes/stages/l001/s01–s05`, boards 29–33) are kept only until the new stages replace them. They are not reused as-is.
- **Save compatibility.** The level keeps id `1`, 5 stages and its place on the map. A save that has Level 001 completed stays completed (best time and deaths kept); the phone's save must load unchanged. If stage ids change, the save stores per-level data only, so no migration is needed. This must be confirmed by a test before the old stages are removed.
- **Onboarding role.** Level 001 teaches controls, instant respawn and the core promise "the level reacts to you", at D1–D2. It must not introduce the mechanics that L002–L005 each teach (look-ahead collapse, hidden-spike rhythm, shifting gap, collapse wave). It may only *preview* one of them harmlessly, and the preview is noted as a planned similarity.
- **Same gates as every level:** `validate_levels` 0 errors, bot clears every stage, `naive_dies` holds where intended, device playtest against `expected_deaths`.

### L001 — First Steps (redesign brief) · D1–D2

**Teaching goal:** move, jump, die and respawn instantly; the world reacts to you, and the exit is not always where it seems.
**Level tags:** onboarding, controls, respawn, exit_trick

The concepts below are a **draft brief**, written before the reference L1 was re-studied for batch 1. The final Level 001 is designed from that research, then drawn on new Pencil boards for approval.

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | none, then `nervous_floor` (harmless) | A castle-garden path: walk, one honest gap, then one tile sinks under you and nothing happens | None possible; learn the controls | 1 | first_contact, controls, fake_danger |
| s02 | R | static spikes + `sliding_hazard` short offset | First fair death: a visible spike row, and after it a small row that slides one tile toward you | Jump at the usual spot → wait for the slide, then jump; respawn shows death is cheap | 1 | respawn, visible_hazard |
| s03 | D | `moving_exit` | The door hops back once along flat ground when you get close | Stop in surprise → keep walking, it only moves once | 2 | exit_trick, keep_moving |
| s04 | V | `fake_exit` + spring | The obvious door does nothing; the real one is reached by a spring | Walk into the fake door → look for the other way up | 2 | exit_trick, inversion |
| s05 | C | `disappearing_platform` preview + `moving_exit` | A short climb on a platform that blinks once (slow, harmless timing), then the door moves one last time | Stand still on the platform → keep moving, follow the door | 2 | combination, finale |

Overlap notes: `moving_exit` / `fake_exit` are World 01's door tricks; **L010 Door Games** must use them in new ways (chains, `armed_by` gates) or be re-themed when it is produced. The `disappearing_platform` preview in s05 is gentler than L007 Blink and is flagged as a planned `SIMILAR_STAGE` warning.

## World arc

| Band | Levels | Tier | Focus |
|---|---|---|---|
| Onboarding | 001–004 | D1–D2 | L001 redesign (controls, respawn, exit tricks), then one trap family per level, clear tells |
| First twists | 005–010 | D2–D3 | Chase, bait, blink, fake floor, reactive spikes, door games (chests at 5 and 10) |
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

## L002 — Drop Zone · D1–D2

**Teaching goal:** floor can disappear *before* you touch it. Watch the gap open, then cross.
**Level tags:** floor, drop, proximity, stop_and_look

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `collapsing_floor` look-ahead, shake 0 | A long field path; one tile two steps ahead of the bridge drops as you approach | Sprint in → stop when it drops, then jump | 1 | first_contact, stop_and_look |
| s02 | R | 2 × `collapsing_floor` look-ahead | Two drops; the second sits on the natural landing spot of the first jump | Jump-and-hold → land, wait, jump again | 2 | repeat, timing |
| s03 | D | `collapsing_floor` under a wooden bridge plank | The bridge looks sturdier than the grass; the grass is safe and the planks drop | Trust the bridge → jump from grass to grass | 2 | disguise, reading |
| s04 | V | `collapsing_floor` with `trigger_delay` 0.6 s | The drop happens late, *after* you have stopped to look | Stop and wait → keep walking at a steady pace | 2 | inversion, keep_moving |
| s05 | C | look-ahead drop + `nervous_floor` decoy | Two shaky-looking tiles: one only sinks (harmless), the other drops | Avoid both and jump short → use the harmless one as a step | 2 | combination, fake_danger |

## L003 — Spike Sense · D2

**Teaching goal:** hidden spikes have a rhythm. Read the cycle and pass in the gap.
**Level tags:** spikes, hidden, timing

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `hidden_spikes` up 1.2 s, cyclic | A flat meadow; spikes pop right in front of you | Walk on → step back, wait for the retract, cross | 2 | first_contact, patience |
| s02 | R | 2 × `hidden_spikes`, offset cycles | Two rows with different timings | Rush both → cross one, pause, cross the next | 2 | repeat, timing |
| s03 | D | `hidden_spikes` beside one visible static spike | The visible spike is a decoy; the hidden row is just after it | Jump the decoy and land on the hidden row → jump long | 2 | disguise, visible_hazard |
| s04 | V | `hidden_spikes` `up_time` −1 (stay up) | This time they stay up, so waiting never helps | Wait → take the upper route over them | 2 | inversion, reading |
| s05 | C | `hidden_spikes` + `collapsing_floor` | The safe-looking landing past the spikes drops away | Jump spikes, hold right → jump spikes, stop, jump the drop | 3 | combination |

## L004 — Moving Pits · D2

**Teaching goal:** a visible pit can move to a fixed new place. Commit late.
**Level tags:** pit, relocate, commit_late

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `shifting_gap` 2 tiles back | A riverside path with an honest gap; it shifts toward you as you approach | Early jump lands in it → approach, let it move, cross the old spot | 2 | first_contact, visible_hazard |
| s02 | R | 2 × `shifting_gap` in sequence | The second gap shifts into the landing area of the first | Chain-jump → hop, stop, let it move | 2 | repeat |
| s03 | D | `shifting_gap` moving **forward** (`gap_to` > `gap_from`) | The pit runs away from you | Jump at it → walk, then jump where it ends | 2 | disguise, commit_late |
| s04 | V | `shifting_gap` with `zone_require` JUMP | It only moves if you jump near it | Jump → walk carefully around the trigger, then jump from outside it | 3 | inversion, reading |
| s05 | C | `shifting_gap` + `hidden_spikes` on the old spot | The filled-in old pit hides spikes | Walk onto the old spot → time the spike cycle | 3 | combination, finale |

## L005 — Chase Me (chest) · D2–D3

**Teaching goal:** sometimes stopping is the mistake. Keep moving.
**Level tags:** chase, pressure, keep_moving

| St | Role | Trap | Concept | Wrong move → counterplay | D | Tags |
|---|---|---|---|---|---|---|
| s01 | I | `collapse_wave` interval 0.4 s | Windmill-village street; the floor behind you starts falling | Stop to look → run without stopping | 2 | first_contact, keep_moving |
| s02 | R | `collapse_wave` + 1 small gap | A gap to jump mid-chase | Hesitate at the gap → jump without slowing | 3 | repeat, momentum |
| s03 | D | `collapse_wave` started by a `nervous_floor` | A harmless sink seems to be "the trap"; the wave starts right after | Relax after the decoy → keep going | 3 | disguise, fake_danger |
| s04 | V | `collapse_wave` direction −1, door behind spawn | You run the wrong way; the wave comes from ahead | Run right → read it, turn around | 3 | inversion, direction_reversal |
| s05 | C | `collapse_wave` + look-ahead drop before the door | Hurry and still jump the last tile | Hold right to the end → jump the final gap at speed | 3 | combination, finale |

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

- **Count:** 19 levels × 5 = **95 stage concepts** for L002–L020, plus the 5-stage L001 redesign brief. The rows marked "—" in L014–L018 share the level's goal; each needs a detailed beat on its Pencil board before it is built.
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
| Terrain tiles | 8×8 art px ×3 = 24 pt tile set: grass top, earth fill, stone (castle levels 016–020), wooden plank (bridges, L002 s03) | Same collision rects; art only |
| Trap readability | Each trap family keeps one shape cue that is *not* a giveaway before triggering. Cracks appear only once triggered (as now). The blink platform has a slightly different plank grain that is noticeable only after you have seen it blink. | Rule 1 of TRAP_LIBRARY: BEFORE looks like safe terrain |
| Props | Village windmill, castle gate, banners as background-layer decor (no collision) | Do not crowd the 35 × 16 play area; decor stays in the top 4 rows or behind terrain |
| Map | Keep the background, node coordinates and 20-node layout unchanged | Node coordinates are data; art must align with them |
| Brand | Nib, icon 1B colours (#FFC83D), flat UI, no focus ring | Phase 3 brand rules |
| Reference | Nothing traced or copied from the reference game; its brown or orange monochrome rooms are avoided entirely | Anti-clone |

**Pencil:** board *36 — Level Production Templates* in `design/level-devil.pen` holds the Stage Template (35×16 grid, BEFORE/TRIGGERED/AFTER, StageDef v2 spec card), the Level Template (5 stage roles, difficulty curve) and the three palette options: A Meadow, B Dusk Forest, C Bright Hills.

**Next step:** choose a palette option. Then make a tile-set mock for L002 s01 and get it approved before any art is produced (Phase 4.1).
