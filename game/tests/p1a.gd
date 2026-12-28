extends SceneTree
## Thử menu và lịch dài trong thư mục riêng, không nhập vườn cũ.
const FARM := preload("res://farm.tscn")
const Data := preload("res://save_data.gd")
const LOW := Vector2i(16, 13)
const BED := Vector2i(16, 11)
var failed := 0
var temp := DirAccess.create_temp("chill-p1a")
var dir := temp.get_current_dir()
var now := 1_900_000_000
var scene: Node

func check(ok: bool, why: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", why)

func _initialize() -> void:
	call_deferred("_run")

func _open() -> void:
	if scene:
		scene.free()
	scene = FARM.instantiate()
	check(scene.save_dir == "user://farm-p1b", "Thư mục thử P1b tách khỏi P1a")
	scene.save_dir = dir
	scene.utc_now = func() -> int: return now
	root.add_child(scene)
	scene.set_physics_process(false)

func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func _sleep() -> void:
	_key(KEY_E)
	scene.cell = BED
	scene.facing = Vector2i.UP
	_key(KEY_E)
	check(scene.panel == "Giường", "Vào nhà và mở giường")
	check(scene.get_node("Screen/Overlay/Dialogs/Home/Row1/Name").text == "Ngủ đến sáng mai", "Không kết thúc vườn sau đêm 2")
	_key(KEY_S)
	_key(KEY_ENTER)

func _run() -> void:
	_open()
	check(scene.has_node("Screen/StartMenu") and scene.get_node("Screen/StartMenu").visible, "Khởi động ở menu")
	scene._physics_process(720.0)
	check(scene.session.day == 1 and scene.session.minute_of_day == 360, "Menu không chạy lịch")
	if scene.has_node("Screen/StartMenu"):
		_play()
		_reload_and_reset()
		_hold()
		_recovery()
	scene.free()
	print("P1A failed=", failed)
	quit(1 if failed else 0)

var expected_balance := 0

func _play() -> void:
	check(scene.get_node("Screen/StartMenu/Card/Keys").text.contains("Thoát"), "Esc thoát ở menu chính")
	check(scene.get_node("Screen/StartMenu/Card/Continue").disabled, "Không tiếp tục khi chưa có save")
	_key(KEY_ENTER)
	check(not scene.get_node("Screen/StartMenu").visible and scene.session.coins == 40 and scene.board.plots.size() == 24, "Vườn mới")
	_sleep()
	check(scene.session.day == 2 and scene.get_node("Screen/Rain").visible, "Mưa ngày 2")
	_sleep()
	var s: RefCounted = scene.session
	check(s.day == 3 and s.playable and scene.panel == "" and s.gate == &"" and s.drain_reason == &"", "Sáng 3 chơi được")
	check(not scene.get_node("Screen/Rain").visible and s.weather in ["Trời êm", "Hạn"] and not s.choose_gate(&"hold"), "Ngày 3 không mưa liên tiếp")
	expected_balance = 40 + 4 * s.sell_price(&"cabbage")
	check(s.harvest(LOW) == 2 and s.harvest(LOW + Vector2i.RIGHT) == 2 and s.sell(&"cabbage", 4) and s.coins == expected_balance, "Xả rồi bán 4 bắp")
	check(s.sow(LOW, &"carrot_seed") and (s.weather == "Hạn" or s.water(LOW)), "Gieo và tưới sau mưa")
	scene._physics_process(720.0)
	check(s.day == 4 and s.garden.plots[LOW].locked_yield == 3, "Ngày 4 chín đúng vụ")
	_open()
	_key(KEY_ENTER)
	s = scene.session
	check(s.day == 4 and s.coins == expected_balance and s.harvest(LOW) == 3, "Tiếp tục ngày 4")
	for day in range(5, 30):
		if day in [8, 22]:
			_sleep()
		else:
			scene._physics_process(720.0)
		check(s.day == day and s.playable and s.minute_of_day == 360, "Lịch ngày %d" % day)
		check(s.raining == scene.get_node("Screen/Rain").visible and s.gate == &"", "Hiệu ứng mưa và cống ngày mới")
		var season := "Xuân"
		if day >= 8 and day <= 14:
			season = "Hạ"
		elif day >= 15 and day <= 21:
			season = "Thu"
		elif day >= 22 and day <= 28:
			season = "Đông"
		check(s.season == season and scene.get_node("Screen/Overlay/HUD/Clock/Day").text.contains(season), "Mùa ngày %d" % day)
	check(s.get("month") == 2 and s.get("day_of_month") == 1, "Ngày 29 là ngày 1 tháng 2")

func _reload_and_reset() -> void:
	var file := dir.path_join("farm.json")
	var saved := FileAccess.get_file_as_string(file)
	var backup := FileAccess.get_file_as_string(dir.path_join("previous.json"))
	var record: Dictionary = JSON.parse_string(saved)
	check(record.version == Data.P1A_VERSION and record.day == 29 and not record.finished, "Lưu P1a phiên bản mới")
	now += 14400
	_open()
	_key(KEY_S)
	_key(KEY_ENTER)
	check(scene.get_node("Screen/StartMenu/Card/Keys").text.contains("Hủy"), "Esc hủy đặt lại")
	_key(KEY_ESCAPE)
	check(scene.get_node("Screen/StartMenu").visible and FileAccess.get_file_as_string(file) == saved, "Hủy chơi mới không ghi")
	check(FileAccess.get_file_as_string(dir.path_join("previous.json")) == backup, "Không xoay dự phòng khi hủy")
	_open()
	_key(KEY_ENTER)
	check(scene.session.day == 29 and scene.session.coins == expected_balance and scene.session.offline_seconds_used == 14400, "Nghỉ không đổi ngày")
	_open()
	_key(KEY_S)
	_key(KEY_ENTER)
	_key(KEY_ENTER)
	check(scene.get_node("Screen/StartMenu").visible and scene.session.day == 1, "Enter mặc định chọn hủy")
	_key(KEY_S)
	_key(KEY_ENTER)
	_key(KEY_S)
	var blocker := dir.path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi tạm")
	_key(KEY_ENTER)
	check(scene.get_node("Screen/StartMenu").visible and JSON.parse_string(FileAccess.get_file_as_string(file)).day == 29, "Lỗi đặt lại giữ save")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn")
	_open()
	_key(KEY_S)
	_key(KEY_ENTER)
	_key(KEY_S)
	_key(KEY_ENTER)
	check(not scene.get_node("Screen/StartMenu").visible and scene.session.day == 1 and scene.session.coins == 40, "Xác nhận tạo lại")
	_open()
	_key(KEY_ENTER)
	check(scene.session.day == 1 and scene.session.items == {&"carrot_seed": 2}, "Mở lại đúng vườn mới")

func _hold() -> void:
	scene._physics_process(720.0)
	var s: RefCounted = scene.session
	check(s.choose_gate(&"hold"), "Giữ nước")
	s.bonus_fish = 2
	s.coins = 50
	var blocker := dir.path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi sang ngày 3")
	scene._physics_process(720.0)
	check(scene.save_message != "" and s.day == 2 and s.gate == &"hold", "Ghi lỗi giữ ngày và cống")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn")
	_key(KEY_ENTER)
	check(s.day == 3 and s.coins == 50 and s.bonus_fish == 0 and s.gate == &"", "Thử lại không nhân thưởng")
	check(s.harvest(LOW) == 1 and s.harvest(LOW + Vector2i.RIGHT) == 1, "Giữ nước còn 2 bắp")

func _recovery() -> void:
	var path := dir.path_join("farm.json")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{")
	file.close()
	_open()
	check(scene.get_node("Screen/StartMenu/Card/New").disabled, "Không đặt lại trước khi xem dự phòng")
	_key(KEY_ENTER)
	check(scene.save_message != "" and FileAccess.get_file_as_string(path) == "{", "Chờ xác nhận khôi phục")
	_key(KEY_ENTER)
	check(scene.session.day == 2 and scene.save_message == "", "Khôi phục ngày 2 từ dự phòng")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	for change in [{"version": Data.P1A_VERSION + 1}, {"world": "home"}]:
		var other := JSON.stringify(data.merged(change, true))
		file = FileAccess.open(path, FileAccess.WRITE)
		file.store_string(other)
		file.close()
		_open()
		_key(KEY_ENTER)
		check(scene.get_node("Screen/StartMenu/Card/Continue").disabled and scene.get_node("Screen/StartMenu/Card/New").disabled, "Khóa bản không tương thích")
		check(FileAccess.get_file_as_string(path) == other, "Không ghi đè vườn lạ")
