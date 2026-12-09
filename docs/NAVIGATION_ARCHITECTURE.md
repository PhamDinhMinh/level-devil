# Navigation architecture (Phase 3)

How the game moves between screens: who owns what, what Back does, and how the debug tools stay out of release builds.

Code: [autoload/nav.gd](../autoload/nav.gd), [ui/screen.gd](../ui/screen.gd), [scenes/level/level_runner.gd](../scenes/level/level_runner.gd).

## Screens

| Screen | Scene | Kind | Entered from |
|---|---|---|---|
| Splash | `scenes/boot/boot.tscn` | main scene | app start |
| Main Menu | `scenes/menu/main_menu.tscn` | screen | Splash, Map Home, Overview Back |
| World Overview | `scenes/menu/world_overview.tscn` | screen | Map WORLDS button, Map Back |
| Adventure Map | `scenes/map/adventure_map.tscn` | screen | Menu ADVENTURE MAP, Menu CONTINUE (when the level has no gameplay), Overview, gameplay exit |
| Gameplay | `scenes/level/level_runner.tscn` | screen | Menu PLAY/CONTINUE, Level Card PLAY, Map PLAY nnn |
| Settings | `ui/overlays/settings_screen.gd` | modal | Menu, Map, Pause |
| Language Picker | `ui/overlays/language_picker.gd` | modal | Menu, on first run only if the device language is not shipped |
| Level Complete | `ui/overlays/level_complete.gd` | gameplay modal | last stage cleared |
| World Complete | `ui/overlays/world_complete.gd` | map modal | map opened right after a world's boss level |
| Coming Soon | `ui/overlays/coming_soon.gd` | gameplay modal | a level without content was requested |
| Quit / Exit / Reset confirms | `ui/overlays/confirm_dialog.gd` | modal | Menu Back, Pause Exit, Settings resets |
| Debug launcher | `scenes/debug/launcher.tscn` | screen, **debug builds only** | `--launcher` argument, Menu DEBUG button |

## One screen at a time

`Nav.goto(screen, params)` is the only way to change screens.

1. It refuses the call (returns `false`, does nothing) when:
   - another transition is running (`Nav.busy`), which is the double-tap guard;
   - the game is quitting;
   - the screen is unknown, or not allowed in this build.
2. It releases every held input and flushes the save (`SaveService.flush()`), so progress is written before gameplay is left.
3. It fades to the background colour in 0.14 s. The fade layer (CanvasLayer 100) swallows taps.
4. It unpauses the tree, stores `params` and swaps the scene with `change_scene_to_packed()`. The old screen is freed by the engine, so screens never stack up.
5. It waits two frames for the new screen's `_ready`, emits `screen_changed`, then fades back in over 0.16 s.

With Reduced Motion on, both fades are instant.

Screens read their arguments from `Nav.params` in `_ready`:

- Map: `world`, `focus_level`, `just_completed`
- Gameplay: `level`, `stage`

Helpers:

- `Nav.play_level(level, stage)`
- `Nav.open_map(world, focus_level, just_completed)`
- `Nav.exit_gameplay(level, completed)`: the map of that level's world, focused on it.

Scenes are fetched through `Assets.fetch()`, which takes a background-loaded copy when one was warmed. Only the next screen's essentials are warmed:

- the Splash warms the menu scene and the current world's art;
- gameplay warms one stage ahead.

Whole worlds and the 200 levels are never preloaded.

Tests set `Nav.host` to a node; screens are then swapped inside it, so the test runner scene survives. Production never sets it.

## Back

Back is hierarchical, not a history stack:

```
Adventure Map ──Back──▶ World Overview ──Back──▶ Main Menu ──Back──▶ Quit confirm
Gameplay ──Back──▶ Pause ──Exit──▶ Exit confirm ──▶ Adventure Map (that level's world)
Level Complete / Coming Soon ──Back──▶ Adventure Map
```

Rules, in order:

1. While `Nav.busy`, Back is ignored, so no second screen gets queued during a fade.
2. The top modal handles Back first (`Overlay.back()`, which closes by default). Settings stacked on Pause closes Settings only; the game stays paused.
3. On the map, an open Level Card closes before Back leaves the map.
4. Only then does the screen's `on_back()` run.

Android Back arrives as `NOTIFICATION_WM_GO_BACK_REQUEST` (`quit_on_go_back` is off). Esc and gamepad Start map to `ui_cancel` / `pause`. The notification reaches every node, so only screen roots act on it.

## Modals

Each `Screen` owns a modal stack on its own CanvasLayer (layer 20).

- `open_modal()` refuses a second modal of the same type, so a double tap on Settings opens one Settings.
- Keyboard and gamepad focus always moves to the top modal.
- When a modal closes, the screen's `modals_changed()` runs, and the menu and map re-read progress (for example after Reset Progress).
- Gameplay keeps its own stack in `LevelRunner`, with the same rules. Settings opened from Pause hides Reset Progress, so progress cannot be wiped mid-run.

## Gameplay entry guard

The runner checks `WorldRegistry.is_playable(level)` again before it loads anything. A level without content shows Coming Soon on a plain background, and no stage scene is loaded.

The menu and map never request such a level:

- **Menu.** CONTINUE on an unplayable current level (Level 002 today) opens the map focused on it.
- **Map.** That level's card shows a disabled COMING SOON button.

## Debug versus release

`Game.debug_features()` is true only in a debug build. Tests can flip `Game.force_release` to simulate a release build.

Gated on it:

- **Debug launcher.** `Nav.allowed(&"launcher")` is false in release. The Splash opens it only with `--launcher`, and the menu's DEBUG button exists only in debug builds.
- **F3 debug overlay.**
- **Stage jumps.** `Game.play_level(level, stage > 1)` becomes "resume" in release.
- **Perf autoplay.** `PerfTrace.autoplay_request()` returns "" in release, so the flag file and `--perf-autoplay` are never read. Autoplay uses its own save (`user://perf_save.json`).

The release entry point is always Splash → Main Menu.

## Lifecycle and cleanup

- Screens connect to autoload signals with **method** callables, which Godot disconnects when the screen is freed. A lambda that does not capture `self` stays connected after the screen is gone: in Phase 3 testing, a freed World Overview kept calling `Nav.goto` on language change.
- Threaded load requests that nobody will fetch are released with `Assets.release()`:
  - World Overview thumbnails when the screen closes;
  - the next stage warmed by gameplay when gameplay closes.
- Animations are time-based in `_process` (node pulse, Nib idle, camera ease) or short one-shot tweens that are killed before reuse. Nothing loops forever.
- `test_14_navigation` runs 100 navigation cycles and checks that node and object counts stay flat.
