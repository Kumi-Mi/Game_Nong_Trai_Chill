extends SceneTree
## KT01, KT10. Mỗi ca dùng một thư mục tạm riêng.
const Session := preload("res://farm_session.gd")
const STORE := "res://save_store.gd"
const HERE := Vector2i(7, 13)
const ROOT := Vector2i(16, 8)
const UTC := 1800000000
var failed := 0
var store_script: Script

class StagingProbe extends "res://save_store.gd":
	var reject := ""
	var main_offloaded := false
	var backup_offloaded := false

	func _stage(path: String, text: String) -> bool:
		var ok := super._stage(path, text)
		if path == _main + ".tmp":
			main_offloaded = OS.get_thread_caller_id() != OS.get_main_thread_id()
		else:
			backup_offloaded = OS.get_thread_caller_id() != OS.get_main_thread_id()
		return ok and path != reject

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", reason)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if not ResourceLoader.exists(STORE):
		check(false, "Chưa có kho lưu phiên bản và phục hồi")
		quit(1)
		return
	store_script = load(STORE)
	_legacy()
	_round_trip()
	_damage()
	_interrupted()
	_staging()
	print("SAVE failed=", failed)
	quit(1 if failed else 0)

func _write(path: String, contents: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	check(file != null and file.store_string(contents), "Ghi dữ liệu thử")
	file.close()

func _staging() -> void:
	var temp := DirAccess.create_temp("chill-staging")
	var dir := temp.get_current_dir()
	var farm := preload("res://farm.tscn").instantiate()
	farm.save_dir = dir
	farm.utc_now = func() -> int: return UTC
	root.add_child(farm)
	var s := Session.new(UTC, func(lo: int, _hi: int) -> int: return lo, true)
	s.garden.use_land(farm.board.land)
	var store := StagingProbe.new(dir,store_script.Data.P1A,farm.board.land)
	farm.free()
	for i in 2:
		check(store.commit(store.snapshot(s,HERE,Vector2i.UP,UTC+i)), "Tạo hai bản lưu")
	check(not store.main_offloaded and not store.backup_offloaded, "Giữ đường ghi đơn giản cho 24 ô")
	for y in 22:
		for x in 40:
			s.reshape(Vector2i(x,y),false,UTC+2)
	check(s.garden.plots.size() > 24, "Đã mở rộng vườn")
	var main := dir.path_join("farm.json")
	var backup := dir.path_join("previous.json")
	var before := FileAccess.get_file_as_string(main)
	var prior := FileAccess.get_file_as_string(backup)
	var next := store.snapshot(s,HERE,Vector2i.UP,UTC+2)
	for path in [main, backup]:
		store.reject = path + ".tmp"
		check(not store.commit(next) and store.data.serial == 2, "Một tệp lỗi phải dừng cả lần lưu")
		check(store.main_offloaded and store.backup_offloaded, "Chuẩn bị cả hai tệp ngoài luồng chính")
		check(FileAccess.get_file_as_string(main) == before and FileAccess.get_file_as_string(backup) == prior, "Không xoay tệp khi chưa đủ hai kết quả")
	store.reject = ""
	check(store.commit(next) and store_script.new(dir,store_script.Data.P1A,s.garden.land).data.serial == 3, "Thử lại đúng một lần")
	check(FileAccess.get_file_as_string(backup) == before, "Dự phòng đúng bản ngay trước")

func _legacy() -> void:
	var temp := DirAccess.create_temp("chill-legacy")
	var dir := temp.get_current_dir()
	var store: RefCounted = store_script.new(dir)
	var s := Session.new(UTC, Callable())
	s.harvest(ROOT)
	s.sell(&"carrot", 3)
	s.buy(&"cabbage_seed", 1)
	var legacy: Dictionary = store.snapshot(s, HERE, Vector2i.UP, UTC)
	check(legacy.version == 4 and legacy.get("pier_taught") == false, "V4 lưu trạng thái hướng dẫn")
	legacy.erase("pier_taught")
	legacy.version = 3
	_write(dir.path_join("farm.json"), JSON.stringify(legacy))
	var from_v3: RefCounted = Session.new(0, Callable())
	store_script.new(dir).restore(from_v3)
	check(from_v3.get("pier_taught") == false and from_v3.coins == 44, "V3 giữ ví, chưa học câu")
	legacy.erase("elapsed_us")
	legacy.erase("finished")
	legacy.version = 2
	legacy.minute = 775
	_write(dir.path_join("farm.json"), JSON.stringify(legacy))
	var v2: RefCounted = store_script.new(dir)
	check(v2.mode == &"ready", "Đọc được v2")
	if v2.mode == &"ready":
		var from_v2 := Session.new(0, Callable())
		v2.restore(from_v2)
		var upgraded: Dictionary = v2.snapshot(from_v2, HERE, Vector2i.UP, UTC)
		check(upgraded.get("elapsed_us") == 311250000 and upgraded.get("finished") == false, "Đổi phút v2 sang giờ hoạt động")
	legacy.version = 1
	for row: Dictionary in legacy.plots:
		for field in ["care_day", "rest_seconds", "missed_days"]:
			row.erase(field)
	var text := JSON.stringify(legacy)
	_write(dir.path_join("farm.json"), text)
	store = store_script.new(dir)
	check(store.mode == &"ready", "Đọc được v1")
	if store.mode != &"ready":
		return
	var resumed := Session.new(0, Callable())
	store.restore(resumed)
	check(resumed.coins == 44 and resumed.items == s.items and resumed.harvest(ROOT) == 0, "Giữ vườn P0-06")
	var next: Dictionary = store.snapshot(resumed, HERE, Vector2i.UP, UTC + 1)
	check(next.version == 4 and next.plots[0].get("care_day") == 0, "V1 lên v4 với trạng thái chăm mới")
	check(FileAccess.get_file_as_string(dir.path_join("farm.json")) == text, "Đọc không tự nâng bản trên đĩa")
	for pair: Array in [["rest_seconds",14400], ["missed_days",1], ["care_day",2]]:
		var broken := next.duplicate(true)
		broken.plots[0][pair[0]] = pair[1]
		check(not store.commit(broken), "Từ chối dữ liệu vụ sai %s" % pair[0])
	check(store.commit(next), "Lưu v4 sau khi đọc v1")
	check(FileAccess.get_file_as_string(dir.path_join("previous.json")) == text, "Giữ nguyên dự phòng v1")
	_write(dir.path_join("farm.json"), "{")
	store = store_script.new(dir)
	check(store.mode == &"recover" and store.commit(store.data, true), "Phục hồi dự phòng v1")

func _round_trip() -> void:
	var temp := DirAccess.create_temp("chill-save")
	var dir := temp.get_current_dir()
	var store: RefCounted = store_script.new(dir)
	var s := Session.new(UTC, Callable())
	check(store.mode == &"empty", "Chưa có tệp")
	s.harvest(ROOT)
	s.sell(&"carrot", 3)
	check(store.commit(store.snapshot(s, HERE, Vector2i.UP, UTC)), "Ghi ví 58")
	s.buy(&"cabbage_seed", 1)
	s.day = 2
	s.minute_of_day = 775
	s.gate = &"hold"
	s.bonus_fish = 1
	s.offline_seconds_used = 7200
	s.garden.plots[Vector2i(16,13)].progress = 1
	var next: Dictionary = store.snapshot(s, HERE, Vector2i.RIGHT, UTC + 60)
	check(store.commit(next), "Ghi lượt 2")
	var loaded: RefCounted = store_script.new(dir)
	check(loaded.mode == &"ready" and loaded.data.serial == 2, "Nạp số thứ tự")
	var copy := Session.new(0, Callable())
	loaded.restore(copy)
	check(copy.coins == 44 and copy.items == s.items and copy.harvest(ROOT) == 0, "Không nhân cây khi tải")
	check(copy.day == 2 and copy.minute_of_day == 775 and copy.gate == &"hold" and copy.bonus_fish == 1, "Giờ, ngày, cống và thưởng")
	check(copy.last_utc == UTC + 60 and copy.offline_seconds_used == 7200, "Mốc UTC, hạn mức")
	check(copy.garden.plots[Vector2i(16,13)].progress == 1 and copy.garden.plots[ROOT].tilled, "Tiến độ và đất")
	var good: Dictionary = loaded.snapshot(copy, HERE, Vector2i.UP, UTC)
	check(good.utc == UTC + 60, "Không lùi mốc đã lưu")
	for pair: Array in [["coins",-1], ["coins",1.5], ["coins",true], ["cell",[0,0]], ["facing",[1,1]],
			["items",{"unknown":1}], ["items",{"carrot":-2}], ["day",1], ["gate","drain"],
			["bonus_fish",3], ["offline_seconds_used",28801], ["version",5], ["world","other"],
			["pier_taught",1], ["pier_taught",null],
			["finished",true], ["finished",1], ["elapsed_us", -1], ["elapsed_us",720000001], ["minute",776],
			["plots",null], ["cell",["7",13]], ["gate",false], ["minute",1321], ["items",[]]]:
		var invalid := good.duplicate(true)
		invalid[pair[0]] = pair[1]
		check(not loaded.commit(invalid), "Từ chối %s" % pair[0])
	var duplicate := good.duplicate(true)
	duplicate.plots[0] = duplicate.plots[1]
	check(not loaded.commit(duplicate), "Tọa độ trùng")
	var inconsistent := good.duplicate(true)
	inconsistent.plots[0].locked_yield = 3
	check(not loaded.commit(inconsistent), "Đất trống không có sản lượng")
	check(store_script.new(dir).data.serial == 2, "Từ chối không xoay bản dự phòng")

func _damage() -> void:
	var temp := DirAccess.create_temp("chill-damage")
	var dir := temp.get_current_dir()
	var main := dir.path_join("farm.json")
	var backup := dir.path_join("previous.json")
	var store: RefCounted = store_script.new(dir)
	var s := Session.new(UTC, Callable())
	s.harvest(ROOT)
	store.commit(store.snapshot(s, HERE, Vector2i.UP, UTC))
	s.sell(&"carrot", 3)
	store.commit(store.snapshot(s, HERE, Vector2i.RIGHT, UTC + 1))
	var before := FileAccess.get_file_as_string(backup)
	_write(main, "{")
	store = store_script.new(dir)
	check(store.mode == &"recover" and store.data.utc == UTC, "Đề nghị bản trước đúng giờ")
	check(not store.commit(store.data) and FileAccess.get_file_as_string(main) == "{", "Không tự phục hồi")
	check(store.commit(store.data, true), "Xác nhận phục hồi")
	check(FileAccess.get_file_as_string(backup) == before, "Không đẩy tệp hỏng sang dự phòng")
	store = store_script.new(dir)
	store.restore(s)
	check(s.coins == 40 and s.items.get(&"carrot") == 3 and s.harvest(ROOT) == 0, "KT10 không trộn hai bản")
	var future := JSON.stringify({"version": 99})
	_write(main, future)
	store = store_script.new(dir)
	check(store.mode == &"blocked" and not store.commit(store.snapshot(s,HERE,Vector2i.UP,UTC), true), "Tệp mới hơn khóa ghi")
	check(FileAccess.get_file_as_string(main) == future, "Giữ nguyên tệp mới hơn")
	_write(main, "{")
	_write(backup, "[]")
	store = store_script.new(dir)
	check(store.mode == &"damaged", "Hỏng cả hai")
	var fresh: Dictionary = store.snapshot(Session.new(UTC, Callable()), HERE, Vector2i.UP, UTC)
	check(not store.commit(fresh) and FileAccess.get_file_as_string(backup) == "[]", "Không tự đặt lại")
	check(store.commit(fresh, true) and store_script.new(dir).mode == &"ready", "Tạo mới có xác nhận")
	var preserved: Array[String] = []
	for name in DirAccess.get_files_at(dir):
		if name != "farm.json" and name != "previous.json":
			preserved.append(FileAccess.get_file_as_string(dir.path_join(name)))
	check("{" in preserved and "[]" in preserved, "Cả hai tệp lỗi được giữ riêng")

func _interrupted() -> void:
	var temp := DirAccess.create_temp("chill-interrupt")
	var dir := temp.get_current_dir()
	var s := Session.new(UTC, Callable())
	var store: RefCounted = store_script.new(dir)
	store.commit(store.snapshot(s,HERE,Vector2i.UP,UTC))
	var main := dir.path_join("farm.json")
	var backup := dir.path_join("previous.json")
	var old := FileAccess.get_file_as_string(main)
	s.harvest(ROOT)
	var next: Dictionary = store.snapshot(s,HERE,Vector2i.UP,UTC+1)
	_write(main + ".tmp", JSON.stringify(next))
	check(store_script.new(dir).data.serial == 1, "Bỏ qua tệp tạm chưa xác nhận")
	check(DirAccess.rename_absolute(main, backup) == OK, "Mô phỏng gián đoạn lúc thay bản chính")
	check(store_script.new(dir).mode == &"recover", "Mất bản chính vẫn hỏi phục hồi")
	_write(main, old)
	_write(backup, JSON.stringify({"version":99}))
	check(not store.commit(next) and FileAccess.get_file_as_string(main) == old, "Không ghi đè tệp thay đổi giữa phiên")
	check(store_script.new(dir).mode == &"blocked", "Bảo vệ cả dự phòng mới hơn")
