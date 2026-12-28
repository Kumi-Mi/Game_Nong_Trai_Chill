# Nông Trại Chill · Mục lục kế hoạch

**Đã chốt A, B, C và Godot.** Bắt đầu từ [Game Design Document v1.0](GDD.md), [thiết kế kỹ thuật](THIET-KE-KY-THUAT.md) và [công việc P0](P0.md). Đây là tài liệu chuẩn cho P0. [P0-04 đã có trạng thái ban đầu](P0-04.md) với 24 ô, 21 ô trống chưa xới. Các con số trong kho v0.3 bên dưới giữ nguyên để tham khảo.

**Kế hoạch sau P0** nằm ở [mục 6 của GDD](GDD.md#6-hướng-phát-triển-sau-p0). Khi lập việc cho P1a, P1b và P2, dùng lịch 28 ngày mỗi tháng, quy trình rìu → cào → cuốc, đồng hồ trên cây, danh mục cây và cá mở rộng, vườn quả, chuồng và ao trong mục này. Bản lưu trữ dưới đây dùng từ “năm” cho chu kỳ 28 ngày và giữ các phép tính cũ để đối chiếu.

**Đã nghiệm thu kỹ thuật [P1a-12](P1a-12.md) trên Windows.** [P1b](P1b.md) đã chốt A1, B1, C1 cho mốc 01–06. [P1b-01](P1b-01.md) giữ bốn mẫu đối chứng. P1b-02 đã kiểm tra chỉ dẫn vùng câu và tháng trên Windows. [P1b-03](P1b-03.md) đã có mẫu bèo và vườn thử riêng. [P1b-04](P1b-04.md) đã cho góp, rút và đổi nhóm tại sạp. [P1b-05](P1b-05.md) đã có xem trước, sửa quầy và trưng bày. Đã tạm dừng trước P1b-06 để [cải thiện vườn 2D](CAI-TIEN-2D.md). Khi tiếp tục, mốc 06 sẽ thử đối chứng, đo hiệu năng và chốt bản thử. Cần quan sát người mới trước khi chốt cân bằng. Rà [sổ đề xuất](SO-DE-XUAT.md) ở đầu và cuối mỗi mốc. Khi kết thúc giai đoạn, tổng hợp những ý còn chờ người chơi duyệt.

## Lưu trữ · Thiết kế 0.3

> [Biên bản rà soát v0.3](RA-SOAT-V03.md) ghi lại lý do thay đổi. Nội dung v0.3 dưới đây được giữ để đối chiếu. Nếu luật P0 khác nhau, dùng GDD v1.0.

**Đang duyệt ý tưởng.** Chỉ làm kế hoạch. Đọc kèm [phản biện và cách chơi thử](THU-GAMEPLAY.md) và [công cụ, asset, GitHub](NGUON-VA-CONG-CU.md). Các con số là giả thuyết thiết kế. Chưa có dữ liệu từ người chơi.

Bạn đã chọn **Windows trước, có thể lên Android sau**, **chibi pixel art 2D nhìn từ trên xuống, màu dịu**, **cây và vật nuôi tiếp tục lớn khi tắt game**. Dùng Godot Standard và GDScript. Một người làm, ngân sách phát sinh cho bản offline là 0 đồng. Không phụ thuộc dịch vụ AI trả phí.

### Đọc bản 0.3 theo quyết định cần duyệt

| Tài liệu | Quyết định chính |
|---|---|
| [Tiến trình và kinh tế](TIEN-TRINH-VA-KINH-TE.md) | Nghề mở nhờ trải nghiệm thực tế. So dòng tiền ba lối chơi, chi phí cơ hội, khoản chi năm hai và các giới hạn của phép tính. |
| [Thế giới và mỹ thuật](THE-GIOI-VA-MY-THUAT.md) | Vị trí, tuyến đi, thay đổi sau khi sửa cầu, quy chuẩn pixel art và danh sách hình cần chuẩn bị theo giai đoạn. |
| [Sơ đồ đổi hướng nước](BAN-DO.html) | Mở bằng trình duyệt để so ba trạng thái ngày mưa. Tệp hoạt động ngoại tuyến. Đây là sơ đồ thiết kế. |

**Thứ tự ưu tiên.** Thử cống với hai lựa chọn và 6 ô trước. Sau một năm chơi thử mới xét mở thêm vùng và dịch vụ. Các mốc P0–P4 là thứ tự phát triển. Khi nội dung đã có trong game, tiến độ của người chơi phụ thuộc việc làm và nguồn lực, không khóa theo năm.

## 1. Lời hứa với người chơi

> “Mưa sắp tới. Mình thu cà rốt sớm để dành bãi đón cá, hay tranh thủ gieo bắp cải cho đủ chuyến chợ? Lần trước mình giữ nước, lần này mình muốn thử cho nước rút.”

Mỗi lần về vườn, người chơi có thể hoàn thành một việc nhỏ, nhìn thấy kết quả trên đất hoặc bên bến, rồi tự chọn việc muốn làm lần sau. Lối chơi có ba nhịp.

| Thời gian | Câu hỏi thú vị | Phản hồi |
|---|---|---|
| 2–5 phút | Thu gì, bán gì, giữ gì cho bến? | Cà rốt nhổ lên, giỏ hàng đầy, một món được lắp lên bến. Lưu và thoát được ngay. |
| 2–3 ngày game | Bố trí ba ô bãi thấp thế nào trước đợt mưa? | Cùng một cơn mưa có thể giúp hoàn thành mẻ cá, làm hụt rau hoặc bồi đất cho vụ sau. |
| Một mùa đến năm sau | Mình muốn bến trông ra sao? Có cách nào hoàn thành cùng việc bằng một nghề khác? | Bến đổi hình, nhật ký giữ cách đã làm và gợi ý một cách thử khác. |

Giữ chất Việt qua cầu tre, cống gỗ, sạp Dì Mận và tên cá. Bốn mùa thuộc thung lũng hư cấu. Dùng nhịp gieo, thu hoạch và chờ phao của thể loại nông trại xã hội làm tham khảo. Bản đồ, nhân vật, giao diện và luật chơi có thiết kế riêng.

### Buổi đầu tiên, thử trong 10–15 phút

1. Có 40 xu, 2 hạt cà rốt, cuốc, bình tưới và cần tre. Ba ô bờ cao có một ô cà rốt chín và hai ô trống. Bãi thấp có hai ô bắp cải vừa gieo được tưới sẵn và một ô trống. Người chơi có thể bán ngay.
2. Dì Mận chỉ vào tấm ván khuyết ở bến. Tặng một túi giống một lần khi nhận 1 nông sản và 1 cá bất kỳ. Người bỏ qua vẫn dùng được cống. Lần câu hướng dẫn luôn thành công.
3. Bảng cạnh giường báo ngày mai mưa. Có thể ngủ ngay, hoặc sắp lại vườn. Sáng ngày 2 xem dự báo thiệt hại bằng **số sản phẩm cụ thể** và phần thưởng phụ thuộc vào việc có đi câu hay không.
4. Khi mưa, chọn xả hoặc giữ. Tối xem kết quả ngay trên bảng qua ngày. Nếu cả hai ô đã chín khi tắt game, cho thu rồi đón cá. Không bắt chơi lại phần hướng dẫn.
5. Trong bản thử P0 có thêm hai trạng thái mẫu để thử lại cơn mưa với bãi trống và bãi đầy. Chúng chỉ phục vụ thử nghiệm, không yêu cầu người chơi xóa bản lưu. P0 kết thúc với bảng kết quả sau đêm ngày 2, không tự đặt lại tiến độ.

## 2. Hai đồng hồ và một nguyên tắc công bằng

**Thời gian thật giúp sinh vật lớn lên. Chỉ thời gian chơi mới lật lịch.** Người nghỉ một tuần vẫn còn nguyên dự báo, giá chợ và cơ hội cuối mùa.

| Quy tắc | Đề xuất để thử |
|---|---|
| Lịch thế giới | 06–22 giờ, 12 phút thực nếu chơi liên tục. 7 ngày/mùa, 28 ngày/năm, tương đương 5 giờ 36 phút nếu không ngủ sớm hay tạm dừng. |
| Tạm dừng | Khi chơi đơn, mở sổ, hội thoại, cửa hàng hoặc tạm dừng sẽ dừng lịch. Đến 22 giờ cho hoàn tất thao tác rồi về nhà miễn phí, không mất đồ. |
| Đổi ngày | Ngủ hoặc hết ngày cộng 1 đơn vị lớn cho sinh vật chưa trưởng thành, xử lý chăm sóc, rồi mới chuyển thời tiết, giá và lịch. Không yêu cầu chờ giờ thật. |
| Khi tắt game | Cứ 4 giờ vắng mặt cộng 1 đơn vị lớn, tối đa 2 đơn vị trong cùng ngày game. Cộng dồn cả giờ lẻ, mở lại nhiều lần không làm mới trần. Không tính thời gian đang chơi lần thứ hai. |
| Cây | Chín thì dừng, không tự bán, không héo và không tự gieo lứa mới. Không bắt người chơi mở game lúc nửa đêm để tưới. |
| Gà và cá nuôi | Con non vẫn lớn, mỗi lứa đang nuôi tích tối đa một sản phẩm sẵn thu. Không sinh thêm đàn, không chết đói. Gà trưởng thành cần 1 nông sản để bắt đầu một lứa trứng. |
| Lịch khi vắng | Không qua mùa, không bốc thời tiết, không đổi giá, không tạo thêm đợt quái hay đơn hàng. Không lặp lại thiệt hại của ngày đang hạn hoặc ngập. |

**Cách tính khi quay lại.** Dùng chênh lệch thời gian UTC giữa mốc lưu lúc thoát và lúc mở. Mỗi cây hoặc con giữ phần giờ lẻ riêng, vật mới mua không được hưởng thời gian trước đó. Trần 8 giờ áp dụng chung cho ngày game, bỏ phần quá trần. Khi đổi ngày chỉ làm mới hạn mức, giữ giờ lẻ của sinh vật còn đang lớn. Nếu đồng hồ lùi, cộng 0 và giữ mốc cao nhất đã xử lý. Ghi tiến độ và mốc cùng một lần lưu trước khi cho nhận đồ. Không yêu cầu kết nối mạng để xác minh đồng hồ. Chấp nhận người chơi có thể chỉnh giờ trong thế giới cá nhân.

| Ca kiểm tra | Kết quả cần có |
|---|---|
| Thoát 2 giờ, chơi 10 phút, thoát thêm 2 giờ | Cây có từ đầu nhận 1 đơn vị. Cây gieo giữa hai lần có 2 giờ tích lũy. |
| Gieo ngô cần 2 đơn vị, gà con cần 3, thoát 9 giờ ở ngày 7 Xuân | Ngô chín, gà đạt 2/3. Vẫn ngày 7 Xuân, có thể bán ngô theo giá cũ. Ngủ mới sang Hạ. |
| Đóng mở lại sau khi nhận, nghỉ tiếp 7 ngày cùng ngày game | Không cộng lại 2 đơn vị đã dùng. Giao diện báo rõ cần ngủ để sang ngày. |
| Mất điện khi đang lưu | Khôi phục bản hợp lệ gần nhất, không tính trùng tiền hoặc sản phẩm đã ghi. |

Khi quay lại, hiện một dòng tóm tắt như “Đã nghỉ 9 giờ · tính 8 giờ · 2 ô chín · vẫn ngày 7 Xuân”. Không có việc phải bấm nhận. Trần 8 giờ bảo vệ nhịp kinh tế nhưng có thể làm người chỉ chơi cuối tuần thấy tiến độ quá ít. Nếu gặp tình trạng này, thử trần 12 giờ, giữ nguyên nguyên tắc không lật lịch.

## 3. Mùa, đất và nước

Tách **Đông** là mùa, **rét** là thời tiết. Ngoài ba dạng bất lợi cần có **ngày êm** làm mốc so sánh và cho người chơi nghỉ. Phân bổ dưới đây tính theo số ngày, không phải phần trăm.

| Mùa | Êm | Hạn | Mưa lớn | Rét | Gợi ý gieo | Cơ hội câu tốt nhất đề xuất |
|---|---:|---:|---:|---:|---|---|
| Xuân | 4 | 1 | 2 | 0 | Cà rốt | Cá rô, 16–20 giờ, ruộng ngập |
| Hạ | 3 | 3 | 1 | 0 | Ngô | Cá lóc, 06–10 giờ, ven cầu khi hạn |
| Thu | 3 | 1 | 2 | 1 | Bí đỏ | Cá chép, 16–20 giờ, mưa lớn |
| Đông | 3 | 1 | 0 | 3 | Bắp cải | Cá diếc, 10–16 giờ, trời rét |

Xáo lịch có điều kiện theo từng mùa, lưu cùng thế giới. Không hai ngày bất lợi cùng loại liên tiếp, không ba ngày bất lợi liền nhau, cuối mùa là ngày êm. Riêng Xuân năm đầu mở bằng ngày êm rồi mưa lớn. Duyệt tổ hợp cho thấy còn 8 lịch Xuân mở đầu, 6 lịch Hạ, 54 lịch Thu và 6 lịch Đông hợp lệ. Khi mở rộng nên xem lại độ lặp của Hạ và Đông.

### Hai cao độ, ba quyết định

| Tình huống | 3 ô bờ cao | 3 ô bãi thấp | Quyết định |
|---|---|---|---|
| Êm | Cần tưới | Cần tưới | Tưới một lượt cho cây chưa chín. Từ P1 có thể dành ô sát mương làm chỗ trú cá. |
| Hạn | Khô | Còn ẩm nhờ mương | Ngô chịu hạn. Tận dụng bãi thấp cho cây khác nếu không muốn tưới. |
| Mưa lớn | Tự đủ nước | Ngập nếu giữ nước | Xả bảo vệ vụ này hoặc giữ để câu ruộng và lấy phù sa cho vụ tới. |
| Rét | Lạnh | Lạnh | Phủ rơm miễn phí theo luống thay việc tưới. Bắp cải tự chịu rét. |

**Trước mưa, quyết định gieo khi nào.** Cà rốt chín sau 1 lần lớn, có thể thu trước mưa ngày mai. Ngô và bắp cải cần 2 lần, bí cần 3. Mùa thưởng được chốt lúc gieo. Không có cây chết qua mùa. Trên hạt giống hiện ngày dự kiến thu nếu ngủ bình thường, cùng cảnh báo khi thời gian lớn dài hơn tầm dự báo.

**Trong mưa, quyết định giữ hay xả khi chưa mở cầu.** Cống chỉ chốt một lần trong ngày. Nếu chưa quyết định, có thể thu cây chín trước. Muốn gieo ở bãi thấp phải chọn xả. Mặc định xả an toàn khi ngủ hoặc khi một cây bãi thấp sẽ chín trong lúc tắt game mà cống chưa chốt. Báo trước trên màn hình thoát. Nếu chưa cây nào ở bãi thấp chín thêm thì vẫn được chọn khi trở lại. Giữ nước mở điểm câu ruộng đến hết ngày. Hai con đầu tiên bắt thành công tại đó thưởng thêm 5 xu mỗi con ngay lúc bắt. Không thưởng khi chỉ gạt cống. Giữ xong không thể xả lại. Đất ngập không gieo mới cho tới sáng, vẫn thu được cây đã chín.

**Sau mưa, mang lợi ích sang vụ khác (P1).** Giữ nước để lại 1 phần phù sa vào sáng hôm sau, dù có đi câu hay không. Bùn tự bồi cho ô đầu tiên được gieo tiếp theo trên bãi thấp thuộc cống nhà, kể cả luống mới cào, cộng 1 sản phẩm. Trước khi gieo, hiện “Ô này sẽ dùng phù sa”. Bãi chỉ giữ được một phần, không cộng dồn. Nếu vẫn còn phù sa, bảng cống báo rõ. Người chơi có thể dành phần bồi cho bí nhưng phải hoãn gieo các cây khác trên bãi này. Không sinh vật phẩm mới mỗi lần tải. P0 chưa có phần thưởng này.

**Khi đã sửa Cầu Lau (P2).** Giữ nguyên cách xả an toàn cho cả hai bãi. Nếu muốn đón cá, có thể giữ ở bãi cũ hoặc dẫn nước sang Bãi Phù Sa để bảo vệ rau ở bãi cũ. Chỉ một bãi nhận nước. Dẫn sang đông không mang phù sa về nhà. Thưởng tối đa vẫn là 10 xu tổng cộng. Nếu cây ở bất kỳ bãi nào sẽ chín khi tắt game và chưa chốt thì xả tự động. [Xem các trường hợp và vị trí](THE-GIOI-VA-MY-THUAT.md).

### Khi trời không mưa (thử riêng ở P1b)

**Một ô sát mương có thể trồng rau hoặc làm chỗ trú cá.** Chỉ một ô cố định trong ba ô bãi thấp. Khi ô còn trống, trước lần thả câu đầu ngày, chọn thả bèo và một loài đang có tại cầu. Lần bắt thành công kế tiếp ở cầu chắc chắn là loài đó. Bèo chiếm ô cho đến khi ngủ, dù bắt được hay chưa. Không cộng xu, không tự bắt. Nếu bỏ qua, ô hoạt động như đất thường. Chỉ cần một hình bèo, một lựa chọn trong sổ cá và một dấu trên mặt nước.

Ví dụ ngày rét, có thể trồng bắp cải miễn chăm hoặc hy sinh một ô để tìm đúng cá chép trái mùa cho bến. Người có dư cá thường không cần thả bèo. Đây là cách thử biến vị trí trên vườn thành lựa chọn quanh năm. Nếu chỉ thành nút bấm lấy cá miễn phí trước khi ngủ, bỏ cơ chế này. Không xây thêm bản đồ để cứu nó.

### Chốt sản lượng

Mỗi ô có 2 sản phẩm gốc, cộng 1 nếu gieo đúng mùa, cộng tối đa 1 nếu được bồi đất bằng phù sa, phân tốt hoặc nằm trên Bãi Phù Sa. Trừ 1 cho mỗi ngày chăm kém, tối đa 2 lần mỗi vụ. Kết quả từ 1 đến 4. Đất vùng mới vẫn có thể ngập. Không cho dùng phân khi đã đủ điểm bồi đất.

- Khi ngủ, xét trạng thái đất trước khi tăng trưởng. Khô, úng hoặc rét chưa xử lý chỉ tính tổng cộng một lần trên cùng cây trong một ngày. Biểu tượng kèm chữ chỉ rõ nguyên nhân.
- Nếu offline làm cây chín, xét trạng thái lúc lưu đúng một lần cho ngày đó rồi khóa sản lượng. Nếu chưa chín, vẫn cho người chơi chăm trước khi ngủ. Chỉ xét cây chưa chín. Việc offline không tự chuyển ngày hoặc sinh thêm phù sa.
- Bảng cống tính **phần chênh thực tế** sau giới hạn tối thiểu, miễn phạt và trạng thái chín. Cây còn 1 sản phẩm không thể mất thêm. Giá xu quy đổi chỉ là ước tính theo giá hôm nay. Kết quả không phụ thuộc giờ người chơi quay lại nhận.

**Ví dụ ngày 2.** Hai ô bắp cải trái mùa được chăm tốt cho tổng 4 cây nếu xả hoặc 2 cây nếu giữ. Chênh 22 xu theo giá chuẩn. Hai lượt câu ruộng chỉ bù thêm 10 xu. Ở P1, nếu chưa định gieo gì vào ô trống hôm nay, một phần phù sa dùng cho cà rốt trị giá thêm 6 xu hoặc bí đỏ trị giá thêm 22 xu. Cùng một khu vườn, lựa chọn hiệu quả có thể đảo chiều theo kế hoạch vụ sau. Nếu muốn gieo ngay, tính thêm phần lãi bị lỡ vì giữ ngập. Bảng cống báo cả số ô sẽ không gieo được hôm nay.

## 4. Câu cá và chợ

**Câu cá.** Chọn điểm, thả phao, chờ vòng nước lan rồi bấm khi phao chìm. Có chế độ giữ nút, tín hiệu hình đủ rõ khi tắt tiếng. Cầu tre luôn có cá. Mồi cơ bản miễn phí. Trượt không mất suất thưởng, hiệu lực bèo hoặc mồi hiếm. P0 có cá rô và cá diếc. P1 thêm cá chép và cá lóc.

Mỗi loài có trọng số nền 1, cộng 2 đúng mùa, 2 đúng giờ, 2 đúng điều kiện nước hoặc thời tiết trong bảng mùa. Mồi hiếm cộng 2 cho loài nhắm tới. Chọn theo tỉ lệ trong nhóm hợp lệ tại điểm câu. Cả bốn loài có thể xuất hiện ở hồ và cầu quanh năm. Ruộng ngập có rô, diếc và chép. Bèo bảo đảm một lượt chỉ ở cầu và không tiêu mồi hiếm. Không có nhiệm vụ bắt buộc chờ đúng giờ thật. Sổ cá cho xem bóng loài chưa gặp và một manh mối. Khi bắt được một loài lần đầu, sổ ghi vị trí và điều kiện thuận lợi.

**Giá thử 0.3.** Dì Mận mua cá thường 8 xu/con ở mọi thời điểm. Mức 2 xu cũ chỉ mang lại 6 xu mỗi phút ở tốc độ một con trong 20 giây, thấp hơn nhiều so với việc trồng cây rồi ngủ sớm. Không còn lý do tích 24 cá rồi ngủ 5 lần để bán giá cao. Thưởng 5 xu khi câu ruộng được trả tại lúc bắt, không lưu vào giá của con cá. Cá có thể bán, góp cho bến hoặc sau này thả vào ao nuôi. Giới hạn của cách định giá này là hai con cá khác nhau có cùng giá bán. Kiểm tra xem sổ cá và nhu cầu cụ thể của bến đã đủ khiến người chơi muốn nhắm loài trước khi thêm giá cá theo ngày.

**Nông sản.** P0 dùng giá chuẩn. P1a-09 giữ giá chuẩn trong hai ngày đầu tiên của vườn. Từ ngày 3, giá từng loại trong bốn cây mùa dao động độc lập trong khoảng ±15% theo ngày tuyệt đối và mã vườn. Làm tròn đơn giá tới xu gần nhất trước khi nhân số lượng. Tải lại vẫn giữ giá. Cà chua thử ở P1a-10 bán cố định 2 xu/quả. Giá hạt cố định, không mua lại hạt để tránh bán vòng. Cho xem tổng tiền và phần còn thiếu của công trình đang ghim trước khi bán. Không mặc định giữ hàng hay tự tiêu đồ.

| Cây | Đơn vị lớn | Giá hạt | Xu mỗi sản phẩm | Lãi mỗi ô mỗi đơn vị lớn đúng mùa, đất thường, giá chuẩn | Lãi trái mùa khi giá thấp nhất và chăm đủ, cả vụ |
|---|---:|---:|---:|---:|---:|
| Cà rốt | 1 | 8 | 6 | 10 | 2 |
| Ngô | 2 | 16 | 12 | 10 | 4 |
| Bí đỏ | 3 | 24 | 22 | 14 | 14 |
| Bắp cải | 2 | 14 | 11 | 9,5 | 4 |

Gieo và chăm đủ vẫn có lãi khi trái mùa. Bỏ chăm có thể lỗ. Khi hết tiền vẫn câu được và bán cá. Mốc thử là 80 xu mua bình tưới 3 ô sau khi thu 2 loại cây, 112 xu mở ao sau khi bắt 2 loài cá, 160 xu cho chuồng gà sau khi thu 2 loại cây và 540 xu sửa cầu trước khi tính vật liệu góp. Đây là chi phí một lần. Không thêm phí bảo trì để ép người đã giàu tiếp tục cày tiền.

## 5. Mục tiêu dài hạn · Bến Cũ

Dì Mận muốn dựng lại bến chợ bên mương. P1b thử một quầy. Nếu đạt yêu cầu thì cho người chơi **chọn một trong ba việc để ghim**. Mỗi việc nhận hàng từng phần, theo một trong hai cách. Xem trước hai phương án rồi chốt khi góp lần đầu. Cho đổi phương án trước khi hoàn thành bằng cách trả lại nguyên vật liệu đã góp. Chỉ dùng nông sản và cá đã có. Không cần tiền tệ thứ hai, lịch NPC, chuỗi hội thoại hoặc cảnh mới.

| Việc | Đường làm vườn | Đường câu cá | Thay đổi nhìn thấy ngay |
|---|---|---|---|
| Sửa quầy của Dì Mận | 6 cà rốt và 2 bắp cải | 4 cá rô và 2 cá diếc | Tấm bạt trên quầy, người chơi chọn màu xanh lá hoặc xanh nước |
| Dựng mái chờ bên cầu | 2 ngô và 1 bí đỏ | 3 cá lóc và 3 cá chép | Mái che, một chỗ ngồi nhìn mưa |
| Làm biển tên bến | Mỗi loại cây 2 sản phẩm | Mỗi loại cá 3 con | Được đặt tên bến, chọn biểu tượng rau hoặc cá |

Các con số là mẫu thử. Hai cách đã gần nhau về giá hàng ở v0.3, còn cần đo bằng phút chơi chủ động và số ngày chờ. Nếu câu luôn nhanh hơn và hầu như không tốn gì, thử giảm lượng rau yêu cầu trước khi tăng việc lặp cho người câu. Tất cả có thể hoàn thành quanh năm. Đây là các đơn góp tùy chọn, không phải điều kiện mở đất. Chỉ làm **quầy** trước. Hai việc còn lại chờ thử nghiệm.

**Khi bến hoàn thành, game cho một đoạn kết nhỏ.** Buổi sáng hôm sau, Dì Mận nhắc tên bến, máy quay lùi nhẹ để thấy cả vườn và bến đã sửa. Có thể tiếp tục chơi vô hạn trên bản lưu đó. Không hứa chỉ ba công trình là đủ cho hàng trăm giờ chơi.

### Ba lý do thử lại khi đã có tiền

1. **Góc bến của riêng mình.** Chọn một ô trưng bày trên quầy. Đặt hình cây, cá từng khám phá hoặc sau này là vật kỷ niệm dưới nước. Hình dùng lại từ túi, không tiêu món đồ thật. Có thể đổi bất cứ lúc nào. Sau này khách ghé thăm nhìn thấy lựa chọn này.
2. **Nhật ký chuyện đã xảy ra.** Mỗi mùa ghi một dòng dựa trên dữ liệu thật như “Ngày 2 Xuân, giữ nước, hụt 2 bắp cải, bắt được cá rô đầu tiên”. Chỉ ghi sự kiện đã xảy ra. Không bắt mở sổ nhận thưởng. Đổi mùa không xóa trang cũ.
3. **Thử một cách làm khác.** Sau khi xong quầy, cho ghim một thử thách tùy chọn trong bảng dưới. Dùng chung sổ và bộ đếm sự kiện. Lưu lần đầu hoàn thành với mùa và năm, mở thêm một màu cho quầy. Không cộng chỉ số mạnh dần, không bắt làm lại mỗi năm. Cho đổi tự do và bỏ qua.

| Thử thách | Điều kiện ghi nhận | Quyết định cần thay đổi |
|---|---|---|
| Bữa cơm trái mùa | Thu được 3 loại nông sản khác nhau trong một mùa game | Dành ô cho cây có lãi thấp hơn thay vì độc canh. Ghi nhận loại thu trong mùa bằng dấu trong sổ, không lưu ngày trên từng món. |
| Nước lên, vườn vẫn đầy | Thu ít nhất 1 ô bãi thấp trong ngày mưa, giữ nước, bắt cá ruộng và không mất sản lượng do ngập trong ngày đó | Gieo đúng lúc để thu vào ngày mưa. Thứ tự thu và chỉnh cống tùy người chơi. |
| Một cần, hai buổi | Bắt 2 loài khác nhau trong một ngày game, một trước 12 giờ và một từ 12 giờ trở đi | Đọc khung giờ, chọn điểm câu hoặc dành ô cho bèo. |

Chỉ đưa thử thách vào sau khi thấy người chơi muốn làm lại cùng hoạt động theo cách khác. Nếu phải nhắc họ đọc danh sách mỗi sáng, bỏ phần ghim và chỉ ghi kỷ niệm tự động. Nếu đã xong nội dung, cho phép khép lại. Thời gian chơi dài không phải chỉ tiêu duy nhất.

## 6. Phạm vi và thứ tự làm

| Mốc | Giới hạn | Điều kiện qua mốc |
|---|---|---|
| P0 · Bản thử | 1 bản đồ, 6 ô, 1 cống, cầu, 1 NPC, 2 cây, 2 cá, 2 ngày êm và mưa, túi đồ, mua bán, lưu tải. Không có bèo, phù sa hay hệ thống công trình. | Người mới tự bán, gieo, câu, ngủ. Có thể giải thích hai lựa chọn cống. Thử tắt game và tải lại không nhân đồ. |
| P1a · Chơi trọn năm | 4 mùa, 4 cây, 4 cá, 3 thời tiết bất lợi, sổ cá, giá rau theo ngày, bình tưới, 1 phần phù sa | Qua mùa không mất cây. Trong hai tình huống cùng ngày mưa, kế hoạch vụ sau làm thay đổi quyết định. |
| P1b · Thử độ bền | Thêm riêng ô bèo, sau đó thử quầy Bến Cũ. So với khi chưa có từng tính năng. Tối đa một thay đổi trong mỗi lượt so sánh. | Có người tự đổi bố trí vườn vì mục tiêu của họ và muốn quay lại xem bến. Sau đó mới xét hai công trình còn lại, nhật ký và thử thách. Các dịch vụ mua bằng xu thử lần lượt sau khi có bằng chứng dư tiền. |
| P2 · Nuôi và mở bãi | 1 ao ươm, 1 gà, 1 ải, 1 loại quái, bãi phù sa 3 ô | Gà và cá lớn khi tắt game. Thích đánh hoặc thích làm vườn đều mở được bãi. |
| P3 · Khám phá | 1 vùng lặn nông, kỷ vật trưng bày. Chỉ thêm quái khi có hành vi mới | Lặn đem về cá giống hoặc kỷ vật riêng, chơi được khi tắt tiếng. |
| P4 · Chơi cùng bạn | Thử 2 người LAN trên bản sao thế giới, sau đó mới đánh giá mời qua Internet, danh sách bạn bè và Android | Hai người thu một ô chỉ được một phần thưởng. Khách rớt mạng không làm hỏng bản lưu chủ. |

### Luật mở rộng đã dự trù

- **Ao và gà.** Một cá thường lớn sau 2 đơn vị sinh trưởng, bán 16 xu. Gà con lớn sau 3 đơn vị. Dùng 1 nông sản để bắt đầu lứa 2 đơn vị cho 1 trứng. Bán 14 xu hoặc đổi lấy phân để bồi một ô thường. Chỉ thêm thú cưng đi theo sau khi gà đã có ích.
- **Ải Cầu Lau.** Một quái bùn đi tuần giữa hai mốc, chạm gây mất 1 trong 3 tim, miễn sát thương 1,5 giây sau khi trúng. Một nút vung vợt, đẩy lùi, không cây kỹ năng. Hết tim về nhà, giữ đồ. Hạ quái rơi một trong ba loại gồm phân hiếm, mồi hiếm, giống tốt. Giống tốt bảo vệ một lần chăm kém. Không dùng vật phẩm rơi ngẫu nhiên làm chìa khóa bắt buộc.
- **Đường mở vùng.** Đạt ít nhất một mốc thu 2 cây khác loại hoặc bắt 2 loài cá. Lấy chốt qua ải và trả 540 xu, hoặc giao 12 nông sản và 3 cá thường cho đội thợ rồi trả 450 xu. Cầu thông vào sáng ngày game kế tiếp. Hai đường cùng mở Bãi Phù Sa. Bản sau chỉ thêm loại quái khi có hành vi mới, trần 5 loại. Quái không vào vườn.
- **Lặn.** Dùng lại điều khiển đi bốn hướng trên một bản đồ đáy ao, theo bọt khí, giương vợt bắt cá trong 40 giây. Hết hơi tự nổi, giữ đồ. Tránh làm vật lý bơi, bản đồ biển lớn và chiến đấu dưới nước cùng lúc.

### Một năm tham khảo khi đã có nội dung P2

- **Xuân.** Hai loại rau đầu và hai loài cá mở các lựa chọn nghề. Cân nhắc bình tưới, ao hay để dành tiền cho cầu. Chỉ cần một nghề để đi tiếp.
- **Hạ.** Chọn nộp nông sản hay vượt ải. Nếu dành hàng cho cầu thì tiến độ quầy sẽ chậm hơn. Với người giữ ngô chịu hạn ở bờ cao, ô sát mương có thể dành cho bèo.
- **Thu.** Khi cầu đã mở, so giá trị bí trên bãi mới với lợi ích đưa nước sang đó. Trứng đổi phân bón bí ở đất thường, không tốn phân lên đất vốn có phù sa.
- **Đông.** Không trông chờ mưa. Bắp cải tự chịu rét. Có thể chọn tìm cá bằng bèo, chăm ao, hoàn thành biển và trưng một kỷ niệm. Cuối năm tự chọn việc làm tiếp, không xóa vườn hay đồ.

Đây là một cách chơi, không phải nhiệm vụ bắt buộc. Phép tính trong tài liệu kinh tế tách riêng trường hợp bán toàn bộ hàng để đo lượng xu, không cộng thêm vật liệu miễn phí cho tuyến trên.

## 7. Ngân sách và điểm dừng

Chỉ ước lượng P0. Dự kiến 35–55 giờ tập trung nếu đã quen lập trình cơ bản, gồm 5–8 giờ thử hình và di chuyển, 10–15 giờ làm vườn và cống, 8–12 giờ câu và chợ, 8–12 giờ lưu và hai đồng hồ, 4–8 giờ chơi thử và sửa. Với 8 giờ mỗi tuần là khoảng 5–7 tuần. Nếu mới học Godot, đo lại sau buổi đầu. Mốc này không bao gồm vẽ đủ hoạt ảnh riêng, Android hay online.

Chi phí tăng thêm của P1b chủ yếu là công sức. Đặt giới hạn thử **hai buổi, mỗi buổi tối đa 3 giờ** cho một mô hình thô của ô bèo hoặc quầy đầu. Dùng icon, chữ và màu tạm. Nếu vượt giới hạn thì giản lược hoặc hoãn. Không tính P1b vào giờ dự kiến P0.

**Phạm vi một người có thể tự khép lại.** Coi P1a là bản nông trại chơi được độc lập. Nếu đủ thời gian, thêm quầy vào P1b làm kết thúc đầu tiên. Sau đó thử từng phần P2 theo thứ tự ao, gà, cầu và bãi, cuối cùng mới đến ải. Trong lúc chưa có ải dùng đường góp đồ. Tách bản cập nhật như vậy để lỗi chiến đấu không chặn kiểm thử ruộng. Thử riêng từng khoản chi tùy chọn gồm thuê chăm cây, mồi nhắm loài và bảng kỷ niệm.

| Khi thiếu thời gian | Giữ | Hoãn hoặc gộp |
|---|---|---|
| Chưa xong một năm | Dự báo, lịch, đất, cá, lưu, hai mốc nghề | So sánh hai loại hạt trên UI, hình mùa cầu kỳ, hoạt ảnh NPC |
| Có quá nhiều công việc thường lệ | Chăm theo hàng, thu thủ công, ô trưng bày | Dịch vụ thuê, mồi mua, bảng theo năm, trang trí ngoài bến |
| Bãi mới không đổi quyết định | Cống hai hướng, bản đồ nhà | Tạm dừng bờ đông và lặn để sửa lựa chọn trước khi thêm cảnh |

**Chi phí tiền mặt.** Trần 0 đồng tăng thêm cho bản offline trên máy hiện có. Dùng engine, trình sửa pixel, font và asset miễn phí đã kiểm tra quyền trước khi nhập, Git cục bộ và thử bằng bản lưu mẫu. Khi hết hạn mức AI vẫn có thể làm thủ công. Không tính phí thiết bị, điện, thời gian cá nhân hoặc phí phát hành qua cửa hàng vào dự toán này. Chưa cam kết kinh phí hay thời lượng P2–P4 khi chưa đo được tốc độ làm P0.

Trước khi triển khai, duyệt vòng chơi và luật offline. Khi được duyệt, thử một cảnh có người, nhà, đất, nước, rau và chữ tiếng Việt ở kích thước thật. Dựng một đường chơi từ thu hoạch đến bán rồi lưu. Sau đó mới thêm cống và cá. Mỗi phần xuất được bản Windows để tự thử theo [kịch bản kiểm tra](THU-GAMEPLAY.md).

Nếu P0 vượt dự toán, cắt hoạt ảnh riêng, trang trí và hội thoại phụ trước. Giữ kiểm tra bản lưu, hai đồng hồ và quyết định ngày mưa. Hoãn tài khoản, máy chủ, kết bạn, giao dịch giữa người chơi và di động.
