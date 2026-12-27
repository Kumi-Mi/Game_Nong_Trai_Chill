# Nông Trại Chill · Rà soát v0.3 trước khi làm bản thử

> **Biên bản lịch sử.** Chủ dự án đã duyệt A, B, C và chọn Godot. Xem [luật hợp nhất v1.0](GDD.md) và [danh sách kiểm tra hiện hành](P0.md). Các câu “cần duyệt” phía dưới mô tả thời điểm rà soát.

**Kết luận đề xuất** — Giữ ý tưởng nông trại điều tiết nước. Chỉ nên bắt đầu P0 sau khi thống nhất ba quyết định ở mục 1. Chưa cần chốt số xu của mọi vật phẩm hay thiết kế máy chủ. Đây là biên bản rà soát, chưa thay thế luật đang duyệt trong [PLAN.md](PLAN.md).

## 1. Ba quyết định cần chủ dự án chốt

| Câu hỏi | Phương án mình khuyên chọn | Đánh đổi |
|---|---|---|
| **A. Bản đầu cần chứng minh điều gì?** | Hai ngày cố định, ngày 1 êm và ngày 2 mưa. Cho thu, bán, gieo, tưới, câu, ngủ, chỉnh cống, lưu và tải. Kết thúc bằng bảng kết quả sáng ngày 3. Có hai tình huống thử riêng. | Chưa kiểm chứng được độ cuốn hút cả năm. Nếu làm đủ bốn mùa ngay, rất khó biết người chơi chán vì vòng chơi hay vì cân bằng mùa. |
| **B. Ai quyết định cống khi tắt game giữa ngày mưa?** | Giữ mặc định an toàn của v0.3. Nếu chưa chốt và có cây ở bãi chịu ảnh hưởng sẽ chín trong lúc nghỉ, xả cho toàn ngày **trước** khi tính sản lượng. Hiện cảnh báo lúc thoát và lý do khi trở lại. | Người chơi có thể mất cơ hội câu ruộng hôm đó. Nếu ưu tiên giữ quyền quyết định, phải treo kết quả thu hoạch của các cây liên quan đến khi chọn cống. Cách này thêm trạng thái lưu và có thể chặn bán ngay khi quay lại. |
| **C. “Chill” có cho phép ngủ ngay để kiếm tiền nhanh?** | Cho ngủ sớm, bán tự do và chơi tiếp sau khi hoàn thành bến. Giữ mốc 4 giờ nghỉ được 1 lần lớn, tối đa 8 giờ mỗi ngày game. Không ép đợi, không phạt nghỉ lâu, không thu phí duy trì. | Chấp nhận có người giàu sớm. Đo xem họ còn muốn thử bố trí vườn, nhắm loài cá, mở bến hay chỉ lặp ngủ. Chỉ chỉnh giá sau khi có số liệu theo phút chơi thực. |

Các lựa chọn đã có từ chủ dự án tiếp tục giữ nguyên gồm Windows trước, Android cân nhắc sau, chibi pixel 2D nhìn từ trên xuống, màu dịu, cây và vật nuôi lớn khi tắt game, một người làm và 0 đồng phát sinh cho bản offline. Godot Standard với GDScript vẫn là đề xuất kỹ thuật. Không cần chọn lại engine để giải quyết các mâu thuẫn gameplay.

## 2. Những chỗ khiến P0 có thể cho kết quả sai

| Tham chiếu v0.3 | Rủi ro cụ thể | Cách thống nhất đề xuất |
|---|---|---|
| PLAN §2 và §3 | Bảng đồng hồ viết tăng trưởng rồi chăm. Phần đất viết chăm trước rồi tăng. Cây vừa chín có thể bỏ qua lần phạt cuối. | Chốt nước, xét chăm, cộng tăng trưởng, khóa sản lượng, sau cùng mới đổi ngày. Dùng cùng trình tự khi tính cây chín lúc nghỉ. |
| PLAN §1, §3 và thế giới §3.2 | Hướng dẫn nói cây chín khi nghỉ thì thu rồi đón cá. Nếu nghỉ ngay trong ngày mưa, cống có thể đã tự xả. | Tách nghỉ **trước ngày mưa** với nghỉ **trong ngày mưa**. Cây đã chín từ trước không kích hoạt xả. Xem hai ca đối chiếu ở mục 4. |
| PLAN §1, §4 và bài thử phần 2 | Hai ô bắp cải đánh đổi 22 xu để lấy tối đa 10. P0 chưa có phù sa, sổ cá hay đơn bến. Xả là lựa chọn hợp lý trong cảnh đầu. | Không lấy tỉ lệ chọn giữ nước làm tiêu chí duy nhất. So các tình huống có mục tiêu khác nhau. Hiện thiệt hại bằng số rau, tách thưởng chắc chắn và thưởng có điều kiện. |
| PLAN §1, §6 và bài thử phần 3 | Hai ngày đủ giờ dài 24 phút, mục tiêu buổi đầu 10–15 phút. Kết thúc đêm ngày 2 thì có thể chưa thấy rau thành tiền. | 10–15 phút là đường chơi có ngủ sớm. Ở sáng ngày 3 chỉ xem kết quả và giá trị hàng chưa bán. Không tự cộng tiền rau. Chốt bản lưu để có thể tiếp tục ở P1. |
| PLAN §1 và thế giới §3.1 | Có bảng cạnh giường và yêu cầu vào nhà, trong khi P0 chưa có nội thất. Quà một túi giống cũng chưa rõ số lượng. | Ngủ và xem lịch tại cửa nhà. P0 dùng lời nhắc miễn phí. Dời yêu cầu đổi rau và cá lấy quà sang P1b để tránh lẫn với đóng góp sửa quầy. Giữ hai hạt ban đầu. |
| PLAN §2 và công cụ §4 | Giờ máy lùi, đóng đột ngột, ngủ máy hoặc tải lại liên tiếp có thể cộng trùng hay làm mất thời gian. | Dùng quy tắc lưu ở mục 3. Thử bằng mốc giờ giả trong bản kiểm thử. Không chỉnh giờ Windows của người chơi. |
| PLAN §4 và mỹ thuật §4.2 | Hai loài cá cùng giá, P0 chưa có sổ, nên chưa có động lực nhắm loài. Thời điểm áp dụng trọng số và xử lý bỏ câu chưa rõ. | P0 chỉ thử nhịp nhìn phao, hai loài và điểm câu. Lần đầu hỗ trợ tại cầu tre, không có thưởng ruộng. Đánh giá nhắm loài sau khi có sổ ở P1a. |
| PLAN §6 và sơ đồ HTML | Sơ đồ minh họa bản đã mở cầu, có cả ao và chuồng trong vùng nét đứt. Dễ dựng thừa ngay P0. | P0 chỉ có cửa nhà, sạp, cầu tre, sáu ô, một cống hai hướng và mương. Không Cầu Lau, bãi đông, quái, ao nuôi, bèo hay phù sa. |

### Đối chiếu quan trọng nhất cho cơn mưa

So cùng số cá bắt được ở cầu và ruộng, không tính 8 xu giá bán cá hai lần. Cả hai cách đều bán được cá. Khác biệt là tối đa 5 xu × 2 lượt bắt thành công **tại ruộng**. Mỗi bắp cải giá chuẩn 11 xu.

| Tình huống riêng | Giữ so với xả | Điều cần quan sát |
|---|---:|---|
| Hai ô bắp cải chưa chín, không định gieo thêm, bắt được hai cá | 10 − 22 = **−12 xu** | Người ưu tiên thu nhập hiểu vì sao xả. |
| Bãi đã thu hết, hôm nay chỉ muốn câu hai cá rồi nghỉ, không định gieo | 10 − 0 = **+10 xu** | Có tìm được chỗ câu sau khi giữ không? Nếu chỉ kéo cần ở cầu thì thưởng là 0. |
| Bãi trống, định gieo ngay ba ô cà rốt đúng mùa, có vốn và chăm đủ | 10 − 30 = **−20 xu** | Bãi trống vẫn có giá trị. Ba ô cho lãi 3 × (3 × 6 − 8) vào lần thu sau. |

Dòng cuối là lãi tương lai quy đổi theo giá chuẩn, không phải tiền đã có trong túi khi P0 kết thúc. Trong cảnh xuất phát nếu còn một ô trống muốn gieo, lợi thế của xả tăng thêm 10 xu. Hai kết quả +16 và −14 trong tài liệu thử cũ gồm 6 xu phù sa **chỉ có từ P1a**. Không dùng các số này để nghiệm thu P0.

**Điểm yếu còn lại** — Người tối ưu có thể xả và gieo kín đất mỗi ngày mưa. Họ cũng có thể không coi 10 xu là lý do đủ để đổi cách chơi. Nếu họ hiểu luật nhưng không có hứng thử, so lại cùng hai cảnh với một phần phù sa ở bản thử kế tiếp trước khi mở rộng mùa. Không tăng ngẫu nhiên thưởng tiền để đạt tỉ lệ chọn 50/50.

## 3. Các mặc định kỹ thuật có thể chốt cùng lúc

### Một đường chơi rõ ràng

- Bắt đầu 06 giờ ngày 1 Xuân với 40 xu, 2 hạt cà rốt, cuốc, bình một ô và cần tre. Bờ cao có 1 ô chín cho 3 cà rốt, 2 ô trống. Bãi thấp có 2 ô bắp cải đã tưới, tiến độ 0/2 và 1 ô trống. P0 chỉ báo ngày mai mưa ở ngày 1. Không bịa thời tiết ngày 3–4.
- Di chuyển bốn hướng bằng WASD hoặc phím mũi tên. Phím E tương tác đối tượng gần phía trước đã được tô viền. Phím 1–3 chọn dụng cụ, Space dùng hoặc giật cần, Tab mở túi, Esc hủy hoặc tạm dừng. Trên đất trống dùng cuốc một lần, chọn hạt để gieo. Sau thu hoạch giữ luống đã xới. Không trừ hạt nếu thao tác không hợp lệ. Các phím là mặc định đề xuất.
- Túi P0 cộng dồn theo loại, chưa giới hạn ô. Dì Mận mở suốt giờ chơi, bán hạt cà rốt 8 và bắp cải 14, mua củ 6, bắp cải 11 và cá 8. Công cụ không bán được, nước và mồi thường miễn phí. Bán mới nhận tiền. Nếu gieo lại cùng ngày, cây mới bắt đầu ở 0, không kế thừa chăm sóc hay giờ nghỉ của cây cũ. Mưa vẫn làm ẩm đất không bị ngập.
- P0 thử chờ phao 2–5 giây, cửa sổ giật 1,5 giây hoặc giữ nút hỗ trợ. Đây là thông số thử cảm giác, không mặc định một lượt bắt đủ 20 giây như mô hình kinh tế. Thử cả khi tắt tiếng. P0 cho hai loài cơ hội bằng nhau, để trọng số mùa và giờ sang P1a. Chốt điểm câu và điều kiện khi thả, chỉ ghi cá và tiền thưởng khi bắt thành công. Rời câu không tính thưởng. Mốc 22 giờ không nhận hành động mới. Cho giải quyết lượt phao đang chạy tới khi hết cửa sổ, không treo ngày vì chờ bấm.
- Mở túi, sổ, cửa hàng, xem cống, mất tiêu điểm hoặc vào menu tạm dừng thì dừng cả lịch và phao. P0 chỉ tính nghỉ thật khi thế giới đã đóng. Vào menu chính đóng thế giới, mở lại tính nghỉ. Máy ngủ rồi tiếp tục cùng phiên thì coi là tạm dừng, không bù giờ lần hai.

### Giao điểm của hai đồng hồ

1. **Khi ngủ hoặc hết ngày.** Chốt cống còn bỏ ngỏ bằng xả. Với cây chưa chín, xét chăm của ngày cũ đúng một lần trước khi cộng 1 đơn vị lớn. Khóa sản lượng cây vừa chín. Kết chuyển thưởng qua ngày nếu có. Sau đó mới đổi ngày, mùa, giá và thời tiết. Đặt lại nước, cờ chăm theo ngày, lượt thưởng và trần giờ nghỉ của ngày mới. Không xóa số giờ lẻ của cây chưa chín.
2. **Khi tắt rồi mở.** Lấy phần thời gian vắng hợp lệ trong số giờ còn lại của trần 8 giờ dùng chung cho ngày. Phần vượt trần bỏ đi. Mỗi sinh vật đã hiện diện chỉ nhận khoảng đó một lần, giữ giờ lẻ riêng dưới 4 giờ. Mỗi 4 giờ cho 1 lần lớn. Vật mới không nhận ngược giờ. Đã chín hoặc có sản phẩm chờ thu thì dừng, không truyền phần dư sang lứa mới.
3. **Nếu mưa khi mở lại.** Tính trước cây nào sẽ chín. Chỉ tự xả khi cống còn mở lựa chọn và ít nhất một cây chưa chín trên bãi có thể ngập sẽ chín trong khoảng nghỉ. Cây bờ cao không kích hoạt xả. Không đổi lựa chọn đã chốt. Xét chăm cho cây sắp chín theo trạng thái đã chốt, rồi khóa sản lượng. Nếu cây chỉ lớn dở, còn cơ hội chăm đến khi ngủ. Chưa ngủ thì không đổi ngày, giá, phù sa, số lượt thưởng hay trạng thái thông cầu.
4. **Lưu an toàn.** Một bản chính, một bản trước và bản thử riêng. Lưu thế giới, giờ, trần, từng cây, tiền, túi, lựa chọn cống và suất thưởng trong cùng lần ghi. Ghi sau hành động thay đổi tài sản hoặc cống, khi qua ngày, thoát, định kỳ và ngay sau khi xử lý giờ vắng. Nếu ghi lỗi thì không báo thành công, không áp lại khoản vừa tính. Thoát giữa lúc thả phao hủy lượt chưa xong. Bản thử không ghi đè bản chính.
5. **Ngoại lệ.** Sau mất điện chỉ phục hồi mốc hợp lệ gần nhất, coi thời gian từ mốc đó là vắng mặt, chấp nhận sai số tối đa theo khoảng lưu tự động khi ghi bình thường. UTC lùi thì không cộng phần âm, không lùi mốc đã xử lý. Hiện thông báo nếu giờ bất thường. Không chống chỉnh giờ bằng máy chủ. Khi bản lưu cũ cần nâng phiên bản, luôn giữ bản gốc trước khi chuyển đổi.

## 4. Bộ nghiệm thu P0 trước khi chuyển sang P1

Mỗi hàng dùng bản lưu riêng khôi phục được, đồng hồ thử có thể tiến nhanh trong bản kiểm tra. Không buộc chờ 4 giờ thật.

| Mã | Thử | Kết quả phải thấy |
|---|---|---|
| 01 | Thu ô chín đầu, bán hết, mua một hạt bắp cải, tải lại | 40 + 18 − 14 = **44 xu**, 2 hạt cà rốt, 1 hạt bắp cải. Ô đã thu trống. Bấm thu lần hai không có đồ. |
| 02 | Bán từ túi trống, gieo lên cây, mua thiếu tiền, hủy mua | Không đổi tiền hoặc túi. Từ 0 xu có thể bắt và bán một cá đủ mua một hạt cà rốt. |
| 03 | Ngủ ngày 1, xả ngày 2 rồi ngủ | Hai ô bắp cải 1/2 vào sáng mưa, chín cho **4 sản phẩm** vào sáng 3. Giá trị 44 xu là hàng trên đất. |
| 04 | Cùng điểm xuất phát, giữ nước, câu ruộng thành công 3 lần, không bán | Có 3 cá, thêm **10 xu**, không cộng tiền bán. Hai ô cho **2 bắp cải** vào sáng 3. Không phạt lặp hay cho đổi lại sang xả. |
| 05 | Thoát 8 giờ từ ngày 1 khi bắp cải đủ ẩm, mở rồi ngủ | Cả hai đã chín ngày 1. Sáng ngày 2 vẫn chọn giữ, không hụt sản lượng. |
| 06 | Ngủ tới sáng mưa, chưa chốt, thoát 4 giờ khi bắp cải 1/2 | Tự xả, 4 bắp cải đã chín, vẫn ngày 2. Báo lý do khóa cống. Nếu chỉ thoát 2 giờ và không có giờ lẻ thì vẫn được chọn. |
| 07 | Giữ, bắt 1 cá ruộng, thoát 4 giờ, mở lại rồi bắt thêm hai cá ở ruộng | Không tự xả. Chỉ thêm 5 xu cho lần đầu sau khi mở. Tổng thưởng ngày là 10. Đã chín khi nghỉ thì không tính phạt lần nữa khi ngủ. |
| 08 | Thoát 2 giờ, gieo cây mới rồi thoát 2 giờ. Thử lại với 9 giờ và tải liên tiếp | Cây cũ nhận đủ 4 giờ, cây mới 2 giờ. Không nhận quá 8 giờ chung trong ngày. Không cộng lần hai khi không phát sinh khoảng nghỉ mới. |
| 09 | Tạm dừng khi chờ phao, đổi giờ giả về trước, chạm mốc 22 giờ giữa lượt | Không trôi phao khi dừng, không tăng trưởng âm. Qua đúng một ngày sau khi lượt kết thúc. |
| 10 | Làm hỏng bản chính trên bản thử, rồi phục hồi. Mở lại từ bảng kết quả P0 | Trở về một trạng thái nhất quán, không trộn tiền và túi từ hai lần lưu. Bảng kết thúc không tự chạy ngày 3, không mất bản lưu hay tự chơi lại. |

**Điều kiện qua P0.** Mười ca đúng, chạy bản Windows khi ngắt mạng, không cần tài khoản, không cần phần mềm AI đang chạy. Tự chơi ít nhất hai lượt từ cùng trạng thái. Một lượt tập trung giữ rau, một lượt muốn câu thêm. Người chơi cần tự lý giải được mất gì khi chốt cống, tìm được cá sau khi giữ và bán món đầu trong khoảng 3 phút nếu chọn đi bán. Không biến các mốc phút thành điều kiện thua. Nếu chỉ có một người tự thử, ghi rõ chưa đánh giá được mức dễ hiểu với người mới.

## 5. Các mâu thuẫn cần xử lý đúng giai đoạn

| Khi nào | Phát hiện và đề xuất |
|---|---|
| P1a · nghề | Hai loại cây sẵn có có thể mở nghề vườn mà người chơi chưa gieo gì. Giữ cách tính này để các bảng tài chính còn đối chiếu được. Gọi là mốc làm quen. Nếu muốn đo sự thành thạo, cần chạy lại mô hình khi yêu cầu tự gieo. |
| P1a · dự báo | Ngày 6–7 phải xem được đầu mùa sau. Sinh sẵn lịch tiếp theo trước khi hiển thị. Không đổi khi tải. Thưởng đúng mùa theo ngày gieo, xử lý chăm theo ngày đang chơi, bán theo ngày bán. Giá tính từ giá gốc, không nhân nối tiếp mức ±15%. |
| P1a · nhịp câu | Mô hình lấy 20 giây mỗi cá nhưng chưa đo thời gian từ lúc thả đến lúc có thể thả lại. Nếu thực tế chỉ 5 giây, giá 8 xu tạo **96 xu/phút**, gấp 2,4 lần giả định 40 xu/phút của cà rốt. Đo cả thao tác, câu hụt, đi bán, gieo và ngủ. Giữ nhịp phao vui trước khi sửa giá. |
| P1b · thứ tự công trình | PLAN gắn màu bạt và trưng bày với quầy. Tài liệu nghề lại mở sau một việc bất kỳ. Làm quầy trước, mở các quyền này đúng lúc xong quầy. Mái và biển sau đó tùy thứ tự. Chỉ chạy cảnh mừng một lần khi đủ cả ba. Giai đoạn chỉ có quầy dùng một lời cảm ơn. |
| P1b · bèo và mồi | Bèo chiếm ô ngày không mưa, trước lần thả đầu, chỉ đảm bảo cá ở cầu tre. Nếu cho cá rồi ngủ liền, chi phí mất ô có thể bằng 0. Thử giữ nguyên để quan sát trước. Nếu mua mồi 4 xu thì trừ đúng một lần khi bắt thành công, cấm cộng thêm mồi rơi hoặc bèo. |
| P1b · sức mua | Không tính tiền mặt chưa bán, giá bán đồ góp hay cả trứng lẫn phân trong cùng lượt. Giá trị lợi ích do đất bồi thêm là 0 nếu đã có +1. Không đưa dịch vụ thuê chăm vào trước khi thử thao tác chăm miễn phí đủ nhanh. |
| P2 · sửa cầu | “Một nghề là đủ để nhận việc” không đồng nghĩa với “chỉ một nghề, không đánh cũng qua được”. Đường góp v0.3 cần cả rau lẫn cá. Nếu muốn người chuyên một nghề đi hòa bình, cho chọn **16 cà rốt hoặc 12 cá thường hoặc 12 rau + 3 cá**, trả 450 xu. Hai phương án thuần nghề cùng trị giá chuẩn 96 xu, sát đường đánh 540 xu. Không cho góp trùng hoặc trả tiền lại khi cầu đang sửa. |
| P2 · phần thưởng ải | Chưa rõ có thể đánh lại lấy vật tư vô hạn hay không. Thử một lần nhận vật tư mỗi ngày game, nhận chốt cầu chắc chắn một lần cho cả thế giới, quái chỉ ở nhánh tự chọn. Nếu chỉ có một lần dọn ải, không cần tạo hệ hồi sinh. |
| P2 · bãi mới | Sau khi thông cầu, chốt một hướng chung tại cống. Chỉ cần bảo vệ bãi muốn gieo, không bắt xả toàn bộ nếu có thể dẫn sang bãi kia. Dẫn đông không tạo phù sa mang về. Giới hạn hai lượt thưởng cho cả ngày, không chia theo bãi. Chỉ cho mở sáng kế sau khi trả đủ. |
| P2–P3 · vật phẩm | Tài liệu ao chỉ nhận cá câu nhưng vùng lặn hứa có cá giống. Dùng cá thường từ cả hai nguồn làm đầu vào. Chỉ bắt bằng cần tính mốc nghề câu. Cá lớn không quay lại ao. Phân và phù sa không chồng. Mồi và hạt tốt là vật tư dùng một lần, không cho bán lại. |
| P3 · lặn | 40 giây thời gian thực khi điều khiển tương đương khoảng 53 phút game. Báo thời gian còn lại nếu xuống gần 22 giờ. Mở menu dừng cả hơi và lịch trong chế độ đơn. Thoát giữa chuyến chỉ giữ món đã ghi nhận, không nhân kỷ vật. |
| P4 · online | Chơi đơn tạm dừng khi mở túi, LAN thì thế giới chủ vẫn chạy. Bây giờ chỉ tách hành động khỏi giao diện, giữ mã ô và vật phẩm ổn định và phiên bản lưu. Hoãn tài khoản, danh sách bạn, quyền chi tiêu, kết nối qua Internet và đồng bộ giờ cho đến sau bản offline. |

### Những phép tính đã kiểm lại

- Đếm các lịch hợp lệ theo điều kiện trong PLAN §3 cho kết quả **8** lịch Xuân mở đầu, **6** Hạ, **54** Thu, **6** Đông. Không áp hai ngày mở đầu cố định cho mọi mùa Xuân sau đó.
- Tính độc lập 28 ngày ở giá chuẩn theo [kịch bản kinh tế §2.3](TIEN-TRINH-VA-KINH-TE.md). Ba số dư **1.362 / 2.174 / 2.138 xu** khớp. Lượt kết hợp trả cầu ngày 13 và thông ngày 14. Nếu đặt mọi giá rau ở −15% hoặc +15%, số dư là **1.341 / 2.929 xu**. Năm hai kịch bản kết hợp trước chi tùy chọn là **5.912 xu**.
- Giới hạn của phép so sánh là cả ba lượt đều bán rau hướng dẫn, đều đi đường đánh quái, chăm đủ, xả khi mưa và bỏ qua sản phẩm từ ao và gà. “Chỉ câu” ở đây có nghĩa là không gieo thêm. Ba lượt không dùng cùng số phút. Khoản dư gần nhau không chứng minh cân bằng nghề, sức hấp dẫn của cống hay hiệu quả đầu tư ao.
- Tổng 35–55 giờ P0 là ước lượng trước khi có cảnh mẫu. Chưa chứng minh thời lượng 10–20 giờ chơi, khả năng giữ chân hay độ hợp phong cách giữa các gói hình. Nếu thiếu công, bỏ hoạt ảnh vung dụng cụ, sổ và nội thất trước. Giữ hai đồng hồ, lưu an toàn và bản Windows độc lập.

## 6. Ranh giới trước khi triển khai

| Tình trạng | Việc tương ứng |
|---|---|
| Đã có định hướng | Windows, offline, chibi nhìn từ trên, hai đồng hồ, bốn mùa ở P1, 0 đồng phát sinh trên máy hiện có. |
| Cần duyệt trước khi code | A, B, C ở mục 1. Mục 3 là mặc định triển khai đề xuất để người làm không phải tự suy diễn. |
| Chỉ xác minh khi được chuyển giai đoạn | Kiểm tra bản Godot Standard và export templates khớp nhau, chạy cảnh Windows tối thiểu, thử phông tiếng Việt, ghép người–nhà–cây–nước, đối chiếu giấy phép trong gói thật và lưu sổ nguồn. Nếu chưa hợp thì dùng hình tạm tự vẽ. Không cần cài MCP, tải mọi gói hay dùng API trả phí để bắt đầu. |
| Chờ bằng chứng chơi thật | Thời gian ngày và cửa sổ phao, 4/8 giờ nghỉ, giá 8 xu, nhu cầu chọn cá, lượng vật liệu sửa cầu, giá nâng cấp và nhu cầu tiêu tiền năm hai. |
| Chưa thuộc P0 | Bến nhiều công trình, trưng bày, bèo, dịch vụ, động vật, bãi đông, ải, lặn, Android và kết bạn. [Sơ đồ HTML](BAN-DO.html) minh họa hướng mở rộng. |

Đối chiếu [bản thiết kế chính](PLAN.md), [hệ thống nghề và kinh tế](TIEN-TRINH-VA-KINH-TE.md), [thế giới và mỹ thuật](THE-GIOI-VA-MY-THUAT.md), [bài thử qua các phiên bản](THU-GAMEPLAY.md), [nguồn và công cụ](NGUON-VA-CONG-CU.md) và sơ đồ. Khi duyệt xong mới hợp nhất thay đổi vào luật chính. Giữ bảng giá cũ ở phần lịch sử để lần sau biết vì sao thay đổi.
