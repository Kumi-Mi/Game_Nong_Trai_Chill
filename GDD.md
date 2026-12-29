# Nông Trại Chill · Game Design Document v1.0

[Thiết kế kỹ thuật](THIET-KE-KY-THUAT.md) · [Danh sách triển khai và nghiệm thu](P0.md) · [Sơ đồ thế giới dự kiến](BAN-DO.html)

**Mục tiêu P0** — Sau hai ngày ở vườn, người chơi có thể kể vì sao mình mở hoặc giữ cống và đã được gì, mất gì. Đây là bản thử một người trên Windows, chơi ngoại tuyến bằng bàn phím. Bản này quy định luật dùng cho P0. Những chi tiết mang nhãn **thử** là mặc định để đo, chưa có kết quả chơi thực tế.

## 1. Những quyết định đã duyệt

| Quyết định | Hệ quả áp dụng |
|---|---|
| A · Hai ngày | Ngày 1 mùa Xuân trời êm. Ngày 2 mưa lớn. Sáng ngày 3 chỉ xem kết quả, không điều khiển, tự bán hoặc tự bắt đầu lại. Có hai tình huống thử độc lập với bản lưu chính. |
| B · Xả an toàn có điều kiện | Khi mở lại giữa ngày mưa, chỉ tự xả nếu chưa chọn và có cây chưa chín ở bãi thấp sẽ chín nhờ thời gian nghỉ. Tôn trọng hướng đã chốt. |
| C · Chơi theo nhịp riêng | Được ngủ sớm. Không năng lượng, không chết cây vì nghỉ lâu, không phí duy trì. Mỗi 4 giờ nghỉ hợp lệ cộng một lần lớn, trần chung 8 giờ mỗi ngày game. Chấp nhận người chơi có thể giàu sớm. |
| Nền tảng và ngân sách | Godot, chibi pixel 2D nhìn từ trên xuống, màu dịu. Một người làm, 0 đồng phát sinh cho bản offline trên máy sẵn có. Không yêu cầu tài khoản, kết nối mạng hay AI để chơi. |
| Mỹ thuật B–B–B | Nền dịu, trạng thái đất có ký hiệu, nông dân chibi mang nét Việt Nam, tự thiết kế hai icon cá khi làm túi cá. [Kết quả ghép thử](P0-02/KET-QUA.md). |

Phiên bản 1.0 là phiên bản **tài liệu**. Chủ dự án đã duyệt A, B, C và Godot. Các mặc định còn lại kế thừa bản rà soát v0.3 hoặc được ghi rõ là đề xuất. Khi có điểm chưa rõ ảnh hưởng đến code, liệt kê giả định, dừng và hỏi trước khi viết.

## 2. Một buổi ở bến nhà

### G01 · Bản đồ và lần đầu vào game

Ở P0-03 dành chỗ cho rừng phía tây và bến thuyền phía nam. Hai khu này chưa có tương tác. Chỉ dựng cửa nhà, sạp Dì Mận, 24 ô đất trong bốn cụm 3 × 2, cống gỗ, mương và cầu tre. Sau P0-14, cửa dẫn vào một phòng. Đi đến giường để xem lịch và ngủ. Thời gian chạy khi đi trong phòng, dừng khi mở bảng giường. Chọn cửa dưới để ra sân. Ngủ hoặc tải bản lưu trong nhà sẽ trở lại sân. Cầu tre là điểm câu miễn phí, luôn mở. Cầu Lau ở bờ đông thuộc P2. [Bản đồ tổng thể](BAN-DO.html) minh họa cả nội dung tương lai.

| Điểm xuất phát lúc 06 giờ ngày 1 | Trạng thái |
|---|---|
| Người chơi | 40 xu, 2 hạt cà rốt, cuốc, bình tưới một ô, cần tre. Chưa có rau hay cá trong túi. |
| Bờ cao từ trái sang phải | 12 ô. Ô đầu đã xới có cà rốt chín, khóa sản lượng 3 củ. 11 ô trống chưa xới. |
| Bãi thấp từ trái sang phải | 12 ô. Hai ô đầu đã xới có bắp cải 0/2 đã tưới. 10 ô trống chưa xới. |
| Dì Mận và lịch | Có thể bán ngay. Bảng ở giường chỉ dự báo ngày mai mưa. Ngày 2 không dự báo thêm. |

**Ngày 1.** Nhổ cà rốt, mang ra sạp, bán hoặc giữ. Gieo và tưới nếu muốn. Thử phao ở cầu tre. Xem thời tiết rồi chủ động ngủ. Không ép hoàn thành hướng dẫn. Không có nhiệm vụ đổi rau lấy hạt trong P0.

**Ngày 2.** Đọc số rau có nguy cơ mất tại cống. Có thể thu cây đã chín trước. Xả để bảo vệ bãi hoặc giữ để câu ở ruộng. Cả hai cách đều được về ngủ và kết thúc bình thường.

**Kết quả sáng ngày 3.** Hiện hướng nước và lý do nếu tự xả, số lượng còn chín trên đất, đồ trong túi, số dư và tiền thưởng câu ruộng đã nhận. Tiền thưởng đã nằm trong số dư. Không cộng giá trị rau chưa bán. Nút về menu giữ nguyên kết quả. Mở lại không chạy đồng hồ hay nhận thêm đồ. Chơi thử lại dùng bản riêng. Không ghi đè bản chính khi chưa xác nhận.

### G02 · Thao tác mặc định để thử

| Phím | Hành động |
|---|---|
| WASD hoặc mũi tên | Đi bốn hướng. Chỉ tô viền một đích ở trước mặt trong tầm. |
| E | Tương tác với đích đang sáng, thu hoạch, chọn hạt trên luống trống đã xới, mở sạp, cống hoặc cửa nhà. |
| 0, 1, 2, 3 | Tay không mặc định, cuốc, bình, cần. |
| Chuột trái | Khi cầm cần, chọn mặt nước để ném, nhấp lần nữa để giật. |
| Space | Dùng dụng cụ, thả hoặc giật cần. Có lựa chọn giữ nút để hỗ trợ bắt cá. |
| Tab, Esc | Xem túi. Esc đóng lớp đang mở, hủy lượt câu hoặc tạm dừng khi không còn thao tác. |

Khi mở một bảng, phím điều hướng, xác nhận và hủy chỉ tác động lên bảng đó. Không vừa xác nhận mua vừa dùng công cụ. Các phím có thể thay sau khi chơi thử.

## 3. Luật dùng chung

### G03 · Cây, đất và chợ

Trong khi cuốc, tưới, gieo hoặc thu hoạch, giữ nguyên đích. Chỉ thay đổi dữ liệu ở mốc `contact` trong hoạt ảnh và ghi đúng một lần. Thoát sớm trước mốc này giữ nguyên trạng thái. Nếu ghi lỗi, hoàn tác và cho thử lại.

| Cây | Hạt mua | Số lần lớn | Sản lượng chăm đủ trên đất thường mùa Xuân | Giá bán mỗi sản phẩm |
|---|---:|---:|---:|---:|
| Cà rốt | 8 | 1 | 3 | 6 |
| Bắp cải | 14 | 2 | 2 | 11 |

1. Cuốc đất trống một lần. Gieo chỉ trừ một hạt khi hợp lệ. Sau thu hoạch giữ luống đã xới. Cây mới có tiến độ, giờ lẻ và số lần thiếu chăm bằng 0. Không thừa hưởng nước tưới của cây cũ. Mưa vẫn cấp nước cho ô không ngập.
2. Ngày êm, tưới đủ một lần cho cây chưa chín. Ngày mưa bờ cao tự đủ ẩm. Bãi thấp chờ chọn nước, có thể thu cây chín. Muốn gieo mới tại bãi phải xả. Giữ nước thì không gieo mới ở đó đến hết ngày.
3. Cơ sở là 2 sản phẩm, cộng 1 nếu gieo đúng mùa, trừ 1 mỗi ngày thiếu chăm, tối đa 2 ngày phạt mỗi vụ. Kết quả tối thiểu 1. Trong P0 chỉ cà rốt đúng mùa. Thiếu chăm là khô ngày êm hoặc úng khi giữ. Chỉ xét cây chưa chín, tối đa một lần mỗi cây mỗi ngày. Chín thì khóa số lượng, không héo và không chịu thêm phạt.
4. Dì Mận mở suốt giờ chơi. Túi cộng dồn theo loại, không giới hạn ô. Cá rô và cá diếc đều bán 8 xu/con. Sạp chỉ bán hai loại hạt, chỉ thu mua rau và cá. Không bán lại hạt hoặc công cụ. Tiền và số lượng là số nguyên không âm. Mua thiếu xu, bán thiếu đồ, hủy hoặc bấm lặp không hợp lệ thì giữ nguyên tài sản. Hết xu vẫn có thể bắt một cá để mua hạt cà rốt.

### G04 · Cống trong ngày mưa

| Chọn | Bãi thấp | Điểm câu | Thưởng |
|---|---|---|---|
| Xả | Vừa ẩm, có thể gieo | Cầu tre và mép hồ | Không có thưởng ruộng |
| Giữ | Cả 12 ô bãi thấp bị ngập, cây chưa chín chịu ảnh hưởng | Cầu tre, mép hồ và bờ ruộng | Chỉ hai lần bắt thành công đầu tiên tại ruộng thêm 5 xu mỗi lần |

Chỉ khóa khi người chơi xác nhận hoặc cơ chế an toàn kích hoạt. Đóng bảng chưa xác nhận vẫn có thể quay lại. Khi đi ngủ chưa chọn thì xả. Hiện trước số sản phẩm chênh lệch sau khi xét cây chín và mức tối thiểu, số ô không thể gieo và thưởng **tối đa**. Không ghi tiền thưởng khi chỉ gạt cống. Không có phù sa trong P0.

**Ví dụ cho bảng cống.** Khi hai ô bắp cải đã được chăm đủ ngày 1 và còn 1/2, xả cho tổng 4 bắp cải, giữ cho 2. Giữ đánh đổi 22 xu giá trị rau để có thể nhận thêm 10 xu. Không cộng giá bán cá khi so với câu cùng số cá ở cầu.

### G05 · Câu cá

- Có thể đứng sát bờ đông hoặc bờ nam và trên cầu tre. Chọn mặt hồ bằng chuột, tầm tối đa 6 ô tính từ tâm ô đứng. Khi quá tầm, rút ngắn theo cùng hướng. Cả điểm bấm lẫn điểm phao đáp đều phải là nước, tránh bờ, cống, cầu, bến và giao diện. Tại bờ ruộng có thể chọn nước trên bãi thấp phía trước sau khi giữ nước. Cầu tre không cần mồi mua. Lượt hướng dẫn đầu ở cầu hỗ trợ thành công nếu không hủy. Không có hướng dẫn sinh thưởng ruộng. Hai loài có xác suất bằng nhau, chưa dùng trọng số theo mùa.
- Ở hai điểm câu cũ, Space vẫn thả được theo hướng quy định. Thời gian chờ 2–5 giây bao gồm ném, cá bơi đến và nhấp mồi ba nhịp. Chỉ khi phao chìm mới hiện bảng giật. Nhấn chuột trái hoặc bắt đầu nhấn Space trong 1,5 giây. Giữ liên tục từ lúc thả không giật hộ. Ngoài lượt hướng dẫn, giật sớm tính là hụt, báo lý do và cho thả lại ngay. Lượt hướng dẫn ở cầu bỏ qua cú giật sớm và hỗ trợ bắt ở cuối thời hạn nếu chưa hủy. Hủy vẫn giữ quyền hướng dẫn.
- Vòng nước, dấu chấm than và thanh thời gian giúp chơi khi tắt tiếng. Giữ nguyên điểm câu của lượt đã thả. Lượt trượt hoặc hủy không thêm cá, không trừ thưởng.
- Bắt thành công ghi một cá vào túi trước khi kéo về. Nếu đủ điều kiện thưởng ruộng, cập nhật số lượt còn lại và cộng tiền cùng lúc. Bán cá là giao dịch riêng. Thoát khi chưa hoàn tất thì hủy lượt. Chờ phao và cửa sổ giật là thông số thử, không suy ra số giây trung bình mỗi cá.

### G06 · Lịch và thời gian thực

Một ngày từ 06 đến 22 giờ kéo dài 12 phút hoạt động. Hai ngày đủ giờ là 24 phút chưa kể menu. Mục tiêu thử nhanh 10–15 phút có ngủ sớm. Túi, cửa hàng, bảng cống, lịch, menu tạm dừng và mất tiêu điểm dừng cả lịch và phao. Máy ngủ rồi tiếp tục cùng phiên không được cộng bù. Tại 22 giờ ngừng nhận việc mới, cho lượt phao đang chạy kết thúc trong thời hạn rồi về nhà miễn phí. Không tính hai lần nếu bấm ngủ đúng thời điểm này.

**Khi ngủ hoặc hết ngày.** Chốt cống còn bỏ ngỏ nếu mưa → xét chăm theo ngày cũ → cộng 1 lần lớn cho từng cây chưa chín → khóa sản lượng cây vừa chín → chuyển ngày và đặt lại trạng thái ngày. Giữ giờ lẻ trên cây còn lớn. Sau ngày 2, đóng lịch ở trang kết quả. Không sinh ngày chơi thứ ba.

**Khi mở lại thế giới đã đóng.** Chỉ tính khoảng vắng hợp lệ, tối đa phần còn lại của 8 giờ chung cho ngày đó. Mỗi cây đang lớn nhận cùng khoảng hợp lệ, cộng với giờ lẻ riêng. Đủ 4 giờ được 1 lần lớn. Cây mới không nhận giờ từ trước khi gieo. Phần quá trần và phần còn dư sau khi chín không chuyển sang cây khác. Nghỉ không chuyển lịch, không tự bán hay làm mới thưởng.

**Xả an toàn B.** Dự tính cây nào sắp chín trước khi thay đổi bất kỳ ô nào. Nếu đang mưa, cống chưa chốt và ít nhất một cây chưa chín ở bãi thấp sẽ chín, xả một lần cho cả ngày. Cây bờ cao và cây đã chín sẵn không kích hoạt. Khi cây chín lúc nghỉ, xét chăm lúc lưu theo hướng nước đã chốt đúng một lần trước khi khóa sản lượng. Cây lớn dở vẫn có thể chăm tới khi ngủ. Cảnh báo lúc thoát nếu có rủi ro tự xả, giải thích khi mở lại.

| Cùng hai ô bắp cải ban đầu | Kết quả |
|---|---|
| Nghỉ 8 giờ ngày 1, sau đó ngủ | Cây chín trước mưa. Ngày 2 vẫn được chọn giữ, còn 4 bắp cải. |
| Ngủ sang ngày 2, chưa chốt, nghỉ 4 giờ | Tự xả, 4 bắp cải, vẫn ngày 2. |
| Ngủ sang ngày 2, đã giữ, nghỉ 4 giờ | Giữ nguyên, còn 2 bắp cải. Không phạt thêm khi ngủ. |

## 4. Tiêu chí quyết định P0 có đáng mở rộng

Chỉ mở hai mẫu từ bảng kết quả vườn chính. Cả hai bắt đầu lúc 06:00 ngày mưa. Mẫu đầy có 12 cây bắp cải 1/2 trên bãi thấp. Mẫu trống có 12 ô bãi thấp chưa xới. Mỗi mẫu có bản lưu, dự phòng và giờ nghỉ riêng. Mở lại game vào kết quả chính, chọn mẫu để tiếp tục. Chỉ chơi lại mẫu đã kết thúc sau khi xác nhận. Không chuyển xu hay vật phẩm giữa các vườn. Hai ô ban đầu trong vườn chính vẫn cho 4 hoặc 2 bắp cải. So lựa chọn khi muốn giữ rau, khi chỉ muốn câu và khi định gieo lại. Cần người chơi dự đoán đúng hậu quả và tìm được điểm câu khi giữ.

Đối chiếu [mười ca nghiệm thu](P0.md). Mục tiêu thử gồm giao dịch đầu dưới 3 phút nếu muốn bán, đọc được kết quả khi tắt tiếng, không mất hay nhân đồ, có lý do tự chọn hướng nước. Đo phút thật cho cả đi lại, thao tác, câu hụt, bán và ngủ. Chưa chốt giá dài hạn hoặc thời lượng chơi lại bằng những phép tính trên giấy.

## 5. Mỹ thuật và nguồn chibi miễn phí cho lần dựng đầu

**Thử một khung hình trước.** Ô 16 × 16 px, người chibi 16 × 24 px nhìn bốn hướng, neo chân, màu ấm dịu. Nền 640 × 360, phóng 2× hoặc 3×, lọc Nearest cho sprite. Chữ ở lớp UI riêng, thử đủ dấu tiếng Việt ở 720p và 1080p. So một cảnh êm với chính cảnh đó lúc mưa. Giữ màu đất kèm dấu giọt, gợn nước hoặc giỏ chín. Mặt phao và vòng lan phải đọc được khi tắt âm.

**Thứ tự tìm và lấy khi được chuyển sang triển khai.** Ba gói sau được trang tác giả ghi CC0, chọn tải miễn phí. Tên tệp giúp tránh chọn nhầm bản mở rộng trả tiền. Chưa tải hay xác nhận nội dung bên trong.

| Ưu tiên | Nguồn, tệp tác giả công bố | Lấy đúng phần dùng trong P0 |
|---|---|---|
| 1 · Lấy làm chuẩn | [Timbervale Starter · ShedPixel](https://shedpixel.itch.io/timbervale-free-starter) · `ShedPixel_Timbervale_Cozy_RPG_Starter_FREE.zip` | Một nhân vật chibi 16 × 24 đứng và đi bốn hướng, cỏ, mái, cửa, hàng rào, bờ nước, cầu gỗ. Dùng PNG trước, không nhập cả dự án mẫu. Tạo Dì Mận đứng tại quầy bằng biến thể khăn và màu áo. |
| 2 · Ghép vào nền | [Cozy Farm Crops & Tools · Cookomn](https://cookomn.itch.io/cozy-farm-crops-tools) · `cozy-farm-crops-tools.zip` | Chỉ cà rốt, bắp cải, hạt, cuốc và bình tưới 16 × 16. Chọn giai đoạn khớp số lần lớn. Không kéo dài thời gian chờ chỉ để dùng hết khung hình. |
| 3 · Dùng trong túi | Tự vẽ cá rô và cá diếc. [PixelFishes · Rokun](https://roku6.itch.io/pixelfishes) chỉ để so sánh. | Hai hình 16 × 16 khác dáng, phóng nguyên 2× trong túi. Dùng chung một bóng cá dưới nước. |

**Tự làm phần thiếu.** Tay quay cống hai trạng thái, cần tre gắn riêng, phao nổi và chìm, hai vòng lan, dấu đất ẩm, ngập và chín. Ghép quầy từ gỗ sẵn có. Dùng [Pixelorama](https://github.com/Orama-Interactive/Pixelorama) hoặc [Piskel](https://www.piskelapp.com/). Chọn [Be Vietnam Pro](https://github.com/google/fonts/tree/main/ofl/bevietnampro) và mang theo [OFL](https://raw.githubusercontent.com/google/fonts/main/ofl/bevietnampro/OFL.txt). Không cần dịch vụ AI sinh ảnh.

**Chỉ thay khi ghép thử thất bại.** Đừng trộn cả danh sách vào một cảnh.

| Vướng mắc | Nguồn thay thế | Điều kiện theo trang tác giả |
|---|---|---|
| Cần NPC chibi đúng khung 16 × 24 | [FREE Villager Base Set · sintan aja](https://sintan-aja.itch.io/free-villager-base-set) · `villager-free-base-set.zip` | Hai nhân vật đi bốn hướng. Dùng được cho game cá nhân và thương mại. Không phát tán tệp gốc. Đọc LICENSE.txt trước khi sửa. |
| Cần đất đã xới và đất ướt | [Bloomseed · Cocophany](https://cocophany.itch.io/bloomseed) | Bộ top-down 16 × 16. Được sửa và dùng thương mại. Bắt buộc ghi công. Không phân phối lại asset rời, kể cả đã sửa. |
| Muốn so hướng chibi khác | [Cozy Starter · Manevia Studio](https://ertugrulko.itch.io/cozy-starter) | Mẫu nhân vật chibi nhỏ có đứng và đi bốn hướng. Cho phép chỉnh màu và kích thước, không bán hay phát tán lại asset. Kiểm tra tỉ lệ trước. |
| Thích tông pastel của cả bộ | [Sprout Lands · Cup Nooble](https://cupnooble.itch.io/sprout-lands-asset-pack) | Bản miễn phí chỉ dùng phi thương mại, ghi công Cup Nooble, không chia lại tệp. Không dựa vào hoạt ảnh bản trả phí. |

Với từng gói chọn dùng, giữ tên tác giả, URL, ngày lấy, tên tệp, điều khoản, phần sử dụng, thay đổi và cách ghi công. Không công khai thư mục chứa asset hạn chế phân phối. Khi điều khoản trong gói khác trang tác giả thì dừng dùng phần chưa rõ, dùng hình tạm và hỏi trước khi quyết định. Các nguồn khác và danh sách theo giai đoạn nằm trong [sổ nguồn](NGUON-VA-CONG-CU.md) và [quy chuẩn mỹ thuật](THE-GIOI-VA-MY-THUAT.md).

## 6. Hướng phát triển sau P0

Các mục dưới đây là đầu việc cho những giai đoạn sau. P0 vẫn dùng bản thử hai ngày, 24 ô ban đầu và luật G01–G06. Khi tách việc triển khai, đưa cả yêu cầu mới và các ca kiểm tra tương ứng vào cùng mốc. Giá, tỉ lệ, số lượng và thứ tự thử ghi là **đề xuất** cần được cân bằng khi chơi thử.

**[P1a-01 đến P1a-04](P1a.md)** mở menu Chơi mới và Tiếp tục, lưu riêng từ sáng ngày 1 và xác nhận trước khi thay vườn. P0 và hai mẫu thử vẫn ở bản P0-15. Lịch đổi mùa mỗi 7 ngày, một tháng 28 ngày. Ngày đầu trời êm, ngày 2 mưa lớn. Dự báo miễn phí hai ngày ở giường và khi tạm dừng. Ngày hạn, bãi thấp tự đủ ẩm và bờ cao cần tưới một lần. Ngày rét, bắp cải tự chịu lạnh, cà rốt cần phủ rơm miễn phí từng ô bằng 0 rồi Space. Mưa lớn mở lại lựa chọn cống mỗi ngày mưa.

### P1a · Lịch bốn mùa

**Một tháng game có 28 ngày, mỗi mùa đúng 7 ngày.** Ngày 1–7 là Xuân, 8–14 là Hạ, 15–21 là Thu, 22–28 là Đông. Hết ngày 28 chuyển sang ngày 1 tháng kế tiếp, mùa Xuân. Quy ước này thay cách gọi chu kỳ 28 ngày là một năm trong các bản cũ.

Kiểm tra cả ngủ sớm và tự hết ngày ở bốn ranh giới mùa. Dự báo, giá, mùa cá và cây trồng phải dùng cùng lịch. Lịch thương nhân tính theo tổng ngày đã qua, nên nếu ghé ngày 27 và hẹn sau 3 ngày thì lần tới là ngày 2 tháng sau. Đóng game không tự chuyển lịch. Giữ cây đang trồng, quả chưa hái và tiến độ nuôi khi đổi mùa hoặc tháng.

### Mở đất, tái tạo rừng và đi thuyền

Vườn sẵn có là điểm khởi đầu. Khi mở tính năng khai hoang, diện tích trồng phụ thuộc mặt đất có thể tiếp cận. Đã chốt phím 4 và 5, trình tự mở đất, khoảng trống quanh vật cản và thời gian mọc lại cỏ. Thử lần lượt từng phần trước khi mở rộng.

| Mốc thử | Thao tác và tác động | Điều kiện cần kiểm tra |
| --- | --- | --- |
| P1a-07 · Rừng | 5 cây đai vàng ở đông bắc. **5 rồi Space** chặt từng nhát, nhát 3 nhận 3 gỗ và 1 hạt, nhát 4 dọn gốc. **0 rồi E** trồng trên cỏ hoặc nhổ cây non hoàn hạt, có xác nhận. | Cây chặn lối ngay từ lúc trồng. Trưởng thành sau 3 lần qua ngày hoặc 12 giờ nghỉ, cộng dồn mỗi đêm bằng 4 giờ. Không áp hạn giờ nghỉ của rau cho cây rừng. Lưu từng nhát. Lấp đất sau khi dọn gốc chỉ phục hồi cỏ. |
| P1a · Mở đất | Dùng **4 · Cào đất** trên mọi ô đất thường hợp lệ để tạo luống chưa xới. Tiếp theo dùng **1 · Cuốc** rồi gieo, tưới, thu như G03. Dùng cào lần nữa trên luống trống để lấp. | Giữ 24 ô khởi đầu. Cho mở thêm ngoài bốn cụm gốc. Cuốc không mở luống trên cỏ. Cào không bỏ qua bước cuốc, không phá cây đang lớn hoặc chờ thu. |
| P1a · Nước | Mỗi vị trí mang sẵn địa hình cao hoặc thấp và thuộc một lưu vực. Xới, san hoặc nâng cấp không thay đổi cao độ. Bãi thấp mở thêm trong vùng cống nhà cùng chịu tác động của cống và cùng chia hạn mức thưởng câu. | Dự báo tính trên toàn bộ bãi thực tế. Bảo vệ đường công cộng, mặt nước, nền công trình, cửa, cống và bến. Kiểm tra còn đường về nhà và tới các điểm thiết yếu khi cây trưởng thành. |
| P1b · Cải tạo ô | Trả xu để nâng cấp riêng một ô. Thử cấp đầu tăng một đơn vị sản lượng cho vụ được chăm đủ và không ngập. Hiển thị chi phí, hiệu quả và ô đích trước khi xác nhận. Chỉ áp dụng từ vụ mới. | Cấp đất gắn với vị trí, giữ nguyên khi san hoặc trồng rừng. Không hoàn xu bằng thao tác lặp. Không dùng nâng cấp để xóa hậu quả ngập. Chốt giá sau khi đo lợi nhuận qua vài vụ. |
| P2 · Ao và chuồng | Sau thử nghiệm một ao, một gà, mở rộng sức chứa từng công trình bằng xu. Thử chuồng 5 → 10 chỗ. Mở thêm gà, vịt, bò, heo theo từng đợt. Ao có giới hạn riêng. | Nâng cấp mở chỗ trống, giữ nguyên vật nuôi và tiến độ. Thiếu xu, hủy, bấm lặp và tải lại không nhân thú hay trừ tiền hai lần. Hỗ trợ cho ăn theo đàn trước khi tăng sức chứa. |
| P2 sau khi có bến · Thuyền | Lên xuống ở bến, chèo trên vùng nước thông nhau, dừng thuyền để thả cần. Lượt câu thuyền dùng cơ chế phao chung. Bổ sung tuyến tới bến vùng mới sau khi mở tuyến đó. | Mặt nước có thể chèo khác với ô ruộng ngập. Không dùng thuyền để bỏ qua điều kiện qua ải, sửa cầu hay nhận thưởng câu ruộng. Lưu bến an toàn gần nhất để phục hồi khi vị trí thuyền không hợp lệ. Cầu vẫn là đường bộ miễn phí. |

**Hướng đã duyệt cho cả hai bản đồ** · Xem [sổ đề xuất R01–R04](SO-DE-XUAT.md). Năm cây là số khởi đầu ở vườn nhà. Không giới hạn số cây rừng ngoài diện tích hợp lệ và điều kiện giữ lối đi. Bổ sung nguồn hạt để trồng nhiều hơn số đã chặt. Chưa chốt mua hạt hay rơi thêm khi khai thác.

- Dùng gỗ làm hàng rào, xây chuồng, nâng công trình và sửa thuyền. Thử từng công dụng khi có công trình tương ứng. Chưa thu gỗ hay xu cho các tính năng này ở P1a.
- Thử khai hoang, đào ao và dẫn nước để nuôi cá trên bản đồ 1 trước. Dùng cùng quy tắc cho bản đồ 2. Phần lớn đất mới ban đầu là rừng. Giữ lối từ bến vào khu khai hoang, cho phép quay về tự do. Dọn cây và gốc trước khi mở đất. Việc trồng lại rừng là lựa chọn của người chơi.
- Giữ ba điều kiện sang bản đồ 2 gồm có thuyền, hoàn thành mục tiêu nông trại và vượt ải đầu. Rừng, ao và luống lưu độc lập theo từng bản đồ.

Ưu tiên thử một khoảnh rừng và một tuyến sông ngắn. Nếu người chơi chỉ mở đất cao, đo công tưới và lợi ích đất thấp trước khi đổi giá hoặc thêm luật hạn chế. Không thay đổi chi phí và sản lượng gốc của bản thử hai ngày.

#### P1a · Ô nào được cào và cách phục hồi cỏ

- **P1a-05** cho đi xuyên luống, kể cả luống có cây trồng hoặc ngập tạm. Ngoài sân, giữ Shift rồi bấm hướng để quay tại chỗ. Ô liền kề phía trước nhận thao tác. Bờ cao ở phía bắc đường ngang, bãi thấp từ hàng y = 12 trong cùng lưu vực cống nhà. Cây rừng và công trình vẫn cản đường. Từ P1a-06, phím 4 và Space cho phép mở luống hợp lệ hoặc lấp luống trống chưa ngập, kể cả 24 ô khởi đầu. Mặc định Hủy, cỏ hồi sau 120 giây thực. Cần luống thấp để chốt cống. Sau khi Giữ, đứng tại bờ câu và nhấn Space để chọn ô ngập gần nhất hoặc nhấp chuột vào ô ngập trong bán kính 6 ô. Sau khi cỏ mọc lại được cào lại trên đất hợp lệ, giữ nguyên cao độ và lưu vực. 24 là số ô khi tạo vườn, không phải số ô tối thiểu phải duy trì.
- Chừa **một ô trống theo cả 8 hướng** quanh từng ô thuộc vật cản cố định, kể cả góc chéo. Tính từ mép nhà, khu NPC và quầy, hàng rào, cầu, bến, cống, mặt nước cố định và nền công trình. Bảo vệ đường công cộng và lối tương tác. Dùng diện tích chiếm đất của vật thể, tránh lấy cả phần mái hay tán cây trang trí làm vật cản.
- Ví dụ, nếu hàng rào nằm ở (15, 6), không được cào (15, 7) hoặc (14, 7). Có thể cào (15, 8) nếu mọi điều kiện khác đều đạt. Các luống được nằm sát nhau. Cây rừng còn đứng phải chặt trước. Nước ngập tạm thời áp dụng luật cống, không tự biến các luống lân cận thành vùng cấm vĩnh viễn.
- Lấp luống trống bằng cào → hiện **02:00** → cỏ mọc dần → đất cỏ bình thường sau **120 giây thực**, kể cả khi đóng game. Lưu thời điểm hoàn tất, dựng lại giai đoạn mọc cỏ khi mở game. Không tự phục hồi cây rừng, cộng gỗ hoặc trả xu. Độ cao, lưu vực và cấp cải tạo giữ nguyên.
- **Đề xuất khi thử** dùng viền ô và dòng lý do để báo điểm cào không hợp lệ, xác nhận trước khi lấp và khóa thao tác trên ô đang hồi cỏ. Dùng AnimationPlayer cho động tác cào và chặt, các giai đoạn cỏ chỉnh được trong Godot. Kiểm tra cả đường đi tới từng luống để người chơi không tự nhốt mình hoặc tạo ô không thể thu.
- **Nghiệm thu** thử mở ô thứ 25, cào sát góc nhà, chặt rồi trồng rừng ở chỗ khác, lấp đất từng có cây. Lấp lúc 10:00:00, mở lại lúc 10:01:30 còn 00:30, từ 10:02:00 đã có cỏ. Thử tải lại, lỗi ghi và bấm lặp ở từng bước.

### P1a · Đồng hồ sinh trưởng và mở rộng cây trồng

| Nhóm | Cách tính khi chơi và khi tắt game | Nội dung hiện trên cây |
|---|---|---|
| Cây ngắn ngày | P1a-10 thử cà chua trong 120 giây thực kể cả khi mở bảng hoặc đóng game. Không cộng thêm một bước khi ngủ hoặc áp dụng lần nữa công thức 4 giờ nghỉ. | Hiện phút và giây ngay sau gieo, ví dụ 02:00 → 01:59 → 00:00. Khi chín, ẩn số và hiện giỏ thu hoạch có hoạt ảnh. |
| Cây theo mùa | Giữ G03 và G06. Qua ngày được một bước, mỗi 4 giờ nghỉ hợp lệ thêm một bước, dùng hạn mức nghỉ chung 8 giờ trong ngày game. | Hiện số bước còn lại trên luống. Khi nhắm cây, hiện phút và giây tới lần lớn tiếp theo nếu chơi liên tục. Ghi rõ “bước tới” vì ngủ sớm và giờ nghỉ có thể đổi thời điểm thu. Khi chín chỉ hiện giỏ. |

Đồng hồ chỉ hiển thị tiến độ của ô. Mở lại sau khi cây đã chín phải cho đúng một lượt thu với sản lượng đã khóa. Khi có nhiều luống sát nhau, thử hiển thị số trên từng cây ở mức phóng hiện tại và kiểm tra số không che cây, viền chọn, giọt nước hay giỏ ở hàng kế bên.

**P1b-14 · Giống theo mùa**. Mỗi bước ứng với một đêm hoặc 4 giờ nghỉ theo giới hạn hiện tại. Tính mùa lúc gieo, mỗi lứa chăm đủ cho 2 sản phẩm, thêm 1 khi đúng mùa. Giá bán thay đổi theo ngày như rau mùa. Bảng tính theo giá chuẩn, đã trừ giá một hạt, chưa cộng đất cải tạo, phân hay phù sa.

| Giống | Mùa | Hạt | Giá bán | Bước | Lãi đúng mùa | Lãi trái mùa |
|---|---|---:|---:|---|---:|---:|
| Lúa | Xuân | 12 | 9/bó | 2 | 15 | 6 |
| Dưa hấu | Hạ | 25 | 21/quả | 3 | 38 | 17 |
| Nho | Thu | 32 | 13/chùm | 3 rồi 2 | 46 | 20 |

Cả ba cần tưới khi khô và phủ rơm khi rét. Dưa và nho chịu phạt ngập như rau thường. Lúa đã gieo không bị tính thiếu chăm vì ngập, vẫn chặn gieo khi ngập. Đất cải tạo và phân chỉ cộng nếu đủ chăm, không ngập lúc chín. Nho giữ mùa gieo cho cả hai lứa. Hái xong lứa đầu mới bắt đầu lứa sau, đặt lại công chăm và phân, không nhận lại phù sa. Hái lần hai trả luống trống. Đầu ra là bán và trưng ở sạp đã sửa. Giữ nguyên nguyên liệu bếp và đơn góp Bến Cũ.

**P1b-14 · Cá theo giờ**. Cá mè ở hồ và cầu từ 10:00 đến trước 14:00, thuận Xuân và trời êm. Cá trê thêm cả ruộng ngập từ 18:00 đến trước 22:00, thuận Hạ và mưa. Giá 8 xu, giữ luật phân hạng. Xét giờ lúc thả. Có thể đặt bèo trước khung giờ, thả câu ngoài giờ sẽ câu thường và giữ bèo. Hết khung giờ không cho đặt mới cho loài đó. Bèo tan khi qua ngày. Lưu v25 đọc v24, ghi lứa nho và kiểm tra vùng, giờ trong sổ cá.

**Cần thử trước khi cân giá** một cây chín sau 2 phút có thể cho tới 6 lượt trong một ngày chơi liên tục 12 phút nếu gieo lại ngay. So sánh lãi sau tiền hạt và công chăm, tính cả lúc nghỉ. Kiểm tra cây ngắn ngày ở bãi thấp chín khi chưa chốt cống để giữ nguyên nguyên tắc tự xả an toàn, kể cả khi mở lại. [P1a-10](P1a.md) đã chốt cà chua giá hạt 3 xu, bán cố định 2 xu/quả. Chăm một lần cho cả vụ. Khi chín, lấy 2 quả, cộng 1 nếu gieo mùa Hạ, cộng 1 nếu có phù sa. Thiếu chăm hoặc ngập lúc chín trừ tổng cộng 1 quả, tối thiểu còn 1.

### P1b · Vườn cây ăn quả

Thêm **táo, cam, dừa, chuối và xoài**. Cây non → trưởng thành → có quả → hái quả → ra lứa tiếp. Mỗi ngày game chỉ sinh một lượng hữu hạn. Giữ quả chưa hái trên cây qua ngày đến mức chứa tối đa để người chơi không phải canh từng lần ra quả. Khi đầy, tạm dừng sinh thêm. Bán quả cho Dì Mận hoặc dùng làm nguyên liệu trong bếp.

**P1b-09 · Táo**. Cây giống giá 30 xu, quả bán 3 xu. Trồng trên cỏ theo quy tắc vị trí cây rừng. Cây lớn sau 3 đêm hoặc tích lũy 12 giờ nghỉ, mỗi đêm tương đương 4 giờ. Từ sáng kế tiếp sau khi trưởng thành, cây cho 2 quả mỗi ngày Hạ và Thu, giữ tối đa 6 quả qua mùa. Nghỉ ngoài game chỉ tăng tuổi. Đất cải tạo không tăng số quả. Hái hết một lần, không ra lại ngay. Bứng cây hết quả về túi để dời, giữ nguyên tuổi và tạm ngừng lớn. Khi trồng, ưu tiên cây bứng gần nhất trước cây mới mua.

**Nghiệm thu** cây trưởng thành không chắn đường, cào không xóa cây đang có quả. Hái, bán, nấu hoặc tải lại sau lỗi lưu đều không nhân đôi quả. Đổi mùa và đổi tháng không làm rơi quả đã tích.

### P1a đến P2 · Cá câu, ao nuôi và vật nuôi

| Mốc | Nội dung triển khai cùng hệ thống cũ | Cách kiểm tra |
|---|---|---|
| P1a · Câu và sổ cá | Hồ và cầu có rô, diếc, chép, lóc. Ruộng ngập có ba loài đầu. Tự câu hai loài để ghim giờ thuận lợi của một loài đã gặp. Ghim theo từng vườn. P1b-14 thêm trê và mè theo khung giờ. | Sổ cá chỉ mở dấu tự câu khi giật thành công. Cá từ ao không thay thế thành tích câu. Luôn có cá thường để bán khi hết xu. |
| P1b · Chợ và bếp | Phân biệt loài, kích thước, độ hiếm và nguồn gốc để dùng cho giá bán, món ăn và hiệu ứng câu cá. | Cá lớn chưa chắc hiếm. Không cộng thưởng ruộng khi bán, chế biến hoặc thu cá ao. |
| P2 · Khu chăn nuôi | Gà cho trứng, bò cho sữa, heo cho thịt heo. Giữ vịt trong lộ trình. Sản phẩm dùng để bán hoặc nấu. Mở rộng từ một gà sau khi thử cho ăn, lớn khi tắt game và nâng chuồng. | Phân biệt thu trứng, vắt sữa theo lứa với thu thịt. Trước khi làm cần chốt cách nhận thịt và xác nhận nếu thao tác làm mất vật nuôi. |
| P2 · Khu nuôi cá | Thả cá phù hợp vào ao để nuôi lớn. Cá nuôi cho thịt chất lượng cao hơn cá câu trực tiếp. Thêm trứng cá và cơ hội nuôi được cá hiếm có giá cao hơn cá thường. Cho phép giữ cá hiếm sống để làm cảnh. | Tách cá sống, thịt và trứng. Không thể vừa bán, vừa lấy thịt, vừa giữ cùng một con làm cảnh. Thử chuyển giữa ao và khu trưng bày khi đầy chỗ, hủy hoặc lưu lỗi. |

**Đề xuất cân bằng P2** chốt kết quả hiếm một lần cho mỗi lứa, lưu lại để mở game nhiều lần không đổi kết quả. Thử lợi thế thịt cá nuôi bằng hạng nguyên liệu khi nấu trước khi tăng cả sản lượng lẫn giá. Chốt điều kiện lấy trứng, tỉ lệ hiếm, giá, sức chứa và vai trò của cá cảnh sau khi đo vòng nuôi đầu. Giữ phương án bán thẳng cá câu để người chơi chưa có ao vẫn kiếm được xu.

### Bếp, chợ và bến tàu

Dì Mận đang mua rau, cá và bán hạt. Giữ nguyên quầy này để người chơi có thể bán nguyên liệu trực tiếp. Sau P0 bổ sung ba vai trò riêng. Đã chốt cách tính thời hạn món ăn, chu kỳ thương nhân và các điều kiện mở vùng. Công thức, giá, độ mạnh, số phút và chỉ tiêu nông trại cụ thể dưới đây là thông số thử.

| Nhân vật | Giao dịch | Cách tránh làm người chơi mắc kẹt |
|---|---|---|
| Chủ quán ăn | Mua món đã nấu theo công thức và độ hoàn hảo. Xem giá trước khi bán. | Có mặt hằng ngày. Món chưa hoàn hảo vẫn bán được. |
| Thương nhân lưu động | Mang theo vũ khí, dụng cụ nông trại, mồi đặc biệt và đồ hỗ trợ vượt ải. | Mỗi lần ghé, chọn ngẫu nhiên một khoảng 1, 2 hoặc 3 ngày game tới lần tiếp theo. Lưu ngày đến, hàng và số lượng còn lại. Tải lại không đổi hàng. Đồ bắt buộc để tiến triển luôn có đường kiếm cố định. |
| Chủ bến tàu | Báo giá thuyền chèo, bán bằng xu, cho lên xuống và kiểm tra điều kiện mở tuyến mới. | Mua một lần. Có thể gọi lại thuyền ở bến an toàn. Trước khi mua, xem rõ việc nào mở ngay và việc nào còn thiếu. |

**Một lượt nấu.** Tại bếp ở nhà, chọn công thức rồi xem số nguyên liệu đang có, giá trị bán thô, khoảng giá món và tác dụng khi ăn. Chọn thời điểm tắt bếp trên một thanh nhiệt có vùng chín rộng và tâm hoàn hảo. Có chế độ hỗ trợ nhấn từng bước. Hủy trước khi bắt đầu giữ nguyên đồ. Khi hoàn tất, trừ nguyên liệu và nhận đúng một phần ăn trong cùng lần lưu. Lưu từng loại món theo cả công thức và hạng. Một phần chỉ được ăn hoặc bán một lần.

**P1b-10** · Bếp bên phải trong nhà, cô Sen bên trái Dì Mận. Canh dùng 1 cà rốt và 1 bắp cải. Cá kho dùng 1 cá rô và 1 cà rốt. Thanh nhiệt chạy 4 giây hoặc tăng 10% mỗi lần bấm ở chế độ hỗ trợ. Vùng 25–75% cho món vừa chín, vùng 45–55% cho món hoàn hảo. Hết giờ vẫn nhận món lệch lửa. Từ P1b-13 có thể ăn cá kho trước khi câu.

**P1b-13 · Hạng cá**. Lúc thả, chốt loài theo vùng, mùa, giờ, thời tiết và bèo. Rút độc lập kích thước lớn (20%) và độ hiếm (5%). Thanh giật chạy 1,5 giây. Cá kho thêm 6 điểm phần trăm chiều rộng vùng xanh cho cá khó, tối đa 28%. Giữ lượt hướng dẫn ở cầu tre khi chưa dùng bèo. Ngoài lượt hướng dẫn, người chơi tự giật.

| Hạng | Xác suất khi thả | Vùng xanh | Có cá kho |
|---|---:|---:|---:|
| Thường | 76% | 28% | 28% |
| Lớn | 19% | 22% | 28% |
| Hiếm | 4% | 18% | 24% |
| Lớn và hiếm | 1% | 16% | 22% |

Mở Túi đồ → Món ăn → Cá kho cà rốt → Ăn một phần. Vùng xanh rộng hơn khi gặp cá lớn hoặc hiếm trong 3, 5 hoặc 7 phút chơi tùy hạng món. Hiệu lực canh vẫn chạy riêng. Nếu cá kho hết giờ giữa lượt, vùng xanh giữ nguyên đến khi thu cần.

Mở Sổ cá để xem số cá lớn, số cá hiếm và lần bắt gần nhất của từng loài. Một con vừa lớn vừa hiếm tăng cả hai bộ đếm nhưng chỉ thêm một cá vào túi. Giá bán vẫn là 8 xu/con.

Canh và cá kho có hai đồng hồ riêng. Ăn lại cùng loại cần xác nhận thay thời lượng, mặc định hủy. Ăn món khác giữ hiệu lực trước. Chỉ ghi sổ sau khi nhận cá thành công. Lưu v24 giữ thành tích qua lần bán hoặc nấu. Cá có từ trước v24 không được gán hạng hồi tố.

**Giá món** · Lấy tổng giá nguyên liệu ngày bán làm mốc. Ba hạng lệch lửa, vừa chín và hoàn hảo lần lượt bằng 90%, 110% và 130%, làm tròn xuống một lần cuối. Ví dụ với giá gốc P0, 1 cá rô và 1 cà rốt bán thô được 14 xu. Nấu thành cá kho cà rốt bán được 12, 15 hoặc 18 xu. Nếu nấu luôn có lợi áp đảo, điều chỉnh thưởng trước khi thêm nguyên liệu hiếm. Giá món không tự cộng vào ví.

| Món thử | Nguyên liệu | Tác dụng khi ăn |
|---|---|---|
| Canh rau củ | Cà rốt và bắp cải | Tăng tốc đi bộ nhẹ. Không thay đổi tốc độ đồng hồ. |
| Cá kho cà rốt | Cá rô và cà rốt | Nới cửa sổ giật cần khi gặp cá lớn hoặc hiếm. Vẫn phải thao tác đúng. |
| Trứng cuộn rau | Trứng gà và bắp cải | Tăng sát thương trong ải. Chỉ mở khi đã có nguồn trứng và quái. |

**Đồng hồ tác dụng đã chốt.** Chỉ trừ thời gian chơi thực sự. Dừng khi mở menu, mất tiêu điểm hoặc đóng game. Lưu số giây còn lại cùng lần tiêu món. Ngủ sớm hay chuyển vùng giữ thời lượng còn lại. P1b-11 cho ăn canh khi đứng yên ngoài lượt câu. Nhân vật tăng tốc đi bộ 20% trong 3 phút (lệch lửa), 5 phút (vừa chín) hoặc 7 phút (hoàn hảo). Món được trừ khi bát chạm miệng. Chỉ thay thời lượng sau xác nhận, mặc định Hủy. Với canh vừa chín, sau 2 phút chơi, đóng game 4 giờ rồi quay lại phải còn 3 phút, dù cây đã lớn một bước. Khi hết giờ gỡ hiệu ứng đúng một lần. Báo trước khi thay thế. Hạng món thay đổi giá bán, chưa nhân đồng thời cả sức mạnh và thời hạn.

**Lịch ghé chợ.** Tính bằng số ngày game đã qua, kể cả khi đổi mùa. Ví dụ thương nhân ghé ngày 5 và rút khoảng 3 ngày thì lần tới là ngày 8. Đóng game 3 ngày thực vẫn giữ lịch đó. P1b-12 cho Chú Hải ở bến phía nam cả ngày, hẹn lại sau 1–3 ngày. Dì Mận báo lịch. Vườn mới và vườn cũ đến ngày 3 đón chú ngày 3. Khi nâng cấp vườn đã qua ngày 3, hẹn lần đầu vào sáng kế tiếp. Lưu v23 giữ cả số lượng bằng 0 khi bán hết.

Mỗi lần ghé chọn hai mặt hàng khác nhau. Giá theo gói, không thu mua lại.

| Mặt hàng | Xu | Số gói mỗi lần ghé nếu có | Công dụng |
|---|---:|---:|---|
| Phân hữu cơ | 10 | 1–3 | Bón một lần cho cà rốt, bắp cải, ngô hoặc bí đỏ đã gieo và chưa chín. Chặn khi đã lỡ chăm, đang chờ cống hoặc đang ngập. Chăm đủ, không ngập thì cộng 1 sản phẩm, cộng dồn với đất cấp 1 và phù sa. Hết vụ mất hiệu lực. |
| Túi hạt giống | 25 | 1–2 | Nhận ngay 2 hạt cà rốt và 1 hạt bắp cải. |
| Bó gỗ | 15 | 1–2 | Nhận ngay 6 gỗ. |

Thuyền chở hàng chỉ trang trí. Vũ khí và mồi đặc biệt chờ cơ chế sử dụng tương ứng.

**Thuyền và bản đồ 2 đã chốt.** Mua thuyền cho phép chèo trên tuyến sông tại bản đồ 1 và dừng để câu. Chỉ mở tuyến sang bản đồ 2 khi đồng thời sở hữu thuyền, hoàn thành mục tiêu nông trại bản đồ 1 và vượt ải đầu. Thử mục tiêu thu hoạch đủ 10 ô thuộc ít nhất 2 loại cây, tính cả những lần thu trước khi mua thuyền. Cho phép hoàn thành ba điều kiện theo mọi thứ tự. Chủ bến liệt kê tiến độ từng yêu cầu. Đặt ải đầu và nguồn vũ khí cơ bản ở bản đồ 1, luôn tiếp cận được trước khi mở tuyến.

Khi đã mở tuyến, tự do quay lại bản đồ 1 mà không trả thêm xu hoặc đánh lại ải. Giữ vườn, vật nuôi, túi, xu và thời lượng hiệu ứng khi đổi vùng. Thử bản đồ 2 bằng một khoảnh đất tốt hơn, một nguyên liệu địa phương dùng trong món mới, một bãi quái và một món trang bị. Cầu Lau dẫn tới bãi đông nội vùng. Góp đồ sửa cầu vẫn hợp lệ, nhưng chưa đáp ứng điều kiện vượt ải để sang bản đồ 2.

| Thứ tự sau P0 | Phạm vi cho một người phát triển | Kiểm tra trước khi mở rộng |
|---|---|---|
| P1b sau khi có nhiều ngày chơi | Bếp tại nhà, chủ quán, hai món từ cây và cá. Thử hiệu ứng đi bộ trước. | Nấu, ăn, bán, hủy, lưu lỗi và tải lại không nhân đồ. So sánh xu mỗi phút với bán thô. |
| P1b sau khi ổn định chợ | Thương nhân với nông cụ và mồi. Mở tác dụng câu khi đã phân loại cá lớn và hiếm. | Thử khoảng ghé 1 và 3 ngày qua ranh giới mùa, không đổi hàng khi tải. Đo tỷ lệ trượt cá trước và sau khi ăn. |
| P2 sau khi có gà và ải | Món trứng, tác dụng chiến đấu, vũ khí và vật phẩm đặc biệt. Chủ bến bán thuyền để thử chèo và câu nội vùng. | Thử hết hiệu lực giữa trận, mua thuyền lặp và lên xuống bến an toàn. |
| Cuối P2 sau khi thử tuyến sông | Mở một điểm đến nhỏ ở bản đồ 2. | Thử đủ 8 tổ hợp của ba điều kiện. Chỉ mở khi đủ cả ba, lưu và quay về không mất tiến độ. |

### Lộ trình chung

Các mốc sau là kế hoạch. P0 đã có cảnh trong nhà và hoạt ảnh làm vườn, câu cá. Đến P1b-14 đã có khai hoang, nâng cấp đất, táo, bếp, thương nhân, hạng cá và hiệu lực hai món. Chăn nuôi và chèo thuyền thuộc các mốc sau.

| Mốc | Hệ thống liên kết | Lý do mới để chơi |
|---|---|---|
| P1a | 7 ngày/mùa, 28 ngày/tháng. Xuân cà rốt và rô, Hạ ngô và lóc, Thu bí và chép, Đông bắp cải và diếc. Ngày êm, hạn, mưa lớn, rét. Phù sa, dự báo hai ngày, giá rau ±15%, sổ cá và bình tưới. Thêm cào, rìu, trồng lại rừng, bộ đếm và mở rộng cây, cá theo đợt. | Sắp vụ trước mưa, tìm đúng cá theo giờ, mở đất và giữ nước để bồi một ô cho vụ sau. |
| P1b | Cải tạo ô, vườn quả, bếp, chủ quán, thương nhân. Thử riêng ô bèo và quầy Dì Mận. Sửa quầy trước để mở trưng bày. Sau đó cân nhắc mái, biển tên, nhật ký và chi phí tự nguyện. | Bán quả hoặc nấu món, góp bến và trưng kỷ niệm. |
| P2 | Thử một ao và một gà trước khi mở rộng đàn, sản phẩm chăn nuôi và cá hiếm. Cầu Lau, ba ô Bãi Phù Sa, một ải quái bùn, thuyền và tuyến bản đồ 2. Cây và vật nuôi đều lớn khi tắt game. | Gà cho trứng đổi phân, cá nuôi dùng cho bếp, bán hoặc làm cảnh. Qua ải hoặc góp đồ để sửa cầu. Khi cầu thông có thêm hướng dẫn nước sang bãi đông. |
| P3 | Một điểm lặn nông, cá giống và kỷ vật. | Thêm cách lấy cá cho ao và vật trưng bày. |
| P4 | Hai người chơi LAN trên bản sao thế giới, chủ quản lý tiến độ. Sau đó mới xét kết bạn Internet và Android. | Cùng chăm vườn. Chi phí dịch vụ trực tuyến chưa được cam kết. |

Các bảng chi tiết cho giai đoạn sau vẫn là giả thuyết trong [kinh tế](TIEN-TRINH-VA-KINH-TE.md) và [thế giới, mỹ thuật](THE-GIOI-VA-MY-THUAT.md). Trước khi làm P2 cần chọn công thức góp cầu cho người thuần một nghề. Không dùng giá trị phù sa, đơn hàng, mồi hiếm hoặc sản phẩm vật nuôi để cân P0.
