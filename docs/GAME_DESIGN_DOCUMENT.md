# Game Design Document — Level Devil 2 (working title)

> Phase 1 · Game Design & Visual Foundation. Source of truth for visuals: `design/level-devil.pen` (boards 00–35).
> The working title is a config value (`app_name`, see [GODOT_IMPLEMENTATION_PLAN.md](GODOT_IMPLEMENTATION_PLAN.md)). It is never baked into artwork. Package ID and bundle ID are **not decided**.

## 1. Summary

| Item | Value |
|---|---|
| Genre | 2D troll platformer: short single-screen stages with surprise traps |
| Inspirations (not copied) | Minimal troll-trap platformers, saga-style level maps, fantasy pixel RPG world maps |
| Engine | Godot 4.x, GDScript (Phase 2+) |
| Platforms | Android, iOS. Landscape only, both orientations |
| Reference viewport | 844 × 390 pt (19.5:9) |
| Performance | 60 FPS target (30 FPS with Battery Saver), offline-first |
| Content (Phase 1 scope) | 10 worlds × 20 levels × 5 stages = 200 levels / 1000 stages |
| Scalability target | 500–1000 levels (25–50 worlds) without architectural change |
| Detailed in Phase 1 | Level 001 only (5 stages, boards 29–33) |

## 2. Pillars

1. **Instant, fair trolling.** Every trap surprises once and is readable forever. Death leads to an instant respawn (≤ 0.65 s) with no Game Over dialog.
2. **Minimal gameplay, rich journey.** Stages are flat, minimal pixel art. The adventure maps carry the fantasy and the sense of progress.
3. **Data-driven scale.** Worlds, levels, stages, traps and locales are all data resources.
4. **Mobile-first comfort.** Thumb-friendly landscape controls, safe areas, remappable layout, accessibility toggles and local saves.

## 3. Core loop

```
World Map ─tap node─▶ Level (5 stages) ─clear stage 5─▶ Level Complete ─▶ Map (next node unlocks)
                       │  ▲
                       ▼  │ die → flash → pixel burst → respawn at stage spawn (≤0.65s)
                     Stage n
```

- A **Level** is 5 **Stages**. Clearing a stage enters the next one directly through a 0.9 s door/iris transition.
- Progress inside a level is saved per stage. Leaving keeps completed stages, and the player resumes at the next one.
- A level is complete after Stage 5, which unlocks the next level node. Boss level (Lv 20 of each world) completion opens the gate to the next world.
- Chests sit on the map at Lv 5, 10 and 15 of every world. In Phase 1 they are visual or state only, with no economy.

## 4. Player

Character "Nib": 10 × 13 art px (30 × 39 pt), with a scarf as the single red accent. See [PLAYER_SPECIFICATION.md](PLAYER_SPECIFICATION.md).
Controls: Move Left, Move Right, Jump (variable height). No wall-jump, dash or attack in Level 001.

## 5. Traps

There are 32 traps in the library (board 07, [TRAP_LIBRARY.md](TRAP_LIBRARY.md)). Each one is documented with Before / Triggered / After states, trigger, behaviour, counterplay, difficulty and combos.
Design rules:
- Traps look like safe tiles until triggered. The troll is in the behaviour data, not in the visuals.
- Visible tells are used only for safe routes (springs, platforms). Hazards never need memorisation of more than one surprise per screen in early worlds.
- Each world introduces 3–4 trap families (see board 08 / [WORLD_MAP_DESIGN.md](WORLD_MAP_DESIGN.md)).

## 6. Worlds

| # | World | Levels | Trap flavour |
|---|---|---|---|
| 01 | Green Kingdom | 001–020 | Collapsing floors, hidden spikes, runaway exit, fake floors (tutorial) |
| 02 | Mystic Forest | 021–040 | Disappearing / invisible platforms, teleport, delayed traps |
| 03 | Lost Desert | 041–060 | Falling blocks, conveyors, fake exits, crushing walls |
| 04 | Frozen Kingdom | 061–080 | Slippery floors, falling icicles, shrinking platforms |
| 05 | Pirate Islands | 081–100 | Moving platforms, rising tide, springs, fake safe zones |
| 06 | Volcano Land | 101–120 | Rising spikes, lava chase, falling ceiling, expanding obstacles |
| 07 | Sky Kingdom | 121–140 | Low gravity, gravity flip, wind push, invisible platforms |
| 08 | Mechanical City | 141–160 | Crushing walls, conveyors, switches and plates, moving exits |
| 09 | Nightmare Realm | 161–180 | Camera tricks, screen flip, fake safe zones, darkness |
| 10 | Devil Kingdom | 181–200 | Chain reactions, fake victory, combinations |

World 11+ is supported by data (`WorldDef.released = false` makes it render as Coming Soon).

## 7. Level 001

Five stages that teach one idea each. Full specs are in [LEVEL_001_DESIGN.md](LEVEL_001_DESIGN.md).

| Stage | Name | Core idea |
|---|---|---|
| 01 | First Steps | Run, jump, pit death, a harmless "nervous" tile |
| 02 | Trust Issues | Collapsing floor, solved by a one-way platform |
| 03 | Hidden Danger | Hidden spikes after visible ones, solved by the high road or waiting |
| 04 | Runaway Exit | Door hops twice, ending above the spawn point |
| 05 | The Final Trick | Fake exit, then spring to the real exit. Unlocks Level 002 |

## 8. Screens

Splash → Main Menu → World Overview / Adventure Map → Gameplay (HUD) → Pause, Level Complete, World Complete. Settings has 6 tabs plus the Language picker. All confirmations are listed on board 28.
Death never opens a dialog.

## 9. Out of scope for Phase 1

No code, builds, release, AdMob, IAP, Firebase, analytics, cloud save or push notifications. Levels 002–200 exist only as map nodes and data stubs.
