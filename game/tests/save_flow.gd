extends SceneTree
## Kiểm tra giao dịch thật khi hệ thống tệp từ chối ghi.
const FARM := preload("res://farm.tscn")
const CARROT := Vector2i(16, 8)
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", reason)

func _key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		root.push_input(event, true)

func _run() -> void:
	var temp := DirAccess.create_temp("chill-flow")
	var scene: Node = FARM.instantiate()
	if temp == null or scene.get("save_dir") == null:
		check(false, "Chưa thể mô phỏng lỗi ghi an toàn")
		scene.free()
		quit(1)
		return
	var dir := temp.get_current_dir()
	var main := dir.path_join("farm.json")
	var blocker := main + ".tmp"
	scene.session.continuous = false
	scene.save_dir = dir
	root.add_child(scene)
	scene.cell = Vector2i(15,8)
	scene.facing = Vector2i.RIGHT
	scene._physics_process(59.0)
	check(not FileAccess.file_exists(main), "Không ghi mỗi khung")
	scene._physics_process(1.0)
	check(FileAccess.file_exists(main), "Lưu vị trí ở giây 60")
	scene._physics_process(60.0)
	var before := FileAccess.get_file_as_string(main)
	check(FileAccess.file_exists(dir.path_join("previous.json")) and scene.session.minute_of_day == 520, "Đứng yên vẫn lưu giờ hoạt động")
	_key(KEY_TAB)
	scene._physics_process(60.0)
	_key(KEY_ESCAPE)
	check(FileAccess.get_file_as_string(main) == before, "Khi lịch dừng không xoay dự phòng")
	scene.session.last_utc = 1700000000
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn mở tệp tạm")
	_key(KEY_E)
	scene._physics_process(0.65)
	check(scene.session.last_utc == 1700000000, "Ghi lỗi không đổi mốc UTC đã xác nhận")
	check(scene.panel != "" and scene.board.plots[CARROT].locked_yield == 3 and not scene.session.items.has(&"carrot"), "Ghi lỗi chưa mất cây")
	_key(KEY_ENTER)
	_key(KEY_D)
	check(scene.panel != "" and FileAccess.get_file_as_string(main) == before, "Thử lại khi còn lỗi và khóa thao tác")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ thư mục chặn rỗng")
	_key(KEY_ENTER)
	check(scene.panel == "" and scene.session.items.get(&"carrot") == 3 and scene.board.plots[CARROT].crop == &"", "Thử lại đúng một lần")
	scene.cell = Vector2i(7,13)
	scene.facing = Vector2i.UP
	_key(KEY_E)
	_key(KEY_RIGHT)
	_key(KEY_RIGHT)
	_key(KEY_ENTER)
	check(scene.session.coins == 58, "Bán sau thử lại")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn lần mua")
	_key(KEY_E)
	_key(KEY_UP)
	_key(KEY_ENTER)
	check(scene.session.coins == 58 and not scene.session.items.has(&"cabbage_seed"), "Không mất tiền khi lỗi ghi")
	_key(KEY_ESCAPE)
	check(scene.panel == "" and scene.session.coins == 58, "Hủy thay đổi lỗi")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn")
	scene.free()
	var file := FileAccess.open(main, FileAccess.WRITE)
	file.store_string("{")
	file.close()
	scene = FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = dir
	root.add_child(scene)
	_key(KEY_E)
	check(scene.panel != "" and FileAccess.get_file_as_string(main) == "{", "Không tự nạp dự phòng bằng E")
	_key(KEY_ENTER)
	check(scene.panel == "" and scene.session.coins == 40 and scene.session.items.get(&"carrot") == 3, "Phục hồi giao dịch trước")
	check(scene.cell == Vector2i(15,8) and scene.facing == Vector2i.RIGHT, "Vị trí trước khi bán")
	check(scene.board.plots[CARROT].crop == &"" and scene.get_node("Ground").board == scene.board, "Cảnh khớp vườn đã phục hồi")
	scene.free()
	file = FileAccess.open(main, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": 5}))
	file.close()
	scene = FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = dir
	root.add_child(scene)
	_key(KEY_ENTER)
	_key(KEY_E)
	scene._physics_process(61.0)
	check(scene.panel != "" and FileAccess.get_file_as_string(main) == JSON.stringify({"version": 5}), "Phiên bản mới hơn chặn chơi và tự lưu")
	scene.free()
	print("SAVE_FLOW failed=", failed)
	quit(1 if failed else 0)
