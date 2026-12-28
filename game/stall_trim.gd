extends Node2D
## Cùng một lớp bạt cho sạp ngoài sân và mẫu thử trong bảng.
const Catalog := preload("res://catalog.gd")
const PLANTS := preload("res://art/plants.png")
const FISH := preload("res://art/details.png")
const RIVER := preload("res://art/river_fish.svg")
const SPECIES := preload("res://fish_book.gd").SPECIES

func present(color: String, icon: String) -> void:
	visible = color != ""
	$Cloth.modulate = Color("50a676") if color == "leaf" else Color("479bd4")
	$Badge.visible = icon != ""
	$Icon.visible = icon != ""
	if icon == "":
		return
	if Catalog.SPRITE_Y.has(icon):
		$Icon.texture = PLANTS
		$Icon.region_rect = Rect2(48, Catalog.SPRITE_Y[icon], 16, 16)
	else:
		var index := SPECIES.find(StringName(icon))
		$Icon.texture = FISH if index < 2 else RIVER
		$Icon.region_rect = Rect2((216 if index < 2 else 0) + (index % 2) * 16, 0, 16, 16)
