extends Node2D
## Cảnh lưu sẵn bố cục. Chỉ thay hình trạng thái theo phiên đang chơi.
const Map := preload("res://garden.gd")
const Session := preload("res://farm_session.gd")
const Land := preload("res://land.gd")
const PlotView := preload("res://plot.gd")
var _views: Dictionary[Vector2i, PlotView] = {}
var _baskets: Array[AnimationPlayer] = []
@onready var ambience: AnimationPlayer = $Ambience
@onready var swimming: AnimationPlayer = $Swimming
var board: Map
var session: Session
var map_error := ""

func _ready() -> void:
	$Rules.hide()
	ambience.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ambience.play(&"breeze")
	swimming.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	swimming.play(&"swim")

func advance(delta: float) -> void:
	ambience.advance(delta)
	swimming.advance(delta)
	for pulse in _baskets:
		pulse.advance(delta)

func lake_at(point: Vector2) -> bool:
	var water: TileMapLayer = $Water
	var tile := water.local_to_map(water.to_local(point))
	return water.get_cell_source_id(tile) != -1 and Map.open_water(point)

func bind(active: Session) -> void:
	session = active
	board = active.garden
	if active.continuous:
		board.use_land(Land.new($Rules/Elevation, $Rules/Obstacles, $Rules/Protected, $Terrain, $Water, $Paths))
	for view in $Plots.get_children():
		if view is PlotView:
			var p := Vector2i(view.position / 16.0)
			if not board.plots.has(p) or _views.has(p) or view.position != Vector2(p * 16):
				map_error = "Luống lệch hoặc trùng tại %s." % p
				continue
			_views[p] = view
			view.fit_border(p, board.plots)
	if board.land:
		for p in board.plots:
			if not _views.has(p) or not board.can_walk(p) or board.land.is_reserved(p):
				map_error = "Kiểm tra luống %s trong bản đồ." % p
				break
		if not board.can_walk(Map.HOME + Vector2i.DOWN):
			map_error = "Lối ra trước cửa (8, 8) bị chặn."
	refresh()

func refresh() -> void:
	match session.weather:
		Session.Calendar.COLD: modulate = Color("d2e6ff")
		Session.Calendar.DROUGHT: modulate = Color("ffe3be")
		_: modulate = Color.WHITE
	$Gate/Hold.visible = session.gate == &"hold"
	$Gate/Drain.visible = session.gate == &"drain"
	$Plots/Bank.visible = session.gate == &"hold"
	_baskets.clear()
	for p in _views:
		var view := _views[p]
		var plot := board.plots[p]
		view.refresh(plot, session.day, session.gate)
		if plot.locked_yield > 0:
			_baskets.append(view.get_node("Pulse"))
