# Handoff · Batch 03 · office → home (2026-12-16 18:20)

Short resume card. The full state is in [BATCH_03.md](BATCH_03.md) (research status table, phone checks, Handoff
order); the rules are in [SESSION_CONTINUITY_NOTES.md](SESSION_CONTINUITY_NOTES.md) and [CLAUDE.md](../CLAUDE.md).

## Branch

`feat/world-01-batch-03`. The last commit of this checkpoint is the one that adds this file
(`git log -1 -- docs/HANDOFF_BATCH_03.md`). No merge to `main`. Author `minhpd`, no AI co-author or signature.

## Done

- Research play L11–L15 on the OPPO (owner clears; Claude cleared L11 S1). Measured notes L11, L12, L13.
- Engine for L11/L12 (saw blade, bumper, flight rule, open sides, airborne door entry, restart fixes; suite 31).
- DRAFT specs L011, L012: generated, bots clear all 10 stages, wrong routes die, full regression green.
- DRAFT spec L013: generated; bots fail until the gravity-flip engine is wired (expected, see BATCH_03).
- Gravity flip in `player/player.gd` (off by default; with it off the full regression is green, 426 PASS / 0 FAIL).
- Capture tools in `tools/research/`; capture inventory and L14/L15 stage timeline in
  [research/batch03_captures.md](research/batch03_captures.md).

## Missing

- Measured notes L14 and L15 (video recorded, all 10 stages cleared, **not analysed**).
- L13: the right half of S1–S4 (portrait capture) and S2 / S4 by play (skipped): UNKNOWN.
- L13 engine wiring (ControlRule fields, `kill_top_y`, `follow_gravity` block, flip / ceiling trigger conditions,
  fixtures, suite); specs L014, L015; phone checks L11–L13; Pencil cards; generated doc for L013–L015; Design Gate.

## Next, in order

1. Bring the captures home (no cloud): copy `~/qaplay-runs/batch03_transfer.tar` (3.39 GB) and its `.sha256` from the
   office Mac by USB disk / AirDrop / local network, unpack to `~/qaplay-runs/` (commands in
   [batch03_captures.md §6](research/batch03_captures.md)), `export QAPLAY_DIR=~/qaplay-runs/batch03`.
2. Analyse L14 (`L13b_c01` @ 160 s → `L13b_c05` @ 53 s) → `docs/research/batch03_l14_measured.md`.
3. Analyse L15 (`L13b_c05` @ 145 s → `L13b_c08` @ 101 s) → `docs/research/batch03_l15_measured.md`.
4. Finish the L13 engine until `python3 tools/qa_scope.py level 13` is green, then `python3 tools/qa_scope.py batch`.
5. Engine gaps + DRAFT specs L014, L015; generator, bots, wrong routes, feasibility probes.
6. Phone + owner (office): phone checks (BATCH_03 "Phone checks"), the L13 replay below, passive capture.
7. Generated doc sections 11–15, Pencil cards, Design Gate.

## What the owner needs to play again (reference game, phone in landscape)

- **L13 S1, S3**: one more clear each, in landscape (right half of the room).
- **L13 S2, S4**: clear by play to the door, no Skip (door position, solution, right-half traps).
- L13 questions while playing: two flips in the air, any normal jump, S5 half saws / chasing saw start / pit by the
  door, S4 flip block sides and rest position, S2 I3 / I4 shrink.
- L11 / L12 phone checks (listed in BATCH_03). L14 / L15: only after their measured notes list UNKNOWNs.

## Commands

```
git fetch && git switch feat/world-01-batch-03 && git pull --ff-only
godot --headless --path . --import                   # once on a fresh clone
python3 -I tools/setup_android_preset.py             # only for device builds
export QAPLAY_DIR=~/qaplay-runs/batch03
gunzip -k $QAPLAY_DIR/L13b_c01/frames.bin.gz         # one chunk at a time
python3 -I tools/research/sh.py L13b_c01 160000 240000 2000 6     # contact sheet (in a work folder)
python3 -I tools/research/extract.py L13b_c01 && python3 -I tools/research/tl.py L13b_c01
python3 tools/levels/build_batch01.py 11-13          # regenerate from specs
python3 tools/qa_scope.py level 13 | batch
python3 tools/levels/batch_report.py 11-12 --doc docs/BATCH_03.md --check
# recording (phone + owner): python3 -I tools/research/recorder.py L13c 240 30 ; stop: touch $QAPLAY_DIR/L13c.STOP
```

## Prompt for Claude on the home machine

> Tiếp tục Phase 4.3 Batch 03 trên branch `feat/world-01-batch-03` từ checkpoint 2026-12-16. Đọc `CLAUDE.md`,
> `docs/HANDOFF_BATCH_03.md`, `docs/SESSION_CONTINUITY_NOTES.md` và `docs/BATCH_03.md` trước. Video nghiên cứu đã
> giải nén ở `~/qaplay-runs/batch03` (`QAPLAY_DIR`). Làm bước 2–3 của Handoff: phân tích video L14 và L15 thành
> `docs/research/batch03_l14_measured.md` và `batch03_l15_measured.md` theo đúng cách làm của L13, chỉ ghi những gì
> đo được, phần không thấy ghi UNKNOWN. Không dùng Artifacts / cloud, commit bằng `minhpd`, không AI co-author,
> không merge `main`. Trả lời bằng tiếng Việt.
