# Batch 04 (Level 016–020): difficulty probe (2026-12-18)

Report only, before any play by hand. **A bot that knows the solution shows that a stage can be cleared, not how hard it
is.** The numbers show where a stage has little room for error, so that the owner knows where to look first. Tools,
method and limits are those of [BATCH_03_DIFFICULTY.md](BATCH_03_DIFFICULTY.md). Final tiers wait for the Manual QA (D6).

## Numbers per stage

- **Window**: narrowest take-off window in frames (suite 19); "–" = no measured take-off.
- **Late press / slow reaction**: solution actions that still clear when one action comes late.
- **Stops that kill**: standing still for 2 s after a step.
- **Hold-run**: holding the direction after a step.

| Stage | Tier | Window (f) | Late press 2 f · 5 f | Slow reaction 100 · 200 · 300 ms | Stops that kill | Hold-run: died / blocked | Wrong routes (none clears) | Bot clear (s) |
|---|---|---|---|---|---|---|---|---|
| 016·1 | D5 | 14 | 12/12 · 12/12 | 12/12 · 11/12 · 11/12 | 2 / 6 | 4 / 2 | 4 | 23.55 |
| 016·2 | D5 | 6 | 12/13 · 12/13 | 11/13 · 10/13 · 8/13 | 2 / 10 | 9 / 1 | 6 | 11.6 |
| 016·3 | D5 | 7 | 18/18 · 10/18 | 10/18 · 9/18 · 7/18 | 3 / 10 | 7 / 3 | 6 | 13.0 |
| 016·4 | D5 | 6 | 39/41 · 37/41 | 35/41 · 31/41 · 30/41 | 18 / 22 | 21 / 1 | 6 | 26.2 |
| 016·5 | D5 | 11 | 5/5 · 5/5 | 5/5 · 4/5 · 3/5 | 1 / 2 | 2 / 0 | 5 | 25.28 |
| 017·1 | D4 | – | 5/5 · 5/5 | 5/5 · 5/5 · 5/5 | 0 / 1 | 0 / 1 | 3 | 10.12 |
| 017·2 | D4 | 8 | 6/6 · 5/6 | 5/6 · 3/6 · 3/6 | 1 / 3 | 3 / 0 | 3 | 5.95 |
| 017·3 | D5 | 14 | 8/8 · 8/8 | 8/8 · 7/8 · 4/8 | 1 / 2 | 2 / 0 | 4 | 5.1 |
| 017·4 | D5 | 12 | 9/9 · 6/9 | 5/9 · 5/9 · 3/9 | 2 / 2 | 2 / 0 | 4 | 6.15 |
| 017·5 | D5 | – | 20/20 · 20/20 | 19/20 · 17/20 · 9/20 | 3 / 3 | 3 / 0 | 4 | 10.2 |
| 018·1 | D5 ² | ≈ 15 | 11/11 · 11/11 | 10/11 · 6/11 · 5/11 | 2 / 6 | 6 / 0 | 5 | 5.37 |
| 018·2 | D5 | 14 | 12/12 · 12/12 | 12/12 · 10/12 · 8/12 | 2 / 7 | 7 / 0 | 4 | 7.97 |
| 018·3 | D5 | 8 | 34/35 · 32/35 | 29/35 · 26/35 · 23/35 | 7 / 20 ¹ | 13 / 5 ¹ | 3 | 11.77 |
| 018·4 | D5 | 15 | 25/25 · 25/25 | 25/25 · 19/25 · 18/25 | 4 / 16 | 16 / 0 | 3 | 10.2 |
| 018·5 | D5 | – | 23/23 · 23/23 | 23/23 · 22/23 · 21/23 | 0 / 7 | 1 / 6 | 2 | 17.35 |
| 019·1 | D4 | – | 3/3 · 3/3 | 3/3 · 3/3 · 3/3 | 0 / 1 | 1 / 0 | 4 | 7.17 |
| 019·2 | D5 | 11 | 15/15 · 15/15 | 14/15 · 13/15 · 11/15 | 2 / 6 | 6 / 0 | 3 | 9.8 |
| 019·3 | D5 | 11 | 37/37 · 37/37 | 37/37 · 21/37 · 17/37 | 9 / 19 | 19 / 0 | 4 | 9.87 |
| 019·4 | D5 | 16 | 14/14 · 14/14 | 14/14 · 10/14 · 10/14 | 1 / 3 | 3 / 0 | 5 | 15.85 |
| 019·5 | D5 | – | 12/12 · 12/12 | 11/12 · 11/12 · 11/12 | 1 / 3 | 2 / 1 | 5 | 25.57 |
| 020·1 | D5 | – | 6/6 · 6/6 | 6/6 · 5/6 · 5/6 | 2 / 3 | 2 / 1 | 4 | 4.0 |
| 020·2 | D5 | 14 | 7/7 · 7/7 | 7/7 · 7/7 · 6/7 | 2 / 4 | 4 / 0 | 4 | 5.03 |
| 020·3 | D5 | 9 | 8/8 · 7/8 | 7/8 · 7/8 · 5/8 | 2 / 6 | 6 / 0 | 5 | 23.23 |
| 020·4 | D5 | – | 12/12 · 12/12 | 12/12 · 12/12 · 11/12 | 0 / 4 ¹ | 3 / 1 ¹ | 3 | 11.15 |
| 020·5 | D5 | 8 | 21/22 · 20/22 | 20/22 · 12/22 · 8/22 | 7 / 10 | 10 / 0 | 5 | 19.93 |

¹ 018·3 and 020·4 changed on 2026-12-19 (owner P2, P3): late press and slow reaction measured again with the tolerance
probe; the stop and hold-run columns are from 2026-12-18. Since then a hold-run into 020·4's door dies when it arrives late
in the open phase, and a stop on 018·3's stub longer than ≈ 13 f dies.

## Reading

TOO EASY or TOO STRICT is not given on bot data alone; a lean is stated instead. Every stage still needs a play by hand.

| Stage | Lean | Why |
|---|---|---|
| 016·2 | strict | 6 f take-off window, exactly the D5 floor |
| 016·3 | **strict** | 10 of 18 actions survive a press 5 f late; 7 f window; 4 steps where a pause spoils the cycle |
| 016·4 | strict | 6 f window; 41 actions; 18 of 22 stops kill; 26 s per try |
| 017·4 | strict | 6 of 9 actions survive a press 5 f late; 3 of 9 a reaction 300 ms late |
| 020·5 | **strict** | 12 of 22 actions survive a reaction 200 ms late; 7 of 10 stops kill; 20 s per try |
| 017·1 | easy (D4) | 5 of 5 actions survive 300 ms; no stop kills |
| 019·1 | easy (D4) | 3 of 3 actions survive 300 ms; the trap is in the reading: turning back or resting on the landing dies |
| 020·4 | D5 kept (P3, 2026-12-19) | The niche now crushes: running straight in dies, entry has ≈ 33 f per 2.2 s cycle. Reaction stays lenient (11 of 12 survive 300 ms); the owner judges by hand |
| 018·5 | reading, not execution | 21 of 23 actions survive 300 ms; the pressure is the saw wall behind |
| 019·5 | reading, not execution | 11 of 12 actions survive 300 ms; 26 s per try |
| others | balanced on data | windows 8–16 f, most actions survive 5 f late |

Against Batch 03: no window under its tier floor (D4 7 f, D5 6 f). The two 6 f windows are the narrowest of World 01's
last two batches (Batch 03: 7 f).

## Closer look at five stages (2026-12-18, night)

Other ways of playing, not only the solution with a delay. "f" = frames at 60 per second.

| Stage | Finding | Reading |
|---|---|---|
| 016·3 | The "10 of 18" above is mostly the fixed script of the bot. With player-like routes: the press after the second exit works up to ≈ 23 f after Nib appears, held 10–30 f; the third from −20 to +10 f; the bomb hop from x 250 to 274. Resting 1 s or 5 s on the top step still clears | Not too strict on data. Open question: the price of a retry |
| 016·5 | On the reference clock a stop of 18 f, or 12 f walked too far, still clears; 24 f and 18 f die. Margin ≈ 57 pt (reference ≈ 43–80 px) | Harder than the first draft (≈ 36 f more room) |
| 018·3 | Walking off the bar instead of the last jump works only within ≈ 8 f of landing. Stub, hop to the bar and shrink clock are still needed | No challenge lost |
| 019·1 | Running on clears; turning back at x 300 dies; resting ≈ 60 f or more on the landing dies | Same logic as the reference |
| 020·4 | One decision only: a stop of about 1 s near x 225–280 while the plug falls. Running on, waiting up to 48 f and jumping along all clear | Easy for a D5: proposal P3 in the Design Gate report |

| Added trap | Window | When ignored |
|---|---|---|
| A16-5-1 | Hop from x 830 to 842 (≈ 12–16 f) | Dies |
| A17-2-1 | Hop from x 898 to 924 | Dies |
| A18-3-1 | Since P2 (0.5 s): a hop onto the bar and straight on clears after a rest of 0–13 f on the stub; walking along the bar first, 0–7 f. Was: rest up to 32 f, stub at ≈ 54 f | Dies (the bar falls with the stub) |
| A20-4-1 | Since P3: entry from a stop at the niche ≈ 33 f per 2.2 s cycle; walking in during the last ≈ 20 f of the open phase dies | Dies (crush) |
| A18-5-1 | Turn at x 895 or more; 890 dies | Dies |
| A19-2-1 | Step back to x 866 or less; 872–906 dies | Dies |
| A20-1-1 | Wait at x 135 or more; 130 dies | Dies |

## Bypass and softlock

| Finding | Result |
|---|---|
| 018·3: the last jump is not needed (2 findings) | Nib can walk off the bar and drop to the door ledge. He has met R1–R3 and A1 by then, so it is accepted |
| 016·2 step 18, 018·3 steps 16 and 38 | Nib waits 2 s, then clears with an adapted route (7 / 7, 6 / 6 and 4 / 7 variants): the bot script loses its timing, no softlock |
| 018·2 step 14, 020·3, 020·5 | Same, cleared by hand earlier the same day |
| 016·3 (4 steps) | The pad or the stamp goes on without Nib. He can drop into the chasm at once: a dead end, not a softlock |
| Every other stage | No stuck step, no bypass |

## Re-run

```
for L in 16 17 18 19 20; do
  godot --headless --path . res://tools/levels/tolerance_probe.tscn --fixed-fps 60 -- --level=$L --out=$PWD/tests/output/tolerance/l0$L.json
  godot --headless --path . res://tools/levels/feasibility_probe.tscn --fixed-fps 60 -- --level=$L --out=$PWD/tests/output/feas/l0$L.json
done
```

² 018·1 re-measured 2026-12-19 after the owner's Manual QA (redesign: falling top of pillar 2, opening floor before the
door; D4 → D5). Window = the door-pit take-off (x 1005 to ≈ 1068). Pillar 2's foot must be pushed past x 830
(790 / 810 / 820 crush). Feasibility: bypass 0; one "stuck" (2 s stop just before the door pit, then the script's
jump without the direction) is a script desync, not a softlock: the same stop followed by a running jump clears,
waiting there forever does not kill, and walking on into the pit dies.
