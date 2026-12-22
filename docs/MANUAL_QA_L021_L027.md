# Checklist chơi tay: Level 021–027

Dành cho chủ dự án. Bot đã qua đủ 35 / 35 stage trên máy Mac, nhưng điều đó chỉ chứng minh stage qua được, **không** nói nó khó hay dễ. Độ khó, độ công bằng và cảm giác tay chỉ bạn đánh giá được. Ghi chú thiết kế:
[Batch 05](BATCH_05_DESIGN_GATE_REPORT.md) §8, [Batch 06](BATCH_06_DESIGN_GATE_REPORT.md) §2.

## Kết quả ngày 2026-12-21

Chủ dự án đã chơi trên OPPO (app LD2 QA). Cột "Kết quả" bên dưới ghi đúng lời nhận xét hoặc điều máy ghi lại.

- **"Đã qua"**: máy ghi đã qua stage, chủ dự án không nhận xét riêng.
- **"OK theo lời"** (026·3 đến 027·5): chủ dự án nói "Các màn còn lại có vẻ oke r"; máy không ghi lượt qua nào ở các stage này.
- 022·1–3: không có nhận xét riêng. 022·4: chủ dự án khen rồi nhờ mở thẳng 022·5, nên máy không ghi lượt qua ở 022·4.

Hai yêu cầu sửa, đã làm xong cùng ngày ([báo cáo Batch 05](BATCH_05_DESIGN_GATE_REPORT.md) §8.4):

1. **024·5:** sau khi chạm trần, Nib chỉ lái được bằng 40 % tốc độ chạy cho tới khi đáp đất. Mỗi lần nhảy chỉ sang được một bậc. Ngày 2026-12-22 chủ dự án chơi lại: "oke rồi, để 50%, 40 hơi ít". Đã đổi thành 50 %, mép trái của bậc 4 và bậc cuối lùi 16 điểm để vẫn chỉ sang được một bậc. Chơi trên bản mới: OK.
2. **Công tắc 022–024:** cùng cỡ và kiểu như 014·3 (32 × 12, nhấn xuống còn lộ một nửa). Level 025–027 không có công tắc.

## Cách chơi

- Mở stage bằng lệnh `ANDROID_SERIAL=<máy> python3 -I tools/android/qa_app.py open LEVEL [STAGE]`, ví dụ `open 24 1`. Qua một stage thì game tự sang stage sau; hết level thì bấm nút sang level kế tiếp. Nếu app LD2 QA bị tắt thì phải mở lại bằng lệnh này.
- Đây là app **LD2 QA**, save riêng. App chính và save của nó không bị đụng tới.
- Mỗi stage ghi một trong: **OK / quá dễ / quá khó / không công bằng / lỗi**, thêm số lần chết nếu nhớ.
- Khi bạn đang chơi, không chạy bot hay lệnh nào khác trên máy.

## Phần 1: bốn chỗ nên chơi trước

### Level 024: Nib tự nhảy

Level này dùng trọng lực 2350 thay vì 2596, chỉ riêng Level 024. Có vậy thì độ cao, thời gian bay và nhịp 1,00 giây mới cùng khớp bản gốc.

| Stage | Cần xem | Kết quả |
|---|---|---|
| 024·1 Heads Down | Có tự hiểu là Nib tự nhảy, nút Jump không có tác dụng? | Chủ dự án đã qua (16 lần chết ở 024·1–2) |
| 024·2 Five Higher | Đoán được độ cao cú nảy tiếp theo không? | Chủ dự án đã qua |
| 024·3 Lower, Lower | Nhịp gắt nhất batch: bấm sớm 2 khung hình là hỏng. Gắt quá không? Lúc đầu Nib nảy lên phía sau nút Restart: có vướng mắt không? | OK |
| 024·4 Every Second and a Quarter | Trần răng nhanh dần: căng hay quá sức? | Chủ dự án đã qua |
| 024·5 Twelve Cells | Dự kiến chết nhiều nhất batch (10–24 lần). Có nhận ra nút Jump dùng lại được? | OK (2026-12-22) ở mức lái 40 %, xin tăng lên 50 %: đã làm, chơi trên bản mới: OK |

**Đã chốt (2026-12-21):** giữ trọng lực riêng cho Level 024.

### Level 026: căn phòng lộn ngược

Chỉ hình ảnh căn phòng bị lật, vật lý vẫn như cũ. Các nút và thanh tiến độ không lật.

| Stage | Cần xem | Kết quả |
|---|---|---|
| 026·1 The Ceiling Has Holes | Cảm giác có giống Level 26 bản gốc? Nút có đúng chỗ? | OK |
| 026·2 The Closed Row Is Open | Có tìm ra hàng răng đóng sẽ mở khi lại gần? | OK |
| 026·3 Upstairs, Downstairs | Bốn lưỡi cưa trên bậc thang rồi tới lưỡi cưa lớn dần: có quá dồn dập? | OK theo lời (máy không ghi lượt qua) |
| 026·4 In No Hurry | 34 giây đi rất chậm: căng thẳng hay chán sau lần chết thứ năm? | OK theo lời (máy không ghi lượt qua) |
| 026·5 Stepping Stones | Có hiểu ô vuông là đường đi, và lúc nào nên chờ ô thứ hai? | OK theo lời (máy không ghi lượt qua) |

**Đã chốt (2026-12-21):** giữ cách lật hình.

### 027·4 Pits and Pillars: rung trước khi răng nhô

**Đã chốt (2026-12-21):** làm như bản gốc. Vật trong phòng rung nhẹ 0,17 giây **trước** khi răng nhô, rồi rung lần nữa ngay sau khi răng thụt.

| Cần xem | Kết quả |
|---|---|
| Có kịp nhận ra dấu hiệu rung trước khi răng nhô? | OK (2026-12-22), nhưng rung hơi mạnh, quá dễ nhận ra: giảm 3 → 1,5 điểm, chơi lại: OK |
| Cột thứ hai chỉ an toàn một nhịp: đùa hay, hay ức chế? | |

### 027·5 Left Is Right: vật trong phòng rung nhẹ

Trái và Phải đổi chỗ mỗi 1,2 giây. Dấu hiệu duy nhất là các vật trong phòng rung nhẹ (1,5 điểm, 0,15 giây; trước 2026-12-22 là 3 điểm), nút bấm đứng yên. **Đã chốt (2026-12-21):** đây không phải rung màn hình hay rung máy, nên tắt "Screen Shake" vẫn thấy.

| Cần xem | Kết quả |
|---|---|
| Rung có đủ thấy trên điện thoại, hay cần mạnh hơn / nhẹ hơn? | Hơi mạnh (2026-12-22): giảm 3 → 1,5 điểm, chơi lại: OK |
| Tắt Screen Shake trong Settings: vẫn thấy rung chứ? Nhớ bật lại sau đó. | |
| Rung suốt cả level có mỏi mắt không? | |

## Phần 2: các stage còn lại

| Stage | Ưu tiên | Cần xem | Kết quả |
|---|---|---|---|
| 021·1–5 | thấp | Bạn đã chấp nhận ngày 2026-12-20, chỉ liếc lại | OK cả level |
| 022·1 One Full Row | vừa | Sau 2–3 lần chết có hiểu dải an toàn nằm đâu và nó không giữ lâu? | OK (2026-12-22), giữ nguyên |
| 022·2 The Wrong One | **cao** | Cái lồng chỉ thoát được bằng Restart (bạn đã chọn giữ): chơi rồi còn thấy ổn? | OK theo lời (2026-12-22), giữ nguyên |
| 022·3 Mind the Gap | vừa | Có kịp đọc khe hở trên màn hình nhỏ? | OK (2026-12-22), xử lý kịp |
| 022·4 Left Is Right | **cao** | Hai chân bị đổi, rồi nút nhô lên phía sau: vui hay chỉ rối? | OK ("hay oke") |
| 022·5 Under the Plank | **cao** | 36 giây mỗi lượt, hành lang cuối chỉ dư 0,3 giây | OK |
| 023·1 Steady, Steady, Burst | vừa | Viên đạn cuối sau khoảng lặng có đáng cười? | Chủ dự án đã qua (21 lần chết ở 023·1–4) |
| 023·2 Dig It Yourself | vừa | Có hiểu chính đạn mở đường? | Chủ dự án đã qua |
| 023·3 Wrong Way Round | vừa | Khe sàn dịch chỗ: có công bằng khi chơi cảm ứng? Khẩu pháo góc trên phải nằm một phần sau nút Restart: có nhìn ra không? | Chủ dự án đã qua |
| 023·4 The Decoy | **cao** | Tên lửa nhanh dần: căng hay quá tay? | Chủ dự án đã qua |
| 023·5 Three Buttons Up | **cao** | Hai tên lửa trên đường leo | OK |
| 025·1 Mirror Image | vừa | Có tự tìm ra bậc giả? | Chủ dự án đã qua (16 lần chết ở 025·1–2) |
| 025·2 Four Towers | vừa | 34 giây: chết ở cuối có quá đắt? | Chủ dự án đã qua |
| 025·3 The Pit Below | **cao** | Cái hố luôn nằm dưới chân | OK |
| 025·4 The Door Comes to You | vừa | Có hiểu đường quay lại? | OK |
| 025·5 No Floor | **cao** | Hai lưỡi cưa, stage cuối của batch | Chủ dự án đã qua, hết Level 025 |
| 027·1 Two Sets of Teeth | vừa | Chỉ nhìn hình có bắt được nhịp? | OK theo lời (máy không ghi lượt qua) |
| 027·2 Fast, Slow | **cao** | Nhịp chạy nhanh: có dừng kịp ở mép? | OK theo lời (máy không ghi lượt qua) |
| 027·3 Every Other Floor | vừa | Ô an toàn mọc răng: đùa hay, hay không công bằng? | OK theo lời (máy không ghi lượt qua) |

## Phần 3: cảm giác chung

| Câu hỏi | Trả lời |
|---|---|
| Ngón cái với tới nút thoải mái; nhảy trong lúc giữ hướng có ăn? | |
| Bom, đạn, tên lửa có nổi rõ trên nền? | |
| Phần lớn cái chết có cảm giác do mình sai? | |
| Stage nào muốn bỏ hoặc làm lại? | |

Xong checklist này, G14 của Batch 05 và 06 vẫn là quyết định riêng của bạn.
