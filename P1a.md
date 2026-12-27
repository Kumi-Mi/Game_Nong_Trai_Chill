# Nông Trại Chill · P1a từ vườn hai ngày đến tháng đầu tiên

[Thiết kế đã duyệt](GDD.md#6-hướng-phát-triển-sau-p0) · [Bản Windows P0](P0-15.md) · [Kiến trúc nền](THIET-KE-KY-THUAT.md) · [Chỉnh cảnh trong Godot](HUONG-DAN-GODOT-2D.md)

**P1a-00 đã rà soát trên mã `56df46e`.** Các mục 01–12 là kế hoạch, chưa thay đổi trò chơi. Mục tiêu đầu tiên là mở bản sao của vườn cũ vào sáng ngày 3, thu và bán số rau vừa chín, ngủ tiếp rồi mở lại đúng ngày 4. Sau đó mới thử một tháng đầy đủ và mở rộng diện tích.

## 1. Phạm vi và quyết định

| Đã chốt | Kết quả người chơi cần thấy |
| --- | --- |
| Vườn P0 đã kết thúc | Tiếp tục bằng **bản sao P1a** lúc 06:00 ngày 3. Giữ vườn chính P0, Bãi trống và Bãi đầy độc lập. |
| Di chuyển và thao tác | Đi xuyên luống, gồm cả luống có cây. Cây rừng và công trình vẫn cản đường. Đứng cạnh và hướng về ô cần chăm như P0. |
| 24 ô ban đầu | Được lấp **mọi luống trống**, kể cả 24 ô gốc. Sau 120 giây thực kể cả khi đóng game, đất trở lại cỏ và có thể cào lại. Giữ cao độ và lưu vực. |
| Đất và rừng | 4 cào đất thường → 1 cuốc → gieo → tưới → thu. 5 chặt cây rừng lấy gỗ và hạt, trồng lại ở ô hợp lệ. Chừa một ô theo cả 8 hướng quanh vật cản cố định. |
| Thời gian | 7 ngày một mùa, 28 ngày một tháng. Lịch chỉ tiến khi chơi. Cây mùa vụ giữ luật qua đêm và nghỉ 4 giờ mỗi bước, trần nghỉ chung 8 giờ/ngày. Thử riêng cây ngắn ngày đếm phút cả khi tắt game. |

**Giới hạn P0 cần giữ rõ.** Bản Windows đã vượt qua thử nghiệm tự động. Chưa có lời giải thích từ người chơi mới về Xả và Giữ. Trước khi chốt cân bằng, ghi một lượt không gợi ý theo [mục 4 GDD](GDD.md#4-tiêu-chí-quyết-định-p0-có-đáng-mở-rộng). Ghi thời gian đến lần bán đầu nếu họ muốn bán, dự đoán số rau, lý do chọn cống, khả năng tìm bờ câu và phân biệt tiền thưởng với giá trị chưa bán. Nếu khó hiểu, sửa thông tin trước khi đổi giá. Không coi lựa chọn của kịch bản tự động là sở thích người chơi.

P1a dùng Godot 4.8 Standard, GDScript có kiểu và công cụ hiện có. Chưa đưa vườn quả, nâng cấp đất bằng xu, bếp hay thương nhân của P1b vào đây. Ao, chuồng, chiến đấu và thuyền thuộc P2. Mọi tên tệp mới và phương án kỹ thuật bên dưới là đề xuất.

## 2. Những chỗ phải tách trước khi mở rộng

| Hiện trạng đã đối chiếu | Hướng sửa nhỏ nhất khi đến mốc |
| --- | --- |
| [Garden](game/garden.gd) coi mọi đích tương tác là vật cản. `WOODS` chặn cả vùng 5 × 4. | Tách câu hỏi có đi được, có thể làm gì với ô trước mặt và có được đổi loại đất. Chỉ kiểm tra đường đi toàn bản đồ khi thêm vật cản như cây rừng, không chạy mỗi khung. |
| [SaveData](game/save_data.gd) yêu cầu ngày 1–2, đúng 24 tọa độ và vị trí đứng hợp lệ theo P0. Khi khôi phục chỉ gán lại vào ô đã có. | Giữ bộ đọc P0. Bản mới kiểm tra theo bản đồ, khôi phục **đúng tập ô đã lưu**. Khi hoàn tác cũng phải xóa luống mới tạo hoặc dựng lại luống vừa lấp. |
| [FarmSession](game/farm_session.gd) kết thúc sau đêm 2. [Farm](game/farm.gd) và [Overlay](game/overlay.gd) kiểm tra ngày 2 để bật mưa, cống, bảng ngủ và nhãn 12 ô. | Phiên sở hữu lịch, thời tiết và xử lý chuyển ngày. Giao diện đọc kết quả dự báo, số luống thấp thực tế, hạn mức và trạng thái cống từ phiên. Tách chế độ P0 khỏi lịch dài. |
| [World](game/world.tscn) có bốn viền cụm cố định, 24 đường dẫn giỏ trong hoạt ảnh. [Ground](game/ground.gd) tìm node theo tên tọa độ. | Dùng một scene luống mẫu chỉnh được trong 2D, có cây, trạng thái, giỏ, viền và nhãn thời gian. Giữ 24 instance nhìn thấy trong editor. Khi chơi, đồng bộ theo tọa độ, ẩn ô đã lấp, tạo thêm từ cùng mẫu và cập nhật viền lân cận. Chuyển hoạt ảnh giỏ vào mẫu trước khi bỏ đường dẫn cũ. |
| Tên cây, hình, hạt, giá, danh sách bán và số hàng UI nằm ở nhiều nơi. Kiểm tra túi chỉ chấp nhận hàng mua hoặc bán. | Dùng dữ liệu loài cùng mã ổn định cho chợ, túi, hình, luật và kiểm tra save. Tách vật phẩm hợp lệ khỏi vật phẩm giao dịch để gỗ và hạt rừng lưu được. Tạo hàng UI từ mẫu trong Godot khi vượt số hàng cũ. |

**Luồng thay đổi.** Scene nhận phím qua InputMap, xác định ô và xem trước lý do. Tới marker `contact` của AnimationPlayer, kiểm lại ô và điều kiện. Phiên cập nhật đất, đồ, xu và tiến độ cùng lần. [SaveStore](game/save_store.gd) ghi tệp tạm, đọc kiểm và thay thế như hiện tại. Nếu ghi lỗi, trả lại đầy đủ trạng thái trước đó, thử lại đúng kết quả đã tính. Chỉ cập nhật hình thành công, nhận vật phẩm hay báo thưởng một lần. Giữ ngoại lệ câu cá chốt khi giật đúng rồi mới diễn hoạt kéo về.

## 3. Từ P0 sang P1a an toàn

**Đề xuất tách thư mục.** Giữ `user://farm` cùng hai thư mục mẫu của P0. Dùng `user://farm-p1a` cho vườn dài, có tệp chính và dự phòng riêng. Phiên bản mới dự kiến v5. Không nâng số phiên bản chung rồi ép hai mẫu thử ghi v5. Giao diện P0 vẫn có đường mở mẫu từ kết quả và tùy chọn tiếp tục P1a. Chỉ công bố thao tác nhập khi vườn mới đã chơi và lưu được.

1. Ưu tiên vườn P1a sẵn có. Nếu tệp chính hỏng, đề nghị phục hồi từ dự phòng P1a. Khi có dấu vết bản lỗi, khác thế giới, khác phiên bản hoặc ghi dở, chặn nhập đè. Không âm thầm lấy P0 thay thế.
2. Khi chưa có P1a, chỉ lấy bản chính P0 hợp lệ thuộc `home` đã kết thúc. Dữ liệu thực lưu **ngày 2 lúc 22:00**, `finished=true`. Tạo bản sao trong bộ nhớ. Mẫu và vườn đang chơi dở vẫn theo luồng P0. Nếu P0 cần phục hồi, xử lý ở P0 trước.
3. Sao chép ví, túi, hướng dẫn câu đã nhận, trạng thái từng vụ, giờ lẻ, số lần thiếu chăm và sản lượng đã khóa. Hai lần lớn qua đêm đã được tính. Không gọi lại kết ngày 2, không cộng thưởng cũ, không tự bán. Không suy ra loài từng câu từ đồ đã mua hoặc đã bán.
4. Đặt ngày tuyệt đối 3, 06:00, ngoài sân tại (8,8). Đặt lại cống, lý do xả, thưởng trong ngày và hạn mức nghỉ đã dùng. Dùng giờ nhập làm mốc UTC đầu tiên vì P0 đã dừng ở bảng kết quả. Đề xuất không truy lĩnh phù sa từ trước khi tính năng tồn tại.
5. Ghi bản đầu vào đúng thư mục đích, đọc kiểm trước khi vào sân. Khi mở lại, tiếp tục bản đã ghi dù người chơi còn giữ bản gốc. So từng byte các tệp chính và dự phòng P0 trước và sau. Thử cả lỗi ghi, đóng giữa chừng và hai cửa sổ cùng nhập.

**Hai bộ dữ liệu chuẩn cho test đầu tiên.** Dựng bằng phiên thử trong thư mục tạm. Vườn Xả mang 40 xu, 4 bắp cải chín trên đất. Vườn Giữ mang 50 xu, 2 bắp cải chín, 3 cá trong túi và 0 lượt thưởng đã dùng của ngày mới. Cả hai giữ 3 củ cà rốt chín và 2 hạt cà rốt. Thử thêm một vườn đã bán và gieo lại để phát hiện việc khởi tạo nhầm từ mẫu.

**Vườn mới.** Đề xuất cho chọn bắt đầu P1a từ ngày 1 với 24 ô theo G01 khi không có vườn cũ. Không bắt chơi lại P0 để mở P1a. Chốt cách hiển thị lựa chọn và đường quay lại P0 trước khi làm menu.

## 4. Thiết kế đất chỉnh được trong Godot 2D

**Đo trên bản đồ hiện tại.** Đối chiếu các tọa độ trong Terrain, Water và Paths của `world.tscn` với vùng đi lại của `garden.gd`. Giữ biên khu đi bộ, loại công trình, mặt nước, cầu, cống, hàng rào cùng vùng đệm, trừ đường công cộng, vùng WOODS chưa mở và luống gốc. Chỉ loại chính ô đường, không cộng thêm vành đệm cho đường.

| Kết quả mô phỏng trên lưới | Ý nghĩa khi thử |
| --- | --- |
| 293 ô đi được trong P0, 317 nếu thêm 24 ô luống | Mốc so sánh trên bản đồ nguyên trạng, trước khi chặt hoặc trồng rừng. |
| 141 ô ứng viên ngoài 24 ô | Ước tính hình học, chưa kiểm tra hết đồ trang trí, lối tương tác và từng gốc cây. Không đặt 141 làm trần diện tích. |
| Cả 24 ô gốc đều ngoài vùng đệm và đường | Có thể lấp rồi mở lại trên bố cục hiện tại. Kiểm lại nếu sửa bản đồ. |
| (17,10), (22,10), (17,12), (22,12) | Nếu luống vẫn chặn đường, chỉ thêm một trong bốn ô này đã bịt mặt thao tác cuối của luống cạnh nó. Kiểm thử đi xuyên luống, đứng trên ô mới và thu ô kế bên. |

**Quy trình cho người chỉnh bản đồ.** Giữ Terrain, Water và Paths. Đề xuất thêm các lớp TileMapLayer đánh dấu vùng đất, vật cản cố định và lối cần bảo vệ trong `world.tscn`. Tô loại đất cao/thấp và lưu vực bằng ô đánh dấu trên lớp riêng. Có thể bật lớp này trong editor, ẩn khi chơi. Dùng một ô ở chân mỗi thân cây khai thác làm điểm đặt. Cây trang trí ngoài vùng chơi vẫn có thể kéo tự do. Không tự chuyển 105 sprite cây trang trí thành 105 nguồn gỗ. Kiểm tra riêng khu phía tây trên bản vẽ và WOODS ở (25,3) trên lưới thực tế trước khi chọn khoảnh rừng đầu tiên.

- Khi nạp, đọc các ô đánh dấu thành dữ liệu dùng chung cho di chuyển, xem trước, thao tác và kiểm tra save. Cấu hình tĩnh do bản đồ quản lý. Bản lưu ghi mã bố cục, tọa độ và trạng thái thay đổi. Khi bố cục mới xung đột với bản cũ, nêu ô lỗi và giữ nguyên tệp.
- Dữ liệu động phân biệt đất thường, luống, đang hồi cỏ và cây rừng. Ghi tập luống thực tế kể cả luống chưa xới, mốc hoàn thành hồi cỏ, cây đã chặt và cây mới trồng. Không nạp lại 24 ô mặc định mỗi lần mở. Kiểm tra tọa độ trùng, ngoài vùng, lấn công trình, vị trí người chơi và trạng thái xung đột. Giữ giới hạn đọc 1 MiB, đo kích thước khi vườn đầy.
- Phím 4 phải nhắm được cả cỏ trống dù ô đó chưa có trong danh sách đích P0. Dùng viền và lý do từ cùng phép kiểm tra. Ví dụ hàng rào (15,6) chặn (15,7) và (14,7), còn (15,8) là ứng viên. Vành đệm tính theo 8 hướng, tương tác và đi lại theo 4 hướng. Ô ruộng ngập tạm không tạo vành cấm quanh nó.
- Lấp luống trống → cỏ non → cỏ thường. Đề xuất xác nhận trước khi lấp và khóa cào lại trong lúc hồi. Thử 0, 90, 119 và 120 giây, cả lúc đang chơi và sau khi tải. Không tái sinh cây đã chặt. Luống mở lại luôn phải cuốc trước khi gieo.
- Chặt và trồng không được nhốt người chơi hoặc chặn lối đi. Trước khi trồng, thử đường từ người chơi về cửa, sạp, cống, cầu, bờ ruộng và vị trí thao tác trên từng luống với thân cây ở kích thước trưởng thành. Chặn trồng nếu không còn đường. Vẫn phải sử dụng được ô đứng trên luống sau khi tải.
- **Bờ câu là một trường hợp đặc biệt.** Hiện người đứng (19,13) nhìn sang (18,13), còn chuột nhận cả vùng 3 × 2. Sau khi lấp, không thể phụ thuộc vào sự tồn tại của đích cũ. Đề xuất giữ lối (19,13), chọn ô ngập gần nhất trong tầm ném và hiển thị điểm đáp. Nếu không có ô ngập hợp lệ, báo lý do và chỉ đường ra hồ. Cần chốt quy tắc khi bãi thấp trống trước khi làm 06.

## 5. Lịch, cống và tiến độ cây

Dùng một số ngày tuyệt đối tăng liên tục để so sánh ngày đã chăm, ngày chốt cống và thưởng. Chỉ đổi sang tháng, ngày trong tháng và mùa khi hiển thị. Kiểm tra các cặp 7→8, 14→15, 21→22, 28→29 bằng ngủ và hết giờ. Ngày 29 là Xuân, ngày 1 tháng 2. Qua tháng không làm mất cây hoặc lặp ngày chăm.

| Đồng hồ | Quy tắc | Ca biên bắt buộc |
| --- | --- | --- |
| Ngày chơi | 06:00–22:00 trong 12 phút hoạt động. Chạy khi đi trong nhà, dừng theo bảng và mất tiêu điểm. | Đang câu lúc 22:00 xử lý xong một lượt rồi mới chuyển ngày. Nhấn ngủ hai lần chỉ qua một đêm. |
| Cây mùa vụ | Qua đêm tăng một bước. Nghỉ đủ 4 giờ tăng một bước, trần 8 giờ chung, giữ giờ lẻ theo vụ. | Nghỉ 2 giờ, gieo thêm, nghỉ 2 giờ. Cây cũ tăng một bước, cây mới có 2 giờ. Không trừ hạn mức theo số ô. |
| Cây ngắn ngày thử | Đếm theo thời lượng giống riêng, tiếp tục khi đóng game. Ngủ không cộng bước. | Thử giống 120 giây. Sau 90 giây còn 00:30, tới hạn hiện giỏ và thu đúng một lần. |
| Cỏ | 120 giây thực từ lúc lấp thành công. | Mở lại sau 120 giây có cỏ ngay cả khi hết hạn mức 8 giờ của cây mùa vụ. |

**Thứ tự xử lý đề xuất.** Lấy một mốc thời gian cho cả phiên, không tính thời gian âm. Khi mở lại, xác định trước các cây sẽ chín theo từng đồng hồ. Nếu mưa, chưa chốt và có cây bãi thấp sắp chín trong khoảng xử lý, xả một lần trước khi khóa sản lượng. Tôn trọng cống đã chọn. Giờ nghỉ không đổi mùa, giá hay lượt thưởng. Khi ngủ, giải quyết các hạn đã đến, chốt nước còn mở, xét chăm và lớn theo ngày cũ, rồi mới sang ngày mới. Kiểm tra trùng mốc chín, chạm dụng cụ và 22:00. Khi ghi lỗi, thử lại cùng kết quả.

**Hiển thị.** Nhãn trên cây ngắn ngày đếm phút và giây rồi nhường chỗ cho giỏ. Cây mùa vụ hiện số bước còn lại và ghi rõ thời gian tới bước kế tiếp nếu có thể dự báo. Một đồng hồ dùng chung cập nhật những nhãn đổi giây, không lưu mỗi giây. Thử hai hàng sát nhau ở 720p và 1080p.

**Thử cân bằng từng biến.** Dùng cùng lịch và cùng số cá để so Xả với Giữ. P0 có 2 bắp chênh lệch × 11 xu, trừ 10 xu thưởng còn 12 xu nghiêng về Xả theo giá trị tiềm năng. Thử trước một phần phù sa không cộng dồn cho lần gieo thấp kế tiếp sau đêm Giữ, không sinh thêm khi mở lại. Đo lãi sau tiền hạt, xu mỗi phút thao tác và thời gian chờ trước khi đổi thưởng. Giống 2 phút có thể chiếm tới 6 chu kỳ trong 12 phút nếu bỏ qua thời gian thao tác. Thử riêng trước khi bán đại trà.

## 6. Thứ tự triển khai và test viết trước

Mỗi hàng là một mốc có thể kiểm tra độc lập. Làm từ trên xuống. Trước mỗi mốc, liệt kê giả định, xác nhận phần còn mơ hồ có ảnh hưởng đến mã, viết test cho hành vi mới và thấy thất bại đúng lý do, sau đó mới sửa tối thiểu. Giữ 14 bộ kiểm thử P0 trong chế độ P0, bổ sung ca riêng cho P1a.

| Mốc | Việc làm | Test đầu tiên và điều kiện qua |
| --- | --- | --- |
| [x] 00 | Rà kiến trúc, bản đồ, save và thứ tự làm | Đã ghi ba quyết định, mô phỏng lưới và xác định chỗ cần đổi. Chưa chạy game P1a. |
| [ ] 01 | Chuyển bản kết quả P0 thành dữ liệu ngày 3 trong bộ nhớ | Hai bộ Xả và Giữ ở mục 3. Từ chối mẫu, bản chưa xong, tệp lỗi và bản mới hơn. Đầu vào bất biến. Chưa mở menu hay ghi vườn thật. |
| [ ] 02 | Lưu riêng, tải và khôi phục P1a | Ghi vào thư mục tạm, mở lại bằng tiến trình khác, giữ nguyên ba vườn P0. Thử ghi hỏng, xác nhận phục hồi, nhập lặp và có bản đích mới hơn. |
| [ ] 03 | Chơi tiếp sau đêm 2, mở vườn mới và quay lại P0 | Từ kết quả nhập đúng một lần, thu và bán rau ngày 3, ngủ, đóng rồi mở đúng ngày 4. Từ P0 vẫn vào hai mẫu cũ. Chạy lặp đủ 28 ngày bằng đồng hồ thử. |
| [ ] 04 | Lịch mùa, dự báo hai ngày, trời êm, hạn, mưa lớn, rét | Kiểm tra bốn ranh giới mùa, dự báo qua tháng, hai ngày đầu êm rồi mưa, tải lại không bốc lại thời tiết. Mưa ngoài ngày 2 vẫn mở cống. Hạn và rét phải có cách chăm rõ ràng. |
| [ ] 05 | Lớp địa hình, luống mẫu và đi xuyên luống | Thử cả bốn ô ở mục 4, đứng trên luống rồi tải, hướng tới ô kế bên. Chặn nước cố định, nhà, sạp, cây. Chỉnh thử lớp trong bản sao Godot, chạy lại đúng vị trí. |
| [ ] 06 | Cào, lấp, hồi cỏ và cống theo diện tích thật | Mở ô thứ 25, cuốc, gieo, tưới, thu, lấp. Lấp cả ô gốc, thử 0, 12 và 13 luống thấp, mở lại đúng tập ô, không còn viền thừa. Thử khoảng chéo, ô đang có cây, chạm đích, lỗi lưu và bờ câu. |
| [ ] 07 | Rìu và trồng lại một khoảnh rừng | Nhận gỗ và hạt đúng một lần, cào được đất sau dọn gốc. Cây non chưa cho gỗ. Thử trồng chắn lối, chặt rồi tải, lấp rồi đợi cỏ. |
| [ ] 08 | Phù sa cho vụ sau và bình tưới theo hàng | Thử mỗi cơ chế riêng. Gieo lỗi không mất phần bồi, tải lại không nhận thêm. Bình thử tưới tối đa 3 ô, không tưới lặp, không xóa ngập hoặc rét. |
| [ ] 09 | Danh mục 4 cây mùa, chợ và giá rau ±15% | Xuân cà rốt, Hạ ngô, Thu bí đỏ, Đông bắp cải. Cây gieo sát cuối mùa vẫn lớn. Giá xem trước bằng giá bán thực, giữ trong ngày. Thử túi và bảng hạt đủ hàng, ví 0 phục hồi được. |
| [ ] 10 | Đồng hồ trên cây, một giống ngắn ngày, sau đó lúa, dưa hấu, nho theo đợt | Thử cả hai nhóm ở mục 5 cùng một vườn. Không nhân tiến độ lúc ngủ, đóng hoặc tải. Kiểm tra thu nhiều lứa trước khi duyệt nho. |
| [ ] 11 | Sổ cá, chép và lóc thêm vào rô và diếc | Đúng mùa, giờ, thời tiết và vùng nước theo bảng thử. Cầu luôn có cá thường. Chỉ giật thành công mới ghi sổ. Bắt 3 cá ruộng vẫn tối đa 10 xu thưởng chung. Thử thêm trê và mè sau khi đo. |
| [ ] 12 | Nghiệm thu tháng đầu và xuất Windows | Đi từ ngày 1 tới tháng 2, thử nhập từ cả hai kết quả, mở vườn đông cây và phục hồi save. Đo thời gian khung, kích thước bản lưu, lỗi khi đi lại, xu/phút và chơi ngoại tuyến. Ghi riêng tự động và quan sát người mới. |

### Phạm vi cụ thể của P1a-01

- **Đầu vào** là bản chụp giả hợp lệ do test P0 dựng, giờ UTC giả cố định và định danh vườn. **Đầu ra** là dữ liệu ngày 3 theo mục 3 hoặc lý do từ chối. Chưa có I/O hay hành động trong thế giới.
- **Tệp dự kiến** gồm test mới `game/tests/p1a_import.gd` và một bộ chuyển đổi nhỏ `game/p1a_import.gd`. Dùng lại bộ kiểm tra P0. Chỉ thay mã hiện có nếu test chứng minh cần thiết. Không sửa `world.tscn`, `project.godot`, TileSet hay bộ ghi P0 ở mốc này.
- **Thứ tự thử** bắt đầu với Xả, thêm Giữ, thử thay một ô và một vật phẩm trên bản sao rồi đối chiếu đầu vào, sau cùng thử các trường hợp từ chối. Đối chiếu cả `serial`, UTC và các trường lồng nhau của nguồn. Chạy lại `save`, `results`, `offline`, `water` và toàn bộ hồi quy trước khi chốt.

### Câu hỏi cần chốt đúng lúc

| Trước mốc | Điểm chưa quyết định | Đề xuất để thử |
| --- | --- | --- |
| 01–03 | Nhập từ P0 có bồi phù sa hồi tố không, tính nghỉ từ khi nào, menu vườn mới đặt ở đâu | Không truy lĩnh, bắt đầu tính nghỉ từ khi nhập thành công. Giữ nút vào mẫu, thêm lựa chọn tiếp tục riêng. |
| 04 | Phân bố thời tiết, cách chống rét, chi phí chăm lúc hạn | Dùng bảng mùa [v0.3](PLAN.md) làm mẫu thử, giữ chu kỳ 28 ngày là **tháng**. |
| 06 | Lấp khi ngập, điểm câu nếu lấp ô bên trái và khi bãi trống | Chặn lấp luống đang ngập, xác nhận khi lấp luống trống. Chỉ câu ở ô thật sự ngập trong tầm. |
| 07–09 | Khoảnh rừng, số nhát chặt, gỗ và hạt, tuổi cây, ưu đãi phù sa, mở bình, chốt mùa và làm tròn giá | Bắt đầu một loại cây rừng. Thử mùa tính lúc gieo, bình 3 ô và giá theo [bảng kinh tế thử](TIEN-TRINH-VA-KINH-TE.md). |
| 10–11 | Cây nào đếm phút, có chạy trong menu, xét nước khi nào, cá nào thuận giờ nào | Thử một giống riêng. Báo trước nếu cây sắp chín khiến cống tự xả khi chơi hoặc mở lại. Chốt trước khi áp dụng cho cây bán ở chợ. |

Mốc 00 chỉ lập kế hoạch. Giữ bản Windows P0 làm mốc so sánh. Chưa thay đổi giá, chuyển đổi save, cài plugin hoặc thêm tài nguyên.
