extends SceneTree
## Vườn tạm, đồng hồ chủ động, không mở dữ liệu của người chơi.
const FARM := preload("res://farm.tscn")
const Data := preload("res://save_data.gd")
const Garden := preload("res://garden.gd")
const EXTRA := Vector2i(15,8)
const LOW := Vector2i(17,12)
const OLD := Vector2i(18,13)
var temp := DirAccess.create_temp("chill-rake")
var scene: Node
var now := 1000
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, why: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL ", why)

func key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func open_farm() -> void:
	if scene:
		scene.free()
	scene = FARM.instantiate()
	scene.save_dir = temp.get_current_dir()
	scene.utc_now = func() -> int: return now
	root.add_child(scene)
	scene.set_physics_process(false)
	key(KEY_ENTER)
	scene.session.quick.slots = scene.session.Quick.TOOLS.duplicate()

func aim(p: Vector2i) -> void:
	scene.cell = p + Vector2i.RIGHT
	scene.facing = Vector2i.LEFT
	scene.get_node("Farmer").position = scene.cell * 16
	scene._refresh()

func _run() -> void:
	open_farm()
	aim(EXTRA)
	key(KEY_4)
	check(scene.tool == 3, "Chọn cào")
	check(InputMap.has_action("rake") and InputMap.action_get_events("rake").size() >= 1, "Phím cào chỉnh được trong Input Map")
	check(scene.has_node("Farmer/Grip/Swing/Rake"), "Có cào trong scene")
	check(scene.get_node("Farmer/Grip/Swing/Rake").is_visible_in_tree(), "Thấy cào khi cầm")
	for clip in [&"rake",&"fill"]:
		var anim: Animation = scene.get_node("Farmer/Actions").get_animation(clip)
		check(anim.has_marker(&"contact"), "Mốc chạm " + clip)
	key(KEY_SPACE)
	scene._physics_process(0.10)
	check(not scene.board.plots.has(EXTRA), "Trước lúc chạm")
	check(scene._save(), "Đóng trước khi chạm")
	open_farm()
	check(not scene.board.plots.has(EXTRA), "Chưa tạo đất khi thoát sớm")
	key(KEY_4)
	key(KEY_SPACE)
	scene._physics_process(0.60)
	check(scene.board.plots.size() == 25 and scene.board.plots.has(EXTRA), "Mở ô 25")
	if scene.board.plots.has(EXTRA):
		_crop_and_fill()
		_water()
		_save_validation()
	scene.free()
	print("RAKE failed=", failed)
	quit(1 if failed else 0)

func _crop_and_fill() -> void:
	check(not scene.board.plots[EXTRA].tilled, "Phải cuốc trước khi gieo")
	check(scene.has_node("Ground/Plots/Plot_15_8"), "Dựng từ scene luống")
	check(scene.get_node("Ground/Plots/Plot_16_8/Border").patch_margin_left == 0, "Ghép viền")
	for code in [KEY_1, KEY_SPACE, KEY_E, KEY_ENTER, KEY_2, KEY_SPACE]:
		key(code)
		scene._physics_process(0.60)
	check(scene.board.plots[EXTRA].watered, "Gieo và tưới ô mới")
	key(KEY_4)
	key(KEY_SPACE)
	check(scene.panel == "" and scene.board.plots[EXTRA].crop == &"carrot", "Không lấp cây")
	scene._physics_process(720.0)
	aim(EXTRA)
	key(KEY_E)
	scene._physics_process(0.60)
	check(scene.session.items.get(&"carrot") == 3, "Thu ô mới")
	key(KEY_SPACE)
	check(scene.panel == "Lấp luống?", "Hỏi trước khi lấp")
	key(KEY_ENTER)
	check(scene.panel == "" and scene.board.plots.has(EXTRA), "Mặc định hủy")
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi")
	key(KEY_SPACE)
	key(KEY_S)
	key(KEY_ENTER)
	scene._physics_process(0.10)
	check(scene.board.plots.has(EXTRA), "Chưa lấp trước chạm")
	scene._physics_process(0.25)
	check(scene.save_message != "" and scene.board.plots.has(EXTRA) and scene.board.regrowing.is_empty(), "Hoàn tác lấp")
	check(DirAccess.remove_absolute(blocker) == OK, "Mở ghi")
	key(KEY_ENTER)
	check(not scene.board.targets.has(EXTRA) and scene.board.regrowing.get(EXTRA) == now + 120, "Thử lại đúng hạn")
	check(scene.get_node("Ground/Plots/Plot_16_8/Border").patch_margin_left == 2, "Trả viền")
	now += 90
	open_farm()
	key(KEY_4)
	key(KEY_SPACE)
	check(not scene.board.plots.has(EXTRA) and scene.board.regrowing.get(EXTRA) == now + 30, "Không cào khi cỏ chưa hồi")
	check(scene.get_node("Ground")._grass[EXTRA].frame == 4, "Cỏ đúng giai đoạn khi tải lại")
	check(scene.get_node("Screen/Overlay/HUD/Hints/Detail").text.contains("00:30"), "Hiện đếm ngược")
	now += 1
	scene._physics_process(0.1)
	check(not scene.notice.contains("00:30") and scene.get_node("Screen/Overlay/HUD/Hints/Detail").text.contains("00:29"), "Không để đồng hồ cũ trên thông báo")
	key(KEY_TAB)
	now += 28
	scene._physics_process(0.1)
	check(scene.board.regrowing.has(EXTRA), "119 giây")
	now += 1
	scene._physics_process(0.1)
	check(not scene.board.regrowing.has(EXTRA), "Đủ 120 giây khi mở túi")
	key(KEY_ESCAPE)
	check(not scene.notice.contains("00:30") and scene.get_node("Ground")._grass.is_empty(), "Không còn thông báo cũ")
	check(DirAccess.make_dir_recursive_absolute(blocker) == OK, "Chặn ghi cào")
	key(KEY_SPACE)
	scene._physics_process(0.55)
	check(scene.save_message != "" and not scene.board.plots.has(EXTRA), "Hoàn tác cào")
	check(DirAccess.remove_absolute(blocker) == OK, "Mở ghi cào")
	key(KEY_ENTER)
	check(scene.board.plots.has(EXTRA) and not scene.board.plots[EXTRA].tilled, "Cào lại")
	open_farm()
	check(scene.board.plots.has(EXTRA), "Giữ ô mới khi tải")

func _water() -> void:
	var s: RefCounted = scene.session
	for p in [Vector2i(14,7),Vector2i(15,7),Vector2i(19,13),Vector2i(19,11),Vector2i(10,18),Vector2i(31,17),Vector2i(25,4),Vector2i(8,7)]:
		check(not s.reshape(p, false, now), "Không cào %s" % p)
	check(s.gate_preview().blocked == 12 and s.reshape(LOW, false, now) and s.gate_preview().blocked == 13, "12 thành 13")
	check(s.reshape(OLD, true, now), "Lấp ô câu cũ trước khi chốt")
	check(s.choose_gate(&"hold") and not s.reshape(LOW, true, now), "Chặn lấp ngập")
	check(s.reshape(Vector2i(22,12), false, now) and s.gate_preview().blocked == 13, "Mở thêm theo cống")
	aim(OLD)
	key(KEY_3)
	key(KEY_SPACE)
	check(s.line != null and s.line.field and s.line.water == Vector2(296,232), "Chọn ô ngập gần nhất")
	key(KEY_ESCAPE)
	check(not s.cast_at(Garden.BANK, Vector2(296,216)), "Không câu ô đã lấp")
	check(s.cast_at(Garden.BANK, Vector2(360,200)), "Chuột chọn ô mới bên phải")
	s.line = null
	s.end_day(s.day)
	for p: Vector2i in s.garden.plots.keys():
		if s.garden.plots[p].lowland:
			s.harvest(p)
			check(s.reshape(p, true, now), "Lấp bãi %s" % p)
	while not s.raining:
		s.end_day(s.day)
	check(s.gate_preview().blocked == 0 and not s.choose_gate(&"drain") and not s.choose_gate(&"hold"), "Bãi trống")
	scene.cell = Vector2i(30,13)
	scene.facing = Vector2i.RIGHT
	key(KEY_E)
	check(scene.get_node("Screen/Overlay/Dialogs/Gate/Info/Line0").text.contains("Chưa có"), "Bảng cống không giả báo đã xả")
	key(KEY_ENTER)
	s.offline_seconds_used = 28800
	check(scene._save(), "Ghi khi không còn bãi")
	now += 120
	open_farm()
	s = scene.session
	check(s.garden.regrowing.is_empty() and not s.garden.plots.has(OLD), "Hồi ngoại tuyến, không tự tạo lại ô")
	check(s.reshape(OLD,true,now) == false and s.reshape(OLD,false,now), "Mở lại ô gốc")
	check(s.choose_gate(&"drain") and s.garden.plots[OLD].surface(s.day,s.gate) == &"moist", "Cống hoạt động lại")
	check(s.reshape(OLD,true,now) and s.reshape(LOW,false,now) and s.garden.plots[LOW].surface(s.day,s.gate) == &"moist", "Mở lại bãi theo cống đã xả")
	s.reshape(LOW,true,now)
	s.end_day(s.day)
	while not s.raining:
		s.end_day(s.day)
	check(s.reshape(Vector2i(11,14),false,now) and s.choose_gate(&"hold"), "Chỉ ngập ngoài tầm")
	check(not s.cast_line(Garden.BANK,Vector2i.LEFT) and not s.cast_at(Garden.BANK,Vector2(184,232)), "Không câu xa")
	aim(OLD)
	key(KEY_3)
	key(KEY_SPACE)
	check(scene.notice.contains("hồ"), "Chỉ dẫn ra hồ")
	check(s.reshape(Vector2i(25,13),false,now) and s.cast_line(Garden.BANK,Vector2i.UP), "Đúng 6 ô, không cần quay trái")
	s.line = null
	now += 120
	s.garden.expire_grass(now)

func _save_validation() -> void:
	var s: RefCounted = scene.session
	for y in 22:
		for x in 40:
			s.reshape(Vector2i(x,y),false,now)
	var full: Dictionary = scene._snapshot(now)
	var size := JSON.stringify(full).to_utf8_buffer().size()
	print("FULL plots=", full.plots.size(), " bytes=", size)
	check(size < 1048576 and full.version == Data.P1A_VERSION and scene._save(), "Ghi vườn đầy")
	var land: RefCounted = s.garden.land
	var legacy := full.duplicate(true)
	legacy.version = 7
	legacy.erase("fish_first")
	legacy.erase("pinned_fish")
	for row: Dictionary in legacy.plots:
		row.erase("sown_season")
	legacy.erase("trees")
	for field in ["silt","wide_can","harvested"]:
		legacy.erase(field)
	legacy.erase("regrowing")
	check(not Data.valid(legacy,Data.P1A,land), "v7 không cho luống động")
	var old := Data.capture(scene.FarmSession.new(now, s.random_int, true), Vector2i(8,8), Vector2i.UP, now, 1)
	old.version = 7
	old.erase("fish_first")
	old.erase("pinned_fish")
	for row: Dictionary in old.plots:
		row.erase("sown_season")
	old.erase("trees")
	for field in ["silt","wide_can","harvested"]:
		old.erase(field)
	old.erase("regrowing")
	check(Data.valid(old,Data.P1A,land), "Đọc v7 cũ")
	var grass := full.duplicate(true)
	var row: Dictionary = grass.plots.pop_back()
	grass.regrowing.append({"cell": row.cell, "until": now+121})
	check(not Data.valid(grass,Data.P1A,land), "Hạn cỏ tối đa 120 giây")
	for cell in [full.plots[1].cell, [14,7], [40,4], [19,13]]:
		var bad := full.duplicate(true)
		bad.plots[0].cell = cell
		check(not Data.valid(bad,Data.P1A,land), "Từ chối tọa độ " + str(cell))
	full.regrowing.append({"cell": full.plots[0].cell, "until": now+120})
	check(not Data.valid(full,Data.P1A,land), "Không vừa cỏ vừa luống")
	open_farm()
	check(scene.board.plots.size() == full.plots.size(), "Đọc đủ vườn đầy")
	var empty := full.duplicate(true)
	empty.plots.clear()
	empty.regrowing.clear()
	empty.gate = ""
	empty.drain_reason = ""
	check(Data.valid(empty,Data.P1A,land), "Cho phép vườn không còn luống")
	Data.apply(empty,scene.session)
	scene.get_node("Ground").refresh()
	check(scene.board.plots.is_empty() and scene.board.targets.size() == 4 and scene.get_node("Ground")._views.is_empty(), "Xóa cả đích và viền thừa")
	var file := temp.get_current_dir().path_join("farm.json")
	var original := FileAccess.get_file_as_string(file)
	scene.free()
	scene = FARM.instantiate()
	scene.save_dir = temp.get_current_dir()
	scene.get_node("Ground/Rules/Protected").set_cell(EXTRA,0,Vector2i(3,0))
	root.add_child(scene)
	check(scene.get_node("Screen/StartMenu/Card/Detail").text.contains("15, 8"), "Xung đột luống mở thêm")
	check(original == FileAccess.get_file_as_string(file), "Không ghi khi bản đồ xung đột")
