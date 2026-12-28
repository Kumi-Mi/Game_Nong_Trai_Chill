# Nông Trại Chill · Tự chỉnh vườn trong Godot 4.8

**Muốn vẽ đường hoặc kéo cây ngay?** Mở [game/project.godot](game/project.godot), nhấp đúp [world.tscn](game/world.tscn) trong FileSystem và chọn **2D**. Trong cây Scene, chọn **Paths** để tô đường hoặc nhập **Oak_25_4** vào ô lọc để chọn một cây. Đặt chuột trong vùng 2D và nhấn **F** để tìm node đang chọn. Cuộn để phóng to. Xóa bộ lọc để xem lại cả cây scene.

Nếu Godot còn mở bản cũ, giữ một bản riêng cho thay đổi chưa lưu trước khi nạp lại tệp trên đĩa. Tránh lưu tab cũ đè lên scene mới. Thư mục `res://` chính là `game/`. Bản EXE P0-13 đã xuất trước đây vẫn dùng cảnh cũ.

## Mở đúng nơi

| Tệp trong FileSystem | Chọn ở cây Scene | Có thể sửa |
|---|---|---|
| [farm.tscn](game/farm.tscn) | NongTraiChill | Xem toàn cảnh. Biểu tượng scene cạnh Ground, Farmer và Screen → Overlay mở tệp gốc. |
| [start_menu.tscn](game/start_menu.tscn) | Card → Continue, New, Exit | Mở scene riêng để chỉnh bố cục và kiểu nút. Khi chạy, [start_menu.gd](game/start_menu.gd) đổi nhãn ở bước xác nhận. |
| [world.tscn](game/world.tscn) | Terrain, Water, Paths | Ba lớp TileMapLayer dùng chung [bộ ô 16 × 16](game/art/farm_tiles.tres). |
| world.tscn | Forest, Flowers, Grass, Pond, Reeds | Kéo từng cây, hoa, bụi cỏ, lá súng và sậy. |
| world.tscn | Ambience | Sửa khói, gió, gợn nước, lá súng và Dì Mận trong AnimationPlayer. |
| [plot.tscn](game/plot.tscn) | Crop, Status, Basket, Border, Pulse | Sửa một luống dùng chung cho ô gốc và ô mở thêm. Chọn Pulse → Animation → `float` để sửa nhịp giỏ. |
| [farmer.tscn](game/farmer.tscn) | Body, Hat, Scarf, Shadow | Sửa khung hình, nhịp đi và vị trí phụ kiện so với chân. |
| [hud.tscn](game/hud.tscn) | HUD, Dialogs | Sửa các thanh thông tin và các bảng bằng Control, Panel, Label và Sprite2D. |

**Vì sao ảnh cũ hiện vườn khi chơi nhưng trống trong editor?** Scene cũ lưu bốn Node2D. Các script ghép từng vùng ảnh cây, nhà, người và đồ vật với hình chữ nhật, nét vẽ và chữ khi game chạy. Một số chuyển động đã có, riêng người đứng yên chỉ dùng một khung. Cách [vẽ tùy chỉnh của Godot](https://docs.godotengine.org/en/stable/tutorials/2d/custom_drawing_in_2d.html) phù hợp với nét động như dây câu. Nó không tạo sẵn từng cây để kéo. Bản mới lưu bố cục ngay trong scene. Những chi tiết vẽ tay cũ đã được gom vào [details.png](game/art/details.png) để các sprite có thể dùng lại.

## Camera và phân lớp sau P1b-05

- Chọn **Camera** trong **farmer.tscn** để chỉnh Zoom và Limit. Ngoài sân camera mặc định phóng 2×. F5 rồi bấm **M** để kiểm tra toàn vườn. HUD nằm dưới **Screen** (CanvasLayer) và giữ nguyên kích thước.
- Trong **farm.tscn**, chọn **NongTraiChill** → **Inspector → Ordering → Y Sort Enabled**. Giữ tùy chọn này ở gốc, **Ground**, **Forest** và **Plots**. Xếp các vật cần so trước sau cùng Z hiệu dụng. Nền đất ở Z −2, cây trồng cộng 2 tương đối. Di chuyển gốc cây theo lưới, giữ tán gắn với gốc.
- Trong **world.tscn**, chỉnh bậc thang tại **Terrace**, tông thấp tại **Light → Lowland**, quy tắc ngập tại **Rules → Elevation**. Khi dời ranh cao độ cần chỉnh cả ba. Hai nhãn trong **hud.tscn → HUD → Levels** chỉ hiện ở toàn cảnh.
- Hình nón nằm ở **farmer.tscn → Hat**, cỡ dụng cụ ở **Grip → Swing**. Đổi cỡ giỏ ở **plot.tscn → Basket**. Giữ viền luống trong 16 × 16. Xem [bản cải thiện 2D](CAI-TIEN-2D.md) để thử đi và chọn ô chéo.

## Tô địa hình trong P1a-05

1. Mở [world.tscn](game/world.tscn) trong 2D. Bật biểu tượng con mắt của **Rules**, mở các lớp con, chọn đúng lớp rồi vào bảng **TileMap** bên dưới. Có thể ẩn các lớp khác khi tô. Khi chạy, game tự ẩn nhóm này và đọc cả các lớp đang ẩn.
2. Trong **Elevation**, tô mũi tên vàng hướng lên cho bờ cao, xanh hướng xuống cho bãi thấp. Mặc định hàng y = 12 trở xuống là bãi thấp. Đất trong vùng chơi cùng thuộc lưu vực cống nhà. Xóa dấu cao độ sẽ làm ô đất mất lối đi. Chỉ tô trên nền Terrain và ngoài mặt nước.
3. Trong **Obstacles**, tô dấu X đỏ để chặn bước chân. Xóa dấu X nếu cần mở lại. Cây trong Forest tự chặn đường. Khi di chuyển hàng rào, sửa cả hình và dấu X. Giữ các điểm tương tác ở vị trí gốc.
4. Trong **Protected**, tô dấu hai vạch xanh cho lối đi cần giữ. Game cũng đọc lớp **Paths** để bảo vệ đường có sẵn. Dấu này vẫn cho phép đi bộ. Cào không tác động lên đường hoặc lối bảo vệ. Obstacles và Water chặn thêm một vòng 8 ô xung quanh. Ba ô đứng trên cầu tre dùng quy tắc riêng.
5. Thử trên bản sao bằng cách tô một dấu X ở (14, 9), lưu rồi mở lại scene. Nhấn F5 và đi tới đó. Nhân vật phải dừng ở ô liền kề. Xóa dấu X và lưu để khôi phục. Nếu menu báo ô đã lưu bị chặn, kiểm tra dấu cản, cao độ và nước tại tọa độ đó. Giữ bản lưu trong lúc sửa.

**Chỉnh luống** bằng cách mở [plot.tscn](game/plot.tscn). Trong Pulse chọn `float` và bật mắt Basket để xem thử, rồi trả Basket về trạng thái ẩn. Viền Border tự ghép theo luống liền kề. Khi chỉnh bản đồ, giữ 24 instance dưới Plots trên đúng ô gốc, mỗi ô 16 × 16 px. Nếu cần thử cao độ, đổi dấu trên Elevation trong bản sao. Trạng thái cây khi chơi do phiên vườn quản lý.

## Chỉnh cào và hồi cỏ trong P1a-06

- Mở [farmer.tscn](game/farmer.tscn) → **Grip → Swing → Rake** để chỉnh vị trí cào. Trong **Actions**, chọn `rake` hoặc `fill` và kéo thanh thời gian để xem. Giữ mốc `contact` tại khung chạm đất.
- Mở [regrowth.tscn](game/regrowth.tscn) → **Growth → grow**. Kéo đến 0, 20, 40, 60, 80 và 100 giây để xem sáu khung của [regrowth.svg](game/art/regrowth.svg). Khi đủ 120 giây, scene biến mất để lộ nền gốc.
- [hud.tscn](game/hud.tscn) → **Dialogs → Fill** là bảng xác nhận. Bật mắt để xem rồi tắt lại. **HUD → Tool** chứa biểu tượng cào và nhãn phím. Muốn gán phím khác, mở **Project → Project Settings → Input Map → rake** và sửa cả nhãn phím.
- Trong editor vẫn có 24 luống mặc định. Khi chơi, mở **Scene → Remote → NongTraiChill → Ground → Plots** để xem các luống của vườn đang chạy.

## Chỉnh rừng trong P1a-07

1. Trong [world.tscn](game/world.tscn), chọn **Forest** rồi chọn một cây. Bật bắt dính lưới 16 × 16. Vị trí scene là góc trên trái ô gốc. Dùng **Ctrl + D** để nhân bản cây trên cỏ hợp lệ. Không tô thêm dấu đỏ Obstacles ở gốc. Khi dọn gốc, ô đó cần trở lại đất đi được.
2. **Forest** chứa toàn bộ cây rừng của vườn mới. Vườn cũ giữ cây đã lưu và nhận thêm cây biên khi nâng lên v17. Khi thử một bố cục khác, dùng vườn thử riêng.
3. Trong [forest_tree.tscn](game/forest_tree.tscn), chỉnh **Crown** (tán và thân), **Sprout** (mầm), **Stump** (gốc). Chọn **Motion** để xem `sway`, `hit` và `fall`.
4. Trong [farmer.tscn](game/farmer.tscn), chỉnh **Grip → Swing → Axe** và **Actions** với `chop`, `plant_tree`, `uproot`. Giữ marker `contact`. Phím 5 nằm ở **Project Settings → Input Map → axe**.
5. Trong [hud.tscn](game/hud.tscn), chỉnh **Dialogs → PlantTree**, **Uproot**, **Bag → Row6/Row7**. Hình các vật phẩm dùng [forest.svg](game/art/forest.svg).

## Bốn thao tác nên thử

1. **Đổi đường.** Trong world, chọn Paths → bảng TileMap phía dưới → Tiles → tiles.png. Chọn mảnh đường thẳng hay góc phù hợp rồi nhấn chuột trái để tô, chuột phải để xóa. Đất bên dưới nằm ở Terrain. Chọn đúng lớp trước khi tô. Đường dùng từng mảnh nối thủ công. Chỉnh định nghĩa trong TileSet sẽ ảnh hưởng những nơi khác cùng dùng ô đó. Xem [quy trình TileMapLayer](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilemaps.html).
2. **Thêm cây.** Mở Forest, chọn Oak_25_4 hoặc một cây khác, nhấn Ctrl+D, nhấn W rồi kéo bản sao. Chọn node cây để mang theo Shadow. Có thể nhập số nguyên ở Inspector → Transform → Position để tránh lệch pixel. Thử tương tự với Flowers. Đặt đồ trang trí ngoài lối đi. Ctrl+Z để hoàn tác, Ctrl+S để lưu, F5 chạy toàn game và F8 dừng.
3. **Chỉnh hoạt ảnh.** Mở farmer, chọn Body → Inspector → Sprite Frames → nhấp tài nguyên. Trong bảng SpriteFrames, chọn `idle_down` hoặc `walk_right` và bấm phát. Có bốn hướng up, down, left, right cho cả idle và walk. Mỗi đoạn có bốn khung, mặc định 3 và 8 khung/giây. Đổi tốc độ từng đoạn ngay tại đây. Giữ tên đoạn và ít nhất một khung. Nhịp nón và khăn theo chỉ số khung khi chạy. Đổi tốc độ khung không đổi bước đi 0,25 giây mỗi ô. Trong world, chọn Ambience → Animation → `breeze`, kéo đầu đọc để xem khói, gợn nước, lá súng và Dì Mận trong sáu giây. Dùng Swimming → swim để chỉnh từng đường bơi và khóa đổi hướng flip_h của cá trong vòng lặp 18 giây. Giữ `RESET` làm tư thế gốc. Xem [hướng dẫn hoạt ảnh 2D](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html).
4. **Chỉnh giao diện.** Trong hud, kéo HUD/Clock để di chuyển đồng hồ cùng các nhãn. Đổi cỡ chữ của Time tại Theme Overrides → Font Sizes. Bật mắt của Dialogs/Shop để xem sạp. Mở từng bảng riêng, tắt mắt sau khi xem để bố cục gọn. Chạy game sẽ tự ẩn các bảng xem thử. Các bảng còn lại gồm Bag, Home, Gate, Seeds, Results, Trials, Message và Save. Số xu, giờ, lựa chọn, mô tả trạng thái và chữ theo tình huống được cập nhật khi chơi. Dùng F5 để kiểm tra chữ dài và màu của dòng được chọn.

## Thanh công cụ, túi và giỏ thu hoạch

- Mở [tool_strip.tscn](game/tool_strip.tscn). Mỗi Button từ Slot0 đến Slot5 có Icon và Key. Giữ thứ tự vì chỉ số con khớp phím tắt. Chỉnh StyleBox trong Theme Overrides để đổi màu nền, viền và trạng thái đang chọn. Lưu rồi mở lại [hud.tscn](game/hud.tscn) để xem cả hai lần dùng ở HUD/Hints/Bar và Dialogs/Bag/Tools.
- Bật mắt **Dialogs/Bag**. Bốn nút Group0–Group3 đổi trang khi chạy. Trong trình 2D, tắt mắt các ô của nhóm cũ trước khi bật nhóm mới, vì các nhóm dùng chung vị trí. Nông sản dùng Row0, 1, 8, 9, 12. Hạt giống dùng Row4, 5, 10, 11, 13, 7. Cá dùng Row2, 3, 14, 15 và nút Book. Gỗ dùng Row6. Chỉnh Icon, Count và Tooltip Text của Pick. Hình lớn trong Detail dùng Art cùng số. F5 rồi Tab và Q/R để xem thử.
- Mở [plot.tscn](game/plot.tscn). Bật mắt **Countdown** để chỉnh đồng hồ cà chua hoặc **Steps** để chỉnh số bước cây mùa. Giữ nhãn trong ô 16 × 16, đặt Z Index bằng 0 để nhãn nằm dưới giao diện. Tắt mắt khi xong. Kiểm tra hai hàng liền nhau và lúc mở túi. Thời gian còn lại và số bước do [plot.gd](game/plot.gd) cập nhật.
- Bật mắt **Dialogs/FishBook** để chỉnh Row0–Row3, Detail và nút Pin. Chỉnh **HUD/FishPin** để dời ghim. Chỉ bật một hình Fish0–Fish3 khi xem trước. Chép và lóc lấy hai ô 16 × 16 từ [river_fish.svg](game/art/river_fish.svg). Tắt mắt hai bảng sau khi chỉnh. F5 rồi F để thử sổ.
- Trong **Dialogs/Seeds**, chỉnh Row0–Row4 và các nhãn Season, Stages (ngày thu hoặc thời lượng), Yield. Trong **Dialogs/Shop**, chỉnh Row0–Row13, Order và Pricing. Giữ nguyên tên node. Các số khi chạy lấy từ [catalog.gd](game/catalog.gd) và phiên chơi. Để kiểm tra, chọn hạt bí ở sạp rồi gieo tại luống đã xới. Tắt mắt các bảng sau khi xem.
- Chỉnh nút chọn dòng tại Row…/Pick. Ở các bảng lựa chọn trực tiếp, bấm vào dòng sẽ thực hiện luôn. Close đóng bảng. Trong Save và Results, Submit và Close thay cho hướng dẫn phím. Ở sạp, Order/Minus và Order/Plus đổi số lượng, Order/Action/Pick chốt đơn. Thử bấm ở mép nút để kiểm tra không xuyên xuống bản đồ.
- Trong [plot.tscn](game/plot.tscn), bật mắt Basket để xem riêng giỏ. Phần trong suốt để lộ cây phía sau. Giữ đường dẫn Basket cho hoạt ảnh nhấp nhô. Chạy F5, mở túi để kiểm tra giỏ tạm dừng.

## Chỉnh động tác và căn nhà

| Mở trong FileSystem | Chọn node | Cách thử |
|---|---|---|
| [farmer.tscn](game/farmer.tscn) | Actions | Trong Animation chọn `hoe`, `water`, `sow`, `cover`, `harvest`, `cast` hoặc `reel`. Bấm phát. `equip` dùng khi rút dụng cụ đã chọn. |
| farmer.tscn | Grip → Swing | Hoe, Water và Rod là các dụng cụ. Tip ở đầu Rod là điểm nối dây. Bật mắt Grip và một dụng cụ để xem riêng, sau đó trả về RESET. |
| farmer.tscn | Impact | Sửa vụn đất, giọt nước, mầm và hình nông sản bay lên. Hiệu ứng được đặt ở ô trước mặt khi chơi. |
| farmer.tscn | Impact → Straw | Chọn clip `cover` trong Actions. Rơm chạm ô ở mốc `contact` 0,24 giây. |
| hud.tscn | HUD → Clock → Frost | Biểu tượng rét dùng [weather.svg](game/art/weather.svg). Bảng dự báo dùng Dialogs → Home → Summary và Dialogs → Message → Info. |
| [interior.tscn](game/interior.tscn) | Bed, Table, Bookshelf, Nightstand, Planter | Di chuyển cả node đồ đạc theo lưới 16 px. Đồ thuộc nhóm `furniture` chặn đi theo hình chữ nhật của node gốc. Giữ lối từ Entrance tới giường và cửa Exit. |
| [angling.tscn](game/angling.tscn) | Float, Shadow, Alert, Catch, Line | Chỉnh hình phao, cá, dấu cắn, cá kéo lên và dây. Vị trí khi chơi phụ thuộc điểm thả. |
| [hud.tscn](game/hud.tscn) | Bite | Bật mắt để chỉnh bảng giật và thanh thời gian. Khi chơi bảng chỉ hiện trong cửa sổ cá cắn. |

**Đổi thời điểm dụng cụ chạm đích** bằng cách kéo marker `contact` trong mỗi clip làm vườn. Giữ tên marker và đặt giữa đầu và cuối clip. Với bản hiện tại, điểm chạm ở 0,24 giây. Trước điểm đó, đất, hạt và hàng trong túi chưa thay đổi. Khi thay đổi nhịp, chỉnh cả các khóa Impact cho khớp. F5 để thử cả tám hướng. Khi đi chéo, thân dùng khung trái hoặc phải. Thử thu một cây rồi mở lại game để chắc rằng chỉ nhận đúng một lần.

**Thử vào nhà** bằng E ở cửa. Đi về phía giường bên trái, quay về giường và bấm E. Esc đóng lịch. Muốn ra sân, đến thảm nhỏ ở mép dưới, nhìn xuống và bấm E. Vị trí trong phòng là tạm thời. Khi lưu trong nhà, trò chơi ghi ô trước cửa ngoài sân để giữ định dạng cũ.

**Thử câu** bằng phím 3 rồi nhấp chuột trái xuống hồ từ bờ đông, bờ nam hoặc cầu tre. Tầm từ tâm ô đứng đến điểm đáp tối đa 96 px. Cá bơi lại gần, nhấp mồi, sau đó xuất hiện dấu ! và thanh giật. Nhấp chuột trái hoặc nhấn Space trong 1,5 giây. Tab tạm dừng, Esc hủy. Chọn giữ nước ngày mưa để thử ở bờ ruộng. Xem [kiểm thử thao tác](game/tests/actions.gd).

## Ranh giới của lần chuyển này

- Giữ Plots, Rules, House, Shop, Fences, Gate, Pier và gốc Ground. 24 ô gốc giữ tọa độ trong [garden.gd](game/garden.gd). Đổi hình nhà hoặc hàng rào cần chỉnh cả lớp Obstacles nếu muốn đổi va chạm. Cửa, sạp, cống và điểm câu vẫn có tọa độ cố định.
- [farm.gd](game/farm.gd) đọc vị trí người từ phiên chơi. Muốn sửa ngoại hình, chỉnh các node con của Farmer. [ground.gd](game/ground.gd) cập nhật đất, cây trồng và cống. [overlay.gd](game/overlay.gd) cập nhật giao diện. Mưa, ô nhắm, lớp phủ tối, vòng nước và chỉ dẫn phía dưới khi câu vẫn được vẽ theo trạng thái. Xem bằng F5. F6 chỉ chạy scene đang mở, nên không có phiên chơi đầy đủ khi đang sửa một scene con.
- Giữ lưới đất, cửa và cống ở vị trí đã chốt. Biên hồ dùng cả lớp Water và giới hạn bờ, cầu, bến trong garden.gd. Nếu sửa hình dạng bờ, cần cập nhật giới hạn và kiểm thử tương ứng.

## Quy trình cho những lần làm tiếp

1. Chốt ví dụ thao tác và kết quả, ghi giả định và viết ca kiểm tra hành vi trước khi sửa logic. Xác định phần cần kéo thả, dữ liệu bền vững và trạng thái tạm.
2. Đưa tài nguyên có giấy phép vào art, để Godot nhập. Dựng từng thành phần thành scene khi cần chỉnh độc lập hoặc dùng lại. Đặt node và tài nguyên trong editor. Dùng scene cha để nối trạng thái, lời gọi và tín hiệu khi cần. Đây là cách tổ chức trong [hướng dẫn scene](https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html). Có thể đối chiếu [demo Platformer chính thức](https://github.com/godotengine/godot-demo-projects/tree/master/2d/platformer) và [dự án nông trại cộng đồng CozyFarm](https://github.com/jpDxsolo/cozyfarm).
3. Xem trước hoạt ảnh và [giao diện HUD](https://docs.godotengine.org/en/stable/getting_started/first_2d_game/06.heads_up_display.html). Lưu, đóng rồi mở lại scene. Chạy F5, thử đi lại, tương tác, tạm dừng và tải lại. Thay đổi chỉ để trang trí cần tồn tại sau khi ngủ hoặc đổi vườn.
4. Chạy kiểm thử với dữ liệu riêng, xem Debugger và Profiler. Kiểm tra Git để chỉ lưu mã, scene, tài nguyên, tệp nhập và UID cần thiết. Đến P0-15 mới [xuất bản Windows](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html) và chơi thử bản đóng gói.

Chạy riêng bài kiểm tra scene trong PowerShell ở thư mục dự án sau khi nhập tài nguyên. Lệnh sau dùng biến môi trường GODOT_EXE trên máy phát triển.

```powershell
& ($env:GODOT_EXE -replace '\.exe$','_console.exe') --headless --path game --script res://tests/editor.gd
```

Bài [editor.gd](game/tests/editor.gd) kiểm tra dữ liệu trước khi thêm scene vào cây chạy, trạng thái sau đổi ngày và tạm dừng. Bài này cũng kiểm tra bố cục gốc. Khi chủ động đổi số khung hoặc sử dụng tên node mới, cập nhật quy ước và kiểm thử liên quan cùng lúc.

## Kiểm tra lần đầu chuyển bốn scene, trước khi thêm hoạt ảnh và nội thất

- Godot 4.8 Standard trên Windows. Đã mở bốn scene trong editor ở bản sao, dịch cây đầu tiên 16 px, xóa ô đường (12, 11), lưu và đọc lại từ đĩa. Hai sửa đổi tồn tại trong bản sao. Bản chính giữ bố cục. Khi bỏ script, scene vẫn có bản đồ, người và HUD.
- 24 script qua kiểm tra cú pháp, 13 bộ kiểm thử không cửa sổ và 9 bộ kiểm thử đồ họa đều qua. Có 293 ô đi tới được và 28 đích, gồm 24 ô trồng. Đã thử tải lại vườn chính và hai vườn thử bằng dữ liệu tạm.
- Lần đo cuối bằng [profile_farm.gd](game/tests/profile_farm.gd) trên RTX 3050 Laptop, Compatibility, 1280 × 720, khoảng 120 khung/giây ở trời êm, mưa, câu cá và túi đồ. P95 từ 8,49 đến 8,58 ms. Có một khung câu cá 25,39 ms. Khi thử ghi đĩa, 2/20 khung lưu cách quãng và 3/120 khung lưu liên tiếp vượt 16,67 ms. Số đo thay đổi theo tải máy.
- Cây chạy có 1.081 node kể cả cửa sổ, nhiều hơn bản cũ. Số node giữ nguyên và không có node mồ côi trong ba loạt 200 vòng mở túi hoặc chuyển vườn thử. Cần đo lại khi mở rộng bản đồ. Chưa kiểm tra phiên dài trên máy yếu hay bản xuất P0-15.

## Kiểm tra sau khi thêm hoạt ảnh và nội thất

- Đã kiểm tra 27 script, 14 bộ không cửa sổ và 10 bộ đồ họa với dữ liệu tạm. Bao gồm bấm nhầm giao diện, tầm 6 ô, thao tác trước và sau khung chạm, lỗi lưu, vào nhà, ngủ, thử lại ngày mưa và hồi phục bản lưu cũ.
- Trên RTX 3050 Laptop ở 1280 × 720, lần đo với hoạt ảnh cho khoảng 120 khung/giây, P95 từ 8,47 đến 8,52 ms ở trời êm, mưa, câu và mở túi. Khi ép ghi liên tục, 1/120 khung vượt 16,67 ms. Số node giữ ở 1.428 và không có node mồ côi trong ba loạt thử 200 vòng. Chưa đo trên máy yếu.
