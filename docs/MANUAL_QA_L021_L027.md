# Checklist chơi tay: Level 021–027

Dành cho chủ dự án. Bot đã qua đủ 35 / 35 stage trên máy Mac, nhưng điều đó chỉ chứng minh stage qua được, **không** nói nó khó hay dễ. Độ khó, độ công bằng và cảm giác tay chỉ bạn đánh giá được. Ghi chú thiết kế:
[Batch 05](BATCH_05_DESIGN_GATE_REPORT.md) §8, [Batch 06](BATCH_06_DESIGN_GATE_REPORT.md) §2.

## Cách chơi

- Mở stage bằng lệnh `ANDROID_SERIAL=<máy> python3 -I tools/android/qa_app.py open LEVEL [STAGE]`, ví dụ `open 24 1`. Qua một stage thì game tự sang stage sau.
- Đây là app **LD2 QA**, save riêng. App chính và save của nó không bị đụng tới.
- Mỗi stage ghi một trong: **OK / quá dễ / quá khó / không công bằng / lỗi**, thêm số lần chết nếu nhớ.
- Khi bạn đang chơi, không chạy bot hay lệnh nào khác trên máy.

## Phần 1: bốn chỗ cần bạn quyết (chơi trước)

### Level 024: Nib tự nhảy

Level này dùng trọng lực 2350 thay vì 2596, chỉ riêng Level 024. Có vậy thì độ cao, thời gian bay và nhịp 1,00 giây mới cùng khớp bản gốc.

| Stage | Cần xem | Kết quả |
|---|---|---|
| 024·1 Heads Down | Có tự hiểu là Nib tự nhảy, nút Jump không có tác dụng? | |
| 024·2 Five Higher | Đoán được độ cao cú nảy tiếp theo không? | |
| 024·3 Lower, Lower | Nhịp gắt nhất batch: bấm sớm 2 khung hình là hỏng. Gắt quá không? | |
| 024·4 Every Second and a Quarter | Trần răng nhanh dần: căng hay quá sức? | |
| 024·5 Twelve Cells | Dự kiến chết nhiều nhất batch (10–24 lần). Có nhận ra nút Jump dùng lại được? | |

**Quyết định 1:** giữ trọng lực riêng cho Level 024? Đề xuất: **giữ**.

### Level 026: căn phòng lộn ngược

Chỉ hình ảnh căn phòng bị lật, vật lý vẫn như cũ. Các nút và thanh tiến độ không lật.

| Stage | Cần xem | Kết quả |
|---|---|---|
| 026·1 The Ceiling Has Holes | Cảm giác có giống Level 26 bản gốc? Nút có đúng chỗ? | |
| 026·2 The Closed Row Is Open | Có tìm ra hàng răng đóng sẽ mở khi lại gần? | |
| 026·3 Upstairs, Downstairs | Bốn lưỡi cưa trên bậc thang rồi tới lưỡi cưa lớn dần: có quá dồn dập? | |
| 026·4 In No Hurry | 34 giây đi rất chậm: căng thẳng hay chán sau lần chết thứ năm? | |
| 026·5 Stepping Stones | Có hiểu ô vuông là đường đi, và lúc nào nên chờ ô thứ hai? | |

**Quyết định 2:** giữ cách lật hình, không đảo trọng lực thật? Đề xuất: **giữ**.

### 027·4 Pits and Pillars: có báo trước hay không

Bản gốc rung hình **trước** khi răng nhô 0,15–0,2 giây. Bản của mình rung **cùng lúc**, theo quy tắc không để lộ bẫy trước.

| Cần xem | Kết quả |
|---|---|
| Chết vì răng có cảm giác do mình sai nhịp, hay do không thể biết trước? | |
| Cột thứ hai chỉ an toàn một nhịp: đùa hay, hay ức chế? | |

**Quyết định 3:** giữ rung cùng lúc, hay rung sớm như bản gốc? Đề xuất: **giữ**, chỉ đổi nếu bạn thấy cái chết không công bằng.

### 027·5 Left Is Right: khi người chơi tắt rung

Trái và Phải đổi chỗ mỗi 1,2 giây. Dấu hiệu duy nhất là hình rung nhẹ (2,5 điểm, 0,15 giây). Ai tắt "Screen Shake" hoặc bật "Reduced Motion" thì **không còn dấu hiệu nào**.

| Cần xem | Kết quả |
|---|---|
| Rung có đủ thấy trên điện thoại không? | |
| Vào Settings tắt Screen Shake rồi chơi lại: còn chơi được không? Nhớ bật lại sau đó. | |
| Rung suốt cả level có mỏi mắt không? | |

**Quyết định 4:** chọn một:

- **A.** Để nguyên như hiện tại.
- **B.** Thêm tiếng "tích" nhỏ đúng lúc đổi chiều. Đề xuất, vì không báo trước mà người tắt rung vẫn có dấu hiệu.
- **C.** Riêng Level 027 luôn rung, bỏ qua cài đặt. Không nên, vì đi ngược lựa chọn của người chơi.

## Phần 2: các stage còn lại

| Stage | Ưu tiên | Cần xem | Kết quả |
|---|---|---|---|
| 021·1–5 | thấp | Bạn đã chấp nhận ngày 2026-12-20, chỉ liếc lại | |
| 022·1 One Full Row | vừa | Sau 2–3 lần chết có hiểu dải an toàn nằm đâu và nó không giữ lâu? | |
| 022·2 The Wrong One | **cao** | Cái lồng chỉ thoát được bằng Restart (bạn đã chọn giữ): chơi rồi còn thấy ổn? | |
| 022·3 Mind the Gap | vừa | Có kịp đọc khe hở trên màn hình nhỏ? | |
| 022·4 Left Is Right | **cao** | Hai chân bị đổi, rồi nút nhô lên phía sau: vui hay chỉ rối? | |
| 022·5 Under the Plank | **cao** | 36 giây mỗi lượt, hành lang cuối chỉ dư 0,3 giây | |
| 023·1 Steady, Steady, Burst | vừa | Viên đạn cuối sau khoảng lặng có đáng cười? | |
| 023·2 Dig It Yourself | vừa | Có hiểu chính đạn mở đường? | |
| 023·3 Wrong Way Round | vừa | Khe sàn dịch chỗ: có công bằng khi chơi cảm ứng? | |
| 023·4 The Decoy | **cao** | Tên lửa nhanh dần: căng hay quá tay? | |
| 023·5 Three Buttons Up | **cao** | Hai tên lửa trên đường leo | |
| 025·1 Mirror Image | vừa | Có tự tìm ra bậc giả? | |
| 025·2 Four Towers | vừa | 34 giây: chết ở cuối có quá đắt? | |
| 025·3 The Pit Below | **cao** | Cái hố luôn nằm dưới chân | |
| 025·4 The Door Comes to You | vừa | Có hiểu đường quay lại? | |
| 025·5 No Floor | **cao** | Hai lưỡi cưa, stage cuối của batch | |
| 027·1 Two Sets of Teeth | vừa | Chỉ nhìn hình có bắt được nhịp? | |
| 027·2 Fast, Slow | **cao** | Nhịp chạy nhanh: có dừng kịp ở mép? | |
| 027·3 Every Other Floor | vừa | Ô an toàn mọc răng: đùa hay, hay không công bằng? | |

## Phần 3: cảm giác chung

| Câu hỏi | Trả lời |
|---|---|
| Ngón cái với tới nút thoải mái; nhảy trong lúc giữ hướng có ăn? | |
| Bom, đạn, tên lửa có nổi rõ trên nền? | |
| Phần lớn cái chết có cảm giác do mình sai? | |
| Stage nào muốn bỏ hoặc làm lại? | |

Xong checklist này, G14 của Batch 05 và 06 vẫn là quyết định riêng của bạn.
