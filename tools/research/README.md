# Reference research tools (passive capture + video analysis)

Batch 03 method (owner, 2026-12-16): the **owner plays** the reference game on the OPPO; Claude records
**passively** (QaPlay wait-only scripts: no tap, key or ADB input) and analyses the frames afterwards.
Never send input while the owner plays. Never record our own QA app with these tools.

Captures live **outside the repo** in `QAPLAY_DIR` (default `~/qaplay-runs`; Batch 03: `~/qaplay-runs/batch03`).
Never commit them and never put them on a cloud drive. Inventory: `docs/research/batch03_captures.md`.

| Script | Use |
|---|---|
| `recorder.py PREFIX CHUNK_S MAX_CHUNKS` | back-to-back passive chunks (`PREFIX_c01`, `_c02`, …) of `CHUNK_S` s (240 used). Each finished chunk is gzipped **on the phone**, streamed to `QAPLAY_DIR/PREFIX_cNN/frames.bin.gz`, tested and deleted on the phone. Progress: `QAPLAY_DIR/PREFIX.status`. Stop: `touch QAPLAY_DIR/PREFIX.STOP` (the running chunk finishes). Forces a 1600 × 720 landscape capture: start it with the game already in landscape. `ANDROID_SERIAL` selects the phone if several are connected. |
| `timeline.py RUN…` | coarse screen timeline per ≈ 0.5 s (map / devil transition / ad / game by background colour). Reads `.gz` directly. |
| `sh.py RUN FROM_MS TO_MS STEP_MS COLS [x,y,w,h] [zoom]` | contact sheet PNG (max 40 frames) in the current folder, time stamp on each tile. Needs the decompressed `frames.bin`. |
| `fr.py` | helpers used by `sh.py` (`open_run`, `idx`, `png`). |
| `extract.py RUN [FROM_S TO_S]` | per-frame features → `RUN.feats.jsonl` (Nib bbox, held buttons L/R/J, retry text, background share) and `RUN.maps.bin` (coarse class map). Run it in a work folder. |
| `tl.py RUN…` | stage timeline from `extract.py` output (stage = HUD progress squares, `/RETRY` = death screens). |
| `runreader.py`, `maps.py` | frame reader (mmap) and class-map helpers for `extract.py` / `tl.py`. |

Typical session:

```
export QAPLAY_DIR=~/qaplay-runs/batch03
adb devices                                   # phone over Wi-Fi: adb connect <ip>:5555
python3 -I tools/research/recorder.py L13c 240 30 &   # owner plays; 240 s chunks, ≤ 2 h
touch $QAPLAY_DIR/L13c.STOP                   # when the owner says done
gunzip -k $QAPLAY_DIR/L13c_c01/frames.bin.gz  # ≈ 3.8 GB per 240 s chunk
mkdir -p /tmp/ana && cd /tmp/ana
python3 -I ~/…/tools/research/sh.py L13c_c01 0 240000 8000 6     # overview, then zoom on events
python3 -I ~/…/tools/research/extract.py L13c_c01 && python3 -I ~/…/tools/research/tl.py L13c_c01
```

Units used in the measured notes: cap px = capture px (scale 0.35); play px ≈ our pt:
`play_x = cap_x × 2.857 − 160`, `play_y = cap_y × 2.857` (see `docs/research/batch03_l13_measured.md` §0).
Disk: 240 s ≈ 3.8 GB raw / 60–370 MB gz. Do not run Godot while a capture is recording (Godot restarts adb).

## Batch 04 additions (2026-12-18)

| Tool | Use |
|---|---|
| `slice.py SRC DST FROM_MS TO_MS [K]` | **stream** a recorder chunk's `frames.bin.gz` and write a small run `DST` with only the frames in the window (every K-th). Never gunzip a whole chunk (≈ 3.5 GB raw); then use `qaplay.py sheet`, `blobs.py`, `colseg.py` on the slice and delete it. |
| `scan.py SRC STEP_MS` | one streaming pass: an overview run `SRC_ov` (one frame per STEP) and a per-step text summary (dark-pixel count, top colours) to find stages, deaths and ads. |
| `blobs.py RUN --from --to --crop x,y,w,h [--rgb r,g,b]` | per-frame boxes of near-black (Nib) or one colour (traps on dark themes). |
| `colseg.py RUN X Y0 Y1` | per-frame terrain segments on one screen column (`RGB=r,g,b` env for the terrain colour). |
| `coltop.py RUN X1,X2 Y0 Y1` | per-frame bottom y of objects on given columns. |
| `px.py PNG x,y …` | read pixel colours from a PNG (snap or sheet). |
| `nib_motion.py RUN --from --to [--json OUT]` | Nib's walk speeds and vertical moves, classified (Batch 05). A jump whose apex is held for 3 samples can be tagged rise or cell-hop: check on the frames. |
| `rowseg.py RUN Y X0 X1 FROM TO [EVERY]` | per-frame segments of the ground colour along one screen row, with Nib's box and the lit buttons (Batch 12: a thing in the colour of the ground that moves over open air). |
| `batch04_l20/` | ad-hoc measurement scripts written for the L20 stage analyses (plank angles, square angle, row edges, terrain fits); kept for reference, not maintained. |

Owner-play session (Batch 04 L20): `python3 -I tools/research/recorder.py l20_owner 240 15` (background), owner plays,
`touch $QAPLAY_DIR/l20_owner.STOP`, then `scan.py` each chunk at 1000 ms, `qaplay.py sheet l20_owner_c01_ov --step 1000`
to map the stages, then one `slice.py` window per stage (parallel analyses are fine).
