# Nông Trại Chill · Kế hoạch P1b

**Đã duyệt A1, B1, C1 · [Bốn vườn đối chứng](P1b-01.md) · Đã kiểm tra kỹ thuật đến P1b-14 · Chưa có quan sát người mới**

Mốc đối chiếu là [P1a-12](P1a-12.md), commit `769956b`. [GDD §6](GDD.md#6-hướng-phát-triển-sau-p0) giữ hướng dài hạn. Đã duyệt phạm vi 01–06, cách chọn luống và hai đường góp quầy. Giá trị cân bằng và các nhánh sau 06 vẫn cần thử riêng.

## 1. Đích đến và những quyết định đã duyệt

**Câu hỏi quyết định** — Khi đã đủ xu và có bình tưới 3 ô, người chơi có tự đổi cách gieo trồng hoặc giờ đi câu để làm đẹp Bến Cũ rồi muốn quay lại xem thành quả không?

Ví dụ, một người đã góp 4 cá rô và 1 cá diếc cho quầy. Sáng mùa Đông trời rét, họ có thể câu diếc vào 10–16 giờ, dành một luống thấp thả bèo để chắc đúng loài khi bắt thành công ở cầu, hoặc cứ trồng bắp cải rồi hoàn thành quầy hôm khác. Nếu chọn bèo, vẫn phải tự giật cá. Đổi màu bạt và đặt hình con cá từng câu lên quầy là phần thưởng nhìn thấy ngay. Không có hạn nộp, phí duy trì hay chuỗi đăng nhập.

| Quyết định | Phương án đã chọn | Đánh đổi và phương án còn lại |
|---|---|---|
| A1 · Làm đến đâu trước khi dừng để xem lại | Chỉ duyệt **01–06**. Lấy số liệu gốc, thử bèo riêng, thử một quầy, mở một chỗ trưng bày và xuất bản thử. | Nếu thời gian rất ít, bỏ mẫu bèo sau lần thử đầu và tập trung quầy. Thêm cả bếp, cây quả và thương nhân cùng lúc sẽ khó biết người chơi quay lại vì điều gì. |
| B1 · Chỗ đặt bèo | Một luống thấp trống do người chơi chọn trong tầm 6 ô của bờ câu ruộng, kể cả luống cào mới. Chỉ nhắm loài đã tự bắt. | Ô cố định dễ hướng dẫn hơn nhưng có thể bị lấp hoặc trồng rừng. Cho chọn loài chưa gặp sẽ làm sổ cá mất phần khám phá. |
| C1 · Cách sửa quầy | Hai đường độc lập. Bắt đầu thử với 6 cà rốt + 2 bắp cải **hoặc** 4 rô + 2 diếc. Có thể góp dần và rút trước khi chốt. Chưa thu xu hoặc gỗ. | Nếu hàng đầu vườn khiến người chơi chỉ nộp đồ thừa, thử thay yêu cầu rau bằng 4 cà rốt + 2 ngô, giá chuẩn 48 xu. Chỉ đổi sau lượt đối chứng. Ép thêm gỗ sẽ chặn người muốn chuyên một nghề. |

Có thể giữ quầy nếu bèo thất bại. Các việc 07 trở đi chỉ chọn sau khi xem kết quả 06. Việc đã được duyệt về hướng thiết kế ở [sổ đề xuất](SO-DE-XUAT.md) vẫn được giữ.

## 2. Tự phản biện thiết kế

| Điểm dễ đánh giá sai | Căn cứ và hệ quả đối với P1b |
|---|---|
| Đã chạy trọn tháng nên vòng chơi đủ sâu | 25 bộ test xác nhận kỹ thuật. Mốc bán đầu 7,92 giây là lệnh tự động tới cây chín sẵn. Chưa biết người mới có tự hiểu cống, bờ câu, giờ thuận lợi, hoặc muốn quay lại sau khi giàu. Cần một lượt không nhắc trước. |
| Dành một luống cho bèo là đánh đổi đáng kể | Vườn thử có thể đạt 178 luống. Một ô trống có thể gần như miễn phí, nhất là ngay trước lúc ngủ. Cần ghi người chơi đã bỏ qua việc gì. Nếu chỉ thả bèo, lấy cá rồi ngủ lặp, giữ cách câu thường và bỏ hoặc sửa bèo. Không khóa ngủ. |
| Hai cách góp quầy có giá gần nhau nên công sức ngang nhau | Giá chuẩn là 58 và 48 xu. Vườn mới có 3 cà rốt chín, 2 hạt cà rốt và 2 cây bắp cải. Giữ lại 3 củ, gieo đúng 1 hạt đủ chăm mùa Xuân và thu cả hai cây bắp cải có thể đủ đường rau ngay sáng ngày 3, kể cả khi Giữ ngày 2. Người câu phải tìm đúng loài, có thể hụt. So cả vườn mới lẫn vườn đã bán đồ khởi đầu. |
| Nâng cấp đất +1 áp dụng như nhau cho mọi cây | Với cà chua ngoài Hạ, 2 quả × 2 xu − 3 xu tiền hạt = 1 xu. Thêm 1 quả nâng lãi lên 3 xu, gấp ba. Với bí, phù sa đã đáng 19–25 xu. Chồng thưởng mới có thể biến một loại cây thành lựa chọn duy nhất. Tách thử đất khỏi thử quầy, đo riêng cây 120 giây. |
| Giữ nước luôn có lợi nếu trồng bí | 500/500 tình huống giả lập chỉ đúng với hai bắp hụt, đủ hai thưởng ruộng, gieo ngay và chăm đủ. Trên lịch 1212, Giữ hơn 4 xu khi câu hai con, nhưng kém 1 xu nếu chỉ đủ một thưởng. Có sẵn phù sa thì không cộng dồn. Giữ nguyên giá và cống khi thử quầy. |
| Cứ có chỗ tiêu xu là giữ chân được người chơi | Mọi cá thường bán 8 xu. Trả 4 xu cho mồi chỉ có lý khi loài cụ thể đáng tìm. Bèo đã bảo đảm một lượt. Chờ người chơi chủ động nhắm cá cho quầy rồi mới thử mồi. Bán thẳng và câu miễn phí luôn được giữ. |
| Có thể để món ăn chống hụt cá hiếm ngay | P1b-13 chốt loài, hạng và hỗ trợ khi thả. [Lượt câu](game/fishing_cast.gd) dùng cùng vùng xanh để vẽ và xét giật. Chỉ nhận cá và ghi sổ sau khi bắt. |
| Ngày trôi và thời gian thực có thể dùng lẫn nhau | Ngủ sớm có thể đẩy nhanh quả, lịch thương nhân và lượt bèo. Cà chua và cỏ vẫn chạy khi mở bảng. Hiệu lực món ăn chỉ chạy khi chơi. Phải thử cả người ngủ liên tiếp và người quay lại sau 48 giờ. |
| Cứ mở rộng bản đồ rồi sửa hiệu năng sau | P95 ghi đồng bộ 29,12 ms với 178 luống, vượt 16,7 ms dù khung bình thường dưới 10 ms. Không ghi mỗi nhịp đếm hay mỗi lần rê chuột. Đo cả khung chứa lần lưu thật và giao dịch lỗi trước khi đổi kiến trúc. |

**Chỗ tài liệu cũ dễ gây nhầm** — [PLAN v0.3](PLAN.md) và [sơ đồ cũ](BAN-DO.html) là tài liệu tham khảo. Hiện một tháng có 28 ngày, 24 là số luống ban đầu, có 5 loại rau kể cả cà chua và 4 loài cá. Dùng các lớp thực trong [world.tscn](game/world.tscn) và các đích trong [garden.gd](game/garden.gd). Bến Cũ là dự án tại sạp đang có, khác với chủ bến bán thuyền và Cầu Lau ở P2. Mở trưng bày sau khi hoàn thành quầy. Cầu Lau, bình tưới, thuyền và quyền chơi tiếp đều không phụ thuộc quầy.

## 3. Danh sách việc theo ưu tiên

Mỗi mốc bắt đầu bằng việc rà đề xuất liên quan, liệt kê giả định, hỏi phần chưa rõ và viết test trước. Chỉ đánh dấu xong khi đã có bằng chứng nghiệm thu. Các giờ dưới đây là **ước lượng tập trung cho một người**, gồm test và chỉnh sửa nhỏ. Thời gian chờ người chơi thử tính riêng.

### Đợt đầu · 01–06 · 19–29 giờ

| Mốc | Phụ thuộc | Công việc và kết quả cần có | Nghiệm thu trước khi đi tiếp |
|---|---|---|---|
| [x] 01 · [Lượt đối chứng](P1b-01.md) · 2–3 giờ | A1 | Chạy lại bản P1a-12 và bộ test hiện có. Tạo bản sao hồ sơ thử gồm vườn mới, vườn hết quà, vườn có bình và sổ, vườn đã lấp luống thấp. Ghi lượt chơi theo mục 6. | Đã giữ 4 bản gốc và kiểm tra các luồng trên Windows. Có nhận xét giao diện, chưa có quan sát người mới. |
| [x] 02 · Chỉ dẫn tối thiểu · 1–3 giờ | 01 | Thử Y08 ở ngày đầu tháng có hạn, rét hoặc mưa. Thử Y07 khi cầm cần nếu dễ nhầm vùng. Ưu tiên nhãn sẵn có. Kiểm tra từng thay đổi riêng. | Thấy được ngày 1 tháng 2 cùng việc cần làm vì thời tiết. Phân biệt cầu, hồ, ruộng và tình trạng ngoài tầm, không che phao hoặc ghim. Nếu đã rõ, ghi lý do bỏ qua. Cố định cùng giao diện cho các lượt sau. |
| [x] 03 · [Mẫu ô bèo](P1b-03.md) · 4–6 giờ | 02, B1 | Viết test vị trí, thời điểm, lượt đầu và tải lại. Thêm một dấu bèo chỉnh được trong Godot, thao tác từ ô đất và sổ, phản hồi ở cầu. Thử với và không có bèo trước khi thêm quầy. | Qua tất cả ca mục 4. Ghi việc người chơi đánh đổi. Nếu cần quá hai buổi 3 giờ, thu gọn hình và dừng ở mẫu riêng. Không hy sinh an toàn dữ liệu để kịp giờ. |
| [x] 04 · [Góp sửa quầy](P1b-04.md) · 4–6 giờ | Đã đánh giá 03, C1 | Thêm thẻ Bến Cũ tại sạp, hai danh sách vật liệu, chọn số lượng, góp, rút và đổi đường. Hiển thị số còn thiếu và giá bán hôm nay. Thử từng đường độc lập. | Không giao dịch cùng một vật phẩm hai lần. Có thể tiếp tục sau khi góp dở, đổi đường không mất đồ, không đổi giá sạp. Giới hạn hai buổi cho mẫu đầu. |
| [x] 05 · [Hoàn thành và trưng bày](P1b-05.md) · 4–6 giờ | 04 | Thêm bước xác nhận sửa, đổi màu bạt, lời cảm ơn một lần và đúng một vị trí trưng bày. Hoàn thiện lưu, chuột, bàn phím và hình ảnh của mẫu được giữ. | Thử cả hai đường, hủy ở bước cuối, bấm lặp, lỗi ghi, khôi phục. Mở lại thấy đúng màu và hình. Đổi hình khi đã bán hết đồ. Có thể tiếp tục chơi và giao dịch. |
| [x] 06 · [Chốt kỹ thuật bản thử](P1b-06.md) · dự trù 4–5 giờ | 05 | Đã đo khung, lưu, thử hai đường sửa quầy, đối chiếu bèo và kinh tế, chạy hồi quy và xuất Windows kèm hướng dẫn, giấy phép. | Giữ mẫu bèo và một quầy. Ghi đồng bộ còn gây khựng ở vườn lớn. Chờ thử người mới và duyệt đợt sau. |

Với 8 giờ mỗi tuần, 19–29 giờ tương đương khoảng 3–4 tuần tập trung. Trần tiền mặt tăng thêm là **0 đồng** trên máy hiện có. Dùng lại gỗ, bạt, biểu tượng rau cá, phông chữ và hoạt ảnh hiện có. Nếu thiếu hình, vẽ thêm đúng phần cần thiết và ghi nguồn. Không cần plugin trả phí, máy chủ hay gói AI mới.

### Kết quả P1b-02

- [Đồng hồ và gợi ý](game/hud.tscn) dùng các nhãn hiện có. Mở `HUD/Clock/Day` để chỉnh ngày, `HUD/Hints/Action` và `Detail` để chỉnh hai dòng dưới. [Overlay](game/overlay.gd) đọc ngày và vùng theo trạng thái game. Đồng hồ luôn có tháng ở vườn liên tục, từ tháng 100 dùng ngày/tháng dạng số. Thông báo vẫn dành cho chăm cây, cống hoặc kết quả câu.
- [Bộ kiểm thử](game/tests/p1b_hints.gd) tái hiện thiếu tháng khi mưa và hạn, sau đó kiểm tra riêng vùng câu trước khi thả, khi chờ và lúc cá cắn. Ngày 1 luôn thuộc mùa Xuân, lịch hiện tại không xếp rét mùa này. Đã kiểm tra bốn lượt mở bản Windows ở 1280 × 720 với bản sao mẫu 3 có ghim diếc. Dựng trước vị trí, giờ sát đêm 28 và trạng thái Giữ để kiểm tra nhanh. Không đổi luật câu, thời tiết hoặc save v13.
- Đạt 27 bộ cùng lần chạy 120 khung. Kiểm tra thêm trên bản sao có cấu hình Godot cục bộ với năm bộ chỉ dẫn, đối chứng, câu cá, cảnh và tháng. Giữ cùng giao diện ở lượt A/B của 03. Chưa có quan sát người mới.

### Đợt tiếp theo · Chọn từng mốc sau 06

Đây là thứ tự ưu tiên đề xuất nếu đợt đầu đạt mục tiêu. Mỗi mốc phía sau đều cần qua 06 và được duyệt riêng. Có thể bỏ qua một nhánh độc lập. Chỉ ước lượng lại giờ sau khi có chi phí thật của 03–05. Mỗi đợt chỉ thêm một cơ chế ảnh hưởng kinh tế rồi đo trước khi thêm cơ chế tiếp.

| Mốc | Cần có trước | Phần nhỏ nhất để chơi thử | Điều kiện hoàn thành hoặc dừng |
|---|---|---|---|
| [x] 07 · Hạt rừng và gỗ | 06, R01–R03 | Dì Mận bán hạt rừng 5 xu. Chọn ô 6 để dựng rào với 2 gỗ hoặc tháo hoàn đủ. Ghi v18, đọc v17. | Có thể trồng vượt 60 cây ban đầu. Chừa một ô cả tám hướng quanh cây và luống. Kiểm tra lối đi, lỗi ghi và thử lại trong [forest.gd](game/tests/forest.gd). |
| [x] 08 · Cải tạo một ô | 06, có số liệu vốn và công chăm | Mua cấp đầu bằng xu trên ô trống, xem trước hiệu quả, chỉ hưởng từ vụ mới chăm đủ và không ngập. Lưu cấp theo vị trí kể cả lúc lấp, mọc cỏ, trồng rồi chặt rừng. | [Kiểm thử](game/tests/soil_upgrade.gd) cả khi có và không có phù sa. Cấp 1 giá 30 xu, cộng dồn phù sa. Cà chua xét ngập lúc chín. Với giá chuẩn và bán hết phần tăng thêm, cà rốt cần 5 vụ (6 xu), bí 2 vụ (22 xu), cà chua 15 vụ (2 xu) để hoàn vốn. Giá rau theo ngày có thể đổi kết quả. Ghi v19, đọc v18. Nếu mọi người chỉ nâng bí, thử một lần bảo vệ thiếu chăm. Không xóa hậu quả Giữ. |
| [x] 09 · Vườn táo | 07 hoặc quy tắc vật cản hiện có | Trồng trên cỏ. Cây 30 xu, táo 3 xu/quả. Lớn sau 3 đêm hoặc 12 giờ nghỉ. Từ sáng kế tiếp vào Hạ và Thu, thêm 2 quả/ngày, giữ 6. Bứng giữ tuổi khi hết quả. [Kiểm thử vườn táo](game/tests/orchard.gd) gồm đọc v19, ghi v20 và thử lại khi lỗi lưu. Hoàn vốn sau 5 ngày ra quả nếu bán đủ 10 quả. | Khi đã trưởng thành trong mùa cho quả, sau 3 ngày không hái đạt 6, ngày thứ tư vẫn 6. Không ra lại ngay sau hái. Không cộng ngày thực, không rụng khi đổi mùa. Chỉ thêm cam, dừa, chuối, xoài nếu táo có ích lâu dài. |
| [x] 10 · Bếp và chủ quán | 06, sạp và lưu ổn định | Bếp trong nhà, chủ quán mua hằng ngày. Canh rau củ và cá kho cà rốt. Thanh nhiệt 4 giây hoặc tăng từng bước 10%. Xem giá thô, hạng, khoảng giá dự kiến. [Kiểm thử](game/tests/kitchen.gd) đọc v20, ghi v21, thử lại khi lỗi ghi và bán nhiều phần. | Hủy trước khi nấu giữ đồ. Kết thúc trừ và tạo một phần cùng lần lưu. Giá theo ngày **bán**. Ba hạng 90%, 110%, 130% làm tròn xuống một lần mỗi phần. Món cùng công thức và hạng xếp chung. Ăn và hiệu lực thuộc 11, 13. Theo dõi lợi nhuận mỗi phút và mức dùng hỗ trợ trước khi cân bằng lại. |
| [x] 11 · Ăn và hiệu lực | 10 | Canh tăng tốc đi bộ 20% trong 3, 5 hoặc 7 phút theo hạng. Xác nhận thay thời lượng, mặc định Hủy. [Kiểm thử](game/tests/soup.gd) đọc v21, ghi v22, hoàn tác khi lưu lỗi và kiểm tra qua ngày. | Chơi 2 phút, đóng 4 giờ, vào lại còn 3 phút. Dừng khi mở bảng, mất tiêu điểm hoặc đóng game. Ngủ không xóa. Hết giữa bước không lệch ô. Khi chưa có 13, cá kho chỉ bán được, không hiện nút ăn giả. |
| [x] 12 · Thương nhân | 10, có nhu cầu mua lặp lại | Ngày ghé cách nhau 1–3 ngày game. Lưu ngày tuyệt đối, hàng và số còn lại, báo lịch ở sạp. Chú Hải ở bến nam từ ngày 3, mỗi lần có 2 trong 3 món gồm phân, túi hạt và bó gỗ. [Kiểm thử](game/tests/trader.gd) v22 lên v23 và thử lại khi ghi lỗi. | Từ ngày 27 cộng 3 tới ngày 2 tháng sau. Tắt máy không đổi lịch. Tải lại không đổi hàng. Không bán độc quyền đồ bắt buộc. Cần đo nhu cầu mua lại và xem người chơi có nhận ra bón cho cà rốt giá 6 xu sẽ lỗ 4 xu nếu chỉ bán phần tăng thêm. |
| [x] 13 · Hạng cá và món câu | 10–11, đo được tỷ lệ hụt | Chốt loài mục tiêu, kích thước, độ hiếm và nguồn. Xác định hạng cần cho cửa sổ giật trước khi báo cắn. So lượt có và không ăn cá kho. Tách đếm theo hạng khi giá hoặc công thức cần. | Cá lớn có thể thường. Trượt không ghi sổ hay mất mồi. Bèo chỉ nhắm loài, không bảo đảm cá hiếm. Không tự giật. Cá v13 giữ số lượng và giá, không tự gán độ hiếm hoặc thành tích. Khóa hỗ trợ khi thả. [Test v24](game/tests/catch_grade.gd) quét đều 1.000 thời điểm mỗi hạng, trúng 840/4.000 khi không ăn và 1.020/4.000 khi ăn. Bốn hạng có trọng số bằng nhau trong phép thử. Cần đo tỷ lệ hụt của người chơi thực theo hạng trước khi điều chỉnh. |
| [x] 14 · Mở rộng giống và loài | 06, Y06–Y07 và tải giao diện | Lúa chịu ngập, dưa hấu vụ Hạ, nho hai lứa. Trê 18–22 giờ, mè 10–14 giờ. [Kiểm thử](game/tests/harvest.gd) gieo, bán, phân trang, sổ cá và lưu v25. | Theo giá chuẩn, lãi đúng mùa trên một bước lớn lần lượt 7,5 / 12,67 / 9,2 xu. Ngoài hai khung giờ, 5.760 trường hợp kiểm tra không có trọng số cá mới. 10 giờ ở hồ mùa Xuân trời êm, mè chiếm 7/15 lượt theo trọng số. Đo xem người chơi có gặp khó khi tìm diếc. |
| [ ] 15 · Bến mở rộng | 06 có bằng chứng người chơi thay đổi kế hoạch | Sau quầy, thử mái chờ hoặc biển tên theo thứ tự người chơi thích. Nhật ký ghi sự kiện thật, thử thách ghim và bảng kỷ niệm thử riêng. | Chốt danh sách rau cá hữu hạn cho biển. Mốc 102 xu cũ chỉ tính 4 rau. Kết nhỏ sáng hôm sau đúng một lần khi đủ cả ba công trình. Tiếp tục chơi tự do. |
| [ ] 16 · Tổng kết P1b | Các mốc được chọn đã xong hoặc ghi lý do hoãn | Chạy lại các kiểu chơi, dữ liệu cũ và mới, xuất Windows. Ghi việc người chơi tự muốn làm sau khi có đủ tiền. | So với 06 và P1a-12. Gắn từng việc tồn với mốc tiếp theo. Không coi ao, gà, chiến đấu, thuyền hay bản đồ 2 là điều kiện kết thúc P1b. |

## 4. Ô bèo thử ở mốc 03

**Ý nghĩa** — Đổi một vị trí có thể gieo hôm nay lấy quyền nhắm một loài đã biết ở cầu tre. Để kiểm chứng, dùng chính loài người chơi còn thiếu cho quầy, đồng thời thử một lượt trước khi có quầy.

1. Ngày êm, hạn hoặc rét, trước lần thả cần hợp lệ đầu tiên ở bất kỳ điểm câu nào, đứng cạnh luống thấp trống hợp lệ. Nhấn F hoặc vào Túi → Cá → Sổ cá khi đang nhắm ô đó. Chọn một loài đã tự câu rồi bấm **Thả bèo** hoặc phím B trên bảng. Chỉ bật thao tác này khi đang ngoài sân, đứng yên và không có lượt câu hay động tác dở. Không yêu cầu đã mở ghim. Không đổi loài ghim. Giữ nguyên E hoặc chuột phải để mở bảng hạt trên ô đã xới. Enter trong sổ vẫn dành cho ghim.
2. Dùng phép đo của `field_in_range()` từ bờ câu ruộng. Không yêu cầu ngập. Ô có thể đã xới hoặc chưa xới. Trước khi chốt, xem viền đánh dấu đúng ô và kiểm tra lại điều kiện. Không có luống phù hợp thì hướng dẫn cào hoặc bỏ qua. Không tự tạo luống, xóa cây, chiếm đất đang hồi cỏ hay bắt buộc phục hồi luống gốc.
3. Hiện loài, tọa độ ô, nơi cần câu và thời hạn trước khi xác nhận. Mặc định Hủy. Sau khi đồng ý, bèo chiếm ô tới sáng tiếp theo. Giữ nguyên trạng thái đã xới, cao độ và cấp đất. Chặn gieo, cuốc, lấp ô này. Đi xuyên như bình thường. Bèo không phải hạt gieo, không dùng phù sa và không ghi thành tích trồng cây.
4. Lần nhận cá thành công tiếp theo khi **đứng trên cầu tre** cho đúng loài. Phải tự giật khi nhắm bằng bèo, giữ lượt hỗ trợ đầu cầu cho lần câu thường sau. Câu ở hồ không dùng quyền đó. Hủy, giật sớm, giật trễ, đầy túi hoặc lỗi lưu giữ quyền. Khi đã nhận cá, đánh dấu đã dùng và giữ hình bèo trên luống đến hết ngày. Không cộng xu, không tiêu mồi, không đồng thời nhận thưởng ruộng.
5. Hết ngày, giải phóng ô dù đã dùng hay chưa. Nếu thả trước 22 giờ và kéo qua mốc này, giải quyết cá theo lượt cũ rồi đổi ngày một lần. Đóng game giữa lượt hủy lượt theo luật hiện tại, giữ quyền chưa dùng nếu ngày chưa đổi. Nghỉ 48 giờ thực không đổi ngày.

**Các ca dễ bỏ sót khi lưu** — Lưu dấu đã thả cần trong ngày tách khỏi dấu đã học câu ở cầu. Bấm lên cạn không tính. Thả hợp lệ rồi hủy, thoát, mở lại vẫn tính. Dùng chung quy tắc xác nhận lượt cho Space và nhấp chuột trái. Nhấp phải khi đang câu vẫn thu cần. F5 dùng vườn P1b riêng và chơi mới. Bản sao thử v13 thiếu lịch sử được đặt từ lúc nâng, không suy đoán từ túi. Đo chi phí lưu lần thả đầu, tránh ghi cho từng khung hoặc mọi lần nhấp. Nếu mẫu bị bỏ, chỉ bỏ dữ liệu ở vườn thử, không đụng vườn chính.

## 5. Quầy Bến Cũ ở mốc 04–05

**Dùng sạp hiện hữu.** Chọn thẻ **Bến Cũ** hoặc nhấn B tại Dì Mận. Giữ mua bán là mặc định. Dùng W/S chọn dòng, A/D đổi số lượng, Enter xác nhận, kèm nút chuột tương ứng. Bảng có hai phương án, số đang sở hữu, số đã góp, thiếu bao nhiêu và giá trị nếu bán hôm nay. Nút xác nhận ghi rõ hành động. Bấm phải hoặc Esc quay lại, không tự góp.

| Trạng thái | Cho phép | Bất biến phải kiểm tra |
|---|---|---|
| Chưa góp | Xem hai đường, chọn loại và số lượng | Chỉ khóa đường khi góp thành công lần đầu. Không lấy sẵn đồ khỏi túi. |
| Góp dở | Góp thêm, rút một phần, trả hết để đổi đường | Không nhận quá số thiếu, không tự chọn đồ thay thế. Đổi đường hoàn đúng loại và số lượng, không hoàn giá bán. Không đủ sức chứa khi trả thì giữ nguyên. |
| Đủ hàng | Xem quầy sau sửa, chọn màu xanh lá hoặc xanh nước, xác nhận riêng | Chưa chốt vẫn rút được. Hủy giữ nguyên giỏ góp. Lưu lỗi không tiêu hàng hoặc mở thưởng. |
| Đã sửa | Đổi màu, chọn một hình cây tự thu hoặc cá tự bắt, bỏ hình | Chốt vật liệu, đổi diện mạo và quyền trưng bày cùng một lần lưu. Không nhận lại vật liệu, không tiêu hàng thật để đổi hình. Không cần tồn kho, không tăng chỉ số. |

**Ba ca bắt buộc** — Góp 2 trong 6 cà rốt rồi bán hết phần còn lại và rút 2 củ. Đổi từ đường cá sang rau sau khi góp 1 diếc rồi mở lại. Chặn ghi khi xác nhận cuối, thử lại và bấm lặp. Trong mọi ca, một món chỉ có thể ở túi, ở quầy chờ chốt hoặc đã tiêu. Rút đồ không mở dấu nghề. Góp không cộng thu nhập. Áp dụng cùng quy tắc khi sau này có bếp và ao.

**Thiết kế để người chơi thấy kết quả** — Dùng lớp bạt đổi màu, một vị trí biểu tượng trên quầy và một lời cảm ơn. Không thêm nền chiếm đất hoặc thay va chạm của sạp. Màu và hình còn nguyên khi qua mùa, khi mở lại và khi bán hết hàng. Tắt tiếng vẫn biết đã xong. Chưa thêm lễ hoàn thành ba công trình.

## 6. Cách quyết định giữ, sửa hay dừng

**Mẫu thử cùng điều kiện** — Sao chép một hồ sơ thử đã tự bắt rô và diếc, còn thiếu đúng một diếc cho đường cá, có luống thấp trống trong tầm và sẵn một việc đáng làm với luống đó. Chọn ngày khô ráo trước lượt thả đầu, chưa nộp gì, có sẵn 4 rô và 1 diếc ở cả bốn bản. Giữ cùng giờ, thời tiết, giá, tiền, dụng cụ và lượng hàng. Không tạo trước tiến độ góp ở lượt thiếu quầy. Nếu đưa hàng vào quầy ở một lượt thì phải trừ cùng lượng khỏi túi. Dùng bản thử tách biệt, không cần thêm menu thử nghiệm vào game chính.

| Lượt | Bèo | Quầy | So với lượt nào và quan sát gì |
|---|---|---|---|
| A | Không | Không | Thói quen gốc. Người chơi xem sổ, giữ hàng hay bán hết? |
| B | Có | Không | So A. Khi chưa có đơn, có ai tự dành đất để nhắm cá không? |
| C | Không | Có | So A. Quầy có thay đổi giờ câu, cách gieo, giữ hay bán hàng không? |
| D | Có | Có | So C để biết giá trị của bèo khi có quầy. So B để biết quầy có tạo lý do nhắm cá. Chỉ thử nếu còn giữ mẫu bèo. |

- Chạy A và B ở 03, C và D ở 06. Mỗi lượt 12 phút thực. Không giới thiệu đáp án hoặc nhắc họ phải sửa quầy. Đảo thứ tự khi có người thử tiếp theo để giảm ảnh hưởng của việc đã biết đường. So hai lượt chỉ khác một yếu tố. Ghi số lần thả, hụt, sai loài, ngủ và số phút tới khi gặp đúng cá. Một lượt ngẫu nhiên thuận lợi chưa chứng minh hiệu quả. Sau đó thử lại một lượt không có sẵn cá để loại ảnh hưởng của việc chỉ thiếu một con.
- Thử thêm vườn mới 15 phút không hướng dẫn. Nếu muốn bán mà mất trên 3 phút vì lạc đường hoặc không biết nút, sửa chỉ dẫn trước. Hỏi vì sao chọn cống, phần nào là tiền đã nhận, phần nào là hàng chưa bán. Ngày đầu tháng gặp hạn còn nhận ra đã sang tháng 2 không?
- Thử người làm vườn và người chuyên câu riêng, cùng vốn, cùng quy tắc bán, ghi cả lần đi sạp, tối đa 7 ngày game ở lượt so tốc độ. Tách giá trị cây cho sẵn. Tính chênh ví chia số phút thực, ghi riêng thời gian chăm, thời gian chờ, tồn kho, vật liệu góp và vốn đầu. Nếu một nghề hơn gấp đôi và người chơi thấy bị ép đổi nghề, chỉ chỉnh một tham số rồi đo lại.
- Thử vườn tháng 2 đã mua bình và còn dư tiền. Cho chơi 10 phút sau khi sửa quầy, không giao thêm việc. Hỏi “Nếu mở lại ngày mai, bạn định làm gì?”. Thử đóng game 48 giờ trên đồng hồ giả, quay lại trong 3 phút. Kiểm tra cỏ, cà chua, cây mùa, cây rừng, bèo, đơn góp và lịch vẫn theo đúng đồng hồ.
- Chỉ có một người phát triển thì có thể tự chạy đủ kịch bản. Ghi rõ **tự thử**, **tự động** hoặc **người mới**. Không thu dữ liệu trực tuyến. Không dùng kịch bản tự động để kết luận về sở thích.

| Phần | Giữ khi | Sửa hoặc dừng khi |
|---|---|---|
| Bèo | Có người tự nêu được việc phải từ bỏ trên luống, chủ động chọn dùng hoặc bỏ qua theo mục tiêu. | Luôn chiếm một ô vô giá trị rồi ngủ, hoặc không ai hiểu bèo tác động ở đâu. Sửa tín hiệu trước. Nếu vẫn chỉ thêm thao tác, bỏ mẫu. |
| Quầy | Có người đổi kế hoạch trước khi giao, tự quay lại xem bến hoặc đổi hình sau khi hoàn thành. | Chỉ nộp đồ dư thì giữ một quầy, không xây mái và biển. Thử đúng một thay đổi về yêu cầu, dừng mở rộng nếu vẫn vậy. |
| Độ bền | Tải lại được các mốc đang làm và đã làm. Không mất, nhân đồ, thu hai lần hoặc chặn lối. | Bất kỳ lỗi nào về đồ, tiền, đường đi hay tệp lưu đều ưu tiên trước nội dung mới. Ghi lại test tái hiện. |

**Phiếu cho mỗi lượt** — Loại người thử / bản và lịch / mục tiêu tự chọn / số phút / số ngày và lần ngủ / xu đầu và cuối / hàng bán, góp, rút, tồn / luống đã dùng khác đi / cá hụt và sai loài / thao tác khó hiểu / lý do quay lại. Sau 06 ghi một dòng kết luận riêng cho từng tính năng, kể cả trường hợp chưa đủ dữ liệu.

## 7. Ranh giới kỹ thuật khi được duyệt triển khai

- **Chỉnh trong Godot 2D.** Tận dụng [world.tscn](game/world.tscn), [plot.tscn](game/plot.tscn) và [hud.tscn](game/hud.tscn). Dấu bèo và điểm trưng bày là node có thể chọn, bạt là lớp hình riêng. Bảng góp dùng Control và Button, có thể tách thành scene nếu cần chỉnh độc lập. Không vẽ sạp thứ hai hoặc đổi tọa độ va chạm. Kiểm tra 1280 × 720 và 1920 × 1080 bằng chuột, phím và khi tắt tiếng.
- **OOP và SOLID vừa đủ.** [Điều khiển](game/farm.gd) chuyển yêu cầu từ phím hoặc chuột. [Phiên](game/farm_session.gd) kiểm tra, cập nhật túi và phối hợp trạng thái. Bèo giữ luật đối tượng của nó, tiến độ quầy chỉ biết đường, định mức, số đã góp và trạng thái hoàn thành. [Sổ cá](game/fish_book.gd) cung cấp loài đã gặp. [Giao diện](game/overlay.gd) đọc dữ liệu để hiển thị. Không thêm lớp cơ sở cho mọi NPC hay viết lại hệ thống đồ trước khi cần.
- **Bẫy của dữ liệu hiện tại.** Túi đếm theo mã vật phẩm. `harvested` chỉ cho biết những loại đã thu, không đủ chứng minh tổng số ô từng thu để mở bản đồ 2. Sổ chỉ ghi lần bắt đầu tiên, không cho biết lần thả đầu hôm nay hay hai lượt sáng và chiều. Khi cần đếm, ghi từ sự kiện thành công của phiên, tránh suy ngược từ đồ tồn. Cập nhật lịch sử và hàng cùng một giao dịch.
- **Lưu và phục hồi.** Thử nghiệm dùng bản sao thư mục riêng. [Save v13](game/save_data.gd) là đầu vào, không thay save thật khi chỉ xem. Khi phát hành có trạng thái mới, tăng phiên bản có đường đọc v13 và các bản P1a cũ còn hỗ trợ. Mặc định chưa đặt bèo, chưa góp, không mất tiến độ cũ. Chỉ tăng khi cấu trúc đổi, không ấn định mỗi mốc một phiên bản. Khi chỉ có bản nháp, quyết định đặt lại vườn thử không có nghĩa là xóa hoặc đổi vườn v13 của người chơi. Giữ P0 độc lập. Không mở tệp mới bằng bản cũ, giữ bản sao trước nâng cấp.
- **Trạng thái tối thiểu.** Bèo cần ngày, dấu đã thả, vị trí, loài và đã dùng hay chưa. Quầy cần đường góp, số đã nhận theo từng loại, trạng thái sửa, màu và hình. Bác số âm, vượt định mức, trộn hai đường, hình chưa mở, bèo sai ô hoặc sai ngày. Khi đã sửa chỉ giữ dữ liệu cần để dựng lại kết quả. Không lưu sprite hoặc chuỗi chữ giao diện.
- **Thử lỗi trước khi sửa.** Bổ sung ca đúng một hành vi, xác nhận lỗi hoặc thiếu chức năng rồi mới sửa. Khi [kho lưu](game/save_store.gd) từ chối ghi, khôi phục đồng thời túi, quyền nhận cá, quầy và phần thưởng. Thử hỏng tệp chính, chặn ghi dự phòng, thoát giữa bảng, nhấn Enter cùng lúc bấm chuột và bấm lại sau khi thử ghi. Chỉ phát hiệu ứng hoàn tất một lần sau khi ghi thành công.
- **Kiểm tra phát hành.** Giữ 30 bộ đến P1b-05, gồm cả xác nhận sửa quầy và khôi phục giỏ. Kiểm tra nghỉ qua 120 giây, 4 giờ, 8 giờ, 12 giờ và mốc ngày 28. Đo lại vườn đầy như [P1a-12](P1a-12.md), ít nhất 20 lần lưu, quan sát cả khung chạm dụng cụ, tự lưu, góp và rút. Ghi P95, cực đại, dung lượng dưới 1 MiB và số node sau khi lặp mở bảng. Nếu tụt rõ so với cùng máy và cùng cảnh, đo nguyên nhân trước khi tối ưu.
- **Kỷ luật phạm vi.** Mỗi nhánh làm việc chỉ chạm phần đã duyệt. Không đóng gói save, cấu hình riêng, công cụ AI hoặc tệp thử vào bản Windows. Kiểm tra giấy phép trước khi dùng thêm tài nguyên. Ưu tiên tái sử dụng thành phần có sẵn, không phát sinh phí.

## 8. Việc còn mở sau rà soát

| Nhóm | Trạng thái và lúc xem lại |
|---|---|
| Y01, Y06 · Cống và cà chua | Có mô phỏng, thiếu người thử. Đo ở 01 và 06, không chỉnh cùng lúc với quầy. Xem lại trước 08 và 14. |
| Y02 · Túi | Đã phân nhóm ở P1a-09. Chỉ thử thêm phân trang nội nhóm khi phát sinh loại đồ vượt chỗ. |
| Y03, Y07, Y08, Y09 | 02 thử vùng câu và tháng. 03 thử bèo. 06 đo ghi lưu. Tiếp tục theo dõi khi thêm rào và cây quả. |
| R01, R02, R03, Y05 | Đã duyệt hướng trồng rừng vượt 5 cây, khai hoang và công dụng gỗ. 07 đã có hạt và rào. Gỗ cho chuồng, công trình, thuyền ở P2. |
| Y04 · Dịch vụ và kỷ niệm | Đo 6 và 9 ô với bình 3 ô. Nếu chăm thường lệ vẫn hơn 90 giây, thử giảm thao tác miễn phí trước. Dịch vụ 12 xu/3 ô/vụ và bảng kỷ niệm 120 xu sau biển tên mới là giá thử. Không thêm cả hai một lượt. |
| Ý cũ ngoài sổ | So hai hạt cạnh nhau nếu bảng hiện tại khó đọc. Hoãn đổi rau cá lấy quà vì dễ lẫn với góp quầy. Mồi nhắm loài 4 xu/lần bắt thành công, +2 trọng số, không cộng mồi hiếm hay dùng cùng bèo, thử ở 12–13 khi có lý do tìm loài. Không thay đổi lịch Đông để thêm nước tan trước khi thử bèo. |
| Nội dung sau quầy | Mái chờ, biển tên, nhật ký một dòng mỗi mùa và thử thách tự chọn ở 15. Thử lần lượt thu 3 rau trong mùa, giữ nước không hụt và câu cá ruộng, bắt hai loài ở hai buổi. Ghim thử thách không được ghi đè ghim cá. Không tăng sức mạnh hay khóa tiến triển bằng việc này. |
| R04 và P2 | Ao đào có nguồn nước, cá sống, thịt, trứng, cá hiếm và cá cảnh. Một gà trước khi thêm vịt, bò, heo và nâng sức chứa. Chốt cách thu thịt, nguồn trứng, món trứng, vũ khí và hiệu lực chiến đấu sau khi có ải. Thử một quái trước, trần 5 loại. |
| Cầu, thuyền và hai bản đồ | P2 chốt đường góp cầu cho người chơi một nghề. Cầu Lau mở bãi đông nội vùng. Chủ bến bán thuyền để chèo và câu ở bản đồ 1. Đi bản đồ 2 cần đồng thời có thuyền, hoàn thành mục tiêu nông trại và vượt ải đầu. Kiểm tra 8 tổ hợp và đường về miễn phí. Mục tiêu 10 ô còn là ví dụ, không tự suy ra lịch sử của save cũ. |
| P3 và P4 | Điểm lặn đầu tiên sau khi có lý do giữ cá hoặc kỷ vật. Thử LAN hai người trên bản sao thế giới, sau đó mới xét kết bạn qua mạng và Android. Chưa cam kết chi phí vận hành trực tuyến. |

Đối chiếu [sổ đề xuất](SO-DE-XUAT.md), [thử gameplay](THU-GAMEPLAY.md), [kinh tế](TIEN-TRINH-VA-KINH-TE.md), [rà soát v0.3](RA-SOAT-V03.md), [kỹ thuật](THIET-KE-KY-THUAT.md) và [mỹ thuật](THE-GIOI-VA-MY-THUAT.md). Nếu số liệu cũ mâu thuẫn với bản chơi, ưu tiên kết quả tái hiện được và quyết định gần nhất của chủ dự án.
