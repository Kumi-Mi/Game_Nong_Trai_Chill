extends Node2D
## Cùng một lớp bạt cho sạp ngoài sân và mẫu thử trong bảng.
const Catalog := preload("res://catalog.gd")
const FishBook := preload("res://fish_book.gd")

func present(color: String, icon: String) -> void:
	visible = color != ""
	$Cloth.modulate = Color("50a676") if color == "leaf" else Color("479bd4")
	$Badge.visible = icon != ""
	$Icon.visible = icon != ""
	if icon == "":
		return
	if Catalog.SPRITE_Y.has(icon):
		$Icon.texture = Catalog.plants(icon)
		$Icon.region_rect = Rect2(48, Catalog.SPRITE_Y[icon], 16, 16)
	else:
		FishBook.set_icon($Icon,FishBook.SPECIES.find(StringName(icon)))
