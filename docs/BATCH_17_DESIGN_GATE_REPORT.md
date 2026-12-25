# Batch 17 Design Gate report: Level 046–049 (our own design) and the move of the climb to 050

Status 2026-12-25: **approved by the owner ("Oke tôi duyệt các ý tưởng này"), build started the same day.** Choices taken where the owner did not
answer a question: the designers' proposals (§4, every item marked "proposal"); 047·1 → "Tailwind", 049·2 → "Rewind"; Level 047 "Dust Devil",
Level 049 "Déjà Vu"; the world structure of a 50-level game and an ending after 050 stay open for the owner. The climb was renumbered 050 first
(spec `batch16/l050.py`, suite 57, pictures `design/review/batch10/l050`; the Pencil cards of board 84 still say 046 until the Batch 17 redraw).
Written after the reference game ended with its Level 46 (owner, 2026-12-25: "no original game for these: think of them yourself", and
"the present 046 becomes 050, the last of 50 levels"). One agent designed each level; this report gathers them. The four detailed proposals:

| Level | Theme | Proposal | Lines |
|---|---|---|---|
| 046 | sand and quicksand | [batch17_l046_design.md](research/batch17_l046_design.md) | 273 |
| 047 | wind and sandstorm | [batch17_l047_design.md](research/batch17_l047_design.md) | 351 |
| 048 | mirage (distance decides what is there) | [batch17_l048_design.md](research/batch17_l048_design.md) | 439 |
| 049 | the ghost of his last life (a tomb) | [batch17_l049_design.md](research/batch17_l049_design.md) | 311 |
| 050 | the climb "All the Way Up" (built as 046, [HANDOFF_BATCH_16.md](HANDOFF_BATCH_16.md)) | unchanged design, renumbered | – |

## Tóm tắt cho chủ dự án (tiếng Việt)

Bốn level mới của World 03 "Lost Desert", mỗi level một cơ chế riêng chưa từng có trong 001–045, không lấy từ game gốc:

| Level | Tên | Ý tưởng một câu | Cơ chế mới cần làm trong engine |
|---|---|---|---|
| 046 | Sinking Feeling | Cát lún: đứng yên là chìm (36 pt/s), đi thì chìm chậm, nhảy thì thoát; cát che hết những gì bên dưới: đáy, gai, cửa, lỗ. Hai màn đồng hồ cát: cát rút đi để lộ cửa rồi lộ gai; cát chảy từ ngăn trên xuống ngăn dưới và nhấn chìm cửa | `sand_bed` (độ sâu, tốc độ, khoá nhảy, chôn, dòng chảy, mực cát lên xuống), vòi cát `spout`, cửa đứng trên cát |
| 047 | Dust Devil | Gió: cộng thẳng vào tốc độ Nib (trên không toàn phần, dưới đất 0,4), đổi độ dài cú nhảy; gió giật theo vị trí, cột khí nâng/ấn, tường chắn gió thật; 047·4 gió đổi chiều mỗi khi Nib đứng yên 0,3 s; 047·5 bức tường cát quét qua phòng, ngược gió và che mắt 1,2 s | `wind` (vùng gió, hạt cát vẽ khi gió thổi, bóng gió sau tường), `sand_front`, bóng gai lăn theo gió |
| 048 | Seeing Things | Ảo ảnh theo khoảng cách: FAR có thật khi còn xa, biến mất khi tới gần 48 pt; NEAR chỉ hiện khi trong 96 pt; SLIDE vẽ lệch chỗ rồi trượt về đúng chỗ khi lại gần. Hồ ốc đảo phản chiếu sự thật. Hai cửa, một là ảo ảnh | `mirage` (3 loại), `mirage_pool`, móc cho validator vì độ rắn phụ thuộc vị trí |
| 049 | (chưa đặt tên level) | Bóng ma của mạng trước: sau lần chết đầu, một Nib mờ chạy lại đúng đường mạng trước; từng màn nó là thứ giết khi chạm, chạy ngược, bấm nút thay anh ở tốc độ gấp đôi, bị bẫy săn thay anh, hoặc giữ cửa đóng. Restart xoá bóng ma, chết thì không | `LifeRecorder` (ghi vị trí từng frame, tối đa 60 s), `ghost`, `hunting_slab`, cửa `shut_while` |

Mỗi màn trong 20 màn đều có: phòng với toạ độ trên lưới 48, luật đánh số, lời giải, **ít nhất hai đường ở chỗ quan trọng** (luật từ Level 44),
các đường sai và cái gì giết, kiểm tra VTC (không gì báo trước khi bẫy động), và các câu hỏi để ngỏ. Số chết dự kiến 8–40 mỗi màn, mỗi level một màn
đỉnh. Mọi con số là giá trị khởi đầu, chưa đo.

**Việc đổi 046 → 050** làm sau khi duyệt thiết kế, một lượt: spec `l046.py` → `batch16/l050.py`, 5 scene, `l046.tres`, `qa/levels`, suite 57
(`level_def(46)` → 50), cards Pencil board 84 (vẽ lại card vào khung mới, không sửa card đã duyệt), tài liệu Batch 16 và `design/review`.
Lịch sử trong git giữ nguyên.

**Cần bạn quyết:**
1. Duyệt bốn thiết kế (hoặc từng level), và các câu hỏi trong §4 bên dưới (mỗi level 5 câu).
2. Hai tên màn bị trùng với màn cũ, cần tên khác: 047·1 "Carried Away" (đã là Level 036) → đề xuất "Tailwind"; 049·2 "The Way Back" (đã là Level 030)
   → đề xuất "Rewind".
3. Tên Level 049 (đề xuất "Déjà Vu" hoặc "Second Life"); Level 047 "Dust Devil" hay "Second Wind".
4. Game chốt 50 level: dữ liệu hiện là 10 world × 20 level (World 03 = 041–060). Nếu kết thúc ở 050 thì World 03 còn 041–050 và các world sau bỏ; bản đồ
   và `data/worlds` phải sửa theo. Chưa đụng tới cho đến khi bạn nói.
5. Có cần đoạn kết riêng sau 050 không (game gốc có "To Be Continued…").
6. Thứ tự làm: đề xuất 046 → 047 → 048 → 049 → đổi số 050, mỗi level một handoff như trước, không dừng ở design gate nữa (luật từ 033).

---

## 1. What binds every level here

- Owner's rules: no tell before a trap moves (VTC); no hints or memory marks; from Level 44 nothing learnt by heart, at least two real ways at every
  important place; switches are the shared 24 × 12 nub; deterministic, the same in every life; layouts our own.
- Physics P-S2: run 244 pt/s, jump apex 60, running jump ≈ 105 pt, gaps 48 / 96 / 120 / 144 = 23 / 11 / 5 / 0 frames, steps of 48 climbable, 72 not.
  (The first brief to the agents carried the legacy numbers 78 / 120; all four proposals were corrected to P-S2 before they were finished.)
- Tiers D6–D7 (late World 03), one spike stage per level; every window ≥ 5 f, a window under 6 f only as the stage's one precise action.
- No reference: the spec's `map` lines are all our own. Proposal for the tooling: a status **OWN** beside RETAINED / ADDED in `build_batch01.py` and
  `batch_report.py` (the mapping check "every reference trap retained" has nothing to check from 046 on).
- World 03 "Lost Desert": sand, wind, mirage, tomb are the four faces of the desert; 050 is the climb out of it.

## 2. The twenty stages

| Stage | Name | Role | Tier | Deaths | What it is |
|---|---|---|---|---|---|
| 046·1 | Don't Just Stand There | introduce | D6 | 8–15 | three beds of one look: a bottom, no bottom, teeth; a sand shelf that lets a stander through; teeth over the last bed, a notch for the hopper |
| 046·2 | Go With the Flow | repeat | D6 | 10–20 | a river that turns against him 0.25 s after his first landing; a counter-river under a ceiling; the door stands on a hidden post that drops when he **walks** out |
| 046·3 | Hourglass | disguise | D6–D7 | 10–20 | the basin drains 24 pt/s: the door comes up at 3 s, the teeth at 6 s; a spout at 2.5 s; the right rim is a lie, four sand-topped blocks are the second way |
| 046·4 | Lie Low | invert | D7 | 12–25 | a sand layer is the floor of a tooth corridor and a saw broom sweeps it at 300 pt/s: the only cover is to sink through, over one of three safe landings |
| 046·5 | Hourglass, Turned | combine, spike | D7 | 15–35 | the trough drains into the chamber below, which fills 30 pt/s and lifts him; the stream buries, the door drowns at 5.6 s; a second hole is the dry way |
| 047·1 | Carried Away → **rename** | introduce | D6 | 8–16 | one steady tailwind +90: three jump lengths that are not his, the first honest lee |
| 047·2 | Hold On | repeat | D6 | 10–20 | three identical ledge edges fire three gusts: wait it out, either, must be ridden; a low way with a ball the wind rolls |
| 047·3 | Hot Air | disguise | D7 | 12–24 | columns of the same grains: one lifts, one presses down over the bait gap, one is quiet until entered and then breathes 1.5 s up / 1.0 s down |
| 047·4 | Don't Stop | invert | D7 | 12–28 | the wind turns round whenever he stands 0.3 s without Left / Right; the lee changes sides and the resting ball rolls over whoever stopped |
| 047·5 | Dust to Dust | combine, spike | D7 | 20–40 | room 1944 wide, tailwind; two sand fronts released by his place cross the room at 200 pt/s, headwind and blindness for 1.2 s; the lee of a wall is the honest shelter; an updraft to the door |
| 048·1 | Keep Your Distance | introduce | D6 | 8–15 | FAR pieces: a wall, a floor lie on his side (probed by walking), the same lie across a gap (jump long) |
| 048·2 | Look Closer | repeat | D6 | 8–18 | NEAR teeth and stones seen only from the edge; one FAR piece at the natural landing spot |
| 048·3 | Still Waters | disguise | D6 | 8–18 | the oasis pool reflects the truth of every piece; a painted slab, an unseen stone |
| 048·4 | Door to Door | invert | D7 | 12–25 | a SLIDE pit drawn 96 left of the truth; FAR teeth beside real teeth; a FAR door in plain view and a NEAR door hidden |
| 048·5 | The Far Shore | combine, spike | D7 | 20–40 | all five kinds over the water, two routes, two doors |
| 049·1 | Right Behind You | introduce | D5 | 8–15 | the ghost kills on touch, 0.5 s behind him: whoever waits where he waited dies |
| 049·2 | The Way Back → **rename** | repeat | D6 | 10–20 | the ghost replays **backwards**, from the death to the spawn: repeating the last life meets it head-on |
| 049·3 | Burnt Bridges | disguise | D6 | 10–20 | harmless ghost that presses every switch he pressed at double speed: his old lane's one-shot gates are spent before he arrives |
| 049·4 | Not You | invert | D6 | 12–25 | three ceiling slabs hunt the ghost, not him, until it is gone; he needs one lying slab as a step |
| 049·5 | Family Reunion | combine, spike | D7 | 20–40 | two ghosts (last life forwards, the one before backwards) and the door is shut while any ghost is in the room (cap 30 s) |

Two names collide with existing levels and need another: **047·1 "Carried Away"** is Level 036; **049·2 "The Way Back"** is Level 030. Proposals:
"Tailwind" and "Rewind". 049·1 is declared D5 (the only stage under D6); the designer meant it as the gentlest first contact; raise it if the owner wants.

## 3. Engine parts needed (all off by default; Level 001–045 and the climb unchanged)

| Level | New | Nearest existing piece |
|---|---|---|
| 046 | `sand_bed` (rect, cap, teeth_at, through, flow + turns, fill / drain by a clock or a trap, stream), Player hooks (depth, run scale, jump gate, death `buried`, sand mask), `spout`, `moving_exit.on_sand` (+ post), sand painter, bot words `sunk N` / `level Y` / `through`, validator SAND_STUCK | `control_rule` run scale, `Player.set_form`, `moving_exit.hop_vanish`, `saw_blade` patrol (the broom exists) |
| 047 | `wind` (rect, drift, ramp, ground_share, lift / downdraft, start ON / ZONE / FIRED, duration, turn_with, turn_on_still, breathing cycle, shadows = lees, deterministic grain painter), `Player.set_wind`, `sand_front` (speed, width, drift, blind, lee_from), `bouncing_ball.wind_push`, bot `still N` | `control_rule` thrust / pull / rising, `dark_room`, `collapse_wave`, `bouncing_ball` |
| 048 | `mirage` (kind FAR / NEAR / SLIDE, pieces, radius with hysteresis 12, offset, look TERRAIN / SLAB / TEETH, kills, door), `mirage_pool` (reflect 240 pt, 50 % alpha, kill_depth), validator hooks `static_support()` / `dynamic_reach()`, bot `shown / gone NAME` | `rungs` SIDE (`near`), `hidden_platform` APPEAR / `fake` / reveal NEVER, `fake_exit`, `view_flipped` |
| 049 | core `LifeRecorder` on Stage (feet, facing, frame, flip per physics frame, ≤ 3600 frames, keeps 1–2 lives, dropped by `forget_memory`), `ghost` (life, lag, speed, reverse, touch NONE / KILLS / SOLID, presses, hunted, end, max_time), TriggerZone accepting a pressing ghost, `ExitDoor.shut_while`, `hunting_slab`, spec route kind `"after"` (a wrong route played after a death, no Restart) | `echo_nib` (several Nibs at once: this is one Nib's past), `walker`, `collapsing_floor`, `beat_spikes` |
| all | `map` status OWN; suites 58–61; estimator tags so suite 19 lands at D6–D7 | suite 57 |

The heaviest pieces are `sand_bed` (a new ground material with its own physics on Nib) and `LifeRecorder` + `ghost` (a new core piece and the
suite-19 rule that the solution must clear again after a death: every 049 solution is written to clear with the naive-run ghost and with none).
`wind` and `mirage` are medium: both are per-frame modifiers of Nib or of a piece's solidity, like `control_rule` and `hidden_platform`.

## 4. Open questions, by level (the designers' five each; see §5 of each proposal)

**046.** (1) One honest sand look flush with the stone, depth hidden (proposal), or sand that cannot be told from stone at all. (2) Burial after 1.0 s of standing
(proposal) or 1.5 s. (3) 046·3: the right rim stays impossible (proposal) or becomes a 1 s expert route. (4) 046·5 dense enough as the spike, or a turning switch on
the right rim. (5) Desert art (sand fill, pipe mouth) in this batch, or the present kit's second colour until the World 03 art pass.

**047.** (1) Grains drawn while the wind blows and never before (proposal), or an invisible wind. (2) 047·4 turns when he stands still 0.3 s (proposal) or when he
enters a lee. (3) 047·5 keeps the blinding band 1.2 s (proposal; close to 045·3 Lights Out) or pushes only. (4) Ground share 0.4 (a still Nib slides 36–60 pt/s;
proposal) or wind only in the air. (5) Stage 1 at D6 as the gentlest, or a gust at pit D; level name Dust Devil or Second Wind.

**048.** (1) Pool reflection always sharp (proposal) or only while he stands still. (2) Vanish in one frame (proposal) or a 0.1 s fade. (3) The mirage door recedes
and never kills (proposal) or kills like 032·1. (4) 048·5 one screen (proposal) or two (`room_width` 2592). (5) Water = death (proposal) or a fall that costs time.

**049.** (1) One look for every ghost, alpha 0.45, no tint (proposal) or a tint per behaviour. (2) Standing at the spawn 0.5 s meets the ghost and kills in ·1, ·2,
·5: keep, or a harmless first 0.5 s. (3) 049·4 a slab that falls on the ghost shatters (a life can run out of slabs; proposal) or lies as a step. (4) 049·5 door
wait cap 30 s (proposal) or 20 s. (5) Confirm: Restart forgets the ghosts, a death does not, nothing is ever saved.

**Batch.** Names (§2); the world structure for a 50-level game; an ending after 050; build order.

## 5. Reviewer's notes (coordinator, not the designers)

- Overlaps to watch: 047·5 blindness vs 045·3 (flagged by its designer); 046·3 and 046·5 are both hourglasses (meant as a pair, "turned"); 048·3 and 048·5 both
  use the pool (the pool is the level's truth-teller, used twice on purpose); 049 vs 040 `echo_nib`: 040 is several Nibs now, 049 is one Nib then.
- Softlock audits are in every §4; the places the designers themselves call risky: 046 capped beds with a flow against him (validator rule proposed),
  047 a wind that could pin him (|W| ≤ 180 everywhere he can stand), 048 none (water and pits kill), 049·3 / 049·4 a life that can become unwinnable
  (ended by the pit or Restart; the owner's call whether that is acceptable).
- Memory and performance: the ghost recording is ≤ 3600 frames × a few numbers; grains and masks are per-frame drawing only where something moves
  (suite 27's rest picture rule). Both to be measured on the OPPO as always.
- The three defects found in the project check of 2026-12-25 (044·5 ball through a brick, 045·2 door traded into the wall, 046·5 → 050·5 Tile returns on
  Nib) are not touched by this proposal; the third moves with the renumbering and should be fixed before 050 is played by hand.

## 6. Next steps (after the owner's word)

1. Settle the questions of §4 and the two names; write the answers into each proposal's "Choices" section.
2. Renumber the climb to 050 (one commit: spec, scenes, data, QA, suite 57, Batch 16 docs, review pictures; Pencil cards redrawn in a new frame).
3. Build 046 → 049 in order, one batch doc and handoff each (Batch 17–20), bot on the OPPO, no stop at the design gate; the new engine pieces first,
   each with its suite, the full regression green before every level.
4. World data and map for a 50-level game, and the ending after 050, if the owner wants them.
