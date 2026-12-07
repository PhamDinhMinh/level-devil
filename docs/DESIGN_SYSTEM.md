# Design System

Boards: **02 Design Tokens**, **03 Typography & Localization**, **06 Game Components**, **09 Adventure Map Components**, **21 Level Node States**, **27 Gameplay HUD**.

## Tokens (Pencil variables → `res://ui/theme/tokens.tres`)

The file has 124 variables in total.

| Group | Examples |
|---|---|
| Gameplay colours | `gp-bg #EFD9B4`, `gp-bg-alt #BFD8D2`, `gp-terrain #2B2233`, `gp-terrain-edge #3D3247`, `gp-player #16121C`, `gp-scarf #E8483B`, `gp-eye`, `gp-door-light`, `gp-door-glow #FFC83D` |
| UI surfaces / text | `ui-bg #15122A`, `ui-surface #251F45`, `ui-surface-2 #342C5C`, `ui-border #4A4080`, `ui-text #FFF6E5`, `ui-text-muted #B9B0D6`, `ui-text-dark`, `state-locked`, `state-disabled` |
| Accents (+ `-dark` bevel) | `accent-gold #FFC83D`, `accent-red #FF5A4E`, `accent-green #5DD39E`, `accent-blue #4FA3FF` |
| Tech overlays (design only) | `tech-collision #00E5FF`, `tech-trigger #FF3DF5`, `tech-camera #FFE500`, `tech-safe #39FF14`, `tech-spawn #4FA3FF` |
| World themes | `w01…w10-primary / -secondary / -accent / -path-border / -path-surface` |
| Fonts | `font-display` (Pixelify Sans), `font-pixel` (Silkscreen), `font-body` (Noto Sans), `font-mono` |
| Spacing / radius / border | `space-1…7` (4 pt base), `radius-0/sm/md/lg`, `border-thin 2`, `border-thick 3` |
| Canvas | `canvas-board`, `canvas-card` (design-file only) |
| Config | `app-name` = "Level Devil 2". Pencil does not render variable-bound text, so the visible text nodes are literal and named `Game Name [config:app_name]` |

## Grid and sizes

- 1 art px = 3 pt at 844 × 390. Tile = 24 pt. The screen is about 35 × 16 tiles.
- Touch targets: minimum 48 pt, primary CTA 56 pt, gameplay buttons 72 pt (Move) and 88 pt (Jump).
- Safe area insets: L/R 44, top 12, bottom 16.
- UI scale: phone 1.0, tablet 1.25 (recommended), Large Text 1.15.

## Type scale

display-xl 56 · display-l 36 · title 26 · button 18 · body 15 · caption 13 · hud 12 · min 11 (pt). Labels never shrink below 13 pt; they wrap instead.

## Reusable components (76)

| Group | Count | Components |
|---|---|---|
| Core UI | 12 | Btn/Primary, Btn/Secondary, Btn/Danger, Btn/Success, IconBtn, Toggle/On, Toggle/Off, Slider, Segmented/3, Chip, Panel, Setting Row |
| Player | 13 | idle1, idle2, run1, run2, jump, fall, land, flash, sp1, sp2, victory, door, surprise |
| Level nodes | 10 | Locked, Unlocked, Current, Selected, In Progress, Completed, Coming Soon, Unavailable, Boss, Boss Locked |
| Map | 10 | Player Marker, Start Flag, Chest Locked/Claimable/Opened, World Gate Locked/Open/Coming Soon, Level Card, Map HUD |
| Gameplay sprites (GP) | 22 | Door, Door Open, Door Locked, Portal, Spike, Spring, Spring Compressed, Key, Switch Off/On, Checkpoint Off/On, Tile, Platform, One-way, Platform Cracked, Conveyor, Pressure Plate, Locked Gate, Ladder, Block, Sample Scene |
| HUD | 9 | Btn Move, Btn Jump, Pip Todo/Current/Done, Stage Progress, Death Counter, Level Label, Gameplay Overlay |

**Game components (board 06):** 25 behaviour cards, each with visual vs collision layers. They are Exit Door, Fake Door, Locked Door, Portal, Spawn Point, Checkpoint, Ground, Wall, Ceiling, Static Platform, Moving Platform, Falling Platform, Disappearing Platform, Breakable Platform, One-way Platform, Spring, Switch, Pressure Plate, Key, Locked Gate, Conveyor Belt, Ladder, Gravity Zone, Teleport Zone and Invisible Trigger Zone.

## Node states (board 21)

Locked · Unlocked · Current · Selected · In Progress · Completed · Coming Soon · Unavailable, plus Boss and Boss Locked. Each node shows 5 stage pips. Placement: node width 64 (boss 76), badge 48 (boss 60).

## Naming conventions

- Components: `Group/Name` (for example `GP/Door`, `HUD/Pip Done`).
- Localized text nodes carry their key in the layer name: `Title (dialog.exit_level.title)`.
- Boards: `NN — Title`, in order 00–35, with no overlap (verified by script).
