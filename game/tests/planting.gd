extends SceneTree
const FARM := preload("res://farm.tscn")
const P := Vector2i(16, 9)
var failed := 0
var scene: Node
var temp := DirAccess.create_temp("chill-plant")

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", reason)

func _open() -> void:
	if scene != null:
		scene.free()
	scene = FARM.instantiate()
	scene.session.continuous = false
	scene.save_dir = temp.get_current_dir()
	root.add_child(scene)

func _press(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		root.push_input(event, true)

func _run() -> void:
	_open()
	scene.cell = Vector2i(16,10)
	scene.facing = Vector2i.UP
	_press(KEY_1)
	_press(KEY_SPACE)
	scene._physics_process(0.65)
	check(scene.board.plots[P].tilled and scene.panel == "", "1 + Space cuốc ô phía trước")
	_open()
	check(scene.board.plots[P].tilled and scene.cell == Vector2i(16,10), "Mở lại sau cuốc")
	_press(KEY_E)
	_press(KEY_DOWN)
	_press(KEY_ENTER)
	check(scene.panel != "" and scene.session.items.get(&"carrot_seed") == 2, "Thiếu hạt bắp cải, giữ bảng chọn")
	_press(KEY_ESCAPE)
	_press(KEY_E)
	_press(KEY_SPACE)
	_press(KEY_ESCAPE)
	check(scene.panel == "" and scene.board.plots[P].crop == &"", "Hủy gieo giữ luống trống")
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi thử")
	_press(KEY_E)
	_press(KEY_ENTER)
	scene._physics_process(0.65)
	check(scene.save_message != "" and scene.board.plots[P].crop == &"" and scene.session.items.get(&"carrot_seed") == 2, "Lỗi lưu trả lại hạt")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn ghi")
	_press(KEY_ENTER)
	_open()
	check(scene.session.items.get(&"carrot_seed") == 1 and scene.board.plots[P].crop == &"carrot", "Thử lại chỉ trừ một hạt, mở lại sau gieo")
	var above := Color.BLACK
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		above = _above_plot()
	_press(KEY_2)
	_press(KEY_SPACE)
	_press(KEY_SPACE)
	scene._physics_process(0.65)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		check(_above_plot() == above, "Dấu tưới hàng dưới không che cây ở ô phía trên")
	_open()
	check(scene.board.plots[P].watered and scene.session.items.get(&"carrot_seed") == 1, "Mở lại sau tưới")
	check(scene.session.buy(&"cabbage_seed", 1), "Chuẩn bị hạt thứ hai")
	scene.cell = Vector2i(17,10)
	_press(KEY_1)
	_press(KEY_SPACE)
	scene._physics_process(0.65)
	_press(KEY_E)
	_press(KEY_DOWN)
	_press(KEY_ENTER)
	scene._physics_process(0.65)
	_open()
	check(scene.board.plots[Vector2i(17,9)].crop == &"cabbage" and not scene.session.items.has(&"cabbage_seed"), "Gieo đúng hạt đã chọn")
	scene.free()
	print("PLANTING failed=", failed)
	quit(1 if failed else 0)

func _above_plot() -> Color:
	var frame := root.get_texture().get_image()
	return frame.get_pixelv(Vector2i(Vector2(264,138) * (frame.get_width() / 640.0)))
