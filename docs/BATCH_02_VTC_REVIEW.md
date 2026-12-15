# Rà soát Visual Trap Consistency – Batch 02 (Level 006–010)

Ngày 2026-12-15 · nhánh `feat/world-01-batch-02` · rà soát theo yêu cầu của chủ dự án, trước khi làm tiếp Level 007.

## 1. Kết luận ngắn

- **Lỗi chính.** Các "sọc sọc khi bắt đầu rơi hố" là lỗi có thật trong **gameplay Godot** của Level 006. Pencil không
  bị lỗi này.
  - Khi một sàn sụt (`collapsing_floor`) có `shake_time > 0`, trong 0,1–0,15 s từ lúc kích hoạt tới lúc rơi, game
    vẽ các vết nứt zigzag màu bầu trời lên mặt sàn, mỗi 24 pt một vệt, và cho sàn rung ±2 px. Đây là một cảnh báo
    trước khi sàn rơi.
  - Lỗi có ở 6 sàn: Lip của 006·1, Lip của 006·4, và Stairs1, Stairs2, Stairs4, Top của 006·5.
- **Đã sửa.** Sàn sụt vẫn chờ đúng `shake_time` như trước rồi mới rơi, nhưng trong lúc chờ nó trông y như sàn
  thường. Timing, trigger, số bẫy, độ khó, physics, camera, touch controls và layout đều không đổi.
- **Pencil.**
  - 75 Player view của 25 Stage không có sọc gợn sóng, zigzag, nét đứt, vết nứt hay ký hiệu bẫy nào.
  - Có **1 lỗi đường nối**: trần thấp của 006·2 bị một đường kẻ ngang thừa ở giữa khối. Lỗi này do tôi gây ra khi
    đồng bộ board sau lúc implement: kéo dài khối từ 96 lên 132 pt nhưng quên dời đường viền đáy. Đã sửa ở cả 4
    khung.
- **Trạng thái ẩn sau khi chết.** Level 006 về lại đúng trạng thái ẩn (kiểm trên OPPO và bằng Suite 27).

## 2. Những Stage có dấu hiệu làm lộ bẫy

| Stage | Dấu hiệu | Ở đâu | Đã sửa |
|---|---|---|---|
| 006·1 | Lip (mép gờ trước cửa) hiện vết nứt và rung 0,15 s trước khi rơi | Gameplay Godot | Có |
| 006·4 | Lip (mép gờ) hiện vết nứt và rung 0,15 s trước khi rơi | Gameplay Godot | Có |
| 006·5 | Bậc 1, 2, 4 và bậc trên cùng hiện vết nứt và rung 0,1 s trước khi rơi | Gameplay Godot | Có |
| 006·2 | Một đường kẻ ngang thừa ở giữa khối trần thấp (đường nối bất thường) | Chỉ Pencil, 4 Player view | Có |
| 007·1 – 010·5 | Không có dấu hiệu nào | Chỉ có trên Pencil (chưa implement) | Không cần |

Các mục đã kiểm và không có lỗi:
- **Level 001–005.** Cả 13 sàn sụt đều có `shake_time = 0` từ đợt R1.3, nên không có sọc.
- **Memory mark.** Đã tắt theo chính sách (`GameplayPolicy.memory_marks = false`).
- **Cửa giả, chông ẩn, khối rơi từ trần, tường di chuyển và các bẫy bổ sung của Level 006.** Lúc chưa kích hoạt,
  tất cả giống hệt địa hình thường.

## 3. Vì sao quy định cũ chưa được tuân thủ

1. **Implement Level 006.** Ở Level 001–005, quy tắc "không báo trước" được thực hiện bằng cách đặt `shake_time = 0`
   cho từng sàn sụt. Quy tắc này nằm trong dữ liệu stage, không nằm trong engine. Khi viết Level 006, tôi dùng
   `shake_time` như một khoảng trễ trước khi rơi (0,1–0,15 s, cần cho timing đã duyệt) mà không nhớ rằng component
   này vẽ vết nứt và rung trong khoảng đó. Không có gì trong engine chặn việc này.
2. **Pencil.** Khi đồng bộ board 006·2 sau implement, tôi chỉ đổi kích thước khung và thân khối trần, còn đường
   viền đáy vẫn nằm ở vị trí cũ. Không có bước kiểm tra nào trên board phát hiện loại lỗi này.

**Cách chặn tái phát:**
- Quy tắc giờ nằm trong engine. Cờ `GameplayPolicy.pre_motion_tells` mặc định tắt, nên mọi sàn sụt, ở bất kỳ level
  nào, đều chờ mà không vẽ gì.
- Có thêm regression test (mục 5).
- Có thêm mục kiểm tra trong checklist (mục 7).

## 4. Vì sao Suite 27 chưa phát hiện

Suite 27 so hình stage với "cùng các khối vẽ như địa hình thường", nhưng chỉ ở hai thời điểm: **lúc bẫy đứng yên**
(trước khi kích hoạt) và **sau khi reset**. Các vết nứt chỉ xuất hiện **giữa lúc kích hoạt và lúc rơi**, một khoảng
0,1–0,15 s mà Suite 27 chưa bao giờ chụp. Vì vậy cả hai kiểm tra cũ đều pass.

## 5. Regression test bổ sung

`test_collapsing_floor_shows_nothing_before_it_drops` (Suite 27) duyệt mọi stage đã sản xuất. Với từng sàn sụt có
thời gian chờ, nó:
- kích hoạt sàn, rồi dừng ở giữa khoảng chờ;
- kiểm tra không có vết nứt và không rung;
- kiểm tra cả stage vẫn giống hệt địa hình thường tới từng pixel;
- kiểm tra sàn vẫn còn là khối rắn ở giữa khoảng chờ và rơi đúng khi hết khoảng chờ, tức timing không đổi.

Khi có lỗi, test tự lưu ảnh so sánh.

**Đã thử test với hiệu ứng cũ (tạm bật cờ):**
- Test **fail** ở đúng 6 sàn trên, mỗi sàn lệch 380–880 pixel.
- Với bản sửa, test **pass**.

## 6. Ảnh trước / sau

Tất cả nằm trong `docs/screenshots/phase-4-2/vtc/`.

| File | Nội dung |
|---|---|
| `006_1_Lip_before_after.png` | 006·1 giữa khoảng chờ: trái là trước (có vết nứt trên Lip), phải là sau |
| `006_4_Lip_before_after.png` | 006·4, tương tự |
| `006_5_Stairs1_before_after.png`, `006_5_Top_before_after.png` | 006·5, tương tự |
| `006_5_Stairs1_before_diff.png` | Các pixel khác biệt trước khi sửa (màu hồng) |
| `oppo_006_5_stairs_before.png` | OPPO, bản ghi trước khi sửa: các bậc thang hiện sọc lúc bắt đầu sụt |
| `oppo_006_5_stairs_after.png` | OPPO, app QA, sau khi sửa: các bậc rơi thẳng, không sọc (lượt vượt stage, 0 lần chết) |
| `oppo_006_1_rest.png` … `oppo_006_5_rest.png` | OPPO, trước khi bẫy kích hoạt: sàn bẫy liền mạch với sàn thường |
| `oppo_006_1_after_death.png` | OPPO, 006·1 sau khi chết: giống hệt khung hình lúc bắt đầu |
| `pencil_006_2_ceiling_before_after.png` | Pencil 006·2: trái có đường kẻ thừa trong trần, phải đã sửa |

## 7. Kết quả rà soát toàn bộ 25 Stage

**Pencil, board 60** (75 Player view và 25 DEV overlay):
- **Kiểm bằng script trên toàn bộ node.** Không có node sọc, zigzag, nét đứt, vết nứt, viền hay biểu tượng cảnh báo
  nào trong Player view. Mọi mảnh địa hình dùng đúng một bộ màu (thân `#1FB39C`, mặt `#C8FFEA`, viền `#13897C`,
  chấm `#3FC6AF` / `#17A08C`).
- **Kiểm hình học.** Không còn đường viền nào nằm sai chỗ trong khối, và không còn dải mặt sàn nào bị vẽ đè lên khối
  khác (0 lỗi sau khi sửa 006·2).
- **Kiểm bằng mắt.** Đã xem cả 75 Player view (ảnh xuất ở tỉ lệ 0,5, xem bản đầy đủ khi nghi ngờ).
- **Tách DEV View.**
  - Chú thích của 25 khung DEV OVERLAY đổi thành "DEV VIEW (not player-facing) · …", để không còn trông như một
    khung Player view.
  - Mỗi board level có thêm dòng quy định VTC ở đầu.
- **Ghi chú.**
  - Các hố đã mở (sau khi bẫy kích hoạt) để lộ nền đồi hồng phía sau: đây là trạng thái thật sau kích hoạt.
  - Hình Nib bị kéo rộng ở 009·4 và 009·5 là dạng cơ thể thật của cơ chế Size Dome, không phải dấu hiệu bẫy.

**Gameplay Godot, Level 006 trên OPPO** (app QA, không đụng save chính):

| Câu hỏi | Kết quả |
|---|---|
| Sàn bẫy có giống sàn thường không? | Có, ở cả 5 stage (ảnh `oppo_006_*_rest.png`) |
| Đường viền có liền mạch không? | Có: Lip nối liền với gờ, lintel nối liền với trần, các lớp 006·3 ẩn trong tường |
| Texture có giống nhau không? | Có (Suite 27 so từng pixel với địa hình thường) |
| Có sọc hoặc đường nối làm lộ bẫy không? | Trước khi sửa: có sọc lúc bắt đầu sụt (6 sàn). Sau khi sửa: không |
| Sau khi chết, bẫy có trở lại trạng thái ẩn hoàn toàn không? | Có. 006·1 và 006·3 giống hệt từng pixel. 006·2 và 006·4 chỉ khác 72 px, đúng khung hoạt ảnh của Nib ở điểm hồi sinh |

## 8. Kết quả targeted tests

| Lần chạy | Kết quả |
|---|---|
| Suite 27 (5 test, gồm test mới) | 262 check, 0 lỗi |
| `--level=006` (toàn bộ suite cố định + Level 006) | 377 test, 6483 check, 0 lỗi |
| `--level=001` … `--level=005` | 0 lỗi ở cả 5 level |
| OPPO, app QA: 006·5 phát lại lộ trình | Vượt stage, 0 lần chết, không sọc khi bậc thang sụt |

## 9. Phạm vi thay đổi

- `traps/collapsing_floor.gd`: khoảng chờ trước khi rơi không vẽ gì; vết nứt và rung chỉ hiện khi cờ chính sách
  được bật.
- `core/stage/gameplay_policy.gd`: thêm cờ `pre_motion_tells`, mặc định tắt.
- `tests/suites/test_27_trap_look.gd`: thêm regression test.
- `docs/GAMEPLAY_DESIGN_RULES.md` §3 mục 12 và `docs/templates/GATE_CHECKLISTS.md`: quy định bắt buộc cho
  200 Level / 1.000 Stage.
- Pencil:
  - viền đáy của trần 006·2 (4 khung);
  - chú thích của 25 khung DEV VIEW;
  - 5 dòng quy định VTC trên 5 board level.

Không thay đổi gameplay, số lượng bẫy, trap logic, trigger, timing, độ khó, physics P-S2, camera REF, touch
controls hay layout đã duyệt.

## 10. Một điểm cần chủ dự án quyết định (đã quyết, xem §11)

Level 001–005 đã đóng băng. Ở **003·4**, các khối rơi từ trần (`falling_block`) vẫn rung ±2 px trong 0,15 s trước
khi rơi. Hiệu ứng này không có sọc hay vết nứt, nhưng theo quy định mới thì đây là một "rung báo trước". Tôi **chưa
sửa**, vì Level 001–005 phải giữ nguyên. Nếu bạn muốn, có thể áp dụng cùng cách xử lý: giữ nguyên khoảng chờ, bỏ
rung.

**Đã quyết (2026-12-15):** chủ dự án đồng ý bỏ rung của K1 và K2 ở 003·4. Khoảng chờ 0,15 s, trigger, tốc độ rơi,
collision và layout giữ nguyên.

## 11. Rà soát toàn bộ Trap Engine (vòng 2)

Phạm vi: mọi script trong `traps/` và `core/traps/`, cả trạng thái IDLE, khoảng chờ giữa TRIGGERED và lúc bẫy
thực sự chuyển động, và RESET.

| Bẫy | Tín hiệu báo trước cũ | Đang dùng trong stage đã sản xuất? | Sau khi sửa |
|---|---|---|---|
| `collapsing_floor` | Vết nứt zigzag + rung ±2 px trong `shake_time` | Có: 6 sàn ở L006 (đã sửa ở vòng 1) | Chờ đúng `shake_time`, không vẽ gì |
| `falling_block` | Rung ±2 px trong `shake_time` | **Có: 003·4 K1, K2 (0,15 s)** | Chờ đúng 0,15 s rồi rơi, không rung |
| `nervous_floor` | Rung trong `wobble_time` | Không | Chờ, không rung |
| `hidden_platform` | Rung; chế độ VANISH nhấp nháy | Không (thời gian chờ = 0) | Chờ đủ thời gian, không rung, không nháy |
| `disappearing_platform` | Nhấp nháy độ trong suốt | Không | Chờ đủ thời gian, không đổi alpha |
| `moving_block` (bước `shake`) | Rung | Không | Chờ, không rung |
| `sliding_hazard` (`twitch`) | Giật nhẹ trước khi trượt | Không | Chờ, không giật |
| Âm thanh `trap` / `creak` và biểu cảm ngạc nhiên của Nib | Phát ngay lúc trigger, trước khi bẫy chuyển động | Có, ở mọi bẫy có khoảng chờ | Phát đúng lúc bẫy chuyển động |
| Dấu vết sau khi chết (memory marks) | — | Đã tắt từ trước | Không đổi |

Giữ nguyên vì là cơ chế gameplay của bản gốc, không phải tín hiệu báo trước: lò xo, gai lộ thiên, khối đá
di chuyển lộ thiên, cửa, và chính chuyển động của bẫy khi nó thật sự xảy ra.

**Cách áp dụng ở cấp engine** (`core/traps/trap_base.gd`):
- `GameplayPolicy.pre_motion_tells` (mặc định tắt) thay cho cờ cũ `pre_drop_tells`;
- `_wobble_or_wait(tween, node, time)`: khi cờ tắt chỉ là khoảng chờ cùng độ dài, khi bật mới rung;
- `_announce_before` / `_announce_after`: khi cờ tắt, âm báo và biểu cảm Nib được dời tới lúc chuyển động;
- `pre_motion_time()`: mỗi loại bẫy khai báo khoảng chờ của mình để test dùng chung kiểm tra.

Thời gian không đổi: mỗi khoảng chờ được thay bằng `tween_interval` có cùng độ dài, nên thời điểm bẫy chuyển động
giữ nguyên.

**Regression test dùng chung** (`tests/suites/test_27_trap_look.gd`):
- `test_hidden_traps_show_and_play_nothing_while_they_wait`: duyệt mọi stage đã sản xuất, kích hoạt riêng từng
  bẫy có khoảng chờ (`trigger_delay` + `pre_motion_time()` ≥ 0,05 s). Ở giữa mỗi phần của khoảng chờ, test kiểm
  tra rằng hình ảnh (vị trí, hiển thị, modulate, vết nứt), collision, hazard và âm thanh không đổi, và ảnh chụp
  khác 0 pixel. Hiện test bao phủ 23 bẫy và yêu cầu ít nhất 10.
- `test_every_trap_kind_waits_without_tells_and_keeps_its_timing`: một fixture cho mỗi loại bẫy có khoảng chờ
  (CF, FB, NF, HV, HM, DP, MB, SH). Khi cờ tắt: không đổi gì giữa khoảng chờ, im lặng, collision đứng yên, và sau
  khoảng chờ thì bẫy hành động và âm thanh phát. Khi bật cờ: test thấy được tín hiệu, chứng tỏ test đủ nhạy.
- Kiểm chứng ngược: bật tạm `pre_motion_tells` thì test quét báo lỗi đúng 8 bẫy: 003·4 K1, K2; 006·1 Lip;
  006·4 Lip; 006·5 Stairs1, Stairs2, Stairs4, Top.

Một loại bẫy mới có khoảng chờ phải khai báo `pre_motion_time()` và thêm một fixture vào `_kind_fixtures()`.

**Targeted tests (vòng 2):**

| Lần chạy | Kết quả |
|---|---|
| Suite 27, 30, 24 | 48 test, 661 check, 0 lỗi |
| `--level=003` | 348 pass, 0 lỗi |
| `--level=006` | 354 pass, 0 lỗi |
| `--level=001`, `002`, `004`, `005` | 0 lỗi ở cả 4 level |
| Validator | 6 level, 30 stage, 0 lỗi, 0 cảnh báo |

Theo yêu cầu, vòng này không chạy full real-time hay soak.
