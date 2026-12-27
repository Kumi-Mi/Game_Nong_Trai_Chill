extends RefCounted
## Dữ liệu của một lượt chơi. Bên gọi cấp mốc UTC và nguồn số ngẫu nhiên.
const Garden := preload("res://garden.gd")
const TOOLS := ["Cuốc", "Bình tưới", "Cần tre"]
const BUY := {&"carrot_seed": 8, &"cabbage_seed": 14}
const SEEDS := {&"carrot_seed": &"carrot", &"cabbage_seed": &"cabbage"}
const SELL := {&"carrot": 6, &"cabbage": 11, &"perch": 8, &"crucian": 8}
const MAX_INT := 9223372036854775807

var garden := Garden.new()
var coins := 40
var items: Dictionary[StringName, int] = {&"carrot_seed": 2}
var day := 1
var minute_of_day := 6 * 60
var season := "Xuân"
var weather := "Trời êm"
var gate := &""
var bonus_fish := 0
var offline_seconds_used := 0
var last_utc: int
var random_int: Callable

func _init(start_utc: int, roll: Callable) -> void:
	last_utc = start_utc
	random_int = roll

func till(cell: Vector2i) -> bool:
	if not garden.plots.has(cell):
		return false
	var plot := garden.plots[cell]
	if plot.tilled or plot.crop != &"":
		return false
	plot.tilled = true
	return true

func sow(cell: Vector2i, seed: StringName) -> bool:
	if not garden.plots.has(cell) or not SEEDS.has(seed) or items.get(seed, 0) <= 0:
		return false
	var plot := garden.plots[cell]
	if not plot.can_sow(day, gate):
		return false
	plot.clear_crop()
	plot.crop = SEEDS[seed]
	plot.watered = day == 2
	if items[seed] == 1:
		items.erase(seed)
	else:
		items[seed] -= 1
	return true

func water(cell: Vector2i) -> bool:
	if day != 1 or not garden.plots.has(cell):
		return false
	var plot := garden.plots[cell]
	if plot.crop == &"" or plot.locked_yield > 0 or plot.watered:
		return false
	plot.watered = true
	return true

func harvest(cell: Vector2i) -> int:
	if not garden.plots.has(cell):
		return 0
	var plot := garden.plots[cell]
	var amount := plot.locked_yield
	if amount <= 0 or plot.crop not in [&"carrot", &"cabbage"]:
		return 0
	var stock: int = items.get(plot.crop, 0)
	if stock > MAX_INT - amount:
		return 0
	items[plot.crop] = stock + amount
	plot.clear_crop()
	return amount

func buy(seed: StringName, amount: int) -> bool:
	if amount <= 0 or not BUY.has(seed):
		return false
	var price: int = BUY[seed]
	var stock: int = items.get(seed, 0)
	# Kiểm tra trước phép nhân để tổng tiền không tràn số nguyên.
	@warning_ignore("integer_division")
	if amount > coins / price or stock > MAX_INT - amount:
		return false
	coins -= amount * price
	items[seed] = stock + amount
	return true

func sell(item: StringName, amount: int) -> bool:
	var stock: int = items.get(item, 0)
	if amount <= 0 or amount > stock or not SELL.has(item):
		return false
	var price: int = SELL[item]
	@warning_ignore("integer_division")
	if amount > (MAX_INT - coins) / price:
		return false
	coins += amount * price
	if amount == stock:
		items.erase(item)
	else:
		items[item] = stock - amount
	return true
