# Nông Trại Chill · Tự phản biện và thử trên giấy

[Đọc luật v0.3](PLAN.md) · Các phép tính bên dưới so sánh phương án thiết kế. Chưa có game chạy và chưa có dữ liệu chơi thật. Không cần mua công cụ đo hoặc gửi dữ liệu đi đâu.

## Kiểm tra bản 0.3 trước khi mở rộng

Các phần 1 và 2 bên dưới giữ lại phép thử v0.1–0.2 để so sánh. **Giá hiện dùng để thử là 8 xu/cá thường.** Vẫn không có suất chợ. Có 24 cá thì bán ngay hoặc chia 6 ngày đều thu 192 xu. Bảng cống giữ nguyên vì chỉ tính phần chênh giữa hai nơi bắt. [Dòng tiền, giả định và thay đổi giá](TIEN-TRINH-VA-KINH-TE.md) · [Bản đồ và chuẩn hình](THE-GIOI-VA-MY-THUAT.md)

| Điều muốn bác bỏ | Cách kiểm tra ở bản chơi được | Quyết định nếu thất bại |
|---|---|---|
| Mốc nghề bắt người chơi làm nghề khác | Thử từ bản lưu trắng, lần lượt chỉ câu, chỉ trồng và kết hợp. Không mua ao hoặc bình. Đi qua Cầu Lau sau khi đạt một mốc và trả phí. Thử riêng một lượt không đánh. | Bỏ điều kiện phụ gây khóa. Kiểm tra không cần quầy để ra bãi hoặc phải qua cầu mới nhận việc sửa cầu. |
| Đổi giá cá sẽ khiến ai cũng bỏ ruộng | Cùng vốn, tách lượt 12 phút và lượt 7 ngày. Đo cả đi, chờ, bán và ngủ. So với giá 2 cũ, không cộng thu nhập từ cây tặng. | Nếu một nghề luôn hơn gấp đôi và người chơi bỏ nghề thích, điều chỉnh một biến rồi thử lại. |
| Nâng cấp chỉ làm tăng việc vặt | So cùng tuyến lúc có 6 và 9 ô, có và không dùng dịch vụ. Đo thời gian làm việc thường lệ. | Nếu quá 90 giây mỗi ngày ngay cả với bình 3 ô, rút ngắn đường và gộp thao tác miễn phí trước khi thử dịch vụ. |
| Bãi mới luôn được đem ngâm nước | So ba trạng thái trên sơ đồ, thử bãi đông đầy bí, bãi đông trống, cả hai bãi đều có cây. Bấm lại ở cống và đổi điểm câu sau lần thưởng thứ hai. | Phải có ít nhất hai quyết định khác nhau có lý do. Không vượt 10 xu thưởng mỗi ngày hoặc lấy phù sa khi dẫn đông. |
| Mở cầu, đổi đồ hoặc lưu giữa chừng nhân vật phẩm | Góp dở rồi đổi lối, nhận chốt lần hai, chuyển ngày ngay khi sửa, thoát sau khi cống khóa, tải lại giữa lứa trứng hoặc cá. | Tiền, chốt, số đồ, cây và trạng thái cầu khớp một giao dịch. Có sai lệch thì dừng thêm nội dung. |
| Tắt game làm hụt mùa hay mất phần thưởng | Nghỉ 9 giờ khi đang sửa cầu. Cây và cá lớn tối đa 2 đơn vị, cầu chưa thông cho tới sáng kế tiếp. Nghỉ 48 giờ ở ngày 7 vẫn giữ lịch, giá và lứa đang chờ. | Không chuyển lịch, tự bán hay bắt đầu lứa khác. Kiểm tra lại mốc thời gian đã xử lý. |
| Hình ảnh chỉ đẹp khi nhìn to | Dùng cảnh mẫu tại 720p và 1080p. Tắt tiếng, xem thang xám, thử phân biệt cả hai bãi và đọc chữ có dấu. | Sửa nét, kích thước, vị trí hoặc dấu trạng thái trước khi tải thêm gói. |

Dừng P1b nếu không ai thay đổi cách chơi sau khi thử quầy. Chỉ thử tính năng tiêu xu thứ hai khi người chơi đã dùng tính năng thứ nhất và còn nhu cầu. Không dùng tổng tiền đã tiêu để thay thế câu hỏi “Lần sau muốn quay lại làm gì?”.

## 1. Những điểm v0.1 đã đánh giá sai

| Giả định ban đầu | Vấn đề khi chơi lâu | Sửa ở v0.2 |
|---|---|---|
| Thời tiết khiến mỗi ngày đều đáng cân nhắc | Cống là điểm riêng nhưng chỉ có 5 ngày mưa trong 28 ngày, mùa Đông không có ngày nào. Hạn chỉ bắt tưới, rét chỉ bắt phủ rơm. | Tạo hệ quả sau mưa bằng phù sa. Thử cho một ô bờ mương đổi công dụng vào 23 ngày còn lại. Chưa cần thêm dạng thời tiết. |
| Bốn cây tạo nhiều chiến lược | Lãi mỗi ô mỗi lần lớn khi đúng mùa là 10, 10, 14 và 9,5 xu. Cây trái mùa tốt nhất chỉ khoảng 6,67 xu. Chọn theo lịch luôn thắng nếu chăm đủ, bán giá chuẩn, chỉ nhìn lãi trung bình dài hạn. | Đo thêm số ngày tới mưa, thời điểm cần tiền, cây chịu hạn hoặc rét, nhu cầu bến và lợi ích của ô bỏ trống. |
| Bốn suất cá đắt mỗi ngày khuyến khích đa dạng | Có thể tích cá rồi ngủ liên tục để bán dần. | Bỏ suất, dùng giá 2 xu cố định cho cá thường. Thưởng đến từ việc chọn điểm câu trong lúc ngập. |
| Xả luôn tốt khi có cây, giữ luôn tốt khi bãi trống | Chưa tính phần lãi của lượt gieo bị bỏ lỡ, giá trị phù sa cho vụ tới và khả năng người chơi không muốn câu. | Bảng cống thể hiện số cây mất, ô bị khóa, số lượt câu còn lại và phần phù sa sẽ có. Không tự chọn thay người chơi. |
| Người chơi nên mua mọi nâng cấp để luôn có mục tiêu | Ba mốc giá chỉ tốn 560 xu. Với 60 xu lãi mỗi vụ, khoảng 10 vụ tương đương đã đủ về mặt tiền. Đó chưa phải số ngày mở khóa thực tế. | Bến thay đổi hình dạng, người chơi chọn cách đóng góp, cách trưng bày và lúc muốn kết thúc. |
| Nhiều việc hằng ngày đồng nghĩa có chiều sâu | Tưới, cho ăn, thu trứng, thu cá và chạy chợ dễ biến thành chuỗi việc giống nhau. | Khi thêm gà và ao, nếu chăm thường lệ quá 90 giây trong ngày dài 12 phút, gộp thao tác theo luống hoặc chuồng trước khi mở thêm đất. |
| Một người làm có thể kiểm thử hết các kết hợp | Hai đồng hồ, đất, cống, giá và lưu giữa chừng tạo nhiều tình huống hơn số lượng asset gợi ra. | Giữ hai ngày P0. Chỉ thêm từng quy tắc khi qua được các ca bên dưới. |

## 2. Ba phép thử định lượng

### Có còn lời nếu chỉ ngủ để bán cá?

Giả sử đã có 24 cá thường, giá cũ ở suất cao là 8 xu. Không câu thêm, không có thưởng ruộng, không quy đổi thời gian thao tác.

| Cách bán | v0.1 | v0.2 |
|---|---:|---:|
| Bán hết trong một ngày | 4 × 8 + 20 × 1 = 52 xu | 24 × 2 = 48 xu |
| Mỗi ngày bán 4 con trong 6 ngày | 24 × 8 = 192 xu | 24 × 2 = 48 xu |

V0.2 loại bỏ chênh lệch 140 xu do chia lượt bán. Vẫn còn lý do ngủ để đổi giá rau, đón mùa hoặc thúc cây lớn. Ngủ để chơi theo nhịp riêng là hợp lệ. Dấu hiệu cần sửa là người chơi liên tục bỏ qua hoạt động họ thích vì cách đó kém hiệu quả quá xa.

### Một cơn mưa có thực sự đổi quyết định?

Lấy tiền thưởng thêm khi bắt cá ruộng cộng giá trị sản phẩm bồi thêm, trừ tiền rau mất và lãi của vụ ngắn bị lỡ. Đây là **chênh lệch của giữ so với xả**. So cùng số cá bắt được ở cầu, cùng kế hoạch gieo từ sáng mai, đủ vốn, giá chuẩn. Không tính giá trị sưu tầm. Cột lãi bỏ lỡ giả định có thể trồng cà rốt đúng mùa và thu vào sáng mai. Nếu không định trồng thì ghi 0.

| Tình huống | Thưởng câu | Bồi thêm | Mất rau | Lỡ gieo | Chênh lệch | Có lợi về xu |
|---|---:|---:|---:|---:|---:|---|
| P0, hai ô bắp cải, bắt hai cá | 10 | 0 | 22 | 0 | −12 | Xả |
| P1, cùng vườn, mai trồng cà rốt | 10 | 6 | 22 | 0 | −6 | Xả |
| P1, cùng vườn, mai trồng bí | 10 | 22 | 22 | 0 | +10 | Giữ |
| Như trên nhưng hôm nay muốn gieo ô trống | 10 | 22 | 22 | 10 | 0 | Tùy mục tiêu |
| Bãi trống, định gieo đủ ba ô cà rốt hôm nay | 10 | 6 | 0 | 30 | −14 | Xả |
| Bãi trống, chưa định gieo hôm nay | 10 | 6 | 0 | 0 | +16 | Giữ |
| Hai ô bắp cải, mai trồng bí, không muốn câu | 0 | 22 | 22 | 0 | 0 | Tùy mục tiêu |

Nếu một phần phù sa thừa hoặc chỉ thay cho phân bón sẵn có thì giá trị tăng thêm có thể bằng 0. Nếu người chơi luôn gieo bí đầu tiên sau khi giữ nước, thử đổi quy tắc bồi đất sang bảo vệ một lần thiếu nước và kiểm tra lại. Chưa đưa cả hai hiệu ứng vào cùng lúc.

### Một ngày game và một phút chơi là hai thước đo khác nhau

Giả sử 20 giây bắt thành công một cá, đứng câu 12 phút sẽ có 36 cá, bán 72 xu. Sáu ô cà rốt đúng mùa cho lãi 60 xu mỗi vụ. Nếu thu, bán, gieo, tưới và ngủ chỉ mất 90 giây, người chơi có thể làm 8 vụ trong 12 phút, tương đương 480 xu trước các biến động mùa và thời tiết. Con số 480 là phép ngoại suy ở điều kiện cố định, không thể coi cả 8 vụ đều thuộc mùa Xuân dài 7 ngày. Hãy đo trọn một mùa với giá thực tế.

Mô hình vẫn có nguy cơ thiên về trồng trọt khi tính theo phút. Cần đánh giá cả giá trị thư giãn, số thao tác và mục tiêu sưu tầm. Nếu trồng trọt thắng áp đảo, đầu tiên thử cho cá giá trị cao hơn theo độ khó bắt, giữ cùng giá khi bán vào các ngày khác nhau. Không khóa nút ngủ hay buộc chờ thời gian thật.

## 3. Cách thử khi có bản chơi được

### P0 · Chơi lại một ngày mưa

1. Chơi tự do 15 phút, không đọc tài liệu. Đo từ lúc điều khiển được nhân vật đến lần bán đầu. Dừng để sửa nếu quá 3 phút vì không biết đi đâu hoặc bấm gì.
2. Thử cùng ngày mưa với bãi trống và bãi đầy. Trước khi xác nhận cống, tự nói sẽ được gì và mất gì. Đối chiếu với kết quả thật. Nếu phải đọc công thức mới hiểu, sửa dự báo ngay tại cống.
3. Thử thoát trước khi chốt cống, sau khi giữ nước, sau con cá thưởng đầu tiên và sau khi bán. Giả lập 0, 4 và 9 giờ vắng. Chỉ cây đủ tuổi được chín. Ngày và giá giữ nguyên, số lượt còn lại không tăng. Chưa chốt và chưa phát sinh tăng trưởng thì vẫn được chọn cống.
4. Chơi thử một lần chỉ 3 phút, lưu rồi quay lại. Nếu phải nhớ một danh sách việc dang dở, ưu tiên bảng tóm tắt một dòng trước khi thêm nhiệm vụ.

### P1 · Ba người chơi giả định, cùng bản lưu xuất phát

| Lượt | Cách chơi | Cần quan sát |
|---|---|---|
| Người tối ưu | 12 phút, gieo cây có lãi cao nhất, ngủ ngay, thử tích hàng | Lãi ròng, số ngày bỏ qua, số lần đổi chiến thuật vì dự báo. |
| Người thích câu | 12 phút, chỉ câu và bán. Chơi lại khi có ô bèo | Có muốn nhắm đúng loài không? Nếu luôn thả bèo rồi ngủ, bỏ hoặc sửa ô bèo. |
| Người chỉ chơi cuối tuần | Chơi 3 phút, giả lập nghỉ 48 giờ, quay lại 3 phút | Có hiểu cây đã lớn bao nhiêu và còn nguyên mùa không? Có làm được một việc trọn vẹn không? |

Tính lãi tiền mặt bằng tiền cuối trừ tiền đầu, ghi riêng hạt, hàng tồn, đồ đã góp và nâng cấp. So hai lượt kiếm tiền với cùng vốn và cùng quy tắc bán hết hàng cuối lượt. Trừ ảnh hưởng từ quà hướng dẫn một lần. Nếu một cách cho hơn gấp đôi mà người chơi thấy phải bỏ lối chơi yêu thích thì chỉnh một tham số rồi đo lại.

### Sau năm đầu · Kiểm tra có đáng làm tiếp

- Dùng bản lưu đã mua hết dụng cụ. Cho chơi thêm 10 phút không hiện nhắc nhiệm vụ. Ghi lại việc người chơi tự chọn và lý do. Nếu chỉ ngủ tìm ngày mới, đừng vội thêm gà, lặn hay quái. Xem lại những lựa chọn còn có giá trị khi tiền đã dư.
- So một lượt có quầy và một lượt không có quầy, giữ cùng giá và lịch. Nếu người chơi chỉ bấm nộp đồ thừa, quầy là đồ trang trí. Khi đó giữ một quầy và bỏ hai công trình còn lại. Nếu họ chủ động đổi cây hoặc lịch câu, mới mở rộng.
- Thử để mùa Đông diễn ra hoàn toàn không có mưa. Nếu không có quyết định thú vị, thử cho một ngày rét có nước tan để dùng lại cống. Đổi lịch rồi đếm lại số ngày, không thêm mùa hay hiệu ứng đồ họa mới.

**Mẫu ghi sau mỗi lượt** — Bản thử / số phút thực / số ngày game / lãi ròng / món còn giữ / quyết định đã đổi và lý do / việc thấy lặp nhất / điều muốn thử lần tới. Có thể ghi vào tệp văn bản cục bộ. Nếu tự thử một mình, đánh dấu rõ đó là đánh giá của người thiết kế.
