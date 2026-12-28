extends RefCounted
## Giỏ góp tại Bến Cũ. Hướng góp do chính các món đang giữ xác định.
const GOODS := [&"carrot",&"cabbage",&"perch",&"crucian"]
const NEED := {&"carrot":6, &"cabbage":2, &"perch":4, &"crucian":2}
const COLORS := ["leaf", "water"]
var held: Dictionary[StringName,int] = {}
var color := ""
var icon := ""

func repaired() -> bool:
	return color != ""

static func group(item: StringName) -> String:
	return "Rau" if item in [&"carrot",&"cabbage"] else "Cá"

func accepts(item: StringName) -> bool:
	return not repaired() and NEED.has(item) and (held.is_empty() or group(held.keys()[0]) == group(item))

func missing(item: StringName) -> int:
	return NEED[item] - held.get(item,0)

func complete() -> bool:
	if held.size() != 2:
		return false
	for item in held:
		if missing(item) > 0:
			return false
	return true

func adjust(item: StringName, amount: int, withdraw: bool) -> bool:
	if amount <= 0 or not accepts(item):
		return false
	var count: int = held.get(item,0)
	if amount > (count if withdraw else missing(item)):
		return false
	count += -amount if withdraw else amount
	if count == 0:
		held.erase(item)
	else:
		held[item] = count
	return true
