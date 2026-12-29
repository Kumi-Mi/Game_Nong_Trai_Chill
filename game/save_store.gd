extends RefCounted
## Một thư mục cho một thế giới. Chỉ thay bản chính sau khi đọc lại tệp tạm.
const Data := preload("res://save_data.gd")
const Session := preload("res://farm_session.gd")
const Garden := preload("res://garden.gd")
# Với 24 ô khởi đầu, chi phí phân việc có thể cao hơn thời gian tiết kiệm được.
const SMALL_GARDEN_PLOTS := 24

var map_error := ""
var _land: Garden.Land
var mode := &"blocked"
var data: Dictionary = {}
var _main: String
var _backup: String
var _original: Variant
var _previous: Variant
var _world: String

func _init(directory: String, world: String = Data.WORLD, land: Garden.Land = null) -> void:
	_world = world
	_land = land
	_main = directory.path_join("farm.json")
	_backup = directory.path_join("previous.json")
	_original = _read(_main)
	_previous = _read(_backup)
	if _original == null and _previous == null:
		mode = &"empty"
		return
	var current := _parse(_original)
	var prior := _parse(_previous)
	if _original is bool or _previous is bool or _unknown(current) or _unknown(prior):
		return
	if _conflicts(current):
		return
	if Data.valid(current, _world, _land):
		mode = &"ready"
		data = current
	elif _conflicts(prior):
		return
	elif Data.valid(prior, _world, _land):
		mode = &"recover"
		data = prior
	else:
		mode = &"damaged"
	# Kiểm tra lối đi một lần khi mở vườn đã lưu, kể cả sau khi chỉnh bản đồ.
	if _land and _world == Data.P1A and not data.is_empty():
		var probe := Session.new(0, func(low: int, _high: int) -> int: return low, true)
		probe.garden.use_land(_land)
		Data.apply(data,probe)
		if not probe.garden.keeps_access(Data.point(data.cell)):
			mode = &"blocked"
			map_error = "Cây hoặc vật cản chắn lối. Kiểm tra bản đồ."

## Khi bản đồ thay đổi, không coi tệp bị xung đột là hỏng rồi đề nghị ghi đè.
func _conflicts(record: Dictionary) -> bool:
	if not _land or not Data.is_pair(record.get("cell")):
		return false
	var p := Data.point(record.cell)
	var removed := {}
	if record.get("removed") is Array:
		for pair: Variant in record.removed:
			if Data.is_pair(pair) and Garden.Land.original(Data.point(pair)):
				removed[Data.point(pair)] = true
	if not removed.has(p) and not _land.can_walk(p, Garden.PIER.has_point(p)):
		map_error = "Ô đã lưu %s bị chặn." % p
		return true
	for key in ["plots", "regrowing", "trees", "fences", "improved"]:
		if record.get(key) is Array:
			for row: Variant in record[key]:
				if row is Dictionary and Data.is_pair(row.get("cell")):
					var cell := Data.point(row.cell)
					if _land.restriction(cell,removed,key == "fences") != "":
						map_error = "Kiểm tra đất %s trên bản đồ." % cell
						return true
	return false

func snapshot(s: Session, cell: Vector2i, facing: Vector2i, utc: int) -> Dictionary:
	var next := Data.capture(s, cell, facing, utc, int(data.get("serial", 0)) + 1)
	next.world = _world
	return next

func restore(s: Session) -> void:
	Data.apply(data, s)

func commit(next: Dictionary, confirmed := false) -> bool:
	if mode == &"blocked" or (mode in [&"recover", &"damaged"] and not confirmed):
		return false
	if mode == &"recover":
		if next != data:
			return false
	elif not Data.valid(next, _world, _land) or next.version != (Data.P1A_VERSION if _world == Data.P1A else Data.VERSION) or next.serial != data.get("serial", 0) + 1:
		return false
	# Không đè thay đổi do cửa sổ khác hoặc phiên bản khác vừa ghi.
	if _read(_main) != _original or _read(_backup) != _previous:
		return false
	if mode == &"empty" and DirAccess.make_dir_recursive_absolute(_main.get_base_dir()) != OK:
		return false
	var tmp := _main + ".tmp"
	var text := JSON.stringify(next)
	if mode == &"ready" and next.plots.size() > SMALL_GARDEN_PLOTS:
		if not _stage_pair(tmp, text):
			return false
	else:
		if not _stage(tmp, text) or not Data.valid(_parse(text), _world, _land):
			return false
		if mode == &"ready" and not _stage(_backup + ".tmp", _original):
			return false
	if mode == &"ready":
		if DirAccess.rename_absolute(_backup + ".tmp", _backup) != OK:
			return false
		_previous = _original
	elif mode == &"damaged":
		var suffix := ".broken-%d" % Time.get_ticks_usec()
		if not _archive(_main, _original, suffix) or not _archive(_backup, _previous, suffix):
			return false
	if DirAccess.rename_absolute(tmp, _main) != OK:
		return false
	_original = text
	data = next
	mode = &"ready"
	return true

func _stage_pair(tmp: String, text: String) -> bool:
	# Mỗi tác vụ chỉ ghi tệp tạm và ô kết quả riêng. Luồng chính giữ quyền đổi tên.
	var paths := [tmp, _backup + ".tmp"]
	var contents := [text, _original]
	var prepared: Array[bool] = [false, false]
	var stage := func(i: int) -> void:
		prepared[i] = _stage(paths[i], contents[i])
	var group := WorkerThreadPool.add_group_task(stage, 2, 2)
	var valid := Data.valid(_parse(text), _world, _land)
	WorkerThreadPool.wait_for_group_task_completion(group)
	return valid and prepared[0] and prepared[1]

static func _archive(path: String, original: Variant, suffix: String) -> bool:
	if original == null:
		return true
	var dest := path + suffix
	return not FileAccess.file_exists(dest) and DirAccess.copy_absolute(path, dest) == OK and _read(dest) == original

func _stage(path: String, text: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	var written := file.store_string(text)
	file.flush()
	var clean := file.get_error() == OK
	file.close()
	var stored: Variant = _read(path)
	return written and clean and stored == text

# null = không tồn tại, false = không đọc được, chuỗi = nội dung đã đọc.
static func _read(path: String) -> Variant:
	if DirAccess.dir_exists_absolute(path):
		return false
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > 1048576:
		return false
	var text := file.get_as_text()
	var clean := file.get_error() == OK
	file.close()
	if not clean:
		return false
	return text

static func _parse(text: Variant) -> Dictionary:
	var json := JSON.new()
	if text is String and json.parse(text) == OK and json.data is Dictionary:
		return json.data
	return {}

func _unknown(d: Dictionary) -> bool:
	if d.has("layout_id") and d.layout_id != Garden.Land.ID:
		return true
	return (d.has("version") and not Data.supports_version(d.version, _world)) or (d.has("world") and d.world != _world)
