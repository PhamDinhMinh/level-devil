# Batch 03 · review of the 16 "video contradicts our spec" points (L011–L015)

Written 2026-12-16. Scope: the table "Contradictions already found in the video" at the end of
[batch03_phone_checklist.md](batch03_phone_checklist.md). Evidence: [batch03_unknowns_l11_l12.md](batch03_unknowns_l11_l12.md),
[batch03_unknowns_l13.md](batch03_unknowns_l13.md), [batch03_unknowns_l14_l15.md](batch03_unknowns_l14_l15.md) and the
measured files. Design: `tools/levels/batch03/l011.py` … `l015.py`.

**Nothing is applied.** Every proposal below waits for the owner's approval (Design Gate). No spec, generated file,
engine or test was changed. Method: Reference-first Additive Difficulty Upgrade
([GAMEPLAY_DESIGN_RULES.md](../GAMEPLAY_DESIGN_RULES.md) §1): R rows follow the reference; when following it makes a
stage easier than our draft, an A row keeps the difficulty; never easier than the reference; VTC kept.

Verdicts: **CLEAR** = enough consistent observations and no plausible other reading → a concrete fix.
**NOT ENOUGH** = keep UNKNOWN → the phone step that settles it. **RESOLVED** = already reworked and approved.
Effort: S = numbers or text in one spec; M = several nodes, new routes, or a small engine option; L = engine work plus
a layout or route rework.

## Summary

| verdict | count | ids |
|---|---|---|
| RESOLVED | 1 | L14-8/11/12 |
| CLEAR | 12 | 011-2a, 011-2b, 011-5a, 012-1/012-9, 012-13, 012-17, U13, U16, L14-2, L15-6, L15-7, L15-8 |
| NOT ENOUGH | 3 | 011-4d, U11, L15-13 |

Of the 12 CLEAR points:
- **Following the reference makes our stage harder or keeps it the same** (no compensation needed): 012-1/012-9,
  012-13, 012-17, L15-6, L15-7 + L15-8 (adds the reference belt race).
- **Following the reference makes our draft easier** (it stays at or above the reference; an A row is proposed to hold
  our level): 011-2a, U13, L14-2.
- **We propose to keep ours as a written exception** (harder than the reference, owner's call): 011-2b, 011-5a.
- **Fix blocked by another UNKNOWN:** U16 (needs U10, the 013·4 door, phone step 17).

Engine gaps: 011-2a (saw decision once per life), 011-2b (only if the owner wants the sink), 012-1 (ground press starts
the flight run), U13 (gravity-following block that accelerates and has two rest depths). Everything else uses
existing components.

## 1. Point by point

| id | stage | verdict | proposal (or phone step) | difficulty effect | effort |
|---|---|---|---|---|---|
| 011-2a | 011·2 | **CLEAR** (that later left turns do not re-decide: 3 no-chase turns with Nib far past, a9 2763 cx 781, a9 4120 cx 495, own1@214697 cx 781; first-turn chases 6/6). Which replacement ("decided once" or "narrow band 455–475") is open; both agree on every case we build | **R2**: the chase is decided once, at the first left turn with Nib's centre at or past the saw's centre (chase if past the edge threshold, else it patrols for the rest of the life). ENGINE GAP: `saw_blade` needs `turn_once` (stop `turn_end` checks after the first deciding turn); `turn_end −1` stays. "Decided once" is the harder of the two readings that fit the data. **A2 (new)**: the Roller also fires 0.55 s after Nib lands past the patrol saw (a landed zone + `trigger_delay`, phase-locked to Nib), so a running Nib meets it as now (≈ the x 572 moment) and a Nib who pauses gets it at once. Wrong route "cross it, then wait" now dies by `Roller` (not `Saw`); fix the `why` text and the "Hypothesis kept" decision. Promote checklist step 3's optional 011-2a to **must** to confirm "once" vs "band" | Following R2 alone makes the pause after a correct crossing safe (easier than our draft, equal to the reference + A1). A2 restores "no pausing on the run". Jump window into the roller to re-measure (suite 19) | M |
| 011-2b | 011·2 | **CLEAR** (3/3 pass-unders: a4 3783–3848, a5 4050–4121, a8 4005) | **Proposed: keep ours** (r 24, no sink) as an owner-approved exception, recorded as ENGINE GAP in the decisions: ours is ≈ 13 pt taller, so the jump back over the chaser is harder, never easier. Alternative if the owner wants it faithful: engine "duck" option in `saw_blade` (radius → 11.5 while an airborne Nib's centre is over the disc during a rush, regrow after), then re-time the jump-back routes. Decide after phone step 2 (011-2c: is the giant tied to the pass-under?) since both are the same moment | Keep: harder than the reference by the sink height. Follow: equal to the reference | S (keep) / M (follow) |
| 011-4d | 011·4 | **NOT ENOUGH** (one landing, own1@71808–72008; three readings fit: first step, an x line ≈ 200, or a 0.17–0.2 s delay) | Keep UNKNOWN; ours (on landing) is the earliest, hardest bound. Phone: **new step N1** (below). If "first step": hold zone 0 of SawA / SawB becomes a moving-right zone at the landing; if a delay: `wait` 0.17 on the hold step | Ours is 0.13–0.2 s earlier than every reading (harder) | S (after the phone) |
| 011-5a | 011·5 | **CLEAR** for the sides (two overlaps without death: own1@150004–150070 ≈ 7 px for 3 frames, own1@127781–127815; hitbox ≈ sprite is confirmed by 011-4a; and the owner's own step-off at the bounce only works with safe sides). Bottom contact: never seen | **Proposed: keep ours** and move it from a decision to a map row **A2 "a flying saw kills on its sides and bottom; only the rideable cap carries"** (ADDED). Reasons: harder (the bounce step-off becomes an ≈ 18 f window after the bounce, as the decisions already note); VTC: every saw in L11, L13–L15 kills on contact, and a same-looking saw with safe sides would break that. Alternative (faithful): ENGINE GAP, a `safe_sides` kill shape (only the lower arc kills) and a new A row elsewhere in 011·5 to make up the step-off it frees | Keep: harder than the reference. Follow: easier than our draft (bounce step-off opens) | S (keep) / M (follow) |
| 012-1 / 012-9 | 012·1–012·5 (rule), 012·1 R4 | **CLEAR** (7 observations: L taps own2@32.81, 128.92, 137.04, 177.42 → Nib runs right on release; R presses 35.54, 181.25, 347.92 → keeps running; no frame shows a wall turn) | ENGINE GAP (player / `control_rule` flight option, e.g. `flight_ground_start`): on the ground the first L / R press also starts the auto-run; a release never stops it; while L / R is held Nib moves that way, then the run goes on in its direction (right in 012·1/2/4/5; 012·3 per phone step 10). Spec: **012·1 remove R4 and `WallTurn`** (no reference support; it is a help, so removing it is not easier); update the header comment and the 012·2 decision ("our pre-flap walk is free"); the 012·2 lid stays (ours, harmless). Re-run the "walk off" wrong routes (012·1, 012·2) and 012·3 "walk right into the door" (A1 `WalkTeeth` stays). Solutions use taps only, no change. **New step N2** settles the long-hold detail | Harder than our draft (a single tap commits Nib to the run), equal to the reference | M |
| 012-13 | 012·3 | **CLEAR** (look only; own2@305.5 and 328.0) | Add two terrain-look `moving_block` slabs that move with the rows (same 264 pt in 14.19 s, linear tween; ceiling slab hidden in the top bar, floor slab under the floor row, `crush` off, not reachable without touching the teeth). Remove the decision "rows only". Also improves VTC (rows stay flush to a surface) | None (the teeth kill first) | S |
| 012-17 | 012·5 | **CLEAR** (one chain, but a continuous visual state: retract at own2@513.445, bare face until re-armed at 520.277; §A5: a retracted stub turns nobody) | `R1Stub`: retract 2 frames into R1's slide-up (hide), re-arm (snap + show) on the L1 turn; R5 / R7 texts updated; decision "draft keeps it armed" removed. New wrong route "fly high right after R1's slide" (leaves the room by the open side). Verify `moving_block` snap + show restores the stub's collision (no engine change expected) | Harder: our armed stub saves a high right flyer for 6.8 s; the reference lets him out. W5 does not meet R1 in that span (re-run suite 19) | M |
| U11 | 013·4 | **NOT ENOUGH** (one death, c02 46.13–46.16; the block was falling with a just-flipped Nib, and the numbers put the contact at the block's bottom edge: Nib y 28–39 cap, block body y 17–30 with teeth below it, so the bottom teeth corner is a plausible cause, not "mid-height") | Keep UNKNOWN (solid sides). Phone: **new step N3** (added to step 17). If the sides kill: give the block side teeth (VTC: a lethal side must show teeth) or a lethal moving side, A-row-free since it is the reference | If confirmed, the faithful block is harder than ours | S (after the phone) |
| U13 | 013·4 | **CLEAR** (entry after a flip up: 3 life starts 0.45–0.74 s, 5 mid-life 1.0–1.3 s, 1 mid-fall reversal 0.43 s; the frame profile from the dock accelerates 0 → 10.5 cap/frame; at 17.84–18.27 it slows, stops and reverses) | ENGINE GAP (`moving_block` follow_gravity): accelerate with a gravity (fit to the 46.03–46.43 profile, cap 900 pt/s), reverse through a slowdown, and rest at two depths: a reset depth (entry ≈ 0.5–0.7 s, ours today) and a deeper post-fall depth (entry ≈ 1.15 s). R2 text with the measured numbers. **A2 (proposed)**: keep `FlipBlock2` (A1) on our faster model (rest 0.5 s, linear) as a block "out of step" with the reference one (rules §1 upgrade table: "add falling blocks out of step with it"); the lane-2 crossing then keeps today's window. Re-measure both lane windows (suite 19) | Following makes lane 1 mid-life 0.5–0.8 s more open (easier than our draft, equal to the reference); A2 keeps lane 2 at today's level | L |
| U16 | 013·4 | **CLEAR** (11/11 life starts: Nib enters from the right on the lower middle bar, play x ≈ 570–700) | Move the spawn to the middle bar (x ≈ 600, feet 672) and R1 text "spawn on the middle bar, the run starts left to the lane". **Blocked by U10** (door, phone step 17): the right half and the door decide whether our route goes left at all; do it in the same rework. Promote the optional "stand still 1 s" in step 17 to must only if the owner wants the exact x (our layout does not need it) | Spawn farther from the door: harder or equal; depends on U10 | M (with U10) |
| L14-2 | 014·2 | **CLEAR** (2/2 lives, c02 119.79–120.62 and 167.17–168.05: E rises ≈ 86 pt/s through the shrink, starts shrinking at ≈ 291–297, gone at ≈ 217 after ≈ 0.85 s) | `PlateE` steps: rise to top 294 at 86 pt/s; then rise on to 220 in 0.85 s (≈ 86 pt/s) while shrinking to 0 (`size_time` 0.85, `hide`). R10 text. A1 (`LedgeFront`) unchanged; wrong route "wait on plate E" still dies | Slightly easier than our draft (E ends ≈ 47 pt higher, closer to the door ledge); still the reference + A1. No extra A row proposed: the gap is small and A1 already bites the landing | S |
| L14-8/11/12 | 014·5 | **RESOLVED** | Reworked to the reference pure timer from the pillar sink (approved 2026-12-16): P1 top 528, boarding from B3 before the stairs fall, sink fires in the air crossing B3's right edge; E1 0.25 s early (documented). Owner-approved softlock guard: E2 waits at the top and at 23 s, once P3 is out of reach, rises on through the opening (`S5_E2_ON = 23.0`, the same death as riding E1 out). Remaining 014·5 phone items: L14-9 (step 21), L14-15 (step 22) | Equal to the reference (one deviation, never slower) | — |
| L15-6 | 015·3 | **CLEAR** (8/8 fires on the x line moving left, 7 of them at the bottom edge falling out of gap 2) | `Plug` trigger_rect `r(504, 48, 24, 432)` → `r(504, 0, 24, 720)` (full height, still airborne and moving left). Decision text updated. Re-run the three wrong routes and the solution | Faithful; one more way to fire the plug (the reference's main one). A1 stays | S |
| L15-7 | 015·4 | **CLEAR** (3/3: the first saw appears at the left edge 0.22–0.24 s after B opens T2: c07 76.75, 127.50, 145.42; the front rolls in at ≈ 122 pt/s, bottom closed behind it, open ahead) | Belt fires from `BumpB` (`fire_signal` switched, `chain_delay` 0.22) instead of the column-3 zone; each belt saw starts hidden behind the left wall (centre x ≈ 0, y 720) and rolls in right at 123 × WALK_K with `wrap_x` [48, 1200], saw k delayed by k × 96 / 123 s (pitch 96), so the front advances like the reference. No engine change expected. R3 text: "after B the saw belt rolls in from the left edge (front 123 pt/s), closing the bottom behind it". Routes: the stage becomes a race against the belt front (the reference challenge we were missing); re-plan the solution with L15-8 | Harder than our draft (adds the reference race) | L (with L15-8) |
| L15-8 | 015·4 | **CLEAR** (one life, c07 150.0–152.9, but it matches the measured layout: C sits on T4's y 143–189 branch, x 1011–1034, §S4 table) | Move C's branch from y 528 to the y 144 height left of T4 (`r(960, 144, 192, 48)`, `BumpC` at 1056 top 144); drop the low branch. Route: after D, fall through the T3 opening into column 4, out of the bottom ahead of the belt front, wrap, land on C's branch, T4 opens, slit drop to the door. Keep A1 (`T3Stub` sinks: now it punishes the old jump-to-C idea, as the reference death 94.1). **A2 (proposed)**: hidden teeth on the right part of C's branch 0.3 s after a landing (the 015·3 A1 pattern: walk left onto C at once) | With L15-7: harder than our draft (race + A2) | L (with L15-7) |
| L15-13 | 015·5 | **NOT ENOUGH** for a rule (3 delays 0.64 / 0.94 / 2.07 s with different Nib moves; the "fixed 0.6 s" is contradicted, but what sends the ball is L15-16) | Keep 0.6 s (the earliest seen, hardest bound) as UNKNOWN. Phone: step 24 exists (stand still ≈ 5 s); **extend it (N4)** with two more lives so position vs timer can be told apart | Ours is at the hardest end | S (after the phone) |

## 2. Proposed spec changes awaiting owner approval (level / stage order)

Not applied. Each one: edit the stage spec only, regenerate (`build_batch01.py 11-15`), then
`python3 tools/qa_scope.py stage` (or `batch` when unsure), Pencil card data regenerated.

1. **011·2 (011-2a)**: R2 "decided once" (engine `saw_blade.turn_once`); A2 roller also fired 0.55 s after landing past
   the saw; wrong route "cross it, then wait" → dies by `Roller`; `why` and decisions rewritten. M.
2. **011·2 (011-2b)**: keep r 24 without sink as an owner-approved exception (ENGINE GAP noted), or engine "duck". S / M.
3. **011·5 (011-5a)**: keep lethal sides as map row A2 (ADDED), decision text replaced. S.
4. **012·1–012·5 (012-1)**: engine flight option "a ground L / R press starts the run, release never stops it"; all
   five stages use it. M.
5. **012·1 (012-9)**: remove R4 and `WallTurn`; header and 012·2 decision texts. S (part of 4).
6. **012·3 (012-13)**: two slab blocks that follow the rows; decision removed. S.
7. **012·5 (012-17)**: `R1Stub` retracts on the slide-up and re-arms on the L1 turn; new wrong route. M.
8. **013·4 (U13)**: engine accelerating gravity block with reset / post-fall rest depths on `FlipBlock`; A2 =
   `FlipBlock2` keeps today's model (out of step). L.
9. **013·4 (U16)**: spawn on the middle bar, together with the U10 door rework after phone step 17. M.
10. **014·2 (L14-2)**: `PlateE` rises at 86 pt/s, shrinks from top 294 while rising on to ≈ 220, gone in 0.85 s. S.
11. **015·3 (L15-6)**: `Plug` trigger full height. S.
12. **015·4 (L15-7 + L15-8)**: belt from bump B rolling in from the left edge; C's branch at y 144 left of T4; A2
    landing teeth on C's branch; routes and windows re-planned. L.

Already done: 014·5 (L14-8/11/12) with the 23 s softlock guard.

## 3. New phone steps (to merge into the 25-step checklist, level / stage order)

| new | after step | stage (id) | action |
|---|---|---|---|
| N1 | 5 | **011·4** (011-4d) | Drop from the start ledge to the shaft bottom and stand still **2 s** with no input, then take one step right. Saws run during the wait → a delay (note when); only after the step → "first move" |
| N2 | 6 (before 7) | **012·1** (012-1 residue) | At the spawn, before any flap, hold **L** ≥ 1 s, then release. Does Nib walk left all the way to the wall, stop or turn there, and run right on release? |
| N3 | inside 17 | **013·4** (U11) | Flip up so the block docks at the top; stand upside down on the ceiling block left of the dock and walk right into the docked block's **side** (body beside its body, not under its teeth). Death or not? |
| N4 | extends 24 | **015·5** (L15-13 / L15-16) | Two more lives through H3: after the pop, one walks **right** at once, one jumps straight up into H2. Note each delay to the left-edge ball |

Changes to existing steps: step 3 — make the optional 011-2a part (stand just past the saw's left end for the next
left turn) a **must** (chooses "decided once" vs "band"). Step 2 (011-2c) also decides 011-2b's follow-or-keep.

## 4. Needs the owner's decision

- Follow or keep: **011-2b** (keep, harder), **011-5a** (keep as A2, harder + VTC).
- Accept the reference where it is easier than our draft, with the proposed A rows: **011-2a** (A2 roller timer),
  **U13** (A2 out-of-step second block), **L14-2** (accept, A1 already there).
- Approve the engine work: 011-2a `turn_once`, 012-1 flight ground start, U13 accelerating block.
- Approve the reworks: **012-17**, **012-13**, **L15-6**, **L15-7 + L15-8** (with A2), **U16** (after U10).
- Add N1–N4 and the step 3 promotion to the phone checklist.
