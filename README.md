# Nông Trại Chill

Game nông trại pixel art 2D chơi ngoại tuyến trên Windows. Phiên bản P0-06 cho phép thu cà rốt, xem túi, bán rau, mua hạt ở sạp Dì Mận và tiếp tục vườn đã lưu khi mở lại.

## Chạy từ mã nguồn

1. Mở Godot 4.8 Standard và chọn **Import** → [game/project.godot](game/project.godot).
2. Chờ Godot nhập tài nguyên rồi bấm **F5**. Dự án dùng GDScript và trình dựng hình Compatibility.
3. Dùng WASD hoặc mũi tên để đi, E tương tác với đích phía trước, Tab mở túi, Esc đóng bảng. Các phím 1, 2 và 3 đổi dụng cụ. Space hiện thông tin đích.
4. Nhấn E cạnh ô có giỏ để thu hoạch. Tại sạp, nhấn E, dùng ↑/↓ chọn hàng và ←/→ đổi số lượng. Enter xác nhận, Esc hủy. Xem [cách thử vụ đầu](P0-05.md).

Game tự lưu sau thu hoạch, sau giao dịch và khi đóng cửa sổ. Cứ 60 giây chơi, game lưu nếu vị trí hoặc hướng đã thay đổi. Dùng nút đóng cửa sổ hoặc Alt+F4 để thoát bình thường. Xem [cách lưu và phục hồi](P0-06.md).

## Kiểm tra P0-06

Mở PowerShell tại thư mục gốc. Ví dụ này giả định `godot` là lệnh Godot 4.8 trên PATH. Trên Windows có thể thay `godot` bằng `& 'đường-dẫn-đến-Godot_console.exe'`.

```powershell
godot --headless --path game --script res://tests/initial_state.gd
godot --headless --path game --script res://tests/market.gd
godot --headless --path game --script res://tests/save.gd
godot --headless --path game --import
godot --headless --path game --script res://tests/route.gd
godot --headless --path game --script res://tests/save_flow.gd
```

Hai ca đầu kiểm tra G01 và giao dịch trong bộ nhớ. Ba ca còn lại dùng thư mục tạm riêng để kiểm tra ghi, tải, đường đi, bàn phím và lỗi khi giao dịch. Cả năm phải in `failed=0` và thoát mã 0. Kiểm tra cả nhật ký để phát hiện lỗi nạp tài nguyên.

[Thiết kế game](GDD.md) · [Thiết kế kỹ thuật](THIET-KE-KY-THUAT.md) · [Tiến độ](P0.md) · [Kiểm thử trạng thái ban đầu](P0-04.md)

Bản chạy Windows trong `build/`, bản ghép hình trong `P0-02/` và hướng dẫn môi trường riêng của người phát triển chỉ có trên máy cục bộ. Các liên kết tới chúng trong nhật ký phát triển không có tệp đích trên GitHub.

## Ghi công

Dự án sử dụng [Godot Engine](https://godotengine.org/license/), [Timbervale của ShedPixel](game/art/ShedPixel-Timbervale.txt), [Cozy Farm Crops & Tools của Cookomn](game/art/Cookomn.txt) và [Be Vietnam Pro theo SIL OFL 1.1](game/art/BeVietnamPro-OFL.txt). Giữ giấy phép tương ứng khi phân phối. Các tệp hình thuộc dự án game, không đóng gói lại thành bộ tài nguyên cạnh tranh.
