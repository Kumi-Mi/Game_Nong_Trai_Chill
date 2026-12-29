extends RefCounted

const TITLE := "Chú Hải"
const PRICE := {"compost":10, "seeds":25, "wood":15}
const PACK := {"seeds":{&"carrot_seed":2, &"cabbage_seed":1}, "wood":{&"wood":6}}
const NAMES := {"compost":"Phân hữu cơ", "seeds":"Túi hạt giống", "wood":"Bó gỗ"}
const USE := {
	"compost":"Bón một lần cho rau mùa chưa chín.\nChăm đủ, không ngập sẽ thêm 1 sản phẩm.",
	"seeds":"Mở ngay vào túi đồ\n2 hạt cà rốt và 1 hạt bắp cải.",
	"wood":"Nhận ngay 6 gỗ để dựng hàng rào."
}
var next_day := 3
var stock := {}
var compost := 0

func active() -> bool:
	return not stock.is_empty()

static func capacity(key: String) -> int:
	return 3 if key == "compost" else 2

func dawn(day: int, garden_seed: int) -> void:
	stock.clear()
	if day < next_day:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([garden_seed, day, "trader"])
	var pool := PRICE.keys()
	for i in 2:
		var key: String = pool.pop_at(rng.randi_range(0,pool.size()-1))
		stock[key] = rng.randi_range(1,capacity(key))
	next_day = day + rng.randi_range(1,3)

func restore(data: Dictionary, day: int, garden_seed: int) -> void:
	stock.clear()
	compost = 0
	if data.is_empty():
		next_day = 3 if day <= 3 else day + 1
		dawn(day,garden_seed)
		return
	next_day = int(data.next_day)
	compost = int(data.compost)
	for key: String in data.stock:
		stock[key] = int(data.stock[key])

func snapshot() -> Dictionary:
	return {"next_day":next_day,"stock":stock.duplicate(),"compost":compost}
