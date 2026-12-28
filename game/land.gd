extends RefCounted
## Bản đồ tĩnh của lưu vực cống nhà, đọc một lần từ các lớp 16 × 16.
const ID := "home-1"
const HIGH := Vector2i(0, 0)
const LOW := Vector2i(1, 0)
var starting_trees: Array[Vector2i] = []
var edge_trees: Array[Vector2i] = []
var stairs: Dictionary[Vector2i, bool] = {}

var _heights: Dictionary[Vector2i, bool] = {}
var _obstacles: Dictionary[Vector2i, bool] = {}
var _reserved: Dictionary[Vector2i, bool] = {}
var _buffer: Dictionary[Vector2i, bool] = {}

func _init(elevation: TileMapLayer, obstacles: TileMapLayer, protected: TileMapLayer,
		terrain: TileMapLayer, water: TileMapLayer, paths: TileMapLayer) -> void:
	for p in elevation.get_used_cells():
		var mark := elevation.get_cell_atlas_coords(p)
		if mark in [HIGH, LOW] and terrain.get_cell_source_id(p) != -1 and water.get_cell_source_id(p) == -1:
			_heights[p] = mark == LOW
	for p in obstacles.get_used_cells():
		_obstacles[p] = true
	for p in obstacles.get_used_cells() + water.get_used_cells():
		for y in range(-1, 2):
			for x in range(-1, 2):
				_buffer[p + Vector2i(x,y)] = true
	for p in protected.get_used_cells():
		_reserved[p] = true
	for p in paths.get_used_cells():
		_reserved[p] = true

func can_walk(p: Vector2i, on_pier: bool) -> bool:
	return (_heights.has(p) or on_pier) and not _obstacles.has(p)

func is_low(p: Vector2i) -> bool:
	return _heights.get(p, false)

func can_cross(origin: Vector2i, dest: Vector2i) -> bool:
	# Cầu tre nằm ngoài lớp cao độ, lối ra cầu vẫn theo va chạm của bản đồ.
	if not _heights.has(origin) or not _heights.has(dest) or is_low(origin) == is_low(dest):
		return true
	return origin.x == dest.x and stairs.has(dest if is_low(dest) else origin)

func is_reserved(p: Vector2i) -> bool:
	return _reserved.has(p)

func restriction(p: Vector2i) -> String:
	if not _heights.has(p) or _obstacles.has(p):
		return "Không thể cào ở đây"
	if is_reserved(p):
		return "Chừa lối đi và bờ câu"
	if _buffer.has(p):
		return "Cách vật cản và mặt nước một ô, kể cả chéo"
	return ""
