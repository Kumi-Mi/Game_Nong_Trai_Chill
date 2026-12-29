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
const RAILS := [Rect2i(15,6,10,1),Rect2i(15,16,10,1)]

static func original(p: Vector2i) -> bool:
	return RAILS[0].has_point(p) or RAILS[1].has_point(p)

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
		if original(p):
			continue
		for y in range(-1, 2):
			for x in range(-1, 2):
				_buffer[p + Vector2i(x,y)] = true
	for p in protected.get_used_cells():
		_reserved[p] = true
	for p in paths.get_used_cells():
		_reserved[p] = true

func can_walk(p: Vector2i, on_pier: bool) -> bool:
	var roof := Rect2i(5,3,7,2).has_point(p) or Rect2i(5,10,5,1).has_point(p)
	return (_heights.has(p) or on_pier) and (roof or not _obstacles.has(p))

func is_low(p: Vector2i) -> bool:
	return _heights.get(p, false)

func can_cross(origin: Vector2i, dest: Vector2i) -> bool:
	# Cầu tre nằm ngoài lớp cao độ, lối ra cầu vẫn theo va chạm của bản đồ.
	if not _heights.has(origin) or not _heights.has(dest) or is_low(origin) == is_low(dest):
		return true
	return origin.x == dest.x and stairs.has(dest if is_low(dest) else origin)

func is_reserved(p: Vector2i) -> bool:
	return _reserved.has(p)

func restriction(p: Vector2i, removed := {}, placing := false) -> String:
	if not _heights.has(p) or (_obstacles.has(p) and not removed.has(p)):
		return "Không thể cào ở đây"
	if is_reserved(p):
		return "Chừa lối đi và bờ câu"
	if not placing:
		for rail: Rect2i in RAILS:
			if rail.grow(1).has_point(p):
				for x in range(p.x-1,p.x+2):
					var at := Vector2i(x,rail.position.y)
					if original(at) and not removed.has(at):
						return "Chừa một ô quanh rào"
	if _buffer.has(p):
		return "Cách vật cản và mặt nước một ô, kể cả chéo"
	return ""
