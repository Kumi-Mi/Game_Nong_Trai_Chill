extends RefCounted
## Một ngày câu. Luống vẫn thuộc Garden, bèo chỉ giữ chỗ đến sáng hôm sau.
var cast_today := false
var cell := Vector2i(-1,-1)
var fish := &""
var used := false

func active() -> bool:
	return fish != &"" and not used

func occupies(p: Vector2i) -> bool:
	return fish != &"" and cell == p

func reason(raining: bool, known: bool) -> String:
	if used:
		return "Đã nhận cá ở cầu tre. Bèo tan vào sáng mai."
	if active():
		return "Đã thả bèo hôm nay."
	if raining:
		return "Chỉ thả bèo vào ngày không mưa."
	if cast_today:
		return "Ngày mai hãy thả bèo trước lần câu đầu."
	if not known:
		return "Chọn một loài đã tự câu để thả bèo."
	return ""
