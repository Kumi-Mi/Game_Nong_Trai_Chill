# Nông Trại Chill · Thiết kế kỹ thuật P0 v1.0

[Luật G01–G06](GDD.md) · [Công việc và ca kiểm tra](P0.md)

**Phạm vi.** Một chương trình Windows chạy offline, một thế giới cục bộ đang hoạt động, một người điều khiển. Đã có [cảnh di chuyển và chọn đích](P0-03.md), [trạng thái ban đầu G01](P0-04.md), [thu hoạch, túi và giao dịch](P0-05.md) cùng [lưu và phục hồi](P0-06.md) trong `game/`. GDD quyết định hành vi, tài liệu này quy định cách bảo vệ dữ liệu và kiểm chứng hành vi. Nếu hai tài liệu khác nhau, báo điểm vênh trước khi code.

## 1. Quyết định công nghệ

**ADR-01 · Đã chọn Godot.** Dùng [Godot Standard cho Windows](https://godotengine.org/download/windows/) với [GDScript có kiểu](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html). Mốc tham chiếu là 4.8 x86-64, trình kết xuất Compatibility. Khi tới bước cài, kiểm tra bản thực tế trên máy và mẫu xuất trùng phiên bản. Ghi phiên bản đã thử, giữ ổn định trong P0.

| Tiêu chí | Godot | Unity |
|---|---|---|
| Giấy phép | [MIT](https://godotengine.org/license/), giữ thông báo và giấy phép liên quan khi phân phối | [Unity Personal](https://unity.com/products/unity-personal) có thể miễn phí khi đáp ứng [điều khoản](https://unity.com/legal/editor-terms-of-service/software). Ngưỡng Total Finances hiện là 200.000 USD trong 12 tháng gần nhất. |
| Lập trình | GDScript có kiểu, dùng trực tiếp trong editor, phù hợp cho một bản đồ 2D và các lớp luật nhỏ | [C# trong Unity](https://docs.unity3d.com/6000.0/Documentation/Manual/scripting.html) thuận lợi nếu đã có thư viện, kiểm thử và kinh nghiệm C# cần tái sử dụng. |
| Quy trình P0 | Editor, debugger, profiler, dòng lệnh và export Windows đáp ứng đủ việc. Bản Standard không cần bộ C# cho GDScript. | Có thể đáp ứng game này. Chưa có tài sản Unity hay thư viện C# bắt buộc đáng để đổi quy trình. |

OOP và SOLID khả thi ở cả hai. Lợi thế thực tế của Godot cho dự án này là ít thành phần cần quản lý và giấy phép đơn giản. Đánh đổi là GDScript có hệ kiểu linh hoạt hơn C#, cần kiểm tra chặt dữ liệu tải từ tệp và kiểm thử lúc chạy. Không kết luận engine nào có FPS cao hơn khi chưa đo. Chỉ mở lại quyết định khi có yêu cầu nền tảng, thư viện hay công cụ thật sự không đáp ứng.

## 2. Ranh giới hướng đối tượng

**ADR-02 · Đề xuất.** Dùng đối tượng giữ trạng thái cùng quy tắc của chính nó, ghép bằng thành phần. Dưới đây là trách nhiệm, không phải yêu cầu tạo mỗi dòng thành thư mục, lớp cơ sở hay plugin riêng.

| Thành phần | Sở hữu | Giới hạn |
|---|---|---|
| Cảnh chính, nhân vật và UI | Nhập liệu, di chuyển, xác định đích, vẽ 24 ô và phản hồi | Gửi một ý định tới phiên. Không tự trừ xu, khóa cống, thêm cá hay ghi tệp. |
| Phiên chơi | Một trạng thái thế giới, quy trình đổi ngày, khôi phục giờ nghỉ, phối hợp hành động liên quan nhiều đối tượng | Chỉ có một nơi chấp nhận thay đổi. Không tính lặp công thức đất trong giao diện. |
| Ô đất | Mã ô, cao độ, trạng thái xới, cây hiện tại, tiến độ và kết quả đã khóa | Cùng một quy tắc dự báo và chốt sản lượng. Không biết cửa hàng hoặc đồng hồ máy. |
| Túi và ví | Số xu, số lượng từng loại, giao dịch mua bán | Kiểm tra đủ hàng, đủ xu và số lượng dương trước khi thay đổi. Không biết phím và nhãn UI. |
| Lượt câu | Điểm thả, thời gian đợi, cửa sổ giật và kết quả duy nhất | Trả một kết quả cho phiên. Phiên mới ghi cá và thưởng cùng lần. |
| Lưu cục bộ | Chuyển trạng thái thành dữ liệu, kiểm tra phiên bản, ghi và phục hồi | Không tính giá, thưởng hay chọn hướng nước. |

Đồng hồ ngày, hướng nước và số lượt thưởng là trạng thái của phiên. Giữ chúng ở đó tới khi thật sự cần tách. Các thông số cây và giá dùng một bảng nhỏ chỉ đọc. Các đối tượng đang lớn phải có dữ liệu riêng. [Resource của Godot](https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html) có thể dùng cho cấu hình, tránh sửa chung một tài nguyên để biểu diễn nhiều cây.

**Luồng thao tác.** Điều khiển chọn đích → phiên kiểm tra điều kiện → tính kết quả dự kiến → kiểm tra bất biến → lưu thay đổi cần bền vững → công bố kết quả cho UI. Dùng thông báo trực tiếp hoặc signal ở ranh giới cảnh. Tránh chuỗi nhiều nơi cùng nghe và cùng sửa túi. Dự báo chỉ đọc và tuyệt đối không tiêu lượt thưởng.

### SOLID áp dụng vào đúng chỗ

| Nguyên tắc | Quy ước kiểm tra khi review |
|---|---|
| S · Một trách nhiệm | Sửa công thức năng suất không đụng mã vẽ. Thay vị trí HUD không thay dữ liệu lưu. |
| O · Mở rộng có kiểm soát | Thêm cây cùng cơ chế bằng dữ liệu. Tách chiến lược mới khi thực sự có quy tắc khác. |
| L · Thay thế được | Nơi có đối tượng thay thế, ví dụ kho lưu thử và thật, cả hai phải trả cùng ý nghĩa thành công, lỗi và trạng thái cũ còn đọc được. Không ép mọi vật phẩm thừa kế một lớp có hành vi không phù hợp. |
| I · Giao tiếp nhỏ | Màn hình cống chỉ cần dự báo và xác nhận lựa chọn. Không trao quyền sửa mọi ô hay ví. |
| D · Đảo phụ thuộc | Phiên nhận số giây đã chơi, mốc UTC và giá trị ngẫu nhiên từ bên ngoài. Khi thử đưa số cố định. Lớp luật không gọi trực tiếp đồng hồ hệ điều hành, đọc tệp hay truy cập scene tree. |

Đề xuất dùng lớp GDScript có kiểu cho luật thuần, Node cho thành phần cần vòng đời cảnh. Không tự xây bộ khung tiêm phụ thuộc, hệ sự kiện toàn cục, lớp cơ sở cho từng cây, máy chủ giả hoặc thư viện mạng. OOP giúp rõ trách nhiệm, không tự bảo đảm ít bộ nhớ hay chạy nhanh.

## 3. Trạng thái và giao dịch

| Phạm vi | Điều cần giữ |
|---|---|
| Phiên | Mã thế giới, phiên bản dữ liệu, số thứ tự bản lưu, ngày 1/2 hoặc kết quả, giây hoạt động trong ngày, vị trí và hướng đứng hợp lệ. P0 suy thời tiết từ ngày. |
| Đất | P0 có 24 mã duy nhất theo tọa độ. Khi mở đất, dùng thêm mã vùng và lưu các ô đã thay đổi. Mỗi ô có trạng thái xới, loại cây hoặc trống, tiến độ, giờ lẻ quy về giây, trạng thái tưới, ngày đã xét chăm, số phạt và sản lượng khóa nếu chín. |
| Nước và câu | Hướng chưa chọn, xả hoặc giữ, nguyên nhân tự xả nếu có, số cá ruộng đã thưởng từ 0 đến 2, cờ hỗ trợ lượt đầu. Không tiếp tục một phao dang dở khi tải. |
| Kinh tế | Ví và số lượng hạt, nông sản, cá theo mã ổn định. Giá chuẩn trong bảng cấu hình. Không lưu tổng tiền dự kiến như số dư thật. |
| Thời gian nghỉ | Mốc UTC đã xử lý và số giây nghỉ đã dùng trong ngày, từ 0 đến 28.800. |
| Kết thúc | Trạng thái đã hoàn tất, ảnh chụp số liệu cuối ngày 2 gồm hướng, tiền, túi, đất, số lượt thưởng. Không phát lại thao tác khi mở kết quả. |

**Ràng buộc.** Cây chín và cây trống không nhận thời gian lớn. Một ô thu được đúng một lần. Không cho gieo, chốt hoặc mua từ màn hình đang đóng. Chỉ được có một lượt câu hoạt động. Số lượt thưởng dùng chung cho ngày và chỉ tăng sau thành công tại ruộng ngập. Khóa đầu vào thay đổi dữ liệu khi đang xử lý kết thúc ngày hoặc ghi một giao dịch. Nếu nhấn lặp, kết quả cũ không được phát lại. Tiền bán, số hàng mất và số xu mới phải thuộc cùng một phiên bản lưu.

**Điều khiển.** Dùng [InputMap](https://docs.godotengine.org/en/stable/tutorials/inputs/inputevent.html) với hành động di chuyển, tương tác, chọn dụng cụ, sử dụng, túi, xác nhận, hủy. Ưu tiên bảng đang mở → lượt câu → tương tác thế giới. Khi đã xử lý một lần bấm thì không truyền tiếp. Chưa làm điều khiển cảm ứng.

## 4. Hai đồng hồ

- **Trong phiên.** Tích lũy thời gian hoạt động từ vòng chạy khi không bị dừng. 720 giây hoạt động ứng với 960 phút game. 45 giây thực được một giờ game. Ngày chạm 720 giây chỉ kết chuyển một lần. Khi có phao, khóa giờ ở 22 giờ, vẫn cho đồng hồ lượt câu đang dở chạy hết sau khi bỏ tạm dừng. Không cộng một khoảng nhảy lớn khi lấy lại tiêu điểm.
- **Khi mở thế giới.** Dùng thời gian Unix UTC để tính khoảng vắng, tách khỏi thời gian hoạt động. [Tài liệu Time](https://docs.godotengine.org/en/stable/classes/class_time.html) phân biệt đồng hồ hệ thống điều chỉnh được và bộ đếm đơn điệu. Thời điểm hiện tại do lớp ngoài cung cấp. Kiểm thử không đổi đồng hồ Windows.
- **Tính một lần cho toàn vườn.** Lấy chênh lệch không âm từ mốc đã xử lý, giới hạn bởi 28.800 giây trừ phần đã dùng. Mỗi cây đủ điều kiện nhận cùng khoảng đó. Chỉ trừ hạn mức chung một lần. Mỗi 14.400 giây được một bước. Giữ phần dư dưới 14.400 cho cây còn lớn, kể cả qua đêm. Không cho cây mới nhận thời gian từ trước khi gieo. Bỏ phần vượt trần. Nếu giờ lùi, giữ mốc lớn nhất đã xử lý.
- **Hai lượt tính khi tải.** Trước hết dự báo từ trạng thái chưa sửa của cả vườn để biết cây nào sẽ chín. Xét điều kiện tự xả B một lần. Sau đó xét chăm cây sắp chín theo trạng thái đã chốt, cập nhật tiến độ và khóa sản lượng. Cây chưa chín vẫn có thể chăm đến lúc ngủ. Đổi mốc UTC và hạn mức trong cùng bản ghi với thay đổi. Nếu kết quả P0 đã đóng, không chạy quy trình này.
- **Khi đổi ngày.** Khóa chốt ngày → xét chăm của ngày cũ → tăng trưởng → khóa sản lượng → ghi kết quả nếu hết ngày 2, nếu không thì mở ngày 2 với thời tiết mới, cống chưa chốt, lượt thưởng và hạn mức dùng bằng 0. Không cộng thêm giờ nghỉ do ngủ sớm. Ngày đã xét chăm nằm trên từng vụ, không gắn vĩnh viễn với ô.

## 5. Lưu và phục hồi

**P0-11.** [Lượt câu](game/fishing_cast.gd) giữ điểm câu, thời gian, hỗ trợ và một kết quả. [Phiên](game/farm_session.gd) nhận kết quả đúng một lần và cập nhật túi. [Cảnh](game/farm.gd) xử lý lần nhấn mới, dừng, tiếp tục và ghi giao dịch. Khi chạm 22 giờ, chờ lượt hiện tại xong rồi ghi cá và chuyển ngày trong cùng bản chụp. Tự lưu định kỳ chờ lượt đang câu kết thúc. [SaveData](game/save_data.gd) ghi v4 với cờ bắt thành công lần đầu ở cầu `pier_taught`. Đọc v1–3 với cờ mặc định tắt. Không ghi phao đang chạy. [Kiểm thử P0-11](P0-11.md).

**P0-13.** [SaveStore](game/save_store.gd) kiểm tra mã thế giới khi đọc bản chính, dự phòng và tệp tạm. Vườn chính dùng `home`, hai mẫu dùng `trial-empty` và `trial-full` trong hai thư mục con cùng tên. Mở mẫu chỉ sau khi vườn chính kết thúc. Trở về menu khôi phục kết quả chính trong bộ nhớ. Bản lưu v4 có thêm `drain_reason` tùy chọn. Khi đã xả, dùng `manual` nếu tự chọn, `night` nếu hết ngày chưa chọn, `rest` nếu cây chín khi nghỉ và `unknown` nếu bản cũ thiếu lý do. Khi chưa chọn hoặc Giữ, trường này rỗng. [Ca phục hồi và chơi lại](P0-13.md).

**P0-10.** [Cảnh](game/farm.gd) nhận nguồn UTC thay thế được khi thử. Chỉ tính nghỉ khi mở bản chính hợp lệ hoặc sau khi xác nhận phục hồi. [Phiên](game/farm_session.gd) dùng cùng ngưỡng chín sớm nhất để dự báo khi thoát và quyết định xả khi mở lại. [Ô đất](game/garden.gd) giữ giờ lẻ và xét chăm khi chín. Ghi tiến độ, hạn mức và đúng mốc đã tính trong một bản v3. Thử ghi lại dùng cùng bản chụp. Lỗi ghi lúc tải chặn vào vườn để không tiêu giờ hai lần. Xem [ca kiểm thử](P0-10.md).

**Hiện trạng P0-08.** [SaveData](game/save_data.gd) đọc phiên bản 1–3. Phiên bản 2 bổ sung `rest_seconds`, `missed_days`, `care_day` theo vụ. Khi đọc bản 1, các trường này nhận 0. Phiên bản 3 thêm `elapsed_us` và `finished`. Các bản cũ suy thời gian từ phút trong ngày. Kiểm tra phút khớp với thời lượng đã chơi. Kết quả lưu ở ngày 2 lúc 22:00 với cống đã chốt. [SaveStore](game/save_store.gd) chỉ ghi mới phiên bản 3 và có thể khôi phục bản cũ từ dự phòng. [Cảnh chơi](game/farm.gd) điều phối thử lại, hủy và phục hồi. Xem [thử nghiệm chuyển ngày](P0-08.md).

Dùng [lưu tệp cục bộ của Godot](https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html) dưới vùng dữ liệu người dùng. Đề xuất một tệp JSON nhỏ có phiên bản và một bản trước, dữ liệu thử tách khỏi tên và vị trí bản chính. Chỉ ghi giá trị cần thiết, không ghi trực tiếp Node, texture hay tham chiếu sống. Kiểm tra kiểu, miền số, 24 mã ô ban đầu duy nhất và quan hệ giữa ngày, hướng nước, lượt thưởng trước khi nhận.

1. Ghi khi gieo, tưới, thu, giao dịch, chốt cống, nhận cá, đổi ngày, xử lý giờ nghỉ, thoát và định kỳ nếu có thay đổi. Đề xuất ban đầu mỗi 60 giây hoạt động, đo độ trễ rồi chỉnh. Không ghi theo từng khung hình.
2. Ghi trạng thái dự kiến ra tệp tạm cùng thư mục, đóng, đọc kiểm tra. Giữ bản chính hợp lệ trước đó làm dự phòng rồi thay bản chính. Không dùng bản hỏng để đè dự phòng. Kiểm tra mã lỗi từng bước và thử ngắt giữa các bước trên máy đích.
   - [Y09](P1b-06.md#y09) dùng `WorkerThreadPool` khi đã có bản chính hợp lệ và vườn vượt 24 luống. Hai tác vụ nhận chuỗi riêng, mỗi tác vụ chuẩn bị một tệp tạm. Luồng chính kiểm tra JSON, đợi cả hai kết quả rồi mới được thay tệp theo thứ tự dự phòng trước, bản chính sau. Tạo mới, khôi phục và vườn nhỏ vẫn ghi tuần tự.
3. Ghi lỗi thì giữ mốc đã xác nhận, chặn thao tác xung đột, cho thử lại cùng thay đổi hoặc trở về bản hợp lệ. Không cộng xu hoặc trừ hàng thêm khi thử lại. Khi mở thế giới mà chưa ghi được giờ nghỉ, chưa cho thu để tránh xử lý lặp.
4. Tải bản chính hợp lệ, nếu hỏng thì đề nghị phục hồi bản trước và nói rõ thời điểm. Hỏng cả hai thì giữ nguyên tệp, báo lỗi và chỉ tạo bản mới sau lựa chọn rõ ràng. Nếu gặp phiên bản mới hơn chương trình, dừng đọc và không ghi đè. Không cần làm bộ chuyển đổi phức tạp trước khi có phiên bản thứ hai.
5. Mất điện có thể mất phần sau lần ghi cuối. Không cam kết không mất một giây tiến độ. Khoảng từ lần ghi thành công cuối tới mở lại được tính là vắng khi mất điện. P0 không có chống gian lận trực tuyến.

## 6. Kiểm thử, hiệu năng và phạm vi sửa

**Quy ước của chủ dự án áp dụng cho mọi việc sau này**

1. Trước khi làm từng việc, nêu toàn bộ giả định, hành vi cần đạt, phạm vi tệp và cách kiểm tra. Nếu còn thiếu thông tin hoặc có mâu thuẫn ảnh hưởng kết quả thì dừng và hỏi. Không tự coi mặc định thử nghiệm là yêu cầu đã duyệt.
2. Với lỗi, tái hiện bằng ca kiểm thử nhỏ nhất trên bản cũ. Chạy và ghi nhận ca thất bại đúng nguyên nhân trước khi sửa. Nếu chưa tái hiện, tiếp tục điều tra thay vì sửa phỏng đoán. Lỗi giao diện khó tự động hóa dùng kịch bản có đầu vào, ảnh hoặc log và kết quả mong đợi cụ thể.
3. Chỉ sửa các dòng liên quan để ca đó qua. Chạy lại ca cũ, các ca lân cận và kiểm tra phần thay đổi. Không đổi tên, định dạng hàng loạt, nâng phiên bản hoặc thêm gói ngoài phạm vi. Nếu cần mở rộng phạm vi thì dừng, giải thích và hỏi.
4. Với tính năng mới, ghi ca chấp nhận trước, ưu tiên viết kiểm thử luật trước hành vi. Báo tệp đã đổi, kiểm tra đã chạy, kết quả và phần chưa kiểm chứng. Không tuyên bố qua khi chưa chạy.

**Đo thay vì đoán.** Dùng [Godot Profiler](https://docs.godotengine.org/en/stable/tutorials/scripting/debug/the_profiler.html) ở cảnh êm, mưa, câu, mở túi và khi lưu. So thời gian khung hình với mốc tham khảo 16,7 ms nếu nhắm 60 FPS trên máy đang thử. Chạy lặp mở/đóng túi và nạp lại bản mẫu, xem số Node, đối tượng và bộ nhớ sau khởi động có tăng liên tục không. Đo riêng thời gian ghi lưu. Dùng lại 24 ô hiển thị, tài nguyên đọc chung và cập nhật HUD khi giá trị đổi. Không quét túi hoặc dựng lại cả cảnh mỗi khung. Chỉ tối ưu điểm nghẽn đã đo.

Luật đất, giá và giờ có thể thử qua [Godot không cửa sổ](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html). Dùng đồng hồ, kết quả ngẫu nhiên và kho lưu kiểm thử kiểm soát được. Va chạm, nhập liệu, chữ, âm báo và cảm giác câu phải thử trong bản có hình. Kết quả trong editor không thay thế [bản xuất Windows](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html).

## 7. Bộ công cụ gọn cho một người

| Công cụ được hỏi | Quyết định cho P0 |
|---|---|
| Godot, Unity, Unreal Engine | Dùng một engine Godot như mục 1. Không cài thêm engine cho cùng bản thử. |
| VS Code, Visual Studio, Rider | Viết và debug được ngay trong Godot. VS Code đã được nhận diện, [Godot Tools](https://github.com/godotengine/godot-vscode-plugin) là tùy chọn. [Rider hỗ trợ GDScript](https://www.jetbrains.com/help/rider/Godot.html), cân nhắc khi cần phân tích mã sâu. Visual Studio chưa có nhiệm vụ riêng trong P0. |
| Aseprite, Pixelorama | Ưu tiên [Pixelorama](https://github.com/Orama-Interactive/Pixelorama) cho sprite. Dùng Aseprite nếu đã có quyền sử dụng và muốn giữ quy trình đó. Không cần mua để làm P0. |
| Blender, Substance 3D Painter | Chưa có mô hình hay vật liệu 3D phải sản xuất. Bỏ khỏi danh sách cài. |
| FMOD, Wwise | Chưa cần middleware. Khi có âm báo, dùng [audio bus của Godot](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html). Mọi tín hiệu cần thiết đều có hình. |
| RenderDoc, Unity Profiler, Unreal Insights | Đo bằng profiler và debugger của Godot trước. Chỉ cân nhắc RenderDoc khi đã khoanh được lỗi dựng hình cần phân tích GPU. Hai profiler của engine khác không thuộc quy trình P0. |
| Git, Git LFS, Perforce | [Git cục bộ](https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html) đủ cho mã và sprite nhỏ. Loại cache, save cá nhân, khóa và bản xuất. Thử [Git LFS](https://git-lfs.com/) khi có tệp nhị phân lớn và đã xác minh nơi lưu, hạn mức. Chưa cần Perforce. |

**MCP là tùy chọn phát triển.** Khi có bản chạy trực tiếp, xem xét [Coding-Solo/godot-mcp](https://github.com/Coding-Solo/godot-mcp). Kiểm tra phiên bản Node, mã cài, quyền và giấy phép trước, cố định phiên bản đã duyệt. Chọn một client thử trước theo tài liệu [Codex](https://developers.openai.com/codex/mcp/) hoặc [Claude Code](https://code.claude.com/docs/en/mcp). Dùng tiến trình STDIO cục bộ, đường dẫn Godot thật và bản thử riêng. Xác minh đọc thông tin, chạy, đọc log rồi dừng, kiểm tra thay đổi Git. Không cho hai agent cùng ghi một cảnh. Chưa cho ghi scene tự động trước khi rõ quyền. Nếu không tương thích thì dùng CLI. Không đưa MCP hay khóa dịch vụ vào game.

**Khi tới bước cài đặt.** Hướng dẫn lần lượt kiểm tra công cụ đã có, chọn đúng bản Windows, cài mẫu xuất tương ứng, xuất cảnh rỗng và mở lại khi không có mạng. Mỗi bước nêu lý do, thao tác, dấu hiệu thành công và cách xử lý lỗi cụ thể theo máy. Chỉ xét extension, trình sửa ảnh hoặc MCP sau khi công cụ chính hoạt động. Chưa thực hiện bước nào trong lượt lập kế hoạch này.

## 8. Skill cho Codex và Claude Code theo công việc

**Bộ tối thiểu đề xuất.** Kiểm tra phiên bản và những skill đã có trước khi cài thêm. Chọn ba skill Godot theo việc. Các kỹ năng kiểm thử và gỡ lỗi thuộc Superpowers đã được liệt kê trong phiên Codex này. Không cần cài trùng vào Codex. Việc Claude Code có đọc được các skill đó phải kiểm tra riêng khi cấu hình.

| Thời điểm | Repo và skill nên dùng | Kết quả muốn nhận |
|---|---|---|
| 01, 04, 14 | [EL4CTEO/godot-skills](https://github.com/EL4CTEO/godot-skills) · `godot-core` | Tra API theo Godot đang cài, kiểm tra nạp cảnh, chạy không cửa sổ. README bản đang xét yêu cầu Godot 4.8 và Python 3.9 trở lên. Nếu dùng engine khác phải xét bản skill tương thích. |
| 02–03, 09, 11 | Cùng repo · `godot-2d` | Chọn tile, camera, va chạm, hiển thị pixel rõ. Xác nhận bằng ảnh cảnh thật. |
| 04–13 | Cùng repo · `godot-gdscript` | Kiểu dữ liệu, signal, kiểm tra biên dịch và ranh giới lớp. Chỉ mở `godot-ui` nếu bảng điều khiển cần trợ giúp cụ thể. |
| Từng lỗi hoặc kiểm tra trước khi giao | [obra/superpowers](https://github.com/obra/superpowers) · `systematic-debugging`, `test-driven-development`, `verification-before-completion` | Lưu cách tái hiện, bằng chứng thất bại, phần sửa nhỏ và kết quả chạy lại. Chỉ áp dụng bước phù hợp với chỉ dẫn của chủ dự án, không tự xóa mã, commit hay đổi phạm vi. |
| Khi cần thêm hiệu ứng phao | [patch-gg/pixelfx](https://github.com/patch-gg/pixelfx) | Ưu tiên xem trước gợn nước, xuất riêng sprite sheet nếu thật sự tiết kiệm công. Không cần đưa thư viện JS vào bản chạy Godot. |
| Khi thử hiệu ứng trong ải | [effekseer-vfx](https://github.com/kanaworksai-hue/effekseer-vfx-skill/tree/b0eea1085f2e3e0fa0b5cc77c58c9a845f0bec96/skills/effekseer-vfx) · MIT | Phác hiệu ứng chém, hồi máu, tăng chỉ số. Thử riêng ở kích thước pixel thật trước khi tích hợp. Chưa kiểm chứng plugin với Godot 4.8 Compatibility trên game này. Giữ bản P0 độc lập với bộ công cụ dựng hiệu ứng. |
| Khi gặp việc đặc biệt | [htdt/godogen](https://github.com/htdt/godogen) · `engine-guide`, [grndctrl/godot-skills](https://github.com/grndctrl/godot-skills) · `godot-project-organization` | Chỉ tham khảo khi vướng chụp cảnh hoặc sắp xếp dự án. Chưa cần công cụ dựng lại cấu trúc. |
| Hoãn | [0x0funky/agent-sprite-forge](https://github.com/0x0funky/agent-sprite-forge) và `asset-gen` của Godogen | Các tuyến sinh ảnh hoặc video có thể dùng dịch vụ tính phí. Ba gói hình của GDD đã đủ để thử phong cách. |

[Godot Demo Projects](https://github.com/godotengine/godot-demo-projects) là ví dụ đối chiếu API. [GUT](https://github.com/bitwes/Gut) là bộ công cụ kiểm thử. Chưa cần cài GUT hoặc gdUnit4 để bắt đầu viết ca luật bằng Godot chạy không cửa sổ. Nếu số ca tăng, chọn một bộ đã xác minh với phiên bản engine. Không dùng skill thay cho việc chạy kiểm thử thật.

**Cách giao việc tiết kiệm token.** Mỗi lần nêu một mã việc, mục GDD, các tệp trực tiếp liên quan và ca nghiệm thu. Ví dụ “Rà KT07 theo G04 và G06. Liệt kê giả định và phạm vi trước. Tái hiện lỗi mất lượt thưởng sau khi tải, chỉ sửa nguyên nhân, trả lại kết quả trước và sau.” Để một agent sửa, agent còn lại chỉ review phần thay đổi nếu cần và còn hạn mức.
