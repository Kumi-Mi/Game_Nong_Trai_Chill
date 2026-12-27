extends SceneTree
## Kiểm tra luật G01 bằng dữ liệu trong bộ nhớ, không khởi tạo cảnh game.
const FarmSession := preload("res://farm_session.gd")
const Garden := preload("res://garden.gd")
const START_UTC := 1_800_000_000
const CARROT := Vector2i(16, 8)
const CABBAGES := [Vector2i(16, 13), Vector2i(17, 13)]
var failures := 0
var draws := 0

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL ", message)

func _fixed_roll(low: int, high: int) -> int:
	_check(low == 2 and high == 5, "Sai khoảng ngẫu nhiên")
	draws += 1
	return 4

func _initialize() -> void:
	var first := FarmSession.new(START_UTC, _fixed_roll)
	var other := FarmSession.new(START_UTC + 3600, _fixed_roll)
	_check(first.last_utc == START_UTC and other.last_utc == START_UTC + 3600, "UTC do bên gọi cấp")
	_check(draws == 0, "Khởi tạo không được tiêu lượt ngẫu nhiên")
	_check(first.random_int.call(2, 5) == 4 and draws == 1, "Dùng kết quả ngẫu nhiên giả lập")
	_check(first.day == 1 and first.minute_of_day == 360 and first.season == "Xuân" and first.weather == "Trời êm", "Sáng đầu tiên")
	_check(first.gate == &"" and first.offline_seconds_used == 0 and first.bonus_fish == 0, "Chưa chốt cống hoặc nhận thưởng")
	_check(first.coins == 40 and first.items.size() == 1 and first.items.get(&"carrot_seed") == 2, "Ví 40 xu, túi chỉ có 2 hạt cà rốt")
	_check(first.TOOLS == ["Cuốc", "Bình tưới", "Cần tre"], "Bộ dụng cụ")
	_check_plots(first.garden)
	first.coins = 0
	first.items.clear()
	first.garden.plots[CABBAGES[0]].watered = false
	_check(first.garden.plots[CABBAGES[1]].watered, "Hai ô cùng loại phải độc lập")
	_check(other.garden.plots[CABBAGES[0]].watered, "Không chia sẻ ô giữa hai phiên")
	_check(other.items.get(&"carrot_seed") == 2 and other.coins == 40, "Không chia sẻ túi và ví")
	print("G01 failed=", failures)
	quit(1 if failures else 0)

func _check_plots(garden: Garden) -> void:
	var unique: Dictionary[RefCounted, bool] = {}
	var low := 0
	var empty := 0
	_check(garden.plots.size() == 24, "Phải có đúng 24 tọa độ")
	for y in [8, 9, 13, 14]:
		for x in [16, 17, 18, 21, 22, 23]:
			var p := Vector2i(x, y)
			_check(garden.plots.has(p), "Thiếu ô %s" % p)
			if not garden.plots.has(p):
				continue
			var plot := garden.plots[p]
			unique[plot] = true
			low += int(plot.lowland)
			_check(plot.lowland == (y >= 13), "Cao độ %s" % p)
			_check(garden.targets[p] == ("Bãi thấp" if y >= 13 else "Bờ cao"), "Nhãn vùng %s" % p)
			_check(plot.watered == (p in CABBAGES), "Nước %s" % p)
			_check(plot.locked_yield == (3 if p == CARROT else 0), "Sản lượng khóa %s" % p)
			if p == CARROT:
				_check(plot.tilled and plot.crop == &"carrot" and plot.progress == 1, "Một cà rốt đã chín")
			elif p in CABBAGES:
				_check(plot.tilled and plot.crop == &"cabbage" and plot.progress == 0, "Bắp cải mới gieo")
			else:
				_check(not plot.tilled and plot.crop == &"" and plot.progress == 0, "Ô chưa xới %s" % p)
				empty += 1
	_check(unique.size() == 24 and low == 12 and empty == 21, "24 ô độc lập, 12 thấp, 21 trống")
	print("G01 plots=", unique.size(), " low=", low, " empty=", empty)
