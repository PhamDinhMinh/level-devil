# World 01 · Batch 01 — Gameplay Difficulty Audit (Phase 4.1.1)

Branch `feat/world-01-difficulty-rework` (from `main` at `ab6b33d`), 2026-12-14.

**Why this audit exists.** The user played Level 001–005 on the phone and found them much easier than reference Level 1–5, with too many hints, a hole that appears without Nib falling, and a jump that is far higher and longer than the obstacles. The original goal was the reverse: study the reference, then make a harder, trickier, more surprising version. Passing the solution bot and the automated suites proves that a stage can be cleared. It does not prove that the stage is good or hard enough.

**What this audit does not do.**
- No production gameplay, stage data, Pencil board or physics value has been changed.
- Phase 4.2 (Batch 02) is paused. Its research is kept on `feat/world-01-batch-02`.
- The only code added is a test suite, [tests/suites/test_22_hole_audit.gd](../tests/suites/test_22_hole_audit.gd). It reproduces the defects found in §4. It does not fix them.

**Decisions needed from the user** are listed in §9.

---

## 1. Verdict

| Rating vs the reference stage | Stages | Count |
|---|---|---|
| **Much easier** | 001·1, 001·4, 001·5, 002·2, 003·1, 003·2, 003·5, 004·5, 005·1, 005·5 | **10** |
| **Easier** | 001·2, 001·3, 002·1, 002·3, 002·5, 003·3, 004·2, 004·4, 005·2, 005·3 | **10** |
| **About equal** | 002·4, 004·1 | **2** |
| **Harder** | 003·4, 004·3, 005·4 | **3** |

22 of 25 stages are at best equal to the reference, and 20 are easier. The user's own reading is confirmed. The cause is not one bad stage. Six design rules and one physics setup together made every trap softer than the reference (§3).

---

## 2. Method and evidence

| Source | What it gave | Limits |
|---|---|---|
| **Reference replay on the phone, today** (QaPlay, 60 fps capture, position tracking, floor row profiles) | Movement measured in screen pixels (§3.1). L1 S1–S5 played again: tool attempts and deaths, the exact trap timings and the chase-wave speed | Only Level 1 was replayed today. L2–L5 come from the device research of 2026-12-10/11 |
| **Reference research** ([REFERENCE_GAMEPLAY_RESEARCH.md](REFERENCE_GAMEPLAY_RESEARCH.md) §2, [BATCH_01_RESEARCH_REPORT.md](BATCH_01_RESEARCH_REPORT.md)) | Every stage of L1–L5: mechanic, trigger, solution, attempts and deaths, D | Played by the tool, not by a first-time human |
| **Our stage data** (`tools/levels/batch01/l00N.py` → `scenes/stages/`) | Exact trap timings, tells, memory marks, windows, `naive_dies` | — |
| **Code review** of the traps, the player and the touch controls | The defects in §4 and the hint mechanics in §3.3 | — |
| **Hole audit suite** (new, headless, fixed 60 Hz) | What the player sees compared with what the physics does, for every floor-removing trap of the 25 stages (§5) | — |
| **User playtest on the phone, today** (passive 5 fps capture, no ADB input) | Human attempts, deaths and clear times: 25 stages in about 5 minutes with ≈ 5–6 deaths (§6.3) | The user had already played these stages ("returning player"). 002·2–002·4 were not captured (an ADB drop of about 27 s) |
| **User's own report** (2026-12-14) | Too easy, too many hints, hole without a fall, jump too high and too floaty | Qualitative |

Death counts are **not** used as the only measure (user rule). Every stage is also rated on traps, deception layers, surprise, the reflex / timing / thinking load, and the hints that give the answer away.

---

## 3. Root causes (cross-cutting)

### 3.1 Movement: our jump is far too generous for the level scale

Reference values were measured today on the phone in L1 S1 (standing jump, running jump, run). Ours come from `player/player_tuning.tres` and [PHYSICS_TUNING.md](PHYSICS_TUNING.md).

| Quantity | Reference (device px) | Ours (pt) | Ours ÷ reference, in tiles | Ours ÷ reference, in character heights |
|---|---|---|---|---|
| Tile | 48 px (a dropped tile, L1 S2) | 24 pt | — | — |
| Character (visible) | ≈ 16 × 39 px = 0.33 × 0.81 tile | sprite 30 × 39 pt = 1.25 × 1.6 tiles (collider 18 × 33) | Nib is **2× bigger** per tile | — |
| Run speed | 244 px/s = 5.1 tiles/s | 165 pt/s = 6.9 tiles/s | 1.35× | **0.67×** (ours is slower) |
| Standing jump apex | 63 px = 1.3 tiles | 78 pt = 3.25 tiles | **2.5×** | 1.25× |
| Air time | **0.45–0.46 s** | **0.74 s** | **1.6×** | 1.6× |
| Running jump length | ≈ 110 px = 2.3 tiles | 122.6 pt = 5.1 tiles | **2.2×** | 1.1× |
| Spike row height | not measured today (about half a tile on screen) | 12 pt = 0.5 tile = 0.3 Nib | — | — |

What this means in play:
- A one- or two-tile hazard is tiny compared with our jump. A 12 pt spike row under a 78 pt apex leaves about 66 pt of spare height, so the player can jump early, late or high and still clear it.
- **0.74 s of air time** is 60 % longer than the reference. The user's remark that they could "stand in the air long enough to decide whether to jump on or turn back" matches this. The reference's quick 0.45 s hop gives no such time.
- The reference runs faster relative to its character, so its proximity traps leave much less reaction time.

Three design rules made this worse: gaps of up to 4 tiles, rises of up to 3 rows, and windows of at least 14 frames ([WORLD_01_CONTENT_PLAN.md](WORLD_01_CONTENT_PLAN.md), Batch 1 geometry rules). Most stages were built far inside these limits.

### 3.2 Trap timing is several times slower than the reference

| Mechanic | Reference (measured) | Ours |
|---|---|---|
| Proximity floor drop (L1 S1) | Opens about 1 tile ahead, **≈ 0.38 s** before a running player arrives; no shake | 001·1: 0.9 s shake, and it only drops a player who **stops** on it. A walker crosses in 0.44 s and never falls |
| Chase wave (L1 S4) | **≈ 360 px/s = 1.47× run speed**; it starts ≈ 0.95 s late and is ≈ 20 px behind at the door | 001·4: 133 pt/s = **0.8× run speed**, plus a rest pillar. Holding right clears it |
| Chase wave + final drop (L1 S5) | Wave ≈ 420 px/s (1.7× run); the last tile opens **≈ 0.27 s** before arrival | 001·5: walkway cracks for 0.8 s; door hop in a 0.35 s arc |
| Sliding pit (L1 S3) | Starts ≈ 2 tiles before the pit, slides at ≈ 330 px/s, no delay | 001·3: 0.35 s grind, then a 0.6 s slide |
| Late takeoff (L3 S2) | ≈ 60 ms window (≈ 4 frames) | 003·2: 30 f window, 0.4 s shake, ≥ 1.3 s of warning |
| Closing wall (L3 S5) | A little faster than walking | 003·5: 6.8 s to cross 17 tiles (60 pt/s, 0.36× run) |

### 3.3 Hints that give the answer away

Batch 1 adopted **Troll First, Fair Second** (no warning before a trap, a warning as it fires, a memory mark after). In the build, the warning and the memory mark were made long and permanent, and several other aids were added on top. Together they leave little to discover.

| Hint | Where | Effect |
|---|---|---|
| **Touch arrows swap while controls are reversed** (`ui/hud/touch_controls.gd:121`, "the arrow shows where it goes") | 005·1, 005·2, 005·5 (and any reversed rule) | On touch, the player presses the arrow that points where they want to go. **The reversal is neutralised for every phone player.** It is the biggest single hint in the batch |
| Drawn rule lines plus a cue over Nib | Whole of L005 | Every rule change is announced before it happens. 005·5's "mid-air line" is drawn in advance |
| Long shakes / creaks / grinds before a trap acts | 001·1 (0.9 s), 001·2 (0.35 s), 001·3 (0.35 s grind + 0.6 s slide), 001·5 (0.8 s), 003·2 (0.4 s), 003·3 (0.3 s ×4), 003·5 (0.5 s ×2), 004·4 (wobble 0.4 s + flash 0.4 s), 002·2 (twitch 0.15 s) | The "tell at trigger" lasts long enough to react with ease. The reference uses no tell, or one shorter than the reaction time |
| Memory marks (cracks, grooves, rails, slab outline) | 001·1–3, 001·5, 002·1, 002·2, 003·3, 004·1, 004·3, 005·3 | The second try is a solved puzzle: the mark shows where the trap is and how far it moves |
| Revealed stones stay revealed (`keep_revealed`) | 004·2, 004·4 | After one death the whole invisible route is drawn |
| One ember marks every stone | 004·2, 004·4 | The invisible bridge is fully marked before the first try |
| A harmless dip (`nervous_floor`) and the "surprise" face | 001·1, 001·5 | It teaches "the floor moves but doesn't hurt", and it reads as a hole that does not drop Nib (§4, HOLE-03) |
| Safety nets | 002·3 escape ledges, 002·5 (1.3 s spare before the tide), 003·1 looping lift (a miss costs time, not a life), 004·5 (hop over the switch = free route) | The wrong choice is not punished |

### 3.4 The rules that forced the game to be easy

These rules in [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md) and the content plan were applied mechanically:

| Rule | Effect | Proposal (§8) |
|---|---|---|
| Level 001 D1–D2, 002 D2–D3; "level tier − 1" for stage 1 | The reference's L1 is D2–D4. Our first level was capped two tiers lower | A new curve that never starts below the reference |
| Minimum windows: D1 ≥ 20 f, D2 ≥ 14 f; no batch 1 window under 10–14 f | The reference's key actions are 4–10 f | Hard floor of 5 f for one precise action; typical windows 6–12 f |
| "At most one unavoidable surprise death per stage at D1–D2" | Removed forced first-try deaths (L1 S1, L1 S4, L5 S1) | First-try trolls are allowed in any number, as long as each death shows its cause |
| "Tell at trigger ≥ 0.35 s at D1–D2, or the trap only catches a player who stops" | Removed reactive drops (001·1) | Tells are optional and shorter than reaction time (≤ 0.15 s) |
| Memory mark on by default | Solved the stage for the second try | Off by default; allowed only for traps that move several tiles to a hidden target |
| "No step bigger than one tier between neighbouring stages" | Flattened the reference's spikes (L2 S2 D5, L4 S5 D6, L5 S3 D5) | Allow +2 inside a level (spike stage), never a level below the reference |
| `collapse_wave` slower than run speed (hard rule) | Removed the reference's real chase | A wave may be faster than the run if it has a fixed head start |
| Gaps ≤ 4 tiles, rises ≤ 3 rows, with a 5-tile / 78 pt jump | Every obstacle cleared with a wide margin | Design in "reference tiles" (2 of our tiles) and with the new physics (§7.1) |

### 3.5 Naive first play survives too often

In our stage data, `naive_dies` is **false** for 11 of 25 stages (001·1, 001·2*, 001·4, 001·5, 002·4, 002·5, 003·1, 004·3, 005·1, 005·2, 005·4, 005·5). A first-time player who plays the obvious line clears them without a death. (*001·2 is marked false, but a sprint along the top ledge dies; see §6.) In the reference, a naive first play dies in every stage of L1–L5 except L4 S3 (walk) and L5 S4.

---

## 4. Defects

Defects are separated from deliberate trolls. Nothing below is fixed yet (user rule). Each one has a test, or a reason why it has none.

| ID | Type | Where | Defect | Evidence | Severity | Proposed fix |
|---|---|---|---|---|---|---|
| **HOLE-01** | Physics | Every `collapsing_floor`: 001·1 Strip, 001·2 Landing and Ahead, 001·5 Walkway, 004·1 Overhang | The segment falls at Nib's own gravity (`fall_gravity = 1130` from rest) as an `AnimatableBody2D`. Nib stays **on the floor for the whole drop** (still "on floor" 136 pt down), the coyote timer never starts, and **a jump pressed 6 frames into the drop still lifts him 28 pt above the old surface**. So the hole has visibly opened and Nib does not fall: he rides the floor and can jump out | `test_hole01_falling_floor_does_not_carry_nib`: 5/5 segments carry Nib for 6/6 frames, and Nib reaches 27.9 pt above the old top. Probe: the jump still works 10–30 frames into the drop | **High**. This is most likely the user's "the hole appears but he doesn't fall" | When the drop starts, disable the segment's collision at once (or give it a start speed above the player's fall, for example 300 pt/s with 2× gravity), so the floor leaves Nib. Let the visual fall on its own. Remove `HOLE-01` from `OPEN_BUGS` in the same commit |
| **HOLE-02** | Collision / readability | Every floor edge next to an opened hole | Nib is held until his centre is 9 pt past the edge (collider 18 pt wide). The sprite is 30 pt wide, so **up to 24 of 30 sprite pt (80 %) hang over the hole while he stands**. Then add 5 frames of coyote time | `test_hole02_edge_support_is_measured` (8.9 pt held, 9.5 pt falls) | Medium | For trap holes only: shrink the removed edge visual by 3–4 pt, or extend the hole's collision gap 3 pt beyond its visual. A global collider change is part of the physics decision (§7.1). Do not change the sprite |
| **HOLE-03** | Design that reads as a bug | 001·1 Dip, 001·5 Dip (`nervous_floor`) | A floor tile visibly sinks 12 pt (half a tile, like a hole opening) and never drops Nib. It is intended as harmless, but it reads as a hole that doesn't work, and it teaches the wrong lesson ("the floor moves but is safe") | `test_nervous_floor_is_a_visible_dip_that_never_drops`: Nib sinks exactly 12 pt and survives | Medium | Remove it, or turn it into a real drop (§6) |
| **HINT-01** | Design / UI | All reversed-control stages | The touch arrows swap their icons while controls are reversed, which cancels the mechanic on touch (§3.3) | Code: `ui/hud/touch_controls.gd:121` | **High** (difficulty) | Never swap the arrows. At most, a small cue over Nib after the first death |
| W01-001 | Existing backlog | 003·4 | Dodge windows of about 10 f and 12 f, below the old 14 f rule | Backlog | — | **Close without widening.** Under the new direction, these windows are the right size (§6) |
| W01-002 | Existing backlog | 005·5 | A held direction cancels the flip's velocity reversal, so the trap is softer than designed | Backlog | Medium | Keep as P1: the reversal must win over held input for 6–10 f |
| W01-003 | Existing backlog | 001·2 | A tight takeoff from cracking ledge B for a D1 stage | Backlog | — | Close: the stage is re-rated upward |

**Not defects** (checked and found correct):
- No static terrain hides under any removed floor. 85 overlap checks passed.
- Every opened hole drops Nib at every column, both when he is placed over it and when he stands on it as it opens (shifting gap, collapse wave, hidden stones that vanish).
- A dodging stone (004·4 Stone4, `hidden_platform` MOVE) carries a rider with it. That is a moving platform, so it is excluded from the hole check.

---

## 5. Hole check, mechanism by mechanism

Suite [test_22_hole_audit.gd](../tests/suites/test_22_hole_audit.gd), headless, fixed 60 Hz, every stage of L001–L005:
- **overlap:** no other solid inside a removed rect;
- **static:** Nib is placed over every 12 pt column of an opened hole and must fall within 40 frames;
- **dynamic:** Nib stands on the surface at ¼, ½ and ¾ of its width, the trap fires, and he must fall or die;
- **HOLE-01 and HOLE-02**, as in §4.

| Mechanism | Used in Batch 1 | Visual vs collision (each state) | Layer / mask, solid state | Trigger / reset | Verdict |
|---|---|---|---|---|---|
| **Fake Floor** (`fake_floor`) | Not used | Visual only, never solid (by design) | — | Outline kept across resets (by design) | Not used in L001–L005. Engine path OK by code review |
| **Shifting Gap** (`shifting_gap`) | 001·3 | The collision rects are refitted from the same rect as the visual on every tween step (physics process) | L1 World, `StaticBody2D`; an empty side is disabled at once | Restored on reset; memory rail | **OK.** Nib falls at every column, standing or placed |
| **Collapse Wave** (`collapse_wave`) | 001·4 (×2) | The tile visual falls and fades over 0.3 s; collision is disabled one frame later (`set_deferred`) | L1 World | All tiles restored on reset | **OK.** A 1-frame lag is negligible. With 24 pt tiles and an 18 pt collider, Nib can stand on the edge of the next tile while the visual shows the hole (HOLE-02) |
| **Collapsing Floor** (`collapsing_floor`) | 001·1, 001·2 ×2, 001·5, 004·1 | The visual and collision fall together; collision is disabled only 520 pt down | `AnimatableBody2D` carries the rider | Restored on reset; cracks remembered | **Defect HOLE-01** |
| **Disappearing Platform** (`disappearing_platform`) | Not used (its role in 004·2 is played by hidden stones with VANISH) | Blinks with the collision still on (≥ 0.2 s), then visual and collision go together | L1 World | Cyclic re-arm | Not used. Engine path OK by code review |
| **Hidden Platform** (`hidden_platform`) | 004·2 VANISH ×5, 004·4 (Stone4 MOVE) | VANISH: during the blink the visual flickers while the collision stays, then both go. MOVE: carries the rider | L1 World, or L6 one-way | `keep_revealed` across deaths | **OK** as physics. As design, `keep_revealed` plus the embers are hints (§3.3) |
| **Moving Block** (`moving_block`) | 002·5 Step, 003·1–003·5 | The visual is a child of the body; `hide` disables collision and visual together | L1 World; push / crush is manual | Restored on reset | **OK.** Honest stone look: never a "hole" |
| **Nervous Floor** (`nervous_floor`) | 001·1, 001·5 | Sinks 12 pt and rises again, always solid | L1 World | — | **Intended fake hole, reads as a bug (HOLE-03)** |

**Conclusion.** The user's "hole without a fall" has two real sources: HOLE-01, the floor that carries Nib while it falls, and HOLE-03, the harmless dip. HOLE-02, the edge hold, makes both worse. No collision layer, mask, overlap or reset error was found.

---

## 6. Stage-by-stage comparison

### 6.1 Summary table

Ref D and attempts / deaths come from the research (tool). The "today" column is the tool replay of 2026-12-14 (L1 only). Ours: "bot" is the intended solution (always 1 attempt / 0 deaths by construction); "wrong" is the number of scripted wrong moves in suite 21 that die. User data is in §6.3.

| Stage | Reference (D · tool tries/deaths · today) | Ours (D · traps · tells/hints) | Traps / deception layers (ref → ours) | Rating | Key fix |
|---|---|---|---|---|---|
| 001·1 Soft Ground | L1 S1 · D2 · 4/3 · 2/1 | D1 · dip + strip · 0.9 s shake, stop-only, cracks | 1/1 → 2/1 (one harmless) | **Much easier** | Look-ahead drop with no tell, opening as the runner arrives |
| 001·2 Landing Lies | L1 S2 · D3 · 4/3 · 2/1 | D1 · 2 drops · 0.35 s shake, cracks | 2/2 → 2/2 | Easier | No shake; the second drop on the landing spot; wider holes |
| 001·3 Moving Hole | L1 S3 · D3 · 4/3 · 1/0 | D2 · sliding pit + decoy · 0.35 s grind, 0.6 s slide, rail | 1/1 → 1/2 | Easier | Instant, fast slide to the natural landing; second pit also moves |
| 001·4 Don't Stop | L1 S4 · D3 · 2/1 · 2/1 | D2 · wave ×2 · slower than run, rest pillar | 2/2 → 2/1 | **Much easier** | A drop at the spawn plus a wave faster than the run with a fixed head start |
| 001·5 Last Laugh | L1 S5 · D4 · 2/1 · 2/1 | D2 · walkway, dip, hopping door · 0.8 s cracks | 2/2 → 3/2 | **Much easier** | Wave plus a final drop under pressure; keep the door hop as the third beat |
| 002·1 Jump Bait | L2 S1 · D3 · 3/2 | D2 · jump-reactive row · groove | 2/1 → 2/1 | Easier | No groove; the row lands on the landing spot; a second row punishes the bait hop |
| 002·2 Two Minds | L2 S2 · D5 · 15/12 | D2 · 2 approach rows · twitch, grooves, open sky | 3/3 → 2/2 | **Much easier** | Low ceiling (3 tiles); three identical rows, three rules; no twitch, no groove |
| 002·3 Pick a Shaft | L2 S3 · D4 · 3/2 | D3 · airborne rows + fake door · escape ledges | 2/2 → 3/2 | Easier | Remove the safety ledges; add the crawler under the low ceiling; keep the fake door |
| 002·4 Climb Chase | L2 S4 · D3 · 3/1 | D3 · spike chain + falling block · 0.35 s shake | 1/1 → 2/2 | About equal | Chain one beat tighter; the block falls with no shake |
| 002·5 Tide | L2 S5 · D4 · 4/1 | D3 · fake door, tide, pit spikes, hopping door | 2/2 → 4/3 | Easier | Tide at or above run speed; 0.3–0.4 s spare, not 1.3 s |
| 003·1 Lift | L3 S1 · D3 · 2/1 | D2 · looping lift · shake, loop | 1/1 → 1/0 | **Much easier** | Restore the pillar that rises and pushes back after the shaft |
| 003·2 Tunnel Pusher | L3 S2 · D4 · 4/3 | D3 · pusher · 0.4 s shake + grind, ≥ 1.3 s | 2/2 → 1/1 | **Much easier** | Growing pit ahead plus a silent pusher behind; 6–8 f takeoff |
| 003·3 Rail Stones | L3 S3 · D5 · 5/4 | D3 · 4 stones · 0.3 s shakes, rail | 1/3 → 4/2 | Easier | Fast sinks without a shake; restore "one block, three jobs" |
| 003·4 Ride and Dodge | L3 S4 · D3 · 2/1 | D4 · ride + 2 drops · 0.35 s shakes, windows 10–12 f | 1/1 → 3/2 | **Harder** | Keep. Close W01-001 without widening |
| 003·5 Closing Wall | L3 S5 · D5 · 4/3 | D4 · wall, bridge, pillar · slow wall, dust | 2/2 → 3/2 | **Much easier** | Wall faster than walking; pillar on the landing with no dust |
| 004·1 Ember Trail | L4 S1 · D2 · 2/1 | D3 · overhang + embers · 0.2 s shake, cracks | 1/1 → 2/2 | About equal | Fix HOLE-01; no cracks memory |
| 004·2 Ember Bridge | L4 S2 · D3 · 3/2 | D3 · 5 hidden stones · every stone marked, flash, kept revealed | 3/3 → 1/1 | Easier | One decoy ember; unmarked vanishing end; no keep_revealed |
| 004·3 Don't Jump Here | L4 S3 · D2 · 1/0 (re-check 2/2) | D3 · jump-triggered slab · slab outline memory | 1/1 → 1/2 | **Harder** | Keep; drop the outline memory |
| 004·4 Stones Under Embers | L4 S4 · D4 · 4/3 | D4 · 4 hidden stones, 1 dodges · wobble 0.4 s + flash 0.4 s | 2/2 → 2/2 | Easier | The dodge fires on the jump press, with no wobble or flash |
| 004·5 Embers Bite | L4 S5 · D6 · 5/5 | D4 · switch ember, drifting hazards, cure · red with a cross, avoidable | 2/2 → 3/2 | **Much easier** | Progress-triggered bite and drift that cannot be skipped by hopping one ember |
| 005·1 Mirror Line | L5 S1 · D2 · 2/1 | D3 · reverse line · arrows swap, cue, 8 safe tiles | 1/1 → 1/0 on touch | **Much easier** | No arrow swap; reversed from the spawn with 2 safe tiles |
| 005·2 Off-beat | L5 S2 · D3 · 2/1 | D3 · reversed + calm line · arrows swap | 1/1 → 2/1 on touch | Easier | No arrow swap; the calm line becomes a surprise flip |
| 005·3 Jump Switch | L5 S3 · D5 · 8/5 | D4 · jump remap + unlinked row · twitch, grooves, green line | 2/3 → 2/2 | Easier | No grooves; a lift delay; the hidden fourth row appears late; reversal kept |
| 005·4 Spring Legs | L5 S4 · D4 · 1/0 | D4 · jump strength ×3 lines · cue | 1/1 → 2/2 | **Harder** | Keep; the cue appears only on crossing |
| 005·5 Flip Lines | L5 S5 · D6 · 7/6 | D5 · 4 flip lines · drawn lines, cue, arrows swap | 1/2 → 1/0 on touch | **Much easier** | Undrawn lines (shown after the first death at most); no arrow swap; fix W01-002 |

### 6.2 Stage records

Each record answers the fields the user asked for:
- **Ref:** the original mechanic and difficulty;
- **Ours:** the current mechanic and difficulty;
- **Traps / layers**, **Surprises**, **Demands** (reflex / timing / thinking);
- **Hints that expose the answer**;
- **Simplified or removed** from the reference;
- **Bugs**;
- **Rating**;
- **Proposal**.

Attempts and deaths are in §6.1 and §6.3.

#### Level 001 — The Floor Lies

**001·1 Soft Ground ← L1 S1**
- **Ref:** a plain corridor. A floor tile one tile ahead of a grounded runner opens ≈ 0.38 s before he arrives. An early jump lands before it and it still opens. Naive play dies (today: walked in at full speed; cleared on attempt 2 with a jump as it opened). D2.
- **Ours:** a harmless 12 pt dip, then a 3-tile strip that drops only if Nib is **grounded inside it** and only after a **0.9 s** shake. A walker crosses in 0.44 s. D1, naive survives.
- **Traps / layers:** 2 traps (one harmless), 1 weak layer. **Surprises:** the dip (a face, no harm). **Demands:** none; walking clears it.
- **Hints:** a 0.9 s crack and creak, cracks remembered, the surprise face on the dip.
- **Simplified:** the proximity look-ahead and the forced reaction.
- **Bugs:** HOLE-01 (strip), HOLE-03 (dip).
- **Rating:** much easier.
- **Proposal:**
  - Remove the dip.
  - Look-ahead drop: zone 1–1.5 Nib widths ahead of a grounded runner, no shake. The 2-tile hole is open ≈ 0.3 s before arrival.
  - Second beat (new): the tile after the hole drops if the player lands on it **from a jump**, so a panic jump is punished and a timed jump wins.

**001·2 Landing Lies ← L1 S2**
- **Ref:** the first hole opens ≈ 4 tiles ahead (≈ 0.85 s at run speed); the second tile drops **as the player lands** in front of the door. Clearing it needs two jumps back to back. Today: 1 death (walked in), then a clear with a double jump.
- **Ours:**
  - ledge B's front cracks 0.35 s after landing (run on);
  - on top, 2 tiles drop ahead with a 0.1 s shake, leaving a 48 pt hole against a 122 pt jump.
  - D1.
- **Traps / layers:** 2/2 vs 2/2. **Demands:** keep moving, then one easy hop.
- **Hints:** the 0.35 s shake and creak; cracks remembered.
- **Simplified:** the landing-spot drop is now a cracking ledge with a warning, and no back-to-back jump is needed.
- **Bugs:** HOLE-01 (both), W01-003 (close).
- **Rating:** easier.
- **Proposal:**
  - The first drop opens ahead (no shake).
  - The second fires on the landing spot of the natural escape jump. Its zone is the landing column, and it fires when the jump begins (an airborne zone).
  - Holes ≥ 3 tiles under the new physics, or ≥ 4 tiles with the current physics.

**001·3 Moving Hole ← L1 S3**
- **Ref:** a visible 2-tile pit slides ≈ 2.5 tiles toward the player at ≈ 330 px/s when he comes within ≈ 2 tiles, with no delay. Today a late jump was lucky (cleared first try). The research run took 4 tries and 3 deaths. D3.
- **Ours:** two identical pits; the near one slides 6 tiles left after a **0.35 s grind**, over **0.6 s**. D2.
- **Traps / layers:** 1 trap, 2 layers (a decoy pit is new and good). **Demands:** stop and watch.
- **Hints:** the grind and slow travel give ≈ 1 s to react; the rail memory.
- **Simplified:** the slide speed and the lack of delay.
- **Bugs:** none.
- **Rating:** easier.
- **Proposal:**
  - No delay, a slide of ≤ 0.3 s to the natural landing spot.
  - Second beat: the decoy pit by the door also slides, but **away** from the player once he is airborne. Its rule is the reverse of the first pit's.
  - No rail memory.

**001·4 Don't Stop ← L1 S4**
- **Ref:** the tile in front of the spawn drops on the first step (instant surprise). After that, the floor collapses in a wave at **≈ 1.47× run speed** that starts ≈ 0.95 s late and is ≈ 20 px behind the player at the door. Today: 1 death, then a clear.
- **Ours:** two waves at **0.8× run speed** with a 0.4 s delay, a stone rest pillar and a spiked slab. D2. Holding right clears it.
- **Traps / layers:** 2/2 → 2/1. **Demands:** none for a player who runs.
- **Hints:** a slow wave, the rest pillar.
- **Simplified:** the spawn drop, the wave speed and the pressure.
- **Bugs:** none.
- **Rating:** much easier.
- **Proposal:**
  - A drop at the spawn.
  - Wave ≥ 1.3× run speed, with a head start sized so that a player who never stops arrives 8–12 f ahead.
  - The rest pillar becomes a lure that sinks after 0.5 s.
  - Keep the ceiling spikes against a panic jump.

**001·5 Last Laugh ← L1 S5**
- **Ref:** the S4 wave at ≈ 1.7× run speed, and the last tile opens ≈ 0.27 s before arrival, so a jump under pressure is needed. Today: 1 death at the final drop, then a clear.
- **Ours:**
  - a climb, then a walkway that cracks for 0.8 s;
  - the door hops in a 0.35 s arc;
  - drop through the hole and steer left past the pit spikes;
  - a dip.
  - D2; naive survives.
- **Traps / layers:** 3/2. **Surprises:** the door hop (good). **Demands:** low.
- **Hints:** 0.8 s cracks; the hop arc in view; the dip.
- **Simplified:** the chase and final drop pressure.
- **Bugs:** HOLE-01 (walkway), HOLE-03 (dip).
- **Rating:** much easier.
- **Proposal:**
  - The walkway collapses as a wave behind Nib.
  - The door hops **while he is airborne** on the last jump.
  - The new door spot has a final look-ahead drop in front of it.
  - Three beats in about 4 s.

#### Level 002 — Reactive Hazards

**002·1 Jump Bait ← L2 S1**
- **Ref:** set 2 slides ≈ 1 tile toward the landing point while the player is airborne. The counter is a longer run-up. D3, 3/2.
- **Ours:** a row slides +4 tiles when jump is pressed in its zone. The counter is a bait hop. The row leaves a groove; a static twin follows. D2.
- **Traps / layers:** 2/1 → 2/1. **Demands:** one idea, no timing.
- **Hints:** the groove shows the full travel after one try; a 12 pt spike against a 78 pt jump.
- **Simplified:** the slide amount is visible after one death.
- **Bugs:** none.
- **Rating:** easier.
- **Proposal:**
  - No groove.
  - The row's fixed target is the natural running-jump landing spot.
  - A second identical row 3–4 tiles on reacts to a **hop** (not a run-jump), so the bait trick learned on row 1 kills on row 2.

**002·2 Two Minds ← L2 S2**
- **Ref:** a **3-tile-high corridor** and three identical sets: advance on approach, slide under the jump, creep away and then slide to the landing. Three different takeoff distances are needed. D5, 15/12, the hardest stage of the batch.
- **Ours:** open sky, two rows. Row A twitches 0.15 s, then advances. Row B runs away. Both leave grooves. Windows 21 f. D2.
- **Traps / layers:** 3/3 → 2/2. **Demands:** stop once.
- **Hints:** the twitch, the grooves, unlimited headroom.
- **Simplified:** the low ceiling, the third rule and the takeoff precision.
- **Bugs:** none.
- **Rating:** much easier.
- **Proposal:**
  - Restore the low ceiling (2.5–3 Nib heights) so the jump arc is short.
  - Three identical rows with three rules (approach, landing-slide, retreat then slide).
  - No twitch, no groove.
  - Target D5; the takeoff windows will be ≈ 6–8 f.

**002·3 Pick a Shaft ← L2 S3**
- **Ref:** a bluff with two shafts, where the visibly spiked one is safe. After a safe landing, a crawler chases the player under a one-tile ceiling. D4, 3/2.
- **Ours:** two shafts; the row follows the shaft Nib falls down. A ledge beside each shaft is an escape. Then two doors, and the near one is fake. D3.
- **Traps / layers:** 2/2 → 3/2. **Demands:** steer while falling, choose a door.
- **Hints:** the escape ledges turn the troll into a choice with no cost.
- **Simplified:** the crawler and its time pressure.
- **Bugs:** none.
- **Rating:** easier.
- **Proposal:**
  - One ledge only, and it is a collapsing ledge.
  - After the landing, a crawler under a low ceiling pushes the player toward the fake door.
  - Keep the fake door as the final beat.

**002·4 Climb Chase ← L2 S4**
- **Ref:** spikes sprout surface by surface behind a climber, slower than a steady climb. D3, 3/1.
- **Ours:** a hidden spike chain (1.3 / 2.5 / 4.0 s) plus a block that shakes for 0.35 s, falls and becomes the only step. D3.
- **Traps / layers:** 1/1 → 2/2. **Demands:** climb, stop once.
- **Hints:** the shake before the block falls.
- **Simplified:** nothing; one beat was added.
- **Bugs:** none.
- **Rating:** about equal.
- **Proposal:**
  - Make the chain one beat tighter (start 0.3 s earlier).
  - The block falls with no shake as Nib lands on P3. It becomes a step only after it lands, so stopping is still forced.

**002·5 Tide ← L2 S5**
- **Ref:**
  - a low corridor; the danger comes from the door;
  - the shelter is a pit behind the spawn;
  - the first death is unavoidable;
  - a second wave chases the player back to the door.
  - D4, 4/1.
- **Ours:** a fake door releases a tide at 110 pt/s (0.67× run) with **1.3 s spare** to reach the deep pit. The shallow pit grows spikes, the step sinks, and the real door hops in. D3.
- **Traps / layers:** 2/2 → 4/3 (good beats). **Demands:** low; plenty of time.
- **Hints:** both pits in plain view, and a slow tide.
- **Simplified:** the timing pressure.
- **Bugs:** W01-004 (step readability, keep).
- **Rating:** easier.
- **Proposal:**
  - Tide ≈ run speed, with 0.3–0.4 s spare.
  - The pits look the same depth; the deep one is only deep once it is entered (a sinking floor).
  - Keep the hopping real door.

#### Level 003 — Moving Blocks

**003·1 Lift ← L3 S1**
- **Ref:** after the player jumps the shaft, a pillar rises ahead and slides back, pushing him in. The answer is to retreat over the shaft. D3, 2/1.
- **Ours:** a friendly looping lift with a shake and a slab in view. A miss costs time, not a life. D2, naive survives.
- **Traps / layers:** 1/1 → 1/0. **Demands:** none.
- **Hints:** the shake, the loop, the slab in view.
- **Simplified:** everything that kills.
- **Bugs:** none.
- **Rating:** much easier.
- **Proposal:**
  - Restore "the floor beyond the honest hazard attacks": the pillar rises on the landing side with no shake and pushes back.
  - New second beat: the retreat spot itself sinks 1 s later, so the player must jump back over at once.

**003·2 Tunnel Pusher ← L3 S2**
- **Ref:** a pit grows ahead while a block rises behind and pushes. A late takeoff of ≈ 60 ms is the only answer. D4, 4/3.
- **Ours:** in a low tunnel, a block shakes for 0.4 s, grinds, and takes ≥ 1.3 s to reach a dip that serves as shelter. 30 f window. D3.
- **Traps / layers:** 2/2 → 1/1. **Demands:** go to the dip and wait.
- **Hints:** the shake, the grind and the long lead.
- **Simplified:** the growing pit and the late takeoff.
- **Bugs:** none.
- **Rating:** much easier.
- **Proposal:**
  - Restore the growing pit ahead and the silent pusher behind.
  - Takeoff window 6–8 f with the new physics.
  - Keep the dip as a lure that fills.

**003·3 Rail Stones ← L3 S3**
- **Ref:** one block pushes back, then charges forward (it is one tile tall, so it can be jumped), then parks as the step for the jump. D5, 5/4.
- **Ours:** four stones over a spike pit. Three sink over 2 s after a 0.3 s shake; stone 3 rises and carries Nib. A rail is remembered. D3.
- **Traps / layers:** 1/3 → 4/2. **Demands:** patience.
- **Hints:** a shake on every stone, the slow sink, the rail.
- **Simplified:** the threats from behind; the block's three verbs.
- **Bugs:** none.
- **Rating:** easier.
- **Proposal:**
  - Sinks of ≤ 0.5 s with no shake.
  - Stone 3 is identical but rises only after a 0.4 s stand, so the player must **stop on a stone that looks like it will sink**.
  - Add a pusher that charges along the stone line once.

**003·4 Ride and Dodge ← L3 S4**
- **Ref:** a pusher becomes a ride across a gap, with a timed exit; the ride itself is passive. D3, 2/1.
- **Ours:** an active ride with two ceiling drops to dodge (10 / 12 f windows), then a timed exit before the block sinks. D4.
- **Traps / layers:** 1/1 → 3/2. **Demands:** reflex and timing.
- **Hints:** a 0.35 s shake per cluster.
- **Bugs:** none (W01-001 is not a bug under the new direction).
- **Rating:** harder.
- **Proposal:** keep. Shorten the shakes to 0.2 s and keep the windows. Close W01-001 without widening.

**003·5 Closing Wall ← L3 S5**
- **Ref:** a full-height wall advances a little faster than walking. A pillar shoots up on the far side of the shaft exactly where a jump would land. D5, 4/3.
- **Ours:** a slow wall (60 pt/s, 7.3 s to the pit) that shakes for 0.5 s; a bridge block; a pillar that puffs dust before it rises. D4.
- **Traps / layers:** 2/2 → 3/2. **Demands:** wait, hop.
- **Hints:** the slow wall and the dust.
- **Simplified:** the pressure and the landing blocker surprise.
- **Bugs:** none.
- **Rating:** much easier.
- **Proposal:**
  - Wall ≥ walking speed.
  - The pillar rises on the landing spot as the player takes off (an airborne zone), with no dust.
  - Keep the bridge, but it leaves 1 s after it arrives.

#### Level 004 — One Object, Multiple Meanings

**004·1 Ember Trail ← L4 S1**
- **Ref:** a pickup trail as bait; a shaft opens under it. D2, 2/1.
- **Ours:** embers with real value; the overhang under the floating embers drops a lander (0.2 s shake); a running jump collects them. D3.
- **Traps / layers:** 1/1 → 2/2. **Demands:** a choice and one jump.
- **Hints:** the crack memory.
- **Bugs:** HOLE-01 (overhang).
- **Rating:** about equal.
- **Proposal:** fix HOLE-01, remove the crack memory, and add a look-ahead drop at the jump's landing spot for a greedy second jump.

**004·2 Ember Bridge ← L4 S2**
- **Ref:** an invisible bridge marked by the trail. An invisible wall says "jump", and the end vanishes with no warning. D3, 3/2.
- **Ours:** five hidden stones, each marked by an ember. They flash on contact and decay at 0.85 s each, blinking first, and stay revealed after a death. D3.
- **Traps / layers:** 3/3 → 1/1. **Demands:** a steady rhythm.
- **Hints:** every stone marked, the flash, keep_revealed, the blink before vanishing.
- **Simplified:** the invisible wall and the vanishing end.
- **Bugs:** none.
- **Rating:** easier.
- **Proposal:**
  - One ember marks nothing (a decoy).
  - The last stone vanishes unmarked as the player approaches.
  - Add an invisible wall at the start.
  - No keep_revealed; decay at ≤ 0.6 s per stone.

**004·3 Don't Jump Here ← L4 S3**
- **Ref:** a breather: a jump under the raised pickup drops the floor, and walking is safe. D2.
- **Ours:** a jump-triggered slab hidden in the ceiling, with a bait route. D3.
- **Traps / layers:** 1/1 → 1/2. **Demands:** reading.
- **Hints:** the slab outline memory.
- **Bugs:** none.
- **Rating:** harder.
- **Proposal:** keep; remove the outline memory.

**004·4 Stones Under Embers ← L4 S4**
- **Ref:** invisible stones under the pickups; the last stone dodges with no warning; jump-length control is needed. D4, 4/3.
- **Ours:** four hidden stones. The last one wobbles for 0.4 s, slides and flashes 0.4 s at its new spot. Stones are kept revealed. D4.
- **Traps / layers:** 2/2 → 2/2. **Demands:** short hops.
- **Hints:** the wobble, the flash, keep_revealed.
- **Simplified:** the unannounced dodge.
- **Bugs:** none.
- **Rating:** easier.
- **Proposal:** the dodge fires on the jump press toward stone 4 (an airborne zone), with no wobble and no flash. The new spot is seen only by landing on it.

**004·5 Embers Bite ← L4 S5**
- **Ref:** in this stage pickups kill on touch, with no sign. Reaching the top of the third staircase starts all of them drifting and wrapping around the screen. D6, 5/5.
- **Ours:** one switch ember at the spawn turns the others red with a cross, drifting on fixed lanes. Hopping over the switch leaves the whole route harmless; a cure ember is offered. D4.
- **Traps / layers:** 2/2 → 3/2. **Demands:** low if the switch is avoided.
- **Hints:** red with a cross; the avoidable switch; the cure.
- **Simplified:** the forced bite and the progress-triggered drift.
- **Bugs:** none.
- **Rating:** much easier.
- **Proposal:**
  - Embers bite from the start of the stage, with no colour change before the first death.
  - The drift starts at a progress line and cannot be skipped.
  - Keep the cure as the only way to make the final stretch safe.

#### Level 005 — Control Rules

**005·1 Mirror Line ← L5 S1**
- **Ref:** reversed from the first frame; a few tiles on a pillar. D2, 2/1.
- **Ours:** a drawn line, a cue over Nib, **touch arrows that swap**, then eight safe tiles. D3.
- **Traps / layers:** 1/1 → 1/0 on touch. **Demands:** none on touch.
- **Hints:** the arrow swap (HINT-01), the cue, the line.
- **Simplified:** the surprise.
- **Bugs:** HINT-01.
- **Rating:** much easier.
- **Proposal:** reversed from the spawn, no line and no arrow swap, 2 safe tiles, then a pit.

**005·2 Off-beat ← L5 S2**
- **Ref:** reversed, with four spike sets on a steady beat; the door has changed side. D3, 2/1.
- **Ours:** reversed with a beat of three gaps, then a green line restores normal controls before a longer gap. D3.
- **Traps / layers:** 1/1 → 2/1 on touch. **Demands:** a rhythm.
- **Hints:** the arrow swap, the drawn line.
- **Bugs:** HINT-01, W01-006.
- **Rating:** easier.
- **Proposal:** no arrow swap; the green line is undrawn (a surprise flip back to normal mid-rhythm).

**005·3 Jump Switch ← L5 S3**
- **Ref:**
  - jump disabled; the button makes every spike set leap after a short delay;
  - controls reversed;
  - a hidden fourth set appears after the third landing.
  - D5, 8/5.
- **Ours:** the jump is remapped and sinks rows 1–3 for 1.0 s with a visible twitch and a groove. Row 4 is unlinked; a green line gives the jump back. D4.
- **Traps / layers:** 2/3 → 2/2. **Demands:** reading.
- **Hints:** the twitch, the grooves, the green line.
- **Simplified:** the reversal and the late hidden set.
- **Bugs:** none.
- **Rating:** easier.
- **Proposal:**
  - Restore the reversal.
  - The rows move 0.15 s after the press and stay away for 0.5 s.
  - The fourth row appears after the third press.
  - No grooves; no green line (the jump comes back silently).

**005·4 Spring Legs ← L5 S4**
- **Ref:** a fixed super jump and ceiling spike rows; the tunnel exit gives a safe test jump. D4, 1/0.
- **Ours:** gold and green lines switch the jump strength; the last gold line sits under the spiked ceiling. D4.
- **Traps / layers:** 1/1 → 2/2. **Demands:** planning.
- **Hints:** the lines and the cue.
- **Bugs:** none.
- **Rating:** harder.
- **Proposal:** keep; the cue appears only once the line is crossed.

**005·5 Flip Lines ← L5 S5**
- **Ref:** **invisible** one-shot flip triggers just past shafts 1–3, none after shaft 4, and no cue. D6, 7/6.
- **Ours:** four drawn lines, a cue and the arrow swap; the mid-air line is drawn in advance. D5.
- **Traps / layers:** 1/2 → 1/0 on touch. **Demands:** reading only.
- **Hints:** the lines, the cue, the arrow swap.
- **Simplified:** the invisibility and the "not every shaft" twist.
- **Bugs:** HINT-01, W01-002.
- **Rating:** much easier.
- **Proposal:**
  - Lines are not drawn before the first death; after it, only the crossed line is drawn.
  - Restore "no flip after the last shaft".
  - No arrow swap; fix W01-002.

### 6.3 Playtest data — player vs tool

| Stage | Reference: tool attempts / deaths (research) | Reference: tool today | Ours: tool (bot solution / wrong moves that die) | Ours: user (returning player, phone) |
|---|---|---|---|---|
| L1/001 · 1–5 | 4/3 · 4/3 · 4/3 · 2/1 · 2/1 (16/11) | 2/1 · 2/1 · 1/0 · 2/1 · 2/1 (9/4) | 1/0 each; wrong moves 1 · 2 · 1 · 2 · 1 | see below |
| L2/002 · 1–5 | 3/2 · 15/12 · 3/2 · 3/1 · 4/1 (28/18) | — | 1/0 each; wrong moves 2 · 1 · 2 · 2 · 1 | see below |
| L3/003 · 1–5 | 2/1 · 4/3 · 5/4 · 2/1 · 4/3 (17/12) | — | 1/0 each; wrong moves 1 · 1 · 2 · 2 · 1 | see below |
| L4/004 · 1–5 | 2/1 · 3/2 · 1/0 · 4/3 · 5/5 (15/11) | — | 1/0 each; wrong moves 1 · 2 · 1 · 1 · 1 | see below |
| L5/005 · 1–5 | 2/1 · 2/1 · 8/5 · 1/0 · 7/6 (20/13) | — | 1/0 each; wrong moves 1 · 1 · 2 · 2 · 2 | see below |

**User session, 2026-12-14 08:58–09:03 (phone, touch, passive 5 fps capture, no ADB input).** The user had played these stages before, so this is returning-player data.

| Measure | Result |
|---|---|
| All 25 stages | Cleared in **about 5 minutes of play**, including transitions |
| Stage clear time (from the capture) | Mostly **4–10 s**; longest 004·5 (≈ 19 s), 005·4 (≈ 16 s), 005·5 (≈ 15 s), 003·3 (≈ 14 s) |
| Deaths seen | **≈ 5–6 in the 22 captured stages**: 001·2 (1, confirmed frame by frame: fell off the cracking ledge and respawned), 003·3 (1), 004·5 (1), 005·2 (1, maybe 2), 005·5 (1) |
| Not captured | 002·2–002·4: the ADB link dropped for about 27 s (a test run on the Mac restarted the ADB server). The user cleared all three inside that window |

Per stage, captured (deaths · clear time):
- **001:** 0 · 4 s, 1 · 10 s, 0 · 6 s, 0 · 6 s, 0 · 10 s.
- **002:** 0 · 7 s; not captured; not captured; not captured; 0 · 13 s.
- **003:** 0 · 6 s, 0 · 7 s, 1 · 14 s, 0 · 7 s, 0 · 7 s.
- **004:** 0 · 5 s, 0 · 8 s, 0 · 5 s, 0 · 7 s, 1 · 19 s.
- **005:** 0 · 6 s, 1–2 · 12 s, 0 · 8 s, 0 · 16 s, 1 · 15 s.

How deaths were counted: the HUD's death counter was compared frame by frame, and the result was checked by eye on contact sheets. At 5 fps a death followed by a respawn within one frame could be missed, so the counts are a lower bound.

Comparison:
- The reference took the tool **96 attempts and 65 deaths** for L1–L5. Even L1 alone, replayed today with full knowledge of the solutions, cost 4 deaths in 9 attempts.
- Our batch cost a returning human about **one death per four stages**, at roughly 7 s per stage.
- This matches the user's report and the ratings in §6.1.

Lifetime counters in the save (`deaths` per level: 82, 176, 42, 17, 22) include the M7 death soak and earlier tool runs, so they are **not** used here.

---

## 7. Global upgrade proposals

### 7.1 Movement (needs the user's decision; changes global physics)

> **Update (R1.1, 2026-12-14):** the user did not approve P-A as is. [WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md](WORLD_01_GAMEPLAY_SCALE_AND_PHYSICS_REPORT.md) re-measures the reference and proposes **P-S**, which confirms P-A's arc but adds acceleration, turnaround, jump cut, coyote time and buffer, collision sync, geometry, trap-speed and camera rules.

| Option | What changes | Effect | Cost |
|---|---|---|---|
| **P-A · Match the reference in Nib units (recommended)** | Apex ≈ 1.6 Nib heights = **62 pt**; air time **≈ 0.46 s** (gravity ≈ 2340 pt/s², jump velocity ≈ −540 pt/s); run **≈ 230–245 pt/s**; running jump ≈ 110 pt (≈ 4.6 tiles); coyote and buffer unchanged | The quick, tense hop of the reference; less "think in the air"; less reaction time for proximity traps. Hazards and gaps are then sized in "reference tiles" (2 of our tiles) | `PlayerTuning`, the physics suite, all 25 stages re-validated (bot scripts and windows), Pencil boards re-annotated. Nib's sprite, size and hitbox stay unchanged (user rule) |
| P-B · Keep the physics, constrain the geometry | Lower ceilings everywhere (2.5–3 Nib), holes ≥ 4 tiles, taller hazards (2-row spikes), faster traps | Harder, but the jump still floats for 0.74 s; the user's "time to think in the air" remains | Stage data only |
| P-C · Half way | Air time 0.55 s, apex 70 pt, run 200 pt/s | A compromise | As P-A |

The reference ratio cannot be matched **in tiles** without shrinking Nib, because Nib is 1.6 tiles tall and the reference apex is 1.3 tiles. Nib's size is protected, so P-A matches the reference in Nib heights and treats one reference tile as two of ours.

### 7.2 Warning, memory and assist policy (replaces "Troll First, Fair Second" as applied)

1. **Before:** a trap looks like ordinary terrain. (Unchanged.)
2. **At the trigger:** a tell is optional. If there is one, it lasts **≤ 0.15 s** for a proximity or chase trap, and it must not leave enough time to react comfortably. Shakes of 0.3–0.9 s are removed.
3. **Memory:** off by default. Allowed only where a trap moves to a target the player cannot see during the death (for example a slide of more than 4 tiles). No `keep_revealed` for hidden routes.
4. **Rule states:** no arrow swap, ever. A rule cue on Nib appears only **after** the first death caused by that rule, and lines are not drawn in advance.
5. **Surprise budget:** first-try deaths are allowed (they are the genre). Each death must show its cause **at the moment of death**: the player sees what moved.
6. **Never:** randomness, softlocks, collision errors, unstable input, or traps that track the player continuously. A relocation goes to a fixed target.

### 7.3 Per-stage work

Each row of §6.1 and each proposal in §6.2. No stage is redesigned before the user approves this audit.

---

## 8. Proposed difficulty curve, Level 001–020

Reference D, from the research:

| Ref level | L1 | L2 | L3 | L4 | L5 | L6 | L7 | L8 | L9 | L10 |
|---|---|---|---|---|---|---|---|---|---|---|
| D range | D2–D4 | D3–D5 | D3–D5 | D2–D6 | D2–D6 | D2–D5 | D3–D5 | D3–D5 | D3–D6 | D3–D4 |

L11–L20 have not been researched. Their ranges below are provisional, to be fixed at each batch's Research Gate.

**Rule:** each of our levels matches or exceeds its reference level. Its **lowest** stage is at least the reference's lowest + 1, its **top** stage at least the reference's top. A breather is allowed, but never below the reference's breather.

| Level | Old target | **Proposed** | Notes |
|---|---|---|---|
| 001 The Floor Lies | D1–D2 | **D3–D4** | s1 D3, s4 / s5 D4 |
| 002 Reactive Hazards | D2–D3 | **D3–D5** | s2 is the spike stage (D5), like the reference |
| 003 Moving Blocks | D2–D4 | **D3–D5** | s4 can stay D4 |
| 004 One Object | D3–D4 | **D3–D6** | s3 is the breather (D3), s5 D6 |
| 005 Control Rules | D3–D5 | **D4–D6** | s4 D4, s5 D6 |
| 006–010 (Batch 2) | D2–D4 (draft) | **D4–D6** | Reference L6–L10 is D2–D6 |
| 011–015 | D3–D5 (draft) | **D5–D6** (provisional) | — |
| 016–019 | D4–D5 (draft) | **D5–D7** (provisional) | — |
| 020 Boss | D5–D6 | **D6–D7** | — |

Changes this needs in [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md) once approved:
- **Tier windows:** D1 ≥ 12 f, D2 ≥ 10 f, D3 ≥ 8 f, D4 ≥ 7 f, D5 ≥ 6 f, D6–D7 ≥ 5 f. The hard floor is 5 f for **one** precise action per stage; anything tighter stays forbidden.
- **Tier steps:** drop the "≤ 1 tier between neighbouring stages" rule; allow +2 inside a level.
- **Chase speed:** drop "a collapse wave is slower than run speed"; replace it with "a chase wave has a fixed head start, and a never-stopping player wins by ≥ 6 f".
- **Surprise budget:** replace the old budget with §7.2.
- **Expected deaths:** re-calibrate from human playtests, not the tool.

This document records the proposal. [DIFFICULTY_SYSTEM.md](DIFFICULTY_SYSTEM.md) is not rewritten until the user approves it; it only carries a pointer to this audit.

---

## 9. Decisions for the user

1. **Movement:** P-A (recommended), P-B or P-C (§7.1).
2. **Assist policy** (§7.2): no arrow swap, tells ≤ 0.15 s or none, memory off by default, cue only after the first death.
3. **Curve** (§8): approve the new ranges for 001–005 and the provisional ones for 006–020.
4. **Defect fixes** (§4): HOLE-01 (floor leaves Nib at once), HOLE-02 (hole edge), HOLE-03 (remove or convert the dip), HINT-01 (no arrow swap), W01-002 (flip beats held input). Close W01-001 and W01-003.
5. **Scope of the rework:** all 22 stages rated "much easier", "easier" or "about equal"; 003·4, 004·3 and 005·4 get only the light changes in §6.2.
6. **Order:** physics and engine fixes first, then the Pencil redesign of the 25 boards for approval, then Godot. Phase 4.2 resumes after the rework is approved.

---

## 10. Evidence files

- Hole audit suite: [tests/suites/test_22_hole_audit.gd](../tests/suites/test_22_hole_audit.gd).
  - 6 tests, 142 checks, all green.
  - HOLE-01 is listed in `OPEN_BUGS`, so its test asserts that the defect still reproduces until the fix lands.
- Reference replay (2026-12-14, runs `RC-JUMP`, `RC2-L1S1`…`RC2-L1S5`): QaPlay captures are kept on the Mac only, as research evidence, and are not committed (anti-clone rule). The measured numbers are in §3.1–3.2.
- User playtest: a passive capture at 5 fps on the phone (QaPlay with a wait-only script: capture only, no key events), frames kept on the Mac only. The OPPO phone has no `screenrecord`.
