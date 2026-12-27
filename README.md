# Nông Trại Chill

Game nông trại pixel art 2D chơi ngoại tuyến trên Windows. Với P0-07 bạn có thể cuốc đất, gieo, tưới, xem dự báo, thu cây chín sẵn và mua bán ở sạp Dì Mận. Vườn được lưu khi chơi. Đồng hồ và ngủ sang ngày thuộc P0-08, nên cây mới gieo chưa tự lớn.

## Chạy từ mã nguồn

1. Mở Godot 4.8 Standard và chọn **Import** → [game/project.godot](game/project.godot).
2. Chờ Godot nhập tài nguyên rồi bấm **F5**. Dự án dùng GDScript và trình dựng hình Compatibility.
3. Dùng WASD hoặc mũi tên để đi, E tương tác với đích phía trước, Tab mở túi, Esc đóng bảng.
4. Đứng cạnh đất trống và quay về phía ô. Chọn cuốc bằng 1, bấm Space. Bấm E để chọn hạt, ↑/↓ để đổi loại và Enter để gieo. Chọn bình bằng 2, bấm Space để tưới. Bấm E xem dự báo hoặc thu cây có giỏ. Xem [hướng dẫn trồng cây](P0-07.md).
5. Tại sạp, nhấn E, dùng ↑/↓ chọn hàng và ←/→ đổi số lượng. Enter xác nhận, Esc hủy. Xem [cách thử vụ đầu](P0-05.md).

Game tự lưu sau khi cuốc, gieo, tưới, thu hoạch, giao dịch và khi đóng cửa sổ. Cứ 60 giây chơi, game lưu nếu vị trí hoặc hướng đã thay đổi. P0-07 đọc bản lưu P0-06 và ghi định dạng mới từ lần lưu tiếp theo. Sao chép cả [thư mục lưu](P0-06.md) trước khi thử nếu muốn quay lại P0-06.

## Kiểm tra P0-07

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
```

Hai ca đầu kiểm tra G01 và giao dịch trong bộ nhớ. Các ca còn lại dùng thư mục tạm riêng. Cả bảy phải in `failed=0` và thoát mã 0. Bỏ `--headless` ở ca cuối để kiểm tra dấu tưới trên GPU. Kiểm tra cả nhật ký để phát hiện lỗi nạp tài nguyên.

[Thiết kế game](GDD.md) · [Thiết kế kỹ thuật](THIET-KE-KY-THUAT.md) · [Tiến độ](P0.md) · [Kiểm thử trạng thái ban đầu](P0-04.md)

Bản chạy Windows trong `build/`, bản ghép hình trong `P0-02/` và hướng dẫn môi trường riêng của người phát triển chỉ có trên máy cục bộ. Các liên kết tới chúng trong nhật ký phát triển không có tệp đích trên GitHub.

## Ghi công

Dự án sử dụng [Godot Engine](https://godotengine.org/license/), [Timbervale của ShedPixel](game/art/ShedPixel-Timbervale.txt), [Cozy Farm Crops & Tools của Cookomn](game/art/Cookomn.txt) và [Be Vietnam Pro theo SIL OFL 1.1](game/art/BeVietnamPro-OFL.txt). Giữ giấy phép tương ứng khi phân phối. Các tệp hình thuộc dự án game, không đóng gói lại thành bộ tài nguyên cạnh tranh.
