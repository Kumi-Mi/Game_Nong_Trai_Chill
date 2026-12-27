extends SceneTree
## KT01–02 trong bộ nhớ. Cá và bắp cải chín chỉ xuất hiện trong dữ liệu thử.
const FarmSession := preload("res://farm_session.gd")
const CARROT := Vector2i(16, 8)
const CABBAGE := Vector2i(16, 13)
const MAX_INT := 9223372036854775807
var failed := 0

func _initialize() -> void:
	var session := FarmSession.new(0, Callable())
	for method in [&"harvest", &"buy", &"sell"]:
		_check(session.has_method(method), "Thiếu thao tác %s" % method)
	if failed == 0:
		_first_sale(session)
		_rejections(FarmSession.new(0, Callable()))
		_other_goods(FarmSession.new(0, Callable()))
	print("MARKET failed=", failed)
	quit(1 if failed else 0)

func _check(ok: bool, message: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", message)

func _first_sale(s: RefCounted) -> void:
	var plot: RefCounted = s.garden.plots[CARROT]
	_check(s.harvest(CARROT) == 3 and s.coins == 40, "Thu đủ 3 củ, chưa tự bán")
	_check(plot.tilled and plot.crop == &"" and plot.progress == 0 and plot.locked_yield == 0, "Giữ luống xới và bỏ cây cũ")
	_check(s.harvest(CARROT) == 0 and s.items.get(&"carrot") == 3, "Thu lại không nhân đồ")
	_check(s.sell(&"carrot", 3) and s.coins == 58, "Bán 3 củ được 18 xu")
	_check(s.buy(&"cabbage_seed", 1) and s.coins == 44, "Mua một hạt bắp cải")
	_check(s.items == {&"carrot_seed": 2, &"cabbage_seed": 1}, "KT01 đúng túi sau mua")

func _rejections(s: RefCounted) -> void:
	s.items[&"carrot"] = 1
	var before: Dictionary = s.items.duplicate()
	_check(s.harvest(Vector2i.ZERO) == 0 and s.harvest(Vector2i(17, 8)) == 0, "Ngoài vườn hoặc đất trống")
	_check(s.harvest(CABBAGE) == 0 and s.garden.plots[CABBAGE].watered, "Cây non vẫn còn nước")
	_check(not s.sell(&"carrot", 2) and not s.buy(&"cabbage_seed", 3), "Thiếu hàng hoặc xu")
	_check(not s.sell(&"carrot_seed", 1) and not s.buy(&"carrot", 1), "Không đảo chiều giao dịch")
	_check(not s.sell(&"hoe", 1) and not s.buy(&"unknown", 1), "Chỉ nhận hàng trong bảng giá")
	for n: int in [0, -1, MAX_INT]:
		_check(not s.buy(&"carrot_seed", n) and not s.sell(&"carrot", n), "Số lượng không hợp lệ")
	_check(s.coins == 40 and s.items == before, "Từ chối giữ nguyên ví và túi")
	s.coins = MAX_INT
	s.items[&"carrot"] = MAX_INT
	s.items[&"carrot_seed"] = MAX_INT
	_check(not s.sell(&"carrot", 1) and not s.buy(&"carrot_seed", 1), "Không tràn ví hoặc túi")
	_check(s.harvest(CARROT) == 0 and s.garden.plots[CARROT].locked_yield == 3, "Túi tràn không mất cây")

func _other_goods(s: RefCounted) -> void:
	var plot: RefCounted = s.garden.plots[CABBAGE]
	plot.progress = 2
	plot.locked_yield = 1
	s.items[&"cabbage"] = 1
	_check(s.harvest(CABBAGE) == 1 and s.items[&"cabbage"] == 2, "Cộng dồn theo sản lượng đã khóa")
	_check(plot.lowland and plot.tilled and not plot.watered, "Giữ cao độ, bỏ nước cây cũ")
	_check(s.sell(&"cabbage", 1) and s.coins == 51 and s.items[&"cabbage"] == 1, "Bán lẻ bắp cải")
	for fish: StringName in [&"perch", &"crucian"]:
		s.coins = 0
		s.items.clear()
		s.items[fish] = 1
		_check(not s.sell(fish, 2) and s.coins == 0 and s.items[fish] == 1, "Từ chối bán thiếu cá")
		_check(s.sell(fish, 1) and s.coins == 8 and s.items.is_empty(), "Bán một cá được 8 xu")
		_check(s.buy(&"carrot_seed", 1) and s.coins == 0 and s.items.get(&"carrot_seed") == 1, "Mua vừa đủ tiền")
		_check(s.bonus_fish == 0, "Bán cá không phát thưởng câu")
