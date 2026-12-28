extends SceneTree
## G05, KT02, KT04, KT07, KT09. Thử giờ và kết quả cố định trước khi thử ngẫu nhiên.
const Session := preload("res://farm_session.gd")
const FARM := preload("res://farm.tscn")
const PIER := Vector2i(10,18)
const BANK := Vector2i(19,13)
const UTC := 1800000000
var failed := 0
var species := 0
var rolls := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		printerr("FAIL ", why)
		failed += 1

func _roll(low: int, high: int) -> int:
	rolls += 1
	if low == 2 and high == 5:
		return 2
	check(low == 0 and high == 1, "Hai loài cùng cơ hội")
	return species

func _run() -> void:
	var s := Session.new(UTC, _roll)
	check(s.has_method("cast_line"), "Chưa thả được cần")
	check(s.has_method("finish_cast"), "Chưa xử lý kết quả")
	check(s.get("pier_taught") == false, "Thiếu cờ hướng dẫn")
	if failed == 0:
		_rules(s)
		_field(Session.new(UTC, _roll))
		_ticks(Session.new(UTC, _roll))
		_from_zero()
		_field_day(false)
		_field_day(true)
		_mixed_spots()
		_reward_retry()
	var probe: Node = FARM.instantiate()
	check(probe.has_method("_resolve_cast"), "Cảnh chưa nhận kết quả câu")
	probe.free()
	if failed == 0:
		species = 1
		_controls()
		_late()
		_cancel_at_night()
		_retry()
		_random()
		if DisplayServer.get_name() != "headless":
			await _visual()
	print("FISHING failed=", failed)
	quit(1 if failed else 0)

func _rules(s: RefCounted) -> void:
	check(not s.cast_line(BANK, Vector2i.LEFT) and rolls == 0, "Không thả ở bãi chưa ngập")
	check(s.cast_line(PIER, Vector2i.DOWN) and not s.cast_line(PIER, Vector2i.DOWN), "Chỉ một phao")
	check(s.line.guided and not s.line.field and s.finish_cast() == &"", "Chưa được nhận cá")
	s.line.cancel()
	check(s.finish_cast() == &"cancel" and not s.pier_taught and not s.items.has(&"perch"), "Hủy giữ hướng dẫn")
	s.cast_line(PIER, Vector2i.DOWN)
	s.line.hook()
	s.line.advance(2.0)
	check(s.line.biting and s.line.result == &"", "Lượt đầu giật sớm vẫn chờ được cá")
	s.line.advance(1.5)
	check(s.finish_cast() == &"perch" and s.pier_taught, "Lượt đầu được hỗ trợ thành công")
	check(s.finish_cast() == &"" and s.items.get(&"perch") == 1, "Không nhận hai lần")
	s.cast_line(PIER, Vector2i.DOWN)
	s.line.advance(1.999)
	s.line.hook()
	check(s.finish_cast() == &"early", "Giật sớm trượt ngay")
	s.cast_line(PIER, Vector2i.DOWN)
	s.line.advance(3.5)
	s.line.hook()
	check(s.finish_cast() == &"late" and s.items[&"perch"] == 1, "Đúng hạn đóng cửa sổ giật")
	species = 1
	for time in [2.01, 3.499]:
		s.cast_line(PIER, Vector2i.DOWN)
		s.line.advance(time)
		s.line.hook()
		check(s.finish_cast() == &"miss" and not s.items.has(&"crucian"), "Kim ngoài vùng xanh %s" % time)
	s.cast_line(PIER, Vector2i.DOWN)
	s.line.advance(2.85)
	s.line.hook()
	s.line.cancel()
	check(s.finish_cast() == &"crucian" and s.items.get(&"crucian") == 1, "Giật trong vùng xanh chỉ nhận một lần")
	check(s.coins == 40 and s.bonus_fish == 0, "Cá vào túi, không cộng tiền")

func _ticks(s: RefCounted) -> void:
	s.pier_taught = true
	s.cast_line(PIER, Vector2i.DOWN)
	for tick in 120:
		s.line.advance(1.0 / 60)
	check(s.line.biting, "Phao chìm ở đúng bước 120")
	for tick in 90:
		s.line.advance(1.0 / 60)
	check(s.finish_cast() == &"late", "Hết cửa sổ giật đúng bước 210")

func _field(s: RefCounted) -> void:
	s.end_day(1)
	s.choose_gate(&"hold")
	check(s.cast_line(BANK, Vector2i.LEFT) and s.line.field and not s.line.guided, "Không hỗ trợ ở bờ ruộng")
	s.line.advance(3.5)
	check(s.finish_cast() == &"late" and not s.items.has(&"crucian"), "Hụt ở bãi không nhận cá")
	s.cast_line(BANK, Vector2i.LEFT)
	s.line.advance(s.line.target_time)
	s.line.hook()
	check(s.finish_cast() == &"crucian" and not s.pier_taught and s.coins == 45, "Cá ruộng được thưởng, không dùng hướng dẫn cầu")
	check(s.finish_cast() == &"" and s.bonus_fish == 1 and s.coins == 45, "Không nhận thưởng hai lần cho một cá")
	s.coins = Session.MAX_INT - 4
	s.cast_line(BANK, Vector2i.LEFT)
	s.line.advance(s.line.target_time)
	s.line.hook()
	check(s.finish_cast() == &"wallet_full" and s.coins == Session.MAX_INT - 4 and s.bonus_fish == 1 and s.items[&"crucian"] == 1, "Không tràn ví hoặc nhận lẻ cá khi ví đầy")
	s.advance_time(720.0)
	check(not s.cast_line(PIER, Vector2i.DOWN), "Không mở lượt mới sau 22 giờ")

func _open(dir: String, now: int = UTC) -> Node:
	var scene: Node = FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = dir
	scene.utc_now = func() -> int: return now
	scene.session.random_int = _roll
	root.add_child(scene)
	scene.set_physics_process(false)
	return scene

func _pier(scene: Node) -> void:
	scene.cell = PIER
	scene.facing = Vector2i.DOWN
	scene.get_node("Farmer").position = PIER * 16
	_press(KEY_3)

func _key(code: Key, down: bool, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	event.echo = echo
	root.push_input(event, true)

func _press(code: Key) -> void:
	_key(code,true)
	_key(code,false)

func _bank(scene: Node) -> void:
	scene.cell = BANK
	scene.facing = Vector2i.LEFT
	_press(KEY_3)

func _catch(scene: Node, kind: int) -> void:
	species = kind
	_press(KEY_SPACE)
	scene._physics_process(scene.session.line.target_time)
	_press(KEY_SPACE)

func _shop(scene: Node, row: int) -> void:
	scene.cell = Vector2i(7,13)
	scene.facing = Vector2i.UP
	_press(KEY_E)
	for i in row:
		_press(KEY_DOWN)

func _from_zero() -> void:
	for kind in [0,1]:
		var temp := DirAccess.create_temp("chill-zero")
		var scene := _open(temp.get_current_dir())
		scene.session.coins = 0
		scene.session.items.clear()
		_pier(scene)
		_catch(scene, kind)
		var fish := &"perch" if kind == 0 else &"crucian"
		check(scene.session.coins == 0 and scene.session.items.get(fish) == 1, "KT02 câu miễn phí từ túi trống")
		_shop(scene, 2 + kind)
		_press(KEY_RIGHT)
		_press(KEY_ENTER)
		_press(KEY_ESCAPE)
		check(scene.session.items.get(fish) == 1 and scene.session.coins == 0, "Không bán quá số cá")
		_shop(scene, 2 + kind)
		_press(KEY_ENTER)
		check(scene.session.items.is_empty() and scene.session.coins == 8, "KT02 bán một cá ở sạp")
		_shop(scene, 4)
		_press(KEY_ENTER)
		scene.free()
		scene = _open(temp.get_current_dir())
		check(scene.session.coins == 0 and scene.session.items == {&"carrot_seed": 1}, "KT02 mở lại đủ một hạt")
		scene.free()

func _field_day(rest: bool) -> void:
	var temp := DirAccess.create_temp("chill-field")
	var dir := temp.get_current_dir()
	var scene := _open(dir)
	scene._physics_process(720.0)
	scene.session.choose_gate(&"hold")
	_bank(scene)
	_catch(scene, 0)
	check(scene.session.coins == 45 and scene.session.bonus_fish == 1 and scene.notice.contains("+5 xu"), "Cá đầu cộng 5 xu và báo thưởng")
	var now := UTC
	if rest:
		scene.free()
		now += 14400
		scene = _open(dir, now)
		check(scene.session.gate == &"hold" and scene.session.coins == 45 and scene.session.bonus_fish == 1, "KT07 giữ lượt qua 4 giờ")
		_bank(scene)
	_catch(scene, 1)
	check(scene.session.coins == 50 and scene.session.bonus_fish == 2, "Hai loài dùng chung hạn mức")
	_catch(scene, 0)
	check(not scene.notice.contains("+5 xu") and scene.session.coins == 50, "Cá thứ ba không có thưởng")
	scene.cell = Vector2i(8,8)
	scene.facing = Vector2i.UP
	_press(KEY_E)
	scene.cell = Vector2i(16,11)
	scene.get_node("Farmer").position = scene.cell * 16
	_press(KEY_E)
	_press(KEY_DOWN)
	_press(KEY_ENTER)
	scene.free()
	scene = _open(dir, now)
	var s: RefCounted = scene.session
	check(s.finished and s.coins == 50 and s.bonus_fish == 2 and s.items.get(&"perch") == 2 and s.items.get(&"crucian") == 1, "KT04 và KT07 đủ 3 cá, 50 xu sau ngủ và tải")
	check(s.garden.plots[Vector2i(16,13)].locked_yield + s.garden.plots[Vector2i(17,13)].locked_yield == 2, "Hai bắp cải, không phạt lại")
	scene.free()

func _mixed_spots() -> void:
	var temp := DirAccess.create_temp("chill-spots")
	var dir := temp.get_current_dir()
	var scene := _open(dir)
	scene._physics_process(720.0)
	scene.session.choose_gate(&"hold")
	_bank(scene)
	_catch(scene, 1)
	_press(KEY_SPACE)
	_press(KEY_ESCAPE)
	_press(KEY_SPACE)
	_press(KEY_SPACE)
	_pier(scene)
	_catch(scene, 1)
	_shop(scene, 3)
	_press(KEY_RIGHT)
	_press(KEY_ENTER)
	scene.free()
	scene = _open(dir)
	check(scene.session.bonus_fish == 1 and scene.session.coins == 61 and not scene.session.items.has(&"crucian"), "Hủy, hụt, cầu và bán hai cá không đổi lượt thưởng")
	_bank(scene)
	_catch(scene, 0)
	check(scene.session.coins == 66 and scene.session.bonus_fish == 2, "Sau bán và tải chỉ còn một lần thưởng")
	scene.free()

func _reward_retry() -> void:
	var temp := DirAccess.create_temp("chill-bonus-save")
	var dir := temp.get_current_dir()
	var blocker := dir.path_join("farm.json.tmp")
	var scene := _open(dir)
	scene._physics_process(720.0)
	scene.session.choose_gate(&"hold")
	_bank(scene)
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi cá ruộng")
	_catch(scene, 0)
	check(scene.save_message != "" and scene.session.coins == 40 and scene.session.bonus_fish == 0 and not scene.session.items.has(&"perch"), "Hoàn tác cá, ví, lượt khi lỗi ghi")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn")
	_press(KEY_ENTER)
	_press(KEY_ENTER)
	check(scene.session.coins == 45 and scene.session.bonus_fish == 1 and scene.session.items.get(&"perch") == 1, "Thử lại đúng một lần")
	scene.session.active_seconds = 719.9
	_catch(scene, 0)
	scene.free()
	scene = _open(dir)
	check(scene.session.finished and scene.session.coins == 50 and scene.session.bonus_fish == 2 and scene.session.items.get(&"perch") == 2, "Cá thưởng đúng 22 giờ ghi cùng kết quả")
	scene.free()

func _controls() -> void:
	var temp := DirAccess.create_temp("chill-pier")
	var dir := temp.get_current_dir()
	var scene := _open(dir)
	_pier(scene)
	_press(KEY_SPACE)
	_press(KEY_D)
	_press(KEY_1)
	_press(KEY_E)
	check(scene.cell == PIER and scene.tool == 2 and scene.panel == "", "Cố định điểm thả và cần")
	_press(KEY_TAB)
	scene._physics_process(5.0)
	_press(KEY_ESCAPE)
	check(scene.session.line.elapsed == 0.0 and scene.session.active_seconds == 0.0, "Túi dừng cả phao và lịch")
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	scene._physics_process(4.0)
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	scene._physics_process(120.0)
	check(scene.session.line.elapsed == 0.0, "Mất tiêu điểm, quay lại không nhảy giờ")
	_press(KEY_ESCAPE)
	check(scene.panel == "" and scene.session.line == null, "Esc hủy riêng lượt câu")
	_press(KEY_SPACE)
	scene._physics_process(2.0)
	_key(KEY_SPACE,true)
	_key(KEY_SPACE,true,true)
	_key(KEY_SPACE,false)
	check(scene.session.items.get(&"crucian") == 1 and scene.session.line == null, "Nhấn giữ sau khi chìm được đúng một cá")
	scene.free()
	scene = _open(dir)
	_press(KEY_3)
	_key(KEY_SPACE,true)
	scene._physics_process(2.1)
	_key(KEY_SPACE,true,true)
	check(scene.session.pier_taught and scene.session.line.biting, "Giữ từ lúc thả và phím lặp không giật hộ")
	scene._physics_process(1.4)
	_key(KEY_SPACE,false)
	check(scene.session.line == null and scene.session.items[&"crucian"] == 1, "Hết hạn mất cá")
	_press(KEY_SPACE)
	_press(KEY_SPACE)
	check(scene.session.line == null and scene.notice.contains("sớm"), "Có lý do giật sớm")
	_press(KEY_SPACE)
	scene._physics_process(1.0)
	check(scene._save(), "Lưu khi phao đang chờ")
	scene.free()
	scene = _open(dir)
	check(scene.session.line == null and scene.session.pier_taught and scene.session.items[&"crucian"] == 1, "Không khôi phục lượt dở")
	scene.free()

func _late() -> void:
	var temp := DirAccess.create_temp("chill-last")
	var dir := temp.get_current_dir()
	var scene := _open(dir)
	_pier(scene)
	scene.session.active_seconds = 719.9
	_press(KEY_SPACE)
	scene._physics_process(0.1)
	check(scene.session.day == 1 and scene.session.minute_of_day == 1320 and scene.session.line != null, "KT09 chờ lượt cũ tại 22 giờ")
	_press(KEY_TAB)
	scene._physics_process(10.0)
	_press(KEY_ESCAPE)
	scene._physics_process(1.9)
	_press(KEY_SPACE)
	check(scene.session.day == 2 and scene.session.minute_of_day == 360 and scene.session.items.get(&"crucian") == 1, "Cá và ngày mới cùng được ghi")
	scene.free()
	scene = _open(dir)
	check(scene.session.pier_taught and scene.session.items.get(&"crucian") == 1, "Mở lại còn cá lúc 22 giờ")
	_pier(scene)
	scene.session.active_seconds = 719.5
	_press(KEY_SPACE)
	scene._physics_process(3.5)
	check(scene.session.finished and scene.session.items[&"crucian"] == 1, "Hụt lúc 22 giờ đêm 2 kết thúc một lần")
	scene.free()

func _cancel_at_night() -> void:
	var temp := DirAccess.create_temp("chill-cancel")
	var scene := _open(temp.get_current_dir())
	_pier(scene)
	scene.session.active_seconds = 719.9
	_press(KEY_SPACE)
	scene._physics_process(2.25)
	_press(KEY_ESCAPE)
	check(scene.session.day == 2 and not scene.session.pier_taught and not scene.session.items.has(&"crucian"), "Hủy khi cắn lúc 22 giờ vẫn về nhà, không có cá")
	scene.free()

func _retry() -> void:
	for late in [false,true]:
		var temp := DirAccess.create_temp("chill-fish-save")
		var dir := temp.get_current_dir()
		var blocker := dir.path_join("farm.json.tmp")
		var scene := _open(dir)
		_pier(scene)
		if late:
			scene.session.active_seconds = 719.0
		check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi")
		_press(KEY_SPACE)
		scene._physics_process(2.0)
		_press(KEY_SPACE)
		check(scene.save_message != "" and not scene.session.pier_taught and not scene.session.items.has(&"crucian") and scene.session.day == 1, "Lỗi lưu hoàn tác cả cá, hướng dẫn, ngày")
		check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn")
		_press(KEY_ENTER)
		_press(KEY_ENTER)
		check(scene.session.items.get(&"crucian") == 1 and scene.session.pier_taught and scene.session.day == (2 if late else 1), "Thử lại không nhận hai lần")
		scene.free()

func _random() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1105
	var s: RefCounted = Session.new(UTC, rng.randi_range)
	for i in 60:
		s.cast_line(PIER, Vector2i.DOWN)
		check(s.line.wait_seconds >= 2 and s.line.wait_seconds <= 5, "Khoảng chờ ngẫu nhiên")
		s.line.advance(s.line.target_time)
		s.line.hook()
		s.finish_cast()
	check(s.items.get(&"perch", 0) + s.items.get(&"crucian", 0) == 60 and s.items.has(&"perch") and s.items.has(&"crucian"), "Hai loài trong 60 lượt")

func _visual() -> void:
	var temp := DirAccess.create_temp("chill-fishing-ui")
	var scene := _open(temp.get_current_dir())
	_pier(scene)
	_press(KEY_SPACE)
	scene._physics_process(0.2)
	await RenderingServer.frame_post_draw
	var waiting := root.get_texture().get_image()
	scene._physics_process(2.0)
	await RenderingServer.frame_post_draw
	var biting := root.get_texture().get_image()
	var scale_px := roundi(waiting.get_width() / 640.0)
	var pond := Rect2i(193 * scale_px, 290 * scale_px, 50 * scale_px, 40 * scale_px)
	check(waiting.get_region(pond).get_data() != biting.get_region(pond).get_data(), "Phao thay đổi trên mặt nước khi cắn câu")
	var hints := Rect2i(0,334 * scale_px,640 * scale_px,26 * scale_px)
	check(waiting.get_region(hints).get_data() != biting.get_region(hints).get_data(), "Phân biệt bằng chữ khi tắt tiếng")
	_press(KEY_ESCAPE)
	scene.cell = Vector2i(11,19)
	scene.get_node("Farmer").position = scene.cell * 16
	_press(KEY_LEFT)
	_press(KEY_SPACE)
	check(scene.session.line != null, "Câu được từ mép phải cầu")
	await RenderingServer.frame_post_draw
	var left := Rect2i(112 * scale_px,290 * scale_px,40 * scale_px,40 * scale_px)
	var side := root.get_texture().get_image()
	check(side.get_region(left).get_data() != waiting.get_region(left).get_data(), "Nhìn trái ở mép cầu thì thả phao về bên trái")
	_press(KEY_ESCAPE)
	scene._physics_process(720.0)
	scene.session.choose_gate(&"hold")
	_bank(scene)
	var detail: Label = scene.get_node("Screen/Overlay/HUD/Hints/Detail")
	var counter := Rect2i(Vector2i(detail.global_position) * scale_px, Vector2i(detail.size) * scale_px)
	_press(KEY_SPACE)
	await RenderingServer.frame_post_draw
	check(detail.text.contains("Còn 2 lượt"), "Bắt đầu với hai lượt thưởng")
	var first := root.get_texture().get_image().get_region(counter)
	scene._physics_process(scene.session.line.target_time)
	_press(KEY_SPACE)
	_press(KEY_SPACE)
	await RenderingServer.frame_post_draw
	var second := root.get_texture().get_image().get_region(counter)
	check(detail.text.contains("Còn 1 lượt"), "Một lượt thưởng sau con đầu")
	check(first.get_data() != second.get_data(), "Bảng câu ruộng cập nhật số lượt thưởng còn lại")
	scene.free()
