# Batch 04 research captures: inventory

The video is **not** in git and never goes to a cloud drive, chat upload or shared link. It lives in
`~/qaplay-runs/batch04/` on the Mac that recorded it; move it between machines by hand (USB disk, local network).
Format and tools: [tools/research/README.md](../../tools/research/README.md) (as Batch 03:
[batch03_captures.md](batch03_captures.md) §2).

Sizes from `~/qaplay-runs/batch04` on 2026-12-18 (`.gz` = compressed frames; total includes logs, sheets, PNGs).
The temporary raw slices made for the L20 analysis (`l20x*`) were deleted after use; the 1 s overview runs
(`l20_owner_c0N_ov`) are kept.

| Run | Start | Length | gz | Content | Analysed |
|---|---|---|---|---|---|
| `l16s1_a1…a7c` (12 runs) | 12:28 | 12:28–12:41 | 20.7 MB | L16 S1 attempts (Claude) | yes, `batch04_l16_measured.md` |
| `l16s2_a1…a5b` (9) | 12:42 | 12:42–12:48 | 18.3 MB | L16 S2 | yes |
| `l16s3_a1…a18`, `l16s3_jt` (32) | 12:50 | 12:50–13:31 | 92.0 MB | L16 S3 | yes |
| `l16s4_a1…a11`, `l16s4_jt` (12) | 13:33 | 13:33–13:51 | 54.1 MB | L16 S4 | yes |
| `l16s5_a1…a9`, `l16s5_exit` (11) + `l16_part2` (1) | 13:54 | 13:54–14:07 | 32.7 + 2.1 MB | L16 S5, outro, Part 2 map | yes |
| `l17s1_a1…a3` (3) | 14:09 | 14:09–14:13 | 8.6 MB | L17 S1 | yes, `batch04_l17_measured.md` |
| `l17s2_a1…a3` (3) | 14:14 | 14:14–14:18 | 9.7 MB | L17 S2 | yes |
| `l17s3_a1…a4` (4) | 14:19 | 14:19–14:24 | 20.3 MB | L17 S3 | yes |
| `l17s4_a1…a10` (10) | 14:25 | 14:25–14:40 | 48.1 MB | L17 S4 | yes |
| `l17s5_a1…a8` (8) | 14:41 | 14:41–14:48 | 36.5 MB | L17 S5 | yes |
| `l18s1_a1…a4` (4) | 14:52 | 14:52–14:56 | 17.9 MB | L18 S1 | yes, `batch04_l18_measured.md` |
| `l18s2_a1…a5` (5) | 14:57 | 14:57–15:01 | 15.9 MB | L18 S2 | yes |
| `l18s3_a1…a16` (16, incl. replay a13–a16) | 15:02 | 15:02–15:10, 16:05–16:15 | 38.5 MB | L18 S3 (first pass + replay) | yes |
| `l18s4_a1…a14` (14) | 15:14 | 15:14–15:33 | 39.1 MB | L18 S4 | yes |
| `l18s5_a1…a14`, `l18s5_t1` (15) | 15:35 | 15:35–15:59 | 93.2 MB | L18 S5 | yes |
| `l18r_s1`, `l18r_s2` (2) | 16:05 | 16:05–16:10 | 1.4 + 7.1 MB | L18 replay S1, S2 | yes |
| `l19s1_a1…a2` (2) | 16:25 | 16:25–16:27 | 5.1 MB | L19 S1 | yes, `batch04_l19_measured.md` |
| `l19s2_a1…a12` (12) | 16:27 | 16:27–16:37 | 26.2 MB | L19 S2 | yes |
| `l19s3_a1…a8` (8) | 16:37 | 16:37–16:44 | 17.6 MB | L19 S3 | yes |
| `l19s4_a1…a6` (6) | 16:45 | 16:45–16:50 | 24.7 MB | L19 S4 | yes |
| `l19s5_a1…a6` (6) | 16:50 | 16:50–16:58 | 33.2 MB | L19 S5 | yes |
| `l20s1_a1`, `a2`, `a3`, `r1` (4 dirs) | before 17:06 | short | 3.7 MB | L20 S1 probes by Claude (2 logged; `a3`/`r1` "not ready") | yes (S1 layout, bar, fake door) |
| `l20_owner_c01` | 17:06:47 | 240 s (6069 frames) | 147.9 MB | **Owner plays** L20: S2 (+ map exit, TikTok ad), S3 start | yes, `batch04_l20_measured.md` |
| `l20_owner_c02` | 17:10:48 | 240 s (6336 frames) | 209.0 MB | S3 end, Paper.io ad, S4, S5, map, door 5 by mistake, S1 start | yes |
| `l20_owner_c03` | 17:14:50 | ≈ 28.6 s (256 frames; capture slowed), chunk stopped 17:19:42 | 4.2 MB | S1 end (door), home screen | yes |
| `snaps/` | – | – | (21.2 MB PNG) | layout and ad screenshots | – |

## Transfer bundle (2026-12-18, office Mac)

| File (in `~/qaplay-runs/transfer/`) | Size | SHA-256 | Content |
|---|---|---|---|
| `batch04_research_2026-12-18.tar` | 1 417 978 880 B (1.32 GiB) | `3e4a9b89e8cd6911b6845ee6dd78c81e25644d5bb2d500f810beaf2390891b37` | the whole `batch04/` folder (1 496 entries): every QaPlay run, the owner's L20 recording `l20_owner_c01…c03` (+ 1 s overview runs), `attempts.jsonl`, snaps, route files, status files |
| `batch04_research_2026-12-18.tar.sha256` | 98 B | – | `shasum -a 256 -c` file |

Move by USB disk or local network only (never GitHub, a cloud drive or a chat upload). Unpack with
`tar -xf batch04_research_2026-12-18.tar -C ~/qaplay-runs`. The source folder `~/qaplay-runs/batch04/` stays on the
office Mac (nothing deleted).
