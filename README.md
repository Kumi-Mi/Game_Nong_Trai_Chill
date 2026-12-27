# Nông Trại Chill

Game nông trại pixel art 2D chơi ngoại tuyến trên Windows. P0-10 có hai ngày chơi. Bạn có thể trồng rau, mua bán với Dì Mận và chọn xả hoặc giữ nước trong ngày mưa. Cây tiếp tục lớn khi đóng game.

**Sau đêm 2, mở lại vườn sẽ chỉ hiện kết quả.** Bản thử này chưa có nút chơi lại. Nếu muốn giữ vườn để thử lại hoặc quay về P0-07, đóng game và sao chép [thư mục lưu](P0-06.md) trước khi chơi.

## Chạy từ mã nguồn

1. Mở Godot 4.8 Standard và chọn **Import** → [game/project.godot](game/project.godot).
2. Chờ Godot nhập tài nguyên rồi bấm **F5**. Dự án dùng GDScript và trình dựng hình Compatibility.
3. Dùng WASD hoặc mũi tên để đi, E tương tác với đích phía trước, Tab mở túi, Esc đóng bảng.
4. Đứng cạnh đất trống và quay về phía ô. Chọn cuốc bằng 1, bấm Space. Bấm E để chọn hạt, ↑/↓ để đổi loại và Enter để gieo. Chọn bình bằng 2, bấm Space để tưới. Bấm E xem dự báo hoặc thu cây có giỏ. Xem [hướng dẫn trồng cây](P0-07.md).
5. Tại sạp, nhấn E, dùng ↑/↓ chọn hàng và ←/→ đổi số lượng. Enter xác nhận, Esc hủy. Xem [cách thử vụ đầu](P0-05.md).

6. Quay về cửa nhà và nhấn E. Nhấn ↓ rồi Enter để ngủ sớm hoặc Esc để quay lại. Mỗi ngày kéo dài 12 phút hoạt động. Xem [đồng hồ và kết quả](P0-08.md).

7. Sáng ngày 2, theo đường ngang giữa vườn sang phải rồi rẽ xuống cống gỗ. Quay về phía cống, nhấn E, dùng ↑/↓ để chọn. Enter chốt một lần. E hoặc Esc để sau. Xem [cống và dấu trạng thái đất](P0-09.md). Bản này chỉ đánh dấu điểm câu, chưa thả phao hay nhận thưởng.

8. Đóng game để nghỉ. Cây lớn một bước mỗi 4 giờ thực, tối đa 8 giờ chung mỗi ngày game. Nếu bãi thấp có thể chín trong lúc vắng và chưa chọn nước, game cảnh báo trước khi thoát. Enter lưu và thoát, Esc quay lại. Xem [giờ nghỉ và tự xả](P0-10.md).

Game tự lưu sau khi cuốc, gieo, tưới, thu hoạch, giao dịch, chốt cống, đổi ngày, xử lý giờ nghỉ, đóng cửa sổ và mỗi 60 giây hoạt động. P0-10 đọc định dạng 1–3 và tiếp tục ghi định dạng 3. **Vườn cũ đang chơi được tính giờ từ lần lưu gần nhất ngay khi mở bằng P0-10.** Sao lưu trước nếu bạn muốn giữ trạng thái cũ.

## Kiểm tra P0-10

Mở PowerShell tại thư mục gốc. Ví dụ này giả định `godot` là lệnh Godot 4.8 trên PATH. Trên Windows có thể thay `godot` bằng `& 'đường-dẫn-đến-Godot_console.exe'`.

```powershell
godot --headless --path game --script res://tests/initial_state.gd
godot --headless --path game --script res://tests/market.gd
godot --headless --path game --script res://tests/save.gd
godot --headless --path game --script res://tests/farming.gd
godot --headless --path game --import
godot --headless --path game --script res://tests/route.gd
godot --headless --path game --script res://tests/save_flow.gd
godot --headless --path game --script res://tests/planting.gd
godot --headless --path game --script res://tests/day_cycle.gd
godot --headless --path game --script res://tests/water.gd
godot --headless --path game --script res://tests/offline.gd
```

Hai ca đầu kiểm tra G01 và giao dịch trong bộ nhớ. Các ca còn lại dùng thư mục tạm riêng. Cả mười phải in `failed=0` và thoát mã 0. Bỏ `--headless` ở `planting.gd` và `water.gd` để kiểm tra dấu tưới và chuyển động mưa trên GPU. Kiểm tra cả nhật ký để phát hiện lỗi nạp tài nguyên.

[Thiết kế game](GDD.md) · [Thiết kế kỹ thuật](THIET-KE-KY-THUAT.md) · [Tiến độ](P0.md) · [Kiểm thử trạng thái ban đầu](P0-04.md)

Bản chạy Windows trong `build/`, bản ghép hình trong `P0-02/` và hướng dẫn môi trường riêng của người phát triển chỉ có trên máy cục bộ. Các liên kết tới chúng trong nhật ký phát triển không có tệp đích trên GitHub.

## Ghi công

Dự án sử dụng [Godot Engine](https://godotengine.org/license/), [Timbervale của ShedPixel](game/art/ShedPixel-Timbervale.txt), [Cozy Farm Crops & Tools của Cookomn](game/art/Cookomn.txt) và [Be Vietnam Pro theo SIL OFL 1.1](game/art/BeVietnamPro-OFL.txt). Giữ giấy phép tương ứng khi phân phối. Các tệp hình thuộc dự án game, không đóng gói lại thành bộ tài nguyên cạnh tranh.
