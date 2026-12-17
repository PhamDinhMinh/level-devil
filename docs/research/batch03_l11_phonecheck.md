# L11 (Saw Blades) — phone check measured from `B03Q_c01`, `B03Q_c02`

Written 2026-12-17 from a passive landscape recording of the owner playing reference Level 11 on the phone (no
input injected; no adb or Godot used during the analysis). It answers the L11 items of
[batch03_phone_checklist.md](batch03_phone_checklist.md) steps 1–6 (incl. 5b / N1) and checks them against the draft
`tools/levels/batch03/l011.py` (read only; nothing in the spec was changed). Background:
[batch03_l11_measured.md](batch03_l11_measured.md), [batch03_unknowns_l11_l12.md](batch03_unknowns_l11_l12.md),
[batch03_contradictions_review.md](batch03_contradictions_review.md). Anything the video does not show is **UNKNOWN**.

| run | content (seconds of the run) |
|---|---|
| `B03Q_c01` | map 0–36; S1 38.0–64.5 (1 life, **cleared by play**, door ≈ 64.54); devil + ad 65–81 ("AD-FREE" popup closed); S2 81.3–177.9 (16 lives, **cleared by play**, door ≈ 177.9; "Skip >>" shown from ≈ 108 s, **not** used); ad 180–198; S3 202.6–223.4 (4 lives, **cleared by play**, door ≈ 223.4); S4 226.6–240.0 (life 1) |
| `B03Q_c02` | S4 0–51.5 (6 lives in all, **cleared by play**, door ≈ 51.4; Skip shown, not used); ad 54–120; S5 122.6–219.8 (4 lives, **not cleared**: after death 4 the owner respawned, opened the pause menu ≈ 218.5 and left to the map ≈ 220–223) |

Chunk gap: `c01` 239.99 → `c02` 0.05 ≈ 1.2 s (S4 life 1 dies inside it: the retry screen is up at `c02` 0.06).

## 0. Method and units

- Units as in the measured notes: cap px (560 × 252); **play** `x = cap_x × 2.857 − 160`, `y = cap_y × 2.857`
  (± 3 px). Our pt in `l011.py` are not play px in every stage (011·2: our x ≈ play x − 41, e.g. `S2_PARK` 884 =
  play 925). Times are `c01@s` / `c02@s` (≈ 30 fps, ± 0.033 s).
- Background (249, 190, 119), terrain / saws (114, 79, 58) ± 30, Nib near black, a held button is filled
  (B < 100). Per-frame Nib box, held L / R / J, saw extents from brown runs on fixed rows (S1/S2 y 457 and 474,
  S2 giant y 357/429, S3 y 229–374, S4 shaft-wall strips and the bottom corridor row, S5 rows y 180 / 217 / 277 /
  543 / 571), plus zoomed contact sheets.
- Scratch tools (not committed): session scratchpad `l11q/` (`trk.c`, `rows.c`, `s4.c`, `parse.py`, `s2sum.py`).
  Row dumps and sheets: `~/qaplay-runs/batch03/_analysis/B03Q/` (`c01.trk`, `c02.trk`, `s1–s5*.txt`,
  `s_B03Q_*.png`). The decompressed `frames.bin` files were deleted; the `.gz` were not touched.
- Death time = first frame of the burst (the "TAP TO RETRY" text comes ≈ 0.7–1 s later).

## 1. Answers to the phone-check items

| id | performed? | answer | evidence | effect on l011.py |
|---|---|---|---|---|
| 011-1a (S1: jump the saw while it moves **right**) | **Attempted, not achieved** | UNKNOWN. The owner followed the right-moving saw from 61.30 (Nib at 312, saw left edge ≈ 470) but cannot overtake it (Nib 246 vs saw 214 px/s); the saw turned at its right end (right edge 923) at c01@63.30, **0.14 s before** the jump press (63.437), so it was moving **left** when Nib passed over it | c01@63.30 turn (left edge 879 → 877); J 63.437; stop 63.47 at left edge 849 with Nib cx 844 (the known "leading edge reaches Nib's centre" stop); grows from 64.04 (+0.57 s); rolls right from 64.51 (+1.04 s) at ≈ 417 px/s; Nib enters the door 64.54 ahead of it | none (`jump_over_dir −1` stays; one more left-moving stop sample, same numbers) |
| 011-2c (S2: jump back **left** over the saw during its 1 s wait) | **No** | UNKNOWN as asked. In all 5 lives with a chase the jump back was made **after** the rush had started (108.60, 116.49, 150.84; lives 3 and 15 were hit). But see §2: the giant grew in every life where the chaser **sank** under an airborne Nib (5/5), and did **not** grow in the 2 lives where it hit Nib without sinking | §2 table: lives 5, 6, 11, 13, 15 vs 3, 9 | Contradiction with the draft's unconditional `{"wait": 0.13}` + giant (see §3, C2) |
| 011-2d (S2: jump straight over the post-giant pop-up) | **Yes, once** (+ once walked into it) | **Not passable with a jump from the trigger point** (1/1): the jump press at take-off and the rise were the same frame; Nib landed on it and died. The earlier life ran into it without jumping | Life 13: J at c01@158.39 with Nib at 927; pop-up up at 1000–1049 in that frame; Nib over it at 158.66–158.79 (x 991 → 1024, feet 420 → 457) and died on it ≈ 158.85 (sheet `s_B03Q_c01_158300_159200.png`). Life 6: rise at 124.84 with Nib at 917 on the ground, Nib ran on (R only) into it, death ≈ 125.2 | Draft says "ours rises 0.37 s ahead of a walking Nib, so ours can be jumped". The reference gives no evidence it can be jumped (now 0 / 4 tries: a7, a8, a10, B03Q). Trigger confirmed again: Nib x 917 (ground) / 927 (take-off) |
| 011-2a (S2: cross early, stand just past the saw's left end ≈ 470 for the next left turn) | **No** (not at ≈ 470) | "Decided once" vs "narrow band" still open. One more no-chase life with 5 later left turns and Nib on the ground far right: no chase | Life 16 (clear): crossed with Nib over the saw at its turn (168.35, Nib 447, saw 403–449); later left turns 169.69 (Nib 769), 171.02 (774), 172.36 (734), 173.69 (920), 175.03 (677): no stop, no chase | No change to `turn_once`. **But** the stop itself is not tied to the left turn: see §3, C1 |
| 011-3a (S3: walk into the r 23 bump) | **Yes** | **Kills** | Life 2: shrink trigger 212.17 (Nib 480), Nib held R only (no J, feet on the platform y 374–383) and walked into the bump (617–663); death burst c01@212.71 (sheet `s_B03Q_c01_212450_212950.png`) | Confirms the draft ("every saw kills on contact"); remove this UNKNOWN |
| 011-4f (S4: full replay to the door, no pause) | **Yes** | Clean replay: life 6 c02@36.0–51.4 cleared, no pause. 5 deaths before (life 1 in the chunk gap; lives 2–5 below) | Life 6: walk-off 36.6, saws swap 36.76, landing 37.53, run right; corner saw rolls ≈ 39.37 when Nib ≈ 626; ladder 2 40.0–41.4, middle corridor left 41.5–43.4 (**nothing came along the middle corridor**), ladder 1 43.5–45.0, top corridor right, shaft drop 47.0 → landing 47.7 at x 846, waits at 917 48.3–48.8, jumps the room pop-up 48.9–49.6, stands at 1097 49.6–51.2, door 51.4 | none (the reference has no middle-corridor saw; our A1 is an addition, as the map says) |
| 011-4b (S4: stand on a low rung 2–3 s when the corridor saw parks) | **Yes** (on the **second** rung, y 480, not the lowest) | **Timer**: the saw climbed while Nib stood still, and killed him on the rung | Life 5: corner saw rolls 25.93 (Nib 614), parks at the ladder-2 foot 26.83; Nib J to rung 529 (26.47), J to rung 480 (26.93), stands with **no button** 27.20–28.04; saw starts climbing 27.70–27.74 (**0.87–0.91 s after parking**, own1 0.87 s), reaches Nib ≈ 28.10, death 28.13 (sheet `s_B03Q_c02_27100_28300.png`) | Confirms the timer. Our park `{"wait": 0.8}` is ≈ 0.07–0.1 s shorter than both samples (0.87, 0.87–0.91): harder by ≈ 2–3 frames |
| N1 / 011-4d (S4: when do the shaft saws run down?) | **Not as scripted** (nobody stood 2 s with no input), **answered by 5 lives** | **A timer from the wall swap, not the landing, not a step.** Top saw (now on the left wall) runs down **0.935–0.97 s** after the swap; the lower saw (right wall) comes down **1.436–1.438 s** after the swap, 5/5 lives, including life 2 where Nib **died in the air and never landed**, and lives 3–4 where Nib, after landing, pressed L into the wall and did not move | swap → top saw / lower saw: life 2 12.06 → 13.00 / 13.50; life 3 14.60 → 15.54 / 16.04; life 4 19.08 → 20.02 / 20.52; life 5 22.96 → 23.93 / 24.39; life 6 36.76 → 37.69 / 38.19. A straight fall lands 0.77 s after the swap (15.37, 19.85, 23.72, 37.53), so "landing + 0.17 s" also fits lives 3–6 but **not** life 2. own1 (71008–71140 swap → 72008 / 72544) fits the same timer | Draft: SawB (upper → left wall) holds until `S4_LAND` and runs down at the landing (= swap + 0.77 s: **0.17 s earlier** than the reference); SawA (lower → right wall) waits `S4_LAND` + 0.44 (= swap + 1.21 s: **0.23 s earlier**). Reference = both on a timer from the swap (0.94 s and 1.44 s). See §3, C3 |
| 011-5b (S5: wait ≈ 20 s in the bottom-left pocket — does saw 1 come again?) | **Yes** | **No, not within 13 s.** Saw 1 made one trip and did not come out again while Nib waited in the pocket | Life 2: Nib drops into the pocket 149.16–150.36 (x 174, floor 577) and stands **21.7 s** (150.36–172.11) with no input. Saw 1: first visible 149.69, bounce ≈ 155.2 (right edge 1037), last visible 158.78 going into the left wall; nothing on its row (y 217, x 280–1100) or the block-top row (y 180) from 158.98 to 172.11. Saw 2 and saw 3 never came. Then Nib walked out and fell into the pit (death ≈ 173.0) | The pocket is a dead end in the reference too (draft note OK). Whether saw 1 comes again while Nib stays **on the spawn ledge** is still UNKNOWN (draft `again_rect=S5_LEDGE` stays an addition) |
| 011-5a (S5: touch saw 1's underside) | **Not deliberately**; one accidental side / lower-side contact | Side contact (right side, down to below the centre line) **does not kill** (one more sample). True underside contact: still UNKNOWN | Life 1: Nib walked off the ledge as saw 1 came out and fell along its right side, sprite overlapping the disc from 126.45 to 126.68 (Nib cx ≈ 15 cap px right of the disc centre, overlap down to below the centre), no death; he fell into the pit (death ≈ 127.3) (sheet `s_B03Q_c02_126400_127000.png`) | Consistent with the draft's `kill_band 0.5` (|dx| > r/2 is safe: this contact had dx ≈ 0.85 r) |

## 2. S2 lives (c01) — chase, sink and giant

Saw left edge in play px; "stop" = the patrol saw stops for the chase; sink = the chaser shrinks to a ≈ 20–23 px
wide bump while it passes Nib.

| life | span | crossing | stop (Nib cx, saw left edge) | wait | after | end |
|---|---|---|---|---|---|---|
| 1 | 82.8–90.5 | J 88.90 from 377; Nib over the saw at its left turn (89.10, cx 451) | no chase | — | patrol on | hit by the patrol saw coming back (≈ 89.5) |
| 2 | 91.1–93.6 | J 92.21 from 360; Nib left of / over the saw at the turn | no chase | — | — | landed against the saw ≈ 92.9 |
| 3 | 96.3–99.9 | J 97.44 from 410 | **97.77, Nib 491, saw 414 (mid-patrol)** | 0.97 s | Nib stood at 649; rush 98.74; Nib airborne at 600, hit at ≈ 98.96, **no sink** | chaser ran on to ≈ 1080, then shows **small at 900–949 from 99.71 to the respawn (≥ 1.6 s), no giant** |
| 4 | 101.3–104.2 | J 102.82 from 373; Nib over it at the turn | no chase | — | — | hit by the patrol saw ≈ 103.5 |
| 5 | 105.8–112.3 | J 106.96 from 406 | 107.26, Nib 480, saw 403 (turn) | 0.97 s | rush 108.23; Nib jumped back left from 720 (108.60), **sink 108.70–108.80**; stop ≈ 108.90 centre ≈ 855; giant from ≈ 109.0 | Nib stood at 486; killed by the rolling giant ≈ 111.9 |
| 6 | 112.8–126.2 | J 114.15 from 311 (landed behind the saw); J 114.95 from 440 behind the right-moving saw, which turned at its right end (115.05) and came back under Nib | **115.38, Nib 551, saw 477 (mid-patrol)** | 0.97 s | rush 116.35; jump back from 720 (116.49), **sink 116.65–116.75**; stop ≈ 116.89 centre ≈ 841; giant; Nib waited at 166, giant gone ≈ 120.1 | pop-up rose 124.84 (Nib 917, ground), Nib ran into it ≈ 125.2 |
| 7 | 126.6–129.1 | J 127.78 from 394; Nib over it at the turn | no chase | — | — | landed on the saw ≈ 128.15 |
| 8 | 129.5–131.7 | J 130.65 from 419 into the saw | — | — | — | ≈ 130.7 |
| 9 | 132.8–136.6 | J 133.80 from 443 | **133.98, Nib 491, saw 414 (mid-patrol)** | 1.00 s | rush 134.98; Nib ran on, jumped forward at 886 (135.60), hit ≈ 135.7, **no sink** | chaser ran to ≈ 1040, then **small at 900–949 to the respawn (≥ 1.4 s), no giant** |
| 10 | 137.5–139.6 | ran into the saw ≈ 138.65 | — | — | — | — |
| 11 | 140.0–144.0 | J 140.88 from 383 | 141.21, Nib 463, saw 403 (turn) | 1.07 s | rush 142.28; Nib jumped forward at 806; **sink 142.95–143.05** under him; Nib died ≈ 143.05 at 904 | chaser stopped ≈ 143.2 centre ≈ 1015 and **grew into a giant by the door** (143.7) |
| 12 | 144.6–147.2 | J 145.76 from 386; over it at the turn | no chase | — | — | landed on the saw ≈ 146.2 |
| 13 | 148.4–159.8 | J 149.37 from 397 | 149.70, Nib 480, saw 403 (turn) | 1.00 s | rush 150.70; jump back from 577 (150.84), **sink 150.90–151.00**; stop 151.14 centre ≈ 726; giant; Nib waited at 137; giant gone ≈ 154.3 | 011-2d: J at 927 as the pop-up rose (158.39), landed on it ≈ 158.85 |
| 14 | 160.2–162.6 | J 161.20 from 383; over it at the turn | no chase | — | — | landed on the saw ≈ 161.65 |
| 15 | 163.0–166.4 | J 163.94 from 430 | **164.17, Nib 487, saw 414 (mid-patrol)** | 0.97 s | rush 165.14; Nib (L, slightly airborne at 603) hit ≈ 165.40 **while the chaser sank** (14–15 px wide) | chaser stopped ≈ 165.70 centre ≈ 757 and **grew into a giant with Nib dead** |
| 16 | 167.1–177.9 | J 168.15 from 397; over it at the turn (168.35) | no chase | — | 5 later left turns with Nib at 677–920 on the ground: no chase; no pop-up on the walk past 915–935 | **door ≈ 177.9 (clear)** |

## 3. Contradictions with the draft `l011.py`

- **C1 — 011·2 the chase stop is not tied to the left turn.** In 4 of 7 chases the patrol saw stopped
  **mid-patrol** while moving left (left edge 414, 477, 414, 414: lives 3, 6, 9, 15), not at its left end (403).
  Every stop came when the airborne Nib that jumped over it got **≈ 17–29 px past the saw's right edge**
  (Nib cx 483–491 vs right edge 460–463; 543–551 vs 523; 480–487 vs 463). At the left end the old reading fits
  (Nib 463–480 with right edge 449–451, lives 5, 11, 13). Life 6 is a case the draft cannot produce: Nib jumped
  over the saw just after its **right** turn and it stopped at 477, 0.3 s before it would have reached its left end.
  Draft: `turn_end −1`, `turn_x`, `turn_once` (the decision happens only at a left turn). Effect: with the draft
  the chase in such a crossing starts ≈ 0.05–0.3 s later and from x 403 instead of where the saw is. The wait
  after the stop is 0.97–1.07 s (draft 1.0: OK).
- **C2 — 011·2 the giant follows a sink, and grows where the chaser stops.** Giants: 5 lives, every one after a
  sink (lives 5, 6, 11, 13, 15; in 11 and 15 Nib died during or right after the sink and the giant still came). No
  giant: 2 lives (3, 9) where the chaser hit Nib without sinking; it then ran on to ≈ 1040–1080 and showed small at
  900–949 for ≥ 1.4–1.6 s until the respawn. The giant's centre is **not fixed**: ≈ 726, 757, 841, 855, 1015
  (play), ≈ 0.1–0.2 s after the chaser re-emerges, ≈ 120–200 px past the sink point (old samples a4 / a5 / a8: 925).
  Draft: rush to the fixed `S2_PARK` (884 pt = play 925), `{"wait": 0.13}`, then the giant whatever happened.
  Effect: a jump back that sinks the chaser early (x ≈ 580) makes the reference giant grow at ≈ 726, so it reaches
  Nib's waiting spot sooner than ours; a chaser that just kills Nib makes no giant in the reference. Whether a giant
  comes with **no** jump at all (011-2c) is still not tested with Nib alive.
- **C3 — 011·4 the shaft saws run on a timer from the swap** (§1 N1). Ours run at the landing (+ 0.44 s for the
  lower one): 0.17 s and 0.23 s earlier than the reference on a straight fall, and only if Nib lands.
- **C4 — 011·5 saw 1 shows later than the "0.35 s" of the old notes.** Its cap first shows at the wall face
  (x 40–109, row y 180) **0.97–1.04 s after the first R press**, 4/4 lives (124.41 → 125.38; 148.65 → 149.69;
  175.17 → 176.21; 188.02 → 189.02), while Nib stood still at 229–254 after a short tap; it then moves at
  ≈ 167 px/s. The draft fires it `chain_delay=0.35` after `Start`. Whether old "0.35 s" and this "1.0 s" are two
  events of the same saw (start moving inside the wall vs first visible) is UNKNOWN; check how far inside the wall our
  saw starts before changing anything.
- **C5 — 011·5 saw 3 shows ≈ 0.5 s after Nib passes x ≈ 980** (2/2: Nib on saw 1 crossed ≈ 181.37 and ≈ 194.2,
  saw 3 first visible at the pocket's left wall 181.87 and 194.77), against 0.20–0.23 s in the old notes. The x line
  itself still fits (011-5c). Draft: `trigger_rect r(992, 0, 4, 288)` with no delay.
- **Not a contradiction, noted:** 011·2 the chaser sinks under an airborne Nib (5 more samples; draft `duck 11.5`
  OK); 011·2 R4 pop-up trigger x 917 / 927 (OK); 011·3 stab at Nib cx 610 / 614 and the timed giant ≈ 2.2–2.4 s after
  the shrink trigger (220.4 → 222.6–222.8; OK); 011·4 the corridor chaser starts at Nib x ≈ 614–626 (OK);
  011·5 rides on saw 1 (feet 169 = its top) and on saw 3 (feet 549–551) (OK); 011·5 life 3 died walking off the
  **front** of saw 3 (Nib at 1006 past its right edge 1000, before the door ledge at 1097: a fall, not a saw kill);
  life 4 fell past saw 3's right side without touching it.

## 4. Still UNKNOWN

- 011-1a: does the S1 saw stop when jumped while it moves right? (Not reachable by following it; only possible at
  its right turn, and the try came 0.14 s late.)
- 011-2c: does the giant come when Nib jumps back over the chaser **during its 1 s wait** (no sink), with Nib alive?
  The new data say "giant only after a sink" (5 / 5 vs 0 / 2), but the two no-giant lives had Nib dead.
- 011-2d: can the post-giant pop-up be cleared at all (e.g. a jump from x ≥ 960 after it is up)? 0 / 4 so far.
- 011-2a: "decided once" vs "narrow band ≈ 455–475" (nobody stood at ≈ 470 at a later left turn). And the exact
  mid-patrol stop threshold (≈ 17–29 px past the right edge, from 4 samples).
- 011-4b on the **lowest** rung (Nib stood on the second rung); the climb speed was not re-measured.
- 011-5a: true underside contact of a flying saw.
- 011-5b on the ledge: does saw 1 come again if Nib stays on the spawn ledge after it has gone back?
- C4 / C5: what event the old 0.35 s / 0.20 s measured (needs a look at `owner_rec1` with the same rows).
- S5 was not cleared in this session; no new S5 clear route data.
