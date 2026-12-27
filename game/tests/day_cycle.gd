extends SceneTree
## KT03, phần lịch KT09 và mở lại kết quả. Không đổi giờ máy.
const Session := preload("res://farm_session.gd")
const Store := preload("res://save_store.gd")
const FARM := preload("res://farm.tscn")
const HOME := Vector2i(8, 8)
const LOW := Vector2i(16, 13)
const HIGH := Vector2i(17, 8)
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", reason)

func _run() -> void:
	var s := Session.new(100, Callable())
	if s.has_method("advance_time") and s.has_method("end_day"):
		_clock(s)
		_crops()
		_rollover_error()
		_full_day()
		_manual_drain()
	else:
		check(false, "Thiếu đồng hồ và chuyển ngày")
	_scene_flow()
	print("DAY_CYCLE failed=", failed)
	quit(1 if failed else 0)

func _clock(s: RefCounted) -> void:
	s.advance_time(-1.0)
	check(s.minute_of_day == 360, "Không lùi giờ")
	for i in 2700:
		s.advance_time(1.0 / 60.0)
	check(s.minute_of_day == 420, "45 giây hoạt động được đúng 1 giờ")
	s.advance_time(674.875)
	check(s.minute_of_day == 1319 and s.day == 1, "Trước 22 giờ vẫn ở ngày 1")
	var temp := DirAccess.create_temp("chill-clock")
	var dir := temp.get_current_dir()
	var store := Store.new(dir)
	check(store.commit(store.snapshot(s, HOME, Vector2i.UP, 105)), "Ghi phần phút lẻ")
	var copy: RefCounted = Session.new(0, Callable())
	Store.new(dir).restore(copy)
	check(not copy.advance_time(0.124) and copy.minute_of_day == 1319, "Không kết ngày sớm khi tải")
	check(copy.advance_time(0.001) and copy.minute_of_day == 1320, "Chạm đúng 720 giây sau tải")
	check(not copy.buy(&"carrot_seed",1), "22 giờ ngừng nhận giao dịch")
	check(copy.end_day(1) and not copy.end_day(1), "Ngủ trùng hạn chỉ chuyển một lần")
	check(copy.minute_of_day == 360 and copy.day == 2 and not copy.finished, "Sáng ngày mưa đúng 06:00")
	check(copy.advance_time(720.0) and copy.end_day(2), "Hết ngày 2")
	check(copy.finished and not copy.advance_time(45.0) and not copy.end_day(2), "Kết quả không mở ngày chơi thứ ba")

func _crops() -> void:
	var s: RefCounted = Session.new(100, Callable())
	s.offline_seconds_used = 14400
	s.garden.plots[LOW].rest_seconds = 7200
	s.till(HIGH)
	s.sow(HIGH, &"carrot_seed")
	s.water(HIGH)
	s.end_day(1)
	check(s.weather == "Mưa lớn" and s.gate == &"" and s.offline_seconds_used == 0, "Ngày mới chưa chọn cống, làm mới hạn mức")
	check(s.garden.plots[LOW].rest_seconds == 7200 and not s.garden.plots[LOW].watered, "Giữ giờ lẻ, bỏ nước ngày trước")
	check(s.harvest(HIGH) == 3, "Cà rốt đủ ẩm chín sau ngủ")
	s.end_day(2)
	check(s.gate == &"drain" and s.coins == 40 and not s.items.has(&"cabbage"), "Mặc định xả, không tự bán hay thu")
	check(s.garden.plots[LOW].locked_yield == 2 and s.garden.plots[Vector2i(17,13)].locked_yield == 2, "KT03 đủ 4 bắp")
	check(not s.till(Vector2i(18,8)) and not s.sow(HIGH, &"carrot_seed") and s.harvest(LOW) == 0 and not s.sell(&"carrot",1), "Khóa thế giới ở kết quả")
	s = Session.new(100, Callable())
	s.buy(&"cabbage_seed",1)
	s.till(HIGH)
	s.sow(HIGH, &"cabbage_seed")
	s.end_day(1)
	check(s.garden.plots[HIGH].watered and s.garden.plots[HIGH].missed_days == 1, "Xét khô trước khi mưa cấp nước")
	s.gate = &"hold"
	s.end_day(2)
	check(s.gate == &"hold" and s.garden.plots[LOW].locked_yield == 1, "Không ghi đè hướng đã chọn")

func _open(dir: String) -> Node:
	var scene: Node = FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = dir
	root.add_child(scene)
	return scene

func _bed(scene: Node) -> void:
	if not scene.get_node("Interior").visible:
		_press(KEY_E)
		scene.cell = Vector2i(16,11)
		scene.facing = Vector2i.UP
		scene.get_node("Farmer").position = scene.cell * 16
	_press(KEY_E)
	check(scene.panel == "Giường", "Giường mở lịch")

func _manual_drain() -> void:
	var temp := DirAccess.create_temp("chill-manual-drain")
	var scene := _open(temp.get_current_dir())
	for day in [1, 2]:
		if day == 2:
			for x in [16,17]:
				check(scene.board.plots[Vector2i(x,13)].progress == 1, "KT03 bắp cải 1/2 trước khi xả")
			scene.cell = Vector2i(30,13)
			scene.facing = Vector2i.RIGHT
			_press(KEY_E)
			_press(KEY_ENTER)
			check(scene.session.drain_reason == &"manual", "KT03 tự chọn Xả")
			scene.cell = HOME
			scene.facing = Vector2i.UP
		_bed(scene)
		_press(KEY_DOWN)
		_press(KEY_ENTER)
	var count: int = scene.board.plots[LOW].locked_yield + scene.board.plots[LOW + Vector2i.RIGHT].locked_yield
	check(scene.session.finished and count == 4 and count * Session.SELL[&"cabbage"] == 44, "KT03 bốn bắp trị giá 44 xu")
	check(scene.session.coins == 40 and not scene.session.items.has(&"cabbage"), "KT03 rau còn trên luống, ví giữ 40 xu")
	scene.free()

func _press(key: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = down
		root.push_input(event, true)

func _scene_flow() -> void:
	var temp := DirAccess.create_temp("chill-sleep")
	var dir := temp.get_current_dir()
	var scene := _open(dir)
	_press(KEY_TAB)
	scene._physics_process(45.0)
	_press(KEY_ESCAPE)
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	scene._physics_process(45.0)
	_press(KEY_E)
	check(scene.session.minute_of_day == 360 and scene.panel == "", "Dừng khi mở túi hoặc mất tiêu điểm")
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	scene._physics_process(3600.0)
	check(scene.session.minute_of_day == 360 and scene.session.day == 1, "Không cộng khoảng nhảy khi trở lại")
	scene._physics_process(45.0)
	check(scene.session.minute_of_day == 420, "Chạy lại sau khi lấy tiêu điểm")
	_bed(scene)
	_press(KEY_DOWN)
	scene._physics_process(60.0)
	_press(KEY_ESCAPE)
	check(scene.session.day == 1 and scene.session.minute_of_day == 420, "Lịch dừng đồng hồ, hủy không ngủ")
	_bed(scene)
	_press(KEY_DOWN)
	_press(KEY_ENTER)
	_press(KEY_ENTER)
	check(scene.session.day == 2 and scene.session.minute_of_day == 360, "Ngủ sớm tại giường")
	for x in [16,17]:
		check(scene.board.plots[Vector2i(x,13)].progress == 1, "Bắp cải 1/2 sáng mưa")
	scene.free()
	scene = _open(dir)
	check(scene.session.day == 2 and scene.board.plots[LOW].progress == 1, "Tải sáng mưa không lớn lần nữa")
	scene.cell = Vector2i(15,8)
	scene._physics_process(719.99)
	_press(KEY_A)
	scene._physics_process(0.01)
	_press(KEY_ENTER)
	check(scene.panel != "" and scene.cell == HOME and scene.target() == "", "22 giờ giữa bước về nhà và khóa kết quả")
	scene.free()
	scene = _open(dir)
	_press(KEY_E)
	_press(KEY_D)
	_press(KEY_TAB)
	scene._physics_process(720.0)
	check(scene.panel != "" and scene.cell == HOME and scene.board.plots[LOW].locked_yield == 2 and scene.session.coins == 40, "Mở lại kết quả không chơi tiếp")
	scene.free()

func _rollover_error() -> void:
	var temp := DirAccess.create_temp("chill-retry")
	var dir := temp.get_current_dir()
	var blocker := dir.path_join("farm.json.tmp")
	var scene := _open(dir)
	scene.cell = Vector2i(15,8)
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi cuối ngày")
	scene._physics_process(720.0)
	check(scene.save_message != "" and scene.session.day == 1 and scene.board.plots[LOW].progress == 0, "Không công bố ngày mới nếu chưa lưu")
	_press(KEY_ENTER)
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn ghi")
	_press(KEY_ENTER)
	check(scene.session.day == 2 and scene.cell == HOME and scene.board.plots[LOW].progress == 1, "Thử lại đúng một lần")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi kết quả")
	_bed(scene)
	_press(KEY_DOWN)
	_press(KEY_ENTER)
	_press(KEY_ESCAPE)
	check(not scene.session.finished and scene.session.gate == &"" and scene.board.plots[LOW].progress == 1, "Hủy ngủ khi lưu lỗi giữ ngày 2 và cống")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn kết quả")
	_bed(scene)
	_press(KEY_DOWN)
	_press(KEY_ENTER)
	check(scene.session.finished and scene.panel != "", "Ngủ sớm đêm 2 vào kết quả")
	scene.free()

func _full_day() -> void:
	var temp := DirAccess.create_temp("chill-day")
	var dir := temp.get_current_dir()
	var scene := _open(dir)
	for i in 43200:
		scene._physics_process(1.0 / 60.0)
	check(scene.session.day == 2 and scene.session.minute_of_day == 360, "43.200 bước vật lý chuyển đúng một ngày")
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	scene.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	scene.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	scene._physics_process(0.1)
	scene._physics_process(45.0)
	check(scene.session.minute_of_day == 360, "Máy thức lại khi đang ở ứng dụng khác vẫn dừng lịch")
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	scene.free()
