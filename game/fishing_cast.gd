extends RefCounted
## Một lượt duy nhất. Chỉ trả kết quả, không sửa túi hay ghi tệp.
const WINDOW := 1.5
const GREEN_WIDTH := 0.28
var target_time: float
var green_start: float:
	get:
		return (target_time - wait_seconds) / WINDOW - GREEN_WIDTH / 2.0
var needle: float:
	get:
		return clampf((elapsed - wait_seconds) / WINDOW, 0.0, 1.0)
var in_green: bool:
	get:
		return biting and needle >= green_start and needle <= green_start + GREEN_WIDTH

var water := Vector2.ZERO
var zone: String
var minute: int
var field: bool
var guided: bool
var wait_seconds: int
var elapsed := 0.0
var result := &""
var biting: bool:
	get:
		return roundi(elapsed * 1000000.0) >= wait_seconds * 1000000 and result == &""

func _init(at_field: bool, tutorial: bool, delay: int, start_minute := 360, pier := true) -> void:
	minute = start_minute
	zone = "field" if at_field else ("pier" if pier else "lake")
	field = at_field
	guided = tutorial
	wait_seconds = delay
	# Đổi vị trí theo lượt mà không tiêu thêm lượt rút loài cá.
	target_time = delay + 0.57 + 0.135 * ((minute + delay) % 5)

func advance(delta: float) -> void:
	if result != &"" or delta <= 0.0 or not is_finite(delta):
		return
	elapsed += delta
	if roundi(elapsed * 1000000.0) >= roundi((wait_seconds + WINDOW) * 1000000.0):
		result = &"caught" if guided else &"late"

func hook() -> void:
	if biting:
		result = &"caught" if guided or in_green else &"miss"
	elif result == &"" and not guided:
		result = &"early"

func cancel() -> void:
	if result == &"":
		result = &"cancel"
