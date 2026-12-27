# Nông Trại Chill · Thế giới và mỹ thuật 0.3

[Mở sơ đồ và đổi hướng nước](BAN-DO.html) · [Luật chung](PLAN.md) · [Mốc nghề và kinh tế](TIEN-TRINH-VA-KINH-TE.md) · [Nguồn và giấy phép](NGUON-VA-CONG-CU.md)

## 3. Một bản đồ trên cạn, một điểm lặn

**Phản biện.** Thêm một vùng chỉ vì đất cho nhiều rau hơn sẽ kéo dài đường đi và việc tưới. Làm riêng một bản đồ cho từng mùa còn nhân công sửa va chạm và đường đi. Giữ một thung lũng nhỏ, mở dần bờ đông. Cầu mới thay đổi cả cách vận hành cống bên nhà. Vùng dưới nước mới cần cảnh riêng vì đổi cách di chuyển và mục tiêu.

### 3.1. Mặt bằng

Dùng lưới 64 × 36 ô, mỗi ô 16 × 16 px, tổng 1.024 × 576 px. Gốc ở góc trên trái, x tăng sang phải, y tăng xuống dưới. Mặt bằng trên trang HTML có các nhãn phóng to. Tọa độ dưới đây là điểm đứng tương tác dự kiến trên đường khô, không phải kích thước sprite. Mọi đối tượng cần kiểm tra va chạm khi dựng cảnh thật.

| Khu | Điểm tiếp cận (x, y) | Vai trò và tuyến đi | Mốc |
|---|---|---|---|
| Sân nhà | (9, 12) | Điểm xuất hiện, bảng lịch và ngủ ngay ở cửa. Chưa làm nội thất. | P0 |
| Sạp Dì Mận | (9, 16) | Đi xuống 4 ô để bán món đầu. Góp bến ở cùng sạp, có tab riêng. | P0, thêm tab P1b |
| Cầu tre | (11, 23) | Đi mép phải sạp ra mương. Câu cá miễn phí cả năm. Không phải cầu mở khóa. | P0 |
| Vườn nhà | (18, 15) và (18, 19) | Bờ cao và bãi thấp, mỗi khu 12 ô, chia thành hai cụm 3 × 2. Chừa lối giữa hàng, ô bèo nằm cuối hàng thấp gần cống. | P0, ô bèo P1b |
| Cống | (29, 19) | Có thể đọc dự báo ngay trên đường giữa hai luống. Chọn nước ngay tại đây. | P0, thêm nhánh P2 |
| Ao và chuồng | (25, 11) và (17, 11) | Quay về trên đường phía bắc vườn. Chưa mua thì vẽ cỏ, không có bảng nhắc mua. | P2 |
| Đầu Cầu Lau | (31, 15) | Xem hai cách sửa cầu, rẽ nhánh lên ải bằng tương tác chủ động. Bảng nằm dưới đường sang cầu để không chặn lối. | P2 |
| Ải bùn | (30, 8) | Vào từ nhánh phía bắc. Quái không vượt ranh. Cổng trở về đứng ngoài vùng gây sát thương. | P2 |
| Bãi Phù Sa | (51, 12) | Qua Cầu Lau đến 3 ô đất được bồi tự nhiên. Đặt biển chỉ hướng về cống. | P2 |
| Bậc đá | (51, 19) | Nằm ở bờ đông. Từ chối lặn thì vẫn đứng trên bờ. Hết hơi hoặc thoát sớm trả về cùng điểm. | P3 |

Từ P0 chỉ dựng sân, sạp, cầu tre, 24 ô, cống và một đoạn bờ. Bản thử 40 × 22 ô đi lại dành rừng phía tây và bến thuyền ở phía nam, tách khỏi cầu tre. Tọa độ tổng thể 64 × 36 chỉ phục vụ quy hoạch. Phần ngoài khung chơi phủ cây và nước. Ở P2 mở rộng cùng bản đồ về đông. Camera 640 × 360 px thấy 40 × 22,5 ô. Có thể nhìn cả sạp lẫn vườn ở sân nhà. Tấm hình mừng hoàn thành bến chỉ cần đưa camera về giữa sạp và vườn. Không cần thêm hệ thống cắt cảnh.

**Giới hạn đi lại.** Với vận tốc thử 4 ô/giây, tuyến sân → sạp → cầu tre → hai luống → cống → sân đặt mục tiêu tối đa 80 ô, tức 20 giây đi thuần. Chừa đường tránh sạp, bảng sửa cầu và hàng cây rộng tối thiểu 2 ô. Mục tiêu sân đến bãi mới dưới 15 giây. Nếu thất bại thì dời bảng và thu gọn đường trước khi làm dịch chuyển nhanh. Lối bắt buộc không qua vùng quái. Thử cả khi mở cửa sổ bán hàng, tải lại và đi lúc trời mưa.

### 3.2. Quyết định tại cống sau khi sửa Cầu Lau

| Chọn đúng một vào ngày mưa | Bãi cũ | Bãi mới | Nơi bắt hai cá thưởng | Bồi thêm vào sáng sau |
|---|---|---|---|---|
| Xả ra sông, mặc định | Ẩm | Ẩm | Không | Không |
| Giữ ở bãi cũ | Ngập | Ẩm | Bãi cũ | Một phần cho bãi cũ nếu còn chỗ |
| Dẫn sang bãi mới | Ẩm | Ngập | Bãi mới | Không, bãi mới vốn có +1 |

Trước khi mở cầu chỉ có hai hàng đầu. Bờ cao luôn đủ nước khi mưa. Bãi mới vẫn ẩm khi hạn và cần phủ rơm khi rét như bãi cũ. Không gieo vào nơi đang ngập. Khi chưa chốt, muốn gieo tại bãi nào thì chọn hướng không làm bãi đó ngập. Khi ngủ hoặc khi offline làm chín cây trên một trong các bãi mà chưa chốt, mặc định xả. Không có hai lượt thưởng riêng cho từng bãi.

Để tránh đổi luật giữa một ngày mưa, thanh toán sửa cầu hôm nay, mở lối và hướng cống mới **từ sáng ngày game kế tiếp**. Lưu trạng thái đang sửa để không bị thu tiền lại. Cầu ở trạng thái đang sửa vẫn chặn qua. Khi hướng nước đã khóa, hiện biểu tượng ở cả cống và bãi nhận nước. Điểm câu bãi nằm trên đường khô cạnh luống, không yêu cầu bước xuống nước.

Ví dụ bãi cũ có hai ô bắp cải sắp thu, bãi mới chưa gieo và chưa cần gieo hôm nay. Xả giữ rau nhưng mất hai lượt thưởng. Dẫn sang bãi mới giữ rau và có thể lấy 10 xu. Nếu bên đông đang có ba ô bí còn lớn, ngập có thể làm mất 66 xu ở giá chuẩn. Đảo lại, bãi cũ đã thu xong còn bên đông đầy bí, giữ ở bãi cũ có lợi. Nếu cả hai bãi đều đầy cây giá trị cao thì xả. Nếu người chơi luôn chọn bỏ trống bãi đông, hãy đo giá trị vụ bị lỡ trước khi tăng thưởng.

### 3.3. Lặn có một việc riêng

Một cảnh đáy ao 24 × 14 ô, một lối vào, hai nhánh cùng dùng một cụm đá và bóng cá. Nhánh gần có cá giống dùng được ở ao hoặc bán như cá thường. Nhánh xa có một mảnh gốm hoa sen để trưng ở bến. Một chuyến chỉ mang 1 món. Đã lấy mảnh gốm thì lần sau nhánh xa có cá khác loài, không nhân kỷ vật. Một đồng hồ hơi 40 giây trong lúc đang điều khiển. Đồng hồ ngày vẫn chạy, cảnh báo trước khi lặn sát giờ về nhà. Về nhà vì 22 giờ giữ món đã bắt. Nếu tải lại giữa chuyến, trở về bậc đá với đúng món đã ghi nhận, không tạo hai bản.

Nếu P2 chưa có ai muốn giữ cá hoặc trưng bày, dừng ở bậc đá. Không cần tạo vùng lặn chỉ để thêm một cách bán cá cho cùng NPC.

## 4. Quy chuẩn hình ảnh để một người có thể hoàn thành

**Phản biện.** Ba gói miễn phí có thể khác độ dày nét, tỷ lệ đầu, hướng sáng và độ bão hòa. Quyền sử dụng cũng cần kiểm tra riêng. Một cảnh mẫu được duyệt quan trọng hơn một thư mục hàng nghìn hình chưa dùng.

### 4.1. Phong cách và phản hồi

- Chibi nhìn chếch từ trên xuống, thấy mái và mặt trước nhà. Nhân vật 16 × 24, đầu khoảng nửa chiều cao, điểm neo giữa hai chân, bóng dẹt dưới chân. Ánh sáng trên trái, viền ngoài 1 px xanh đậm, bóng đổ xuống phải. Giữ tỉ lệ gốc của nhân vật nền nếu phải đánh đổi với việc vẽ lại cả bộ.
- Dùng 8 màu chính trong [sơ đồ](BAN-DO.html). Chữ và nét #203D34 trên nền sổ #FBF8EC. Cỏ #B7D693, tán #7EA368, nước #82C6CE, đất #C3946B, đường #EED5A2, điểm chọn #F5C174. Màu vàng luôn có nét đậm. Dùng thêm tối đa hai sắc sáng tối cho mỗi vật. Riêng cà rốt, phao chìm và cảnh báo dùng cam đỏ để dễ thấy.
- Ô vừa ẩm có đất sẫm và dấu giọt. Khô có vết nứt. Ngập có gợn chéo. Rét có bông tuyết. Cây chín có dấu giỏ. Dùng chữ ngắn khi chọn ô. Người không phân biệt màu hoặc tắt tiếng vẫn nhận ra thay đổi. Lúc câu, phao chìm đi kèm hai vòng lan và tín hiệu bấm.
- Mỗi mùa đổi màu một lớp lá và một vật nhỏ. Xuân có nụ, Hạ có cụm cỏ sáng, Thu có lá vàng, Đông có sương trắng ở mép. Thời tiết là lớp độc lập, không phủ màu lên chữ và nút. Ví dụ mùa Đông ngày êm có sương trên lá nhưng chỉ ngày rét mới có bông tuyết trên đất. Mưa có thể giảm chuyển động.
- Giao diện ở lớp riêng. Góc trái trên ghi mùa, ngày, giờ. Góc phải là xu và dự báo. Dưới màn hình chỉ có dụng cụ đang cầm, gợi ý tương tác. Sổ mở bằng phím hoặc nút, không bắt rê chuột. Ở 1280 × 720 nhắm chữ nội dung tối thiểu 18 px hiển thị. Thử chuỗi “Bãi Phù Sa · Đất ẩm · Đổi hướng nước · 1.234 xu”. Kiểm tra thêm 1920 × 1080. Không kéo méo hình ở màn khác tỷ lệ.
- Cống hiển thị từng hàng lựa chọn, các ô bị ngập, số sản phẩm mất, thưởng tối đa, phù sa ngày sau. Chỉ ghi mất rau đã tính được, không hứa giá bán tương lai. Xác nhận khóa lựa chọn. Có thể đóng khi chưa chọn.

### 4.2. Danh sách sản xuất theo thứ tự

| Nhóm | Lấy và dùng lại | Phần tự làm hoặc chỉnh | Điều kiện cho qua |
|---|---|---|---|
| P0 · Người và cảnh | Timbervale, chọn 1 nhân vật, nhà, hàng rào, nước, đường, cầu. Dùng tối đa 4 hướng × 2 trạng thái × 4 khung cho người. | Dì Mận đứng yên, dùng chung dáng người với khăn và màu áo khác. Quầy từ gỗ và mái sẵn có. | Nhìn hình bóng phân biệt người chơi và NPC, chân không trượt hay bị chìm. |
| P0 · Vườn | Cookomn, chọn cà rốt và bắp cải, tối đa 4 giai đoạn mỗi cây. 1 cuốc và 1 bình tưới. | Một nền đất và lớp ẩm/ngập, tay quay 2 trạng thái, một cần tre. Dụng cụ đặt riêng trước hoặc sau tay, không vẽ lại toàn thân. | Có thể phân biệt chín, chưa chín và ngập ở kích thước chơi thật. |
| P0 · Nước và chữ | 2 icon cá tự vẽ 16 × 16 phóng 2× trong túi, font Be Vietnam Pro kèm giấy phép. | 1 bóng cá dùng chung, 1 phao nổi và chìm, vòng nước, sáu dấu nhỏ gồm giọt, ngập, giỏ, cá, xu và chọn. | Chơi câu không tiếng, chữ không mất dấu, không phải phóng icon cá lên bản đồ. |
| P1a | Thêm ngô, bí, 2 cá từ cùng nguồn | Nứt đất, tuyết, rơm, ký hiệu phù sa và 4 điểm nhấn mùa | Đọc được 4 mùa và phân biệt ngày êm với ngày bất lợi bằng hình và chữ. |
| P1b | Ghép lại gỗ, mái, icon túi | Bèo, bảng, bạt đổi màu và 1 vị trí trưng bày | Chỉ vẽ mái thứ hai khi quầy đầu thực sự được dùng. |
| P2 | Dùng lại đất, nước và cầu. Chọn 1 gà từ Farmyard Lite nếu phù hợp. | Cầu hỏng/đang sửa/đã thông, 1 quái bùn 2 khung, chuồng, cống thêm mũi tên và màu đất bồi | Không thêm bộ địa hình mới. Mặc định cả hai bãi phân biệt được. |
| P3 | Bóng cá, đá và khung trưng bày cũ | Kính lặn gắn đầu, bọt, vợt và 1 mảnh gốm | Chỉ sản xuất khi đã duyệt hoạt động lặn. |

**Giới hạn P0.** Ba gói mỹ thuật chính và một font. Không cần tạo ảnh hay video trả phí. Nếu trái phong cách, giữ người và cảnh Timbervale, tự vẽ lại hai icon cá hoặc hai cây bằng Pixelorama trước khi xem xét thêm gói thứ tư. Nếu giấy phép không rõ thì không nhập tệp. Dùng ô chữ tạm trong bản thử. Ghi nguồn và điều kiện phân phối theo [sổ nguồn](NGUON-VA-CONG-CU.md). Sơ đồ là tài liệu quy hoạch, chưa kiểm nghiệm các hình khi ghép thật.

### 4.3. Một cảnh kiểm tra trước khi sản xuất hàng loạt

Dựng một khung duy nhất có nhân vật, Dì Mận, một luống cao, một luống thấp, cống và mặt nước. So ảnh ngày êm với ngày mưa, kiểm tra không tiếng và kiểm tra ở thang xám. Kiểm tra nhân vật đi sau mái, chuyển cảnh, đọc văn bản, chạm cống mà không kích hoạt luống. Nếu khó đọc thì giảm chi tiết cỏ và hiệu ứng trước. Mục tiêu phần thử hình và di chuyển nằm trong 5–8 giờ P0 đã dự kiến. Không mở rộng vẽ mùa trước khi kiểm tra xong.
