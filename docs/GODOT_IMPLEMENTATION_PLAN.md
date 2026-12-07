# Godot Implementation Plan (Phase 2 proposal)

Nothing in this file is implemented yet. Phase 1 delivers design only. Board **35 Developer Handoff** mirrors this plan.

## Project settings

| Setting | Value |
|---|---|
| Engine | Godot 4.x (latest stable at Phase 2 start), GDScript |
| Window | Base size 844 × 390, stretch mode `canvas_items`, aspect `expand`, orientation sensor landscape |
| Rendering | Mobile renderer, 2D snap to pixel, textures filter Nearest |
| Physics | 60 Hz. Layers: L1 World, L2 Player, L3 Hazard, L4 Interactable, L5 Trigger, L6 OneWay |
| Config | `res://config/app_info.tres` → `app_name = "Level Devil 2"` (working title), `version`. Package / bundle ID: **undecided** |

## Folder structure

```
res://
  config/app_info.tres
  autoload/  Game.gd  SaveService.gd  Settings.gd  Audio.gd  WorldRegistry.gd  Locale.gd
  data/worlds/w01.tres … w10.tres        (WorldDef)
  data/levels/l001.tres …                (LevelDef → 5 StageDef)
  data/adventure_map_nodes.json          (copied from design/data)
  scenes/stages/l001/s01.tscn … s05.tscn
  scenes/map/world_map.tscn  scenes/map/level_node.tscn
  scenes/ui/ main_menu, settings, language_picker, pause, level_complete, world_complete, dialogs, world_overview, hud
  traps/ <one scene per TrapDef>
  art/ sprites/ tiles/ maps/ ui/ fonts/
  i18n/ locales.json  *.po
```

## Data model

```gdscript
class_name WorldDef extends Resource      # id, order, name_key, map_scene, background, first_level, level_count=20, theme_colors, released
class_name LevelDef extends Resource      # number, world, stages: Array[StageDef] (5), is_boss, chest
class_name StageDef extends Resource      # id, scene, spawn, exit, camera_limits: Rect2i, traps: Array[TrapRef]
class_name TrapDef  extends Resource      # id, scene, trigger_kind, params: Dictionary
```

Save file `user://save.json`:
`{ version, current_level, levels: { "1": { stages_done, completed, deaths, best_time } }, chests: [] }`.
Settings live in `user://settings.cfg` (see [SETTINGS_SPECIFICATION.md](SETTINGS_SPECIFICATION.md)).

## Stage scene tree

```
Stage (Node2D, Stage.gd)
├ Background
├ Terrain (TileMapLayer, 24 px tiles → art 8 px ×3)
├ Traps (Node2D)            # trap instances + their Area2D triggers (L5)
├ Interactables             # Exit, Spring, Key…
├ Spawn (Marker2D)
├ Player (CharacterBody2D)  # collider 18×33, hurtbox 12×27
├ Camera2D                  # limits from StageDef
├ HUD (CanvasLayer 10)
└ Dialogs (CanvasLayer 20)
```

`Stage.reset()` calls `reset()` on every trap and interactable. Respawn is done without reloading the scene, to meet the ≤ 0.65 s target.

## Signals

| Signal | Handler |
|---|---|
| `player_died(cause)` | `Stage.respawn()` + death counter |
| `stage_cleared(index)` | `LevelController.next_stage()` / `complete_level()` |
| `level_completed(n)` | `SaveService.complete(n)` → `unlock(n + 1)` |
| `world_completed(w)` | Map gate-open animation |
| `settings_changed(key, value)` | Audio / Input / Locale / Graphics |

## Map

- `world_map.tscn` loads the map background, draws the path from `path_svg` (Line2D with 3 strokes) and instances `level_node.tscn` at each JSON `pos`.
- `LevelNode` has a state enum (Locked, Unlocked, Current, Selected, InProgress, Completed, ComingSoon, Unavailable, Boss, BossLocked) and 5 pips.
- Camera: drag and fling, clamped to the map (+ the proposed 64 pt overscroll, see QA report). Auto-centres on the current node.

## Input

Touch buttons (TouchScreenButton or Control) are anchored to the safe area, with a configurable layout (handedness, size, opacity, custom positions). Keyboard and gamepad actions `move_left`, `move_right`, `jump` and `pause` are mapped for testing.

## Milestones

See [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md).
