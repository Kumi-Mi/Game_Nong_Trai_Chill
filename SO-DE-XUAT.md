# Nông Trại Chill · Sổ đề xuất

Đọc sổ này khi bắt đầu và kết thúc mỗi mốc P. Sau mỗi tính năng, ghi đề xuất mới kèm lý do, cách thử, mốc xem lại và trạng thái. Khi người chơi chốt, chuyển quyết định vào GDD và cập nhật dòng tương ứng. Chỉ đánh dấu đã làm khi có bản chơi hoặc test xác nhận.

## Đã duyệt hướng thiết kế

| Mã | Ý tưởng và lý do | Lúc xem lại | Kiểm tra khi triển khai |
|---|---|---|---|
| R01 | Mở rộng rừng vượt số cây ban đầu. Hiện có 5 cây trưởng thành, mỗi cây chỉ hoàn 1 hạt. Cần nguồn hạt bổ sung. | P1b, khi làm chợ hoặc thương nhân. Chốt mua hạt, cơ hội rơi thêm hoặc kết hợp. | Từ 5 cây tạo được ít nhất 6 cây cùng tồn tại, lưu và mở lại. Cho trồng tiếp khi còn đất hợp lệ và lối đi. |
| R02 | Dùng gỗ xây chuồng, nâng công trình, chế tạo hàng rào và sửa thuyền. | P1b thử hàng rào, P2 thử chuồng và thuyền. Chưa chốt lượng gỗ và xu. | Xem trước vật liệu, hủy không mất đồ. Chặn hàng rào khóa lối. Không tính sửa thuyền thành điều kiện mở bản đồ 2 mới. |
| R03 | Khai hoang ở cả hai bản đồ. Bản đồ 2 chủ yếu là rừng. Chặt, dọn gốc, cào rồi cuốc để mở vườn hoặc trồng rừng trở lại. | P1b thử mở rộng rừng bản đồ 1, cuối P2 dùng lại luật cho bản đồ 2. | Giữ lối cập bến và quay về. Lưu riêng phần rừng đã chặt của từng bản đồ. Đất đã dọn và lấp chỉ mọc cỏ. |
| R04 | Đào ao, dẫn nước và nuôi cá ở cả hai bản đồ. | P2 thử một ao ở bản đồ 1 trước khi nhân rộng. | Kiểm tra nguồn nước, lối đi và đường về. Thử ao thiếu nước, đào rồi tải lại, chặn lấp ao khi còn cá. Chốt luật kênh trước khi viết code. |

Các mốc trên là lịch đề xuất. Đợt giao diện P1a-08 chưa thêm giao dịch hạt rừng, tiêu gỗ, đào ao hoặc bản đồ 2.

## Chờ xem xét

| Mã | Đề xuất | Căn cứ và phép thử | Xem lại |
|---|---|---|---|
| Y01 | Giữ nguyên thưởng cá trong lúc thử giá mới. Nếu luôn dùng phù sa cho bí, thử bảo vệ một lần thiếu nước thay cho cộng sản lượng. | [Thử gameplay](THU-GAMEPLAY.md) và [P1a-08](P1a.md). Cùng lịch, số cá và tiền hạt, đo chênh lệch giữa Xả và Giữ theo từng mùa. | Sau P1a-09, tổng kết P1a-12 |
| Y03 | Thử cho một ô mương đổi công dụng ngoài ngày mưa. | [Thử gameplay](THU-GAMEPLAY.md). Xem người chơi có quay lại cống khi trời êm hay chỉ thấy thêm việc. | Đã thử ở [P1b-03](P1b-03.md), xem lại ở 06 |
| Y04 | Cân nhắc thuê chăm ba ô cùng vụ, bảng kỷ niệm tại bến. | [Kinh tế §2.1](TIEN-TRINH-VA-KINH-TE.md). Đo công tưới sau khi đã có bình 3 ô trước khi thêm dịch vụ. Thử bảng khi đã mở bến. | Sau quầy P1b và bến P2 |
| Y05 | Ưu tiên thử nguồn hạt mua được với giá cố định. | Rơi ngẫu nhiên có thể khiến người muốn trồng rừng phải chặt cây liên tục. So thời gian để có cây thứ sáu bằng hai cách trước khi chốt. | Cùng R01 |
| Y06 | Đo lãi cà chua theo phút chơi và số lần quay lại vườn trước khi thêm cây đếm phút. | Chăm đủ, chưa tính phù sa, mỗi vụ lãi 1 xu ngoài mùa Hạ hoặc 3 xu mùa Hạ. Mở túi vẫn chạy giờ thực trong khi lịch dừng nên 6 vụ mỗi ngày chỉ là ví dụ khi chơi liên tục. So sánh với ngô trên cùng diện tích. | Trước khi mở rộng cây và tổng kết P1a-12 |
| Y07 | Người chơi có tự tìm được giờ thuận lợi và phân biệt cầu với bờ hồ khi nhắm cá lóc? | P1b-02 hiện vùng khi cầm cần và trong lượt câu, chỉ gợi ý Space khi thả được. Theo dõi cách tìm khoảng giờ trước khi thêm trê và mè. | Đã thử kỹ thuật, chờ người chơi |
| Y08 | Người chơi có nhận ra tháng mới khi thời tiết bất lợi? | P1b-02 hiện tháng cạnh ngày để lời nhắc chọn cống hoặc tưới vẫn đủ chỗ. Đã thử tháng 2 có mưa và hạn. | Đã thử kỹ thuật, chờ người chơi |
| Y09 | Ưu tiên thử giảm khựng khi lưu trước khi tăng số công trình. | [P1b-06](P1b-06.md) đo 266 luống, P95 khung tưới 45,82 ms và tự lưu 46,44 ms. Đo riêng từng bước ghi tệp, giữ kiểm tra toàn vẹn, chống ghi đè và thử lại khi lỗi. | Đã đo, chưa đổi cách ghi. Chờ duyệt thử tối ưu riêng. |

Những mục hồi cứu dựa trên tài liệu trong kho và các trao đổi còn lưu. Danh sách này có thể thiếu ý tưởng từng nêu miệng.

**Theo dõi Y01 sau P1a-09.** Mỗi phần phù sa dùng cho bí có thể đáng 19–25 xu nếu chăm đủ, so với 5–7 xu khi dùng cho cà rốt. Giá còn tùy ngày bán và bí chiếm đất 3 bước. Tới P1a-12, thử cùng lịch, số cá và thời gian sử dụng đất trước khi quyết định đổi thưởng.

## Rà soát cuối P1a

- **Y01, Y06** · [Kết quả theo giá của game](P1a-12.md). Giữ nguyên thưởng trong bản này. Phù sa dùng cho bí và cà rốt dẫn tới hai lựa chọn cống trái ngược trong mô hình đã thử. Cà chua có lãi theo phút cao hơn ngô khi chơi liên tục, đổi lại cần quay lại thường xuyên hơn. Chờ quan sát thực tế.
- **Y03, Y07, Y08** · Đề xuất thử riêng ô bèo trước quầy Bến Cũ. Ghi nhận người mới có tìm được giờ câu, phân biệt bờ với cầu và nhận ra tháng mới trước khi thêm chỉ dẫn.
- **Y04, Y05** · Để dịch vụ chăm cây sau quầy. Ưu tiên thử mua hạt rừng khi thực hiện R01. R02–R04 vẫn theo giai đoạn đã ghi ở đầu sổ.

## Theo dõi P1b · Đã duyệt A1, B1, C1

[Kế hoạch P1b](P1b.md) tổng hợp việc còn mở ở mục 8. R01–R04 giữ hướng đã duyệt. Y02 đã xong. Y03 và Y10 được duyệt để thử ở mốc 03. C1 giữ công thức góp quầy cũ cho lượt đầu, phương án đổi vật liệu Y11 và nâng cấp Y12 chưa duyệt.

| Mã | Đề xuất | Điều cần quan sát | Xem lại |
|---|---|---|---|
| Y10 | Thử Y03 trên một luống thấp trống tùy chọn trong tầm bờ câu, nhắm loài đã bắt. | Người chơi có thực sự dành đất cho cá khi được cào thêm luống và ngủ sớm không? Thử cả vườn đã lấp hết ô gốc. | Đã thử kỹ thuật ở 03, cần người chơi ở 06 |
| Y11 | Giữ hai đường góp quầy cũ cho lượt đầu. Nếu chỉ nộp đồ khởi đầu, thử 4 cà rốt và 2 ngô thay cho 6 cà rốt và 2 bắp cải. | Đo lượt đổi kế hoạch trước khi góp, công đi bán, cá hụt và số ngày chờ. Không đổi cả đường cá cùng lúc. | [P1b-04](P1b-04.md) giữ công thức C1. Đợi thử với người chơi ở 06 trước khi đổi. |
| Y12 | Thử nâng cấp đất trên cây theo mùa riêng trước khi quyết định luật cho cây ngắn ngày và cộng dồn với phù sa. | Thêm 1 quả cà chua ngoài Hạ có thể tăng lãi một vụ từ 1 lên 3 xu. Đo hoàn vốn theo vụ và phút chơi cho cả bí, cà rốt và cà chua. | P1b-08 |
| Y13 | Nếu người mới đã mở sổ nhưng khó tìm được ô trong tầm, thử làm sáng tạm thời các luống đủ điều kiện khi chọn loài đã bắt. | Đo số lần nhắm sai sau khi đọc hướng dẫn. Chỉ thử nếu cần và tránh tô kín sân khi có nhiều luống. | Đề xuất sau [P1b-03](P1b-03.md), hỏi lại ở 06 |
| Y14 | Nếu người chơi sửa xong rồi rời đi mà không biết cách treo hình, thử đổi nhãn nút “Bến Cũ” thành “Trưng bày” sau khi sửa. Giữ phím B. | Ở mốc 06, quan sát xem người chơi có tự mở lại sạp, tìm được mục đổi hình và quay ra xem biển hay không. | Đề xuất sau [P1b-05](P1b-05.md), chưa triển khai |

**[Đối chứng P1b-01](P1b-01.md)** · Y08 tái hiện được cả khi mưa đầu tháng. Y07 có ảnh ở cầu tre với ghim cá nhưng thiếu tên vùng đang đứng. Ở mốc 02 đã thử từng nhãn riêng, giữ chỉ dẫn chăm cây và ghim. Chưa có ý kiến của người mới để kết luận mức độ khó hiểu.

**[Sau P1b-06](P1b-06.md)** · Y10 giúp rõ khi chỉ thiếu một diếc, lợi thế nhỏ khi túi cá trống. Giữ một quầy và công thức Y11 hiện tại. Chưa có bằng chứng để đổi giá, thêm dịch vụ Y04, tô luống Y13, đổi nhãn Y14 hay xây tiếp Bến Cũ. Thử người mới trước khi quyết định. Xem lại Y12 trước khi duyệt nâng đất.

## Đã thực hiện

- **Y02 · P1a-09** · Bốn nhóm túi, giữ lựa chọn từng nhóm khi chuyển bằng chuột hoặc Q/R. Đã thử hiển thị 720p và [kiểm tra số lượng, giá, chuyển nhóm](game/tests/seasons.gd).

- **P1a-08 UI** · Thanh 6 ô dùng chung trong sân và túi, lưới vật phẩm, chuột cho các thao tác thường ngày và giỏ thu hoạch trong suốt. Theo dõi [bài thử chuột](game/tests/pointer.gd).
