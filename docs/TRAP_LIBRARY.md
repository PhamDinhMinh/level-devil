# Trap Library

Board: **07 Trap Library**. It holds 32 traps, each drawn in three states (**Before / Triggered / After**) with notes for trigger, behaviour, counterplay, difficulty and combos.
Runtime model: every trap is a `TrapDef` resource plus a trap scene under `res://traps/`. Triggers are Area2D on physics layer **L5 Trigger** (mask L2 Player). Hazards are on **L3 Hazard**. Every trap implements `reset()` for instant respawn.

## Design rules

1. **Before** looks identical to safe terrain, or to a real door or checkpoint. Visual tells are reserved for safe routes.
   - **World 01 batch 1 (2026-12-10): troll first, fair second.**
     - The warning comes when the trap fires (crack, twitch, grind, wobble; ≥ 0.35 s at D1–D2).
     - After the first trigger, a memory mark (`memory_mark`) stays for the rest of the stage visit.
     - Rule lines and cues of `control_rule` stay visible while active.
2. A trap is surprising once and then readable. After the first death the counterplay must be obvious.
3. Early worlds use at most one new surprise per screen.
4. Every trap fully resets on respawn (stage `reset()`), so there is no persistent "after" state across deaths unless noted.
5. Reduced Motion: Screen Flip becomes a fade, shakes are halved and Camera Trick pans are instant.

## Catalogue

| # | Trap | Trigger | Behaviour (Triggered → After) | Counterplay | Difficulty / use | Combos |
|---|---|---|---|---|---|---|
| 01 | **Hidden Spikes** | Player enters 1-tile zone ahead | Spikes pop from floor in 0.08s, retract after 1.2s | Wait for retract, or jump early after first reveal | Very high · core troll | Fake floor, delayed, fake exit |
| 02 | **Rising Spikes** | Zone or timer | Whole floor strip rises 24pt/s until fully armed | Cross before full height / use platforms | High | Chasing hazard, low gravity |
| 03 | **Falling Spikes** | Player passes under (x-aligned) | Ceiling spike detaches, falls 900pt/s, embeds in floor | Bait it: step in & back out, then pass | High | Delayed trap, chain reaction |
| 04 | **Moving Spikes** | Always active (patrol) or zone-started | Spike unit slides along a path, ping-pong 80pt/s | Time a jump over at the far end | High | Moving platform, conveyor |
| 05 | **Collapsing Floor** | Player stands on segment | Segment shakes 0.25s then drops away | Sprint across without stopping / jump over | Very high · Level 001 | Hidden spikes in pit, fake safe zone |
| 06 | **Fake Floor** | Contact (no delay) | Tile is non-solid art; player drops through | Remember it; tiles reappear after reset | High | Invisible platform, teleport |
| 07 | **Falling Ceiling** | Zone under ceiling | Ceiling section drops to floor & stays (crush = death) | Cross after it lands; it becomes a step | Medium-high | Crushing wall, chain |
| 08 | **Crushing Wall** | Zone midway in corridor | Walls slam together in 0.35s | Run through fast / exploit pause before slam | Medium | Disabled jump, speed change |
| 09 | **Falling Block** | Player x within block shadow | Block above screen drops; becomes terrain | Bait & retreat; then use as step | High | Chain reaction, plate |
| 10 | **Moving Block** | Zone / switch | Block slides horizontally pushing player into hazard | Jump on top of it | Medium | Spikes, pits |
| 11 | **Disappearing Platform** | Touch or fixed timer | Blinks 3× (0.45s) then vanishes 1s | Keep moving; read the blink | High | Invisible platform |
| 12 | **Reversed Controls** | Invisible zone | Left/Right swapped while inside (HUD arrows swap + flash) | Read HUD, invert inputs | Medium | Moving exit, chasing hazard |
| 13 | **Disabled Jump** | Zone before a gap | Jump input ignored inside zone (HUD jump greys out) | Find alternate route (spring/ledge) | Low-medium | Spring, one-way |
| 14 | **Fake Exit** | Enter door | Door crumbles revealing spikes | Real exit elsewhere — look up/around | High | Moving exit, teleport |
| 15 | **Moving Exit** | Player within 2 tiles | Door hops away (max 3 hops) to new anchor | Approach from other side / corner it | Very high · Level 001 | Fake exit, gravity |
| 16 | **Teleport Trap** | Invisible zone near goal | Player blinks back to an earlier point | Find & avoid the zone (jump over) | Medium | Fake exit |
| 17 | **Gravity Flip** | Zone / orb | Gravity inverts; player walks on ceiling | Plan route for both orientations | Medium | Screen flip, spikes |
| 18 | **Low Gravity** | Zone | gravity × 0.45 → floaty, overshoots | Short taps; land on small ledges | Medium | Rising spikes, ceiling spikes |
| 19 | **High Gravity** | Zone | gravity × 1.7 → short jumps | Jump closer to edge | Medium | Gaps |
| 20 | **Sudden Speed Change** | Zone | Run speed × 2 (or × 0.4) for 1.5s | Release input / jump early | Medium | Pits, spikes |
| 21 | **Fake Safe Zone** | Player stops ≥ 0.5s | Calm area arms spikes once player relaxes | Don’t idle; keep moving | Medium | Fake victory |
| 22 | **Invisible Platform** | — | Solid but unrendered; outline revealed after use/death | Test with careful steps | Medium | Fake floor |
| 23 | **Chasing Hazard** | Zone start | Spike wall advances 120pt/s; speeds on screen-edge | Keep momentum; no backtracking | High | Speed change, collapsing floor |
| 24 | **Delayed Trap** | Zone + delay 0.6–2s | Trap fires after player thinks they’re safe | Keep moving after a ‘safe’ pass | High | Any trap |
| 25 | **Chain Reaction Trap** | Prior trap event | One trap’s outcome triggers the next (signal chain) | Learn the sequence; trigger from safety | Medium | Everything |
| 26 | **Camera Trick** | Zone | Camera lags / pans away so a hazard enters view late | Slow down near pans | Low-medium | Hidden spikes |
| 27 | **Screen Flip** | Zone | Viewport flips vertically 0.3s (Reduced Motion: instant fade) | Controls stay the same; trust them | Low (sparingly) | Reversed controls |
| 28 | **Fake Victory** | Enter door | Fake ‘Stage Clear’ banner 0.8s, then floor drops | Real exit is further on | Low · finale only | Fake exit |
| 29 | **Expanding Obstacle** | Zone | Block grows 1 tile per 0.3s toward player | Pass early or find gap above | Medium | Crushing wall |
| 30 | **Shrinking Platform** | Contact | Platform shrinks from both ends 24pt/s | Jump off quickly | Medium | Disappearing platform |
| 31 | **Fake Checkpoint** | Touch flag | Flag is a disguised spring launching player upward | Avoid flags in suspicious spots (sparingly!) | Low | Ceiling spikes |
| 32 | **Runaway Key** | Player within 1.5 tiles | Key hops away to set anchors; grabbable mid-hop | Corner it or jump at apex | Medium | Moving exit, locked door |

## Used in Level 001

| Stage | Trap(s) |
|---|---|
| 01 First Steps | "Nervous Floor": a harmless tutorial variant of Collapsing Floor (#05) that sinks 12 pt |
| 02 Trust Issues | Collapsing Floor (#05) |
| 03 Hidden Danger | Hidden Spikes (#01) |
| 04 Runaway Exit | Moving Exit (#15), 2 hops |
| 05 The Final Trick | Fake Exit (#14) + Hidden Spikes (#01) under the fake door |

See [LEVEL_001_DESIGN.md](LEVEL_001_DESIGN.md) for coordinates and Godot notes.
