extends "res://tests/contributions.gd"

const MENU := "Dialogs/Kitchen/"
const NOW := 1900000000

func _run() -> void:
	open_farm()
	check(scene.session.has_method("eat_meal"), "Thiếu hiệu lực canh")
	check(scene.has_node("Screen/Overlay/HUD/Soup"), "Thiếu đồng hồ canh")
	if not failed:
		_rules()
		_meals()
		_steps()
	scene.free()
	print("SOUP failed=",failed)
	quit(int(failed != 0))

func _rules() -> void:
	for id in 3:
		var s: Variant = Session.new(NOW,func(a: int,_b: int) -> int: return a,true)
		s.meals[str(id)] = 2
		s.meals["3"] = 1
		check(not s.eat_meal(6) and not s.eat_meal(-1), "Từ chối mã món sai")
		check(s.eat_meal(id) and s.soup_seconds == [180,300,420][id], "Thời hạn theo hạng")
		check(not s.eat_meal(id) and s.meals[str(id)] == 1, "Không âm thầm thay thế")
		s.advance_time(120)
		s.apply_rest(NOW + 14400)
		s.end_day(1)
		check(s.soup_seconds == [60,180,300][id], "Ngủ và nghỉ giữ thời lượng")
		check(s.eat_meal(id,true) and s.soup_seconds == [180,300,420][id], "Thay mới không cộng dồn")
		check(not s.sell_meal(id,1), "Không bán lại phần đã ăn")
		for tick in int([180,300,420][id]) * 60:
			s.advance_time(1.0/60.0)
		check(s.soup_seconds == 0, "Hết đúng hạn ở 60 khung hình/giây")

func _menu(id: int) -> void:
	key(KEY_TAB)
	tap("Dialogs/Bag/Meals")
	tap(MENU+"Row%d" % id)

func _meals() -> void:
	var s = scene.session
	var old: Dictionary = scene._snapshot()
	old.version = 21
	old.erase("soup_us")
	check(Data.valid(old,Data.P1A,scene.board.land), "Đọc v21")
	s.meals["1"] = 1
	s.meals["0"] = 2
	s.meals["3"] = 1
	check(scene._save(), "Lưu nguyên liệu")
	_menu(3)
	check(scene.kitchen.get_node("Action").visible, "Cho ăn cá kho")
	tap(MENU+"Row1")
	tap(MENU+"Action")
	scene._physics_process(0.1)
	check(scene._working() and s.soup_seconds == 0 and s.meals.has("1"), "Chưa chạm miệng")
	check(scene._save(), "Thoát trước lúc ăn")
	open_farm()
	s = scene.session
	_menu(1)
	tap(MENU+"Action")
	scene._physics_process(0.4)
	check(s.soup_seconds == 300 and not s.meals.has("1"), "Tiêu tại contact")
	scene._physics_process(0.6)
	scene._physics_process(119.4)
	check(is_equal_approx(s.soup_seconds,180.0), "Đúng hai phút hoạt động")
	check(scene._save(), "Ghi thời gian còn lại")
	open_farm()
	s = scene.session
	s.apply_rest(NOW + 14400)
	check(s.soup_seconds == 180, "Tải sau bốn giờ nghỉ còn ba phút")
	_menu(0)
	var paused: float = s.soup_seconds
	scene._physics_process(12)
	tap(MENU+"Action")
	check(scene.kitchen.replacing and s.soup_seconds == paused, "Dừng giờ và báo thay")
	check(not scene.kitchen.get_node("Replace").get_rect().intersects(scene.kitchen.get_node("Action").get_rect()), "Không bấm đúp để thay nhầm")
	key(KEY_ENTER)
	check(not scene.kitchen.replacing and not scene._working() and s.meals["0"] == 2, "Mặc định hủy")
	tap(MENU+"Action")
	tap(MENU+"Replace")
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK,"Chặn ghi")
	scene._physics_process(0.5)
	check(scene.save_message != "" and s.meals["0"] == 2 and is_equal_approx(s.soup_seconds, paused-0.5), "Hoàn tác tiêu món")
	check(DirAccess.remove_absolute(blocker) == OK,"Mở ghi")
	key(KEY_ENTER)
	open_farm()
	s = scene.session
	check(s.meals["0"] == 1 and s.soup_seconds == 180, "Thử lại một lần")
	var bad: Dictionary = scene._snapshot()
	bad.soup_us = 420000001
	check(not Data.valid(bad,Data.P1A,scene.board.land), "Chặn thời lượng sai")
	scene._focused = false
	scene._physics_process(10)
	scene._focused = true
	check(s.soup_seconds == 180, "Mất tiêu điểm")
	scene._end_day()
	check(s.soup_seconds == 180, "Qua ngày")
	scene._show_room(true)
	scene._physics_process(1)
	check(s.soup_seconds == 179, "Đi trong nhà")

func _steps() -> void:
	var s = scene.session
	scene._show_room(false)
	var p := Vector2i(19,9)
	warp(p,Vector2i.UP)
	s.soup_seconds = 3.0
	scene._step(Vector2i.RIGHT)
	_menu(0)
	check(scene.kitchen.get_node("Action").disabled, "Không ăn giữa bước")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	scene._physics_process(0.25)
	warp(p,Vector2i.DOWN)
	var held := InputEventKey.new()
	held.keycode = KEY_S
	held.pressed = true
	root.push_input(held, true)
	for frame in 50:
		scene._physics_process(1.0/60)
	held.pressed = false
	root.push_input(held, true)
	check(scene.get_node("Farmer").position == Vector2((p+Vector2i(0,4))*16), "Giữ phím đi đủ 4 ô sau 50 khung hình")
	scene._physics_process(0.3)
	for dir in [Vector2i.RIGHT, Vector2i(-1,1)]:
		warp(p,Vector2i.UP)
		s.soup_seconds = 0.1
		scene._step(dir)
		scene._physics_process(0.1)
		check(is_equal_approx(scene._remaining, scene.STEP * Vector2(dir).length() - 0.12), "Tốc độ +20%")
		scene._physics_process(0.5)
		check(scene.get_node("Farmer").position == Vector2((p+dir)*16) and scene._remaining == 0, "Hết giữa bước vẫn tới đúng ô")
	check(not scene.get_node("Screen/Overlay/HUD/Soup").visible, "Ẩn khi hết hạn")
	warp(Vector2i(10,18),Vector2i.DOWN)
	s.soup_seconds = 15.0
	check(s.cast_line(scene.cell,scene.facing), "Bắt đầu câu")
	scene._physics_process(0.2)
	check(is_equal_approx(s.soup_seconds,14.8) and not s.eat_meal(0,true), "Câu cá vẫn tính giờ, không ăn")
	_menu(0)
	check(scene.kitchen.get_node("Action").disabled, "Không ăn qua túi khi đang câu")
