extends SceneTree
## KT04 và KT10. Ba vườn dùng chung thư mục gốc tạm, không mở dữ liệu người chơi.
const FARM := preload("res://farm.tscn")
const Session := preload("res://farm_session.gd")
const Data := preload("res://save_data.gd")
const Store := preload("res://save_store.gd")
const HOME := Vector2i(8, 8)
const UTC := 1800000000
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", reason)

func _run() -> void:
	_reasons()
	_trials()
	_recovery()
	if DisplayServer.get_name() != "headless":
		await _display()
	print("RESULTS failed=", failed)
	quit(1 if failed else 0)

func _reasons() -> void:
	for reason in ["manual", "night", "rest"]:
		var s := Session.new(UTC, Callable())
		s.end_day(1)
		if reason == "manual":
			s.choose_gate(&"drain")
		elif reason == "rest":
			s.apply_rest(UTC + 14400)
		s.end_day(2)
		var data := Data.capture(s, HOME, Vector2i.UP, UTC, 1)
		check(data.get("drain_reason") == reason and Data.valid(data), "Ghi lý do xả " + reason)
		var copy := Session.new(0, Callable())
		Data.apply(data, copy)
		check(copy.get("drain_reason") == StringName(reason), "Đọc lý do " + reason)
		data.erase("drain_reason")
		Data.apply(data, copy)
		check(Data.valid(data) and copy.get("drain_reason") == &"unknown", "Bản cũ không suy đoán lý do")
		data.drain_reason = "invalid"
		check(not Data.valid(data), "Từ chối lý do lạ")
		data.drain_reason = "rest"
		data.gate = "hold"
		check(not Data.valid(data), "Không gắn lý do xả cho Giữ")

func _open(dir: String, now: int = UTC) -> Node:
	var scene := FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = dir
	scene.utc_now = func() -> int: return now
	root.add_child(scene)
	return scene

func _press(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func _tap(point: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = down
		root.push_input(event, true)

func _files(dir: String) -> Array:
	var files := []
	for name in ["farm.json", "previous.json"]:
		var path := dir.path_join(name)
		files.append(FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else null)
	return files

func _trials() -> void:
	var temp := DirAccess.create_temp("chill-results")
	var dir := temp.get_current_dir()
	var empty := dir.path_join("trial-empty")
	var full := dir.path_join("trial-full")
	var scene := _open(dir)
	scene._physics_process(720.0)
	scene.session.choose_gate(&"hold")
	scene.session.items[&"perch"] = 2
	scene.session.items[&"crucian"] = 1
	scene.session.bonus_fish = 2
	scene.session.coins = 50
	scene._physics_process(720.0)
	var original := _files(dir)
	var dialogs := scene.get_node("Screen/Overlay/Dialogs")
	_tap(dialogs.get_node("Results/Submit").get_global_rect().get_center())
	if not scene.get("trial_menu"):
		check(false, "Mở menu thử từ bảng kết quả")
		scene.free()
		return
	check(not dialogs.get_node("Trials/Right").get_rect().intersects(dialogs.get_node("Trials/Close").get_rect()), "Ngày không bị nút Trở lại che")
	_tap(dialogs.get_node("Trials/Close").get_global_rect().get_center())
	check(scene.session.finished and not scene.trial_menu, "Hủy menu về kết quả")
	_press(KEY_ENTER)
	_tap(dialogs.get_node("Trials/Row0").get_global_rect().get_center())
	check(scene.in_trial and scene.session.day == 2 and scene.session.minute_of_day == 360 and scene.session.gate == &"", "Bắt đầu sáng mưa")
	check(scene.session.items == {&"carrot_seed": 2} and scene.session.coins == 40 and scene.session.bonus_fish == 0, "Không sao chép tài sản chính")
	check(scene.session.gate_preview().drain == 0 and scene.session.gate_preview().blocked == 12, "Bãi trống")
	for plot in scene.board.plots.values():
		if plot.lowland:
			check(not plot.tilled and plot.crop == &"", "Đất trống chưa xới")
	scene.cell = Vector2i(30, 13)
	scene.facing = Vector2i.RIGHT
	_press(KEY_E)
	_press(KEY_S)
	_press(KEY_ENTER)
	scene.cell = Vector2i(19,13)
	scene.facing = Vector2i.LEFT
	scene.session.random_int = func(a: int, _b: int) -> int: return a
	_press(KEY_3)
	_press(KEY_SPACE)
	scene._physics_process(scene.session.line.target_time)
	_press(KEY_SPACE)
	scene._physics_process(60.0)
	check(scene.session.coins == 45 and scene.session.bonus_fish == 1, "Thưởng chỉ vào mẫu trống")
	_press(KEY_ESCAPE)
	_tap(dialogs.get_node("Message/Return").get_global_rect().get_center())
	check(scene.trial_menu and not scene.in_trial and scene.session.coins == 50, "Tạm dừng, lưu và trở về menu")
	var empty_saved := _files(empty)
	check(empty_saved[0] != null and empty_saved[1] != null, "Mẫu trống có lưu và dự phòng")
	_press(KEY_S)
	_press(KEY_ENTER)
	check(scene.in_trial and scene.session.gate_preview().drain == 24 and scene.session.gate_preview().hold == 12, "Bãi đầy dự báo 24 hoặc 12 bắp")
	check(scene.session.coins == 40 and scene.session.gate == &"" and scene.session.bonus_fish == 0, "Mẫu đầy độc lập")
	scene._physics_process(60.0)
	scene.free()
	scene = _open(dir, UTC + 14400)
	check(scene.session.finished and scene.session.coins == 50 and scene.session.bonus_fish == 2, "Mở lại đúng kết quả chính")
	_press(KEY_ENTER)
	_press(KEY_S)
	_press(KEY_ENTER)
	check(scene.session.gate == &"drain" and scene.session.drain_reason == &"rest" and scene.session.minute_of_day == 440, "Mẫu đầy tiếp tục đúng giờ, tự xả khi nghỉ")
	scene._physics_process(720.0)
	check(scene.session.finished and scene.session.gate_preview().drain == 24, "Chín đủ 24 bắp sau khi nghỉ")
	dialogs = scene.get_node("Screen/Overlay/Dialogs")
	var replay: Vector2 = dialogs.get_node("Results/Submit").get_global_rect().get_center()
	_tap(replay)
	check(scene.restart_trial and not dialogs.get_node("Results/Submit").get_global_rect().has_point(replay), "Nhấp đúp không thể xóa lượt thử")
	_tap(dialogs.get_node("Results/Close").get_global_rect().get_center())
	check(scene.session.finished and scene.in_trial, "Hủy chơi lại giữ kết quả mẫu")
	_press(KEY_ENTER)
	_press(KEY_ENTER)
	check(scene.session.playable and scene.session.gate == &"" and scene.session.minute_of_day == 360, "Xác nhận thử lại cùng mẫu")
	scene.session.choose_gate(&"hold")
	scene._physics_process(720.0)
	check(scene.session.gate_preview().hold == 12 and _files(empty) == empty_saved, "Giữ cho 12 bắp, không chạm mẫu trống")
	var full_saved := _files(full)
	_press(KEY_ESCAPE)
	_press(KEY_W)
	_press(KEY_ENTER)
	check(scene.session.gate == &"hold" and scene.session.coins == 45 and scene.session.items.get(&"perch") == 1, "Mẫu trống giữ cá và tiền qua lần mở")
	check(scene.session.bonus_fish == 1 and scene.session.minute_of_day == 443, "Không nhận lại thưởng hoặc chạy lịch khi nghỉ")
	scene._physics_process(720.0)
	_press(KEY_ESCAPE)
	_press(KEY_ESCAPE)
	check(scene.session.finished and not scene.in_trial and scene.session.coins == 50 and scene.session.items.get(&"crucian") == 1, "Trở về kết quả KT04")
	check(_files(dir) == original and _files(full) == full_saved, "KT10 giữ nguyên từng byte hai tệp chính và mẫu đầy")
	check(Store.new(empty).mode == &"blocked", "Vườn chính từ chối dữ liệu của mẫu")
	scene.free()

func _recovery() -> void:
	var temp := DirAccess.create_temp("chill-trial-retry")
	var dir := temp.get_current_dir()
	var scene := _open(dir)
	scene._physics_process(720.0)
	scene._physics_process(720.0)
	var original := _files(dir)
	_press(KEY_ENTER)
	if not scene.get("trial_menu"):
		check(false, "Thiếu đường phục hồi mẫu")
		scene.free()
		return
	var path := dir.path_join("trial-empty/farm.json")
	var blocker := path + ".tmp"
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi mẫu")
	_press(KEY_ENTER)
	check(scene.save_message != "" and _files(dir) == original, "Lỗi tạo mẫu không chạm kết quả chính")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn ghi mẫu")
	_press(KEY_ENTER)
	check(scene.session.playable and scene.in_trial, "Thử lại đúng vườn")
	scene._physics_process(60.0)
	scene.free()
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{")
	file.close()
	scene = _open(dir)
	_press(KEY_ENTER)
	_press(KEY_ENTER)
	check(scene.save_message != "" and FileAccess.get_file_as_string(path) == "{", "Hỏi trước khi phục hồi")
	_press(KEY_ESCAPE)
	check(scene.trial_menu and not scene.in_trial, "Từ chối phục hồi về menu")
	_press(KEY_ENTER)
	_press(KEY_ENTER)
	check(scene.session.playable and scene.session.minute_of_day == 360 and scene.session.gate_preview().drain == 0, "Phục hồi mẫu trống")
	check(_files(dir) == original, "Phục hồi không đổi tệp chính")
	scene.free()

func _display() -> void:
	var temp := DirAccess.create_temp("chill-result-view")
	var scene := _open(temp.get_current_dir())
	scene.set_physics_process(false)
	scene._physics_process(720.0)
	scene._physics_process(720.0)
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image().get_data()
	_press(KEY_ENTER)
	await RenderingServer.frame_post_draw
	var menu := root.get_texture().get_image().get_data()
	check(menu != frame, "Có hiển thị menu thử lại")
	_press(KEY_S)
	await RenderingServer.frame_post_draw
	check(menu != root.get_texture().get_image().get_data(), "Hiện lựa chọn bãi đầy")
	_press(KEY_ENTER)
	_press(KEY_ESCAPE)
	_press(KEY_E)
	check(scene.save_message.contains("xả"), "Cảnh báo tự xả khi rời mẫu")
	if scene.save_message != "":
		_press(KEY_ESCAPE)
		check(scene.session.playable and scene.save_message == "", "Hủy rời mẫu để chọn nước")
		_press(KEY_ESCAPE)
		_press(KEY_E)
		_press(KEY_ENTER)
	check(scene.trial_menu and not scene.in_trial, "Xác nhận lưu về menu")
	_press(KEY_ESCAPE)
	await RenderingServer.frame_post_draw
	check(frame == root.get_texture().get_image().get_data(), "Trả lại đúng hình kết quả gốc")
	scene.free()
