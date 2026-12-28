extends SceneTree
## Lượt thử dùng thư mục riêng, điều khiển qua bàn phím và tọa độ viewport.
const FARM := preload("res://farm.tscn")
const PLOT := Vector2i(16,9)
var failed := 0
var scene: Node
var temp := DirAccess.create_temp("chill-actions")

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
	scene.session.continuous = false
	scene.save_dir = temp.get_current_dir()
	scene.session.random_int = func(low: int, _high: int) -> int: return low
	root.add_child(scene)
	scene.set_physics_process(false)

func key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func click(p: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = p
		root.push_input(event, true)

func warp(p: Vector2i, face: Vector2i) -> void:
	scene.cell = p
	scene.facing = face
	scene.get_node("Farmer").position = p * 16
	scene._refresh()

func _run() -> void:
	open_farm()
	check(scene.tool == -1, "Mặc định tay không")
	for path in ["Farmer/Actions", "Farmer/Grip", "Interior/Bed", "Ground/House/Smoke", "Angling/Shadow", "Screen/Overlay/Bite"]:
		check(scene.has_node(path), "Thiếu node " + path)
	if failed == 0:
		_actions()
		_room()
		_lake()
		_nature()
		_motion()
	scene.free()
	print("ACTIONS failed=", failed)
	quit(1 if failed else 0)

func _motion() -> void:
	temp = DirAccess.create_temp("chill-motion")
	open_farm()
	var farm := scene.get_node("Ground")
	var player := scene.get_node("Farmer")
	for tool in [0, 1, 3, 4]:
		var clip: StringName = [&"hoe", &"water", &"", &"rake", &"chop"][tool]
		player.pose(Vector2i.RIGHT, false, tool)
		player.perform(clip)
		var hit: float = player.actions.get_animation(clip).get_marker_time(&"contact")
		player.advance_action(hit + 0.04)
		check(player.body.skew > 0, "Nghiêng về đích " + clip)
		var fx := player.get_node("Impact/Drops/Center" if tool == 1 else "Impact/Soil")
		check(fx.scale.x != 1.0, "Văng theo nhịp " + clip)
		player.advance_action(1.0)
		check(player.body.skew == 0 and fx.scale == Vector2.ONE, "Hồi tư thế " + clip)
	var morning: Color = farm.modulate
	var shadow := farm.get_node("Forest/Oak_25_4/Crown/Shadow") as Sprite2D
	var start := shadow.position
	scene.session.minute_of_day = 1200
	farm.advance(0.6)
	check(farm.modulate != morning and shadow.position != start, "Đổi nắng và bóng theo giờ")
	check(player.modulate == farm.modulate, "Người và sân nhận cùng ánh sáng")
	scene._show_room(true)
	check(player.modulate == Color.WHITE, "Trong nhà có đèn riêng")
	scene._show_room(false)
	for path in ["Reeds/Reed", "Flowers/Plant", "Plots/Plot_16_8/Crop"]:
		check(farm.get_node(path).skew != 0, "Gió lay " + path)
	var cast := preload("res://fishing_cast.gd").new(false, false, 2)
	cast.water = Vector2(560, 200)
	var fishing := scene.get_node("Angling")
	fishing.begin(cast, Vector2.ZERO)
	var ring := fishing.get_node_or_null("Ripple") as Line2D
	check(ring != null and not ring.visible, "Phao đang bay")
	cast.advance(2.1)
	fishing.update_cast(cast, Vector2.ZERO)
	check(ring != null and ring.visible and ring.position == cast.water, "Vòng nước khi cá cắn")
	fishing.retrieve(&"early")
	check(ring != null and not ring.visible, "Thu cần hết gợn")

func _actions() -> void:
	for i in 3:
		key([KEY_1,KEY_2,KEY_3][i])
		check(scene.get_node("Farmer/Grip/Swing/" + ["Hoe","Water","Rod"][i]).is_visible_in_tree(), "Cầm đúng dụng cụ")
		check(scene.get_node("Farmer").action == &"equip", "Có động tác rút dụng cụ")
	for clip in ["hoe", "water", "cast", "reel"]:
		var animation: Animation = scene.get_node("Farmer/Actions").get_animation(clip)
		check(animation.find_track("Grip:visible", Animation.TYPE_VALUE) != -1, "Xem được đạo cụ trên timeline " + clip)
	key(KEY_0)
	warp(PLOT + Vector2i.DOWN, Vector2i.UP)
	key(KEY_SPACE)
	check(not scene.board.plots[PLOT].tilled and not scene.get_node("Farmer/Grip").visible, "Tay không không cuốc")
	key(KEY_1)
	key(KEY_SPACE)
	scene._physics_process(0.08)
	key(KEY_D)
	key(KEY_2)
	check(scene.cell == PLOT + Vector2i.DOWN and scene.tool == 0 and not scene.board.plots[PLOT].tilled, "Chưa chạm đất, giữ đích")
	check(scene._save(), "Lưu khi chưa chạm")
	open_farm()
	check(not scene.board.plots[PLOT].tilled, "Không cuốc khi đóng sớm")
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn tự lưu giữa động tác")
	scene._save_elapsed = 59.99
	key(KEY_1)
	key(KEY_SPACE)
	scene._physics_process(0.08)
	check(scene.save_message == "", "Chờ chạm đất trước khi tự lưu")
	check(DirAccess.remove_absolute(blocker) == OK, "Gỡ chặn ghi")
	if scene.save_message != "":
		open_farm()
		key(KEY_1)
		key(KEY_SPACE)
	scene._physics_process(0.32)
	check(scene.board.plots[PLOT].tilled, "Khung chạm cuốc")
	scene._physics_process(0.45)
	key(KEY_E)
	key(KEY_ENTER)
	check(scene.board.plots[PLOT].crop == &"", "Chờ gieo")
	scene._physics_process(0.7)
	check(scene.board.plots[PLOT].crop == &"carrot" and scene.session.items[&"carrot_seed"] == 1, "Gieo một hạt")
	key(KEY_2)
	key(KEY_SPACE)
	check(not scene.board.plots[PLOT].watered, "Chưa tưới")
	scene._physics_process(0.7)
	check(scene.board.plots[PLOT].watered, "Đã tưới")
	warp(Vector2i(15,8), Vector2i.RIGHT)
	key(KEY_E)
	key(KEY_E)
	check(not scene.session.items.has(&"carrot"), "Chờ nhổ")
	scene._physics_process(0.65)
	check(scene.session.items.get(&"carrot") == 3, "Chỉ thu một lần")

func _room() -> void:
	warp(Vector2i(8,8), Vector2i.UP)
	key(KEY_E)
	check(scene.get_node("Interior").visible and not scene.get_node("Ground").visible and scene.panel == "", "E vào phòng")
	var shelf: Control = scene.get_node("Interior/Bookshelf")
	check(shelf.position.x + shelf.size.x <= 368, "Kệ không che cửa sổ phải")
	var minute: int = scene.session.minute_of_day
	scene._physics_process(1.5)
	check(scene.session.minute_of_day == minute + 2, "Giờ chạy trong nhà")
	key(KEY_S)
	key(KEY_E)
	check(scene.get_node("Ground").visible and scene.cell == Vector2i(8,8), "Ra sân")
	key(KEY_W)
	key(KEY_E)
	key(KEY_W)
	scene._physics_process(0.25)
	check(scene._save(), "Lưu trong nhà")
	open_farm()
	check(not scene.get_node("Interior").visible and scene.cell == Vector2i(8,8), "Mở lại ngoài sân")
	key(KEY_E)
	for i in 5:
		key(KEY_W)
		scene._physics_process(0.25)
	for i in 3:
		key(KEY_A)
		scene._physics_process(0.25)
	key(KEY_W)
	key(KEY_E)
	minute = scene.session.minute_of_day
	scene._physics_process(5.0)
	check(scene.panel != "" and minute == scene.session.minute_of_day, "Bảng giường dừng giờ")
	key(KEY_S)
	key(KEY_ENTER)
	check(scene.session.day == 2 and not scene.get_node("Interior").visible and scene.get_node("Screen/Rain").visible, "Ngủ trở ra sáng mưa")

func _lake() -> void:
	key(KEY_3)
	click(Vector2(575,155))
	check(scene.session.line == null, "Không thả từ sân")
	warp(Vector2i(31,10), Vector2i.RIGHT)
	# Phần phải thanh dưới đã là nút mở túi. Kiểm tra vùng gợi ý không nhận bấm.
	for p in [Vector2(470,160),Vector2(600,16),Vector2(530,215),Vector2(300,340)]:
		click(p)
		check(scene.session.line == null, "Chặn đất, HUD, cống " + str(p))
	click(Vector2(625,168))
	check(scene.session.line != null, "Thả từ bờ đông")
	if scene.session.line == null:
		return
	check(scene.session.line.water.is_equal_approx(Vector2(600,168)) and not scene.session.line.guided, "Tầm 96 px, giữ hướng")
	click(Vector2(600,16))
	check(scene.session.line != null, "Click HUD không giật sớm")
	if scene.session.line == null:
		click(Vector2(600,168))
	scene._physics_process(1.4)
	check(scene.get_node("Angling/Shadow").visible and not scene.get_node("Screen/Overlay/Bite").visible, "Nhấp mồi chưa báo giật")
	scene._physics_process(0.65)
	check(scene.get_node("Screen/Overlay/Bite").visible, "Cắn mới hiện bảng")
	check(scene.has_node("Angling/Alert") and scene.get_node("Angling/Alert").visible, "Báo cắn ngay trên phao")
	var bite := scene.get_node("Screen/Overlay/Bite")
	check(bite.get_node("Needle").visible and not scene.session.line.in_green, "Chờ kim sau khi cắn")
	scene._physics_process(scene.session.line.target_time - scene.session.line.elapsed)
	check(bite.get_node("Green").get_rect().has_point(bite.get_node("Needle").get_rect().get_center()), "Kim đúng vùng giật")
	click(Vector2(589,165))
	check(scene.session.line == null and scene.session.items.get(&"perch") == 1 and scene.get_node("Angling").visible, "Chốt cá trước hoạt ảnh thu")
	scene._physics_process(0.7)
	check(not scene.get_node("Angling").visible, "Thu xong")
	warp(Vector2i(20,17), Vector2i.DOWN)
	click(Vector2(354,318))
	check(scene.session.line != null and scene.session.line.water.is_equal_approx(Vector2(354,318)), "Thả chéo bờ nam")
	key(KEY_ESCAPE)
	warp(Vector2i(8,8), Vector2i.UP)
	key(KEY_E)
	check(not scene.get_node("Angling").visible, "Không kéo dây câu vào nhà")
	key(KEY_S)
	key(KEY_E)
	warp(Vector2i(10,18), Vector2i.DOWN)
	click(Vector2(168,310))
	check(scene.session.line == null, "Không thả lên cầu")
	click(Vector2(135,315))
	check(scene.session.line != null and scene.session.line.guided, "Hướng dẫn lần đầu ở cầu")
	key(KEY_ESCAPE)
	warp(Vector2i(19,13), Vector2i.LEFT)
	click(Vector2(281,220))
	check(scene.session.line == null, "Chưa giữ nước")
	scene.session.choose_gate(&"hold")
	click(Vector2(281,220))
	check(scene.session.line != null and scene.session.line.field, "Câu ruộng khi ngập")
	key(KEY_ESCAPE)

func _nature() -> void:
	var fish: Sprite2D = scene.get_node("Ground/Fish").get_child(0)
	var tree: Sprite2D = scene.get_node("Ground/Forest/Oak_25_4/Crown")
	var start := fish.position
	var lean := tree.skew
	var neighbor: Sprite2D = scene.get_node("Ground/Forest/Oak_27_4/Crown")
	var lake := scene.get_node("Ground")
	var wave_a := lake.find_child("Glint", true, false) as Sprite2D
	var wave_b := lake.find_child("Glint2", true, false) as Sprite2D
	var spacing := wave_a.global_position - wave_b.global_position
	var waves_drift_apart := false
	var crowns_out_of_phase := false
	var turn := false
	var moved := false
	var swayed := false
	var smoke: Node2D = scene.get_node("Ground/House/Smoke/Puff0")
	var plume := false
	var faded := false
	for i in 90:
		scene._physics_process(0.2)
		plume = plume or (smoke.position.y < -4 and smoke.modulate.a > 0.1)
		faded = faded or (plume and smoke.modulate.a < 0.02)
		turn = turn or fish.flip_h
		moved = moved or fish.position.distance_to(start) > 25
		swayed = swayed or tree.skew != lean
		crowns_out_of_phase = crowns_out_of_phase or absf(tree.skew - neighbor.skew) > 0.005
		waves_drift_apart = waves_drift_apart or spacing.distance_to(wave_a.global_position - wave_b.global_position) > 1.0
	check(crowns_out_of_phase, "Hai tán cây cùng hàng bắt gió lệch nhịp")
	check(waves_drift_apart, "Gợn mặt hồ trôi lệch nhịp")
	check(swayed and turn and moved, "Gió lay tán, cá bơi xa và đổi hướng")
	check(plume and faded, "Khói bay lên rồi tan")
	warp(Vector2i(17,10), Vector2i.UP)
	key(KEY_1)
	key(KEY_SPACE)
	scene._prompt("Lỗi khi thoát", "Không thể lưu", "", "Thoát")
	key(KEY_ESCAPE)
	check(scene.get_node("Farmer").action == &"", "Không khóa bảng lỗi khi rời giữa động tác")
