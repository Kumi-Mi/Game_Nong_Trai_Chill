# Nông Trại Chill

**[P1b-14 · Lúa, dưa hấu, nho, cá trê và cá mè](P1b.md)** · Mở `build/Quick/Windows/NongTraiChill.exe`. F5 và EXE dùng chung `user://farm-p1b`. Bản này đọc v25 và ghi v26. Nếu cần quay lại P1b-14, sao lưu cả thư mục trước khi mở vườn cũ. Các gói xuất nằm ngoài Git.

**Giống và loài mới** · Ở sạp Dì Mận, bấm Trang 1/2 để sang trang có táo, lúa, dưa hấu, nho, cá trê và cá mè. Bảng chọn hạt, các nhóm Nông sản, Hạt giống, Cá trong túi và Sổ cá cũng có nút đổi trang.

Gieo lúa trước ngày mưa để tận dụng bãi thấp. Khi Giữ nước, lúa chịu ngập nhưng mất thưởng đất cải tạo và phân bón. Sau khi hái nho lần đầu, chăm lại cây trên cùng luống để thu lứa cuối. Cá mè xuất hiện từ 10:00 đến trước 14:00 tại hồ và cầu. Cá trê từ 18:00 đến trước 22:00 tại hồ, cầu và ruộng ngập. Bèo chỉ nhắm hai loài này trong giờ xuất hiện.

Chỉnh nút Page và các dòng mới trong [hud.tscn](game/hud.tscn) dưới Dialogs → Shop, Bag, Seeds và FishBook. Hình cây và cá nằm trong [harvest.svg](game/art/harvest.svg).

**Câu cá** · Mở Túi đồ → Món ăn → Cá kho cà rốt → Ăn một phần. Vùng xanh rộng hơn khi gặp cá lớn hoặc hiếm trong 3, 5 hoặc 7 phút chơi tùy hạng món. Hiệu lực canh vẫn chạy riêng. Nếu cá kho hết giờ giữa lượt, vùng xanh giữ nguyên đến khi thu cần.

Mở Sổ cá để xem số cá lớn, số cá hiếm và lần bắt gần nhất của từng loài. Một con vừa lớn vừa hiếm tăng cả hai bộ đếm nhưng chỉ thêm một cá vào túi. Giá bán vẫn là 8 xu/con.

Trong Godot, chỉnh đồng hồ cá kho ở [stew.tscn](game/stew.tscn) và dòng gần nhất tại `Dialogs/FishBook/Detail/Latest` trong [hud.tscn](game/hud.tscn).

**Thương nhân** · Vườn mới đón Chú Hải ở bến phía nam vào ngày 3. Vườn cũ đã qua ngày 3 đón chú vào sáng hôm sau. Xem ngày hẹn ở sạp Dì Mận. Đứng sát bến, bấm vào Chú Hải bằng tay không hoặc chuột phải. Chọn hàng, chỉnh số lượng rồi bấm Mua. Hạt và gỗ vào túi ngay.

Xem số phân hữu cơ trong Túi đồ → Vật tư. Sau khi gieo rau mùa, bấm chuột phải vào luống cạnh người rồi chọn Bón phân. Mỗi vụ bón một lần trước khi chín. Chăm đủ và tránh ngập để nhận thêm một sản phẩm.

Trong Godot, chỉnh nhân vật và thuyền ở [trader.tscn](game/trader.tscn), quầy ở [trader_shop.tscn](game/trader_shop.tscn) và thông báo ở [visit.tscn](game/visit.tscn). Bật mắt của node gốc để xem trước. Vùng tương tác dùng bến phía nam hiện có.

**Bếp nhà** · Bấm nồi bên phải trong nhà. Canh rau củ dùng 1 cà rốt và 1 bắp cải. Cá kho dùng 1 cá rô và 1 cà rốt. Bấm **Bắt đầu nấu**, rồi **Tắt bếp** khi kim chạm vùng xanh. Có thể bật **Hỗ trợ từng bước** trước khi nấu để tự tăng nhiệt. Xem thành phẩm trong **Túi đồ → Món ăn**. Cô Sen có quầy riêng bên trái Dì Mận, mua từng hạng theo giá nguyên liệu ngày bán.

**Ăn canh** · Đứng yên, mở **Túi đồ → Món ăn**, chọn canh rồi bấm **Ăn một phần**. Tốc độ đi bộ tăng 20% trong 3 phút với canh lệch lửa, 5 phút với canh vừa chín hoặc 7 phút với canh hoàn hảo. Ăn tiếp sẽ hỏi trước khi thay thời lượng cũ. Chọn **Hủy** để giữ cả món và thời gian đang có. Đồng hồ ở góc trên bên trái tạm dừng trong các bảng, khi mất tiêu điểm hoặc khi đóng game. Ngủ qua ngày giữ nguyên thời gian còn lại.

Trong Godot, mở [farmer.tscn](game/farmer.tscn) → Actions → eat để sửa hoạt ảnh. Mốc contact quyết định lúc trừ món. Chỉnh đồng hồ ở [soup.tscn](game/soup.tscn).

Chỉnh [bảng nấu và bán](game/kitchen.tscn), [bếp](game/stove.tscn) và [chủ quán](game/chef.tscn) trong Godot. Dữ liệu món ở [recipes.gd](game/recipes.gd).

**Vườn táo** · Mở **Sạp Dì Mận → Trang 2** để mua cây 30 xu hoặc bán táo 3 xu/quả. Chọn tay không và bấm ô cỏ trống bên cạnh. Nếu mang cả hạt rừng, bấm **Chọn táo** rồi **Trồng tại đây**. Sau 3 đêm hoặc 12 giờ nghỉ, cây trưởng thành. Từ sáng kế tiếp vào mùa Hạ và Thu, cây thêm 2 quả mỗi ngày, giữ tối đa 6. Bấm vào gốc bằng tay không để hái hết. Bấm khi hết quả để bứng về túi. Cây trong túi giữ tuổi và ngừng lớn. Xem cây ở **Vật tư**, táo ở **Nông sản**. Chỉnh vị trí quả trong [apples.tscn](game/apples.tscn).

**Cải tạo đất** · Bấm phải vào luống trống. Nếu bảng hạt giống mở ra, chọn **Xem đất**. Bấm **Cải tạo** để trả 30 xu một lần cho ô này. Dấu vàng đánh dấu đất cấp 1. Mỗi vụ chăm đủ và không ngập được thêm 1 sản phẩm, cộng dồn với phù sa. Cà chua cần chăm một lần và xét ngập lúc chín. Lấp luống vẫn giữ cấp đất.

**Chỉnh vườn bằng Godot 2D** · Mở [world.tscn](game/world.tscn) để vẽ đường và di chuyển cây, [farmer.tscn](game/farmer.tscn) để sửa hoạt ảnh, [hud.tscn](game/hud.tscn) để sửa giao diện. Xem [hướng dẫn từng bước](HUONG-DAN-GODOT-2D.md) trước khi đổi bố cục.

Game nông trại pixel art 2D chơi ngoại tuyến trên Windows. P1a-12 chơi liên tục qua bốn mùa. Bạn có thể trồng rau, mua bán với Dì Mận, câu cá ở hồ và giữ nước để nhận thưởng khi câu ở bờ ruộng. Cây tiếp tục lớn khi đóng game.

**Chơi bản Windows P1a-12** · Giải nén gói cục bộ `build/P1a-12/NongTraiChill-P1a-12-Windows-x64.zip` rồi mở `NongTraiChill.exe`. Chọn bằng chuột hoặc W/S và Enter. **Chơi mới** bắt đầu ngày 1 với 40 xu. Nếu đã có vườn, chọn **Xác nhận chơi mới** để thay vườn hoặc Esc để hủy. **Tiếp tục** mở vườn đã lưu.

**Bản EXE cũ P1a-12** dùng vườn tại `user://farm-p1a`. P1a-12 tiếp tục dùng v13 như P1a-11, đọc v5–v12 và ghi v13 khi lưu, kể cả lúc tính giờ nghỉ. Nếu muốn chơi lại P1a-10, hãy sao lưu thư mục trước khi mở. Bản cũ không đọc được v13. Khi nâng từ v12 trở về trước, cá cũ vẫn còn trong túi và sổ tính từ lần câu mới. Vụ đã gieo giữ cách tính cũ tới khi thu. [P0-15](P0-15.md) cùng hai vườn thử vẫn dùng `user://farm` riêng.

**[Bản cải thiện 2D sau P1b-05](CAI-TIEN-2D.md)** · Chạy bằng F5 hoặc mở `build/MouseUI/Windows/NongTraiChill.exe`. Bấm **M** để đổi giữa toàn vườn và camera theo chân. Có thể tiếp tục vườn P1b cũ. Sao lưu `user://farm-p1b` trước khi mở nếu cần quay lại [P1b-05](P1b-05.md). Bản mới ghi v17 kể cả lúc tính giờ nghỉ. P1b-05 chỉ đọc đến v16.

**Bến Cũ** · Mở sạp Dì Mận, bấm **Bến Cũ**. Chọn nhóm 6 cà rốt + 2 bắp cải hoặc 4 cá rô + 2 cá diếc. Bấm dòng hoặc cuộn để chọn món, dùng +/− để đổi số lượng, bấm **Góp** để chuyển hàng. Chọn **Sang rút** để lấy lại đồ trước khi sửa quầy. Bấm **Dì Mận** để quay lại sạp.

**Sửa và trang trí quầy** · Khi đủ hàng, bấm **Xem trước quầy**, chọn màu bạt rồi bấm **Sửa quầy**. Chỉ **Xác nhận sửa** mới dùng hết vật phẩm đã góp. Sau khi sửa, vào lại Bến Cũ để đổi màu bạt và dùng hai mũi tên để chọn hình rau đã thu hoặc cá đã bắt. Chọn **Bỏ hình** để gỡ. Bấm **Lưu thay đổi** để áp dụng. Trang trí miễn phí, kể cả khi đã bán hết hàng.

**Lịch và câu cá** · Đồng hồ hiện mùa, ngày và tháng. Chọn 3 để xem vùng câu.

**Thả bèo** · Trước lần thả cần đầu ngày không mưa, hướng vào luống thấp trống trong 6 ô từ bờ câu ruộng. Mở **Túi → Cá → Sổ cá**, chọn loài đã bắt, bấm **Thả bèo** rồi xác nhận trên bảng hiện ra. Tự giật ở cầu tre để nhận đúng loài một lần. Bèo giữ luống đến sáng mai.

## Thanh công cụ và chuột

- Đi bằng WASD hoặc phím hướng. Mở Túi → Công cụ hoặc một nhóm vật phẩm. Kéo món vào ô 1–6 hoặc nhấp đúp để gán vào ô trống đầu tiên. Kéo đè để thay, bấm phải để bỏ gán. Bấm ô hoặc phím số tương ứng để cầm, bấm lại hoặc nhấn 0 để cất.
- Mỗi vườn nhớ sáu ô riêng. Khi chưa từng gán, thanh trống. Mở lại game luôn bắt đầu tay không. Món vừa nhận tự vào ô trống nếu chưa có trên thanh. Hết món sẽ trống ô. Thanh đầy vẫn nhận vào túi. Cầm hạt và bấm từng ô hợp lệ để gieo liên tiếp.
- Dấu vàng chỉ vị trí trước cửa nhà và các quầy. Có thể tiếp cận từ ô kề. Phần mái mờ khi che người, thân công trình vẫn chặn bước.
- Bấm trái vào một trong tám ô kề để tự quay và dùng dụng cụ. Tay không tương tác, riêng cây cần rơm thì bấm trái để phủ. Bấm phải để xem, tương tác như E hoặc đóng bảng. Bấm xa không tự đi.
- Bấm trực tiếp vào dòng để gieo, ngủ, chọn nước, lấp luống, trồng cây, nhổ cây non hoặc nâng bình. **Đóng** và chuột phải giúp hủy trước khi chọn. Các phím tắt cũ vẫn hoạt động.
- Cuộn để chuyển nhóm trong túi hoặc đổi dòng ở sạp, Bến Cũ, sổ cá và bảng gieo hạt. Cuộn chỉ đổi lựa chọn. Khi giao dịch, chọn dòng, chỉnh số lượng bằng +/− rồi bấm **Mua**, **Bán**, **Góp** hoặc **Rút**.
- Khi câu, bấm trái để thả hoặc giật, bấm phải hoặc **Hủy câu** để thu cần. Mở túi tạm dừng câu, đóng túi để tiếp tục.

Xem [sổ đề xuất và quyết định](SO-DE-XUAT.md) trước khi lên mốc tiếp theo.

## Thử P1a-12

Xem [kết quả nghiệm thu tháng đầu](P1a-12.md) về hai nhánh cống, lợi nhuận, vườn 178 luống và cách đo thời gian khung. Mốc này giữ nguyên luật P1a-11 và giảm thời gian ghi dự phòng.

- **Sổ cá.** Nhấn **F** hoặc mở **Túi → Cá → Sổ cá**. Chọn loài bằng chuột hoặc W/S. Khi tự câu đủ hai loài khác nhau, bấm **Ghim** hoặc Enter để xem giờ thuận lợi cạnh đồng hồ. Chọn lại để bỏ ghim. Đang thả câu chỉ xem được sổ.
- **Điểm câu.** Ở hồ và cầu tre có rô, diếc, chép, lóc. Ruộng ngập có ba loài đầu. Xem [bảng mùa, giờ và điều kiện](P1a.md#15-p1a-11--sổ-cá).

- **Cà chua.** Ở sạp, nhấn W từ dòng đầu rồi Enter để mua một hạt giá 3 xu. Trên luống đã xới, nhấn E → W → Enter để gieo. Chăm một lần rồi đợi 120 giây thực. Đồng hồ chạy cả trong túi, bảng tạm dừng và khi tắt game. Có giỏ thì nhấn E để thu. Mỗi quả bán được 2 xu. Gieo mùa Hạ được thêm 1 quả.
- **Đọc đồng hồ.** Số vàng trên cây mùa là số bước còn lại. Quay về phía cây để xem thời gian đến bước tiếp theo nếu chơi liên tục. Cà chua hiển thị phút và giây còn lại đến khi chín.

- **Cây mùa.** Gieo cà rốt vào Xuân, ngô vào Hạ, bí đỏ vào Thu hoặc bắp cải vào Đông để được thêm 1 sản phẩm. Gieo sát cuối mùa vẫn giữ thưởng. Xem [bảng hạt, ngày thu và giá](P1a.md#13-p1a-09--cây-theo-mùa-sạp-và-túi).
- **Túi và sạp.** Tab mở túi, Q/R hoặc bấm tên nhóm để đổi trang. Hai ngày đầu dùng giá chuẩn. Cà chua luôn giữ giá 2 xu. Từ ngày 3, so giá hôm nay với giá chuẩn tại sạp trước khi bán. Giá hạt và cá giữ nguyên.

- **Phù sa.** Giữ nước rồi qua đêm. Sáng hôm sau, gieo vào bất kỳ luống thấp nào, kể cả luống mới cào và xới. Bảng chọn hạt báo trước phần bồi +1. Một vườn giữ tối đa một phần.
- **Bình 3 ô.** Tự thu hai loại rau khác nhau, kể cả cây có sẵn. Tại sạp Dì Mận, nhấn **E → 2 → S → Enter** để nâng bình một lần với 80 xu. Esc quay lại sạp. Ngoài sân dùng **2 → Space** để tưới các ô viền xanh. Giữ Shift và bấm hướng để xoay hàng.

## Chạy từ mã nguồn

1. Mở Godot 4.8 Standard và chọn **Import** → [game/project.godot](game/project.godot).
2. Chờ Godot nhập tài nguyên rồi bấm **F5**. Dự án dùng GDScript và trình dựng hình Compatibility.
3. Đi bằng WASD hoặc mũi tên, bấm hai hướng cùng lúc để đi chéo, kể cả trên cây và luống ngập. Giữ **Shift** rồi nhấn hướng để quay tại chỗ ngoài sân. Viền vàng đánh dấu ô liền kề sẽ nhận thao tác. E tương tác, Tab mở túi và Esc đóng bảng.
4. Mặc định tay không. Nhấn 0 để cất dụng cụ. Đứng cạnh đất trống và quay về phía ô. Chọn ô đã gán cuốc, bấm Space. Bấm E để chọn hạt, ↑/↓ để đổi loại và Enter để gieo. Chọn ô đã gán bình, bấm Space để tưới. Bấm E xem dự báo hoặc thu cây có giỏ. Xem [hướng dẫn trồng cây](P0-07.md).
5. Tại sạp, nhấn E, dùng ↑/↓ chọn hàng và ←/→ đổi số lượng. Enter xác nhận, Esc hủy. Xem [cách thử vụ đầu](P0-05.md).

6. Nhấn E ở cửa để vào nhà. Đứng cạnh giường bên trái, quay về giường và nhấn E, sau đó ↓ và Enter để ngủ. Esc đóng bảng. Đứng trên thảm ở cửa dưới, nhìn xuống và nhấn E để ra sân. Mỗi ngày kéo dài 12 phút hoạt động. Xem [đồng hồ và kết quả](P0-08.md).

7. Sáng ngày 2, theo đường ngang giữa vườn sang phải rồi rẽ xuống cống gỗ. Quay về phía cống, nhấn E, dùng ↑/↓ để chọn. Enter chốt một lần. E hoặc Esc để sau. Xem [cống và dấu trạng thái đất](P0-09.md).

8. Đóng game để nghỉ. Bốn cây mùa lớn một bước mỗi 4 giờ thực, tối đa 8 giờ chung mỗi ngày game. Nếu bãi thấp có thể chín trong lúc vắng và chưa chọn nước, game cảnh báo trước khi thoát. Enter lưu và thoát, Esc quay lại. Xem [giờ nghỉ và tự xả](P0-10.md).

9. Chọn cần khi đứng sát bờ đông, bờ nam hoặc trên cầu tre. Nhấp chuột trái vào nước để ném theo hướng đó, tối đa 6 ô. Ở điểm câu cũ có thể dùng Space. Chờ qua các nhịp nhấp mồi, nhấn chuột trái hoặc Space khi kim vào vùng xanh. Esc thu cần, Tab dừng để xem túi. Lượt hướng dẫn chỉ có ở cầu tre.

10. Ngày mưa, cần ít nhất một luống thấp để chọn Xả hoặc Giữ. Luống thấp mở thêm trong ngày theo lựa chọn đã chốt. Khi Giữ nước, đứng ở bờ câu giữa hai bãi. Space nhắm ô ngập gần nhất, chuột trái chọn ô ngập trong bán kính 6 ô. Nếu không có ô phù hợp, hãy ra hồ. Hai con đầu ở đây thưởng 5 xu mỗi con. Cá vẫn vào túi, có thể bán cho Dì Mận với giá 8 xu mỗi con. Xem [cách nhận thưởng và mua lại hạt khi hết xu](P0-12.md).

11. Nhấn Esc khi đang đi lại hoặc xem lịch ở giường để biết thời tiết hai ngày tới. Mỗi mùa dài 7 ngày, mỗi tháng 28 ngày. Ngày hạn chỉ cần tưới bờ cao, riêng ngô chịu hạn. Bãi thấp được mương cấp nước tự động. Mỗi ngày mưa lớn có thể chốt lại cống.

12. Ngày rét, bắp cải có dấu khiên và tự chịu rét. Đứng cạnh cây có dấu bông tuyết, quay về phía cây, nhấn 0 để cất dụng cụ rồi Space để phủ rơm miễn phí. E vẫn xem thông tin hoặc thu hoạch. Rơm vàng ở gốc báo cây đã được giữ ấm.

13. Chọn **cào đất** và hướng về cỏ. Viền vàng cho phép **Space** mở luống, viền đỏ kèm lý do. Cuốc trước khi gieo. **Cào đất rồi Space** trên luống trống chưa ngập sẽ hỏi trước khi lấp. Mặc định Hủy, nhấn S rồi Enter để lấp. Hướng cào vào ô vừa lấp để xem thời gian còn lại. Cỏ hồi sau 120 giây thực kể cả khi đóng game.

14. **Rừng** có 60 cây khi chơi mới. Chặt được mọi cây trưởng thành kể cả ở rìa vườn. Chọn **rìu**, nhấn Space từng nhát. Nhát 3 nhận 3 gỗ và 1 hạt, nhát 4 dọn gốc. Chọn **0** rồi nhấn **E** vào ô cỏ để trồng hoặc cây non để nhổ lấy lại hạt. Nhấn S và Enter để xác nhận. Cây trưởng thành sau 3 đêm hoặc 12 giờ nghỉ, có thể cộng dồn. Dì Mận bán hạt rừng giá 5 xu mỗi hạt. Có thể trồng thêm khi còn chỗ và lối đi.

15. **Hàng rào** · Chọn **hàng rào** rồi bấm trái vào ô cỏ kề để dựng với 2 gỗ. Bấm phải để tháo rào. Chỉ rào tự dựng hoàn 2 gỗ. Các đoạn có thể nối liền nhau. Chừa một ô trống cả tám hướng giữa rào với cây và luống. Game tự lưu khi dựng hoặc tháo.

Game tự lưu khi cà chua chín, sau mỗi nhát rìu, trồng hoặc nhổ cây rừng, cào, lấp, cuốc, gieo, tưới, thu hoạch, giao dịch, chốt cống, bắt cá, đổi ngày, xử lý giờ nghỉ, đóng cửa sổ và mỗi 60 giây hoạt động. Lượt tự lưu định kỳ đợi hết động tác hoặc lượt câu. Trong nhà, vị trí ghi xuống đĩa là ô trước cửa ngoài sân. Thoát trước mốc chạm của động tác làm vườn sẽ không đổi đất hay vật phẩm. Cá được chốt trước hoạt ảnh kéo về.

## Kiểm tra P1b, P1a-12 và hồi quy P0

[P1b-01](P1b-01.md) dùng bốn vườn riêng để đối chiếu với P1a-12. Bản gốc v13 có thể tạo lại ở commit `ea68bfb`. Chạy bài đối chứng trên nhánh hiện tại sẽ tạo bản theo định dạng v26.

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
godot --headless --path game --script res://tests/fishing.gd
godot --headless --path game --script res://tests/results.gd
godot --headless --path game --script res://tests/editor.gd
godot --headless --path game --script res://tests/actions.gd
godot --headless --path game --script res://tests/p1a.gd
godot --headless --path game --script res://tests/weather.gd
godot --headless --path game --script res://tests/land.gd
godot --headless --path game --script res://tests/rake.gd
godot --headless --path game --script res://tests/forest.gd
godot --headless --path game --script res://tests/silt.gd
godot --headless --path game --script res://tests/pointer.gd
godot --headless --path game --script res://tests/seasons.gd
godot --headless --path game --script res://tests/crop_clock.gd
godot --headless --path game --script res://tests/fish_book.gd
godot --headless --path game --script res://tests/month.gd
godot --headless --path game --script res://tests/p1b_baseline.gd
godot --headless --path game --script res://tests/p1b_hints.gd
godot --headless --path game --script res://tests/duckweed.gd
godot --headless --path game --script res://tests/contributions.gd
godot --headless --path game --script res://tests/repair.gd
godot --headless --path game --script res://tests/polish.gd
```

Hai ca đầu kiểm tra G01 và giao dịch trong bộ nhớ. Các ca còn lại dùng thư mục tạm riêng. Cả 31 bộ phải in `failed=0` và thoát mã 0. Bỏ `--headless` ở `planting.gd`, `water.gd`, `fishing.gd`, `land.gd` và `results.gd` để kiểm tra dấu tưới, mưa, phao, viền luống và menu kết quả trên GPU. Kiểm tra cả nhật ký để phát hiện lỗi nạp tài nguyên.

### Đo thời gian khung, lưu game và bộ nhớ

Chạy riêng [bài đo P0-14](P0-14.md) trong cửa sổ có GPU. Giữ cửa sổ ở phía trước và không bấm phím trong lúc đo. Dùng Godot Standard cùng phiên bản với dự án. Bài đo dùng thư mục tạm, tự kết thúc và in `PROFILE failed=0` nếu các thao tác đều thành công.

```powershell
godot --path game --debug --profiling --gpu-profile --script res://tests/profile_farm.gd
```

Các dòng `TIMING` dùng microgiây. `MEM` ghi số đối tượng, node và bộ nhớ theo byte sau mỗi 50 lượt. `SIMULATED_FOCUS` đếm số lần bài đo phải gửi lại tín hiệu nhận tiêu điểm cho cảnh thử. Bỏ các cờ `--debug --profiling --gpu-profile` để đo đối chứng khi không bật profiler.

[Thiết kế game](GDD.md) · [Thiết kế kỹ thuật](THIET-KE-KY-THUAT.md) · [Tiến độ P0](P0.md) · [Kế hoạch P1a](P1a.md) · [Kiểm thử trạng thái ban đầu](P0-04.md)

Bản chạy Windows trong `build/`, bản ghép hình trong `P0-02/` và hướng dẫn môi trường riêng của người phát triển chỉ có trên máy cục bộ. Các liên kết tới chúng trong nhật ký phát triển không có tệp đích trên GitHub.

## Ghi công

Dự án sử dụng [Godot Engine](https://godotengine.org/license/), [Timbervale của ShedPixel](game/art/ShedPixel-Timbervale.txt), [Cozy Farm Crops & Tools của Cookomn](game/art/Cookomn.txt) và [Be Vietnam Pro theo SIL OFL 1.1](game/art/BeVietnamPro-OFL.txt). Giữ giấy phép tương ứng khi phân phối. Các tệp hình thuộc dự án game, không đóng gói lại thành bộ tài nguyên cạnh tranh.
