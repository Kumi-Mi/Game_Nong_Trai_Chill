extends "res://tests/contributions.gd"

const LOW := Vector2i(18,13)
const HIGH := Vector2i(17,8)
const NOW := 1900000000

func _run() -> void:
	open_farm()
	check(Session.SEEDS.has(&"grape_seed"),"Thiếu giống")
	check(Session.FishBook.SPECIES.size() == 6,"Thiếu loài")
	check(scene.has_node("Screen/Overlay/Dialogs/Seeds/Page"),"Thiếu trang gieo")
	if not failed:
		_grow()
		_weed()
		_fish()
		_ui()
	scene.free()
	print("HARVEST failed=",failed)
	quit(int(failed != 0))

func _grow() -> void:
	var s = scene.session
	var old: Dictionary = scene._snapshot()
	old.version = 24
	check(Data.valid(old,Data.P1A,scene.board.land),"Đọc v24")
	old.items.rice_seed = 1
	check(not Data.valid(old,Data.P1A,scene.board.land),"Chặn hạt mới trong v24")
	s.coins = 200
	for seed in [&"rice_seed",&"melon_seed",&"grape_seed"]:
		check(s.buy(seed,1),"Mua hạt")
	check(s.coins == 131,"Giá hạt")
	check(s.till(LOW) and s.sow(LOW,&"rice_seed") and s.water(LOW),"Gieo lúa")
	s.end_day(1)
	check(s.choose_gate(&"hold"),"Giữ nước")
	var rice = s.garden.plots[LOW]
	check(rice.surface(2,s.gate) == &"flooded" and rice.forecast(2,s.gate) == 3,"Lúa vẫn đủ khi ngập")
	s.end_day(2)
	check(s.harvest(LOW) == 3,"Hái lúa")
	s.till(HIGH)
	s.sow(HIGH,&"melon_seed")
	var melon = s.garden.plots[HIGH]
	melon.sown_season = "Hạ"
	check(melon.seconds_to_ripe() == 43200 and melon.forecast(1,&"") == 2,"Dưa thiếu chăm")
	melon.watered = true
	check(melon.forecast(1,&"") == 3,"Dưa đủ chăm")
	s.coins = 150
	check(s.improve_soil(LOW),"Nâng đất")
	s.till(LOW)
	s.trader.compost = 2
	check(s.sow(LOW,&"grape_seed") and s.fertilize(LOW),"Gieo nho")
	s.water(LOW)
	var vine = s.garden.plots[LOW]
	vine.sown_season = "Thu"
	vine.grow_at_rest(43200,s.day,s.gate)
	check(s.harvest(LOW) == 6 and s.harvest(LOW) == 0,"Nho lứa 1 đủ thưởng")
	check(not vine.fertilized and not vine.silt and vine.seconds_to_ripe() == 28800,"Đặt lại chăm và phân")
	check(s.fertilize(LOW) and scene._save(),"Bón lứa sau và lưu")
	var bad: Dictionary = scene._snapshot()
	for row in bad.plots:
		if row.crop == "grape":
			row.silt = true
	check(not Data.valid(bad,Data.P1A,scene.board.land),"Chặn phù sa lứa 2")
	open_farm()
	s = scene.session
	vine = s.garden.plots[LOW]
	check(vine.second and vine.sown_season == "Thu" and vine.improved,"Giữ lứa qua save")
	s.water(LOW)
	s.apply_rest(NOW+28800)
	check(s.harvest(LOW) == 5 and vine.crop == &"" and not vine.second,"Lứa cuối trả luống")
	var coins: int = s.coins
	var price: int = s.sell_price(&"grape")
	check(s.sell(&"grape",11) and s.coins == coins+11*price,"Bán cả hai lứa theo giá hôm nay")

func _weed() -> void:
	var s := Session.new(NOW,func(a: int,_b: int) -> int: return a,true)
	s.garden.use_land(scene.board.land)
	s.fish_book.record(&"catfish",1,1080,s.weather,"pier")
	check(s.place_weed(LOW,&"catfish"),"Đặt bèo từ sáng cho trê")
	s.cast_line(Vector2i(10,18),Vector2i.DOWN)
	s.line.advance(10)
	check(s.finish_cast() == &"perch" and s.weed.active(),"Ngoài giờ không mất bèo")
	s.minute_of_day = 1080
	s.cast_line(Vector2i(10,18),Vector2i.DOWN)
	check(not s.line.guided and s.line.fish == &"catfish","Nhắm trê khi tới giờ")
	s.line.advance(s.line.target_time)
	s.line.hook()
	check(s.finish_cast() == &"catfish" and not s.weed.active(),"Nhận trê đúng một lần")

func _fish() -> void:
	var s = scene.session
	var book = s.fish_book
	for minute in [360,599,600,839,840,1079,1080,1319,1320]:
		var lake = book.weights(1,minute,"Trời êm","lake")
		check((lake[4]>0) == (minute >= 1080 and minute < 1320),"Giờ trê")
		check((lake[5]>0) == (minute >= 600 and minute < 840),"Giờ mè")
		check(book.weights(1,minute,"Mưa lớn","field")[5]==0,"Không mè ruộng")
	check(book.weights(8,1080,"Mưa lớn","field")[4]==7,"Trê Hạ mưa")
	check(book.weights(1,600,"Trời êm","pier")[5]==7,"Mè Xuân trời êm")
	for pair in [[600,&"silver_carp"],[1080,&"catfish"]]:
		s.minute_of_day = pair[0]
		s.random_int = func(_a: int,b: int) -> int: return b
		s.cast_line(Vector2i(10,18),Vector2i.DOWN)
		s.line.advance(s.line.target_time)
		s.line.hook()
		check(s.finish_cast() == pair[1] and s.sell_price(pair[1]) == 8,"Nhận cá mới")
	check(s.sell(&"catfish",1) and s.sell(&"silver_carp",1),"Bán cả hai loài")
	check(scene._save(),"Lưu sổ mới")
	var bad: Dictionary = scene._snapshot()
	bad.fish_first.silver_carp.minute = 840
	check(not Data.valid(bad,Data.P1A,scene.board.land),"Chặn cá mè ngoài giờ")
	bad = scene._snapshot()
	bad.fish_stats.silver_carp.zone = "field"
	check(not Data.valid(bad,Data.P1A,scene.board.land),"Không nhận mè ở ruộng")

func _ui() -> void:
	open_farm()
	warp(SHOP,Vector2i.UP)
	key(KEY_E)
	tap("Dialogs/Shop/Orchard")
	tap("Dialogs/Shop/Row20/Pick")
	tap("Dialogs/Shop/Order/Action/Pick")
	check(scene.session.items.has(&"rice_seed"),"Mua lúa trang 2")
	key(KEY_TAB)
	tap("Dialogs/Bag/Group1")
	tap("Dialogs/Bag/Page")
	tap("Dialogs/Bag/Row21/Pick")
	key(KEY_ESCAPE)
	key(KEY_F)
	tap("Dialogs/FishBook/Page")
	tap("Dialogs/FishBook/Row5")
	check(scene.get_node("Screen/Overlay/Dialogs/FishBook/Detail/Hint").text.contains("Hồ"),"Gợi ý đúng vùng mè")
	tap("Dialogs/FishBook/Pin")
	check(scene.session.fish_book.pinned == &"silver_carp","Ghim mè")
	key(KEY_ESCAPE)
	warp(Vector2i(18,14),Vector2i.UP)
	scene.session.till(LOW)
	key(KEY_E)
	tap("Dialogs/Seeds/Page")
	tap("Dialogs/Seeds/Row5/Pick")
	scene._physics_process(0.6)
	check(scene.session.garden.plots[LOW].crop == &"rice","Gieo qua chuột")
	var bag := scene.get_node("Screen/Overlay/Dialogs/Bag")
	bag.refresh(Session.new(NOW,_roll_low))
	check(bag.get_node("Row5").visible and not bag.get_node("Page").visible,"Từ trang 2 về túi vườn mẫu")

func _roll_low(a: int,_b: int) -> int:
	return a
