extends SceneTree
## Hai hướng nước dùng cùng vườn gốc. Mọi lần ghi đều ở thư mục tạm.
const Session := preload("res://farm_session.gd")
const FARM := preload("res://farm.tscn")
const LOW := Vector2i(16,13)
const EMPTY := Vector2i(18,13)
const HIGH := Vector2i(18,8)
const BANK := Vector2i(19,13)
const PIER := Vector2i(10,18)
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", reason)

func _run() -> void:
	var s := Session.new(0, Callable())
	for method in ["gate_preview", "choose_gate", "can_fish"]:
		check(s.has_method(method), "Thiếu " + method)
	check(s.garden.plots[LOW].has_method("surface"), "Thiếu trạng thái mặt đất")
	if failed == 0:
		_branch(Session.new(0, Callable()), &"drain")
		_branch(Session.new(0, Callable()), &"hold")
		_limits(s)
		_drain_controls()
		_controls()
		if DisplayServer.get_name() != "headless":
			await _animation()
	print("WATER failed=", failed)
	quit(1 if failed else 0)

func _branch(s: RefCounted, choice: StringName) -> void:
	var held := choice == &"hold"
	check(not s.choose_gate(choice) and s.can_fish(PIER, Vector2i.DOWN), "Ngày 1 chỉ mở cầu")
	check(s.garden.plots[LOW].surface(1, &"") == &"moist" and s.garden.plots[HIGH].surface(1, &"") == &"dry", "Ẩm và khô ngày 1")
	s.end_day(1)
	check(not s.choose_gate(&"other") and not s.can_fish(BANK, Vector2i.LEFT), "Chưa mở điểm câu ruộng")
	var preview: Dictionary = s.gate_preview()
	check(preview.drain == 4 and preview.hold == 2 and preview.loss == 22 and preview.blocked == 12, "Bảng cống vườn gốc")
	check(s.gate == &"" and s.garden.plots[LOW].surface(2, s.gate) == &"pending", "Xem không khóa")
	check(s.choose_gate(choice) and not s.choose_gate(&"drain") and s.gate == choice, "Chỉ chốt một lần")
	check(s.bonus_fish == 0 and s.coins == 40, "Không phát thưởng khi chốt")
	for plot in s.garden.plots.values():
		var flooded: bool = held and plot.lowland
		check(plot.surface(2, s.gate) == (&"flooded" if flooded else &"moist"), "Đúng mặt đất cả 24 ô")
	check(s.can_fish(PIER, Vector2i.DOWN) and s.can_fish(BANK, Vector2i.LEFT) == held, "Điểm câu theo cống")
	check(not s.can_fish(EMPTY, Vector2i.LEFT) and not s.can_fish(BANK, Vector2i.RIGHT), "Đúng bờ và hướng")
	s.till(EMPTY)
	check(s.sow(EMPTY, &"carrot_seed") != held, "Chỉ xả mới gieo dưới bãi")
	check(s.till(HIGH) and s.sow(HIGH, &"carrot_seed"), "Bờ cao vẫn gieo được")
	s.end_day(2)
	var total: int = s.garden.plots[LOW].locked_yield + s.garden.plots[LOW + Vector2i.RIGHT].locked_yield
	check(total == preview[choice] and s.garden.plots[HIGH].locked_yield == 3, "Kết quả khớp dự báo")
	check(not s.can_fish(PIER, Vector2i.DOWN) and not s.choose_gate(choice), "Khóa sau kết thúc")

func _limits(s: RefCounted) -> void:
	s.till(EMPTY)
	s.sow(EMPTY, &"carrot_seed")
	s.water(EMPTY)
	s.garden.plots[LOW].watered = false
	s.end_day(1)
	var preview: Dictionary = s.gate_preview()
	check(preview.drain == 6 and preview.hold == 5 and preview.loss == 11, "Cây chín và mức sàn không bị tính mất")
	s.choose_gate(&"hold")
	check(s.harvest(EMPTY) == 3 and not s.sow(EMPTY, &"carrot_seed"), "Thu được cây chín khi ngập")
	s = Session.new(0, Callable())
	s.end_day(1)
	s.advance_time(720.0)
	check(not s.choose_gate(&"hold") and s.end_day(2) and s.gate == &"drain", "Đúng 22 giờ tự xả")

func _open(dir: String) -> Node:
	var scene: Node = FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = dir
	root.add_child(scene)
	return scene

func _press(key: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = down
		root.push_input(event, true)

func _drain_controls() -> void:
	var temp := DirAccess.create_temp("chill-drain")
	var scene := _open(temp.get_current_dir())
	scene.cell = Vector2i(30,13)
	scene.facing = Vector2i.RIGHT
	_press(KEY_E)
	_press(KEY_S)
	_press(KEY_ENTER)
	check(scene.session.gate == &"" and scene.panel == "", "Ngày 1 chỉ xem")
	scene._physics_process(720.0)
	scene.cell = Vector2i(30,13)
	scene.facing = Vector2i.RIGHT
	_press(KEY_SPACE)
	check(scene.panel == "", "Dùng dụng cụ không mở bảng chốt cống")
	if scene.panel != "":
		_press(KEY_ESCAPE)
	_press(KEY_E)
	_press(KEY_S)
	_press(KEY_E)
	check(scene.session.gate == &"" and scene.panel == "", "E để sau")
	_press(KEY_E)
	_press(KEY_ENTER)
	check(scene.session.gate == &"drain" and scene.board.plots[LOW].watered, "Quay lại mặc định chọn xả")
	scene.free()
	scene = _open(temp.get_current_dir())
	check(scene.session.gate == &"drain" and scene.board.plots[LOW].watered, "Khôi phục xả và nước cho cây")
	scene.free()

func _animation() -> void:
	var temp := DirAccess.create_temp("chill-rain")
	var scene := _open(temp.get_current_dir())
	scene.set_physics_process(false)
	scene._physics_process(720.0)
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	scene._physics_process(0.15)
	await RenderingServer.frame_post_draw
	check(frame.get_data() != root.get_texture().get_image().get_data(), "Mưa chuyển động trong cùng một phút")
	_press(KEY_TAB)
	await RenderingServer.frame_post_draw
	frame = root.get_texture().get_image()
	scene._physics_process(0.5)
	await RenderingServer.frame_post_draw
	check(frame.get_data() == root.get_texture().get_image().get_data(), "Mở túi dừng cả mưa")
	scene.free()

func _controls() -> void:
	var temp := DirAccess.create_temp("chill-gate")
	var dir := temp.get_current_dir()
	var scene := _open(dir)
	check(scene.has_node("Screen/Rain") and not scene.get_node("Screen/Rain").visible, "Ngày 1 không mưa")
	scene._physics_process(720.0)
	scene.cell = Vector2i(30,13)
	scene.facing = Vector2i.RIGHT
	_press(KEY_E)
	_press(KEY_S)
	scene._physics_process(50.0)
	_press(KEY_ESCAPE)
	check(scene.panel == "" and scene.session.gate == &"" and scene.session.minute_of_day == 360, "Hủy bảng không mất giờ")
	var blocker := dir.path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi")
	_press(KEY_E)
	_press(KEY_DOWN)
	_press(KEY_ENTER)
	check(scene.save_message != "" and scene.session.gate == &"", "Ghi lỗi trả lại quyền chọn")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn")
	_press(KEY_ENTER)
	scene.free()
	scene = _open(dir)
	_press(KEY_E)
	_press(KEY_UP)
	_press(KEY_ENTER)
	check(scene.has_node("Screen/Rain") and scene.get_node("Screen/Rain").visible and scene.session.gate == &"hold" and scene.panel == "", "Mở lại mưa và cống đã khóa")
	check(scene.get_node("Screen/Overlay")._detail(EMPTY).contains("Ngập") and scene.get_node("Screen/Overlay")._detail(HIGH).contains("Đủ ẩm"), "Chữ trạng thái trên cả đất trống")
	scene.cell = BANK
	scene.facing = Vector2i.LEFT
	_press(KEY_3)
	_press(KEY_SPACE)
	check(scene.session.get("line") != null and scene.session.line.field and scene.session.coins == 40, "Nhận đúng điểm câu, chưa bắt cá")
	scene.free()
