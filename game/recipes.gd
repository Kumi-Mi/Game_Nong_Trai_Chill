extends RefCounted
## Mỗi phần có mã ổn định theo thứ tự công thức rồi đến hạng.
const NAMES := ["Canh rau củ", "Cá kho cà rốt"]
const PAIRS := [[&"carrot", &"cabbage"], [&"perch", &"carrot"]]
const GRADES := ["Lệch lửa", "Vừa chín", "Hoàn hảo"]
const RATES := [90, 110, 130]
const COUNT := 6
const EFFECT_SECONDS := [180, 300, 420]
const SPEED_BONUS := 0.2
const SECONDS := 4.0
const WARM := 0.25
const PERFECT := 0.45

static func duration(seconds: float) -> String:
	var left := ceili(seconds)
	return "%02d:%02d" % [floori(left / 60.0), left % 60]

static func grade(heat: float) -> int:
	if heat >= PERFECT and heat <= 1.0 - PERFECT:
		return 2
	return 1 if heat >= WARM and heat <= 1.0 - WARM else 0

static func recipe(id: int) -> int:
	@warning_ignore("integer_division")
	return id / GRADES.size()
