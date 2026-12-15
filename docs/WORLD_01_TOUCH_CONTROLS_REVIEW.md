# World 01 · Final Touch Controls Review (Phase 4.1.1)

Branch `feat/world-01-difficulty-rework`, 2026-12-15. Device: OPPO CPH1933, 1600 × 720 landscape, 56 px cutout on
the left edge (y 296–424).

**Why.** The user accepted the Level 001–005 gameplay. The one remaining issue: Left, Right and Jump felt off-hand
on the OPPO compared with the reference game.

**Scope.** Touch controls and touch-handling bugs only. Nothing else changed: P-S2 physics, run speed, jump, gravity,
coyote time, jump buffer, collider, camera REF, the 25 stage layouts, trap logic, Visual Trap Consistency, G2 Sunset Mint,
brick walls, HUD and the save schema. The `git diff` touches only `ui/hud/touch_controls.gd`, `ui/hud/hud.gd`,
`scenes/level/level_runner.gd` (2 hooks), the test bot's input backend, tests, the QA tool and docs.

## 1. Method

- **Reference.** Measured from real screenshots of the reference game on the same OPPO, at Level 1 Stage 1 and Level 6
  Stage 1. The two give identical numbers. The full screenshots stay outside the repo (rule: no reference captures in
  git); the repo keeps only the control-band crop in `compare_control_band.png`.
- **Real touch.** `tools/android/qaplay` now injects real multi-pointer touchscreen events (`tdown`, `tmove`, `tup`,
  `tslide`, `ttap`) through Android's InputManager, with 60 fps capture on the same clock. Both games receive exactly
  the touches a finger would send, including two fingers at once.
  - The reference engine ignores large pointer ids, so the tool uses the lowest free id, as a real touchscreen does.
  - `/dev/input` writes are blocked by SELinux, and the OPPO has no `screenrecord`.
- **Protecting the save.** All touch experiments on our game ran in a separate QA package (`…leveldevil2.touchqa`)
  seeded with a copy of the 5/200 save. The user's app received only the "before" screenshots and probes, then the
  final `adb install -r`. The QA package has since been uninstalled.
- **Pencil mockups were not used** for any measurement.

## 2. Measurements (OPPO pixels, 1600 × 720)

| | Reference | Ours before | Ours after (release APK) |
|---|---|---|---|
| Left x, y · w × h | 219, 618 · 174 × 72 | 184, 622 · 180 × 74 | **219, 618 · 174 × 72** |
| Right x, y · w × h | 453, 618 · 174 × 72 | 380, 622 · 180 × 74 | **453, 618 · 174 × 72** |
| Jump x, y · w × h | 1206, 618 · 174 × 72 | 1256, 622 · 160 × 74 | **1207, 618 · 174 × 72** (1 px rounding) |
| Left centre / Right centre / Jump centre | 306 / 540 / 1293 | 274 / 470 / 1336 | 306 / 540 / 1294 |
| Left ↔ Right gap | 60 | 16 | 60 |
| Bottom margin | 30 | 24 | 30 |
| Side margin from the screen edge | 219 / 220 | 184 / 184 | 219 / 220 |
| Side margin inside the play area (play x 160–1440) | 59 / 61 | 24 / 24 | 59 / 60 |
| Anchoring | 16:9 viewport (symmetric in the play area) | play area | play area, capped at 0.304 × screen height from the edge |
| Hit area | Full-height bands: Left x < ≈ 426, Right ≈ 426–835, Jump > ≈ 835 (Pause / Restart icons win) | Button + ≈ 15 px on each side (+12 px hit, +40 px miss); nothing elsewhere | Full-height bands: Left < 422, Right 422–835, Jump ≥ 835; Pause / Restart win |
| Size / position options | None (the menu has only Sound, Music and Language) | None | None (unchanged) |

How "ours after" was measured: buttons from colour bounds in the release-build screenshot at 001·1; zone splits from
on-device probes in the QA build. The reference zones come from real-touch probes along y 40–718.

![Control band: reference, ours before, ours after](research/touch-controls/compare_control_band.png)

![Overlay: reference (red), before (blue dashed), after (green)](research/touch-controls/overlay_buttons.png)

![Touch zones after](research/touch-controls/touch_zones.png)

Full screenshots of our game: [before, 002·1](research/touch-controls/ours_before_l002s1.png) ·
[after, QA build, 002·1](research/touch-controls/ours_after_l002s1.png) ·
[after, release APK, 001·1](research/touch-controls/ours_after_release_l001s1.png).
The overlay and zone images were drawn from the QA-build measurement, where Left was 1 px further right than in
the release build. The 1 px difference does not show at that scale.

## 3. Why it felt off-hand

1. **Left and Right were packed together and shifted left.** The gap was 16 px instead of 60. The Right centre sat
   at x 470 instead of 540, 70 px left of where a thumb trained on the reference lands. A thumb aiming for Right often
   rested on the Left/Right boundary at x ≈ 372.
2. **Jump was 44 px further right** and 14 px narrower.
3. **Small hit areas.** In the reference, any touch in the lower screen half counts as a button, and so does a touch
   anywhere higher up, in the correct band. Ours missed any touch more than about 15 px outside the drawn button, so
   a thumb that drifted up or sideways dropped the input.
4. **Bugs on held fingers** (found with real touch):
   - **K:** Restart while holding Right left Nib standing, though the finger was still down.
   - **Retry:** with auto-retry off, a touch on the controls did not count as the "tap to retry".
   - **E:** sliding the Right thumb into the Jump area kept moving right. The reference stops, with no jump.

## 4. Changes (`ui/hud/touch_controls.gd`, G2 Sunset Mint style unchanged)

- **Sizes:** all three buttons 174 × 72 (was 180 / 180 / 160 × 74). The outline look is unchanged: mint Left/Right,
  yellow Jump, 9 radius, 3 pt outline, no fill, shadow or gradient.
- **Placement**, in play points (1 pt = 1 px on the OPPO):
  - 30 above the bottom, never above the 580 control line;
  - Left 60 inside the play edge, capped at 219/720 × screen height from the screen edge (so 21:9 and wider do not
    push the buttons inward);
  - 60 gap between Left and Right;
  - Jump mirrors Left;
  - device safe-area insets always win.
  The left-handed setting mirrors the whole layout. The 80–130 % size setting keeps working (unchanged).
- **Touch zones**, full screen height, like the reference:
  - Left/Right split in the middle of the gap;
  - Right/Jump split 208 pt past the Right button;
  - the visible Pause and Restart buttons (+8 pt) keep their own touches.
  Zones only meet, never overlap, so a touch always means exactly one action.
- **Slides:**
  - a move thumb follows the zones (Left ↔ Right switches direction);
  - sliding from a move zone into the Jump zone stops without jumping (matches the reference), and sliding back moves
    again;
  - a jump thumb stays Jump.
- **Bug fixes:**
  - after Restart, held move fingers are re-applied (`resync`);
  - a touch on the controls confirms "tap to retry";
  - focus loss or app pause drops every touch (no stuck input).
- **Not added:** joystick, new buttons or new mechanics. No option to move or resize buttons (the reference has none).

## 5. Touch and multi-touch results (real injected touch, OPPO)

| # | Scenario | Reference | Ours before | Ours after |
|---|---|---|---|---|
| A | Hold Right + tap Jump | jumps while moving | same | same |
| B | Slide Left → Right without lifting | switches direction | same | same |
| C | Hold Left and Right together; release one | stops; the other resumes | same | same |
| D | Holding, slide the finger up off the button | keeps moving | same | same |
| E | Slide from Right into the Jump area | stops, no jump | keeps moving right | **stops, no jump** |
| F | Rapid alternating taps (50 ms gaps) | each tap registers | same | same |
| G | Quick 40 ms tap | moves ≈ 19 px | same | same |
| H | Hold Right, jump repeatedly | every jump fires | same | same |
| I | Release one finger while the other holds | the held one keeps acting | same | same |
| K | Restart while holding Right | keeps walking | **Nib stops** | keeps walking |
| — | Hold through death and respawn | keeps moving after respawn | same | same, nothing stuck after release |
| M | Pause / resume while holding | — | finger dead | touches dropped on pause; lift and press again (intended, see §8) |

**Hit probes after the fix:**
- Left: x 20, 307 (at y 150), 420.
- Right: x 424, 428, 540, 700, 830; (600, 200); (540, 518).
- Jump: x 840, 1292, 1590; (1100, 120).
- The Pause icon pauses, and the Restart icon restarts.

These include the button centres, the edges, and points just outside each button.

**One known difference.** The reference ignores a second-finger tap on its Pause/Restart icons; ours honours it (we keep
the HUD buttons reachable). It is rare during play and kept on purpose.

**W01-002 on touch.** `test_w01002_level_005_flip_stages_clear_on_touch` drives 005·2 and 005·5 with a thumb that slides
between the Left and Right zones, as a player does. 005·2 clears in 291 frames with 1 slide; 005·5 clears in 323 frames
with 3 slides. The flip lock works with the new zones. Feel on the phone is still for the user.

## 6. Responsive check

Other aspect ratios can't be forced on the OPPO (`wm size` is refused), so they are covered by suite 28's layout math
and the schematic below. Shares are of screen width (side) and height (bottom).

| Aspect | Left from edge | Bottom margin | Notes |
|---|---|---|---|
| 4:3 | 4.7 % | 3.1 % | buttons in the band under the room (play bottom above the screen bottom) |
| 16:10 | 4.7 % | 3.8 % | |
| 16:9 | 4.7 % | 4.2 % | |
| 18:9 | 9.7 % | 4.2 % | |
| 19.5:9 | 12.8 % | 4.2 % | |
| 20:9 (OPPO) | 13.7 % | 4.2 % | identical to the reference |
| 21:9 | 13.0 % | 4.2 % | edge cap applies, so the brick walls do not push the buttons inward |

On every aspect the buttons are on screen, under the 580 line (below every floor, so never over Nib, a door or a
landing spot), inside their own zone, and clear of the safe area. A deep cutout pushes them in; the OPPO's 56 px
cutout does not, since it sits outside the buttons' rows. The camera and the stages are untouched.

![Responsive schematic](research/touch-controls/responsive_aspects.png)

## 7. Tests

- **Suite 28 `touch_controls` (new, 7 tests):**
  - the OPPO layout against the reference numbers;
  - the 7 aspects;
  - safe area and handedness;
  - multi-touch, slides and edges;
  - HUD buttons and retry;
  - restart, focus loss;
  - W01-002 on touch.
- **Final targeted run:** suites 01 physics, 05 flow, 07 input edge, 09 lifecycle, 12 runner modals, 16 meta settings,
  19 gameplay bot, 21 batch01 stages (the Level 001–005 smoke), 23 physics lab, 24 engine rework, 25 reference camera,
  26 sunset mint, 27 trap look and 28 touch controls. **150 tests, 3466 checks, 0 failed.** Suite 26 now expects the
  174 × 72 size.
- **Physics:** no physics, player or stage file changed, and suites 01, 21 and 23 pass unchanged.
- **Performance on the OPPO during touch play:** 59.9 FPS average, p95 17.0 ms, max 17.2 ms, no slow frames,
  PSS 185.7 MB (before: 184–190 MB).
- No soak or full real-time run: there was no engine change.
- **Release APK:** installed with `adb install -r`. The save is kept (menu shows 5/200, Continue · LV 006). Level 001
  Stage 1 is open for the user.

## 8. Limitations

- Aspects other than 20:9 are checked by math and tests only, not on a device.
- The reference's anchoring is inferred from one device. Its buttons are symmetric in the 16:9 play area, and that
  rule is copied here.
- Pausing drops a held finger on purpose: after resume, lift and press again. The reference behaves the same way in
  practice, because its pause menu takes the touch.

## 9. For the user to confirm on the OPPO

1. Left, Right and Jump land under the thumbs like the reference. Try a thumb resting slightly high or off the
   button.
2. Sliding Left ↔ Right, and holding a direction while jumping, feel right.
3. 005·2 and 005·5 (flip lines) feel right on touch (W01-002).
4. Nothing gets stuck after death, Restart, pause/resume or leaving the app.

If all four are fine, Phase 4.1.1 can be closed. Pencil: the component `SM/Touch controls`, the room overlay (and so
every board 50 stage view) and the G2 frames now show the new buttons. Press **Cmd+S** in Pencil before the `.pen`
file is committed.
