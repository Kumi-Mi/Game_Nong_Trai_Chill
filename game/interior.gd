extends Node2D
## Đọc kích thước và vị trí thật của đồ đạc đã đặt trong scene.
func _ready() -> void:
	var flicker := create_tween().set_loops()
	flicker.tween_property($Stove/Glow, "position:y", 7.0, 0.18)
	flicker.tween_property($Stove/Glow, "position:y", 10.0, 0.16)
	for i in 3:
		var steam := $Stove.get_node("Steam%d" % i) as ColorRect
		var rise := steam.create_tween().set_loops()
		rise.tween_property(steam, "position:y", -29.0, 1.2 + i * 0.25).from(-16.0)
		rise.parallel().tween_property(steam, "modulate:a", 0.0, 1.2 + i * 0.25).from(0.85)

func entrance() -> Vector2i:
	return Vector2i($Entrance.position / 16.0)

func target(cell: Vector2i) -> String:
	var p := Vector2(cell * 16) + Vector2(8,8)
	if $Stove.visible and $Stove.get_rect().has_point(p):
		return "Bếp nhà"
	if $Bed.get_rect().has_point(p):
		return "Giường"
	if $Exit.get_rect().has_point(p):
		return "Ra sân"
	return ""

func can_walk(cell: Vector2i) -> bool:
	var p := Vector2(cell * 16) + Vector2(8,8)
	if not $Floor.get_rect().has_point(p) or ($Stove.visible and $Stove.get_rect().has_point(p)):
		return false
	for part in get_children():
		if part.is_in_group("furniture") and part.get_rect().has_point(p):
			return false
	return true
