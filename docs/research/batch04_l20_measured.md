# L20 measured mechanics (reference), 2026-12-18

**L20 was played and cleared by the owner** (S2 → S5 first, S1 last), on the OPPO, on 2026-12-18. Claude recorded
passively (`tools/research/recorder.py l20_owner 240 15`: wait-only QaPlay, no tap, key or ADB input) and analysed the
recording afterwards. Before that, Claude had played S1 itself (runs `l20s1_a1`, `a2`) until the incident below; the
owner then offered to play. These are notes, not a spec.

## Where L20 is in the reference

L20 is the **fourth door of the Part 2 map** (map node at screen (448, 265)), the last level of our World 01. After
L20 the map shows doors 1–4 green and the ▼ marker on door 5 (screen ≈ (612, 233)), which is reference L21 and
outside Batch 04 (the owner entered it by mistake once and left it from the pause menu, no death: S1 §"Map and HUD").

## Recording

| Chunk | Wall clock | Frames | Content |
|---|---|---|---|
| `l20_owner_c01` | 17:06:47–17:10:48 | 6 069 | S2 (exit to map, re-entry, clear 97.45 s), TikTok ad 99–165 s, S3 from 168.5 s |
| `l20_owner_c02` | 17:10:48–17:14:50 | 6 336 | S3 (clear 35.6 s), Paper.io ad, S4 77.7–109.1 s, S5 112.9–171.9 s, ad, map (692), door 5 by mistake, S1 from 221.8 s |
| `l20_owner_c03` | 17:14:50–17:19:42 | 256 | S1 clear (≈ 3.0 s), next stage, home screen; the phone then idled until the stop |

Gaps between chunks: ≈ 1.7 s (c01 → c02, during S3 a7) and ≈ 2.2 s (c02 → c03, the start of S1 a3). Analysis was
done on short slices of each chunk (one chunk is ≈ 3.5 GB raw; never decompressed whole) by five parallel analyses,
one per stage, then checked against each other (death counter arithmetic below).

## Method and units

- Times are ms (or s) in the named chunk, ± 1 frame (≈ 40 ms at full rate; ± 100 ms on the 10 fps slices).
- Coordinates are **play px** (screen x − 160), y = screen y. The capture is 0.35 scale, so ± 3 px.
- **Theme**: terrain (58, 105, 85), air (176, 214, 99), grey door, black Nib, no retry caption (Part 2).
- Nib physics as in L16–L19 (run ≈ 245 px/s, jump ≈ 94 px high, ≈ 126 px long, air steering works).

Common thread of L20: **terrain that rotates**: a wall that swings over the room like a lid (S1), floor planks that
turn about their centres (S2), a hinged plank and a rocking, then spinning square (S3), floor panels that flip 180°
(S4), and a bar that tilts, lifts and swings while carrying Nib round a room of lethal pegs (S5).

## Deaths, counter and incidents

| Stage | Who cleared | Attempts | Deaths | Clear (chunk, s) |
|---|---|---|---|---|
| S1 | owner (2nd visit; see the incident) | 3 | 2 | c03 ≈ 3.0 |
| S2 | owner | 6 (+ 1 HUD restart) | 5 | c01 97.45 |
| S3 | owner | 8 | 7 | c02 35.6 |
| S4 | owner | 4 | 3 | c02 109.1 |
| S5 | owner | 5 | 4 | c02 171.9 |

Owner total: **21 deaths**. "Skip >>" was offered in S3 and S5 and **was not used**; every clear above shows Nib
entering the door.

Map death counter: **670** after L19 → **673** when the owner started (Claude's S1 runs) → **676** after the first
three S2 deaths (owner exited to the map at c01 52 s) → **692** after S5 (676 + 2 + 7 + 3 + 4 = 692: matches) → after
the owner's S1 replay not shown (no map was opened before the recording stopped; 694 expected, UNKNOWN). The S2
HUD restart at c01 48.4 s did **not** add to the counter (673 + 3 deaths = 676).

**Incident: S1 counted as passed without a recorded clear (Claude, before the owner played).** Claude's S1 runs:
`l20s1_a1` (crushed by the swinging wall, 1 death), `l20s1_a2` (Nib left idle at the left wall), then two
`l20s1_a3` runs failed "player not ready" with no input sent, a tap on the HUD restart (screen 292, 52), and a TikTok
interstitial. After the ad the game was on **S2**. The counter had gone 670 → 673 (1 recorded death; the HUD restart
does not count, see above, so 2 counts are unexplained). Claude exited to the map; re-entering L20 gave "player not
ready" again. The owner's recording explains that last part: **re-entering a level from the map resumes at the
stage reached** (c01 58.4 s: back on S2, not S1), so Nib was not where `--ready` looked. It also shows that the
reference counted S1 as passed: the map before the owner's S1 replay already had L20 green. **The cause of the
unrecorded pass is UNKNOWN** (the owner's 5 s idle at the left wall did nothing; the 20 s test was not done). The
research clear of S1 is the owner's replay (c02 221.8 s → c03 3.0 s), reached by entering L20 again after S5.

Ads during the session (owner): a TikTok interstitial after S2 (c01 99–165 s) during which the Google Play page
opened several times from taps on the ad while closing it, and Paper.io interstitials after S3 (c02 38–75 s, then the
AD-FREE offer, closed with its X) and after S5 (c02 174–203 s). **Nothing was installed or bought.**

---

## S1 (one room, the left wall swings over like a lid; the right door is fake)

**Played and cleared by the owner** (passive recording `l20_owner_c02` 209–240 s and `l20_owner_c03` 0–8 s, no ADB
input). The owner played S1 last, after S2–S5, by entering L20 again from the map. The capture has a 2.2 s gap
between the chunks (c02 last frame 239 997 ms, c03 first frame = c02 242 209 ms), and attempt 3 started in that gap.

Layout (play px = screen x − 160; y = screen y):
- Closed room. The left wall is x 0–183 and the right wall x 1097–1280, both full height. Floor top y 480 (floor
  480–574). Nothing above the room.
- Nib spawns at x 249–263.
- A grey door x 1000–1049 (frame top ≈ y 431) stands on the floor near the right wall. It is **fake**.
- The **real door** x 17–63, y ≈ 431–480 is hidden inside the foot of the left wall.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R20-1-1 | **Left wall rotates (the room's "lid")** | Nib's right edge reaches x ≈ 380 (screen 540); the same in a1 and a2. Standing or hopping at the left wall for ≈ 5 s does nothing (a2 228.9–234.0 s, wall unchanged) | The whole left wall (x 0–183, full screen height, also the part under the floor) turns **clockwise at a steady ≈ 24.5 °/s**. The pivot is ≈ (18, 266), and the room-side face is 164 px from it. Its upper part sweeps right over the room high up, while its foot swings left and up. At **≈ 90° (T + 3.7 s)** the face lies horizontal at y ≈ 430, 50 px above the floor. It keeps turning and **closes like a book from the right towards the hinge**: the face reaches Nib's head height (y 440) at x ≈ 1040 / 640 / 240 at T + 3.72 / 3.76 / 3.8 s, and near the door (x 40) only at T + 4.1–4.2 s. It covers the door completely at T + 5.0 s. The slab passes **through the floor** (terrain at x 640 reaches y 720 at T + 4.7 s) | owner a1 (T = 222.70 s), a2 (T = 234.88 s), a3 (T = c03 −0.73 s); fits within ±3 px on rows y 100–700 |
| R20-1-2 | **Fake door** | — | Nib walks through it and jumps over it with nothing happening. a2: a jump over it at 237.4–237.7 s, then a walk back through it (x 1023–1043 → 994–1009) at 238.3–238.6 s. Claude's earlier a1 run also walked through it | owner a2 (+ Claude `l20s1_a1`) |
| R20-1-3 | **Hidden door revealed by the swinging foot** | R20-1-1 | At the door's column (screen x 200) the wall's foot clears from below: the gap opens at the floor at T + 1.82 s, and the door body y 437–480 is uncovered at **T + 2.62 s**. The face stays at y 437 until T + 3.8 s, then descends: 440–442 until T + 4.1 s, 451 at T + 4.3 s, 477 at T + 5.0 s, then fully covered | a1, a3 (identical timeline) |
| R20-1-4 | **Crush** | Nib under the closing slab | Nib is killed when the face reaches his head. a1: Nib (x 531–557) vanished at T + 3.75 s. a2: at x 994–1009 Nib was squeezed (box y 460–497) at T + 3.72 s and gone at T + 3.86 s. The stage restarts by itself ≈ 1.3 s later (a1 227.80 s, a2 239.997 s) | a1, a2 |

**Solution (owner, a3):**
1. Walk right from spawn past x ≈ 380 to start the rotation, to about x ≈ 500 (the first visible frame has Nib at
   469–494 already running left; the turn point is UNKNOWN because it fell in the chunk gap).
2. Run back left. Two short hops at x ≈ 297–226 (c03 0.69–0.99 s) and ≈ 177–140 (1.19–1.49 s).
3. Wait at x ≈ 140–163 until c03 2.09 s, then step to x ≈ 83–109.
4. At c03 ≈ 3.04 s (T + 3.77 s, rotation ≈ 92°) walk left into the uncovered door; Nib disappears between 2.99 and
   3.09 s.

The slab keeps turning after the clear. The stage transition starts at c03 ≈ 4.5 s. At 6.52 s a flat-floor stage
with a right-hand door loads (the S2 layout). The owner then left the app (home screen 7.39 s).

**Owner's deaths: 2** (a1, a2); a3 cleared.

Wrong routes (owner):
- a1: triggered the rotation, turned back to x ≈ 126 (T + 1.85 s), then went right again to the middle. Crushed at
  x ≈ 531–557 when the lid closed (T + 3.75 s).
- a2: first stood and hopped at the left wall ≈ 5 s (nothing happened). Then walked right, triggered, ran to the
  right wall, jumped over the fake door, and walked back left through it. Crushed at x ≈ 994–1009 (T + 3.72 s).

UNKNOWN (S1):
- Whether the door can be entered while it is only partly uncovered (between T + 1.82 and 2.62 s). The owner
  entered at T + 3.77 s.
- Whether the rotation ever stops or reverses. Both times the room restarted or the stage ended first.
- Whether a jump that crosses x ≈ 380 in the air also triggers it.
- The exact turn point in a3.
- The 20 s idle test at the left wall was not done: the owner idled ≈ 5 s, with no effect. So the cause of the
  earlier unrecorded S1→S2 pass (Claude's incident) is still UNKNOWN.

Engine notes:
- A **rotating terrain slab**: rigid body, pivot off-centre, constant angular speed, started by an x threshold. Its
  collision **kills by crushing** and it ignores (passes through) the static floor.
- A goal door hidden inside terrain and revealed by that terrain moving.
- A **decorative door** that looks like the goal.
- The kill window closes from the far side toward the hinge, so the safe spot is the one place the player has walked
  away from.

### Map and HUD around S1

- **c02 209.0 s, map:**
  - The counter reads **692**.
  - Doors 1–4 are green, so **L20 (door 4) already shows green** before this S1 clear. That fits the earlier
    incident: S1 counted as passed, so the owner's S2–S5 completed the level.
  - Door 5 (screen ≈ (612, 233)) is yellow with the ▼ marker.
  - A "⚑ 0/5" label sits near the middle doors; its meaning is UNKNOWN.
- **209.55–214.2 s, door 5 entered by mistake:**
  - The owner tapped the yellow door. A teal-themed stage loaded (HUD ■□□□□; a Nib on a small block, a spiked
    block, a wall with stubs), which is the next level (L21) and outside Batch 04.
  - The owner opened pause at ≈ 213.0 s and exited to the map at no death cost (map at 218.64 s still **692**).
- **≈ 219.3 s:** door 4 entered again; L20 S1 appears at 221.78 s (HUD □□□□□ → ■□□□□).
- The counter after the clear was not shown (no map before the recording ended), so it is UNKNOWN. With 2 deaths
  it is presumably 694, but that is not observed.

Timestamps (owner, S1):

| Event | Chunk + time |
|---|---|
| Map, counter 692 | c02 209 001 ms |
| Door 5 (L21) stage on screen | c02 211 972 ms |
| Pause menu | c02 213 008 ms |
| Map, counter 692 | c02 218 640 ms |
| S1 on screen | c02 221 780 ms |
| a1 trigger | c02 222 700 ms |
| a1 death (Nib gone) | c02 226 528 ms (crush ≈ 226 450 ms) |
| a1 restart | c02 227 796 ms |
| a2 idle and hops at the left wall | c02 228 999–234 082 ms |
| a2 trigger | c02 234 880 ms |
| a2 over the fake door | c02 237 403–237 670 ms |
| a2 crushed | c02 238 606 ms; gone 238 740 ms |
| a2 restart | c02 239 997 ms |
| a3 trigger | in the gap, ≈ c03 −733 ms |
| a3 enters the door (clear) | c03 ≈ 3 040 ms (last seen 2 992, gone 3 094) |
| Transition | c03 ≈ 4 530 ms |
| Next stage | c03 6 519 ms |
| Home screen | c03 7 389 ms |

---

## S2 (flat floor that is really three turning planks)

**Cleared by the owner** (passive recording `l20_owner_c01`, times below are ms in that chunk). Owner played; Claude
sent no input. Units: play px = screen x − 160, y = screen y; measured on the 0.35-scale capture (± 3 px), plank
angles from a least-squares fit of the terrain pixels of each plank every 200 ms (`plank.py`).

Layout (looks like one continuous floor, no visible seams before anything moves): floor top y 480, thickness 46
(480–526), void below. Left stub 0–141; **plank P1 141–476** (pivot ≈ 309,503); **P2 476–812** (pivot ≈ 644,503);
**P3 812–1147** (pivot ≈ 980,503); right ledge 1147–1280 with the door at ≈ 1197–1246 (y 431–480). Each plank is
335 × 46 and turns about its own centre. Nothing on the left of the screen: play x 0 is open. Spawn Nib 57–68.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R20-2-1 | **Open left edge** | Nib's body crosses play x 0 | Nib dies at once (≈ 0.05–0.1 s after touching x 0). Standing at x 2–14 for 0.9 s is safe. No wall, no visible marker | d1 25.6 s, d2 37.3 s |
| R20-2-2 | **P1 turns CCW** (right end up) | Nib's right edge reaches ≈ play 140–155 (onto P1). Stopping at ≤ 120 does nothing; 24 s idle at spawn does nothing | Constant ≈ 10.4 °/s (10.25–10.5 over three attempts), never stops: vertical ≈ 8.6 s after the trigger, ≈ 168° at 16.5 s. Not a seesaw: keeps turning CCW with Nib standing on the high right end. The sinking left end opens a gap next to the stub | a3, a4, a5, a6 |
| R20-2-3 | **P2 turns CW** (right end down) | Nib ≈ play 497–523 (also in the air, a5) | Constant ≈ 11.9 °/s, never stops: vertical ≈ 7.4 s after the trigger. Keeps turning CW with Nib on its rising left half. Its sinking right end opens a gap at the P2/P3 junction | a4, a5, a6 |
| R20-2-4 | **P3 tease, then fast flip** | Nib ≈ play 814–846 (just onto P3) | First tilts CCW ≈ 20 °/s for ≈ 0.55–0.7 s (peak +10…+14°), then reverses and turns **CW ≈ 48–50 °/s**, without stopping (vertical ≈ 2 s after the flip). The right end drops away from the ledge: a jump to the ledge from the sinking end falls short into the gap | a4, a5, a6 |
| R20-2-5 | Gaps to the void | planks tilted | Falling below the floor = death (Nib gone by y ≈ 560–600) | d3, d4, d5 |

All planks snap back to flat on respawn.

**Deaths and attempts (owner):**

| # | Time (ms) | What happened |
|---|---|---|
| a1 / d1 | 23 970–25 640 | After 24 s idle, walked right to play ≈ 120 (no trigger), back left off play x 0 → death (left edge) |
| a2 / d2 | 35 550–37 300 | Same test: right to ≈ 105, back to x 2–14, stood 0.9 s, stepped left → death (left edge) |
| a3 / d3 | 39 100–42 950 | Walked onto P1 (trigger 39 690, Nib 160–182), stopped at 220–231 on the sinking left half; walked left, dropped through the gap between the stub and P1's low end → fell, death |
| restart | 48 400 | Nib bursts at 37–48 (not at an edge) and respawns 0.3 s later: HUD restart, not a trap. Pause menu 48.8–51.5 s, exit to map 52.1 s; map counter **676** at 55.9 s (673 when the owner started). 3 deaths + 1 restart = +3 on the counter: whether the HUD restart counts here is UNKNOWN |
| a4 / d4 | 58 400–75 000 | Re-entered L20 from the map: **game resumed at S2** (progress kept). Jumped onto P1 (trigger 59 690), rode it up, jumped to P2 at 62 430 (P1 +29°), rode P2's rising left end to vertical (≈ 70.0 s), stood on its top end, jumped right at 72 370 onto P3 (trigger 72 970), crossed P3 during the flip, jumped to the ledge at ≈ 74 590 when P3 was at −28° → short, fell in the P3/ledge gap at 74 990 (Nib 1129–1151, y 540) |
| a5 / d5 | 76 450–90 900 | Ran right, jump to P2 at 78 520; kept running to P2's sinking right end (79 830, Nib y 480–531, dropped into the P2/P3 junction but stayed on P2), walked back up, rode P2 to vertical (85.97 s), jumped from its top at 87 925 onto P3 (trigger ≈ 88 450), crossed, jumped from P3's sinking end at ≈ 89 600 (P3 −17…−27°, Nib feet ≈ y 490) → short, fell between P3 and the ledge, death ≈ 90 900 |
| a6 / clear | 92 600–97 450 | **Clear.** Run right without stopping (≈ 242 px/s, Nib 80 at 92.84 s → 1163 at 97.32 s), three jumps; enters the door ≈ 97 450 (door closes by 98.1 s, fade 99.2 s) |

**Solution (owner, a6, ≈ 4.9 s spawn → door):** hold right the whole time. Jump at ≈ play 420–445 from P1's rising
right half onto P2 (94 377, P1 ≈ +12°); P2 tilts CW (left end up) so run downhill; jump at ≈ play 726–750 (95 647)
over the P2/P3 junction before P2's right end sinks far; land on P3 at ≈ 830 (triggers P3, 96 080), keep running
through its short CCW tease; jump to the ledge from P3's right part at ≈ play 1089–1111 (97 116) while P3 is only
−8…−13° into the flip, so the take-off is still high; land on the ledge and walk into the door. 5 deaths + 1 restart.
No "Skip >>" shown in S2.

**Wrong routes:** walking left off the screen (no wall); stopping on P1's left half (it sinks, the gap opens behind
Nib); running to P2's right end without jumping (falls into the sinking junction; a5 survived by walking back);
riding P1/P2 up to vertical and jumping down onto P3 (reaches P3 but late; works only if P3 is then crossed fast);
jumping to the ledge late from P3's sinking right end (a4, a5: falls short into the gap).

**Incident (after the clear):** 99.3–165 s an interstitial video ad (TikTok) played; the Google Play page opened
several times (110.9, 114.4, 134.1, 137.1, 138.1, 141.4, 142.6, 151.0, 152.0, 158.8, 161.1 s) from taps on the ad
while the owner was closing it, then a second short ad (162–164 s). Nothing was installed. Game back at 165.2 s
(last S2 frame), purple transition 166–167 s, S3 from 168.5 s.

UNKNOWN (S2): whether P3's reversal is timed (≈ 0.6 s after its trigger) or set off by Nib crossing its pivot (in all
three runs Nib crossed the pivot at about that moment); whether P1/P2 ever stop or slow down (watched up to 168° /
≈ 16 s); whether P2 and P3 can be triggered without P1 having turned; whether the HUD restart adds to the map
counter in Part 2 (676 after 3 deaths + 1 restart).

Engine notes (S2): the engine has no rotating body today (see the L20 summary); new: (1) a floor segment that is visually part of a
continuous floor and becomes a kinematic plank turning about its centre at a constant angular velocity, started by
an x-threshold on Nib (also airborne), carrying Nib, never stopping, reset on respawn; (2) a two-phase plank
(short slow tilt one way, then fast spin the other way) — timing parameters 20 °/s × 0.6 s, then 48–50 °/s;
(3) an open screen edge that kills on exit (no wall). VTC holds: no seam, crack or wobble before a plank moves.

---

## S3 (hinged plank, rocking square, creeping stub) — cleared by the OWNER

Source: owner's passive recording `l20_owner_c01` (≈ 168.0–240.0 s) and `l20_owner_c02` (0–38 s).
**Times below are c01 run ms**; c02 started 241 598 ms after c01's T0 (c02 ms = c01 ms − 241 598). There is
an unrecorded gap of ≈ 1.7 s between chunks (c01 239.99 s → c02 0.08 s = 241.68 s), during attempt 7.
Measured on slices at ≈ 10 fps (every 3rd frame, ± 100 ms) and one full-rate slice of the clear.
Play px = screen x − 160; capture is 0.35 scale, so positions are ± 3 px.

Layout (stage start, play px):
- Left ledge x 0–134, top y 385 (Nib spawns at x ≈ 106–120).
- **Plank** hinged at the ledge corner (134, 385), x 134–471, y 385–405 (≈ 337 long, ≈ 20 thick), flush with the
  ledge. Its right end touches the square.
- **Square block** x 471–808, y 240–571 (≈ 335 px), centre (640, 406), floating with nothing under it.
- Right ledge x 1145–1280, top y 385. The door (x 1145–1191, y ≈ 342–385) is on the ledge's left end.
- No floor between the ledges: below the plank and square is empty down to the control strip. Nib dies when it
  falls to y ≈ 600.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R20-3-1 | **Plank tilts up** | Nib steps onto the plank (front edge at x ≈ 134–157) | It rotates about the ledge corner (134, 385). The free end rises to ≈ 33° in ≈ 1.5 s (≈ 22°/s), tip top at ≈ (414, 202), 57 px short of the square. Nib rides up the slope. It rises even if Nib walks straight back (a2). | a1 168.43–169.93; a3, a5–a8 the same |
| R20-3-2 | **Plank slides away** | ≈ 1.5 s after the tilt ends (≈ 3.0 s after Nib steps on), whatever Nib does | The tilted plank translates straight **left** (tip y unchanged) at ≈ 147–149 px/s and leaves the screen in ≈ 2.8 s. After that there is no way back to the left ledge. | a1 171.38–174.1; a3 186.0–187.9; a5–a8 |
| R20-3-3 | **Square starts to rotate** | Nib on the square crosses its centre (Nib box at x ≈ 620–637, centre 640). Standing on the left half does not start it (a1: 0.9 s; a6: 0.9 s; a8: 1.1 s idle at x ≈ 537–548). | It rotates about its fixed centre (640, 406); the centre does not move. The first swing is **counter-clockwise** (right side up, lifting a Nib that went right): 0 → ≈ −61° in ≈ 2.95 s (≈ 20.7°/s, constant speed). | a1 171.91; a3 186.26; a5 202.83; a6 219.10; a7 239.22; a8 259.29 |
| R20-3-4 | **Rocking that speeds up** | Clock from R20-3-3 (identical in a3, a5, a6, a7, a8, with or without Nib) | The square rocks around the diamond pose (−45°) at constant speed within each swing and reverses every ≈ 1.5 s. Each swing is faster and wider. a8 reversal angles (mod 90°): −61 → −24 → −69 → −17 → −77. Swing speeds ≈ 20.7, 24.5, 29.9, 35.1, 40.2°/s. The 6th swing is clockwise, lasts ≈ 2.0 s at ≈ 44°/s and passes the flat pose to ≈ +10° (right side down). | a8 reversals 262.23, 263.73, 265.24, 266.74, 268.24, 270.22; a3, a5, a6 within ± 0.05 s of the same offsets |
| R20-3-5 | **Continuous spin** | ≈ 10.9 s after R20-3-3 (after the 2.0 s swing) | The square turns **counter-clockwise without stopping** at ≈ 54–55°/s, observed for ≥ 8 s (it kept spinning after the clear). Its sides sweep under Nib; a Nib that stands still is carried round and off the left side. | a6 229.98–235.3; a7 ≈ 250.1–255.5; a8 270.22–278.6 |
| R20-3-6 | **Stub creeps out of the right ledge** | Starts at the first reversal (≈ 2.95 s after R20-3-3) | A bar at ledge height (y ≈ 385–405) grows **left** out of the right ledge at a constant ≈ 16 px/s. Tip x: 1145 → 1040 (6.5 s) → 934 (13.1 s) → 905 when the stage ended (14.9 s). Where it stops: UNKNOWN. | a8 262.23–277.2; a5, a6 the same rate (a6 reached x 934 at 235.0) |
| R20-3-7 | **Left screen edge kills** | Nib walks left to x ≈ 0 on the start ledge | Nib burst against the left edge (no visible trap). | a2 180.83–181.03 |
| R20-3-8 | **Fall** | Nib leaves the square or misses a jump | Death at y ≈ 600 (debris at the bottom) | a1, a3, a4, a5, a6, a7 |

**Solution (owner, a8, cleared):**
1. Walk right onto the plank and ride it up. From its tip (≈ 414, y 202), jump right to the square top (y 240,
   x ≥ 471). Land at x ≈ 537.
2. Optionally wait on the left half; nothing moves. Then walk right past the centre, which starts the rocking.
3. Ride the rocking and the continuous spin while staying near the **top** of the square: walk against the tilt
   and hop often (apexes y ≈ 80–110 at ≈ 1.2 s intervals during the spin).
4. Meanwhile the stub creeps left. At 275.34 (16.05 s after the rotation started), the top face was almost flat
   (≈ +1.5°) and the stub tip was at x ≈ 934. The owner jumped right from x ≈ 742–765 (y 231). Apex at y ≈ 142;
   landed on the stub at x ≈ 925–948 at 276.14.
5. Walk right along the stub, then jump at x ≈ 1114 (276.8). Nib drops onto the door (x 1137–1185) and enters it
   at **277.2** (c02 35.6 s). The full-rate slice shows Nib landing in the door: a genuine clear. The "Skip >>"
   button was on screen from ≈ 200 s and was not used.

Attempts: 8. **Deaths: 7.**

| # | Start | Death / clear | Cause |
|---|---|---|---|
| a1 | 168.0 | ≈ 177.2 | Rode the square, went down the right face during the clockwise swing and fell off the right corner (176.4–177.1) |
| a2 | 179.02 | ≈ 181.0 | Stepped on the plank, turned back, walked to the left screen edge (R20-3-7) |
| a3 | 182.43 | ≈ 194.1 | Rode the rocking ≈ 8 s. In the 4th swing (clockwise) went down the right face (193.4–194.0) and fell |
| a4 | 195.87 | ≈ 198.9 | Jumped too short from the plank: feet at y ≈ 237 when reaching the square's left face (x 471). Slid down the 57 px gap (x 448–474) |
| a5 | 200.21 | ≈ 213.7 | Rode ≈ 10.8 s. In the 2.0 s clockwise swing that passes flat (R20-3-4, 6th swing) Nib went off the right side (213.0–213.7) |
| a6 | 215.48 | ≈ 232.0 | Survived the rocking. During the continuous spin, carried off the left side (231.5–232.0) |
| a7 | 235.41 | ≈ 253.8 (c02 12.2) | As a6: rocking survived, carried off the left side in the spin (253.3–253.8) |
| a8 | 255.58 (c02 13.98) | **clear 277.2 (c02 35.6)** | Solution above |

**Wrong routes:** walking left on the start ledge (edge death); going back to the plank after it leaves (it is
gone); a short or early jump from the plank tip (falls in the gap); going down the right face while the square
tilts right (falls off the corner); standing still during the spin (carried off the left side); jumping for the
right ledge before the stub has grown (not attempted; the gap from the flat square's right edge, x 808, to the
untouched ledge, x 1145, is ≈ 337 px, far beyond a ≈ 126 px jump).

**UNKNOWN:**
- What happens if Nib stays on the square's left half for a long time (≤ 1.1 s observed): does the square ever
  start on its own?
- Whether the stub stops or keeps growing (observed to x 905 only), and the earliest stub length that works for
  the jump.
- Whether Nib slides on the tilted faces by itself or only walked (inputs were not recorded).
- What kills at the left screen edge (a hidden hazard or the play-area bound).
- The plank's behaviour if Nib is still on it when it starts to slide (never observed: Nib had always left it).

**Engine notes:**
- A rotating solid that carries the player, rotating about a fixed pivot with a **scripted angular-velocity
  schedule**: piecewise-constant ω with alternating sign, 2.95 s then 1.5 s swings, speed growing about
  +5°/s per swing, one 2.0 s overshoot, then a constant spin. It is started by the player crossing an x threshold
  on the body. Collision must follow the rotated box (Nib stands on corners and faces).
- A hinged plank: rotate about one end with a tween when the player steps on it, then translate off-screen after a
  hold. This is a "bridge burns behind you" pattern.
- A timer-driven extending platform (constant speed from the first reversal) as the only way to the door, so the
  player must survive the rotating block long enough.
- Edge-of-screen kill and fall-out kill (y ≈ 600).

---

## S4 (two corridors, a pushable ceiling pillar, three flip panels, a plug that falls)

**Cleared by the owner** (owner played L20 on the OPPO on 2026-12-18; Claude recorded passively, no input).
Source: passive recording `l20_owner_c02`, run time 75.0–110.7 s (slices `l20x4_*`, deleted after measuring).
Times below are c02 run ms; coordinates are play px (screen x − 160), y = screen y, ± 3 px.
Theme as S1–S3 of L20: terrain (58, 105, 85), air (176, 214, 99).

Layout (start of the stage, 78.0 s):
- Walls: x 0–37 and 1240–1277, full height. No floor at the bottom: below y 571, and below the upper right segment,
  everything is open to the screen bottom. Falling out of the bottom kills Nib.
- Upper floor, top y 240, 45 px thick (240–285):
  - left segment x 37–617;
  - a **gap** x 617–665 (48 px) that leads down to the lower corridor;
  - a solid **block** x 665–900, y 240–571, joining the upper and lower floors;
  - right segment x 900–1240.
- **Ceiling pillar** x 760–805 (45 px wide), from above the screen top down to the upper floor. Its lower part is
  hidden in the block. It stands between Nib's spawn and the gap, and it cannot be jumped (ceiling to floor).
- Lower floor, top y 528, bottom 571, x 37–665. It meets the block. A small floor piece x 617–660 sits under the gap.
- **Door** in a niche cut into the bottom-left of the block: niche x 665–705, y ≈ 482–528; door ≈ x 671–702 on the
  lower floor.
- **Nubs** (terrain bumps, top ≈ 18 px above the floor, measured on the upper ones):
  - upper left x 51–71;
  - upper right x 1205–1225;
  - lower floor x 245–265.
- Spawn: Nib at x 1065–1077 on the upper right segment. It drops in at ≈ 77.0 s.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R20-4-1 | **Right floor segment flips** | Nib's right edge reaches ≈ 1195–1205, i.e. at the right nub. Walking or in the air: both trigger it. Right edge 1191 (a1 jump at 78.7 s) does **not** trigger it | The whole right segment (x 900–1240, ≈ 340 px) turns **180° clockwise** about its centre (≈ 1070, 262) in ≈ 0.45 s and lies flat again. Nib, standing or holding right against the wall, drops through while it is edge-on and falls out of the bottom | a1 84.27 s (death ≈ 85.2), a2 87.40–87.46 s (death ≈ 88.1) |
| R20-4-2 | **Pushable ceiling pillar** | Nib walks into it from the right | The pillar moves left only while Nib pushes, at Nib's walk speed (≈ 250 px/s), with a gap of ≈ 11 px to Nib's left edge. It **stops when Nib stops** and stays where it was left (a1: pushed 760 → 725 → 700, then left there). Over the gap it stops by itself (x 617–660), waits ≈ 0.3 s, then sinks 240 px in ≈ 0.33 s (accelerating) until its top is flush with the upper floor (y 240). That **plugs the gap**: the way down past the door is closed, and the upper floor runs from 37 to the block | a1 81.03–82.43 s, a3 91.56–92.99 s, a4 100.58–101.78 s |
| R20-4-3 | **Left floor segment flips** (the only way down) | Nib's left edge reaches ≈ 91–94, ≈ 20 px right of the left nub. Walking or jumping | The left segment x 37–≈ 374 (≈ 337 px, the same size as R20-4-1) flips 180° about ≈ (205, 262) in ≈ 0.5–0.8 s and lies flat again. Nib drops to the lower floor and lands safely ≈ 0.4–0.5 s later at x ≈ 125–180 | a3 95.63 s (land 96.10), a4 104.14 s (land 104.57) |
| R20-4-4 | **Hole under the plug, plug falls** | On the lower floor, Nib's right edge reaches ≈ 228–240 (≈ 5–17 px before the lower nub). Same position in a3 (walking on) and a4 (stopped there) | Within 1–2 frames the floor piece under the plug (x 617–660) starts to slide right into the block at ≈ 105 px/s; the hole is fully open ≈ 0.4 s later. ≈ 0.5 s after the trigger the plug (x 617–660, ≈ 287 px tall, top 240) falls through the hole, accelerating, and reaches the bottom ≈ 0.5 s later. It then rests in the hole with its top flush with the lower floor (y 528 → 530) and sticks out to the screen bottom. After that the lower floor is continuous from 37 to the door. The upper gap is open again (the plug has left it) | a3 96.53 → 97.54 s, a4 105.21 → 106.24 s |
| R20-4-5 | **Lower floor segment flips** | Observed only when Nib was **on** it (x ≈ 357–380) at the moment the plug started to fall | The lower segment x 280–617 (≈ 337 px) flips with its left end going down first, in ≈ 0.47 s, and lies flat again. Nib falls out of the bottom. In a4, Nib was left of the segment (x 185–202) when the plug fell and the segment did not move; walking across it after the plug had landed did nothing | a3 97.07–97.54 s (death ≈ 97.3); a4 105.7–109.1 s (no flip) |

**Solution (owner, a4, 99.2–109.1 s):**
1. Spawn, then walk left and push the pillar until it drops into the gap. Wait on the block top (x ≈ 662–685) while
   it sinks (101.18–101.78 s).
2. Walk left over the plugged gap to the left end. The left segment flips and drops Nib to the lower corridor
   (104.14 s; lands at x ≈ 125–148 at 104.57 s).
3. Walk right and **stop** with Nib's right edge at ≈ 228, just before the lower nub (105.14 s). This opens the
   hole and drops the plug.
4. Back off left to the wall (x ≈ 54–65, 106.24–106.51 s) while the plug falls and settles (105.71–106.24 s).
5. At 106.58 s walk right without stopping over the lower floor and the settled plug into the door: Nib reaches
   x 657–668 at 109.05 s and is gone at 109.12 s. The stage-change animation starts at 110.6 s.

The owner did not jump any trap on the winning route. The retreat to the wall may not be needed; what is needed is
**not standing on x 280–617 when the plug starts to fall**.

**Deaths (3):**

| Attempt | Time (c02) | Cause | Trap |
|---|---|---|---|
| a1 | ≈ 85.2 s | Went to the right end; fell out of the bottom | R20-4-1 |
| a2 | ≈ 88.1 s | Went to the right end; fell out of the bottom | R20-4-1 |
| a3 | ≈ 97.3 s | Took the left flip down, then walked right without stopping. Was on the lower segment when the plug fell; the segment flipped | R20-4-5 |

Respawns: 86.73, 89.75 and 99.18 s. Clear: 109.1 s.

**Wrong routes (observed):**
- The right end: the spawn side looks like a dead end with a nub to step over. It flips Nib into the pit.
- Pushing the pillar only part way is harmless: it stays put. Pushing it into the gap closes the gap, and the gap is
  not reachable before that: the pillar is always between Nib and the gap.
- Walking straight from the landing point to the door: the hole trigger fires at x ≈ 228–240. Nib then walks onto
  the lower segment just as the plug falls, and the segment flips.

**UNKNOWN (S4):**
- The exact rule of R20-4-5: "Nib on the segment when the plug starts to fall", or "Nib past x ≈ 357 before the plug
  has landed". Untested: standing on the segment after the plug has landed (a4 only walked across).
- Whether a Nib that jumps over the right-nub zone is still flipped (R20-4-1 fired on the airborne Nib in a1).
- Whether the pillar can be pushed back right.
- Whether walking left without pushing the pillar into the gap is possible. It is not reachable any other way, so this
  is probably moot.
- The pillar's full length (its lower part is hidden in the floor and block); the plug measures ≈ 287 px.
- The lower nub's exact height.
- What the plug does to a Nib standing under the hole. Nib cannot be there: it is the void below the lower floor.

---

### Engine notes (S4)

- **Flip panel**: a floor segment (≈ 340 px) that rotates 180° about its centre in ≈ 0.45–0.8 s and returns flat.
  Its trigger is an x position near one end (a "nub" zone), and it can be armed by another event (R20-4-5). It is used
  three times in one stage: as a pit trap (right), as the intended elevator down (left), and as a conditional trap
  (lower). Needs: a rotating solid body with a pivot, and a one-way "Nib falls through while edge-on" behaviour,
  which comes for free from the rotation.
- **Pushable pillar**: a kinematic body pushed at walk speed only while in contact. It snaps into a gap, waits, then
  sinks to plug it (a "plug into gap" state). Related to L18's pushable nubs and blocks (reuse the push logic), plus a
  new drop-into-slot behaviour.
- **Floor piece that slides open** (≈ 105 px/s into the block) followed by a gravity drop of the object resting on
  it, which then lands flush in the hole. This is a two-stage sequence from one position trigger (+0 s / +0.5 s);
  reuse the trigger zones and timeline steps from L19 S1 and S2.
- No spikes, saws or enemies in S4: all deaths are falls out of the bottom.

---

## S5 (no floor, six cog pegs, one bar that carries Nib round the room) — cleared by the owner

Source: passive recording `l20_owner_c02` (owner playing, no Claude input). Times below are seconds in that chunk
(stage start ≈ 112.9 s); within an attempt "+N s" counts from that attempt's spawn. Play x = screen x − 160.

Layout: no floor and no walls drawn: falling off the bottom edge of the screen kills. The door is at the **top left**
(x 40–89, y 191–288). Six round cog pegs (≈ 48 px across, toothed edge, small hole in the centre). Top row at
y ≈ 264, centres x ≈ 304, 640 and 975. One peg mid-height at (640, 455). Bottom row at y ≈ 598, centres x ≈ 352 and 928.
Nib spawns at the left edge on a horizontal bar (x 0–280 visible, y 540–563; the bar is ≈ 334 long and ≈ 23 thick,
the rest is past the screen edge). Nib's feet are at y 540, x ≈ 106–120.

| R-ID | Trap | Trigger | Behaviour, measured | Source |
|---|---|---|---|---|
| R20-5-1 | **Bar leaves the wall and slides right** | Nib walks right from spawn (bar moves once Nib's right edge reaches x ≈ 130–160). Standing still does not start it (a4 idle 0.7 s) | Within ≈ 0.5 s the bar tips clockwise to ≈ 29° (right end down), then **slides right at ≈ 235–240 px/s keeping that tilt** (box y ≈ 460–643) until its right end reaches the screen edge, ≈ 4.4–4.6 s after it starts. It carries Nib: standing still on it is safe (a2, a3) | a1–a5 |
| R20-5-2 | **Bar gets out from under a jump** | Nib jumps in place while it slides | The bar keeps moving right under the jump; a1 jumped up-left (+2.6 s), came down past the bar's left end and **exploded on the bottom-left peg** (debris at its top) | a1 115.3–115.8 |
| R20-5-3 | **Lethal cog pegs** | contact | Pegs kill on touch: a1 on the bottom-left peg; a3 on the top-right peg. The tilted bar passes just under the mid peg (640, 455). Nib riding on it went past without contact in a2–a5 | a1, a3 |
| R20-5-4 | **Bar lifts and swings up at the right edge** | bar reaches the right edge | It stops ≈ 0.3–0.5 s. Then, in ≈ 1.5 s, it **rises and turns right-end-up**: first flat at y ≈ 466–500, then steep (box x 1020–1280, y 180–363, running off the right edge), carrying Nib up to feet y ≈ 234. It holds 0.8–1.3 s (a3 0.8, a4 0.9, a5 1.3; whether Nib's movement shortens the hold is UNKNOWN) | a2–a5 |
| R20-5-5 | **Jumping off before the swing** | Nib leaves the bar at the right edge | a2 jumped up-left off the stopped bar (+5.3 s) and fell past the bottom-right peg **off the bottom of the screen** | a2 122.3–123.1 |
| R20-5-6 | **Bar lowers to the top row and slides left** | after the hold | In ≈ 0.8 s it lowers to the top-row height (bar y ≈ 252–275, slightly lower at its left end) at x ≈ 923–1260. Then it **slides left at ≈ 80 px/s** and stops at x ≈ 137–471, at ≈ 170.8 s (≈ 10 s on the top row). Each cog peg sticks out ≈ 11 px above the bar's top, so a peg the bar passes over is an obstacle that comes towards Nib | a3–a5 |
| R20-5-7 | **Static top-right peg** (975, 264) | the bar slides over it at the start of R20-5-6 | Nib, on the bar's right part, is carried into it and must **jump it towards the left**. a3 jumped straight up at x ≈ 991–1017 (+10.6 s) and landed on the peg. a4 (147.9) and a5 (161.45) jumped up-left and landed ≈ 80–100 px left of it | a3, a4, a5 |
| R20-5-8 | **The mid-top peg moves** (640, 264) | when the bar's left end is ≈ 100 px past it (bar left ≈ 730–740; a4 ≈ 148.3 s, a5 ≈ 163.3 s) | The peg **slides right ≈ 80 px/s for ≈ 1.2 s** along the bar, to x ≈ 735, towards Nib. It stays there ≈ 2.5 s. Then (from ≈ 167.3 s) it moves left with the bar, faster than the bar (≈ 127 px/s), and stops at x ≈ 340–371 by ≈ 170.1 s, still ≈ 170 px right of Nib. a4 jumped (148.97), and the peg slid under the landing spot: death 149.4. a5 jumped over it at ≈ 164.4 s, from x ≈ 726–751 to ≈ 614–629 | a4, a5 |
| R20-5-9 | **Top-left peg grows into a big saw, then vanishes** (304, 264) | bar left end ≈ 560–610 / ≈ 4.2–4.6 s after the bar reaches the top row (which of the two is UNKNOWN) | It grows from ≈ 48 to ≈ 197 px across in ≈ 1.6 s (a5 165.4–167.1 s; at its biggest x 206–403, y 166–363). In one frame it shrinks back and the **peg disappears** (from ≈ 167.4 s). At its biggest it is ≈ 28 px short of the bar's left end (x ≈ 431), so it did not touch the bar or Nib. In a4 it was growing (149.97–150.7) after Nib's death | a4, a5 |
| R20-5-10 | **The door is reached only from the bar** | bar stopped (x ≈ 137–471) | Gap from the bar's left end to the door ≈ 48 px. a5 stood at x ≈ 146–160, then jumped up-left (171.44) and was inside the door by ≈ 171.9 s | a5 |

**Solution (owner, a5, 151.0–171.9 s):**
1. Walk right off the spawn ledge onto the tilting bar and ride it right. Moving a little on it is fine, but do not
   jump back off its left end.
2. Stay on the bar while it stops at the right edge and swings up (≈ 156.4–158.8 s). Do not jump off.
3. When it lowers onto the top row and starts sliding left, jump up-left over the static top-right peg (≈ 161.45 s).
4. Walk left. When the mid-top peg starts sliding right towards Nib (≈ 163.3 s), jump over it to the left (≈ 164.4 s).
5. Stay on the bar while the top-left peg grows into the big saw and vanishes (165.4–167.4 s). It stays short of the bar.
6. Ride to the bar's stop at x ≈ 137–471, standing near its left end, then jump up-left into the door (≈ 171.4 → 171.9 s).

4 deaths in S5 (a1 115.8, a2 123.1, a3 135.2, a4 149.4), cleared ≈ 59 s after the stage started. "Skip >>" was shown
from ≈ 150.3 s and was not used. The clear is genuine: Nib went into the door (the door is drawn filled from
172.24 s). After a Paper.io interstitial (≈ 173.6–203 s) the cleared S5 board showed briefly (203.5 s). Then came
the purple transition and the Part 2 map (≈ 207.8 s): doors 1–4 green, door 5 yellow with the ▼ marker, death
counter **692**. **L20 is complete.** After that the recording shows the next door's stage (teal theme, 212.2 s),
paused at 213.4 s. That is outside L20 and outside this note.

Wrong routes:
- jumping in place while the bar slides right (it leaves Nib behind; bottom-left peg or the pit);
- jumping off the bar at the right edge before it swings (pit);
- jumping straight up over the top-right peg (lands on it);
- jumping when the mid-top peg is already sliding towards Nib, so that the peg arrives under the landing spot (a4).

UNKNOWN (S5):
- whether the bar waits for Nib at the steep hold (0.8–1.3 s varied) or anywhere else;
- the saw's trigger (bar position vs time) and whether it could ever reach a Nib that stands at the bar's left end or
  jumps early;
- whether the mid-top peg's right slide is triggered by the bar position or by Nib's position;
- whether the bar keeps a peg under it (the mid-top peg after 167.3 s moves left faster than the bar, so it slides
  along it; whether it would have reached Nib had the bar not stopped is UNKNOWN);
- what happens when the bar stops at the door if Nib is not on it (it stays at x ≈ 137–471 at least until the clear);
- whether touching the mid peg (640, 455) kills (never touched).

Engine notes (S5):
- **Reuse:** a scripted moving platform that carries the player (tilt + translate, lift + rotate, lower + translate:
  a three-leg path with holds); lethal static hazards (cog pegs = a saw variant drawn in the terrain colour); a
  bottomless pit (kill on leaving the bottom edge); a start trigger on the player's first move right.
- **New:**
  - a platform path whose rotations change the surface angle while carrying Nib (the steep leg goes off-screen);
  - a hazard that slides along a moving platform, relative to it, towards the player, with its own speed and holds;
  - a peg that grows into a big saw (≈ 4× diameter over 1.6 s), then is deleted (a "scare" that also clears the path);
  - hazards that stick out ≈ 11 px above a platform surface, so the platform carries the player into them.

---

## L20 engine summary

Every L20 stage needs **rotating solid terrain**, and the engine has none today (no terrain piece or block sets its
rotation; only saw and spike art does). One component, `RotatingBody` (working name), covers all of them if it has:

- a pivot anywhere (centre, one end, off the body: S1 pivot ≈ (18, 266) on a 183 px wide slab);
- an angular-velocity **schedule**: constant spin (S1 24.5 °/s, S2 10.4 / 11.9 °/s, S3 final 55 °/s), a two-phase
  tease (S2 P3: 20 °/s for 0.6 s, then −49 °/s), a rocking pattern that speeds up (S3: swings of 2.95 s then 1.5 s,
  +≈ 5 °/s per swing, one 2.0 s overshoot, then a spin), a 180° flip that returns flat (S4, 0.45–0.8 s), and moves
  mixed with rotations on a path with holds (S5 bar);
- collision that follows the rotated shape, **carries** Nib (stand on faces and corners), crushes him when closing on
  terrain (S1), and may pass through static terrain (S1 slab through the floor);
- start triggers from the existing `TriggerZone` (x thresholds, grounded or airborne, on-body crossing of the centre);
- per-life reset, and VTC: no seam, crack or wobble before it moves (S2 planks look like one floor).

Also new or extended in L20:
- **S3**: a hinged plank that tilts, then slides off-screen ("bridge burns behind you"), and a bar that grows out of a
  ledge on a timer (`MovingBlock` `size` step: reuse).
- **S4**: the pushable ceiling pillar = the L18 `PushBlock` (new in L18) plus a "drop into a slot and sink" state; a
  floor piece that slides open, then the object on it falls and settles flush (reuse: `MovingBlock` / `ShiftingGap`
  with two timed steps).
- **S5**: hazards that ride a moving platform and slide along it (cog pegs: a saw variant in the terrain colour); a
  peg that grows into a big saw and disappears (`SawBlade` `radius` + `hide`: reuse); pegs sticking ≈ 11 px above
  the bar so the bar carries Nib into them.
- **S1**: a door hidden inside moving terrain (the real goal) and a decorative fake door (`FakeExit`: reuse).
- **S2, S3**: the open left screen edge kills (no wall drawn); falling out of the bottom kills (`kill` bounds: reuse).

Open UNKNOWNs are listed per stage above and collected in [BATCH_04_RESEARCH_REPORT.md](../BATCH_04_RESEARCH_REPORT.md).
