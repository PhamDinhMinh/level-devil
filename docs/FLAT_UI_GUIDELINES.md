# Flat UI Guidelines

Since Phase 2.1, every UI button uses a flat style: one filled rounded rectangle. No raised base, no bevel, no shadow. This applies in Godot (`ui/theme/ui_theme.gd`) and in Pencil (`design/level-devil.pen`, board 02 components).

Screenshots: `docs/screenshots/phase-2-1/before/` and `after/` (Godot), `docs/screenshots/phase-2-1/pencil/` (boards).

## Rules

| Rule | Detail |
|---|---|
| No bottom base | No darker strip or border under a button. Godot: `border_width_bottom` equals the other borders (0). Pencil: `strokeWidth` 0 on `Btn/*` and `IconBtn` |
| No shadow | No drop shadow and no hard shadow on buttons, panels, dialogs, cards, toggle knobs or level-node badges |
| No bevel | No light or dark edge to fake depth |
| Same box in every state | `normal`, `hover`, `pressed`, `hover_pressed` and `disabled` share the same content margins (18 / 11 / 18 / 11). The label never moves when the button is pressed |
| Colours | The palette is unchanged. Fills: Primary `gold`, Secondary and default `ui_surface_2`, Danger `red`, Success `green` |
| Radius | 10 pt on buttons (unchanged), 18 on panels |
| Icons | Unchanged |

## States

| State | Godot style |
|---|---|
| Normal | Flat fill |
| Hover | Fill lightened 8 % on desktop. **On touch screens (mobile) hover = normal**: touch-to-mouse emulation would otherwise leave the last tapped button highlighted (seen on the Android device). Test `test_touch_theme_has_no_sticky_hover` |
| Pressed | Fill darkened 14 %, no movement, no scale |
| Focus (keyboard / gamepad) | **No visible focus ring** (Phase 3). `focus` is a `StyleBoxEmpty` on every button variation and on every other focusable control type (`UiTheme.FOCUS_FREE_TYPES`: CheckButton, CheckBox, sliders, OptionButton, LineEdit, ItemList, Tree, TabBar, ScrollContainer, MenuButton, LinkButton), so no white outline appears on dialogs or after a tap. Focus itself still works: modals set `default_focus`, arrow keys / D-pad move between buttons, Enter / A activates, and the modal stack keeps focus in the top modal. Only pressed colour and the disabled state give feedback; hover only on desktop |
| Disabled | Fill mixed 65 % toward `ui_surface`, label at 45 % opacity |

Pressed feedback is a colour change only. A scale animation was not added: it would need a pivot per button and would move the label, which the rule above forbids.

## What keeps its shadow

UI chrome is flat, but artwork shadows stay:

- Map chests (`Map/Chest *`, board 09). Documented as the token `shadow-map-prop`, map artwork only.
- Gameplay art: spikes, doors, terrain edges, death burst. None of these have UI shadows.
- Touch controls (`HUD/Btn Move`, `HUD/Btn Jump`) were already flat: a translucent circle with an outline ring.

## Where it is implemented

| Place | How |
|---|---|
| `UiTheme._button()` | All 5 variations (Button, Primary, Secondary, Danger, Success). HUD Pause/Restart use the default `Button` type |
| `UiTheme.build()` | Panel stylebox has no shadow |
| `StagePips._draw()` | Dark base strip removed |
| Pencil board 02 | `Btn/Primary`, `Btn/Secondary`, `Btn/Danger`, `Btn/Success`, `IconBtn`, `Panel`, toggle `Knob`s; token samples rewritten (`button-flat`, `ui-no-shadow`, `shadow-map-prop`) |
| Pencil boards 21, 09, 28 | Level-node badges, level card and dialogs: shadow removed |
| Instances | Every board uses component instances, so boards 22–28 and 34–35 update with the components. A scan of all 36 boards found no bottom-heavy stroke and no button shadow left |

## Guard tests

`tests/suites/test_08_flat_ui.gd`:

- every button variation and state has no shadow, an even border and unchanged margins, with distinct pressed and disabled styles and an empty (invisible) focus style;
- the panel has no shadow;
- a source scan of `ui/`, `scenes/debug` and `scenes/level` finds no `border_width_bottom` or `shadow_*`;
- a pressed button keeps its size;
- the HUD icon buttons are flat.

## Adding a new button

1. Use `Kit.button(text, "PrimaryButton" | "SecondaryButton" | "DangerButton" | "SuccessButton", callback)`. Don't build a `StyleBoxFlat` by hand.
2. Set `default_focus` on a new modal so keyboard and gamepad focus lands on its safe option.
3. In Pencil, insert an instance of `Btn/*` or `IconBtn`. Don't override `strokeWidth` or `effect` on the instance.
