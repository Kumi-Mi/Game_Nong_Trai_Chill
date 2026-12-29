extends SceneTree
## Lượt thử dùng thư mục riêng, điều khiển qua bàn phím và tọa độ viewport.
const FARM := preload("res://farm.tscn")
const PLOT := Vector2i(16,9)
var failed := 0
var scene: Node
var temp := DirAccess.create_temp("chill-pointer")

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", message)

func open_farm() -> void:
	if scene:
		scene.free()
	scene = FARM.instantiate()
	scene.session.continuous = true
	scene.save_dir = temp.get_current_dir()
	scene.session.random_int = func(low: int, _high: int) -> int: return low
	root.add_child(scene)
	scene.set_physics_process(false)
	key(KEY_ENTER)
	scene.session.quick.slots = scene.session.Quick.TOOLS.duplicate()
	scene._refresh()

func key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func click(p: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = down
		event.position = p
		root.push_input(event, true)

func warp(p: Vector2i, face: Vector2i) -> void:
	scene.cell = p
	scene.facing = face
	scene.get_node("Farmer").position = p * 16
	scene._refresh()

func tap(path: String) -> void:
	var part := scene.get_node("Screen/Overlay/" + path) as Control
	check(part.is_visible_in_tree(), "Nút ẩn " + path)
	click(part.get_global_rect().get_center())

func at(cell: Vector2i, button := MOUSE_BUTTON_LEFT) -> void:
	click(root.canvas_transform * (Vector2(cell * 16) + Vector2(8,8)), button)

func finish() -> void:
	scene._physics_process(0.7)

func _run() -> void:
	open_farm()
	await process_frame
	var basket := scene.get_node("Ground/Plots/Plot_16_8/Basket")
	check(basket.visible and not basket.has_node("Backing"), "Giỏ chín không nền")
	for i in range(1,7):
		check(scene.get_node_or_null("Screen/Overlay/HUD/Hints/Bar/Slot%d" % i) is Button, "Nút công cụ %d" % i)
	check(scene.has_node("Screen/Overlay/Dialogs/Bag/Detail/Title"), "Ô chi tiết")
	var dialogs := scene.get_node("Screen/Overlay/Dialogs")
	for page in ["Home","Gate","Fill","PlantTree","Uproot","Upgrade","Seeds"]:
		check(not dialogs.has_node(page + "/Confirm") and dialogs.get_node(page + "/Close").text == "Đóng", "Một lần bấm " + page)
	for label in scene.get_node("Screen").find_children("*", "Control", true, false):
		if label is Button or label is Label:
			for shortcut in ["Enter","Esc","W/S","A/D","WASD","Space","Q/R","W / S","A / D"]:
				check(not label.text.contains(shortcut), "Dư phím tại " + str(label.get_path()))
	check(dialogs.has_node("Save/Submit") and dialogs.has_node("Save/Close"), "Bảng lưu cần nút bấm")
	if failed == 0:
		_tools()
		_field()
		_shop()
		_house()
		_pond()
	scene.free()
	print("POINTER failed=", failed)
	quit(1 if failed else 0)

func _tools() -> void:
	for i in range(1,7):
		tap("HUD/Hints/Bar/Slot%d" % i)
		check(scene.tool == i-1, "Chọn bằng chuột %d" % i)
	key(KEY_1)
	check(scene.get_node("Screen/Overlay/HUD/Hints/Bar/Slot1").button_pressed, "Phím sáng đúng ô")
	tap("HUD/Hints/Bag")
	check(scene.panel == "Túi đồ", "Mở túi bằng chuột")
	tap("Dialogs/Bag/Row4")
	check(scene.get_node("Screen/Overlay/Dialogs/Bag/Detail/Title").text == "Hạt cà rốt", "Xem chi tiết hạt")
	check(scene.session.items.get(&"carrot_seed") == 2, "Xem không dùng")
	key(KEY_D)
	check(scene.get_node("Screen/Overlay/Dialogs/Bag/Detail/Title").text == "Hạt bắp cải", "Đọc túi bằng bàn phím")
	tap("Dialogs/Bag/Tools/Slot2")
	check(scene.panel == "" and scene.tool == 1, "Chọn từ túi")
	key(KEY_TAB)
	click(Vector2(10,100), MOUSE_BUTTON_RIGHT)
	check(scene.panel == "", "Đóng túi")
	tap("HUD/Pause")
	check(scene.panel == "Tạm dừng", "Mở dự báo")
	tap("Dialogs/Message/Close")
	key(KEY_TAB)
	key(KEY_5)
	check(scene.tool == 4 and scene.panel == "", "Phím 5 chọn rìu từ túi")
	warp(Vector2i(26,7),Vector2i.RIGHT)

	at(Vector2i(26,6))
	finish()
	check(scene.board.trees[Vector2i(26,6)].hits == 1, "Chặt đúng một nhát")

func _field() -> void:
	warp(Vector2i(15,9), Vector2i.UP)
	tap("HUD/Hints/Bar/Slot1")
	at(Vector2i(17,9))
	check(not scene._working() and scene.cell == Vector2i(15,9), "Không cuốc xa")
	at(PLOT)
	check(scene.facing == Vector2i.RIGHT and scene._working() and not scene.board.plots[PLOT].tilled, "Quay tại chỗ, chờ chạm")
	tap("HUD/Hints/Bar/Slot4")
	finish()
	check(scene.tool == 0 and scene.board.plots[PLOT].tilled, "Khóa lúc cuốc")
	at(PLOT,MOUSE_BUTTON_RIGHT)
	check(scene.seed_row == 0, "Chuột phải mở hạt")
	tap("Dialogs/Seeds/Row1")
	check(scene.seed_row == 1 and not scene._working(), "Hết hạt vẫn xem được")
	tap("Dialogs/Seeds/Row0")
	check(scene._working() and scene.panel == "", "Bấm dòng có hạt để gieo ngay")
	finish()
	check(scene.board.plots[PLOT].crop == &"carrot" and scene.session.items.get(&"carrot_seed") == 1, "Gieo đúng một hạt")
	key(KEY_2)
	at(PLOT)
	finish()
	check(scene.board.plots[PLOT].watered, "Tưới bằng chuột")
	warp(Vector2i(15,8),Vector2i.LEFT)
	key(KEY_0)
	at(Vector2i(16,8))
	finish()
	check(scene.session.items.get(&"carrot") == 3, "Tay không thu hoạch")
	key(KEY_4)
	at(Vector2i(16,8))
	tap("Dialogs/Fill/Row0")
	check(not scene._working() and scene.panel == "" and scene.board.plots.has(Vector2i(16,8)), "Hủy giữ luống")
	at(Vector2i(16,8))
	click(Vector2(50,50),MOUSE_BUTTON_RIGHT)
	check(not scene._working() and scene.panel == "", "Hủy không xuyên bảng")
	at(Vector2i(16,8))
	tap("Dialogs/Fill/Row1")
	check(scene._working() and scene.board.plots.has(Vector2i(16,8)), "Bấm lấp một lần, chờ chạm")
	finish()
	check(not scene.board.plots.has(Vector2i(16,8)), "Đã lấp")

func _shop() -> void:
	warp(Vector2i(7,13),Vector2i.LEFT)
	at(Vector2i(7,12), MOUSE_BUTTON_RIGHT)
	tap("Dialogs/Shop/Row4")
	var row: Control = scene.get_node("Screen/Overlay/Dialogs/Shop/Row4")
	click(row.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_DOWN)
	check(scene.market_row != 4 and scene.session.coins == 40, "Cuộn danh sách không mua")
	click(row.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_UP)
	check(scene.market_row == 4, "Cuộn lên chọn lại món")
	tap("Dialogs/Shop/Order/Plus")
	tap("Dialogs/Shop/Order/Plus")
	tap("Dialogs/Shop/Order/Minus")
	check(scene.market_row == 4 and scene.quantity == 2 and scene.session.coins == 40, "Chọn số lượng")
	tap("Dialogs/Shop/Order/Action")
	check(scene.session.coins == 24 and scene.session.items.get(&"carrot_seed") == 3, "Mua một lần")
	at(Vector2i(7,12),MOUSE_BUTTON_RIGHT)
	tap("Dialogs/Shop/UpgradeHint")
	check(scene.panel == scene.UPGRADE, "Mở bảng nâng bình")
	tap("Dialogs/Upgrade/Row1")
	check(scene.panel == scene.UPGRADE and not scene.session.wide_can, "Chưa đủ điều kiện vẫn xem được lý do")
	tap("Dialogs/Upgrade/Close")
	tap("Dialogs/Shop/Close")
	check(scene.panel == "" and not scene.session.wide_can, "Không mua nhầm")

func _house() -> void:
	key(KEY_0)
	warp(Vector2i(8,8),Vector2i.RIGHT)
	at(Vector2i(8,7))
	check(scene.get_node("Interior").visible, "Vào nhà")
	warp(Vector2i(15,11), Vector2i.DOWN)
	at(Vector2i(15,10))
	tap("Dialogs/Home/Row1")
	check(scene.session.day == 2 and not scene.get_node("Interior").visible, "Qua đêm")
	warp(Vector2i(30,13),Vector2i.UP)
	at(Vector2i(31,13))
	tap("Dialogs/Gate/Row1")
	check(scene.session.gate == &"hold", "Chốt Giữ")

func _pond() -> void:
	warp(Vector2i(31,10), Vector2i.DOWN)
	tap("HUD/Hints/Bar/Slot3")
	tap("HUD/Hints/Bag")
	click(Vector2(620,168))
	check(scene.session.line == null and scene.panel == "Túi đồ", "Chặn xuyên túi")
	tap("Dialogs/Bag/Close")
	click(Vector2(620,168))
	check(scene.session.line != null, "Ném cần")
	click(Vector2(300,345))
	check(scene.session.line != null and scene.panel == "", "Không giật khi bấm thanh gợi ý")
	tap("HUD/Hints/Bag")
	check(scene.panel == "Túi đồ" and scene.session.line != null, "Mở túi khi câu không giật cần")
	click(Vector2(620,168),MOUSE_BUTTON_RIGHT)
	check(scene.panel == "" and scene.session.line != null, "Đóng túi tiếp tục câu")
	click(Vector2(620,168),MOUSE_BUTTON_RIGHT)
	check(scene.session.line == null, "Hủy câu chuột phải")
	click(Vector2(620,168))
	check(scene.session.line != null, "Thả lại để thử nút hủy")
	if scene.get_node("Screen/Overlay/HUD/Pause").visible:
		tap("HUD/Pause")
	check(scene.session.line == null and scene.panel == "", "Nút hủy câu không giật cá")
