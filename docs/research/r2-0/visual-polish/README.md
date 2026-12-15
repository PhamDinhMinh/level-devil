# Visual Polish Gate — 6 visual directions

> **Closed 2026-12-14.** The user approved **G2 Sunset Mint** for World 01 (final polish in [g2-final/](g2-final/README.md)). A–F and G1/G3 stay as an art-direction library.

Pencil board: `design/level-devil.pen` → **48 — Visual Polish Gate** (`qBy82`).

Every direction is drawn on the **same room** with the R2.0 REF camera (1600×720 on the OPPO, 1 pt = 1 px):
the Level 1 collapse segment dropping into a bottomless pit, two 15 pt spikes, a spring, a raised step under a ceiling,
a moving carrier over a pit, the door, the HUD and the touch buttons. Nib, the door, the spring and the spikes use the
official art. The camera, P-S2 physics and gameplay scale are unchanged. The sky and the ground run to the screen
edges, with no dark side bars.

| File | Direction | Idea |
|---|---|---|
| `A_bright_adventure.png` | A · Bright Adventure | Sky blue, orange earth, scalloped bright-green grass, yellow sun, white HUD, round glass buttons with a yellow jump. |
| `B_mint_world.png` | B · Mint World | Soft mint, a teal block with a white frosted edge, a deep-teal HUD, coral for danger and jump, outlined rectangle buttons. |
| `C_golden_valley.png` | C · Golden Valley | Honey ground with a cream crust, apricot dunes, plum ink for hazards, HUD and jump, pill buttons. |
| `D_candy_hills.png` | D · Candy Hills | Lavender ground, a dripping pink icing top, sprinkles, pastel hills, a white HUD with pink type, a pink jump. |
| `E_modern_minimal.png` | E · Modern Minimal | Paper sky, grey blocks with a navy top line, square corners, one coral accent for danger. |
| `F_sunset_pop.png` | F · Sunset Pop (my pick) | Peach sunset, pink hills, teal ground with a mint crust, a dark-ink HUD, a butter-yellow jump. |
| `00_overview_board.png` | Whole board: A–F library + G round (0.4 scale) | |

A–F stay as an art-direction library for later Worlds.

## Round 2 — G Sunset Mint (F's warm/cool contrast + B's mint terrain + E's minimal UI)

These are drawn in the true REF play area, **1280×720 at x 160–1440**. The same room keeps the same object sizes and collision lines.
Nib, the door, the spring and the 15 pt spikes are unchanged.

| File | Variant |
|---|---|
| `G1_sunset_mint.png` | G1 · the given palette: sky #FFD9BB, far ridge #F6B6AF, near ridge #EFA1AD, terrain #36AD9B, surface #D2F6E4, edge #218D82, UI/hazard #263048 |
| `G2_sunset_mint_vivid.png` | G2 · more saturated: three ridge layers, brighter teal, mint-outlined move buttons, yellow-outlined jump |
| `G3_sunset_mint_minimal.png` | G3 · calmest: one ridge, no clouds, almost no dots, 2 pt outlines |

What changed compared with A–F:
- Background: low stepped pixel ridges and pixel clouds or sun, with no big oval hills. It stays behind the play.
- Terrain body: one flat colour, with no hard horizontal split. It has sparse pixel dots (8×8 light and 16×4 dark) on a world-fixed grid,
  so the pattern runs straight across the collapse segment and does not reveal it.
- Edge: the top of the mint surface sits exactly on the collision line, with a dark-teal line under it. The pit-side walls are 4 px dark teal.
  There are no tufts above the collision line.
- Outside the play area, the margins show only the background ridge colour, never terrain, so nothing there looks walkable.
- UI (style of E): left and right buttons 180×74, jump 160×74, light rounding, outline only. No fill, shadow, gradient, bevel or focus ring.
  The buttons sit inside the play area. The HUD is a compact 44 pt outline: pause, level, deaths and restart, with the 5 stage pips centred at the top.

Nothing is implemented in Godot yet. Implementation waits for the user's choice. R2.1 has not started.
