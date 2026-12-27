extends SceneTree
## KT05–08 dùng đồng hồ giả và thư mục tạm, không thay đổi giờ máy.
const Session := preload("res://farm_session.gd")
const Store := preload("res://save_store.gd")
const FARM := preload("res://farm.tscn")
const UTC := 1800000000
const HOUR := 3600
const LOW := Vector2i(16,13)
const OTHER := Vector2i(17,13)
const HIGH := Vector2i(17,8)
const HOME := Vector2i(8,8)
var failed := 0
var now := UTC

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, reason: String) -> void:
	if not ok:
		printerr("FAIL ", reason)
		failed += 1

func _run() -> void:
	var s := Session.new(UTC, Callable())
	check(s.has_method("apply_rest"), "Thiếu xử lý giờ nghỉ")
	check(s.has_method("drain_after"), "Thiếu dự báo xả khi nghỉ")
	var scene: Node = FARM.instantiate()
	check(scene.get("utc_now") is Callable, "Cảnh chưa nhận nguồn giờ thử")
	scene.free()
	if failed == 0:
		_before_rain(s)
		_rain(Session.new(UTC, Callable()), false)
		_rain(Session.new(UTC, Callable()), true)
		_hold(Session.new(UTC, Callable()))
		_limit(Session.new(UTC, Callable()))
		_care(Session.new(UTC, Callable()))
		_high_only(Session.new(UTC, Callable()))
		_save_flow()
		_recover()
		_boundary()
		_reopen_after_rest()
	print("OFFLINE failed=", failed)
	quit(1 if failed else 0)

func _before_rain(s: RefCounted) -> void:
	s.apply_rest(UTC + 8*HOUR)
	check(s.garden.plots[LOW].locked_yield == 2 and s.garden.plots[OTHER].locked_yield == 2, "KT05 hai bước trước mưa")
	check(s.offline_seconds_used == 8*HOUR and s.day == 1 and s.minute_of_day == 360, "Hạn mức chung, không trôi lịch")
	s.end_day(1)
	check(s.drain_after() == 0 and s.choose_gate(&"hold"), "Cây chín không tự xả")
	s.end_day(2)
	var last: int = s.last_utc
	s.apply_rest(UTC + 100*HOUR)
	check(s.last_utc == last and s.garden.plots[LOW].locked_yield == 2, "Kết quả đóng không tính giờ")

func _rain(s: RefCounted, reverse: bool) -> void:
	s.end_day(1)
	if reverse:
		var order: Array = s.garden.plots.keys()
		order.reverse()
		var plots: Dictionary = s.garden.plots.duplicate()
		s.garden.plots.clear()
		for p: Vector2i in order:
			s.garden.plots[p] = plots[p]
	check(s.drain_after() == 4*HOUR and s.gate == &"", "Chỉ xem cảnh báo")
	s.apply_rest(UTC + 2*HOUR)
	check(s.gate == &"" and s.drain_after() == 2*HOUR, "KT06 hai giờ chưa chốt")
	s.apply_rest(UTC + 4*HOUR - 1)
	check(s.gate == &"" and s.drain_after() == 1, "Chưa đủ một giây")
	s.apply_rest(UTC + 4*HOUR)
	check(s.gate == &"drain" and s.day == 2 and s.garden.plots[LOW].locked_yield + s.garden.plots[OTHER].locked_yield == 4, "KT06 chín đúng hạn, không phụ thuộc thứ tự")
	check(s.drain_after() == 0 and s.offline_seconds_used == 4*HOUR and s.coins == 40, "Không xả lại, không bán rau")

func _hold(s: RefCounted) -> void:
	s.end_day(1)
	s.choose_gate(&"hold")
	s.bonus_fish = 1
	s.coins = 45
	s.apply_rest(UTC + 4*HOUR)
	check(s.gate == &"hold" and s.bonus_fish == 1 and s.coins == 45, "KT07 giữ cống và lượt thưởng")
	s.end_day(2)
	for p in [LOW, OTHER]:
		check(s.garden.plots[p].locked_yield == 1 and s.garden.plots[p].missed_days == 1, "KT07 không phạt lại")

func _limit(s: RefCounted) -> void:
	s.apply_rest(UTC)
	s.apply_rest(UTC-60)
	check(s.last_utc == UTC and s.offline_seconds_used == 0, "Mốc lùi hoặc bằng")
	s.apply_rest(UTC + 2*HOUR)
	s.till(HIGH)
	s.sow(HIGH, &"carrot_seed")
	s.apply_rest(UTC + 4*HOUR)
	check(s.garden.plots[LOW].progress == 1 and s.garden.plots[HIGH].rest_seconds == 2*HOUR, "KT08 giờ riêng của từng vụ")
	s.apply_rest(UTC + 9*HOUR)
	check(s.garden.plots[HIGH].locked_yield == 2 and s.garden.plots[HIGH].rest_seconds == 0, "Khô khi chín, bỏ phần dư")
	s.harvest(HIGH)
	s.sow(HIGH, &"carrot_seed")
	s.apply_rest(UTC + 9*HOUR)
	s.apply_rest(UTC + 10*HOUR)
	check(s.last_utc == UTC + 10*HOUR and s.offline_seconds_used == 8*HOUR and s.garden.plots[HIGH].rest_seconds == 0, "Trần 8 giờ, bỏ phần vượt trần")
	s.end_day(1)
	s.apply_rest(UTC + 10*HOUR)
	check(s.offline_seconds_used == 0, "Sang ngày không nhận lại thời gian đã bỏ")

func _care(s: RefCounted) -> void:
	var p: RefCounted = s.garden.plots[LOW]
	p.watered = false
	s.apply_rest(UTC + 5*HOUR)
	check(p.progress == 1 and p.care_day == 0 and p.missed_days == 0 and s.water(LOW), "Lớn dở vẫn chăm được")
	s.end_day(1)
	check(p.locked_yield == 2 and p.rest_seconds == 0, "Chăm sau khi mở lại")
	s = Session.new(UTC, Callable())
	s.apply_rest(UTC + 2*HOUR)
	s.end_day(1)
	check(s.drain_after() == 2*HOUR, "Giờ lẻ qua đêm")
	s.offline_seconds_used = 7*HOUR
	check(s.drain_after() == 0, "Không cảnh báo nếu trần không cho phép chín")

func _high_only(s: RefCounted) -> void:
	s.end_day(1)
	s.till(HIGH)
	s.sow(HIGH, &"carrot_seed")
	s.garden.plots[HIGH].rest_seconds = HOUR
	s.apply_rest(UTC + 3*HOUR)
	check(s.garden.plots[HIGH].locked_yield == 3 and s.gate == &"", "Chỉ bờ cao chín không xả")

func _open(dir: String) -> Node:
	var scene: Node = FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = dir
	scene.utc_now = func() -> int: return now
	root.add_child(scene)
	return scene

func _press(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func _seed(dir: String) -> void:
	var s := Session.new(UTC, Callable())
	s.end_day(1)
	var store := Store.new(dir)
	check(store.commit(store.snapshot(s, HOME, Vector2i.UP, UTC)), "Tạo ngày mưa")

func _reopen_after_rest() -> void:
	for hours in [2, 4, 8, 9]:
		var temp := DirAccess.create_temp("chill-rest-days")
		var dir := temp.get_current_dir()
		now = UTC
		var scene := _open(dir)
		if hours <= 4:
			scene._physics_process(720.0)
		else:
			check(scene._save(), "Ghi vườn ngày 1")
		scene.free()
		now += hours * HOUR
		scene = _open(dir)
		var s: RefCounted = scene.session
		match hours:
			2:
				check(s.day == 2 and s.gate == &"" and s.drain_after() == 2*HOUR, "KT06 nghỉ riêng 2 giờ, cống chưa chốt")
			4:
				check(s.day == 2 and s.gate == &"drain" and scene.notice.contains("xả") and s.gate_preview().drain == 4, "KT06 nghỉ riêng 4 giờ, báo tự xả")
			8:
				check(s.end_day(1) and s.choose_gate(&"hold") and s.end_day(2), "KT05 giữ được sau khi chín")
				check(s.garden.plots[LOW].locked_yield + s.garden.plots[OTHER].locked_yield == 4, "KT05 đủ bốn bắp sau đêm 2")
			9:
				var saved: Dictionary = Store.new(dir).data
				check(s.offline_seconds_used == 8*HOUR and s.last_utc == now, "KT08 nghỉ riêng 9 giờ, chỉ nhận 8 giờ")
				for i in 3:
					scene.free()
					scene = _open(dir)
					check(Store.new(dir).data == saved and scene.session.offline_seconds_used == 8*HOUR, "KT08 mở lại không nhận trùng")
		scene.free()

func _save_flow() -> void:
	var temp := DirAccess.create_temp("chill-offline")
	var dir := temp.get_current_dir()
	_seed(dir)
	now = UTC
	var scene := _open(dir)
	scene._close_requested()
	check(scene.save_message.contains("4 giờ") and scene.save_message.contains("xả") and scene.session.gate == &"", "Cảnh báo bằng thời lượng nghỉ, tránh nhầm giờ trong ngày")
	_press(KEY_ESCAPE)
	check(scene.panel == "" and scene.session.gate == &"", "Quay lại để tự chọn")
	scene.free()
	now += 4*HOUR
	var blocker := dir.path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn lưu giờ nghỉ")
	scene = _open(dir)
	_press(KEY_E)
	scene._physics_process(60.0)
	check(scene.save_message != "" and scene.session.last_utc == UTC and scene.session.gate == &"" and scene.session.offline_seconds_used == 0, "Lỗi ghi hoàn tác, khóa thế giới")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn")
	_press(KEY_ENTER)
	check(scene.session.gate == &"drain" and scene.notice.contains("xả") and scene.session.last_utc == now, "Thử lại và giải thích tự xả")
	scene.free()
	var serial: int = Store.new(dir).data.serial
	scene = _open(dir)
	check(scene.session.offline_seconds_used == 4*HOUR and scene.session.garden.plots[LOW].locked_yield == 2 and scene.notice == "", "Tải lại ngay không cộng trùng")
	check(Store.new(dir).data.serial == serial, "Không xoay bản dự phòng khi không có thay đổi")
	scene.free()

func _recover() -> void:
	var temp := DirAccess.create_temp("chill-offline-backup")
	var dir := temp.get_current_dir()
	_seed(dir)
	check(DirAccess.rename_absolute(dir.path_join("farm.json"), dir.path_join("previous.json")) == OK, "Chỉ còn dự phòng")
	now = UTC + 9*HOUR
	var scene := _open(dir)
	_press(KEY_ENTER)
	check(scene.session.gate == &"drain" and scene.session.last_utc == now and scene.session.offline_seconds_used == 8*HOUR, "Dự phòng xử lý đúng một lần sau xác nhận")
	scene.free()

func _tick() -> int:
	now += 1
	return now

func _boundary() -> void:
	var temp := DirAccess.create_temp("chill-boundary")
	var dir := temp.get_current_dir()
	_seed(dir)
	now = UTC + 4*HOUR - 2
	var scene: Node = FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = dir
	scene.utc_now = _tick
	root.add_child(scene)
	check(scene.session.last_utc == UTC + 4*HOUR - 1 and scene.session.gate == &"", "Mốc lưu khớp chính xác số giây được cộng")
	scene.free()
	now = UTC + 4*HOUR
	scene = _open(dir)
	check(scene.session.gate == &"drain" and scene.session.offline_seconds_used == 4*HOUR, "Không mất giây khi ghi đúng ranh giới")
	scene.free()
