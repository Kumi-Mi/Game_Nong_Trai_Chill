extends Node2D
## Cảnh lưu sẵn bố cục. Chỉ thay hình trạng thái theo phiên đang chơi.
const Map := preload("res://garden.gd")
const Session := preload("res://farm_session.gd")
const SOILS := {&"dry": 0, &"moist": 1, &"pending": 2, &"flooded": 3}
@onready var ambience: AnimationPlayer = $Ambience
@onready var swimming: AnimationPlayer = $Swimming
var board: Map
var session: Session

func _ready() -> void:
	ambience.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ambience.play(&"breeze")
	swimming.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	swimming.play(&"swim")

func advance(delta: float) -> void:
	ambience.advance(delta)
	swimming.advance(delta)

func lake_at(point: Vector2) -> bool:
	var water: TileMapLayer = $Water
	var tile := water.local_to_map(water.to_local(point))
	return water.get_cell_source_id(tile) != -1 and Map.open_water(point)

func bind(active: Session) -> void:
	session = active
	board = active.garden
	refresh()

func refresh() -> void:
	$Gate/Hold.visible = session.gate == &"hold"
	$Gate/Drain.visible = session.gate == &"drain"
	$Plots/Bank.visible = session.gate == &"hold"
	for p: Vector2i in board.plots:
		var plot := board.plots[p]
		var tile: Sprite2D = $Plots.get_node("Plot_%d_%d" % [p.x, p.y])
		var surface := plot.surface(session.day, session.gate)
		var index: int = SOILS[surface] + (4 if plot.tilled else 0)
		tile.region_rect.position.x = index * 16
		var crop: Sprite2D = tile.get_node("Crop")
		crop.visible = plot.crop != &""
		if crop.visible:
			var stage := 3 if plot.locked_yield > 0 else 1 + plot.progress
			crop.region_rect.position = Vector2(stage * 16, 0 if plot.crop == &"carrot" else 96)
		var status: Sprite2D = tile.get_node("Status")
		status.visible = surface == &"flooded" or (surface != &"dry" and plot.locked_yield == 0)
		status.region_rect.position.x = 112 + SOILS[surface] * 16
		tile.get_node("Basket").visible = plot.locked_yield > 0
