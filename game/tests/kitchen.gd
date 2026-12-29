extends "res://tests/contributions.gd"

const STOVE := Vector2i(23,7)
const CHEF := Vector2i(5,12)
const KITCHEN := "Dialogs/Kitchen/"

func _run() -> void:
	open_farm()
	check(not scene.board.can_walk(CHEF) and scene.board.can_walk(CHEF + Vector2i.DOWN), "Quầy trên ô đã chặn, đứng ngay phía dưới")
	check(scene.session.has_method("cook"), "Thiếu nấu ăn")
	check(scene.has_node("Screen/Overlay/Dialogs/Kitchen"), "Thiếu bảng bếp")
	if not failed:
		_rules()
		_play()
	scene.free()
	print("KITCHEN failed=",failed)
	quit(int(failed != 0))

func _rules() -> void:
	var s: Variant = Session.new(1900000000,func(a: int,_b: int) -> int: return a,true)
	check(not s.cook(0,0.5) and not s.cook(2,0.5), "Thiếu đồ hoặc sai món")
	s.items[&"carrot"] = 6
	s.items[&"cabbage"] = 3
	s.items[&"perch"] = 3
	for id in 6:
		var heat: float = [0.1,0.35,0.5][id % 3]
		check(s.cook(int(id / 3.0),heat) and s.meals.get(str(id)) == 1, "Nấu từng hạng")
		check(s.meal_price(id) == [15,18,22,12,15,18][id], "Làm tròn cuối")
	check(not s.items.has(&"carrot") and not s.cook(0,0.5), "Trừ đủ một lần")
	check(not s.sell_meal(2,2) and not s.sell_meal(2,-1), "Không bán quá số lượng")
	s.items[&"carrot"] = 1
	s.items[&"perch"] = 1
	check(s.cook(1,0.5) and s.sell_meal(5,2) and not s.meals.has("5") and s.coins == 76, "Xếp chồng và bán nhiều phần")
	var base: int = s.meal_price(2)
	for day in range(3,30):
		s.day = day
		if s.meal_price(2) != base:
			break
	var price: int = floori((s.sell_price(&"carrot")+s.sell_price(&"cabbage"))*130/100.0)
	check(price != base and s.sell_meal(2,1) and s.coins == 76+price and not s.sell_meal(2,1), "Báo giá ngày bán, chặn bán lặp")

func _play() -> void:
	var s = scene.session
	var tab: Button = scene.get_node("Screen/Overlay/Dialogs/Bag/Meals")
	check(tab.position.y >= 76 and tab.position.y + tab.size.y < 103, "Món ăn nằm dưới thanh nhóm")
	check(scene.kitchen.get_rect().get_center() == Vector2(320,180), "Bếp giữa màn hình")
	var old: Dictionary = scene._snapshot()
	old.version = 20
	old.erase("meals")
	check(Data.valid(old,Data.P1A,scene.board.land), "Đọc v20")
	s.items[&"carrot"] = 2
	s.items[&"cabbage"] = 2
	scene._show_room(true)
	warp(STOVE+Vector2i.DOWN,Vector2i.UP)
	click(Vector2(STOVE * 16) + Vector2(8,-4))
	tap(KITCHEN+"Close")
	check(s.items[&"carrot"] == 2, "Hủy giữ nguyên đồ")
	key(KEY_E)
	tap(KITCHEN+"Assist")
	tap(KITCHEN+"Action")
	for i in 5:
		tap(KITCHEN+"Step")
	tap(KITCHEN+"Action")
	check(s.meals.get("2") == 1 and s.items[&"carrot"] == 1, "Hỗ trợ từng bước")
	key(KEY_E)
	tap(KITCHEN+"Action")
	scene._focused = false
	scene._physics_process(4.1)
	check(scene.kitchen.heat == 0.0, "Mất tiêu điểm không tăng nhiệt")
	scene._focused = true
	scene._physics_process(4.1)
	check(s.meals.get("0") == 1 and not s.items.has(&"carrot"), "Hết giờ vẫn có món")
	open_farm()
	s = scene.session
	check(s.meals.get("2") == 1, "Lưu qua lần chơi")
	var bad: Dictionary = scene._snapshot()
	bad.meals["6"] = 1
	check(not Data.valid(bad,Data.P1A,scene.board.land), "Chặn món sai")
	key(KEY_TAB)
	tap("Dialogs/Bag/Meals")
	tap(KITCHEN+"Close")
	key(KEY_ESCAPE)
	warp(CHEF+Vector2i.DOWN,Vector2i.UP)
	scene.session.quick.slots = scene.session.Quick.TOOLS.duplicate()
	key(KEY_1)
	key(KEY_SPACE)
	check(scene.kitchen.mode == "Quán cô Sen", "Mở đúng quầy khi đang cầm cuốc")
	key(KEY_ESCAPE)
	key(KEY_0)
	click(root.canvas_transform * Vector2(CHEF*16 + Vector2i(11,-10)))
	tap(KITCHEN+"Row2")
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK,"Chặn ghi")
	tap(KITCHEN+"Action")
	check(scene.save_message != "" and s.coins == 40 and s.meals.has("2"),"Hoàn tác giao dịch")
	check(DirAccess.remove_absolute(blocker) == OK,"Mở ghi")
	key(KEY_ENTER)
	open_farm()
	check(scene.session.coins == 62 and not scene.session.meals.has("2"),"Chỉ bán một lần khi thử lại")
	s = scene.session
	s.items[&"carrot"] = 1
	s.items[&"perch"] = 1
	scene._show_room(true)
	warp(STOVE+Vector2i.DOWN,Vector2i.UP)
	key(KEY_E)
	tap(KITCHEN+"Row1")
	tap(KITCHEN+"Action")
	scene._physics_process(2.0)
	check(DirAccess.make_dir_absolute(blocker) == OK,"Chặn ghi món")
	tap(KITCHEN+"Action")
	check(scene.save_message != "" and s.items.has(&"perch") and not s.meals.has("5"), "Hoàn nguyên liệu nếu lỗi ghi")
	check(DirAccess.remove_absolute(blocker) == OK, "Mở ghi món")
	key(KEY_ENTER)
	open_farm()
	check(scene.session.meals.get("5") == 1 and not scene.session.items.has(&"perch"), "Thử lại chỉ nấu một lần")
	warp(CHEF+Vector2i.DOWN,Vector2i.UP)
	key(KEY_E)
	check(scene.kitchen.selected == 0, "Chọn sẵn phần đầu tiên trong túi")
	tap(KITCHEN+"Action")
	key(KEY_E)
	check(scene.kitchen.selected == 5, "Bỏ qua món không còn khi mở lại quầy")
