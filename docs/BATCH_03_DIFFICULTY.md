# Batch 03 (Level 011–015) — difficulty probe (2026-12-18)

Report only. Nothing in the game was changed to make a stage easier or harder: every finding below goes to the
owner, who decides with their own hands. Branch `feat/world-01-batch-03`, built on `34b7300` plus the 013·4 HUD
look fix of the same day (look only, no geometry or timing change).

## What was measured

A bot that clears 25 / 25 stages only proves each stage *can* be cleared. To see how much room a human has, the
existing tools were run against every stage's spec solution, with no new framework (one small probe next to
`window_probe`):

| Question (owner, 2026-12-18) | Tool | What a number means |
|---|---|---|
| Press 2–5 frames early or late | `tools/levels/tolerance_probe.gd` (new, report only): one action at a time 2 or 5 f late / early; for flight one flap shifted ±2 / ±5 f with every later flap on time | share of the solution's actions that still clear with 0 deaths |
| React 100–300 ms late | same probe: one action 6 / 12 / 18 f late (100 / 200 / 300 ms), nothing else adjusted | share of actions that survive a slow reaction there |
| Take-off room | suite 19 timing windows (the overview's "Narrowest window"); `tolerance_probe --try` sweeps of the take-off / landing spot where a late-2 press failed | frames (at the walk, 1 f ≈ 4.1 pt) |
| Routes a first-time player tries | suite 19 wrong routes (each must die; all pass) and the feasibility probe's hold-run toward the exit | count of plausible wrong routes; hold-runs that die / hit a wall |
| Stop where it looks safe | feasibility probe pause: stop 2 s after each standing step, then finish | stops that kill / stops tried |
| Recovery | slow-reaction columns above, `--try` variants (a later cycle, another take-off spot, a stop first), and the cost of a death (bot clear time: a death restarts the stage) | |
| Surprise | VTC (suite 27: no tell before a trap moves, all stages), the R + A trap count, the stops and hold-runs that kill | |

Limits, read before the table:

- The bot plays a fixed script. A failure at **late 2 f** often only means the bot's press sits at the edge of a
  wide window; the `--try` sweeps show this for 013·5 (first flip clears from x ≤ 248 to 284, ≥ 9 f; the bot
  flips at 280) and 014·1 (jump x 796–820 clears, 7 f; the bot jumps at 800). The window columns are the honest
  measure for take-offs.
- **Flight (L012)** is open loop for the bot: a flap moved 5 f changes Nib's height for the rest of the run and the
  bot never corrects; a human does, with the next flap. The ±2 / ±5 f columns are an upper bound on strictness,
  and the slow-reaction columns mean nothing there (marked n/a).
- Deaths of the bot are never used as a difficulty grade (owner rule). The classes below weigh the numbers against
  the owner's own playtest notes of 2026-12-17 (BATCH_03.md "Owner playtest").

## Numbers per stage

| Stage | Tier | Narrowest window (f) | Sloppy press: late 2 f · late 5 f (flight: one flap ±2 · ±5 f) | Slow reaction 100 · 200 · 300 ms | Stops that kill | Hold-run: died / blocked | Wrong routes (all die) | Retry cost (s) |
|---|---|---|---|---|---|---|---|---|
| 011·1 | D4 | 8 | 6/6 · 5/6 | 5/6 · 3/6 · 3/6 | 4 / 4 | 4 / 0 | 4 | 4.00 |
| 011·2 | D4 | 9 | 5/6 · 4/6 | 4/6 · 4/6 · 3/6 | 4 / 4 | 4 / 0 | 5 | 4.28 |
| 011·3 | D5 | 11 | 6/6 · 6/6 | 5/6 · 4/6 · 3/6 | 2 / 4 | 4 / 0 | 4 | 5.15 |
| 011·4 | D5 | 8 | 20/20 · 20/20 | 19/20 · 12/20 · 12/20 | 10 / 15 | 12 / 3 | 6 | 13.23 |
| 011·5 | D5 | – | 15/15 · 15/15 | 14/15 · 6/15 · 6/15 | 5 / 8 | 8 / 0 | 7 | 12.53 |
| 012·1 | D3 | – | ±2: 14/14, 12/13 · ±5: 2/14, 0/13 | n/a (open loop) | 0 / 2 | 2 / 0 | 6 | 5.67 |
| 012·2 | D4 | – | ±2: 43/47, 44/46 · ±5: 25/47, 24/46 | n/a (open loop) | 0 / 2 | 2 / 0 | 7 | 19.77 |
| 012·3 | D5 | – | ±2: 36/38, 36/37 · ±5: 24/38, 23/37 | n/a (open loop) | 0 / 2 | 2 / 0 | 5 | 14.83 |
| 012·4 | D4 | – | ±2: 19/28, 16/25 · ±5: 10/26, 7/24 | n/a (open loop) | 0 / 2 | 2 / 0 | 5 | 12.60 |
| 012·5 | D5 | – | ±2: 95/108, 88/106 · ±5: 38/107, 38/106 | n/a (open loop) | 0 / 2 | 2 / 0 | 7 | 33.55 |
| 013·1 | D5 | 11 | 25/25 · 18/25 | 18/25 · 15/25 · 18/25 | 6 / 13 | 12 / 1 | 7 | 6.93 |
| 013·2 | D5 | 11 | 13/14 · 13/14 | 13/14 · 11/14 · 11/14 | 9 / 11 | 5 / 6 | 3 | 5.95 |
| 013·3 | D4 | 16 | 25/25 · 25/25 | 25/25 · 22/25 · 11/25 | 2 / 12 | 12 / 0 | 6 | 7.93 |
| 013·4 | D5 | 11 | 29/29 · 28/29 | 28/29 · 25/29 · 22/29 | 5 / 14 | 14 / 0 | 7 | 10.45 |
| 013·5 | D5 | 9 | 24/30 · 24/30 | 19/30 · 15/30 · 15/30 | 1 / 6 | 4 / 2 | 6 | 9.48 |
| 014·1 | D4 | 7 | 14/16 · 12/16 | 11/16 · 9/16 · 8/16 | 8 / 11 | 8 / 3 | 6 | 10.42 |
| 014·2 | D5 | 16 | 19/19 · 17/19 | 16/19 · 12/19 · 10/19 | 3 / 7 | 7 / 0 | 10 | 19.70 |
| 014·3 | D5 | 10 | 11/12 · 9/12 | 7/12 · 7/12 · 7/12 | 4 / 9 | 9 / 0 | 7 | 25.88 |
| 014·4 | D5 | – | 7/8 · 7/8 | 7/8 · 7/8 · 7/8 | 3 / 4 | 2 / 2 | 3 | 9.73 |
| 014·5 | D5 | 8 | 22/23 · 18/23 | 17/23 · 15/23 · 7/23 | 12 / 16 | 16 / 0 | 11 | 27.37 |
| 015·1 | D3 | – | 7/8 · 7/8 | 7/8 · 7/8 · 6/8 | 3 / 4 | 2 / 2 | 2 | 9.38 |
| 015·2 | D5 | – | 5/6 · 5/6 | 4/6 · 4/6 · 4/6 | 1 / 2 | 2 / 0 | 3 | 6.17 |
| 015·3 | D5 | – | 15/15 · 15/15 | 15/15 · 13/15 · 12/15 | 3 / 9 | 7 / 2 | 4 | 8.97 |
| 015·4 | D5 | – | 35/35 · 35/35 | 33/35 · 22/35 · 21/35 | 13 / 24 | 11 / 13 | 5 | 16.45 |
| 015·5 | D5 | 10 | 37/37 · 36/37 | 36/37 · 34/37 · 30/37 | 10 / 22 | 14 / 8 | 8 | 25.80 |

Raw data (not committed, regenerated by the commands at the end): `tests/output/tolerance/l011–l015.json`,
`tests/output/feas/l011–l015.json`.

### Extra checks with `--try` (a late player adapting)

| Stage | Variant | Result |
|---|---|---|
| 011·2 | Start the run 0–19 f after control, jump at x 320–368 | clears only when the run starts 11–16 f after control (6 f, 0.1 s); the next saw cycle gives the same room again (97–101 f, cycle 1.38 s) |
| 011·2 | Stop before the saw (x 200–330, survives 200 f there), wait 0–90 f, then cross (x 316–372) | 0 / 1365 clear with the solution's second jump; 715 cross the patrol saw and die later (the chase and roller run on their own clock); with the second jump re-placed (x 560–728), 5 of 40 sampled crossers finish |
| 013·5 | First flip spot x 248–312 | clears 248–284 (≥ 9 f, matches suite 19) |
| 014·1 | Jump on the way back, x 760–840 | clears 796–820 (≈ 7 f = the D4 floor) |
| 014·4 | Stop under the rising door, x 640–708 | clears 664–688 (24 pt ≈ 6 f at the walk = the D5 floor) |
| 015·1 | Stop over the moved door during the wrap fall, x 680–740 | clears 704–732 (28 pt ≈ 7 f) |
| 015·2 | Stop over the door ledge, x 40–108 | clears 68–96 (28 pt ≈ 7 f) |

## Classes

TOO EASY / BALANCED / TOO STRICT / NEEDS MANUAL REVIEW. No stage is graded TOO EASY or TOO STRICT on bot data
alone; where the data leans one way the stage is NEEDS MANUAL REVIEW with the lean stated.

| Stage | Class | Why (data) | Owner so far |
|---|---|---|---|
| 011·1 | BALANCED | window 8 f (D4 floor 7); every stop and every hold-run dies, so the saw must be read, but a death costs 4 s | visual fix only |
| 011·2 | **NEEDS MANUAL REVIEW** (leans TOO STRICT) | the crossing needs the run started in a 6 f phase of the 1.38 s saw cycle; a player who first stops before the saw (it looks safe and is) crosses about half the time and then rarely finishes (5 / 40 sampled), because the chase and roller run on their own clock. Reference values are kept (R1–R4); the A2 roller ("no pause after the crossing") adds the pressure | played 2026-12-17, no difficulty remark |
| 011·3 | BALANCED | window 11 f; every action takes a 5 f slip; half the stops are safe | visual fix only |
| 011·4 | BALANCED | window 8 f; 20 actions, all take a 5 f slip; 12 / 20 survive a 200 ms late reaction; 10 / 15 stops kill; 13 s per try | low tunnel added (look/route unchanged) |
| 011·5 | NEEDS MANUAL REVIEW | timing is forgiving (15 / 15 at 5 f) but 9 / 15 actions fail at a 200 ms late reaction: the riders want prompt moves; the edge slip (the owner's point) is a feel the probe cannot measure | **owner list: edge-slip feel** |
| 012·1 | BALANCED (weak data) | one flap ±2 f holds (14 / 14, 12 / 13); ±5 f nearly always fails in open loop; short (5.7 s); stopping is impossible in flight | played, no difficulty remark |
| 012·2 | BALANCED | ±2 f holds 43–44 / 47; ±5 f about half | **OK (owner, 17 Dec evening)** |
| 012·3 | BALANCED | ±2 f holds 36 / 38; ±5 f about 60 %; pedestal now locked by suite 31 | **OK (owner, 17 Dec evening)** |
| 012·4 | BALANCED | the strictest flight stage: one flap ±2 f holds only 16–19 / 25–28 | "quite good" (owner, 17 Dec) |
| 012·5 | NEEDS MANUAL REVIEW | ±2 f holds 88–95 / 108, but 111 flaps over 33.5 s: one late flap near the end costs the whole run | **owner list: difficulty after the stub change** |
| 013·1 | NEEDS MANUAL REVIEW | after the A rows, 7 of 25 actions fail at a 5 f slip (the tightest L013 stage); window 11 f; 6 / 13 stops kill | **owner list: difficulty vs the reference** |
| 013·2 | NEEDS MANUAL REVIEW (may still lean easy) | execution is loose (13 / 14 at 5 f, 11 / 14 at 300 ms late); the pressure is all reading: 9 / 11 stops kill, 6 hold-runs hit a wall | **owner list: difficulty vs the reference** |
| 013·3 | BALANCED | the loosest L013 stage (window 16 f, 22 / 25 at 200 ms late) for a D4; 12 / 12 hold-runs die | ok (owner) |
| 013·4 | NEEDS MANUAL REVIEW (may lean easy once known) | the most forgiving D5 of the batch (28 / 29 at 5 f, 22 / 29 at 300 ms late); the difficulty is reading the flip block; deaths expected 5–12 rests on surprise | **owner list: flip block look and behaviour** |
| 013·5 | BALANCED | window ≥ 9 f (sweep); late-2 failures are the bot flipping at the edge | visual fix only |
| 014·1 | NEEDS MANUAL REVIEW | window 7 f = D4 floor (sweep 796–820); 8 / 11 stops kill; auto-run is new | **owner list: auto-run feel** |
| 014·2 | BALANCED | window 16 f; 17 / 19 at 5 f; 10 wrong routes, 20 s per try | auto-run fix |
| 014·3 | BALANCED | window 10 f; 7 / 12 survive any slow reaction; 26 s per try is the cost | pit fix |
| 014·4 | NEEDS MANUAL REVIEW | stop window under the door 24 pt ≈ 6 f = D5 floor; floor 2 reaction is the owner's point (7 / 8 actions survive 300 ms late, the eighth is that stop) | **owner list: floor 2 reaction time** |
| 014·5 | BALANCED (near strict) | window 8 f; 10 tight conveyor moves; only 7 / 23 survive 300 ms late; 27 s per try | ok (owner) |
| 015·1 | NEEDS MANUAL REVIEW | landing window over the moved door 28 pt ≈ 7 f; door now fires at x 474 (0.36 s, reference 0.39 s) | **owner list: door timing** |
| 015·2 | BALANCED | landing 28 pt ≈ 7 f; short (6 s) | ok (owner) |
| 015·3 | BALANCED | loose (15 / 15 at 5 f, 12 / 15 at 300 ms late); the challenge is the closed niche | ok (owner) |
| 015·4 | BALANCED | no tight action; 13 / 24 stops kill, 13 hold-runs hit a wall: a reading maze | ok (owner, corrected 15:55) |
| 015·5 | BALANCED | window 10 f; loose execution (30 / 37 at 300 ms late); 26 s per try | bar restyle only |

Summary: 16 BALANCED, 9 NEEDS MANUAL REVIEW (the owner's 8-stage list plus 011·2), none TOO EASY or TOO STRICT
on data. The one new point for the owner is **011·2**: please try it
once while pretending to be new: stop before the saw, then cross. Leaning easy, to watch: 013·2, 013·4.

## Re-run

```
for L in 11 12 13 14 15; do
  godot --headless --path . res://tools/levels/tolerance_probe.tscn --fixed-fps 60 -- --level=$L --out=$PWD/tests/output/tolerance/l0$L.json
  godot --headless --path . res://tools/levels/feasibility_probe.tscn --fixed-fps 60 -- --level=$L --out=$PWD/tests/output/feas/l0$L.json
done
godot --headless --path . res://tools/levels/tolerance_probe.tscn --fixed-fps 60 -- --level=11 --stages=2 --try=variants.txt
```
