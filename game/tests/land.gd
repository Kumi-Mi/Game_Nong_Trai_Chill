extends SceneTree
## Đi xuyên luống, mục tiêu, bản lưu và các lớp Godot chỉnh trực tiếp.
const FARM := preload("res://farm.tscn")
const Data := preload("res://save_data.gd")
const START := Vector2i(8,8)
const RIPE := Vector2i(16,8)
const NEXT := Vector2i(17,8)
const DIRECTIONS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
var temp := DirAccess.create_temp("chill-land")
var scene: Node
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		failed += 1
		if failed < 14:
			printerr("FAIL ", why)

func _key(code: Key, turn := false) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.shift_pressed = turn
		event.pressed = down
		root.push_input(event, true)

func _load_scene() -> void:
	if scene:
		scene.free()
	scene = FARM.instantiate()
	scene.save_dir = temp.get_current_dir()
	scene.utc_now = func() -> int: return 200

func _start() -> void:
	root.add_child(scene)
	scene.set_physics_process(false)
	_key(KEY_ENTER)
	scene.session.quick.slots = scene.session.Quick.TOOLS.duplicate()

func _run() -> void:
	_load_scene()
	var layers := scene.has_node("Ground/Rules/Elevation") and scene.has_node("Ground/Rules/Obstacles") and scene.has_node("Ground/Rules/Protected")
	check(layers, "Thiếu ba lớp quy hoạch")
	var plot: Sprite2D = scene.get_node("Ground/Plots/Plot_16_8")
	check(plot.scene_file_path == "res://plot.tscn", "Cần scene luống mẫu")
	_start()
	check(scene.board.can_walk(RIPE), "Đi được lên cà rốt chín")
	_key(KEY_D, true)
	check(scene.cell == START and scene.facing == Vector2i.RIGHT, "Shift+D chỉ quay mặt")
	if layers and plot.scene_file_path == "res://plot.tscn":
		_shift_key()
		_layout()
		if DisplayServer.get_name() != "headless":
			await _borders()
		_walk()
		_edits()
	scene.free()
	print("LAND failed=", failed)
	quit(1 if failed else 0)

func _shift_key() -> void:
	for down in [true, false]:
		var shift := InputEventKey.new()
		shift.keycode = KEY_SHIFT
		shift.pressed = down
		Input.parse_input_event(shift)
		Input.flush_buffered_events()
		if down:
			_key(KEY_DOWN)
			scene._physics_process(0.25)
	check(scene.cell == START and scene.facing == Vector2i.DOWN, "Giữ Shift riêng rồi nhấn hướng")

func _layout() -> void:
	check(not scene.get_node("Ground/Rules").visible, "Ẩn quy hoạch khi chơi")
	var land: RefCounted = scene.board.land
	check(not land.is_low(Vector2i(14,11)) and land.is_low(Vector2i(14,12)), "Bãi thấp từ hàng 12")
	check(land.is_reserved(Vector2i(19,13)) and land.is_reserved(Vector2i(13,11)), "Bảo vệ bờ câu và đường")
	for p in [Vector2i(7,6),Vector2i(8,11),Vector2i(15,6),Vector2i(25,4),Vector2i(32,14),Vector2i(30,18),Vector2i(26,18),Vector2i(10,19),Vector2i(31,13)]:
		check(not scene.board.can_walk(p), "Vật cản %s" % p)
	for p in [Vector2i(10,18),Vector2i(11,18),Vector2i(11,19),Vector2i(17,10),Vector2i(22,10),Vector2i(17,12),Vector2i(22,12)]:
		check(scene.board.can_walk(p), "Lối đi %s" % p)
	var reached := {START: true}
	var pending: Array[Vector2i] = [START]
	while not pending.is_empty():
		var p := pending.pop_back() as Vector2i
		for dir: Vector2i in DIRECTIONS:
			var next := p + dir
			if not reached.has(next) and scene._can_step(p, dir):
				reached[next] = true
				pending.append(next)
	check(reached.size() == 332 + 171 + 19 - land.edge_trees.size(), "Các ô mới còn lối đi, thực tế %d" % reached.size())
	var low := 0
	for p: Vector2i in scene.board.plots:
		var view: Sprite2D = scene.get_node("Ground/Plots/Plot_%d_%d" % [p.x,p.y])
		check(view.scene_file_path == "res://plot.tscn" and view.position == Vector2(p * 16), "Đúng instance %s" % p)
		check(view.has_node("Basket") and view.has_node("Pulse") and view.has_node("Border"), "Scene đủ viền và hoạt ảnh")
		check(reached.has(p) and scene.board.plots[p].lowland == (p.y >= 12), "Đi xuyên đúng cao độ %s" % p)
		low += int(scene.board.plots[p].lowland)
	check(low == 12 and scene.board.plots.size() == 24, "Giữ 12 cao và 12 thấp")
	var basket: Sprite2D = scene.get_node("Ground/Plots/Plot_16_8/Basket")
	var y := basket.position.y
	scene._physics_process(0.45)
	check(basket.visible and basket.position.y != y, "Giỏ chuyển động")
	_key(KEY_TAB)
	y = basket.position.y
	scene._physics_process(0.4)
	check(basket.position.y == y, "Giỏ dừng khi mở túi")
	_key(KEY_ESCAPE)

func _borders() -> void:
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	var scale := frame.get_width() / 640.0
	for p in [Vector2i(271,128),Vector2i(272,128),Vector2i(288,128),Vector2i(256,144),Vector2i(303,143),Vector2i(272,159)]:
		var pixel := frame.get_pixelv(Vector2i((root.canvas_transform * Vector2(p)) * scale))
		check(pixel.r > pixel.g, "Đứt viền luống ở %s" % p)

func _walk() -> void:
	_key(KEY_D)
	scene._physics_process(0.1)
	_key(KEY_W, true)
	scene._physics_process(0.15)
	check(scene.cell == START + Vector2i.RIGHT and scene.facing == Vector2i.UP, "Quay sau khi bước xong, không bước thêm")
	for i in 8:
		_key(KEY_D)
		scene._physics_process(0.25)
	check(scene.cell == NEXT and scene.board.plots[RIPE].locked_yield == 3, "Đi xuyên cây không thu hoặc giẫm hỏng")
	_key(KEY_LEFT, true)
	check(scene.cell == NEXT and scene.target() == "Bờ cao", "Shift+trái nhắm cây kế bên")
	_key(KEY_E)
	scene._physics_process(0.6)
	check(scene.session.items.get(&"carrot") == 3 and not scene.board.plots[NEXT].tilled, "Thu đúng ô trước mặt")
	_load_scene()
	_start()
	check(scene.cell == NEXT and scene.facing == Vector2i.LEFT and scene.session.items.get(&"carrot") == 3, "Mở lại trên luống")
	_key(KEY_S, true)
	_key(KEY_1)
	_key(KEY_SPACE)
	scene._physics_process(0.6)
	check(scene.board.plots[NEXT + Vector2i.DOWN].tilled and not scene.board.plots[NEXT].tilled, "Cuốc ô bên cạnh")
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(temp.get_current_dir().path_join("farm.json")))
	check(saved.version == Data.P1A_VERSION and Data.valid(saved, Data.P1A, scene.board.land), "Bản lưu trên luống hợp lệ")
	saved.version = 6
	saved.erase("quick")
	saved.erase("fish_first")
	saved.erase("pinned_fish")
	for row: Dictionary in saved.plots:
		row.erase("sown_season")
	saved.erase("trees")
	for field in ["silt","wide_can","harvested"]:
		saved.erase(field)
	saved.erase("layout_id")
	saved.erase("regrowing")
	check(not Data.valid(saved, Data.P1A), "V6 vẫn kiểm tra theo luật cũ")
	saved.cell = [8,8]
	check(Data.valid(saved, Data.P1A), "Vẫn đọc v6")
	scene._physics_process(720.0)
	check(scene.session.choose_gate(&"hold") and scene.board.can_walk(Vector2i(16,13)), "Ngập tạm vẫn đi qua")

func _edits() -> void:
	_load_scene()
	var rules := scene.get_node("Ground/Rules")
	rules.show()
	# Không đặt cản trong vành đệm một ô của luống gốc.
	var high := Vector2i(14,7)
	rules.get_node("Obstacles").set_cell(high, 0, Vector2i(2,0))
	rules.get_node("Elevation").set_cell(Vector2i(21,9), 0, Vector2i(1,0))
	rules.get_node("Protected").set_cell(Vector2i(14,9), 0, Vector2i(3,0))
	scene.get_node("Ground/Water").set_cell(Vector2i(14,8), 0, Vector2i.ZERO)
	_start()
	check(not rules.visible and not scene.board.can_walk(high) and not scene.board.can_walk(Vector2i(14,8)), "Đọc lại cản và nước trong scene")
	check(scene.board.land.is_reserved(Vector2i(14,9)) and scene.board.can_walk(Vector2i(14,9)), "Lối bảo vệ vẫn đi được")
	check(scene.board.plots[Vector2i(21,9)].lowland and scene.board.targets[Vector2i(21,9)] == "Bãi thấp", "Đổi cao độ qua TileMapLayer")
	check(scene.session.gate_preview().blocked == 13, "Dự báo đọc cao độ vừa tô")
	scene.cell = Vector2i(14,10)
	check(scene._save(), "Ghi vị trí thử trên bản đồ")
	var path := temp.get_current_dir().path_join("farm.json")
	var original := FileAccess.get_file_as_string(path)
	_load_scene()
	scene.get_node("Ground/Rules/Obstacles").set_cell(Vector2i(14,10),0,Vector2i(2,0))
	_start()
	check(scene.get_node("Screen/StartMenu").visible and scene.get_node("Screen/StartMenu/Card/Detail").text.contains("14, 10"), "Báo ô lưu bị chặn, không tự lùi bản dự phòng")
	check(FileAccess.get_file_as_string(path) == original, "Giữ nguyên bản lưu khi sửa bản đồ")
	_load_scene()
	scene.get_node("Ground/Plots/Plot_16_8").position.x += 2
	_start()
	check(scene.get_node("Screen/StartMenu").visible and scene.get_node("Screen/StartMenu/Card/Detail").text.contains("16, 8"), "Báo luống bị kéo lệch lưới")
	_load_scene()
	scene.get_node("Ground/Rules/Obstacles").set_cell(RIPE,0,Vector2i(2,0))
	_start()
	check(scene.get_node("Screen/StartMenu").visible and scene.get_node("Screen/StartMenu/Card/Detail").text.contains("16, 8"), "Vật cản đè luống không được vào vườn")
	check(FileAccess.get_file_as_string(path) == original, "Xung đột luống không thay tệp")
