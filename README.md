# Nông Trại Chill

Game nông trại pixel art 2D chơi ngoại tuyến trên Windows. Phiên bản P0-04 có thể đi lại, chọn ô và xem trạng thái ban đầu của vườn. Thu hoạch, mua bán, đổi ngày và lưu tiến độ thuộc các mốc sau.

## Chạy từ mã nguồn

1. Mở Godot 4.8 Standard và chọn **Import** → [game/project.godot](game/project.godot).
2. Chờ Godot nhập tài nguyên rồi bấm **F5**. Dự án dùng GDScript và trình dựng hình Compatibility.
3. Dùng WASD hoặc mũi tên để đi, E xem đích phía trước, Tab mở túi, Esc đóng bảng. Các phím 1, 2 và 3 đổi dụng cụ. Space hiện thông tin đích.

## Kiểm tra P0-04

Mở PowerShell tại thư mục gốc. Ví dụ này giả định `godot` là lệnh Godot 4.8 trên PATH. Trên Windows có thể thay `godot` bằng `& 'đường-dẫn-đến-Godot_console.exe'`.

```powershell
godot --headless --path game --script res://tests/initial_state.gd
godot --headless --path game --import
godot --headless --path game --script res://tests/route.gd
```

Ca đầu kiểm tra G01 trong bộ nhớ mà không cần nhập ảnh, mở cửa sổ hay đọc bản lưu. Ca thứ hai kiểm tra đường đi và điều khiển trên cảnh thật sau khi nhập tài nguyên. Cả hai phải in `failed=0` và thoát mã 0.

[Thiết kế game](GDD.md) · [Thiết kế kỹ thuật](THIET-KE-KY-THUAT.md) · [Tiến độ](P0.md) · [Kiểm thử trạng thái ban đầu](P0-04.md)

Bản chạy Windows trong `build/`, bản ghép hình trong `P0-02/` và hướng dẫn môi trường riêng của người phát triển chỉ có trên máy cục bộ. Các liên kết tới chúng trong nhật ký phát triển không có tệp đích trên GitHub.

## Ghi công

Dự án sử dụng [Godot Engine](https://godotengine.org/license/), [Timbervale của ShedPixel](game/art/ShedPixel-Timbervale.txt), [Cozy Farm Crops & Tools của Cookomn](game/art/Cookomn.txt) và [Be Vietnam Pro theo SIL OFL 1.1](game/art/BeVietnamPro-OFL.txt). Giữ giấy phép tương ứng khi phân phối. Các tệp hình thuộc dự án game, không đóng gói lại thành bộ tài nguyên cạnh tranh.
