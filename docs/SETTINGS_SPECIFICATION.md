# Settings Specification

Boards: **23 Settings**, **24 Language Picker**, **25 Audio Settings**, **26 Control Customization**, **28 Dialogs** (Quick Settings, Reset Progress).
Storage: `user://settings.cfg` (ConfigFile), separate from progress (`user://save.json`). Changes apply instantly with no restart. Every label is a localization key.

## Layout

Landscape two-pane: tab rail on the left (Language · Audio · Gameplay · Controls · Graphics · Other) and a scrollable list on the right. Rows use the `Setting Row` component (48 pt min, icon + label + key + control). In RTL locales the rail and toggles are mirrored.

## Settings table

| Tab | Setting | Key | Control | Default |
|---|---|---|---|---|
| Language | Use device language | `settings.language.use_device` | Toggle | ON |
| Language | Language | `settings.language.locale` | Picker (16 locales) | device / en |
| Audio | Mute All | `settings.audio.mute_all` | Toggle (dims all rows when ON) | OFF |
| Audio | Master Volume | `settings.audio.master_volume` | Slider 0–100 | 80 |
| Audio | Background Music | `settings.audio.music` | Toggle | ON |
| Audio | Music Volume | `settings.audio.music_volume` | Slider | 70 |
| Audio | Sound Effects | `settings.audio.sfx` | Toggle | ON |
| Audio | SFX Volume | `settings.audio.sfx_volume` | Slider | 90 |
| Gameplay | Vibration | `settings.gameplay.vibration` | Toggle | ON |
| Gameplay | Screen Shake | `settings.gameplay.screen_shake` | Toggle | ON |
| Gameplay | Reduced Motion | `settings.gameplay.reduced_motion` | Toggle (forces Shake off, Flip → fade, map FX off) | OFF |
| Gameplay | Flash Effects | `settings.gameplay.flash_effects` | Toggle | ON |
| Gameplay | Auto Retry | `settings.gameplay.auto_retry` | Toggle | ON |
| Gameplay | Show Death Counter | `settings.gameplay.show_deaths` | Toggle | ON |
| Gameplay | Show Stage Progress | `settings.gameplay.show_stage_progress` | Toggle | ON |
| Controls | Handedness | `settings.controls.handedness` | Segmented Right / Left | Right |
| Controls | Control Layout | `settings.controls.layout` | Segmented presets | Default |
| Controls | Button Size | `settings.controls.button_size` | Slider 80–130 % | 100 % |
| Controls | Button Opacity | `settings.controls.button_opacity` | Slider 30–100 % | 70 % |
| Controls | Customize Layout | `settings.controls.customize` | Opens full-screen drag editor | — |
| Controls | Reset Controls | `settings.controls.reset` | Button | — |
| Graphics | FPS Limit | `settings.graphics.fps_limit` | Segmented 30 / 60 | 60 |
| Graphics | Graphics Quality | `settings.graphics.quality` | Segmented Low / Medium / High | High |
| Graphics | Map Animation | `settings.graphics.map_animation` | Toggle | ON |
| Graphics | Particle Effects | `settings.graphics.particles` | Toggle | ON |
| Graphics | Battery Saver | `settings.graphics.battery_saver` | Toggle (locks FPS 30, map anim off, quality Low) | OFF |
| Other | Privacy Policy / Terms of Service | `settings.other.privacy`, `settings.other.terms` | Link (system browser) | — |
| Other | Contact Support / Rate / Share | `settings.other.support`, `.rate`, `.share` | Link / OS sheet | — |
| Other | App Version | `settings.other.version` | Read-only | from config |
| Other (Danger Zone) | Reset Progress | `settings.other.reset_progress` | Danger button → two-step confirmation | — |

Defaults above are the design proposal; Phase 2 implements them unchanged.

## Phase 2 implementation status

Stored in `user://settings.cfg` by the `Settings` autoload (`autoload/settings.gd`). Values are sanitized on load and on set: ranges are clamped, an invalid choice falls back to the default, and a corrupt file gives the defaults without crashing. Changes apply live through the `Settings.changed` signal. The in-game panel (`ui/overlays/settings_panel.gd`, opened from Pause and from the launcher) shows **only** settings with a real effect. A test fails if the panel shows a control that has no backing setting, or leaves out an implemented one.

| Setting | Status | Effect |
|---|---|---|
| Use device language, Language | ✅ | `TranslationServer` locale switches live (en, vi) |
| Mute All, Master, Music on/vol, SFX on/vol | ✅ | Audio buses Master / Music / SFX (mute + dB) |
| Vibration | ✅ | `Input.vibrate_handheld(40)` on death (no effect on desktop) |
| Screen Shake | ✅ | Death shake 4 pt / 0.12 s |
| Reduced Motion | ✅ | Forces shake off, slower death-burst particles, shorter stage banner (0.2 s instead of 0.4 s) |
| Flash Effects | ✅ | White flash → red tint |
| Auto Retry | ✅ | OFF: death screen waits for jump / tap, with a hint |
| Show Death Counter, Show Stage Progress | ✅ | HUD visibility |
| Handedness, Button Size, Button Opacity | ✅ | Touch control layout, size 80–130 %, opacity 30–100 % |
| FPS Limit | ✅ | `Engine.max_fps` 30 / 60 (physics stays 60 Hz) |
| Control Layout presets, Customize Layout, Reset Controls | ⏳ Phase 3 | — |
| Graphics Quality, Map Animation, Particle Effects, Battery Saver | ⏳ Phase 3+ (no map or quality tiers yet) | — |
| Other: links, App Version | ⏳ Phase 3 (version is shown in the debug launcher) | — |
| Reset Progress | Partial: debug launcher button + confirmation dialog. The hold-to-reset 2 s and Danger Zone placement come with the Phase 3 Settings screen | Clears `save.json` progress, keeps settings |
| Tab rail layout, Quick Settings sheet | ⏳ Phase 3 (Phase 2 uses one scrollable panel) | — |

## Reset Progress (separated and confirmed)

1. It sits alone under a red **Danger Zone** header after an 18 pt gap at the bottom of "Other", never next to frequent controls.
2. Tapping opens the step-2 dialog (board 28). It shows an explicit loss summary (levels, stages, chests), says that settings are kept, offers a large default CANCEL, and requires **HOLD TO RESET for 2 s**.
3. Afterwards a toast appears and the player returns to the Main Menu.

## Control Customization (board 26)

Right- and left-handed presets with a live mini preview. The full-screen editor offers drag handles, a size popover and snap to the safe area, with Save / Reset / Cancel. Buttons can never be placed outside the safe area or overlapping each other.

## Quick Settings (board 28)

The gear in Pause opens a compact sheet (Music, SFX, Vibration) plus "All settings →", which opens the full screen over the paused game.
