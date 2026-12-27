extends Node2D
## Đọc kích thước và vị trí thật của đồ đạc đã đặt trong scene.
func entrance() -> Vector2i:
	return Vector2i($Entrance.position / 16.0)

func target(cell: Vector2i) -> String:
	var p := Vector2(cell * 16) + Vector2(8,8)
	if $Bed.get_rect().has_point(p):
		return "Giường"
	if $Exit.get_rect().has_point(p):
		return "Ra sân"
	return ""

func can_walk(cell: Vector2i) -> bool:
	var p := Vector2(cell * 16) + Vector2(8,8)
	if not $Floor.get_rect().has_point(p):
		return false
	for part in get_children():
		if part.is_in_group("furniture") and part.get_rect().has_point(p):
			return false
	return true
