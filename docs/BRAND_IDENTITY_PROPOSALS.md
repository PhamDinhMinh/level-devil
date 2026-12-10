# Brand identity: app icon (Phase 3)

**Status (2026-12-10): approved.** Variant **1B Dynamic leap** of Concept 1 is the official app icon, applied in Godot and Android (see [Official app icon](#official-app-icon-1b)). The other concepts and variants are kept for reference only. "Level Devil 2" is a working title only.

- **Pencil:** board **29 — Brand Identity (App Icon Concepts)** and board **29.1 — App Icon: Concept 1 Variants · 1B APPROVED** in `design/level-devil.pen`. Board 29.1 shows the official assets and the on-device result.
- **Export of the board:** `docs/screenshots/phase-3/brand_identity_board.png`.
- **Per-concept previews:** `docs/screenshots/phase-3/icon_concept_cN_512.png`.

## Official app icon (1B)

Approved by the user on 2026-12-10, with no further changes to the design. The approved pixels are the `c1b` master: `art/icon/icon_1024.png` is byte-identical to the 1B preview `design/assets/brand/c1b_1024.png`.

All assets are square and full-bleed, with no rounded corners. The OS, the launcher and the stores apply their own mask. They are written by:

```
godot --headless --path . -s res://tools/build_icons.gd -- official
```

| Asset | Path | Size | Used by |
|---|---|---|---|
| App Store (iOS) | `art/icon/icon_1024.png` | 1024 × 1024 | iOS later (exact ×8 of the master) |
| Google Play | `art/icon/icon_512.png` | 512 × 512 | store listing (exact ×4) |
| Godot icon | `art/icon/icon_256.png` | 256 × 256 | `project.godot` → `application/config/icon` (exact ×2) |
| Android legacy launcher | `art/icon/icon_192.png` | 192 × 192 | `launcher_icons/main_192x192` (filtered: ×1.5 is not an integer) |
| Android adaptive background | `art/icon/adaptive_background_432.png` | 432 × 432 | `launcher_icons/adaptive_background_432x432` |
| Android adaptive foreground | `art/icon/adaptive_foreground_432.png` | 432 × 432 | `launcher_icons/adaptive_foreground_432x432` |
| Android adaptive monochrome | `art/icon/adaptive_monochrome_432.png` | 432 × 432 | `launcher_icons/adaptive_monochrome_432x432` (Android 13+ themed icons) |

How the adaptive layers are split:

- **Background:** the yellow #FFC83D plus the ground band, carried out to every edge of the 108 dp canvas. Whatever part of the canvas a launcher mask shows, the ground never floats.
- **Foreground:** Nib, scarf and spikes only, at ×2 (256 px) in the centre. Everything stays inside the 66 dp safe zone (a 264 px circle).
- **Monochrome:** the foreground silhouette in white on transparent. The OS tints it.

**Checked on the device:**

- The OPPO CPH1933 home screen shows the new icon: `docs/screenshots/phase-3/device_home_icon_1b.png`, crop `device_home_icon_1b_crop.png`.
- The APK was installed with `adb install -r` as an update. The app data was kept: `save.json`, `save.json.bak` and `settings.cfg` are byte-identical before and after.

**Distinctiveness:** the original Level Devil is installed on the same phone. Its icon is also yellow, with a black figure and spikes. 1B differs in several ways:

- Nib's horns, cream eyes and red scarf;
- the purple-grey ground;
- no door and no silhouette scene.

We recommend a side-by-side look before any store submission.

## Rules followed

- Built from the real Nib sprite (`art/sprites/player_sheet.png`, 12 × 16 cells): black pixel character, red scarf, cream eyes, horns. The sprite pixels are copied, not redrawn.
- Minimal pixel art on a 64 × 64 master, high contrast, flat colour.
- No text, no shadow, no bevel, no 3D.
- Not based on the original Level Devil icon. No red devil face on black, and no copied layout.
- Palettes tried: yellow, orange-yellow, purple and red.

## The five concepts

| # | Concept | Background | Idea | Notes |
|---|---|---|---|---|
| 1 | Jump over spikes | yellow #FFC83D | Nib mid-jump (`jump` frame ×2) over three spikes, with a short arc behind | Clearest "platformer with traps" read. Spikes and ground use the gameplay terrain colours. |
| 2 | Face close-up | orange-yellow #FF9F1C | Head and scarf at ×6 fill the icon | Strongest at 48 px. The horns read as the brand mark. Says least about the gameplay. |
| 3 | Falling off a platform | purple #6E4BD8 | Nib (`fall` ×2) tumbling off a crumbling ledge | Sells "the level betrays you". The ledge touches the left edge, so a circle mask trims it. |
| 4 | Running to the exit | yellow #FFD447 | Nib (`run1` ×2) sprinting to the glowing door | Shows the goal of every level. The door glow is the game's only gold accent. |
| 5 | Mascot + surprise trap | red #E23B3B + cream disc | Surprised Nib with a "!" shape as a spike shoots out of the floor | A cream spotlight keeps the black body and red scarf readable on red. Busiest at 48 px. |

## Size and mask test

Each concept is exported at 48, 64, 128, 512 and 1024 px. The board shows:

- the 1024 version at 256;
- 128 / 64 / 48 inside a 22 % rounded square;
- 64 px inside a circle and a squircle launcher mask.

Observations:

- Concepts 2 and 1 stay readable at 48 px. In concepts 4 and 5 the character becomes about 12 px tall at 48 px.
- Concept 3 loses the ledge corner under a circle mask.

## Export pipeline (concept previews)

`tools/build_icons.gd`. Run it with:

```
godot --headless --path . -s res://tools/build_icons.gd
```

| Output | Path | Use |
|---|---|---|
| Master 64 × 64 | `art/brand/concepts/cN_master.png` (committed; excluded from the APK) | source of truth |
| Previews 48 / 64 / 128 / 512 / 1024 | `design/assets/brand/cN_S.png` (committed) | Pencil board, size test |
| Google Play 512 × 512 | `build/brand/cN/play_512.png` (not committed) | store listing |
| App Store 1024 × 1024 | `build/brand/cN/ios_1024.png` (not committed) | iOS later |
| Android adaptive foreground 432 × 432 | `build/brand/cN/adaptive_fg_432.png` | 108 dp at xxxhdpi; the art (256 px) sits inside the 66 dp safe zone (264 px) |
| Android adaptive background 432 × 432 | `build/brand/cN/adaptive_bg_432.png` | solid background colour |
| Godot icon 256 | `build/brand/cN/godot_icon_256.png` | `application/config/icon` |

- Upscales are integer nearest-neighbour only, so the pixels stay crisp.
- 48 px is a filtered downscale, which is how launchers shrink icons anyway.

The approved concept was applied with the `official` mode (see [Official app icon](#official-app-icon-1b)). The `build/brand/` outputs above are previews only.

## Concept 1 variants (1A–1C)

The user chose Concept 1 on 2026-12-10 and asked for three variants before anything is applied.

- **Pencil:** board **29.1 — App Icon: Concept 1 Variants (1A–1C)**, to the right of board 29. Concept 1 has its own card on that board, with the three variants beside it. The board also compares all four at 64 and 48 px on dark and light wallpaper.
- **Board export:** `docs/screenshots/phase-3/icon_concept1_variants_board.png`.
- **Large side-by-side comparison (1, 1A, 1B, 1C at 512 px):** `docs/screenshots/phase-3/icon_concept1_compare_512.png`. Made by `tools/icon_compare.gd`.
- **Previews:** `docs/screenshots/phase-3/icon_concept_c1{a,b,c}_512.png`.

| # | Variant | What changed from Concept 1 |
|---|---|---|
| 1A | Bigger Nib | Same layout, ground and spikes. Nib is ×2.5 instead of ×2 (+25 %) and centred over the spikes. The jump-arc dots are removed. |
| 1B | Dynamic leap | Uses Nib's `fall` frame: arms out, legs spread. The scarf no longer hangs; it streams back and down behind him as a three-step red trail. Nib ×2.5, three spikes below. |
| 1C | Near miss | A surprised Nib at ×3: the head from the `surprise` frame and the tucked legs from the `jump` frame. One tall spike rises between his feet and stops 5 px below his body, with yellow showing all round. Two smaller spikes are cropped by the edges. |

Shared rules:

- Nib's sprite pixels are copied, not redrawn. The only added pixels are 1B's scarf trail, in the scarf red.
- Yellow #FFC83D background, terrain colours for the ground and spikes.
- No text, shadow, gradient, bevel or 3D. Not based on the original Level Devil icon.

At small sizes:

- Nib's height at 48 px, horns to feet: 1C about 27 px, 1B about 24 px, 1A about 22 px. Concept 1 is about 18 px.
- 1B's scarf trail still reads as a red streak at 48 px.
- 1C's spike tip and the gap under Nib merge at 48 px. It then looks like a close call rather than a clear miss.
- All three fit a circle mask. 1C was moved down 4 px so its horn tips are not trimmed.

Technical notes:

- The variant masters are 128 × 128. One Concept 1 art pixel is 2 master pixels, so the ground and spikes match Concept 1 exactly, while Nib can be scaled by ×2.5.
- Exports from 128 px up are exact nearest-neighbour upscales. The 64 and 48 px previews are filtered downscales, as real launchers produce.
- Build only the variants with:

```
godot --headless --path . -s res://tools/build_icons.gd -- c1a c1b c1c
```

## Decision

- **2026-12-10:** Concept 1 was chosen as the direction.
- **2026-12-10:** Variant 1B was approved as the official icon, unchanged, and applied. No further variants will be made.
