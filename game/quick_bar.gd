extends RefCounted
## Chỉ lưu khóa vật phẩm. Túi vẫn là nguồn số lượng duy nhất.
const TOOLS := ["hoe","watering_can","rod","rake","axe","fence"]
const EMPTY := ["","","","","",""]
var slots := EMPTY.duplicate()

static func stock(data: Dictionary) -> Dictionary:
	var result: Dictionary = data.items.duplicate()
	for id: String in data.meals:
		result["meal" + id] = data.meals[id]
	result["compost"] = data.trader.compost
	return result

static func valid(data: Dictionary) -> bool:
	if not data.get("quick") is Array or data.quick.size() != EMPTY.size():
		return false
	var owned := stock(data)
	for key: Variant in data.quick:
		if not key is String or (key != "" and (data.quick.count(key) > 1 or (key not in TOOLS and not owned.get(key,0)))):
			return false
	return true

func assign(key: String, index := -1) -> bool:
	if index == -1:
		if key in slots:
			return false
		index = slots.find("")
	if index < 0 or index >= slots.size() or slots[index] == key:
		return false
	if key in slots:
		slots[slots.find(key)] = ""
	slots[index] = key
	return true

func reconcile(before: Dictionary, after: Dictionary) -> void:
	var old := stock(before)
	var current := stock(after)
	for i in slots.size():
		if slots[i] not in TOOLS and not current.get(slots[i],0):
			slots[i] = ""
	for key: String in current:
		if current[key] > old.get(key,0):
			assign(key)
