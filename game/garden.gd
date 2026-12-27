extends RefCounted
## Tọa độ ô cũng là định danh của đích trong bản đồ bờ nhà.
const HOME := Vector2i(8, 7)
const MARKET := Vector2i(7, 12)
const GATE := Vector2i(31, 13)
const FISHING := Vector2i(10, 19)
const COTTAGE := Rect2i(5, 3, 7, 5)
const STALL := Rect2i(5, 10, 5, 3)
const WOODS := Rect2i(25, 3, 5, 4)
const PIER := Rect2i(10, 18, 2, 2)
const DOCK := Rect2i(26, 18, 3, 2)
const FENCES := [Rect2i(15, 6, 10, 1), Rect2i(15, 16, 10, 1)]
const BEDS := [Vector2i(16,8), Vector2i(21,8), Vector2i(16,13), Vector2i(21,13)]

var plots: Dictionary[Vector2i, Plot] = {}
var targets: Dictionary[Vector2i, String] = {
	HOME: "Cửa nhà", MARKET: "Sạp Dì Mận", GATE: "Cống điều tiết", FISHING: "Cầu tre"
}

func _init() -> void:
	for origin: Vector2i in BEDS:
		for row in 2:
			for col in 3:
				var p := origin + Vector2i(col, row)
				var plot := Plot.new(p.y >= 13)
				plots[p] = plot
				targets[p] = "Bãi thấp" if plot.lowland else "Bờ cao"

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

func can_walk(p: Vector2i) -> bool:
	if targets.has(p) or COTTAGE.has_point(p) or STALL.has_point(p) or WOODS.has_point(p):
		return false
	for fence: Rect2i in FENCES:
		if fence.has_point(p):
			return false
	return Rect2i(5, 3, 27, 15).has_point(p) or PIER.has_point(p)

func detail(p: Vector2i) -> String:
	match p:
		HOME: return "Sân nhà  ·  Lịch và nghỉ ngơi"
		MARKET: return "Quầy rau, cá và hạt giống"
		GATE: return "Cống điều tiết nước cho 12 ô bãi thấp"
		FISHING: return "Điểm câu cá ở cuối cầu tre"
	if not plots.has(p):
		return ""
	var plot := plots[p]
	match plot.crop:
		&"carrot":
			return "Cà rốt  ·  Đã chín  ·  %d củ" % plot.locked_yield
		&"cabbage":
			if plot.locked_yield > 0:
				return "Bắp cải  ·  Đã chín  ·  %d bắp" % plot.locked_yield
			var water := "Đủ ẩm" if plot.watered else "Chưa tưới"
			return "Bắp cải  ·  %s  ·  %d/2" % [water, plot.progress]
	return "Đất trống  ·  Đã xới" if plot.tilled else "Đất trống  ·  Chưa xới"

class Plot:
	var lowland: bool
	var tilled := false
	var crop := &""
	var progress := 0
	var watered := false
	var locked_yield := 0

	func _init(is_lowland: bool) -> void:
		lowland = is_lowland

	func clear_crop() -> void:
		crop = &""
		progress = 0
		watered = false
		locked_yield = 0
