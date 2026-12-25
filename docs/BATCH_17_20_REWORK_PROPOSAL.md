# Màn 046–049: đề xuất làm lại (chủ dự án đã duyệt bốn stage thử ngày 2026-12-25)

Ngày 2026-12-25. Lý do: chủ dự án đã chơi tay cả bốn màn trên OPPO và nhận xét: "Chả có yếu tố bất ngờ gì cả, quá dễ, nhất là 46, 47 quá nhàm chán."
Bốn stage thử (046·1, 047·1, 048·1, 049·2) đã làm, chủ dự án đã chơi tay hết (32 lần chết, 245 giây) và duyệt: "à vậy oke tôi duyệt 4 màn này". Các stage còn lại làm theo [BATCH_17_20_REWORK_BUILD.md](BATCH_17_20_REWORK_BUILD.md). Thiết kế cũ nằm ở [BATCH_17_DESIGN_GATE_REPORT.md](BATCH_17_DESIGN_GATE_REPORT.md).

## 1. Vì sao bốn màn này nhạt

Số liệu lượt chơi tay của chủ dự án, lấy từ app QA:

| Màn | Số lần chết | Thời gian | Thiết kế đã dự kiến |
|---|---|---|---|
| 036 (để so sánh) | 21 | 318 giây | |
| 037 (để so sánh) | 22 | 243 giây | |
| **046** cát | **4** | 73 giây | 55 đến 115 |
| **047** gió | **14** | 105 giây | 62 đến 128 |
| 048 ảo ảnh | 20 | 136 giây | 56 đến 116 |
| 049 bóng ma | 20 | 147 giây | 60 đến 120 |

Màn 048 và 049 chết nhiều ngang 036 và 037 mà vẫn không gây bất ngờ. Vậy tăng số lần chết không phải là lời giải. Có ba lỗi thiết kế:

1. **046 và 047 là bài học vật lý, không phải trò lừa.** Cát luôn lún như nhau, gió luôn đẩy như nhau, mọi thứ thấy được từ đầu. Hiểu luật xong là hết chuyện.
2. **Phòng không phản ứng với người chơi.** Ở các màn hay, mỗi stage có 6 đến 12 việc xảy ra, việc sau lật ngược đúng điều việc trước vừa dạy. Ví dụ 032·1: hố mở trước mặt, cửa giết người, cửa thứ hai cũng giết, cửa thứ ba mới thật. 046·1 chỉ có bốn bãi cát nằm yên.
3. **Không có cú lừa ở phút chót.** Đi gần tới cửa là coi như qua.

Quy trình cũng sai. Hai mươi stage được làm xong trước khi có người chơi thử một stage nào. Bot chỉ chứng minh stage qua được, không đo được vui hay chán.

## 2. Luật cho bản làm lại

- Mỗi stage có ít nhất **năm cú lật**, mỗi cú do chính hành động của người chơi gây ra.
- Ít nhất một cú lật đến **khi người chơi tin là đã thắng**.
- Chạy thẳng tới cửa phải chết trong khoảng ba giây đầu.
- Chết xong phải hiểu vì sao. Vẫn giữ luật cũ: không báo trước, không bắt học thuộc, có ít nhất hai cách qua.
- Mỗi màn có **một điều chưa ai nghĩ là có thể xảy ra**, để người chơi kể lại cho bạn bè.

## 3. Màn 046 mới: "Something Down There" (có con gì dưới cát)

Bỏ hẳn bài học cát lún. Dưới cát có một **con sâu khổng lồ**. Nó nghe tiếng chân đáp đất. Khi nó bơi, mặt cát gồ lên.

| Stage | Người chơi nghĩ | Game làm |
|---|---|---|
| 1. Mồi câu | Sa mạc trống, cửa ở ngay kia | Chạm cửa thì hai hàm răng khép lại: **cánh cửa là mồi trên lưỡi con sâu**. Lần sau, nhảy thì nó trồi lên đúng chỗ sắp đáp. Dụ nó cắn phải đá thì nó nhả cửa thật ra. Chạy tới thì cái gồ cát cõng cửa đi mất |
| 2. Đi nhờ | Lưng con sâu là cầu qua hố | Đứng yên thì nó lặn. Đi về phía đầu thì nó tăng tốc. Sát bờ bên kia, nó quay đầu trở lại |
| 3. Hai cái miệng | Đã biết cách dụ con sâu | Có con thứ hai đi theo con thứ nhất. Gọi cả hai vào một chỗ thì chúng húc nhau và nằm im một lúc. Cái đầu nằm im đó là bậc để leo, tới khi nó tỉnh |
| 4. Bị nuốt | Ba stage liền, miệng nó là chết | Nó nuốt cánh cửa trước mắt người chơi. **Cách duy nhất là nhảy vào miệng nó.** Trong bụng là một căn phòng, cửa ở đó, và cái bụng bắt đầu co lại |
| 5. Mặt đất thức dậy | Lần này sàn là đá, an toàn | **Cả cái sàn là lưng con sâu.** Căn phòng đứng dậy, nghiêng đi, cửa nằm trên đầu nó |

## 4. Màn 047 mới: "Nice Weather" (trời đẹp)

Bỏ gió và bão cát. Suốt 46 màn, mặt trời, mây và đồi chỉ là hình nền. Ở màn này **hình nền sống dậy**.

| Stage | Người chơi nghĩ | Game làm |
|---|---|---|
| 1. Trời đẹp | Mặt trời là tranh vẽ | Chạy ngang bên dưới thì **mặt trời rơi xuống** và lăn đuổi theo, đốt cháy cầu gỗ nó lăn qua. Nhảy qua được thì nó dội tường quay lại, đúng lúc người chơi tới cửa |
| 2. Trên mây | Hố quá rộng, không qua được | **Mây đứng lên được.** Đứng lâu thì mây mưa tan mất. Đám mây vừa rời đi bay theo trên đầu và đánh sét vào chỗ đứng yên. Bức tường trước cửa phải nhờ sét phá |
| 3. Hoàng hôn | Cứ đi về phía cửa | Đi sang phải thì mặt trời lặn, đi sang trái thì mọc. Cầu chỉ có ban ngày, cửa chỉ có ban đêm. Mẹo: đẩy vào tường thì thời gian vẫn trôi mà người đứng nguyên |
| 4. Đổi vai | Đất là đất, tranh là tranh | Giữa đường, hai thứ **đổi chỗ**: đồi trong nền thành đất thật và chạy như sóng, còn sàn đang đứng thành tranh vẽ |
| 5. Bắt mặt trời | Tìm cửa trong phòng | Không có cửa nào cả. **Cửa nằm trong mặt trời.** Phải gọi nó rơi, dẫn nó đi, rồi nhảy vào đúng lúc |

## 5. Màn 048: giữ "Seeing Things", đổi thứ bị làm giả

Bản cũ chỉ làm giả viên gạch và hàng gai. Bản mới làm giả **chính trò chơi**.

| Stage | Người chơi nghĩ | Game làm |
|---|---|---|
| 1. Qua màn rồi! | Vào cửa, chuyển cảnh, sang stage 2 | Đi vài bước thì cảnh tan ra: **lần qua màn đó là ảo ảnh**. Xảy ra ngay vài giây đầu nên không mất công chơi lại |
| 2. Người dưới nước | Mình là Nib ở trên bờ | **Mình là cái bóng dưới nước.** Bóng chạm gai thì chết, người trên bờ đi xuyên qua mọi thứ. Giữa đường hai bên đổi lại |
| 3. Hồ nước | Hồ luôn nói thật | Giữ stage cũ. Thêm cú cuối: mặt hồ trước cửa cũng là ảo ảnh, phải dám bước xuống |
| 4. Năm cánh cửa | Chọn đúng cửa thật | Chạm cửa nào, cửa đó thành bẫy. Cửa thật chỉ hiện sau lưng người chơi |
| 5. "The End" | Hết game, chữ kết hiện lên | **Mấy chữ đó rơi xuống phòng**, thành bậc để leo. Có chữ giết người, và cửa nằm trong một chữ cái |

## 6. Màn 049: giữ "Déjà Vu", bóng ma không còn ngoan

Bản cũ bóng ma chỉ phát lại mạng trước, đoán được. Bản mới nó **làm khác kịch bản** ở đúng chỗ người chơi tin nó.

| Stage | Người chơi nghĩ | Game làm |
|---|---|---|
| 1. Sau lưng | Nó chạy lại đường cũ rồi biến mất | Tới chỗ mình đã chết, nó không biến mất mà **quay lại đuổi mình** |
| 2. Xác đá | Tường quá cao, không leo được | **Mỗi lần chết để lại một cái xác bằng đá.** Phải chết để có bậc mà leo. Leo gần tới đỉnh thì mấy cái xác đứng dậy đi |
| 3. Đốt cầu | Nó bấm nút giúp mình | Nó bấm giúp mọi nút mình từng bấm, rồi đi thêm một bước và bấm nút xấu mình chưa chạm tới |
| 4. Thế thân | Đá rơi nhắm vào nó, mình an toàn | Nó bỏ đường cũ, chạy tới **đứng cạnh mình** |
| 5. Họp mặt | Cửa mở khi bóng ma đi hết | Bóng ma cuối cùng vào cửa trước và cửa đi theo nó. Phải dùng một bóng ma khác giữ cửa lại |

## 7. Cách làm lần này

1. **Làm thử trước bốn stage**, mỗi màn một: 046·1 mồi câu, 047·1 mặt trời rơi, 048·1 qua màn giả, 049·2 xác đá. Đưa lên OPPO.
2. Chủ dự án chơi. Màn nào vẫn nhạt thì bỏ ý tưởng đó, chưa tốn công cho bốn stage còn lại.
3. Màn nào được thì làm tiếp cho đủ năm stage, rồi mới chạy toàn bộ test và vẽ thẻ Pencil.
4. App QA ghi thêm số lần chết **theo từng stage**. Hiện nó chỉ ghi theo màn, nên không biết stage nào quá dễ.

Bốn màn hiện tại giữ nguyên trong nhánh cho tới khi có bản thay.
