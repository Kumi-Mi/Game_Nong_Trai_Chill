# Nông Trại Chill · Cải thiện vườn 2D sau P1b-05

P1b-06 tạm dừng. Bản này giữ 24 luống gốc, vị trí cửa, sạp, cống, các bến và luật mùa vụ. Chơi bằng F5 trong Godot 4.8 hoặc mở `build/Polish/Windows/NongTraiChill.exe` trên máy phát triển.

## Chơi thử trong hai phút

1. Bấm **M** hoặc **Toàn vườn**. Hai vườn phía bắc thuộc bờ cao, hai vườn phía nam nằm ở bãi thấp. Khi chọn Giữ nước ngày mưa, chỉ luống thấp ngập. Đi thẳng lên hoặc xuống qua bốn bậc thang. Trong Godot, các sprite thuộc nhóm `stairs` dưới `Terrace` đánh dấu chân thang ở hàng 12. Bấm M để trở về camera bám người 2×.
2. Giữ hai phím như **W + D** để đi chéo. Dùng **Shift + W + D** để nhìn chéo tại chỗ ngoài sân. Bước chéo lâu hơn theo đúng quãng đường và không lách qua góc vật cản. Nhân vật dùng lại khung đi ngang ở hướng chéo. Đích công cụ theo đúng cả tám hướng.
3. Đến bãi cỏ bên trái luống cà rốt, chọn **4** và bấm trái vào các ô sát người. Chọn **1** để cuốc. Kiểm tra chỗ hai ô chỉ chạm góc và đường nối hai ô chung cạnh. Viền nằm trong từng ô 16 × 16. Tưới chéo bằng bình nâng cấp sẽ lấy ô góc cùng hai ô kề chạm góc đó. Bấm phải hoặc **E** để tương tác.
4. Đi sau tán cây rồi vòng ra trước. Tán che nhân vật mờ đi và đậm lại khi người đi ra. Dùng **5** để hạ cây trưởng thành trong ba nhát và dọn gốc bằng nhát thứ tư. Mọi cây rừng đều dùng chung quy tắc. **0** và **E** cho phép nhổ cây non. Hoa, bụi thấp và sậy là vật trang trí.
5. Có thể khai hoang tới mép đất trong bản đồ. Vẫn phải chừa đường, điểm tương tác, vùng đệm một ô quanh nước và vật cản cố định. Các bảng xác nhận lấp đất, nhổ cây và chi tiêu vẫn được giữ để tránh thao tác nhầm.

## Dữ liệu và kiểm tra

- Vườn P1b dùng `user://farm-p1b`. Nếu muốn quay lại P1b-05, sao lưu toàn bộ thư mục này trước khi chơi. Ngay lúc tính giờ nghỉ game có thể ghi v17. P1b-05 đọc tối đa v16.
- Vườn mới có 60 cây, gồm 5 vị trí cũ và 55 vị trí biên. Với v9–v16, thêm cây ở phần rìa mới mở khi ô chưa có cây, luống, cỏ đang hồi hoặc người đứng. Cây cũ giữ tuổi, số nhát và trạng thái đã chặt. Từ v17 danh sách cây theo bản lưu. P0 và các mẫu cũ vẫn ghi hướng theo bốn khung hình.
- [Bài kiểm thử vườn](game/tests/polish.gd) kiểm tra camera, ánh xạ chuột, che tán, mở cả tám ô, tốc độ, va chạm, hướng tưới và nâng dữ liệu. Chạy `godot --headless --path game --script res://tests/polish.gd` từ gốc kho sau khi Godot nhập tài nguyên.
- Đã kiểm tra 31 bộ chức năng, 57 tệp GDScript và chạy thử 120 khung hình. Bản Windows chạy trên hồ sơ riêng ở 1280 × 720 và 1920 × 1080. Ca tạo bốn luống quanh người và cuốc hai luống kết thúc với 28 luống sau khi lưu.
- Xem [hướng dẫn Godot 2D](HUONG-DAN-GODOT-2D.md) để chỉnh scene. Khi thay đổi diện tích bản đồ, cập nhật giới hạn Camera, nền ngoài biên, ranh cao độ và khung nhìn toàn vườn.

## Nguồn và hướng mỹ thuật

Bản này giữ pixel art 2D nhìn từ trên xuống. Nón có mầm xanh, đất, viền luống, bóng chân và bậc thang là các SVG riêng trong [game/art](game/art). Dùng độ sáng và màu đất để phân vùng, giữ giỏ và dụng cụ nhỏ hơn nhân vật. [Bài thử HD-2D của Vietlubu](https://blog.vietlubu.dev/posts/1.-hd2d-poc/) là tham khảo về chiều sâu. Với [Liminaut](https://www.youtube.com/watch?v=K3wkrHCIekM), chỉ đối chiếu được mô tả trailer. Không sử dụng hình từ hai sản phẩm này.

Thư viện cục bộ `P0-02/Thu-vien-Kenney` có ba ZIP, từng ảnh Preview và bản License kèm gói. Đã kiểm tra cả ba đều ghi CC0. Để giảm dung lượng, kho Git và bản Windows chỉ chứa tài nguyên đang dùng. Có thể tải lại từ các trang của tác giả.

| Bộ Kenney | Nên thử cho |
| --- | --- |
| [Tiny Town 1.1](https://kenney.nl/assets/tiny-town) | Nhà, hàng rào, công trình ở vùng khai hoang |
| [Tiny Dungeon 1.0](https://kenney.nl/assets/tiny-dungeon) | Hang, đạo cụ và quái nhỏ |
| [Tiny Battle 1.0](https://kenney.nl/assets/tiny-battle) | Vũ khí, vật phẩm, địa hình khu chiến đấu |

**Đề xuất chờ duyệt.** Thử thêm khung đi chéo riêng cho nhân vật và so sánh hai cỡ HUD trên cùng cảnh ngày mưa. Khi mở rộng bản đồ, ưu tiên tạo đường bờ theo lớp Elevation để tránh phải dời cả hình và quy tắc bằng tay.
