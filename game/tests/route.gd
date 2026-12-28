extends SceneTree

const DIRECTIONS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, reason: String) -> void:
	if not condition:
		failed += 1
		printerr("FAIL ", reason)

func _run() -> void:
	if not ResourceLoader.exists("res://farm.tscn"):
		check(false, "Chưa dựng cảnh vườn")
		quit(1)
		return
	var scene: Node = load("res://farm.tscn").instantiate()
	var sandbox := DirAccess.create_temp("chill-route")
	if sandbox == null or scene.get("save_dir") == null:
		check(false, "Cảnh phải nhận thư mục thử riêng trước khi chơi")
		scene.free()
		quit(1)
		return
	scene.session.continuous = false
	scene.save_dir = sandbox.get_current_dir()
	root.add_child(scene)
	if not scene.has_method("target"):
		check(false, "Cảnh chưa có điều khiển và chọn đích")
		quit(1)
		return
	var board: RefCounted = scene.get("board")
	var session: RefCounted = scene.get("session")
	check(session != null and session.garden == board, "Cảnh phải dùng đúng vườn của phiên")
	check(scene.get_node("Ground").get("board") == board, "Hình cây phải dùng chung dữ liệu với đích")
	check(scene.get_node("Screen/Overlay").get("farm") == scene, "Giao diện phải nạp được và đọc cùng cảnh chơi")
	check(board.detail(Vector2i(17, 8)).contains("Chưa xới"), "Mô tả ô trống chưa xới")
	check(board.detail(Vector2i(16, 8)).contains("3 củ"), "Cà rốt chín có 3 củ")
	check(board.detail(Vector2i(16, 13)).contains("0/2"), "Tiến độ bắp cải")
	var start: Vector2i = scene.get("cell")
	var pending: Array[Vector2i] = [start]
	var seen: Dictionary[Vector2i, bool] = {start: true}
	var reached: Dictionary[Vector2i, bool] = {}
	while not pending.is_empty():
		var p: Vector2i = pending.pop_back()
		check(p.x >= 0 and p.y >= 0 and p.x < 32 and (p.y < 18 or (p.x in [10,11] and p.y <= 19)), "Ra sông ở %s" % p)
		for dir: Vector2i in DIRECTIONS:
			var next := p + dir
			if board.targets.has(next):
				reached[next] = true
			if not seen.has(next) and board.can_walk(next):
				seen[next] = true
				pending.push_back(next)
	check(reached.size() == 28 and reached.size() == board.targets.size(), "Cần tới được 24 ô, cửa, sạp, cống, cầu")
	for y0 in [8, 13]:
		for x0 in [16, 21]:
			for dx in 3:
				for dy in 2:
					var tile := Vector2i(x0+dx, y0+dy)
					check(reached.has(tile) and not board.can_walk(tile), "Không tiếp cận được %s" % tile)
	for fixed in [Vector2i(8,7),Vector2i(7,12),Vector2i(31,13),Vector2i(10,19)]:
		check(reached.has(fixed), "Thiếu điểm tương tác %s" % fixed)
	check(not board.can_walk(Vector2i(27,18)) and not board.can_walk(Vector2i(2,12)), "Bến và rừng chưa mở")
	check(scene.target() == "Cửa nhà", "Đích ban đầu")
	_key(KEY_E)
	check(scene.get_node("Interior").visible and scene.panel == "", "E vào phòng")
	_key(KEY_S)
	check(scene.target() == "Ra sân", "Không xuyên qua cửa ra")
	_key(KEY_TAB)
	_key(KEY_D)
	_key(KEY_3)
	_key(KEY_SPACE)
	check(scene.tool == -1 and scene.panel == "Túi đồ", "Bảng chặn phím thế giới")
	_key(KEY_ESCAPE)
	_key(KEY_E)
	check(scene.cell == start and not scene.get_node("Interior").visible, "E về sân")
	_key(KEY_UP)
	check(scene.cell == start and scene.target() == "Cửa nhà", "Không bước xuyên cửa")
	_key(KEY_RIGHT)
	await create_timer(0.34).timeout
	check(scene.cell == start + Vector2i.RIGHT and scene.target() == "", "Bỏ đích cũ khi quay đi")
	_key(KEY_2)
	check(scene.tool == 1, "Chuyển bình tưới")
	_key(KEY_TAB)
	check(scene.panel != "", "Tab mở túi")
	_key(KEY_ESCAPE)
	check(scene.panel == "", "Esc đóng túi không mở tạm dừng")
	_key(KEY_ESCAPE)
	_key(KEY_ENTER)
	check(scene.panel == "", "Enter đóng bảng tạm dừng")
	_walk_loop(scene, start)
	if session != null:
		check(session.coins == 40 and session.items.get(&"carrot_seed") == 2, "Đi và xem bảng giữ nguyên tài sản")
		var plot: RefCounted = board.plots[Vector2i(16, 13)]
		plot.watered = false
		check(board.detail(Vector2i(16, 13)).contains("Chưa tưới"), "Đọc nước từ ô thay vì tọa độ")
		plot.watered = true
	if DisplayServer.get_name() != "headless":
		_key(KEY_UP)
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		var scale := frame.get_width() / 640.0
		var water := frame.get_pixelv(Vector2i(Vector2(529,49) * scale))
		check(water.b > water.r, "Thân cây phía đông nhô xuống nước")
		var corner := frame.get_pixelv(Vector2i(Vector2(129,113) * scale))
		check(corner.r > 0.98 and corner.g > 0.94 and corner.b > 0.75, "Cần mốc sáng ở góc trên, xa vành nón")
	_market_loop(scene)
	scene.free()
	var resumed: Node = load("res://farm.tscn").instantiate()
	resumed.session.continuous = false
	resumed.save_dir = sandbox.get_current_dir()
	root.add_child(resumed)
	check(resumed.session.coins == 44 and resumed.session.items == {&"carrot_seed": 2, &"cabbage_seed": 1}, "KT01 mở lại đúng ví và túi")
	check(resumed.cell == Vector2i(7, 13) and resumed.facing == Vector2i.UP, "Tải vị trí và hướng tại sạp")
	check(resumed.session.harvest(Vector2i(16, 8)) == 0, "Không thể thu lại sau tải")
	check(resumed.board == resumed.get_node("Ground").board, "Vẽ đúng vườn vừa tải")
	resumed.free()
	print("ROUTE reachable=", seen.size(), " targets=", reached.size(), " failed=", failed)
	quit(1 if failed else 0)

func _key(code: Key, echo := false) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		event.echo = echo and pressed
		root.push_input(event, true)

func _market_loop(scene: Node) -> void:
	var s: RefCounted = scene.session
	_steps(scene, KEY_D, 7)
	_key(KEY_D)
	_key(KEY_SPACE)
	check(s.items.get(&"carrot", 0) == 0, "Space không thu hoạch")
	_key(KEY_ESCAPE)
	_key(KEY_E)
	scene._physics_process(0.6)
	check(scene.panel == "" and s.items.get(&"carrot") == 3, "E thu cà rốt trên cảnh")
	if scene.panel != "":
		_key(KEY_ESCAPE)
	_steps(scene, KEY_A, 5)
	_steps(scene, KEY_S, 5)
	_steps(scene, KEY_A, 3)
	_key(KEY_W)
	_key(KEY_E)
	_key(KEY_RIGHT)
	_key(KEY_ESCAPE)
	check(s.coins == 40 and s.items.get(&"carrot") == 3 and scene.panel == "", "Hủy bán không mất hàng")
	_key(KEY_E)
	_key(KEY_RIGHT)
	_key(KEY_RIGHT)
	_key(KEY_ENTER)
	check(s.coins == 58 and not s.items.has(&"carrot"), "Xác nhận bán đúng 3 củ")
	_key(KEY_E)
	_key(KEY_UP)
	_key(KEY_ENTER, true)
	check(s.coins == 58 and scene.panel == "Sạp Dì Mận", "Giữ Enter không tự mua")
	_key(KEY_ENTER)
	_key(KEY_ENTER)
	check(s.coins == 44 and s.items.get(&"cabbage_seed") == 1, "Xác nhận lặp sau đóng sạp không mua thêm")
	_key(KEY_SPACE)
	_key(KEY_ENTER)
	check(scene.panel == "" and s.coins == 44, "Xem thông tin bằng Space không mở giao dịch")
	_key(KEY_E)
	_key(KEY_UP)
	_key(KEY_RIGHT)
	_key(KEY_RIGHT)
	_key(KEY_RIGHT)
	_key(KEY_ENTER)
	check(s.coins == 44 and s.items.get(&"cabbage_seed") == 1 and scene.panel != "", "Thiếu tiền vẫn có thể sửa số lượng")
	_key(KEY_DOWN)
	_key(KEY_ENTER)
	check(s.coins == 44 and scene.panel != "", "Hết cà rốt không thể bán")
	_key(KEY_ESCAPE)
	check(scene.cell == Vector2i(7, 13) and scene.panel == "", "Điều hướng sạp không di chuyển nhân vật")

func _steps(scene: Node, code: Key, count: int) -> void:
	for step in count:
		_key(code)
		scene._physics_process(0.25)

func _walk_loop(scene: Node, start: Vector2i) -> void:
	_steps(scene, KEY_D, 1)
	_steps(scene, KEY_S, 5)
	_steps(scene, KEY_A, 3)
	_key(KEY_W)
	check(scene.target() == "Sạp Dì Mận", "Sân → quầy")
	_steps(scene, KEY_D, 3)
	_steps(scene, KEY_S, 5)
	_key(KEY_S)
	check(scene.target() == "Cầu tre", "Quầy → cầu")
	_steps(scene, KEY_A, 1)
	check(scene.cell == Vector2i(10,18), "Không rơi khỏi cầu")
	_steps(scene, KEY_W, 3)
	_steps(scene, KEY_D, 6)
	_key(KEY_W)
	check(scene.target() == "Bãi thấp", "Cầu → bãi thấp")
	_steps(scene, KEY_A, 1)
	_steps(scene, KEY_W, 5)
	_steps(scene, KEY_D, 1)
	_key(KEY_W)
	check(scene.target() == "Bờ cao", "Bãi thấp → bờ cao")
	_steps(scene, KEY_D, 14)
	_steps(scene, KEY_S, 3)
	_key(KEY_D)
	check(scene.target() == "Cống điều tiết", "Bờ cao → cống")
	_steps(scene, KEY_W, 1)
	_steps(scene, KEY_D, 2)
	check(scene.cell == Vector2i(31,12), "Không chìm ở bờ đông")
	_steps(scene, KEY_A, 18)
	_steps(scene, KEY_W, 4)
	_steps(scene, KEY_A, 5)
	check(scene.cell == start, "Về lại cửa nhà")
