# L14 (Physics Swap) — phone check measured from `B03Q_c05`, `B03Q_c06`

Written 2026-12-17 from a passive landscape recording of the owner playing reference Level 14 on the phone (no
input injected; no adb or Godot used during the analysis). It answers the L14 items of
[batch03_phone_checklist.md](batch03_phone_checklist.md) steps 19–22 and checks them against the draft
`tools/levels/batch03/l014.py` (read only; nothing in the spec was changed). Background:
[batch03_l14_measured.md](batch03_l14_measured.md), [batch03_unknowns_l14_l15.md](batch03_unknowns_l14_l15.md),
[batch03_contradictions_review.md](batch03_contradictions_review.md). Anything the video does not show is **UNKNOWN**.

| run | content (seconds of the run) |
|---|---|
| `B03Q_c05` | (L13 before 40); devil 44.5–46.3; **S1** 46.9–≈99.3 (4 deaths); ad / transition 99.3–116.7; **S2** 116.7–167.9 (2 deaths); **S3** from 170.9: life 1 dies 192.4 (corridor 1), life 2 dies 202.4 (by hole 1), life 3 dies ≈ 223.7 (saw 2 at button 3), life 4 from 226.2 |
| `B03Q_c06` | S3 life 4 dies ≈ 29.1 (saw 2 at the corridor-2 hole); life 5 32.7 → **door ≈ 96.4 (cleared by play)**; ad (TikTok) 98.5–137.3; devil 137.9–140.8; **S4** life 1 140.9 → death ≈ 158.0; life 2 161.3 → death ≈ 174.3; life 3 176.0 → **pause menu 177.3–181.1, left to the map** (devil 181.5–184.8, map from 184.8) |

**S5 was not reached in this recording.** S4 was not cleared: the owner opened the pause menu in life 3 and left to the
map. `B03Q_c07` from 34.5 s shows another background colour (a06040, not L14's c06040); it was not analysed here.

## 0. Method and units

- Units as in the measured notes: cap px (560 × 252); **play** `x = cap_x × 2.857 − 160`, `y = cap_y × 2.857`.
  Times are `c06@s` run seconds (≈ 30 fps, ± 0.033 s; the capture drops a few frames now and then).
- Per-frame features from `tools/research/extract.py` + `tl.py` (stage squares, retry text, Nib box, held L / R / J),
  row scans of the terrain colour (64, 50, 43) ± 22 on fixed rows (corridor 2 y 108 / 120 / 131, shelf-2 hole y 142,
  corridor 3 y 160 / 175 / 179, button 3-corridor rows y 180 / 182), and zoomed contact sheets.
- Scratch (not committed): script `l14q/saw3.py` in the session scratchpad; features, scans and sheets in
  `~/qaplay-runs/batch03/_analysis/B03Q/l14/` (`B03Q_c05/c06.feats.jsonl`, `c3scan.txt`,
  `s_B03Q_c06_46500_58500.png`, `s_B03Q_c06_145400_145700.png`, `s_B03Q_c06_136000_184000.png`,
  `s_B03Q_c06_176000_240000.png`). Both decompressed `frames.bin` were deleted; the `.gz` were not touched.

## 1. Answers to the phone-check items

| id | performed? | answer | evidence | effect on l014.py |
|---|---|---|---|---|
| **014·3 L14-5** (step 19: stop left of the corridor-3 button, wait ≈ 8 s) | **Yes, longer than asked** (S3 life 5, c06 49.8–90.4: ≈ 40 s without the button) | **Saw 2 drops only after the corridor-3 button. No timer.** It rested at the hole for **41.7 s** while Nib stood in corridor 3, then left the hole **1.00 s after the button** | Saw 2 rests at the corridor-2 hole x 88–111 from **49.72** (Nib fell through the hole at 49.75–49.82, one frame ahead of it). Nib stood at x 224–228 (just left of the button x 275–284) 51.1–55.9, then at x 119–123 (right of the hole) **56.5–89.4**: nothing came. Nib walked right (fast speed, ≈ 175 cap/s) and pressed the button at **≈ 90.40** (button rows 180 / 182 covered at 90.406; walk drops to ≈ 31 cap/s). Saw 2 leaves the hole: shelf-hole row y 142 fills at 91.41, corridor-2 row y 120 empties 91.44–91.64; enters corridor 3 (y 160) at 91.71; on the floor (y 179) at **92.11**; rests at x 92–112; **rolls right from 93.41** at **≈ 105 cap/s (300 play/s)** (128 → 408 cap in 93.85 → 96.52); Nib in the door ≈ 96.4 with the saw ≈ 10 cap behind | Trigger: our `hold_triggers=[S3_SAW2_HOLD]` (the Btn4 zone) **confirms** the reference (hold until the button). Timing: ref = leave the hole **+1.00 s**, on the floor +1.71 s, **roll +3.01 s** after the button. Ours = `{"wait": 2.2}`, 0.3 s drop, roll at **+2.5 s**. The old "2.97 s" (c04 39.3 → 42.27) was the **roll start**, not the drop: it agrees with this 3.01 s. So ours shows the saw in corridor 3 1.2 s later than the reference and rolls it 0.5 s earlier (harder). Proposal (owner decides): `{"wait": 1.0}, {"to": v(140, 484), "time": 0.7}, {"wait": 1.3}, roll 300` = reference; or keep the 2.5 s roll and note "0.5 s earlier than ref" in the decision. Remove the §E2 UNKNOWN |
| **014·4 L14-6** (step 20: Jump on the spawn block before moving) | **Yes** (S4 life 1, **8 presses** on the block, c06 145.49, 146.23, 147.76, 148.20, 148.60, 148.93, 149.47, 149.90) | **A jump exists, but the ceiling stops it at once.** Each press: Nib switches to the jump pose with feet ≈ 5 cap (≈ 14 play) above the block and the head at the ceiling's bottom edge, for 2 frames; on the 3rd frame he is standing on the block again. 8/8 the same, no other effect | Standing box x 277–281 y 20–33 (feet on the block top y 34); jump frames x 275–283 **y 18–28** (pose 9 × 11, head 1–2 cap under the ceiling's bottom y 16–17), e.g. 145.49 / 145.53 → 145.56 standing (zoom sheet `s_B03Q_c06_145400_145700.png`). The return in ≤ 1 frame is much faster than S4's constant 19 cap/s fall (5 cap would take ≈ 0.26 s): why is **UNKNOWN** (landing snap, ceiling bounce or pose only). Also life 2: J held 162.69–163.39 while falling: no effect (no air jump, as before) | "Is there a jump at all" → **yes** (our P-S2 jump kept is right in kind). **Geometry difference:** the reference ceiling sits ≈ 48 play above the block top (block top y 34 cap = 97 play, ceiling bottom ≈ 46–49 play); ours has the block top at 120 and the ceiling bottom at 48 (**72 pt headroom**), so our jump probably rises higher than the reference's 14-play hop. Check in the stage test that a jump on the block only bumps the ceiling and gives no advantage; if it does, lower the ceiling or raise the block to the reference 48 pt headroom. Replace the §E3 jump UNKNOWN text |
| **014·5 L14-9** (step 21: stay on E1 to the ceiling opening) | **Not in this recording** (S5 never reached, see above) | From the owner's statement only (2026-12-17, not on video): E1 **stops** at the opening, Nib stands on it, nothing kills, the stage cannot be cleared (softlock). E1 stop height, time and how long Nib stayed: **UNKNOWN** (no frames) | Note: the old measurement (`L13b_c05`, Nib already off E1) saw E1's top reach **y 18 cap (≈ 51 play) at rel 12.25–12.28** and read that as "leaves through the opening". y 18 is the ceiling's bottom line, so that reading is also consistent with E1 **stopping** inside the opening, as the owner says. Not re-checked frame by frame here (out of this chunk range) | **Contradiction with the draft:** ours (`E1` `to v(0, -816)` + `kill_top_y`, map R7 "riding it out kills", wrong route "ride E1 out") makes E1 leave the room and kill. Reference: E1 stops at ≈ the ceiling line (top ≈ 48–51) and stays. Owner decision needed: (a) copy the reference (E1 stops, a rider is stuck = softlock, needs a guard per our softlock principle) or (b) keep our kill as an addition and mark R7 as changed. The E2 guard `S5_E2_ON` was justified as "the same death as riding E1 out": that premise no longer holds |
| **014·5 L14-15** (step 22: let P3 pass, wait ≈ 15 s on E2) | **Not in this recording** | **UNKNOWN** (no new evidence; the earlier video showed nothing coming again up to rel 26 s) | — | none; `S5_E2_ON` guard stays an owner-approved addition |

## 2. Other observations against the draft

| # | observation | evidence | effect on l014.py |
|---|---|---|---|
| O1 | 014·3: **no timer before button 3 either.** Nib stood 11.5 s in corridor 2 just left of button 3 (x 443–447) past the popped spikes: nothing happened; button 3 then fired the usual chain | c06 14.6–26.1 standing; button 3 / spikes off 26.41; saw 2 at the right wall 27.05 (**+0.64 s**), rolls left ≈ 206 cap/s | Confirms `Saw2` `fire_with=Btn3`, `chain_delay=0.67` (also life 5: spikes off 47.10 → saw 47.73, +0.63 s) |
| O2 | 014·3: saw 2 rolling left reached the hole 1.99 s after it appeared (47.73 → 49.72), ≈ 195 cap/s over the run | row scans y 120 / 131 | Matches the measured ≈ 205 cap/s (585 play/s) within the frame-drop error; no change |
| O3 | 014·3: the fast state carries into corridor 3 until its button (Nib ran ≈ 175 cap/s from the hole to the button, 89.5–90.4), then ≈ 31 cap/s | Nib box per frame | Confirms `Fast` → `Slow2` order; still no evidence for "toggle vs set" (§E1 stays UNKNOWN) |
| O4 | 014·4: life 1 stood 9.6 s on the spawn block (140.9–150.5) while the saw grew; nothing else happened on the block | c06 feats | none |

## 3. Still UNKNOWN

- **L14-9 on video:** E1's stop height and time, and whether anything happens after a long wait on it (owner statement
  only: stops, no death, softlock).
- **L14-15:** a Nib who lets P3 pass and waits on E2 ≈ 15 s (any plate again, kill, reset). Optional: riding P3 into
  the right wall.
- **014·4:** why the ceiling-capped hop lands back in ≤ 1 frame although S4's fall is a constant 19 cap/s.
- **014·3 §E1:** do the speed buttons toggle or set fixed speeds (no new evidence); the gap at the right end of shelf 1.
- S5 in general was not replayed in `B03Q`: to test steps 21–22 the owner must play L14 from S1 (the game has no stage
  select) and clear S1–S4 first.
