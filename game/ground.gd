extends Node2D
signal daylight_changed
## Cảnh lưu sẵn bố cục. Chỉ thay hình trạng thái theo phiên đang chơi.
const Map := preload("res://garden.gd")
const Session := preload("res://farm_session.gd")
const Land := preload("res://land.gd")
const PlotView := preload("res://plot.gd")
const PLOT := preload("res://plot.tscn")
const GRASS := preload("res://regrowth.tscn")
const TREE := preload("res://forest_tree.tscn")
const FENCE := preload("res://fence.tscn")
var _fences: Dictionary[Vector2i, Sprite2D] = {}
const TreeView := preload("res://forest_tree.gd")
var _trees: Dictionary[Vector2i, TreeView] = {}
var _veiled: Array[Sprite2D] = []
var _grass: Dictionary[Vector2i, Sprite2D] = {}
var _views: Dictionary[Vector2i, PlotView] = {}
var _timed: Array[Vector2i] = []
var next_ripe := 0
var drain_at := 0
var _baskets: Array[AnimationPlayer] = []
@onready var ambience: AnimationPlayer = $Ambience
@onready var swimming: AnimationPlayer = $Swimming
var board: Map
var session: Session
var map_error := ""
@export var daylight: Gradient
@export_range(0.0, 0.15) var breeze_strength := 0.085
var _plants: Array[Sprite2D] = []
var _crops: Array[Sprite2D] = []
var _weather_color := Color.WHITE
var _light_minute := -1
var _wind_time := 0.0
var _next_gust := 0.0

func _ready() -> void:
	for group in [$Grass, $Flowers, $Reeds]:
		for plant in group.get_children():
			if plant is Sprite2D:
				_plants.append(plant)
	$Rules.hide()
	ambience.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ambience.play(&"breeze")
	swimming.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	swimming.play(&"swim")

func advance(delta: float) -> void:
	if session.minute_of_day != _light_minute:
		_update_light()
	_wind_time += delta
	for marker: Polygon2D in [$FindDoor,$FindSen,$FindMan,$FindHai]:
		marker.offset.y = roundf(1.5*sin(_wind_time*3))
	if $Pier/Trader.visible:
		$Pier/Trader/Boat.position.y = 12 + roundf(sin(_wind_time * 2.4))
		$Pier/Trader/Merchant.position.y = roundf(sin(_wind_time * 3.0) * 0.6)
	if _wind_time >= _next_gust:
		_next_gust = _wind_time + 1.0 / 24.0
		_sway(_plants)
		_sway(_crops)
	ambience.advance(delta)
	swimming.advance(delta)
	for pulse in _baskets:
		pulse.advance(delta)
	for p in _trees:
		_trees[p].advance(delta)

func _sway(plants: Array[Sprite2D]) -> void:
	for plant in plants:
		var phase := _wind_time * TAU / 4.0 - plant.global_position.dot(Vector2(0.0304, 0.0167))
		var bend := breeze_strength * (sin(phase) + 0.24 * sin(phase * 2.3))
		plant.skew = bend
		# Giữ chân sprite tại chỗ khi phần ngọn nghiêng theo gió.
		plant.offset.x = plant.region_rect.size.y * sin(bend)

func _update_light() -> void:
	_light_minute = session.minute_of_day
	var progress := session.active_seconds / Session.DAY_SECONDS
	modulate = _weather_color * daylight.sample(progress)
	var shift := lerpf(3.0, -3.0, progress)
	for tree in _trees.values():
		tree.get_node("Crown/Shadow").position.x = -11.0 + shift
	daylight_changed.emit()

func lake_at(point: Vector2) -> bool:
	var water: TileMapLayer = $Water
	var tile := water.local_to_map(water.to_local(point))
	return water.get_cell_source_id(tile) != -1 and Map.open_water(point)

func bind(active: Session) -> void:
	session = active
	board = active.garden
	$Shop/Chef.visible = active.continuous
	$Shop/Carrot.visible = not active.continuous
	if active.continuous:
		var idle := $Shop/Chef.create_tween().set_loops()
		idle.tween_property($Shop/Chef/Cook, "position:y", -10.0, 0.8)
		idle.tween_property($Shop/Chef/Cook, "position:y", -9.0, 0.8)
	if active.continuous:
		var land := Land.new($Rules/Elevation, $Rules/Obstacles, $Rules/Protected, $Terrain, $Water, $Paths)
		for step in $Terrace.get_children():
			if step.is_in_group(&"stairs"):
				var foot: Vector2i = $Terrain.local_to_map($Terrain.to_local(step.to_global(step.get_rect().get_center())))
				land.stairs[foot] = true
		for view in $Forest.get_children():
			var p := Vector2i(view.position / 16.0)
			if not view is TreeView or view.position != Vector2(p * 16) or _trees.has(p) or board.plots.has(p) or land.restriction(p) != "":
				map_error = "Kiểm tra cây rừng %s trong bản đồ." % p
				continue
			land.starting_trees.append(p)
			if p.x < 5 or p.y < 3:
				land.edge_trees.append(p)
			_trees[p] = view
		board.use_land(land)
	else:
		for view in $Forest.get_children():
			_trees[Vector2i(view.position / 16.0)] = view
			view.refresh(Map.ForestTree.new(Map.ForestTree.MATURE))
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
			if not _views.has(p) or not board.can_walk(p) or board.land.restriction(p) != "":
				map_error = "Kiểm tra luống %s trong bản đồ." % p
				break
		if not board.can_walk(Map.HOME + Vector2i.DOWN):
			map_error = "Lối ra trước cửa (8, 8) bị chặn."
		elif map_error == "" and not board.keeps_access(Map.HOME + Vector2i.DOWN):
			map_error = "Bản đồ chặn lối đi. Kiểm tra cây và vật cản."
	refresh()

func _sync_fences() -> void:
	for tile: Sprite2D in $Fences.get_children():
		if tile.owner == null:
			continue
		var cell := Vector2i(tile.position / 16)
		tile.visible = not board.removed.has(cell)
		if tile.region_rect.position.x == 32:
			tile.visible = tile.visible and not board.has_fence(cell+Vector2i.RIGHT)
	for p: Vector2i in _fences.keys():
		if not board.fences.has(p):
			_fences[p].free()
			_fences.erase(p)
	for p in board.fences:
		if not _fences.has(p):
			var segment := FENCE.instantiate() as Sprite2D
			segment.position = p * 16
			$Fences.add_child(segment)
			_fences[p] = segment
		var fence := _fences[p]
		var vertical := board.has_fence(p+Vector2i.DOWN) or board.has_fence(p+Vector2i.UP)
		var horizontal := board.has_fence(p+Vector2i.LEFT) or board.has_fence(p+Vector2i.RIGHT)
		fence.rotation = PI/2 if vertical and not horizontal else 0.0
		fence.position = p*16 + (Vector2i(16,0) if vertical and not horizontal else Vector2i.ZERO)

func _sync_trees() -> void:
	for p: Vector2i in _trees.keys():
		if not board.trees.has(p):
			_trees[p].free()
			_trees.erase(p)
	for p in board.trees:
		if not _trees.has(p):
			var view := TREE.instantiate() as TreeView
			view.position = p * 16
			$Forest.add_child(view)
			_trees[p] = view
		_trees[p].refresh(board.trees[p])

func reveal_player(feet: Vector2) -> void:
	var center := feet + Vector2(8,8)
	var house := Rect2(78,46,116,36).has_point(center)
	var stall := Rect2(74,156,88,20).has_point(center)
	$House.z_index = 1 if house else -3
	$House.modulate.a = 0.38 if house else 1.0
	$Shop.z_index = 1 if stall else -3
	for part in $Shop.get_children():
		var sen := part == $Shop/Chef or part == $Shop/Prop or part.name.begins_with("Sen")
		part.modulate.a = 0.34 if stall and sen == (center.x < 107) else 1.0
	for crown in _veiled:
		if is_instance_valid(crown):
			crown.self_modulate.a = 1.0
	_veiled.clear()
	var cell := Vector2i((feet / 16.0).floor())
	for y in range(1, 4):
		for x in range(-1, 3):
			var tree := _trees.get(cell + Vector2i(x,y)) as TreeView
			if not tree or absf(tree.position.x - feet.x) >= 22:
				continue
			var crown := tree.get_node("Crown") as Sprite2D
			if crown.visible and tree.position.y - feet.y < 46 * crown.scale.y:
				crown.self_modulate.a = 0.4
				_veiled.append(crown)

func strike(p: Vector2i) -> void:
	if _trees.has(p):
		_trees[p].strike()

func sync_grass(now: int) -> void:
	for p: Vector2i in _grass.keys():
		if not board.regrowing.has(p):
			_grass[p].free()
			_grass.erase(p)
	for p in board.regrowing:
		if not _grass.has(p):
			var patch := GRASS.instantiate() as Sprite2D
			patch.position = p * 16
			$Plots.add_child(patch)
			_grass[p] = patch
			patch.get_node("Growth").play(&"grow")
		var age := Map.GRASS_SECONDS - (board.regrowing[p] - now)
		_grass[p].get_node("Growth").seek(clampi(age,0,Map.GRASS_SECONDS), true)

func _sync_plots() -> void:
	var changed := false
	for p: Vector2i in _views.keys():
		if not board.plots.has(p):
			_views[p].free()
			_views.erase(p)
			changed = true
	for p in board.plots:
		if not _views.has(p):
			var view := PLOT.instantiate() as PlotView
			view.name = "Plot_%d_%d" % [p.x,p.y]
			view.position = p * 16
			$Plots.add_child(view)
			_views[p] = view
			changed = true
	if changed:
		for p in _views:
			_views[p].fit_border(p, board.plots)

func refresh() -> void:
	$Pier/Trader.visible = session.continuous and session.trader.active()
	$FindHai.visible = $Pier/Trader.visible
	$FindSen.visible = session.continuous
	$Shop/SenAwning.visible = session.continuous
	$Shop/SenCounter.visible = session.continuous
	$Shop/Trim.present(session.fund.color, session.fund.icon)
	match session.weather:
		Session.Calendar.COLD: _weather_color = Color("d2e6ff")
		Session.Calendar.DROUGHT: _weather_color = Color("ffe3be")
		_: _weather_color = Color.WHITE
	$Gate/Hold.visible = session.gate == &"hold"
	$Gate/Drain.visible = session.gate == &"drain"
	$Plots/Bank.visible = session.gate == &"hold" and session.nearest_field() != Map.BANK
	_baskets.clear()
	_timed.clear()
	next_ripe = session.next_deadline()
	drain_at = session.next_deadline(true) if session.raining and session.gate == &"" else 0
	if session.continuous and map_error == "":
		_sync_trees()
		_sync_fences()
		_sync_plots()
		sync_grass(session.last_utc)
	_update_light()
	_crops.clear()
	for p in _views:
		var view := _views[p]
		var plot := board.plots[p]
		view.refresh(plot, session.day, session.gate, session.continuous)
		if plot.crop != &"":
			_crops.append(view.get_node("Crop"))
		view.get_node("Duckweed").visible = session.weed.occupies(p)
		if plot.ripe_at > 0:
			_timed.append(p)
		if plot.locked_yield > 0:
			_baskets.append(view.get_node("Pulse"))
	update_clocks(session.last_utc)

func update_clocks(now: int) -> void:
	for p in _timed:
		_views[p].show_time(maxi(0, board.plots[p].ripe_at - now))
