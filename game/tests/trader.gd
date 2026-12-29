extends "res://tests/contributions.gd"

const MENU := "Dialogs/TraderShop/"

func _run() -> void:
	open_farm()
	check(scene.session.has_method("buy_offer"),"Thiếu thương nhân")
	check(scene.has_node("Screen/Overlay/Dialogs/TraderShop"),"Thiếu bảng hàng")
	if not failed:
		_rules()
		_visit()
	scene.free()
	print("TRADER failed=",failed)
	quit(int(failed != 0))

func _rules() -> void:
	var s: Variant = Session.new(1900000000,func(a: int,_b: int) -> int: return a,true)
	check(not s.buy_offer("wood",1),"Không bán trước ngày 3")
	var due := 3
	for garden_seed in range(1,100):
		s.trader.next_day = 27
		s.trader.dawn(27,garden_seed)
		if s.trader.next_day == 30:
			break
	check(s.trader.next_day == 30 and Session.Calendar.day_of_month(s.trader.next_day) == 2,"Qua tháng")
	s.trader.restore({},1,1)
	for day in range(2,90):
		s.end_day(day-1)
		check(s.trader.active() == (day == due),"Đúng ngày ghé")
		if day == due:
			due = s.trader.next_day
			check(s.trader.stock.size() == 2 and due-day in [1,2,3],"Hai món và lịch mới")
	s.trader.stock = {"wood":2,"seeds":1}
	check(not s.buy_offer("wood",3) and not s.buy_offer("seeds",0),"Chặn quá tồn và số không")
	check(s.buy_offer("wood",2) and s.items.wood == 12 and s.coins == 10,"Mua bó gỗ")
	check(not s.buy_offer("seeds",1) and s.trader.stock.seeds == 1,"Không đủ xu")
	s.coins = 35
	check(s.buy_offer("seeds",1) and s.items.carrot_seed == 4 and s.items.cabbage_seed == 1,"Mở túi hạt")
	s.trader.stock = {"compost":1,"wood":0}
	check(s.buy_offer("compost",1) and s.trader.compost == 1,"Mua phân")
	var p := Vector2i(17,8)
	var plot = s.garden.plots[p]
	plot.crop = &"tomato"
	check(not s.fertilize(p),"Loại cà chua")
	plot.crop = &"carrot"
	plot.improved = true
	plot.silt = true
	plot.watered = true
	s.trader.compost = 2
	check(s.fertilize(p) and not s.fertilize(p) and s.trader.compost == 1,"Chỉ bón một lần")
	check(plot.forecast(1,&"") == 6,"Cộng phù sa, cải tạo và phân")
	plot.lowland = true
	check(plot.forecast(2,&"hold") == 3,"Ngập mất thưởng")
	plot.watered = false
	check(plot.forecast(1,&"") == 3,"Mất thưởng khi thiếu chăm")
	plot.clear_crop()
	check(not plot.fertilized,"Không giữ sang vụ sau")

func _visit() -> void:
	scene._end_day()
	scene._end_day()
	var s = scene.session
	warp(Vector2i(27,17),Vector2i.DOWN)
	var old: Dictionary = scene._snapshot()
	old.version = 22
	old.erase("trader")
	Data.apply(old,s)
	check(s.trader.active(),"Nâng v22 ngày 3")
	var stock: Dictionary = s.trader.stock.duplicate()
	var due: int = s.trader.next_day
	check(scene._save(),"Lưu phiên")
	open_farm()
	s = scene.session
	check(stock == s.trader.stock and due == s.trader.next_day,"Không đổi lịch và hàng")
	s.apply_rest(s.last_utc+14400)
	check(s.day == 3 and s.trader.stock == stock and s.trader.next_day == due,"Giờ nghỉ giữ lịch")
	var bad: Dictionary = scene._snapshot()
	bad.trader.stock.wood = 9
	check(not Data.valid(bad,Data.P1A,scene.board.land),"Chặn tồn sai")
	bad = scene._snapshot()
	bad.trader.stock.clear()
	check(not Data.valid(bad,Data.P1A,scene.board.land),"Ngày 3 phải có hai món")
	s.trader.stock = {"compost":2,"wood":1}
	warp(Vector2i(27,17),Vector2i.DOWN)
	s.items[&"forest_seed"] = 1
	scene._refresh()
	check(scene.get_node("Screen/Overlay/HUD/Hints/Action").text == "Chú Hải","Có hạt rừng vẫn nhận ra thương nhân")
	click(root.canvas_transform * Vector2(440,289))
	check(scene.panel == "Chú Hải","Mở tại bến")
	if scene.panel != "Chú Hải":
		return
	tap(MENU+"Plus")
	check(scene.get_node("Screen/Overlay/"+MENU+"Amount").text == "2","Tăng số lượng")
	tap(MENU+"Minus")
	var blocker := temp.get_current_dir().path_join("farm.json.tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK,"Chặn ghi")
	tap(MENU+"Buy")
	check(scene.save_message != "" and s.coins == 40 and s.trader.compost == 0 and s.trader.stock.compost == 2,"Hoàn lại giao dịch lỗi")
	check(DirAccess.remove_absolute(blocker) == OK,"Mở ghi")
	key(KEY_ENTER)
	check(s.coins == 30 and s.trader.stock.compost == 1,"Trừ xu và tồn")
	key(KEY_E)
	tap(MENU+"Close")
	warp(Vector2i(17,9),Vector2i.UP)
	var p := Vector2i(17,8)
	s.garden.plots[p].tilled = true
	check(s.sow(p,&"carrot_seed"),"Gieo")
	key(KEY_E)
	tap("Dialogs/Message/Improve")
	check(s.garden.plots[p].fertilized and s.trader.compost == 0,"Bón trên bảng đất")
	open_farm()
	s = scene.session
	check(s.garden.plots[p].fertilized and s.trader.stock.compost == 1,"Lưu phân và hàng")
	s.water(p)
	scene._end_day()
	check(s.garden.plots[p].locked_yield == 4 and scene._save(),"Khóa sản lượng cộng phân")
	open_farm()
	s = scene.session
	check(s.harvest(p) == 4 and not s.garden.plots[p].fertilized,"Thu đủ sau tải lại")
	old = scene._snapshot()
	check(Data.valid(old,Data.P1A,scene.board.land),"Dữ liệu sau vụ hợp lệ")
	old.version = 22
	old.erase("trader")
	Data.apply(old,s)
	check(not s.trader.active() and s.trader.next_day == 5,"Vườn cũ sau ngày 3")
