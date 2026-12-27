# Nông Trại Chill

Game nông trại pixel art 2D chơi ngoại tuyến trên Windows. P0-08 có hai ngày chơi. Bạn có thể gieo cà rốt, tưới, về nhà ngủ rồi thu hoạch và bán ở sạp Dì Mận vào sáng mưa.

**Sau đêm 2, mở lại vườn sẽ chỉ hiện kết quả.** Bản thử này chưa có nút chơi lại. Nếu muốn giữ vườn để thử lại hoặc quay về P0-07, đóng game và sao chép [thư mục lưu](P0-06.md) trước khi chơi.

## Chạy từ mã nguồn

1. Mở Godot 4.8 Standard và chọn **Import** → [game/project.godot](game/project.godot).
2. Chờ Godot nhập tài nguyên rồi bấm **F5**. Dự án dùng GDScript và trình dựng hình Compatibility.
3. Dùng WASD hoặc mũi tên để đi, E tương tác với đích phía trước, Tab mở túi, Esc đóng bảng.
4. Đứng cạnh đất trống và quay về phía ô. Chọn cuốc bằng 1, bấm Space. Bấm E để chọn hạt, ↑/↓ để đổi loại và Enter để gieo. Chọn bình bằng 2, bấm Space để tưới. Bấm E xem dự báo hoặc thu cây có giỏ. Xem [hướng dẫn trồng cây](P0-07.md).
5. Tại sạp, nhấn E, dùng ↑/↓ chọn hàng và ←/→ đổi số lượng. Enter xác nhận, Esc hủy. Xem [cách thử vụ đầu](P0-05.md).

6. Quay về cửa nhà và nhấn E. Nhấn ↓ rồi Enter để ngủ sớm hoặc Esc để quay lại. Mỗi ngày kéo dài 12 phút hoạt động. Xem [đồng hồ và kết quả](P0-08.md).

Game tự lưu sau khi cuốc, gieo, tưới, thu hoạch, giao dịch, đổi ngày, đóng cửa sổ và mỗi 60 giây hoạt động. P0-08 đọc định dạng 1 và 2 rồi ghi định dạng 3 từ lần lưu kế tiếp.

## Kiểm tra P0-08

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
```

Hai ca đầu kiểm tra G01 và giao dịch trong bộ nhớ. Các ca còn lại dùng thư mục tạm riêng. Cả tám phải in `failed=0` và thoát mã 0. Bỏ `--headless` ở `planting.gd` để kiểm tra dấu tưới trên GPU. Kiểm tra cả nhật ký để phát hiện lỗi nạp tài nguyên.

[Thiết kế game](GDD.md) · [Thiết kế kỹ thuật](THIET-KE-KY-THUAT.md) · [Tiến độ](P0.md) · [Kiểm thử trạng thái ban đầu](P0-04.md)

Bản chạy Windows trong `build/`, bản ghép hình trong `P0-02/` và hướng dẫn môi trường riêng của người phát triển chỉ có trên máy cục bộ. Các liên kết tới chúng trong nhật ký phát triển không có tệp đích trên GitHub.

## Ghi công

Dự án sử dụng [Godot Engine](https://godotengine.org/license/), [Timbervale của ShedPixel](game/art/ShedPixel-Timbervale.txt), [Cozy Farm Crops & Tools của Cookomn](game/art/Cookomn.txt) và [Be Vietnam Pro theo SIL OFL 1.1](game/art/BeVietnamPro-OFL.txt). Giữ giấy phép tương ứng khi phân phối. Các tệp hình thuộc dự án game, không đóng gói lại thành bộ tài nguyên cạnh tranh.
