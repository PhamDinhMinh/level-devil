# Batch 03 research captures: inventory, stage timeline, transfer

Written 2026-12-16 18:15 at the end of the office session, so that the analysis can continue on another machine.
The video data is **not** in git (too large, and project data stays off the cloud). It is kept on the office Mac and
moved between machines by hand (USB disk, AirDrop or local network): never by a cloud drive, chat upload or shared link.

## 1. Where the data is

| Place | Path | Size | Content |
|---|---|---|---|
| Office Mac (durable) | `~/qaplay-runs/batch03/` | ≈ 5 GB (was ≈ 44 GB until 2026-12-23) | every Batch 03 capture: `frames.bin.gz` (always; the decompressed `frames.bin` copies and the L11 `.r` / `.g` intermediates were removed on 2026-12-23 on the owner's word, each copy compared byte for byte first), `meta.json`, `log.txt`, contact sheets; `_analysis/` = scratch analysis files of L11–L14 (not needed to continue) |
| Office Mac (transfer file) | `~/qaplay-runs/batch03_transfer.tar` | 3.39 GB (3 385 656 832 B) | the same folder **without** the decompressed `frames.bin` copies and the L11 decode intermediates. SHA-256 in `batch03_transfer.tar.sha256`: `41ce39b8513380ae458f3a355301fcb80a98549807c2f62337ed1ea4995a012d` |
| Phone (OPPO) | `/data/local/tmp/qp/frames.bin` | 8.7 GB | raw copy of `owner_rec2` (same T0, 15 448 frames), already pulled. Nothing on the phone is unique |
| Phone | `/sdcard/DCIM/Screenshots/Record_2026-10-14-*.mp4` | small | old screen records from October, not Batch 03 |

The session scratchpad under `/private/tmp/…` held the captures while recording; they were moved (not copied) to
`~/qaplay-runs/batch03/` because `/private/tmp` can be cleared by a reboot. Nothing was deleted.

## 2. Capture format

QaPlay passive capture (wait-only script, no input). `frames.bin` = repeated records: 8-byte big-endian timestamp
(ns, `CLOCK_MONOTONIC`) + one RGBA frame `cw × ch` (scale 0.35 of the 1600 × 720 screen, ≈ 30 fps).
`meta.json`: `t0` (ns), `cw`, `ch`, `frames`, `crop`. Run time in seconds = `(ts − t0) / 1e9`.
`L13_c01` and `L13_c02` were captured with the phone still in portrait (`cw 252 × ch 560`): only the top 252 rows
hold a picture, and only the **left 720 screen px** of the landscape game (see `batch03_l13_measured.md` §0).

## 3. Inventory (2026-12-16)

`gz` = `frames.bin.gz` size. Chunk start times are wall clock (from `L13.status` / `L13b.status`).

| Run | Start | Length | gz | Content | Analysed |
|---|---|---|---|---|---|
| `l11s1_a1..a7`, `l11s2_a1..a10`, `l11s3_a1` | 14:18–14:35 | short | 1–8 MB each | Claude's scripted L11 S1–S3 tries | yes, `batch03_l11_measured.md` |
| `owner_rec1` | 14:50 | 300 s | 127 MB | owner: L11 S3–S5, replay S1–S4 | yes, L11 |
| `owner_rec2` | 14:57 | 600 s | 502 MB | owner: L12 S1–S5 | yes, `batch03_l12_measured.md` |
| `owner_rec3` | — | — | — | empty (never recorded) | — |
| `L13_c01` | 17:04:36 | 240 s | 90 MB | L13 S1–S4 (portrait, left half only) | yes, `batch03_l13_measured.md` |
| `L13_c02` | 17:08:38 | ≈ 97 s | 47 MB | L13 S4 + rewarded ad (portrait) | yes, L13 |
| `L13b_c01` | 17:10:17 | 240 s | 366 MB | 0–160 s L13 S4 skip, **S5**, end; 160–240 s L14 S1 | yes (L13, L14) |
| `L13b_c02` | 17:14:20 | 240 s | 201 MB | **L14** S1 (end), S2, S3 | yes (`batch03_l14_measured.md` / `batch03_l15_measured.md`, 2026-12-16 home) |
| `L13b_c03` | 17:18:22 | 240 s | 61 MB | **L14** S3 | yes (`batch03_l14_measured.md` / `batch03_l15_measured.md`, 2026-12-16 home) |
| `L13b_c04` | 17:22:24 | 240 s | 167 MB | **L14** S3 (end), S4, S5 | yes (`batch03_l14_measured.md` / `batch03_l15_measured.md`, 2026-12-16 home) |
| `L13b_c05` | 17:26:26 | 240 s | 170 MB | **L14** S5 (end) → ad → map → **L15** S1, S2 | yes (`batch03_l14_measured.md` / `batch03_l15_measured.md`, 2026-12-16 home) |
| `L13b_c06` | 17:30:27 | 240 s | 175 MB | **L15** S2 (end) → ad → S3 | yes (`batch03_l14_measured.md` / `batch03_l15_measured.md`, 2026-12-16 home) |
| `L13b_c07` | 17:34:29 | 240 s | 119 MB | **L15** S3 (end), S4, S5 | yes (`batch03_l14_measured.md` / `batch03_l15_measured.md`, 2026-12-16 home) |
| `L13b_c08` | 17:38:31 | 240 s | 208 MB | **L15** S5 (end) → ad → map (from ≈ 101 s) | yes (`batch03_l14_measured.md` / `batch03_l15_measured.md`, 2026-12-16 home) |
| `L13b_c09` … `c13` | 17:42:33–18:04:28 | 5 × 240 s | ≈ 205 MB each | map screen only (owner done) | nothing to analyse |

All gameplay chunks are analysed (L14 and L15 on the home Mac, 2026-12-16, from the transfer archive; checksum OK).

## 4. Stage timeline L13 end, L14, L15 (verified on contact sheets, 2026-12-16)

Stages are counted by the HUD progress squares. "Door" = the door sprite changes to the entering state with Nib in it
(or Nib beside it, then gone) before any ad: a **clear by play**. A skip would show the rewarded ad *instead of* a door
entry (as L13 S2 / S4). All clears below were made by the **owner**. Level numbers follow the owner's play order
(L13 → L14 → L15); the map position was not read (low priority).

| Stage | From (run @ s) | Cleared (run @ s) | Wall clock | Result |
|---|---|---|---|---|
| L13 S5 | `L13b_c01` @ 44.4 | `L13b_c01` @ 102.8 | 17:11–17:12 | cleared (in `batch03_l13_measured.md`) |
| L14 S1 | `L13b_c01` @ 167.7 | `L13b_c01` @ 225.2 | 17:13:05–17:14:02 | **cleared**, door; then an interstitial ad to `L13b_c02` @ 39 |
| L14 S2 | `L13b_c02` @ 44.9 | `L13b_c02` @ 169.1 | 17:15–17:17 | **cleared**, door; ad 170–191 |
| L14 S3 | `L13b_c02` @ 195.2 | `L13b_c04` @ 46.1 | 17:17:35–17:23:10 | **cleared**, door; ad 47–86, "AD-FREE" offer |
| L14 S4 | `L13b_c04` @ 91.9 | `L13b_c04` @ 124.4 | 17:23:56–17:24:28 | **cleared**, door |
| L14 S5 | `L13b_c04` @ 128.6 | `L13b_c05` @ 51.2 | 17:24:33–17:27:17 | **cleared**, door; ad 52.8–≈ 145, map |
| L15 S1 | `L13b_c05` @ ≈ 150 | `L13b_c05` @ ≈ 178 | 17:28:56–17:29:24 | **cleared** (S2 follows with no ad) |
| L15 S2 | `L13b_c05` @ 178.6 | `L13b_c06` @ 58.5 | 17:29:25–17:31:26 | **cleared**, door (zoomed check); ad ≈ 59–175, AD-FREE, devil ≈ 189 |
| L15 S3 | `L13b_c06` @ ≈ 192 | `L13b_c07` @ ≈ 41.5 | 17:33:39–17:35:10 | **cleared** (Nib beside the door at 41.0, gone at 42.0); ad 44–56 |
| L15 S4 | `L13b_c07` @ ≈ 67 | `L13b_c07` @ 156.0 | 17:35:36–17:37:05 | **cleared**, door; ad 157–190, AD-FREE |
| L15 S5 | `L13b_c07` @ 195.0 | `L13b_c08` @ 85.1 | 17:37:44–17:39:56 | **cleared**, door; ad 87–95, devil, map @ 101 |

Coarse automatic timeline of `L13b_c01`–`c05` (retry-text detector, not hand-checked): about 50 "TAP TO RETRY"
onsets during L14 (S3 and S5 the most). L15 deaths not counted yet.

First impressions from overview sheets only (**not measured**, to be replaced by the analysis): L14 S1 long
corridor with spike strips; S2 floating blocks that move into place; S3 three horizontal corridors with a saw;
S4 an open room with a saw that grows and shrinks from the floor; S5 a staircase of blocks to a door on a pillar.
L15 S1 a tall wall with the door on its side; S2 a row of floor saws and a spiked overhang; S3 spaced blocks with
spike tops; S4 a branching "tree" maze with saws along the floor; S5 five bands with dashed (fall-through) floor
gaps and rolling balls.

## 5. Gaps that need the owner on the phone again

- **L13 S1–S4: right half never seen** (portrait capture). Layout, traps and door of the right half are UNKNOWN.
- **L13 S2 and S4: never cleared by play** (skipped with a rewarded ad): exit, solution and the traps on the way
  to the door are UNKNOWN.
- Fix before recording: put the reference game in landscape **before** starting `recorder.py` (the capture size is
  fixed at start; `recorder.py` forces 1600 × 720, the older single-run command did not).

## 6. Bringing the data home (no cloud)

On the office Mac (already done): `~/qaplay-runs/batch03_transfer.tar` + `.sha256`. Copy both to a USB disk, or
AirDrop them, or `scp` / `rsync` over the local network. Then on the home machine:

```
mkdir -p ~/qaplay-runs && cd ~/qaplay-runs
tar -xf /path/to/batch03_transfer.tar          # creates ~/qaplay-runs/batch03/
shasum -a 256 -c /path/to/batch03_transfer.tar.sha256    # run in the folder that holds the .tar
export QAPLAY_DIR=~/qaplay-runs/batch03
for c in 01 02 03 04 05 06 07 08; do gunzip -k $QAPLAY_DIR/L13b_c$c/frames.bin.gz; done   # ≈ 3.5–4 GB each
```

Decompress only the chunks you are working on (8 × ≈ 3.8 GB = 30 GB) and delete a `frames.bin` again when done
(the `.gz` stays). Only `L13b_c01`–`c08` are needed for L14/L15; the rest is there for re-checks.
Tools: [tools/research/README.md](../../tools/research/README.md).
