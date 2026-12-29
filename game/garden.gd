extends RefCounted
const Calendar := preload("res://calendar.gd")
const Land := preload("res://land.gd")
## Tọa độ ô cũng là định danh của đích trong bản đồ bờ nhà.
const HOME := Vector2i(8, 7)
const MARKET := Vector2i(7, 12)
const GATE := Vector2i(31, 13)
const FISHING := Vector2i(10, 19)
const BANK := Vector2i(19, 13)
const COTTAGE := Rect2i(5, 3, 7, 5)
const STALL := Rect2i(5, 10, 5, 3)
const WOODS := Rect2i(25, 3, 5, 4)
const PIER := Rect2i(10, 18, 2, 2)
const DOCK := Rect2i(26, 18, 3, 2)
const FENCES := preload("res://land.gd").RAILS
const BEDS := [Vector2i(16,8), Vector2i(21,8), Vector2i(16,13), Vector2i(21,13)]
const Catalog := preload("res://catalog.gd")
const STAGES := Catalog.STAGES
const SPRING_YIELD := {&"carrot": 3, &"cabbage": 2}
const GRASS_SECONDS := 120

var calendar := Calendar.new()
var land: Land
var trees: Dictionary[Vector2i, ForestTree] = {}
var improved: Dictionary[Vector2i, bool] = {}
var removed: Dictionary[Vector2i,bool] = {}
var fences: Dictionary[Vector2i, bool] = {}
var walk_plots := false
var plots: Dictionary[Vector2i, Plot] = {}
var regrowing: Dictionary[Vector2i, int] = {}
var targets: Dictionary[Vector2i, String] = {
	HOME: "Cửa nhà", MARKET: "Sạp Dì Mận", GATE: "Cống điều tiết", FISHING: "Cầu tre"
}

func _init() -> void:
	for origin: Vector2i in BEDS:
		for row in 2:
			for col in 3:
				var p := origin + Vector2i(col, row)
				add_plot(p)

	var carrot := plots[Vector2i(16, 8)]
	carrot.tilled = true
	carrot.crop = &"carrot"
	carrot.progress = 1
	carrot.locked_yield = 3
	for x in [16, 17]:
		var cabbage := plots[Vector2i(x, 13)]
		cabbage.tilled = true
		cabbage.crop = &"cabbage"
		cabbage.watered = true

func use_land(layout: Land) -> void:
	land = layout
	start_forest()
	for p in plots:
		plots[p].lowland = land.is_low(p)
		targets[p] = "Bãi thấp" if plots[p].lowland else "Bờ cao"

func start_forest() -> void:
	trees.clear()
	if land:
		for p in land.starting_trees:
			trees[p] = ForestTree.new(ForestTree.MATURE)

func lowland_count() -> int:
	var count := 0
	for plot in plots.values():
		count += int(plot.lowland)
	return count

func add_plot(p: Vector2i) -> void:
	var low := land.is_low(p) if land else p.y >= 12
	plots[p] = Plot.new(low, calendar)
	plots[p].improved = improved.has(p)
	targets[p] = "Bãi thấp" if low else "Bờ cao"

func remove_plot(p: Vector2i) -> void:
	plots.erase(p)
	targets.erase(p)

func expire_grass(now: int) -> void:
	for p: Vector2i in regrowing.keys():
		if regrowing[p] <= now:
			regrowing.erase(p)

static func near_cell(p: Vector2i, cells: Dictionary) -> bool:
	if cells.is_empty():
		return false
	for y in range(-1, 2):
		for x in range(-1, 2):
			if cells.has(p + Vector2i(x, y)):
				return true
	return false

func has_fence(p: Vector2i) -> bool:
	return fences.has(p) or (land != null and land.original(p) and not removed.has(p))

func can_walk(p: Vector2i) -> bool:
	if trees.has(p) or fences.has(p):
		return false
	if targets.has(p) and not (walk_plots and plots.has(p)):
		return false
	if land:
		return removed.has(p) or land.can_walk(p, PIER.has_point(p))
	# Bản P0 không có lớp quy hoạch.
	if COTTAGE.has_point(p) or STALL.has_point(p) or WOODS.has_point(p):
		return false
	for fence: Rect2i in FENCES:
		if fence.has_point(p):
			return false
	return Rect2i(5, 3, 27, 15).has_point(p) or PIER.has_point(p)

const STEPS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

static func adjacent(dir: Vector2i) -> bool:
	return dir.length_squared() in [1, 2]

## Bình lớn ôm hai ô kề bên khi nhắm vào góc.
static func water_span(center: Vector2i, dir: Vector2i) -> Array[Vector2i]:
	var side := Vector2i(-dir.y, dir.x)
	if dir.length_squared() == 2:
		return [center - Vector2i(dir.x, 0), center - Vector2i(0, dir.y)]
	return [center - side, center + side]

## Chỉ xét lối đi khi đổi bố cục, không dò đường trong từng khung hình.
func keeps_access(player: Vector2i, blocked := Vector2i(-1,-1)) -> bool:
	if not can_walk(player) or player == blocked:
		return false
	var reached := {player: true}
	var pending: Array[Vector2i] = [player]
	while not pending.is_empty():
		var p := pending.pop_back() as Vector2i
		for step: Vector2i in STEPS:
			var next := p + step
			if next != blocked and not reached.has(next) and can_walk(next) and (not land or land.can_cross(p, next)):
				reached[next] = true
				pending.append(next)
	if not reached.has(HOME + Vector2i.DOWN) or not reached.has(BANK):
		return false
	for p: Vector2i in targets.keys() + trees.keys() + fences.keys():
		var accessible := false
		for step: Vector2i in STEPS:
			if reached.has(p + step):
				accessible = true
				break
		if not accessible:
			return false
	return true

## Cầu, bến và cống nằm trên lớp nước. Bỏ cả phần mép cỏ của tile bờ.
static func open_water(point: Vector2) -> bool:
	if not Rect2(0,0,640,334).has_point(point) or (point.x < 520 and point.y < 296):
		return false
	for dock in [Rect2(157,282,38,42), Rect2(412,282,56,42), Rect2(494,198,52,31)]:
		if dock.has_point(point):
			return false
	return true

static func lakeside(p: Vector2i) -> bool:
	return PIER.has_point(p) or p.x == 31 or p.y == 17

func detail(p: Vector2i, moisture: String = "") -> String:
	match p:
		HOME: return "Đến giường để xem lịch và ngủ"
		MARKET: return "Quầy rau, cá và hạt giống"
		GATE: return "Cống điều tiết nước cho %d ô bãi thấp" % lowland_count()
		FISHING: return "Điểm câu cá ở cuối cầu tre"
	if not plots.has(p):
		return ""
	var plot := plots[p]
	var suffix := "" if moisture.is_empty() else "  ·  " + moisture
	if plot.crop == &"":
		return ("Đất trống  ·  Đã xới" if plot.tilled else "Đất trống  ·  Chưa xới") + suffix
	var label: String = Catalog.NAMES[plot.crop]
	if plot.crop == &"grape":
		label += " · Lứa 2" if plot.second else " · Lứa 1"
	if plot.locked_yield > 0:
		var unit: String = Catalog.UNITS[plot.crop]
		return "%s  ·  Đã chín  ·  %d %s" % [label, plot.locked_yield, unit] + suffix
	if moisture.is_empty():
		moisture = "Đủ ẩm" if plot.watered else "Chưa tưới"
	if plot.ripe_at > 0:
		return "%s  ·  %s" % [label, moisture]
	return "%s  ·  %s  ·  %d/%d" % [label, moisture, plot.progress, plot.steps()]

class ForestTree:
	const DAY := 4 * 3600
	const MATURE := 3 * DAY
	const STUMP := 3
	const CAPACITY := 6
	var fruit := -1 # -1 là cây rừng, 0 là cây táo chưa có quả.

	func is_apple() -> bool:
		return fruit >= 0

	func dawn(season: String) -> void:
		if is_apple() and mature() and season in ["Hạ", "Thu"]:
			fruit = mini(CAPACITY, fruit + 2)
		grow(DAY)

	var age: int
	var hits: int

	func _init(seconds := 0, cuts := 0) -> void:
		age = seconds
		hits = cuts

	func mature() -> bool:
		return age == MATURE

	func grow(seconds: int) -> void:
		age = mini(MATURE, age + seconds)

	func detail() -> String:
		if fruit > 0:
			return "Táo   ·   %d/6 quả   ·   Hái bằng tay" % fruit
		if is_apple():
			if mature():
				return "Táo   ·   Ra quả mùa Hạ và Thu   ·   Bứng bằng tay"
			return "Táo non   ·   Còn %d đêm   ·   Bứng giữ tuổi" % ceili(float(MATURE - age) / DAY)
		if not mature():
			var minutes := ceili((MATURE - age) / 60.0)
			return "Cây non   ·   Còn %d giờ %02d phút nghỉ   ·   Nhổ bằng tay" % [floori(minutes / 60.0), minutes % 60]
		if hits == STUMP:
			return "Gốc cây   ·   Dọn để mở đất"
		return "Cây rừng   ·   %d/3 nhát   ·   3 gỗ và 1 hạt" % hits

class Plot:
	var calendar: Calendar
	const REST_STEP := 4 * 3600
	var lowland: bool
	var improved := false
	var tilled := false
	var crop := &""
	var sown_season := "Xuân"
	var ripe_at := 0
	var tended := false
	var progress := 0
	var watered := false
	var covered := false
	var silt := false
	var fertilized := false
	var second := false
	var locked_yield := 0
	var rest_seconds := 0
	var missed_days := 0
	var care_day := 0

	func _init(is_lowland: bool, schedule: Calendar) -> void:
		lowland = is_lowland
		calendar = schedule

	# Nước trên mặt đất còn phụ thuộc trời mưa, kể cả khi ô không có cây.
	func surface(day: int, gate: StringName) -> StringName:
		var weather := calendar.weather_on(day)
		if weather == Calendar.COLD:
			if covered or tended:
				return &"covered"
			return &"hardy" if crop == &"cabbage" and locked_yield == 0 else &"cold"
		if weather == Calendar.DROUGHT and (lowland or crop == &"corn"):
			return &"moist"
		if weather != Calendar.RAIN:
			return &"moist" if watered or tended else &"dry"
		if not lowland or gate == &"drain":
			return &"moist"
		return &"flooded" if gate == &"hold" else &"pending"

	func can_sow(day: int, gate: StringName) -> bool:
		return tilled and crop == &"" and surface(day, gate) not in [&"pending", &"flooded"]

	func needs_cover(day: int) -> bool:
		return crop != &"" and locked_yield == 0 and surface(day, &"") == &"cold"

	func needs_water(day: int, gate: StringName) -> bool:
		return crop != &"" and locked_yield == 0 and surface(day, gate) == &"dry"

	# Giả sử kết thúc hôm nay với mức chăm hiện tại và chăm đủ các ngày sau.
	func forecast(day: int, gate: StringName) -> int:
		if crop == &"" or locked_yield > 0:
			return locked_yield
		if surface(day, gate) == &"pending":
			return 0
		var misses := _misses(day, gate)
		var bonus := (int(improved) + int(fertilized)) if misses == 0 and surface(day, gate) != &"flooded" else 0
		return maxi(1, Catalog.base_yield(crop, sown_season) + int(silt) + bonus - misses)

	func _misses(day: int, gate: StringName) -> int:
		var state := surface(day,gate)
		var neglected := state in [&"dry",&"cold"] or (state == &"flooded" and crop != &"rice")
		return mini(2, missed_days + int(neglected and care_day < day))

	func steps() -> int:
		return 2 if second else STAGES[crop]

	func seconds_to_ripe() -> int:
		if ripe_at > 0 or crop == &"" or locked_yield > 0:
			return 0
		return (steps() - progress) * REST_STEP - rest_seconds

	func grow_at_rest(seconds: int, day: int, gate: StringName) -> void:
		var remaining := seconds_to_ripe()
		if remaining == 0 or seconds <= 0:
			return
		if seconds >= remaining:
			# Chỉ lần lớn cuối xét chăm và khóa sản lượng.
			finish_growth(day, gate)
			return
		rest_seconds += seconds
		@warning_ignore("integer_division")
		progress += rest_seconds / REST_STEP
		rest_seconds %= REST_STEP

	func finish_growth(day: int, gate: StringName) -> void:
		locked_yield = forecast(day, gate)
		missed_days = _misses(day, gate)
		ripe_at = 0
		tended = false
		care_day = day
		progress = steps()
		rest_seconds = 0
		watered = false
		covered = false

	func grow_for_day(day: int, gate: StringName) -> bool:
		if day <= care_day or crop == &"" or locked_yield > 0:
			return false
		if surface(day, gate) == &"pending":
			return false
		if ripe_at > 0:
			# Qua đêm chỉ nhớ lần chăm. Chỉ xét ngập ở thời điểm quả chín.
			tended = tended or watered or covered or surface(day,gate) == &"moist"
			watered = false
			covered = false
			return false
		if progress + 1 == steps():
			finish_growth(day, gate)
			return true
		missed_days = _misses(day, gate)
		care_day = day
		progress += 1
		watered = false
		covered = false
		return true

	func after_harvest(rain: bool) -> void:
		var regrow := crop == &"grape" and not second
		var season := sown_season
		clear_crop()
		if regrow:
			crop = &"grape"
			second = true
			sown_season = season
			watered = rain

	func clear_crop() -> void:
		second = false
		ripe_at = 0
		tended = false
		silt = false
		fertilized = false
		crop = &""
		sown_season = "Xuân"
		progress = 0
		watered = false
		covered = false
		locked_yield = 0
		rest_seconds = 0
		missed_days = 0
		care_day = 0
