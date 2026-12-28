extends Sprite2D
## Một luống dùng chung cho các ô vườn. Dữ liệu cây nằm trong Garden.
const Garden := preload("res://garden.gd")
const SOILS := {&"dry": 0, &"moist": 1, &"pending": 2, &"flooded": 3, &"cold": 1, &"covered": 1, &"hardy": 1}
const COLD_ICONS := {&"cold": 0, &"covered": 16, &"hardy": 32}
const WEATHER := preload("res://art/weather.svg")
const DETAILS := preload("res://art/details.png")

func _ready() -> void:
	$Pulse.play(&"float")

func fit_border(cell: Vector2i, plots: Dictionary) -> void:
	var left := 0 if plots.has(cell + Vector2i.LEFT) else 3
	var top := 0 if plots.has(cell + Vector2i.UP) else 3
	var right := 0 if plots.has(cell + Vector2i.RIGHT) else 5
	var bottom := 0 if plots.has(cell + Vector2i.DOWN) else 6
	# Chỉ lấy góc ngoài của ảnh viền, tránh lặp góc ở đường nối giữa hai ô.
	var border: NinePatchRect = $Border
	border.region_rect = Rect2(195 - left, 103 - top, 48 + left + right, 32 + top + bottom)
	border.patch_margin_left = left
	border.patch_margin_top = top
	border.patch_margin_right = right
	border.patch_margin_bottom = bottom
	border.position = Vector2(-left, -top)
	border.size = Vector2(16 + left + right, 16 + top + bottom)

func refresh(plot: Garden.Plot, day: int, gate: StringName, continuous := true) -> void:
	var surface := plot.surface(day, gate)
	var index: int = SOILS[surface] + (4 if plot.tilled else 0)
	region_rect.position.x = index * 16
	var crop: Sprite2D = get_node("Crop")
	crop.visible = plot.crop != &""
	if crop.visible:
		var stage := 3 if plot.locked_yield > 0 else mini(1, 3 - Garden.STAGES[plot.crop]) + plot.progress
		crop.region_rect.position = Vector2(stage * 16, Garden.Catalog.SPRITE_Y[plot.crop])
	var status: Sprite2D = get_node("Status")
	if COLD_ICONS.has(surface):
		self_modulate = Color("b6daff") if surface == &"cold" else Color.WHITE
		status.visible = crop.visible and plot.locked_yield == 0
		status.texture = WEATHER
		status.region_rect.position = Vector2(COLD_ICONS[surface], 0)
	else:
		self_modulate = Color.WHITE
		status.visible = surface == &"flooded" or (surface != &"dry" and plot.locked_yield == 0)
		status.texture = DETAILS
		status.region_rect.position = Vector2(112 + SOILS[surface] * 16, 136)
	$Basket.visible = plot.locked_yield > 0
	$Countdown.visible = plot.ripe_at > 0
	$Steps.visible = continuous and crop.visible and not $Basket.visible and not $Countdown.visible
	if $Steps.visible:
		$Steps.text = str(Garden.STAGES[plot.crop] - plot.progress)

func show_time(seconds: int) -> void:
	$Countdown.text = "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]
	$Crop.region_rect.position.x = 32 if seconds <= Garden.Catalog.TOMATO_SECONDS / 2 else 16
