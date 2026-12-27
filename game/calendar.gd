extends RefCounted
## Ngày tuyệt đối tăng liên tục. Chỉ đổi về ngày trong tháng để hiển thị.
const SEASONS := ["Xuân", "Hạ", "Thu", "Đông"]
const DAYS_PER_SEASON := 7
const DAYS_PER_MONTH := DAYS_PER_SEASON * 4

static func day_of_month(day: int) -> int:
	return (day - 1) % DAYS_PER_MONTH + 1

static func month(day: int) -> int:
	@warning_ignore("integer_division")
	return (day - 1) / DAYS_PER_MONTH + 1

static func season(day: int) -> String:
	@warning_ignore("integer_division")
	return SEASONS[(day_of_month(day) - 1) / DAYS_PER_SEASON]

## Lịch thử trước khi có dự báo nhiều ngày ở P1a-04.
static func rains_on(day: int) -> bool:
	return day == 2
