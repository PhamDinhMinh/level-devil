# Level 048 design proposal: "Seeing Things" (mirage, desert heat) — Batch 17

Status 2026-12-25: **proposal, nothing built.** Written for the owner to read and approve. Rooms are our own on the 48 pt
module; nothing is copied from any game. Every number is a starting value for the probes; nothing here was measured or
tested. Physics used: P-S2 ([PHYSICS_TUNING.md](../PHYSICS_TUNING.md)): run 244 pt/s, jump apex 60 pt (fixed height),
running jump clears ≈ 105 pt, gaps 48 / 96 / 120 / 144 pt = 23 / 11 / 5 / 0 frames, steps of 48 climbable and 72 not,
collider 24 × 36. Floors top at most y 576. World 03 "Lost Desert": the level is the oasis and the heat over the sand.

## 1. Idea

What he sees depends on how far away he is. A classic mirage is there only while he keeps his distance and gone when he
comes within one body-length; its opposite, the oasis, is there only when he is close; and the heat haze draws a thing
where it is not and lets it slide into place as he approaches. One kind, one radius, the same everywhere in the level;
and the water of the oasis shows what is really there.

Goal text (level card): **"Everything here is real. As long as you keep your distance."**

### 1.1 The three mirage kinds (one definition for the whole level)

Distance `d` = from the middle of Nib's collider to the nearest point of the piece's rectangle, in pt, every physics
frame before the physics step. No clock, no randomness: a piece's state is a pure function of where Nib is, so it is
identical in every life and resets itself.

| Kind | Name in the spec | There (drawn and solid) when | Gone when | Change | Hysteresis |
|---|---|---|---|---|---|
| **FAR** (the mirage) | `kind: "far"`, `radius: 48` | `d > 48` | `d ≤ 48` | at once, one frame, no fade, no shimmer | comes back only at `d ≥ 60` |
| **NEAR** (the oasis) | `kind: "near"`, `radius: 96` | `d ≤ 96` | `d > 96` | at once, one frame | goes only at `d ≥ 108` |
| **SLIDE** (the heat haze) | `kind: "slide"`, `offset`, `far: 288`, `near: 96` | always solid at its true place; drawn at `true + offset × k`, `k = clamp((d − 96) / 192, 0, 1)` | never | continuous, no timing | none needed |

Consequences the player can learn as rules, not as places:
- a FAR piece can never hold him (standing on it means `d = 0`): what goes when he comes near is never a floor;
- a FAR piece on his own side of a gap is probed by walking (it goes 48 pt before his middle, harmless); one across a
  gap goes under his jump: the rule from stage 1 is "jump every gap as if the far side were a lie: long";
- a NEAR piece becomes visible from every standing place that is within 96 of it: **every NEAR piece in the level is
  placed so that it can be seen from somewhere he can stand** (the edge of the gap, the stone before). Whoever walks to
  the edge sees it; whoever runs meets it in the air;
- a SLIDE picture is true from 96 pt on: at the edge of a gap he already sees the truth; from afar he does not;
- the water (stage 3 and 5) shows every piece as he will find it when he is there: FAR absent, NEAR present, SLIDE at its
  true place, a painted stone absent, an unseen stone present.

Two older pieces complete the set and need no new engine: a **painted** floor (`hidden_platform` with `fake`: drawn, not
solid) and an **unseen** floor (`hidden_platform` with `reveal NEVER`: solid, never drawn).

Decided: vanish and appear **at once** (one frame). A 0.1 s fade would leave an ambiguous frame in which the piece is
half drawn and either solid or not; the one-frame change is the clearer troll and the easier test. Reappearing is also at
once. (Owner question Q2.)

## 2. The five stages

| Stage | Name | Role | Tier | Expected deaths | New in it |
|---|---|---|---|---|---|
| 048·1 | Keep Your Distance | introduce | D6 | 8–15 | FAR: a wall, a floor lie on his side, the same lie across a gap |
| 048·2 | Look Closer | repeat | D6 | 8–18 | NEAR: teeth that show themselves, stones that are seen from the edge; FAR at the natural landing spot |
| 048·3 | Still Waters | disguise | D6 | 8–18 | the oasis pool reflects the truth; painted and unseen stones |
| 048·4 | Door to Door | invert | D7 | 12–25 | SLIDE pit; FAR teeth beside real teeth; a FAR door and a NEAR door |
| 048·5 | The Far Shore | combine (spike) | D7 | 20–40 | all five kinds over the water, two routes, two doors |

Common: room 1296 × 720, `kill_y` 760 for pits, instant respawn, one `ExitDoor` per stage (the mirage doors are the
same door picture). All switches: none in this level. Tooth size: up rows 15 pt everywhere.

### 048·1 Keep Your Distance (introduce, D6, 8–15 deaths)

**Room.** One screen. Floor top y 576. Spawn (96, 576), facing right. Door at (1200, 576).

| Piece | Rect (x, y, w, h) | What it is |
|---|---|---|
| floor A | (0, 576, 624, 144) | real |
| step S1 | (336, 528, 48, 48) | real, top 528 |
| wall W1 | (432, 480, 48, 96) | **FAR**: a 96-tall wall (72+ cannot be climbed from the floor; from S1 its top is 48 up) |
| step S2 | (528, 528, 48, 48) | real, top 528 |
| slab U1 | (576, 480, 240, 12) | real, solid 12 pt slab over pit 1, reached from S2 (48 up) |
| F1 | (624, 576, 48, 144) | **FAR**: looks like floor; the visible gap is 672–720 (48) |
| pit 1 | 624–720 | lethal fall (real gap 96) |
| floor B | (720, 576, 240, 144) | real |
| step S3 | (864, 528, 48, 48) | real, top 528 |
| slab U2 | (912, 480, 192, 12) | real slab over pit 2, from S3; its part (1008, 480, 48, 12) is **FAR** |
| pit 2 | 960–1056 | lethal fall (real gap 96) |
| F2 | (1008, 576, 48, 144) | **FAR**: looks like floor; the visible gap is 960–1008 (48) |
| floor C | (1056, 576, 240, 144) | real, door at 1200 |

**Rules.**
- R48-1-1 A FAR piece is drawn and solid while Nib's middle is more than 48 pt from it and gone (not drawn, not solid,
  one frame) within 48; back at 60. Radius 48 for every FAR piece in the level.
- R48-1-2 W1 stands in his way like a wall; at middle x 384 it is gone and he walks on.
- R48-1-3 F1 goes when his middle reaches x 576, 48 pt before the real edge at 624; the pit is then 96 wide.
- R48-1-4 F2 goes when his middle reaches x 960, which is the moment he leaves the edge of floor B.
- R48-1-5 The FAR part of slab U2 goes when his middle reaches x 960 on the slab; it leaves a 48 hole.

**Solution.** Walk to W1 (it goes), run over floor A; F1 goes at x 576 and shows a 96 gap; keep running and jump from the
edge (11 f). Run over floor B and jump pit 2 long from its edge (F2 goes in the air, he lands on floor C at 1056+).
Walk to the door. Bot time about 9 s.

**Two ways at each important place.**
- W1: (a) walk into it; (b) climb S1 and jump onto its top: it goes under him in the air (`d = 0`), he lands on the
  floor behind it. Both end past the wall.
- Pit 1: (a) the long jump from 624; (b) S2 → slab U1 → walk over the pit → drop at 816.
- Pit 2: (a) the long jump from 960; (b) S3 → slab U2; its FAR part goes at x 960 and leaves a 48 hole (23 f hop);
  drop at 1104 onto floor C.

**Wrong routes.**
| Route | What happens |
|---|---|
| run and hop the "48" gap of pit 1 at x ≈ 660 | F1 is gone since x 576; he is over the pit before his hop: `Pit 1` |
| stop in fright when F1 goes and jump from a stand | a standing jump does not clear 96: `Pit 1` |
| hop the "48" gap of pit 2 from x ≈ 950 | F2 goes at 960, the hop lands at ≈ 1010–1030: `Pit 2` |
| jump from S1 on top of W1 to "use" it as a step | it goes; he lands on the floor behind: not a death, a lesson |
| run along slab U2 without looking | the FAR part goes 48 before his feet; a runner who does not hop falls through the hole at 1008–1056, straight into pit 2 below it: `Pit 2` |

**Why harder than it looks.** The first two FAR pieces are harmless or on his side, so the player forms "I will see it
go in time". F2 is the same picture but across the gap, and goes exactly when he has left the floor. The honest answer
(always the long jump) looks like over-caution.

**VTC.** W1, F1, F2 and the FAR slab part are drawn by the terrain renderer as plain terrain, joined to their
neighbours exactly like a real wall, floor and slab. Nothing moves, blinks or shimmers before the change; the change is
the whole effect. Suite 27's rest picture is taken with Nib at the spawn (all FAR pieces there), and must be
pixel-identical to the same rects drawn as terrain.

**Open decisions.** Whether floor C needs a third wrong route (a FAR tooth row near the door) — left out, the lesson
is clean with three pieces. Whether the step/slab routes are too generous (they cost nothing): accepted, the stage
introduces.

### 048·2 Look Closer (repeat, D6, 8–18 deaths)

**Room.** One screen. Floor top y 576. Spawn (96, 576). Door at (1260, 576) (door rect 1236–1284, inside the camera).

| Piece | Rect | What it is |
|---|---|---|
| floor F0 | (0, 576, 384, 144) | real |
| teeth T1 | hazard (240, 561, 48, 15), 2 teeth | **NEAR teeth**: there within 96 |
| gap 1 | 384–576 (192) | lethal; looks impossible |
| stone N1 | (456, 576, 48, 144) | **NEAR**; seen from middle x ≥ 360 (F0's edge is 384) |
| floor F1 | (576, 576, 192, 144) | real |
| step S | (720, 528, 48, 48) | real, top 528 |
| slab U | (768, 480, 336, 12) | real slab 768–1104; its part (912, 480, 48, 12) is **FAR** |
| gap 2 | 768–1080 (312) | lethal; looks impossible |
| stone N2 | (816, 576, 48, 144) | **NEAR**; seen from F1's right edge (d 60) |
| stone N3 | (936, 576, 48, 144) | **NEAR**; seen from N2 (d 84 at N2's right edge) |
| F2 | (1032, 576, 48, 144) | **FAR**: the natural landing after N3; goes when his middle passes 984 (as he leaves N3) |
| floor F3 | (1080, 576, 216, 144) | real, door at 1260 |
| teeth T2 | hazard (1176, 561, 48, 15) | **NEAR teeth**; seen from the landing at ≈ 1085 (d ≈ 91) |

**Rules.**
- R48-2-1 A NEAR piece is there (drawn and solid, teeth lethal) while his middle is within 96 pt of it, and not there
  beyond; one-frame change; it goes again only beyond 108. Radius 96 for every NEAR piece in the level.
- R48-2-2 T1 appears when his middle reaches x 144 (two steps from the spawn), 96 pt ahead of him: 24 frames at run
  speed to stop or hop.
- R48-2-3 N1 appears when he is 24 pt from the edge of F0; the gaps are 72 and 72.
- R48-2-4 N2 and N3 appear from the stone before (gaps 48 and 72); F2 (FAR) is visible from N3 and goes at take-off.
- R48-2-5 T2 appears at his landing on F3 (≈ 91 pt ahead, ≈ 22 f).
- R48-2-6 The FAR part of slab U goes when his middle reaches 864 on the slab (a 48 hole).

**Solution.** Hop T1 when it shows. Walk to F0's edge, N1 shows, two 72 jumps onto F1. Walk to F1's edge, N2 shows,
hop 48; N3 shows, jump 72; from N3 jump long (96, 11 f) over F2's lie onto F3 at ≈ 1085; T2 shows; hop it; door.
About 12 s.

**Two ways.** Gap 2: (a) the stones N2, N3 and the long jump; (b) S → slab U → hop its 48 hole at 912 → drop at 1104
onto F3 (F2 is below the slab's end and does not matter). T2 is met on both (60–90 pt after the landing).

**Wrong routes.**
| Route | What happens |
|---|---|
| hold Right from the spawn | T1 shows 96 ahead; whoever keeps holding and does not hop: `T1` |
| run at gap 1 and jump from F0 before N1 has shown | lands on nothing: `gap 1` (N1 is 72 past the edge; a running jump from 372 lands at ≈ 477 on N1 by luck half the time: the "wrong" route the bot runs jumps from 330) |
| from N3, hop short onto F2 | F2 goes at 984: `gap 2` |
| from N3, jump long and keep holding Right | T2 shows at the landing; without the hop: `T2` |
| run along slab U | the hole opens 48 before his feet; no hop: he falls through 912–960, where below there is only gap 2 (N2 ends at 864, N3 begins at 936 but he is 96 above it and 24 short): `gap 2` |

**Why harder than it looks.** Everything NEAR is honest to a walker and lethal to a runner; the one FAR piece sits at
the landing spot that every NEAR stone taught him to trust. The stage repeats stage 1's "jump long" at the one place
where the stones have made him hop short three times in a row.

**VTC.** NEAR pieces are drawn by nothing before they appear (an honest gap, an honest floor); when there, as plain
terrain and the standard teeth. The FAR pieces as in 048·1. T1 and T2 are the standard 15 pt row; one tooth size.

**Open decisions.** T2's 22 f after the landing: if the owner finds it unfair on touch, move T2 to 1200 (≈ 115 pt,
28 f) and the door to 1270 is not possible (camera); instead shorten F2 to 24 pt. Whether slab U should carry NEAR
teeth as well (a runner's death on the "safe" route): proposed no, one lie per route.

### 048·3 Still Waters (disguise, D6, 8–18 deaths)

**Room.** One screen. The lower half is the oasis: water from x 288 to 1032, surface y 480, down to 720. Quays top
y 432. Spawn (96, 432). Door at (1200, 432). Nib whose feet pass y 504 (24 pt under the surface) dies (cause `fall`,
a splash).

| Piece | Rect | What it is |
|---|---|---|
| left quay | (0, 432, 288, 288) | real |
| upper step | (192, 384, 48, 48) | real, top 384 |
| slab L1 | (288, 384, 144, 12) | real |
| slab L2 | (480, 384, 144, 12) | real (gap 48 from L1) |
| slab L3 | (672, 384, 144, 12) | **painted** (`hidden_platform` `fake`, slab look) |
| slab L4 | (864, 384, 144, 12) | real (decoy: 240 from L2, unreachable from the left) |
| stone U1 | (360, 432, 48, 48) | **unseen** (`hidden_platform` reveal NEVER, stone look in the pool only) |
| stones | (504, 432, 48, 48), (648, …), (792, …), (936, …) | real, standing in the water, tops 432 |
| shore lip | (1032, 432, 48, 48) | **painted**: looks like the quay's first 48 |
| right quay | (1080, 432, 216, 288) | real, door at 1200 |
| pool | (288, 480, 744, 240) | **mirage_pool**: reflects y 240–480 mirrored about 480 |

**Rules.**
- R48-3-1 The pool draws, in water tint at 50 % alpha, mirrored about y 480, every solid as it really is: a painted
  piece has no reflection, an unseen piece has one. Nothing else is reflected (not Nib, not the door).
- R48-3-2 The water kills at feet y 504; the quays and stones hold.
- R48-3-3 U1 holds and is never drawn above the water; its reflection stands at (360, 480, 48, 48).
- R48-3-4 L3 and the shore lip are drawn like their neighbours and hold nothing; the water under them shows water.
- R48-3-5 Stone-to-stone gaps are 96 (11 f); U1 is 72 from the quay and 96 from the first stone.

**Solution.** Look at the water: a stone is reflected at 360 where none is seen. Jump 72 onto U1, 96 onto 504, 648,
792, 936; the lip at 1032 has no reflection: jump 96 from 936 straight to the quay at 1080; door. About 11 s.

**Two ways.** The first gap (288 → 504 looks like 216): (a) U1 as above; (b) the upper step → L1 → hop 48 onto L2 →
walk off L2's end at 624 and land on the stone at 648 (24 over, 48 down) → continue below. At L3: (a) do not go there:
drop from L2 onto 648; (b) a hop from L2 onto L3 lands at ≈ 700 over water: a death, so the only real second way is
reading the water; L4 is a decoy. At the shore: (a) the 96 jump from 936 to 1080; (b) none other needed, it is the
same jump as every stone before it, only aimed past the lip.

**Wrong routes.**
| Route | What happens |
|---|---|
| jump at the 216 gap from the quay | `water` |
| L2 → L3 | through the painted slab, feet pass 504 at x ≈ 700–740: `water` |
| 936 → the lip at 1032 (a 48 hop) | through the lip: `water` |
| 792 → hop short because the stone at 936 "is far" | `water` |

**Why harder than it looks.** The lies are the honest-looking ones: a slab in a row of slabs, the first piece of the
shore. The truth is drawn, but upside down, at half strength and 48 pt lower than where he is looking; whoever has not
read a reflection before does not think of it, and the stage never says so.

**VTC.** Painted pieces are drawn with the same terrain code as their neighbours and joined to them (the lip is joined
to the quay). The pool is a designed, honest signal, like a visible spike row: it never changes and never warns of a
motion, since nothing in the stage moves. Suite 27: the rest picture includes the pool's reflection; the painter must
draw it.

**Open decisions.** Whether the reflection is sharp always (proposed) or only while Nib stands still, ripples 0.3 s
after his first step and sharp again 0.5 s after he stops (Q1). Whether the water should cost time instead of a life
(climb out at a quay, like the falls of 046): proposed a death, the room is one screen (Q5).

### 048·4 Door to Door (invert, D7, 12–25 deaths)

**Room.** One screen. Floor top y 576 with one pit. Spawn (96, 576). Two doors: one at (1200, 576) in plain view, one
at (792, 432) on a shelf that cannot be seen until he is close. The one in plain view is the mirage.

| Piece | Rect | What it is |
|---|---|---|
| floor | (0, 576, 1056, 144) and (1152, 576, 144, 144) | real; the true pit is 1056–1152 (96) |
| slide piece P | (960, 576, 96, 144) | **SLIDE** floor: true at 960–1056, drawn at 1056–1152 when far (`offset (+96, 0)`, `far 288`, `near 96`): from afar the pit seems to be at 960–1056 |
| door D1 | ExitDoor at (1200, 576) | **FAR door**: gone within 48 (the ExitDoor is disabled and not drawn while gone) |
| left ladder | (480, 528, 48, 48), (528, 480, 48, 96) | real steps, tops 528 and 480 |
| shelf | (576, 432, 240, 144) | real, top 432 from 576 to 816 |
| teeth A | hazard (672, 417, 48, 15) | **FAR teeth**: lethal while there; gone within 48 |
| teeth B | hazard (720, 417, 48, 15) | real teeth (`hidden_spikes`, `up_at_start`) |
| door D2 | ExitDoor at (792, 432) | **NEAR door**: there within 96 only; from the floor it is never seen (d ≥ 126) |
| right ladder | (816, 480, 48, 96), (864, 528, 48, 48) | real steps, tops 480 and 528 |
| teeth C | hazard (912, 561, 48, 15) | **NEAR teeth** on the floor, shown from middle x ≥ 816 (the foot of the right ladder) |

**Rules.**
- R48-4-1 A SLIDE piece is solid at its true place always; it is drawn displaced by `offset × k`, `k = clamp((d − 96)
  / 192, 0, 1)`: fully displaced at 288 pt and more, in its true place at 96 and less. The same numbers for every SLIDE
  piece in the level.
- R48-4-2 From the spawn the pit seems to lie at 960–1056; at middle x 852 (d 108) the picture is 6 pt off; at 864 it
  is true: the pit is at 1056–1152 and the floor at 960–1056 is there.
- R48-4-3 D1 is a door in every respect while d > 48 (drawn, honest look); within 48 it is gone and cannot be entered;
  back at 60. It never kills.
- R48-4-4 D2 exists only within 96 of his middle: from the shelf's top, from the right ladder's upper step (d ≈ 60),
  never from the floor.
- R48-4-5 Teeth A go when his middle reaches 624 (he stands on the shelf at 600–636 safely); teeth B stay. From the
  floor the shelf shows one 96 row of teeth and nothing beyond.
- R48-4-6 Teeth C appear 96 ahead of a Nib walking right past 816; whoever walks left from the pit toward the right
  ladder meets them too (shown from 1008 and nearer).

**Solution (either).** A: left ladder, shelf, walk to 624 (teeth A go), walk to 672, hop teeth B (48, 23 f) onto
768–816 where D2 has shown; enter. About 8 s. B: run right, hop teeth C when they show, walk to the pit's edge (the
picture is true from 864), jump 96, walk at D1: it goes at 1128; jump back over the pit, hop C, climb the right ladder,
D2 shows at the upper step; enter. About 20 s.

**Two ways at the real door.** From the left over the teeth (A, the trap route) or from the right over the ladder (B,
the found route). Both are real; B costs the trip to the false door, A costs reading two tooth rows.

**Wrong routes.**
| Route | What happens |
|---|---|
| run right and jump the pit where it is drawn from afar | takes off at ≈ 948, lands at ≈ 1053, runs on into the true pit: `pit` |
| run right, teeth C show at 96: no hop | `teeth C` |
| reach D1 | it goes at middle x 1128; he stands under nothing; not a death, a return trip |
| from the shelf, jump both tooth rows in one (96 teeth) | a running jump clears ≈ 105 from take-off at 660: lands at ≈ 765 on the 768 landing by a hair, or not: `teeth B`; the bot's wrong route takes off at 648: `teeth B` |
| walk onto teeth A trusting nothing, stop at 672 and walk on into B | B stays: `teeth B` |
| hurry over A and B as one "mirage" row | `teeth B` |

**Why harder than it looks.** The stage turns stage 1–3 round: there, coming close showed the truth and the truth was
better than the picture (stones, floors). Here the one thing he wants most, the door, is the thing that goes when he
comes near, and the real door is where the picture shows a dead end of teeth. The pit lies in the other direction than
the FAR pieces did: not "there is less floor than you see" but "the floor is further on than you see", so a player who
has learnt "jump long" lands exactly in it.

**VTC.** D1 and D2 are the stage's ExitDoor picture, nothing else; D1 is the real `ExitDoor` node with a mirage that
disables and hides it; D2 is the real exit. Teeth A and B are the same 15 pt row drawn by the same art, A as a `mirage`
piece with the teeth look. P is drawn by the terrain renderer at its displaced place and joined to its neighbours on
each side at every k (the renderer draws the floor 0–1056 as one piece ending where P's drawn left edge begins; needs
a probe of the seam at k between 0 and 1: there may be a visible 1 pt gap while it slides. If so, P is drawn with an
overlap of 2 pt on both sides).

**Open decisions.** Whether D1 should kill instead (like the reference's false doors in 032·1): proposed no, a door
that recedes like water is the picture of the theme (Q3). Whether teeth C are too much on route B: they are the only
thing on the floor that can kill a walker who has understood the pit, and a walker sees them 24 f ahead.

### 048·5 The Far Shore (combine, spike, D7, 20–40 deaths)

**Room.** One screen. The oasis again: water from x 240 to 1056, surface y 480, feet at 504 kill. Quays top 432.
Spawn (96, 432). Two doors on the right quay: (1140, 432) and (1236, 432). Two routes over the water: stones on the
water (tops 432) and slabs over them (tops 384). All five kinds, and the pool shows the truth of every one.

| Piece | Rect | Kind | Visible from afar | In the water |
|---|---|---|---|---|
| left quay | (0, 432, 240, 288) | real | yes | – |
| upper step | (144, 384, 48, 48) | real | yes | – |
| slab L1 | (240, 384, 240, 12) | real | yes | yes |
| slab L2 | (528, 384, 48, 12) | **FAR** | yes (the gap 480–528 looks 48) | no |
| slab L3 | (576, 384, 144, 12) | real | yes | yes |
| slab L4 | (720, 384, 96, 12) | **painted** | yes | no |
| slab L5 | (816, 384, 192, 12) | real | yes | yes |
| teeth on L5 | hazard (912, 369, 48, 15) | **FAR teeth** | yes | no |
| stone 1 | (312, 432, 48, 48) | real | yes | yes |
| stone 2 | (408, 432, 48, 48) | **unseen** | no | yes |
| stone 3 | (456, 432, 48, 48) | **FAR** | yes | no |
| stone 4 | (528, 432, 48, 48) | **NEAR** | no | yes |
| stone 5 | (624, 432, 48, 48) | **SLIDE**, `offset (+96, 0)`: drawn at 720–768 from afar | yes, in the wrong place | yes, at 624 |
| stone 6 | (768, 432, 48, 48) | real | yes (with stone 5's picture it looks like one 96 slab) | yes |
| stone 7 | (864, 432, 48, 48) | **painted** | yes | no |
| stone 8 | (912, 432, 48, 48) | real | yes | yes |
| stone 9 | (1008, 432, 48, 48) | **NEAR** | no | yes |
| right quay | (1056, 432, 240, 288) | real | yes | – |
| teeth Q | hazard (1056, 417, 48, 15) | **NEAR teeth** | no | – (quay) |
| door D1 | ExitDoor (1140, 432) | **FAR door** | yes | – |
| door D2 | ExitDoor (1236, 432) | **NEAR door** | no | – |
| pool | (240, 480, 816, 240) | `mirage_pool`, reflects y 240–480 | | |

**Rules.** R48-5-1 the kinds and radii of R48-1-1, R48-2-1, R48-4-1, the pool of R48-3-1, the water of R48-3-2; the
pool reflects FAR as absent, NEAR as present, SLIDE at its true place. R48-5-2 teeth Q show from stone 9 and from L5
past x ≈ 976 (d 95). R48-5-3 D1 goes at middle x 1068; D2 shows at 1116: whoever walks on past the vanished door finds
the real one 72 pt further.

**Solution, lower (the reader's).** Water says: 312, 408, 528, 624, 768, 912, 1008. Jump 72 onto 1, 48 onto 2 (unseen),
72 onto 4 (NEAR, shows at 2), 48 onto 5 (true place shows at 4), 96 onto 6, 96 onto 8 (over the painted 7), 48 onto 9
(shows at 8), teeth Q show: hop them (23 f) onto the quay, walk right: D1 goes, D2 shows, enter. About 14 s.

**Solution, upper.** Step, L1, at its edge L2 goes: the hole is 96, run up and jump (11 f) onto L3; L4 is painted: drop
from L3's end at 720 onto stone 6 (768; 48 right and 48 down, a hop) and go on below; or, if he has read the water,
nothing on the upper route after L3 is needed. Whoever stays up to L5 walks through the FAR teeth, sees Q show at
≈ 976, and jumps from 1008 over Q onto the quay (96 with a 48 drop) or drops onto stone 9 first.

**Two ways everywhere.** Lower and upper route cross the whole pool; the upper feeds the lower at L3's end (stone 6)
and at L5's end (stone 9); the lower never needs the upper. At the shore: from stone 9 or from L5. At the door: one
real door, reached from the left only, two pictures of a door.

**Wrong routes.**
| Route | What happens |
|---|---|
| from stone 1 jump 96 at stone 3 (FAR) | it goes at middle x 408; a running jump from 348 lands at ≈ 453: on the unseen stone 2 by luck (not a death: the discovery), the bot's wrong route jumps from a stand at 356: `water` |
| from stone 4 jump at stone 5's far picture (720–768) | the picture is true from stone 4 (d 60): no lie there; whoever jumped from stone 1 straight at 720 lands in the water: `water` |
| from stone 6 hop onto stone 7 (painted, 48) | `water` |
| L1 → hop the "48" at L2 | L2 goes at 480; the hop comes down at 528–576 at y 432: onto stone 4 (NEAR, there) — a fall, not a death; a hop that comes down before 528: `water` |
| L3 → L4 at 720–768 | painted; below is water 672–768: `water`; from 768 on he lands on stone 6 |
| L5, run on to the quay without looking | Q shows at ≈ 976, 32 pt before the slab's end; a runner who jumps at the end lands on Q: `teeth Q` |
| D1 | goes; no death |

**Why harder than it looks.** Every picture that a runner reads from the quay is wrong in a different way (3 goes,
5 stands elsewhere, 7 holds nothing, 4 and 9 are not there yet, 2 is never shown) and the one true account is written
upside down in the water. It is the level's lesson in one room: nothing is learnt by heart because every piece follows
one of three public rules, and all of them are checkable from a standing place or from the pool; it is a spike because
a runner can die seven times before he reads anything.

**VTC.** As in the stages before. The slide picture of stone 5 overlaps stone 6's left edge when far (720–768 and
768–816 drawn as one 96 slab): the renderer joins them; when the picture slides left a seam appears at 768 at k < 1,
honest (the mechanic, not a warning).

**Open decisions.** Expected deaths 20–40 as the level's spike (Q4). Whether the FAR door should stand at 1140 with D2
only 72 further, or further apart (D1 at 1116, D2 at 1260: the camera's right edge is 1288).

## 3. Engine parts needed (all off by default, no frozen level changes)

| Part | New or option | Parameters (defaults) | Nearest existing piece |
|---|---|---|---|
| `mirage` (new, `traps/mirage.gd`) | trap: a set of pieces of one kind | `kind` FAR / NEAR / SLIDE; `pieces` (Array[Rect2]); `radius` (FAR 48, NEAR 96); `hysteresis` 12; `offset` (SLIDE, Vector2), `far` 288, `near` 96; `look` TERRAIN / SLAB / TEETH / LINE; `one_way` false; `kills` false (TEETH: hazard 15 pt, `up` only); `door` (NodePath to an ExitDoor: the door is disabled and hidden while the piece is "gone"; FAR door, NEAR door); `probe` MIDDLE (Nib's collider middle; the only value in this level) | `rungs` SIDE (`near` 170: lines there while he is within `near`), `hidden_platform` APPEAR / VANISH, `square_over` (a band and a reach) |
| `mirage` behaviour | distance to the nearest point of each piece, evaluated in `_physics_process` before the step; FAR/NEAR toggle `CollisionShape2D.disabled` and the visual in the same frame; SLIDE moves only the `BlockVisual`'s position; signals `gone(i)`, `shown(i)`; `triggered` = the first change of a life (for the bot and the difficulty estimate); no `trigger_delay`, no `pre_motion_time` (nothing waits) | `dark_room` (a room-wide renderer, per-frame rule) |
| `mirage` reset | pure function of Nib's place: on respawn re-evaluated at the spawn before the first frame is drawn (so suite 27's "rest" is defined with Nib at the spawn) | every trap's reset guarantee |
| `mirage_pool` (new, `traps/mirage_pool.gd`) | `rect` (water), `surface_y`, `reflect_height` (240), `tint`, `alpha` 0.5, `kill_depth` 24 (feet under the surface → death `fall`), `still_only` false (Q1: reflection only while Nib stands still: `ripple_after` 0.3, `sharp_after` 0.5) | `stage.view_flipped` (mirrored drawing), `dark_room` (what is drawn is decided by a rule), `cursed_ground` (a kill strip) |
| `mirage_pool` drawing | draws, mirrored about `surface_y`, every static solid, every `mirage` piece in its "when he is there" state (FAR absent, NEAR present, SLIDE at the true rect), every `hidden_platform` by its solidity (`fake` absent, reveal NEVER present), the teeth of `hidden_spikes` and `mirage` TEETH that kill when he is there; not Nib, not doors, not pickups; redrawn only when a reflected state changes (never per frame unless `still_only`) | `BlockVisual` |
| `hidden_platform` | the `fake` option with the stone/slab terrain look (today documented for lines), reveal NEVER with the terrain look drawn nowhere but in the pool | exists; check only |
| `ExitDoor` | `set_mirage_hidden(bool)`: not drawn, not enterable, no reflection; used by `mirage.door` | `fake_exit` (fades 0.2 s), `moving_exit.hop_vanish` |
| Validator | `mirage.static_support()` → rects the static jump model may stand on: NEAR and SLIDE true rects, nothing for FAR; `hidden_platform` fake → none, NEVER → its rect (check this is already so); `dynamic_reach()` true for `mirage` so `EXIT_UNREACHABLE` is INFO "bot-verified" where the static model fails; `TRAP_HOLE_NARROW` counts the real gaps (all ≥ 48) | `level_validator.gd` lines 222–241 |
| Suite 27 | a painter for `mirage` (FAR at rest = terrain / teeth / slab, NEAR at rest = nothing, SLIDE at rest = terrain at the displaced place) and for `mirage_pool`; the rest picture taken with Nib at the spawn; a fixture that moves Nib to each radius and checks the one-frame change and the hysteresis | suite 27 painters of `hidden_spikes`, `hidden_platform` |
| Suite 19 / estimator | tag `proximity` and `reactive` for `mirage`; a FAR floor and FAR/NEAR teeth count as dangerous (he falls or dies), a FAR wall, a FAR door and a NEAR stone do not; the pool is dangerous (water) | `gameplay_tags.gd` |
| Bot | step `shown NAME` / `gone NAME` (wait until the i-th piece is in that state, with a frame limit), so that solutions do not count frames to a radius | `close NAME D` of `skip_piece` |
| Spec helpers (`build_batch01.py`) | `mirage(name, kind, rects, look=..., **kw)`, `pool(name, rect, surface_y, ...)`, `painted(...)` / `unseen(...)` for the two `hidden_platform` uses | `teeth(...)`, `block(...)` of l045.py |

No change to physics, camera, HUD or `PlayerTuning`. No switches, no clock, no `beat`, no control rule.

## 4. Risks, and what to probe when it is built

1. **A piece becoming solid inside Nib.** FAR comes back at d ≥ 60 and NEAR appears at d ≤ 96 (he is at least 96 away
   at that frame): a new solid never overlaps him. SLIDE never changes its body. Probe: the fixture drives Nib through
   every radius at every speed and asserts no overlap.
2. **Flicker at the radius.** Hysteresis 12 pt (48 → 60, 96 → 108) covers one frame of running (4 pt) three times
   over. Probe: stand Nib at d = 54 and d = 102, hold a direction for one frame back and forth.
3. **Softlocks.** None known: every pit and the water kill; a Nib under a vanished door can walk away; the shelf of
   048·4 has ladders on both sides; L4 of 048·3 (864–1008) is a dead end a player can leave by dropping, the stone at
   936–984 lies under it. Probe: the bot from every standing place to the door or to a death.
4. **Half-landing on a lie.** 048·5 stone 3 (FAR) above the unseen stone 2: a running jump lands on 2 by luck. Accepted
   (a discovery, not a death). Probe the landing x with the bot at several take-off points and record what fraction of
   plausible jumps survive; if nearly all do, move stone 2 to 384–432 (gap 24 from stone 1: too easy) or shorten it to
   24 wide (420–444).
5. **Windows.** All main-route gaps are 48, 72 or 96 (≥ 11 f); the one 96 jump with a 48 drop (L5 → quay, 048·5) is
   wider (≈ 123 pt range) and is the alternative, not the only way. No window under 6 f is intended; the bot reports
   the narrowest.
6. **The static validator** does not know distance: `static_support()` tells it what will hold him; with that every
   stage has a static path (NEAR stones count). Where it still fails (none expected), `dynamic_reach()` makes it INFO.
7. **Suite 27 "no per-frame redraw".** `mirage` redraws only on a state change (FAR/NEAR); SLIDE moves a node's position
   per frame while k changes, which is a transform, not a redraw: the suite's check must allow a `position` change of a
   `BlockVisual` without a `queue_redraw`. The pool redraws only when a reflected state changes.
8. **Seams while a SLIDE picture moves** (048·4 P, 048·5 stone 5): a 1 pt hairline between the moving picture and the
   fixed neighbour at some k. Probe on the OPPO at 60 fps; fix with a 2 pt overlap of the moving picture.
9. **The pool as a hint.** It is a mechanic, not a mark after a death: it shows the same thing in every life and
   never changes. If the owner finds it too kind, `still_only` makes it cost standing still (Q1).
10. **Touch readability.** The one-frame change could be missed under the thumb; every FAR piece on his own side goes
    48 pt ahead of his middle, in the middle of the screen, never under the touch buttons (floors ≤ 576; the water's
    reflections 480–576 are above the buttons' line at 576 only in part: check that the reflection of the stones,
    480–528, is not under a button; if it is, move the quays and stones 48 up).
11. **Deaths estimate.** Hand play decides; the bot gives windows only. If 048·5 is under 20 for the owner, add NEAR
    teeth to stone 6 (shown from stone 4) and make stone 8 FAR with an unseen stone at 888–936.

## 5. Questions for the owner

1. **Pool:** reflection always sharp (proposed), or only while Nib stands still (ripples 0.3 s after his first step,
   sharp 0.5 s after he stops)?
2. **Change:** vanish and appear in one frame (proposed), or a 0.1 s fade (drawn half, and then: solid or not during the
   fade)?
3. **The mirage door** (048·4 D1, 048·5 D1): recedes and never kills (proposed), or kills like the false doors of 032·1?
4. **048·5 as the spike stage** with 20–40 deaths, one screen wide: agreed, or two screens (`room_width` 2592) with a
   longer crossing?
5. **The water:** a death (proposed), or a fall that costs time, climbing out at a quay as in 046?

## 6. Built (2026-12-25)

Approved by the owner on 2026-12-25 as written; built the same day (spec `tools/levels/batch19/l048.py`, suite 60, [BATCH_19.md](../BATCH_19.md),
[HANDOFF_BATCH_19.md](../HANDOFF_BATCH_19.md)). The five open questions of §5 keep the proposal's answers. What the build changed against §2, and why:

| Where | Proposal | Built | Why |
|---|---|---|---|
| every room | floors from x 0 to 1296 | wall columns 0–48 and 1248–1296 (every World 03 room has them); doors moved inward where they stood in the wall (048·2 door 1224, 048·5 doors 1200 and 1232) | one look for the world |
| 048·1, ·2, ·4 slabs and steps | solid steps on the floor and slabs 48 over it (y 480) | slabs at y 432, reached by two one-way rungs (48 up each, the second 60 pt right of the first, the slab 48 pt right of the second) | a slab 48 over a floor is exactly where a jumping Nib's head goes: the long jump over the pit bumped it; a solid step closes the floor (048·4's found way runs along the floor under the shelf) |
| 048·1 pits and slab holes | pit 1 at 624–720, pit 2 at 960–1056; the second slab's FAR part 48 wide over the pit | pit 1 at 672–768, pit 2 at 1032–1128; the second slab's FAR part covers 24 pt of the floor's end and the whole pit (120 pt); the way on from the slab is a jump down from its real edge onto the far floor | a walker who falls through a slab at 432 drifts 81 pt and came down on the far floor's edge; with the hole starting 24 pt before the pit he comes down in the pit |
| 048·1 tier | D6 | D5 | one trap kind and three jumps: the estimator says D3, and the rule allows two tiers; the 6-frame floor holds (narrowest 10 f) |
| 048·2 slab | one step at the floor's end, slab at 480, FAR part at 912–960 | two rungs at the floor's start (576, 636), slab at 432 from 732, FAR part at 960–1008 | the step blocked the floor; from the new hole a walker comes down in the gap, not on the last stone |
| 048·3, ·5 slabs | at y 384, 48 over the quays and stones, from one step | at y 312, 120 over them, from a two-step stair at the quay's end (192–288); the lower way walks off the stair onto the first stone | a slab 48 over a stone is where the jumps between the stones put his head |
| 048·3 stones | unseen stone 360–408, stones 504 / 648 / 792 / 936, lip 1032–1080, pool 288–1032 | unseen stone 336–384 (where whoever walks off the stair comes down), stones 480 / 624 / 768 and 912–984 (72 wide), lip 1008–1056, pool 288–1056 | the stair's drop lands at 354; a 72 pt last stone keeps the jump to the shore at 10 frames |
| 048·4 right ladder | a second ladder at the shelf's right end, the NEAR door seen from its upper step | left out; the found way comes back the whole way and up the one ladder | a rung at the right end would have stood over the hop at the NEAR teeth and cut it |
| 048·4 teeth C | on the floor at 912–960 | on the SLIDE floor's true place, 960–1008: they show, with the true floor under them, as he comes within 96 | the floor at 912–960 is the take-off of the pit jump |
| 048·5 stones | nine stones of 48 pt | eight: 312 (48), unseen 408–480 (72), FAR 504–552, NEAR 576–648 (72), SLIDE 696–768 (72), 816–888 (72), painted 936–984, 984–1056 (72, it meets the quay); the quay's teeth at 1128–1176 | with 48 pt stones every landing fell on the next stone's far edge and the take-off window closed below 5 frames; the teeth stand 72 pt in from the quay's edge so that whoever comes off the slabs lands before them |
| 048·5 wrong route "jump at the FAR stone" | the bot's route dies from a stand | left out of the spec: a running jump at it lands on the unseen stone from 8 of the 9 take-offs tried (suite 60) | §4 risk 4, accepted as the discovery |
| 048·5 wrong route "L3 → L4" | the painted slab drops him into the water | he must stop over its far part (`to 784|dir 0`); a walker who holds Right comes down on the sixth stone's edge or in the water between | the 120 pt fall drifts 74 pt |

Measured by the bot (fixed 60 fps; the windows are suite 19's take-off sweep): see the overview table of [BATCH_19.md](../BATCH_19.md).
