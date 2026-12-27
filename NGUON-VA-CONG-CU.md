# Nông Trại Chill · Công cụ, asset và cách làm việc với AI

[Quay về kế hoạch chơi thử](PLAN.md) · Nghiên cứu phục vụ duyệt kế hoạch. Chưa tải các gói, chạy mã bên thứ ba hoặc kết nối MCP. Thông tin giấy phép bên dưới dựa trên trang của tác giả, cần đối chiếu tệp đi kèm đúng phiên bản được chọn khi nhập vào game.

## 1. Chọn Godot Standard và GDScript có khai báo kiểu

| Tiêu chí cho dự án này | Godot | Unity |
|---|---|---|
| Tiền bản quyền engine | [MIT](https://godotengine.org/license/), đưa thông tin giấy phép và thành phần bên thứ ba vào bản phát hành | [Unity Personal](https://unity.com/products/unity-personal) có thể miễn phí khi đáp ứng [điều khoản và ngưỡng tài chính](https://unity.com/legal/editor-terms-of-service/software) 200.000 USD trong 12 tháng gần nhất |
| Công việc chính | Thử bản đồ nhỏ, tương tác theo ô, giao diện và dữ liệu bằng GDScript ngay trong editor | Cũng làm được 2D, có lý do để chọn nếu đã có quy trình C# và tài nguyên Unity cần giữ |
| Quyết định | **Dùng Godot cho toàn bộ lộ trình hiện tại.** Có thể chạy thử logic qua dòng lệnh, viết script bằng trình soạn thảo có sẵn | Không cần làm bản thử thứ hai để so sánh hai engine |

Trang [tải Godot Windows](https://godotengine.org/download/windows/) và [kho bản ổn định 4.8](https://godotengine.org/download/archive/4.8-stable/) là mốc tham chiếu. Đề xuất **4.8 Standard x86_64**, renderer Compatibility cho bản 2D đầu, export templates đúng phiên bản. Giữ nguyên phiên bản trong P0, kiểm thử trước khi nâng. [GDScript có kiểu](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html) giúp phát hiện sớm nhầm kiểu dữ liệu. Bản Standard không cần bộ công cụ C#.

### Phần mềm trên máy và thứ tự dùng sau khi duyệt

Qua kiểm tra lệnh trên Windows 64-bit, máy đã nhận diện được VS Code, Git, Python, Node.js, npm, Codex và Claude. Chưa tìm thấy lệnh `godot` hoặc `godot4` trong PATH. Có thể vẫn có bản portable ở vị trí khác. Chưa kiểm tra đăng nhập hay hạn mức của AI.

1. Kiểm tra Godot portable sẵn có. Nếu cần, lấy bản Standard nêu trên. Dùng Godot Editor để bố trí bản đồ, va chạm, hoạt ảnh, chạy và gỡ lỗi.
2. Dùng VS Code để xử lý code, tìm kiếm và xem thay đổi, với [Godot Tools](https://github.com/godotengine/godot-vscode-plugin). Chọn một nơi chính để sửa mỗi tệp. Có thể viết hoàn toàn trong Godot nếu chưa cần extension.
3. Dùng Git cục bộ, lưu một mốc trước mỗi thay đổi lớn. Không đưa thư mục cache `.godot/`, bản lưu cá nhân hay khóa API vào kho. Bản sao lịch sử trên cùng ổ không thay thế bản dự phòng độc lập.
4. Kiểm tra quy tắc bằng [Godot chạy không cần cửa sổ](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html) và chơi thử bản có hình. Nếu số bài kiểm tra tăng, cân nhắc [GUT](https://github.com/bitwes/Gut) sau khi kiểm tra tương thích. Dùng [demo chính thức](https://github.com/godotengine/godot-demo-projects) đúng nhánh phiên bản để đối chiếu API.

**Giới hạn ngân sách** — 0 đồng chi thêm cho bản Windows offline, giả sử đã có máy, hệ điều hành và internet. Không cần mua asset, thuê máy chủ, dùng API tính tiền hoặc đăng cửa hàng. Codex và Claude chỉ dùng trong hạn mức sẵn có. Giấy phép miễn phí của một skill không bao gồm phí dịch vụ AI mà nó gọi. Nếu hết hạn mức, vẫn có thể mở, sửa, kiểm thử và xuất game trên máy.

## 2. Bộ hình đề xuất cho cảnh thử

[Xem sơ đồ 0.3](BAN-DO.html) và [danh sách sản xuất theo giai đoạn](THE-GIOI-VA-MY-THUAT.md). Bảng dưới là nguồn dự phòng để chọn lọc. P0 dùng ba gói chính và một font.

**Bắt đầu với ba gói** gồm Timbervale cho người và cảnh, Cookomn cho vườn và dụng cụ, PixelFishes cho sổ cá. Dùng ô 16×16, nhân vật 16×24 đặt điểm neo ở chân, biểu tượng cá 32×32 chỉ trong giao diện. Dựng thử ở 640×360, phóng theo số nguyên, lọc Nearest cho sprite. Dùng chữ tiếng Việt có dấu ở lớp giao diện riêng, kiểm tra ở 1280×720 và 1920×1080. Tránh truyền thông tin đất chỉ bằng màu.

| Nhu cầu | Nguồn đã đối chiếu | Phần dùng được và giới hạn |
|---|---|---|
| Nhân vật chibi, cỏ, nhà, ao, cầu | [Timbervale Starter · ShedPixel](https://shedpixel.itch.io/timbervale-free-starter) | Tác giả ghi CC0. Có nhân vật 4 hướng đứng và đi, hoạt ảnh nước, gói Godot 4. Kiểm tra nhập vào 4.8 trước khi dùng. |
| Cây và dụng cụ | [Cozy Farm Crops & Tools · Cookomn](https://cookomn.itch.io/cozy-farm-crops-tools) | CC0. Có đủ cà rốt, ngô, bí đỏ, bắp cải ở 4 giai đoạn và bình tưới. Bản thử có thể hiển thị ít giai đoạn hơn với cây ngắn ngày. |
| Cá | [PixelFishes · Roku6](https://roku6.itch.io/pixelfishes) | CC0, hơn 50 icon 32×32, tác giả khai báo có hỗ trợ AI. Chưa xác nhận đủ đúng loài Việt Nam. Dùng bóng cá dưới nước, tự chỉnh vây và màu nếu cần. |
| Chủ sạp | [Pixel Townsfolk · Anemon Creative](https://anemoncreative.itch.io/pixel-townsfolk-free-sprites) | Miễn phí cho game, được sửa, không phát tán tệp sprite riêng. Khung 32×32, kiểm tra tỉ lệ trước. Ưu tiên vẽ biến thể từ nhân vật Timbervale nếu lệch nét. |
| Đất xới tự nối | [Farm Crops · Willosuna](https://willosuna.itch.io/free-pixel-farm-crops) | Bản miễn phí có đất, 24 cây và 12 dụng cụ. Cho sửa, dùng trong game, không bán hoặc chia lại dưới dạng gói asset. Thú đi kèm bản thưởng có phí, bỏ qua. |
| Thú và trứng | [Farmyard Lite · riekahq](https://riekahq.itch.io/farmyard-lite) | Dùng miễn phí trong game cá nhân và thương mại. Có gà, lợn, bò đi ngang, trứng. Dùng P2. |
| Ải và quái | [Tiny Dungeon](https://kenney.nl/assets/tiny-dungeon) và [Tiny Town](https://kenney.nl/assets/tiny-town) | Kenney CC0, 16×16. Chỉ lấy chi tiết hợp bảng màu. Quái bùn hai khung hình có thể tự vẽ. |
| Nút, khung và tiếng bấm | [UI Pack Pixel Adventure](https://kenney.nl/assets/ui-pack-pixel-adventure) và [Interface Sounds](https://kenney.nl/assets/interface-sounds) | Kenney CC0. Dùng làm nguồn chọn lọc. Không cần nhập cả bộ. |
| Chữ tiếng Việt | [Be Vietnam Pro](https://github.com/google/fonts/tree/main/ofl/bevietnampro) | Mang theo [giấy phép SIL OFL 1.1](https://raw.githubusercontent.com/google/fonts/main/ofl/bevietnampro/OFL.txt) khi đóng gói. Thử chuỗi “Đất ẩm · Bãi Phù Sa · Ủ phân · Hạt giống”. |
| Phương án mỹ thuật khác | [Sprout Lands](https://cupnooble.itch.io/sprout-lands-asset-pack) và [UI cùng bộ](https://cupnooble.itch.io/sprout-lands-ui-pack) | Bản miễn phí chỉ dùng phi thương mại, ghi công Cup Nooble, không phân phối lại tệp. Phù hợp làm cá nhân, không chọn làm nền chính nếu muốn giữ khả năng thương mại hóa miễn phí. |

**Còn phải tự làm** — Tay quay cống ở hai trạng thái, biểu tượng ẩm, khô, úng và lạnh, phao, ba lớp dụng cụ cầm tay, biến thể màu bốn mùa. P3 cần đồ lặn, đáy ao và chuyển động vợt. Chưa có căn cứ để gọi đây là bộ hoàn chỉnh cho mọi giai đoạn.

Dùng [Pixelorama](https://orama-interactive.itch.io/pixelorama) trên máy hoặc [Piskel](https://www.piskelapp.com/) trên web. Giữ một cơ thể nhân vật, đặt cuốc, bình và cần câu ở lớp riêng theo hướng nhìn. Dùng chung hoạt ảnh nước, phủ sương hoặc lá và thay màu cỏ theo mùa thay vì vẽ bốn bản đồ. Tạo một tấm mẫu gồm nhân vật cạnh luống, nhà và ao, rồi kiểm tra đường viền, bóng, tỉ lệ và độ tương phản trước khi nhập thêm bộ khác.

Mỗi gói được chọn cần một dòng trong sổ nguồn ghi tên, tác giả, URL, ngày tải, phiên bản, giấy phép, tệp được sử dụng, thay đổi và yêu cầu ghi công. Giữ bản giấy phép đi kèm. Nếu điều khoản trên trang và trong tệp mâu thuẫn, thay bằng gói rõ quyền hơn. Không công khai thư mục asset gốc bị giới hạn phân phối.

## 3. Skill GitHub và MCP

**Skill** cung cấp quy trình cho AI. **MCP** cho AI gọi công cụ đang chạy. **Asset** là tài nguyên đưa vào game. Chỉ thêm thành phần khi có việc cụ thể cho nó.

| Nguồn | Khuyến nghị |
|---|---|
| [EL4CTEO/godot-skills](https://github.com/EL4CTEO/godot-skills) · MIT | Ưu tiên đầu tiên. README nhắm Godot 4.8, hỗ trợ Codex và Claude Code. Chọn `godot-core`, `godot-gdscript`, `godot-2d`. Chỉ thêm `godot-ui` khi làm sổ cá và `godot-testing-debug` khi cần. |
| [patch-gg/pixelfx](https://github.com/patch-gg/pixelfx) · MIT | Trong ba repo bạn đưa, đây là lựa chọn đầu cho hiệu ứng. Xuất riêng gợn nước, bọt hoặc mưa thành PNG và JSON bằng Node trên máy. Có thể cắt PNG thành SpriteFrames trong Godot, đối chiếu thời lượng khung. Giữ thông báo giấy phép phù hợp. |
| [htdt/godogen](https://github.com/htdt/godogen) · MIT | Tham khảo `engine-guide` khi cần tự chạy và chụp cảnh. `asset-gen` có tuyến gọi API trả tiền và một số tuyến chạy GPU, chưa cần cho bản 2D. Tránh cài hai bộ hướng dẫn engine cùng lúc. |
| [0x0funky/agent-sprite-forge](https://github.com/0x0funky/agent-sprite-forge) · MIT | Hữu ích cho xử lý, căn khung và đóng gói sprite. Quy trình tạo chuyển động đầy đủ dùng ảnh và video theo từng hành động. Hạn mức và quyền đầu ra phụ thuộc nhà cung cấp. Hoãn phần sinh ảnh và video. |
| [grndctrl/godot-skills](https://github.com/grndctrl/godot-skills) · MIT | `godot-project-organization` có hướng dẫn nhóm tệp theo tính năng và kiểm tra cấu trúc. Dùng khi dự án đã có vài hệ thống. |
| [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) · Apache 2.0 | Tra cứu `godot-tilemap` hoặc `game-visuals` khi xử lý vấn đề cụ thể. Không bật vòng tự sửa dài nếu muốn tiết kiệm token. |
| [Coding-Solo/godot-mcp](https://github.com/Coding-Solo/godot-mcp) · MIT | Lựa chọn MCP thử đầu tiên cho mở editor, chạy, dừng dự án và đọc log. Có chức năng sửa cảnh nên cần kiểm soát thay đổi. Chưa kiểm nghiệm với máy này và Godot 4.8. |

### Cách kết nối dự kiến sau khi có cảnh chạy được

Danh mục plugin trong phiên này không trả về kết quả cho Godot. Có thể dùng MCP cục bộ qua STDIO theo [tài liệu Codex](https://developers.openai.com/codex/mcp/) và [Claude Code](https://code.claude.com/docs/en/mcp). Không cần cài MCP để bắt đầu code.

1. Chạy Godot trực tiếp trước, lưu một mốc Git và tạo cảnh thử riêng. Xem mã, quyền truy cập và bước cài của bản MCP đã chọn, cố định phiên bản hoặc commit.
2. Theo hướng dẫn build tại repo, dùng tiến trình Node cục bộ. Cấu hình client với tên `godot`, lệnh `node`, tham số là đường dẫn tuyệt đối đến `build/index.js` và biến `GODOT_PATH` trỏ đến đúng file Godot .exe. Dùng đường dẫn thật sau khi cài. Không cần đưa khóa API tạo ảnh vào tiến trình này.
3. Thử đọc thông tin dự án, chạy cảnh, lấy log rồi dừng. Kiểm tra Git trước và sau. Nếu không ổn, tiếp tục dùng CLI. Chỉ thử ghi cảnh khi có lợi ích rõ ràng. Đọc được log chưa chứng minh bố cục màn hình đẹp hay nhân vật đi đúng.

**Quy trình ít tốn token** — Một việc nhỏ, một người hoặc AI sửa tại một thời điểm. Codex có thể triển khai, Claude có thể đọc phần thay đổi và tìm ca bỏ sót nếu còn hạn mức. Chỉ gửi tệp liên quan, ảnh chụp cần xem và đoạn log lỗi đầu tiên. Không cho hai công cụ cùng chỉnh một cảnh. Lưu lại quyết định trong tài liệu dự án. Danh sách repo là nguồn tham khảo, chưa phải kết quả kiểm toán mã.

## 4. Giữ đường phát triển online mà không làm máy chủ sớm

- **Dữ liệu** — Định nghĩa cây, cá, giá và thời gian lớn bằng Godot Resource, dùng mã ổn định như `carrot`. Tách dữ liệu mẫu khỏi trạng thái từng ô, cá thể, túi và đồng hồ trong bản lưu.
- **Hành động** — Giao diện yêu cầu gieo, thu, giao dịch hoặc đóng cống. Một nơi kiểm tra điều kiện, cập nhật trạng thái rồi gửi kết quả cho màn hình. Hai yêu cầu thu cùng một ô chỉ có một yêu cầu thành công. Bản offline gọi trực tiếp trên máy.
- **Bản lưu** — Có phiên bản cấu trúc, mã thế giới, lịch đã xáo, giờ thật đã xử lý, giờ lẻ, hạn mức tăng trưởng, quyết định cống và số lượt câu thưởng còn lại. Từ P1 lưu thêm loại cây đã tự thu, loài cá đã tự bắt và trạng thái phù sa. P2 lưu lựa chọn hướng nước duy nhất trong ngày, trạng thái trả phí, ngày thông cầu, tiến độ từng lứa, thức ăn đã dùng, trạng thái chăm thuê trên từng cây nếu đã bật dịch vụ. Chỉ khi thử P1b mới cần trạng thái ô bèo, lần thả câu đầu, vật liệu đã góp và hình ảnh quầy. Ghi bản tạm, xác thực rồi thay bản chính, giữ bản trước đó. Tự lưu sau giao dịch, đổi ngày, khi thoát và định kỳ. Thử phục hồi tệp hỏng.
- **Điều khiển** — Dùng InputMap cho di chuyển, tương tác, dùng dụng cụ, mở túi và hủy. Chuột và phím trên PC, bố trí nút cảm ứng sau. Không phụ thuộc thao tác rê chuột để đọc thông tin thiết yếu.
- **LAN hai người** — Chủ giữ thế giới, quyết định giờ, tiền và vật phẩm. Khách chỉ gửi yêu cầu. Mặc định được tưới và câu, cần quyền riêng để bán hoặc tiêu quỹ. Ngủ cần cả hai đồng ý, mở túi không dừng thời gian chung. Chỉ áp dụng tăng trưởng vắng mặt khi thế giới của chủ đóng. Không nhập đồ từ bản offline khác.
- **Internet** — Chơi cùng mạng và hệ thống kết bạn trực tuyến là hai mốc khác nhau. [Tài liệu mạng Godot](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html) mô tả trở ngại NAT khi tự host. Sau thử LAN, cân nhắc mời vào phiên khi chủ online, rồi mới nghiên cứu danh tính bền vững, chấp nhận hoặc chặn bạn, lưu danh sách và dịch vụ trung chuyển. Chưa thể cam kết 0 đồng lâu dài cho phần này.

**Bước đầu sau khi bạn duyệt kế hoạch** là kiểm tra engine và dựng cảnh thử có một ruộng, một nhân vật và một mặt nước. Chỉ khi hình ảnh, tỉ lệ và khả năng chạy ổn mới tiếp tục P0.
