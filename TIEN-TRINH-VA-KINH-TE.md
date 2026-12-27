# Nông Trại Chill · Từ vụ đầu đến năm thứ hai

[Luật chung](PLAN.md) · [Sơ đồ mặt bằng và bảng màu](BAN-DO.html) · [Các bài thử](THU-GAMEPLAY.md)

**Bản đề xuất 0.3.** Đây là thiết kế để kiểm tra, chưa phải kết quả chơi thật. Giá tính bằng xu trong game. Không có mua vật phẩm bằng tiền thật. Số ngày trong các ví dụ là kết quả của cách chơi giả định, không phải lịch mở khóa bắt buộc.

## 1. Nhân vật và nông trại phát triển ra sao?

**Phản biện.** Cộng kinh nghiệm cho từng lần tưới sẽ khuyến khích lặp thao tác. Cộng phần trăm năng suất vĩnh viễn cho từng nghề khiến cây tốt, đất tốt và công cụ tốt cùng đẩy lượng hàng lên. V0.3 dùng các mốc nghề mở thêm thông tin hoặc cách thao tác. Nông trại đổi khả năng sử dụng đất và nước. Bến ghi lại thành quả nhìn thấy được.

### 1.1. Mốc nghề của nhân vật

| Mốc | Điều kiện, tính cả vụ hướng dẫn | Thay đổi khi chơi | Phản hồi có thể làm rẻ |
|---|---|---|---|
| Bắt đầu | Vào nhà lần đầu | Có cuốc, bình một ô, cần tre. Dự báo hai ngày tới và cảnh báo mất rau luôn miễn phí. | Tờ lịch cạnh cửa, dấu đất và dòng chữ |
| Biết việc vườn · P1a | Tự thu 2 loại cây khác nhau | Mở quyền mua bình tưới 3 ô. Khi chọn hạt, được so ngày thu của hai loại cạnh nhau. | Hai dấu rau trong sổ. Dùng lại icon túi. |
| Biết con nước · P1a | Tự bắt 2 loài cá khác nhau | Sổ cá đánh dấu khoảng giờ phù hợp tiếp theo của loài đã gặp. Có thể ghim một loài cạnh đồng hồ. | Dùng lại icon cá và một vạch giờ |
| Qua mùa · P1b | Hoàn thành một việc ở Bến Cũ | Đổi màu bạt, mở ô trưng bày và ghim thử thách tự chọn. | Thay màu một lớp hình và biểu tượng |
| Người giữ cống · P2 | Sửa Cầu Lau bằng một trong hai đường | Được điều nước sang bãi mới khi mưa. Mở lối đi an toàn vĩnh viễn. | Đổi đoạn cầu và thêm một mũi tên ở cống |

Mỗi loại chỉ đánh dấu một lần. Mua, nhận quà, trả lại nguyên liệu và nhận sản phẩm từ ao không tính là tự bắt hoặc thu cây. Cây lớn khi tắt game được tính lúc người chơi tự thu. Chỉ cần **một trong hai mốc nghề đầu** để nhận việc sửa cầu. Bỏ qua quầy hoặc không chọn nghề còn lại vẫn đi được đến vùng mới. Nếu chuyển bản lưu P0 sang P1, khôi phục dấu từ lịch sử thu và bắt đã lưu. Nếu không có lịch sử, cho tích dấu từ lúc đó. Không xóa vườn.

### 1.2. Các khoản đầu tư độc lập

| Mốc | Điều kiện | Giá | Giá trị và giới hạn |
|---|---|---:|---|
| Bình tưới | Biết việc vườn | 80 | Tưới một hàng tối đa 3 ô. Không xóa úng hoặc rét, không tăng sản lượng trần. |
| Chuồng và một gà con | Biết việc vườn | 160 | Dùng rau dư để nhận trứng hoặc phân cho ô thường. Tối đa một con. |
| Ao ươm cạnh nhà | Biết con nước | 112 | Chọn giữ một cá để nuôi thay vì bán ngay. Chỉ một chỗ nuôi. |
| Cầu Lau | Một trong hai mốc nghề và một đường sửa cầu bên dưới | 540 trước khi tính vật liệu góp | Thêm ba ô Bãi Phù Sa, thay đổi cách điều nước. Không đòi mua ao hay chuồng trước. |
| Lối lặn · P3 | Đã qua cầu, xem bảng an toàn ở bậc đá | 0 | Vợt dùng lại, không bán bình oxy. Mở một điểm lặn và một vật trưng bày. |

**Hai đường sửa cầu, chọn một.** Ở đầu cầu phía nhà luôn có bảng nhận việc và lối vào ải. Hạ quái bùn một lần nhận chốt chắc chắn, trả 540 xu. Hoặc góp 12 nông sản bất kỳ và 3 cá thường, được trừ 90 xu tiền vật liệu, trả 450 xu. Có thể góp từng phần, rút đủ trước khi chốt. Khi chọn đường đánh sau khi đã góp, trả lại đồ trước khi thanh toán. Không được cộng hai ưu đãi. Ở giá chuẩn, góp 12 cà rốt và 3 cá đáng giá 96 xu, tổng chi phí cơ hội 546 xu. Cho xem giá trị bán hôm nay và cảnh báo nếu lỡ chọn bí đắt. Không tự chọn đồ trong túi.

**Điều cần kiểm tra.** Đường đánh chỉ mất một trận nên có thể quá dễ so với góp 15 món. Nếu người thích làm vườn vẫn thấy bị ép đánh, thử giảm lượng góp trước khi làm quái khó hơn. Thắng trận không lặp lại chốt hoặc phí giảm. Chỉ đổi cầu một lần khi thanh toán thành công. Không đủ xu thì giữ chốt hoặc đồ đã góp.

### 1.3. Gà, cá và vật tư là các lựa chọn nhỏ

- Gà con cần 3 đơn vị lớn. Gà trưởng thành ăn **1 nông sản tự chọn** cho mỗi lứa, sau 2 đơn vị lớn có 1 trứng. Bán 14 xu hoặc đổi trứng với Dì Mận lấy 1 phần phân đã ủ. Không tự lấy đồ trong túi. Không cho ăn thì gà vẫn sống và đi lại, chỉ nghỉ đẻ. Trứng chờ thu chặn lứa kế tiếp. Bỏ ý tưởng phẩm chất nhiều cấp và nguyên liệu phân rơi riêng để giảm công việc.
- Ao nhận 1 cá thường đã câu. Sau 2 đơn vị lớn, thu 1 cá lớn cùng loài bán 16 xu hoặc ghi kỷ niệm ở bến trước khi bán. Có thể thu cá về sớm dưới dạng cá thường, mất tiến độ, không nhân đôi cá. Cá lớn không thả lại để nhân giá và không tính thêm một loài. Dùng một biểu tượng kích thước trong giao diện, không vẽ thêm bốn bộ hoạt ảnh.
- Cả hai dùng cùng đồng hồ với cây. Tắt game 8 giờ có thể hoàn tất một lứa đã bắt đầu. Khi đủ điều kiện thu thì dừng, không tự bắt đầu lứa mới. Không mua thức ăn bằng tiền thật, không chết đói, không thưởng xu cho việc ngủ với chuồng hoặc ao trống.
- Một phần phân bón cho 1 ô khi gieo, cùng giới hạn +1 với phù sa. Nếu ô đã được bồi, nút bón bị mờ và có lý do. Ví dụ ở giá chuẩn, bán trứng được 14 xu. Đổi trứng lấy phân bón bí có thể thêm 22 xu, bón cà rốt chỉ thêm 6 xu. Vì vậy chuồng, cống và vụ sau có liên hệ trực tiếp.
- **Sửa sai sau lần tính đầu.** Cá lớn chỉ thêm 8 xu so với bán ngay. Ao ở giá 240 xu cần 30 lượt, tương đương 60 đơn vị lớn mới hoàn vốn. Mức **112 xu** cần 14 lượt, tương đương 28 đơn vị lớn nếu thay cá đều. Chọn mức này để thử P2. Nếu người chơi nuôi để ngắm, tôn trọng việc họ giữ cá lâu, không ép thu. Gà dùng cà rốt giá chuẩn cũng lãi 8 xu mỗi lứa trứng, cần 20 lứa sau khi trưởng thành để bù 160 xu. Gà đắt hơn vì có thể đổi trứng lấy phân cho vụ bí.

## 2. Tiền còn tác dụng gì sau khi đã mua hết?

**Phản biện.** Ngủ được tự do khiến một ngày chơi có thể dài 90 giây hoặc 12 phút. Ép giá dựa vào số ngày dẫn tới lệch thu nhập theo sức người. Dùng cùng lúc ba thước đo là xu mỗi phút chủ động, vốn phải bỏ ra trước và số ngày chờ.

### 2.1. Thu nhập và những khoản chi tự nguyện

- Giữ bảng hạt, giá rau và sản lượng trong [kế hoạch chính](PLAN.md). Nông sản dao động ±15% theo ngày, làm tròn gần nhất. Cá thường **8 xu cố định**, cá nuôi 16, trứng 14. Chỉ hai lượt bắt thành công ở ruộng đang giữ nước được cộng riêng 5 xu/lượt cho cả thế giới. Không tăng giá cá vì để qua đêm.
- Ở 20 giây cho một cá, 2 xu cũ chỉ cho 6 xu/phút, 8 xu cho 24 xu/phút. Sáu ô cà rốt đúng mùa lãi 60 xu sau 90 giây thao tác tương đương 40 xu/phút. Ở 10, 20 và 30 giây mỗi cá, mức mới lần lượt là 48, 24 và 16 xu/phút. Nếu cá chậm thường xuyên vượt 30 giây thì giảm thời gian chờ hoặc thêm hỗ trợ trước khi tăng giá. Không dùng thời gian chờ làm hình phạt.
- Khi mua nâng cấp, luôn hiện số dư và số hạt rẻ nhất còn mua được. Cảnh báo mềm khi còn dưới 48 xu, giá sáu hạt cà rốt. Người chơi vẫn được mua. Khi về 0, cần tre và mồi cơ bản miễn phí, chỉ cần bán một cá để gieo lại.
- **Dịch vụ theo vụ, chỉ thử sau khi có quầy.** Gieo ba ô trống cùng luống, cùng loại, trả tiền hạt như thường và tùy chọn thêm 12 xu để Dì Mận lo tưới, phủ rơm đến lúc chín. Nhận thủ công, ngập vẫn theo cống, không tự gieo lại. Chỉ cần đánh dấu trên cây của vụ đó. Trồng ba cà rốt đúng mùa lãi 30 còn 18 xu, trái mùa lãi 12 còn 0 ở giá chuẩn. Xem trước khoảng lãi, hủy được trước khi trả. Không cho thuê trên ô bèo, ô ngập hay ô đã gieo. Nếu người thử không thích thuê, giữ bình tưới ba ô và bỏ dịch vụ.
- **Một lựa chọn để lưu kỷ niệm, sau khi có biển tên bến.** Mỗi mùa có thể trả 120 xu để treo một tấm bảng kỷ niệm của mùa đó ở bến. Chọn tên, một hình đã khám phá và màu mùa. Dùng lại dữ liệu nhật ký và một khung gỗ. Chỉ tốn tiền khi xác nhận tạo bản mới. Xem lại, đổi bảng đang treo và sửa tên miễn phí. Không tăng chỉ số, không mất nhật ký miễn phí. Chỉ thử khi có người muốn trưng bày.
- Dành cho người chủ yếu câu cá, thử **mồi nhắm loài 4 xu/lần thành công** sau khi có quầy. Cộng 2 trọng số của loài đã gặp, cùng hiệu lực với mồi hiếm nhặt được, không cộng chồng. Thả bèo đảm bảo đúng loài nên không tiêu mồi. Mồi cơ bản luôn sẵn. Người chơi đang trả tối đa nửa giá cá để giảm thời gian tìm loài cụ thể, không mua kết quả chắc chắn.

### 2.2. Đổi yêu cầu góp bến để hai nghề đều có lý

| Công trình | Rau ở giá chuẩn | Cá ở giá 8 | Chênh giữa hai đường |
|---|---:|---:|---:|
| Quầy | 6 cà rốt + 2 bắp cải = 58 | 4 rô + 2 diếc = 48 | 10 xu |
| Mái che | 2 ngô + 1 bí = 46 | 3 lóc + 3 chép = 48 | 2 xu |
| Biển tên | 2 mỗi loại rau = 102 | 3 mỗi loài cá = 96 | 6 xu |

Trước đây chỉ riêng mái che mất 114 xu rau so với 12 xu cá ở giá cũ. Bảng mới cân giá bán, chưa cân độ khó tìm đúng cá. Đo cả thời gian ghé sạp, số lần câu sai loài, số lần ngủ và số ngày chờ. Giữ quyền rút đồ khi chưa xong. Đồ đã góp không thể đồng thời dùng nuôi gà, sửa cầu hay bán.

### 2.3. Kiểm tra một năm bằng tính toán

Kịch bản áp dụng bộ tính năng P2, ngày 1 bắt đầu 40 xu. Một ô có 3 cà rốt chín và hai ô bắp cải đủ chăm sẽ cho 4 bắp cải vào sáng ngày 3. Mọi lượt đều bán số hàng có sẵn. Người làm vườn dùng trước 2 hạt cà rốt tặng sẵn. Bỏ qua quà giao hàng. Mỗi sáng thu và bán hết, câu số cá định trước, gieo lại mọi ô trống, sau đó xét mua. Chọn cây đúng mùa nếu còn đủ số đêm trong mùa để lớn, nếu thiếu thì gieo cà rốt. Vụ gieo ngày cuối mùa tính giá bán khi thu ở mùa sau. Đất luôn được chăm đủ, mưa đều xả. Không dùng giờ offline, phân, bèo, mồi, thưởng, dịch vụ hoặc thu nhập ao và chuồng. Không góp bến. Giữ 48 xu sau từng khoản mua nếu có thể. Đây là thói quen của người giả định, không phải yêu cầu của game.

Xét mua theo thứ tự bình, ao, gà, cầu. Bỏ qua món chưa đủ tiền hoặc chưa mở. Người chỉ làm vườn không mua ao, người chỉ câu không mua bình hay gà. Giả định người câu đã có hai loài từ ngày 2. Tính hai cây ban đầu vào mốc vườn ngày 3. Chọn đường hạ quái, không quy tiền từ đồ rơi. Dùng thêm ba ô từ sáng hôm sau nếu trồng cây. Số dư tính sau khi mua hạt ngày 28, chưa bán cây đang lớn.

| Lối chơi | Bình / ao / gà / cầu, theo ngày | Xu cuối Xuân | Cuối Hạ | Cuối Thu | Cuối Đông |
|---|---|---:|---:|---:|---:|
| Chỉ trồng, không câu | 3 / — / 6 / 18 | 150 | 570 | 486 | 1.362 |
| Vừa trồng vừa câu 3 con/ngày | 3 / 4 / 6 / 13 | 206 | 230 | 1.340 | 2.174 |
| Câu 12 con/ngày, không gieo thêm | — / 2 / — / 7 | 122 | 794 | 1.466 | 2.138 |

Các số ngày trong cột đầu tư là ngày thanh toán. Người chơi kết hợp trả tiền sửa cầu ngày 13, qua cầu từ sáng ngày 14. Với ao giá 240 xu trong lần tính đầu, họ trả tiền sửa cầu ngày 14 và còn 2.016 xu cuối năm. Đổi giá ao giúp qua cầu sớm một ngày, thêm một lượt gieo bên bãi mới.

**Đối chiếu dòng tiền kịch bản kết hợp**

| Mùa | Đầu mùa | Bán rau | Bán cá | Hạt | Mua một lần | Cuối mùa |
|---|---:|---:|---:|---:|---:|---:|
| Xuân | 40 | 638 | 168 | 288 | 352 | 206 |
| Hạ | 206 | 756 | 168 | 360 | 540 | 230 |
| Thu | 230 | 1.446 | 168 | 504 | 0 | 1.340 |
| Đông | 1.340 | 1.116 | 168 | 450 | 0 | 2.174 |

**Thử biên.** Giữ mọi giá rau ở đáy hoặc đỉnh ±15% trong cả năm để thử sức chịu đựng. Kịch bản kết hợp sửa cầu ngày 18 hoặc 11, còn 1.341 hoặc 2.929 xu. Đây là hai tình huống cực đoan, không phải dự báo xác suất. Thời lượng ba lối chơi khác nhau. 12 cá mỗi ngày ở 20 giây/con đã chiếm 4 phút, chưa kể đi lại.

**Năm hai.** Giữ giá chuẩn và cách chơi kết hợp, mô hình tăng từ 2.174 lên 5.912 xu trước chi tùy chọn. Trong kịch bản này có 18 lượt gieo trên từng ô năm hai (7 + 4 + 3 + 4 lượt theo mùa). Nếu đã mở đủ dịch vụ và thuê hết 3 luống đồng bộ, chi 18 × 3 × 12 = 648 xu. Thêm 4 bảng kỷ niệm hết 480 xu, dùng mồi mua cho cả 84 cá hết 336 xu. Còn dư 4.448 xu cuối năm, vẫn tăng 2.274 xu. Phép trừ giả sử đã hoàn tất bến từ trước và không tính vật liệu góp bến. Mục tiêu của game cá nhân là cho phép người chơi dư tiền và tự chọn dự án có ý nghĩa. Không áp thuế, phí duy trì hoặc xóa tiền khi đổi năm. Nếu người đã dư tiền không còn muốn quay lại bến thì viết lại mục tiêu ở bến, không tăng giá vô hạn.

### 2.4. Các ranh giới cần giữ

Một giao dịch cập nhật vật phẩm, tiền và tiến độ cùng một lần lưu. Thử tải sau khi trả chốt, đổi phương án góp, thu trứng, thu cá hoặc bấm mua hai lần. Mua hạt rồi bán ngược, tự nhân cá, nhận lặp quà, bán vật đã góp và đặt dịch vụ âm tiền đều bị chặn. Một kỷ niệm chỉ tham chiếu loại vật đã gặp, không giữ bản sao có thể bán. Thay đổi giá mỗi lần thử chỉ một nhóm để biết điều gì khiến hành vi đổi.
