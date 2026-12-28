# Nông Trại Chill · P1a từ vườn hai ngày đến tháng đầu tiên

[Thiết kế đã duyệt](GDD.md#6-hướng-phát-triển-sau-p0) · [Bản Windows P0](P0-15.md) · [Kiến trúc nền](THIET-KE-KY-THUAT.md) · [Chỉnh cảnh trong Godot](HUONG-DAN-GODOT-2D.md)

**[P1a-12 đạt nghiệm thu kỹ thuật](P1a-12.md).** Còn thiếu quan sát người mới để chốt cân bằng. [Cách chỉnh bản đồ và hoạt ảnh](HUONG-DAN-GODOT-2D.md).

## 1. Phạm vi và quyết định

| Đã chốt | Kết quả người chơi cần thấy |
| --- | --- |
| Vườn mới | Bắt đầu từ sáng ngày 1, lưu P1a riêng. Giữ nguyên vườn P0 và hai mẫu thử. |
| Di chuyển và thao tác | Đi xuyên luống, gồm cả luống có cây. Cây rừng và công trình vẫn cản đường. Đứng cạnh và hướng về ô cần chăm như P0. |
| 24 ô ban đầu | Được lấp **mọi luống trống**, kể cả 24 ô gốc. Sau 120 giây thực kể cả khi đóng game, đất trở lại cỏ và có thể cào lại. Giữ cao độ và lưu vực. |
| Đất và rừng | 4 cào đất thường → 1 cuốc → gieo → tưới → thu. 5 chặt cây rừng lấy gỗ và hạt, trồng lại ở ô hợp lệ. Chừa một ô theo cả 8 hướng quanh vật cản cố định. |
| Thời gian | 7 ngày một mùa, 28 ngày một tháng. Lịch chỉ tiến khi chơi. Cây mùa vụ giữ luật qua đêm và nghỉ 4 giờ mỗi bước, trần nghỉ chung 8 giờ/ngày. Thử riêng cây ngắn ngày đếm phút cả khi tắt game. |

**Giới hạn P0 cần giữ rõ.** Bản Windows đã vượt qua thử nghiệm tự động. Chưa có lời giải thích từ người chơi mới về Xả và Giữ. Trước khi chốt cân bằng, ghi một lượt không gợi ý theo [mục 4 GDD](GDD.md#4-tiêu-chí-quyết-định-p0-có-đáng-mở-rộng). Ghi thời gian đến lần bán đầu nếu họ muốn bán, dự đoán số rau, lý do chọn cống, khả năng tìm bờ câu và phân biệt tiền thưởng với giá trị chưa bán. Nếu khó hiểu, sửa thông tin trước khi đổi giá. Không coi lựa chọn của kịch bản tự động là sở thích người chơi.

P1a dùng Godot 4.8 Standard, GDScript có kiểu và công cụ hiện có. Chưa đưa vườn quả, nâng cấp đất bằng xu, bếp hay thương nhân của P1b vào đây. Ao, chuồng, chiến đấu và thuyền thuộc P2. Các mốc chưa đánh dấu vẫn là đề xuất.

## 2. Đối chiếu với mã P0-15 trước khi mở rộng

| Hiện trạng đã đối chiếu | Hướng sửa nhỏ nhất khi đến mốc |
| --- | --- |
| [Garden](game/garden.gd) coi mọi đích tương tác là vật cản. `WOODS` chặn cả vùng 5 × 4. | Tách câu hỏi có đi được, có thể làm gì với ô trước mặt và có được đổi loại đất. Chỉ kiểm tra đường đi toàn bản đồ khi thêm vật cản như cây rừng, không chạy mỗi khung. |
| [SaveData](game/save_data.gd) yêu cầu ngày 1–2, đúng 24 tọa độ và vị trí đứng hợp lệ theo P0. Khi khôi phục chỉ gán lại vào ô đã có. | Giữ bộ đọc P0. Bản mới kiểm tra theo bản đồ, khôi phục **đúng tập ô đã lưu**. Khi hoàn tác cũng phải xóa luống mới tạo hoặc dựng lại luống vừa lấp. |
| [FarmSession](game/farm_session.gd) kết thúc sau đêm 2. [Farm](game/farm.gd) và [Overlay](game/overlay.gd) kiểm tra ngày 2 để bật mưa, cống, bảng ngủ và nhãn 12 ô. | Phiên sở hữu lịch, thời tiết và xử lý chuyển ngày. Giao diện đọc kết quả dự báo, số luống thấp thực tế, hạn mức và trạng thái cống từ phiên. Tách chế độ P0 khỏi lịch dài. |
| [World](game/world.tscn) có bốn viền cụm cố định, 24 đường dẫn giỏ trong hoạt ảnh. [Ground](game/ground.gd) tìm node theo tên tọa độ. | Dùng một scene luống mẫu chỉnh được trong 2D, có cây, trạng thái, giỏ, viền và nhãn thời gian. Giữ 24 instance nhìn thấy trong editor. Khi chơi, đồng bộ theo tọa độ, ẩn ô đã lấp, tạo thêm từ cùng mẫu và cập nhật viền lân cận. Chuyển hoạt ảnh giỏ vào mẫu trước khi bỏ đường dẫn cũ. |
| Tên cây, hình, hạt, giá, danh sách bán và số hàng UI nằm ở nhiều nơi. Kiểm tra túi chỉ chấp nhận hàng mua hoặc bán. | Dùng dữ liệu loài cùng mã ổn định cho chợ, túi, hình, luật và kiểm tra save. Tách vật phẩm hợp lệ khỏi vật phẩm giao dịch để gỗ và hạt rừng lưu được. Tạo hàng UI từ mẫu trong Godot khi vượt số hàng cũ. |

**Luồng thay đổi.** Scene nhận phím qua InputMap, xác định ô và xem trước lý do. Tới marker `contact` của AnimationPlayer, kiểm lại ô và điều kiện. Phiên cập nhật đất, đồ, xu và tiến độ cùng lần. [SaveStore](game/save_store.gd) ghi tệp tạm, đọc kiểm và thay thế như hiện tại. Nếu ghi lỗi, trả lại đầy đủ trạng thái trước đó, thử lại đúng kết quả đã tính. Chỉ cập nhật hình thành công, nhận vật phẩm hay báo thưởng một lần. Giữ ngoại lệ câu cá chốt khi giật đúng rồi mới diễn hoạt kéo về.

## 3. Bắt đầu và tiếp tục vườn P1a

Quyết định mới thay phương án chuyển dữ liệu của P1a-00. Bản đang phát triển vào thẳng [menu](game/start_menu.tscn). Dùng chuột hoặc W/S và Enter. Esc ở menu chính sẽ thoát. Đồng hồ trong game đứng yên ở menu.

- **Chơi mới** mở vườn lúc 06:00 ngày 1 mùa Xuân với 24 ô, 40 xu và 2 hạt cà rốt. Khi đã có vườn, bảng xác nhận mặc định chọn **Hủy**. Esc cũng hủy. Chỉ vào sân khi ghi thành công.
- **Tiếp tục** mở vườn P1a và tính thời gian nghỉ. Khi chưa có bản lưu, nút này bị khóa. Mở menu rồi thoát hoặc hủy đặt lại không thay đổi tệp.
- **Lưu riêng** trong `user://farm-p1a` với `farm.json` và `previous.json`, phiên bản 7. Nếu tệp chính hỏng, chọn Tiếp tục để xem đề nghị phục hồi. Khi cả hai hỏng, game đề nghị giữ riêng tệp hỏng rồi tạo mới. Sai phiên bản hoặc sai vườn sẽ chặn ghi. [Bản P0-15](P0-15.md) vẫn dùng `user://farm` và hai mẫu riêng.
- **Chơi dài ngày** với ngày 1 trời êm, ngày 2 mưa lớn, từ ngày 3 theo lịch từng mùa. Sau đêm 2 có thể thu hoạch, bán rau và gieo tiếp. Cống và lượt thưởng câu ruộng được đặt lại. Ngày 8 sang Hạ, 15 sang Thu, 22 sang Đông và 29 là ngày 1 tháng 2 mùa Xuân. Giá và sản lượng cơ sở vẫn theo P0.

## 4. Thiết kế đất chỉnh được trong Godot 2D

**Đo trên bản đồ hiện tại.** Đối chiếu các tọa độ trong Terrain, Water và Paths của `world.tscn` với vùng đi lại của `garden.gd`. Giữ biên khu đi bộ, loại công trình, mặt nước, cầu, cống, hàng rào cùng vùng đệm, trừ đường công cộng, vùng WOODS chưa mở và luống gốc. Chỉ loại chính ô đường, không cộng thêm vành đệm cho đường.

| Kết quả mô phỏng trên lưới | Ý nghĩa khi thử |
| --- | --- |
| 293 ô đi được trong P0, 317 nếu thêm 24 ô luống | Mốc so sánh trên bản đồ nguyên trạng, trước khi chặt hoặc trồng rừng. |
| 141 ô ứng viên ngoài 24 ô | Ước tính hình học, chưa kiểm tra hết đồ trang trí, lối tương tác và từng gốc cây. Không đặt 141 làm trần diện tích. |
| Cả 24 ô gốc đều ngoài vùng đệm và đường | Có thể lấp rồi mở lại trên bố cục hiện tại. Kiểm lại nếu sửa bản đồ. |
| (17,10), (22,10), (17,12), (22,12) | Nếu luống vẫn chặn đường, chỉ thêm một trong bốn ô này đã bịt mặt thao tác cuối của luống cạnh nó. Kiểm thử đi xuyên luống, đứng trên ô mới và thu ô kế bên. |

**Quy trình cho người chỉnh bản đồ.** Giữ Terrain, Water và Paths. P1a-05 đọc ba lớp dưới `Rules` trong `world.tscn`. Tô cao độ trên Elevation, vật cản trên Obstacles và lối cần bảo vệ trên Protected. Toàn bộ đất hiện thuộc lưu vực cống nhà. Các lớp này ẩn khi chơi. Từ P1a-07, sửa các cây khai thác trong Forest. Cây trang trí trong Trees vẫn có thể kéo độc lập.

- Khi nạp, đọc các ô đánh dấu thành dữ liệu dùng chung cho di chuyển, xem trước, thao tác và kiểm tra save. Cấu hình tĩnh do bản đồ quản lý. Bản lưu ghi mã bố cục, tọa độ và trạng thái thay đổi. Khi bố cục mới xung đột với bản cũ, nêu ô lỗi và giữ nguyên tệp.
- Dữ liệu động phân biệt đất thường, luống, đang hồi cỏ và cây rừng. Ghi tập luống thực tế kể cả luống chưa xới, mốc hoàn thành hồi cỏ, cây đã chặt và cây mới trồng. Không nạp lại 24 ô mặc định mỗi lần mở. Kiểm tra tọa độ trùng, ngoài vùng, lấn công trình, vị trí người chơi và trạng thái xung đột. Giữ giới hạn đọc 1 MiB, đo kích thước khi vườn đầy.
- Phím 4 phải nhắm được cả cỏ trống dù ô đó chưa có trong danh sách đích P0. Dùng viền và lý do từ cùng phép kiểm tra. Ví dụ hàng rào (15,6) chặn (15,7) và (14,7), còn (15,8) là ứng viên. Vành đệm tính theo 8 hướng, tương tác và đi lại theo 4 hướng. Ô ruộng ngập tạm không tạo vành cấm quanh nó.
- Lấp luống trống → cỏ non → cỏ thường. Xác nhận trước khi lấp và khóa cào lại trong lúc hồi. Thử 0, 90, 119 và 120 giây, cả lúc đang chơi và sau khi tải. Không tái sinh cây đã chặt. Luống mở lại luôn phải cuốc trước khi gieo.
- Chặt và trồng không được nhốt người chơi hoặc chặn lối đi. Trước khi trồng, thử đường từ người chơi về cửa, sạp, cống, cầu, bờ ruộng và vị trí thao tác trên từng luống với thân cây ở kích thước trưởng thành. Chặn trồng nếu không còn đường. Vẫn phải sử dụng được ô đứng trên luống sau khi tải.
- **Bờ câu** ở (19,13) được bảo vệ. Sau khi Giữ, Space chọn tâm ô ngập gần nhất cách tối đa 6 ô, bỏ qua hướng nhìn. Chuột trái chọn ô ngập trong cùng bán kính. Nếu không còn ô trong tầm, chỉ người chơi ra hồ.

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
| [x] 01 | Menu Chơi mới và Tiếp tục | Tạo vườn ngày 1. Hủy đặt lại giữ nguyên cả hai tệp. |
| [x] 02 | Lưu riêng, tải và khôi phục P1a | Thử ghi lỗi, khôi phục có xác nhận và chặn bản không tương thích. |
| [x] 03 | Chơi tiếp sau đêm 2 và đổi mùa mỗi 7 ngày | Thu, bán rau ngày 3, mở lại ngày 4, kiểm tra lịch đến ngày 29. |
| [x] 04 | Lịch mùa, dự báo hai ngày, trời êm, hạn, mưa lớn, rét | Kiểm tra bốn ranh giới mùa, dự báo qua tháng, hai ngày đầu êm rồi mưa, tải lại không bốc lại thời tiết. Mưa ngoài ngày 2 vẫn mở cống. Hạn và rét phải có cách chăm rõ ràng. |
| [x] 05 | Lớp địa hình, luống mẫu và đi xuyên luống | Thử cả bốn ô ở mục 4, đứng trên luống rồi tải, hướng tới ô kế bên. Chặn nước cố định, nhà, sạp, cây. Chỉnh thử lớp trong bản sao Godot, chạy lại đúng vị trí. |
| [x] 06 | Cào, lấp, hồi cỏ và cống theo diện tích thật | Mở ô thứ 25, cuốc, gieo, tưới, thu, lấp. Lấp cả ô gốc, thử 0, 12 và 13 luống thấp, mở lại đúng tập ô, không còn viền thừa. Thử khoảng chéo, ô đang có cây, chạm đích, lỗi lưu và bờ câu. |
| [x] 07 | Rìu và trồng lại một khoảnh rừng | Nhận gỗ và hạt đúng một lần, cào được đất sau dọn gốc. Cây non chưa cho gỗ. Thử trồng chắn lối, chặt rồi tải, lấp rồi đợi cỏ. |
| [x] 08 | Phù sa cho vụ sau và bình tưới theo hàng | Thử mỗi cơ chế riêng. Gieo lỗi không mất phần bồi, tải lại không nhận thêm. Bình thử tưới tối đa 3 ô, không tưới lặp, không xóa ngập hoặc rét. |
| [x] 09 | Danh mục 4 cây mùa, chợ và giá rau ±15% | Xuân cà rốt, Hạ ngô, Thu bí đỏ, Đông bắp cải. Cây gieo sát cuối mùa vẫn lớn. Giá xem trước bằng giá bán thực, giữ trong ngày. Thử túi và bảng hạt đủ hàng, ví 0 phục hồi được. |
| [x] 10 | Đồng hồ trên cây và thử một giống ngắn ngày | Cà chua và cây mùa cùng vườn. Không nhân tiến độ lúc ngủ, đóng hoặc tải. |
| [ ] Sau thử nghiệm 10 | Lúa, dưa hấu và nho theo đợt | Đo lãi mỗi ô và công chăm. Kiểm tra thu nhiều lứa trước khi duyệt nho. |
| [x] 11 | Sổ cá, chép và lóc thêm vào rô và diếc | Đúng mùa, giờ, thời tiết và vùng nước theo bảng thử. Cầu luôn có cá thường. Chỉ giật thành công mới ghi sổ. Bắt 3 cá ruộng vẫn tối đa 10 xu thưởng chung. Thử thêm trê và mè sau khi đo. |
| [x] 12 | Nghiệm thu tháng đầu và xuất Windows | Đi từ ngày 1 tới tháng 2, thử tiếp tục sau cả Xả lẫn Giữ, mở vườn đông cây và phục hồi save. Đo thời gian khung, kích thước bản lưu, lỗi khi đi lại, xu/phút và chơi ngoại tuyến. Ghi riêng tự động và quan sát người mới. |

### Kiểm tra P1a-01 đến P1a-03

- [Kiểm thử P1a](game/tests/p1a.gd) chạy từ ngày 1 tới ngày 29 trong thư mục tạm. Xả tự động cho 4 bắp cải, bán xong có 84 xu. Giữ nước cho 2 bắp, mô phỏng đã nhận 10 xu thưởng và thử lỗi ghi lúc sang ngày. Kiểm tra thêm gieo lại, tải lại, nghỉ 4 giờ, hủy, đặt lại, phục hồi và chặn bản không tương thích.
- 15 bộ kiểm thử đạt, kiểm tra 30 script và chạy thử 120 khung hình. Bản Windows được thử tự động bằng chuột và bàn phím trên dữ liệu riêng. Gói thử cục bộ nằm ở `build/P1a-03/NongTraiChill-P1a-03-Windows-x64.zip`.

### Câu hỏi cần chốt đúng lúc

| Trước mốc | Điểm chưa quyết định | Đề xuất để thử |
| --- | --- | --- |
| 06 · đã chốt | Lấp luống, bờ câu và bãi trống | Xác nhận mặc định Hủy, chặn lấp khi ngập. Không chốt cống khi chưa có luống thấp. Luống mới theo cống đã chốt. |
| 08–09 | Ưu đãi phù sa, mở bình, chốt mùa và làm tròn giá | Thử mùa tính lúc gieo, bình 3 ô và giá theo [bảng kinh tế thử](TIEN-TRINH-VA-KINH-TE.md). |
| 11 · đã chốt | Sổ cá và điểm câu | Hồ và cầu đủ bốn loài, ruộng không có lóc. Ghim một loài đã gặp sau khi tự câu hai loài. Xem mục 15. |

## 7. P1a-04 · Thời tiết và chăm cây

| Mùa | Trời êm | Hạn | Mưa lớn | Rét |
| --- | ---: | ---: | ---: | ---: |
| Xuân | 4 | 1 | 2 | 0 |
| Hạ | 3 | 3 | 1 | 0 |
| Thu | 3 | 1 | 2 | 1 |
| Đông | 3 | 1 | 0 | 3 |

[Lịch](game/calendar.gd) chọn một tuần hợp lệ cho từng mùa theo mã ngẫu nhiên của vườn và tuần tuyệt đối. Ngày cuối mùa luôn êm. Hai ngày liền không lặp cùng loại thời tiết bất lợi và không có ba ngày bất lợi liên tiếp. Hai ngày mở đầu chỉ cố định ở tháng đầu tiên. Mở lại, xem lịch và câu cá đều không đổi dự báo.

- **Hạn** có nắng cam. Bờ cao cần tưới một lần. Bãi thấp có giọt nước và tự đủ ẩm nhờ mương. Không tốn xu.
- **Rét** có bông tuyết. Bắp cải có dấu khiên và tự chịu rét. Quay về ô cà rốt non, nhấn 0 rồi Space để phủ miễn phí từng ô. Rơm vàng xuất hiện khi tay chạm đích. Tưới không thay được rơm. E vẫn xem cây và thu. Thiếu chăm trừ một đơn vị sản lượng ở bước xét chăm, tối thiểu còn một. Cây đã chín giữ nguyên sản lượng.
- **Mưa lớn** kích hoạt lại cống, câu ruộng và thưởng của ngày mưa. Nếu chưa chốt, cống tự xả khi kết ngày hoặc trước khi một cây bãi thấp chín lúc nghỉ.
- **Lưu v6** ghi mã lịch và rơm từng ô. Bản v5 giữ thời tiết hiện tại tới hết ngày đang chơi, sau đó dùng lịch mới. Mùa chuyển tiếp có thể không đủ số ngày theo bảng. Sao lưu trước khi dùng nếu còn cần mở lại bằng P1a-03.

[Test thời tiết](game/tests/weather.gd) kiểm tra 20 mã vườn trong 3 tháng, dự báo qua mùa và tháng, cống sau ngày 2, chăm khi nghỉ, phủ rơm theo hoạt ảnh, lỗi ghi và đọc v5. Gói Windows cục bộ ở `build/P1a-04/NongTraiChill-P1a-04-Windows-x64.zip`.

## 8. P1a-05 · Đứng trên luống

- Cả 24 ô dùng chung [plot.tscn](game/plot.tscn). Cây, dấu chăm, viền và giỏ ở trong scene. Chỉ giỏ đang hiện mới được cập nhật hoạt ảnh. Tạm dừng hoặc mở bảng sẽ dừng cả giỏ.
- Có 317 ô đi tới được trên bản đồ gốc, gồm 24 luống, cả khi đã gieo hoặc đang ngập. Đi qua giữ nguyên cây. Đứng cạnh, giữ Shift và bấm hướng để quay. Nếu đang đi, nhân vật hoàn tất bước hiện tại rồi quay.
- Đất từ y = 12 về phía nam là bãi thấp. Cả hai cao độ thuộc cống nhà. Lớp Water chặn bước chân ngoài cầu. Nhà, sạp, rừng, hàng rào và cống có dấu cản. Ô đường và lối được bảo vệ vẫn đi được.
- V7 có mã bố cục `home-1`, lưu được vị trí đứng trên luống. Vẫn đọc v5 và v6. Nếu luống lệch lưới, mất ô hoặc bị cản, hoặc vị trí đã lưu bị chặn, xem tọa độ trên menu và sửa bản đồ trước khi tiếp tục. Bản cũ không đọc được v7.
- [Test địa hình](game/tests/land.gd) kiểm tra lối vào từ bốn ô ở mục 4, chuyển hướng, thu hoạch, cuốc, đóng mở, chỉnh dấu trên lớp, va chạm và viền khi chạy GPU. Gói cục bộ ở `build/P1a-05/NongTraiChill-P1a-05-Windows-x64.zip`.

## 9. P1a-06 · Cào và lấp đất

- Dùng 4 rồi Space ở ô trước mặt. Ô cào mới cần cuốc. Không lấp cây hoặc luống đã ngập. Khi đang chờ chọn nước, luống trống vẫn được lấp. Chọn S rồi Enter để lấp, Esc hoặc Enter ở lựa chọn đầu để hủy. Hai động tác áp dụng tại mốc `contact`.
- Cỏ hiện qua 6 khung trong 120 giây thực. Đếm từ lúc lấp, gồm cả thời gian mở bảng hoặc đóng game, độc lập với 8 giờ nghỉ của rau. Ngủ không cộng thêm giây. Giữ cào và quay về ô đó để xem đồng hồ.
- Bản đồ gốc có 154 vị trí hợp lệ trong phép thử mở toàn bộ đất, gồm 24 ô ban đầu và 130 ô thêm. Con số thay đổi theo các lớp trong Godot. Phép đo 141 ô phía trên là ước tính cũ. Mỗi ngày mưa cần ít nhất một luống thấp để chốt cống. Cống đã chọn giữ đến hết ngày, kể cả khi lấp hết luống rồi mở lại.
- Save P1a v8 lưu tập luống và danh sách `regrowing` có tọa độ cùng hạn UTC. Đọc v5–v7. Sao lưu trước khi mở nếu cần quay lại P1a-05. Khi ghi lỗi, thử lại đúng thay đổi đã tính hoặc hủy. Tọa độ xung đột với bản đồ sẽ được báo trên menu.
- [Kiểm thử cào và lấp](game/tests/rake.gd) dùng hồ sơ tạm. Gói Windows nằm ở `build/P1a-06/NongTraiChill-P1a-06-Windows-x64.zip`.

## 10. P1a-07 · Rừng đông bắc

- Năm cây có đai vàng tại (25,4), (27,4), (29,4), (26,6) và (28,6) thay cho khối cản 5 × 4. Trên bản đồ mặc định có 332 ô đi được khi còn đủ năm cây. Rừng trang trí phía tây chưa khai thác.
- Chọn 5 rồi nhấn Space riêng từng nhát. Khung chạm nhát thứ ba cho 3 gỗ và 1 hạt rừng. Gốc vẫn chặn, nhát thứ tư chỉ dọn gốc. Cào ô này được ngay. Cây không tự mọc lại. Vật phẩm rừng hiện trong túi, không giao dịch ở sạp.
- Chọn 0 rồi E trên ô cỏ trống để trồng, hoặc trên cây non để nhổ và hoàn hạt. Mặc định Hủy, S và Enter để xác nhận. Cây chặn từ lúc trồng. Không trồng trên luống, ô hồi cỏ, đường, bờ câu, vật cản và vành đệm. Kiểm tra lối đi trước khi xác nhận và tại khung chạm.
- Cộng 4 giờ tuổi mỗi lần qua ngày và thời gian thực khi đóng game. Đủ 12 giờ thì trưởng thành. Ví dụ một đêm và 8 giờ nghỉ là đủ. Rau giữ nguyên hạn mức 8 giờ nghỉ mỗi ngày. Nhổ rồi trồng lại sẽ bắt đầu từ tuổi 0.
- Save v9 ghi vị trí, số giây tuổi và số nhát. Vườn v5–v8 nhận cây mặc định một lần. Từ v9 luôn dùng đúng danh sách đã ghi kể cả khi trống. Giữ riêng dữ liệu P0. [Test rừng](game/tests/forest.gd) kiểm tra cả lỗi ghi, thao tác lặp, cây chắn đường và tải lại sau khi dọn hết.
- Bản Windows nằm tại `build/P1a-07/NongTraiChill-P1a-07-Windows-x64.zip`.

## 11. P1a-08 · Phù sa và bình tưới theo hàng

- Chỉ qua đêm đã Giữ mới có phù sa. Không cần câu cá. Xả, tắt game, tải lại hoặc lấp luống không tiêu phần bồi. Giữ thêm khi đang có phần chờ không cộng dồn.
- Lần gieo thành công đầu tiên trên bãi thấp thuộc cống nhà nhận +1 cho vụ đó, kể cả đất mới cào. Bảng hạt tính cả phần bồi. Cộng trước khi trừ lỗi chăm, tối thiểu 1. Khi chín, khóa sản lượng cả khi cây lớn trong lúc nghỉ. Thu xong xóa dấu bồi của cây.
- Với hai bắp cải ban đầu và cùng số cá câu được, Giữ hụt 22 xu tiền bắp. Nếu câu đủ hai cá ruộng lấy 10 xu thưởng, còn chênh 12 xu. Khi chăm đủ, phần bồi giúp thu thêm 6 xu với cà rốt hoặc 11 xu với bắp cải. Cùng tiền hạt, Xả vẫn hơn tương ứng 6 hoặc 1 xu. Đây là phép so theo giá hiện hành, chưa đo thời gian thao tác.
- Mốc **Biết việc vườn** tính hai loại rau tự thu, kể cả cây có sẵn. Bán rau vẫn giữ tiến độ. E mở sạp, 2 xem bình, mặc định Hủy. S rồi Enter mua một lần với 80 xu. Sau khi mua, 2 và Space tưới tối đa 3 ô theo hàng vuông góc hướng nhìn. Viền xanh và giọt nước chỉ hiện trên cây cần tưới. Không có luống ở giữa vẫn tưới được hai bên.
- Trong Godot, chỉnh bảng mua tại `hud.tscn → Dialogs/Upgrade`, gợi ý tại `Dialogs/Shop/UpgradeHint`. Chỉnh giọt nước ở `farmer.tscn → Impact/Drops`. Cả ba cụm dùng chung hoạt ảnh water. Ghi cả hàng một lần tại mốc contact.
- Save v10 lưu phần chờ, dấu bồi từng cây, danh sách loại rau đã thu và quyền dùng bình. Đọc v5–v9 với các giá trị mới để trống. Sao lưu trước khi mở nếu muốn quay lại v9. Không đổi hồ sơ P0 và vườn mẫu.
- [Test P1a-08](game/tests/silt.gd) so sánh Xả và Giữ, tưới bốn hướng, mô phỏng lỗi ghi, thử lại giao dịch và đọc v9. Bản Windows cục bộ nằm tại `build/P1a-08/NongTraiChill-P1a-08-Windows-x64.zip`.

## 12. Đợt giao diện sau P1a-08

Thanh công cụ 0–5 và túi dùng chung [tool_strip.tscn](game/tool_strip.tscn). Ở P1a-08, túi 4 cột hiển thị 8 loại. Xem thay đổi ở mục 13. Xem chi tiết bằng chuột hoặc phím hướng. Chuột trái dùng dụng cụ ở ô kề, chuột phải tương tác hoặc đóng bảng. Câu cá vẫn nhắm mặt nước. [Kiểm thử](game/tests/pointer.gd) dùng hồ sơ riêng. Save giữ v10.

Trước và sau mỗi mốc, rà [sổ đề xuất](SO-DE-XUAT.md). Cuối P1a, tổng hợp các mục còn chờ để người chơi chọn. Gỗ, hạt rừng bổ sung và khai hoang hai bản đồ đã ghi trong GDD, chưa triển khai trong đợt giao diện.

## 13. P1a-09 · Cây theo mùa, sạp và túi

Dì Mận bán đủ bốn loại hạt quanh năm. Chọn hạt trên luống đã xới để xem ngày thu dự kiến theo lịch ngủ, mùa thưởng và sản lượng khi chăm đủ. Ngày hiển thị theo ngày/tháng trong game. Bí cần 3 lần lớn, dài hơn dự báo 2 ngày.

| Cây | Mùa gieo được +1 | Lần lớn | Mua hạt (xu) | Giá bán chuẩn (xu) | Khoảng giá sau làm tròn (xu) |
| --- | --- | ---: | ---: | ---: | ---: |
| Cà rốt | Xuân | 1 | 8 | 6 | 5–7 |
| Ngô | Hạ | 2 | 16 | 12 | 10–14 |
| Bí đỏ | Thu | 3 | 24 | 22 | 19–25 |
| Bắp cải | Đông | 2 | 14 | 11 | 9–13 |

- Mỗi vụ có 2 sản phẩm cơ bản, thêm 1 nếu gieo đúng mùa và 1 nếu dùng phù sa. Mỗi ngày thiếu chăm trừ 1, tối đa trừ 2, còn ít nhất 1. Gieo bí ngày 21 và chăm đủ vẫn thu 3 quả ngày 24. Cây qua mùa không chết. Mỗi 4 giờ nghỉ được 1 bước, tối đa 8 giờ nghỉ mỗi ngày game.
- Ngày hạn, ngô ở bờ cao vẫn đủ ẩm. Ngày rét, bắp cải chịu rét, ba loại khác cần phủ rơm. Tự thu bất kỳ 2 loại rau khác nhau để mở quyền mua bình.
- Hai ngày đầu tiên của vườn dùng giá chuẩn. Từ ngày 3, mỗi rau có hệ số riêng từ 85% đến 115% theo mã vườn và ngày tuyệt đối. Làm tròn đơn giá trước khi nhân số lượng. Tải lại và nghỉ không đổi giá. Giá có thể trùng giữa hai ngày. Cống ước tính theo giá hôm nay, bán hôm khác tính theo ngày bán. Cá vẫn 8 xu, đủ mua một hạt cà rốt khi hết vốn.
- Tab mở túi. Bấm tên nhóm hoặc Q/R để chuyển giữa Nông sản, Hạt giống, Cá và Vật liệu. Mỗi nhóm nhớ ô đang xem trong phiên. Hạt rừng nằm cùng hạt rau, gỗ nằm ở Vật liệu. Không thêm giới hạn sức chứa.
- Save v11 ghi mùa gieo của từng cây. Với v5–v10, giữ nguyên sản lượng đã khóa. Cây chưa chín dùng mức cũ (tương đương bảng Xuân) hết vụ. Lần gieo tiếp theo dùng mùa thật. P0 giữ định dạng riêng.
- [Kiểm thử](game/tests/seasons.gd) bao gồm ranh giới bốn mùa, phù sa, ngủ và nghỉ, bán theo lô, khôi phục v10, từ chối dữ liệu sai, đổi nhóm, mua và gieo bằng giao diện.

## 14. P1a-10 · Cà chua và đồng hồ trên luống

- Mua một hạt cà chua với 3 xu. Từ lúc hạt chạm đất, đếm 120 giây theo đồng hồ máy, kể cả trong nhà, lúc mở bảng, mất tiêu điểm hoặc đóng game. Ngủ và nghỉ 4 giờ không cộng thêm bước cho cà chua. Khi chín, giỏ thay đồng hồ. Mỗi cây thu một lần, bán 2 xu mỗi quả.
- Chăm một lần cho cả vụ. Tưới khi khô, phủ rơm khi rét. Mưa và mương cấp ẩm theo luật địa hình. Đã đủ chăm thì ngủ qua ngày không phải làm lại. Tại lúc chín, lấy 2 quả cơ bản, cộng 1 nếu gieo mùa Hạ, cộng 1 nếu có phù sa. Thiếu chăm hoặc ngập do Giữ trừ tổng cộng 1, còn ít nhất 1 quả. Tự thu cà chua được tính khi xét mở bình 3 ô.
- Nếu chưa chọn cống khi mưa, đồng hồ cảnh báo tự xả theo quả chín sớm nhất ở bãi thấp. Khi tới hạn, tự xả trước khi khóa sản lượng. Cống đã chốt được giữ nguyên. Hạn chín trùng khung chạm hoặc 22 giờ được xử lý trước động tác hoặc đổi ngày.
- Bốn cây mùa giữ cách tính cũ. Số nhỏ màu vàng là số bước còn lại. Quay về phía luống xem “Bước tới” nếu tiếp tục chơi. Ngủ sớm hoặc nghỉ có thể đổi thời điểm thu. Cà chua hiện phút và giây tới khi chín.
- Save v12 đọc v5–v11. Chỉ cà chua đang lớn có thời hạn UTC và cờ ghi nhớ chăm qua đêm. Dùng chung một nhịp cập nhật nhãn. Khi có quả chín, khóa sản lượng rồi ghi một lần cho nhóm tới hạn. Giữ nguyên hồ sơ P0. Sao lưu trước nếu cần quay về bản cũ.
- [Test đồng hồ](game/tests/crop_clock.gd) kiểm tra hai loại cây, giới hạn 8 giờ, menu, ngủ, phù sa, chọn nước, ngưỡng 22 giờ, động tác, ghi lỗi và tải lại. Thử giao diện với hai hàng liền nhau ở 720p và 1080p.

## 15. P1a-11 · Sổ cá

| Loài | Mùa | Giờ thuận lợi | Điều kiện cộng điểm |
| --- | --- | --- | --- |
| Rô | Xuân | 16:00–20:00 | Ruộng ngập |
| Diếc | Đông | 10:00–16:00 | Rét |
| Chép | Thu | 16:00–20:00 | Mưa lớn |
| Lóc | Hạ | 06:00–10:00 | Đứng trên cầu tre khi hạn |

- Hồ và cầu có cả bốn loài quanh năm. Ruộng chỉ có rô, diếc và chép. Lấy nơi đứng và giờ lúc ném cần. Khoảng giờ tính từ phút đầu đến trước phút cuối. Mỗi loài hợp lệ có 1 điểm, cộng riêng 2 điểm cho mỗi cột khớp. Xác suất bằng điểm loài chia tổng điểm ở đó. Lúc 16:00 mùa Xuân khi Giữ nước, rô có 7/13, diếc 1/13 và chép 5/13.
- Giật thành công và nhận được cá mới ghi lần đầu, kể cả lượt có trợ giúp. Ghi ngày, giờ thả, khu vực và thời tiết. Bán hết cá vẫn giữ dấu. Dì Mận mua 8 xu/con. Giữ mức thưởng chung 5 xu cho mỗi con trong hai con đầu ở ruộng.
- F hoặc Túi → Cá → Sổ cá. Loài chưa bắt hiện bóng và một gợi ý. Tự câu hai loài khác nhau để xem giờ thuận lợi tiếp theo và ghim một loài đã gặp. Ghim không đổi xác suất. Khi đang thả câu, mở sổ tạm dừng lượt và chỉ xem được thông tin.
- Save v13 đọc v5–v12, giữ cá trong túi và khởi tạo sổ trống nếu chưa có lịch sử. Kiểm tra [luật, điều khiển, ghi lỗi và mở lại](game/tests/fish_book.gd).

## 16. P1a-12 · Nghiệm thu kỹ thuật

Đã thử hai nhánh cống đến tháng 2, vườn 178 luống, giờ nghỉ, khôi phục và bản Windows. [Báo cáo và cách đo lại](P1a-12.md). Ghi vườn đầy còn có thể khựng. Chưa có lượt quan sát người mới. Chưa thêm trê, mè hoặc cây mở rộng.
