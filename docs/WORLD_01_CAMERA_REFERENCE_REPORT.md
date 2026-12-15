# World 01 · Camera Reference Report (Phase 4.1.1 · R2.0)

Date 2026-12-14 · branch `feat/world-01-difficulty-rework` · base R1.3 `28b26b0` (approved).
Status: **R2.0 done. Waiting at the Camera Gate for the user's review on the OPPO.** R2.1 (Pencil redesign of the 25 stages) has not started.

Evidence tags used in this report:

- **M** = measured on the OPPO (CPH1933, 1600 × 720) from screenshots or 60 fps captures.
- **E** = inferred from earlier research notes or from a partial capture.
- **N** = not determined.

No reference game image is committed. The same-scale comparison is a diagram drawn from the measured numbers. Every screenshot in [research/r2-0/](research/r2-0/) is of our game.

## 1. Summary

- **The reference camera is fixed (M).** Each stage is one room, shown whole for the whole stage. There is:
  - no scroll, follow or zoom;
  - no dead zone, look-ahead or smoothing;
  - no camera change on jumps, springs, falls, deaths, respawns or restarts.
- **It frames every stage the same way (M).**
  - The play area is 1280 × 720 px, centred on the 1600 × 720 screen, with a flat 160 px bar on each side.
  - Inside it sits a room of 27 × 15 modules of 48 px (1296 × 720). It is cropped 8 px on each side, so the outer walls show 40 px.
  - The character is 39 px tall, 5.4 % of the screen height.
- **The only camera motion is a death shake (M):**
  - about 0.6 s;
  - random offsets of up to about 6 px on both axes, every frame;
  - it carries on through the respawn.
- **The prototype `REF` camera reproduces all of this** in the Physics Lab. Four new room zones (15–18) are laid out on the reference grid.
  - On the OPPO it is fixed through runs, jumps, direction spam, a spring, a moving carrier, a chase wave, a shelf drop, pit falls, deaths, respawn, restart, pause and zone changes.
  - P-S2, colliders and object sizes are unchanged.
  - Production levels still use the legacy camera. The new camera turns on per stage with `Stage.view_rect`, so nothing changes until R3 builds the new stages.
- **Hints (user decision):** the rule badge and rule lines are now never shown, even after a death (`cue_after_deaths` / `lines_after_deaths` default −1).

## 2. Research method

| Source | What | Tag |
|---|---|---|
| L7 S1 full-resolution screenshot (1600 × 720) | Play area, bars, grid, wall crop, vertical layout, HUD and button rectangles, character size | M |
| L7 S1 spring captures `r20_l7s1_spring`, `r20_l7s1_spring2` (60 fps) | Walk onto the spring and repeated bounces about 250 px high: no camera change | M |
| L5 S2 snaps (Batch 2) | Floor at 432, same framing | M |
| L1 S1–S5 captures (R1.1 / R1.2 research, 0.35 scale, 9 attempts) | Runs, jumps, the shaft fall (L1 S3), deaths, "TAP TO RETRY", particle respawn, transition card. Re-analysed frame by frame for landmark edges | M |
| L6 moving platforms, L9 S5 chamber (Batch 2 notes) | "No scroll" noted while riding; not re-captured | E |

**Landmark-edge method.** In every captured frame we find where a fixed wall edge sits on one screen row and one column (`edgestat.py`, `shaketimes.py`, scratch tools).

- A fixed camera keeps both positions in every frame.
- A follow camera moves them with the player.
- A shake moves them for a few frames.

The tools only read our own captures and the private reference captures. They are not committed.

## 3. Reference measurements (1600 × 720 device px)

### 3.1 Framing

| Item | Value | Tag |
|---|---|---|
| Play area | x 160–1439, y 0–719 (1280 × 720, 16:9), centred | M |
| Side bars | 160 px each, flat colour tinted from the stage palette | M |
| Grid | 48 px module | M |
| Room | 27 × 15 modules = 1296 × 720, cropped 8 px each side; outer walls show 40 px (x 159–199 and 1400–1439) | M |
| L7 S1 vertical layout | ceiling 0–47, upper room 48–287, shelf 288–335, lower room 336–575, floor 576–719 | M |
| Lowest floor top seen | 480 (L1 S1–S5, 67 %), 432 (L5 S2), **576 (L7 S1, 80 %, the maximum seen)** | M |
| Pits and shafts | open to the screen bottom (720); the character falls off-screen and dies | M |
| Character | 39 px tall = 5.4 % of the height | M |
| Room interiors | vary per stage inside the same frame (L1 S1 about 1008 × 144; L7 S1 1200 × 528) | M |

### 3.2 Behaviour

| Event | Reference | Tag |
|---|---|---|
| Run, direction change | Frame fixed | M |
| Jump, high bounce (spring) | Frame fixed; the character moves inside the room | M |
| Fall through a shaft or pit | Frame fixed; the character leaves through the bottom edge | M |
| Moving platforms, chambers | No scroll noted | E |
| Death | Burst; **whole-frame shake for about 0.60 s** (32 frames in L1 S1, 0.617 s in L1 S5), random offset up to about 6 px on x and y each frame; the shake carries on through the respawn | M |
| Retry | "TAP TO RETRY"; the pause and restart icons hide; the character reassembles from particles at the spawn; framing unchanged | M |
| Stage transition | Full-screen "devil eyes" card, then the next room in the same framing | M (duration only partly captured) |
| Dynamic zoom | None | M |
| Sub-pixel shake under 3 px | Not measurable at 0.35 capture scale | N |

### 3.3 HUD and touch controls

| Item | Reference | Tag |
|---|---|---|
| Pause | about x 183–241 × y 24–82, inside the play area's top-left wall | M |
| Restart | about x 264–322 × y 24–82 | M |
| Stage pips | centred, y 12–35 | M |
| Left / right buttons | Outline only (no fill), about 180 × 74 px: x 216–395 and 450–626, y 618–692. 56 px from the play-area left, 54 px gap, 28 px from the bottom | M |
| Jump button | Outline only, about 160 × 74 px, x 1212–1373, y 618–692 | M |
| Avoiding overlap | The buttons sit **below the lowest floor (576)**, over the floor slab. The HUD icons sit on the ceiling wall. Nothing covers the play space | M |

## 4. Same-scale comparison

![Layout diagram](research/r2-0/camera_layout_same_scale.svg)

All three panels are drawn on the 1600 × 720 OPPO screen, from measured numbers:

| | Reference | Ours now (production, legacy) | Ours REF prototype |
|---|---|---|---|
| Camera | Fixed room per stage | Fixed 840 × 384 world at zoom 1, centred | Fixed room per stage (`Stage.view_rect`) |
| Visible area | 1280 × 720 room px | 840 × 384 pt | 1280 × 720 pt |
| Scale on the OPPO | 1 px | 1.85 px per pt | **1 px per pt** (zoom 0.5417 × 1.846) |
| Nib / hero height | 39 px = 5.4 % | 72 px = 10 % | **39 px = 5.4 %** |
| Grid | 48 px | 24 pt tiles = 44 px | **48 pt module = 48 px** |
| Floor position | ≤ 576 (80 %); L1 at 480 | 74.6 % (L001) | ≤ 576 (`Stage.CONTROL_LINE`) |
| Pits | Open to the screen bottom | Open to the world bottom | Open to the screen bottom |
| Side bars | 160 px tinted | none (stretch "expand") | 160 px `ui_bg` navy |
| Buttons | Outline 180 × 74, under the floor | Circles 72–88 canvas px, over the floor slab | Circles, **capped under the 580 line** (shrink, never rise) |
| Death shake | about 0.6 s, ±6 px | 0.12 s, ±4 pt | **0.6 s, ±6 pt** (measured on the OPPO: 31 frames over 0.57 s, ±6 px) |

Screenshots of our prototype on the OPPO:

| Zone | File |
|---|---|
| 15 · low hall, pit, spikes (floor 480 like L1) | [ours_ref_z15_room.png](research/r2-0/ours_ref_z15_room.png) |
| 16 · two floors and a spring (floor 576 like L7 S1) | [ours_ref_z16_two_floors_spring.png](research/r2-0/ours_ref_z16_two_floors_spring.png), bounce sheet [ours_ref_spring_bounce_sheet.png](research/r2-0/ours_ref_spring_bounce_sheet.png) |
| 17 · carrier over a bottomless pit, chase wave | [ours_ref_z17_carrier.png](research/r2-0/ours_ref_z17_carrier.png) |
| 18 · shelf, shaft, deep pit | [ours_ref_z18_shaft.png](research/r2-0/ours_ref_z18_shaft.png), fall and respawn sheet [ours_ref_pit_fall_respawn_sheet.png](research/r2-0/ours_ref_pit_fall_respawn_sheet.png) |
| Pause panel over a still frame | [ours_ref_pause_panel.png](research/r2-0/ours_ref_pause_panel.png) |

## 5. Prototype (Physics Lab)

- **`Stage.view_rect`** ([core/stage/stage.gd](../core/stage/stage.gd)) works as follows:
  - An empty rect keeps the legacy camera.
  - A non-empty rect fits the rect into the viewport (`fit_view`: zoom = min(w / 1280, h / 720)) and centres the camera on it.
  - The camera limits are lifted and smoothing is turned off.
  - It is re-applied on viewport resize.
- **`ViewMask`** ([core/stage/view_mask.gd](../core/stage/view_mask.gd)) draws flat `ui_bg` bars outside the view on every aspect.
- **Controls.** `Stage.control_top()` gives the canvas y of the 580 line. `TouchControls.max_top` caps the buttons there: they shrink and never move up into the room.
- **Death shake.**
  - Under a view rect it uses the measured reference shake, `REF_SHAKE_AMP` 6 pt for `REF_SHAKE_TIME` 0.6 s.
  - It keeps running through the respawn.
  - Restart still clears it.
  - Legacy stages keep 4 pt for 0.12 s. Settings "Screen shake" off and "Reduced motion" still disable it.
- **Lab** ([scenes/debug/physics_lab.gd](../scenes/debug/physics_lab.gd), [scenes/debug/lab_zones.gd](../scenes/debug/lab_zones.gd)):
  - The camera row is now **REF**, K 1.0, M 0.8, R 0.54 and R+BAND; the last four are kept for comparison.
  - REF is the default, with P-S2, buffer 0 and spikes 15.
  - The lab opens on zone 15.
  - Zones 15–18 are 1296 × 720 rooms on the 48 pt grid. Under REF, zones 1–14 (long corridors) follow x only at reference scale, because they are not rooms.
- **Not changed:**
  - P-S2 (run 244, apex 60, air 0.433 s, running jump 105.7, all re-measured on the OPPO in this run);
  - collider 24 × 36 and hurtbox 18 × 30;
  - spikes 15, module 48, tile 24, trap hole ≥ 48.

### 5.1 Follow-up after the user's first play (2026-12-14)

- **Zone 15 bug, now fixed:** the drop tile sat on top of a solid floor, so only the tile's art fell (a strip sliding down) and no hole opened. The floor is now split so the tile is the only floor there.
- **Zone 19 · Level 1 collapse (production look), new; the lab opens on it.**
  - **Look:** what production uses, with no lab rulers, labels or readout panel. That is the Bright Hills terrain (`RectTerrain`), the far hills spread over the room, the official Nib sprite and door, and open sky with no walls on screen.
  - **Floor:** one seamless floor at 480. Two 96 pt segments are `CollapsingFloor` pieces drawn exactly like the terrain.
  - **Trigger:** each segment drops the moment Nib comes close (0.26 s and 0.22 s before a running Nib reaches it). There is no shake, crack or mark (`shake_time` 0 now also skips the cracks).
  - **Hole:** support collision goes on the drop frame, and nothing is under the segment, so it is a real hole. A player who keeps running falls and dies. A jump taken at the edge clears it.
  - **Checks:** suite 25 `test_level1_collapse_opens_a_real_hole`. OPPO: [ours_ref_z19_level1_collapse.png](research/r2-0/ours_ref_z19_level1_collapse.png), sequence [ours_ref_z19_collapse_sheet.png](research/r2-0/ours_ref_z19_collapse_sheet.png).
- **Lab graphics.** Zones 1–18 are technical test layouts. Their rulers, labels, readout panel and large flat wall and ceiling blocks are placeholders. The terrain colours, hills, Nib and door in them are the production ones. Production Bright Hills terrain is flat colour by design: earth, a grass top and a light grass line. No textured tile set exists yet.

## 6. Behaviour per stage type (prototype, OPPO)

Each capture runs at 60 fps. "Fixed" means the wall landmarks stayed at the same pixel in every frame except the death-shake frames.

| Stage type | Zone and script | Result |
|---|---|---|
| Flat, full-speed run, jump | 15: run, jump the 48 pt pit, run into the spikes | Speed 244; jump apex 60.0, air 0.433 s, distance 105.7; fixed in 358 / 362 frames, the other 4 frames were the death shake |
| Death and respawn | 15, after the fix | 31 shake frames over 0.57 s, ±6 px (reference: 32 frames, 0.60 s, ±6 px); particle respawn at the spawn; same frame |
| Spikes, direction spam | 16: L/R taps 0.12 s each | Fixed in all non-shake frames |
| Spring, high jump | 16: hop onto the spring | Repeated bounces about 250 px high; fixed in all 225 frames |
| Multi-level | 16 (shelf 432 / floor 576), 18 (shelf 288 → floor 576) | Fixed; Nib drops 288 pt with no camera change |
| Moving platform, chase | 17: carrier over the pit, wave strip | Fixed while the carrier moves; two pit falls (offset frames only during the two death shakes) |
| Pit fall | 17, 18 | Nib leaves through the screen bottom and dies; respawn; fixed |
| Restart | 18: restart tapped mid-run | Fixed in all 278 frames; Nib back at the spawn |
| Pause / resume | Lab panel (pause button) | Frame unchanged behind the panel and after resume |
| Stage change | Zones 15 → 16 → 17 → 18 from the panel | Each room framed identically; no transition motion |
| Jitter | All runs | No sub-frame drift: the landmarks hold to the pixel outside death shakes |

## 7. Touch controls and HUD (prototype)

Headless suite 25 checks seven aspects. Canvas is 844 × 390 with stretch "expand"; sizes are in canvas px:

| Aspect | Zoom | Nib / screen | Move button | Jump button | Over the room? |
|---|---|---|---|---|---|
| 4:3 | 0.659 | 4.1 % (letterboxed) | 72 | 88 | no |
| 16:10 | 0.659 | 4.9 % | 72 | 88 | no |
| 16:9 | 0.659 | 5.4 % | 72 | 88 | no |
| 18:9 | 0.586 | 5.4 % | 72 | 82 | no |
| 19.5:9 | 0.542 | 5.4 % | 72 | 76 | no |
| 20:9 (OPPO) | 0.542 | 5.4 % | 72 | 76 | no |
| 21:9 | 0.542 | 5.4 % | 72 | 76 | no |

"Over the room?" means a button's world rect lies above y 576 inside the room interior. It never does.

On the OPPO:

- the buttons sit at y 580–690;
- the left button's centre falls on the bar edge (x ≈ 160);
- the jump button sits on the right wall and bar;
- the HUD chips sit on the ceiling wall (y 30–110).

The lab's info panel covers part of the ceiling; it exists only in the lab.

## 8. Remaining differences (prototype vs reference)

| # | Difference | Impact | Proposal |
|---|---|---|---|
| 1 | Buttons are filled circles of about 133–140 device px; the reference uses outline rectangles of 180 × 74 | Ours are taller; capped under 580 they shrink to 72–76 canvas px on 20:9 | Phase 4.5 UI: optional outline-rectangle style sized to the reference; keep the 580 cap |
| 2 | On 20:9 the move buttons straddle the left bar; the reference keeps them inside the play area | None on gameplay; the hands rest on the bar | Keep (more thumb room), or inset to the play area in Phase 4.5 |
| 3 | Bars are navy `ui_bg`; the reference tints them from the stage palette | Look only | World theme colour per stage in R3 / Phase 4.5 |
| 4 | Our spring is a solid 24 × 18 block you must land on (L001 S05 design); the reference L7 S1 pad is flush and walk-on | Not a camera issue; it changes routes | R2.1: decide per stage; add a flush `walk_on` spring variant if a design needs it |
| 5 | Transition card style differs (ours: level card; reference: devil-eyes card) | Look only | Out of scope (no clone of the card) |
| 6 | Pixel scale is about 1.625 device px per art px on the OPPO, not an integer | Art looks slightly soft at zoom 0.54 | Acceptable; nearest filter is unchanged |
| 7 | Exact shake curve (the reference may ease) | Captures show ±3–6 px uniformly to the end | Uniform random, same as measured |
| 8 | Holding a direction key through Restart: Nib stays still until the key is pressed again | Existing input reset, not camera | Note only |

## 9. Production proposal

- **One fixed room per stage.**
  - Every R3 stage is a 1296 × 720 pt room (27 × 15 modules of 48 pt, 54 × 30 internal tiles).
  - `view_rect = Rect2(8, 0, 1280, 720)`.
  - No follow, no zoom.
  - The death shake is the measured reference one; nothing else moves the camera.
- **Room layout rules:**
  - outer walls 48 pt, of which 40 pt are visible;
  - **lowest standable floor ≤ 576** (`CONTROL_LINE`);
  - pits may run to 720;
  - keep the top corners (x < 240 and x > 1060, y < 96) free of anything the player must read, because the HUD chips sit there;
  - the door and spawn must not sit under the HUD chips (the validator rule exists already).
- **Controls.**
  - The buttons always sit under the 580 line; they shrink on very wide screens and never rise.
  - With this rule W01-006 (jump button over Nib's feet) cannot happen in R3 stages.
  - The validator can add `FLOOR_BELOW_CONTROL_LINE` for baseline stages.
- **Pencil (R2.1).** Boards are drawn on a 1296 × 720 canvas, showing:
  - the 1280 × 720 view crop;
  - the 576 control line;
  - a button overlay from the measured footprint;
  - the HUD corner boxes.
- **Legacy stages** (L001–L010 as built) keep the old camera until R3 replaces them. There is no mass conversion.

## 10. Test results

| Suite | Result |
|---|---|
| Full fixed-step regression (final, after the shake change) | **331 tests, 6437 checks, 0 failed** |
| 25 Reference Camera (new) | 6 tests, 75 checks, 0 failed: fit and buttons on 7 aspects, fixed camera through run/jump/spring/fall, lifecycle (death shake ≤ 6 pt per axis lasting about 0.6 s, back to zero; restart, pause and zone change keep the view; M removes the view), physics unchanged under REF, production stages keep the legacy camera |
| 24 Engine Rework | 22 tests, 112 checks, 0 failed (HINT-01: badge and lines never by default; a stage can opt in) |
| 23 Physics Lab | 23 tests, 216 checks, 0 failed |
| OPPO device runs | §6: all pass |

APK: debug build, installed with `install -r` (save kept: Continue · LV 006, 5 / 200, L001 deaths 82). The app is left in the Physics Lab: P-S2, camera REF, zone 15.

## 11. Gate

At the Camera Gate the user plays the lab on the OPPO and checks:

- zones 15–18 under REF (and K / M / R / R+BAND for comparison);
- that the framing feels like the original;
- the button positions and sizes;
- the death shake.

R2.1 starts only after the camera is approved.
