extends RefCounted
## Ngày tuyệt đối tăng liên tục. Chỉ đổi về ngày trong tháng để hiển thị.
const SEASONS := ["Xuân", "Hạ", "Thu", "Đông"]
const DAYS_PER_SEASON := 7
const DAYS_PER_MONTH := DAYS_PER_SEASON * 4
const CLEAR := "Trời êm"
const DROUGHT := "Hạn"
const RAIN := "Mưa lớn"
const COLD := "Rét"
const TYPES := [CLEAR, DROUGHT, RAIN, COLD]
const COUNTS := [[4,1,2,0], [3,3,1,0], [3,1,2,1], [3,1,0,3]]
const MAX_SEED := 2147483647

static var _patterns: Dictionary = {}
var weather_seed := 0
var calm_until := 0
var _week := -1
var _days: Array = []

func configure(value: int, legacy_day := 0) -> void:
	weather_seed = value
	calm_until = legacy_day
	_week = -1

static func day_of_month(day: int) -> int:
	return (day - 1) % DAYS_PER_MONTH + 1

static func month(day: int) -> int:
	@warning_ignore("integer_division")
	return (day - 1) / DAYS_PER_MONTH + 1

static func season(day: int) -> String:
	@warning_ignore("integer_division")
	return SEASONS[(day_of_month(day) - 1) / DAYS_PER_SEASON]

func weather_on(day: int) -> String:
	if day <= 2 or weather_seed == 0 or day <= calm_until:
		return RAIN if day == 2 else CLEAR
	@warning_ignore("integer_division")
	var week := (day - 1) / DAYS_PER_SEASON
	if week != _week:
		_week = week
		var season_id := week % SEASONS.size()
		var key := -1 if week == 0 else season_id
		if not _patterns.has(key):
			var options: Array = []
			_extend(options, COUNTS[season_id].duplicate(), [], week == 0)
			_patterns[key] = options
		# Một nguồn riêng theo tuần để xem trước không tiêu lượt ngẫu nhiên câu cá.
		var rng := RandomNumberGenerator.new()
		rng.seed = weather_seed + week
		var choices: Array = _patterns[key]
		_days = choices[rng.randi_range(0, choices.size() - 1)]
	return TYPES[_days[(day - 1) % DAYS_PER_SEASON]]

## Liệt kê hữu hạn một lần cho mỗi mùa, không xáo đi xáo lại tới khi hợp lệ.
static func _extend(options: Array, left: Array, days: Array, first: bool) -> void:
	var n := days.size()
	if n == DAYS_PER_SEASON:
		options.append(days)
		return
	for kind in TYPES.size():
		if left[kind] == 0 or (first and n < 2 and kind != [0, 2][n]):
			continue
		if kind != 0:
			if n == DAYS_PER_SEASON - 1 or (n > 0 and days[-1] == kind):
				continue
			if n >= 2 and days[-1] != 0 and days[-2] != 0:
				continue
		left[kind] -= 1
		_extend(options, left, days + [kind], first)
		left[kind] += 1
